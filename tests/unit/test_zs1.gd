extends GutTest
## ZS1 (owner's playtest, 2026-11-29): right click while running with ALT aims down sights, the run coming back once
## the sight is let go with ALT still held; and a single tap of Z with the crosshair on an enemy spots them at all
## times: in the dark, on their legs up close, on legs showing under cover that hides their chest and head, through a
## bush's gaps; framed in the crosshair in the dark too, but not a tap well off a bot in the dark. A wall, smoke you
## can't see through, a teammate in front and a flash's dazzle still hide them (smoke: test_zs1_qa). On an open
## field, headless: you (team 0) with two bot teammates and one opponent nobody drives, as CW1's tests.

const DT := 1.0 / 60.0
const KILL_Y := -10.0
## Yaw that looks along +X.
const EAST := -PI * 0.5
const YOU := 0
const MATE := 1
const ORANGE := 3
const SPOTS: Array[Vector3] = [Vector3(-30.0, 0.0, 20.0), Vector3(-32.0, 0.0, 23.0), Vector3(-28.0, 0.0, 23.0),
		Vector3(40.0, 0.0, -40.0)]
## 20 m east of you, 4 m east of you, and 40 m east of you (beyond the bots' moonlit-open night sight).
const ENEMY_AT := Vector3(-10.0, 0.0, 20.0)
const ENEMY_NEAR := Vector3(-26.0, 0.0, 20.0)
const ENEMY_FAR := Vector3(10.0, 0.0, 20.0)
## Beside ENEMY_FAR's chest (40 m off): about half a metre, meeting no body.
const ZOOM_MISS_DEG := 0.75
## Woodland's longest sight lines run about 176 m (owner, 2026-11-30: spot any bot you can see).
const FAR_SIGHT := 180.0
## The shipped presentation tuning: the view's far plane and the night's haze.
const PLAY_TUNING := preload("res://game/config/play_tuning.tres")
## Where the figure draws an AEG Rifle's torch lens held level (FigureView.lens_position, 2026-11-30): forward, right,
## up from the leaned eye in the holder's frame (m).
const DRAWN_LENS := Vector3(0.468, 0.215, -0.197)
## The night's haze (Godot's depth fog, a smoothstep): the most a tap beside a body may sit behind, and the least that
## hides a body from the crosshair.
const NIGHT_FOG_BESIDE := 0.8
const NIGHT_FOG_HIDES := 0.95
## A bot faint in the night's haze, past spot_night_reach: about 7 % of them shows.
const NIGHT_FAINT := 120.0
## Beside FAR_SIGHT's chest: about 2 m, inside the 4° cone, meeting no body.
const FAR_FRAMED_DEG := 0.6
## A board hung a metre in front of the opponent at ENEMY_AT from 0.9 m up: their legs show under it, their chest and
## head don't. [centre, size].
const BOARD: Array[Vector3] = [Vector3(-11.0, 1.95, 20.0), Vector3(0.4, 2.1, 3.0)]
## Up a body: the knee and the thigh, as shares of its hit top.
const KNEE := 0.28
const THIGH := 0.4
## Half a metre beside the chest, across the view: off the hit volume, inside the cone (40 m off: 0.7 degrees).
const NEAR_MISS := Vector3(0.0, 0.0, 0.5)
## Two metres beside the chest: 40 m off, about 2.9 degrees, inside spot_cone_deg, outside spot_dark_cone_deg.
const WIDE_MISS := Vector3(0.0, 0.0, 2.0)
## A spread_scale as on the run (AccuracyConfig's moving share, about).
const RUNNING_SPREAD := 2.6
## The default static cross (gap 4 + size 7 px at 1080p, 87 degrees): about 0.62 degrees from the middle.
const STATIC_CROSS_DEG := 0.62
const SCREEN_HEIGHT := 1080.0

var tuning: SimTuning = SimTuning.load_default()
var config: BotConfig = BotConfig.load_default().duplicate() as BotConfig

var map: MapData = null
var world: BoxWorld = null
var state: GameState = null
var sim: Simulation = null
var bots: BotController = null
var commands: Array[PlayerCommand] = []
var cmd: PlayerCommand = null
var you: Character = null
var orange: Character = null
var _navs: Dictionary[String, NavGrid] = {}

var input: PlayerInput = null
var controls: ControlsConfig = null
var filled: PlayerCommand = PlayerCommand.new()


## A flat floor at y = 0.
class Flat:
	extends CharacterMover

	func move(c: Character, d: Vector3) -> Vector3:
		var out := d
		if c.position.y + d.y <= 0.0:
			out.y = -c.position.y
		return out

	func probe_ground(c: Character, max_drop: float) -> float:
		return -c.position.y if c.position.y <= max_drop else NAN


