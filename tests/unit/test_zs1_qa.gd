extends "res://tests/unit/test_zs1.gd"
## ZS1 QA: edge cases around ALT + right click and the crosshair spot. (Inherits ZS1's field and helpers.)


func _view_of(point: Vector3) -> Array:
	var eye := BotSenses.eye_of(you, tuning)
	return [eye, (point - eye).normalized()]


# --- aim and sprint ---

func test_toggled_sight_set_before_the_run_is_let_go_when_the_run_starts() -> void:
	controls.aim_toggle = true
	Input.action_press(&"move_forward")
	_press(&"aim")
	input.fill(filled)
	assert_true(filled.aim, "standing, toggled on")
	_press(&"sprint")
	input.fill(filled)
	assert_false(filled.aim, "ALT pressed after: the run comes first")
	Input.action_release(&"sprint")
	input.fill(filled)
	assert_false(filled.aim, "and the sight is down for good")


func test_release_forgets_the_aim_over_run_choice() -> void:
	Input.action_press(&"move_forward")
	_press(&"sprint")
	_press(&"aim")
	input.fill(filled)
	assert_true(filled.aim)
	input.release()
	input.active = true
	# keys still down after the resume with no new press event: the run comes first again
	input.fill(filled)
	assert_false(filled.aim, "no fresh right click after the resume: sprint first")
	assert_true(filled.sprint)


func test_aim_pressed_with_the_wheel_held_does_not_aim_after_it_closes_while_running() -> void:
	Input.action_press(&"move_forward")
	_press(&"sprint")
	input.fill(filled)
	controls.wheel_tap = 0.0
	Input.action_press(&"order_wheel")
	var open := InputEventAction.new()
	open.action = &"order_wheel"
	open.pressed = true
	input._unhandled_input(open)
	input.fill(filled)
	input.fill(filled)
	_press(&"aim")
	input.fill(filled)
	assert_false(filled.aim, "wheel open: the aim click is held back")
	Input.action_release(&"order_wheel")
	input.fill(filled)
	input.fill(filled)
	assert_false(filled.aim, "aim still held after the wheel: still held back, running")
	Input.action_release(&"aim")
	input.fill(filled)
	assert_true(filled.sprint and not filled.aim, "released: running")
	Input.action_release(&"order_wheel")


func test_focus_loss_clears_toggled_sight_state_for_the_next_run() -> void:
	controls.aim_toggle = true
	Input.action_press(&"move_forward")
	_press(&"sprint")
	_press(&"aim")
	input.fill(filled)
	assert_true(filled.aim)
	Input.action_release(&"sprint")
	Input.action_release(&"aim")
	input.release()
	input.active = true
	input.fill(filled)
	Input.action_press(&"sprint")
	input.fill(filled)
	assert_false(filled.aim or not filled.sprint, "a new run after the focus loss is not aiming")


# --- Z ---

func test_dead_enemy_walking_off_in_the_line_does_not_take_the_crosshair() -> void:
	_squad(ENEMY_AT)
	var mate := state.characters[MATE]
	mate.position = Vector3(-20.0, 0.0, 20.0)
	mate.status = Character.Status.WALKING_OFF
	var v := _view_of(_at(orange, config.aim_height_fraction))
	assert_eq(bots.spots.on_crosshair(you, v[0], v[1], bots.world), orange, "a walk-off teammate is out of play")


func test_a_glass_pane_does_not_hide_them() -> void:
	_squad(ENEMY_AT)
	world.add_clear_box(Vector3(-15.0, 1.5, 20.0), Vector3(0.1, 3.0, 8.0))
	var v := _view_of(_at(orange, config.aim_height_fraction))
	assert_eq(bots.spots.on_crosshair(you, v[0], v[1], bots.world), orange, "seen through glass")


func test_smoke_between_hides_them() -> void:
	_squad(ENEMY_AT)
	var g := state.grenades[0]
	g.launch(Grenade.Kind.SMOKE, 0, Vector3(-20.0, 1.0, 20.0), Vector3.ZERO)
	g.resting = true
	g.popped = true
	g.smoking = 10.0
	var v := _view_of(_at(orange, config.aim_height_fraction))
	var chest := _at(orange, config.aim_height_fraction)
	assert_false(BotSenses.smoke_clear(bots.world, v[0], chest), "premise: dense smoke")
	assert_null(bots.spots.on_crosshair(you, v[0], v[1], bots.world))


