import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, DELETE, OPTIONS",
};

const USER_STORAGE_BUCKETS = [
  "vehicle-documents",
  "service-photos",
  "payment-proofs",
];

async function removeUserStorageFolder(
  supabaseAdmin: ReturnType<typeof createClient>,
  bucket: string,
  prefix: string,
): Promise<void> {
  const { data: items, error } = await supabaseAdmin.storage
    .from(bucket)
    .list(prefix, { limit: 100 });
  if (error || !items || items.length === 0) return;

  const filesToDelete: string[] = [];
  for (const item of items) {
    const fullPath = `${prefix}/${item.name}`;
    if (item.id === null) {
      await removeUserStorageFolder(supabaseAdmin, bucket, fullPath);
    } else {
      filesToDelete.push(fullPath);
    }
  }

  if (filesToDelete.length > 0) {
    await supabaseAdmin.storage.from(bucket).remove(filesToDelete);
  }
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    if (!supabaseUrl || !serviceRoleKey) {
      throw new Error("Server configuration missing Supabase credentials.");
    }

    const authHeader = req.headers.get("Authorization") ?? "";
    const token = authHeader.replace(/^Bearer\s+/i, "").trim();
    if (!token) {
      return new Response(
        JSON.stringify({ error: "Missing authorization token." }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const supabaseAdmin = createClient(supabaseUrl, serviceRoleKey, {
      auth: {
        autoRefreshToken: false,
        persistSession: false,
      },
    });

    const {
      data: { user },
      error: userError,
    } = await supabaseAdmin.auth.getUser(token);

    if (userError || !user) {
      return new Response(
        JSON.stringify({ error: "Invalid or expired user session." }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // 1. Clean up any private storage files owned by this user
    for (const bucket of USER_STORAGE_BUCKETS) {
      try {
        await removeUserStorageFolder(supabaseAdmin, bucket, user.id);
      } catch (storageErr) {
        console.warn(`Storage cleanup notice (${bucket}):`, storageErr);
      }
    }

    // 2. Delete profile (cascades to vehicles, reminders, service_records,
    // fuel_records, user_roles, bookings, job_estimates, estimate_items, notifications)
    const { error: profileDeleteError } = await supabaseAdmin
      .from("profiles")
      .delete()
      .eq("id", user.id);

    if (profileDeleteError) {
      throw profileDeleteError;
    }

    // Also remove any stale profile row matched by email (e.g. legacy local UUIDs)
    const cleanEmail = user.email?.trim().toLowerCase();
    if (cleanEmail) {
      const { error: emailDeleteError } = await supabaseAdmin
        .from("profiles")
        .delete()
        .eq("email", cleanEmail);
      if (emailDeleteError) {
        throw emailDeleteError;
      }
    }

    // 3. Permanently delete auth.users account so next login starts brand new
    const { error: authDeleteError } =
      await supabaseAdmin.auth.admin.deleteUser(user.id);
    if (authDeleteError) {
      throw authDeleteError;
    }

    return new Response(
      JSON.stringify({ deleted: true, user_id: user.id }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    console.error("delete-account failed:", message);
    return new Response(
      JSON.stringify({ error: message }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});