func before_each() -> void:
	controls = ControlsConfig.new()
	input = PlayerInput.new()
	input.setup(controls, 1.5)
	add_child_autofree(input)
	input.active = true


func after_each() -> void:
	for action: StringName in [&"move_forward", &"walk", &"crouch", &"sprint", &"aim", &"lean_right"]:
		Input.action_release(action)


# --- the field (CW1's) ---

func _squad(enemy: Vector3, walls: Array = []) -> void:
	map = MapData.new()
	map.id = "open field"
	map.kill_y = KILL_Y
	world = BoxWorld.new(tuning.body)
	world.add_floor(100.0, 100.0)
	map.blocks.append(_block(&"floor", Vector3(0.0, -0.25, 0.0), Vector3(100.0, 0.5, 100.0)))
	for pair: Array in walls:
		map.blocks.append(_block(&"wall", pair[0], pair[1]))
		world.add_box(pair[0], pair[1])
	for e in 2:
		var end := MapEnd.new()
		for i in 3:
			end.spawns.append(SpawnPoint.new(SPOTS[i] if e == 0 else SPOTS[3] + Vector3(2.0 * i, 0.0, 0.0), EAST))
		end.dead_zone.append(SpawnPoint.new(Vector3(-45.0, 0.0, 45.0) if e == 0 else Vector3(45.0, 0.0, -45.0), 0.0))
		map.ends.append(end)
	var layout := str(walls)
	if not _navs.has(layout):
		_navs[layout] = NavGrid.build(map, tuning.nav, tuning.body)
	sim = Simulation.new(tuning, world, world.mover(), map.ends, KILL_Y)
	sim.nav = _navs[layout]
	state = GameState.new(5, tuning)
	var loadout := ReplicaStats.default_loadout()
	commands.clear()
	for i in SPOTS.size():
		state.characters.append(Character.new(i, 0 if i < 3 else 1, SPOTS[i], EAST, loadout))
		commands.append(PlayerCommand.new())
	bots = BotController.new(state, YOU, map, _navs[layout], world, tuning, config)
	sim.start_match(state)
	state.cheats.bots_hold_fire = true
	bots.observe(state)
	for b in bots.world.bots:
		if b.character.team == 1:
			bots.world.bots.erase(b)
			break
	for i in SPOTS.size():
		state.characters[i].position = enemy if i == ORANGE else SPOTS[i]
	you = state.characters[YOU]
	orange = state.characters[ORANGE]
	cmd = commands[YOU]
	cmd.reset(EAST, 0.0)
	_run(0.5)


static func _block(kind: StringName, center: Vector3, size: Vector3) -> MapData.Block:
	var b := MapData.Block.new()
	b.kind = kind
	b.center = center
	b.size = size
	return b


func _tick() -> void:
	bots.think(state, commands, DT)
	sim.step(state, commands, DT)
	bots.observe(state)


func _run(seconds: float) -> void:
	for t in roundi(seconds / DT):
		_tick()


## You tap Z (one tick) looking straight at `point`; whether that marked the opponent.
func _spot_toward(point: Vector3) -> bool:
	var to := point - BotSenses.eye_of(you, tuning)
	cmd.yaw = atan2(-to.x, -to.z)
	cmd.pitch = atan2(to.y, Vector2(to.x, to.z).length())
	cmd.ping = true
	cmd.ping_spot = true
	var before := bots.spots.placed
	_tick()
	cmd.ping = false
	cmd.ping_spot = false
	return bots.spots.placed > before and bots.spots.is_spotted(ORANGE, state.time)


## The old rule alone (CW1): the one a ping would mark within spot_cone_deg, by the bots' sight rules.
func _cone_marks(point: Vector3) -> bool:
	var eye := BotSenses.eye_of(you, tuning)
	var dir := (point - eye).normalized()
	var yaw := you.yaw
	you.yaw = atan2(-dir.x, -dir.z)
	var got := bots.pings.enemy_under_view(you, eye, dir, tuning.pings.reach, tuning.pings.spot_cone_deg, bots.world)
	you.yaw = yaw
	return got == orange


func _at(c: Character, fraction: float) -> Vector3:
	return BotSenses.body_point(c, tuning.hits, fraction)


# --- Z: the crosshair on them spots them ---

func test_at_night_the_crosshair_on_an_enemy_in_the_dark_spots_them() -> void:
	_squad(ENEMY_FAR)
	bots.world.night = NightField.build(map, config, true)
	assert_false(BotSenses.made_out(40.0, you, orange, bots.world), "40 m off in the moonlit open: past bots' sight")
	assert_false(_cone_marks(_at(orange, config.aim_height_fraction)), "the old rule: the dark hid them")
	assert_true(_spot_toward(_at(orange, config.aim_height_fraction)), "the crosshair on their chest spots them")


