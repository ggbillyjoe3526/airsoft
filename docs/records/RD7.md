# RD7 · The 0.1 release: the same game as 0.1 Beta 3

**Review:** `project.godot` changes (config), so the three review agents run (CLAUDE.md §6); the rest is docs. See the
pull request's Review line.

## Decisions

- **The owner's word** (2026-12-02): "I made a mistake. The next version is "0.1" not "1.0". Begin working on
  releasing "0.1". This is not an RC. "0.1" is exact same as 0.1 Beta 3." It replaces his 1.0 RC 1 card (2026-12-01)
  that #422 and #423 wrote into the docs.
- **No Early Access label** (his card, 2026-12-02: "Does 0.1 open Early Access, as the original plan had?", answered
  "No, 0.1 is a plain release"). The rest of the 2026-10-12 plan comes back: themed updates after 0.1 (planned as 0.2
  to 0.5, the next shipped takes the next number), then 1.0, the full launch (his card, 2026-12-01).
- **`config/version` reads "0.1"**, so a source run and the tagged build both name it. `tools/version.sh`: name 0.1,
  tag `0.1.0`, Windows number 0.1.3.0 (above 0.1 Beta 3's 0.1.1.3), not a pre-release.
- **No gameplay change.** Since the `0.1-beta.3` tag (566164f) `main` changed only docs, the version name and the
  version reader's RC stage (#422, #423). The RC stage in `tools/version.sh` and `game/core/version.gd`, and its tests,
  stay: they are correct, cost nothing and only read names; no build uses an RC unless the owner names one. The
  KNOWN_ISSUES Save row about Beta 3 not reading "1.0 RC 1" goes, since no RC build will ship.
- **The plan docs** go back to their wording at 566164f where #422 and #423 changed them (CLAUDE.md §6,
  `docs/PROCESS.md` › The stages and The order, `docs/ROADMAP.md`'s release path, What 0.1 is, the 0.1 section, the
  themed updates with their 0.2 to 0.5 numbers and 1.0, the wiki's Roadmap and Development), with Early Access taken
  out and 0.1 named as Beta 3's game. The renamed headings are "0.1: the first public release" and "After 0.1: the
  themed updates"; the links to them are fixed, and PLAYTEST's Extraction link names "0.3 · Modes Update" again.
- **The notes:** `changelog.d/release-candidate-name.md` (1.0 RC 1 is next) is deleted unreleased, since no RC came. A
  four-line Highlights note was folded by `tools/changelog.sh release` into `CHANGELOG.md` › 0.1 (2026-12-02): the
  first public release, the same game as 0.1 Beta 3, saves and settings carry on, Settings › About names it. Copy:
  `/mnt/project-files/release/0.1-release-notes.md`.
- **The status docs** (README, ROADMAP's Where we are and Builds table, HANDOFF, the wiki's Getting Started file
  names) name 0.1 and `0.1.0` before the tag, as RD4 to RD6 did; the post-tag pull request fixes the date if it differs.
- **The owner's checklist** is now `/mnt/project-files/playtest/0.1-checklist.md`: `1.0-rc1-checklist.md` carried
  word for word with its header renamed (54 open, new checks from N73); the RC list is marked replaced.
- **No new test.** QA (Pass) added one for a Beta 3 save loading in 0.1; it passed with the old "1.0 RC 1" name too,
  so it could not fail without this change, and `test_newer_orders_builds` (0.1 after its Betas) and the RC save test
  already cover it. It was taken out; the version tests and the files that read the version pass (230 tests).
- **After the tag:** the post-tag pull request sets `config/version` to the next build the owner names (0.1.1 for
  fixes, or a themed update's first Dev build), checks the release's three downloads and runs the archive check.

## After the tag (2026-12-02)

The owner published `0.1.0` on d8820e4 on 2026-12-02 at about 14:43 UTC and named the next build 0.1.1 on his card
("Name the next build after 0.1?", answered "0.1.1 (fixes)"). This second pull request is `docs/PROCESS.md` ›
Releases, steps 4 to 6:

- **`config/version` reads "0.1.1"** (step 4): `tools/version.sh` gives tag `0.1.1`, Windows number 0.1.3.1 (above
  0.1's 0.1.3.0), not a pre-release. It touches `project.godot`, so the three review agents run. The ruling is in
  `docs/DECISIONS.md` › Versions; ROADMAP, HANDOFF and the wiki's Roadmap name 0.1.1 next. The tag date (2026-12-02)
  matched what the first pull request wrote, so the status lines stand.
- **The release itself** (step 5): Release run 46905902396 on `0.1.0` passed (all four jobs). The release "Airsoft
  0.1" (published 2026-12-02 14:43 UTC) is not a pre-release and is the repository's latest, with
  `Airsoft-0.1.0-Windows-Setup.exe` (133 MB), `Airsoft-0.1.0-Windows-Portable.zip` (155 MB) and
  `Airsoft-0.1.0-Linux.zip` (146 MB), and its notes are `CHANGELOG.md` › 0.1. The installed Windows game played the
  smoke match (`[smoke] ok frames=4798`) and its log names "Airsoft 0.1" (the workflow's title check, installer number
  0.1.3.0), then uninstalled cleanly.
- **The archive check** (step 6): PLAYTEST's last own task list from Beta 3 (ZS1) moved word for word to
  `docs/archive/0.1-beta/PLAYTEST-beta3.md`, named in `docs/archive/README.md`. `docs/DECISIONS.md` (188 KB) stays task
  DA1's; KNOWN_ISSUES (54 KB) is all open rows; ASSETS (82 KB) is the register of every shipped external asset
  (CLAUDE.md §4), all live.
- **The owner's checklist** is carried word for word to `/mnt/project-files/playtest/0.1.1-checklist.md` (54 open, new
  checks from N73); the 0.1 list is marked closed.
- **Changelog note:** `changelog.d/next-build-0-1-1.md` (the changelog agent), written as 0.1.1's own release notes.

| Attempt | Verdict | What it asked |
|---|---|---|
| 1 | 6/8 Retry | The release run's result recorded before it finished; the changelog note in dev-status voice |
