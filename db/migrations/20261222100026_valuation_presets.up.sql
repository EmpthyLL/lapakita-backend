-- =============================================================================
-- 1. ROOT PERMANENCE (3) — Induk Utama
-- =============================================================================
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
) VALUES
(gen_random_uuid(), NULL, 'permanence', 'permanent',      'Permanent (Standalone 24/7)',      NULL, NULL, NULL, 'multiplier', 0.90, 1.00, 1.15, '[]'::jsonb),
(gen_random_uuid(), NULL, 'permanence', 'semi-permanent', 'Semi-Permanent (Managed Complex)', NULL, NULL, NULL, 'multiplier', 0.65, 0.80, 0.95, '[]'::jsonb),
(gen_random_uuid(), NULL, 'permanence', 'temporary',      'Temporary (Pop-Up & Event)',       NULL, NULL, NULL, 'multiplier', 0.40, 0.55, 0.70, '[]'::jsonb);

-- =============================================================================
-- 2. CHILD LEVEL 1 — PROPERTY TYPE, PLACEMENT, CYCLE, DEPOSIT, RATE INDUK
-- =============================================================================

-- Property Types (mengacu ke permanence induknya)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'property_type', v.key, v.label, NULL, NULL, NULL, 'flat', v.min_v, v.mid_v, v.max_v, '[]'::jsonb
FROM stall_valuation_presets p
JOIN (VALUES
    ('permanent',      'shophouse',               'Shophouse / Standalone Store',         2500000, 3500000, 5000000),
    ('permanent',      'garage-driveway',         'Garage & Front Yard Space',            1000000, 1500000, 2200000),
    ('permanent',      'street-kiosk',            'Standalone Kiosk / Container',          800000, 1200000, 1800000),
    ('semi-permanent', 'mall-shop',               'Enclosed Mall Shop',                   3000000, 4500000, 7000000),
    ('semi-permanent', 'mall-island',             'Mall Island / Corridor Booth',         1500000, 2200000, 3200000),
    ('semi-permanent', 'traditional-market-shop', 'Traditional Market Shop (Kios Pasar)',  700000, 1100000, 1600000),
    ('semi-permanent', 'open-market-stall',       'Open Market Counter (Los Pasar)',       400000,  650000,  950000),
    ('semi-permanent', 'food-court-counter',      'Food Court Counter',                   1200000, 1800000, 2600000),
    ('semi-permanent', 'street-kiosk',            'Standalone Kiosk / Container',          800000, 1200000, 1800000),
    ('temporary',      'street-vendor-spot',      'Street Vendor Spot (Kakilima)',         300000,  500000,  800000),
    ('temporary',      'food-truck-spot',         'Food Truck Parking Spot',               600000,  950000, 1400000),
    ('temporary',      'bazaar-booth',            'Pop-Up Event / Bazaar Booth',           500000,  850000, 1500000)
) AS v(perm_key, key, label, min_v, mid_v, max_v)
  ON p.preset_category = 'permanence' AND p.preset_key = v.perm_key;

-- Placements (diduplikasi per permanence — enclosed / mixed / open-air)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'placement', v.key, v.label, NULL, NULL, NULL, 'multiplier', v.min_v, v.mid_v, v.max_v, '[]'::jsonb
FROM stall_valuation_presets p
CROSS JOIN (VALUES
    ('enclosed', 'Enclosed (Fully Indoor / Walls & Roof)',   1.05, 1.15, 1.25),
    ('mixed',    'Mixed (Indoor + Covered Outdoor / Canopy)', 0.95, 1.00, 1.08),
    ('exposed', 'Exposed (Outdoor / No Permanent Roof)',    0.85, 0.90, 0.98)
) AS v(key, label, min_v, mid_v, max_v)
WHERE p.preset_category = 'permanence';

-- Cycle Multipliers (permanent & semi-permanent: month, quarter, semester, year | temporary: event only)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'cycle_multiplier', v.key, v.label, NULL, NULL, NULL, 'multiplier', v.min_v, v.mid_v, v.max_v, '[]'::jsonb
FROM stall_valuation_presets p
JOIN (VALUES
    ('permanent',      'month',    'Monthly Cycle (1x)',                1.00,  1.00,  1.00),
    ('permanent',      'quarter',  'Quarterly Cycle (3x w/ discount)',  2.80,  2.85,  2.91),
    ('permanent',      'semester', 'Semesterly Cycle (6x w/ discount)', 5.40,  5.58,  5.70),
    ('permanent',      'year',     'Yearly Cycle (12x w/ discount)',    9.60, 10.56, 11.04),
    ('semi-permanent', 'month',    'Monthly Cycle (1x)',                1.00,  1.00,  1.00),
    ('semi-permanent', 'quarter',  'Quarterly Cycle (3x w/ discount)',  2.80,  2.85,  2.91),
    ('semi-permanent', 'semester', 'Semesterly Cycle (6x w/ discount)', 5.40,  5.58,  5.70),
    ('semi-permanent', 'year',     'Yearly Cycle (12x w/ discount)',    9.60, 10.56, 11.04),
    ('temporary',      'event',    'Event Cycle (Flat)',                1.00,  1.00,  1.00)
) AS v(perm_key, key, label, min_v, mid_v, max_v)
  ON p.preset_category = 'permanence' AND p.preset_key = v.perm_key;

-- Deposit Rates (per permanence)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'deposit_rate', p.preset_key, v.label, NULL, NULL, NULL, 'multiplier', v.min_v, v.mid_v, v.max_v, '[]'::jsonb
FROM stall_valuation_presets p
JOIN (VALUES
    ('permanent',      'Security Deposit Ratio (Permanent)',      0.50, 0.75, 1.00),
    ('semi-permanent', 'Security Deposit Ratio (Semi-Permanent)', 0.30, 0.50, 0.75),
    ('temporary',      'Security Deposit Ratio (Temporary)',      0.20, 0.30, 0.40)
) AS v(perm_key, label, min_v, mid_v, max_v)
  ON p.preset_category = 'permanence' AND p.preset_key = v.perm_key;

