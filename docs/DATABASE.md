# Database

All schema objects are defined in `supabase/migrations/20261201000000_initial_schema.sql`. Table privileges for the `authenticated` role are granted explicitly in `20261201000100_explicit_table_grants.sql`, because newer Supabase projects don't grant them by default. Demo data is in `supabase/seed.sql`.

## Entity relationships

```text
auth.users 1─1 profiles
auth.users 1─* business_members *─1 businesses
businesses 1─* categories
businesses 1─* suppliers
businesses 1─* customers
businesses 1─* products ── *─1 categories (nullable)
                        └─ *─1 suppliers  (nullable)
businesses 1─* sales ── *─1 customers (nullable)
sales 1─* sale_items *─1 products
products 1─* inventory_movements ── *─1 sales (nullable, for sale movements)
```

Foreign keys between business-scoped tables are **composite** (`(child_id, business_id) → (id, business_id)`). A product cannot reference another business's category, supplier or customer, and a sale item cannot reference another business's product.

## Tables

All primary keys are `uuid` with `gen_random_uuid()`. Money columns are `numeric(14,2)`.

| Table | Purpose | Notable columns and constraints |
|---|---|---|
| `profiles` | User profile (one row per auth user) | `full_name`, `email`, `phone`. Created by trigger on `auth.users` insert |
| `businesses` | Retail business | `currency_code` (ISO-4217 pattern, default `NGN`), `timezone` (default `Africa/Lagos`), contact fields, `created_by` |
| `business_members` | User ↔ business membership | `role in ('owner','staff')`, `unique (business_id, user_id)` |
| `categories` | Product categories | `unique (business_id, name)`, `archived_at` |
| `suppliers` | Suppliers | contact fields, `notes`, `archived_at` |
| `customers` | Customers | `full_name`, `phone`, `email`, `address`, `archived_at` |
| `products` | Catalogue and stock | `sku` with `unique (business_id, sku)`, optional `barcode`, `cost_price ≥ 0`, `selling_price ≥ 0`, `stock_quantity integer ≥ 0`, `low_stock_threshold ≥ 0`, generated `is_low_stock`, `status in ('active','inactive')`, `image_path`, `archived_at` |
| `sales` | Sale header | `reference` unique per business, `subtotal`, `discount ≤ subtotal`, `total = subtotal − discount`, `amount_received`, `payment_method in ('cash','bank_transfer')` |
| `sale_items` | Sale lines | snapshot of `product_name`, `sku`, `unit_price`, `cost_price`; `quantity > 0`, `line_total` |
| `inventory_movements` | Stock ledger | `movement_type in ('stock_in','stock_out','adjustment','sale')`, `quantity_change ≠ 0`, `quantity_before`/`after ≥ 0` with `after = before + change`, `reason`, optional `sale_id` |

Every business-scoped table has `business_id`, `created_at` and, where rows are edited, `updated_at` (maintained by trigger) and `created_by` (defaults to `auth.uid()`).

### Indexes

Indexes cover membership lookups by user, `business_id` on every business-scoped table, product category/supplier, a partial index on low-stock products, `sales (business_id, created_at desc)`, `sales.customer_id`, `sale_items (sale_id)`/`(product_id)`, and movements by product and by business with time ordering. They are basic and have not been tuned for large datasets (SP-PERF-009).

## Row level security

RLS is enabled on every table. Membership checks use `security definer` helpers in the `private` schema (not exposed through the API):

- `private.is_business_member(business_id)`
- `private.is_business_owner(business_id)`
- `private.can_access_business_folder(text)` for storage paths

| Table | select | insert | update | delete |
|---|---|---|---|---|
| profiles | own row | trigger only | own row | — |
| businesses | members | `create_business()` only | owners | — |
| business_members | members of the same business | `create_business()` only | — | — |
| categories | members | members (`created_by = auth.uid()`) | members | members |
| suppliers, customers | members | members (`created_by = auth.uid()`) | members | — (archive via `archived_at`) |
| products | members | members (`created_by = auth.uid()`) | members, **excluding `stock_quantity`** | — (archive) |
| sales, sale_items, inventory_movements | members | functions only | — | — |

On top of RLS, table and column privileges are granted explicitly and kept minimal:

