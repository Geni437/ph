# Community features: Prayer requests, Events, Testimonies

Approved by the user on 2026-12-15 ("I approve the plan. Can you proceed building it?").

## Intent

The church wants members to take part in church life inside its own app,
not only watch. There are three features:

- **Prayer requests.** Members ask for prayer and follow the answer, and they
  pray for one another.
- **Events.** Members see what's coming and say whether they'll be there. The
  office knows who is coming.
- **Testimonies.** The church shares what God has done, and members respond.

Staff run all three from the existing Windows desktop admin. Members use them in
the Android members app.

## Two interfaces, never mixed

- **Desktop admin** (`lib/desktop_admin`): keeps its existing dashboard design
  (DESIGN.md). It gains a **Community** sidebar section with three pages:
  Prayer, Events and Testimonies.
- **Members app** (`lib/features`): phone-first. It reuses the members app's
  existing look (the Home sections, cards, sheets, `Premium*` widgets, the
  Fraunces headings) and its navigation patterns. It must have **no
  dashboard-style layouts**: no data tables, no stat-tile grids and no side
  panels.

## Goals

1. **Prayer.**
   - Members submit a request under their name or anonymously.
   - They can also share it on a community prayer wall.
   - They follow each request's status (Pending or Answered) and read the
     pastors' reply.
   - Members pray for wall requests with one "I prayed" tap and see a count.
   - Staff filter, reply, mark requests answered and hide wall posts.
2. **Events.**
   - Staff create events, then publish or unpublish them.
   - Members see upcoming events, open the details, RSVP (Going or Can't go,
     plus guests) and get directions.
   - Staff see the responses, the attendee list, the counts, and who actually
     came.
3. **Testimonies.**
   - Staff post a testimony with a picture, title and story.
   - Members read them and react with ❤️ or 👍, with visible counts.

## Non-goals

- Push notifications for any of the three. Research shows they are noisy for
  prayer walls, and members see replies when they open the app.
- Members submitting testimonies.
- Comments on prayers or testimonies.
- Paid or ticketed events, capacity limits and waitlists.
- Add to calendar.
- Ministry-leader routing of prayer requests. The old `ministry_id` column
  stays unused.
- The Prophetic Seed campaign prayers (`prophetic_seed_prayers`) stay their
  own separate thing.

## Anti-goals (a failure even if it works)

- A member's name shows to other members on a request they posted
  anonymously.
- Any member can read another member's profile (email, phone) through these
  features. Old migrations 00018/00023 had exactly that leak, and it is
  removed.
- The members screens look like the admin dashboard.
- Invented numbers or sample testimonies are shown as if they were real. Empty
  states must say what is coming instead.

## Decisions taken with the user

- **Anonymity.** An anonymous request hides the name from **other members
  only**. Pastors (admins) always see who asked, so they can follow up. The
  form says so: "Hidden from other members; only the pastors see your name."
- **Order.** Prayer first, then Events, then Testimonies. Each is planned,
  built, tested and released on its own.
- **Placement in the members app.** The bottom bar stays at five tabs. The
  features live on Home and Profile (see each feature below).
- **Attendance.** Attendance means the RSVPs, plus an optional "came" tick that
  staff set on each attendee.

## Approaches considered

1. **Rebuild on the existing (empty) Supabase tables, reshaped by new
   migrations. Chosen.**
   - The tables, auth and admin roles already live in Supabase.
   - The memory rule says auth, users and payments stay on Supabase.
   - All seven tables are empty, so they can be reshaped freely.
2. **Restore the old Dart code from git (removed in 42d43bb).** Rejected.
   - It was built for the abandoned redesign's look and old data rules
     (anonymous rows had no owner, a separate wall table).
   - Pieces may still be read for reference.
3. **Put these on the self-hosted media server.** Rejected.
   - The self-hosted server is for media and streaming only.
   - Members, roles and sign-in are in Supabase.

## Data (Supabase migrations from 00079)

Every migration is applied through the Management API with its history row
(see the `supabase_schema_push` memory). Members never read `profiles` rows
through these features. Names reach members only through `security definer`
functions that return a display name and nothing else.

### Prayer (migration 00079)

**`prayer_requests`, reshaped:**
- `user_id` is always the asker: `user_id = auth.uid()` on insert. The FK stays
  `on delete set null`.
- The old anonymity constraint is dropped.
- `is_anonymous` now means the name is hidden on the wall.
- `status` is `'pending' | 'answered'`, default `'pending'`. Old values are
  mapped, and the table is empty anyway.
- New columns: `share_on_wall boolean default false`, `wall_hidden boolean
  default false` (set by staff), `answered_at timestamptz`.
- `admin_reply`, `replied_at` and `replied_by` are kept.

**`prayer_request_prayers` (new):**
- Columns: `(request_id → prayer_requests on delete cascade, user_id →
  profiles on delete cascade, created_at, unique(request_id, user_id))`.
- One "I prayed" per member per request. Tapping again takes it back.

**Access rules:**
- The owner can insert their own rows, select their own, and delete their own
  while pending (withdraw).
- Admins can do everything.
- The prayer rows can be inserted and deleted by their own member and read by
  admins.

**`prayer_wall(limit, before)`, a security definer function:**
- It returns, for wall requests that are shared and not hidden: id, message,
  status, created_at, the display name (null when anonymous), the
  prayed-count, `i_prayed`, and `is_mine`.
- It is for signed-in members only.

**Removed:**
- The empty `prayer_wall_posts` and `prayer_wall_reactions` tables, with their
  policies.
- The over-broad profile policies `profiles_select_by_wall_post_author` and
  `profiles_select_by_prayer_request_leader`.

### Events (migration 00080)

**`events`, extended:**
- New columns: `address text`, `map_url text`, `is_published boolean default
  false`.
- `description`, `category_id`, `location` and `image_url` already exist.

**`event_rsvps`:**
- New column: `attended boolean default false`.
- Members manage their own RSVP row. Admins can read all and set `attended`.

**Access rules:**
- Published events can be read by everyone, signed out included (the app is
  browsable signed out, as in 00072).
- Admins can do everything.

**`event_going_counts(event_ids uuid[])`, a security definer function:**
- It returns the going count and guest total per event.
- Members see only "N going", never names.

**Directions:**
- `map_url` when it is set.
- Otherwise, a maps search for `address`, falling back to `location`.
- When neither is set, there is no button.

### Testimonies (migration 00081)

**`testimonies`, reshaped (it is empty):**
- Staff-authored.
- `user_id` becomes nullable and holds the staff author.
- New column: `image_url`. `title` becomes required.
- `is_approved` is renamed to `is_published`.
- `is_public` is dropped.
- The old member-submission policies are dropped.

**`testimony_reactions` (new):**
- Columns: `(testimony_id, user_id, kind in ('heart','thumbs_up'), unique
  (testimony_id, user_id))`.
- A member has one reaction per testimony. Tapping the other kind switches it,
  and tapping the same kind removes it.

**Access rules:**
- Published testimonies can be read by everyone, signed out included.
- Reactions need sign-in.

**`testimony_reaction_counts(ids)`, a security definer function:**
- It returns the heart count, the thumbs count and `my_reaction`.

**Images:** the existing `content-images` bucket and `PremiumImagePickerField`,
in the `testimonies/` and `events/` folders.

## Members app

**Everywhere:**
- Signed-out members can browse events and testimonies.
- Actions that need an account (submit, RSVP, react, pray) push the existing
  login screen, as Giving and Live do.
- All three features have loading, empty and error states, each with a next
  step.
- Tap targets are at least 48 dp.

### Prayer

**Home:** a "Prayer" tile in the "Grow this week" row, next to Bible and Study
plan. It opens the **Prayer** screen.