-- Induk Incremental (temporary operating_hour dibatasi max 14 jam, non-24h)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, v.cat, v.key, v.label, v.min_r, v.max_r, v.unit, 'per_unit', v.min_v, v.mid_v, v.max_v, '[]'::jsonb
FROM stall_valuation_presets p
JOIN (VALUES
    ('permanent',      'floor_rate',     'per_floor',        'Incremental Rate per Floor (Permanent)',                 1.00,  4.00, 'floor',         350000, 500000, 750000),
    ('permanent',      'size_rate',      'per_sqm',          'Incremental Rate per sqm (Permanent)',                   2.00,100.00, 'sqm',            35000,  55000,  85000),
    ('semi-permanent', 'size_rate',      'per_sqm',          'Incremental Rate per sqm (Semi-Permanent)',              2.00, 60.00, 'sqm',            45000,  65000,  95000),
    ('semi-permanent', 'operating_hour', 'per_hour',         'Incremental Rate per Hour (Semi-Permanent)',             1.00, 24.00, 'hours',           0.04,   0.05,   0.06),
    ('semi-permanent', 'operating_days', 'per_day_per_week', 'Operating Days Rate per Day/Week (Semi-Permanent)',      1.00,  7.00, 'days_per_week',   0.12,   0.14,   0.16),
    ('temporary',      'operating_hour', 'per_hour',         'Incremental Rate per Hour (Temporary, Non-24h)',         1.00, 14.00, 'hours',           0.05,   0.06,   0.08),
    ('temporary',      'operating_days', 'per_day_per_week', 'Operating Days Rate per Day/Week (Temporary)',           1.00,  7.00, 'days_per_week',   0.14,   0.16,   0.18),
    ('temporary',      'event_duration', 'per_day_event',    'Event Duration Rate per Day (Temporary)',                1.00, 30.00, 'days',            0.03,   0.04,   0.05)
) AS v(perm_key, cat, key, label, min_r, max_r, unit, min_v, mid_v, max_v)
  ON p.preset_category = 'permanence' AND p.preset_key = v.perm_key;

-- =============================================================================
-- 3. CHILD LEVEL 2 — DISKRET & RANGE (merujuk ke induk incremental)
-- =============================================================================

-- Floor diskret: 1, 2, 3, 4 (sesuai FLOOR_COUNT_RANGE FE)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'floor_rate', 'floor_' || d.n, d.n || ' Floor(s)', d.n, d.n, 'floor', 'inherit', 0, 0, 0, '[]'::jsonb
FROM stall_valuation_presets p
CROSS JOIN generate_series(1, 4) AS d(n)
WHERE p.preset_category = 'floor_rate' AND p.preset_key = 'per_floor';

-- Size Permanent (range lebih besar)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'size_rate', v.key, v.label, v.min_r, v.max_r, 'sqm', 'inherit', 0, 0, 0, '[]'::jsonb
FROM stall_valuation_presets p
JOIN stall_valuation_presets perm ON perm.id = p.parent_id AND perm.preset_key = 'permanent'
CROSS JOIN (VALUES
    ('perm_size_xs', 'Compact (4–15 m²)',     4.00,  15.00),
    ('perm_size_s',  'Small (16–35 m²)',     16.00,  35.00),
    ('perm_size_m',  'Medium (36–70 m²)',    36.00,  70.00),
    ('perm_size_l',  'Large (71–100 m²)',    71.00, 100.00)
) AS v(key, label, min_r, max_r)
WHERE p.preset_category = 'size_rate' AND p.preset_key = 'per_sqm';

-- Size Semi-Permanent (range lebih kecil)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'size_rate', v.key, v.label, v.min_r, v.max_r, 'sqm', 'inherit', 0, 0, 0, '[]'::jsonb
FROM stall_valuation_presets p
JOIN stall_valuation_presets perm ON perm.id = p.parent_id AND perm.preset_key = 'semi-permanent'
CROSS JOIN (VALUES
    ('semi_size_xs', 'Island / Counter (2–6 m²)',   2.00,  6.00),
    ('semi_size_s',  'Small Kiosk (7–15 m²)',       7.00, 15.00),
    ('semi_size_m',  'Medium Stall (16–30 m²)',    16.00, 30.00),
    ('semi_size_l',  'Large Inline (31–60 m²)',    31.00, 60.00)
) AS v(key, label, min_r, max_r)
WHERE p.preset_category = 'size_rate' AND p.preset_key = 'per_sqm';

-- Operating Hour (dibedakan semi-permanent vs temporary)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'operating_hour', v.key, v.label, v.min_r, v.max_r, 'hours', 'inherit', 0, 0, 0, '[]'::jsonb
FROM stall_valuation_presets p
JOIN stall_valuation_presets perm ON perm.id = p.parent_id AND perm.preset_key = 'semi-permanent'
CROSS JOIN (VALUES
    ('semi_hour_short',    'Short (< 8 hours/day)',      1.00,  7.00),
    ('semi_hour_standard', 'Standard (8–12 hours/day)',  8.00, 12.00),
    ('semi_hour_extended', 'Extended (13–16 hours/day)',13.00, 16.00),
    ('semi_hour_24h',      '24 Hours',                  24.00, 24.00)
) AS v(key, label, min_r, max_r)
WHERE p.preset_category = 'operating_hour' AND p.preset_key = 'per_hour';

INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'operating_hour', v.key, v.label, v.min_r, v.max_r, 'hours', 'inherit', 0, 0, 0, '[]'::jsonb
FROM stall_valuation_presets p
JOIN stall_valuation_presets perm ON perm.id = p.parent_id AND perm.preset_key = 'temporary'
CROSS JOIN (VALUES
    ('temp_hour_short',    'Pop-Up Short (3–6 hours/day)',     3.00,  6.00),
    ('temp_hour_standard', 'Event Standard (7–10 hours/day)',  7.00, 10.00),
    ('temp_hour_full',     'Full Day Event (11–14 hours/day)',11.00, 14.00)
) AS v(key, label, min_r, max_r)
WHERE p.preset_category = 'operating_hour' AND p.preset_key = 'per_hour';

-- Operating Days diskret (1..7 per hari)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'operating_days', 'days_' || d.n, d.n || ' day(s)/week', d.n, d.n, 'days_per_week', 'inherit', 0, 0, 0, '[]'::jsonb
FROM stall_valuation_presets p
CROSS JOIN generate_series(1, 7) AS d(n)
WHERE p.preset_category = 'operating_days' AND p.preset_key = 'per_day_per_week';

-- Event Duration diskret (sesuai EVENT_DURATION_PRESETS di FE)
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'event_duration', 'event_days_' || d.n, d.n || ' day(s)', d.n, d.n, 'days', 'inherit', 0, 0, 0, '[]'::jsonb
FROM stall_valuation_presets p
CROSS JOIN (VALUES (1),(2),(3),(5),(7),(14),(30)) AS d(n)
WHERE p.preset_category = 'event_duration' AND p.preset_key = 'per_day_event';

-- =============================================================================
-- 4. FACILITIES (diduplikasi per permanence)
-- =============================================================================
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), p.id, 'facility', v.key, v.label, NULL, NULL, NULL, 'flat', v.min_v, v.mid_v, v.max_v, '[]'::jsonb
FROM stall_valuation_presets p
JOIN (VALUES
    ('permanent',      'power',            'Standard Power Supply (PLN)',      50000,  75000, 100000),
    ('permanent',      'high-power',       'High Power Capacity (>2200W)',    100000, 150000, 225000),
    ('permanent',      'water',            'Clean Water Supply',               40000,  65000,  95000),
    ('permanent',      'drainage',         'Drainage & Waste Water',           35000,  60000,  90000),
    ('permanent',      'grease-trap',      'Grease Trap (F&B)',                60000, 100000, 150000),
    ('permanent',      'ventilation',      'Exhaust & Ventilation System',     75000, 125000, 190000),
    ('permanent',      'air-conditioner',  'Air Conditioner (AC)',            120000, 200000, 300000),
    ('permanent',      'gas-pipeline',     'LPG / Gas Line Access',            60000, 100000, 150000),
    ('permanent',      'wifi',             'High-Speed Wi-Fi',                 50000,  85000, 130000),
    ('permanent',      'seating',          'Customer Seating Area',            80000, 150000, 250000),
    ('permanent',      'parking',          'Customer & Staff Parking',        100000, 180000, 280000),
    ('permanent',      'toilet',           'Restroom / Shared Toilet',         50000,  90000, 140000),
    ('permanent',      'display-case',     'Storefront Window / Display Case', 75000, 130000, 200000),
    ('permanent',      'storage',          'Private Storage Room',            100000, 175000, 275000),
    ('permanent',      'trash-area',       'Daily Waste Disposal Area',        25000,  45000,  70000),
    ('permanent',      'security',         '24/7 Security Guard',              80000, 140000, 220000),
    ('permanent',      'cctv',             'CCTV Surveillance',                40000,  75000, 120000),
    ('permanent',      'tv-display',       'Digital Signage / Display Area',   60000, 110000, 175000),

    ('semi-permanent', 'power',            'Standard Power Supply (PLN)',      50000,  75000, 100000),
    ('semi-permanent', 'high-power',       'High Power Capacity (>2200W)',    100000, 150000, 225000),
    ('semi-permanent', 'water',            'Clean Water Supply',               40000,  65000,  95000),
    ('semi-permanent', 'drainage',         'Drainage & Waste Water',           35000,  60000,  90000),
    ('semi-permanent', 'grease-trap',      'Grease Trap (F&B)',                60000, 100000, 150000),
    ('semi-permanent', 'ventilation',      'Exhaust & Ventilation System',     75000, 125000, 190000),
    ('semi-permanent', 'air-conditioner',  'Air Conditioner (AC)',            120000, 200000, 300000),
    ('semi-permanent', 'gas-pipeline',     'LPG / Gas Line Access',            60000, 100000, 150000),
    ('semi-permanent', 'wifi',             'High-Speed Wi-Fi',                 50000,  85000, 130000),
    ('semi-permanent', 'seating',          'Customer Seating Area',            80000, 150000, 250000),
    ('semi-permanent', 'parking',          'Customer & Staff Parking',        100000, 180000, 280000),
    ('semi-permanent', 'toilet',           'Restroom / Shared Toilet',         50000,  90000, 140000),
    ('semi-permanent', 'display-case',     'Storefront Window / Display Case', 75000, 130000, 200000),
    ('semi-permanent', 'storage',          'Private Storage Room',            100000, 175000, 275000),
    ('semi-permanent', 'trash-area',       'Daily Waste Disposal Area',        25000,  45000,  70000),
    ('semi-permanent', 'cleaning-service', 'Shared Area Cleaning Service',     60000, 100000, 160000),
    ('semi-permanent', 'security',         '24/7 Security Guard',              80000, 140000, 220000),
    ('semi-permanent', 'cctv',             'CCTV Surveillance',                40000,  75000, 120000),
    ('semi-permanent', 'reception',        'Shared Lobby / Reception',        120000, 200000, 320000),
    ('semi-permanent', 'tv-display',       'Digital Signage / Display Area',   60000, 110000, 175000),

    ('temporary',      'power',            'Standard Power Supply (PLN)',      50000,  75000, 100000),
    ('temporary',      'high-power',       'High Power Capacity (>2200W)',    100000, 150000, 225000),
    ('temporary',      'water',            'Clean Water Supply',               40000,  65000,  95000),
    ('temporary',      'drainage',         'Drainage & Waste Water',           35000,  60000,  90000),
    ('temporary',      'wifi',             'High-Speed Wi-Fi',                 50000,  85000, 130000),
    ('temporary',      'seating',          'Customer Seating Area',            80000, 150000, 250000),
    ('temporary',      'parking',          'Customer & Staff Parking',        100000, 180000, 280000),
    ('temporary',      'toilet',           'Restroom / Shared Toilet',         50000,  90000, 140000),
    ('temporary',      'trash-area',       'Daily Waste Disposal Area',        25000,  45000,  70000),
    ('temporary',      'cleaning-service', 'Shared Area Cleaning Service',     60000, 100000, 160000),
    ('temporary',      'security',         '24/7 Security Guard',              80000, 140000, 220000)
) AS v(perm_key, key, label, min_v, mid_v, max_v)
  ON p.preset_category = 'permanence' AND p.preset_key = v.perm_key;

