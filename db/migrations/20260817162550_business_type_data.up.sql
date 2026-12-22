CREATE EXTENSION IF NOT EXISTS "pgcrypto";

INSERT INTO business_types (
    id,
    label_lang,
    group_name_lang
) VALUES

-- =============================================================================
-- 1. F&B (FOOD & BEVERAGES) — 9 TYPES
-- =============================================================================
(
    gen_random_uuid(),
    '{"en": "Full-Service Restaurant", "id": "Restoran Layanan Penuh"}'::jsonb,
    '{"en": "F&B (Food & Beverages)", "id": "Makanan & Minuman"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Coffee Shop & Cafe", "id": "Kedai Kopi & Kafe"}'::jsonb,
    '{"en": "F&B (Food & Beverages)", "id": "Makanan & Minuman"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Bakery & Pastry Shop", "id": "Toko Roti & Kue"}'::jsonb,
    '{"en": "F&B (Food & Beverages)", "id": "Makanan & Minuman"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Quick-Service / Fast Food", "id": "Makanan Cepat Saji"}'::jsonb,
    '{"en": "F&B (Food & Beverages)", "id": "Makanan & Minuman"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Beverage & Snack Kiosk", "id": "Kios Minuman & Makanan Ringan"}'::jsonb,
    '{"en": "F&B (Food & Beverages)", "id": "Makanan & Minuman"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Street Food & Hawker Stall", "id": "Jajanan Kaki Lima & Lapak Kuliner"}'::jsonb,
    '{"en": "F&B (Food & Beverages)", "id": "Makanan & Minuman"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Meat, Poultry & Seafood Retail", "id": "Kios Daging, Unggas & Seafood"}'::jsonb,
    '{"en": "F&B (Food & Beverages)", "id": "Makanan & Minuman"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Food Truck & Mobile Unit", "id": "Food Truck & Unit Keliling"}'::jsonb,
    '{"en": "F&B (Food & Beverages)", "id": "Makanan & Minuman"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Cloud Kitchen & Pre-Order Culinary", "id": "Dapur Komersial & Kuliner Pre-Order"}'::jsonb,
    '{"en": "F&B (Food & Beverages)", "id": "Makanan & Minuman"}'::jsonb
),

-- =============================================================================
-- 2. RETAIL & COMMERCE — 8 TYPES
-- =============================================================================
(
    gen_random_uuid(),
    '{"en": "Mini Market & Convenience Store", "id": "Minimarket & Toko Kelontong Modern"}'::jsonb,
    '{"en": "Retail & Commerce", "id": "Ritel & Perdagangan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Fresh Fruits, Vegetables & Spices", "id": "Toko Buah, Sayur & Bumbu Segar"}'::jsonb,
    '{"en": "Retail & Commerce", "id": "Ritel & Perdagangan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Fashion, Apparel & Accessory Boutique", "id": "Batik, Pakaian & Aksesori"}'::jsonb,
    '{"en": "Retail & Commerce", "id": "Ritel & Perdagangan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "General Retail & Hobby Store", "id": "Toko Kelontong Umum & Hobi"}'::jsonb,
    '{"en": "Retail & Commerce", "id": "Ritel & Perdagangan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Gadget, Electronics & Accessories", "id": "Gawai, Elektronik & Aksesori"}'::jsonb,
    '{"en": "Retail & Commerce", "id": "Ritel & Perdagangan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Building Materials, Hardware & Paint Store", "id": "Toko Bahan Bangunan, Perkakas & Cat"}'::jsonb,
    '{"en": "Retail & Commerce", "id": "Ritel & Perdagangan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Pet Shop, Pet Food & Grooming", "id": "Pet Shop, Pakan Hewan & Grooming"}'::jsonb,
    '{"en": "Retail & Commerce", "id": "Ritel & Perdagangan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Agricultural Supplies, Seeds & Gardening", "id": "Toko Pertanian, Bibit & Perlengkapan Kebun"}'::jsonb,
    '{"en": "Retail & Commerce", "id": "Ritel & Perdagangan"}'::jsonb
),

-- =============================================================================
-- 3. HEALTHCARE, BEAUTY & WELLNESS — 4 TYPES
-- =============================================================================
(
    gen_random_uuid(),
    '{"en": "Pharmacy, Drugstore & Medical Supplies", "id": "Apotek, Toko Obat & Alat Kesehatan"}'::jsonb,
    '{"en": "Healthcare, Beauty & Wellness", "id": "Kesehatan, Kecantikan & Perawatan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Medical Clinic, Optical & Wellness Practice", "id": "Klinik Pratama, Optik & Praktik Kesehatan"}'::jsonb,
    '{"en": "Healthcare, Beauty & Wellness", "id": "Kesehatan, Kecantikan & Perawatan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Cosmetics, Skincare & Personal Care", "id": "Kosmetik, Skincare & Perawatan Diri"}'::jsonb,
    '{"en": "Healthcare, Beauty & Wellness", "id": "Kesehatan, Kecantikan & Perawatan"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Beauty Salon, Barbershop & Spa", "id": "Salon Kecantikan, Barbershop & Spa"}'::jsonb,
    '{"en": "Healthcare, Beauty & Wellness", "id": "Kesehatan, Kecantikan & Perawatan"}'::jsonb
),

-- =============================================================================
-- 4. SERVICES & AUTOMOTIVE — 4 TYPES
-- =============================================================================
(
    gen_random_uuid(),
    '{"en": "Service, Repair Shop & Laundry", "id": "Jasa Reparasi, Servis & Laundry"}'::jsonb,
    '{"en": "Services & Automotive", "id": "Jasa & Otomotif"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Automotive Workshop, Spare Parts & Wash", "id": "Bengkel Kendaraan, Suku Cadang & Cuci Steam"}'::jsonb,
    '{"en": "Services & Automotive", "id": "Jasa & Otomotif"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Professional Office & Agency", "id": "Kantor Profesional & Agensi"}'::jsonb,
    '{"en": "Services & Automotive", "id": "Jasa & Otomotif"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Education & Studio Space", "id": "Studio Foto, Seni & Tempat Kursus"}'::jsonb,
    '{"en": "Services & Automotive", "id": "Jasa & Otomotif"}'::jsonb
),

-- =============================================================================
-- 5. CRAFTS, PRODUCTION & WORKSHOP — 3 TYPES
-- =============================================================================
(
    gen_random_uuid(),
    '{"en": "Handicraft, Florist & Custom Hampers", "id": "Kerajinan Tangan, Florist & Hampers"}'::jsonb,
    '{"en": "Crafts, Production & Workshop", "id": "Kerajinan, Produksi & Workshop"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Custom Printing, Merch & Apparel Production", "id": "Percetakan Kilat, Sablon & Konveksi"}'::jsonb,
    '{"en": "Crafts, Production & Workshop", "id": "Kerajinan, Produksi & Workshop"}'::jsonb
),
(
    gen_random_uuid(),
    '{"en": "Light Woodworking, Leather & Artisan Workshop", "id": "Workshop Kayu Ringan, Kulit & Kriya"}'::jsonb,
    '{"en": "Crafts, Production & Workshop", "id": "Kerajinan, Produksi & Workshop"}'::jsonb
);