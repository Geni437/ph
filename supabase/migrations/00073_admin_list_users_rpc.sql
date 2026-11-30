-- Admin user list as a database function.
--
-- The desktop admin's Users page called the `admin-list-users` Edge Function,
-- which was never deployed (404), so the page spun forever. This returns the
-- same shape straight from auth.users + profiles. SECURITY DEFINER lets it read
-- auth.users; the role check keeps it admin-only.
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
        'createdAt', u.created_at,
        'lastSignInAt', u.last_sign_in_at,
        'displayName', p.display_name,
        'avatarUrl', p.avatar_url,
        'role', coalesce(p.role::text, 'member')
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