-- =============================================================================
-- 5. LANDMARKS (12 kategori x 5 rentang jarak)
-- =============================================================================
INSERT INTO stall_valuation_presets (
    id, parent_id, preset_category, preset_key, label,
    min_range, max_range, range_unit,
    calculation_mode, min_value, mid_value, max_value, applicable_business_type_ids
)
SELECT gen_random_uuid(), NULL, 'landmark', v.key, v.label || ' (' || r.lbl || ')',
       r.min_r, r.max_r, 'km', 'flat',
       ROUND(v.base_min * r.mult), ROUND(v.base_mid * r.mult), ROUND(v.base_max * r.mult),
       '[]'::jsonb
FROM (VALUES
    ('campus',          'Campus & University',    300000, 500000,  750000),
    ('school',          'School District',        200000, 350000,  520000),
    ('office',          'Office & Commercial',    350000, 600000,  900000),
    ('market',          'Market Area',            280000, 450000,  700000),
    ('residential',     'Residential Area',       180000, 300000,  450000),
    ('transit-station', 'Train/MRT/LRT Station',  320000, 550000,  850000),
    ('transit-bus',     'Bus Terminal/Stop',      200000, 340000,  500000),
    ('healthcare',      'Hospital & Medical',     280000, 480000,  720000),
    ('culinary-center', 'Culinary Center',        300000, 520000,  800000),
    ('government',      'Government Office',      220000, 380000,  580000),
    ('gas-station',     'Gas Station Area',       180000, 300000,  450000),
    ('airport',         'Airport / Logistics Hub',400000, 680000, 1050000)
) AS v(key, label, base_min, base_mid, base_max)
CROSS JOIN (VALUES
    ('< 1 km',   0.00,  1.00, 1.00),
    ('1–3 km',   1.00,  3.00, 0.60),
    ('3–5 km',   3.00,  5.00, 0.30),
    ('5–10 km',  5.00, 10.00, 0.12),
    ('> 10 km', 10.00,  NULL, 0.00)
) AS r(lbl, min_r, max_r, mult);

-- =============================================================================
-- 6A. FLOOR (diskret 1, 2, 3, 4) — KHUSUS PERMANENT
-- Aturan: 1 row = exact (mis. 1 lantai saja), 2 row = min & max (mis. 1–2, 1–3)
-- =============================================================================

UPDATE stall_valuation_presets
SET applicable_business_type_ids = '[]'::jsonb
WHERE preset_category IN ('floor_rate', 'operating_days', 'event_duration', 'size_rate', 'operating_hour')
  AND calculation_mode = 'inherit';

-- 1 Lantai saja
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Meat, Poultry & Seafood Retail', 'Fresh Fruits, Vegetables & Spices',
        'Agricultural Supplies, Seeds & Gardening', 'Pharmacy, Drugstore & Medical Supplies',
        'Cosmetics, Skincare & Personal Care', 'Handicraft, Florist & Custom Hampers',
        'Pet Shop, Pet Food & Grooming', 'Service, Repair Shop & Laundry',
        'Automotive Workshop, Spare Parts & Wash', 'Building Materials, Hardware & Paint Store',
        'Cloud Kitchen & Pre-Order Culinary'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'floor_rate' AND svp.preset_key = 'floor_1';

-- Tambahkan floor_1 untuk yang 1–2 lantai & 1–3 lantai
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = (
    SELECT COALESCE(jsonb_agg(DISTINCT val), '[]'::jsonb)
    FROM (
        SELECT jsonb_array_elements(svp.applicable_business_type_ids) AS val
        UNION
        SELECT to_jsonb(bt.id) FROM business_types bt
        WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
            'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
            'Mini Market & Convenience Store', 'Fashion, Apparel & Accessory Boutique',
            'General Retail & Hobby Store', 'Gadget, Electronics & Accessories',
            'Beauty Salon, Barbershop & Spa', 'Custom Printing, Merch & Apparel Production',
            'Light Woodworking, Leather & Artisan Workshop',
            'Full-Service Restaurant', 'Medical Clinic, Optical & Wellness Practice',
            'Professional Office & Agency', 'Education & Studio Space'
        )
    ) t
)
WHERE svp.preset_category = 'floor_rate' AND svp.preset_key = 'floor_1';

