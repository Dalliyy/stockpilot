create or replace function public.create_stock_order(
  p_company_id uuid,
  p_customer_name text,
  p_items jsonb
) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_order_id uuid;
  v_item jsonb;
  v_product_id uuid;
  v_quantity integer;
  v_unit_price numeric;
  v_product public.products%rowtype;
  v_total numeric := 0;
begin
  if auth.uid() is null then raise exception 'Not authenticated'; end if;
  if not public.is_company_member(p_company_id) then raise exception 'Not a member of this company'; end if;
  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'At least one order item is required';
  end if;
  insert into public.orders(company_id, customer_name, status, total_amount, created_by)
  values (p_company_id, nullif(trim(p_customer_name), ''), 'completed', 0, auth.uid())
  returning id into v_order_id;
  for v_item in select value from jsonb_array_elements(p_items) loop
    v_product_id := (v_item->>'product_id')::uuid;
    v_quantity := (v_item->>'quantity')::integer;
    if v_quantity is null or v_quantity <= 0 then raise exception 'Invalid item quantity'; end if;
    select * into v_product from public.products
    where id = v_product_id and company_id = p_company_id for update;
    if not found then raise exception 'Product not found in this company'; end if;
    if v_product.quantity < v_quantity then raise exception 'Insufficient stock for product %', v_product.name; end if;
    v_unit_price := coalesce(nullif(v_item->>'unit_price','')::numeric, v_product.selling_price);
    if v_unit_price < 0 then raise exception 'Invalid unit price'; end if;
    insert into public.order_items(order_id, product_id, quantity, unit_price)
    values (v_order_id, v_product_id, v_quantity, v_unit_price);
    update public.products set quantity = quantity - v_quantity, updated_at = now()
    where id = v_product_id and company_id = p_company_id;
    insert into public.inventory_movements(company_id, product_id, delta, reason, created_by)
    values (p_company_id, v_product_id, -v_quantity, 'Vente / commande', auth.uid());
    v_total := v_total + (v_quantity * v_unit_price);
  end loop;
  update public.orders set total_amount = v_total where id = v_order_id;
  return v_order_id;
end;
$$;
revoke all on function public.create_stock_order(uuid, text, jsonb) from public, anon;
grant execute on function public.create_stock_order(uuid, text, jsonb) to authenticated;
