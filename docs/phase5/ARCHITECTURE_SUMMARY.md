# Phase 5 — Architecture Summary (Events)

## Scope

The events/RSVP feature. `church_hub`'s `events` table has been a deliberately minimal "preview" table since Phase 2, whose own migration comment anticipated exactly this: "Phase 5 (Events) ... will `ALTER TABLE` to add whatever columns their full feature needs (RSVP/QR check-in fields...)."

No other detailed spec for this phase survived from the original brief (confirmed by a full repo/docs search — the same situation Phase 4 was in). Scope was confirmed directly with the client before implementation:
- **RSVP: simple Going/Not Going + an optional guest count.** No capacity limits or waitlists.
- **No QR check-in this phase.** Deferred to a later, focused phase once real event/RSVP data exists to design around.
- **Event categories: yes** — a lightweight category system mirroring Live Church's `categories` table.

## What already exists that this phase builds on, and what stays untouched

- `church_hub`'s `EventSummary` entity, `upcomingEventsProvider`, `UpcomingEventsSection` (dashboard card), and `MiniCalendarStrip` (14-day dot strip) **stay exactly as they are** — the same "don't disrupt already-shipped Phase 2 code for no functional gain" reasoning Phase 3 applied to `live_stream_status`. `events`'s new feature builds its own richer `Event` entity and its own fetch, the same relationship `live_church`'s `Sermon` has to `church_hub`'s `FeaturedSermon`.
- The one exception, matching Phase 3's exact precedent for `FeaturedSermonCard`: `UpcomingEventsSection`'s event rows are now tappable, navigating to `/events/:id` using the `id` `EventSummary` already had — no entity changes needed there.
- The `events` table (Phase 2: `id, title, starts_at, ends_at, location, image_url`) is extended via `ALTER TABLE` rather than replaced, exactly as anticipated.
- Both previously-inert "Events" tiles (`NavigationCardsGrid` and `QuickActionsRow` in `church_hub`) are now wired to `/events` — the same one-line change pattern every prior phase used for its own dashboard tile.
- No non-Supabase "service" split was needed this phase (unlike `live_church`'s `DownloadRepository` or `giving`'s `GivingPaymentService`) — RSVPs are plain Supabase reads/writes with no external system involved, so one `EventsRepository` covers everything, the same shape `ChurchHubRepository` originally used.

## New feature: `lib/features/events/`

- **Domain**: `Event` (id, title, description?, startsAt, endsAt?, location?, imageUrl?, categoryId?, categoryName?), `EventCategory` (id, name), `EventRsvp` (eventId, status, guestCount) with an `RsvpStatus` enum (`going`, `notGoing`, with a `.raw`/`.fromRaw` pair for Postgres text round-tripping, matching `GiftStatus`'s and `UserRole`'s established convention). `EventsRepository` interface: `getEvents()`, `getEvent(id)`, `getEventCategories()`, `getMyRsvp(userId, eventId)` (nullable — null means no response yet), `getMyUpcomingEvents(userId)`, `setRsvp(...)` (upserts on `(event_id, user_id)`).
- **Data**: `EventsRemoteDataSource` + `EventsRepositoryImpl` (colocated provider, null-datasource-safe, same shape as `LiveChurchRepositoryImpl`).
- **Presentation**: `eventCategoriesProvider`, `eventsProvider`, `eventDetailProvider(eventId)` (family), `myRsvpProvider(eventId)` (family), `myUpcomingEventsProvider` — plain fetch providers, same shape as every prior phase's. `EventsFilter` (search + category Notifier) + `filteredEventsProvider` (pure derived provider), mirroring `live_church`'s `SermonsFilter`/`filteredSermonsProvider`. `RsvpViewModel` — **family-keyed by `eventId`**, so one event card's RSVP button doesn't put every other card into a loading state, the same reasoning `RecurringGiftCancelViewModel` used in Phase 4.
- **Widgets**: `EventCard` (mirrors `live_church`'s `SermonCard`), `EventCategoryChips` (mirrors `CategoryChips`), `RsvpButton` (Going/Not Going toggle, revealing a guest-count stepper once "Going" is selected — every interaction saves immediately, the same single-tap-action pattern `BookmarkButton`/`DownloadButton` already use).
- **Screens**: `EventsScreen` (search + category chips + upcoming list), `EventDetailScreen` (full description + `RsvpButton`), `MyEventsScreen` (one list of upcoming "going" events — simpler than `MySermonsScreen`'s two tabs, since there's no attendance history to show without check-in).

## The "my upcoming events" query, concretely

`getMyUpcomingEvents` joins `event_rsvps!inner(events(...))` filtered to `status = 'going'`, then filters to `startsAt.isAfter(now)` **and sorts client-side in Dart**, rather than fighting PostgREST's embedded-resource filter/order syntax for a personal list that's realistically always small. This is the same class of accepted simplicity Phase 2's `REMAINING_RISKS.md` already flagged for `events`/`announcements` having no pagination — worth revisiting only if usage patterns prove it wrong, not worth defending against speculatively now.

## Design decisions worth calling out

- **A distinct `event_categories` table, not a shared one with Live Church's `categories`.** Keeps the two features' taxonomies decoupled — the same "each feature owns its own tables even when the shape rhymes" choice already made for `sermon_bookmarks` vs. what `event_rsvps` now parallels.
- **`event_rsvps` gets owner-**all** RLS**, unlike Giving's owner-**read-only** tables — an RSVP is a direct member action with no external payment/service system standing between the client and the write, the same reasoning `sermon_bookmarks`/`sermon_playback_progress` used in Phase 3.
- **Changing an RSVP updates the existing row rather than deleting it.** A "not going" response is a real, queryable answer, not a gap — verified directly during live testing: switching one event's RSVP from "going" to "not going" updated that same row's `status` and `updated_at` in place, with the table still holding exactly as many rows as distinct events RSVP'd to, not more.
- **`RsvpButton` saves on every tap, with no separate confirm step** — consistent with this codebase's established single-tap-action widgets, and appropriate here since an RSVP is cheap to change your mind about, unlike Giving's irreversible payment actions (which do need a deliberate submit).

## What's different about this phase's verification

This is the first phase since Giving to touch real user-generated data with a write path the client controls directly (RSVPs), rather than one gated entirely behind webhooks/service_role. Live verification specifically exercised the upsert-not-duplicate guarantee: an initial "Yes it worked" report from manual testing didn't match a direct database check (both RSVPs still showed `going`), so the discrepancy was chased down rather than accepted at face value — the member had said "Not Going" was tested but the actual toggle hadn't landed yet in that pass. A second, deliberate retry confirmed it: the same `event_rsvps` row updated to `not_going` with a fresh `updated_at`, table row count unchanged. See `TEST_REPORT.md`.
