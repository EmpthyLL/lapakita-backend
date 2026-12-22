CREATE EXTENSION IF NOT EXISTS "pgcrypto";

TRUNCATE TABLE stall_valuation_presets;

INSERT INTO stall_valuation_presets (
    id,
    preset_category,
    preset_key,
    label,
    min_distance_km,
    max_distance_km,
    calculation_mode,
    min_value,
    mid_value,
    max_value,
    applicable_business_type_ids
) VALUES

-- =============================================================================
-- 1. PERMANENCE (3) — Multiplier dasar
-- =============================================================================
(gen_random_uuid(), 'permanence', 'permanent',      'Permanent (Standalone 24/7)', NULL, NULL, 'multiplier', 0.90, 1.00, 1.15, '[]'::jsonb),
(gen_random_uuid(), 'permanence', 'semi-permanent', 'Semi-Permanent (Managed Complex)', NULL, NULL, 'multiplier', 0.65, 0.80, 0.95, '[]'::jsonb),
(gen_random_uuid(), 'permanence', 'temporary',      'Temporary (Pop-Up & Event)', NULL, NULL, 'multiplier', 0.40, 0.55, 0.70, '[]'::jsonb),

-- =============================================================================
-- 2. PROPERTY TYPE (11) — Harga dasar bulanan (Rp) sebelum dikali/ditambah
-- =============================================================================
(gen_random_uuid(), 'property_type', 'shophouse',               'Shophouse / Standalone Store',         NULL, NULL, 'flat', 2500000, 3500000, 5000000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'garage-driveway',         'Garage & Front Yard Space',            NULL, NULL, 'flat', 1000000, 1500000, 2200000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'street-kiosk',            'Standalone Kiosk / Container',         NULL, NULL, 'flat',  800000, 1200000, 1800000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'mall-shop',               'Enclosed Mall Shop',                   NULL, NULL, 'flat', 3000000, 4500000, 7000000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'mall-island',             'Mall Island / Corridor Booth',         NULL, NULL, 'flat', 1500000, 2200000, 3200000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'traditional-market-shop', 'Traditional Market Shop (Kios Pasar)', NULL, NULL, 'flat',  700000, 1100000, 1600000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'open-market-stall',       'Open Market Counter (Los Pasar)',      NULL, NULL, 'flat',  400000,  650000,  950000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'food-court-counter',      'Food Court Counter',                   NULL, NULL, 'flat', 1200000, 1800000, 2600000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'street-vendor-spot',      'Street Vendor Spot (Kakilima)',        NULL, NULL, 'flat',  300000,  500000,  800000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'food-truck-spot',         'Food Truck Parking Spot',              NULL, NULL, 'flat',  600000,  950000, 1400000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'bazaar-booth',            'Pop-Up Event / Bazaar Booth',          NULL, NULL, 'flat',  500000,  850000, 1500000, '[]'::jsonb),

-- =============================================================================
-- 3. PLACEMENT (3) — Multiplier lokasi fisik
-- =============================================================================
(gen_random_uuid(), 'placement', 'indoor',       'Indoor (Fully Enclosed / AC)', NULL, NULL, 'multiplier', 1.05, 1.15, 1.25, '[]'::jsonb),
(gen_random_uuid(), 'placement', 'semi-outdoor', 'Semi-Outdoor (Covered / Canopy)', NULL, NULL, 'multiplier', 0.95, 1.00, 1.08, '[]'::jsonb),
(gen_random_uuid(), 'placement', 'outdoor',      'Outdoor (Open Air / Courtyard)', NULL, NULL, 'multiplier', 0.85, 0.90, 0.98, '[]'::jsonb),

-- =============================================================================
-- 4. INCREMENTAL RATES (Per Unit — Aman untuk > 4 lantai & semua luas m²)
-- =============================================================================
-- Floor Rate: nilai per 1 lantai (misal 2 lantai = 2x, 5 lantai = 5x)
(gen_random_uuid(), 'floor_rate', 'per_floor', 'Incremental Rate per Floor', NULL, NULL, 'per_unit', 350000, 500000, 750000, '[]'::jsonb),
-- Size Rate: nilai per 1 m² luas bangunan/stall
(gen_random_uuid(), 'size_rate',  'per_sqm',   'Incremental Rate per Square Meter (m2)', NULL, NULL, 'per_unit', 35000, 55000, 85000, '[]'::jsonb),

