alter table public.growth_habits enable row level security;
create policy "growth_habits_select_authenticated" on public.growth_habits
  for select to authenticated using (true);
create policy "growth_habits_admin_all" on public.growth_habits
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

-- growth_habit_logs: owner-all, and — deliberately, unlike every other
-- table in this codebase — NO admin_all policy. This is personal
-- spiritual data the client explicitly said should be visible to no
-- one but the member themselves, not even an admin.
alter table public.growth_habit_logs enable row level security;
create policy "growth_habit_logs_owner_all" on public.growth_habit_logs
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
