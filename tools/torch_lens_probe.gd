extends SceneTree
## Where the figures draw a lit torch's lens against where the Spotted puts it (ZS1: Spots.lens_point, the
## PingConfig.spot_lens_* cells): a whole PlaySession on Woodland at night for each seed of SEEDS at DIFFICULTY, the
## play frozen; each replica the bots carry (both slots, once each) is posed in turn in each stance of STANCES (pitch,
## crouch, lean) and its figure animated to rest. It prints, for each, the drawn lens (FigureView.lens_position) from
## the leaned eye in the holder's frame (forward, right, up, m), how far the figure raised its replica at the ground or
## a wall (FB5, which the simulation leaves out) and how far the simulation's lens sits from the drawn one; then, per
## replica, the most off over the stances drawn unraised. The cells are fitted from these figures; test_zs1.gd keeps
## the table. Headless:
##   godot --headless --path . -s res://tools/torch_lens_probe.gd
## Dev only: tools/ never ships.

## The seeds and level whose bots, between them, carry every replica a bot takes into the dark.
const SEEDS: Array[int] = [11, 12, 13, 14, 15]
const DIFFICULTY := &"hard"
## pitch (rad), crouch (0..1), lean (-1..1).
const STANCES: Array = [
	[0.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.4, 0.0, 0.0], [-0.4, 0.0, 0.0], [0.8, 0.0, 0.0], [-0.8, 0.0, 0.0],
	[0.0, 0.0, 1.0], [0.0, 0.0, -1.0], [0.4, 0.0, 1.0], [-0.4, 0.0, -1.0], [0.4, 1.0, 0.0], [-0.4, 1.0, 0.0],
	[0.8, 1.0, 0.0], [-0.8, 1.0, 0.0], [0.0, 1.0, 1.0], [0.0, 1.0, -1.0],
]
const YAW := 0.7
## Frames each stance is animated for, so the figure's blends settle.
const SETTLE := 30
## A raise past this counts as raised (0..1).
const RAISED := 0.02


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(640, 360)
	var most := {}
	var raised := {}
	print("torch_lens_probe: replica class pitch crouch lean | drawn forward right up | raised | off (m)")
	for match_seed: int in SEEDS:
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
			quit(1)
			return
		await process_frame
		session.set_physics_process(false)
		session.set_process(false)
		for bot: Character in session.state.characters:
			var figure: FigureView = session._figure_of.get(bot.id)
			if bot.id == session.state.characters[0].id or figure == null:
				continue
			for slot: int in bot.armament.replicas.size():
				bot.armament.active = slot
				var r := bot.armament.replica()
				if r == null or most.has(r.id) or bot.armament.light_in_hand() == null:
					continue
				most[r.id] = 0.0
				raised[r.id] = 0
				for s: Array in STANCES:
					var row := await _measure(session, bot, figure, s)
					if row.is_empty():
						print("%s %s: no lens drawn" % [r.id, s])
						continue
					var up: float = row[4]
					if up > RAISED:
						raised[r.id] += 1
					else:
						most[r.id] = maxf(most[r.id], row[3])
					print("%-7s %-6s %5.2f %4.1f %4.1f | %6.3f %6.3f %6.3f | %.2f | %.3f" % [r.id, r.site_class, s[0],
							s[1], s[2], row[0], row[1], row[2], up, row[3]])
		root.remove_child(session)
		session.free()
		await process_frame
	for id: StringName in most:
		print("torch_lens_probe: %-7s most off %.3f m unraised, %d stances raised" % [id, most[id], raised[id]])
	quit()


## `bot` posed in `s` and settled: the drawn lens from its leaned eye (forward, right, up), how far the simulation's
## lens is from it, and the figure's raise; empty when no lens is drawn.
func _measure(session: PlaySession, bot: Character, figure: FigureView, s: Array) -> Array:
	var tuning: SimTuning = session._tuning
	var eye := session._eyes.camera.global_position
	bot.yaw = YAW
	bot.prev_yaw = YAW
	bot.pitch = s[0]
	bot.prev_pitch = s[0]
	bot.crouch_amount = s[1]
	bot.prev_crouch_amount = s[1]
	bot.lean = s[2]
	bot.prev_lean = s[2]
	bot.torch_on = true
	for i in SETTLE:
		figure.update(bot, 1.0, 0.1)
		figure.animate(bot, 1.0, 0.1, eye)
		await process_frame
	var slot := bot.armament.active
	if not (figure.muzzle_shown(slot) and figure.has_lens(slot)):
		return []
	var drawn := figure.lens_position(slot)
	var rel := drawn - Lean.eye(bot, tuning.body, tuning.hits)
	var ahead := Vector3(-sin(bot.yaw), 0.0, -cos(bot.yaw))
	var side := Vector3(cos(bot.yaw), 0.0, -sin(bot.yaw))
	return [rel.dot(ahead), rel.dot(side), rel.y, drawn.distance_to(Spots.lens_point(bot, tuning)),
			figure._pose.raise]
