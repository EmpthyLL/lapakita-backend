CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- =============================================================================
-- ENUM DEFINITIONS (Core Types)
-- =============================================================================

CREATE TYPE stall_permanence_type AS ENUM ('permanent', 'semi-permanent', 'temporary');
CREATE TYPE stall_placement_type AS ENUM ('indoor', 'semi-outdoor', 'outdoor');

-- =============================================================================
-- 1. USERS, IDENTITIES, SUBSCRIPTIONS & PAYMENT METHODS
-- =============================================================================

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    default_avatar_url TEXT,
    
    phone_numbers JSONB NOT NULL DEFAULT '[{"dial_code": "+62", "number": "", "is_primary": true, "roles": []}]'::jsonb,
    role_profiles JSONB DEFAULT '{}'::jsonb,
    
    active_role VARCHAR(32) DEFAULT 'venture', -- 'venture', 'owner', 'supplier'
    
    -- Anti-spam & lease commitment tracker (2x gagal bayar dalam 30 hari -> wajib deposit 35%)
    failed_payment_count INT NOT NULL DEFAULT 0,
    last_failed_payment_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    flagged_until TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    
    -- Rating summary per persona
    tenant_rating_avg NUMERIC(3, 2) NOT NULL DEFAULT 0.00,
    tenant_review_count INT NOT NULL DEFAULT 0,
    owner_rating_avg NUMERIC(3, 2) NOT NULL DEFAULT 0.00,
    owner_review_count INT NOT NULL DEFAULT 0,
    supplier_rating_avg NUMERIC(3, 2) NOT NULL DEFAULT 0.00,
    supplier_review_count INT NOT NULL DEFAULT 0,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);

CREATE TABLE user_subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_type VARCHAR(32) NOT NULL CHECK (role_type IN ('venture', 'owner', 'supplier')),
    
    status VARCHAR(32) NOT NULL DEFAULT 'inactive', -- 'active', 'inactive', 'expired'
    plan_source VARCHAR(32) NOT NULL DEFAULT 'single', -- 'single', 'bundle'
    started_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    expires_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    
    last_payment_transaction_id UUID DEFAULT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, role_type)
);

CREATE INDEX idx_user_subscriptions_user_id ON user_subscriptions(user_id);
CREATE INDEX idx_user_subscriptions_status ON user_subscriptions(status, expires_at);

CREATE TABLE user_identity_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    country_code VARCHAR(8) NOT NULL DEFAULT 'ID',
    document_type VARCHAR(32) NOT NULL DEFAULT 'national_id', -- 'national_id', 'passport', 'residence_permit'
    document_label VARCHAR(100) NOT NULL DEFAULT 'KTP',
    full_name_identity VARCHAR(255) NOT NULL,
    document_number VARCHAR(64) NOT NULL,
    document_photo_url TEXT NOT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_user_identity_doc_num ON user_identity_profiles(document_number);
CREATE INDEX idx_user_identity_user_id ON user_identity_profiles(user_id);

CREATE TABLE payment_methods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    method_type VARCHAR(32) NOT NULL DEFAULT 'bank_account', -- 'bank_account', 'e_wallet'
    provider_code VARCHAR(32) NOT NULL,                      -- e.g. 'BCA', 'MANDIRI', 'GOPAY', 'OVO', 'DANA'
    provider_name VARCHAR(128) NOT NULL,
    account_number VARCHAR(64) NOT NULL,
    account_holder_name VARCHAR(255) NOT NULL,
    
    is_primary BOOLEAN DEFAULT FALSE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_payment_methods_user_id ON payment_methods(user_id);

-- =============================================================================
-- 2. BUSINESS TYPES, STALL VALUATION PRESETS, BUSINESSES & FRONTS
-- =============================================================================