-- Max 2 Lantai (1–2 lantai)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Mini Market & Convenience Store', 'Fashion, Apparel & Accessory Boutique',
        'General Retail & Hobby Store', 'Gadget, Electronics & Accessories',
        'Beauty Salon, Barbershop & Spa', 'Custom Printing, Merch & Apparel Production',
        'Light Woodworking, Leather & Artisan Workshop'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'floor_rate' AND svp.preset_key = 'floor_2';

-- Max 3 Lantai (1–3 lantai)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Medical Clinic, Optical & Wellness Practice',
        'Professional Office & Agency', 'Education & Studio Space'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'floor_rate' AND svp.preset_key = 'floor_3';

-- =============================================================================
-- 6B. OPERATING DAYS (diskret 1..7) — SEMI-PERMANENT & TEMPORARY
-- =============================================================================

-- 5–7 hari/minggu
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Beverage & Snack Kiosk', 'Street Food & Hawker Stall',
        'Mini Market & Convenience Store', 'Pharmacy, Drugstore & Medical Supplies',
        'Meat, Poultry & Seafood Retail', 'Fresh Fruits, Vegetables & Spices'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'operating_days' AND svp.preset_key IN ('days_5', 'days_7');

-- 5–6 hari/minggu
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = (
    SELECT COALESCE(jsonb_agg(DISTINCT val), '[]'::jsonb)
    FROM (
        SELECT jsonb_array_elements(svp.applicable_business_type_ids) AS val
        UNION
        SELECT to_jsonb(bt.id) FROM business_types bt
        WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
            'Professional Office & Agency', 'Medical Clinic, Optical & Wellness Practice',
            'Building Materials, Hardware & Paint Store', 'Automotive Workshop, Spare Parts & Wash',
            'Custom Printing, Merch & Apparel Production', 'Light Woodworking, Leather & Artisan Workshop',
            'Agricultural Supplies, Seeds & Gardening'
        )
    ) t
)
WHERE svp.preset_category = 'operating_days' AND svp.preset_key IN ('days_5', 'days_6');

-- 3–7 hari/minggu
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = (
    SELECT COALESCE(jsonb_agg(DISTINCT val), '[]'::jsonb)
    FROM (
        SELECT jsonb_array_elements(svp.applicable_business_type_ids) AS val
        UNION
        SELECT to_jsonb(bt.id) FROM business_types bt
        WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
            'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
            'Gadget, Electronics & Accessories', 'Cosmetics, Skincare & Personal Care',
            'Beauty Salon, Barbershop & Spa', 'Pet Shop, Pet Food & Grooming',
            'Service, Repair Shop & Laundry', 'Education & Studio Space',
            'Cloud Kitchen & Pre-Order Culinary'
        )
    ) t
)
WHERE svp.preset_category = 'operating_days' AND svp.preset_key IN ('days_3', 'days_7');

-- 2–5 hari/minggu
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = (
    SELECT COALESCE(jsonb_agg(DISTINCT val), '[]'::jsonb)
    FROM (
        SELECT jsonb_array_elements(svp.applicable_business_type_ids) AS val
        UNION
        SELECT to_jsonb(bt.id) FROM business_types bt
        WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
            'Food Truck & Mobile Unit', 'Handicraft, Florist & Custom Hampers'
        )
    ) t
)
WHERE svp.preset_category = 'operating_days' AND svp.preset_key IN ('days_2', 'days_5');

-- =============================================================================
-- 6C. EVENT DURATION (diskret 1, 2, 3, 5, 7, 14, 30) — KHUSUS TEMPORARY
-- =============================================================================

-- 1–7 hari
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Food Truck & Mobile Unit', 'Beverage & Snack Kiosk', 'Street Food & Hawker Stall',
        'Fresh Fruits, Vegetables & Spices', 'Handicraft, Florist & Custom Hampers',
        'Meat, Poultry & Seafood Retail'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'event_duration' AND svp.preset_key IN ('event_days_1', 'event_days_7');

-- 2–14 hari
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Cosmetics, Skincare & Personal Care', 'Custom Printing, Merch & Apparel Production',
        'Pet Shop, Pet Food & Grooming'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'event_duration' AND svp.preset_key IN ('event_days_2', 'event_days_14');

-- 3–30 hari (sisanya)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' NOT IN (
        'Food Truck & Mobile Unit', 'Beverage & Snack Kiosk', 'Street Food & Hawker Stall',
        'Fresh Fruits, Vegetables & Spices', 'Handicraft, Florist & Custom Hampers',
        'Meat, Poultry & Seafood Retail',
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Cosmetics, Skincare & Personal Care', 'Custom Printing, Merch & Apparel Production',
        'Pet Shop, Pet Food & Grooming'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'event_duration' AND svp.preset_key IN ('event_days_3', 'event_days_30');

-- =============================================================================
-- 6D. SIZE TIERS (Permanent & Semi-Permanent)
-- =============================================================================

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Fresh Fruits, Vegetables & Spices', 'Handicraft, Florist & Custom Hampers',
        'Cosmetics, Skincare & Personal Care', 'Gadget, Electronics & Accessories'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'size_rate' AND svp.preset_key = 'perm_size_xs';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Cloud Kitchen & Pre-Order Culinary', 'Meat, Poultry & Seafood Retail',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Gadget, Electronics & Accessories', 'Pharmacy, Drugstore & Medical Supplies',
        'Beauty Salon, Barbershop & Spa', 'Service, Repair Shop & Laundry',
        'Pet Shop, Pet Food & Grooming', 'Handicraft, Florist & Custom Hampers',
        'Cosmetics, Skincare & Personal Care', 'Custom Printing, Merch & Apparel Production'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'size_rate' AND svp.preset_key = 'perm_size_s';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Mini Market & Convenience Store',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Medical Clinic, Optical & Wellness Practice', 'Beauty Salon, Barbershop & Spa',
        'Professional Office & Agency', 'Education & Studio Space',
        'Custom Printing, Merch & Apparel Production', 'Light Woodworking, Leather & Artisan Workshop',
        'Agricultural Supplies, Seeds & Gardening', 'Building Materials, Hardware & Paint Store',
        'Automotive Workshop, Spare Parts & Wash'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'size_rate' AND svp.preset_key = 'perm_size_m';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Mini Market & Convenience Store',
        'Building Materials, Hardware & Paint Store', 'Automotive Workshop, Spare Parts & Wash',
        'Medical Clinic, Optical & Wellness Practice', 'Professional Office & Agency',
        'Education & Studio Space', 'Light Woodworking, Leather & Artisan Workshop'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'size_rate' AND svp.preset_key = 'perm_size_l';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall', 'Fresh Fruits, Vegetables & Spices',
        'Meat, Poultry & Seafood Retail', 'Cosmetics, Skincare & Personal Care',
        'Handicraft, Florist & Custom Hampers', 'Gadget, Electronics & Accessories',
        'Bakery & Pastry Shop', 'Coffee Shop & Cafe'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'size_rate' AND svp.preset_key = 'semi_size_xs';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' NOT IN (
        'Building Materials, Hardware & Paint Store', 'Automotive Workshop, Spare Parts & Wash'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'size_rate' AND svp.preset_key = 'semi_size_s';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Mini Market & Convenience Store',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Gadget, Electronics & Accessories', 'Pet Shop, Pet Food & Grooming',
        'Pharmacy, Drugstore & Medical Supplies', 'Medical Clinic, Optical & Wellness Practice',
        'Cosmetics, Skincare & Personal Care', 'Beauty Salon, Barbershop & Spa',
        'Service, Repair Shop & Laundry', 'Education & Studio Space',
        'Professional Office & Agency', 'Agricultural Supplies, Seeds & Gardening'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'size_rate' AND svp.preset_key = 'semi_size_m';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Mini Market & Convenience Store',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Medical Clinic, Optical & Wellness Practice', 'Beauty Salon, Barbershop & Spa',
        'Building Materials, Hardware & Paint Store', 'Automotive Workshop, Spare Parts & Wash',
        'Education & Studio Space', 'Professional Office & Agency'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'size_rate' AND svp.preset_key = 'semi_size_l';

-- =============================================================================
-- 6E. OPERATING HOUR TIERS (Semi-Permanent & Temporary)
-- =============================================================================

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Fresh Fruits, Vegetables & Spices', 'Meat, Poultry & Seafood Retail',
        'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Handicraft, Florist & Custom Hampers'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = 'semi_hour_short';

WITH all_bt AS (
    SELECT COALESCE(jsonb_agg(id), '[]'::jsonb) AS ids
    FROM business_types WHERE deleted_at IS NULL
)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = all_bt.ids
FROM all_bt
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = 'semi_hour_standard';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Beverage & Snack Kiosk', 'Street Food & Hawker Stall',
        'Cloud Kitchen & Pre-Order Culinary', 'Mini Market & Convenience Store',
        'Pharmacy, Drugstore & Medical Supplies', 'Medical Clinic, Optical & Wellness Practice',
        'Service, Repair Shop & Laundry', 'Beauty Salon, Barbershop & Spa',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = 'semi_hour_extended';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Mini Market & Convenience Store', 'Pharmacy, Drugstore & Medical Supplies',
        'Medical Clinic, Optical & Wellness Practice', 'Quick-Service / Fast Food',
        'Coffee Shop & Cafe', 'Cloud Kitchen & Pre-Order Culinary'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = 'semi_hour_24h';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Fresh Fruits, Vegetables & Spices', 'Meat, Poultry & Seafood Retail',
        'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Beverage & Snack Kiosk', 'Handicraft, Florist & Custom Hampers'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = 'temp_hour_short';

WITH all_bt AS (
    SELECT COALESCE(jsonb_agg(id), '[]'::jsonb) AS ids
    FROM business_types WHERE deleted_at IS NULL
)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = all_bt.ids
FROM all_bt
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = 'temp_hour_standard';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Gadget, Electronics & Accessories', 'Cosmetics, Skincare & Personal Care'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = 'temp_hour_full';

