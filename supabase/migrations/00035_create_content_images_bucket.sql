-- A single public Storage bucket for every admin-uploaded content image
-- (sermon thumbnails, event/announcement/ministry images, the live-stream
-- thumbnail, the church logo) — replaces pasting an arbitrary external
-- URL with an in-app "pick an image, upload it" flow. Organized by
-- folder prefix per content type (e.g. `sermons/...`, `events/...`)
-- rather than one bucket per content type, since the access pattern
-- (public read, admin-only write) is identical across all of them.

insert into storage.buckets (id, name, public)
values ('content-images', 'content-images', true)
on conflict (id) do nothing;

create policy "content_images_select_public" on storage.objects
  for select using (bucket_id = 'content-images');

create policy "content_images_admin_insert" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'content-images' and public.is_admin(auth.uid()));

create policy "content_images_admin_update" on storage.objects
  for update to authenticated
  using (bucket_id = 'content-images' and public.is_admin(auth.uid()))
  with check (bucket_id = 'content-images' and public.is_admin(auth.uid()));

create policy "content_images_admin_delete" on storage.objects
  for delete to authenticated
  using (bucket_id = 'content-images' and public.is_admin(auth.uid()));