CREATE TABLE business_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    label_lang JSONB NOT NULL DEFAULT '{"en": "", "id": ""}'::jsonb,
    group_name_lang JSONB NOT NULL DEFAULT '{"en": "", "id": ""}'::jsonb,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE TABLE stall_valuation_presets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Self-referencing parent: NULL = root/induk valuasi, terisi = tier/range anak dari induk
    parent_id UUID DEFAULT NULL REFERENCES stall_valuation_presets(id) ON DELETE CASCADE,

    preset_category VARCHAR(32) NOT NULL,
    preset_key VARCHAR(64) NOT NULL,
    label VARCHAR(255) NOT NULL,

    -- Konteks jenis lapak
    applicable_permanence_types JSONB NOT NULL DEFAULT '["permanent", "semi-permanent", "temporary"]'::jsonb,

    -- Rentang generik (terutama diisi pada baris anak / tier)
    min_range NUMERIC(10, 2) DEFAULT NULL,
    max_range NUMERIC(10, 2) DEFAULT NULL,
    range_unit VARCHAR(24) DEFAULT NULL, -- 'km', 'floor', 'sqm', 'hours', 'days_per_week', 'days'

    -- Valuasi harga (pada baris anak, nilai bisa mengikuti/override parent_id sesuai kebutuhan)
    calculation_mode VARCHAR(16) NOT NULL DEFAULT 'flat',
    min_value NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    mid_value NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    max_value NUMERIC(15, 2) NOT NULL DEFAULT 0.00,

    applicable_business_type_ids JSONB NOT NULL DEFAULT '[]'::jsonb,

    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_stall_valuation_presets_parent ON stall_valuation_presets (parent_id);
CREATE INDEX idx_stall_valuation_presets_lookup ON stall_valuation_presets (preset_category, preset_key, is_active);
CREATE INDEX idx_stall_valuation_presets_permanence ON stall_valuation_presets USING gin (applicable_permanence_types);
CREATE INDEX idx_stall_valuation_presets_range ON stall_valuation_presets (preset_category, range_unit, min_range, max_range);

CREATE TABLE businesses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    business_type_id UUID NOT NULL REFERENCES business_types(id) ON DELETE RESTRICT,
    name VARCHAR(255) NOT NULL,
    logo_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE INDEX idx_businesses_user_id ON businesses(user_id);
CREATE INDEX idx_businesses_deleted_at ON businesses(deleted_at);

CREATE TABLE business_fronts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    
    platform VARCHAR(64) NOT NULL,
    store_name VARCHAR(255) NOT NULL,
    store_url TEXT DEFAULT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE INDEX idx_business_fronts_business_id ON business_fronts(business_id);
CREATE INDEX idx_business_fronts_deleted_at ON business_fronts(deleted_at);

-- =============================================================================
-- 3. SUPPLIER PROFILES
-- =============================================================================

CREATE TABLE supplier_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    supplier_code VARCHAR(32) UNIQUE NOT NULL,
    company_name VARCHAR(255) NOT NULL,
    description TEXT,
    logo_url TEXT,
    
    supplier_ktp_photo_url TEXT NOT NULL,
    business_document_photo_url TEXT,
    
    is_verified_by_admin BOOLEAN DEFAULT FALSE,
    verified_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    target_business_type_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supplier_profiles_user_id ON supplier_profiles(user_id);
CREATE INDEX idx_supplier_profiles_supplier_code ON supplier_profiles(supplier_code);

-- =============================================================================
-- 4. PHYSICAL STALLS
-- =============================================================================

