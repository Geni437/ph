# Awaken TV: sections and an automatic playlist

Date: 2026-12-15 · Status: approved in conversation, pending doc review

## Why

Scheduling and uploading on Live TV 24/7 work, but filling the channel means
dragging every clip onto the timeline by hand. The admin wants to upload a video
into a section (Sermons, Testimonies, …) so it's clear what kind of video it is,
and have it go on air by itself, straight after the last one, with the whole
thing looping. "The timer stays, everything remains as is": the guide, its
clock-time slots and the playout stay; only the drag-and-drop step is replaced.

## Goals

- Sections in the uploader (the guide's library, TV side): every upload goes
  into one section; the library lists videos grouped under their sections.
- A finished upload joins the playlist at the end, with nothing more to do.
- The playlist plays first to last and loops, in every minute no clock-time
  slot is using.
- The guide's timeline shows the playlist as blocks in the free time, so the
  admin can see what plays when.

## Non-goals

- Radio. TV only.
- Campaigns in the members app: a separate project, after this one.
- Any change to the members app: it keeps playing the TV channel's HLS.

## Anti-goals (failure even if it works)

- Extra load on the server at the members' expense (no polling of live frames,
  no per-request ffmpeg).
- The guide showing a different order than what actually airs.
- Breaking existing clock-time slots or the filler that airs today.

## Approaches considered

1. **Append real clock-time entries on upload** (each upload becomes a schedule
   entry at the last entry's end). Matches "right after the last video"
   literally, but doesn't loop, fills one day at a time, and a long upload
   pushes into tomorrow. Rejected: looping is the point.
2. **Playlist fills free time (chosen).** Clock-time slots keep priority; the
   ordered playlist fills everything else, looping. The existing filler
   mechanism already does a crude version of this (round-robin, in memory).
3. **Playlist replaces the schedule.** Simplest playout, but loses fixed times
   (a Sunday service replay at 10:00). Rejected by the admin.

## Design

### Sections

- New table `tv_sections (id, name, sort_order, created_at)`, seeded in order:
  Sermons, Testimonies, Worship, Teachings, Announcements.
- Admin can add, rename and reorder sections; a section can be deleted only
  when empty. *(Builder's call: these management actions live in a small menu
  on the library's section headers.)*
- A playlist video is a `media_items` row with `content_type = 'tv_filler'` and
  `section_id` (new column, FK to `tv_sections`). Reusing `tv_filler` keeps the
  existing playout path and the uploads/transcode rules (filler isn't
  transcoded for VOD) unchanged.
- Playlist order = section `sort_order`, then the item's `sort_order` within the
  section (new uploads get max + 1, so upload order is kept). Reordering within
  a section is a drag in the library list (the API already has
  `setMediaOrder`).
- Migration: the two existing `tv_filler` items go into Announcements.
  Programmes (`content_type = 'other'` etc.) are untouched and still live in
  the library under "Fixed-time programmes", draggable onto the timeline as
  today.

### What airs (playout, `server/tv`)

Priority stays: scheduled clock-time slot → playlist → slate.

The playlist becomes **deterministic** so the guide can draw it and the playout
agrees with it: it runs on a weekly clock. Starting each Sunday 00:00 (channel
timezone), walk the week's free time (time not covered by a scheduled
programme's aired span) and lay playlist items end to end in playlist order,
looping. An item that doesn't fit before the next slot is cut there; after the
slot, the *next* item starts (the cut one isn't resumed mid-way).
*(Builder's call: restart at the top each Sunday 00:00, so a change only
reshuffles from the current week on.)*

- The playout asks this plan "what is airing at time T and from what offset"
  and seeks into it, exactly as it already joins scheduled programmes late.
- Items without a measured duration are left out of the plan until measured
  (durations are probed at upload, so this is brief).
- The plan is computed in one place: a module in `server/tv` used by the
  playout, exposed as `GET /plan?from=&to=` on the TV status port, and proxied
  by the API as `GET /api/tv/plan?day=YYYY-MM-DD` for the admin. Cache per
  (schedule version, playlist version); recompute on change.
- A new upload or reorder that changes what should be airing *now* is not
  cut in mid-item: the current item finishes, then the plan is followed.
  *(Builder's call: avoids visible jumps for viewers.)*

### Guide (admin, `lib/desktop_admin/modules/guide`)

- TV row: clock-time slots render as today; playlist blocks from
  `/api/tv/plan` render in the gaps, visibly different (e.g. hatched/muted with
  the section name), not draggable, not deletable from the timeline. Clicking
  one selects the file in the library.
- Running order table includes playlist blocks, marked with their section.
- Library, TV tab: grouped by section headers in playlist order, each with an
  Upload button that uploads into that section; a "Fixed-time programmes"
  group at the bottom keeps today's behaviour. Search filters across groups.
- Upload finished → refresh the library and the plan; the new video appears
  as the last playlist item and on the timeline where it falls.
- Existing per-item actions (edit, replace, delete) stay; edit gains "Move to
  section".

## Constraints

- Server deploys go through the server machine's Claude session for the admin
  to approve; DB change ships as `server/db/init/008_tv_sections.sql`.
- Media server DB is the self-hosted Postgres, not Supabase.
- Admin release: bump `pubspec.yaml` build number, rebuild the one installer.

## Left to the builder

Visual details of the playlist blocks and section headers (within DESIGN.md's
control-room styling); exact API shapes; tests on both the plan algorithm
(server) and the guide rendering.
