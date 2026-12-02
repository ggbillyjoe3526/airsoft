# Decisions

The owner's rulings and the project-wide decisions still in force. Every task must respect them: if one has to change,
ask the owner first, then replace its line.

A task's own tuning values and small defaults don't go here; they go in its record, `docs/records/<id>.md`. Rulings
dated before 2026-10-18 come from the browser game: the task ids they cite (M85, MG1 and the rest) are its records, in
`legacy/browser/docs/records/`. History before 2026-10-08 is in `legacy/browser/docs/archive/0.1-dev/DECISIONS.md`.
Rulings cut to their decision on 2026-10-17 keep their full wording, with the reason and the numbers, in
`legacy/browser/docs/archive/0.1-beta/DECISIONS.md`: grep it for the reason behind a value. Rulings that only applied to
the browser build (Vite, WebGPU and WebGL, the play link, browser storage, its CI) were cut in the move to Godot; the
browser repository's `docs/DECISIONS.md` at tag `0.1-beta.1` keeps them.

Line format: `- **What was decided (owner, 2026-10-07).** Why, or the detail that matters.` A decision that wasn't the
owner's carries only its date: `(2026-10-04)`. A new line goes at the end of its section. A ruling that replaces another
replaces its line; the old one stays findable in the archive or in git. Keep a line to its decision and the detail that
binds; the rest goes in the task's record. When this file nears 50 KB, move superseded rulings to `docs/archive/`.

## Engine and stack

- **The game moves from the browser to an installable desktop game built with Godot and Blender, in a new repository
  (owner, 2026-10-18).** The same game, not a sequel; a new repository rather than a fork. Design, rulings, data,
  layouts, models and the gameplay code as a reference carry over. `ggbillyjoe3526/Airsoft-Next` is the repository
  (since renamed `ggbillyjoe3526/airsoft`); the old `ggbillyjoe3526/Airsoft` was frozen at `0.1-beta.1` and read only,
  is no longer on GitHub (its name now opens this repository), and its handover pack is in
  `legacy/browser/docs/handover/`.
- **The stack (owner, 2026-10-18: "go with defaults").** Godot 4.7.2 stable, GDScript with static typing everywhere,
  the Forward+ renderer and Jolt physics (built in). The simulation ticks at 60 Hz with physics interpolation; the
  camera and aim follow every rendered frame. Tests are GUT 9.7.1, run headless; lint is gdlint (gdtoolkit 4.5.0).
  Windows first (an Inno Setup installer and a zip), Linux builds from CI, macOS later.
- **The physics engine sits behind the simulation's `WorldQuery` and `CharacterMover` (owner, 2026-10-18).** The
  simulation never calls Jolt directly, so it still runs headless in tests.
- **Bot navigation is the browser game's layered nav grid, ported (owner, 2026-10-18).** A 0.2 m grid built from the
  map's blocks, with one node per floor, not recast (2026-09-30): maps are box-built, so a grid is exact, and the bots'
  routes, drop rules and vault links are tuned to it.
- **The browser game's gameplay code and tests stay in `legacy/browser/` as the reference to rewrite from (owner,
  2026-10-18).** Hidden from Godot by its `.gdignore`, read only, and deleted at 0.1 (the first public release).
  **Removed early, on 2026-11-05 (owner, before tagging 0.1 Dev 2, to keep the size down):** every path under
  `legacy/browser/` that a doc names is read from git at the tag `0.1-dev.1`, where the folder is unchanged.
- **Infrastructure comes from the owner's other Godot project, katanashotgun (owner, 2026-10-18).** Its session hook,
  setup-godot action, CI shape, GUT, gdlint, smoke test, release workflow and Inno Setup installer, version and
  changelog scripts, licence notices, crash-safe save files, settings, the sound cue and voice pool system, perf
  overlay, shader prewarm and quality caps. None of its gameplay, look, gore or fonts.

## Product and scope

- **Single-player against bots only: no multiplayer, networking, servers or matchmaking (owner, 2026-09-30; confirmed
  2026-10-03, "absolutely none").** The simulation stays command-driven and deterministic, so it stays testable.
- **Design rules (owner, 2026-10-01).** Movement and positioning matter more than weapon stats. Replicas differ
  mechanically (loading, cycling, sound, handling), never in damage: one hit is one hit. Every field is built to a
  checklist: cover, barricades, buildings, windows, doorways, choke points, flanking routes, objectives, dead zones and
  spawn areas.
- **Progression is levels: matches give XP, and each level unlocks replicas and gear for good (owner, 2026-10-13).**
  Parts are trade-offs, never a damage upgrade.
- **Friendly hits count (2026-09-30).** Custom matches can switch it off.
- **Public in 0.1: Depot's modes, Easy to Hard, Woodland and Pro (owner, 2026-10-05).** Every public map, mode and
  difficulty multiplies beta's work. Extraction stays dev until the Modes Update (`docs/ROADMAP.md`). Woodland, built
  in full at step 26 as a Dev-only map (owner, 2026-10-24), is public since 2026-10-29 and stays greybox through the
  Blender step; Neon Heights is cut (Maps and modes).
- **Cut features (owner, 2026-10-05).** Supply weekends and dated events; the Tone mapping choice; tracer BBs as an
  option (glowing BBs do it); Bomb and Intel grab; Free-for-all and the overshooting rule; cosmetic gear as its own
  system; a separate progression plan.
- **Late features go last (owner, 2026-10-22).** The overtime flag, the tutorial, pings, asking for a magazine, bot
  callouts and adaptive difficulty are built after Woodland (`docs/ROADMAP.md` › Build order, step 27, one step since
  2026-10-24), so the
  core systems (match info, minimap, sound, bots) come first.
- **No Blender step in 0.1 Dev 1 (owner, 2026-10-29).** Step 28 is scrapped: modelling Depot now is wasted if the
  map is redesigned. After step 27 the owner playtests, a feedback and bug pass follows, then he tags 0.1 Dev 1. 0.1
  Dev 2 redesigns Depot and Woodland and dresses them with CC0 assets; Blender work starts when he says, Depot's
  models first, then Woodland's. This replaces the 2026-10-22 ruling that made Blender step 28 (archived). 0.1 Dev 2 also brings basic smoke and flash
  bombs, thrown by bots too; the CO2 sound grenade, rigs and pouches and the rest stay in 0.2.
- **The Blender step covers Depot, human figures and replicas only (owner, 2026-10-24).** Step 28 models Depot's assets
  (with the range's, which lives in Depot; the tutorial was dropped on 2026-10-25), the human figures with your
  first-person arms and hands, and the replicas, attachments and accessories. Woodland stays greybox, and robots (a Dev
  Easter egg) keep their placeholder.
- **Deferred features are one step, then Blender (owner, 2026-10-24).** After Woodland, the overtime flag, the
  tutorial, pings, the magazine hand-off, bot callouts and adaptive difficulty are one step 27, in the order its plan
  sets; the owner's Blender work (step 28, formerly 32) starts once step 27 is done.
- **No tutorial and no adaptive difficulty (owner, 2026-10-25).** "I want to completely remove the tutorial from the
  game. The player can learn how to play at their own pace in practice modes." and "I also want to remove adaptive
  difficulty. I'll focus on the preset difficulties." Neither was built in this game; step 27 keeps the overtime flag,
  pings, the magazine hand-off and bot callouts, and step 28 models the range's assets with Depot's but no tutorial's.
  The tutorial's older rulings below stay as history.
- **Kept features (owner, 2026-10-05).** Grenades (Replica Update) and skins (Progression Update), with greyed Loadout
  placeholders; suppressor sounds (Replica Update); Capture the Flag as a possible Modes Update mode.
- **The Dev 6 playtest's additions and removals stand (owner, 2026-10-16).** Added: an in-match hop-up control, a
  home-screen fullscreen button (replaced 2026-10-19: no title-screen button; F11 and Alt+Enter, and Settings ›
  Display's Window mode), one feed with a placement setting, and WON or LOST at a round's end. Removed: resting
  on cover, the Voices setting, and the Skins option (it moves into Colour).
- **Extraction (Modes Update): solo against bots, more and more aggressive opponents, quicker and closer waves, a
  longer extract timer and no respawn (owner, 2026-10-06).**
- **Battle royale (Modes Update, dev first) is an experimental dev mode, the exception to the Free-for-all cut (owner,
  2026-10-06).** His answers on loot, zone and pay: `legacy/browser/docs/archive/0.1-dev/ROADMAP.md`.
- **The code is MIT-licensed, copyright "ggbillyjoe3526" (owner, 2026-10-05).** Third-party assets keep their own
  licences (`docs/ASSETS.md`).
- **Libraries, tools and assets follow `docs/ASSETS.md` › Adding a library or tool, and never anything on its Do not
  use list (owner, 2026-10-18).** No GPL or LGPL code in the game; dev code never ships. Every build ships
  `THIRD_PARTY_NOTICES.txt`, regenerated by `tools/make_notices.gd` (CI fails if it is stale), and shows the licences
  from a credits screen.
- **0.1 is the browser game's 0.1 as the owner's rulings define it (owner, 2026-10-18).** Depot (Elimination, Attack /
  Defend, custom matches), Easy to Hard and Pro, Woodland (night play, the weapon torch, glowing BBs, 5v5 / 6v6), the
  AEG Rifle, GBB Pistol and Cyber Pistol (the level cap), loadout and attachments, levels and the Armory, squad orders,
  settings, comfort and accessibility. Extraction waits for the Modes Update, as ruled 2026-10-05; Neon Heights is cut
  (2026-10-29). Dev 1 is the core slice: Depot, the AEG and GBB Pistol, bots, Elimination.

## Versions, releases and branches

- **After 0.1 comes 0.1.1 (owner's card, 2026-12-02).** "Name the next build after 0.1?", answered "0.1.1 (fixes)":
  fixes, balance, performance and polish from his playtests, tagged `0.1.1`.
- **After 0.1 Beta 3 comes 0.1, the same game, not an RC (owner, 2026-12-02).** "I made a mistake. The next version is
  "0.1" not "1.0". Begin working on releasing "0.1". This is not an RC. "0.1" is exact same as 0.1 Beta 3." This
  replaces his 1.0 RC 1 card (2026-12-01) and restores the 2026-10-12 and 2026-10-18 plan below: 0.1 (tag `0.1.0`) is
  the first public release, the themed updates follow, and 1.0 is the full launch (his card, 2026-12-01: "1.0 is the
  full launch"). **0.1 is a plain release with no Early Access label** (his card, 2026-12-02: "Does 0.1 open Early
  Access, as the original plan had?", answered "No, 0.1 is a plain release"), in place of 2026-10-12's "0.1 opens Early
  Access" below. There is no Beta 4. `tools/version.sh` keeps reading RC names (stage 2 of the Windows number, between
  Beta 1 and the release 3), unused unless he names one; 0.1's Windows number is 0.1.3.0.
- **0.1 Dev 3 builds the map models; the Modes Update waits (owner, 2026-11-07).** "Depot and practice range models
  are Dev 3. Potentially also Woodlands map models", and "modes update is deferred until later". The league and cup
  idea (`docs/IDEAS.md`) is noted for Dev 3 but is not built until he says.
- **Names read "0.1 Dev 5" and "0.1 Beta 1" with no "v"; tags are `0.1-dev.5`, `0.1-beta.1`, `0.1.0` (owner,
  2026-10-05).** A GitHub release is titled "Airsoft 0.1 Dev N". Policy: `docs/PROCESS.md`.
- **The number is the product, the stage its state (owner, 2026-10-01).** Everything up to the first feature-complete
  game is 0.1: Dev builds, then Beta builds, then 0.1 (tag `0.1.0`) as the first stable public
  release. Never move to 0.2 because a phase ends.
- **Dev builds continue until the owner calls the game feature complete; Beta then adds no features (owner,
  2026-10-06).** Beta is fixes, QoL, balance, refinement and polish.
- **Only full releases are tagged, and only the owner creates tags (owner, 2026-10-01).** After he tags, the release
  checklist is due in the next pull request (owner, 2026-10-03): `docs/PROCESS.md › Releases`.
- **The release path: 0.1 Dev builds, then 0.1 Beta, then 0.1 (tag `0.1.0`) opens Early Access; themed updates
  follow; 1.0 is the full launch (owner, 2026-10-12).** Early Access is feature complete but light on content. The updates (Replica,
  Modes, Maps, Progression: planned as 0.2 to 0.5; more can follow) come in an order the owner picks; version numbers
  only go up, so the next update shipped takes the next number.
- **This project's versions restart at 0.1 Dev 1, in this format (owner, 2026-10-18).** Its first build is tagged
  `0.1-dev.1`; the browser repository's tags, up to `0.1-beta.1`, stay that game's history.
- **The sequence is 0.1 Dev 1, Dev 2, Dev 3 …, then 0.1 Beta 1, Beta 2 …, then 0.1 (owner, 2026-10-18).** "The first
  playable build will be tagged as "0.1 Dev 1" … and then finally on to 0.1." The first public release is named 0.1;
  its tag keeps the 2026-10-05 form, `0.1.0`.
- **A release's version comes from the owner's tag (owner, 2026-10-18); between releases `config/version` names the
  build being made (owner, 2026-10-30).** The release workflow writes the tag's name into the build, exports Windows
  and Linux and publishes a pre-release with notes from the changelog. Once a tag is out, the release checklist's pull
  request sets `project.godot`'s `config/version` to the next name ("Update the game to version 0.1 Dev 2"), so a
  source run and a dry-run build name the build being made, not the one already released.

## How work runs

The pipeline's protocol is `pipeline/README.md`; its policy `docs/PROCESS.md`.

- **Every change is a pull request from a new branch made from the latest `main`; never push to `main` (owner,
  2026-10-02).** Each pull request is merged by its own thread once CI is green and, for code, the review agents
  passed (owner, 2026-10-16: "You should be merging. Not me").
- **When unsure about a design decision, ask the owner first; for a small detail, pick a default and record it with a
  one-line reason in the task's record (owner, 2026-10-02).** A check that can only pass by changing an acceptance
  criterion goes to the owner at once (owner, 2026-10-06).
- **Every task runs through scripted gates and a binary critic (owner's design, 2026-10-04).** The gates (`tools/check.sh`
  locally, the same checks on CI) decide; the critic judges only on green gates, with eight pass/fail checks. Four
  attempts, then auto-accept at 6 of 8 with checks 1 and 2 passing, else a report to the owner. **Replaced
  (owner, 2026-11-22: "make the critic agent harsher"):** the critic accepts only at 8 of 8, traces five edge cases
  and has hard fails (`.claude/agents/critic.md`); no near-miss re-run, no auto-accept, a task is fixed until it passes.
- **Every code change gets all three review agents: critic, QA and performance (owner, 2026-10-16: "I need everything
  to go through a critic agent, qa agent, and performance agent").** Any pull request touching code, config, assets or
  gameplay data is marked ready and merged only once each says Pass and its description's `Review:` line gives the
  verdicts (CI checks it). Docs-only changes skip them.
- **Agents run only where they can change the outcome, from the gate's own summaries (owner, 2026-10-06, to save
  tokens).** The triage agent runs only for a failure the summary can't place; a near miss was re-run on Opus only when
  its failed check was a judgment (no near-miss re-run since 2026-11-22). The triage and changelog agents run on Haiku 5.5, pinned by
  full id (`claude-haiku-5-5`; owner, 2026-10-08).
- **A bug pass follows each batch of feature pull requests, before the owner's playtest (owner, 2026-10-04).** Claude
  starts it only when he says go (`BP<n>`; `docs/PROCESS.md`).
- **Live docs hold only the current state; finished history moves word for word to `docs/archive/` (owner, 2026-10-05
  and 2026-10-06).** Archived files are never edited. House style: `docs/PROCESS.md › Writing docs`.
- **Each task keeps one record file, `docs/records/<id>.md` (owner, 2026-10-06, to save tokens).**
  `docs/KNOWN_ISSUES.md` stays the shared list of open issues.
- **QA may commit its own tests of the pipeline's code, beside the module, but no other pipeline file (PF3,
  2026-10-17).** A pipeline task gets QA like any code change; the gate's own tests stay out of QA's reach.
- **Fable 5.1 runs only with the owner's explicit approval, asked for each time, and only where it would do
  significantly better than Opus (owner, 2026-10-08).** It costs far more; candidates are audits and reviews of a major
  architectural change or redesign. Other jobs keep their models (`docs/PROCESS.md › Models`).
- **Each pull request adds one changelog note, `changelog.d/<short-name>.md`, in player words, never an edit to
  `CHANGELOG.md` (owner, 2026-10-18, with katanashotgun's scripts).** `tools/changelog.sh release` folds them
  into `CHANGELOG.md` at release.
- **The game has a GitHub wiki for players and developers, kept current as the game changes, like katanashotgun's
  (owner, 2026-10-25).** Its pages live in `docs/wiki/` and are reviewed in pull requests; tables and Patch Notes are
  generated from the data and changelog notes by `tools/wiki.py`, and `.github/workflows/wiki.yml` publishes on every
  merge. A change players notice updates its page in the same pull request (`docs/PROCESS.md`). Dev content appears
  only on Roadmap, Development or under In development; robots never (WK1 default, following the robots ruling).

## Art direction and graphics

- **The audit's look questions (owner, 2026-11-14, AUD1).** On pictures, by number: yes to a faint glow of their own
  colour on Subway's running tunnels' arch while Lamp light is off (`StationLook.arch_fill` 0.3) and on the platform
  vaults on every preset (`vault_fill` 0.2); yes to the doors, the roof's steel and lamps and the light fixtures
  taking the props' wear; yes to a cheaper replica grain on Mesh detail Low; yes to the range's sandbags, toilet and
  tote rebuilt rounder (AUD1's rebuild failed the models rule; RM2 rebuilt them, 2026-11-15); yes to Dev › Retro filter snapping your replica and the BBs and its haze reaching 110 m. No
  to figures lit by the baked light of the room they stand in for 0.1 Dev 3 (a player in shade is harder to see), to
  a rifle laid along the pack's diagonal, to the Cyber Pistol's thumb straightened and to the magazine change's
  fingers. The three performance trades that change the look (out-of-view figures posed every fourth frame,
  Woodland's night shadows to 50 m, Ultra's figure lamp shadows under the nearest lamps only) wait until one of his
  frame times needs them.
- **First-person hands (owner, 2026-11-12, HA1).** "When not aiming down sight with a rifle only the player's left
  hand should be visible … When aiming down sight no hands should be visible. For pistols, the player should hold the
  pistol with two hands … When aiming down sight on a pistol the hand should only be slightly visible." So: rifles sit
  nearer and lower at the hip (`ViewModelConfig.hip`), the right hand under the screen's foot, the left hand's
  fingers under the handguard ("only the thumb of the left hand"); aimed, a rifle's hands are drawn out of view
  behind it and never faded ("the hands should not fade out of view ... At most a small tip of the players left hand
  thumb can be visible"; `ArmsTuck`, `aim_tuck`), a pistol keeping what lies just under the sight line
  (`aim_hands_hint`, `aim_hint_below`: he chose "tops of the hands only" over whole solid hands and over a fainter
  edge, on pictures of each); your pistol is held in both hands, tight, the left fingers out of sight over the right
  hand's and the right thumb resting on the left hand (the arms model's `<id>_two_Hold`). His third look: "the
  forearm/wrist for the rifle hold is bent in an unnatural way. The arm and wrist should be straight" (the support
  arm lies on the hand's own line, close along the rifle: `hold_tables.py` `GUARD` `upper`); a pistol's left hand is
  "pressed against the handle/grip", no gap seen over the sights; and the "Cyber pistol should have same grip as gbb
  pistol", its thumb sticking out as the GBB's does (`CYBER_RIGHT`). His fourth look: "Wrists are slightly too
  thick holding rifles" (half of the earlier thickening stands), "The thumb should be resting against the replica"
  (it lies up on the handguard's side), and "With a vertical grip the index finger should be under the replica and
  around the grip. Angled grip should be held similar to the vertical grip" (both a fist round the grip:
  `VERTICAL_LEFT`, `ANGLED_LEFT`). His fifth look (2026-11-13): "Move the hand up the vertical grip a bit more so
  more fingers grip it" (a fist 10 mm higher; his sixth, 04:22, asked for the fourth look's fist "further up the
  grip (with fingers wrapped around the grip and the thumb resting on the near side)", and his seventh, 05:28, on
  its pictures: "That is still bad. Go back to the previous one", so the vertical grip's hold is the fourth look's
  and stays), and "With no grip Move the left hand back and closer to the magazine on the rifles. If you need to
  move more of the forearm out of view that's ok" (4 cm back on the AEG, to the magazine well's front, 28 mm on the Sniper and 7 mm on the Compact SMG, each as
  far as its magazine lets the palm stay on the replica; the forearm lower in the view). "Keep that version"
  (06:34, of the vertical grip's fourth-look hold). The pistols' size at the hip (08:38, on a picture of three
  distances beside his reference shots, the reviewer having found them small): he chose "25 cm, clearly larger" over
  keeping 34 cm and over 29 cm, so both pistols sat 25 cm from the eye, on the same line from it as his place of
  2026-11-06 (`ViewModelConfig.hip`; replaced by HA2 below). The bare hands (14:01, on the repainted skin in game): "Remove the white
  finger nail tips, make the tendons more subtle", and of the skin's texture "Keep the texture as is": the nails have
  no white free edge and a faint moon, the tendons a little under half their shade and height
  (`skin.NAIL_TONE`, `MOON`, `TENDON_FORM`, `TENDON`); of that picture, "Perfect" (14:17). The AEG's far side (21:21, on a card: its
  handguard is too short for four fingers behind its front end with the hand where he approved it): he chose "Keep it
  as approved" over turning the hand across with the wrist bent, so on the side only a bot shows one fingertip rests
  about 1 cm past the handguard's end. Default taken: the bots stay one-handed on pistols (HG1 below; they copy
  `<id>_Hold`).
  His reference pictures are other games' and set hand placement and framing only; the art is our own.
- **Pistols at the rifles' place; your shoulders stay put through an inspect (owner, 2026-11-15, HA2).** "make the
  pistol take up less space on screen. it should roughly be same scale/angle as rifle" (replacing his 25 cm pick
  above) and "when inspecting rifles the player can see the end of the arm models". Both pistols sit low on the right
  as the rifles do, 35 cm from the eye, turned 0.15 rad in so their side shows (`ViewModelConfig.hip`, `hip_turn`,
  gone as the sight comes up); the reload move follows, so a reload crosses the same share of the screen as before,
  and an inspect turns from the new place. Inspected, the arms no longer turn rigidly with the replica: each
  shoulder stays where your body has it (coming only as near as the hand needs to keep hold) and the elbow's way with
  it (`ArmsTuck`, both sides), so a sleeve's cut-off end never turns into view, checked at the widest field of view on
  a 21:9 screen. Defaults taken: 35 cm and 0.15 rad from pictures beside the AEG and the Compact SMG at the hip; he
  called the pictures "perfect" (11:50) and added "the pistol ADS shows the hand fading, it shouldn't do this", so
  aimed a pistol's hands are drawn whole (`aim_hands_hint` empty; it replaces his HA1 pick of the tops only).