CREATE TABLE stalls (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    stall_owner_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    thumbnail_url TEXT DEFAULT NULL,
    
    property_type VARCHAR(64) NOT NULL,
    permanence_type stall_permanence_type NOT NULL DEFAULT 'permanent',
    placement stall_placement_type NOT NULL DEFAULT 'indoor',
    
    size_sqm NUMERIC(8, 2) DEFAULT NULL,
    floor_level INT DEFAULT 1,

    city VARCHAR(128) NOT NULL,
    province VARCHAR(128) NOT NULL,
    country_code VARCHAR(8) DEFAULT 'ID',
    latitude NUMERIC(10, 8),
    longitude NUMERIC(11, 8),

    allowed_payment_cycles JSONB NOT NULL DEFAULT '["month"]'::jsonb,
    event_rate NUMERIC(15, 2) DEFAULT NULL,
    monthly_rate NUMERIC(15, 2) DEFAULT NULL,
    quarterly_rate NUMERIC(15, 2) DEFAULT NULL,
    semesterly_rate NUMERIC(15, 2) DEFAULT NULL,
    yearly_rate NUMERIC(15, 2) DEFAULT NULL,
    security_deposit NUMERIC(15, 2) NOT NULL DEFAULT 0.00,

    rating_avg NUMERIC(3, 2) DEFAULT 0.00,
    review_count INT DEFAULT 0,
    is_published BOOLEAN DEFAULT FALSE,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE INDEX idx_stalls_city ON stalls(city);
CREATE INDEX idx_stalls_permanence ON stalls(permanence_type);
CREATE INDEX idx_stalls_property_type ON stalls(property_type);
CREATE INDEX idx_stalls_is_published ON stalls(is_published);
CREATE INDEX idx_stalls_lat_lon ON stalls(latitude, longitude);
CREATE INDEX idx_stalls_deleted_at ON stalls(deleted_at);

CREATE TABLE stall_details (
    stall_id UUID PRIMARY KEY REFERENCES stalls(id) ON DELETE CASCADE,
    description TEXT,
    
    length_meters NUMERIC(6, 2) DEFAULT NULL,
    width_meters NUMERIC(6, 2) DEFAULT NULL,
    electricity_capacity_va INT DEFAULT 1300,

    parent_complex_name VARCHAR(255) DEFAULT NULL,
    operating_hours JSONB DEFAULT NULL,

    -- Khusus bazar/event: hari buka fleksibel (misal: ["fri", "sat", "sun"])
    event_operating_days JSONB DEFAULT NULL,
    event_schedule JSONB DEFAULT NULL,
    slot_info JSONB DEFAULT NULL,

    street_address TEXT NOT NULL,
    suburb VARCHAR(128),
    district VARCHAR(128),
    country VARCHAR(128) NOT NULL DEFAULT 'Indonesia',
    postal_code VARCHAR(16),
    map_url TEXT,
    embedded_map_url TEXT,
    nearby_landmarks JSONB DEFAULT '[]'::jsonb,

    minimum_lease_months INT DEFAULT NULL,
    start_date_options JSONB DEFAULT '[]'::jsonb,
    utility_terms TEXT,

    facility_values JSONB DEFAULT '[]'::jsonb,
    allowed_business_type_ids JSONB DEFAULT '[]'::jsonb,
    house_rules JSONB DEFAULT '[]'::jsonb,
    
    display_media JSONB NOT NULL,
    legal_documents JSONB DEFAULT '[]'::jsonb,
    favorited_by_user_ids JSONB DEFAULT '[]'::jsonb,

    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- =============================================================================
-- 5. LEASE CONTRACTS, REVIEWS (STALL & TENANT), INSPECTIONS & CLAIMS
-- =============================================================================

CREATE TABLE lease_contracts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    stall_id UUID NOT NULL REFERENCES stalls(id),
    tenant_user_id UUID NOT NULL REFERENCES users(id),
    stall_owner_id UUID NOT NULL REFERENCES users(id),
    
    tenant_identity_snapshot JSONB NOT NULL,
    owner_identity_snapshot JSONB NOT NULL,

    selected_period VARCHAR(32) NOT NULL, -- 'event', 'month', 'quarter', 'semester', 'year'
    agreed_rent_rate NUMERIC(15, 2) NOT NULL,
    agreed_security_deposit NUMERIC(15, 2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    billing_cycle VARCHAR(32) NOT NULL,

    tenant_signature JSONB NOT NULL,
    owner_signature JSONB DEFAULT NULL,
    contract_hash_sha256 VARCHAR(64) DEFAULT NULL,

    status VARCHAR(32) NOT NULL DEFAULT 'pending_approval', -- 'pending_approval', 'active', 'completed', 'terminated', 'cancelled'
    
    is_deposit_refunded BOOLEAN DEFAULT FALSE,
    refunded_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_lease_contracts_tenant ON lease_contracts(tenant_user_id);
CREATE INDEX idx_lease_contracts_owner ON lease_contracts(stall_owner_id);
CREATE INDEX idx_lease_contracts_stall ON lease_contracts(stall_id);
CREATE INDEX idx_lease_contracts_status ON lease_contracts(status);

-- Review Venture -> Owner & Stall
CREATE TABLE stall_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    stall_id UUID NOT NULL REFERENCES stalls(id) ON DELETE CASCADE,
    tenant_user_id UUID NOT NULL REFERENCES users(id),
    lease_contract_id UUID REFERENCES lease_contracts(id),
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    criteria_ratings JSONB NOT NULL DEFAULT '{}'::jsonb, -- e.g. {"cleanliness": 5, "facilities": 4, "communication": 5}
    comment TEXT NOT NULL,
    photos JSONB DEFAULT '[]'::jsonb,
    owner_response JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_stall_reviews_stall_id ON stall_reviews(stall_id);

-- Review Owner -> Tenant (saat sewa selesai)
CREATE TABLE tenant_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lease_contract_id UUID UNIQUE NOT NULL REFERENCES lease_contracts(id) ON DELETE CASCADE,
    owner_user_id UUID NOT NULL REFERENCES users(id),
    tenant_user_id UUID NOT NULL REFERENCES users(id),
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    criteria_ratings JSONB NOT NULL DEFAULT '{}'::jsonb, -- e.g. {"cleanliness": 5, "timeliness": 5, "rule_compliance": 4}
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_tenant_reviews_tenant ON tenant_reviews(tenant_user_id);

CREATE TABLE stall_inspections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lease_contract_id UUID NOT NULL REFERENCES lease_contracts(id) ON DELETE CASCADE,
    inspector_role VARCHAR(16) NOT NULL,
    inspection_type VARCHAR(32) NOT NULL,
    notes TEXT,
    photos JSONB NOT NULL DEFAULT '[]'::jsonb,
    checked_items JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_stall_inspections_contract ON stall_inspections(lease_contract_id);

CREATE TABLE damage_claims (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lease_contract_id UUID NOT NULL REFERENCES lease_contracts(id) ON DELETE CASCADE,
    claim_reason TEXT NOT NULL,
    claimed_amount NUMERIC(15, 2) NOT NULL,
    proof_photos JSONB NOT NULL DEFAULT '[]'::jsonb,
    status VARCHAR(32) NOT NULL DEFAULT 'pending',
    tenant_response_notes TEXT DEFAULT NULL,
    resolved_amount NUMERIC(15, 2) DEFAULT NULL,
    resolved_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_damage_claims_contract ON damage_claims(lease_contract_id);
CREATE INDEX idx_damage_claims_status ON damage_claims(status);

CREATE TABLE key_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lease_contract_id UUID NOT NULL REFERENCES lease_contracts(id) ON DELETE CASCADE,
    request_type VARCHAR(32) NOT NULL,
    notes TEXT,
    fee_amount NUMERIC(15, 2) DEFAULT 0.00,
    status VARCHAR(32) NOT NULL DEFAULT 'pending',
    handled_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_key_requests_contract ON key_requests(lease_contract_id);

-- =============================================================================
-- 6. FUND ALLOCATIONS (SPEND-ONLY) & ALLOCATION ALERTS
-- =============================================================================

CREATE TABLE fund_allocations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    business_front_id UUID REFERENCES business_fronts(id) ON DELETE CASCADE,
    
    balance NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    low_balance_threshold NUMERIC(15, 2) NOT NULL DEFAULT 100000.00,
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(business_id, business_front_id)
);

CREATE INDEX idx_fund_allocations_business ON fund_allocations(business_id);

CREATE TABLE pos_staff_accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    pin_code_hash VARCHAR(255) NOT NULL,
    role_name VARCHAR(100) NOT NULL DEFAULT 'Cashier',
    permissions JSONB NOT NULL DEFAULT '[]'::jsonb,
    assigned_front_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_pos_staff_business_id ON pos_staff_accounts(business_id);

CREATE TABLE fund_allocation_histories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fund_allocation_id UUID NOT NULL REFERENCES fund_allocations(id) ON DELETE CASCADE,
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    business_front_id UUID REFERENCES business_fronts(id) ON DELETE SET NULL,
    
    movement_type VARCHAR(32) NOT NULL,
    amount_change NUMERIC(15, 2) NOT NULL,
    real_balance_before NUMERIC(15, 2) NOT NULL,
    real_balance_after NUMERIC(15, 2) NOT NULL,
    
    reference_type VARCHAR(32) DEFAULT NULL,
    reference_id UUID DEFAULT NULL,
    notes TEXT DEFAULT NULL,
    created_by_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    created_by_staff_id UUID REFERENCES pos_staff_accounts(id) ON DELETE SET NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_fund_alloc_histories_alloc ON fund_allocation_histories(fund_allocation_id, created_at DESC);

CREATE TABLE fund_allocation_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fund_allocation_id UUID NOT NULL REFERENCES fund_allocations(id) ON DELETE CASCADE,
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    business_front_id UUID REFERENCES business_fronts(id) ON DELETE SET NULL,
    
    requested_by_staff_id UUID REFERENCES pos_staff_accounts(id) ON DELETE SET NULL,
    requested_amount NUMERIC(15, 2) NOT NULL,
    reason TEXT DEFAULT NULL,
    
    status VARCHAR(32) NOT NULL DEFAULT 'pending',
    reviewed_by_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    reviewed_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_fund_alloc_requests_status ON fund_allocation_requests(business_id, status);

-- =============================================================================
-- 7. POS, MASTER STOCK, FRONT DISTRIBUTION & TRANSFERS
-- =============================================================================

CREATE TABLE pos_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE TABLE pos_stocks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    business_front_id UUID REFERENCES business_fronts(id) ON DELETE CASCADE,
    
    name VARCHAR(255) NOT NULL,
    normalized_name VARCHAR(255) NOT NULL DEFAULT '',
    sku VARCHAR(64),
    unit VARCHAR(32) NOT NULL DEFAULT 'pcs',
    
    current_quantity NUMERIC(15, 3) NOT NULL DEFAULT 0,
    low_stock_threshold NUMERIC(15, 3) NOT NULL DEFAULT 5,
    cost_per_unit NUMERIC(15, 4) NOT NULL DEFAULT 0,
    
    has_shelf_life BOOLEAN NOT NULL DEFAULT FALSE,
    default_shelf_life_days INT DEFAULT NULL,
    shelf_life_alert_days INT NOT NULL DEFAULT 7,
    nearest_shelf_life_end_date DATE DEFAULT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE INDEX idx_pos_stocks_business_id ON pos_stocks(business_id);
CREATE INDEX idx_pos_stocks_front_id ON pos_stocks(business_front_id);
CREATE INDEX idx_pos_stocks_shelf_life ON pos_stocks(business_id, nearest_shelf_life_end_date) WHERE has_shelf_life = TRUE;
CREATE INDEX idx_pos_stocks_norm_trgm ON pos_stocks USING gin (normalized_name gin_trgm_ops);

CREATE TABLE pos_front_stocks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    business_front_id UUID NOT NULL REFERENCES business_fronts(id) ON DELETE CASCADE,
    pos_stock_id UUID NOT NULL REFERENCES pos_stocks(id) ON DELETE CASCADE,
    
    current_quantity NUMERIC(15, 3) NOT NULL DEFAULT 0,
    low_stock_threshold NUMERIC(15, 3) NOT NULL DEFAULT 5,
    is_enabled BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(business_front_id, pos_stock_id)
);

CREATE TABLE pos_stock_transfers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    pos_stock_id UUID NOT NULL REFERENCES pos_stocks(id) ON DELETE CASCADE,
    
    from_front_id UUID REFERENCES business_fronts(id) ON DELETE SET NULL,
    to_front_id UUID REFERENCES business_fronts(id) ON DELETE SET NULL,
    quantity NUMERIC(15, 3) NOT NULL CHECK (quantity > 0),
    
    notes TEXT DEFAULT NULL,
    transferred_by_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    transferred_by_staff_id UUID REFERENCES pos_staff_accounts(id) ON DELETE SET NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE pos_stock_histories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pos_stock_id UUID NOT NULL REFERENCES pos_stocks(id) ON DELETE CASCADE,
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    business_front_id UUID REFERENCES business_fronts(id) ON DELETE SET NULL,
    
    movement_type VARCHAR(32) NOT NULL,
    quantity_change NUMERIC(15, 3) NOT NULL,
    quantity_before NUMERIC(15, 3) NOT NULL,
    quantity_after NUMERIC(15, 3) NOT NULL,
    unit_cost_snapshot NUMERIC(15, 4) DEFAULT NULL,
    
    batch_code VARCHAR(64) DEFAULT NULL,
    shelf_life_end_date DATE DEFAULT NULL,
    
    reference_type VARCHAR(32) DEFAULT NULL,
    reference_id UUID DEFAULT NULL,
    notes TEXT DEFAULT NULL,
    created_by_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_pos_stock_histories_stock_id ON pos_stock_histories(pos_stock_id);
CREATE INDEX idx_pos_stock_histories_business_created ON pos_stock_histories(business_id, created_at DESC);
CREATE INDEX idx_pos_stock_histories_shelf_life ON pos_stock_histories(business_id, shelf_life_end_date) WHERE shelf_life_end_date IS NOT NULL;

CREATE TABLE pos_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    category_id UUID REFERENCES pos_categories(id) ON DELETE SET NULL,
    
    name VARCHAR(255) NOT NULL,
    sku VARCHAR(64),
    item_type VARCHAR(32) NOT NULL DEFAULT 'product',
    
    price NUMERIC(15, 2) NOT NULL,
    discount_price NUMERIC(15, 2) DEFAULT NULL,
    cost_price NUMERIC(15, 2) DEFAULT 0.00,
    
    profit_range_mode VARCHAR(16) NOT NULL DEFAULT 'percent',
    min_profit_value NUMERIC(15, 2) DEFAULT NULL,
    max_profit_value NUMERIC(15, 2) DEFAULT NULL,
    
    is_discount_active BOOLEAN NOT NULL DEFAULT FALSE,
    discount_type VARCHAR(16) DEFAULT NULL,
    discount_value NUMERIC(15, 2) DEFAULT NULL,
    discount_start_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    discount_end_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    discount_min_transaction NUMERIC(15, 2) DEFAULT NULL,
    discount_max_amount NUMERIC(15, 2) DEFAULT NULL,
    
    track_stock BOOLEAN DEFAULT TRUE,
    is_favorite BOOLEAN DEFAULT FALSE,
    is_bestseller BOOLEAN DEFAULT FALSE,
    
    image_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE INDEX idx_pos_items_business_id ON pos_items(business_id);
CREATE INDEX idx_pos_items_active_discount ON pos_items(business_id, is_discount_active, discount_start_at, discount_end_at)
    WHERE is_discount_active = TRUE;

CREATE TABLE pos_item_stocks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pos_item_id UUID NOT NULL REFERENCES pos_items(id) ON DELETE CASCADE,
    pos_stock_id UUID NOT NULL REFERENCES pos_stocks(id) ON DELETE RESTRICT,
    quantity_required NUMERIC(15, 3) NOT NULL DEFAULT 1,
    UNIQUE(pos_item_id, pos_stock_id)
);

CREATE INDEX idx_pos_item_stocks_item_id ON pos_item_stocks(pos_item_id);
CREATE INDEX idx_pos_item_stocks_stock_id ON pos_item_stocks(pos_stock_id);

CREATE TABLE pos_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    business_front_id UUID REFERENCES business_fronts(id) ON DELETE SET NULL,
    staff_id UUID REFERENCES pos_staff_accounts(id) ON DELETE SET NULL,
    
    receipt_number VARCHAR(64) UNIQUE NOT NULL,
    subtotal_amount NUMERIC(15, 2) NOT NULL,
    
    discount_amount NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    discount_type VARCHAR(16) DEFAULT NULL,
    discount_value NUMERIC(15, 2) DEFAULT NULL,
    is_manual_discount BOOLEAN NOT NULL DEFAULT FALSE,
    discount_notes TEXT DEFAULT NULL,
    
    total_amount NUMERIC(15, 2) NOT NULL,
    payment_method VARCHAR(32) NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'completed',
    notes TEXT DEFAULT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_pos_transactions_business_id ON pos_transactions(business_id);
CREATE INDEX idx_pos_transactions_front_id ON pos_transactions(business_front_id);
CREATE INDEX idx_pos_transactions_created_at ON pos_transactions(created_at DESC);

CREATE TABLE pos_transaction_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pos_transaction_id UUID NOT NULL REFERENCES pos_transactions(id) ON DELETE CASCADE,
    pos_item_id UUID REFERENCES pos_items(id) ON DELETE SET NULL,
    
    item_name_snapshot VARCHAR(255) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(15, 2) NOT NULL,
    unit_cost_snapshot NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    
    discount_amount NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    discount_type VARCHAR(16) DEFAULT NULL,
    discount_value NUMERIC(15, 2) DEFAULT NULL,
    
    subtotal NUMERIC(15, 2) NOT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_pos_transaction_items_tx_id ON pos_transaction_items(pos_transaction_id);
CREATE INDEX idx_pos_transaction_items_item_id ON pos_transaction_items(pos_item_id);

-- =============================================================================
-- 8. SUPPLIER B2B MARKETPLACE, LOYALTY RULES, REGULARS, ORDERS & REVIEWS
-- =============================================================================

CREATE TABLE supplier_catalogs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supplier_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    target_business_type_ids JSONB DEFAULT '[]'::jsonb,
    
    name VARCHAR(255) NOT NULL,
    normalized_name VARCHAR(255) NOT NULL DEFAULT '',
    description TEXT,
    unit_type VARCHAR(32) NOT NULL,
    price_per_unit NUMERIC(15, 2) NOT NULL,
    cost_price NUMERIC(15, 2) DEFAULT 0.00,
    moq INT DEFAULT 1,
    tiered_pricing JSONB,
    
    profit_range_mode VARCHAR(16) NOT NULL DEFAULT 'percent',
    min_profit_value NUMERIC(15, 2) DEFAULT NULL,
    max_profit_value NUMERIC(15, 2) DEFAULT NULL,
    
    is_discount_active BOOLEAN NOT NULL DEFAULT FALSE,
    discount_type VARCHAR(16) DEFAULT NULL,
    discount_value NUMERIC(15, 2) DEFAULT NULL,
    discount_start_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    discount_end_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    discount_min_transaction NUMERIC(15, 2) DEFAULT NULL,
    discount_max_amount NUMERIC(15, 2) DEFAULT NULL,
    
    stock_quantity INT NOT NULL DEFAULT 0,
    has_shelf_life BOOLEAN NOT NULL DEFAULT FALSE,
    shelf_life_days INT DEFAULT NULL,
    nearest_shelf_life_end_date DATE DEFAULT NULL,
    
    is_available BOOLEAN DEFAULT TRUE,
    image_url TEXT,
    favorited_by_user_ids JSONB DEFAULT '[]'::jsonb,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE INDEX idx_supplier_catalogs_supplier_user_id ON supplier_catalogs(supplier_user_id);
CREATE INDEX idx_supplier_catalogs_norm_trgm ON supplier_catalogs USING gin (normalized_name gin_trgm_ops);
CREATE INDEX idx_supplier_catalogs_active_discount ON supplier_catalogs(supplier_user_id, is_discount_active, discount_start_at, discount_end_at)
    WHERE is_discount_active = TRUE;

CREATE TABLE supplier_loyalty_rules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supplier_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    supplier_catalog_id UUID REFERENCES supplier_catalogs(id) ON DELETE CASCADE,
    
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    
    min_order_count INT DEFAULT NULL,
    min_total_quantity INT DEFAULT NULL,
    min_total_spend NUMERIC(15, 2) DEFAULT NULL,
    min_profit_contribution NUMERIC(15, 2) DEFAULT NULL,
    min_transaction_amount NUMERIC(15, 2) DEFAULT NULL,
    max_discount_amount NUMERIC(15, 2) DEFAULT NULL,
    
    discount_type VARCHAR(16) NOT NULL DEFAULT 'percent',
    discount_value NUMERIC(15, 2) NOT NULL,
    
    valid_from TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    valid_until TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supplier_loyalty_rules_supplier ON supplier_loyalty_rules(supplier_user_id, is_active);

CREATE TABLE supplier_regulars (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    venture_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    business_id UUID REFERENCES businesses(id) ON DELETE SET NULL,
    supplier_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    has_discount BOOLEAN NOT NULL DEFAULT FALSE,
    discount_type VARCHAR(16) DEFAULT NULL,
    discount_value NUMERIC(15, 2) DEFAULT NULL,
    discount_min_transaction NUMERIC(15, 2) DEFAULT NULL,
    discount_max_amount NUMERIC(15, 2) DEFAULT NULL,
    discount_valid_for_orders INT DEFAULT NULL,
    discount_used_orders INT NOT NULL DEFAULT 0,
    discount_start_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    discount_valid_until TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    discount_notes TEXT DEFAULT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(venture_user_id, supplier_user_id)
);

CREATE INDEX idx_supplier_regulars_venture_user_id ON supplier_regulars(venture_user_id);
CREATE INDEX idx_supplier_regulars_supplier_user_id ON supplier_regulars(supplier_user_id);

CREATE TABLE supplier_stock_histories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supplier_catalog_id UUID NOT NULL REFERENCES supplier_catalogs(id) ON DELETE CASCADE,
    supplier_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    movement_type VARCHAR(32) NOT NULL,
    quantity_change INT NOT NULL,
    quantity_before INT NOT NULL,
    quantity_after INT NOT NULL,
    
    batch_code VARCHAR(64) DEFAULT NULL,
    shelf_life_end_date DATE DEFAULT NULL,
    
    reference_order_id UUID DEFAULT NULL,
    notes TEXT DEFAULT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supplier_stock_histories_catalog ON supplier_stock_histories(supplier_catalog_id);
CREATE INDEX idx_supplier_stock_histories_supplier ON supplier_stock_histories(supplier_user_id, created_at DESC);

CREATE TABLE supplier_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    venture_user_id UUID NOT NULL REFERENCES users(id),
    business_id UUID NOT NULL REFERENCES businesses(id),
    supplier_user_id UUID NOT NULL REFERENCES users(id),
    
    order_number VARCHAR(64) UNIQUE NOT NULL,
    subtotal_amount NUMERIC(15, 2) NOT NULL,
    discount_amount NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    shipping_fee NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    total_amount NUMERIC(15, 2) NOT NULL,
    
    shipping_provider VARCHAR(64),
    courier_company VARCHAR(32),
    courier_type VARCHAR(32),
    tracking_number VARCHAR(128),
    shipping_status VARCHAR(32) DEFAULT 'pending',
    
    status VARCHAR(32) DEFAULT 'pending',
    digital_delivery_note_url TEXT,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
);