-- =============================================================================
-- 5. FACILITIES (20) — Flat add-on (Rp)
-- =============================================================================
(gen_random_uuid(), 'facility', 'power',            'Standard Power Supply (PLN)',     NULL, NULL, 'flat',  50000,  75000, 100000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'high-power',       'High Power Capacity (>2200W)',    NULL, NULL, 'flat', 100000, 150000, 225000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'water',            'Clean Water Supply',              NULL, NULL, 'flat',  40000,  65000,  95000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'drainage',         'Drainage & Waste Water',          NULL, NULL, 'flat',  35000,  60000,  90000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'grease-trap',      'Grease Trap (F&B)',               NULL, NULL, 'flat',  60000, 100000, 150000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'ventilation',      'Exhaust & Ventilation System',    NULL, NULL, 'flat',  75000, 125000, 190000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'air-conditioner',  'Air Conditioner (AC)',            NULL, NULL, 'flat', 120000, 200000, 300000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'gas-pipeline',     'LPG / Gas Line Access',           NULL, NULL, 'flat',  60000, 100000, 150000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'wifi',             'High-Speed Wi-Fi',                NULL, NULL, 'flat',  50000,  85000, 130000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'seating',          'Customer Seating Area',           NULL, NULL, 'flat',  80000, 150000, 250000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'parking',          'Customer & Staff Parking',        NULL, NULL, 'flat', 100000, 180000, 280000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'toilet',           'Restroom / Shared Toilet',        NULL, NULL, 'flat',  50000,  90000, 140000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'display-case',     'Storefront Window / Display Case',NULL, NULL, 'flat',  75000, 130000, 200000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'storage',          'Private Storage Room',            NULL, NULL, 'flat', 100000, 175000, 275000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'trash-area',       'Daily Waste Disposal Area',       NULL, NULL, 'flat',  25000,  45000,  70000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'cleaning-service', 'Shared Area Cleaning Service',    NULL, NULL, 'flat',  60000, 100000, 160000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'security',         '24/7 Security Guard',             NULL, NULL, 'flat',  80000, 140000, 220000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'cctv',             'CCTV Surveillance',               NULL, NULL, 'flat',  40000,  75000, 120000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'reception',        'Shared Lobby / Reception',        NULL, NULL, 'flat', 120000, 200000, 320000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'tv-display',       'Digital Signage / Display Area',  NULL, NULL, 'flat',  60000, 110000, 175000, '[]'::jsonb),

-- =============================================================================
-- 6. LANDMARKS (12 kategori x 5 rentang jarak = 60 baris)
-- Rentang: [0-1 km], [1-3 km], [3-5 km], [5-10 km], [> 10 km (max NULL)]
-- =============================================================================

