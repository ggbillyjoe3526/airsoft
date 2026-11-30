extends SceneTree
## Whether a tap on a lit torch's glare, where the figure draws it, spots its holder (ZS1: SpotGlare.pick reads the
## glare off the figures, Spots._first_under takes it): a whole PlaySession on Woodland at night for each seed of SEEDS
## at DIFFICULTY, the play frozen; each replica the bots carry (both slots; a replica fitted two ways, such as a pistol
## with a laser under its torch, once each way) is posed in turn in each state of STATES (still in a stance, walking at
## a phase of its stride, sprinting, reloading, raised at the ground) and its figure animated to rest. For each, a
## camera LOOK_FROM m off, side-on, looks straight at the drawn glare and SpotGlare.pick reads it; it prints whether the
## Spotted marks the holder from that camera's eye and aim, from a tick's that trail it (LAG_SHIFT m aside, LAG_DEG off:
## a strafe at run speed, a turn the mouse made since and a shot's recoil, each at 30 fps), and with no glare given
## (the body alone), then the misses per replica. Close up the trailing tick is furthest off the glare (the shift is
## LAG_SHIFT over LOOK_FROM); a long line in the woods runs into the trees. Headless:
##   godot --headless --path . -s res://tools/torch_lens_probe.gd
## Dev only: tools/ never ships.

## The seeds and level whose bots, between them, carry every replica a bot takes into the dark.
const SEEDS: Array[int] = [11, 12, 13, 14, 15]
const DIFFICULTY := &"hard"
## name, pitch (rad), crouch (0..1), lean (-1..1), speed (m/s), sprint (0..1), reload share (0..1; 0 none).
const STATES: Array = [
	["still", 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], ["up", 0.8, 0.0, 0.0, 0.0, 0.0, 0.0],
	["down", -0.8, 0.0, 0.0, 0.0, 0.0, 0.0], ["crouch", 0.0, 1.0, 0.0, 0.0, 0.0, 0.0],
	["lean_r", 0.0, 0.0, 1.0, 0.0, 0.0, 0.0], ["lean_l", -0.4, 0.0, -1.0, 0.0, 0.0, 0.0],
	["raised", -0.8, 1.0, 0.0, 0.0, 0.0, 0.0], ["walk_a", 0.0, 0.0, 0.0, 2.5, 0.0, 0.0],
	["walk_b", 0.0, 0.0, 0.0, 2.5, 0.0, 0.0], ["walk_c", 0.0, 0.0, 0.0, 2.5, 0.0, 0.0],
	["sprint", 0.0, 0.0, 0.0, 5.5, 1.0, 0.0], ["reload_2", 0.0, 0.0, 0.0, 0.0, 0.0, 0.2],
	["reload_5", 0.0, 0.0, 0.0, 0.0, 0.0, 0.5], ["reload_8", 0.0, 0.0, 0.0, 0.0, 0.0, 0.8],
]
const YAW := 0.7
## Frames each state is animated for, so the figure's blends settle; a walk's phases come from its frames.
const SETTLE := 30
## How far off the glare is looked at from (m), side-on to the holder.
const LOOK_FROM := 6.0
## How far a tick's eye sits from the drawn camera (m) and its aim off the camera's (degrees) at worst: a strafe at
## run speed two ticks on at 30 fps, and a turn of a frame's mouse plus a shot's full recoil.
const LAG_SHIFT := 0.21
const LAG_DEG := 0.4


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(640, 360)
	var misses := {}
	print("torch_lens_probe: replica state | glare off the eye (m) | spotted with the glare, trailing, without")
	for match_seed: int in SEEDS:
		var session := _session(match_seed)
		if session == null:
			quit(1)
			return
		await process_frame
		session.set_physics_process(false)
		session.set_process(false)
		var cast := session.state.characters
		for bot: Character in cast:
			var figure: FigureView = session._figure_of[bot.id] if bot.id < session._figure_of.size() else null
			if bot == cast[0] or figure == null:
				continue
			for slot: int in bot.armament.replicas.size():
				bot.armament.active = slot
				var r := bot.armament.replica()
				if r == null or bot.armament.light_in_hand() == null or not figure.has_lens(slot):
					continue
				var key := "%s %s" % [r.id, figure._lenses[slot].snapped(Vector3.ONE * 0.001)]
				if misses.has(key):
					continue
				misses[key] = 0
				for s: Array in STATES:
					var got := await _tap(session, bot, figure, s)
					if not (got[0] and got[1]):
						misses[key] += 1
					print("%-30s %-8s | %.3f | %s %s %s" % [key, s[0], got[3], got[0], got[1], got[2]])
		root.remove_child(session)
		session.free()
		await process_frame
	for key: String in misses:
		print("torch_lens_probe: %-30s %d of %d states missed" % [key, misses[key], STATES.size()])
	quit()