- `anon` has no table privileges.
- `authenticated` cannot insert into `businesses` or `business_members`, cannot delete products, and can only update an explicit list of product columns (not `stock_quantity`, `business_id` or `created_by`).
- `sales`, `sale_items` and `inventory_movements` are read-only for clients.

## Database functions

| Function | Exposed to | Purpose |
|---|---|---|
| `create_business(p_name, p_currency_code, p_phone, p_email, p_address)` | authenticated | Creates a business and the caller's owner membership. Rejects users who already have a business (v1 rule). |
| `adjust_stock(p_product_id, p_movement_type, p_quantity, p_reason, p_notes)` | authenticated | `stock_in` (+), `stock_out` (−) or `adjustment` (signed). Checks membership, rejects archived products and missing reasons, then calls `apply_stock_change`. |
| `create_sale(p_business_id, p_items, p_payment_method, p_customer_id, p_discount, p_amount_received, p_notes)` | authenticated | Checks membership and delegates to `private.record_sale`. Returns the sale id. |
| `dashboard_summary(p_business_id)` | authenticated | Returns JSON with today's sales (business timezone), total revenue, sales count, product count, inventory value at cost, low/out-of-stock counts and 7-day daily totals. |
| `private.apply_stock_change(...)` | internal | Locks the product row (`for update`), rejects results below zero, updates stock and writes the movement. |
| `private.record_sale(...)` | internal | Validates items, merges duplicate product lines, locks products **in id order** (avoids deadlocks), checks status and stock, computes totals from database prices, validates discount and cash received, inserts the sale and items, and deducts stock with `sale` movements. |
| `private.record_opening_stock()` | trigger | Writes an "Opening stock" movement for products created with stock. |
| `private.handle_new_user()` | trigger | Creates the profile row on sign-up. |
| `private.seed_demo_business(email)` | SQL editor only | Seeds the demo business (from `seed.sql`). |

Domain errors are raised as `CODE: message` (for example `INSUFFICIENT_STOCK: Milo Refill 400g has only 2 pack in stock.`). The app's `ErrorMapper` shows the message part.

## Storage

- Bucket `product-images`, **private**, 5 MB limit, `image/jpeg`, `image/png`, `image/webp`.
- Object path: `<business_id>/<product_id>/<timestamp>.<ext>`.
- Policies on `storage.objects` allow select/insert/update/delete only when the first folder is a business the caller belongs to.
- The app displays images through signed URLs valid for one hour.

## Data consistency guarantees

- **Atomic sales:** sale, items, stock deductions and movements are written in one function call. Any failure (insufficient stock, inactive product, bad discount) rolls back everything.
- **No negative stock:** enforced by `check (stock_quantity >= 0)` and by explicit checks under row locks in `apply_stock_change` and `record_sale`.
- **Ledger integrity:** every stock change after creation goes through `apply_stock_change`, which records `quantity_before`/`after` consistently. Clients cannot update `stock_quantity` directly.
- **Monetary integrity:** `numeric(14,2)` everywhere, with `total = subtotal − discount` and `0 ≤ discount ≤ subtotal` enforced by check constraints.
- **Business isolation:** RLS on every table, composite foreign keys, and membership checks inside every `security definer` function.
- **Concurrency:** row locks serialize concurrent sales and adjustments of the same product. Optimistic concurrency for product edits is **not** implemented (last write wins, see SP-PERS-002).
- **Not guaranteed:** idempotent retries of `create_sale` (SP-TXN-001) and consistency of offline edits (offline writes are not supported).

## Verification performed

The migration and seed were executed on PostgreSQL 17 with minimal stand-ins for Supabase's `auth` and `storage` schemas. As an `authenticated` user the following were confirmed:

- The demo user sees 114 products, and the dashboard function returns 7 daily points.
- `create_sale` merges duplicate lines and deducts stock. An oversell is rejected and leaves both stock and sale count unchanged.
- `adjust_stock` applies stock-in and rejects stock-out below zero.
- Direct `update products set stock_quantity` and direct `insert into sales` are denied.
- A second user sees 0 products, sales and customers from the demo business, is rejected by `create_sale`, `dashboard_summary` and `adjust_stock`, cannot update or insert its products, cannot upload into its storage folder, and can create and use their own business.

Automated pgTAP tests are a backlog item (SP-TEST-002).