func test_a_bush_at_point_blank_does_not_hide_them() -> void:
	_squad(Vector3(-28.0, 0.0, 20.0))
	world.add_bush(Vector3(-29.0, 0.0, 20.0), 1.5, 2.2)
	assert_true(_spot_toward(_at(orange, config.aim_height_fraction)), "within close_awareness a bush hides no one")


func test_an_enemy_in_the_dark_beyond_reach_is_not_spotted() -> void:
	_squad(Vector3(80.0, 0.0, 20.0))
	bots.world.night = NightField.build(map, config, true)
	assert_false(_spot_toward(_at(orange, config.aim_height_fraction)), "beyond the 120 m ping reach")


func test_an_enemy_out_of_play_is_not_spotted() -> void:
	_squad(ENEMY_AT)
	orange.status = Character.Status.WALKING_OFF
	assert_false(_spot_toward(_at(orange, config.aim_height_fraction)))


func test_looking_well_away_at_night_spots_nobody() -> void:
	_squad(ENEMY_FAR)
	bots.world.night = NightField.build(map, config, true)
	var p := _at(orange, config.aim_height_fraction)
	assert_false(_spot_toward(Vector3(p.x, p.y, p.z + 15.0)), "crosshair 15 m wide of them")


# --- the dark cone and the teammate rule ---

func _unbot(c: Character) -> void:
	for b in bots.world.bots:
		if b.character == c:
			bots.world.bots.erase(b)
			break


func test_a_ping_at_night_keeps_the_dark_for_a_near_miss_but_the_spot_frame_does_not() -> void:
	_squad(ENEMY_FAR)
	bots.world.night = NightField.build(map, config, true)
	var eye := BotSenses.eye_of(you, tuning)
	var point := _at(orange, config.aim_height_fraction) + NEAR_MISS
	var dir := (point - eye).normalized()
	you.yaw = atan2(-dir.x, -dir.z)
	var cone := tuning.pings.enemy_cone_deg
	assert_null(bots.pings.enemy_under_view(you, eye, dir, tuning.pings.reach, cone, bots.world), "ping: dark hides")
	assert_eq(bots.pings.enemy_under_view(you, eye, dir, tuning.pings.reach, cone, bots.world, false), orange,
			"dark off: seen")


func test_a_teammate_behind_the_enemy_does_not_hide_them() -> void:
	_squad(ENEMY_NEAR)
	var mate := state.characters[MATE]
	_unbot(mate)
	mate.position = Vector3(-18.0, 0.0, 20.0) # behind the opponent as seen from you
	assert_true(_spot_toward(_at(orange, config.aim_height_fraction)), "the enemy is first under the line")


func test_a_teammate_beside_the_line_does_not_hide_a_framed_enemy_at_night() -> void:
	_squad(ENEMY_FAR)
	bots.world.night = NightField.build(map, config, true)
	var mate := state.characters[MATE]
	_unbot(mate)
	mate.position = Vector3(-20.0, 0.0, 20.5) # 10 m off, 0.5 m aside the line: not under it
	assert_true(_spot_toward(_at(orange, config.aim_height_fraction) + NEAR_MISS), "framed near miss still marks")


func test_a_crouched_teammate_under_the_line_does_not_hide_an_enemy_above_them() -> void:
	_squad(ENEMY_AT)
	var mate := state.characters[MATE]
	_unbot(mate)
	mate.position = Vector3(-26.0, 0.0, 20.0)
	mate.crouch_amount = 1.0
	mate.prev_crouch_amount = 1.0
	var eye := BotSenses.eye_of(you, tuning)
	var target := _at(orange, config.aim_height_fraction)
	var dir := (target - eye).normalized()
	var first := bots.spots._first_under(you, eye, dir, bots.world)
	assert_eq(first, orange, "the line passes over the crouched head")


func test_up_close_at_night_a_tap_half_a_metre_off_still_marks_them() -> void:
	_squad(Vector3(-26.0, 0.0, 20.0))
	bots.world.night = NightField.build(map, config, true)
	assert_true(_spot_toward(_at(orange, config.aim_height_fraction) + NEAR_MISS), "enemy_reach covers 0.5 m")


