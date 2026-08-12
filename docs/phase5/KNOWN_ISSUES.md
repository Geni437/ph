# Phase 5 — Known Issues

1. **`event_categories` and the two seeded `events` rows are sample/placeholder content, not the client's real event calendar.** Four category names (General, Youth, Outreach, Worship Night) and two events ("Community Potluck," "Youth Night: Game On") exist purely to make browsing/filtering/RSVP exercisable end-to-end. Replace or confirm with the client before real use, same pattern as every prior phase's sample-content caveat.
2. **No in-app admin UI for managing events or event categories.** `event_categories` has an admin-write RLS policy ready for one, and `events` already had the same from Phase 2, but creating/editing events and categories today requires direct SQL (as this phase's sample data was inserted), not an in-app flow.
3. **No RSVP capacity limits or waitlists**, by deliberate scope decision (see `ARCHITECTURE_SUMMARY.md`) — an event with limited physical space has no way to communicate or enforce that today. If a real event needs this, it will show up as an operational gap, not a bug.
4. **No QR check-in / attendance tracking**, deferred by deliberate scope decision. "Going" only means someone said they'd come — there's no way yet to record who actually showed up.
5. **A second real authenticated user has not been used to independently confirm RLS isolation** on `event_rsvps` — the policy is structurally simple and matches patterns already relied on elsewhere, but hasn't itself been exercised by a second account this phase.
6. **iOS unverified live**, same as every phase so far in this Windows-only environment.