func test_the_crosshair_on_their_legs_up_close_spots_them() -> void:
	_squad(ENEMY_NEAR)
	assert_false(_cone_marks(_at(orange, KNEE)), "the old rule: 4 m off, the knee is too far from the chest")
	assert_true(_spot_toward(_at(orange, KNEE)))


func test_legs_showing_under_cover_that_hides_their_chest_and_head_spot_them() -> void:
	_squad(ENEMY_AT, [BOARD])
	assert_eq(BotSenses.visible_part(you, orange, bots.world, tuning.pings.reach), 0.0, "chest and head hidden")
	assert_true(_spot_toward(_at(orange, KNEE)), "the knee under the board is in the crosshair")
	assert_true(_spot_toward(_at(orange, THIGH)), "the thigh too")


func test_a_wall_still_hides_them() -> void:
	_squad(ENEMY_AT, [[Vector3(-20.0, 1.5, 20.0), Vector3(0.4, 3.0, 8.0)]])
	assert_false(_spot_toward(_at(orange, config.aim_height_fraction)))


func test_the_crosshair_through_a_bush_spots_them_but_a_near_miss_through_it_does_not() -> void:
	_squad(ENEMY_AT)
	world.add_bush(Vector3(-13.0, 0.0, 20.0), 1.5, 2.2)
	assert_true(_spot_toward(_at(orange, config.aim_height_fraction)), "the view reaches their body: a gap you see")
	_squad(ENEMY_AT)
	world.add_bush(Vector3(-13.0, 0.0, 20.0), 1.5, 2.2)
	assert_false(_spot_toward(_at(orange, config.aim_height_fraction) + NEAR_MISS), "off them, the leaves count")


func test_at_night_a_near_miss_framed_in_the_crosshair_spots_them_too() -> void:
	_squad(ENEMY_FAR)
	bots.world.night = NightField.build(map, config, true)
	var eye := BotSenses.eye_of(you, tuning)
	var point := _at(orange, config.aim_height_fraction) + NEAR_MISS
	assert_null(bots.spots.on_crosshair(you, eye, (point - eye).normalized(), bots.world), "off their hit volume")
	assert_false(_cone_marks(point), "the old rule: the dark hid them")
	assert_true(_spot_toward(point), "framed in the crosshair, the dark apart, spots them")


func test_at_night_a_tap_well_off_a_bot_in_the_dark_marks_nobody_but_by_day_it_does() -> void:
	_squad(ENEMY_FAR)
	var point := _at(orange, config.aim_height_fraction) + WIDE_MISS
	assert_true(_cone_marks(point), "by day the forgiving cone takes them, 3 degrees off")
	bots.world.night = NightField.build(map, config, true)
	assert_false(_spot_toward(point), "at night, past the crosshair's frame, the dark hides them")


func test_at_night_the_frame_opens_with_the_crosshair_on_the_move() -> void:
	_squad(ENEMY_FAR)
	bots.world.night = NightField.build(map, config, true)
	you.spread_scale = 1.0
	var still := bots.spots.framed_deg(you)
	you.spread_scale = RUNNING_SPREAD
	var moving := bots.spots.framed_deg(you)
	assert_gt(moving, still + 0.5, "the crosshair's gap opens on the move, and the frame with it")
	assert_almost_eq(moving, rad_to_deg(Accuracy.crosshair_spread(you)) + tuning.pings.spot_dark_arm_deg, 0.001)
	var off := (still + moving) * 0.5
	assert_eq(_marks_at(off), orange, "%.2f degrees off, inside the opened cross: spotted" % off)
	you.spread_scale = 1.0
	assert_null(_marks_at(off), "settled, the same tap is past the frame: the dark hides them")
	you.aim_raise = 1.0
	you.spread_scale = RUNNING_SPREAD
	assert_almost_eq(bots.spots.framed_deg(you), tuning.pings.spot_dark_cone_deg, 0.001, "sight up: no crosshair")


func test_through_a_magnifying_optic_the_night_frame_narrows_with_the_zoom() -> void:
	_squad(ENEMY_FAR)
	bots.world.night = NightField.build(map, config, true)
	you.aim_raise = 1.0
	var eye := BotSenses.eye_of(you, tuning)
	var chest := _at(orange, config.aim_height_fraction)
	var dir := (chest - eye).normalized().rotated(Vector3.UP, deg_to_rad(ZOOM_MISS_DEG))
	assert_null(bots.spots.on_crosshair(you, eye, dir, bots.world), "off their hit volume")
	you.armament.zooms[you.armament.active] = 1.0
	assert_eq(_marks_at(ZOOM_MISS_DEG), orange, "sight up at 1x: inside the 1 degree frame")
	you.armament.zooms[you.armament.active] = 6.0
	var floor_deg := bots.spots.dark_floor_deg(you)
	assert_almost_eq(tan(deg_to_rad(floor_deg)) * 6.0, tan(deg_to_rad(tuning.pings.spot_dark_cone_deg)), 0.0001)
	assert_null(_marks_at(ZOOM_MISS_DEG), "at 6x the same look is far beside them on screen: the dark hides them")
	assert_eq(_marks_at(0.0), orange, "at 6x the reticle on their chest still spots them")


