-- =============================================================================
-- SEED DATA (Users, Subscriptions, Identities & Payment Methods)
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. SEED USERS (Tanpa subscription_plan & subscription_expires_at)
INSERT INTO users (
    id, name, email, password_hash, default_avatar_url, phone_numbers, role_profiles, active_role
) VALUES
(
    'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'Rian Hidayat', 'rian.hidayat@example.com',
    '$2y$10$sx24hehVBn7WMmORcfhQW.X/pCE7iW4sBF3pgBuDrZPkM2IZmtrIW',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&h=200&fit=crop',
    '[
        {"label": "Kontak Utama Usaha", "dial_code": "+62", "number": "81122334455", "is_primary": true, "roles": ["owner"]},
        {"label": "WhatsApp Logistik", "dial_code": "+62", "number": "81199887766", "is_primary": false, "roles": ["supplier"]},
        {"label": "Nomor Cadangan", "dial_code": "+62", "number": "81100112233", "is_primary": false, "roles": []}
    ]'::jsonb,
    '{
        "owner": {
            "display_name": "Rian Property Group",
            "avatar_url": "https://images.unsplash.com/photo-1560250097-0b93528c311a?w=200&h=200&fit=crop"
        },
        "supplier": {
            "display_name": "Rian Supply Hub",
            "avatar_url": "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200&h=200&fit=crop"
        }
    }'::jsonb,
    'owner'
),
(
    'b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'Budi Santoso', 'budi.santoso@example.com',
    '$2y$10$sx24hehVBn7WMmORcfhQW.X/pCE7iW4sBF3pgBuDrZPkM2IZmtrIW',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&h=200&fit=crop',
    '[
        {"label": "Nomor Pribadi", "dial_code": "+62", "number": "81234567890", "is_primary": true, "roles": ["owner"]}
    ]'::jsonb,
    '{
        "owner": {
            "display_name": "Budi Commercial Space",
            "avatar_url": ""
        }
    }'::jsonb,
    'owner'
),
(
    'c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'Jakarta Event Management', 'info@jakartaevent.com',
    '$2y$10$sx24hehVBn7WMmORcfhQW.X/pCE7iW4sBF3pgBuDrZPkM2IZmtrIW',
    'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=200&h=200&fit=crop',
    '[
        {"label": "Hotline Event", "dial_code": "+62", "number": "81399887766", "is_primary": true, "roles": ["owner", "venture"]},
        {"label": "Kantor Operasional", "dial_code": "+62", "number": "81311112222", "is_primary": false, "roles": []}
    ]'::jsonb,
    '{
        "owner": {
            "display_name": "Jakarta EO Official",
            "avatar_url": "https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&h=200&fit=crop"
        },
        "venture": {
            "display_name": "Jakarta Food Corner",
            "avatar_url": ""
        }
    }'::jsonb,
    'owner'
),
(
    'd0eebc99-9c0b-4ef8-bb6d-6bb9bd380a44', 'Siti Aminah', 'siti.aminah@example.com',
    '$2y$10$sx24hehVBn7WMmORcfhQW.X/pCE7iW4sBF3pgBuDrZPkM2IZmtrIW',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&h=200&fit=crop',
    '[
        {"label": "Nomor Utama", "dial_code": "+62", "number": "85611223344", "is_primary": true, "roles": []}
    ]'::jsonb,
    '{}'::jsonb,
    'venture'
);

-- 2. SEED USER SUBSCRIPTIONS (Per 3 Role: venture, owner, supplier)
INSERT INTO user_subscriptions (
    user_id, role_type, status, plan_source, started_at, expires_at
) VALUES
-- Rian Hidayat: all_access (1 tahun)
('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'venture',  'active',   'bundle', NOW(), NOW() + INTERVAL '1 year'),
('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'owner',    'active',   'bundle', NOW(), NOW() + INTERVAL '1 year'),
('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'supplier', 'active',   'bundle', NOW(), NOW() + INTERVAL '1 year'),
-- Budi Santoso: single_role owner (1 bulan)
('b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'venture',  'inactive', 'single', NULL,  NULL),
('b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'owner',    'active',   'single', NOW(), NOW() + INTERVAL '1 month'),
('b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'supplier', 'inactive', 'single', NULL,  NULL),
-- Jakarta Event Management: all_access (6 bulan)
('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'venture',  'active',   'bundle', NOW(), NOW() + INTERVAL '6 months'),
('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'owner',    'active',   'bundle', NOW(), NOW() + INTERVAL '6 months'),
('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'supplier', 'active',   'bundle', NOW(), NOW() + INTERVAL '6 months'),
-- Siti Aminah: free (semua inactive)
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380a44', 'venture',  'inactive', 'single', NULL,  NULL),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380a44', 'owner',    'inactive', 'single', NULL,  NULL),
('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380a44', 'supplier', 'inactive', 'single', NULL,  NULL);

-- 3. SEED USER IDENTITY PROFILES (LEGAL DOCUMENTS)
INSERT INTO user_identity_profiles (
    id,
    user_id,
    country_code,
    document_type,
    document_label,
    full_name_identity,
    document_number,
    document_photo_url
)
SELECT
    gen_random_uuid(),
    id,
    'ID',
    'national_id',
    'KTP Utama',
    name,
    '327301' || floor(random() * 8999999999 + 1000000000)::text,
    'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=600&h=400&fit=crop'
FROM users;

-- 4. SEED PAYMENT METHODS (Menggantikan payout_methods)
INSERT INTO payment_methods (
    id,
    user_id,
    method_type,
    provider_code,
    provider_name,
    account_number,
    account_holder_name,
    is_primary
)
SELECT
    gen_random_uuid(),
    id,
    'bank_account',
    'BCA',
    'Bank Central Asia',
    floor(random() * 8999999999 + 1000000000)::text,
    name,
    TRUE
FROM users;