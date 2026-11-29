-- ============================================================================
-- DRIFT Phase 3 & V2 Service Request, Garage Quote & Demo Garages Migration
-- Applied: 25 November 2026
-- ============================================================================

-- 1. SERVICE CATALOG TABLE
CREATE TABLE IF NOT EXISTS public.service_catalog (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    icon TEXT,
    sort_order INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT true,
    is_other BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.service_catalog ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'service_catalog' AND policyname = 'Anyone can view active services') THEN
        CREATE POLICY "Anyone can view active services" ON public.service_catalog FOR SELECT USING (is_active = true);
    END IF;
END $$;

-- 2. GARAGES TABLE
CREATE TABLE IF NOT EXISTS public.garages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    slug TEXT,
    address TEXT NOT NULL,
    area TEXT NOT NULL,
    city TEXT NOT NULL DEFAULT 'Mumbai',
    state TEXT NOT NULL DEFAULT 'Maharashtra',
    pincode TEXT,
    latitude NUMERIC NOT NULL,
    longitude NUMERIC NOT NULL,
    phone_number TEXT,
    email TEXT,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
    verification_status TEXT NOT NULL DEFAULT 'demo' CHECK (verification_status IN ('demo', 'verified', 'pending', 'rejected')),
    is_demo BOOLEAN NOT NULL DEFAULT false,
    rating NUMERIC DEFAULT 0.0,
    total_reviews INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.garages ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'garages' AND policyname = 'Anyone can view active garages') THEN
        CREATE POLICY "Anyone can view active garages" ON public.garages FOR SELECT USING (status = 'active');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'garages' AND policyname = 'Owners can update own garage') THEN
        CREATE POLICY "Owners can update own garage" ON public.garages FOR UPDATE USING (auth.uid() = owner_id);
    END IF;
END $$;

-- 3. GARAGE SERVICES TABLE
CREATE TABLE IF NOT EXISTS public.garage_services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    garage_id UUID NOT NULL REFERENCES public.garages(id) ON DELETE CASCADE,
    service_catalog_id UUID REFERENCES public.service_catalog(id) ON DELETE SET NULL,
    custom_name TEXT,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.garage_services ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'garage_services' AND policyname = 'Anyone can view active garage services') THEN
        CREATE POLICY "Anyone can view active garage services" ON public.garage_services FOR SELECT USING (is_active = true);
    END IF;
END $$;

-- 4. BOOKINGS TABLE (Canonical Service Request / Booking Entity)
CREATE TABLE IF NOT EXISTS public.bookings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    vehicle_id UUID NOT NULL REFERENCES public.vehicles(id) ON DELETE CASCADE,
    garage_id UUID NOT NULL REFERENCES public.garages(id) ON DELETE CASCADE,
    service_catalog_id UUID REFERENCES public.service_catalog(id) ON DELETE SET NULL,
    custom_service_type TEXT,
    customer_complaint TEXT NOT NULL,
    preferred_date DATE NOT NULL,
    preferred_time TEXT NOT NULL,
    notes TEXT,
    photos TEXT[] DEFAULT '{}',
    status TEXT NOT NULL DEFAULT 'requested' CHECK (status IN ('requested', 'quoted', 'confirmed', 'rejected', 'rescheduled', 'cancelled', 'checked_in', 'completed')),
    quote_status TEXT NOT NULL DEFAULT 'pending' CHECK (quote_status IN ('pending', 'sent', 'approved', 'rejected', 'revised')),
    cancelled_reason TEXT,
    rejection_reason TEXT,
    rescheduled_at TIMESTAMPTZ,
    checked_in_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'bookings' AND policyname = 'Customer and Garage can view bookings') THEN
        CREATE POLICY "Customer and Garage can view bookings" ON public.bookings 
            FOR SELECT USING (auth.uid() = customer_id OR EXISTS (SELECT 1 FROM garages g WHERE g.id = bookings.garage_id AND (g.owner_id = auth.uid() OR g.is_demo = true)));
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'bookings' AND policyname = 'Customer can insert bookings') THEN
        CREATE POLICY "Customer can insert bookings" ON public.bookings 
            FOR INSERT WITH CHECK (auth.uid() = customer_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'bookings' AND policyname = 'Customer and Garage can update bookings') THEN
        CREATE POLICY "Customer and Garage can update bookings" ON public.bookings 
            FOR UPDATE USING (auth.uid() = customer_id OR EXISTS (SELECT 1 FROM garages g WHERE g.id = bookings.garage_id AND (g.owner_id = auth.uid() OR g.is_demo = true)));
    END IF;
