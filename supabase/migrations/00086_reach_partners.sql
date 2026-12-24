-- Awaken Reach: church partners and what they give. Admins only.

create table if not exists public.reach_partners (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 80),
  e164        text check (e164 is null or e164 ~ '^\+[0-9]{8,15}$'),
  since       date not null default current_date,
  how         text check (how is null or char_length(how) <= 200),
  birth_month smallint check (birth_month between 1 and 12),
  birth_day   smallint check (birth_day between 1 and 31),
  birth_year  smallint check (birth_year between 1900 and 2100),
  notes       text check (notes is null or char_length(notes) <= 2000),
  active      boolean not null default true,
  created_by  uuid default auth.uid() references public.profiles (id) on delete set null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  check ((birth_month is null) = (birth_day is null))
);

create table if not exists public.reach_partner_gifts (
  id           uuid primary key default gen_random_uuid(),
  partner_id   uuid not null references public.reach_partners (id) on delete cascade,
  given_on     date not null default current_date,
  kind         text not null check (kind in ('money', 'goods', 'service', 'other')),
  amount_cents integer check (amount_cents is null or amount_cents >= 0),
  what         text check (what is null or char_length(what) <= 200),
  note         text check (note is null or char_length(note) <= 2000),
  thanked_at   timestamptz,
  created_by   uuid default auth.uid() references public.profiles (id) on delete set null,
  created_at   timestamptz not null default now()
);

create index if not exists reach_partner_gifts_partner on public.reach_partner_gifts (partner_id, given_on desc);
create index if not exists reach_partner_gifts_given on public.reach_partner_gifts (given_on desc);

drop trigger if exists trg_reach_partners_set_updated_at on public.reach_partners;
create trigger trg_reach_partners_set_updated_at before update on public.reach_partners
  for each row execute function public.set_updated_at();

alter table public.reach_partners      enable row level security;
alter table public.reach_partner_gifts enable row level security;

drop policy if exists "reach_partners_admin_all" on public.reach_partners;
create policy "reach_partners_admin_all" on public.reach_partners for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

drop policy if exists "reach_partner_gifts_admin_all" on public.reach_partner_gifts;
create policy "reach_partner_gifts_admin_all" on public.reach_partner_gifts for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

revoke all on public.reach_partners, public.reach_partner_gifts from anon;
grant select, insert, update, delete on public.reach_partners, public.reach_partner_gifts to authenticated;
