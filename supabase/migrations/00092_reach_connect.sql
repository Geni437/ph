-- Awaken Connect in Awaken Reach: staff permissions (finance, exports,
-- pastoral care), approved devices, pastoral care on member-app prayer
-- requests, partner anniversaries, verified gifts with receipt numbers, and
-- the Birthday Blessing pilot (manual MTC bundles with a monthly budget).
-- Re-runnable.

-- ------------------------------------------------------------ permissions
alter table public.follow_up_team
  add column if not exists can_finance boolean not null default false,
  add column if not exists can_export  boolean not null default false,
  add column if not exists can_care    boolean not null default false;

create or replace function public.reach_can_finance()
returns boolean language sql stable security definer set search_path = public as $$
  select public.is_admin(auth.uid())
      or exists (select 1 from public.follow_up_team t where t.user_id = auth.uid() and t.can_finance);
$$;
create or replace function public.reach_can_export()
returns boolean language sql stable security definer set search_path = public as $$
  select public.is_admin(auth.uid())
      or exists (select 1 from public.follow_up_team t where t.user_id = auth.uid() and t.can_export);
$$;
create or replace function public.reach_can_care()
returns boolean language sql stable security definer set search_path = public as $$
  select public.is_admin(auth.uid())
      or exists (select 1 from public.follow_up_team t where t.user_id = auth.uid() and t.can_care);
$$;

create or replace function public.reach_me()
returns json language sql stable security definer set search_path = public as $$
  select json_build_object(
    'id', p.id,
    'display_name', p.display_name,
    'is_admin', p.role = 'admin',
    'on_team', exists (select 1 from public.follow_up_team t where t.user_id = p.id),
    'role', coalesce((select t.role from public.follow_up_team t where t.user_id = p.id), 'member'),
    'can_finance', public.reach_can_finance(),
    'can_export', public.reach_can_export(),
    'can_care', public.reach_can_care()
  )
  from public.profiles p
  where p.id = auth.uid();
$$;