func test_framed_deg_is_the_floor_when_holstered_or_with_no_replica_and_capped_when_spread_is_huge() -> void:
	_squad(ENEMY_FAR)
	var pings_cfg := tuning.pings
	you.spread_scale = 1000.0
	assert_almost_eq(bots.spots.framed_deg(you), maxf(pings_cfg.spot_cone_deg, pings_cfg.spot_dark_cone_deg), 0.001,
			"huge spread is capped")
	you.armament.holstered = true
	assert_almost_eq(bots.spots.framed_deg(you), pings_cfg.spot_dark_cone_deg, 0.001, "holstered: no crosshair gap")
	you.armament.holstered = false
	you.armament.replicas.clear()
	assert_eq(Accuracy.crosshair_spread(you), 0.0, "no replica in hand: zero spread")
	assert_almost_eq(bots.spots.framed_deg(you), pings_cfg.spot_dark_cone_deg, 0.001, "no replica: the floor")


# --- the drawn reach: carrying and clearing it ---

func test_a_command_reset_and_copy_carry_the_drawn_reach() -> void:
	var a := PlayerCommand.new()
	a.spot_frame_deg = 1.3
	var b := PlayerCommand.new()
	b.copy_from(a)
	assert_eq(b.spot_frame_deg, 1.3, "copied")
	a.reset()
	assert_eq(a.spot_frame_deg, -1.0, "reset clears it")


func test_a_game_event_reset_clears_the_drawn_reach() -> void:
	var e := GameEvent.new()
	e.frame_deg = 2.0
	e.reset(GameEvent.Kind.PING)
	assert_eq(e.frame_deg, -1.0)


func test_the_input_never_carries_a_stale_reach_to_a_later_command() -> void:
	input.spot_frame_deg = 1.7
	input._latch_ping(false, false, true)
	input.fill(filled)
	assert_eq(filled.spot_frame_deg, 1.7)
	filled.reset()
	input.fill(filled)
	assert_eq(filled.spot_frame_deg, -1.0, "the next tick, no tap: none carried")
	input.active = false
	input.fill(filled)
	assert_eq(filled.spot_frame_deg, -1.0, "input off: none carried")


func test_every_shape_reaches_somewhere_and_a_dot_is_the_smallest() -> void:
	var prefs := HudPrefs.new()
	var per_tan := _px_per_tan(ViewConfig.new())
	var reaches: Array[float] = []
	for shape: HudPrefs.Shape in [HudPrefs.Shape.DOT, HudPrefs.Shape.CIRCLE]:
		prefs.shape = shape
		reaches.append(CrosshairDraw.reach_deg(prefs, 10.0, per_tan))
		assert_gt(reaches[-1], 0.0)
	assert_lt(reaches[0], reaches[1], "a dot reaches less than a ring with a gap")
	assert_eq(CrosshairDraw.reach_deg(prefs, 10.0, -5.0), 0.0, "a negative scale is no screen")


func test_a_reach_of_zero_or_nothing_given_keeps_the_dark_floor_and_none_given_uses_the_spread() -> void:
	_squad(ENEMY_FAR)
	you.spread_scale = RUNNING_SPREAD
	assert_almost_eq(bots.spots.frame_cone_deg(you, -1.0), bots.spots.framed_deg(you), 0.0001, "-1: the spread formula")
	assert_almost_eq(bots.spots.frame_cone_deg(you, 0.0), tuning.pings.spot_dark_cone_deg, 0.0001, "0 is a given reach")


# --- the night frame's floor through an optic ---

func test_dark_floor_holds_at_one_degree_without_a_magnifying_optic() -> void:
	_squad(ENEMY_FAR)
	var base: float = tuning.pings.spot_dark_cone_deg
	you.aim_raise = 1.0
	for zoom: float in [0.0, 0.5, 1.0]:
		you.armament.zooms[you.armament.active] = zoom
		assert_almost_eq(bots.spots.dark_floor_deg(you), base, 0.0001, "zoom %s" % zoom)
	you.armament.zooms[you.armament.active] = 6.0
	you.aim_raise = 0.0
	assert_almost_eq(bots.spots.dark_floor_deg(you), base, 0.0001, "sight down: the glass is not in use")


