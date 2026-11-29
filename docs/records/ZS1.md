# ZS1 · Aim while running with ALT, and Z spots any enemy under the crosshair

**Review:** pending

The owner's playtest notes (2026-11-29), items 1 and 2 (item 3, Subway's layout, went to another thread).

## Attempts

| Date | Attempt | Worker model | checks | Critic | Retry reason |
|---|---|---|---|---|---|
| 2026-11-29 | 1 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 8: at night a near miss in the crosshair's gap still met the dark; counted bush leaves still hid a body the crosshair reached (KNOWN_ISSUES LF1 row); probe never measured near misses; a DECISIONS line over 120 columns |
| 2026-11-29 | 2 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 6, 8: the dark exempted over the whole 4° cone, so tapping Z across the dark woods marked bots nobody could see; a teammate in front hid the enemy in the docs but not end to end |
| 2026-11-29 | 3 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 8: the 1° night frame left out the dynamic crosshair, so a bot inside the cross opened on the move (AEG running: a 2.3° gap) was not spotted at night; docs claimed it was |
| 2026-11-29 | 4 | Opus 5.5 (build thread) | ✓ | pending | – |

## Decisions

- **1, right click while running.** Cause: PC1's sprint-first rule (`PlayerInput.fill`) let go of the sight every
  tick the sprint key was held going forward, so a right click did nothing. Now whichever of aim and sprint went down
  last wins while both are held (`_aim_over_sprint`, set by the aim press, cleared by the sprint press, an inactive
  tick and `release`): aim pressed during the run brings the sight up, the movement walks you while it is up (its own
  rule: aiming rules out the sprint), and letting it go with ALT still held runs on. ALT pressed while aiming still
  runs (PC1). Toggled, the sight stays up until toggled off or ALT is pressed again. ALT still lets go of walk, crouch
  (AltGr's Ctrl) and lean while you aim: the owner's PC1 point was that ALT stands you up. DECISIONS › Movement.
- **2, Z "doesn't work sometimes".** Measured with the new `tools/crosshair_spot_probe.gd` (LF1's
  `tools/spot_probe.gd` asks only the cone). Bot matches of 70 s on every field, mode and time of day; twice a second
  each team 0 character looks straight at knee, hip, chest, head and either side of the chest of every enemy within
  the ping's 120 m, counted where the first thing the line meets is that enemy with nothing drawn in front. Before:
  Woodland at night missed 51.8 to 82.6 % of those looks, nearly all the bots' night sight (10 m under the trees, 25 m
  in the moonlit open); by day 1.5 to 9.6 % on every field: the crosshair on legs or an arm with chest and head
  hidden, on the legs up close (more than 0.5 m off the chest), or the cone picking another enemy.
- **The fix.** `Spots.under_view` first takes the enemy the crosshair is on (`on_crosshair`: the first hit volume along
  the view within reach, no level surface in front as sight meets it, the drawn props and leaf cards), with no view
  cone, no night rule and no counted bush depth: the view reaching their body is a gap the player sees them through
  (attempt 2, closing LF1's KNOWN_ISSUES row: 0.8 % of Woodland looks met counted leaves where the drawn plant showed
  the enemy). A teammate first under the crosshair hides whoever is behind them: the tap spots nobody (attempt 3).
  Then the cone: framed in the crosshair (`Spots.framed_deg`, attempt 4) with the bots' sight rules but not the dark
  (`Pings.enemy_under_view` and `BotSenses.visible_part` take `dark`; pings and bots unchanged), else the old
  spot_cone_deg (4°) with the dark too. The frame is the gap the HUD draws (`Accuracy.crosshair_spread`, now shared
  with the HUD: two standard deviations of the replica's spread at the spread_scale, so it opens on the move) plus
  `PingConfig.spot_dark_arm_deg` 0.4° for the default cross's 7 px arms at 1080p and 87°, at least
  `spot_dark_cone_deg` 1° (the default static cross reaches 11 px, about 0.62°; with the sight up no crosshair shows),
  at most spot_cone_deg. A bot inside the cross is spotted at night as by day; a tap past it in the dark is no sweep
  for bots nobody can see. DECISIONS › Comms.
- **After** (attempt 2's run): 0 misses in 3,045 looks on a body. Near misses (0.45 m beside the chest either side,
  0.35 m beside the head, meeting no body, at an enemy whose chest the game's sight test sees, the dark apart): 1,715
  looks; 0 to 0.4 % marked nobody or another at night in Woodland, 0 to 9.7 % by day, nearly all "another enemy
  marked" (two bots side by side: the cone takes the one nearer the line). "Seen" in the probe is the game's own sight
  test, not a picture of the screen; how it matches what the owner sees at night is check N71. At night, looks off the
  chest of an enemy past the bots' night sight, meeting no body, 0.5°, 1.5° and 3° either side (attempt 4, Woodland,
  three modes): inside the frame 465 looks (315 with the spotter moving), all marked; past it 442 (139 moving), none
  marked. Attempt 2's dark exemption over the whole cone would have marked them all, attempt 3's fixed 1° none of
  the moving ones past 1°.
- **What still hides them** (Claude's defaults): smoke deeper than `smoke_see_through` (the probe's lines through it
  still miss: the cloud is what the player sees there), a teammate first under the crosshair, and a flash's dazzle.
  A near miss still wants the chest or head seen past walls, bushes and smoke. A walk-off's body is passed by the
  crosshair (it is fading out; QA's test), and a view through the gap between a body's chest and head capsules goes on
  to the cone, as a BB would fly it.
- **Cost.** One spot walks the characters once (`Hitbox.may_touch` skips all but those near the line), builds at most
  a few hit volumes and casts one sight ray and a smoke check; reused volume and ray, nothing allocated.
- `tests/unit/test_bp13_part2_qa.gd.uid` comes along: Godot wrote the missing uid on import (CLAUDE.md §9: commit
  `.uid` files).

## Known issues left

- None. Closed: KNOWN_ISSUES › Bots, Spotted marking nobody where counted leaves met the enemy the drawn plant showed
  (LF1).
