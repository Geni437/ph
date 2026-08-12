# Phase 12 — Known Issues

1. **The one seeded course and its three lessons are sample/placeholder content, not the client's real curriculum.** "Foundations of Faith" ("Who Is God?", "The Gospel", "Living by Faith") remains in the live project as demonstration content, matching every prior phase's sample-content caveat. Replace or confirm with the client before real use.
2. **No in-app admin UI exists for creating/editing courses or lessons.** Both tables have an admin-write RLS policy ready for one, but authoring content today requires direct SQL — the same standing gap every prior catalog table (Dream Tags, Growth Habits, Ministry Categories) has had, confirmed as the deliberate scope decision for this phase via the client's own answer to the content-management clarifying question.
3. **No way to reorder lessons or courses in-app** — `sort_order` exists and is respected on read, but changing it requires direct SQL, for the same reason as #2.
4. **No notification when a new course or lesson is published** — the same gap every prior phase has flagged. A member finds out only by revisiting the Bible Study tile.
5. **Un-marking a lesson complete has no confirmation step** — unlike Testimony/Dream Journal's delete-behind-a-confirm-dialog pattern, toggling the checkbox off is immediate, matching Growth Tracker's own habit-checkbox precedent (a check-in toggle isn't destructive enough to warrant a confirm dialog, since re-checking it is just as easy).
6. **No quiz, assessment, or "must finish reading before marking complete" gate** — marking a lesson complete is entirely self-reported, by design (not asked for this phase).
7. **iOS unverified live**, same as every phase so far in this Windows-only environment.