func test_dark_floor_follows_a_variable_optic_as_the_zoom_turns() -> void:
	_squad(ENEMY_FAR)
	you.aim_raise = 1.0
	var last := 99.0
	for zoom: float in [2.0, 4.0, 8.0]:
		you.armament.zooms[you.armament.active] = zoom
		var now := bots.spots.dark_floor_deg(you)
		assert_lt(now, last, "a higher zoom narrows the floor")
		assert_almost_eq(bots.spots.frame_cone_deg(you), now, 0.0001, "and the frame is that floor, sight up")
		last = now


func test_holstered_with_the_sight_up_frames_the_narrowed_floor_not_a_cross() -> void:
	_squad(ENEMY_FAR)
	you.aim_raise = 1.0
	you.armament.zooms[you.armament.active] = 4.0
	you.armament.holstered = true
	assert_almost_eq(bots.spots.framed_deg(you), bots.spots.dark_floor_deg(you), 0.0001)
	assert_true(bots.spots.frame_cone_deg(you) <= tuning.pings.spot_dark_cone_deg)


# --- the 250 m reach ---

func test_a_ping_still_stops_at_its_own_reach_while_a_spotted_goes_on() -> void:
	_squad(ENEMY_AT)
	orange.position = you.position + Vector3(FAR_SIGHT, 0.0, 0.0)
	var v := _view_of(_at(orange, config.aim_height_fraction))
	var eye: Vector3 = v[0]
	var dir: Vector3 = v[1]
	var reach: float = tuning.pings.reach
	assert_null(bots.pings.enemy_under_view(you, eye, dir, reach, tuning.pings.enemy_cone_deg, bots.world),
		"a ping's reach: nobody 180 m off")
	assert_eq(bots.pings.enemy_under_view(you, eye, dir, tuning.pings.spot_reach, tuning.pings.spot_cone_deg,
		bots.world), orange, "a Spotted's reach: marked")


func test_the_far_cone_marks_the_one_nearest_the_line_not_the_nearer_one() -> void:
	_squad(ENEMY_AT)
	var other := Character.new(4, 1, you.position, EAST, ReplicaStats.default_loadout())
	state.characters.append(other)
	orange.position = you.position + Vector3(200.0, 0.0, 0.0)
	other.position = you.position + Vector3(150.0, 0.0, 150.0 * tan(deg_to_rad(3.0)))
	assert_eq(_marks_at(0.5), orange, "200 m off 0.5 degrees beats 150 m off 3 degrees")


func test_a_wall_at_long_range_still_hides_a_bot_past_a_pings_reach() -> void:
	var wall: Array = [[Vector3(-30.0 + 100.0, 2.0, 20.0), Vector3(1.0, 4.0, 20.0)], ]
	_squad(ENEMY_AT, wall)
	orange.position = you.position + Vector3(FAR_SIGHT - 10.0, 0.0, 0.0)
	assert_null(_marks_at(0.0), "a wall between: nobody, on the crosshair or in the cone")
	assert_null(_marks_at(FAR_FRAMED_DEG))


# --- the night's reach, ZS1 attempt 9 ---

func test_a_bot_between_the_night_reach_and_the_fog_end_is_spotted_by_day_not_at_night() -> void:
	_squad(ENEMY_AT)
	var night_reach: float = tuning.pings.spot_night_reach
	orange.position = you.position + Vector3(night_reach + 20.0, 0.0, 0.0)
	assert_eq(_marks_at(0.0), orange, "by day, 120 m off: marked")
	bots.world.night = NightField.build(map, config, true)
	assert_eq(_marks_at(0.0), orange, "at night, inside the crosshair's night reach: marked")
	assert_null(_marks_at(FAR_FRAMED_DEG), "past the night reach beside a body: nobody in the cone")
	orange.position = you.position + Vector3(tuning.pings.spot_night_crosshair_reach + 5.0, 0.0, 0.0)
	assert_null(_marks_at(0.0), "at night, past the crosshair's night reach: nobody")
	bots.world.night = null
	assert_eq(bots.spots.reach_in(bots.world), tuning.pings.spot_reach, "no night field: the day's reach")


