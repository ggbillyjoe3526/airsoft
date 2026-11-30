extends SceneTree
## Where the figures draw a lit torch's lens against where the Spotted puts it (ZS1: Spots.lens_point, the
## PingConfig.spot_lens_* cells): a whole PlaySession on Woodland at night, the play frozen, one bot posed in turn in
## each stance of STANCES (pitch, crouch, lean, the replica slot) and its figure animated to rest; it prints, for each,
## the drawn lens (FigureView.lens_position) from the leaned eye in the holder's frame (forward, right, up, m) and how
## far the simulation's lens sits from it. The cells are fitted from these figures; test_zs1.gd keeps the table.
## Headless:
##   godot --headless --path . -s res://tools/torch_lens_probe.gd
## Dev only: tools/ never ships.

## pitch (rad), crouch (0..1), lean (-1..1), replica slot (0 the long replica, 1 the pistol).
const STANCES: Array = [
	[0.0, 0.0, 0.0, 0], [0.0, 1.0, 0.0, 0], [0.0, 0.0, 1.0, 0], [0.0, 0.0, -1.0, 0], [0.4, 0.0, 0.0, 0],
	[-0.4, 0.0, 0.0, 0], [0.4, 1.0, 0.0, 0], [-0.4, 1.0, 0.0, 0], [0.4, 0.0, 1.0, 0], [0.0, 0.0, 0.0, 1],
	[0.4, 0.0, 0.0, 1], [0.0, 1.0, 0.0, 1],
]
const YAW := 0.7
## Frames each stance is animated for, so the figure's blends settle.
const SETTLE := 30


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(640, 360)
	var session := PlaySession.new()
	session.settings = Settings.new(PlayTuning.new())
	session.map_id = "woodland"
	session.lighting_pick = LightingConfig.NIGHT
	session.match_seed = 3
	session.autopilot = true
	root.add_child(session)
	if session.state == null:
		push_error("torch_lens_probe: woodland refused")
		quit(1)
		return
	await process_frame
	session.set_physics_process(false)
	session.set_process(false)
	var tuning: SimTuning = session._tuning
	var eye := session._eyes.camera.global_position
	var bot: Character = session.state.characters[1]
	var figure: FigureView = session._figure_of[bot.id]
	var most := 0.0
	print("torch_lens_probe: pitch crouch lean slot | drawn forward right up | off (m)")
	for s: Array in STANCES:
		bot.yaw = YAW
		bot.prev_yaw = YAW
		bot.pitch = s[0]
		bot.prev_pitch = s[0]
		bot.crouch_amount = s[1]
		bot.prev_crouch_amount = s[1]
		bot.lean = s[2]
		bot.armament.active = s[3]
		bot.torch_on = bot.armament.light_in_hand() != null
		for i in SETTLE:
			figure.update(bot, 1.0, 0.1)
			figure.animate(bot, 1.0, 0.1, eye)
			await process_frame
		var slot := bot.armament.active
		if not (figure.muzzle_shown(slot) and figure.has_lens(slot)):
			print("%s: no lens drawn" % [s])
			continue
		var drawn := figure.lens_position(slot)
		var rel := drawn - Lean.eye(bot, tuning.body, tuning.hits)
		var ahead := Vector3(-sin(bot.yaw), 0.0, -cos(bot.yaw))
		var side := Vector3(cos(bot.yaw), 0.0, -sin(bot.yaw))
		var off := drawn.distance_to(Spots.lens_point(bot, tuning))
		most = maxf(most, off)
		print("%5.2f %4.1f %4.1f %d | %6.3f %6.3f %6.3f | %.3f" % [s[0], s[1], s[2], s[3], rel.dot(ahead),
				rel.dot(side), rel.y, off])
	print("torch_lens_probe: most off %.3f m" % most)
	quit()