CREATE INDEX idx_supplier_orders_venture_user_id ON supplier_orders(venture_user_id);
CREATE INDEX idx_supplier_orders_supplier_user_id ON supplier_orders(supplier_user_id);
CREATE INDEX idx_supplier_orders_tracking ON supplier_orders(tracking_number);

CREATE TABLE supplier_order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supplier_order_id UUID NOT NULL REFERENCES supplier_orders(id) ON DELETE CASCADE,
    supplier_catalog_id UUID REFERENCES supplier_catalogs(id) ON DELETE SET NULL,
    
    item_name_snapshot VARCHAR(255) NOT NULL,
    unit_type_snapshot VARCHAR(32) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(15, 2) NOT NULL,
    discount_amount NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    subtotal NUMERIC(15, 2) NOT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supplier_order_items_order_id ON supplier_order_items(supplier_order_id);
CREATE INDEX idx_supplier_order_items_catalog_id ON supplier_order_items(supplier_catalog_id);

-- Review Venture -> Supplier & Produk setelah order selesai
CREATE TABLE supplier_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supplier_order_id UUID NOT NULL REFERENCES supplier_orders(id) ON DELETE CASCADE,
    supplier_catalog_id UUID REFERENCES supplier_catalogs(id) ON DELETE SET NULL,
    venture_user_id UUID NOT NULL REFERENCES users(id),
    supplier_user_id UUID NOT NULL REFERENCES users(id),
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    criteria_ratings JSONB NOT NULL DEFAULT '{}'::jsonb, -- e.g. {"product_quality": 5, "shipping_speed": 4, "packaging": 5}
    comment TEXT,
    photos JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_supplier_reviews_supplier ON supplier_reviews(supplier_user_id);
