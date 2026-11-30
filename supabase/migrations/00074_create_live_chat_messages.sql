-- Live chat for a broadcast: members say where they're watching from and
-- respond to the service while it's on air. Every message belongs to one
-- live_tv_segments row (one service), so when the service ends and is
-- archived its chat stays with it as a replay. Group chat only; no direct
-- messages. Prayer requests stay in their own tables.
create table public.live_chat_messages (
  id           uuid primary key default gen_random_uuid(),
  segment_id   uuid not null references public.live_tv_segments (id) on delete cascade,
  user_id      uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  -- The poster's display name at the time of posting, filled by the
  -- trigger below, so readers never need access to other members'
  -- profiles and a client can't post under someone else's name.
  author_name  text not null default '',
  body         text not null check (char_length(btrim(body)) between 1 and 500),
  created_at   timestamptz not null default now(),
  -- Set by an admin to take a message down; hidden messages are not
  -- shown to members.
  hidden_at    timestamptz
);

create index live_chat_messages_segment_created_idx
  on public.live_chat_messages (segment_id, created_at);

-- The server decides who posted, under what name and when.
create or replace function public.live_chat_messages_stamp()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.user_id := auth.uid();
  new.created_at := now();
  new.hidden_at := null;
  new.body := btrim(new.body);
  select coalesce(nullif(btrim(p.display_name), ''), 'Member')
    into new.author_name
    from public.profiles p
   where p.id = new.user_id;
  new.author_name := coalesce(new.author_name, 'Member');
  return new;
end;
$$;

create trigger live_chat_messages_stamp
  before insert on public.live_chat_messages
  for each row execute function public.live_chat_messages_stamp();

alter table public.live_chat_messages enable row level security;

-- Anyone watching (guests included, like live_tv_segments itself) can
-- read the visible chat of any service, live or archived.
create policy "live_chat_messages_select_visible" on public.live_chat_messages
  for select to authenticated, anon
  using (hidden_at is null);

-- Signed-in members post as themselves, and only while the service is live.
create policy "live_chat_messages_insert_own_live" on public.live_chat_messages
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.live_tv_segments s
      where s.id = live_chat_messages.segment_id and s.is_live
    )
  );

-- Members can delete their own messages.
create policy "live_chat_messages_delete_own" on public.live_chat_messages
  for delete to authenticated
  using (user_id = auth.uid());

-- Admins moderate: see hidden messages, hide or delete any message.
create policy "live_chat_messages_admin_all" on public.live_chat_messages
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- New messages reach every viewer at once through Supabase Realtime.
alter publication supabase_realtime add table public.live_chat_messages;
