-- The function still runs atomically, while the caller remains subject to RLS.
alter function public.record_inventory_movement(uuid, uuid, integer, text) security invoker;
