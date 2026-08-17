-- Same authenticated-read / admin-write shape every Church Hub table uses.

alter table public.church_settings enable row level security;

create policy "church_settings_select_authenticated" on public.church_settings for select to authenticated using (true);
create policy "church_settings_admin_all" on public.church_settings for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
