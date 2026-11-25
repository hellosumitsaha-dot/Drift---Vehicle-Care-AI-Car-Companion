-- ============================================================================
-- DRIFT VEHICLE CARE — SUPABASE POSTGRESQL SCHEMA WITH ROW LEVEL SECURITY (RLS)
-- ============================================================================

-- 1. PROFILES / USERS TABLE
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone_number TEXT,
    avatar_url TEXT,
    address TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id);

-- 2. VEHICLES TABLE
CREATE TABLE IF NOT EXISTS public.vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    manufacturer TEXT NOT NULL,
    model_name TEXT NOT NULL,
    registration_number TEXT NOT NULL UNIQUE,
    manufacturing_year INT NOT NULL,
    description TEXT,
    image_url TEXT,
    current_odometer_km INT NOT NULL DEFAULT 0,
    fuel_type TEXT NOT NULL,
    transmission TEXT NOT NULL,
    engine_capacity TEXT,
    horsepower TEXT,
    insurance_policy_number TEXT,
    insurance_expiry_date DATE,
    puc_number TEXT,
    puc_expiry_date DATE,
    purchase_date DATE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own vehicles"
    ON public.vehicles FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own vehicles"
    ON public.vehicles FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own vehicles"
    ON public.vehicles FOR UPDATE
    USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own vehicles"
    ON public.vehicles FOR DELETE
    USING (auth.uid() = user_id);

-- 3. SERVICE RECORDS TABLE
CREATE TABLE IF NOT EXISTS public.service_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    vehicle_id UUID NOT NULL REFERENCES public.vehicles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    service_centre_name TEXT NOT NULL,
    service_date DATE NOT NULL,
    odometer_km INT NOT NULL,
    cost_amount NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    service_category TEXT NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.service_records ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own service records"
    ON public.service_records FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM public.vehicles v
            WHERE v.id = service_records.vehicle_id
            AND v.user_id = auth.uid()
        )
    );

-- 4. REMINDERS TABLE
CREATE TABLE IF NOT EXISTS public.reminders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    vehicle_id UUID NOT NULL REFERENCES public.vehicles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    due_date DATE NOT NULL,
    due_time TEXT,
    category TEXT NOT NULL,
    is_completed BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.reminders ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own reminders"
    ON public.reminders FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM public.vehicles v
            WHERE v.id = reminders.vehicle_id
            AND v.user_id = auth.uid()
        )
    );

-- 5. FUEL RECORDS TABLE
CREATE TABLE IF NOT EXISTS public.fuel_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    vehicle_id UUID NOT NULL REFERENCES public.vehicles(id) ON DELETE CASCADE,
    fill_date DATE NOT NULL,
    fuel_station_name TEXT NOT NULL,
    quantity_litres NUMERIC(8, 2) NOT NULL,
    price_per_litre NUMERIC(8, 2) NOT NULL,
    total_amount NUMERIC(10, 2) NOT NULL,
    odometer_km INT NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.fuel_records ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own fuel records"
    ON public.fuel_records FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM public.vehicles v
            WHERE v.id = fuel_records.vehicle_id
            AND v.user_id = auth.uid()
        )
    );

