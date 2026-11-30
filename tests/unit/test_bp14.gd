extends GutTest
## BP14, the pass before 0.1 Beta 3: a lift button pressed where the car stands, holding or reopening its doors, calls
## nothing and plays no motor (Lifts, SimAudio).

var cfg: LiftConfig = SimTuning.new().lifts


# --- a lift's motor only for a press that calls the car ---

## A SimAudio over one lift shaft (stops at 3 m and 7 m) and a state whose one character stands inside the car at the
## low stop, the car standing there in `phase`.
func _rig(phase: LiftState.Phase) -> Array:
	var w := BoxWorld.new(BodyConfig.new())
	var s := LiftSpec.new()
	s.name = "test"
	s.well = Rect2(0.0, 0.0, 2.0, 2.0)
	s.out = Vector2(0.0, -1.0)
	s.door_from = 0.5
	s.door_to = 1.5
	s.door_height = 2.1
	s.door_depth = 0.3
	s.stops = PackedFloat32Array([3.0, 7.0])
	s.stop_names = PackedStringArray(["Low", "High"])
	w.add_lift(s, cfg)
	var audio := SimAudio.new()
	add_child_autofree(audio)
	audio.setup(SoundConfig.new(), [] as Array[StringName], BodyConfig.new(), w, null, null)
	var state := GameState.new(1)
	state.characters.append(Character.new(0, 0, Vector3(1.0, 3.0, 1.0)))
	var lifts := state.lifts
	lifts.y = PackedFloat32Array([3.0])
	lifts.stop = PackedInt32Array([0])
	lifts.phase = PackedByteArray([phase])
	return [audio, state]


func _press_cue(state: GameState, k: int) -> void:
	var e := state.events.add(GameEvent.Kind.LIFT)
	e.value = Lifts.Cue.BUTTON
	e.value2 = k
	e.actor = 0
	e.target = 0
	e.position = Vector3(1.5, 4.2, 0.0)
	e.reach = cfg.button_heard


func _voices(audio: SimAudio) -> int:
	var n := 0
	for v: AudioStreamPlayer3D in audio._field:
		if v.playing:
			n += 1
	return n


func test_pressing_the_stop_the_car_stands_at_plays_no_motor() -> void:
	for phase: LiftState.Phase in [LiftState.Phase.OPEN, LiftState.Phase.OPENING, LiftState.Phase.SHUTTING]:
		var rig := _rig(phase)
		var audio: SimAudio = rig[0]
		var state: GameState = rig[1]
		_press_cue(state, 0)
		audio.on_tick(state, 0, state.characters[0])
		assert_eq(_voices(audio), 0, "holding or reopening the doors, phase %d: silent" % phase)


func test_pressing_another_stop_plays_the_motor() -> void:
	var rig := _rig(LiftState.Phase.OPEN)
	var audio: SimAudio = rig[0]
	var state: GameState = rig[1]
	_press_cue(state, 1)
	audio.on_tick(state, 0, state.characters[0])
	assert_eq(_voices(audio), 1, "the other stop called: the motor")


func test_calling_a_moving_car_back_to_the_stop_it_left_plays_the_motor() -> void:
	var rig := _rig(LiftState.Phase.MOVING)
	var audio: SimAudio = rig[0]
	var state: GameState = rig[1]
	_press_cue(state, 0)
	audio.on_tick(state, 0, state.characters[0])
	assert_eq(_voices(audio), 1, "moving: the press calls it, the motor plays")


func test_stands_at_is_what_the_press_reads_and_holds_no_lift_it_lacks() -> void:
	var lifts := LiftState.new()
	assert_false(Lifts.stands_at(lifts, 0, 0), "a lift with no stop or phase stands nowhere")
	lifts.stop = PackedInt32Array([1])
	lifts.phase = PackedByteArray([LiftState.Phase.OPEN])
	assert_true(Lifts.stands_at(lifts, 0, 1))
	assert_false(Lifts.stands_at(lifts, 0, 0))
	lifts.phase[0] = LiftState.Phase.MOVING
	assert_false(Lifts.stands_at(lifts, 0, 1), "moving: it stands nowhere")
	assert_false(Lifts.stands_at(lifts, -1, 1))