END $$;

-- 5. JOB ESTIMATES TABLE (Garage Quotes)
CREATE TABLE IF NOT EXISTS public.job_estimates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id UUID NOT NULL REFERENCES public.bookings(id) ON DELETE CASCADE,
    garage_id UUID NOT NULL REFERENCES public.garages(id) ON DELETE CASCADE,
    version INT NOT NULL DEFAULT 1,
    status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'sent', 'approved', 'rejected', 'revised')),
    subtotal NUMERIC NOT NULL DEFAULT 0,
    tax_total NUMERIC NOT NULL DEFAULT 0,
    total NUMERIC NOT NULL DEFAULT 0,
    estimated_duration TEXT,
    earliest_date DATE,
    notes TEXT,
    sent_at TIMESTAMPTZ,
    approved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.job_estimates ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'job_estimates' AND policyname = 'Users can view estimates') THEN
        CREATE POLICY "Users can view estimates" ON public.job_estimates 
            FOR SELECT USING (EXISTS (SELECT 1 FROM bookings b WHERE b.id = job_estimates.booking_id AND (b.customer_id = auth.uid() OR EXISTS (SELECT 1 FROM garages g WHERE g.id = b.garage_id AND (g.owner_id = auth.uid() OR g.is_demo = true)))));
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'job_estimates' AND policyname = 'Garage can manage estimates') THEN
        CREATE POLICY "Garage can manage estimates" ON public.job_estimates 
            FOR ALL USING (EXISTS (SELECT 1 FROM garages g WHERE g.id = job_estimates.garage_id AND (g.owner_id = auth.uid() OR g.is_demo = true)));
    END IF;
END $$;

-- 6. ESTIMATE ITEMS TABLE (Itemized Quote Lines)
CREATE TABLE IF NOT EXISTS public.estimate_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    estimate_id UUID NOT NULL REFERENCES public.job_estimates(id) ON DELETE CASCADE,
    item_type TEXT NOT NULL CHECK (item_type IN ('service', 'part', 'labour', 'other')),
    name TEXT NOT NULL,
    description TEXT,
    quantity NUMERIC NOT NULL DEFAULT 1,
    unit_price NUMERIC NOT NULL DEFAULT 0,
    tax_rate NUMERIC NOT NULL DEFAULT 0.18,
    line_total NUMERIC NOT NULL DEFAULT 0,
    is_optional BOOLEAN NOT NULL DEFAULT false,
    customer_decision TEXT DEFAULT 'pending' CHECK (customer_decision IN ('approved', 'rejected', 'pending')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.estimate_items ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'estimate_items' AND policyname = 'Users can view estimate items') THEN
        CREATE POLICY "Users can view estimate items" ON public.estimate_items 
            FOR SELECT USING (EXISTS (SELECT 1 FROM job_estimates e JOIN bookings b ON b.id = e.booking_id WHERE e.id = estimate_items.estimate_id AND (b.customer_id = auth.uid() OR EXISTS (SELECT 1 FROM garages g WHERE g.id = b.garage_id AND (g.owner_id = auth.uid() OR g.is_demo = true)))));
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'estimate_items' AND policyname = 'Garage can manage estimate items') THEN
        CREATE POLICY "Garage can manage estimate items" ON public.estimate_items 
            FOR ALL USING (EXISTS (SELECT 1 FROM job_estimates e JOIN garages g ON g.id = e.garage_id WHERE e.id = estimate_items.estimate_id AND (g.owner_id = auth.uid() OR g.is_demo = true)));
    END IF;
END $$;

-- 7. NOTIFICATIONS TABLE
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    type TEXT NOT NULL,
    booking_id UUID REFERENCES public.bookings(id) ON DELETE SET NULL,
    is_read BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'notifications' AND policyname = 'Users can view own notifications') THEN
        CREATE POLICY "Users can view own notifications" ON public.notifications FOR SELECT USING (auth.uid() = user_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'notifications' AND policyname = 'Authenticated can insert notifications') THEN
        CREATE POLICY "Authenticated can insert notifications" ON public.notifications FOR INSERT WITH CHECK (auth.role() = 'authenticated');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'notifications' AND policyname = 'Users can update own notifications') THEN
        CREATE POLICY "Users can update own notifications" ON public.notifications FOR UPDATE USING (auth.uid() = user_id);
    END IF;
END $$;