func test_the_night_reaches_hold_at_their_edges() -> void:
	_squad(ENEMY_AT)
	bots.world.night = NightField.build(map, config, true)
	var beside: float = tuning.pings.spot_night_reach
	var on: float = tuning.pings.spot_night_crosshair_reach
	orange.position = you.position + Vector3(on - 1.0, 0.0, 0.0)
	assert_eq(_marks_at(0.0), orange, "1 m inside the crosshair's night reach: marked")
	orange.position = you.position + Vector3(on + 1.0, 0.0, 0.0)
	assert_null(_marks_at(0.0), "1 m past it: nobody")
	orange.position = you.position + Vector3(beside - 1.0, 0.0, 0.0)
	assert_eq(_marks_at(FAR_FRAMED_DEG), orange, "1 m inside the frame's night reach: a tap beside marks")
	orange.position = you.position + Vector3(beside + 5.0, 0.0, 0.0)
	assert_null(_marks_at(FAR_FRAMED_DEG), "past it, beside a body: nobody")


func test_a_teammate_between_the_night_reaches_hides_the_enemy_behind_and_is_not_marked() -> void:
	_squad(ENEMY_AT)
	bots.world.night = NightField.build(map, config, true)
	var mate := state.characters[MATE]
	_unbot(mate)
	orange.position = you.position + Vector3(120.0, 0.0, 0.0)
	mate.position = you.position + Vector3(110.0, 0.0, 0.0)
	assert_null(_marks_at(0.0), "a teammate 110 m off on the line, the enemy 120 m: nobody")
	mate.position = you.position + Vector3(0.0, 0.0, 30.0)
	assert_eq(_marks_at(0.0), orange, "the teammate off the line: the enemy is marked again")


# --- a lit torch's glare, ZS1 attempt 13 ---

## Lights `c`'s torch (a lit one, both slots) and returns where its glare hangs, as the Spotted works it.
func _light_torch(c: Character) -> Vector3:
	var light := Torch.Light.new()
	light.key = &"weaponTorch"
	var lights: Array[Torch.Light] = [light, light]
	c.armament.lights = lights
	c.torch_on = true
	return Spots.lens_point(c, tuning)


func _night_with_mate_glare() -> Array:
	_squad(ENEMY_AT)
	bots.world.night = NightField.build(map, config, true)
	var mate := state.characters[MATE]
	_unbot(mate)
	mate.position = you.position + Vector3(60.0, 0.0, 0.0)
	mate.yaw = 0.0
	mate.pitch = 0.0
	var lens := _light_torch(mate)
	var eye := BotSenses.eye_of(you, tuning)
	var dir := (lens - eye).normalized()
	orange.position = you.position + Vector3(120.0, 0.0, 120.0 * dir.z / dir.x)
	return [eye, dir, mate]


func test_a_teammates_lit_lens_in_front_of_an_enemy_hides_them_and_marks_nobody() -> void:
	var v := _night_with_mate_glare()
	assert_eq(_look_marks(v[0], v[1]), null, "the glare of a teammate's torch is first on the line: nobody")
	(v[2] as Character).torch_on = false
	assert_eq(_look_marks(v[0], v[1]), orange, "premise: with their torch off the line reaches the enemy behind")


func test_a_lit_lens_behind_a_wall_is_not_spotted() -> void:
	var wall: Array = [[Vector3(-30.0 + 30.0, 2.0, 20.0), Vector3(1.0, 4.0, 20.0)], ]
	_squad(ENEMY_AT, wall)
	bots.world.night = NightField.build(map, config, true)
	orange.position = you.position + Vector3(60.0, 0.0, 0.0)
	orange.yaw = 0.0
	var lens := _light_torch(orange)
	var eye := BotSenses.eye_of(you, tuning)
	assert_null(_look_marks(eye, (lens - eye).normalized()), "a wall between you and the lens: nobody")


func test_a_lit_lens_in_dense_smoke_is_not_spotted() -> void:
	_squad(ENEMY_AT)
	bots.world.night = NightField.build(map, config, true)
	orange.position = you.position + Vector3(40.0, 0.0, 0.0)
	orange.yaw = 0.0
	var lens := _light_torch(orange)
	var eye := BotSenses.eye_of(you, tuning)
	var dir := (lens - eye).normalized()
	assert_eq(_look_marks(eye, dir), orange, "premise: clear air, the glare is met")
	var g := state.grenades[0]
	g.launch(Grenade.Kind.SMOKE, 0, you.position + Vector3(20.0, 1.0, 0.0), Vector3.ZERO)
	g.resting = true
	g.popped = true
	g.smoking = 10.0
	assert_false(BotSenses.smoke_clear(bots.world, eye, lens), "premise: dense smoke on the line")
	assert_null(_look_marks(eye, dir), "smoke between: nobody")


