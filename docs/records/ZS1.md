# ZS1 · Aim while running with ALT, and Z spots any enemy under the crosshair

**Review:** pending

The owner's playtest notes (2026-11-29), items 1 and 2 (item 3, Subway's layout, went to another thread).

## Attempts

| Date | Attempt | Worker model | checks | Critic | Retry reason |
|---|---|---|---|---|---|
| 2026-11-29 | 1 | Opus 5.5 (build thread) | ✓ | pending | – |

## Decisions

- **1, right click while running.** Cause: PC1's sprint-first rule (`PlayerInput.fill`) let go of the sight every
  tick the sprint key was held going forward, so a right click did nothing. Now whichever of aim and sprint went down
  last wins while both are held (`_aim_over_sprint`, set by the aim press, cleared by the sprint press): aim pressed
  during the run brings the sight up, the movement walks you while it is up (its own rule: aiming rules out the
  sprint), and letting it go with ALT still held runs on. ALT pressed while aiming still runs (PC1). Toggled, the sight
  stays up until toggled off or ALT is pressed again. ALT still lets go of walk, crouch (AltGr's Ctrl) and lean while
  you aim: the owner's PC1 point was that ALT stands you up. DECISIONS › Movement.
- **2, Z "doesn't work sometimes".** Measured with the new `tools/crosshair_spot_probe.gd` (LF1's
  `tools/spot_probe.gd` asks only the cone; this one bot matches on every field, mode and time of day: twice a second each team 0 character looks straight at knee, hip, chest, head and either side of the chest of
  every enemy within the ping's 120 m, counted where the first thing the line meets is that enemy with nothing drawn in
  front). Before: Woodland at night missed 51.8 to 82.6 % of those looks, nearly all the bots' night sight (10 m under
  the trees, 25 m in the moonlit open); by day 1.5 to 9.6 % on every field: the crosshair on legs or an arm with chest
  and head hidden, on the legs up close (more than 0.5 m off the chest), or the cone picking another enemy. Now
  `Spots.under_view` first takes the enemy the crosshair is on (`on_crosshair`: the first hit volume along the view,
  no level surface in front as sight meets it, within reach), with no view cone and no night rule; then the old cone.
  After: 0 misses in 3,045 looks (Depot, Woodland day and night, Subway; Elimination, Attack / Defend, Plant The Bomb).
- **What still hides them** (Claude's defaults): a bush deeper than `foliage_see_through` beyond `close_awareness` and
  smoke deeper than `smoke_see_through` (the leaves or the cloud are what the player sees there; 2 to 43 looks a match
  went through them), a teammate first under the crosshair, and a flash's dazzle. The forgiving cone off every body
  keeps the bots' sight rules, the dark too, so a near miss at night is no sweep for hidden bots. DECISIONS › Comms.
- **Cost.** One spot walks the characters once (`Hitbox.may_touch` skips all but those near the line), builds at most
  a few hit volumes and casts one sight ray, a leaf and a smoke check; reused volume and ray, nothing allocated.

## Known issues left

- None.