func test_a_spotted_frames_the_crosshair_as_drawn_not_the_spread() -> void:
	_squad(ENEMY_FAR)
	bots.world.night = NightField.build(map, config, true)
	var eye := BotSenses.eye_of(you, tuning)
	var dir := (_at(orange, config.aim_height_fraction) - eye).normalized().rotated(Vector3.UP, deg_to_rad(2.0))
	you.spread_scale = RUNNING_SPREAD
	assert_false(_spot_along(dir, STATIC_CROSS_DEG), "a static cross on the move: 2 degrees off is past what it shows")
	assert_true(_spot_along(dir, 2.5), "a cross drawn out to 2.5 degrees frames them")
	assert_almost_eq(bots.spots.frame_cone_deg(you, 0.0), tuning.pings.spot_dark_cone_deg, 0.001, "none shown: floor")
	assert_almost_eq(bots.spots.frame_cone_deg(you, 9.0), tuning.pings.spot_cone_deg, 0.001, "never past the cone")


## You tap Z (one tick) looking along `dir` with the crosshair drawn out to `frame_deg`; whether that marked them.
func _spot_along(dir: Vector3, frame_deg: float) -> bool:
	cmd.yaw = atan2(-dir.x, -dir.z)
	cmd.pitch = asin(clampf(dir.y, -1.0, 1.0))
	cmd.ping = true
	cmd.ping_spot = true
	cmd.spot_frame_deg = frame_deg
	var before := bots.spots.placed
	_tick()
	cmd.ping = false
	cmd.ping_spot = false
	cmd.spot_frame_deg = -1.0
	return bots.spots.placed > before and bots.spots.is_spotted(ORANGE, state.time)


func test_the_crosshairs_reach_follows_its_shape_size_gap_and_the_fov() -> void:
	var prefs := HudPrefs.new()
	prefs.dynamic = false
	assert_eq(CrosshairDraw.reach(prefs, CrosshairDraw.gap(prefs, 40.0)), prefs.gap + prefs.size, "static: the arms")
	prefs.dynamic = true
	assert_eq(CrosshairDraw.reach(prefs, CrosshairDraw.gap(prefs, 40.0)), 40.0 + prefs.size, "dynamic: opened")
	var view := ViewConfig.new()
	var per_tan := _px_per_tan(view)
	var default_deg := CrosshairDraw.reach_deg(prefs, prefs.gap, per_tan)
	assert_almost_eq(default_deg, STATIC_CROSS_DEG, 0.02, "the default cross at 1080p and 87 degrees")
	prefs.size = 16.0
	assert_gt(CrosshairDraw.reach_deg(prefs, prefs.gap, per_tan), default_deg * 1.5, "longer arms reach further")
	prefs.size = HudPrefs.new().size
	view.horizontal_fov_16x9 = 110.0
	assert_gt(CrosshairDraw.reach_deg(prefs, prefs.gap, _px_per_tan(view)), default_deg, "a wider view: more degrees")
	prefs.shape = HudPrefs.Shape.DOT
	assert_lt(CrosshairDraw.reach(prefs, 40.0), prefs.gap, "a dot reaches only its own half")
	prefs.shape = HudPrefs.Shape.CIRCLE
	assert_eq(CrosshairDraw.reach(prefs, 10.0), 10.0 + (prefs.size + prefs.thickness) * 0.5, "a ring's outer edge")
	assert_eq(CrosshairDraw.reach_deg(prefs, 10.0, 0.0), 0.0, "no screen")


static func _px_per_tan(view: ViewConfig) -> float:
	return SCREEN_HEIGHT * 0.5 / tan(deg_to_rad(view.vertical_fov()) * 0.5)


func test_a_spotted_carries_the_crosshairs_reach_and_nothing_else_does() -> void:
	input.spot_frame_deg = 1.7
	input.fill(filled)
	assert_eq(filled.spot_frame_deg, -1.0, "no Spotted: none carried")
	input._latch_ping(false, false, true)
	input.fill(filled)
	assert_true(filled.ping_spot)
	assert_eq(filled.spot_frame_deg, 1.7)