-- campus
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (< 1 km)',      0.00,  1.00, 'flat', 300000, 500000, 750000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (1–3 km)',      1.00,  3.00, 'flat', 180000, 300000, 450000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (3–5 km)',      3.00,  5.00, 'flat',  90000, 150000, 240000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (5–10 km)',     5.00, 10.00, 'flat',  30000,  60000, 100000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (> 10 km)',    10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- school
(gen_random_uuid(), 'landmark', 'school', 'School District (< 1 km)',          0.00,  1.00, 'flat', 200000, 350000, 520000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'school', 'School District (1–3 km)',          1.00,  3.00, 'flat', 120000, 200000, 320000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'school', 'School District (3–5 km)',          3.00,  5.00, 'flat',  60000, 100000, 160000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'school', 'School District (5–10 km)',         5.00, 10.00, 'flat',  20000,  40000,  70000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'school', 'School District (> 10 km)',        10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- office
(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (< 1 km)',      0.00,  1.00, 'flat', 350000, 600000, 900000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (1–3 km)',      1.00,  3.00, 'flat', 200000, 350000, 550000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (3–5 km)',      3.00,  5.00, 'flat', 100000, 180000, 280000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (5–10 km)',     5.00, 10.00, 'flat',  35000,  70000, 120000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (> 10 km)',    10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- market
(gen_random_uuid(), 'landmark', 'market', 'Market Area (< 1 km)',              0.00,  1.00, 'flat', 280000, 450000, 700000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'market', 'Market Area (1–3 km)',              1.00,  3.00, 'flat', 160000, 270000, 420000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'market', 'Market Area (3–5 km)',              3.00,  5.00, 'flat',  80000, 130000, 210000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'market', 'Market Area (5–10 km)',             5.00, 10.00, 'flat',  25000,  50000,  90000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'market', 'Market Area (> 10 km)',            10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- residential
(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (< 1 km)',    0.00,  1.00, 'flat', 180000, 300000, 450000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (1–3 km)',    1.00,  3.00, 'flat', 100000, 180000, 280000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (3–5 km)',    3.00,  5.00, 'flat',  50000,  90000, 140000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (5–10 km)',   5.00, 10.00, 'flat',  15000,  35000,  60000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (> 10 km)',  10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- transit-station
(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (< 1 km)',  0.00,  1.00, 'flat', 320000, 550000, 850000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (1–3 km)',  1.00,  3.00, 'flat', 180000, 320000, 500000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (3–5 km)',  3.00,  5.00, 'flat',  90000, 160000, 250000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (5–10 km)', 5.00, 10.00, 'flat',  30000,  60000, 100000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (> 10 km)',10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- transit-bus
(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (< 1 km)',   0.00,  1.00, 'flat', 200000, 340000, 500000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (1–3 km)',   1.00,  3.00, 'flat', 110000, 190000, 290000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (3–5 km)',   3.00,  5.00, 'flat',  55000,  95000, 150000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (5–10 km)',  5.00, 10.00, 'flat',  20000,  35000,  65000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (> 10 km)', 10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- healthcare
(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (< 1 km)',   0.00,  1.00, 'flat', 280000, 480000, 720000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (1–3 km)',   1.00,  3.00, 'flat', 160000, 270000, 410000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (3–5 km)',   3.00,  5.00, 'flat',  80000, 130000, 210000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (5–10 km)',  5.00, 10.00, 'flat',  25000,  50000,  90000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (> 10 km)', 10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- culinary-center
(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (< 1 km)',   0.00,  1.00, 'flat', 300000, 520000, 800000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (1–3 km)',   1.00,  3.00, 'flat', 170000, 300000, 460000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (3–5 km)',   3.00,  5.00, 'flat',  85000, 150000, 230000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (5–10 km)',  5.00, 10.00, 'flat',  30000,  55000,  95000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (> 10 km)', 10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- government
(gen_random_uuid(), 'landmark', 'government', 'Government Office (< 1 km)',    0.00,  1.00, 'flat', 220000, 380000, 580000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'government', 'Government Office (1–3 km)',    1.00,  3.00, 'flat', 120000, 220000, 340000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'government', 'Government Office (3–5 km)',    3.00,  5.00, 'flat',  60000, 110000, 175000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'government', 'Government Office (5–10 km)',   5.00, 10.00, 'flat',  20000,  40000,  75000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'government', 'Government Office (> 10 km)',  10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- gas-station
(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (< 1 km)',    0.00,  1.00, 'flat', 180000, 300000, 450000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (1–3 km)',    1.00,  3.00, 'flat', 100000, 170000, 260000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (3–5 km)',    3.00,  5.00, 'flat',  50000,  85000, 130000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (5–10 km)',   5.00, 10.00, 'flat',  15000,  30000,  55000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (> 10 km)',  10.00,  NULL, 'flat',      0,      0,      0, '[]'::jsonb),

-- airport
(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (< 1 km)',  0.00,  1.00, 'flat', 400000, 680000, 1050000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (1–3 km)',  1.00,  3.00, 'flat', 240000, 400000,  620000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (3–5 km)',  3.00,  5.00, 'flat', 120000, 210000,  330000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (5–10 km)', 5.00, 10.00, 'flat',  40000,  85000,  150000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (> 10 km)',10.00,  NULL, 'flat',      0,      0,       0, '[]'::jsonb);