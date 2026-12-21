create or replace function public.record_inventory_movement(
  p_company_id uuid,
  p_product_id uuid,
  p_delta integer,
  p_reason text
) returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_quantity integer;
begin
  if auth.uid() is null then
    raise exception 'Not authenticated';
  end if;
  if not public.is_company_member(p_company_id) then
    raise exception 'Not a member of this company';
  end if;
  if p_delta is null or p_delta = 0 then
    raise exception 'Movement quantity must be non-zero';
  end if;
  if nullif(trim(p_reason), '') is null then
    raise exception 'Movement reason is required';
  end if;

  select quantity into v_quantity
  from public.products
  where id = p_product_id and company_id = p_company_id
  for update;

  if not found then
    raise exception 'Product not found in this company';
  end if;
  if v_quantity + p_delta < 0 then
    raise exception 'Insufficient stock';
  end if;

  update public.products
  set quantity = v_quantity + p_delta, updated_at = now()
  where id = p_product_id and company_id = p_company_id;

  insert into public.inventory_movements(company_id, product_id, delta, reason, created_by)
  values (p_company_id, p_product_id, p_delta, trim(p_reason), auth.uid());
end;
$$;

revoke all on function public.record_inventory_movement(uuid, uuid, integer, text) from public, anon;
grant execute on function public.record_inventory_movement(uuid, uuid, integer, text) to authenticated;