create or replace function public.reach_set_permissions(p_user uuid, p_finance boolean, p_export boolean, p_care boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin(auth.uid()) then
    raise exception 'only admins change permissions' using errcode = '42501';
  end if;
  update public.follow_up_team
     set can_finance = coalesce(p_finance, can_finance),
         can_export  = coalesce(p_export, can_export),
         can_care    = coalesce(p_care, can_care)
   where user_id = p_user;
  if not found then raise exception 'not on the team' using errcode = 'P0002'; end if;
end $$;

-- Partners and gifts: admins and finance holders.
drop policy if exists "reach_partners_admin_all" on public.reach_partners;
drop policy if exists "reach_partners_finance_all" on public.reach_partners;
create policy "reach_partners_finance_all" on public.reach_partners for all to authenticated
  using (public.reach_can_finance()) with check (public.reach_can_finance());
drop policy if exists "reach_partner_gifts_admin_all" on public.reach_partner_gifts;
drop policy if exists "reach_partner_gifts_finance_all" on public.reach_partner_gifts;
create policy "reach_partner_gifts_finance_all" on public.reach_partner_gifts for all to authenticated
  using (public.reach_can_finance()) with check (public.reach_can_finance());

-- ------------------------------------------------------------ partner fields and gift receipts
alter table public.reach_partners
  add column if not exists anniversary_month smallint check (anniversary_month between 1 and 12),
  add column if not exists anniversary_day   smallint check (anniversary_day between 1 and 31),
  add column if not exists anniversary_name  text check (anniversary_name is null or char_length(anniversary_name) <= 80);
alter table public.reach_partners drop constraint if exists reach_partners_anniversary_pair;
alter table public.reach_partners add constraint reach_partners_anniversary_pair
  check ((anniversary_month is null) = (anniversary_day is null));

alter table public.reach_partner_gifts
  add column if not exists verified   boolean not null default true,
  add column if not exists receipt_no text unique,
  add column if not exists verified_by uuid references public.profiles (id) on delete set null,
  add column if not exists verified_at timestamptz;

-- Gifts recorded by someone without finance rights wait for review; a
-- verified money gift gets the year's next receipt number ("2026-0042").
create or replace function public.reach_gift_receipt()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_year int;
  v_next int;
begin
  if tg_op = 'INSERT' and auth.uid() is not null and not public.reach_can_finance() then
    new.verified := false;
  end if;
  if new.verified and new.receipt_no is null and new.kind = 'money' then
    v_year := extract(year from new.given_on)::int;
    perform pg_advisory_xact_lock(hashtext('reach_receipt:' || v_year));
    select coalesce(max(split_part(receipt_no, '-', 2)::int), 0) + 1 into v_next
      from public.reach_partner_gifts where receipt_no like v_year || '-%';
    new.receipt_no := v_year || '-' || lpad(v_next::text, 4, '0');
    new.verified_by := coalesce(new.verified_by, auth.uid());
    new.verified_at := coalesce(new.verified_at, now());
  end if;
  return new;
end $$;
drop trigger if exists trg_reach_gift_receipt on public.reach_partner_gifts;
create trigger trg_reach_gift_receipt before insert or update of verified on public.reach_partner_gifts
  for each row execute function public.reach_gift_receipt();

create or replace function public.reach_gift_verify(p_id uuid)
returns text language plpgsql security definer set search_path = public as $$
declare v text;
begin
  if not public.reach_can_finance() then
    raise exception 'finance only' using errcode = '42501';
  end if;
  update public.reach_partner_gifts set verified = true where id = p_id and not verified;
  select receipt_no into v from public.reach_partner_gifts where id = p_id;
  if not found then raise exception 'no such gift' using errcode = 'P0002'; end if;
  return v;
end $$;

-- ------------------------------------------------------------ devices
create table if not exists public.reach_devices (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  install_id  text not null check (char_length(install_id) between 8 and 80),
  model       text not null default '',
  approved    boolean not null default false,
  approved_by uuid references public.profiles (id) on delete set null,
  approved_at timestamptz,
  revoked_at  timestamptz,
  last_seen   timestamptz not null default now(),
  created_at  timestamptz not null default now(),
  unique (user_id, install_id)
);
alter table public.reach_devices enable row level security;
revoke all on public.reach_devices from public, anon, authenticated;

alter table public.reach_alerts drop constraint if exists reach_alerts_kind_check;
alter table public.reach_alerts add constraint reach_alerts_kind_check
  check (kind in ('assigned', 'no_contact', 'device'));

-- Registers this phone for the signed-in person on first call. Admins and a
-- person's first phone are approved at once so nobody is locked out.
create or replace function public.reach_device_check(p_install text, p_model text)
returns text language plpgsql security definer set search_path = public as $$
declare
  d public.reach_devices;
  v_first boolean;
  v_name text;
begin
  if auth.uid() is null then raise exception 'sign in first' using errcode = '42501'; end if;
  select * into d from public.reach_devices where user_id = auth.uid() and install_id = p_install;
  if found then
    update public.reach_devices set last_seen = now(), model = coalesce(nullif(p_model, ''), model) where id = d.id;
    return case when d.revoked_at is not null then 'revoked' when d.approved then 'approved' else 'pending' end;
  end if;
  v_first := not exists (select 1 from public.reach_devices where user_id = auth.uid());
  insert into public.reach_devices (user_id, install_id, model, approved, approved_at)
    values (auth.uid(), p_install, coalesce(p_model, ''),
            public.is_admin(auth.uid()) or v_first,
            case when public.is_admin(auth.uid()) or v_first then now() end)
    returning * into d;
  if not d.approved then
    select display_name into v_name from public.profiles where id = auth.uid();
    insert into public.reach_alerts (user_id, kind, title, body)
      select p.id, 'device', 'New device request · ' || coalesce(v_name, 'Someone'), coalesce(p_model, '')
        from public.profiles p where p.role = 'admin';
  end if;
  return case when d.approved then 'approved' else 'pending' end;
end $$;

create or replace function public.reach_devices_list()
returns json language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin(auth.uid()) then
    raise exception 'admins only' using errcode = '42501';
  end if;
  return (select coalesce(json_agg(x order by x.revoked_at nulls first, x.last_seen desc), '[]') from (
    select d.id, d.user_id, p.display_name as user_name, d.install_id, d.model, d.approved,
           d.approved_at, d.revoked_at, d.last_seen, d.created_at
      from public.reach_devices d join public.profiles p on p.id = d.user_id) x);
end $$;

create or replace function public.reach_device_decide(p_id uuid, p_approve boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin(auth.uid()) then
    raise exception 'admins only' using errcode = '42501';
  end if;
  if p_approve then
    update public.reach_devices set approved = true, approved_by = auth.uid(), approved_at = now(), revoked_at = null
     where id = p_id;
  else
    update public.reach_devices set approved = false, revoked_at = now() where id = p_id;
  end if;
end $$;

create or replace function public.reach_device_revoke(p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin(auth.uid()) then
    raise exception 'admins only' using errcode = '42501';
  end if;
  update public.reach_devices set approved = false, revoked_at = now() where id = p_id;
end $$;

-- ------------------------------------------------------------ pastoral care
create table if not exists public.reach_care (
  request_id    uuid primary key references public.prayer_requests (id) on delete cascade,
  assigned_to   uuid references public.profiles (id) on delete set null,
  consent       text not null default 'none' check (consent in ('call', 'sms', 'none')),
  follow_up_at  date,
  status        text not null default 'awaiting' check (status in ('awaiting', 'contacted', 'closed')),
  notes         text check (notes is null or char_length(notes) <= 4000),
  updated_by    uuid references public.profiles (id) on delete set null,
  updated_at    timestamptz not null default now()
);
alter table public.reach_care enable row level security;
drop policy if exists "reach_care_carers_all" on public.reach_care;
create policy "reach_care_carers_all" on public.reach_care for all to authenticated
  using (public.reach_can_care()) with check (public.reach_can_care());
revoke all on public.reach_care from anon;
grant select, insert, update, delete on public.reach_care to authenticated;

-- The list never carries the request text.
create or replace function public.reach_care_list()
returns json language plpgsql stable security definer set search_path = public as $$
begin
  if not public.reach_can_care() then
    raise exception 'pastoral care only' using errcode = '42501';
  end if;
  return (select coalesce(json_agg(x order by x.created_at desc), '[]') from (
    select r.id, r.created_at,
           extract(year from r.created_at)::int as year,
           row_number() over (partition by extract(year from r.created_at) order by r.created_at, r.id) as number,
           case when r.is_anonymous then null else p.display_name end as member_name,
           coalesce(c.status, 'awaiting') as status, coalesce(c.consent, 'none') as consent,
           c.follow_up_at, c.assigned_to, a.display_name as assigned_name
      from public.prayer_requests r
      left join public.profiles p on p.id = r.user_id
      left join public.reach_care c on c.request_id = r.id
      left join public.profiles a on a.id = c.assigned_to
     where r.created_at > now() - interval '400 days'
     order by r.created_at desc
     limit 500) x);
end $$;

create or replace function public.reach_care_get(p_id uuid)
returns json language plpgsql stable security definer set search_path = public as $$
declare v json;
begin
  if not public.reach_can_care() then
    raise exception 'pastoral care only' using errcode = '42501';
  end if;
  select json_build_object(
    'id', r.id, 'message', r.message, 'created_at', r.created_at,
    'member_name', case when r.is_anonymous then null else p.display_name end,
    'status', coalesce(c.status, 'awaiting'), 'consent', coalesce(c.consent, 'none'),
    'follow_up_at', c.follow_up_at, 'notes', c.notes,
    'assigned_to', c.assigned_to, 'assigned_name', a.display_name,
    'updated_at', c.updated_at)
    into v
    from public.prayer_requests r
    left join public.profiles p on p.id = r.user_id
    left join public.reach_care c on c.request_id = r.id
    left join public.profiles a on a.id = c.assigned_to
   where r.id = p_id;
  return v;
end $$;

create or replace function public.reach_care_save(p_id uuid, p_assigned uuid, p_consent text, p_follow_up date,
  p_status text, p_notes text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.reach_can_care() then
    raise exception 'pastoral care only' using errcode = '42501';
  end if;
  insert into public.reach_care (request_id, assigned_to, consent, follow_up_at, status, notes, updated_by, updated_at)
    values (p_id, p_assigned, coalesce(p_consent, 'none'), p_follow_up, coalesce(p_status, 'awaiting'),
            nullif(trim(p_notes), ''), auth.uid(), now())
  on conflict (request_id) do update set assigned_to = excluded.assigned_to, consent = excluded.consent,
    follow_up_at = excluded.follow_up_at, status = excluded.status, notes = excluded.notes,
    updated_by = auth.uid(), updated_at = now();
end $$;

-- ------------------------------------------------------------ Birthday Blessing
create table if not exists public.reach_gift_options (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(name) between 1 and 60),
  provider    text not null default 'MTC',
  price_cents integer not null check (price_cents > 0),
  ussd        text not null check (ussd ~ '^[0-9*#]{2,40}$'),
  note        text,
  active      boolean not null default true,
  sort        smallint not null default 0
);
alter table public.reach_gift_options enable row level security;
drop policy if exists "reach_gift_options_team_read" on public.reach_gift_options;
create policy "reach_gift_options_team_read" on public.reach_gift_options for select to authenticated
  using (public.is_follow_up_member());
drop policy if exists "reach_gift_options_finance_write" on public.reach_gift_options;
create policy "reach_gift_options_finance_write" on public.reach_gift_options for all to authenticated
  using (public.reach_can_finance()) with check (public.reach_can_finance());
revoke all on public.reach_gift_options from anon;
grant select, insert, update, delete on public.reach_gift_options to authenticated;
-- Placeholders until the church checks the prices with MTC.
insert into public.reach_gift_options (id, name, price_cents, ussd, note, sort) values
  ('6b1e0000-0000-4000-a092-000000000001', 'Aweh Super', 5000, '*136#', 'Check price with MTC', 1),
  ('6b1e0000-0000-4000-a092-000000000002', 'Aweh YoData L', 4500, '*136#', 'Check price with MTC', 2)
  on conflict (id) do nothing;

create table if not exists public.reach_blessing_budget (
  month        text primary key check (month ~ '^[0-9]{4}-[0-9]{2}$'),
  budget_cents integer not null check (budget_cents >= 0)
);
alter table public.reach_blessing_budget enable row level security;
revoke all on public.reach_blessing_budget from public, anon, authenticated;

create table if not exists public.reach_blessings (
  id             uuid primary key default gen_random_uuid(),
  person_e164    text not null check (person_e164 ~ '^\+[0-9]{8,15}$'),
  person_name    text not null default '',
  year           smallint not null,
  option_id      uuid references public.reach_gift_options (id) on delete set null,
  option_name    text,
  limit_cents    integer not null default 0 check (limit_cents >= 0),
  status         text not null check (status in ('requested', 'approved', 'purchased', 'failed', 'review', 'declined', 'sms_only')),
  cost_cents     integer check (cost_cents is null or cost_cents >= 0),
  reference      text check (reference is null or char_length(reference) <= 80),
  operator_name  text,
  requested_by   uuid references public.profiles (id) on delete set null,
  requested_at   timestamptz not null default now(),
  approved_by    uuid references public.profiles (id) on delete set null,
  approved_at    timestamptz,
  purchased_by   uuid references public.profiles (id) on delete set null,
  purchased_at   timestamptz,
  sms_sent_at    timestamptz,
  updated_at     timestamptz not null default now(),
  unique (person_e164, year)
);
alter table public.reach_blessings enable row level security;
drop policy if exists "reach_blessings_finance_read" on public.reach_blessings;
create policy "reach_blessings_finance_read" on public.reach_blessings for select to authenticated
  using (public.reach_can_finance());
revoke all on public.reach_blessings from anon;
grant select on public.reach_blessings to authenticated;

create or replace function public.reach_church_today()
returns date language sql stable as $$ select (now() at time zone 'Africa/Windhoek')::date $$;

create or replace function public.reach_blessing_request(p_e164 text, p_name text, p_option uuid)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  o public.reach_gift_options;
  v uuid;
begin
  perform public.reach_require_member();
  if p_option is not null then
    select * into o from public.reach_gift_options where id = p_option and active;
    if not found then raise exception 'no such gift' using errcode = 'P0002'; end if;
  end if;
  insert into public.reach_blessings (person_e164, person_name, year, option_id, option_name, limit_cents, status, requested_by)
    values (p_e164, coalesce(p_name, ''), extract(year from public.reach_church_today())::int, o.id, o.name,
            coalesce(o.price_cents, 0), case when p_option is null then 'sms_only' else 'requested' end, auth.uid())
    returning id into v;
  return v;
end $$;

-- Spent = what was paid this month. Holds = every gift approved but not
-- bought yet, or bought-but-unsure ('review'), whenever it was approved: it
-- will be paid from the month it is bought in, so the current month carries
-- it. Past months show no holds.
create or replace function public.reach_blessing_totals(p_month text)
returns table (budget int, spent int, holds int) language sql stable security definer set search_path = public as $$
  select coalesce((select b.budget_cents from public.reach_blessing_budget b where b.month = p_month), 50000),
         coalesce((select sum(cost_cents) from public.reach_blessings
                    where status = 'purchased' and to_char(purchased_at at time zone 'Africa/Windhoek', 'YYYY-MM') = p_month), 0)::int,
         case when p_month = to_char(public.reach_church_today(), 'YYYY-MM') then
           coalesce((select sum(limit_cents) from public.reach_blessings where status in ('approved', 'review')), 0)::int
         else 0 end;
$$;
revoke all on function public.reach_blessing_totals(text) from public, anon, authenticated;

create or replace function public.reach_blessing_approve(p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  b public.reach_blessings;
  v_month text := to_char(public.reach_church_today(), 'YYYY-MM');
  t record;
begin
  if not public.reach_can_finance() then
    raise exception 'finance only' using errcode = '42501';
  end if;
  perform pg_advisory_xact_lock(hashtext('reach_blessing_budget:' || v_month));
  select * into b from public.reach_blessings where id = p_id for update;
  if not found or b.status <> 'requested' then
    raise exception 'this gift is not waiting for approval' using errcode = 'P0001';
  end if;
  select * into t from public.reach_blessing_totals(v_month);
  if t.budget - t.spent - t.holds < b.limit_cents then
    raise exception 'over budget: % left this month', (t.budget - t.spent - t.holds) using errcode = '23514';
  end if;
  update public.reach_blessings set status = 'approved', approved_by = auth.uid(), approved_at = now(), updated_at = now()
   where id = p_id;
end $$;

create or replace function public.reach_blessing_decline(p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.reach_can_finance() then
    raise exception 'finance only' using errcode = '42501';
  end if;
  update public.reach_blessings set status = 'declined', updated_at = now()
   where id = p_id and status in ('requested', 'approved');
end $$;

create or replace function public.reach_blessing_confirm(p_id uuid, p_cost int, p_reference text)
returns void language plpgsql security definer set search_path = public as $$
declare b public.reach_blessings;
begin
  perform public.reach_require_member();
  select * into b from public.reach_blessings where id = p_id for update;
  if not found or b.status <> 'approved' then
    raise exception 'this gift is not approved' using errcode = 'P0001';
  end if;
  if p_cost is null or p_cost <= 0 or p_cost > b.limit_cents then
    raise exception 'the amount must be more than 0 and at most the limit' using errcode = '23514';
  end if;
  update public.reach_blessings
     set status = 'purchased', cost_cents = p_cost, reference = nullif(trim(p_reference), ''),
         operator_name = (select display_name from public.profiles where id = auth.uid()),
         purchased_by = auth.uid(), purchased_at = now(), updated_at = now()
   where id = p_id;
end $$;

-- Failed or uncertain: never tried again automatically.
create or replace function public.reach_blessing_mark(p_id uuid, p_status text)
returns void language plpgsql security definer set search_path = public as $$
begin
  perform public.reach_require_member();
  if p_status not in ('failed', 'review') then
    raise exception 'bad status' using errcode = '22023';
  end if;
  update public.reach_blessings set status = p_status, purchased_by = auth.uid(), updated_at = now()
   where id = p_id and status = 'approved';
  if not found then raise exception 'this gift is not approved' using errcode = 'P0001'; end if;
end $$;

-- True only for the call that marks the gift text as sent (so it goes once).
create or replace function public.reach_blessing_sms_sent(p_id uuid)
returns boolean language plpgsql security definer set search_path = public as $$
begin
  perform public.reach_require_member();
  update public.reach_blessings set sms_sent_at = now(), updated_at = now()
   where id = p_id and sms_sent_at is null and status in ('purchased', 'sms_only');
  return found;
end $$;

-- Undo the mark when the church server couldn't take the text, so it can go later.
create or replace function public.reach_blessing_sms_unsent(p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  perform public.reach_require_member();
  update public.reach_blessings set sms_sent_at = null, updated_at = now()
   where id = p_id and sms_sent_at is not null and sms_sent_at > now() - interval '10 minutes';
end $$;

create or replace function public.reach_blessing_month(p_month text)
returns json language plpgsql stable security definer set search_path = public as $$
declare t record;
begin
  if not public.reach_can_finance() then
    raise exception 'finance only' using errcode = '42501';
  end if;
  select * into t from public.reach_blessing_totals(p_month);
  return json_build_object('month', p_month, 'budget', t.budget, 'spent', t.spent, 'holds', t.holds,
    'gifts', (select coalesce(json_agg(x order by x.requested_at desc), '[]') from (
      select id, person_e164 as e164, person_name as name, option_name, limit_cents, status, cost_cents, reference,
             operator_name, requested_at, approved_at, purchased_at, sms_sent_at
        from public.reach_blessings
       where to_char(requested_at at time zone 'Africa/Windhoek', 'YYYY-MM') = p_month
          or to_char(purchased_at at time zone 'Africa/Windhoek', 'YYYY-MM') = p_month) x));
end $$;

create or replace function public.reach_blessing_set_budget(p_month text, p_cents int)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.reach_can_finance() then
    raise exception 'finance only' using errcode = '42501';
  end if;
  insert into public.reach_blessing_budget (month, budget_cents) values (p_month, p_cents)
    on conflict (month) do update set budget_cents = excluded.budget_cents;
end $$;

-- This year's blessings, for the team's Birthday Blessing screen (no costs).
create or replace function public.reach_blessings_year()
returns json language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_follow_up_member() then
    raise exception 'team only' using errcode = '42501';
  end if;
  return (select coalesce(json_agg(x), '[]') from (
    select id, person_e164 as e164, person_name as name, option_name, limit_cents, status, sms_sent_at
      from public.reach_blessings
     where year = extract(year from public.reach_church_today())::int) x);
end $$;

-- Approved gifts waiting to be bought on the church phone.
create or replace function public.reach_blessings_for_purchase()
returns json language plpgsql stable security definer set search_path = public as $$
begin
  perform public.reach_require_member();
  return (select coalesce(json_agg(x order by x.approved_at), '[]') from (
    select b.id, b.person_e164 as e164, b.person_name as name, b.option_name, b.limit_cents,
           o.ussd, o.provider, b.approved_at
      from public.reach_blessings b left join public.reach_gift_options o on o.id = b.option_id
     where b.status = 'approved') x);
end $$;

-- ------------------------------------------------------------ grants
do $$
declare f text;
begin
  foreach f in array array[
    'reach_can_finance()', 'reach_can_export()', 'reach_can_care()', 'reach_me()',
    'reach_set_permissions(uuid, boolean, boolean, boolean)', 'reach_gift_verify(uuid)',
    'reach_device_check(text, text)', 'reach_devices_list()', 'reach_device_decide(uuid, boolean)',
    'reach_device_revoke(uuid)', 'reach_care_list()', 'reach_care_get(uuid)',
    'reach_care_save(uuid, uuid, text, date, text, text)',
    'reach_blessing_request(text, text, uuid)', 'reach_blessing_approve(uuid)', 'reach_blessing_decline(uuid)',
    'reach_blessing_confirm(uuid, int, text)', 'reach_blessing_mark(uuid, text)', 'reach_blessing_sms_sent(uuid)', 'reach_blessing_sms_unsent(uuid)',
    'reach_blessing_month(text)', 'reach_blessing_set_budget(text, int)', 'reach_blessings_year()',
    'reach_blessings_for_purchase()'] loop
    execute format('revoke all on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end $$;
revoke all on function public.reach_gift_receipt() from public, anon, authenticated;
