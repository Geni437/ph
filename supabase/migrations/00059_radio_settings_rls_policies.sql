-- radio_settings: same authenticated-read / admin-write shape as
-- live_stream_status.
alter table public.radio_settings enable row level security;

create policy "radio_settings_select_authenticated" on public.radio_settings
  for select to authenticated using (true);

create policy "radio_settings_admin_all" on public.radio_settings
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));