**Prayer screen:**
- Two segments: "Prayer wall" and "My requests", using the existing segmented
  control.
- A primary "Ask for prayer" button at the bottom.

**Ask sheet:**
- A bottom sheet styled like the Prophetic Seed prayer sheet.
- It has the message field (1–2000 characters) and two choices:
  - "Show my name" or "Anonymous". The anonymous option carries the helper line
    "Hidden from other members; only the pastors see your name".
  - "Pastors only" or "Also share on the prayer wall".
- On send, it shows a calm success state.

**My requests:**
- A card per request showing the message, the date and a status badge (Pending
  or Answered).
- The pastor's reply appears under the request once there is one.
- A "Shared on the wall" note appears when the request is shared.
- Withdraw is available while the request is Pending.

**Prayer wall:**
- A card feed, newest first.
- Each card shows the name or "Anonymous", the message, the time and an
  answered badge.
- An "I prayed" button shows the count. Its state persists, and a second tap
  undoes it.
- Members' own posts are marked "You".

**Profile:** a "My prayer requests" row opens the same screen on "My requests".

### Events

**Home:** "This week" lists upcoming events within 7 days alongside the service
cards, using the existing event-card style. Below it, a "See all events" link
opens the **Events** screen.

**Events screen:** upcoming published events grouped by month, as cards with
the cover image, date, time and place.

**Event detail:**
- A cover image, title, date and time, and place.
- A "Get directions" button when there's a place.
- The description and an "N going" line.
- A sticky bottom RSVP bar with Going and Can't go. Going shows a guests
  stepper (0–10).
- The current answer shows as selected and can be changed.

**Profile:** a "My events" row shows the events the member is going to.

### Testimonies

**Home:** a "Testimonies" section showing a horizontal row of the latest 5 as
image cards, with "See all".

**Testimonies screen:** a vertical feed of cards (image, title, a two-line
excerpt and reaction counts).

**Detail:**
- The full image and story.
- A ❤️ / 👍 reaction bar with counts. The member's reaction is highlighted.
- It updates optimistically and rolls back on error.

## Desktop admin (existing dashboard design)

**Sidebar:** a new **Community** section after Content, with Prayer, Events
and Testimonies. It follows existing patterns:
- list and detail pages like Sermons and Users;
- `AdminDesktopToast` and the confirm dialogs;
- `PremiumImagePickerField` for images.

**Prayer page:**
- Filters: Pending, Answered, All, and "On the wall".
- A list showing the name (always the real name, with an "Anonymous to
  members" tag), the message, the date and the prayed-count.
- The detail lets staff write or edit a reply, mark the request Answered or
  Pending, and hide or show it on the wall.

**Events page:**
- An upcoming and past list.
- A form with title, cover, start and end, place name, address, map link,
  description and Published.
- The detail shows the counts (going, can't go, guests, came), the attendee
  list with a "came" tick per row, and Export CSV.

**Testimonies page:**
- A list and a form with image, title, story and Published.
- The list shows the reaction counts.

## Constraints

- Flutter, Riverpod and go_router follow the existing patterns.
- The data layer follows clean architecture (datasource, repository, entities),
  like the existing features.
- Supabase migrations are numbered from 00079. RLS must be tested against the
  live project with a member and an admin account (`env/test_admin.json`).
- The light theme is the default, and colours come from the theme. Package IDs
  never change.
- Each release bumps the build number (members app and admin), leaves one
  release build, and replaces the Desktop installer.
- The Supabase token in the Windows **user** variable is currently the wrong
  account. Migrations use the session's working token. Tell the user about it,
  and never revoke either token.

## Left to the builder

- Exact widget composition, file names and provider names.
- Pagination sizes (start at 30 per page).
- The month grouping and card spacing, matched to existing Home cards and
  verified on screenshots at phone sizes.
- The CSV columns: name, email, phone, response, guests, came, and when they
  answered.
