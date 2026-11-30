extends SceneTree
## How much of a figure the night's haze lets show, for the Spotted's night reach (ZS1): a whole PlaySession on Woodland
## at night, the play frozen, the HUD and every other figure hidden. It finds a line of sight across the field clear
## (sight_ray, as the game draws it) from the eye to a bot's chest and feet at every distance in DISTANCES, and stands
## the bot on it at each, square on with its torch off, then lit square on, side-on and back-on; each is drawn with the
## figure and without it, and the probe prints, over the figure's box on screen, the mean and the largest difference in
## brightness (0 to 255) and the share of its pixels that differ by more than SEEN_STEP: what the figure adds to the
## picture. Pictures go to `<folder>/haze_<m>_<off|lit|lit_side|lit_back>.png`. Needs a display, so under xvfb, and
## Forward+ on lavapipe in the cloud:
##   VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 1920x1080x24" \
##       godot --path . -s res://tools/night_haze_probe.gd -- <folder>
## Dev only: tools/ never ships.

const SIZE := Vector2i(1920, 1080)
const DISTANCES: Array[float] = [60.0, 90.0, 100.0, 110.0, 120.0, 125.0, 130.0, 140.0, 160.0]
## The camera's field of view (degrees): the default 87°.
const FOV := 87.0
## A pixel differs when its brightness moves more than this (0 to 255): about what an eye picks out on a dark screen.
const SEEN_STEP := 3.0
const EYE_HEIGHT := 1.6
## The search for a clear line: eyes on a grid this many metres apart over the field, this many directions each.
const GRID := 4.0
const HALF := Vector2(86.0, 58.0)
const TURNS := 32
## The figure's box on screen, half its width (its torch's lens side-on too) and its height over its feet (m).
const BOX := Vector2(0.9, 1.9)
const FRAMES := 4
## The bot's turn from facing the eye (rad) for each draw: torch off square on, then lit square on, side-on, back-on.
const POSES: Array[float] = [0.0, 0.0, PI * 0.5, PI]
const NAMES: Array[String] = ["off", "lit", "lit_side", "lit_back"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := args[0] if not args.is_empty() else "user://night_haze"
	DirAccess.make_dir_recursive_absolute(folder)
	root.size = SIZE
	var session := PlaySession.new()
	session.settings = Settings.new(PlayTuning.new())
	session.map_id = "woodland"
	session.lighting_pick = LightingConfig.NIGHT
	session.match_seed = 3
	session.autopilot = true
	root.add_child(session)
	if session.state == null:
		push_error("night_haze_probe: woodland refused")
		quit(1)
		return
	await process_frame
	session.set_physics_process(false)
	session.set_process(false)
	for child in session.find_children("*", "CanvasLayer", true, false):
		(child as CanvasLayer).visible = false
	var bot: Character = session.state.characters[1]
	for c in session.state.characters:
		c.torch_on = false
	var figure: FigureView = null
	for child in session.find_children("*", "", true, false):
		if child is FigureView:
			if (child as FigureView).character_id == bot.id:
				figure = child
			else:
				(child as Node3D).visible = false
	var terrain := session._map.terrain
	var camera := session._eyes.camera
	camera.fov = FOV
	var line := _clear_line(session._level.query(), terrain)
	if line.is_empty():
		push_error("night_haze_probe: no clear line of %.0f m" % DISTANCES[-1])
		quit(1)
		return
	var eye: Vector3 = line[0]
	var way: Vector3 = line[1]
	print("night_haze_probe: eye %s looking along %s" % [eye, way])
	print("night_haze_probe: metres, torch, mean, most, share over %d" % int(SEEN_STEP))
	for d in DISTANCES:
		var at := _ground(terrain, eye + way * d)
		camera.look_at_from_position(eye, at + Vector3(0.0, 1.2, 0.0))
		for pose: int in POSES.size():
			var lit: bool = pose > 0
			bot.position = at
			bot.yaw = atan2(way.x, way.z) + POSES[pose]
			bot.torch_on = lit and bot.armament.light_in_hand() != null
			var with := await _draw(session, figure, bot, true)
			var without := await _draw(session, figure, bot, false)
			var box := _box(camera, at)
			var m := _difference(with, without, box)
			print("%5.0f  %-9s %6.2f %6.1f %6.3f" % [d, NAMES[pose], m.x, m.y, m.z])
			with.save_png("%s/haze_%d_%s.png" % [folder, int(d), NAMES[pose]])
	quit()


func _draw(session: PlaySession, figure: FigureView, bot: Character, shown: bool) -> Image:
	var lit := bot.torch_on
	bot.torch_on = lit and shown
	for i in FRAMES:
		figure.update(bot, 1.0, 0.0)
		figure.visible = shown
		figure.animate(bot, 1.0, 0.0, session._eyes.camera.global_position)
		if session._torches != null:
			var cast := session.state.characters
			session._torches.update(cast, cast[0], 1.0, session._figure_of, session._eyes.camera)
		await RenderingServer.frame_post_draw
	bot.torch_on = lit
	return root.get_texture().get_image()


func _box(camera: Camera3D, at: Vector3) -> Rect2i:
	var side := camera.global_basis.x * BOX.x
	var a := camera.unproject_position(at - side)
	var b := camera.unproject_position(at + side + Vector3(0.0, BOX.y, 0.0))
	var r := Rect2(a, Vector2.ZERO).expand(b)
	return Rect2i(r.grow(2.0)).intersection(Rect2i(Vector2i.ZERO, SIZE))


## Over `box`: the mean and the largest brightness difference (0 to 255), and the share of pixels past SEEN_STEP.
func _difference(a: Image, b: Image, box: Rect2i) -> Vector3:
	var total := 0.0
	var most := 0.0
	var seen := 0
	var n := 0
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var step := absf(a.get_pixel(x, y).get_luminance() - b.get_pixel(x, y).get_luminance()) * 255.0
			total += step
			most = maxf(most, step)
			seen += 1 if step > SEEN_STEP else 0
			n += 1
	return Vector3(total / maxf(n, 1), most, float(seen) / maxf(n, 1))


## An eye (at EYE_HEIGHT over the ground) and a flat way from it along which a bot's chest and feet are in plain sight
## at every distance in DISTANCES; empty when the field has none.
func _clear_line(q: JoltQuery, terrain: TerrainGrid) -> Array:
	var hit := RayHit.new()
	var x := -HALF.x
	while x <= HALF.x:
		var z := -HALF.y
		while z <= HALF.y:
			var eye := _ground(terrain, Vector3(x, 0.0, z)) + Vector3(0.0, EYE_HEIGHT, 0.0)
			for t in TURNS:
				var way := Vector3(cos(TAU * t / TURNS), 0.0, sin(TAU * t / TURNS))
				if _clear(q, terrain, eye, way, hit):
					return [eye, way]
			z += GRID
		x += GRID
	return []


func _clear(q: JoltQuery, terrain: TerrainGrid, eye: Vector3, way: Vector3, hit: RayHit) -> bool:
	for d in DISTANCES:
		var at := _ground(terrain, eye + way * d)
		if absf(at.x) > HALF.x or absf(at.z) > HALF.y:
			return false
		for up: float in [0.3, 1.2, 1.7]:
			if q.sight_ray(eye, at + Vector3(0.0, up, 0.0), hit):
				return false
	return true


func _ground(terrain: TerrainGrid, p: Vector3) -> Vector3:
	return Vector3(p.x, terrain.height_clamped(p.x, p.z) if terrain != null else 0.0, p.z)
