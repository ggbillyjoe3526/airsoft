# BS1 · Subway's Plant The Bomb sites in the south train and on the north track bed, its defenders spread

**Review:** 3 attempts · critic Accept 8/8 · qa Pass · performance Pass

The owner's note of 2026-11-29, item 3: "The Subway map feels unbalanced/too easy. At least for Plant the Bomb mode.
The area in which the bomb can be planted is on the platform and extends out slightly over the platform. Also, enemy
bots tend to group up so it's easy to quickly wipe out their entire team." A concept report measured three layouts
(https://claude.ai/artifact/3FAVihgtN4ApyQrZGRQtm8, files in the shared `maps-redesign/subway-ptb/`) and he picked
"Option 2, full package" on its card.

## Attempts

| Date | Attempt | Worker model | checks | Critic | Retry reason |
|---|---|---|---|---|---|
| 2026-11-29 | 1 | Opus 5.5 (build thread) | lint, wiki, 37 touched test files | Retry 5/8 | QA and performance read before the spreading became Subway's; the leash and retakers had no behaviour test, the smoke guard passed without the change; North tunnel respawns unmeasured; personalities unshown; "second car, two doors" (it is the first car, one open door); Subway A/D Hard on the band's floor; the Balance row stale |
| 2026-11-29 | 2 | Opus 5.5 (build thread) | lint, wiki, 45 touched test files | Retry 5/8 | the leash's test read a helper, not the bot; "second car" left in a test's header; the record's attempt count; the sharded balance runs' seeds not shown |
| 2026-11-29 | 3 | Opus 5.5 (build thread) | lint, wiki, touched test files; CI | Accept 8/8 | – |

## What was found

- **The defenders bunched because their posts did and their respawns walked to the nearest lane.** Lanes n and sp
  ended on the same two points (B's east side), s and np on the stair's foot and the east passage, so six defenders
  stood on three spots; and `RoundPlanner.rejoin` sent a respawned bot to the lane passing nearest its spawn, so every
  respawn from the east passage joined the same two posts. Bot against bot at Normal the defenders' median distance to
  their nearest teammate was 2.5 m (the attackers' 8 m), 26 % of their time in a group of four or more.
- **The old sites were one huddle apart.** Both 3.5 m rings stood on the platforms just east of the lower hall's
  doors, out over the platform edge, 14.6 m apart: the attackers took 58 % at Normal (32 seeds).

## The change

- **Sites** (`tools/subway/layout.py` `BOMB_SITES`): A inside the south train's first car, beside flag A (37, 10.75, a
  1.6 m ring, the car's width; in at the car's open door or along the train from the second car's); B on the north track bed west of the works wagon (32.5, -10.75,
  1.75 m), a step off the platform. The plant rings draw from the data (pictures in the shared
  `pipeline/runs/BS1/attempt-1/`).
- **Posts**: lanes n, m, s and sp end on new points spread round both sites (np as before); no two lanes' posts
  within 3 m. Attack / Defend's poles are unchanged; its defenders hold the same new posts.
- **Respawns**: the Tunnel end's forward spawns are East passage, South train east and North tunnel (North platform
  east went), spots 2 m apart where the floor allows (`build_map.forward` takes a half spacing). The respawn panel
  gains a fourth key, Smoke's (`HudRespawn.KEYS`, `PlayerInput.spawn_pick`), so the player can pick the third.
- **Bots** (Plant The Bomb on a field whose map sets `bombDefendersSpread`: Subway): a respawned defender takes the
  lane fewest of its team in play hold (`RoundPlanner._emptiest_lane`), a defender's leash is
  `plant_defend_search_radius` 8 m (12) and with respawns `plant_respawn_retakers` 3 (6) go for a planter
  (`BotPlant.spreads`, `BotConfig.for_map`).

## Balance (bots against themselves, 6v6)

| Figure | Before (BP13, main) | After |
|---|---|---|
| Subway PTB Normal, attackers (32 seeds) | 61.1 % ±3.2 | 49.8 % ±3.2 (241 rounds) |
| Subway PTB Normal, defenders' nearest teammate (median) | 2.5 m | 5.8 m |
| Subway PTB Normal, defenders' time in a group of 4+ | 26 % | 15.5 % |
| Subway PTB Easy, attackers / clock run-outs (16 seeds) | 54.7 % ±4.4 | 44.8 % ±4.6 / 14.7 % ±3.3 |
| Subway PTB Hard, attackers / clock run-outs (16 seeds) | 52.9 % ±4.5 | 41.9 % ±4.4 / 25.8 % ±3.9 |
| Subway A/D Normal, attackers / clock run-outs (32 seeds) | 61.2 % ±2.2 (64 seeds) | 49.6 % ±3.2 / 50.4 % ±3.2 (244 rounds; ceiling 62 %) |
| Subway A/D Easy, attackers / clock run-outs (16 seeds) | 50.4 % ±4.6 | 59.0 % ±4.5 / 41.0 % ±4.5 (122 rounds) |
| Subway A/D Hard, attackers / clock run-outs (16 seeds) | 51.5 % ±3.2 | 40.7 % ±4.6 / 59.3 % ±4.6 (113 rounds) at the scale's 13.3 s wait; **45.3 % ±4.6 / 54.7 % (117 rounds) at Subway's own 14.8 s**, kept |

How the figures were played, each match on its own seed so none repeats (shards ran side by side on the cloud's four
cores; the reports and the scratch runners are in the shared `pipeline/runs/BS1/`):

- Plant The Bomb at Easy and Hard, and Depot's and Woodland's at Normal: `tests/balance/balance_run.gd` as committed,
  seeds 1 to 16.
- Plant The Bomb at Normal: the concept's recorder (`sb_probe.gd`, attempt-3 folder), four shards of 8 from a first
  seed it takes, seeds 1 to 32.
- Attack / Defend: `balance_run.gd` with one local change (`sb_balance_run.gd` and its diff, attempt-3 folder): the
  first seed from `SB_FIRST`, so shard k plays seeds from k x n + 1 (Normal four shards of 8: 1 to 32; Easy and Hard at
  13.3 s two of 8: 1 to 16; Hard at 14.8 s four of 4: 1 to 16). Its report's header still prints "seeds 1 to n", the
  count, not the range. The counts above add up each level's shards.

± is one standard error, as the balance report gives it (`tools/balance.sh`; Normal's Plant The Bomb figures and the
spacing from the concept's recorder, `maps-redesign/subway-ptb/prototypes/sb_probe.gd`, on the same seeds). The
concept's own measure of main on that recorder was 57.8 % (230 rounds).

Depot's and Woodland's Plant The Bomb play as before (their maps don't set `bombDefendersSpread`): with the three bot
changes on every field they measured 36.8 % ±4.3 and 37.3 % ±4.5 for the attackers and Woodland ran out the clock in
44.1 % of rounds (16 seeds each, Normal), so the changes are Subway's alone.

## Decisions

- **The owner's pick and its reach**: `docs/DECISIONS.md` › Maps and modes, Subway's Plant The Bomb sites (BS1).
- **The spreading is a map's switch, not the mode's** (`bombDefendersSpread` in the map file, beside `botSight`):
  measured above on Depot and Woodland, where it handed the defenders too much.
- **A fourth respawn key, Smoke's (4)**: the next number key; while out nothing can be thrown, and the pick takes the
  press so no smoke is readied on coming back.
- **Subway's Hard Attack / Defend defender wait 14.8 s** (`data/maps.md` Defender respawn at Hard; blank, the scale's
  13.3 s, before): the new posts left Hard attackers on the band's floor at 13.3 s (40.7 %); BP13 measured 15.2 s on
  the old posts at 63.2 %, so a step between. `test_bp11.gd` and `test_bp13_part2_qa.gd` pin the new value.
- **The personalities keep their posts**: a respawned defender takes the emptiest lane, then holds its own post on it
  (deep, or forward on the draw, `RoundPlanner.defend_points`; `test_the_personalities_hold_their_own_posts_on_the_emptiest_lane`).
- **North tunnel's spots stand at x 51.9 and 53.9**: the concept's 54.9 stood in the works container (55 to 59).

## Known issues left

- Subway's South train east stands 12.9 m from site A: an attacker arming the bomb there shuts it (`docs/KNOWN_ISSUES.md`,
  the forward spawns' row).
- Watch Subway Attack / Defend at Hard: 45.3 % on 16 seeds at its new 14.8 s wait (`docs/KNOWN_ISSUES.md` Balance row).
- Watch Subway PTB Hard: the clock ran out in 25.8 % of rounds (band ≤ 25 %, within noise) with the attackers at
  41.9 %; Subway's Hard bomb defender wait (5 s, `data/maps.md`) is the lever.
- QA's nav probe (the grid alone, no lifts) found no route from the track-bed spawns to some platform posts, the same
  from main's start area. Measured in play instead (`idle.py` and its figures in the shared run folder, the 32 Normal
  matches): of 407 respawns at North tunnel the median bot was 6 m clear of it in 1.5 s and one stayed over 10 s; at
  East passage and South train east the bots that stayed are holding the posts that stand within 6 m of them. So the
  bots walk out; `_emptiest_lane` doesn't check a lane can be reached, which no run has met.
- `_emptiest_lane` counts the bots only: the player has no lane, so a bot may take the lane the player defends.
