-- Awaken Prayer Watch: the schedule shows each member's profile photo.
-- pw_slots carries the assigned member's avatar_url next to member_name, kept
-- in step by the same triggers, so members still never read other people's
-- profile rows.

alter table public.pw_slots add column if not exists member_avatar text;

create or replace function public.pw_slot_fill_name() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.member_id is null then
    new.member_name := null;
    new.member_avatar := null;
  else
    select display_name, avatar_url into new.member_name, new.member_avatar
      from public.profiles where id = new.member_id;
  end if;
  return new;
end $$;

create or replace function public.pw_profile_name_changed() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  update public.pw_slots
     set member_name = new.display_name, member_avatar = new.avatar_url
   where member_id = new.id;
  return null;
end $$;

drop trigger if exists profiles_pw_name on public.profiles;
create trigger profiles_pw_name after update of display_name, avatar_url on public.profiles
  for each row when (old.display_name is distinct from new.display_name
                  or old.avatar_url is distinct from new.avatar_url)
  execute function public.pw_profile_name_changed();

update public.pw_slots s set member_avatar = p.avatar_url
  from public.profiles p where p.id = s.member_id;