func test_your_own_lit_lens_is_never_met() -> void:
	_squad(ENEMY_AT)
	bots.world.night = NightField.build(map, config, true)
	var lens := _light_torch(you)
	var eye := BotSenses.eye_of(you, tuning)
	assert_null(_look_marks(eye, (lens - eye).normalized()), "your own torch is no one's glare")


func test_a_lens_pitched_down_or_up_is_met_where_it_hangs() -> void:
	_squad(ENEMY_AT)
	bots.world.night = NightField.build(map, config, true)
	orange.position = you.position + Vector3(40.0, 0.0, 0.0)
	orange.yaw = 0.0
	for p: float in [-0.6, 0.6]:
		orange.pitch = p
		var lens := _light_torch(orange)
		var eye := BotSenses.eye_of(you, tuning)
		assert_eq(_look_marks(eye, (lens - eye).normalized()), orange, "pitch %s: a tap on the lens" % p)


func test_the_lens_point_stays_near_the_holder_with_no_replica_at_steep_pitch_and_half_lean() -> void:
	_squad(ENEMY_AT)
	orange.armament.replicas.clear()
	assert_null(orange.armament.replica(), "premise: an empty loadout has no replica")
	for pitch: float in [-1.2, 0.0, 1.2]:
		for lean: float in [-0.5, 0.25, 0.5]:
			orange.pitch = pitch
			orange.lean = lean
			var lens := Spots.lens_point(orange, tuning)
			assert_true(lens.is_finite(), "a finite lens at pitch %s lean %s" % [pitch, lean])
			assert_lt(lens.distance_to(orange.position), 3.0, "the lens is within arm's reach of its holder")


func test_a_holstered_torch_is_not_lit_so_its_lens_is_never_looked_for() -> void:
	_squad(ENEMY_AT)
	_light_torch(orange)
	assert_true(Torch.lit(orange), "premise: lit while drawn")
	orange.armament.active = 99
	assert_false(Torch.lit(orange), "no replica in hand: no light")


# --- the lens fitted per replica class, ZS1 attempt 15 ---

func _lens_with_class(kind: StringName) -> Vector3:
	orange.armament.replica().site_class = kind
	return Spots.lens_point(orange, tuning)


func test_an_unknown_site_class_or_no_replica_takes_the_rifles_lens_and_each_class_has_its_own() -> void:
	_squad(ENEMY_AT)
	orange.pitch = 0.3
	orange.crouch_amount = 0.5
	var rifle := _lens_with_class(&"rifle")
	assert_eq(_lens_with_class(&"carbine_x"), rifle, "an unknown class is fitted as the rifle")
	assert_eq(_lens_with_class(&""), rifle, "an empty class is fitted as the rifle")
	assert_gt(_lens_with_class(&"pistol").distance_to(rifle), 0.01, "a pistol's lens hangs elsewhere")
	assert_gt(_lens_with_class(&"sniper").distance_to(rifle), 0.01, "a sniper's lens hangs elsewhere")
	orange.armament.replicas.clear()
	assert_eq(Spots.lens_point(orange, tuning), rifle, "no replica: the rifle's fit")


func test_a_lean_rolls_the_lens_below_the_eye_against_the_lean_and_only_turns_its_offset() -> void:
	_squad(ENEMY_AT)
	orange.yaw = 0.0
	orange.pitch = 0.0
	orange.lean = 0.0
	var upright := Spots.lens_point(orange, tuning)
	var eye0 := Lean.eye(orange, tuning.body, tuning.hits)
	orange.lean = 1.0
	var right := Spots.lens_point(orange, tuning) - Lean.eye(orange, tuning.body, tuning.hits)
	orange.lean = -1.0
	var left := Spots.lens_point(orange, tuning) - Lean.eye(orange, tuning.body, tuning.hits)
	var flat := upright - eye0
	assert_lt(right.x - flat.x, 0.0, "a right lean swings the lens, hung below the eye, left of it")
	assert_gt(left.x - flat.x, 0.0, "a left lean swings it right of the eye")
	assert_true(right.is_finite() and left.is_finite(), "finite at a full lean")
	assert_almost_eq(right.length(), flat.length(), 0.0001, "a roll only turns the offset from the eye")
	assert_almost_eq(left.length(), flat.length(), 0.0001, "a roll only turns the offset from the eye, left too")
