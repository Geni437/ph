# Admin Dashboard — Database Schema

One new migration, no new tables, no changes to any existing catalog table's write policies. **Applied to the live project** (`bgtnvenbjrnplmsajzly`, via the Management API SQL endpoint — the same workaround every migration since Phase 11 has used, since the Supabase CLI fails to authenticate against this project's pooler in this environment) and verified via a follow-up `pg_policies` query — see `TEST_REPORT.md`.

## `00029_gifts_admin_read.sql`

```sql
create policy "gifts_admin_select" on public.gifts
  for select to authenticated using (public.is_admin(auth.uid()));
create policy "recurring_gifts_admin_select" on public.recurring_gifts
  for select to authenticated using (public.is_admin(auth.uid()));
```

Purely additive, SELECT-only. No `profiles` policy change was needed — `profiles_select_admin` (Phase 1) already lets an admin read any profile, which is what `AdminGift`/`AdminRecurringGift`'s `profiles(display_name)` join needs. Every write to `gifts`/`recurring_gifts` remains `service_role`-only, unchanged since Phase 4 — this migration touches only read access.

## No new admin-write policy for the eight catalog tables

Every one of `categories` (sermons), `event_categories`, `ministry_categories`, `dream_tags`, `growth_habits`, `funds`, `bible_study_courses`, and `bible_study_lessons` already had an `admin_all` (or equivalent all-command admin) RLS policy in place since the phase that originally created it — the gap this build closed was purely the missing in-app authoring *UI*, not missing database permissions. No schema or policy migration was needed for the catalog editor itself.

## Column-level exposure caveat — see `REMAINING_RISKS.md`

`gifts_admin_select`/`recurring_gifts_admin_select` are row-level policies with no column restriction — an admin's session can read every column on a matching row via any RLS-respecting query, including `stripe_payment_intent_id`/`stripe_invoice_id`. The app's own `AdminGift`/`AdminRecurringGift` entities and `AdminGivingOverviewScreen` never surface these fields, but the RLS layer itself does not prevent a direct query from reading them. Phase 14's own `REMAINING_RISKS.md` #1 explicitly anticipated this exact tradeoff and recommended a security-definer aggregate/view instead of "a blanket `admin_all` copy-paste" for this reason — this migration used the simpler row-level policy, not the view. See `REMAINING_RISKS.md` for the full writeup.

## Live verification summary (see `TEST_REPORT.md` for the full detail)

Applied via the Management API, recorded into `supabase_migrations.schema_migrations`. Confirmed live with two real throwaway accounts (one promoted to `admin` via direct SQL, one left as `member`): the admin account's `/rest/v1/gifts`/`/rest/v1/recurring_gifts` queries returned real rows; the member account's did not (RLS scoped correctly to its own rows only, unchanged from Phase 4's original design). Both throwaway accounts were also used for the on-device manual verification pass (see `TEST_REPORT.md`) and deleted afterward, confirmed `remaining: 0`.
