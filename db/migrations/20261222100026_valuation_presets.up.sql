INSERT INTO stall_valuation_presets (
    id,
    preset_category,
    preset_key,
    label,
    applicable_permanence_types,
    min_range,
    max_range,
    range_unit,
    calculation_mode,
    min_value,
    mid_value,
    max_value,
    applicable_business_type_ids
) VALUES

-- =============================================================================
-- 1. PERMANENCE (3) — Induk & Multiplier Dasar
-- =============================================================================
(gen_random_uuid(), 'permanence', 'permanent',      'Permanent (Standalone 24/7)',      '["permanent"]'::jsonb,      NULL, NULL, NULL, 'multiplier', 0.90, 1.00, 1.15, '[]'::jsonb),
(gen_random_uuid(), 'permanence', 'semi-permanent', 'Semi-Permanent (Managed Complex)', '["semi-permanent"]'::jsonb, NULL, NULL, NULL, 'multiplier', 0.65, 0.80, 0.95, '[]'::jsonb),
(gen_random_uuid(), 'permanence', 'temporary',      'Temporary (Pop-Up & Event)',       '["temporary"]'::jsonb,      NULL, NULL, NULL, 'multiplier', 0.40, 0.55, 0.70, '[]'::jsonb),

-- =============================================================================
-- 2. PROPERTY TYPE (11) — Terikat ke permanence induknya
-- =============================================================================
(gen_random_uuid(), 'property_type', 'shophouse',               'Shophouse / Standalone Store',         '["permanent"]'::jsonb,                   NULL, NULL, NULL, 'flat', 2500000, 3500000, 5000000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'garage-driveway',         'Garage & Front Yard Space',            '["permanent"]'::jsonb,                   NULL, NULL, NULL, 'flat', 1000000, 1500000, 2200000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'street-kiosk',            'Standalone Kiosk / Container',         '["permanent", "semi-permanent"]'::jsonb, NULL, NULL, NULL, 'flat',  800000, 1200000, 1800000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'mall-shop',               'Enclosed Mall Shop',                   '["semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat', 3000000, 4500000, 7000000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'mall-island',             'Mall Island / Corridor Booth',         '["semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat', 1500000, 2200000, 3200000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'traditional-market-shop', 'Traditional Market Shop (Kios Pasar)', '["semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat',  700000, 1100000, 1600000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'open-market-stall',       'Open Market Counter (Los Pasar)',      '["semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat',  400000,  650000,  950000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'food-court-counter',      'Food Court Counter',                   '["semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat', 1200000, 1800000, 2600000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'street-vendor-spot',      'Street Vendor Spot (Kakilima)',        '["temporary"]'::jsonb,                   NULL, NULL, NULL, 'flat',  300000,  500000,  800000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'food-truck-spot',         'Food Truck Parking Spot',              '["temporary"]'::jsonb,                   NULL, NULL, NULL, 'flat',  600000,  950000, 1400000, '[]'::jsonb),
(gen_random_uuid(), 'property_type', 'bazaar-booth',            'Pop-Up Event / Bazaar Booth',          '["temporary"]'::jsonb,                   NULL, NULL, NULL, 'flat',  500000,  850000, 1500000, '[]'::jsonb),