-- =============================================================================
-- 6F. PROPERTY TYPE
-- =============================================================================
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Cloud Kitchen & Pre-Order Culinary',
        'Mini Market & Convenience Store', 'Fashion, Apparel & Accessory Boutique',
        'General Retail & Hobby Store', 'Gadget, Electronics & Accessories',
        'Building Materials, Hardware & Paint Store', 'Pet Shop, Pet Food & Grooming',
        'Agricultural Supplies, Seeds & Gardening',
        'Pharmacy, Drugstore & Medical Supplies', 'Medical Clinic, Optical & Wellness Practice',
        'Cosmetics, Skincare & Personal Care', 'Beauty Salon, Barbershop & Spa',
        'Service, Repair Shop & Laundry', 'Automotive Workshop, Spare Parts & Wash',
        'Professional Office & Agency', 'Education & Studio Space',
        'Handicraft, Florist & Custom Hampers', 'Custom Printing, Merch & Apparel Production',
        'Light Woodworking, Leather & Artisan Workshop'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'shophouse';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Beverage & Snack Kiosk', 'Street Food & Hawker Stall',
        'Food Truck & Mobile Unit', 'Cloud Kitchen & Pre-Order Culinary',
        'Service, Repair Shop & Laundry', 'Automotive Workshop, Spare Parts & Wash',
        'Handicraft, Florist & Custom Hampers', 'Light Woodworking, Leather & Artisan Workshop'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'garage-driveway';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall',
        'Fresh Fruits, Vegetables & Spices', 'Gadget, Electronics & Accessories',
        'Handicraft, Florist & Custom Hampers', 'Service, Repair Shop & Laundry'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'street-kiosk';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Mini Market & Convenience Store',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Gadget, Electronics & Accessories', 'Pet Shop, Pet Food & Grooming',
        'Pharmacy, Drugstore & Medical Supplies', 'Medical Clinic, Optical & Wellness Practice',
        'Cosmetics, Skincare & Personal Care', 'Beauty Salon, Barbershop & Spa',
        'Education & Studio Space', 'Handicraft, Florist & Custom Hampers'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'mall-shop';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Beverage & Snack Kiosk',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Gadget, Electronics & Accessories', 'Cosmetics, Skincare & Personal Care',
        'Handicraft, Florist & Custom Hampers'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'mall-island';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Meat, Poultry & Seafood Retail', 'Fresh Fruits, Vegetables & Spices',
        'General Retail & Hobby Store', 'Fashion, Apparel & Accessory Boutique',
        'Building Materials, Hardware & Paint Store', 'Pet Shop, Pet Food & Grooming',
        'Agricultural Supplies, Seeds & Gardening', 'Pharmacy, Drugstore & Medical Supplies',
        'Cosmetics, Skincare & Personal Care', 'Service, Repair Shop & Laundry',
        'Street Food & Hawker Stall', 'Beverage & Snack Kiosk'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'traditional-market-shop';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Meat, Poultry & Seafood Retail', 'Fresh Fruits, Vegetables & Spices',
        'Street Food & Hawker Stall', 'Beverage & Snack Kiosk',
        'General Retail & Hobby Store', 'Agricultural Supplies, Seeds & Gardening'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'open-market-stall';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Beverage & Snack Kiosk', 'Street Food & Hawker Stall'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'food-court-counter';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall',
        'Fresh Fruits, Vegetables & Spices', 'Handicraft, Florist & Custom Hampers'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'street-vendor-spot';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Food Truck & Mobile Unit', 'Coffee Shop & Cafe', 'Beverage & Snack Kiosk',
        'Street Food & Hawker Stall', 'Quick-Service / Fast Food'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'food-truck-spot';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Beverage & Snack Kiosk',
        'Street Food & Hawker Stall', 'Fashion, Apparel & Accessory Boutique',
        'General Retail & Hobby Store', 'Cosmetics, Skincare & Personal Care',
        'Handicraft, Florist & Custom Hampers', 'Custom Printing, Merch & Apparel Production'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'property_type' AND svp.preset_key = 'bazaar-booth';

-- =============================================================================
-- 6G. PLACEMENT — enclosed / mixed / open-air
-- =============================================================================

-- Enclosed (Fully Indoor / Walls & Roof)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Cloud Kitchen & Pre-Order Culinary',
        'Mini Market & Convenience Store', 'Fashion, Apparel & Accessory Boutique',
        'General Retail & Hobby Store', 'Gadget, Electronics & Accessories',
        'Cosmetics, Skincare & Personal Care', 'Pet Shop, Pet Food & Grooming',
        'Pharmacy, Drugstore & Medical Supplies', 'Medical Clinic, Optical & Wellness Practice',
        'Beauty Salon, Barbershop & Spa', 'Professional Office & Agency',
        'Education & Studio Space', 'Service, Repair Shop & Laundry',
        'Custom Printing, Merch & Apparel Production', 'Handicraft, Florist & Custom Hampers'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'placement' AND svp.preset_key = 'enclosed';

-- Mixed (Indoor + Covered Outdoor / Canopy)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Meat, Poultry & Seafood Retail', 'Fresh Fruits, Vegetables & Spices',
        'Agricultural Supplies, Seeds & Gardening', 'Building Materials, Hardware & Paint Store',
        'Automotive Workshop, Spare Parts & Wash', 'Light Woodworking, Leather & Artisan Workshop',
        'Service, Repair Shop & Laundry', 'Pet Shop, Pet Food & Grooming',
        'Handicraft, Florist & Custom Hampers'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'placement' AND svp.preset_key = 'mixed';

-- Open-Air (Outdoor / No Permanent Roof)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Street Food & Hawker Stall', 'Beverage & Snack Kiosk', 'Food Truck & Mobile Unit',
        'Coffee Shop & Cafe', 'Fresh Fruits, Vegetables & Spices',
        'Agricultural Supplies, Seeds & Gardening', 'Handicraft, Florist & Custom Hampers',
        'Automotive Workshop, Spare Parts & Wash'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'placement' AND svp.preset_key = 'open-air';

