-- Full user management from the admin app (edge function admin-manage-user):
-- edit details, set a password, suspend, delete.

-- A phone number on the profile, edited by the person or an admin.
alter table public.profiles add column if not exists phone text
  check (phone is null or char_length(trim(phone)) between 3 and 32);

-- Deleting a person must never delete the church's giving records: their
-- gifts and recurring gifts stay, unlinked from the name.
alter table public.gifts alter column user_id drop not null;
alter table public.gifts drop constraint gifts_user_id_fkey;
alter table public.gifts add constraint gifts_user_id_fkey
  foreign key (user_id) references public.profiles (id) on delete set null;

alter table public.recurring_gifts alter column user_id drop not null;
alter table public.recurring_gifts drop constraint recurring_gifts_user_id_fkey;
alter table public.recurring_gifts add constraint recurring_gifts_user_id_fkey
  foreign key (user_id) references public.profiles (id) on delete set null;

-- References that recorded who did something (created, led, decided, replied)
-- had no delete rule, so they blocked deleting that person. They now just
-- forget who it was.
alter table public.announcements drop constraint announcements_created_by_fkey;
alter table public.announcements add constraint announcements_created_by_fkey
  foreign key (created_by) references public.profiles (id) on delete set null;
alter table public.ministries drop constraint ministries_leader_id_fkey;
alter table public.ministries add constraint ministries_leader_id_fkey
  foreign key (leader_id) references public.profiles (id) on delete set null;
alter table public.ministry_members drop constraint ministry_members_decided_by_fkey;
alter table public.ministry_members add constraint ministry_members_decided_by_fkey
  foreign key (decided_by) references public.profiles (id) on delete set null;
alter table public.prayer_requests drop constraint prayer_requests_replied_by_fkey;
alter table public.prayer_requests add constraint prayer_requests_replied_by_fkey
  foreign key (replied_by) references public.profiles (id) on delete set null;
alter table public.dream_entries drop constraint dream_entries_replied_by_fkey;
alter table public.dream_entries add constraint dream_entries_replied_by_fkey
  foreign key (replied_by) references public.profiles (id) on delete set null;
alter table public.notifications drop constraint notifications_created_by_fkey;
alter table public.notifications add constraint notifications_created_by_fkey
  foreign key (created_by) references public.profiles (id) on delete set null;
alter table public.call_requests drop constraint call_requests_decided_by_fkey;
alter table public.call_requests add constraint call_requests_decided_by_fkey
  foreign key (decided_by) references public.profiles (id) on delete set null;
alter table public.group_call_participants drop constraint group_call_participants_decided_by_fkey;
alter table public.group_call_participants add constraint group_call_participants_decided_by_fkey
  foreign key (decided_by) references public.profiles (id) on delete set null;
-- A group call belongs to whoever created it.
alter table public.group_calls drop constraint group_calls_created_by_fkey;
alter table public.group_calls add constraint group_calls_created_by_fkey
  foreign key (created_by) references public.profiles (id) on delete cascade;

-- The admin user list also returns phone and whether the account is suspended.
create or replace function public.admin_list_users()
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if not exists (
    select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'
  ) then
    raise exception 'Forbidden' using errcode = '42501';
  end if;

  return coalesce((
    select jsonb_agg(
      jsonb_build_object(
        'id', u.id,
        'email', u.email,
        'phone', p.phone,
        'createdAt', u.created_at,
        'lastSignInAt', u.last_sign_in_at,
        'displayName', p.display_name,
        'avatarUrl', p.avatar_url,
        'role', coalesce(p.role::text, 'member'),
        'suspended', coalesce(u.banned_until > now(), false)
      )
      order by u.created_at desc
    )
    from auth.users u
    left join public.profiles p on p.id = u.id
  ), '[]'::jsonb);
end;
$$;

revoke all on function public.admin_list_users() from public, anon;
grant execute on function public.admin_list_users() to authenticated;
