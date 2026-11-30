extends GutTest
## BP14 QA: a press where the car stands, through the real simulation and at the edges (a landing call, a press while
## the doors shut, a lift the state holds no stop for, a stop out of range); the press still reaches bots' hearing, the
## minimap and the sound cues.

const DT := 1.0 / 60.0
var tuning: SimTuning = SimTuning.new()
var cfg: LiftConfig = tuning.lifts
var map: MapData = null
var level: MapLevel = null


func before_all() -> void:
	map = MapData.load_map("subway", MapStyle.new(), 6)
	level = MapLevel.new()
	add_child(level)
	level.build(map, MapStyle.new(), tuning.body, null, null, false, null, cfg)


func after_all() -> void:
	level.free()


func _match() -> Array:
	var q := level.query()
	var sim := Simulation.new(tuning, q, level.mover(tuning.body), map.ends, map.kill_y)
	var state := GameState.new(5, tuning)
	state.characters.append(Character.new(0, 0, Vector3.ZERO, 0.0, ReplicaStats.default_loadout()))
	sim.start_match(state)
	state.round_state.hold = 0.0
	var c := state.characters[0]
	c.position = map.ends[0].spawns[0].position + Vector3(0.0, tuning.body.rest_gap, 0.0)
	c.prev_position = c.position
	c.velocity = Vector3.ZERO
	c.grounded = true
	var audio := SimAudio.new()
	add_child_autofree(audio)
	audio.setup(SoundConfig.new(), [] as Array[StringName], tuning.body, q, null, null)
	return [sim, state, audio]


func _tick(sim: Simulation, state: GameState, audio: SimAudio, press: Vector2i = Lifts.NONE) -> void:
	var cmd := PlayerCommand.new()
	var c := state.characters[0]
	cmd.reset(c.yaw, c.pitch)
	if press != Lifts.NONE:
		cmd.use_door = true
		cmd.lift_to_use = press.x
		cmd.lift_stop = press.y
	var cmds: Array[PlayerCommand] = [cmd]
	sim.step(state, cmds, DT)
	audio.on_tick(state, 0, c)


func _voices(audio: SimAudio) -> int:
	var n := 0
	for v: AudioStreamPlayer3D in audio._field:
		if v.playing:
			n += 1
	return n


func _buttons(state: GameState) -> int:
	var n := 0
	for k in state.events.count:
		var e := state.events.items[k]
		if e.kind == GameEvent.Kind.LIFT and e.value == Lifts.Cue.BUTTON:
			n += 1
	return n


func _in(spec: LiftSpec, k: int) -> Vector3:
	return spec.on_face((spec.door_from + spec.door_to) * 0.5, -0.5, spec.stops[k])


func test_a_real_press_at_the_standing_stop_beeps_but_plays_no_motor() -> void:
	var m := _match()
	var state: GameState = m[1]
	var spec := level.query().lifts[0]
	var k := state.lifts.stop[0]
	var c := state.characters[0]
	c.position = _in(spec, k) + Vector3(0.0, tuning.body.rest_gap, 0.0)
	c.prev_position = c.position
	_tick(m[0], state, m[2], Vector2i(0, k))
	assert_eq(_buttons(state), 1, "the press event is still emitted (bots hear it)")
	assert_eq(_voices(m[2]), 0, "no motor for a press that calls nothing")


func test_a_real_press_of_the_other_stop_plays_the_motor() -> void:
	var m := _match()
	var state: GameState = m[1]
	var spec := level.query().lifts[0]
	var k := state.lifts.stop[0]
	var c := state.characters[0]
	c.position = _in(spec, k) + Vector3(0.0, tuning.body.rest_gap, 0.0)
	c.prev_position = c.position
	_tick(m[0], state, m[2], Vector2i(0, 1 - k))
	assert_eq(_buttons(state), 1)
	assert_eq(_voices(m[2]), 1, "a call: the motor")


func test_a_press_at_the_landing_where_the_doors_shut_reopens_them_silently() -> void:
	var m := _match()
	var sim: Simulation = m[0]
	var state: GameState = m[1]
	var audio: SimAudio = m[2]
	var spec := level.query().lifts[0]
	var k := state.lifts.stop[0]
	var c := state.characters[0]
	c.position = _in(spec, k) + Vector3(0.0, tuning.body.rest_gap, 0.0)
	c.prev_position = c.position
	_tick(sim, state, audio, Vector2i(0, 1 - k))
	var guard := 0
	while state.lifts.phase[0] != LiftState.Phase.SHUTTING and guard < 1200:
		_tick(sim, state, audio)
		guard += 1
	assert_eq(state.lifts.phase[0], LiftState.Phase.SHUTTING, "the doors shut")
	var before := _voices(audio)
	c.position = spec.on_face(spec.door_to + cfg.call_beside, 0.6, spec.stops[k]) + Vector3(0.0, tuning.body.rest_gap, 0.0)
	c.prev_position = c.position
	_tick(sim, state, audio, Vector2i(0, k))
	assert_eq(_buttons(state), 1, "the beep")
	assert_eq(state.lifts.phase[0], LiftState.Phase.OPENING, "the call at that landing reopens the doors")
	assert_lte(_voices(audio), before, "and starts no new motor")


func test_stands_at_never_errors_for_an_empty_state_or_a_stop_out_of_range() -> void:
	var lifts := LiftState.new()
	lifts.stop = PackedInt32Array([0])
	assert_false(Lifts.stands_at(lifts, 0, 0), "stop but no phase: no lift")
	lifts.phase = PackedByteArray([LiftState.Phase.OPEN])
	assert_false(Lifts.stands_at(lifts, 0, -1))
	assert_false(Lifts.stands_at(lifts, 0, 99))
	assert_false(Lifts.stands_at(lifts, 1, 0), "index past the arrays")
	assert_true(Lifts.stands_at(lifts, 0, 0))


func test_a_silent_press_still_reaches_the_minimap_and_the_sound_cues() -> void:
	var s := GameState.new(5)
	s.match_number = 1
	var plain: Array[ReplicaConfig] = [ReplicaConfig.new()]
	s.characters.append(Character.new(0, 0, Vector3.ZERO, 0.0, plain))
	s.characters.append(Character.new(1, 1, Vector3(4.0, 0.0, 0.0), 0.0, plain))
	s.lifts.stop = PackedInt32Array([0])
	s.lifts.phase = PackedByteArray([LiftState.Phase.OPEN])
	var map_hear := MinimapHearing.new(MinimapConfig.new())
	var cues := SoundCues.new(AccessibilityConfig.new(), SoundConfig.new())
	var e := s.events.add(GameEvent.Kind.LIFT)
	e.value = Lifts.Cue.BUTTON
	e.value2 = 0
	e.actor = 1
	e.target = 0
	e.position = Vector3(4.0, 1.0, 0.0)
	e.reach = cfg.button_heard
	s.time += DT
	map_hear.on_tick(s, s.characters[0])
	cues.on_tick(s, s.characters[0])
	assert_eq(map_hear.live_count(), 1, "minimap")
	assert_eq(cues.live_count(), 1, "sound cues")
