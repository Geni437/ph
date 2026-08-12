-- Same two-policy shape on every Church Hub table: any authenticated member
-- can read, only admins (via the existing public.is_admin() helper from
-- 00003_profiles_rls_policies.sql) can write.

alter table public.daily_content enable row level security;
alter table public.announcements enable row level security;
alter table public.service_times enable row level security;
alter table public.prayer_focus enable row level security;
alter table public.live_stream_status enable row level security;
alter table public.events enable row level security;
alter table public.sermons enable row level security;

create policy "daily_content_select_authenticated" on public.daily_content for select to authenticated using (true);
create policy "daily_content_admin_all" on public.daily_content for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "announcements_select_authenticated" on public.announcements for select to authenticated using (true);
create policy "announcements_admin_all" on public.announcements for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "service_times_select_authenticated" on public.service_times for select to authenticated using (true);
create policy "service_times_admin_all" on public.service_times for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "prayer_focus_select_authenticated" on public.prayer_focus for select to authenticated using (true);
create policy "prayer_focus_admin_all" on public.prayer_focus for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "live_stream_status_select_authenticated" on public.live_stream_status for select to authenticated using (true);
create policy "live_stream_status_admin_all" on public.live_stream_status for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "events_select_authenticated" on public.events for select to authenticated using (true);
create policy "events_admin_all" on public.events for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "sermons_select_authenticated" on public.sermons for select to authenticated using (true);
create policy "sermons_admin_all" on public.sermons for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