- **Bots hold replicas as the first-person arms do; pistols one-handed (owner, 2026-11-06, HG1).** The bots' hands
  copy the first-person holds he approved (`assets/models/arms/arms.glb`), so a change to a first-person hold changes
  the bots' too: the right hand high on the grip, index on the trigger, thumb along the grip's left side ("the thumb
  needs to be on the left of the handle/grip … I gave reference photos for a reason"). A pistol is held in one hand
  ("only one hand for the pistol"). The bots keep their own simpler gloves ("keep it as then. that's fine").
- **No rifle sling; replicas out of the hand are worn (owner, 2026-11-05, HS1).** "i don't like the rifle sling. remove
  it completely. the player should just hold replicas in their hands. pistols are holstered and rifles (and any other
  weapon) can just be clipped onto the plate carrier/belt or whatever when Holstered". The pistol sits in the belt
  holster; the rifle rests directly on the backpack (owner, 18:01: "the rifles are floating. They should be holstered
  directly onto the backpack"), or on the carrier without one. A rifle longer than the pack, like the sniper, stands
  past its ends, with no straps (owner, 19:14). Robots have no holster, so theirs isn't drawn (robots get no further
  work).
- **Every graphic is an engine feature, never map-exclusive (owner, 2026-10-04: "All maps use the same engine").**
  Lighting, sky, effects, materials, prop styles and every Graphics setting live in the renderer and read from map
  data. No map name appears in render code; maps that don't use a feature draw exactly as before (pinned by tests).
- **Art direction v3: a bold, vibrant palette with grit (owner, 2026-10-05).** Valorant is the main reference, with
  Marathon's blocky geometry and Breath of the Wild's colour and light. No bare faces. Maps get set dressing only.
- **Art direction from 0.1 Dev 2: stylised, Valorant's forms with Breath of the Wild's light (owner, 2026-10-29).**
  Valorant's shapes and Breath of the Wild's soft light and rim light only; clean surfaces; a vibrant palette with no
  dominant colour; no grass. The target picture is project files `concepts/art-direction/06-valorant-botw-v3.jpg`.
  `docs/ART.md` is rewritten to it at the start of 0.1 Dev 2; 0.1 Dev 1's look is unchanged.
- **Art direction from 0.1 Dev 3: "Sunlit Concrete", Counter-Strike-leaning naturalism (owner, 2026-11-09).** He
  asked for "more realistic and gritty with less bold vibrant colours. Think Valorant or Counterstrike and less
  marathon/breath of the wild", for the whole game ("Not just depot but the full game"), and picked direction B of
  three Depot concepts (project files `art/concepts/depot-gritty-v1/`). Real light (no cel bands), a warm sun, a dark
  neutral shade, paint at 60 % of its colour, real material grain and light wear; team colours stay the loudest.
  It replaces the Dev 2 look; `docs/ART.md` is rewritten to it. Built in steps SL1 to SL4 (`docs/records/SL1.md`).
- **Woodland's foliage is cut-out leaf cards on photo bark (owner's ask, 2026-11-21, WQ1; the way taken by default).**
  He asked for "better quality leaves/branches" and "better textures" on every Woodland model. The crowns, spruces,
  ferns and bushes stand alpha-cut leaf cards from one leaf sheet over smaller dark cores, and the limbs and the
  structures take CC0 photo detail (ambientCG) over their palette paint, which replaces the Dev 3 trees' "solid leaf
  clumps, no leaf cards". Every model keeps its bounds, budget and collider, and the bushes keep LF1's measured cover.
  So the trees' shapes stay WT1's, measured against the photos only where gameplay allows (default, WQ1): the pines'
  crowns start 2.6 m up (WoodsConfig.crown_clear, over a standing player) and fill their blocks' boxes, so their bare
  boles are longer and crowns shorter than the photos'; their upper bark stays golden tan, not the photos' orange (no
  orange outside a team's, ART.md › Team colours); the thicket spruces stay closed cones with no sky between tiers
  (a thicket stops sight, TV1 and LF1).
- **Live ray tracing is not planned (owner, 2026-11-09).** Ultra gets baked path-traced light first ("Baked path
  tracing first"), then he dropped live ray tracing ("Never mind the live raytracing").
- **Ultra keeps its live bounce light; no baked path-traced light (owner, 2026-11-10, PT1).** A path-traced lamp
  bake of the walls and floors was near invisible beside Ultra's scene bounce (Depot's hall is mostly models); offered
  that, full lightmaps or stopping, he chose "Stop here, keep live bounce". The Ultra push ends after step 4.
- **The art direction is game-wide and is about colour and look, not content (owner, 2026-10-31).** "Just because
  something isn't in the art direction doesn't mean it can't appear." Depot, Woodland and every later map use the same
  look, as shared code (`LookConfig`, the shared light): `docs/ART.md` › A map in the look.
- **The graphics scale a long way (owner, 2026-10-31).** Low holds 60 FPS on a reasonably modern low-powered gaming PC
  (it was a low-spec laptop); Ultra gets as close to ray- or path-traced light as Godot allows, for a card like his RTX
  5090: SDFGI bounce light, screen-space reflections over probes, volumetric haze, contact-hardening shadows.
  Temporal smoothing stays off on every preset (it smears BB streaks). `data/graphics.md`, `docs/ART.md` › Light.
- **The owner's six reference pictures are the art direction target (owner, 2026-10-18).** Plywood barricades with
  zone letters, coloured containers, hard cases, floodlight masts and towers, in day, golden-hour and night light,
  with first-person arms and toy replicas: `docs/ART.md` › The target, pictures in `docs/art/references/`. Where they
  disagree with an earlier ruling, the earlier ruling holds unless he changes it.
- **The owner's answers on the references (owner, 2026-10-18).** Team colours stay off props: no orange prop (cones
  are yellow), blue props a navy or steel blue darker than Alpha's. Figures keep the team-colour plate carrier and wear
  lighter, mixed clothing, not all-dark kit and masks. Your arms match your figure and equipped skin, bare or gloved,
  with a team-colour armband. The towers, walkways and fuselage are scenery out of reach until Depot's rework (step 25)
  reviews them. Arms and hands are realistic and drawn in the game's style, which never means lower quality.
  `docs/ART.md` carries each.
- **Models are built at desktop quality, not the browser's (owner, 2026-10-18: "since this is no longer a web game
  can we increase the quality of models").** Figures, first-person arms, replicas and props get the raised budgets in
  `docs/CC0_ASSETS.md` › Size limits, with LODs so distance and Low pay less. High's 250k triangle target from the
  browser game rises to 1.5 million until a Godot baseline sets the real line; Low keeps its 60 FPS floor and draws
  figures at their middle detail.
- **Models spend their triangle budget on detail (owner, 2026-11-05: "as much detail as possible within the
  budgets").** A model aims close to its budget in `docs/CC0_ASSETS.md` › Size limits, about 95 % (38,000 of 40,000
  is reasonable); it need not hit it exactly.
- **Arms and hands are modelled as realistically as possible (owner, 2026-10-18).** His arm and hand study
  (`docs/art/references/arm-hand-anatomy.jpg`) is the target for anatomy, skin and natural grips on replicas, for his
  art pass and the shared rig standard: `docs/ART.md` › Arms and hands.
- **Look settings (owner, 2026-10-05).** A Robots setting mixes humans and robots on both teams; off makes everyone
  human. **Robots are a Dev-only Easter egg (owner, 2026-10-24):** the game is humans only, the public Looks › Robots
  row goes, and Settings › Dev › Robots (off by default) mixes them in as before (RB1). A Realistic colours setting. Eight two-tone replica colour schemes, picked per replica in Customise.
- **Torches cast shadows on High and Ultra only; Low keeps its beams (owner, 2026-10-06).** The laser beam stays off on
  every preset (owner, 2026-10-05): a beam with no dot stops short of what it points at.
- **The Retro look is public (owner, 2026-10-06), then back on the Dev tab since the Dev 6 playtest (owner,
  2026-10-16; ST1).** It changes only the picture.
- **What you see is what stops you and your BBs (owner, 2026-10-05).** Art never strays more than 8 cm from its
  collision block, so trunks are straight posts. Sloping ground is one heightfield shared by physics, BB rays, nav and
  the mesh.
- **Night is one lighting preset that every night map shares (2026-10-04).** Earth, wood and faces stay readable under
  the game's AgX tone mapping, held by a night swatch test (2026-10-24, WL3). Under
  night Medium's shadow map follows the view. A bake keeps the day sun it was baked under in its hash, so night never
  marks it stale, and draws its sky share alone at night. Fires and lanterns are yellow-white, at least 20° of hue from
  every team colour; there is no night brightness setting (owner, 2026-10-24: the recommended defaults). As built
  (WL3): the playing preset's one night flag drives every night system; the night horizon is a grey-blue, since a
  saturated night blue reads as Alpha where the skyline fades into it; the real lights on the nearest pools follow the
  Mesh detail row (Low 0, Medium 2, High and Ultra 4) until a Graphics row of their own; a map's light of no kind keeps
  its own colour, while fires and lanterns take the preset's.
- **The first start picks a quality preset from the GPU name; only an automatic pick steps down, never a player's choice
  (2026-10-04).** Software rendering starts on Low. A step down happens between rounds and is never saved.
- **The Blender models are the default everywhere (owner, 2026-10-16, Dev 6 playtest item 1; BD1).** Replicas, parts
  and the rigged figures are drawn on every preset, with no switch to turn them off. Medium's Player detail is Low:
  figures drop to their middle detail beyond 6 m, as on Low.
- **The Blender figures (owner, 2026-10-10; approved 2026-10-12).** Hands hold the replica naturally; robots wear no
  vest or accessories, their team shown by colour. Your own figure is never
  drawn in first person, looking down or vaulting included (owner, 2026-10-17, Beta 1 playtest item 24; MV2). A reload
  pulls the old magazine and throws it (owner, 2026-10-11). The aim clips turn the replica through 55 % of their ±60
  degrees (BF1). Attachments sit on a sight line 3.05 cm over the rail; a parts file's optic marks its own (RM8).
- **The human and robot figures were redesigned in the owner's own Blender, from his reference pictures (owner,
  2026-10-13; RM9, RM10).** Both share the rest-on-cover and vault clips. The robot is boxy and mechanical with a visor
  head and its team colour on the arm. The human has four heads picked by figure id; its vest, armbands, patches and
  hat bands show the team colour. A BB has no glow round it; Glowing BBs keep a
  lit green ball and longer streak (owner, 2026-10-13).
- **The game's models are its own, made in Blender; there is no drop-in player model (owner, 2026-10-18).** Players,
  replicas, attachments and other assets are original Blender models built for the game. The browser game's option
  to drop a glTF model into the assets folder (M25a) doesn't carry.
- **Today's models are temporary placeholders; the owner redesigns them all in Blender at higher quality (owner,
  2026-10-18).** They were built small for a web browser. His art pass covers players, replicas, attachments and
  other assets when he starts Blender work (owner, 2026-10-29: after 0.1 Dev 1, Depot's models first); until then
  every task uses the current models.
- **Baked light is our own per-vertex bake, not LightmapGI or SDFGI (owner, 2026-10-24: take the recommended defaults;
  DP2).** LightmapGI bakes only in the editor on a GPU, so neither a cloud session nor CI could make or check it.
  `tools/bake_light.gd` bakes headless, on the engine's TriangleMesh rays: per vertex of the greybox cut into 0.5 m
  tiles, the sky it sees and one warm bounce of the sun, kept apart for step 26's night. MapLevel draws it as vertex
  colour in the same one draw call; the untiled mesh casts the sun's shadows, so the shadow passes draw no more
  triangles. A Graphics row, Baked light: off on Low (today's untiled mesh), on from Medium. Each bake holds the hash
  of what it was baked from and a test fails a stale one. Figures are not lit by it yet (KNOWN_ISSUES).
- **The skyline is one greybox mesh beyond the walls, on every map that lists it (2026-10-24: the recommended defaults;
  DP3).** A map's `dressing.skyline` pieces of the kinds built so far (shed, water tower, crane, containers, chimney,
  silo, power line, hill, watch tower, fuselage, mast) are drawn as one vertex-coloured mesh, faded toward the sky's
  horizon by distance, casting no shadow, with no collider; a piece no eye over a lane point, spawn or raised floor sees
  over the blocks is left out (MS1). Treelines join them in WL4. Site colours and greys only, no red (too near Beta's
  hue). Chimney smoke is drawn from Medium, read off the mesh detail row rather than a row of its own. The models
  replace the greybox at step 28.
- **Depot wears a temporary site dress until the owner's models (owner, 2026-10-25: "Go ahead with the depot dressing";
  DD1).** Built as the concept pictures showed, by day only. Every stand-in is drawn on its block's very box, so cover,
  collision, the nav grid and the bake are the greybox's: the blocks keep their faces (and their bake) in one site
  shader (`SiteSurface`: a finish per kind, picked by shape, photo concrete and plywood from Poly Haven, CC0), and the
  details stand at most 1.5 cm proud (container frames, crate battens, caps, coping, the skip's rim; sandbags bulge
  3 cm round a box drawn 8 cm inside them). A map opts in with `dressing.site` (Depot and the range today; Woodland
  stays greybox): its zone stencils, shade sails and bay lines. Free-standing props (cones, drums, pallets, hard
  cases) are left out: each would need a collider and would change the layout. A sail is overhead scenery BBs pass
  through, like the skyline. The day gets the dress's cumulus sky and a depth haze from 45 m; the night is unchanged.
  Low draws the same without the photo relief and fine marks. No paint within 20° of a team's hue unless dull
  (tested), so the concept's oxide red became crimson and its navy a greyed navy.
- **Map models' open surfaces face out by rule, and a test sees each from outside (owner, 2026-11-09, FS1).** The
  owner saw the sky through the Range's water tower: Blender's guess at an open drum's outside put its faces inside,
  and the game culls those as holes. Every lathe, tube and band in `tools/blender/maps/` turns its faces out through
  `vertex_paint.py` (`lathe`, `orient_loft`), and `tests/unit/test_model_faces.gd` fails a model when more than 2 % of
  rays from all round and above first meet a face turned away. New map models follow both.
- **No model holds faces lying over one another in one plane, and the model file is where that is fixed
  (2026-11-16, BP9).** The owner saw "a lot of texture/model flickering": such faces are drawn through each other in
  a pattern that crawls. After any Blender build, `python3 tools/coplanar_models.py fix <files>` sinks the lower
  sheet of each pile a hair inside its own rim (no edge moves, no mesh's bounds change: props are sized and placed by
  them), and CI fails a model that still holds one. The build scripts are not changed for it: the step is a fraction
  of a millimetre no script's author would see, and one pass covers every model. What a field lays in one plane
  (a prop on a strip, a trim on a slab) is found with `tools/coplanar_dump.gd` and judged by pictures
  (`tools/flicker_map.py`), not by the list (docs/records/BP9.md › Part 2).
- **On High a hall's lamps light it as brightly as the overhead light that stands in for them (2026-11-16, BP9).**
  The owner saw Depot "intensely bright ... in some areas". On High and Ultra the roof lamps light the hall alone; on
  Low and Medium an overhead light stands in. `RoofConfig.lamp_light_energy`, the lamps' strength while the field's
  ambient fills the shade (High), is set so the lamps together put about what the stand-in does on the open floor
  (0.9 of it in the middle of the floor's, 1.5 times it where they hang closest); at their first strength they put
  twice to nearly four times as much, the open hall drew washed out, and seen from a covered place (the Lounge, a
  container), where the eyes open up, it drew white. The haze adds nothing to it. UG2's rulings stand: wide and
  soft, no visible cone, shadows dark but readable. Re-measure when the lamps' cone, range, falloff or number change
  (`tests/unit/test_bp9_light.gd`).
- **Depot on Ultra keeps its lamps as they were (owner, 2026-11-16, BP9).** Under a roof Ultra has no fill light but
  what the lamps bounce off the hall (SDFGI), where High fills its shade with the field's ambient. Turned down as on
  High, the lamps left Ultra with a black roof and its open hall at 91 of 255 against High's 118; fed seven times
  over into the bounce light they matched High (the hall 124, the Lounge 64 with its top shelves dark). The owner
  compared that with main's pictures: "f-depot-ultra.jpg looks better before." So a hall's lamps shine at
  `RoofConfig.lamp_bounce_energy` (6, as first tuned) under the scene's bounce light (Global illumination Scene:
  Ultra) with the engine's own share in the bounce, and at `lamp_light_energy` wherever the ambient fills. Ultra's
  hall is brighter than the other presets' (162 against High's 118). Don't turn Ultra's lamps down without him.