CREATE INDEX idx_supplier_reviews_catalog ON supplier_reviews(supplier_catalog_id);

-- =============================================================================
-- 9. NOTIFICATIONS, CMS & PAYMENT TRANSACTIONS
-- =============================================================================

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    
    category VARCHAR(32) NOT NULL DEFAULT 'operational',
    type VARCHAR(64) NOT NULL,
    target_role VARCHAR(32) NOT NULL DEFAULT 'all',
    
    action_url TEXT,
    metadata JSONB DEFAULT '{}'::jsonb,
    
    is_read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_notifications_user_category ON notifications(user_id, category);
CREATE INDEX idx_notifications_target_role ON notifications(user_id, target_role);
CREATE INDEX idx_notifications_unread ON notifications(user_id, is_read);

CREATE TABLE contact_inquiries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    whatsapp VARCHAR(32),
    persona VARCHAR(64) NOT NULL,
    inquiry_type VARCHAR(64) NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(32) DEFAULT 'unread',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE cms_public_faqs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lang VARCHAR(8) NOT NULL DEFAULT 'en',
    sub_topic_title VARCHAR(255) NOT NULL,
    question TEXT NOT NULL,
    answer TEXT NOT NULL,
    role_type VARCHAR(32),
    sort_order INT DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE cms_legal_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    doc_type VARCHAR(32) NOT NULL,
    lang VARCHAR(8) NOT NULL DEFAULT 'en',
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    sections_json JSONB NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(doc_type, lang)
);

CREATE TABLE payment_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payer_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    payee_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    
    lease_contract_id UUID REFERENCES lease_contracts(id) ON DELETE SET NULL,
    supplier_order_id UUID REFERENCES supplier_orders(id) ON DELETE SET NULL,
    
    order_id VARCHAR(64) UNIQUE NOT NULL,
    transaction_category VARCHAR(32) NOT NULL,
    
    gross_amount NUMERIC(15, 2) NOT NULL,
    admin_fee_amount NUMERIC(15, 2) DEFAULT 0.00,
    net_amount NUMERIC(15, 2) NOT NULL,
    
    payment_channel VARCHAR(32),
    payment_status VARCHAR(32) NOT NULL DEFAULT 'pending',
    
    snap_token TEXT,
    snap_redirect_url TEXT,
    gateway_response JSONB DEFAULT '{}'::jsonb,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_payment_transactions_payer ON payment_transactions(payer_user_id);
CREATE INDEX idx_payment_transactions_payee ON payment_transactions(payee_user_id);
CREATE INDEX idx_payment_transactions_order ON payment_transactions(order_id);
CREATE INDEX idx_payment_transactions_category ON payment_transactions(transaction_category);