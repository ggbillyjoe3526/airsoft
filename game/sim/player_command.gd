class_name PlayerCommand
extends RefCounted
## The one input every character acts through (docs/ARCHITECTURE.md › Contracts 2): the player's controller and each
## bot fill one per tick, and nothing else moves a character. View angles are absolute.

## Out of play with a respawn coming (RS1): where to come back, held, not a press: 0 the start area, k the end's forward
## spawn k - 1 (MapEnd.forward). The simulation reads it only then (Respawns).
var spawn_pick: int = 0
## -1..1, forward positive, relative to yaw.
var forward: float = 0.0
## -1..1, right positive, relative to yaw.
var right: float = 0.0
## Absolute view yaw (rad): 0 looks down -Z, positive turns left (counter-clockwise seen from above).
var yaw: float = 0.0
## Absolute view pitch (rad), positive looks up.
var pitch: float = 0.0
var sprint: bool = false
## A bot following a leader from far behind sprints faster than a sprint (MovementConfig.catch_up_sprint_scale, B6);
## the player's controller never sets it.
var catch_up: bool = false
## Walk held: slow and quiet. Wins over sprint.
var walk: bool = false
var crouch: bool = false
var jump: bool = false
## Aim down sights (held).
var aim: bool = false
## Trigger held. Semi fires on the press only.
var fire: bool = false
## Ends a burst under way, and drops a press kept for later (FV1): a bot sets it when its line of fire is no longer
## clear (a teammate stepped in, its aim left the target), as it lets off on full auto. The player's input never sets
## it: a player's burst runs its course.
var stop_burst: bool = false
var reload: bool = false
## The controller's reload setting, not a press: on, an empty magazine stays in until a reload is asked (the player's
## Settings › Controls › Reload: Manual, RL2), and the trigger only clicks dry; off (bots, the pilots), the dry click
## also starts a reload when a spare has BBs.
var manual_reload: bool = false
## Loadout slot to switch to, or -1 for none.
var switch_to: int = -1
## Step the selector of the replica in hand to its next mode (one-shot).
var cycle_fire_mode: bool = false
## Lean held: -1 full left .. 1 full right, 0 upright (Lean).
var lean: float = 0.0
## Notches to turn the hop-up dial of the replica in hand this tick (one-shot): positive for more lift. Bots leave it 0.
var hop_up_steps: int = 0
## Notches to turn a variable optic's zoom on the replica in hand this tick (one-shot, SN2): positive zooms in. Bots
## leave it 0.
var zoom_steps: int = 0
## Put the replica in hand away (one-shot; the holster): nothing to fire or aim, a faster run that never passes the
## sprint. A slot, a fresh trigger pull, an aim press or a reload draws it again, slower than a switch.
var holster: bool = false
## A squad order to this character's bot teammates (one-shot; SquadOrder), and whether it was picked on the order wheel
## (picked again there, the order in force stays; its key again cancels it).
var squad_order: SquadOrder.Kind = SquadOrder.Kind.NONE
var order_from_wheel: bool = false
## Switch the weapon torch on the replica in hand on or off (one-shot; Torch). Nothing without a light in hand.
var toggle_torch: bool = false
## Ping where the view looks, for this character's bot teammates (one-shot; PN1): the simulation turns it into a PING
## event and the bots' controller into a ping (Pings).
var ping: bool = false
## The ping is a Go there (FM1): the bot teammates go to its spot and hold it (SquadOrder.Kind.MOVE).
var ping_move: bool = false
## The ping is a Watching here (BP8): the spot is yours to cover; one teammate joins you on it, the rest keep off it
## (SquadOrder.Kind.WATCH).
var ping_watch: bool = false
## The ping is a Spotted (CW1: the order wheel's middle, or a tap of its key): the enemy under the view is marked for
## your team for a while, and your bot teammates near them go after them (Spots).
var ping_spot: bool = false
## How far from the middle (degrees) the crosshair reaches as the player's screen draws it for a Spotted (ZS1: its
## shape, size, gap and whether it opens, at the view's FOV and zoom; 0 with none shown), which frames whom the night's
## dark hides from it; -1 when nobody gave one (a bot, a test), and Spots works it out from the spread.
var spot_frame_deg: float = -1.0
## The lit torch whose glare the crosshair is on as the player's screen draws it for a Spotted (ZS1, SpotGlare.pick):
## its holder's id (-1: none, or nobody gave one), its lens in the world, and the drawn camera's eye and aim (unit) it
## was met on.
var spot_glare_id: int = -1
var spot_glare_at: Vector3 = Vector3.ZERO
var spot_glare_from: Vector3 = Vector3.ZERO
var spot_glare_dir: Vector3 = Vector3.ZERO
## The ping on the map is Hold here's key (BP6): the bot teammates hold its spot until the order ends, as a Hold here at
## the spot looked at (SquadOrder.Kind.HOLD).
var ping_hold: bool = false
## The ping was placed on the full-screen map (FM1) at ping_target (world x and z, the y the floor of the storey shown)
## rather than along the view.
var ping_on_map: bool = false
var ping_target: Vector3 = Vector3.ZERO
## The magazine hand-off (one-shot; MH1): toss a magazine to the nearest teammate asking you who is in reach, else ask
## for one if you are low, else nothing but a refusal (MagShare.press).
var mag_hand_off: bool = false
## The answer to the magazine asks standing with you (one-shot; MagShare.answer), from a controller that chooses (a bot):
## TAKE, setting off to bring `mag_answer_to` one (their line says so from then on); TURN_DOWN, every ask standing
## with you but `mag_answer_to`'s (-1: every one) passed on to the next teammate with one to spare, or ended where
## there is none; PASS_ON, the same but an ask nobody else can take stays with you and waits its turn. NONE: no answer.
enum MagAnswer { NONE, TAKE, TURN_DOWN, PASS_ON }
var mag_answer: MagAnswer = MagAnswer.NONE
var mag_answer_to: int = -1
## Throw a bomb of this kind (one-shot; Grenades, SF1): NONE throws nothing.
var throw_grenade: Grenade.Kind = Grenade.Kind.NONE
## Take a bomb of this kind in hand (one-shot; MC1, the mouse wheel's step past the replicas): the replica goes down and
## the next trigger pull throws it (Grenades.ready_command). NONE takes none.
var ready_grenade: Grenade.Kind = Grenade.Kind.NONE
## Use (one-shot): a lift's button in reach first (Lifts, MT2: `lift_to_use`'s `lift_stop` when the controller picked
## one, a bot riding its route; -1: none picked, the one the view picks), else open or shut a door (Doors, DO1): the
## one in reach nearest the view's line, or `door_to_use` when the controller picked one (a bot, the door its walk goes
## into; -1: none picked).
var use_door: bool = false
## Use held (PB1): hands on Plant The Bomb's device, to pick it up, arm it in a site or disarm it (Plant).
var interact: bool = false
var door_to_use: int = -1
var lift_to_use: int = -1
var lift_stop: int = -1


