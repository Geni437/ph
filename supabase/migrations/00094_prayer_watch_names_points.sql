-- Awaken Prayer Watch fixes after review.
-- 1. Names: pw_slots carries the assigned member's display name, kept in step
--    by triggers, so members never need to read other people's profile rows
--    (RLS is per row: the old policy exposed phone and role too).
-- 2. Points: pw_set_points replaces a slot's points in one transaction, at most
--    10 (same limit as the office), under the caller's own RLS.

alter table public.pw_slots add column if not exists member_name text;

create or replace function public.pw_slot_fill_name() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.member_name := case when new.member_id is null then null
    else (select display_name from public.profiles where id = new.member_id) end;
  return new;
end $$;

drop trigger if exists pw_slots_fill_name on public.pw_slots;
create trigger pw_slots_fill_name before insert or update of member_id on public.pw_slots
  for each row execute function public.pw_slot_fill_name();

create or replace function public.pw_profile_name_changed() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  update public.pw_slots set member_name = new.display_name where member_id = new.id;
  return null;
end $$;

drop trigger if exists profiles_pw_name on public.profiles;
create trigger profiles_pw_name after update of display_name on public.profiles
  for each row when (old.display_name is distinct from new.display_name)
  execute function public.pw_profile_name_changed();

update public.pw_slots s set member_name = p.display_name
  from public.profiles p where p.id = s.member_id;

drop policy if exists profiles_select_by_pw_slot on public.profiles;

create or replace function public.pw_set_points(p_slot uuid, p_bodies text[]) returns int
language plpgsql security invoker set search_path = public as $$
declare n int := coalesce(array_length(p_bodies, 1), 0);
begin
  if n > 10 then raise exception 'at most 10 prayer points'; end if;
  if not (public.is_admin(auth.uid())
          or exists (select 1 from public.pw_slots where id = p_slot and member_id = auth.uid())) then
    raise exception 'not your slot';
  end if;
  delete from public.pw_prayer_points where slot_id = p_slot;
  insert into public.pw_prayer_points (slot_id, position, body)
    select p_slot, i - 1, trim(p_bodies[i]) from generate_subscripts(p_bodies, 1) as i;
  return n;
end $$;

revoke all on function public.pw_set_points(uuid, text[]) from public;
grant execute on function public.pw_set_points(uuid, text[]) to authenticated;