- **The sun's shadows soften with samples, not blur alone (2026-11-16, BP9).** The owner saw "harsh/sharp shadows":
  on High a shadow's edge was 3 of the shadow map's pixels wide, so the shade under Woodland's crowns lay in
  hard-edged patches, and Medium took one sample (a hard edge). A wider blur over the same 4 samples speckles, as
  nothing smooths the picture (Edge smoothing is Off on every preset, FB2), so Softer takes 16 samples over an edge
  twice as wide and Soft 4 (`GraphicsApply.SOFTNESS`, `LightingConfig.shadow_blur` 2). Ultra keeps its sun's size
  (0.6°: sharp at a shadow's foot, soft away from it): at 1° its edges speckle and at 2° the shade under the crowns
  blurs into fog. It keeps its blur too (`LightingConfig.soft_sun_blur`, the day's 1.5): where shadows harden at
  contact the blur scales the sun's size, so the wider blur would have drawn Ultra's edges a third wider. The lamps,
  the light pools and the torch keep their filters (`LAMP_SOFTNESS`): their shadows already fall soft, and many lamps
  overlap on one spot, so each sample is paid many times.
- **A reflection probe under a roof gives reflections alone while the field's ambient fills the hall (2026-11-16,
  BP9).** A probe lights what stands in its box from its own picture of the hall, fading in over
  `LookConfig.probe_margin` (1.5 m) from each face of the box, and indoors that picture is far darker than the field's
  ambient. Subway's probes stand in their area's band of floor heights, 3.2 m tall for most, so their light peaked at
  chest height and drew a dark band along every wall. Depot's reach the roof, and where few lamps hang (the Lounge)
  lockers, a tall panel and the trusses over them drew lit at the foot and black above: 5.8 % of the view black on
  High and 7.6 % on Medium, 0.2 % and 0.9 % now. An interior probe keeps its reflections and leaves the ambient to the
  field (`AreaProbes`, `ambient_mode` off). Growing Subway's boxes past floor and ceiling instead drew the whole
  station as dark as the band (a view's middle 78 to 29). Depot's open hall measures the same on High (each view's
  middle within 4) and 5 % brighter on Medium; its crates and walls draw a shade paler and cooler, the lamps' warm
  bounce the probes pictured being gone from them, which is the owner's to judge (his checklist, N23). Under the
  scene's bounce light (Global illumination Scene: Ultra) there is no such ambient and a probe's own is light the
  shade would not have, so an interior keeps it there (`AreaProbes.set_bounce`): with reflections alone Depot's Lounge
  drew its lockers' tops and top shelves black on Ultra, and the owner kept Ultra as it was. Woodland's and the
  Range's probes are open to the sky and keep their ambient.
- **A reflection probe never captures from inside a prop (2026-11-16, BP9).** A probe captured at eye height over its
  area's middle, wherever that fell: seven of Subway's 16 sat in a kiosk, a hoarding, a locker or a wagon, six of
  Depot's 21 in a crate, a drum or a plywood wall, three of Woodland's 24 in a thicket. Each captures from the
  nearest spot of its area with `LookConfig.probe_clearance` (0.6 m) of room round it, at eye height over the ground
  there; a probe whose middle is clear keeps it. A prop placed over a capture spot moves it by itself;
  `tests/unit/test_bp9_light.gd` holds every field's.
- **A bot never picks a spot in wading water to go and look at (2026-11-16, BP9).** A route search into Woodland's
  stream was the dearest there is: 37.5 ms on average against 3.3 to the bank beside it, as a step in wading water is
  priced eight times a dry one (WS1), and one search stalled a tick for up to fourteen frames on the cloud's
  processor. The grid marks its wading nodes (`NavGrid.wade`), and neither a hunt's pick (`RoundPlanner.hunt_point`)
  nor the night's move of one out of the light (`BotWorld.out_of_light`) lands on one; the Ford and the bridges stay
  places to look at. The price of wading is as ruled. Other goals (a lane's point, an order, where someone was last
  seen) may still lie in the water: measured rare and cheap (`docs/records/BP9.md` › Part 4).
- **Ultra pushes Godot's light as far as it goes, for the whole game (owner, 2026-11-09, UG1).** "Use all of Godot's
  graphics abilities": baked path-traced-like light on Ultra only, every effect scaling down per preset, every map
  (he said twice it is not one map). Baked path tracing comes before any live ray tracing (his card answer). Built as
  shared code in five steps (`docs/ROADMAP.md`); step 1 is Graphics › Lamp light: roof lamps and a night's light
  pools as real shadowed lights, near on High, far on Ultra, off on Low and Medium (`data/graphics.md`).
- **Roof lamps light wide and soft, but their shadows stay dark (owner, 2026-11-10, UG2).** No visible cone on the
  floor or in the haze ("more wider and diffused"), and shadows still dark ("the shadows should still be dark"), yet
  readable (below). Re-tune any lamp change against both (`RoofConfig` › Lamp light).
- **No sun indoors (owner, 2026-11-10, UG2).** "There is no place for sun to get inside": on a roofed field (Depot)
  High and Ultra light the hall with its lamps alone, every lamp over the whole roof, with less sky light under the
  roof so their shadows are deep; no sun strips or shafts. Low and Medium keep the overhead light as the lamps' stand-in
  (they have no real lamps); open fields keep their sun. This replaces UG2's first build, which let the sun in at the
  rooflights. Shadows stay dark but readable: "the player should still be able to recognise objects and players"
  (2026-11-10), so the lamps are wide (70°) and overlap into one even light.
- **Depot's lamps are worn (owner, 2026-11-10, DW1).** "Some lamps aren't as bright or they flicker or one that
  doesn't work", for Depot only: the map file names each worn lamp (`roof.lamps[].state`), picked once by its builder,
  the same every match; other maps name none.
- **Eye adaptation lifts the dark and keeps the tuned look (2026-11-10, UG3; default, owner's step 3).** A Graphics
  row, on for High and Ultra: a view darker than its map's middle opens up slowly, at most three times; any brighter
  view keeps the preset's exposure, so every look the owner approved stays as it is and only tunnels and deep shade
  lift. The night keeps its tuned dark. One middle for every map (0.25): Depot's hall and Woodland's open field both
  meter above it.
- **Ultra's light is the engine's finest, High's stays as it was (2026-11-10, UG4; default, owner's step 4).** Ultra
  draws ambient occlusion and the screen bounce at Godot's Ultra quality at full size, SDFGI in 10 cm cells with the
  most rays and screen-space reflections at full size; Low, Medium and High draw exactly as before, so only the
  preset aimed at the owner's card pays.
- **Wear marks are their own graphics row, off on Low (2026-11-10, WM1; default, owner's step 4).** Oil stains,
  and tyre tracks are decals named per map (`dressing.wearMarks`) that add to the floor's procedural wear (SL1, SL2)
  rather than repeat it. Graphics › Wear marks is on from Medium (decals are clustered and faded at 40 m), off on Low
  (the modest-PC preset) and unavailable on Compatibility, which draws no decals.
- **No boot prints on the floors (owner, 2026-11-10, WM1).** The wear marks are oil stains and tyre tracks only; a
  map naming a boot trail has it left out with a warning.
- **Every figure keeps its team-colour plate carrier (owner, 2026-10-17, AX1).** The carrier reads like a site's team
  bib and is the strongest team cue at range. A civilian outfit is in `docs/IDEAS.md`.
- **The figure's face is drawn as a real one (owner, 2026-11-13, MQ3C).** "Has the players face been improved? If
  not then add that to the list of models to work on", in the pass that makes every model "more realistic". So the
  face in the eye opening is no longer the clean stylised one FA1 drew: skin with its uneven tone and pores, brows
  and lashes of single hairs, an iris of fibres, on a map of its own (2048 x 1024, four looks). Still only the
  strip round the eyes is modelled: every head covers the rest (docs/records/MQ3C.md). The goggles' lenses are a
  thin dark tint (alpha 0.11, kept over Godot's 0.1 so a lens still shades the face): the pale thicker one laid a
  grey haze over the pupils. Skin stays drier than 0.55 roughness: a lamp lights single pores as white sparks.

## Gameplay and feel

- **Hit volume is a body capsule plus a head sphere, no arms or replica (2026-09-30; owner, 2026-10-01).** The drawn
  figure is built from the same numbers; a crouched head top stays at or below 1.15 m, because crouch cover is 1.2 m.
  A test measures it against the drawn figure on every pose (M85). **Every body stops a BB (2026-10-06),** with no
  bounce off bodies.
- **The hit area is fitted to each rigged figure (owner, 2026-10-16, Dev 6 playtest; HV1, IM8).** Head, chest,
  shoulders, hips and legs sit on each figure's own bones, read from the clips as the figures load; a test holds every
  pose of both figures to M85's bar (4 % missed, 3 % thin air). A new figure must pass it.
- **The fit is baked, not read at load (HV1, 2026-11-03, default; the owner's "hits not registering").** The human's
  own animation graph is sampled by `tools/hit_fit_bake.gd` into `game/config/hit_fit.tres`, which the simulation
  blends as the graph blends its clips (no scene in the simulation, the same result on every machine);
  `test_hit_fit.gd` fails while the file is stale, so a new figure or clip is re-baked in its own pull request. Robots
  (a Dev easter egg) use the human's fit; the plywood range figures keep the built-in volume they are drawn from.
- **Hit calling stays a raised hand and a sign, with no dead rag, night light or shouted "HIT!" for now (owner,
  2026-10-06).**
- **A hit player calls HIT for 1.4 s, then walks to their team's dead zone along nav routes (2026-09-30).** Once a round
  is decided it is a cease-fire: nobody can fire and BBs in flight hit no one.
- **BB flight is built from fluid dynamics at full strength (owner, 2026-10-04).** Drag from the Reynolds number, Magnus
  lift from the hop-up's backspin, every force against the airflow. Replicas are rated like at a site, by muzzle energy
  and BB weight.
- **BBs always ricochet; the Ricochets count setting only decides whether a ricochet knocks someone out, and it is off
  by default (owner, 2026-10-03 and 2026-10-04).** A bounce knocking you out can feel unfair. Your own ricochets can
  hit you (owner, 2026-10-05). Bounces are weaker since G12 (owner, 2026-10-10): concrete gives back 0.3 of the speed
  into it, steel 0.41. The cap on the share of hits that are ricochets stays 0.25.
- **Accuracy depends on stance and movement, by one rule for bots and the player (2026-10-02).** Still and crouched is
  tightest; running, sprinting and the air are loosest. The aim locks on almost at once when you stop (owner,
  2026-10-03).
- **Walking with Shift is as steady as standing before the still bonus: ×1.0 against running's ×2.6 (owner, 2026-10-16,
  Dev 6 note 29; MV1).** Crouch-walking stays steadier than walking and shakier than standing still.
- **You can fire while sprinting, less accurately (owner, 2026-10-13, Dev 5 playtest note 9).** Sprint spread ×3.5
  (walking ×1.15, running ×2.6), each shot kicks 1.5 times as hard; no lockout after a sprint. The replica comes up in
  0.06 s and stays up 0.35 s after the trigger is let go. A vault still holds fire 0.3 s after it. Bots still stop
  sprinting to fight.
- **Walk is Shift (slow, quiet) and sprint is Left Alt (owner, 2026-09-30);** running, sprinting and landing make noise
  bots hear, walking does not. Wind is one breeze per match from the seed, 0.3 to 1.8 m/s, moving BBs only (2026-10-04).
- **Each field has its own weather (PH1, 2026-11-12; the owner's physics audit, defaults taken).** `data/maps.md`
  gives a field the share of the match's breeze that reaches it (Wind: 0 indoors, so Depot's and Subway's BBs fly
  straight) and its air by day (Air, °C; a night in the open is 8 °C colder). Replicas are rated at 20 °C, as on a
  chrono; the field's air sets its density for every BB (a few per cent), and a gas replica's energy follows it at
  1.2 % a °C (about 1 fps a °F), never past its site limit. Depot and the Range stay at 20 °C, so what the Loadout
  says is what they shoot. The pause menu and the field cards' tooltips say the weather. Left out on purpose, fun over
  simulation: a BB taking its shooter's own speed, a canted hop-up curving shots, gas cooling down in rapid fire, rain
  and humidity (`docs/records/PH1.md`).
- **The site limit is read with the BBs loaded (PH1, 2026-11-12),** as a real chrono reads joules with your own BBs:
  a heavier BB's extra energy (`bb_energy_exponent`) stops at the limit too. The Loadout loads 0.20 to 0.40 g (was
  0.30 g); each hop-up lifts only so much, so each replica has a best weight.
- **A BB meets a moving body where both were at the same moment of the tick (PH1, 2026-11-12).** `BBStep` tests the
  BB's path less the body's own step, which is also what the interpolated figure and BB show; before, the body stood
  at its tick's end for the whole of the BB's travel (up to 11 cm out on a sprinter).
- **Crouch and aim are both held by default (owner, 2026-10-18, replacing crouch toggled from 2026-10-03).** Each has a
  toggle setting; a toggled crouch stands up on a sprint or jump press. Lean and sprint are held. **Since BP13
  (2026-11-22):** a toggled crouch stands up on a jump press or on running forward (PC1's sprint-first), never on a
  sprint press alone, so Alt+Tab and Alt+Enter behind cover leave you down; and Enter and keypad Enter can't be bound
  while Alt is the sprint and Alt+Enter the fullscreen key.
- **Hold Q / E to lean around cover (owner, 2026-10-01); replicas switch with 1, 2 and the mouse wheel (owner,
  2026-10-02).** One geometry drives the eye, BB origin, hit volume, camera, drawn figure and bot vision, so you are hit
  only where you appear and never through walls.
- **Nobody rests or leans on cover or any other object (owner, 2026-10-16, Dev 6 note 30; MV1).** Aiming at a ledge
  changes nothing. Leaning with Q and E stays. The figures' files still hold unused Rest clips.
- **Limited ammunition means a set of magazines (owner, 2026-10-01).** A reload swaps in the fullest spare and keeps the
  old magazine as it is; nothing refills during a round. An empty trigger pull clicks dry and reloads at once.
- **A teammate can toss you a magazine when you run low, and you them (2026-10-15, MG1; Claude's defaults).** It moves
  BBs between pouches and never makes any; a bot never gives away its last full spare of the replica it fights with.
  Numbers: `legacy/browser/docs/records/MG1.md`.
- **Fire modes follow the real-world type each replica is modelled on, with a selector key (B, rebindable) (owner,
  2026-10-03).** A pistol is semi only; an AR-pattern AEG has single, 3-round burst and full auto. Names stay generic.
- **Every replica aims down sights, through iron sights when no optic is fitted (owner, 2026-10-06).** Optics and other
  attachments stay accessories, never part of a replica's model. Down any sight the spread is halved and Shift creeps
  below the aiming pace; bots fire from the hip.
- **Up a ramp the pace loss stays: the speed fix stays off (owner, 2026-10-05).** Turning it on moved Attack / Defend
  balance on Depot, so a change needs the owner's call.
- **Cover heights: full cover is at least 2.4 m and crouch cover exactly 1.2 m; no walkable ledge sits between 0.15 m
  and jump height (2026-09-28).** Crouched eyes (1.09 m) hide behind 1.2 m cover and standing eyes (1.66 m) shoot over
  it. Crouch cover is unclimbable (tested).
- **3 holsters the replica (1 primary, 2 secondary, rebindable): moving holstered is faster, the run never past the
  sprint, and the draw from the holster slower (owner, 2026-10-06, 2026-10-16 and 2026-10-17; M92, MV1, MV2).**
  Holstered run 5.4 m/s against 4.2 with the replica out. A draw takes 1.8 times the replica's own. Bots holster only
  on a calm sprint through their own half.
- **A holstered sprint is faster than the armed one (owner, 2026-10-29; 0.1 Dev 1 playtest note 12, FB4).** Default
  a tenth (MovementConfig.holster_sprint_scale: 6.93 m/s against 6.3), for players and bots alike; the browser game
  had none.
- **Vaulting is Jump at a low obstacle, with no key of its own (owner, 2026-10-12; M102).** Obstacles 0.6 to 0.95 m
  over your floor, at most 1 m deep, heading within 70° of where you look; crouch cover never qualifies. Anywhere else
  Jump is a jump. A vault takes about 0.4 s, carries the replica and holds fire 0.3 s after; crouched, you can't vault.
  Slide into cover is no for now (`docs/IDEAS.md`).
- **A platform's edge is climbed: Jump at a ledge 0.6 to 0.95 m high whose flat top runs on (owner, 2026-11-10: "the
  player needs to be able to climb from the tracks up to the platform", CL1).** The vault's heights and heading; a top
  open and flat for at least 1.5 m (`VaultConfig.climb_depth`) and a floor's (`climb_kinds`, PP1: platforms and docks,
  never a desk, bench or crate however long) is climbed instead of vaulted: about 0.55 s, the body ends standing on the
  top, the view heaves and the replica is carried low; the prompt reads "Space to climb". Bots climb the same ledges by one-way nav links and drop back down by
  their reverse. It overrides MT1's "nobody climbs out of a track pit", and Subway's trackside steps went with it
  (owner: no stairs only there because there was no other way between levels); real stations' stairs, escalators, the
  north tunnel's end ramp and the cab steps stay. Running up or down a 1:2 slope blends in the Stairs_Up and
  Stairs_Down clips (owner: "animations for running up and down stairs"), the hit volume with them.
- **A vault keeps what you press during it; a trigger held through it is the same pull (BP5, 2026-10-16).**
- **Vaults are loud (owner, 2026-10-13).** Bots hear a vault from 18 m (a sprint 16, a landing 12, a run 11).
- **Running into a noisy prop gives you away, and a BB ringing off steel draws a look (2026-10-15, NP1; Claude's
  defaults; in Godot by DP4, 2026-10-24).** Props, ranges and times are the browser's table as it was, in
  `game/config/noise_config.gd`; a level's own blocks (walls, barriers, gabions, sandbags, plywood, floors) are silent
  and nothing is random. Bots hear a knock as a step on whoever made it; a ring only turns an idle bot's head and is
  never shared.
- **Steps on gravel and steel plate carry 1.35 times as far (2026-10-15, NP1; DP4).** The simulation names the ground
  under a character (`WorldQuery.surface_under`) and puts the carry on the step, so bots, the audio, the sound cues and
  the minimap read one answer. Walking stays silent on every ground.
- **Smoke and flash bombs: one of each a round, thrown with 4 and 5 (2026-10-30, SF1; Claude's defaults, the owner
  asked for basic ones in 0.1 Dev 2; on 4 and 5 since MC1, owner 2026-11-01, was G and Y).** The mouse wheel steps
  through the two replicas and then the bombs left, never onto the holster; a bomb taken in hand that way waits for a
  trigger pull (owner, 2026-11-01). Doors open and shut on G (was U, which he found awkward); the hop-up dial keeps
  Page Down and Page Up. Every loadout has two grenade slots, each a smoke or a flash, picked on the Loadout page
  (one of each by default, two of a kind allowed; bots carry what their kit lists), refilled each round and on the
  range after each throw (BP8, owner 2026-11-08; was one of each for everyone). A throw is a quick 0.3 s windup (the replica
  lowered), the canister thrown where you look a little lofted, then the replica back up. Bombs bounce and roll; they
  never hit or eliminate anyone. Numbers are in `game/config/grenade_config.gd`.
- **Smoke hides, it never stops BBs (SF1).** The cloud (8 m across, about 15 s at full) blocks bots' sight like a wall
  does; BBs fly through it. Your own screen goes milky inside it. Bots aim a little through its thin edge. One
  exception (PB1): a bot within 5 m makes out whoever is keying Plant The Bomb's bomb in or disarming it.
- **A flash blinds whoever faces it, teammates and the thrower too (SF1).** Up to 22 m, with a clear line from the eyes;
  full at 6 m and inside 60 degrees of the view, nothing looking (nearly) straight away (SF2: turning away is the
  counter, so a bot can look away from its own). 0.5 to 3.5 s. A blinded bot stops shooting,
  loses its target and crouches; a blinded player gets a white wash and a dip in the sound, softer with reduced motion.
  No ringing, no lasting tinnitus: a toy's bang (pillar 2).
- **A figure firing over cover lifts its replica a little (owner, 2026-11-07 12:07, BP7 row 55: he answered "Yes
  all" to the four trials' pictures, this the third).** FB5 held the replica level for 0.35 s after each
  shot, so a bot firing just over cover pushed its barrel into it. While a shot holds it, the wall ray may still lift
  the shouldered replica up to `FigureConfig.raise_fire_most` (0.12 of the raise, about 9°); never the full high ready
  while firing. Presentation only: the BB and the hit volume are unchanged.
- **The sprint key always runs (owner, 2026-11-22, PC1: "ALT should always let the player run"; there is no
  stamina).** Held while moving forward, it wins over walk, a held or toggled crouch, a held or toggled sight and a
  lean; a toggled crouch or sight is let go. **Aim pressed during the run wins over it (owner, 2026-11-29, ZS1: "if
  running pressing ALT and the player presses right click to ADS then the player should aim down sight"):** whichever
  of aim and sprint went down last wins while both are held; the sight up, you walk (the movement's own rule) and
  walk, crouch and lean stay let go; let go of it and you run on. Toggled, it stays up until toggled off or ALT is
  pressed again. The rule lives in the player's input, so bots keep the movement's own order (walk before sprint).
  Only a roof too low to stand under still keeps you down. Default taken: no sprint sideways or backwards, as before.
  The HIT! sign over a hit player is red, the same for both teams, for as long as it stands (owner, 2026-11-22;
  before, white with an outline in the team's colour).

## Bots and balance

- **Bots play as solos, pairs and trios; the whole team together is rare (owner, 2026-11-22, BG1; the numbers are
  Claude's defaults).** "They can group up as a full team but it should be rare (unless the game mode/objective suits
  it)". A noise or a teammate's call draws at most two teammates to one spot (`search_crowd_max`), hunters fan out,
  and a team stacks one lane in 5 % of rounds (was 20 %). The pole and the bomb site still gather a team: that is the
  objective. Same at every level and for every personality.
- **Normal locks on more slowly (owner, 2026-11-22, AIM3).** He measured 0.9 to 1.4 s in a Normal bot's view before
  its hit and asked for about 1.5 to 2 s; Easy stays as it is. Normal reacts as Easy does (0.35 to 0.6 s) and settles
  its aim more slowly (0.95 s); it keeps its steadier settled aim, tracking and lead. Hard's surprised reaction is
  Normal's ("careful, not twitchier", 2026-10-04): its edge stays the angle it already holds (0.18 to 0.28 s).
  Slower Normal defenders let Subway's bomb sites fall too often (67 %), so a Subway defender in Plant The Bomb waits
  3 s to come back, 5 s against Hard (`data/maps.md` Bomb defender respawn, Claude's default).
- **Bot teams vary how they carry out their plan (owner, 2026-11-15, RV1; Claude's defaults).** The plan (split, pair,
  stack over the authored lanes) is drawn as before; each round adds a team tempo, shorter pauses in a bot's own half,
  a per-bot lane shift and the odd lane crossing, and in Attack / Defend and Plant The Bomb sometimes a defender held
  further up its lane. All on streams of their own, so the plan draws don't move. Values and figures:
  `docs/records/RV1.md`; numbers in `game/config/bot_config.gd` › Lanes and holds.
- **The audit's play questions (owner, 2026-11-14, AUD1).** Bots keep squeezing past Subway's works wagons on the
  track, as a player can (they climbed to the platform before). Plant The Bomb's timings stay at a 30 s fuse and a 6 s
  defuse: on the audit's final code the attackers took 38 %, 47 % and 48 % on Depot, Woodland and Subway, bots only.
  (The fuse is replaced by each field's own on 2026-11-15, PB4, below.) A holstered bot's arms swing as it steps, a
  switch between two replicas of one class plays its own put-away and draw, and a slow-sprung Sniper Rifle's bolt is
  home with the recording's last knock: looks only, the timing of a shot or a switch is unchanged.
- **Plant The Bomb's fuse is each field's own (owner's ask, 2026-11-15, PB4; the values are Claude's).** He asked for
  the attackers' win rate to be made fairer. The fuse is the lever (data/maps.md `Fuse (s)`, the game's 30 s where a
  field has none), set from bot matches to near half the rounds for the attackers: Depot 16 s, Subway 22 s, Woodland
  23 s; on the reworked layouts with the bots' route variety (PB5, measured again on main 2851ca0): Depot 24 s, Subway
  22 s, Woodland 25 s (26 s since BP10's tyre stack in the Clearing took it to 59 %). The defuse stays 6 s and the
  plant 3.5 s, the lengths of his recordings. A field whose layout changes has its fuse measured again (32 seeds at
  Normal, `docs/records/PB4.md`), and every fuse leaves a defending player within 15 m of the bomb time to reach it
  before a bot takes the defuse over.
- **Bots throw their bombs as a player would (2026-10-30, SF2; Claude's defaults).** A smoke when pinned in cover
  (an enemy BB close in the last 2 s) by someone 8 to 35 m off with no cloud between them yet, half way to them; a flash
  round a corner it is searching toward, 4 to 16 m off, landing before its bang and never where a teammate close by
  would see it, then it looks away until the bang and pushes. A chance each time it may, every 1.5 s at most: Easy 0.3,
  Normal 0.5, Hard 0.7. The rolls come from each bot's own bomb stream. Bots hear an enemy's bang to 40 m and a pop to
  20 m. Numbers in `game/config/bot_config.gd` › Smoke and flash bombs.
- **Bots are ordinary characters driven by the same commands as the player, with human limits (2026-09-30).** A 120°
  view, sight checks 10 times a second, a reaction delay, a capped turn rate and aim error. They never fire with a
  teammate in the line of fire. A test proves no bot aims at someone it hasn't seen or heard (M37).
- **Bots hold fire through more than 0.25 m of bush; Easy fires into the leaves (2026-10-15, FO1).** That Easy is gone
  (TL1): every level holds fire.
- **Three levels: each moved up a name, and Pro became Hard (owner, 2026-10-25; TL1).** "Current normal is the new
  easy, current hard is the new normal, current pro is the new hard. There is no longer a pro difficulty." Easy plays as
  Normal did (the baseline's numbers), Normal as Hard did and Hard as Pro did, with its held angles, cleared corners,
  team play, Pro tips and What got you on Auto. The old Easy and its own habits (firing into bushes, standing in the
  light at night, its torch on while moving) are gone, and teammates follow the opponents at every level. The names
  keep their XP multipliers (×0.5, ×1, ×1.5), their balance bands (Normal 45 to 55 %, Hard Pro's 40 to 60 %), their
  guard seeds (16 at Normal, 8 at Easy and Hard) and the default (Normal); a level's kits and the records saved before
  (records version 2) follow its bots. The entries below name the levels as they were: their Pro is today's Hard,
  their Hard today's Normal and their Normal today's Easy.
- **Difficulty is skill plus a few tactics, never different senses (2026-10-01).** Easy, Normal, Hard and Pro see and
  hear alike. Opponents and teammates have separate difficulties (owner, 2026-10-03).
- **Normal is the baseline (owner, 2026-10-06).** Tune on Normal, then check that Easy, Hard and Pro still scale.
- **Adaptive difficulty is a Dev setting that layers over the fixed levels (owner, 2026-10-06; AD1; dropped, owner
  2026-10-25).** It never changes a level's own numbers: the other team's skill is a rating that blends the levels'
  numbers. Your teammates never adapt, Extraction doesn't, and its matches stay out of the records and give no XP.
- **Against Easy opponents, teammates play Normal (owner, 2026-10-05).** Otherwise teammates follow the opponents'
  level. That pair is the standard match for the records. Since TL1 they follow at every level: the old Normal
  teammates are today's Easy.
- **Pro is careful, not twitchier (owner, 2026-10-04).** Pro bots hold and pre-aim angles, clear corners, trade and set
  crossfires. They react fast (about 0.2 s) only to someone appearing near where they already aim. Pro pays ×2; its
  rewards are cosmetic only. A "what got you" card exists on every difficulty and is on by default only on Pro.
- **Difficulty is balanced with the maps; any map rework it needs is raised with the owner first (owner, 2026-10-04).**
- **Opponents on every level carry kits from `bot-kits.md`, picked by each level's weights (2026-10-13, BG1).** Seeded by
  the match seed and the bot's id. Easy is mostly factory, Pro never. Your teammates stay factory (owner, 2026-10-04); BB
  weight and hop-up stay factory. What you have unlocked never changes a bot's kit.
- **A bot aims through the sight on its replica; gear never changes what it sees or hears (2026-10-13, BG1).** Bots fire
  from the hip while they strafe.
- **Bots have names and personalities, read from `bots.md` (BN1, 2026-10-13; Claude's defaults).** A name always plays
  the same personality (rusher, anchor, flanker, careful). A personality changes how a bot plays, never how it sees,
  hears, reacts, turns or aims. Anchors aim from cover when standing still; every other bot fires from the hip.
- **Every level hunts the middle of the map; Normal, Hard and Pro keep out of the light at night; Easy stands where its
  lane says (owner, 2026-10-05).** Below Pro, both teams swept to the far end and rounds ran out of time (M71). Every
  level keeps out of the light since TL1.
- **Bots see by the dark at night, from the map's data, never from lights or scene nodes (2026-10-25, WL6; the browser's
  NIGHT_SIGHT and M40, Claude's defaults).** A NightField is built once a match when the preset played is a night one
  (Woodland always, or any map by Dev › Time of day): someone is made out from 40 m lit, 25 m in the open, 10 m under
  the trees (3 trunks within 4 m, 1 m cells) and 15 m indoors (`BotConfig` night sight). By day there is none and sight
  is unchanged. Keeping out of the light (`BotSkill.keeps_dark`, Normal and up) moves a lane point or hunt spot to the
  nearest dark spot on its floor within 8 m, its edge, no margin, and passes over hold and flag-guard cover in a pool; a
  fight's cover, the raiser's spot at the pole and squad orders ignore the light. The headless runner plays a night-only
  map (Woodland) at night (WL10).
- **The weapon torch is a part in the Light slot, fitted at night only and switched through the command (2026-10-25,
  WL7; the browser's M33h and botTorch.ts; owner's defaults of 2026-10-24, the rest Claude's).** It fits every replica
  (RM8 modelled each one's), is dev while Woodland is (a dev light marks only night matches as dev), and by day isn't
  fitted, its model included, so a kit with one plays as one without. T switches it (`toggle_torch`, a `TORCH`
  event, torchClick); it goes out when holstered or on a replica without one (a click), when hit (silent) and at each
  round start. Every bot carries the pool's first light on a night field and switches it by what it is doing: on in a
  fight within 20 m and at the end of a search, Easy (no `keeps_dark`) while moving too, a state held 1.5 s at least.
  Bots see anyone inside a lit beam's spill within its reach from the lit range, and anyone whose lit torch points
  within 60° of them from as far (`BotConfig` night sight). When your kit carries a torch, the view's (yours, or a
  spectated bot's) is a real spot from the rail on Medium and up, taking one of Mesh detail's real lights for the whole
  match (the pools never flicker), with shadows from High while Sun shadows are on; else a haze. Everyone else's is a cone, a lens glare and a lit spot: three instanced draws; the bots' figures show no torch
  model (20 models cost some 60 draws). Its light is warm white, off every team hue.
- **Hunting bots check by eye, and a team shares what its bots checked (M87, owner, 2026-10-06).** A checked spot counts
  for the level's `huntMemory` (Easy 20 s, Normal 40, Hard 50, Pro 60), then as never checked.
- **Balance is measured by headless bot matches against bands, as a report (owner, 2026-10-06; TE4).** Noise across
  seeds made pass/fail bands cost re-measure loops. The report never fails a build; the bug pass reads it. The match
  guards keep what must never happen (rounds settled, nobody stuck, falling or hit by a teammate). The Normal figures
  are judged at 45 to 55 %, the Pro ones at 40 to 60 % (M73).
- **Bot callouts are text and a radio click, never voices, and never change play (2026-10-13, CL1).** A call is a line
  in the one hit feed, with its timing (owner, 2026-10-24: the recommended defaults; step 27 plan), and a click panned
  to where the teammate is; an enemy's is only its click, within 15 m. One call at a time per team, 1.5 s apart, a bot
  its own 4 s apart. Hit players never talk. Every line is in `data/callouts.md`.
- **A ping marks a spot or an enemy for your team, and your bot teammates play it their way (2026-10-15, PG1; Claude's
  defaults).** An enemy counts only if the bots' own sight rules let you see them, and the mark stays over where they
  were seen, never following them, on screen and on the minimap (step 27 plan). One teammate answers each ping.
  Numbers: `legacy/browser/docs/records/PG1.md`.
- **The comms wheel, Spotted, the ping as intention and Cover me (owner, 2026-11-15, CW1).** The order wheel is Spotted
  in a circle in the middle with four same-size buttons a side, names only: right Watching Here, Follow Me, Cover Me,
  Need a Mag; left Team Plan, Go There, Hold Here, Regroup. A tap of its key spots the enemy under the view: a yellow
  arrow over them for 10 s, seen through cover, and bot teammates near them go after them or watch them. A ping of a
  spot says you are heading there: teammates near you may come along, never must; Go There is the strict order. Claude's
  defaults (`docs/records/CW1.md`): a 60 % roll within 40 m, shared within 30 m, Cover me as one helper beside you until
  you are 30 m off. **The crosshair on an enemy always spots them (owner, 2026-11-29, ZS1: "it should work at all
  times").** Any part of their hit volume first under the crosshair, nothing drawn in front, within `spot_reach` (250 m,
  as far as the view draws: owner, 2026-11-30, "if the player can see a bot they should be able to spot it"; at night,
  inside the haze that is solid at 140 m, `spot_night_crosshair_reach` 125 m on a body and `spot_night_reach` 100 m
  beside one, and a lit torch's holder as far as by day: Claude's defaults from pictures of the haze, for the owner's
  play to confirm), by day or night and through a bush's counted leaves (the view reaching them is a gap you see them
  through): the bots' view cone, night sight and bush depth play no part. Smoke thicker than the bots see through, a
  teammate in front (a tap on them spots nobody behind) and a flash's dazzle still hide them. Off every body the
  forgiving cone stays, with the bots' sight rules; framed in the crosshair as the player's screen draws it (its shape,
  size and gap, open with the spread when dynamic, at the FOV and zoom: `Hud.crosshair_reach_deg`, carried by the
  Spotted's command; at least `spot_dark_cone_deg` 1° as the screen shows it, so less through a magnifying optic) the
  dark hides nobody, so a bot inside the cross at night is spotted as by day, while a tap past it in the dark (out to
  the 4° cone) marks nobody the bots' night sight couldn't make out.
- **Bots ask the nearest teammate within 30 m for a magazine, and bring one when asked (2026-10-15, MG1).** Fights and
  cover come first. Dev settings › Bots run low on BBs (a cheat, off) shows the bot side.
- **Routes are searched one a tick, bots and walk-offs sharing the turn (2026-10-18, BE1).** The search is Godot's
  `AStar3D` on the nav grid's nodes, weighted (`NavConfig.search_greed` 1.5: about six times faster for routes about 3 %
  longer), then string-pulled. A bot that wants a route waits its turn, walking its old one meanwhile.
- **Follow me's guard judges a follower left behind only when it isn't chasing (lead ruling, 2026-10-24, DP4; the
  owner can overrule it).** Beyond `catch_up` (8 m) a follower that covered ground at 80 % or more of its sprint
  speed over the last 0.5 s, with the gap to the leader grown by 0.25 m at most, is chasing, not left behind: one back
  from cover can't gain on a leader sprinting at its own top speed, and bots never outrun the player's sprint. Stuck,
  standing, lost or slower followers still fail it (`MatchRunner.chasing`). A follower a flash dazzles isn't judged
  while it ducks blind (SF1), and gets the usual 3 s to rejoin after (TS1, 2026-11-02; Claude's default).
- **A Follow me follower more than 7.5 m behind its leader may sprint faster than the leader (owner, 2026-11-07, card
  B6; BP7).** It sprints `MovementConfig.catch_up_sprint_scale` (1.2) times the sprint while further than
  `SquadConfig.catch_up_boost_from` (7.5 m) from a moving leader, then keeps the leader's pace: the lead ruling's "bots
  never outrun the player's sprint" no longer holds for a follower catching up. The guard's chasing rule stays.
- **The match guards play each field at the team size and time of day it is played (2026-10-25, WL10; Claude's
  defaults).** Woodland at its standard size (6v6 since TS1, from `data/maps.md` through `MatchRunner.sized_for`) at
  night, in Elimination and Attack / Defend, 16 seeds at Normal and 8 at Easy, Hard and Pro each, as five CI jobs of 16
  matches;
  Depot by day (Neon Heights' guards left with it, 2026-10-29). The height guards take a terrain's
  lowest point. The balance report plays Woodland the same way.
- **A bot holds fire where a teammate could be when its BBs pass (2026-10-25, WL10; Claude's defaults).** A bot
  teammate walking a route counts where the route takes it, round its corners, at its pace and at a run; one in a fight
  anywhere a run (`friendly_mate_speed`) takes it during the flight, since it strafes either way, breaks for cover or
  sets off when its fight ends; the player straight on, as before. A miss flies on 25 m past the target and at least
  60 m from the shooter (`friendly_carry`: a level BB from the eye lands 40 to 53 m out, farther down a slope; the
  browser's 25 m past the target alone let a near shot hit a teammate 33 m beyond it on Woodland), 3 m farther a
  degree the aim points up (`friendly_carry_rise`, TV1: a burst 10° up a slope knocked out a teammate 71 m on).

## Maps and modes

- **Respawns (owner, 2026-11-17, RS1: "matches should let players/bots respawn ... the idea is that matches will last
  long").** A hit character calls it and walks off as ever, then comes back with full magazines a delay after the hit
  at its start area or a forward spawn of its end it picked. Defaults taken (pictures sent, his reply may move them):
  on in Attack / Defend; in Plant The Bomb until the bomb is armed; never in Elimination (one life is the mode).
  Custom's Respawns row: by mode, On or Off. Two forward spawns an end on every field (map data `forwardSpawns`), for
  both sides, shut with an enemy in play within 15 m: the panel greys a shut one out and nothing else on it moves
  (owner, 2026-11-17). A team with a respawn coming is not wiped out. Balance (bot matches): the attackers wait 10 s,
  the defenders a time set per field in Attack / Defend (data/maps.md Defender respawn: Depot 15, Woodland 11 since
  DG1, Subway 7) and 5 s in Plant The Bomb (Woodland 9 since DG1) (against Hard bots 8 s on Depot, 12 s on
  Woodland since DG1 and 8 s on Subway since BP14, data/maps.md Bomb defender respawn at Hard, BP10:
  a Hard scale on every field put Subway's attackers at 70 %, and 8 s at every level Depot's Normal at 62 %); with
  respawns an untended flag slips back down (15 s top to bottom), a fully raised
  one too (BP10: held up, Depot's attackers took 89 %), and up to six defending bots go to pull a flag down. Against
  Easy and Hard bots the Attack / Defend defenders' wait is the field's times the level's scale
  (`RoundConfig.defender_respawn_scale`: 0.75 and 1.9, BP10, measured; a scaled wait 25 s at most,
  `defender_respawn_most`), unless the field sets its own Hard wait (data/maps.md Defender respawn at Hard: Subway
  14.8 s since BS1, Woodland 13 s since BP14), by the other team's level for both teams: a
  match has one level, as its records do. The match guards play one life a round (as measured); respawns have their own
  guard and the balance report plays them as the game does, with a wide band on the clock (the defenders' way to win).
- **Models keep the play boxes they dress (owner, 2026-11-09, WG3).** Woodland's structures are modelled inside the
  blocks as they are: no pitched roofs in taller roof boxes, no open bridge rails, no low lattice on the tower's legs.
  A shape the photos have that needs a bigger or opener box is a play change, and his call.
- **The watch tower is solid but where you look out (owner, 2026-11-09, WG3).** Its walls close every corner and the
  stair's head either side; the band between the walls and the roof and the stair are its only openings, and nothing
  is seen through any structure's blocks from any side, underneath included (tested).
- **What no player can see is not drawn (owner, 2026-10-16, MS1).** Beyond a map's walls only what shows over them from
  a lane, a spawn or a raised floor is built (tested). Look-only fixtures hung over the field stay out of the room a
  player takes up. Woodland's bushes are small and decorative (0.9 to 1.25 m): crouch cover, never full cover.
- **The maps' vault walls are 0.9 m, at most 0.4 m deep, open above (M102, 2026-10-13).** Not cover: a crouched
  player's eyes are over it. One per map where it opens a route; a window keeps its lintel, so it is never vaulted.
- **No full auto indoors (owner, 2026-11-02, NA1).** A map's `Start mode` (`data/maps.md`) holds every replica that
  comes on full auto, any replica now or later and the bots' too, to semi (or burst) at the start of every round
  there; the player can still switch to auto in the round. Bots may too, but only for a target in open space down a
  long sight line, and not every time (owner, 2026-11-02: "It's an option; it doesn't mean they have to";
  `BotFireMode`). Both hold on every map later given a Start mode (owner, 2026-11-02). The indoor fields (Depot,
  Subway) start on burst (owner, 2026-11-15, FV1; semi before): the AEG on burst, a replica without burst (the
  Compact SMG) on semi, one that comes on semi (the Cyber) on semi; a bot on burst taps a burst at a time at a
  player's pace (`semi_tap_gap` after each burst ends). The other fields start replicas as they come and
  keep a selector as set for the match. The owner's exception (2026-11-14, AUD2): bots holding the Compact SMG go
  full auto there at a target within 12 m (`BotConfig.close_auto_replicas`, `close_auto_range`; they go to it from
  11 m in and keep it out to 12, `close_auto_slack`, so the selector doesn't flick at the edge); beyond that, and for
  every other replica, NA1 as above.
- **A match is first to 5 round wins by default, with 2:30 rounds (2026-09-30).** A drawn round is replayed in both
  modes (2026-10-04). Half-time comes after `winsNeeded - 1` rounds, so the decider is always in the second half.
- **Teams swap ends at half-time in both modes (owner, 2026-10-03).** Maps define spawns, dead zones and lanes per end,
  not per team; in Attack / Defend the attackers always start at end 0.
- **Elimination's first end goes by team, not by the Your team pick (owner, 2026-10-12, BP3).** Alpha starts at the
  east end; Beta starts in the west. Attack / Defend follows the pick.
- **Attack / Defend is the flag mode, named so Capture the Flag can be its own mode later (owner, 2026-10-01).** Standing
  within 1.6 m of the pole for 7 s raises the flag, and it must then stay up for 3 s to win: no longer an instant win
  (BP8, owner 2026-11-08: longer raise and hold; was 5 s and none; tuned on the balance report). A field may set
  its own raise (`data/maps.md`, Raise): Woodland's is 9 s (owner, 2026-11-13, MB3 below). Defenders at the
  pole pull it down, and a defender on the rope restarts the hold. A time-out wins for the defenders; overtime lasts
  at most 15 s if attackers are on the rope, or a raised flag is held, at the buzzer. The
  pole is visual only: no collider, and BBs pass through.
- **Elimination's overtime flag: a time-out with nobody ahead puts a flag up near the middle, and the first team to
  touch it wins the round (2026-10-15, OT1; Claude's defaults).** Untouched after 30 s, the round is a draw, played
  again. Always on in Elimination, with no rules row (step 27 plan); never in Attack / Defend, Extraction or practice.
  Its cloth is chequered off-white and dark until touched. Each map's spot is held by `field.overtimeFlag` (on walkable
  floor, out of the bushes, each end's walk within 15 %). Spots, walks and timings: `docs/records/OV1.md`, and the
  browser's in `legacy/browser/docs/records/OT1.md`.
- **Rule sets: Skirmish, Tournament, Pro CQB and Custom (owner, 2026-10-04).** Skirmish is today's rules, the default. A
  match counts for the records only as its ruleset's standard match; Custom pays at most ×1.5. Tournament and Pro CQB
  are dev and fold into the field rule presets (owner, 2026-10-05).
- **Maps may have elevation (owner, 2026-10-02).** Ramps slope at most 1:2; stairs are drawn as steps and collide as the
  ramp underneath; a height change over 0.15 m between nav cells is not walkable. Floors may lie over one another with a
  body's height of headroom.
- **A map's layout rules are tests (2026-09-28).** Cover heights, unclimbable crouch cover, spawns hidden from each
  other, sightline caps, and per-map rules. A layout change keeps them or needs a decision line.
- **Depot is asymmetric (owner, 2026-10-03).** Attackers' yard west, defenders' spawn north-east, one flagpole in a
  walled loading bay, three lanes: Dock Road, Container Alley, the Office. Its west end stays at 48 % of decided
  Elimination rounds (owner, 2026-10-05); the ends are not evened further.
- **Depot gains the Box, four port walls and two gravel beds; the towers, walkways and fuselage stay scenery (owner,
  2026-10-24: the recommended defaults; DP1).** The Alley's container is opened and roofed as the Box (2.0 m inside,
  2.4 m headroom, a door and a port in each long side, the west ones in its north half and the east ones in its south
  half, so no line runs through it); it is the middle now. Plywood port walls (2.4 m tall and long, a port 0.6 m wide
  from 1.2 to 1.9 m: standing you see and shoot through, crouched you are hidden, nobody vaults it) replace the Crate
  yard's two gabions and the Bay's two walls. Gravel beds, 3 cm floor blocks with their own surface, lie at the
  Office's outer doors. Lanes, spawns, dead zones, the flag and every other block are unchanged. A tower over a 50 x
  32 m field sees most of it and breaks the 34 m cap and the spawn sight rule, and the dock is Depot's walkway
  already, so a concrete watch tower beyond the north wall, the fuselage beyond the east wall and four floodlight masts
  join the skyline (DP3), out of reach.
- **Woodland is the second field: night only, much more open and larger than Depot, with a free weapon torch and glowing
  BBs (owner, 2026-10-04).** No prone, a gentle slope, one much higher end with the flag. It plays 5v5 by default and
  allows 6v6 (owner, 2026-10-06). Its long open lines are intended (the longest clear line stays under 141 m). Its
  starts are hidden from each other and the east end stands at most 2 m above the west (M88).
- **Woodland has no boulders, no lone oak, chest-high fort walls and a roofed hut (owner, 2026-10-17, Beta 1 playtest
  item 30 and his tweaks: "completely remove all boulders. I hate them.").** Logs give the cover instead: log piles on
  the fort's climbs, fallen trunks on the meadow. The fort's outer walls are 1.5 m (at 1.2 m Hard attackers won 76 % of
  Attack / Defend); the hut is 3 m under a grey tin roof (the browser's WL2).
- **Woodland's West Hill, a meadow swell and a dry ravine (owner, 2026-10-17: "a small hill (enough to stop the other
  side immediately seeing them)… one side of the map should have a more significant elevation change").** The West
  Rise's crest is 3.4 m at its middle and 2.2 m at its ends; one 0.6 m swell sits on the meadow. The south creek is a
  dry ravine 2.2 m deep, easing to 1 m by the hill, so no slope passes a ramp's. The stream in its bed is a later step
  (the browser's WL3).
- **Woodland is built on the browser's layout, unchanged, with its ground one trimesh (owner, 2026-10-24: the
  recommended defaults; step 26, WL1).** The layout the browser playtested and the owner tuned is kept; a field check
  it fails goes to the owner. Its heightfield reaches Jolt as a trimesh of the very triangles the mesh and the nav
  grid use (HeightMapShape3D splits cells its own way), one body per ground surface: grass, leaves, earth, gravel,
  wood. Its timber stays dull (saturation under 0.3). It has no baked light: under the trees, night sight's canopy
  does that work. Its placeholders (crowns, bushes, logs, the cabin and fort) wait for the owner's models (step 28).
- **Team sizes are each map's row in `data/maps.md` (owner, 2026-10-24: the recommended defaults; WL2).** Picking a
  map sets its standard size. **6v6 is every field's standard, with 5v5, 7v7 and 8v8 under Custom (owner, 2026-11-01,
  TS1).** Every size should be fair and fun; the size mostly sets the pace, 5v5 the slowest and 8v8 the fastest. A
  size is dropped on a map only with the owner, given the reason. Each field's ends hold eight spawns and eight
  dead-zone spots; the match guards and the balance report play the standard size (`tools/balance.sh` with `SIZE=n`
  plays another).
- **Day / Night is the presets a map offers, never a map name (owner, 2026-10-24: the recommended defaults; WL3).**
  Woodland offered Night alone (Day and Night since WR1), Depot Day (Neon Heights offered both); the Match screen shows
  the row only where there is a choice, and Dev › Time of day plays any map by either. Depot's public night waits for
  0.4's Day and Night on every map. The Match screen's pick lasts the session (MatchPicks), never saved; Dev › Time of
  day is saved with the Dev settings and, off the map's own, keeps a match out of the records, as the browser's did
  (WL3).
- **The practice range and the tutorial are set in Depot (owner, 2026-10-24; the tutorial dropped, owner
  2026-10-25).** Their design and layout stay as they are, but they are dressed as part of the Depot site with
  Depot's props, materials, light and skyline, so their assets are modelled with Depot's (the range in WL9, step 26;
  the tutorial in step 27). The range stands as its own space in the lot west of Depot's yard, not on the match
  field: its coordinates are Depot's less (-42, -6), unturned, so the sun and Depot's skyline stand round it as round
  the yard, and Depot's water tower and a shed that stood on that lot moved west in both files (WL9).
- **Practice on a public map is public (owner, 2026-10-24: the recommended defaults; WL9).** On a dev map it is dev,
  and Woodland's practice is at night with your weapon torch.
- **Neon Heights is cut; the fields are Depot and Woodland (owner, 2026-10-29; it was the third field, 2026-10-04).**
  Its map file, card, city sounds (traffic, drones, neon hum, chimes, pigeons, horn, arcade), guards and tests went
  with it, and its Maps Update rework (NH1, NH2) is cancelled. The map format keeps what it alone used, since a later
  field may want it: floors in storeys (MapData, the minimap's layer per storey) and a map offering both Day and
  Night (the Match page's Day / Night row, shown only then); the tests hold them on a test field
  (`tests/support/tower_block.gd`). A pick or a best saved for it falls back cleanly: the Match page takes Depot,
  a timed challenge best for it is kept but never shown, and a match on a map with no row is dev.
- **Bushes hide you and stop BBs, but not people (2026-10-15, FO1; Claude's defaults; replaces "Bushes hide but BBs
  pass").** The same 0.6 m of leaves, counted over a BB's whole flight, hides a player from bots and stops the BB (a
  test holds the two equal); a BB crossing less is thrown off its line. Numbers: `legacy/browser/docs/records/FO1.md`.
- **Bushes live in the simulation through `WorldQuery.foliage`, never in Jolt or the nav grid (2026-10-25, WL5).**
  MapData reads a map's `foliage`, MapLevel hands it to JoltQuery; BBs, bot sight and bot fire count its leaves, the
  view only draws them (BushView, one draw) and the minimap marks them. FO1's numbers are data (`BallisticsConfig`
  leaves, `BotConfig.foliage_*`, Easy's `fires_into_leaves`); a world without bushes flies BBs as before.
- **Streams live in the simulation through `WorldQuery.water`, never in Jolt (2026-11-10, WS1; Claude's defaults for
  William's ask).** MapData reads a map's `water` (lines of points at the water's level, a width; Woodland's lies flat
  over a level bed, the owner's word), MapLevel hands it to the query. A character with at least
  `MovementConfig.wade_depth` of water at its feet wades: slowed by `wade_speed_scale`, every stride splashing as a
  run (a walk or crouch at `NoiseConfig.wade_quiet_carry`), the WATER surface carrying `NoiseConfig.ground`'s 1.5;
  shallower water only splashes. A BB landing in water stops at its surface. The nav grid prices wading points by
  `NavConfig.wade_cost` (its `wade_from` held equal to the wade depth by a test), so bots take a bridge near their
  way. The view only draws it (WaterView).
- **Practice has moving targets and a timed challenge, on the range or any map (2026-10-13, M93, M94; Claude's
  defaults).** The timed challenge is off by default, switched in Practice's pause menu: a START plate, a 3 s
  countdown, then 60 s of lit targets. On a map there are no bots: targets stand where the other team's bots would
  play. Each map has its own best; a run with a Dev setting that changes play on is never a best (BP5).
- **A map's checks measure it against Depot (2026-10-11, CT2; the standard is the owner's, 2026-10-05).** 3 lanes, the
  longest clear sightline 34 m, each end's walk to the middle within 15 %. A map that differs for a reason goes into the
  map exceptions with the owner's word (Woodland's 141 m sightline).
- **A mode's checks hold it to Elimination's numbers (2026-10-11, CT3; the bands are the owner's, 2026-10-05).** A new
  mode does not build until every wiring point answers for it; its bots must play it their own way; the objective
  decides at least 1 round in 10 and the pay stays within × 0.75 to × 1.25 of Elimination's. Mode ids in saves are
  pinned.
- **A skin's checks (2026-10-11, CT4; Claude's defaults).** A skin is a replica colour scheme. Its rules cover coverage,
  distance legibility, the orange tip's contrast and blending into a map; a colour reading as a team's needs a reason.
  Nothing that decides play reads a skin (proved over the imports).
- **Sloping ground is one set of triangles, its surfaces in 0.5 m squares (2026-10-24, WL1).** A map's `terrain` is
  drawn, collided (a Jolt trimesh per ground surface), walked by the nav grid and read by `height_at` on the same two
  triangles a cell; its `ground` is painted once at load into 0.5 m squares that the mesh's colours, BB rays and
  footsteps all read. Ground under the trees is night sight's canopy rule (3 trunks within 4 m, on 1 m squares from
  the blocks' corner, `MapStyle`), which bots by night (WL6) share. Grass and leaves are `RayHit.Surface` 6 and 7: BBs
  on them puff and sound as earth and never ricochet. A point on sloping ground is checked against the ground under it
  (field.onFloor), not its nav cell's middle.
- **Depot is an indoor hall, built from concept 3 (owner, 2026-10-31, DR1).** 108 x 72 m under a roof (no sky; 98 x 72
  m since DC1, below), three bent lanes round dead space (plywood rooms and racking 3 m tall), nine links (eight and one tight alley since DC1) (two tight
  alleys, two unlit tunnels:
  dark, never pitch black), not mirrored but timed even: both ends reach the Chrono hall within 1.5 s, and each owns a
  side lane by 1 to 4 s. 5v5 or 6v6 only; bots see 55 m there (`botSight`); no catwalks; the Range stays its own map.
  The layout lives in `tools/depot/layout.py` and `build_map.py` writes `data/maps/depot.json`: change the script,
  never the JSON. A roof is not a block: the bake still sees sky through it, so roofed light comes from a nearly
  overhead sun (76°) and a lower fill; a steel ceiling collider stops BBs. The old yard is a test fixture
  (`tests/support/maps/yard.json`) for the tests written against its layout.
- **Depot keeps its 65 m line across the Chrono hall (owner, 2026-10-31, DR1).** Asked whether to keep the open middle
  or break it up to about 48 m, he kept it open: the field standard's 34 m gives way to a 66 m exception for Depot
  (`FieldStandard.EXCEPTIONS`). Every spawn room opens through crate chicanes, so no spawn is seen from outside it.
- **Attack / Defend on Depot has two flags, A and B; the attackers raise either (owner, 2026-10-31, AB1).** A map lists
  its poles as `flags` (flag A first, two at most, `Flag.MOST`; one `flag` is still one pole). Each pole is worked on
  its own, either raised wins, and the clock's overtime runs on either rope. The pole in play (`Flag.next_in_play`: the
  one in play kept while it is worked and no flag going up stands higher, else the highest going up, else the highest)
  is the one attacking bots go to and the HUD's marker and gauge follow; defenders are sent per pole.
- **Woodland is an open wood, built from concept 3 (owner, 2026-10-31, WR1; it replaces the browser's layout and
  his 2026-10-04 and 2026-10-17 Woodland rulings).** 176 x 120 m of gently sloping ground with a dry stream down the
  middle, three lanes (Ridge to the Fort, the Clearing, the road to the Sawmill), sparse cover, enterable huts, three
  crouch tunnels, ferns that hide a crouched player and bushes a standing one, grass allowed. Day by default and night
  by the Time of day row; bots see 60 m; 5v5 or 6v6; rounds 3:00 (WR2); no vehicles; the Range stays its own map.
  The layout lives in `tools/woodland/layout.py` and `world.py`, and `build_map.py` writes `data/maps/woodland.json`:
  change the scripts, never the JSON. The game's blocks are axis-aligned, so pieces are squared and the stream runs
  straight north to south under both crossings. The old wood is a test fixture (`tests/support/maps/old_woodland.json`).
- **Subway, a closed metro station, is a Dev-only field (owner, 2026-11-10: "Add this to the game as a dev only
  map", MT1).** Built as Kingsmere, renamed Subway the same day (owner: "Rename ... Kingsmere to Subway"), its id and
  files with it (`subway`); a save remembering `kingsmere` as the last map picks Subway (`Progress.RENAMED_MAPS`). The
  owner's pick for Dev 3's new map (a deep-level station like London's, inspired by Battlefield's
  Operation Metro; its own layout, no real names or branding), built from his concept v2
  (`/mnt/project-files/concepts/metro/v2/`, `tools/subway/`): asymmetric, the Street team starting in the ticket
  hall at street level and the Tunnel team in a cross-passage between the running tunnels, swapping at half time; one
  spiral stair (street to concourse) and one ordinary stair (concourse to platforms) beside the escalators; tunnels
  0.5 m over the trains' roofs; close quarters above and the long lines only on the platforms ("mostly CQB until the
  platform level where longer sightlines open up"), so its 58 m platform line is its sightline exception. Its working
  lifts (owner) are a step of their own (MT2); until then their shafts stand shut. Its track pits have no steps: you
  climb out over a platform's edge (CL1, below). Its
  Attack / Defend poles stand 2.1 m (`poleHeight`, FlagView), since flag A is inside a car 2.4 m high.
- **The Street is removed from the game (owner, 2026-11-09: "completely remove the street map from the game", SX1).**
  It was dev only (DT1). Its map file, pictures, layout scripts (`tools/street/`), guards and CI job, its tests and
  the 23 Kenney props only it used (cars, vans, lorries, bins, skip, lamp, the House's furniture) went; nothing the rest
  of the game uses did ("make sure not to remove/break anything the rest of the game uses"). The map format keeps what
  it brought, held on test fixtures: a block's own colour, window glass (`MapStyle.clear_kinds`, BQ1), bar railings
  (`Railings`, SR1), the flag head start exception, and the town kinds' surfaces and colours. The Range keeps the
  `street` ambience and its two recorded beds (2026-11-05), the doors keep their narrow size, the props tool its
  `paint` parts. A pick or a best saved for it falls back as Neon Heights' did; its old changelog notes stay off the
  wiki (`tools/wiki.py` GONE_RE). The entries below are its history.
- **The Street is a third field, built from concept 3 (owner, 2026-11-01, ST1).** A terraced street 104 x 162 m from
  the owner's own plan (never named or pictured in the repository): the left road behind the west terrace, the Path
  between the terraces' fronts and the back lane with the right road, linked by the Lane, the Pend (under the west
  terrace) and the arch (under the arch building). Alpha defends from the railway embankment (north, end 1), Beta
  attacks from the Bottom street (end 0). Flag A in the House's living room (back door, hall door opposite it, kitchen
  opening, front door onto a railed front garden; only the open half of the front window can be shot through), flag
  B on car park B's island, the overtime flag on the Path by the Green corner. Front gates shut but for three pockets,
  back gardens closed, 1 m railings and window sills too high to vault, every prop placed for a reason, no sheds in
  the back lane. Day by default and night by the Time of day row (a pool of light under every street lamp); bots see
  55 m; 5v5 or 6v6; rounds 3:00; no upstairs. The layout lives in `tools/street/layout.py` and `build_map.py` writes
  `data/maps/street.json`: change the scripts, never the JSON. Every block carries its own palette colour
  (`MapData.Block.colour`); glass is solid to BBs, bodies and bots' sight, and drawn see-through (`MapStyle.clear_kinds`).
- **The Street keeps concept 3's lines and A's head start (owner, 2026-11-01, ST1).** Diagonals across the lanes over railings, low walls
  and cars run to about 80 m (each lane's own lines are the concept's, at most 60 m), and the defenders reach flag A
  1.3 times as fast as the attackers (B 1.8 times) against the standard 1.6: both written down as The Street's
  exceptions (`FieldStandard.EXCEPTIONS`). Asked to keep the approved layout or move the defenders' spawn and add
  cover, the owner kept it (decision card, 2026-11-01).
- **The Street's metal railings are see-through bars; its wooden fences stay solid (owner, 2026-11-01, SR1).** Every
  railing block (`MapStyle.railing_kinds`) is drawn as bars and rails (`RailingConfig`); sight, bots' cover checks
  and their shot checks pass its box, and a BB meets only the bars and rails its path crosses (`Railings`,
  `WorldQuery.bb_ray`). Movers and thrown bombs still meet the box. Asked whether the 6 ft wooden garden fences
  should become see-through too, the owner kept them solid (decision card, 2026-11-01).
- **A crouched body is 1.25 m tall (owner's approval of Woodland concept 3, 2026-10-31, CT1).** Crouched past the
  threshold (MovementConfig.crouched_threshold) a character's collision body is `BodyConfig.crouch_height` tall, so it
  goes through Woodland's 1.4 m tunnels; under anything lower than a standing body it stays crouched whatever is held,
  until it is out. The nav grid walks a crouched body under such a roof and marks those floors low (`NavGrid.low`);
  bots (`BotConfig.low_crouch_ahead`) and walk-offs (`HitConfig.walk_off_crouch_ahead`) crouch a metre before one, and
  no vault or practice spot starts on one.
- **Woodland keeps its rare long gaps between trunks (owner, 2026-10-31, WR1 decision card).** Pinholes between trees
  run 100 to 160 m across the whole wood; each lane's own lines stay under 78 m and the Ridge overlook 86 m. Asked to
  keep them or thicken the wood, he kept them: Woodland's sightline exception is 170 m (`FieldStandard.EXCEPTIONS`).
- **Trees keep to their collision boxes (owner, 2026-11-09, WT1 decision card).** A tree model's trunk fills its
  block's box and its crown starts over `WoodsConfig.crown_clear` (2.6 m); a thicket's spruces stay inside its box.
  Asked whether young pines and spruces should match his photos instead (branches to the ground, spruces spilling past
  the thicket's edge), he kept the boxes: what you see is what stops BBs and sight.
- **A bush counts only the leaves its plant fills (LF1, from the owner's playtest 2026-11-17: hits on a bot in
  Woodland's ferns didn't land, Spotted missed it).** Since WG2 drew the ferns and shrubs as airy models, the
  simulation still counted each as a solid ellipsoid of its whole reach, so about half the BBs and looks it stopped met
  no drawn leaf. Now the leaves counted for BBs, sight, Spotted and bots' routes are an ellipsoid of shares of the
  drawn size on its foot (`BallisticsConfig.leaf_fern_shares` 0.6 across and 0.8 up, `leaf_bush_shares` 0.8 and 0.8,
  `Foliage.count_leaves`), measured against the models with `tools/bush_opacity.gd`; walking through and drawing keep
  the whole size. A new fern or bush model re-measures its shares. A thicket draws no core box at its spruces' feet
  (`PropDressConfig.model_cores` empty): the owner asked why the trees had boxes, and the spruces close it alone.
- **Woodland's thickets and trunks stop where their plants are drawn (WH1, from the owner's playtest 2026-11-22, item
  5: hits and spots on Woodland, his circled bank west of Hut row, still stopped on nothing).** A thicket's tiers
  (`TierSteps`, `MapStyle.tier_steps`) stand round each spruce, neighbours' boxes running on as one where they meet,
  so a line between two spruces' tops flies on; a thicket other rows close on every side stands as its box. TV1's
  rule that a touched side keeps the box's face (and its seam walls) is gone: it stopped lines on nothing drawn. Tree
  trunks taper in tiers from the ground under them (`MapStyle.round_trunk_tiers`). The reaches are the 50 % contour
  of the models as drawn, leaf cards cut out of their sheet (`tools/sight_truth.gd profile` and `trunks`); a new or
  rebuilt spruce or tree model re-measures them, and a change to Woodland's plants or colliders re-runs the probe.
- **BBs and sight meet the props as they are drawn (DG1, from the owner's message 2026-11-23: "ricochet should only
  happen against surfaces not empty spaces ... a bb should be able to go through it (think firing between branches of
  a tree). make sure all models in the game are updated").** Every prop PropDress lays (map models, Woodland's trees,
  thickets and logs, Subway's train fittings) is a ray body of its own faces where it is laid (`DrawnRays`); a leaf
  card stops a line only where its sheet's alpha passes the shader's cut. A BB's path, sight, a bot's shot check, a
  torch's spot, a thrown smoke or flash, where a tossed magazine lands and a held replica's pull-back (`bb_ray`, `sight_ray`,
  `ray_past_railings`, `drawn_ray`) meet those faces; a block its props stand in for keeps its box, on
  `DrawnRays.BOX_LAYER`, for the movers, the level ray (underfoot, vaults, leans, the dropped bomb, a magazine's toss), the bots' cover,
  the nav grid and the minimap. A new or rebuilt prop model needs nothing more; `tools/prop_ray_audit.gd`
  compares the game's rays with the drawn faces on every map. It replaces WH1's tiers and RoundSteps as what BBs and
  sight meet (they remain the bodies' collision).
- **Plant The Bomb is the third mode (owner, 2026-11-12, PB1).** His rules: the attackers plant a bomb at Site A or
  Site B on the defenders' side; the defenders keep it from being planted or make it safe. The attackers win when it
  goes off or the defenders are all out; the defenders win by making it safe or by getting every attacker out before
  it is armed. Every field hosts it. The bomb starts on the ground at the attackers' start; bots may take it and plant
  it on their own, "but the player should easily have enough time to pick it up"; defending, the player is "given
  enough time to attempt to defuse on their own", and bots defuse when the player is out or not near, or when the fuse
  would otherwise run out ("any other conditions but keep it fair"). He makes the bomb's and the defusal tool's models
  and the mode's sounds; a stand-in prop and synthesised sounds ship first. Claude's defaults, his to change
  (`PlantConfig`, `BotConfig` › Plant The Bomb): hold Use to pick up, plant and defuse; plant 3.5 s inside a site's
  4.5 m ring (Subway's 3.5 m); fuse 30 s; defuse 6 s, kept from half way; nobody drops the bomb by choice; with the
  bomb armed, the attackers all out does not end the round; time up before it is armed is the defenders' round, with
  up to 5 s more while it is being keyed in; going off is a field prop's pop and buzzer and gets nobody out; the bots
  leave the bomb to the player for 6 s (until the player is 10 m off without it) and the defuse to a player within
  15 m of it until the fuse leaves 4 s more than the work needs; a bot carrier goes in last, behind two of its team;
  where the defending bots' posts would leave a site open, half of them guard that site (`plant_site_guard_share`);
  a bot within 5 m of whoever is keying the bomb in or disarming it makes them out through smoke, the player
  included (`plant_gives_away`: without it a cloud over the bomb let a bot disarm it a metre from its guards).
  The mode is public, third on the Match page (Attack / Defend, Elimination, Plant The Bomb, Practice). The device is
  `Plant` in code (`Plant`, `PlantState`, `GameEvent.Kind.PLANT`, `HudPlant`, `PlantView`, `PlantShape`): the smoke
  and flash grenades were "bombs" there already (`BotBombs`, the player's bomb keys). Only the map file's words keep
  "bomb" (`bombSites`, `bombStart`, `MapData.bomb_sites`): a map names places as the player does, beside its `flags`,
  and no grenade has a site. A carrier 15 m off but a storey above or below the bomb has no claim on it
  (`BotConfig.plant_player_level`). A carrier hit in the air leaves the bomb on the floor it last stood on, and one
  hit in a lift on the landing the car last stood at, never in the shaft. The bot that fetches a bomb from the ground
  is the nearest on its storey, or the nearest of all with none there, and it keeps the job until one on the bomb's
  storey is nearer: level distance says nothing between bots a storey off. Measures: `docs/records/PB1.md`.
- **No animations on Plant The Bomb's bomb (owner, 2026-11-13, PB3).** He turned down animated hands on the bomb
  ("That's awful"): the player sets it on the ground, holds Use with a progress bar on screen, and carries it as a
  "weapon" in the weapon rail; a bot setting it "just crouch[es], no weapon equipped near the bomb"; once anyone arms
  it, "BOMB ARMED" shows under the score bar. Claude's defaults, his to change: the replica is put away for planting
  and defusing alike and drawn again after (`PlantConfig.redraw_scale`); the player is not made to crouch; the bomb
  is set `PlantConfig.set_ahead` (0.55 m) in front of the feet, short of a wall and inside the site's ring, so it is
  in sight when you look down a little (it is about 70° below a level view); its rail row is keyed with Use. Record: `docs/records/PB3.md`.
- **A field's layout is judged on its play record (owner, 2026-11-12, MB1).** He asked for every field to be analysed
  like a Counter-Strike or Valorant map (sight lines, chokes, heat maps, cover, every piece placed on purpose) and
  changed, with one rule: no new model or sound; a field may be resized or cut if balance wants it ("Balance and
  gameplay is most important"). `tools/map_heat.gd` (where bots stood, every knock-out, every round's end),
  `tools/map_survey.gd` (every stand point's exposure, longest line and walk from each end) and `tools/maps/plan.py`
  (pictures and a report by area) are the measure; a layout change quotes them before and after in its record. No
  field was resized: the first knock-out comes 15 to 24 s into a round on all three.
- **A lane is laid for the planner (2026-11-12, MB1).** Its last two points are Attack / Defend's defender posts and
  stand on the site behind cover, never at a spawn's mouth or a stair's foot. Either side of the field's middle it
  has one point, about equally deep, and none between: a squad sweeps to the first point past the middle
  (`RoundPlanner._points_to_middle`), and the end sent deeper loses (Depot's west won 44 % of Elimination's rounds
  walking 6 m deeper down the Chrono hall, 55 % dead even, 50 % with the middle lane's pair 0.8 m east of even, before
  RP1's replicas; Woodland's west 40 to 44 % sent over the North bridge, 50 % stopped at its head). No
  lane takes a way a bot is slow on (Subway's spiral stair was, about 40 s against a lift's 10, until SW1 made it a
  6 s walk and gave it a lane), and none goes through a gap a squad can't pass abreast.
- **Each of Depot's flags stood between two crate stacks (2026-11-12, MB1; the poles moved 8 m in at DC1, below, the
  stacks stayed).** One hid the pole from the site's
  doors, the other from the A stairs or the B ramp; the two corner stacks behind the poles are gone. The defenders'
  posts are behind them and the Garage's behind its dog-leg stacks, so Attack / Defend is fought on the sites (the
  knock-outs there went from 70 to 203 against the attackers to 148 to 208, at 10 m, not 16, and a flag goes up in
  45 % of rounds, not 27 %).
- **Depot is the compact hall (owner, 2026-11-15, DC1: "Go with the recommended options", the map redesign's
  concept B).** The west 10 m is closed (98 x 72 m, x -44 to 54); the west spawn room, its stairs and its two-screen
  chicanes are the concept's moved 10 m east onto the old Mid exit, opening straight onto Upper mid behind a crate
  rack. The mock-up closed 13 m with the spawn line in the open Mid exit, seen from Upper mid; a room with chicanes
  needs the 10 m. Flags and bomb sites stand 8 m in from the sites' far ends (A 36.5, -26.5; B 37, 27.5), so the
  defenders have ground in front of them. The chrono hut and its overtime flag moved 4.5 m east onto the new middle
  (both ends walk about as far to it). Bots take five lanes: each side's corridor, each side's rooms and the middle,
  and Depot's defender posts stand forward of the poles (the Offices door, Lower mid and the end of the Containers,
  the last two behind low crates), not on the site: MB1's posts-on-the-site rule gives way here. The rule that both
  ends reach the Chrono hall together and each owns a side room by 1 to 4 s still holds, timed from the new middle
  (test_depot_hall). The quiet east strip behind the new sites (A stairs, B ramp) was left as it is.
- **Woodland's lanes are broken by pieces on the high ground and by leaves (2026-11-12, MB1).** A hazel hedge on the
  Ridge's brow, a fallen tree and a log stack at the North bridge's heads, a west wall with a window and a doorway on
  the Fort, a fallen tree in the Clearing where the west's sweep ends, two spruce thickets on the Ford's east bank with
  hazels on the crest at the head of its ramp, and a log stack beside flag B, whose forward defender waits behind the
  crates north of the road mouth (in the mouth he was shot from 25 m before a fight reached the flag). (MB1 also
  laid three fallen trees and a log stack across the Long road; the owner had the road cleared, MB2 below.) A piece
  in a dip hides nobody on a rise behind it (the road west of the Culvert looks over a 1.8 m stack in the dip at a
  chest by flag B's pole, 55 to 60 m off), and a screen with one gap is a trap for whoever must come through: bushes are walked through on a broad front.
  A pole walled on two sides hides whoever raises it as well as whoever holds it: a pen of two stacks round flag B,
  with the defenders' posts inside it, gave the attackers 78 % of 120 rounds, and came out. The north lane's two stops
  are at the North bridge's west head (the field's middle crosses there, and the bridge is a footbridge 1.8 m wide:
  sent over it to its east end, the west lost that lane 133 to 187). The lanes' ranges now differ (Elimination's median
  knock-out: the road 14 m, the Clearing 19 m, the north 26 m; each was about 40 m). The Ridge's 86 m overlook of the
  WR1 decision is gone; the 170 m exception stays for the pinholes between trunks.
- **Woodland's Long road is clear (owner, 2026-11-12, MB2).** "I don't want woodpiles over the road ... The road
  should be clear." Nothing stands on the road's 5 m gravel strip from camp to camp: no woodpile, no fallen tree, no
  spruce (`tools/woodland/check.py`, `test_mb2_qa`), and a thicket keeps 3.5 m off its centre line. MB1's three
  fallen trees and its stack across the road are gone, and the stack lowered to 1.8 m with spruce behind it (his
  card, "Lower it to 1.8 m") was never merged; every woodpile and cordwood stack on the field is 1.8 m (his
  2026-11-09 ruling) and only the camps' gate screens stand 2.8 m. The road itself ends its long line: west of the
  Culvert it bends south round one stand of spruce and back north round another, and nobody sees through the double
  bend from either side (the longest line along the strip is 63 m, from the west camp's gate down to the bend, and
  57 m from the Sawmill's road mouth to it; the Truck bend to flag B was one 60 m line). The south lane's two stops
  are at the bend's east mouth and the Culvert's west head. At flag B the sawn boards moved from the pole's north
  side to the shed's east end (beside the pole they hid whoever raised the flag from the defenders coming back, and
  the defender behind them lost his duel with the pole 10 to 18 a hundred rounds, 24 knock-outs to 43; from the Back
  track's corner he now wins it 15 to 13), and the verge stack west of the road mouth is turned across the verge to keep the bend,
  55 m off and 0.9 m higher, off the pole's ring. Bots, 6v6, Normal, the same 32 seeds: the west end takes 47 % ±3
  of Elimination's rounds (48 % ±3 for MB1's road; band 45 to 55) and the attackers 69 % ±3 of Attack / Defend's
  (62 % ±3 for MB1's road; band 40 to 65, so outside it: `docs/KNOWN_ISSUES.md`). Both were measured before one
  Brow hazel moved off the north lane at the end of MB2; with it moved the west end took 41 % ±3 and the attackers
  68 % ±3 on the same seeds (MB3). MB4 put the hazel back once BU1 had bots in one bush shoot it out: it is the
  west's screen at the Ridge's brow, and the west end takes 47.6 % ±3.2 again.
- **Woodland's flag takes 9 s to raise (owner, 2026-11-13, MB3).** His pick on the card "Make the flag take longer
  to raise on Woodland, to help its defenders?": "9 s on Woodland (7 s now)", over 8 s, leaving it, and moving both
  flags. Every other field keeps BP8's 7 s, and the 3 s hold is the same everywhere. A field's raise is its Raise
  cell in `data/maps.md` (3 to 20 s, blank for the game's), played by Skirmish and Custom alike; no menu sets it.
  Why Woodland: its poles are 77 m apart, the attackers all go for one of them, and only the two defenders posted
  there are near it, so 7 s was up before the others arrived. On the field as MB2 left it (its hazel moved) the
  attackers took 68 % ±3 of rounds at 7 s (245 rounds, seeds 1 to 32, band 40 to 65 %) and take 60 % ±3 at 9 s
  (231). By the pole the attackers stood nearer in a round's last 15 s they won 72 % ±3 at flag A and 65 % ±3 at
  flag B (64 seeds, 7 s), so flag B's cover was not it, and sending more defenders to pull a flag down
  (`BotConfig.retakers` 3 or 4 for 2) moved it by less than the noise (`docs/records/MB3.md`).
- **Woodland is Concept B of the map action redesign (owner, 2026-11-15, WB1).** He picked the recommended concepts
  ("Go with the recommended options"; report https://claude.ai/artifact/MJvwgMNiyip7EaH5Mxa6Sz). His pick: the field
  keeps its size and its road stays clear; six bot routes, the north edge (Pine slope, the Ridge's far side, the
  stream's north end, the Tower), the north middle (between the west thickets, along the Berm, over the stream north
  of the Clearing to the Hollow way's head) and the south middle (the Clearing's south side, over the stream by the
  Knoll, to Log stacks) joining the north, middle and south; flag A in Fern hollow beside the oak west of the Fort and
  flag B at Log stacks, about 14 m nearer the stream, the bomb sites with them; each route's forward defender post on
  the stream side of its flag.
  WB1's own choices (Claude's defaults, `docs/records/WB1.md`): flag A at (42.2, -41.4), 1.4 m off the concept's
  (41, -42) so the oak's trunk is out of the ring; flag B at (40, 42) in the pocket of three cordwood stacks, because
  the concept's (36, 40) was on the gravel's edge and anywhere else on that verge the road's S, 40 m west, saw the
  pole down the Culvert's straight, a line along the strip itself that no piece could shut (MB2's rule that the road
  west of the Culvert sees nothing of B holds). The pole's crouch crate moved with flag A, to its west side; at B the
  pocket's stacks stand where the Sawmill's cover stood from the old pole (2.6, 4.2 and 4.7 m off, for 2.9, 4.3 and
  6.0 m). The Fort and the Sawmill keep their other pieces and names as the defenders' ground behind the flags; the
  areas at the poles are A site and B site; the Box lantern and the Sawmill's work lamp moved to the flags. The middle
  route ends at Hut row; the two middle routes' last posts are the concept's, 14 m and 10 m short of their poles on
  the way the attack comes (by the poles the attackers won 64 % ±3). Woodland's fuse was 27 s
  (25 s from PB5, 26 s from BP10). Bots, 6v6, Normal, seeds 1 to 32, on main with RV1's route variety: Attack / Defend attackers 55 % ±3, the first
  hit at 20 s (24 s before), half the knock-outs outside the defenders' third (12 %); Plant The Bomb attackers 47 % ±3
  at 27 s (before RV1 merged: 59 % at the old 23 s, 51 % at 27 s). The ground a bot stands on in at least one round
  in ten grew by 28 % in Elimination and in Attack / Defend.
- **Subway's flag B stands on the north platform (2026-11-12, MB1).** It stood on the stair landing 11 m from flag A,
  and the north platform saw 1 % of the fights; now each platform holds a flag. The north lane runs that platform from
  the lifts, the south lane takes the escalators and the concourse to the middle stair, where two defenders hold; the
  north lane has one stop 4.45 m either side of the field's middle. No block moved.
- **Subway is a station on two levels (owner, 2026-11-15, SW1: "Ticket hall and concourse should be one single level
  now").** The ticket hall stands on the concourse's level (game 8.9 m), over the old booking hall and west passage, and
  the street level is gone, with the upper escalators (`escalator_upper.glb` in `_archive/`); the lifts stop twice
  (Ticket hall, Platforms) and keep 4 s a stop, now for 8 m; the spiral stair (eight flights) runs from beside the gates
  to the south platform's west half, and its top landing meets the hall floor flush, so bots walk it (its 15 cm slot
  read as a drop and no bot ever used it). Five lockers went (two from each passage, one from the old booking hall), so
  the upper level's longest line is 57 m, the hall's west end to a passage's mouth (it was 28 m); a short pier at each
  mouth keeps the hall's spawn from seeing down the passages. Its lanes are five: concept A's (MR1) north passage lane
  and a spiral stair lane join the three. Bot matches (6v6 Normal): see `docs/records/SW1.md`.
- **Subway's Plant The Bomb sites in the south train and on the north track bed, the defenders spread (owner,
  2026-11-29, BS1: his pick, "Option 2, full package", of the concept report on his note "the Subway map feels
  unbalanced/too easy ... enemy bots tend to group up").** Site A stands inside the south train's first car beside flag A
  (a 1.6 m ring, the car's width) and B on the north track bed west of the works wagon (1.75 m); they stood on the platforms
  east of the lower hall's doors, rings out over the edge, one huddle apart. The Tunnel end's lanes end on posts spread
  round both sites and its forward spawns are three (East passage, South train east, North tunnel), so the respawn
  panel takes a fourth key (Smoke's). In Plant The Bomb on Subway (its map's `bombDefendersSpread`, `BotConfig.for_map`)
  a respawned defending bot takes the lane fewest of its team in play hold (`RoundPlanner._emptiest_lane`; it took the
  one nearest its spawn, so the respawns piled onto two posts), goes after someone only within
  `plant_defend_search_radius` (8 m) of its post and, with respawns, `plant_respawn_retakers` (3) go for a planter. On
  every field the three put Depot's and Woodland's attackers at 37 % and Woodland's rounds running out the clock at
  44 %, so they stay Subway's. Attack / Defend keeps its poles; its defenders hold the new posts, and against Hard
  bots wait 14.8 s (`data/maps.md`), the scale's 13.3 s leaving the attackers 40.7 %. Bot figures: `docs/records/BS1.md`.
- **Stockade is out of the game (owner, 2026-11-15: "Completely remove stockades map from game").** The dev-only
  Plant The Bomb field (SK1, #344) is gone with its data, tools, pictures and tests; its build is in git before this
  change and its record stays in `docs/records/SK1.md`. Plant The Bomb plays on Depot, Woodland and Subway.

## Replicas, Loadout and levels

- **The Compact SMG and the Pump Shotgun are public, and swap levels (owner, 2026-11-14, AUD1).** Asked whether
  the two should leave Dev content in 0.1 Dev 3 and whether their unlock levels should swap, he answered yes to both:
  the Pump Shotgun unlocks at level 10 and the Compact SMG at 12 (SH1's level 12 and LV15's SMG at 10 below are
  overtaken), both `public` in `data/pool.md`. The bots' Breacher and Clearer kits are carried in every match since,
  the Clearer indoors only.
- **Replicas are made of steel, aluminium and polymer under any paint (owner, 2026-11-12, MQ1).** "Pistol slides
  are metal and body's made of polymer/plastic. Rifles should be mostly metal and sniper rifle barrel is metal." On
  the first pictures: "Black polymer should be darker but not as dark as the black metals. Also, the white polymer
  should be less bright. I don't like the wooden sniper rifle so remove that and keep polymer." So black metal is
  the darkest, black polymer a shade lighter, white polymer an off-white, and the sniper's stock stays polymer; no
  replica is wood. The values are `ReplicaSurfaces.LOOKS` (docs/records/MQ1.md).
- **Metal and polymer are a close shade (owner, 2026-11-15, MQ4; replaces the MQ1 shades above).** "Materials on guns
  clash too much. Metal is too shiny and the polymer is relatively very dark. Materials should generally be a close or
  similar shade but appear slightly more metallic (metals) or matte (polymer)." Steel and aluminium are now a satin
  coat (about half metallic, a broad highlight, near black when painted black) and polymer draws its paint nearly
  as it is; white polymer stays a touch off-white and no replica is wood. He answered "Perfect" to the pictures; the
  values are not re-tuned without him (docs/records/MQ4.md).
- **The AEG's delta ring, handguard gaps and forward assist (owner, 2026-11-15, AF1).** On the all-angles sheet,
  against an M4 quad-rail photo: the ring "should go around the full body" (the rail covered its top), the handguard
  "should have gaps in between the rails (not the rails themselves)" and the forward assist was "too small and
  recessed. It should be slightly larger and stick out at more of an angle." So the upper's top rail stops at the
  ring and the handguard's starts in front of it; the handguard is hollow with a row of oval slots in each corner
  between two rails (the lower ones a little shorter, as on the photo), the barrel and a gas tube seen through them;
  the left rail cover is a rail's height; the forward assist's axis turns 18 degrees out toward the back. The bots'
  copy keeps a solid handguard: at its 3,000 triangles the slots frayed (docs/records/AF1.md).
- **The Cyber Pistol's grip is the GBB Pistol's shape (owner, 2026-11-12, MQ1B).** "Can you redesign the
  handle/grip to be a similar shape to the GBB pistol?" and "The cyber grip doesn't look ergonomic. It has flat and
  sharp edges." On the first pictures: "Can you make the handle less curved on the back side? Also; the black grip
  area should be slightly smaller and angled in the same direction as the handle." Its grip is the GBB's rounded
  sections where the GBB's sit (front strap, finger grooves, width) with a back strap that runs straight from under
  the tang to the heel, and the power cell shows through a smaller window in each side that leans with the handle.
  He approved that version ("Perfect"); it is not reshaped again without him (docs/records/MQ1B.md).
- **The Vertical Grip is a little longer (owner, 2026-11-12, MQ2).** "When modelling the vertical grip can you make it
  a little longer?" Its body reaches 64 mm under the rail, from 53 (`VG_K` in `tools/blender/parts/attachments.py`);
  its stats are unchanged.
- **The next replica is a spring sniper rifle, and the owner is asked how to build it and its specs before work starts
  (owner, 2026-10-06).** The SMG and shotgun come after it.
- **The Cyber Pistol is the owner's own design and the level cap's reward (owner, 2026-10-04; level 10 since
  2026-10-13, level 15 since 2026-11-10, LV15).** It stays inside the pistol class's 1.0 J chrono limit: rifle power
  with pistol handling, the tightest spread and almost no kick. Hard and Pro opponents now and then carry it. It
  borrows its colours from his photo (mint, hot pink, black), never its logo or lettering. Redesigned from his three
  pictures (owner, 2026-10-12; RM5): small iron sights, and only the dark grey slide kicks back.
- **The AEG Rifle and the GBB Pistol are redesigned from the owner's reference photos, with no text or logo copied
  (owner, 2026-10-12; RM6, RM7).** Small, minimal iron sights; the old length, grip, magazine, rails and mounts stay.
  The Gas Pistol became the GBB Pistol, a blowback replica with the same numbers.
- **Your first-person arms (BL4, 2026-11-05; defaults the owner can change).** Dark olive gloves (as the figures wear, BL10) and olive sleeves, built
  from the MakeHuman CC0 arm with the figures' bone names, one hold per replica solved against its model with no face
  passing into it (owner, 2026-11-04: no clipping, a natural wrist). Pistols are held in the right hand alone, the left
  arm lowered out of view, until the two-handed thumbs-forward hold of his photos (`ref_images/hands/holding_replica`)
  is solved: the first tries bent the left wrist past 80°. The Sniper Rifle is held as the AEG is, the right hand
  round its raked stock grip (owner, 2026-11-06). A pistol sits high in the hand, the web on the back strap and the thumb forward along the frame;
  the rifle's support hand comes up under the handguard from below. The arms take no shadows in game (pressed depth
  broke the sun's shadow into patches). A robot player's arms are graphite and light grey. The arms work the Sniper
  Rifle's bolt (BP7) and, since BP8, change the magazine with the left hand on every replica, in step with its Reload
  clip: the hand takes the old magazine out, carries it down out of view and brings the fresh one up in hand
  (`ViewModelConfig.reload_carry`, `MagazineCarry`). Through it no more of either arm shows than the hand, the
  glove's cuff and the sleeve's hem at the screen's edge, or than the approved hold shows (tested at every key): the
  elbow is placed for the least arm on screen and each rifle and pistol is canted its own way
  (`ViewModelConfig.reload_cant_by`). On a fitted grip the left wrist bends 30° at most. A replica's model change means re-running `tools/blender/arms/arms.py`.
- **An optic removes a replica's iron sights completely, never folds them, on every replica now and later (owner,
  2026-11-05; GS2).** Every piece of the iron sights hangs from a bone ending in `Sight` and the game hides those
  bones' attachments (`IronSights`); a test holds every optic-taking model to it.
- **A gas pistol's slide is back only while firing or locked on an empty magazine, and only the slide moves: the
  barrel stays and shows in front of it (owner, 2026-11-05; GS2).** Every model rests with its parts home.
- **Glowing BBs are green and loaded At Night by default (owner, 2026-10-24; WL8).** A per-replica Customise choice
  (At Night, Always, Off), saved with the loadout; every bot loads At Night. Drawing only: a seeded match plays the same
  with every choice. Their greens stay more than 20 degrees of hue off every team's.
- **The Loadout and the Armory open only between matches, never from the pause menu (owner, 2026-10-03).** The practice
  range's pause menu offers the Loadout, because a range has no match.
- **Five saved loadouts, and the one carried follows your edits (2026-10-13, SL1; Claude's default).** Every change goes
  to the current saved loadout, so there is no Save button; Replace copies the one carried over another. Gear not
  available now stays picked, plays as the default and shows as locked.
- **`pool.md` (what exists), `stats.md` (how it shoots) and `levels.md` (what each level unlocks, and the XP) are
  hand-edited data the game reads (owner, 2026-10-04 and 2026-10-13).** A row the game can't read is skipped with a
  warning and fails its test. Item IDs are six digits, permanent and only added to. Tags (`gas`, `top-rail`) decide what
  fits.
- **No rarity tiers: every item is one item, with one set of numbers (owner, 2026-10-13).** The Cyber Pistol keeps its
  Legendary numbers; the AEG Rifle and GBB Pistol keep their Common ones; the Low-Cap Magazine carries 180 BBs and
  changes quicker; the Long Barrel adds 10 % energy and groups 10 % tighter.
- **A battery sets the rate of fire, not the energy; stronger gas kicks harder; parts are trade-offs, never straight
  upgrades (owner, 2026-10-04).** Red and Black Gas add +10 % and +20 % recoil.
- **Site chrono limit per class: 1.20 J for rifles, 1.00 J for pistols, on the rated energy at the factory BB weight
  (owner, 2026-10-04).** Silencers yes and barrels no on the pistol.
- **The Loadout and Customise offer what you have unlocked and show what is still to unlock greyed, with the level that
  unlocks it (2026-10-13).** A new unlock is never fitted for you (owner, 2026-10-04). The Armory shows the whole track.
- **Levels (owner, 2026-10-13).** Everyone starts at level 0 with the GBB Pistol, the AEG Rifle and their power
  sources; the cap is 10, with the Cyber Pistol at the top. `levels.md` lists what each level unlocks. The cap goes up by
  adding rows. Unlocks are never taken away: an item moved up stays with whoever has it.
- **The cap is 15, with a replica every five levels (owner, 2026-11-10; LV15).** The Sniper Rifle at 5, the Compact
  SMG at 10 and the Cyber Pistol at 15; every level gives something public. Levels 1 to 10 keep their XP, so no save
  changes level; 11 to 15 take 1,400 to 1,800 (about 58 Normal matches to the cap). The cap goes to 20 or more with the
  Progression Update, its new levels filled with skins. The Armory's level track shows ten levels at a time, with
  arrows at its ends to turn to the next ten (owner, 2026-11-10).
- **XP numbers live in `levels.md` for the owner to tune (2026-10-13).** Every match gives XP except the range, the
  tutorial and any match using dev content or a cheat. About 250 XP a Normal match, level 10 after about 26
  (level 15 after about 58 since LV15).
- **Disable levelling is a Dev switch (owner, 2026-10-13).** It unlocks everything for the Loadout without touching your
  level and counts as a cheat: no XP, and the match stays out of the records.
- **In Practice you change gear from play, and it is your one loadout (2026-10-13, M95).** The Loadout key (L) opens it
  there on the slot in your hands; what you pick at the range goes into the next match. The owner approved one loadout
  (2026-10-22, RG5); with Disable levelling the picks stay sandboxed (locked gear plays as the slot's default again once
  levelling is on).
- **Aiming down the 2x scope looks like the red dot: the replica stays in view and the world shows round it (owner,
  2026-10-13, Dev 5 playtest note 5).** The view zooms 2× and the scope's rear glass shows the world; the dark surround
  is gone, so the scope's cost is its slower raise alone.
- **Sights in play (owner, 2026-10-19, AT3).** The 2x scope magnifies only inside its glass, with its body showing round
  it and no dark surround; the red dot is a lit dot on clear glass. Attachments look like their models at all times: in
  hand, on figures and in menus, from the same model.
- **Parts on figures wait for the art pass (owner, 2026-10-19).** A figure's replica is one cut-down mesh, so a part's
  figure copy sits over its standard magazine or flash hider; the figure models get those split out in the art pass.
  Nothing shows it until then (bots carry no parts). *Done in TP1 (2026-11-05): the figure copies are cut down from the
  hands' models with the magazine, flash hider and iron sights apart, and `ReplicaParts.fit_figure` fits the parts.*
- **The Sniper Rifle (owner, 2026-11-02, SN1).** Pulled into 0.1 from the Replica Update: like the AEG with a longer
  barrel, spring driven, **single shot** only, and it **comes with the 2x Scope fitted**, which can be taken off or
  swapped. It unlocks at **level 5** with the 2x Scope (moved from level 7 so it comes with the rifle) and the M130
  Spring; Red Gas moved from 5 to 6 to spread level 5 out; the cap stays 10. Springs are set out as the gases are: the
  M130 as it comes, the M140 (level 7) and M150 (level 9) adding 10 % and 20 % energy and kick.
- **Defaults taken for the Sniper Rifle (SN1, the owner may change any).** A **sniper site class with a 2.3 J limit**,
  as UK sites allow bolt-actions; 1.9 J with 0.30 g BBs (the heaviest the Loadout loads, so the BB range stays 0.20 to
  0.30 g for everyone); 0.8 shots a second (the charging handle cocked after each); 25 BBs × 4; a **hip spread** of 6
  (a new stats.md column: wider with the sight down, as it comes up the same as everything); the AEG's grips fit, no
  barrels or AEG magazines; stronger springs cock 5 % and 10 % slower. A **Comes with** column in pool.md fits parts as
  a replica comes. Bots with it raise the sight to fight and take a shot from the hip only inside 8 m; a Sniper kit
  carries it (Dev content only while it is dev).
- **The Variable Scope (owner, 2026-11-02, SN2).** The 2x Scope, but variable zoom and a little longer. Defaults taken
  (the owner may change any): **2× to 6×** in 1× steps, only in its glass as the 2x Scope; aimed through it the **mouse
  wheel** turns the zoom (up in, down out) instead of switching, and the zoom stays where it is left for the match;
  slower to raise than the 2x Scope (1.9 against 1.6); fits any top rail (the AEG Rifle and the Sniper Rifle); unlocks
  at **level 8**. The rifle still comes with the 2x Scope.
- **The Compact SMG (owner, 2026-11-10, CS1).** "A compact electric smg" in Dev 3 that "should feel and play unique";
  its specs and data first, and **no model until his reference pictures** (until then it was drawn, held and pictured
  as the AEG Rifle: ReplicaConfig.model). Defaults taken (the owner may change any): a rifle-class electric replica,
  **18 BBs/s**, **45 × 5** BBs, 0.75 J with 0.20 g, 1.4 s reload, 0.32 s draw, 0.6° spread, 0.14° kick, semi and full
  auto; two behaviours of its own, both new stats.md columns: **Pace 1.08** (run and sprint, not holstered) and
  **Moving spread 0.5** (half of what moving adds), with a **hip spread** of 0.75 (the column now takes under 1). Its
  parts: the optics, the laser, the silencer and the torch, not the grips, barrels or AEG magazines. **Level 10**, with
  the Variable Scope so the level isn't empty with Dev content off (LV15, owner 2026-11-10; level 7 at first). A
  Breacher bot kit (red dot, rushers and flankers). Its own sound profile `smg`, a stand-in from the owner's AEG motor
  until he records one.
- **The Pump Shotgun (owner, 2026-11-12, SH1).** "I want to add a shotgun replica to the game... find specs for this
  replica to make it feel and play unique compared to other replicas. Ask me questions about how I want to build it."
  His answers to the seven questions: **spring** driven; **three BBs a pull**; its shell **swapped like a magazine**
  (a 30 BB box, ten pulls; not shells pushed in one at a time, which the roadmap had pencilled in); it **shares the
  Sniper Rifle's springs** (the M130 as it comes, the M140 and M150 fit); the default parts (**any optic on a top
  rail, the Red Laser and the Weapon Torch on a side rail; no grips, since the pump is the grip, no silencer, since it
  has three barrels, no barrel or magazine parts**, and no shotgun-only parts for now); a **full stock**; **level 12**.
  Defaults taken (he may change any): the name; a rifle-class replica, **0.65 J** with 0.20 g, **1.7 pulls a second**
  with a pump after each (single shots only), **30 × 5** BBs, 1.2 s reload, 0.5 s draw, 0.5° spread, 0.45° kick, hip
  spread 0.7; two new stats.md columns, **BBs per shot 3** and **Pattern 1.2°** (each BB that far off the shot's line,
  an even triangle with the first straight up, each with its own scatter; one hit is still one hit). A Clearer bot
  kit (red dot, rushers and flankers); bots hold their pull past about 29 m, where the pattern is wider than a body.
  Its own sound profile `shotgun`, stand-ins from his sniper and magazine recordings until he records them.
  **Its model (SH2)** is from his five photos of the same day: "Do not include the sights seen on these replicas.
  Make the quality of the model the same as the other replica models. Use the correct materials and textures
  (metals, polymer)", and it follows the model-quality work (MQ1's steel, aluminium and polymer surfaces). So it has
  **no iron sights**: with no optic it is aimed along its top rail. A top rail for any optic and a short rail each
  side (the Red Laser left, the Weapon Torch right); in first person your left hand holds the pump and rides it back
  and home after each pull. His photos show two builds of the replica; **photo 4 (the flat left side with the M4
  stock) is the one traced**, with photo 3 for its depth and photo 5 for its right side. Photos 1 and 2 show a
  different pump and grip and are used only for the muzzle, the shell and the receiver's top.
- **The GBB Pistol shoots 0.70 J and the Compact SMG 0.85 J (owner, 2026-11-12, PH2).** "Increase gbb pistol to 0.7J
  and SMG to 0.85J", after PH1's audit found the pistol's 0.52 J below a real green-gas pistol's. This replaces CS1's
  0.75 J and the pistol's 0.52 J. **Each keeps its job through its hop-up, not its energy** (the default taken to his
  "would that still be balanced?"): the extra energy is a quicker BB and a little reach as it comes, and the furthest
  either can be tuned to stays where it was. The pistol's hop-up tops out at 0.19 (0.3) and comes at 75 %: 29 m as it
  comes and 31 and 32 m on Red and Black Gas (the Cyber Pistol 33 m as it comes), and at most 37 m tuned, with any gas
  and BB weight (the Cyber Pistol 38 m tuned; untrimmed the pistol reached 42 m on Black Gas with 0.32 g BBs, beside
  the AEG Rifle's 44 m). The SMG's tops out at 0.135
  (0.15) and comes at 95 %: 30 m as it comes and 31 m at best, beside the AEG Rifle's 39 m. **A change to a replica's
  hop-up range converts saved dials** (`ReplicaRulesConfig.hop_up_rescale_v1`, loadouts.save version 2), so a saved
  setup lifts as it did (`docs/records/PH2.md`).
- **Every replica and part has a job of its own (owner, 2026-11-12, RP1).** "Make sure each weapon has its own
  strengths and weaknesses. Each weapon should feel unique and attachments should offer incentives to use while also
  feeling unique from each other. Feel free to make any changes to the specs." Defaults taken (the owner may change
  any; the numbers are `data/stats.md`'s, the reasons `docs/records/RP1.md`): the AEG Rifle the all-rounder; the GBB
  Pistol the quickest to hand; the Cyber Pistol keeps his design above (rifle power, the tightest automatic, almost
  no kick) and pays for it in BBs (30 × 3) and on the run; the Sniper Rifle slow on its feet; the Compact SMG as
  approved. The Vertical Grip steadies the spread on the move, the Red Laser tightens only shots from the hip and
  costs handling, the long barrel is reach alone, the hi-cap changes slower, the LiPo and the stronger gases kick
  harder; every optic is a little slower to bring up than the iron sights (the Red Dot too: no part is
  free). **The springs differ (owner, 2026-11-12: "Springs should have differences")**: the M130 quick and quiet,
  the M140 the middle one, the M150 the long shot with the slowest bolt, the hardest kick and the loudest crack (a
  Heard from column on the power sources). The numbers above this entry (the Long Barrel's 10 % tighter groups, the
  gases' and springs' +10 % and +20 % recoil, the scopes' 1.9 and 1.6) are as ruled then; stats.md has today's.
- **Every level takes 1.5 times the XP it took at LV15 (owner, 2026-11-22, PC1: "the XP earned is fair but maybe
  increase the amount of XP required per level").** XP per match is unchanged; level 15 is 21,750 XP, about 87 Normal
  matches (58 on Hard). A save keeps its XP and unlocks; its level number may read lower.

## Menus, HUD, settings and accessibility

- **The Compact SMG's model (owner, 2026-11-10, CS2).** His photos came at 07:04 ("Create an initial model based on
  this MP5 smg", with small rails for attachments and his magazine photos). Defaults he may change: the stock collapsed
  as in his side photos, a short top rail and a short rail each side of the handguard (no under rail: it takes no
  grips), the curved steel magazine (the polymer one with a window could be a second magazine later), the drum's
  aperture opened to a ghost ring so the post shows aimed, and no markings. His rulings on version 2 (09:23): the
  grip, trigger guard and housing one piece; lower rails; rounder stock edges; the barrel joined to the muzzle; the
  rear sight seated, not floating; the cocking handle a bolt, not a disc. On version 3 (10:14): no gap between the
  handguard and the front block, the barrel attached from the body to the muzzle, and the grip, guard and housing
  reading as one piece.
- **Settings after the Dev 6 playtest (owner, 2026-10-16; ST1).** Groups: Display, Graphics, Gameplay, Audio,
  Controls, Accessibility, Save file, Dev (Looks went with its only row, Robots, now a Dev Easter egg: 2026-10-24, RB1).
  Defaults: sound cues red, scoreboard 100 %, aim
  Toggle (now Hold: the 2026-10-18 ruling above), crouch Hold, volumes master 100 %, effects 80 %, power source 100 %, ambience 60 %, interface 50 % (volumes changed
  2026-10-29: the next ruling). The Retro
  look is a Dev setting again, Realistic colours moved to the Loadout's Colour tab (MR1), and the Voices placeholder is
  gone. The side rail's level reads "LV 3" (UR1).
- **First-start defaults after the 0.1 Dev 1 playtest (owner, 2026-10-29; FB2).** Volumes: master 100 %, effects 70 %,
  power source 100 %, ambience 30 % (20 % since 2026-11-01: Audio), interface 40 %. The game launches in exclusive
  fullscreen (on the display it opens on). V-Sync is off. Edge smoothing is Off, on every graphics preset (a player who
  turns it on keeps it, as Custom). A save from before (settings version 1) moves a value still equal to the old default
  to the new one, once; a value the player changed is kept. Reset to defaults gives the new values.
- **First-start defaults, 15 November (owner, 2026-11-15; FV1).** Field of view 87 (was 90). Volumes: master 90 %,
  effects 80 %, power source 80 %, ambience 30 %, interface 40 %; the Power source bus plays 1.25 times its slider
  (`Settings.VOLUME_GAINS`), so 80 % is the old 100 % and 100 % is louder than before. A version 1 to 4 save still on
  its old defaults moves to these, once; a Power source the player set is divided by its gain so it sounds the same;
  any other value the player changed is kept.
- **Reloads are manual by default (owner, 2026-10-29; RL2).** "Weapons currently automatically reload. This shouldn't
  happen. By default a prompt should come up for the player to press the R button. In the settings there can be a
  setting to toggle between manual and automatic reloads." Settings › Controls › Reload: Manual (the default; an empty
  trigger pull only clicks dry, and a prompt with the Reload key as bound shows under the crosshair) or Automatic (the
  empty pull reloads, as before). The prompt is the one exception to "no hints teaching the controls". Bots reload by
  their own command either way.
- **A button is as wide as its words, and a group is one width (owner, 2026-10-29; FB1).** "Buttons should not be wider
  than the text in them, however keep the width consistent." Each button is its words plus the theme's padding; the
  buttons of one group (a row, a column or a bar on one screen) all take the widest one's width, set by one helper
  (`ButtonWidth`), never per screen. It covers the side rail's tabs, the Match page's choices and level buttons, every
  Settings choice row, the pause menu, the dialogs and the notices. Settings' BACK is a small button at the bottom left.
  Cards with a picture or a paragraph (maps, modes, replicas, parts) are panels, not buttons, and still fill their
  column; quiet text links (Report a Bug, Licences, Rename) are words, not boxes; a key's box in the Controls list is a
  field and keeps one fixed width.
- **Compact, steady menus; help only where it is needed (owner, 2026-10-29; UI1).** "Go over the entire menu UI and
  make it more compact … There should be no overlayed elements, clipping, change of text, movement … Only keep
  text/descriptions/information if it is important." Every menu control is one height (`GameTheme.CONTROL_HEIGHT`, 34 px
  at 1080p) on one type scale (labels 16 px capitals, controls 14 px, notes 14 px); a switch is a fixed-size pill with no
  words. Pressing, hovering or picking anything moves and resizes nothing else, and every button carries every state's
  box (`GameTheme.dress`), so no state cuts its words. A line of help stays on screen only where a player would be stuck
  or surprised (the key-binding hint, the order wheel's Hover and Click, "From the next start.", what Custom rules
  cost); the rest is the row's tooltip.
- **Esc anywhere in the menus asks to quit (owner, 2026-10-29; FB1).** Esc in the menus, Settings included, opens
  QUIT GAME? with QUIT and CANCEL, the focus on CANCEL; Esc again or CANCEL closes it. Anything with an Esc of its own
  takes it first (a dialog or popup, a key being rebound, the Loadout's rename or Customise, the credits and the
  report); in a match Esc stays the pause menu, and its Settings close on Esc. The wordmark is words now (UR1).
- **Leaving a match lands on the Match page, and your team is always on the left (owner, 2026-10-30; FB6).** Every
  way out of a match or the range goes back to the menus' Match page with Play focused and the picks kept. The score bar, the Tab scoreboard, the round table and the match summary put your
  team first, on the left, in its own colour, half time included.
- **Small menu rulings (owner, 2026-10-03 to 2026-10-07).** The tagline is "Call your hit. Go again." Menu headings and
  labels are in capitals, descriptions as written. Unbuilt items are listed greyed out with a LATER tag.
- **The menus grow with a tall window as the HUD does (UX1, 2026-10-17).** They scale by the window height over 1080,
  up to 2× at 4K, so 4K draws exactly as 1080 does (UI1, 2026-10-30; was 1.5×, the browser game's, which left most of a
  4K screen empty); 1080p and smaller draw as before.
- **A menu page is pinned to the window; only its long part scrolls (UX1, 2026-10-17).** The side rail, the heading and the
  main button always show; long lists scroll inside, fading at the foot while more lies below.
- **The order wheel is on Z (owner, 2026-10-04); Hold here X, Regroup V, Follow me F.** Orders end when their giver is
  hit and at each round start. A window that loses focus pauses the match. Out, a click (Fire) skips the rest of the
  round, or the pause menu's Skip to next round (owner, 2026-11-01, MC1; replaces holding Space, 2026-10-22, which
  replaced Esc, 2026-10-13): the rest is simulated at once and never shown fast-forwarded, then the round's result
  shows and the next round waits for a click on it (or the match's results follow).
- **A match waits for Continue once fully loaded (owner, 2026-11-01, MC1).** The loading screen's CONTINUE comes up
  only once the match is built, drawn and its shaders warm; the round clock starts on the press.
- **The UI redesign is concept B, Side rail (owner, 2026-11-02; UR1, replaces the blue and yellow look of 2026-10-05).**
  Frosted-glass panels over the field you picked, blurred; one teal accent (`GameTheme.ACCENT`); no blue and yellow
  outside the team colours. A text-only rail on the left, words centred, holds the AIRSOFT wordmark, MATCH, LOADOUT,
  ARMORY, SETTINGS, the level and QUIT. Field pictures are photo-mode views from eye height, never overhead; replica
  pictures share one scale and fit inside their boxes; Customise keeps the replica fixed and can turn it in 3D; the HUD
  minimap is square and the equipped grenade's icon is the bigger one. Concepts: `/mnt/project-files/concepts/ui-redesign/`.
- **The UI's highlight is blue, and the player can pick another (owner, 2026-11-15; UA1 and UA2, replaces Sunlit
  Concrete's bone accent).** The accent (`GameTheme.accent`) lights the main buttons, the picked and focused items,
  the rail marker and the comms wheel's lit button. Blue `#8fb0f0` by default; Settings › Display › Interface ›
  Colour also offers beige, red, green, pink, orange and violet (`game/config/ui_colours.gd`). Each is a soft, light
  shade with a dark ink, paler than the team colours so a highlight never reads as a team; team colours, signal
  yellow and the off-white text don't change with it. A change restyles the menus at once (they are built again).
- **There is no title screen (owner, 2026-11-02; UR1).** The game opens on the Match page. The version, the renderer,
  Report a Bug, Licences and Quit to desktop are in Settings › About (no title box there); QUIT is also at the rail's
  foot.
- **Headings use Barlow Condensed; words only, numbers stay Inter (UR1, 2026-11-02).** The owner picked concept B with
  its condensed headings. His 2026-10-07 ruling ("He finds Barlow hard to read, numbers above all") still holds for
  numbers and body text: scores, levels in figures, stats and every paragraph stay Inter.
- **The teams are Alpha (blue) and Beta (orange), although Beta is also the name of the Beta builds (owner,
  2026-10-07).** The hit feed reads "Beta 2 called HIT · Alpha 3": who called the hit, then whose BB it was; the player
  is "You".
- **Team colours come in Standard and High contrast sets, and props, kit and paint never use a team colour's hue
  (tested) (2026-10-04).** Colour is never the only cue: names carry a bar, exits a glyph and a distance. Exits take
  their set's colour (owner, 2026-10-17, AX1): Standard keeps the green, High Contrast's are hi-vis yellow. On day fields
  High Contrast's team paint glows faintly (0.3 of its colour; owner, 2026-10-17, AX1: "HC only"); Standard's has none.
  The plywood and mustard props that sat near Beta's hue were recoloured, not excepted (owner, 2026-10-23): plywood a
  duller tan, mustard toward yellow, at least 20° of hue from every team colour (HSL on linear RGB).
- **Menus are opaque (owner, 2026-10-03).** The controls list lives under Settings. The pause menu is Resume, Settings
  and Quit.
- **No map is loaded until Play (owner, 2026-10-03).** A match is a session built on Play and disposed on leaving.
- **The minimap shows teammates, and the other team only as patches where they were last heard (owner, 2026-10-04).** A
  hit call removes that player's patch. It names the area you stand in, with the names the bots call (CL1).
- **The full-screen map is the minimap whole, and Go there sends your squad (owner, 2026-10-31; FM1, Claude's
  defaults).** Held M shows the field north up over a dimmed screen with the named areas, and only what the minimap
  shows: no enemy but where your side heard them. Its pointer takes the mouse; a click there is a Go there, the ping's
  key a ping there. Go there (mouse button 4, the order wheel's Go There, lower right) is an order sent as a ping: the
  squad goes side by side to the spot, however far, and it turns to Hold here once all are there; at the same spot it
  stays, never cancels. Held rather than toggled, as the scoreboard; Mouse 4 because every key near WASD is taken.
  A ping with your view stops at the first thing it meets (a wall: its foot on your side); a click on the map goes
  anywhere on the field, seen or not (owner, 2026-10-31).
- **Hold Here's key on the open full-screen map is a Hold Here at the map's pointer (2026-11-07, BP6; Claude's
  default).** Behind the map the view it would read is hidden, so the key holds the spot under the pointer instead: the
  squad side by side across the way there, looking on along it, held until the order ends as any Hold Here (no
  quiet lapse, which only a Go there's hold has). Pressed again by the spot held it stays; off the field it says
  nowhere. Follow me and Regroup act as ever, being about you, not the view.
- **The full-screen map marks what never moves, and still no enemy (owner's playtest, 2026-11-01: "show objectives,
  location names, etc. make it more detailed"; FM2, Claude's defaults).** Over the minimap's view it adds the flags'
  letters (or Elimination's overtime spot), each end's start in the colour of the team starting there, the dead zones,
  the doors, place names sized by area with none over another (a smaller one moves aside or is left out), a compass
  and a scale bar; a header says what your side must do and a key explains the marks. Doors show where they are, never
  whether they are open. The field drawing it shares with the minimap tints the ground by what it is and shades
  slopes, so the minimap gets the same ground.
- **Ping is the middle mouse button, and Settings › HUD › Ping markers is On by default (2026-10-15, PG1).** One ping
  each, 8 s on screen with its distance, on the minimap too. Off hides the markers only.
- **Asking for a magazine is H and the order wheel's fifth item, Need a Mag (2026-10-15, MG1).** One press does what
  fits now: toss one to the nearest teammate asking you in reach, else ask if you are low, else say why not. Ping and
  Need a Mag are dead on the range and while you are out, as the order keys are (step 27 plan).
- **Settings › HUD › Mag hand-off is On by default (2026-10-15, MG1).** One line under the crosshair and a magazine
  glyph by the teammate's chevron, since names never show over heads; Off hides them only. The line says what the
  hand-off is doing and why not, never which key to press (owner, 2026-10-24: the recommended defaults; step 27 plan).
  A refusal picked on the order wheel shows in its middle, as order notices do.
- **Settings › Gameplay › HUD › Ammo counter is On by default; Off hides the BB counts, not the magazines (2026-10-15,
  AC1).** Each spare magazine keeps its bar, full while it holds any BBs and hollow once empty, with no fill level. No
  mag-check key (owner, 2026-10-06).
- **Key bindings: a key belongs to one action, and taking a used key swaps the two (2026-09-30).** Esc, PrintScreen,
  Pause, F11 (fullscreen) and the debug keys can't be bound. Fire and the four move keys can never be left keyless.
- **Zoom on the wheel: Zoom in and Zoom out share their keys with Next and Previous replica, and nothing else
  (2026-11-07, BP6; Claude's default).** The one exception to a key belonging to one action: the Variable Scope's
  zoom is two actions of its own, read only aimed through it, on the mouse wheel by default with the switches, so the
  wheel zooms aimed through the scope and switches otherwise, as before. A zoom put on any other action's key swaps
  with it as every key does (`KeyBindings.may_share`), so no key ever does Reload, Jump or fire one moment and zoom
  the next; one a zoom shares with a switch zooms only while aimed through the scope.
- **The hit marker has its own settings: on or off, colour and size (owner, 2026-10-13, Dev 5 playtest note 4; as the
  HUD tab concept he approved 2026-10-22, HO1).** The concept shows it on and white, so it starts as the HUD always drew
  it: on, a white X; red is one of its six colours. This replaces the 2026-10-13 "bold red X, off by default"; whether
  it starts on stays his call.
- **The menus are compact, to concepts the owner approved (owner, 2026-10-16, Dev 6 playtest items 9 to 21; MR1).**
  Match, Loadout, Customise and the Armory use the 15 px step for small text and 32 to 40 px controls. A mode is offered
  only on a map that hosts it, and a rule the mode doesn't read is hidden.
- **The mode cards' pictures are deleted (owner, 2026-10-17; KI2).** The cards are text boxes since MR1, so the pictures
  were never shown; a picture the player never sees doesn't ship.
- **The tutorial teaches leaning, and its read cards last 10 s (owner, 2026-10-17, Beta 1 playtest item 33; TT2; the
  tutorial dropped, owner 2026-10-25).** The lean step comes after Crouch: hold Q and E to peek either way, ticked
  once both sides are done. It teaches peeking, not resting on cover.
- **Beta 2 playtest, menus and HUD (owner, 2026-11-17, Beta 1 playtest items 1 to 33; UB2).** Gauge patterns start
  off and HUD opacity at 60 % (a save still on the old defaults moves to the new ones, settings version 6). The
  frame-rate limit is a slider from 30 to 360 with Off beside it (Off stays the default). A Tooltips switch sits under
  the interface colour, on by default. The loadouts' Rename, Duplicate, Replace and Remove sit in a right-click menu,
  not on the strip. Customise's 3/4 view has no ring under the replica. The team cards show their team colour only as
  the picked card's edge, with no bar down the left. The vault and climb prompt is the Jump key alone in capitals
  ("SPACE"). An order that ends by itself shows no notice ("Back to the team plan" is gone). YOU HAVE THE BOMB shows
  only briefly on the pick-up. Defaults taken: the Graphics tab fits one page with no scrolling (option A; his
  pictures of a single scrolling column are in the project's `playtest/ui-b2/`), and a round no longer live reads
  0:00 on the clock.
- **Beta 2 playtest, prompts, Remove, Spotted and haze (owner, 2026-11-20, Beta 2 playtest items 1, 2, 4 and 8; UB3).**
  Every prompt is the action, then the key in brackets, in capitals: "OPEN DOOR [G]", "CLOSE DOOR [G]", "VAULT
  [SPACE]", "CLIMB [SPACE]", "RELOAD [R]", "CALL LIFT [G]", "GO TO TICKET HALL [G]", "PLANT BOMB [HOLD G]" (replacing
  UB2's key-alone vault prompt). A loadout's Remove asks in a panel beside the right-click menu, not at the strip's far
  right. A single tap of the order wheel's key should be enough to spot. Volumetric haze is one switch, Off or On
  (replacing VF1's Off, Low, Medium and High, which looked the same to him); a saved level reads as On, settings
  version 7. Defaults taken: On draws VF1's High (80 m, 128 x 128, smoothed) and is on from the High preset up.
- **A UI redesign, a Visual redesign, an Audio redesign and a Performance update are planned for later, their versions
  not set (owner, 2026-10-13 and 2026-10-16).** Parked in `docs/IDEAS.md` until he places them, with no work before.
- **What got you is a switch, On by default (owner, 2026-11-22, PC1: "no auto option. toggle on or off").** It replaces
  Auto (Hard bots only), On and Off; settings version 8 brings Auto and On over as On and keeps Off. A Z tap turns the
  view as the mouse moves (owner, 2026-11-22: spotting "hitched": the view stood still for the 0.3 s tap and then
  jumped); held past a tap, the view stays where it is (never moved as the wheel comes up) and the mouse is the
  wheel's.

## Audio

- **Every sound started as a recipe synthesised in code (2026-10-03); the owner's own recordings replace them as he
  makes them (owner, 2026-11-02 and 2026-11-03, AU2).** Replicas sound like toys: mechanical and plasticky. He rejected
  the synthesised and CC0 drafts and records his own (`docs/ASSETS.md` › Made by the project); `tools/cut_recordings.py`
  cuts them in at the old sounds' levels. His rulings on the first batch: reuse his pistol sounds for the other
  replicas where they fit; "Magazine in/out" and "Metal slide" are the pistol's; the beep is for anything that needs a
  beep; cardboard goes wherever it fits even without a cardboard surface; the gas refill is not used; "empty lock
  back" is the slide locking back on the last shot.
- **Until the owner records a sound, his recordings stand in for it wherever they can, edited to fit, and each is
  labelled a placeholder with what to record (owner, 2026-11-03: "reuse any sounds where possible but label them
  placeholder and keep track of what new sounds i need to record"; "if you need to edit a sound to fit another sound
  that's OK"; AU3).** The list is `tools/cut_recordings.py --placeholders`. His whistle takes are set aside ("they are
  bad, my whistle isn't great") for a synthesised pea whistle until he records a better one. The AEG has more of the
  motor's whir ("a bit more of the electric motor whir"): 3 dB louder, 0.16 s a shot (was 0.11). The Sniper Rifle's
  spring is "a tiny bit more subtle and slightly more bass", then "a little quieter and less echo", and the shot has
  "a bit more of a thud", "more 'full' like a wooden thud noise" (2026-11-04, AU4): the spring 8 dB down, lower,
  darker and half as long; a knock on wood and a synthesised thump under each shot, and "more of a 'crack'" on top.
  The Cyber Pistol has "a tiny bit more of the motor whir" and "a slight hum of an electric motor (think of ... an
  electric vehicle or bike's motor)", not "too high pitched": 0.09 s a shot (was 0.07), 3 dB up, at about the motor's
  own pitch, a faint whine under it.
- **The owner's second batch (2026-11-04, AU5) goes in where it fits, and stands in where it's close.** His
  "Walking", "Running" and "Jumping" are on a "solid floor. not concrete but close", so they are concrete's sprint and
  landing and stand in for wood ("it can be used as a place holder where needed"). His door take is "a different sound
  to give doors a variety of sounds": two more of each, not a replacement. Both outdoor ambiences are The Street's day
  ("just there for choice/variety"); "street_night" is The Street's night and Woodland's bed until he records a forest.
  The fire selector is his switch ("use switch for fire selector"); the pen click is reused as the flag rope's stand-in.
  Defaults he took: the electric toothbrush doesn't replace the Cyber Pistol he approved (a comparison is in the shared
  files); the keys are a quiet layer under the kit rustle; the long deodorant spray is the smoke grenade's hiss, the
  short one held back. Every ground's steps are balanced to his concrete by `tools/cut_recordings.py`, so the
  footsteps-are-information rule below still holds.
- **The owner's third batch (2026-11-04, AU6) replaces what it records, and the Cyber Pistol is his toothbrush.** He
  heard both and chose: "i prefer the cyber pistol with the toothbrush". Defaults taken while he was away: his
  recorded sniper shot and bolt replace the AU4 mix he had approved that morning (the mix is in git history if he
  wants it back); his whistle replaces the synthesised one; his woods are Woodland's day bed, and the night keeps the
  street-at-night stand-in, as his woods have daytime birds in them; his metal steps and woods lose the wind's rumble
  (under 250 Hz and 150 Hz); his flashbang is saturated to come within 2 dB of the old bang's loudness.
- **A replica's shot follows its power source: electric, gas or spring (owner, 2026-10-03).** Fired empty, every
  replica clicks the gas pistol's recorded dry fire, today's and any added later (owner, 2026-11-05: "This is NOT a
  placeholder. This is the final decision"; until then an empty AEG cycled its motor). One cue, `dryFire`.
- **The practice range sounds like The Street by day (owner, 2026-11-05).** Its ambience is `street`; it kept the
  yard's until then, and keeps it now The Street is gone (2026-11-09). He also kept the AEG Rifle as it is after
  hearing a version with more motor.
- **Footsteps are information, so gameplay audio comes first (owner, 2026-10-05).** Every ground's step stays within
  1.5 dB of concrete overall and 3 dB in the 0.7 to 4 kHz band, so a soft ground never hides anyone.
- **A field's ambience is map data, with a day and a night variant picked by the lighting preset, never a map name
  (owner, 2026-10-05).** Calls are no louder than a bird and beds no louder than the yard's (tested).
- **Shots are louder and a replica's power source has its own slider (owner, 2026-10-13, Dev 5 playtest note 2).**
  Settings › Audio › Power source volume covers the motor, the gas pop and hiss, the spring's twang. Shots 1.4 (+2.9
  dB), the power part 1.4, the motor 1.1, footsteps 0.54 so a bot's sprint is still heard against your own shot.
- **Bots' gunfire is heard across the field and the ambience is quiet (owner, 2026-11-01 playtest: "I can't seem to
  hear bots firing their weapons. Make power sources much louder even at 100% volume"; "Ambience volume is too high.
  20% should be default but you could make it generally much quieter. It's too distracting"; AU1).** Others' shots and
  their power parts are at full level within 10 m and carry 120 m (other sounds keep 4 m and 60 m); the power parts
  are lifted: the motor 4.0, gas 2.2, spring 2.5 (were 1.4). Ambience starts at 20 % and every bed and call plays at
  half its old level; a save still on the old 30 % moves to 20 %. Master has a limiter, so the louder mix never clips.
- **Dev › Lasers' shot ships from free YouTube sound effects (owner, 2026-11-08, LZ1: "Yes, ship B").** The four
  files from FreeSFX and Mine Sound FX are used on the terms he quoted, "Free for personal and commercial use. No
  attribution required.", though one line speaks of videos; credited in `docs/ASSETS.md` › External assets.
- **Subway's shots echo (owner, 2026-11-12, EC1: "for the Subway map exclusively, I want gun sounds to have a bit more
  volume and reverb to them as it's an underground/indoor map. This only applies to this map").** Every replica's shot
  (its power part and a silenced one's too, yours and the bots', open or through cover) plays through the Shots bus;
  a map listed in `SoundConfig.shot_echoes` (Subway alone) raises it 2 dB and turns on its reverb (a bright tile slap,
  about a second of tail, kept light); every other map plays shots dry at their old level. The recordings are untouched.
  Heard, "a bit too much. Decrease reverb a little", then of room 0.62 and wet 0.2 "still too much reverb. Decrease a
  little more" (owner, 2026-11-12, EC2): room 0.5, wet 0.14, a tail of about half a second; the 2 dB stays.
- **Subway's train announcements, an easter egg (owner, 2026-11-17, TA1).** His own two recordings, as he recorded them
  ("stick with the original"; "i recorded them myself"). The gap plays 2 or 3 times a match, randomly apart, only to
  someone near a train or inside one; King's Cross plays once a match, only to someone standing inside a train ("only
  'kings_cross.wav' should play inside a train. 'gap.wav' should play if the player is near (or inside a train)"). One
  never plays over the other. Timings and "near" (5 m) are defaults in `TrainAnnounceConfig`. Hidden like Dev ›
  Lasers: not on the wiki.
- **A lift's car is heard only from inside it; its doors start on the press (owner, 2026-11-21, LS1: "should play just
  after the player presses a button. should also only play when the player is inside the lift").** Its doors, motor,
  chime and buzzer play only to a listener standing in that car; a button's beep is heard wherever it is in reach, so
  calling one from its landing beeps and the car arrives quietly. The minimap's hearing and the sound cues take only
  the beeps too, as they show what you hear. Bots still hear a car out to `LiftConfig.heard` (default: their hearing
  and Subway's balance unchanged). A press from just inside the door shuts the doors on the next tick and eases the
  presser in clear of them (`LiftConfig.step_in_speed`) while the leaves stand open for `shut_lead`.
- **The lift's doors are cut to start on their slide (owner, 2026-11-22, PC1: "elevator sound still too late. maybe
  trim some silence").** His three takes had no silence but about 0.3 s of soft swell, peaking 0.7 to 1.2 s in;
  `tools/cut_recordings.py` now starts each where it comes within 4 dB of its loudest (was 12), so the slide is heard
  about half a second sooner. Same recording, length and level.
- **A lift's button plays its motor, at once (owner, 2026-11-23, LM1: "remove lift_motor_2.wav and up_down.wav. use
  lift_motor_1.wav only. it should play as soon as the player presses a button. this means also remove the
  placeholder lift_button_1.wav").** Every press of a lift's button, a call button or the car's panel, plays
  `lift_motor_1` where the beep played, heard wherever the button is in reach (`LiftConfig.button_heard`); pressed
  from inside, it plays over the car's floor and rides with the car. The car setting off is silent, a press while
  that lift's motor plays starts it again, and the beep, the second motor take and his `up_down` recording are gone
  (`lift_motor_1` is a fixed file; `tools/cut_recordings.py` leaves it). The rest of LS1 stands: doors, chime and
  buzzer only inside the car; the minimap and sound cues take the presses.

## Save and settings storage

- **Save fields are permanent and only added to (2026-10-04).** Settings live in one versioned object; progress,
  records, saved loadouts and key bindings keep their own stores. A rename or retype is a migration step.
- **A save is readable JSON; an integer save format drives migrations (2026-10-04).** A store's version can't change
  without it (a test fails). Every store keeps fields it doesn't know. A format newer than the build is refused.
- **Loading replaces the whole save, with no merging (2026-10-04).** A side-by-side check comes first, and the replaced
  save is kept for Undo. A SHA-256 checksum, no signature. Three restore points, one per day.
- **Records count finished standard matches only (2026-10-04).** 3v3, first to 5, 2:30 rounds, friendly fire on,
  ricochets not counting, both teams at one difficulty. Quitting counts as nothing. A named ruleset files under its own
  cell.
- **Each launch gets a fresh simulation seed, and each match its own (owner, 2026-10-02).** A given seed replays one;
  the debug overlay shows it.
- **Saves live under `user://` and are written crash-safe, as in katanashotgun (owner, 2026-10-18).** The browser
  game's saves don't carry over: no player has one worth carrying, so no migration from them is written (2026-10-18).
- **A start that closed while drawing restarts once on the simpler renderer and Low, then asks (2026-10-23, GR4; the
  plan's default, the step 20 pictures awaiting the owner).** Keep safe graphics, or Try my settings again (restored,
  restarted); never a second automatic restart. The renderer the next start asks for is `user://renderer.cfg`, the one
  file outside SaveFile, because Godot reads it before any script.
- **The save is the four player stores, read and replaced as one (2026-10-23, SV1; the plan's defaults, approved
  with the step 22 pictures).** Settings with key bindings, saved loadouts, progress and records; `SaveBundle.KINDS`
  is the one list, and every other SaveFile kind is a machine file (`MACHINE_KINDS`). A restore, Undo or delete keeps
  the save as it stands for Undo first, never leaves half one save, and holds the stores' files until the restart.

## Content tags and dev content

- **Every map, mode, difficulty and pooled asset is tagged public or dev; dev content shows only with the Dev tab's Dev
  content switch (owner, 2026-10-04).** With the switch off, dev content is not visible at all, not even greyed out.
  Making content public means changing its tag.
- **A match that uses dev content stays out of the records and gives no XP (owner, 2026-10-04).** Dev gear is offered and
  carried by bots only with the switch on. A match counts as using dev content when an opponent's kit could hold dev
  gear (BG1).
- **Every map is public (owner, 2026-10-29: "no map is locked behind dev settings now").** Woodland went public with
  its weapon torch, which a night field needs (every bot carries one there), so a Woodland match counts for the records
  and XP; Neon Heights was cut. Dev content still hides whatever a row tags dev. (Before: Woodland and Neon Heights dev
  until the owner made each public, 2026-10-05, Woodland confirmed 2026-10-24.)
- **The Sniper Rifle, its three springs and the Variable Scope are public; The Street is dev (owner, 2026-11-05).**
  The rifle's gear unlocks at its levels (5, 7, 8, 9) for everyone, and bots carry the Sniper kit with the switch off.
  The Street shows only with Dev content on, and a match there stays out of the records (removed 2026-11-09, Maps and
  modes).
- **The Dev tab is always there, with no box and no hidden unlock (owner, 2026-10-29: "Dev should always be on and not
  hidden").** Its switches apply whenever they are set, and every one starts off, so the game plays the same until
  someone turns one on. A cheat (Game speed, Bottomless magazines, Ghost, Bots hold fire, Bots run low on BBs, Spectate
  any bot, Bot intentions, Time of day, Disable levelling) still keeps a match out of the records and gives no XP for
  the rest of that match; Retro pixels changes only what you see. A save from before with the box unticked has its
  switches turned off once at load (FB3). Dev-only content (dev-tagged maps and gear, the robots Easter egg) stays
  behind its own switch. (Before: the switches applied only while a Dev settings box under the tabs was ticked, owner
  2026-10-04.)
- **Step 27's features are public from 0.1 Dev 1 (2026-10-29, the feedback pass; FB3).** Bot callouts, Elimination's
  overtime flag, pings with their markers and the magazine hand-off are part of the game, no longer in development,
  each with its own Settings › HUD switch (Callouts, Ping markers, Mag hand-off) on by default.
- **New replicas and parts go through the content toolkit (owner, 2026-10-05).** Its content check
  (`docs/content/README.md`): a fail blocks going public; a warning needs the owner's OK. A new item's team wins 40 to
  60 % of decided rounds on public maps, modes and levels. An item allowed stronger, a part better at everything, a
  number outside its range and a balance override each go into their register in the content rules only on the
  owner's word.
- **What shipped before the toolkit stays as it is (owner, 2026-10-11).** Every public item is registered as public
  "before the toolkit". The 11.1 V LiPo Battery keeps its faster fire ("leave it for now"); a downside is a possible
  later change (`docs/IDEAS.md` › Maybe).

## Performance budgets and technical foundations

- **No Git LFS and no OGG loops in the repository (owner, 2026-11-14, AUD1).** LFS would use his allowance and
  change every checkout, the checks included; re-encoding the six ambience loops would save repository size only,
  since the game already ships them compressed. A Subway lift car keeps its reflection probe where it stopped while
  it rides (his word on a picture that shows no difference), so the engine doesn't capture it again every frame.
- **No ray or path tracing; the game keeps its current lighting (owner, 2026-10-11).** The Dev switch built for it
  (RT1) was scrapped.
- **The Low preset must hold 60 FPS on modern low-powered hardware (owner, 2026-10-04; restated 2026-10-16).** The
  absolute lowest settings are the floor. His ceiling of 150 draw calls on High and a 1.5 million triangle target
  (raised from 250k for desktop-quality models, 2026-10-18) hold until a Godot baseline replaces them. No dynamic
  resolution scaling (owner: no).
- **Maxed-out settings target a PC built for 4K at 240 Hz (owner, 2026-10-16).** His desktop is the reference (Ryzen 9
  9950X3D, 64 GB, RTX 5090). Ultra at 3840×2160 aims for about 4.2 ms. Low's 60 FPS floor is unchanged.
- **Frame-time consistency and input latency matter more than peak FPS (owner, 2026-10-16).**
- **Budget lines are set from a measured Godot baseline and are never raised to pass a check (owner, 2026-10-16 and
  2026-10-17; PF3).** They live in `pipeline/perf-budget.json`, measured on the owner's laptop (Low) and desktop
  (Ultra at 4K); raising any line needs a decision line. Until Ultra meets the 240 Hz aim, its line is its baseline:
  Ultra can't get slower, and nothing in the game is cut to reach 240 Hz. The browser game's numbers don't carry.
- **Frame times are judged only on hardware rendering (2026-10-04).** Baselines are reset in the pull request that
  changes what they measure.
- **Round 1 waits for every shader to be built before it goes live (owner, 2026-10-17, PF1).** A short wait on a still
  field beats a stutter in round 1; the time to round 1 may grow for it. A 60 s limit only guards against a build that
  never settles.
- **What each quality preset drops (owner, 2026-10-04 to 2026-10-16).** Real light counts are fixed: Low none, Medium 2,
  High 4 (owner, 2026-10-04); Ultra's Lamp light Far gives a night's pools 8, with shadows (UG1, 2026-11-09). Torch
  shadows only on High and Ultra, and Medium's Player detail is Low (Art direction). High and Ultra draw the city's flat
  finishes at 512², as Medium does (owner, 2026-10-05; M78): 1024² gains nothing there for four times the memory.
- **Menus stay smooth (owner, 2026-10-12; IM1).** "The UI should always feel smooth and responsive", with a loading
  screen allowed for the tutorial, range, maps and matches.
- **The human figure is built in parts, one owner each (BL10 to BL13, 2026-11-05; owner: "split the models up into
  their own threads").** `Body` (clothes, gloves, boots) is BL10's, `Head_*` BL11's, `Kit`, `Kit_Pack` and `Kit_Radio`
  BL12's, `Kit_Pads` BL13's; each is spliced into `human.glb` by node (`tools/blender/figures/splice_part.py`), leaving
  the skeleton, the clips and the other parts alone. Triangles at LOD0/1/2 within the 60k/20k/6k figure budget: body
  34k/11k/3.3k, heads 8k/2.6k/0.8k, gear 14k/4.5k/1.5k, pads 3k/1k/0.3k. Whoever merges second reruns their splice on
  the merged file and updates `tests/unit/test_figure_body.gd`'s counts.
- **The install size budget is 500 MB installed (Claude's recommendation, 2026-10-18; the owner asked for one and may
  change it).** Roughly 100 MB is Godot and today's assets (an estimate until a release build measures it); the rest
  leaves room for the owner's own models, two dressed fields with baked light, and sound. Per-asset limits stay in
  `docs/CC0_ASSETS.md` › Size limits.
- **Small technical rulings.** Characters don't collide with each other in the physics engine; the simulation handles
  spacing and BB hits (2026-09-28). A game loop error stops the loop for good with a copyable report.
- **Only the ground probe decides "grounded" (2026-09-28).** The controller's own flag let players hang on the top edge
  of cover and hop over 1 m barriers. A character still exactly where the last probe set it down is not probed again
  (M77).
- **A new random feature draws from its own seeded stream, never the simulation's (2026-10-04).** Wind, the bots' kits,
  Extraction cases and presentation effects each have one, so seeds that already replay still replay.
- **Player-only preferences, such as toggles, live in the input layer (2026-10-03).** The simulation sees the same
  command it sees from a bot.