## Back to no input, looking along (yaw, pitch).
func reset(view_yaw: float = 0.0, view_pitch: float = 0.0) -> void:
	spawn_pick = 0
	forward = 0.0
	right = 0.0
	yaw = view_yaw
	pitch = view_pitch
	sprint = false
	catch_up = false
	walk = false
	crouch = false
	jump = false
	aim = false
	fire = false
	stop_burst = false
	reload = false
	manual_reload = false
	switch_to = -1
	cycle_fire_mode = false
	lean = 0.0
	hop_up_steps = 0
	zoom_steps = 0
	holster = false
	squad_order = SquadOrder.Kind.NONE
	order_from_wheel = false
	toggle_torch = false
	ping = false
	ping_move = false
	ping_watch = false
	ping_spot = false
	spot_frame_deg = -1.0
	spot_glare_id = -1
	spot_glare_at = Vector3.ZERO
	spot_glare_from = Vector3.ZERO
	spot_glare_dir = Vector3.ZERO
	ping_hold = false
	ping_on_map = false
	ping_target = Vector3.ZERO
	mag_hand_off = false
	mag_answer = MagAnswer.NONE
	mag_answer_to = -1
	throw_grenade = Grenade.Kind.NONE
	ready_grenade = Grenade.Kind.NONE
	use_door = false
	interact = false
	door_to_use = -1
	lift_to_use = -1
	lift_stop = -1


func copy_from(other: PlayerCommand) -> void:
	forward = other.forward
	right = other.right
	yaw = other.yaw
	pitch = other.pitch
	sprint = other.sprint
	catch_up = other.catch_up
	walk = other.walk
	crouch = other.crouch
	jump = other.jump
	aim = other.aim
	fire = other.fire
	stop_burst = other.stop_burst
	reload = other.reload
	manual_reload = other.manual_reload
	switch_to = other.switch_to
	cycle_fire_mode = other.cycle_fire_mode
	lean = other.lean
	hop_up_steps = other.hop_up_steps
	zoom_steps = other.zoom_steps
	holster = other.holster
	squad_order = other.squad_order
	order_from_wheel = other.order_from_wheel
	toggle_torch = other.toggle_torch
	ping = other.ping
	ping_move = other.ping_move
	ping_watch = other.ping_watch
	ping_spot = other.ping_spot
	spot_frame_deg = other.spot_frame_deg
	spot_glare_id = other.spot_glare_id
	spot_glare_at = other.spot_glare_at
	spot_glare_from = other.spot_glare_from
	spot_glare_dir = other.spot_glare_dir
	ping_hold = other.ping_hold
	ping_on_map = other.ping_on_map
	ping_target = other.ping_target
	mag_hand_off = other.mag_hand_off
	mag_answer = other.mag_answer
	mag_answer_to = other.mag_answer_to
	throw_grenade = other.throw_grenade
	ready_grenade = other.ready_grenade
	use_door = other.use_door
	interact = other.interact
	door_to_use = other.door_to_use
	lift_to_use = other.lift_to_use
	lift_stop = other.lift_stop
