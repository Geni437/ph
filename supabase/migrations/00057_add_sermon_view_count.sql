-- Backs the "Most Popular" sort on the redesigned Sermons/Media screen.
alter table public.sermons add column view_count integer not null default 0;

-- `sermons` is admin-write-only via RLS (any member should be able to
-- bump a play count, but not otherwise UPDATE a sermon row) — the same
-- SECURITY DEFINER escape hatch `get_fund_raised_totals` uses, except
-- this one performs a narrow, single-column write instead of a read.
create or replace function public.increment_sermon_view_count(p_sermon_id uuid)
returns void
language sql
security definer
set search_path = public
as $$
  update public.sermons
  set view_count = view_count + 1
  where id = p_sermon_id;
$$;

grant execute on function public.increment_sermon_view_count(uuid) to authenticated;
