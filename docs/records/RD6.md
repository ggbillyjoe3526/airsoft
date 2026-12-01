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

## After the tag (2026-12-01)

The owner published `0.1-beta.3` on 566164f on 2026-12-01 at 02:33 UTC and named the next build 1.0 RC 1 (his
decision card, 02:34), after "the next version will be a 1.0 but I may add RC to it. Not beta 4." (2026-11-30). This
second pull request is `docs/PROCESS.md` › Releases, steps 4 to 6, plus the new stage:

- **A release-candidate stage.** `tools/version.sh` and `game/core/version.gd` read "1.0 RC 1" and `1.0-rc.1` (RC
  capitalised in names, lower case in tags, like Dev and Beta), a GitHub pre-release. The Windows number's third part
  is the stage: Dev 0, Beta 1, RC 2, and the release moves from 2 to 3 (no release ever shipped with 2), so 0.1 Beta 3
  (0.1.1.3) < 1.0 RC 1 (1.0.2.1) < 1.0 (1.0.3.0) and the installer's number still always goes up. `Version.newer`
  orders RC after Beta and before the release; `tests/unit/test_version.gd` covers the forms, the refusals and the
  order. The release workflow's tag filter (`[0-9]*`) already takes `1.0-rc.1`.
- **`config/version` reads "1.0 RC 1"** (step 4). It touches code and `project.godot`, so the three review agents run
  and the release workflow runs as a dry run on the pull request.
- **The version plan:** CLAUDE.md §6, `docs/PROCESS.md` › Versioning, `docs/DECISIONS.md` (new ruling at the top of
  Versions), `docs/ROADMAP.md` (1.0: the full launch, After 1.0: the themed updates) and the wiki's Roadmap and
  Development pages lead from 0.1 Beta 3 to 1.0 release candidates and 1.0, with no 0.1 release. He never ruled on Early
  Access, so whether 1.0 is the full launch (the default the repo docs take, from the 2026-10-12 plan) or opens Early
  Access went to him on a card (2026-12-01); the wiki said neither until he answered. He picked "1.0 is the full launch"
  (04:25 UTC); a docs-only pull request after this one writes it in. Default taken, to change with his word: the themed
  updates follow 1.0, their numbers his to set. The 0.2 to 0.5 labels came off the update headings; the one link to
  them, PLAYTEST's Extraction note (› 0.3 · Modes Update), names the new heading. Older rulings stay as history.
- **An installed 0.1 Beta 3 can't read "1.0 RC 1"** as a version (its pattern has no RC), so its newer-build check
  can't refuse an RC save; the per-store versions still guard it. Shipped code, so a KNOWN_ISSUES row (Save).
- **Dates:** README, ROADMAP and HANDOFF give the tag's date, 2026-12-01; the changelog heading keeps the fold's date,
  2026-11-30, as the release page already shows it.
- **The owner's checklist moves on:** the 54 checks still open on `0.1-beta3-checklist.md` (N25 to N72, A1 to A6) are
  carried word for word to `1.0-rc1-checklist.md` in the shared files, new checks from N73; the Beta 3 list is marked
  closed. `docs/PLAYTEST.md`, HANDOFF and project memory point at the new list.
- **Archive check** (step 6): `docs/PLAYTEST.md`'s twelve task sections merged between the Beta 1 and Beta 2 tags (OB1
  to BP13, 8 KB) move word for word to `docs/archive/0.1-beta/PLAYTEST-beta2.md`, named in `docs/archive/README.md`;
  the three records that pointed at a moved heading (SQ1, TQ1, TQ2) name the archive file. PLAYTEST is still 112 KB:
  what stays is the standing checks per system, live. `docs/DECISIONS.md` (187 KB) waits on task DA1 as before;
  `docs/KNOWN_ISSUES.md` (54 KB) was swept by BP14 and holds open issues; `docs/ASSETS.md` is the live asset list.
- **Reviews (this second pull request):** QA Pass (three tests: `version.gd` against `tools/version.sh` on 17 forms,
  the Windows number rising Dev, Beta, RC, release, and a Beta 3 save loading in RC 1); performance Pass (version
  calls only at boot, run start, Settings › About, the bug report and save load).

| Attempt | Critic | What it asked |
|---|---|---|
| 1 | 7/8 Retry | The note named a title screen there isn't; a PLAYTEST link to a renamed ROADMAP heading; Early Access written as his ruling; the wiki's 1.0 section after the updates; long lines |
| 2 | 7/8 Retry | "Full launch" still in the changelog note (it feeds the wiki's Patch Notes); three new lines over 120 columns |
| 3 | on this head | |
