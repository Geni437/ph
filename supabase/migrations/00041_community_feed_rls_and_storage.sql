-- Community Feed RLS + a dedicated Storage bucket for member-uploaded
-- post images (the shared `content-images` bucket from 00035 is
-- admin-insert-only by design — this is deliberately separate so a
-- member uploading a post image never needs admin-level storage access).

alter table public.community_posts enable row level security;

create policy "community_posts_select_authenticated" on public.community_posts
  for select to authenticated using (true);

create policy "community_posts_self_insert" on public.community_posts
  for insert to authenticated
  with check (auth.uid() = author_id);

-- No update policy: posts aren't editable in this pass, only
-- delete-and-repost, same minimal-scope choice this app makes elsewhere.

create policy "community_posts_self_delete" on public.community_posts
  for delete to authenticated using (auth.uid() = author_id);

create policy "community_posts_admin_delete" on public.community_posts
  for delete to authenticated using (public.is_admin(auth.uid()));

alter table public.community_post_likes enable row level security;

create policy "community_post_likes_select_authenticated" on public.community_post_likes
  for select to authenticated using (true);

create policy "community_post_likes_self_insert" on public.community_post_likes
  for insert to authenticated
  with check (auth.uid() = user_id);

create policy "community_post_likes_self_delete" on public.community_post_likes
  for delete to authenticated using (auth.uid() = user_id);

alter table public.community_post_comments enable row level security;

create policy "community_post_comments_select_authenticated" on public.community_post_comments
  for select to authenticated using (true);

create policy "community_post_comments_self_insert" on public.community_post_comments
  for insert to authenticated
  with check (auth.uid() = author_id);

create policy "community_post_comments_self_delete" on public.community_post_comments
  for delete to authenticated using (auth.uid() = author_id);

create policy "community_post_comments_admin_delete" on public.community_post_comments
  for delete to authenticated using (public.is_admin(auth.uid()));

insert into storage.buckets (id, name, public)
values ('community-feed-images', 'community-feed-images', true)
on conflict (id) do nothing;

create policy "community_feed_images_select_public" on storage.objects
  for select using (bucket_id = 'community-feed-images');

-- Scoped to the uploader's own folder (path convention:
-- "<user_id>/<timestamp>.<ext>") so one member can never overwrite or
-- clutter another's uploads, unlike content-images' flat admin-only
-- folder-by-content-type layout.
create policy "community_feed_images_self_insert" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'community-feed-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

create policy "community_feed_images_self_delete" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'community-feed-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );
