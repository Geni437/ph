-- Self-hosted backend: Phase 1 content-management core.
-- Mirrors the shape of Supabase's `sermons` table where it overlaps, but this
-- table is deliberately generic ("media_items") since Phase 5 (24/7 TV
-- channel) schedules the same uploaded files that sermons/messages use —
-- one content table, multiple consumers, rather than a sermons-only table.

-- gen_random_uuid() is a built-in Postgres 13+ function; no extension needed.
create table if not exists media_items (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  category text,
  content_type text not null default 'sermon' check (content_type in ('sermon', 'message', 'other')),
  status text not null default 'processing' check (status in ('processing', 'ready', 'failed')),
  file_path text,
  file_size_bytes bigint,
  mime_type text,
  duration_seconds integer,
  thumbnail_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  published_at timestamptz
);

create index if not exists media_items_status_idx on media_items (status);
create index if not exists media_items_category_idx on media_items (category);
create index if not exists media_items_created_at_idx on media_items (created_at desc);
