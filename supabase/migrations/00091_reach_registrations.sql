-- Awaken Reach: QR registrations and church texts.
-- * Partners get a pledge (amount, monthly or one-time, reminder day) and a
--   "monthly SMS reminder" consent.
-- * reach_register copies one registration from the church's own server
--   into Reach: visitors become follow-up people, partners become partners.
--   It's idempotent by the registration id (source_ref), so two phones
--   importing at once can't duplicate anyone.
-- * reach_api_config gives team phones the church server's address and key;
--   the key is inserted by hand at deploy, never kept in a migration.
-- Safe to re-run.

alter table public.reach_partners
  add column if not exists pledge_cents integer check (pledge_cents is null or pledge_cents >= 0),
  add column if not exists pledge_monthly boolean not null default true,
  add column if not exists pledge_day smallint check (pledge_day between 1 and 31),
  add column if not exists texts_ok boolean not null default false,
  add column if not exists source_ref text unique;

alter table public.reach_people
  add column if not exists source_ref text unique;

create table if not exists public.reach_config (
  key   text primary key,
  value text not null
);
alter table public.reach_config enable row level security;
revoke all on public.reach_config from public, anon, authenticated;
insert into public.reach_config (key, value)
  values ('api_base', 'https://media-api.kingdomplatformchurch.site')
  on conflict (key) do nothing;

create or replace function public.reach_api_config()
returns json language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_follow_up_member() then
    raise exception 'not on the follow-up team' using errcode = '42501';
  end if;
  return json_build_object(
    'base', (select value from public.reach_config where key = 'api_base'),
    'token', (select value from public.reach_config where key = 'api_token'));
end $$;
revoke all on function public.reach_api_config() from public, anon;
grant execute on function public.reach_api_config() to authenticated;

create or replace function public.reach_register(
  p_ref text, p_kind text, p_name text, p_e164 text,
  p_birth_month int, p_birth_day int,
  p_partner_type text, p_pledge_cents int, p_pledge_day int, p_texts_ok boolean)
returns text language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
  v_monthly boolean := coalesce(p_partner_type, 'monthly') = 'monthly';
  v_month smallint := case when p_birth_month is not null and p_birth_day is not null then p_birth_month end;
  v_day smallint := case when p_birth_month is not null and p_birth_day is not null then p_birth_day end;
begin
  -- Writes partners, so editors only (not view-only team members).
  perform public.reach_require_member();
  if p_ref is null or p_e164 !~ '^\+[0-9]{8,15}$' or char_length(trim(coalesce(p_name, ''))) = 0 then
    raise exception 'bad registration' using errcode = '22023';
  end if;

  if p_kind = 'visitor' then
    if exists (select 1 from public.reach_people where source_ref = p_ref) then
      return 'existing';
    end if;
    update public.reach_people set source_ref = coalesce(source_ref, p_ref) where e164 = p_e164;
    if found then
      return 'existing';
    end if;
    insert into public.reach_people (e164, name, source_ref, created_by)
      values (p_e164, left(trim(p_name), 120), p_ref, null);
    return 'added';
  elsif p_kind = 'partner' then
    select id into v_id from public.reach_partners where source_ref = p_ref;
    if v_id is null then
      select id into v_id from public.reach_partners where e164 = p_e164 order by created_at limit 1;
    end if;
    if v_id is not null then
      -- A registration without a pledge leaves the partner's pledge as it
      -- is; whether a partner is active stays the admins' call.
      update public.reach_partners set
        pledge_cents = coalesce(p_pledge_cents, pledge_cents),
        pledge_monthly = case when p_pledge_cents is null then pledge_monthly else v_monthly end,
        pledge_day = case when p_pledge_cents is null then pledge_day
                          when v_monthly then p_pledge_day end,
        texts_ok = case when p_pledge_cents is null then texts_ok
                        else v_monthly and coalesce(p_texts_ok, false) end,
        birth_month = coalesce(v_month, birth_month),
        birth_day = case when v_month is not null then v_day else birth_day end,
        source_ref = coalesce(source_ref, p_ref)
      where id = v_id;
      return 'updated';
    end if;
    insert into public.reach_partners
      (name, e164, since, how, birth_month, birth_day, pledge_cents, pledge_monthly, pledge_day, texts_ok,
       source_ref, created_by)
    values (left(trim(p_name), 80), p_e164, current_date, 'QR registration', v_month, v_day, p_pledge_cents,
            v_monthly, case when v_monthly then p_pledge_day end, v_monthly and coalesce(p_texts_ok, false),
            p_ref, null);
    return 'added';
  end if;
  raise exception 'unknown kind %', p_kind using errcode = '22023';
end $$;
revoke all on function public.reach_register(text, text, text, text, int, int, text, int, int, boolean) from public, anon;
grant execute on function public.reach_register(text, text, text, text, int, int, text, int, int, boolean) to authenticated;

create or replace function public.reach_texts_off(p_e164 text)
returns void language plpgsql security definer set search_path = public as $$
begin
  -- Writes partners, so editors only (not view-only team members).
  perform public.reach_require_member();
  update public.reach_partners set texts_ok = false where e164 = p_e164 and texts_ok;
end $$;
revoke all on function public.reach_texts_off(text) from public, anon;
grant execute on function public.reach_texts_off(text) to authenticated;
