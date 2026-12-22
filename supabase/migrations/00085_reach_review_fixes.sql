-- Awaken Reach review fixes.
--
-- 1. Profiles: the follow-up team used to see every church member's profile
--    (phone numbers included). Now it sees only other team members and the
--    people named on follow-ups (assignees, authors, whoever added someone or
--    started a WhatsApp send). Admins and your own profile stay visible
--    through the existing policies.
-- 2. reach_wa_jobs.client_id: the app sends the same id when it retries a
--    send, so a lost reply can't start a second job to the same people.
-- 3. reach_wa_fail_stuck: messages left in 'sending' by a run that died are
--    marked failed ("Not sure it sent") so the rest of the send can go on.
--    Never re-sent: a message that might have gone out isn't sent twice.

create or replace function public.reach_can_see_profile(pid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.is_follow_up_member() and (
       exists (select 1 from public.follow_up_team t where t.user_id = pid)
    or exists (select 1 from public.reach_people p where p.assigned_to = pid or p.created_by = pid)
    or exists (select 1 from public.reach_followups f where f.by = pid)
    or exists (select 1 from public.reach_wa_jobs j where j.created_by = pid)
  );
$$;

revoke all on function public.reach_can_see_profile(uuid) from public, anon;
grant execute on function public.reach_can_see_profile(uuid) to authenticated;

create index if not exists reach_people_assigned_to on public.reach_people (assigned_to);
create index if not exists reach_followups_by on public.reach_followups (by);

drop policy if exists "profiles_select_follow_up_team" on public.profiles;
create policy "profiles_select_follow_up_team" on public.profiles for select to authenticated
  using (public.reach_can_see_profile(id));

alter table public.reach_wa_jobs add column if not exists client_id uuid unique;

create or replace function public.reach_wa_fail_stuck(job uuid, older_than interval)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare n int;
begin
  update public.reach_wa_messages
     set state = 'failed', error = 'Not sure it sent'
   where job_id = job and state = 'sending' and updated_at < now() - older_than;
  get diagnostics n = row_count;
  return n;
end $$;

revoke all on function public.reach_wa_fail_stuck(uuid, interval) from public, anon, authenticated;
grant execute on function public.reach_wa_fail_stuck(uuid, interval) to service_role;
