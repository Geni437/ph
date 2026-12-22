-- Awaken Reach: claim the next queued WhatsApp message of a job.
-- Marks it 'sending' in the same statement that picks it, skipping rows
-- another run has locked, so overlapping send runs (a retry, a resume)
-- never send one message twice. Service role only.

create or replace function public.reach_wa_claim(job uuid)
returns setof public.reach_wa_messages
language sql
security definer
set search_path = public
as $$
  update public.reach_wa_messages m
     set state = 'sending'
   where m.id = (
     select q.id from public.reach_wa_messages q
      where q.job_id = job and q.state = 'queued'
      order by q.id
      limit 1
      for update skip locked
   )
  returning m.*;
$$;

revoke all on function public.reach_wa_claim(uuid) from public, anon, authenticated;
grant execute on function public.reach_wa_claim(uuid) to service_role;