-- =============================================================================
-- 6H. FACILITIES (Umum & Spesifik)
-- =============================================================================
WITH all_bt AS (
    SELECT COALESCE(jsonb_agg(id), '[]'::jsonb) AS ids
    FROM business_types WHERE deleted_at IS NULL
)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = all_bt.ids
FROM all_bt
WHERE svp.preset_category = 'facility' AND svp.preset_key IN (
    'power', 'water', 'drainage', 'wifi',
    'parking', 'toilet', 'trash-area', 'cleaning-service', 'security', 'cctv'
);

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Mini Market & Convenience Store',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Gadget, Electronics & Accessories', 'Pet Shop, Pet Food & Grooming',
        'Pharmacy, Drugstore & Medical Supplies', 'Medical Clinic, Optical & Wellness Practice',
        'Cosmetics, Skincare & Personal Care', 'Beauty Salon, Barbershop & Spa',
        'Professional Office & Agency', 'Education & Studio Space',
        'Handicraft, Florist & Custom Hampers', 'Custom Printing, Merch & Apparel Production'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'facility' AND svp.preset_key = 'air-conditioner';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND (
        bt.group_name_lang->>'en' = 'F&B (Food & Beverages)'
        OR bt.label_lang->>'en' IN ('Service, Repair Shop & Laundry', 'Light Woodworking, Leather & Artisan Workshop')
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'facility' AND svp.preset_key IN ('grease-trap', 'gas-pipeline', 'ventilation');

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Cloud Kitchen & Pre-Order Culinary',
        'Meat, Poultry & Seafood Retail', 'Mini Market & Convenience Store',
        'Beauty Salon, Barbershop & Spa', 'Service, Repair Shop & Laundry',
        'Automotive Workshop, Spare Parts & Wash', 'Custom Printing, Merch & Apparel Production',
        'Light Woodworking, Leather & Artisan Workshop'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'facility' AND svp.preset_key = 'high-power';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Beverage & Snack Kiosk', 'Street Food & Hawker Stall',
        'Food Truck & Mobile Unit', 'Medical Clinic, Optical & Wellness Practice',
        'Beauty Salon, Barbershop & Spa', 'Education & Studio Space', 'Professional Office & Agency'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'facility' AND svp.preset_key = 'seating';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND (
        bt.group_name_lang->>'en' IN ('Retail & Commerce', 'Healthcare, Beauty & Wellness')
        OR bt.label_lang->>'en' IN ('Bakery & Pastry Shop', 'Coffee Shop & Cafe', 'Handicraft, Florist & Custom Hampers')
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'facility' AND svp.preset_key = 'display-case';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.group_name_lang->>'en' IN (
        'F&B (Food & Beverages)', 'Retail & Commerce', 'Crafts, Production & Workshop', 'Services & Automotive'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'facility' AND svp.preset_key = 'storage';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Quick-Service / Fast Food',
        'Mini Market & Convenience Store', 'Gadget, Electronics & Accessories',
        'Medical Clinic, Optical & Wellness Practice', 'Beauty Salon, Barbershop & Spa',
        'Professional Office & Agency', 'Education & Studio Space'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'facility' AND svp.preset_key IN ('reception', 'tv-display');

-- =============================================================================
-- 6I. CYCLE MULTIPLIER & DEPOSIT RATE (Umum)
-- =============================================================================
WITH all_bt AS (
    SELECT COALESCE(jsonb_agg(id), '[]'::jsonb) AS ids
    FROM business_types WHERE deleted_at IS NULL
)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = all_bt.ids
FROM all_bt
WHERE svp.preset_category IN ('cycle_multiplier', 'deposit_rate');

-- =============================================================================
-- 6J. LANDMARKS (range_unit = 'km')
-- =============================================================================
WITH all_bt AS (
    SELECT COALESCE(jsonb_agg(id), '[]'::jsonb) AS ids
    FROM business_types WHERE deleted_at IS NULL
)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = all_bt.ids
FROM all_bt
WHERE svp.preset_category = 'landmark'
  AND svp.range_unit = 'km'
  AND svp.preset_key IN (
      'office', 'residential', 'transit-station', 'transit-bus',
      'government', 'gas-station', 'airport'
  )
  AND svp.max_range <= 3.00;

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Building Materials, Hardware & Paint Store',
        'Automotive Workshop, Spare Parts & Wash',
        'Medical Clinic, Optical & Wellness Practice',
        'Professional Office & Agency',
        'Education & Studio Space',
        'Custom Printing, Merch & Apparel Production',
        'Light Woodworking, Leather & Artisan Workshop'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'landmark'
  AND svp.range_unit = 'km'
  AND svp.preset_key IN ('office', 'residential', 'transit-station', 'government', 'airport')
  AND svp.min_range >= 3.00
  AND svp.max_range <= 5.00;

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Mini Market & Convenience Store', 'Fashion, Apparel & Accessory Boutique',
        'General Retail & Hobby Store', 'Gadget, Electronics & Accessories',
        'Cosmetics, Skincare & Personal Care', 'Beauty Salon, Barbershop & Spa',
        'Service, Repair Shop & Laundry', 'Education & Studio Space',
        'Custom Printing, Merch & Apparel Production', 'Handicraft, Florist & Custom Hampers'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'landmark'
  AND svp.range_unit = 'km'
  AND svp.preset_key IN ('campus', 'school')
  AND svp.max_range <= 3.00;

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Meat, Poultry & Seafood Retail', 'Fresh Fruits, Vegetables & Spices',
        'Street Food & Hawker Stall', 'Beverage & Snack Kiosk',
        'Mini Market & Convenience Store', 'General Retail & Hobby Store',
        'Fashion, Apparel & Accessory Boutique', 'Building Materials, Hardware & Paint Store',
        'Pet Shop, Pet Food & Grooming', 'Agricultural Supplies, Seeds & Gardening',
        'Pharmacy, Drugstore & Medical Supplies'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'landmark'
  AND svp.range_unit = 'km'
  AND svp.preset_key = 'market'
  AND svp.max_range <= 3.00;

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Pharmacy, Drugstore & Medical Supplies', 'Medical Clinic, Optical & Wellness Practice',
        'Mini Market & Convenience Store', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Beverage & Snack Kiosk', 'Fresh Fruits, Vegetables & Spices',
        'Handicraft, Florist & Custom Hampers'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'landmark'
  AND svp.range_unit = 'km'
  AND svp.preset_key = 'healthcare'
  AND svp.max_range <= 3.00;

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.group_name_lang->>'en' = 'F&B (Food & Beverages)'
), '[]'::jsonb)
WHERE svp.preset_category = 'landmark'
  AND svp.range_unit = 'km'
  AND svp.preset_key = 'culinary-center'
  AND svp.max_range <= 3.00;