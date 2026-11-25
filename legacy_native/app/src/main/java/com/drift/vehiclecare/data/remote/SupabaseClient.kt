package com.drift.vehiclecare.data.remote

import android.content.Context
import com.drift.vehiclecare.BuildConfig
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL

/**
 * Supabase Cloud Persistence and Authentication Client.
 *
 * Implements architectural contract for Supabase backend:
 * - Dynamic configuration via BuildConfig and runtime SharedPreferences
 * - Google OAuth ID Token exchange via Supabase Auth (/auth/v1/token?grant_type=id_token)
 * - PostgREST table endpoints with Row Level Security (RLS) support
 * - Native lightweight networking with zero heavy external dependencies
 */
class SupabaseClient(private val context: Context) {

    private val prefs = context.getSharedPreferences("drift_supabase_prefs", Context.MODE_PRIVATE)

    var supabaseUrl: String
        get() {
            val saved = prefs.getString("supabase_url", null)
            val raw = if (saved == null || saved.contains("mvgwqydcptlznukqasqf")) BuildConfig.SUPABASE_URL else saved
            return raw.trim().removeSuffix("/").removeSuffix("/rest/v1").removeSuffix("/")
        }
        set(value) = prefs.edit().putString("supabase_url", value.trim().removeSuffix("/").removeSuffix("/rest/v1").removeSuffix("/")).apply()

    var supabaseAnonKey: String
        get() {
            val saved = prefs.getString("supabase_anon_key", null)
            return if (saved == null || saved.contains("anon_drift_preview_token")) BuildConfig.SUPABASE_ANON_KEY else saved
        }
        set(value) = prefs.edit().putString("supabase_anon_key", value.trim()).apply()

    var googleServerClientId: String
        get() {
            val saved = prefs.getString("google_client_id", null)
            return if (saved == null || saved.contains("drift-vehicle-care")) BuildConfig.GOOGLE_SERVER_CLIENT_ID else saved
        }
        set(value) = prefs.edit().putString("google_client_id", value.trim()).apply()

    var cachedAccessToken: String?
        get() = prefs.getString("supabase_access_token", null)
        set(value) = prefs.edit().putString("supabase_access_token", value).apply()