## Who Spotted marks looking `deg` degrees to the side of the opponent's chest, now (no tick).
func _marks_at(deg: float) -> Character:
	var eye := BotSenses.eye_of(you, tuning)
	var dir := (_at(orange, config.aim_height_fraction) - eye).normalized().rotated(Vector3.UP, deg_to_rad(deg))
	var yaw := you.yaw
	you.yaw = atan2(-dir.x, -dir.z)
	var got := bots.spots.under_view(you, eye, dir, bots.world, bots.pings)
	you.yaw = yaw
	return got


func test_a_flash_dazzle_hides_them() -> void:
	_squad(ENEMY_AT)
	you.dazzle_left = 2.0
	assert_false(_spot_toward(_at(orange, config.aim_height_fraction)))


func test_a_teammate_in_front_takes_the_crosshair() -> void:
	_squad(ENEMY_AT)
	var mate := state.characters[MATE]
	for b in bots.world.bots:
		if b.character == mate:
			bots.world.bots.erase(b) # stands where it is put, as a player would (a bot might crouch for cover)
			break
	mate.position = Vector3(-14.0, 0.0, 20.0) # the view crosses its chest, not the gap at its neck
	var eye := BotSenses.eye_of(you, tuning)
	var dir := (_at(orange, config.aim_height_fraction) - eye).normalized()
	assert_null(bots.spots.on_crosshair(you, eye, dir, bots.world), "your teammate is under the crosshair")
	var hit := _spot_toward(_at(orange, config.aim_height_fraction))
	assert_false(hit, "a tap on your teammate spots nobody behind")
	mate.position = SPOTS[MATE]
	assert_eq(bots.spots.on_crosshair(you, eye, dir, bots.world), orange, "stepped aside: the opponent")
	assert_true(_spot_toward(_at(orange, config.aim_height_fraction)))


func test_reach_still_bounds_it() -> void:
	_squad(ENEMY_AT)
	var eye := BotSenses.eye_of(you, tuning)
	var dir := (_at(orange, config.aim_height_fraction) - eye).normalized()
	var short := tuning.pings.duplicate() as PingConfig
	short.spot_reach = 10.0
	var spots := Spots.new(state.characters, short)
	assert_null(spots.on_crosshair(you, eye, dir, bots.world), "20 m off with a 10 m reach: nobody")
	assert_null(spots.under_view(you, eye, dir, bots.world, bots.pings), "nor by the frame or the cone")


func test_a_bot_as_far_as_the_view_draws_is_spotted_past_a_pings_reach() -> void:
	var view := (PLAY_TUNING as PlayTuning).view
	assert_eq(tuning.pings.spot_reach, view.far, "the Spotted reaches as far as the view draws")
	_squad(ENEMY_AT)
	orange.position = you.position + Vector3(FAR_SIGHT, 0.0, 0.0)
	assert_gt(FAR_SIGHT, tuning.pings.reach, "premise: past a ping's reach")
	assert_eq(_marks_at(0.0), orange, "%d m off in the open, the crosshair on them: spotted" % int(FAR_SIGHT))
	assert_eq(_marks_at(FAR_FRAMED_DEG), orange, "just off them by day, the forgiving cone still takes them")
	orange.position = you.position + Vector3(tuning.pings.spot_reach + 5.0, 0.0, 0.0)
	assert_null(_marks_at(0.0), "past what the view draws: nobody")


func test_at_night_the_haze_ends_the_reach() -> void:
	var night := (PLAY_TUNING as PlayTuning).night_lighting
	var pings := tuning.pings
	assert_true(night.fog, "premise: the night is hazed")
	var beside := smoothstep(night.fog_from, night.fog_to, pings.spot_night_reach)
	assert_lt(beside, NIGHT_FOG_BESIDE, "a tap beside a body reaches where it still shows: fog %.2f" % beside)
	var on := smoothstep(night.fog_from, night.fog_to, pings.spot_night_crosshair_reach)
	assert_between(on, NIGHT_FOG_HIDES, 1.0 - 0.001, "the crosshair reaches until the haze hides them: fog %.2f" % on)
	_squad(ENEMY_AT)
	bots.world.night = NightField.build(map, config, true)
	assert_eq(bots.spots.reach_in(bots.world), pings.spot_night_reach)
	assert_eq(bots.spots.crosshair_reach_in(bots.world), pings.spot_night_crosshair_reach)
	orange.position = you.position + Vector3(pings.spot_night_reach - 10.0, 0.0, 0.0)
	assert_eq(_marks_at(0.0), orange, "in the haze, the crosshair on them: spotted")
	orange.position = you.position + Vector3(NIGHT_FAINT, 0.0, 0.0)
	assert_eq(_marks_at(0.0), orange, "%d m off, faint in the haze, the crosshair on them: spotted" % int(NIGHT_FAINT))
	assert_null(_marks_at(1.0), "framed a degree beside them there: the haze hides them")
	orange.position = you.position + Vector3(FAR_SIGHT - 20.0, 0.0, 0.0)
	assert_null(_marks_at(0.0), "160 m off at night the screen shows fog: nobody")
	assert_null(_marks_at(1.0), "nor framed beside them")
	bots.world.night = null
	assert_eq(_marks_at(0.0), orange, "the same look by day spots them")


