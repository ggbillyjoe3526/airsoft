class_name PingConfig
extends Resource
## Pings (PN1; the browser game's config/pings.ts, PG1): marking where you look for your team. The simulation turns a
## press into a PING event within `reach`; the bots' controller resolves it (Pings) into a spot or a contact
## and keeps it in its ping book. How long a bot teammate keeps a ping in mind is BotConfig.ping_memory; how often a
## teammate's sighting call marks the enemy is data/callouts.md › Marks. Part of SimTuning (sim_tuning.tres).

## How far your view reaches for a ping (m): a spot further off, or the sky, pings nothing.
@export var reach: float = 120.0
## An enemy is the one pinged when the view passes within this angle (degrees) of their chest or head, or within
## `enemy_reach` metres of it up close, nearer than whatever the view meets behind them.
@export var enemy_cone_deg: float = 2.5
@export var enemy_reach: float = 0.5
## The floor spot your teammates go to or watch: the nearest walkable one within this many metres of the ping.
@export var spot_snap: float = 3.0
## Off a wall or a crate, the spot is looked for this far back towards you (m), in front of it rather than inside.
@export var back_off: float = 0.4
## A ping with your view marks only floor it can see (owner, 2026-10-31): the spot must be in a clear line from where
## the view met, judged sight_lift (m) above its floor; if a wall or a crate is between, it is looked for again further
## back towards you, spot_snap at a time.
@export var sight_lift: float = 1.0
## A ping placed on the full-screen map (FM1) marks the nearest walkable floor within map_snap (m) of the point picked,
## judged map_lift (m) above the floor of the storey the map shows.
@export var map_snap: float = 4.0
@export var map_lift: float = 1.0
## A ping is kept this long (s of match time) in the ping book, which the HUD reads.
@export var lifetime: float = 8.0
## One character's pings are at least this far apart (s): a double click is one ping.
@export var min_gap: float = 0.25
## Spotted (CW1, owner 2026-11-15; Spots): the enemy spotted is the one the view passes within spot_cone_deg of (their
## chest or head; more forgiving than a ping's enemy_cone_deg), seen by the bots' sight rules as far as `spot_reach`.
## They stay marked for the spotter's team spot_time (s), a yellow arrow over their head seen through walls; while
## marked, the spotter's bot teammates within spot_share_radius (m) of them hear where they are every spot_share_gap
## (s), and go after them or watch them as their own play decides; teammates further off carry on.
@export var spot_cone_deg: float = 4.0
## How far a Spotted reaches (m), the crosshair, its frame and the cone alike (ZS1, owner 2026-11-30: "if the player
## can see a bot they should be able to spot it"): as far as the view draws (ViewConfig.far; a test keeps them equal),
## past a ping's `reach`, so Woodland's longest sight lines (about 176 m) are in it.
@export var spot_reach: float = 250.0
## At night the haze is the view's end instead (night_lighting.tres: Godot's depth fog, a smoothstep from 20 m to solid
## at 140 m; a body shows through by 1 - fog: 26 % at 100 m, 7 % at 120, 4 % at 125, 2 % at 130). The crosshair on a
## body reaches spot_night_crosshair_reach (m), where the fog passes 95 % and nothing is left to see; a tap beside a
## body, the frame and the cone, only spot_night_reach (m), where a quarter still shows, so Z sweeps no haze for bots
## it hides. A lit torch is drawn through the haze (TorchBeams), so its holder takes spot_reach on the crosshair.
## Claude's defaults (ZS1); the owner's play confirms or moves them (check N71).
@export var spot_night_reach: float = 100.0
@export var spot_night_crosshair_reach: float = 125.0
## A lit torch's glare, for the Spotted (Spots._lens_t): a ball this wide (m, radius; about half the glare's side-on
## size, TorchBeams.GLARE_SIDE) at the lens as the figure draws it (Spots.lens_point; fitted to FigureView.lens_position
## by tools/torch_lens_probe.gd, every replica the bots carry at pitch -0.8 to 0.8, crouched, leaned either way, within
## 0.06 m; a figure raising its replica at the ground or a wall, FB5, draws it elsewhere). In the holder's frame from
## their leaned eye (m: forward, right, up): the arm's pivot for each replica class (rifle, sniper, pistol; any other
## class takes the rifle's), about which the lens swings with the pitch at that class's arm (length m, angle up at a
## level aim rad, turned this many times the pitch). A full crouch moves the pivot by spot_lens_crouch (forward, right,
## up m) and turns the arm by its w (rad); a lean rolls the lens about the eye with the upper body, a full lean right by
## spot_lens_lean.x (rad) and a full lean left by its y.
@export var spot_lens_radius: float = 0.25
@export var spot_lens_rifle_pivot: Vector3 = Vector3(0.012, 0.204, -0.486)
@export var spot_lens_rifle_arm: Vector3 = Vector3(0.533, 0.591, 1.108)
@export var spot_lens_sniper_pivot: Vector3 = Vector3(0.016, 0.222, -0.492)
@export var spot_lens_sniper_arm: Vector3 = Vector3(0.703, 0.493, 1.082)
@export var spot_lens_pistol_pivot: Vector3 = Vector3(0.012, 0.082, -0.395)
@export var spot_lens_pistol_arm: Vector3 = Vector3(0.639, 0.402, 1.003)
@export var spot_lens_crouch: Vector4 = Vector4(0.042, 0.046, -0.067, -0.234)
@export var spot_lens_lean: Vector2 = Vector2(0.611, 0.559)
## At night the dark hides nobody framed in the crosshair (ZS1): whose chest or head the view passes within the
## crosshair's reach as the player's screen draws it (Hud.crosshair_reach_deg: its shape, size and gap, opening with
## the spread when dynamic, at the FOV and zoom), never less than spot_dark_cone_deg (with the sight up no crosshair
## shows; the default static cross reaches 11 px at 1080p, about 0.62° at the default 87° view) nor more than
## spot_cone_deg. The rest of spot_cone_deg keeps the bots' night sight, so tapping Z across the dark marks nobody you
## can't make out. A Spotted given no reach (a bot, a test) frames the default dynamic cross: its gap
## (Accuracy.crosshair_spread) plus spot_dark_arm_deg for its arms (size 7 px at 1080p, about 0.4° at 87°).
@export var spot_dark_cone_deg: float = 1.0
@export var spot_dark_arm_deg: float = 0.4
@export var spot_time: float = 10.0
@export var spot_share_radius: float = 30.0
@export var spot_share_gap: float = 1.0
