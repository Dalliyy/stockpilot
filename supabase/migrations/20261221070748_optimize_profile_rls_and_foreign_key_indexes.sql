-- Avoid evaluating auth.uid() once per row in profile policies.
alter policy profiles_select_own on public.profiles
  using (id = (select auth.uid()));
alter policy profiles_update_own on public.profiles
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Cover foreign keys reported by the Supabase database linter.
create index if not exists companies_created_by_idx on public.companies (created_by);
create index if not exists company_members_user_id_idx on public.company_members (user_id);
create index if not exists inventory_movements_created_by_idx on public.inventory_movements (created_by);
create index if not exists inventory_movements_product_id_idx on public.inventory_movements (product_id);
create index if not exists order_items_order_id_idx on public.order_items (order_id);
create index if not exists order_items_product_id_idx on public.order_items (product_id);
create index if not exists orders_company_id_idx on public.orders (company_id);
create index if not exists orders_created_by_idx on public.orders (created_by);
create index if not exists suppliers_created_by_idx on public.suppliers (created_by);
