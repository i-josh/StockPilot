-- Explicit table privileges for the authenticated role.
--
-- Newer Supabase projects no longer grant table privileges in the public
-- schema to API roles by default, so every privilege the app relies on is
-- granted here. Row level security policies still decide which rows each
-- user can see or change.

grant usage on schema public to authenticated;

grant select, update on public.profiles to authenticated;
grant select, update on public.businesses to authenticated;
grant select on public.business_members to authenticated;

grant select, insert, update, delete on public.categories to authenticated;
grant select, insert, update on public.suppliers to authenticated;
grant select, insert, update on public.customers to authenticated;

-- Stock quantities change only through adjust_stock() and create_sale(),
-- so stock_quantity is deliberately missing from the update column list.
grant select, insert on public.products to authenticated;
grant update (
  category_id, supplier_id, name, description, sku, barcode, unit,
  cost_price, selling_price, low_stock_threshold, status, image_path, archived_at
) on public.products to authenticated;

-- Sales and the stock ledger are read-only for clients.
grant select on public.sales to authenticated;
grant select on public.sale_items to authenticated;
grant select on public.inventory_movements to authenticated;