func test_at_night_a_lit_torch_shows_its_holder_past_the_haze() -> void:
	_squad(ENEMY_AT)
	bots.world.night = NightField.build(map, config, true)
	var light := Torch.Light.new()
	light.key = &"weaponTorch"
	var lights: Array[Torch.Light] = [light, light]
	orange.armament.lights = lights
	orange.position = you.position + Vector3(FAR_SIGHT - 20.0, 0.0, 0.0)
	assert_null(_marks_at(0.0), "160 m off in the haze, torch off: nobody")
	orange.torch_on = true
	assert_true(Torch.lit(orange), "premise: lit")
	assert_eq(_marks_at(0.0), orange, "the same bot with its torch lit, drawn through the haze: spotted")
	assert_null(_marks_at(1.0), "a degree beside them: nobody")


func test_at_night_a_tap_on_a_turned_away_torchs_glare_spots_its_holder() -> void:
	_lit_far()
	orange.yaw = 0.0
	var lens := _drawn_at(DRAWN_LENS)
	var eye := BotSenses.eye_of(you, tuning)
	var dir := (lens - eye).normalized()
	assert_null(_on_body(eye, dir), "premise: side-on, the glare hangs off the body: the view meets no body")
	assert_eq(_look_marks(eye, dir, orange.id, lens), orange, "160 m off, side-on, a tap on the lit torch's glare")
	assert_null(_look_marks(eye, dir), "no glare drawn there (a bot's or a test's Spotted): nobody")
	orange.torch_on = false
	assert_null(_look_marks(eye, dir, orange.id, lens), "the same look with the torch off: nobody")
	orange.torch_on = true
	assert_null(_look_marks(eye, dir.rotated(Vector3.UP, deg_to_rad(1.0))),
			"a degree beside the glare (SpotGlare.pick gives none): nobody")
	var radius := tuning.pings.spot_lens_radius
	var across := Vector3(0.0, 0.0, -1.0)
	for off: float in [radius - 0.01, radius + 0.05]:
		var look := (lens + across * off - eye).normalized()
		var got := _look_marks(eye, look, orange.id, lens)
		if off < radius:
			assert_eq(got, orange, "the look %.2f m off the lens, inside its ball: spotted" % off)
		else:
			assert_null(got, "the look %.2f m off the lens, past its ball: nobody" % off)


func test_a_tap_on_the_glare_wherever_the_figure_draws_it_spots_its_holder() -> void:
	_lit_far()
	var eye := BotSenses.eye_of(you, tuning)
	var hold := tuning.pings.spot_glare_hold
	# Out at the arm's end, swung down in a sprint, in at the chest for a reload or a raise, just inside the hold.
	var drawn_at: Array[Vector3] = [DRAWN_LENS, Vector3(0.2, 0.3, -0.6), Vector3(0.1, 0.1, -0.2),
			Vector3(0.0, 0.0, hold - 0.05)]
	for drawn: Vector3 in drawn_at:
		for turn: float in [0.0, 0.75, 1.6, 2.4]:
			orange.yaw = turn
			var lens := _drawn_at(drawn)
			assert_eq(_look_marks(eye, (lens - eye).normalized(), orange.id, lens), orange, "%s turned %.2f" % [
					drawn, turn])
	var away := _drawn_at(Vector3(0.0, 0.0, hold + 0.05))
	assert_null(_look_marks(eye, (away - eye).normalized(), orange.id, away),
			"a glare further than spot_glare_hold from the holder's eye is not theirs")
	orange.yaw = 0.0
	var lens := _drawn_at(DRAWN_LENS)
	var unlit := state.characters[1]
	assert_null(_look_marks(eye, (lens - eye).normalized(), unlit.id, lens), "a glare given for someone unlit: nobody")


func test_the_glare_the_screen_drew_reaches_the_spotted_through_the_simulation() -> void:
	_lit_far()
	orange.yaw = 0.0
	var lens := _drawn_at(DRAWN_LENS)
	assert_false(_spot_toward(lens), "premise: with no glare given, a tap off the body marks nobody")
	cmd.spot_glare_id = ORANGE
	cmd.spot_glare_at = lens
	cmd.spot_glare_from = BotSenses.eye_of(you, tuning)
	cmd.spot_glare_dir = (lens - cmd.spot_glare_from).normalized()
	assert_true(_spot_toward(lens), "the command's glare (SpotGlare.pick) is the one the tap meets")



