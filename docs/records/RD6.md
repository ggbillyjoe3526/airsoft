# RD6 · The 0.1 Beta 3 release notes, ready before the tag

**Review:** first pull request docs only, no review agents (CLAUDE.md §6); the second (after the tag) see its pull
request's Review line

## Decisions

- **The owner's word** (2026-11-30: "I'm happy with the game now and want to release 0.1 Beta 3"), then his decision
  card the same minute: the usual full pass first. That pass is BP14 (#419 docs, #420 the Hard waits on Woodland and
  Subway; balance all in band). As at Beta 1 and Beta 2 (RD4, RD5), the notes are folded before the tag so the release
  page reads from `CHANGELOG.md` › 0.1 Beta 3; the owner tags `0.1-beta.3` on `main` once this merges.
- **The section:** a Highlights block (five lines) heads the three notes, ordered by subject (Subway's bomb sites, aim
  while running and Z spots, then the Hard waits). Nothing was superseded: BS1's "Subway A/D Hard 14.8 s" and BP14's
  "Subway Plant The Bomb Hard 8 s" are different columns of `data/maps.md`.
- **`config/version` stays "0.1 Beta 3"**, so a source run and the tagged build both name it.
- **The next build is 1.0** (owner, 2026-11-30: "the next version will be a 1.0 but I may add RC to it. Not beta 4."),
  so ROADMAP and HANDOFF say 1.0, and the wiki's Roadmap says "the next build" until the post-tag pull request names it.
  The version plan in CLAUDE.md §6, `docs/PROCESS.md` › Versioning, `docs/wiki/Development.md` and `tools/version.sh`
  (0.1 then themed updates to 1.0) changes in that post-tag pull request, with the RC question settled and the ruling
  in `docs/DECISIONS.md`.
- **No changelog note of its own:** this pull request is the one that empties `changelog.d/`.
- **The owner's open checks** do not hold the tag (`0.1-beta3-checklist.md`; BP14 left N68, the lift press that calls
  nothing, and A1, Woodland's tick cost on his laptop, for him).