    /**
     * Tests connectivity to the configured Supabase project endpoint.
     */
    suspend fun testConnection(): Result<SupabaseHealth> = withContext(Dispatchers.IO) {
        try {
            val endpoint = URL("${supabaseUrl.removeSuffix("/")}/auth/v1/settings")
            val connection = (endpoint.openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 7000
                readTimeout = 7000
                setRequestProperty("apikey", supabaseAnonKey)
                setRequestProperty("Authorization", "Bearer $supabaseAnonKey")
                setRequestProperty("Accept", "application/json")
            }

            val responseCode = connection.responseCode
            // HTTP 200 (OK) on Supabase Auth settings endpoint confirms credentials are live
            val isReachable = responseCode in 200..299
            if (isReachable) {
                Result.success(
                    SupabaseHealth(
                        isOnline = true,
                        url = supabaseUrl,
                        statusCode = responseCode,
                        statusMessage = "Connected & Verified"
                    )
                )
            } else {
                Result.failure(Exception("Supabase returned response code: $responseCode"))
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    /**
     * Exchanges a Google ID Token from Android Credential Manager with Supabase Auth.
     */
    suspend fun exchangeGoogleIdToken(idToken: String): Result<SupabaseAuthResponse> = withContext(Dispatchers.IO) {
        try {
            val endpoint = URL("${supabaseUrl.removeSuffix("/")}/auth/v1/token?grant_type=id_token")
            val connection = (endpoint.openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 10000
                readTimeout = 10000
                doOutput = true
                setRequestProperty("apikey", supabaseAnonKey)
                setRequestProperty("Content-Type", "application/json")
                setRequestProperty("Accept", "application/json")
            }

            val requestBody = JSONObject().apply {
                put("provider", "google")
                put("id_token", idToken)
            }

            OutputStreamWriter(connection.outputStream).use { writer ->
                writer.write(requestBody.toString())
                writer.flush()
            }

            val responseCode = connection.responseCode
            val inputStream = if (responseCode in 200..299) connection.inputStream else connection.errorStream
            val responseText = BufferedReader(InputStreamReader(inputStream)).use { it.readText() }

            if (responseCode in 200..299) {
                val json = JSONObject(responseText)
                val accessToken = json.optString("access_token", "")
                val userObj = json.optJSONObject("user")
                val userId = userObj?.optString("id", "") ?: ""
                val email = userObj?.optString("email", "") ?: ""

                cachedAccessToken = accessToken

                Result.success(
                    SupabaseAuthResponse(
                        userId = userId,
                        email = email,
                        accessToken = accessToken,
                        isNewUser = false
                    )
                )
            } else {
                val errMsg = try {
                    JSONObject(responseText).optString("error_description", responseText)
                } catch (_: Exception) {
                    responseText
                }
                Result.failure(Exception("Supabase Auth HTTP $responseCode: $errMsg"))
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    /**
     * Pushes a table entity to Supabase PostgREST with UPSERT resolution.
     */
    suspend fun upsertRecord(tableName: String, jsonObject: JSONObject): Result<String> = withContext(Dispatchers.IO) {
        try {
            val token = cachedAccessToken ?: supabaseAnonKey
            val endpoint = URL("${supabaseUrl.removeSuffix("/")}/rest/v1/$tableName")
            val connection = (endpoint.openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 8000
                readTimeout = 8000
                doOutput = true
                setRequestProperty("apikey", supabaseAnonKey)
                setRequestProperty("Authorization", "Bearer $token")
                setRequestProperty("Content-Type", "application/json")
                setRequestProperty("Prefer", "resolution=merge-duplicates")
            }

            OutputStreamWriter(connection.outputStream).use { writer ->
                writer.write(jsonObject.toString())
                writer.flush()
            }

            val responseCode = connection.responseCode
            if (responseCode in 200..299) {
                Result.success("Synced successfully to table $tableName")
            } else {
                val err = connection.errorStream?.bufferedReader()?.use { it.readText() } ?: "HTTP $responseCode"
                Result.failure(Exception("Supabase sync error ($responseCode): $err"))
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    /**
     * Pushes multiple table entities to Supabase PostgREST with batch UPSERT resolution.
     */
    suspend fun upsertBatchRecords(tableName: String, jsonArray: org.json.JSONArray): Result<String> = withContext(Dispatchers.IO) {
        if (jsonArray.length() == 0) return@withContext Result.success("Empty array, skipped")
        try {
            val token = cachedAccessToken ?: supabaseAnonKey
            val endpoint = URL("${supabaseUrl.removeSuffix("/")}/rest/v1/$tableName")
            val connection = (endpoint.openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 8000
                readTimeout = 8000
                doOutput = true
                setRequestProperty("apikey", supabaseAnonKey)
                setRequestProperty("Authorization", "Bearer $token")
                setRequestProperty("Content-Type", "application/json")
                setRequestProperty("Prefer", "resolution=merge-duplicates")
            }

            OutputStreamWriter(connection.outputStream).use { writer ->
                writer.write(jsonArray.toString())
                writer.flush()
            }

            val responseCode = connection.responseCode
            if (responseCode in 200..299) {
                Result.success("Synced ${jsonArray.length()} records to $tableName")
            } else {
                val err = connection.errorStream?.bufferedReader()?.use { it.readText() } ?: "HTTP $responseCode"
                Result.failure(Exception("Supabase sync error ($responseCode): $err"))
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}

data class SupabaseHealth(
    val isOnline: Boolean,
    val url: String,
    val statusCode: Int,
    val statusMessage: String
)

data class SupabaseAuthResponse(
    val userId: String,
    val email: String,
    val accessToken: String,
    val isNewUser: Boolean
)