func _session(match_seed: int) -> PlaySession:
	var session := PlaySession.new()
	session.settings = Settings.new(PlayTuning.new())
	session.map_id = "woodland"
	session.lighting_pick = LightingConfig.NIGHT
	session.match_seed = match_seed
	session.difficulty = DIFFICULTY
	session.autopilot = true
	root.add_child(session)
	if session.state == null:
		push_error("torch_lens_probe: woodland refused")
		return null
	return session


## `bot` posed in state `s` and settled, then a Spotted by an opponent looking side-on at its drawn glare: whether it
## marks `bot` with the glare SpotGlare.pick gives, from the camera and from a trailing tick, whether it does with none,
## and how far the glare is from the eye.
func _tap(session: PlaySession, bot: Character, figure: FigureView, s: Array) -> Array:
	var tuning: SimTuning = session._tuning
	var ahead := Vector3(-sin(YAW), 0.0, -cos(YAW))
	bot.yaw = YAW
	bot.prev_yaw = YAW
	bot.pitch = s[1]
	bot.prev_pitch = s[1]
	bot.crouch_amount = s[2]
	bot.prev_crouch_amount = s[2]
	bot.lean = s[3]
	bot.prev_lean = s[3]
	bot.velocity = ahead * float(s[4])
	bot.walking = s[4] > 0.0 and s[5] == 0.0
	bot.sprinting = s[5] > 0.0
	bot.sprint_weight = s[5]
	var r := bot.armament.replica()
	bot.armament.reload_left = r.reload_time * (1.0 - s[6]) if s[6] > 0.0 else 0.0
	bot.torch_on = true
	var settle: int = SETTLE + (7 if s[0] == "walk_b" else (14 if s[0] == "walk_c" else 0))
	for i in settle:
		figure.update(bot, 1.0, 0.1)
		figure.animate(bot, 1.0, 0.1, session._eyes.camera.global_position)
		await process_frame
	var glare := TorchBeams.torch_at(bot, figure, TorchBeams.aim_of(bot, 1.0), 1.0, tuning.body)
	var side := Vector3(cos(YAW), 0.0, -sin(YAW))
	var spotter: Character = null
	for c in session.state.characters:
		if c.team != bot.team:
			spotter = c
			break
	var eye := glare + side * LOOK_FROM
	var dir := (glare - eye).normalized()
	var cmd := PlayerCommand.new()
	SpotGlare.pick(cmd, spotter, session.state.characters, session._figure_of, eye, dir, tuning)
	var bots := session._bots
	var with := bots.spots.under_view(spotter, eye, dir, bots.world, bots.pings, -1.0, cmd.spot_glare_id,
			cmd.spot_glare_at)
	var late_eye := eye + Vector3.UP.cross(side) * LAG_SHIFT
	var late_dir := (glare - late_eye).normalized().rotated(Vector3.UP, deg_to_rad(LAG_DEG))
	var late := bots.spots.under_view(spotter, late_eye, late_dir, bots.world, bots.pings, -1.0, cmd.spot_glare_id,
			cmd.spot_glare_at)
	var without := bots.spots.under_view(spotter, eye, dir, bots.world, bots.pings)
	bot.velocity = Vector3.ZERO
	bot.walking = false
	bot.sprinting = false
	bot.sprint_weight = 0.0
	bot.armament.reload_left = 0.0
	return [with == bot, late == bot, without == bot, glare.distance_to(Lean.eye(bot, tuning.body, tuning.hits))]
