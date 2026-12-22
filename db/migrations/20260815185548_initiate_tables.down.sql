-- =============================================================================
-- DOWN MIGRATION (Strict Dependency Order)
-- =============================================================================

-- 1. Drop Financial Transactions
DROP TABLE IF EXISTS payment_transactions CASCADE;

-- 2. Drop CMS & Inquiry Tables
DROP TABLE IF EXISTS cms_legal_documents CASCADE;
DROP TABLE IF EXISTS cms_public_faqs CASCADE;
DROP TABLE IF EXISTS contact_inquiries CASCADE;

-- 3. Drop Notifications
DROP TABLE IF EXISTS notifications CASCADE;

-- 4. Drop Supplier B2B Marketplace, Loyalty Rules & Stock Ledger Tables
DROP TABLE IF EXISTS supplier_order_items CASCADE;
DROP TABLE IF EXISTS supplier_orders CASCADE;
DROP TABLE IF EXISTS supplier_stock_histories CASCADE;
DROP TABLE IF EXISTS supplier_loyalty_rules CASCADE;
DROP TABLE IF EXISTS supplier_catalogs CASCADE;
DROP TABLE IF EXISTS supplier_regulars CASCADE;
DROP TABLE IF EXISTS supplier_profiles CASCADE;

-- 5. Drop POS Cashier, Master Stock, Front Distribution & Transfers
DROP TABLE IF EXISTS pos_transaction_items CASCADE;
DROP TABLE IF EXISTS pos_transactions CASCADE;
DROP TABLE IF EXISTS pos_item_stocks CASCADE;
DROP TABLE IF EXISTS pos_items CASCADE;
DROP TABLE IF EXISTS pos_stock_histories CASCADE;
DROP TABLE IF EXISTS pos_stock_transfers CASCADE;
DROP TABLE IF EXISTS pos_front_stocks CASCADE;
DROP TABLE IF EXISTS pos_stocks CASCADE;
DROP TABLE IF EXISTS pos_categories CASCADE;

-- 6. Drop Fund Allocations (Spend-Only) & Staff Accounts
DROP TABLE IF EXISTS fund_allocation_requests CASCADE;
DROP TABLE IF EXISTS fund_allocation_histories CASCADE;
DROP TABLE IF EXISTS fund_allocations CASCADE;
DROP TABLE IF EXISTS pos_staff_accounts CASCADE;

-- 7. Drop Operational, Reviews & Lease Contracts
DROP TABLE IF EXISTS key_requests CASCADE;
DROP TABLE IF EXISTS damage_claims CASCADE;
DROP TABLE IF EXISTS stall_inspections CASCADE;
DROP TABLE IF EXISTS stall_reviews CASCADE;
DROP TABLE IF EXISTS lease_contracts CASCADE;

-- 8. Drop Stalls, Businesses, Fronts, Valuation Presets & Payment Methods
DROP TABLE IF EXISTS business_fronts CASCADE;
DROP TABLE IF EXISTS businesses CASCADE;
DROP TABLE IF EXISTS stall_valuation_presets CASCADE;
DROP TABLE IF EXISTS business_types CASCADE;
DROP TABLE IF EXISTS stalls CASCADE;
DROP TABLE IF EXISTS payment_methods CASCADE;

-- 9. Drop Subscriptions, Identities & Users
DROP TABLE IF EXISTS user_subscriptions CASCADE;
DROP TABLE IF EXISTS user_identity_profiles CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- 10. Drop Custom Enum Types
DROP TYPE IF EXISTS stall_permanence_type CASCADE;
DROP TYPE IF EXISTS stall_placement_type CASCADE;
DROP TYPE IF EXISTS event_operating_days_type CASCADE;
DROP TYPE IF EXISTS attendance_requirement_type CASCADE;
DROP TYPE IF EXISTS cancellation_policy_type CASCADE;