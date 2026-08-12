# Phase 8 — Architecture Summary (Prayer Wall)

## Scope

The public, community-visible prayer board — deliberately distinct from Phase 7's private, staff-facing Prayer Requests channel. No detailed spec for this phase survived from the original brief (confirmed by a repo/docs search — the same situation every phase since Phase 4 has been in). Scope was confirmed directly with the client via clarifying questions before implementation:
- **Posting model**: a separate, direct public post — its own form, no relationship to Phase 7's `prayer_requests`.
- **Reactions**: a simple "praying" tap that increments a count, one-directional (no un-react this phase).
- **Anonymity**: the same guarantee Phase 7 established — hidden from literally everyone, including admins.
- **Moderation**: an admin can delete any post outright.

This closes out `NavigationCardsGrid`: "Prayer Wall" was the last inert (`Soon`) tile from the original dashboard grid, and every tile is now wired to a real destination.

## Reused wholesale from Phase 7: the anonymity guarantee

The three-layer anonymity enforcement Phase 7 established for `prayer_requests` is reproduced identically for `prayer_wall_posts`: the datasource nulls `user_id` regardless of caller input, the RLS insert check requires `(is_anonymous and user_id is null) or (not is_anonymous and user_id = auth.uid())`, and a database `check` constraint (`prayer_wall_posts_anonymity_consistent`) holds even for a write that bypasses RLS entirely. All three were independently re-verified live this phase, not assumed correct because Phase 7's worked — see `TEST_REPORT.md`.

## New: a public read policy, and what that changes

Every prior table with an anonymity concern (`prayer_requests`) scoped reads to self/leader/admin. `prayer_wall_posts`/`prayer_wall_reactions` are the first tables in this codebase where `select` is `for select to authenticated using (true)` — genuinely public to every signed-in member, which is the wall's entire purpose. One concrete consequence worth recording: Phase 7's `insertPrayerRequest` needed a comment warning that chaining `.select()` on the insert would break anonymous submissions (because `prayer_requests_self_select` can never match a null `user_id`). That specific landmine **does not exist here** — `prayer_wall_posts_select_authenticated`'s `using (true)` would happily return the just-inserted anonymous row to anyone, including its own null-`user_id` submitter. `insertWallPost` still omits `.select()` for consistency (it doesn't need the row back), but the reason has changed from "necessary" to "not needed" — documented explicitly in code so a future reader doesn't assume the Phase 7 landmine applies here too.

## New: reactions, not just a status field

`prayer_wall_reactions` is a plain join table (`post_id`, `user_id`, `unique(post_id, user_id)`) rather than a column on the post — because a reaction is fundamentally a many-to-one relationship (many members, one post) rather than a single mutable field. The praying count is computed via PostgREST's embedded-count aggregate (`select=*, prayer_wall_reactions(count)`), confirmed live to come back as a one-element array (`[{"count": 3}]`) rather than a bare scalar — the repository's mapper accounts for this shape explicitly rather than assuming it.

Double-reacting is prevented three ways, the same defense-in-depth reasoning as the anonymity guarantee: the UI disables the reaction button once `myReactionProvider(postId)` is true or a reaction is in flight (the same `isLoading`-disables-button pattern `RsvpButton`/`MembershipButton` already use); the `unique(post_id, user_id)` constraint makes a duplicate physically impossible at the database level regardless of what the client does; and RLS's `self_insert` check (`auth.uid() = user_id`) prevents inserting a reaction under someone else's identity. Verified live: a real account's second reaction attempt on the same post was rejected with a `23505` unique-violation, not silently duplicated, and a different account reacting to the same post succeeded independently, moving the count from 1 to 2.

## New: moderation without self-service deletion

`prayer_wall_posts_admin_all` is the only delete path — there is no self-delete policy, meaning **not even a post's own author can remove it**, only an admin. This is a deliberate consequence of the clarifying answers (moderation was asked about only in terms of "admin can delete any post"; self-withdrawal was never asked about, so it wasn't assumed) and was specifically verified live: a real account's attempt to delete a post it had itself just created was rejected by RLS (zero rows affected), and a separate admin account's delete of the same post succeeded and removed the row entirely.

## New Flutter feature: `lib/features/prayer_wall/`

- **Domain**: `PrayerWallPost` (id, message, isAnonymous, posterName?, createdAt, prayingCount) — one entity, not two like Phase 7's `PrayerRequest`/`AdminPrayerRequest` split, since every viewer sees the same information regardless of role; only the delete *capability* differs, gated client-side the same "UX-only, RLS is the real enforcement" way Phase 7's admin reply controls were. `PrayerWallRepository`: `getWallPosts()`, `getMyReaction({postId, userId})`, `submitPost(...)`, `addReaction(...)`, `deletePost(postId)`.
- **Data**: `PrayerWallRemoteDataSource` + `PrayerWallRepositoryImpl`. `prayer_wall_posts` has exactly one FK to `profiles` (`user_id`), so its poster-name embed needs no `!user_id` disambiguation — unlike Phase 7's `prayer_requests`, which has two (`user_id`, `replied_by`).
- **Presentation**: `wallPostsProvider`, `myReactionProvider(postId)` (family, mirrors `myRsvpProvider`), `SubmitWallPostViewModel` (one-shot, non-family), `ReactionViewModel(postId)` (family; invalidates both `wallPostsProvider` and `myReactionProvider(postId)` on success), `WallPostModerationViewModel(postId)` (family; `delete()`).
- **Widgets**: `PrayerWallPostForm` (message + anonymous toggle, no ministry chips — wall posts aren't tied to a ministry), `PrayerWallPostTile` (poster name or "Anonymous", message, the reaction button, and — admin-only — a delete action behind a confirm dialog).
- **Screens**: `PrayerWallScreen` (the feed, with pull-to-refresh and a "Post" app-bar action), `SubmitWallPostScreen` (the compose form; pops back to the feed on success rather than showing a SnackBar — the new post appearing at the top of the list is the confirmation, the same feedback model a typical social feed uses, distinct from Phase 7's form which has no feed to show the change in).

## What's different about this phase's verification

Phase 7 established live-JWT/live-SQL verification of RLS as this codebase's standard for anything touching anonymity or role-scoped access. This phase extends that standard to a new dimension: **concurrent, cross-account interaction on the same row** (two different real accounts reacting to the same post) rather than one account's read/write against rows scoped to it. The reaction test sequence — react, attempt to duplicate, react as a second account, confirm the count reflects both — is the first time this codebase's verification has proven a multi-user race-safety property (the unique constraint) live against the real backend rather than by inspection of the schema alone.
