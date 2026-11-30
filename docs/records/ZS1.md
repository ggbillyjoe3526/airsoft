# ZS1 · Aim while running with ALT, and Z spots any enemy under the crosshair

**Review:** 18 attempts · critic Accept 8/8 · qa Pass · performance Pass

The owner's playtest notes (2026-11-29), items 1 and 2 (item 3, Subway's layout, went to another thread).

## Attempts

| Date | Attempt | Worker model | checks | Critic | Retry reason |
|---|---|---|---|---|---|
| 2026-11-29 | 1 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 8: at night a near miss in the crosshair's gap still met the dark; counted bush leaves still hid a body the crosshair reached (KNOWN_ISSUES LF1 row); probe never measured near misses; a DECISIONS line over 120 columns |
| 2026-11-29 | 2 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 6, 8: the dark exempted over the whole 4° cone, so tapping Z across the dark woods marked bots nobody could see; a teammate in front hid the enemy in the docs but not end to end |
| 2026-11-29 | 3 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 8: the 1° night frame left out the dynamic crosshair, so a bot inside the cross opened on the move (AEG running: a 2.3° gap) was not spotted at night; docs claimed it was |
| 2026-11-29 | 4 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 8: the night frame was the default dynamic cross at 1080p and 87°, not the one on screen: a static cross on the move framed far wider than drawn, a long-armed cross or FOV 110 narrower |
| 2026-11-29 | 5 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 6, 8 (past the four tries: the owner's ruling, keep fixing until the critic passes): with the sight up through a 6× scope the 1° floor sat about 106 px off the reticle, so a tap well beside a bot in the dark marked them; a record line over 120 columns |
| 2026-11-29 | 6 | Opus 5.5 (build thread) | ✓ | 7/8 Retry | check 7: `Spots.place`'s doc still named the old cone rule over the line that now calls `under_view` |
| 2026-11-29 | 7 | Opus 5.5 (build thread) | ✓ | 8/8 Accept | – |
| 2026-11-30 | 8 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 6 (the owner's reach ruling, 250 m): at night 250 m marked bots the screen showed as solid fog past 140 m |
| 2026-11-30 | 9 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 7, 8: the night reach's basis assumed linear fog (Godot's is a smoothstep: a quarter shows at 100 m, not a third); 100 m read as the owner's call in N71 and DECISIONS; lines over 120 columns |
| 2026-11-30 | 10 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 8: the crosshair on a bot faint in the haze 100 to 125 m off marked nobody; N71 over 120 columns; changelog and wiki said "as far as you can see" with 100 m |
| 2026-11-30 | 11 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 8: a lit torch is drawn through the haze, so its holder past 125 m was seen but not spotted; the reach rested on the fog formula with no picture (the record wrongly said the cloud could not draw one) |
| 2026-11-30 | 12 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 7: a tap on a side-on torch's glare met no body; the probe drew torches square on only; a doc on the wrong function; the probe's .uid missing |
| 2026-11-30 | 13 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 7: the lens ball sat 0.23 to 0.31 m off where the figure draws the glare (no side offset, crouch and pitch not followed); the class doc left out the torch |
| 2026-11-30 | 14 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 7: the Sniper Rifle's lens sat 0.15 to 0.20 m off and leaned pistols 0.08 to 0.13 m; the probe sampled one kit; the cell doc claimed 0.08 m for every stance |
| 2026-11-30 | 15 | Opus 5.5 (build thread) | ✓ | 6/8 Retry | checks 1, 7: the fit was of still figures only: walking 0.09 to 0.14 m off, sprinting 0.20 to 0.28, reloading 0.15 to 0.21; a laser-fitted GBB Pistol not sampled; the record said sprinting draws as standing |
| 2026-11-30 | 16 | Opus 5.5 (build thread) | ✓ | 7/8 Retry | check 1: the glare met on the drawn camera's ray was met again on the tick's, which trails it (a strafe, a turn since, a shot's recoil), so a tap dead on it could mark nobody; the probe gave both the same ray |
| 2026-11-30 | 17 | Opus 5.5 (build thread) | ✓ | 7/8 Retry | check 1: the lag allowance (4°, 0.4 m) left out the pick's own ball, so a tap on a close glare's edge while strafing could mark nobody; the probe re-aimed the trailing tick at the glare, so its shift added no angle |
| 2026-11-30 | 18 | Opus 5.5 (build thread) | ✓ | 8/8 Accept | – |

## Decisions

- **1, right click while running.** Cause: PC1's sprint-first rule (`PlayerInput.fill`) let go of the sight every tick
  the sprint key was held going forward, so a right click did nothing. Now whichever of aim and sprint went down last
  wins while both are held (`_aim_over_sprint`, set by the aim press, cleared by the sprint press, an inactive tick
  and `release`): aim pressed during the run brings the sight up, the movement walks you while it is up (its own rule:
  aiming rules out the sprint), and letting it go with ALT still held runs on. ALT pressed while aiming still runs
  (PC1). Toggled, the sight stays up until toggled off or ALT is pressed again. ALT still lets go of walk, crouch
  (AltGr's Ctrl) and lean while you aim: the owner's PC1 point was that ALT stands you up. DECISIONS › Movement.
- **2, Z "doesn't work sometimes".** Measured with the new `tools/crosshair_spot_probe.gd` (LF1's
  `tools/spot_probe.gd` asks only the cone). Bot matches of 70 s on every field, mode and time of day; twice a second
  each team 0 character looks straight at knee, hip, chest, head and either side of the chest of every enemy within
  the ping's 120 m, counted where the first thing the line meets is that enemy with nothing drawn in front. Before:
  Woodland at night missed 51.8 to 82.6 % of those looks, nearly all the bots' night sight (10 m under the trees, 25 m
  in the moonlit open); by day 1.5 to 9.6 % on every field: the crosshair on legs or an arm with chest and head
  hidden, on the legs up close (more than 0.5 m off the chest), or the cone picking another enemy.
- **The fix.** `Spots.under_view` first takes the enemy the crosshair is on (`on_crosshair`: the first hit volume
  along the view within reach, no level surface in front as sight meets it, the drawn props and leaf cards), with no
  view cone, no night rule and no counted bush depth: the view reaching their body is a gap the player sees them
  through (attempt 2, closing LF1's KNOWN_ISSUES row: 0.8 % of Woodland looks met counted leaves where the drawn plant
  showed the enemy). A teammate first under the crosshair hides whoever is behind them: the tap spots nobody (attempt
  3). Then the cone: framed in the crosshair with the bots' sight rules but not the dark (`Pings.enemy_under_view` and
  `BotSenses.visible_part` take `dark`; pings and bots unchanged), else the old spot_cone_deg (4°) with the dark too.
  The frame is the crosshair as the player's screen drew it (attempt 5): `Hud.crosshair_reach_deg`
  (`CrosshairDraw.reach`: a cross's arm tips, a ring's edge, a dot's half, at the gap drawn, open with the spread when
  dynamic; `reach_deg` turns it into degrees at the view's FOV and zoom), handed to `PlayerInput.spot_frame_deg` each
  tick before every fill and carried by the Spotted (`PlayerCommand.spot_frame_deg`, `GameEvent.frame_deg`) to
  `Spots.frame_cone_deg`, which keeps it within spot_cone_deg and at least `dark_floor_deg`: `spot_dark_cone_deg` 1°
  as the screen shows it (with the sight up no crosshair shows; a dot is a fine mark), so through a magnifying optic
  it narrows with the zoom (attempt 6: at 6× a sixth of a degree). A Spotted carrying none (a bot, a test, the probe)
  frames the default dynamic cross from the simulation (`Spots.framed_deg`: `Accuracy.crosshair_spread`, now shared
  with the HUD, plus `spot_dark_arm_deg` 0.4°; the floor alone with the sight up). A bot inside the cross is spotted
  at night as by day; a tap past it in the dark is no sweep for bots nobody can see. DECISIONS › Comms.
- **After** (attempt 2's run): 0 misses in 3,045 looks on a body. Near misses (0.45 m beside the chest either side,
  0.35 m beside the head, meeting no body, at an enemy whose chest the game's sight test sees, the dark apart): 1,715
  looks; 0 to 0.4 % marked nobody or another at night in Woodland, 0 to 9.7 % by day, nearly all "another enemy
  marked" (two bots side by side: the cone takes the one nearer the line). "Seen" in the probe is the game's own sight
  test, not a picture of the screen; how it matches what the owner sees at night is check N71. At night, looks off the
  chest of an enemy past the bots' night sight, meeting no body, 0.5°, 1.5° and 3° either side (attempt 4, Woodland,
  three modes; the bots' Spotted frames the default dynamic cross): inside the frame 465 looks (315 with the spotter
  moving), all marked; past it 442 (139 moving), none marked. Attempt 2's dark exemption over the whole cone would
  have marked them all, attempt 3's fixed 1° none of the moving ones past 1°.
- **What still hides them** (Claude's defaults): smoke deeper than `smoke_see_through` (the probe's lines through it
  still miss: the cloud is what the player sees there), a teammate first under the crosshair, and a flash's dazzle. A
  near miss still wants the chest or head seen past walls, bushes and smoke. A walk-off's body is passed by the
  crosshair (it is fading out; QA's test), and a view through the gap between a body's chest and head capsules goes on
  to the cone, as a BB would fly it.
- **Reach (owner, 2026-11-30: "Can spotting reach 176m? If the player can see a bot they should be able to spot it").**
  `PingConfig.spot_reach` 250 m by day, as far as the view draws (`ViewConfig.far`; a test reads the shipped
  play_tuning.tres), for the crosshair, its frame and the cone alike; a ping keeps its 120 m (`reach`). At night the
  haze ends the view first: night_lighting.tres is Godot's depth fog, `smoothstep(20, 140, d)` (the shader's own
  formula, density 1, curve 1), so a body shows through by 1 - fog: 38 % at 90 m, 26 % at 100, 16 % at 110, 7 % at 120,
  4 % at 125, 2 % at 130, none at 140. The crosshair on a body reaches `spot_night_crosshair_reach` 125 m
  (Spots.crosshair_reach_in), where the fog passes 95 %; a tap beside a body (the frame and the cone) only
  `spot_night_reach` 100 m (Spots.reach_in), where a quarter still shows, so Z sweeps no haze for bots it hides.
  Measured in pictures (attempt 11's critic): new `tools/night_haze_probe.gd` draws Woodland at night (Forward+ on
  lavapipe under xvfb, the default settings) down a line clear to 160 m, a bot square on at each distance, with and
  without the figure; over the figure's box, the largest brightness step it adds (0 to 255) and the share of pixels past
  3: 60 m 40 and 14 %, 90 m 17 and 12 %, 100 m 10 and 14 %, 110 m 5 and 7 %, 120 m 3 and 0, 125 m 2 and 0, 130 m 1, 140
  m 0. So an unlit body fades out between 110 and 120 m: 125 m on the crosshair errs a few metres generous (a tap must
  still meet the body), and beside one 100 m is where it still shows. A lit torch (its glare and beam skip the fog,
  torch_beams.gd), largest step by distance: facing the eye 180 or more at every distance to 160 m; back-on 157 to 184
  (the light it throws ahead shows past the body); side-on 41 to 60 to 100 m, 6 at 110 m and nothing from 120 m (in the
  probe's line, a lane between spruces, the beam runs straight into the trees beside it). So at night a lit torch's
  holder is met as far as `spot_reach` (`Torch.lit`), by their body or by a tap on their glare where the screen drew it:
  when the tap is sent, the play scene reads the lit torches off the figures (`SpotGlare.pick`, at
  `TorchBeams.torch_at`, the very place the glare is drawn) and the command carries the one the crosshair meets with the
  camera's eye and aim it was met on (`PlayerCommand.spot_glare_*`, as it carries the crosshair's drawn reach). The
  simulation takes it while its holder is lit and the lens within `spot_glare_hold` (1.5 m) of their eye, meets the 0.25
  m ball again on that camera ray (`Spots._glare_t`), orders it against the bodies by how far along the tick's own aim
  it lies and runs the sight and smoke checks to the lens itself. The tick's ray is not asked to meet the ball: it
  trails the drawn frame (a strafe at run speed 0.07 to 0.21 m, a frame's turn 0.1 to 0.2 m at 150 m, a shot's full
  recoil where the camera eases it), enough to pass a 0.25 m ball by; attempts 16 and 17 met it there, then allowed 4°
  or 0.4 m for the lag, which left out the ball itself. Attempts 13 to 15 fitted a copy of the figure's pose in the
  simulation instead (`Spots.lens_point`); each still stance came within 0.06 m, but a walk, a sprint and a reload moved
  the drawn glare 0.1 to 0.28 m off it and every new clip or part would again, so the fit is gone.
  `tools/torch_lens_probe.gd` poses real figures and taps their drawn glare from a camera 6 m off, side-on, through
  `SpotGlare.pick` and `Spots.under_view` (not the play scene's tick): every replica the bots carry (seeds 11 to 15 at
  Hard: AEG Rifle, Compact SMG, Sniper Rifle, the GBB Pistol with and without a laser under its torch, Cyber Pistol; the
  Pump Shotgun's kit is indoor-only) in 14 states (still, pitched ±0.8, crouched, leaned either way, raised at the
  ground, walking at three points of the stride, sprinting, reloading at 0.2, 0.5 and 0.8). Aimed at the glare's middle
  and at its edge (0.24 m off), each from the camera and from a tick 0.21 m aside, on the side away from the lens, its
  aim turned 0.4°: spotted in all four in 84 of 84; with no glare given, in none. The glare sat at most 1.10 m from the
  eye (the Sniper Rifle raised). Long lines in the woods run into trees, so the probe looks from close; `test_zs1.gd`
  taps a glare at 160 m from a tick 0.25 m aside and 0.1° past it, and a glare's edge at 3 and 6 m from a camera 0.21 m
  aside, through `Simulation.step`. The glare hangs off the body when they are turned away; the frame and the cone are
  unchanged. Side-on past 110 m that ball is more generous than the picture, but a tap must still meet a quarter-metre
  ball, so it sweeps nothing. Check N71 asks the owner to judge a bot just visible 90 to 130 m off. Attempt 8 had 250 m
  at night, which marked bots the screen showed as fog. `Pings.enemy_under_view` hands its own reach to the sight test
  when longer. Only the player taps Spotted, so the bots' play is unchanged.
- **Cost.** One spot walks the characters once (`Hitbox.may_touch` skips all but those near the line), builds at most
  a few hit volumes and casts one sight ray and a smoke check; reused volume and ray, nothing allocated.
- `tests/unit/test_bp13_part2_qa.gd.uid` comes along: Godot wrote the missing uid on import (CLAUDE.md §9: commit
  `.uid` files).

## Known issues left

- None. Closed: KNOWN_ISSUES › Bots, Spotted marking nobody where counted leaves met the enemy the drawn plant showed
  (LF1).
