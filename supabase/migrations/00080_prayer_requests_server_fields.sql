-- Prayer requests: when a member (not a pastor) asks, the server decides when
-- it was asked and leaves the pastors' columns empty, so nobody can date a
-- request into the future to pin it at the top of the prayer wall, or fill
-- in a reply in a pastor's name. Found in the final review of 00079.

create or replace function public.prayer_requests_member_insert_defaults()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin(auth.uid()) then
    new.created_at := now();
    new.updated_at := now();
    new.status := 'pending';
    new.admin_reply := null;
    new.replied_at := null;
    new.replied_by := null;
    new.answered_at := null;
    new.wall_hidden := false;
    new.ministry_id := null;
  end if;
  return new;
end;
$$;

revoke all on function public.prayer_requests_member_insert_defaults() from public, anon, authenticated;

drop trigger if exists trg_prayer_requests_member_insert_defaults on public.prayer_requests;
create trigger trg_prayer_requests_member_insert_defaults
  before insert on public.prayer_requests
  for each row execute function public.prayer_requests_member_insert_defaults();