func test_a_glare_met_on_the_drawn_frame_spots_though_the_ticks_eye_and_aim_trail_it() -> void:
	_lit_far()
	orange.yaw = 0.0
	var lens := _drawn_at(DRAWN_LENS)
	var eye := BotSenses.eye_of(you, tuning)
	# The camera the glare was picked on sat 0.25 m beside the tick's eye (a strafe), and the tick aims 0.1° past the
	# glare (a turn since, a shot's recoil): at 160 m the tick's own ray passes the glare's ball, and the body, by.
	var camera := eye + Vector3(0.0, 0.0, 0.25)
	var radius := tuning.pings.spot_lens_radius
	assert_lt(Spots.ball_t(camera, (lens - camera).normalized(), lens, radius, INF), INF, "premise: picked")
	var to := (lens - eye).normalized().rotated(Vector3.UP, deg_to_rad(0.1))
	assert_eq(Spots.ball_t(eye, to, lens, radius, INF), INF, "premise: the tick's own ray misses the glare's ball")
	assert_null(_on_body(eye, to), "premise: and the body")
	cmd.spot_glare_id = ORANGE
	cmd.spot_glare_at = lens
	cmd.spot_glare_from = camera
	cmd.spot_glare_dir = (lens - camera).normalized()
	assert_true(_spot_toward(eye + to * 100.0), "the glare met on the drawn frame spots")


func test_a_tap_on_the_glares_edge_from_a_camera_a_strafe_aside_spots_close_up() -> void:
	# The camera the glare was picked on sat 0.21 m beside the tick's eye (a strafe at run speed, three ticks),
	# aimed the same way, with the lens 0.24 m off its ray (the ball's edge): 0.45 m off the tick's own ray.
	for metres: float in [3.0, 6.0]:
		_lit_far()
		orange.position = you.position + Vector3(metres, 0.0, 0.0)
		orange.yaw = 0.0
		var lens := _drawn_at(DRAWN_LENS)
		var eye := BotSenses.eye_of(you, tuning)
		var aside := Vector3(0.0, 0.0, 1.0)
		var aim := (lens - aside * 0.45 - eye).normalized()
		var camera := eye + aside * 0.21
		var radius := tuning.pings.spot_lens_radius
		assert_lt(Spots.ball_t(camera, aim, lens, radius, INF), INF, "premise at %.0f m: picked on the edge" % metres)
		assert_eq(Spots.ball_t(eye, aim, lens, radius, INF), INF, "premise: the tick's ray misses the ball")
		assert_false(_spot_toward(eye + aim * 10.0), "premise: with no glare given the tap marks nobody")
		cmd.spot_glare_id = ORANGE
		cmd.spot_glare_at = lens
		cmd.spot_glare_from = camera
		cmd.spot_glare_dir = aim
		assert_true(_spot_toward(eye + aim * 10.0), "%.0f m off, the glare's edge from a strafing camera" % metres)
		cmd.spot_glare_id = -1


## Orange with a torch lit at night, out past the haze (FAR_SIGHT - 20 m off), standing level.
func _lit_far() -> void:
	_squad(ENEMY_AT)
	bots.world.night = NightField.build(map, config, true)
	var light := Torch.Light.new()
	light.key = &"weaponTorch"
	var lights: Array[Torch.Light] = [light, light]
	orange.armament.lights = lights
	orange.position = you.position + Vector3(FAR_SIGHT - 20.0, 0.0, 0.0)
	orange.pitch = 0.0
	orange.torch_on = true


## A lens drawn at `at` (forward, right, up from orange's leaned eye in their frame, m), in the world.
func _drawn_at(at: Vector3) -> Vector3:
	var ahead := Vector3(-sin(orange.yaw), 0.0, -cos(orange.yaw))
	var side := Vector3(cos(orange.yaw), 0.0, -sin(orange.yaw))
	return Lean.eye(orange, tuning.body, tuning.hits) + ahead * at.x + side * at.y + Vector3.UP * at.z


## Whose hit volume `dir` meets from `eye`, by day, the glare apart.
func _on_body(eye: Vector3, dir: Vector3) -> Character:
	var night := bots.world.night
	var lit := orange.torch_on
	bots.world.night = null
	orange.torch_on = false
	var got := bots.spots.on_crosshair(you, eye, dir, bots.world)
	bots.world.night = night
	orange.torch_on = lit
	return got


## Who a Spotted looking along `dir` from `eye` marks now (no tick), with `glare_id`'s glare drawn at `glare_at` and met
## on that same look.
func _look_marks(eye: Vector3, dir: Vector3, glare_id: int = -1, glare_at: Vector3 = Vector3.ZERO) -> Character:
	return bots.spots.under_view(you, eye, dir, bots.world, bots.pings, -1.0, _glare(glare_id, glare_at, eye, dir))


