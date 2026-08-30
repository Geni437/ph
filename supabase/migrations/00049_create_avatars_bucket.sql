-- A dedicated Storage bucket for member profile pictures -- same
-- per-uploader-folder shape as community-feed-images (00041), since a
-- profile photo is also a member's own upload, not admin content.
-- profiles.avatar_url itself needs no new RLS: profiles_update_own
-- (00037) already lets a member update any column on their own row.
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

create policy "avatars_select_public" on storage.objects
  for select using (bucket_id = 'avatars');

-- Scoped to the uploader's own folder (path convention:
-- "<user_id>/<timestamp>.<ext>"), matching community_feed_images_*.
create policy "avatars_self_insert" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

create policy "avatars_self_delete" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'avatars'
    and auth.uid()::text = (storage.foldername(name))[1]
  );
