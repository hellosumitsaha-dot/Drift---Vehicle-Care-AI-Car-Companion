-- ============================================================================
-- DRIFT Demo Garages and Service Catalog Seed
-- ============================================================================

-- Standard Service Catalog
INSERT INTO public.service_catalog (name, slug, icon, sort_order, is_other)
VALUES
    ('General Service', 'general-service', 'build_rounded', 1, false),
    ('Oil & Filter Change', 'oil-filter-change', 'oil_barrel_rounded', 2, false),
    ('Brake Service', 'brake-service', 'disc_full_rounded', 3, false),
    ('Tyre Service', 'tyre-service', 'tire_repair_rounded', 4, false),
    ('Battery Service', 'battery-service', 'battery_charging_full_rounded', 5, false),
    ('AC Service', 'ac-service', 'ac_unit_rounded', 6, false),
    ('Car Wash & Detailing', 'car-wash-detailing', 'local_car_wash_rounded', 7, false),
    ('Denting & Painting', 'denting-painting', 'format_paint_rounded', 8, false),
    ('Suspension & Steering', 'suspension-steering', 'swap_vert_rounded', 9, false),
    ('Clutch & Transmission', 'clutch-transmission', 'settings_suggest_rounded', 10, false),
    ('Electrical & Diagnostics', 'electrical-diagnostics', 'electrical_services_rounded', 11, false),
    ('Other', 'other', 'more_horiz_rounded', 12, true)
ON CONFLICT (slug) DO UPDATE SET
    name = EXCLUDED.name,
    icon = EXCLUDED.icon,
    sort_order = EXCLUDED.sort_order,
    is_other = EXCLUDED.is_other;

-- 6 Demo Garages in Mumbai (Matching Section 6 Specification)
INSERT INTO public.garages (name, slug, address, area, city, state, latitude, longitude, phone_number, status, verification_status, is_demo, rating, total_reviews)
VALUES
    ('Drift Demo Motors', 'drift-demo-motors', 'Hill Road, Near Bandra Station, Bandra West', 'Bandra West', 'Mumbai', 'Maharashtra', 19.0596, 72.8295, '+91 98201 10001', 'active', 'demo', true, 0.0, 0),
    ('Drift Demo Auto Care', 'drift-demo-auto-care', 'Dr. Annie Besant Road, Worli', 'Worli', 'Mumbai', 'Maharashtra', 19.0176, 72.8170, '+91 98201 10002', 'active', 'demo', true, 0.0, 0),
    ('Drift Demo Service Hub', 'drift-demo-service-hub', 'New Link Road, Andheri West', 'Andheri West', 'Mumbai', 'Maharashtra', 19.1364, 72.8296, '+91 98201 10003', 'active', 'demo', true, 0.0, 0),
    ('Drift Demo Garage', 'drift-demo-garage', 'Hiranandani Gardens, Central Avenue, Powai', 'Powai', 'Mumbai', 'Maharashtra', 19.1176, 72.9060, '+91 98201 10004', 'active', 'demo', true, 0.0, 0),
    ('Drift Demo Car Care', 'drift-demo-car-care', 'Senapati Bapat Marg, Lower Parel', 'Lower Parel', 'Mumbai', 'Maharashtra', 19.0075, 72.8302, '+91 98201 10005', 'active', 'demo', true, 0.0, 0),
    ('Drift Demo Auto Works', 'drift-demo-auto-works', 'G Block, Bandra Kurla Complex', 'BKC', 'Mumbai', 'Maharashtra', 19.0650, 72.8670, '+91 98201 10006', 'active', 'demo', true, 0.0, 0)
ON CONFLICT DO NOTHING;

-- Map Services to Demo Garages
INSERT INTO public.garage_services (garage_id, service_catalog_id, is_active)
SELECT g.id, sc.id, true
FROM public.garages g
CROSS JOIN public.service_catalog sc
WHERE g.is_demo = true
  AND (
    (g.slug = 'drift-demo-motors' AND sc.slug IN ('general-service', 'oil-filter-change', 'brake-service')) OR
    (g.slug = 'drift-demo-auto-care' AND sc.slug IN ('ac-service', 'battery-service', 'car-wash-detailing')) OR
    (g.slug = 'drift-demo-service-hub' AND sc.slug IN ('general-service', 'tyre-service', 'suspension-steering')) OR
    (g.slug = 'drift-demo-garage' AND sc.slug IN ('denting-painting', 'electrical-diagnostics')) OR
    (g.slug = 'drift-demo-car-care' AND sc.slug IN ('car-wash-detailing', 'ac-service')) OR
    (g.slug = 'drift-demo-auto-works' AND sc.slug IN ('general-service', 'clutch-transmission', 'brake-service'))
  )
ON CONFLICT DO NOTHING;

