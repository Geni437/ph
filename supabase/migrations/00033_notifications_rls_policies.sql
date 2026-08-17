-- A member sees only notifications that are actually due (scheduled_for
-- has passed) and either untargeted or targeted at their own role — an
-- admin's future-scheduled drafts and other-role broadcasts are invisible
-- to a member, exactly like a real notification inbox should behave.
-- An admin sees and manages everything, including drafts not yet due.

alter table public.notifications enable row level security;

create policy "notifications_select_authenticated" on public.notifications
  for select to authenticated
  using (
    scheduled_for <= now()
    and (
      target_role is null
      or target_role = (select p.role from public.profiles p where p.id = auth.uid())
    )
  );

create policy "notifications_admin_all" on public.notifications
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));