## A glare drawn at `at` for `id`, met on the drawn camera's ray from `from` along `dir`.
func _glare(id: int, at: Vector3, from: Vector3, dir: Vector3) -> Spots.Glare:
	var g := Spots.Glare.new()
	g.id = id
	g.at = at
	g.from = from
	g.dir = dir
	return g


# --- right click while running with ALT ---

func _press(action: StringName) -> void:
	Input.action_press(action)
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	input._unhandled_input(e)


func _move(dx: float) -> void:
	var e := InputEventMouseMotion.new()
	e.screen_relative = Vector2(dx, 0.0)
	input._unhandled_input(e)


func test_right_click_while_running_aims_and_the_run_comes_back_on_letting_go() -> void:
	Input.action_press(&"move_forward")
	_press(&"sprint")
	input.fill(filled)
	assert_true(filled.sprint and not filled.aim, "running")
	_press(&"aim")
	input.fill(filled)
	assert_true(filled.aim, "right click while running: the sight comes up")
	Input.action_release(&"aim")
	input.fill(filled)
	assert_true(filled.sprint and not filled.aim, "let go with ALT still held: running again")


func test_aim_held_then_alt_runs_and_a_fresh_right_click_aims_again() -> void:
	Input.action_press(&"move_forward")
	_press(&"aim")
	input.fill(filled)
	assert_true(filled.aim)
	_press(&"sprint")
	input.fill(filled)
	assert_true(filled.sprint and not filled.aim, "ALT pressed after: the run comes first (PC1)")
	Input.action_release(&"aim")
	_press(&"aim")
	input.fill(filled)
	assert_true(filled.aim, "a fresh right click: the sight again")


func test_a_toggled_sight_comes_up_while_running_and_stays_until_toggled_off() -> void:
	controls.aim_toggle = true
	Input.action_press(&"move_forward")
	_press(&"sprint")
	input.fill(filled)
	_press(&"aim")
	for i in 3:
		input.fill(filled)
		assert_true(filled.aim, "toggled on while running: up, tick %d" % i)
	_press(&"aim")
	input.fill(filled)
	assert_true(filled.sprint and not filled.aim, "toggled off: running")
	_press(&"aim")
	input.fill(filled)
	assert_true(filled.aim)
	_press(&"sprint")
	input.fill(filled)
	assert_false(filled.aim, "ALT pressed again lets go of the toggled sight")
	Input.action_release(&"sprint")
	input.fill(filled)
	assert_false(filled.aim, "and it stays down")


func test_aiming_over_the_run_still_keeps_walk_crouch_and_lean_off() -> void:
	Input.action_press(&"move_forward")
	Input.action_press(&"walk")
	Input.action_press(&"crouch")
	Input.action_press(&"lean_right")
	_press(&"sprint")
	_press(&"aim")
	input.fill(filled)
	assert_true(filled.aim)
	assert_false(filled.walk or filled.crouch, "ALT still stands you up (AltGr's Ctrl)")
	assert_eq(filled.lean, 0.0)


func test_the_sight_wins_in_the_movement_at_walking_pace_and_turns_at_the_aimed_sensitivity() -> void:
	controls.aim_sensitivity = 0.25
	var c := Character.new(0, 0, Vector3.ZERO, 0.0, ReplicaStats.default_loadout())
	c.grounded = true
	var move := MovementConfig.new()
	Input.action_press(&"move_forward")
	_press(&"sprint")
	for i in 60:
		input.fill(filled)
		Aiming.step(c, filled, move, DT)
		Movement.step(c, filled, move, AccuracyConfig.new(), DT, Flat.new())
	assert_true(c.sprinting, "a second of ALT: sprinting")
	var a := input.view_yaw
	_move(100.0)
	var running_turn := absf(input.view_yaw - a)
	_press(&"aim")
	for i in 60:
		input.fill(filled)
		Aiming.step(c, filled, move, DT)
		Movement.step(c, filled, move, AccuracyConfig.new(), DT, Flat.new())
	assert_true(c.aiming and not c.sprinting, "the sight is up, no sprint")
	assert_almost_eq(Vector2(c.velocity.x, c.velocity.z).length(), move.walk_speed, 0.1, "walking pace")
	var b := input.view_yaw
	_move(100.0)
	assert_almost_eq(absf(input.view_yaw - b), running_turn * 0.25, running_turn * 0.01, "aimed sensitivity")
	Input.action_release(&"aim")
	for i in 60:
		input.fill(filled)
		Aiming.step(c, filled, move, DT)
		Movement.step(c, filled, move, AccuracyConfig.new(), DT, Flat.new())
	assert_true(c.sprinting and not c.aiming, "let go: sprinting again")