-- =============================================================================
-- 3. PLACEMENT (3)
-- =============================================================================
(gen_random_uuid(), 'placement', 'indoor',       'Indoor (Fully Enclosed / AC)',    '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'multiplier', 1.05, 1.15, 1.25, '[]'::jsonb),
(gen_random_uuid(), 'placement', 'semi-outdoor', 'Semi-Outdoor (Covered / Canopy)', '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'multiplier', 0.95, 1.00, 1.08, '[]'::jsonb),
(gen_random_uuid(), 'placement', 'outdoor',      'Outdoor (Open Air / Courtyard)',  '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'multiplier', 0.85, 0.90, 0.98, '[]'::jsonb),

-- =============================================================================
-- 4. VALUASI FISIK (floor_rate & size_rate) — pakai min_range, max_range, range_unit
-- =============================================================================
(gen_random_uuid(), 'floor_rate', 'per_floor', 'Incremental Rate per Floor',           '["permanent"]'::jsonb,                   1.00,  NULL, 'floor', 'per_unit', 350000, 500000, 750000, '[]'::jsonb),
(gen_random_uuid(), 'size_rate',  'per_sqm',   'Incremental Rate per Square Meter m2', '["permanent", "semi-permanent"]'::jsonb, 1.00,  NULL, 'sqm',   'per_unit',  35000,  55000,  85000, '[]'::jsonb),

-- =============================================================================
-- 5. VALUASI OPERASIONAL (Khusus semi-permanent & temporary)
-- =============================================================================
(gen_random_uuid(), 'operating_hour', 'short_under_8h',  'Short Window (< 8 hours/day)',        '["semi-permanent", "temporary"]'::jsonb,  0.00,  8.00, 'hours', 'multiplier', 0.80, 0.85, 0.92, '[]'::jsonb),
(gen_random_uuid(), 'operating_hour', 'standard_8_12h',  'Standard Window (8–12 hours/day)',    '["semi-permanent", "temporary"]'::jsonb,  8.00, 12.00, 'hours', 'multiplier', 0.95, 1.00, 1.05, '[]'::jsonb),
(gen_random_uuid(), 'operating_hour', 'extended_12_16h', 'Extended Window (12–16 hours/day)',   '["semi-permanent", "temporary"]'::jsonb, 12.00, 16.00, 'hours', 'multiplier', 1.05, 1.12, 1.20, '[]'::jsonb),
(gen_random_uuid(), 'operating_hour', '24_hours',        'Open 24 Hours (Full Day)',            '["semi-permanent", "temporary"]'::jsonb, 24.00, 24.00, 'hours', 'multiplier', 1.15, 1.25, 1.38, '[]'::jsonb),
(gen_random_uuid(), 'operating_hour', 'per_hour',        'Incremental Rate per Hour (Non-24h)', '["semi-permanent", "temporary"]'::jsonb,  1.00, 23.00, 'hours', 'per_unit',   0.04, 0.05, 0.06, '[]'::jsonb),

(gen_random_uuid(), 'operating_days', 'per_day_per_week', 'Operating Days Multiplier (per active day/week)', '["semi-permanent", "temporary"]'::jsonb, 1.00, 7.00, 'days_per_week', 'per_unit', 0.12, 0.14, 0.16, '[]'::jsonb),

-- =============================================================================
-- 6. VALUASI DURASI EVENT (Khusus temporary)
-- =============================================================================
(gen_random_uuid(), 'event_duration', '1_to_3_days',          'Short Pop-Up (1–3 days)',                  '["temporary"]'::jsonb,  1.00,  3.00, 'days', 'multiplier', 0.25, 0.35, 0.45, '[]'::jsonb),
(gen_random_uuid(), 'event_duration', '4_to_7_days',          'Weekly Event (4–7 days)',                  '["temporary"]'::jsonb,  4.00,  7.00, 'days', 'multiplier', 0.50, 0.65, 0.80, '[]'::jsonb),
(gen_random_uuid(), 'event_duration', '8_to_14_days',         'Bi-Weekly Event (8–14 days)',              '["temporary"]'::jsonb,  8.00, 14.00, 'days', 'multiplier', 0.80, 1.00, 1.20, '[]'::jsonb),
(gen_random_uuid(), 'event_duration', '15_to_30_days',        'Monthly Event (15–30 days)',               '["temporary"]'::jsonb, 15.00, 30.00, 'days', 'multiplier', 1.25, 1.50, 1.80, '[]'::jsonb),
(gen_random_uuid(), 'event_duration', 'over_30_days_per_day', 'Extra Day Increment (> 30 days, per day)', '["temporary"]'::jsonb, 30.00,  NULL, 'days', 'per_unit',   0.03, 0.04, 0.05, '[]'::jsonb),

-- =============================================================================
-- 7. CYCLE MULTIPLIER
-- =============================================================================
(gen_random_uuid(), 'cycle_multiplier', 'event',    'Event Flat Cycle Multiplier',       '["temporary"]'::jsonb,                   NULL, NULL, NULL, 'multiplier', 1.00,  1.00,  1.00, '[]'::jsonb),
(gen_random_uuid(), 'cycle_multiplier', 'month',    'Monthly Cycle (1x)',                '["permanent", "semi-permanent"]'::jsonb, NULL, NULL, NULL, 'multiplier', 1.00,  1.00,  1.00, '[]'::jsonb),
(gen_random_uuid(), 'cycle_multiplier', 'quarter',  'Quarterly Cycle (3x w/ discount)',  '["permanent", "semi-permanent"]'::jsonb, NULL, NULL, NULL, 'multiplier', 2.80,  2.85,  2.91, '[]'::jsonb),
(gen_random_uuid(), 'cycle_multiplier', 'semester', 'Semesterly Cycle (6x w/ discount)', '["permanent", "semi-permanent"]'::jsonb, NULL, NULL, NULL, 'multiplier', 5.40,  5.58,  5.70, '[]'::jsonb),
(gen_random_uuid(), 'cycle_multiplier', 'year',     'Yearly Cycle (12x w/ discount)',    '["permanent", "semi-permanent"]'::jsonb, NULL, NULL, NULL, 'multiplier', 9.60, 10.56, 11.04, '[]'::jsonb),

-- =============================================================================
-- 8. DEPOSIT RATE
-- =============================================================================
(gen_random_uuid(), 'deposit_rate', 'permanent',      'Security Deposit Ratio (Permanent)',      '["permanent"]'::jsonb,      NULL, NULL, NULL, 'multiplier', 0.50, 0.75, 1.00, '[]'::jsonb),
(gen_random_uuid(), 'deposit_rate', 'semi-permanent', 'Security Deposit Ratio (Semi-Permanent)', '["semi-permanent"]'::jsonb, NULL, NULL, NULL, 'multiplier', 0.30, 0.50, 0.75, '[]'::jsonb),
(gen_random_uuid(), 'deposit_rate', 'temporary',      'Security Deposit Ratio (Temporary)',      '["temporary"]'::jsonb,      NULL, NULL, NULL, 'multiplier', 0.20, 0.30, 0.40, '[]'::jsonb),

-- =============================================================================
-- 9. FACILITIES (20)
-- =============================================================================
(gen_random_uuid(), 'facility', 'power',            'Standard Power Supply (PLN)',     '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat',  50000,  75000, 100000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'high-power',       'High Power Capacity (>2200W)',    '["permanent", "semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat', 100000, 150000, 225000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'water',            'Clean Water Supply',              '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat',  40000,  65000,  95000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'drainage',         'Drainage & Waste Water',          '["permanent", "semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat',  35000,  60000,  90000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'grease-trap',      'Grease Trap (F&B)',               '["permanent", "semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat',  60000, 100000, 150000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'ventilation',      'Exhaust & Ventilation System',    '["permanent", "semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat',  75000, 125000, 190000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'air-conditioner',  'Air Conditioner (AC)',            '["permanent", "semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat', 120000, 200000, 300000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'gas-pipeline',     'LPG / Gas Line Access',           '["permanent", "semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat',  60000, 100000, 150000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'wifi',             'High-Speed Wi-Fi',                '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat',  50000,  85000, 130000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'seating',          'Customer Seating Area',           '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat',  80000, 150000, 250000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'parking',          'Customer & Staff Parking',        '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat', 100000, 180000, 280000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'toilet',           'Restroom / Shared Toilet',        '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat',  50000,  90000, 140000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'display-case',     'Storefront Window / Display Case','["permanent", "semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat',  75000, 130000, 200000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'storage',          'Private Storage Room',            '["permanent", "semi-permanent"]'::jsonb,              NULL, NULL, NULL, 'flat', 100000, 175000, 275000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'trash-area',       'Daily Waste Disposal Area',       '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat',  25000,  45000,  70000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'cleaning-service', 'Shared Area Cleaning Service',    '["semi-permanent", "temporary"]'::jsonb,              NULL, NULL, NULL, 'flat',  60000, 100000, 160000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'security',         '24/7 Security Guard',             '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat',  80000, 140000, 220000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'cctv',             'CCTV Surveillance',               '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat',  40000,  75000, 120000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'reception',        'Shared Lobby / Reception',        '["semi-permanent"]'::jsonb,                           NULL, NULL, NULL, 'flat', 120000, 200000, 320000, '[]'::jsonb),
(gen_random_uuid(), 'facility', 'tv-display',       'Digital Signage / Display Area',  '["permanent", "semi-permanent", "temporary"]'::jsonb, NULL, NULL, NULL, 'flat',  60000, 110000, 175000, '[]'::jsonb),

-- =============================================================================
-- 10. LANDMARKS (12 kategori x 5 rentang jarak = 60 baris)
-- =============================================================================
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (< 1 km)',      '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 300000, 500000, 750000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (1–3 km)',      '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 180000, 300000, 450000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (3–5 km)',      '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  90000, 150000, 240000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (5–10 km)',     '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  30000,  60000, 100000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'campus', 'Campus & University (> 10 km)',     '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'school', 'School District (< 1 km)',          '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 200000, 350000, 520000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'school', 'School District (1–3 km)',          '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 120000, 200000, 320000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'school', 'School District (3–5 km)',          '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  60000, 100000, 160000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'school', 'School District (5–10 km)',         '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  20000,  40000,  70000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'school', 'School District (> 10 km)',         '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (< 1 km)',      '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 350000, 600000, 900000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (1–3 km)',      '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 200000, 350000, 550000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (3–5 km)',      '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat', 100000, 180000, 280000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (5–10 km)',     '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  35000,  70000, 120000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'office', 'Office & Commercial (> 10 km)',     '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'market', 'Market Area (< 1 km)',              '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 280000, 450000, 700000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'market', 'Market Area (1–3 km)',              '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 160000, 270000, 420000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'market', 'Market Area (3–5 km)',              '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  80000, 130000, 210000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'market', 'Market Area (5–10 km)',             '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  25000,  50000,  90000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'market', 'Market Area (> 10 km)',             '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (< 1 km)',    '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 180000, 300000, 450000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (1–3 km)',    '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 100000, 180000, 280000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (3–5 km)',    '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  50000,  90000, 140000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (5–10 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  15000,  35000,  60000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'residential', 'Residential Area (> 10 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (< 1 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 320000, 550000, 850000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (1–3 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 180000, 320000, 500000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (3–5 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  90000, 160000, 250000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (5–10 km)', '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  30000,  60000, 100000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-station', 'Train/MRT/LRT Station (> 10 km)', '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (< 1 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 200000, 340000, 500000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (1–3 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 110000, 190000, 290000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (3–5 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  55000,  95000, 150000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (5–10 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  20000,  35000,  65000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'transit-bus', 'Bus Terminal/Stop (> 10 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (< 1 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 280000, 480000, 720000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (1–3 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 160000, 270000, 410000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (3–5 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  80000, 130000, 210000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (5–10 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  25000,  50000,  90000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'healthcare', 'Hospital & Medical (> 10 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (< 1 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 300000, 520000, 800000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (1–3 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 170000, 300000, 460000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (3–5 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  85000, 150000, 230000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (5–10 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  30000,  55000,  95000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'culinary-center', 'Culinary Center (> 10 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'government', 'Government Office (< 1 km)',    '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 220000, 380000, 580000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'government', 'Government Office (1–3 km)',    '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 120000, 220000, 340000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'government', 'Government Office (3–5 km)',    '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  60000, 110000, 175000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'government', 'Government Office (5–10 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  20000,  40000,  75000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'government', 'Government Office (> 10 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (< 1 km)',    '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 180000, 300000, 450000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (1–3 km)',    '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 100000, 170000, 260000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (3–5 km)',    '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat',  50000,  85000, 130000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (5–10 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  15000,  30000,  55000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'gas-station', 'Gas Station Area (> 10 km)',   '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,      0, '[]'::jsonb),

(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (< 1 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb,  0.00,  1.00, 'km', 'flat', 400000, 680000, 1050000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (1–3 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb,  1.00,  3.00, 'km', 'flat', 240000, 400000,  620000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (3–5 km)',  '["permanent", "semi-permanent", "temporary"]'::jsonb,  3.00,  5.00, 'km', 'flat', 120000, 210000,  330000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (5–10 km)', '["permanent", "semi-permanent", "temporary"]'::jsonb,  5.00, 10.00, 'km', 'flat',  40000,  85000,  150000, '[]'::jsonb),
(gen_random_uuid(), 'landmark', 'airport', 'Airport / Logistics Hub (> 10 km)', '["permanent", "semi-permanent", "temporary"]'::jsonb, 10.00,  NULL, 'km', 'flat',      0,      0,       0, '[]'::jsonb);

-- =============================================================================
-- MAPPING applicable_business_type_ids
-- =============================================================================

-- 1. STRUKTURAL UMUM (berlaku untuk semua business_types)
WITH all_bt AS (
    SELECT COALESCE(jsonb_agg(id), '[]'::jsonb) AS ids
    FROM business_types WHERE deleted_at IS NULL
)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = all_bt.ids
FROM all_bt
WHERE svp.preset_category IN (
    'permanence', 'size_rate', 'operating_days', 'cycle_multiplier', 'deposit_rate'
)
OR (svp.preset_category = 'facility' AND svp.preset_key IN (
    'power', 'water', 'drainage', 'wifi',
    'parking', 'toilet', 'trash-area', 'cleaning-service', 'security', 'cctv'
));

-- 2. FLOOR RATE: hanya untuk bisnis yang lazim butuh ruko / ruang bertingkat
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Mini Market & Convenience Store',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Gadget, Electronics & Accessories', 'Medical Clinic, Optical & Wellness Practice',
        'Beauty Salon, Barbershop & Spa', 'Professional Office & Agency',
        'Education & Studio Space', 'Custom Printing, Merch & Apparel Production'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'floor_rate' AND svp.preset_key = 'per_floor';

-- 3. PLACEMENT: spesifik per kebutuhan ruang
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' NOT IN (
        'Food Truck & Mobile Unit',
        'Street Food & Hawker Stall'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'placement' AND svp.preset_key = 'indoor';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Meat, Poultry & Seafood Retail', 'Fresh Fruits, Vegetables & Spices',
        'Agricultural Supplies, Seeds & Gardening', 'Building Materials, Hardware & Paint Store',
        'Automotive Workshop, Spare Parts & Wash', 'Service, Repair Shop & Laundry',
        'Handicraft, Florist & Custom Hampers', 'Light Woodworking, Leather & Artisan Workshop',
        'Pet Shop, Pet Food & Grooming'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'placement' AND svp.preset_key = 'semi-outdoor';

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
WHERE svp.preset_category = 'placement' AND svp.preset_key = 'outdoor';

-- 4. OPERATING HOUR: per karakteristik jam buka
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Meat, Poultry & Seafood Retail', 'Fresh Fruits, Vegetables & Spices',
        'Street Food & Hawker Stall', 'Beverage & Snack Kiosk', 'Food Truck & Mobile Unit',
        'Bakery & Pastry Shop', 'Handicraft, Florist & Custom Hampers',
        'Custom Printing, Merch & Apparel Production'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = 'short_under_8h';

WITH all_bt AS (
    SELECT COALESCE(jsonb_agg(id), '[]'::jsonb) AS ids
    FROM business_types WHERE deleted_at IS NULL
)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = all_bt.ids
FROM all_bt
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key IN ('standard_8_12h', 'per_hour');

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Full-Service Restaurant', 'Coffee Shop & Cafe', 'Bakery & Pastry Shop',
        'Quick-Service / Fast Food', 'Beverage & Snack Kiosk', 'Street Food & Hawker Stall',
        'Cloud Kitchen & Pre-Order Culinary', 'Mini Market & Convenience Store',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Gadget, Electronics & Accessories', 'Pharmacy, Drugstore & Medical Supplies',
        'Medical Clinic, Optical & Wellness Practice', 'Cosmetics, Skincare & Personal Care',
        'Beauty Salon, Barbershop & Spa', 'Service, Repair Shop & Laundry'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = 'extended_12_16h';

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Quick-Service / Fast Food', 'Coffee Shop & Cafe', 'Street Food & Hawker Stall',
        'Cloud Kitchen & Pre-Order Culinary', 'Mini Market & Convenience Store',
        'Pharmacy, Drugstore & Medical Supplies', 'Medical Clinic, Optical & Wellness Practice',
        'Service, Repair Shop & Laundry', 'Automotive Workshop, Spare Parts & Wash'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'operating_hour' AND svp.preset_key = '24_hours';

-- 5. EVENT DURATION (Khusus temporary)
UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Fashion, Apparel & Accessory Boutique', 'General Retail & Hobby Store',
        'Cosmetics, Skincare & Personal Care', 'Handicraft, Florist & Custom Hampers',
        'Custom Printing, Merch & Apparel Production', 'Fresh Fruits, Vegetables & Spices',
        'Pet Shop, Pet Food & Grooming'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'event_duration' AND svp.preset_key IN ('1_to_3_days', '4_to_7_days');

UPDATE stall_valuation_presets svp
SET applicable_business_type_ids = COALESCE((
    SELECT jsonb_agg(bt.id) FROM business_types bt
    WHERE bt.deleted_at IS NULL AND bt.label_lang->>'en' IN (
        'Coffee Shop & Cafe', 'Bakery & Pastry Shop', 'Quick-Service / Fast Food',
        'Beverage & Snack Kiosk', 'Street Food & Hawker Stall', 'Food Truck & Mobile Unit',
        'Mini Market & Convenience Store', 'Fashion, Apparel & Accessory Boutique',
        'General Retail & Hobby Store', 'Gadget, Electronics & Accessories',
        'Cosmetics, Skincare & Personal Care', 'Handicraft, Florist & Custom Hampers',
        'Custom Printing, Merch & Apparel Production', 'Education & Studio Space'
    )
), '[]'::jsonb)
WHERE svp.preset_category = 'event_duration' AND svp.preset_key IN ('8_to_14_days', '15_to_30_days', 'over_30_days_per_day');

-- 6. PROPERTY TYPE: sesuai kecocokan fisik usaha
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

-- 7. FACILITIES SPESIFIK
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

-- 8. LANDMARKS (pakai max_range / min_range + range_unit = 'km')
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