extends SceneTree
## Spotted against the crosshair (ZS1; dev only, never exported). Bot matches on every field, by day and at night where
## the field offers it, in each mode it plays; twice a second every character on team 0 in play stands in for the
## player and looks straight at points up each enemy in play within PingConfig.spot_reach (knee, hip, chest, head, and a
## hand's width either side of the chest). A line counts where the first thing it meets is that enemy's hit volume,
## with no level surface (as sight meets it: WorldQuery.sight_ray, the drawn props and leaf cards) in front: the
## crosshair is on them. Each such look asks Spotted (Spots.under_view) who it marks, and counts the misses by cause.
## Lines through more bush or smoke than a bot sees through are counted apart (hidden: the player may see leaves or
## smoke there). Near misses too: a look NEAR_MISS m beside the chest (either side) or the head, meeting no body, at an
## enemy whose chest is in a clear line from the eyes (no wall, no more bush or smoke than a bot sees through, the dark
## apart): framed in the crosshair's gap. At night, for an enemy past the bots' night sight (range_between), looks
## DARK_OFF_DEG off their chest across the view, meeting no body: the share marked inside the crosshair's frame
## (Spots.framed_deg, wider while the bot standing in for the player moves) and past it (they should be, and not).
## "Seen" here is the game's own sight test, not a picture of the screen.
## Measured, never asserted.
##   godot --headless --path . -s res://tools/crosshair_spot_probe.gd -- [seconds a match] [maps, comma separated]

const SECONDS := 70.0
const SEED := 5
const MAPS: Array[String] = ["depot", "woodland", "subway"]
## Up a body as shares of its hit top, and across it (m) at the chest.
const PARTS: Array[float] = [0.28, 0.5, 0.7, 0.93]
const ACROSS: Array[float] = [-0.12, 0.12]
const EVERY_TICKS := 30
## Beside the chest and the head (m, across the body): off a standing body's hit volume (about 0.25 m a side).
const NEAR_MISS: Array[float] = [-0.45, 0.45]
const NEAR_HEAD := 0.35
const DARK_OFF_DEG: Array[float] = [0.5, 1.5, 3.0]
## A spotter whose spread_scale is over this counts as moving.
const MOVING_SCALE := 1.2

var _hit := RayHit.new()
var _volume := Hitbox.Volume.new()
var _tally: Dictionary[String, int] = {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var seconds := args[0].to_float() if args.size() > 0 else SECONDS
	var maps: Array[String] = MAPS
	if args.size() > 1:
		maps.assign(args[1].split(","))
	for map_id in maps:
		var runner := MatchRunner.new(root, map_id)
		await physics_frame
		var lights: Array[bool] = [runner.night]
		if runner.map.offers_choice():
			lights = [false, true]
		var modes: Array[RoundState.Mode] = [RoundState.Mode.ELIMINATION]
		if runner.map.has_pole:
			modes.append(RoundState.Mode.ATTACK_DEFEND)
		if runner.map.has_bomb_sites:
			modes.append(RoundState.Mode.PLANT_THE_BOMB)
		for night in lights:
			for mode in modes:
				_tally.clear()
				runner.night = night
				runner.mode = mode
				runner.each_tick = _look
				runner.play(SEED, seconds)
				_report("%s %s %s" % [map_id, "night" if night else "day", RoundState.Mode.keys()[mode]])
		runner.free_level()
		await physics_frame
	quit()


func _look(state: GameState, bots: BotController) -> void:
	if state.tick % EVERY_TICKS != 0:
		return
	var w := bots.world
	var tuning := w.tuning
	var reach := tuning.pings.spot_reach
	for s in state.characters:
		if s.team != 0 or not Elimination.is_in_play(s) or s.dazzle_left > 0.0:
			continue
		var eye := Lean.eye(s, tuning.body, tuning.hits)
		for e in state.characters:
			if e.team == s.team or not Elimination.is_in_play(e):
				continue
			if Vector2(e.position.x - s.position.x, e.position.z - s.position.z).length() > reach:
				continue
			for i in PARTS.size() + ACROSS.size():
				var p := BotSenses.body_point(e, tuning.hits, PARTS[i] if i < PARTS.size() else 0.7)
				if i >= PARTS.size():
					var side := Vector3(cos(e.yaw), 0.0, -sin(e.yaw))
					p += side * ACROSS[i - PARTS.size()]
				_line(s, e, eye, p, state, bots)
			_near(s, e, eye, state, bots)


func _near(s: Character, e: Character, eye: Vector3, state: GameState, bots: BotController) -> void:
	var w := bots.world
	var chest := BotSenses.body_point(e, w.tuning.hits, w.cfg.aim_height_fraction)
	var flat := Vector2(e.position.x - s.position.x, e.position.z - s.position.z).length()
	if w.query.sight_ray(eye, chest, _hit) or not BotSenses.smoke_clear(w, eye, chest) \
			or (flat > w.cfg.close_awareness and not BotSenses.leaves_clear(w, eye, chest)):
		return
	var side := Vector3(cos(e.yaw), 0.0, -sin(e.yaw))
	var head := BotSenses.body_point(e, w.tuning.hits, w.cfg.head_height_fraction)
	for i in NEAR_MISS.size() + 1:
		var p := chest + side * NEAR_MISS[i] if i < NEAR_MISS.size() else head + side * NEAR_HEAD
		var dir := (p - eye).normalized()
		var on_body := false
		for c in state.characters:
			if c == s or not Elimination.is_in_play(c):
				continue
			Hitbox.build_volume(c, w.tuning.hits, _volume)
			if Hitbox.ray_character(eye, dir, w.tuning.pings.spot_reach, _volume) < INF:
				on_body = true
				break
		if on_body:
			continue
		_count("near")
		var yaw := s.yaw
		var pitch := s.pitch
		s.yaw = atan2(-dir.x, -dir.z)
		s.pitch = asin(clampf(dir.y, -1.0, 1.0))
		var got := bots.spots.under_view(s, eye, dir, w, bots.pings)
		s.yaw = yaw
		s.pitch = pitch
		if got == null:
			_count("near miss: nobody (%s)" % ("dark" if not BotSenses.made_out(flat, s, e, w) else "lit"))
		elif got != e:
			_count("near miss: another enemy marked")
	if w.night == null or BotSenses.made_out(flat, s, e, w):
		return
	var to_chest := (chest - eye).normalized()
	for deg in DARK_OFF_DEG:
		for sign: float in [-1.0, 1.0]:
			var dir := to_chest.rotated(Vector3.UP, deg_to_rad(deg) * sign)
			if _any_body(s, eye, dir, state, w):
				continue
			var where := "inside" if deg < bots.spots.framed_deg(s) else "outside"
			var moving := "moving" if s.spread_scale > MOVING_SCALE else "still"
			var key := "dark %s %s" % [where, moving]
			_count(key)
			if _marks(s, eye, dir, bots) == e:
				_count(key + " marked")


func _any_body(s: Character, eye: Vector3, dir: Vector3, state: GameState, w: BotWorld) -> bool:
	for c in state.characters:
		if c == s or not Elimination.is_in_play(c):
			continue
		Hitbox.build_volume(c, w.tuning.hits, _volume)
		if Hitbox.ray_character(eye, dir, w.tuning.pings.spot_reach, _volume) < INF:
			return true
	return false


func _marks(s: Character, eye: Vector3, dir: Vector3, bots: BotController) -> Character:
	var yaw := s.yaw
	var pitch := s.pitch
	s.yaw = atan2(-dir.x, -dir.z)
	s.pitch = asin(clampf(dir.y, -1.0, 1.0))
	var got := bots.spots.under_view(s, eye, dir, bots.world, bots.pings)
	s.yaw = yaw
	s.pitch = pitch
	return got


func _line(s: Character, e: Character, eye: Vector3, p: Vector3, state: GameState, bots: BotController) -> void:
	var w := bots.world
	var to := p - eye
	var dist := to.length()
	if dist < 0.5:
		return
	var dir := to / dist
	var first: Character = null
	var first_t := INF
	for c in state.characters:
		if c == s or not Elimination.is_in_play(c):
			continue
		Hitbox.build_volume(c, w.tuning.hits, _volume)
		var t := Hitbox.ray_character(eye, dir, dist + 1.0, _volume)
		if t < first_t:
			first_t = t
			first = c
	if first != e:
		return
	var at := eye + dir * first_t
	if w.query.sight_ray(eye, at, _hit):
		return
	var flat := Vector2(e.position.x - s.position.x, e.position.z - s.position.z).length()
	var leafy := flat > w.cfg.close_awareness and not BotSenses.leaves_clear(w, eye, at)
	var smoky := not BotSenses.smoke_clear(w, eye, at)
	var kind := "hidden" if leafy or smoky else "seen"
	_count(kind)
	var yaw := s.yaw
	var pitch := s.pitch
	s.yaw = atan2(-dir.x, -dir.z)
	s.pitch = asin(clampf(dir.y, -1.0, 1.0))
	var got := bots.spots.under_view(s, eye, dir, w, bots.pings)
	var cause := ""
	if got != e:
		if got != null:
			cause = "another enemy marked"
		elif not BotSenses.made_out(flat, s, e, w):
			cause = "dark (bots' night sight)"
		elif BotSenses.visible_part(s, e, w, w.tuning.pings.spot_reach) == 0.0:
			cause = "chest and head hidden"
		else:
			cause = "off the chest and head"
	s.yaw = yaw
	s.pitch = pitch
	if cause != "":
		_count("%s miss: %s" % [kind, cause])


func _count(key: String) -> void:
	_tally[key] = _tally.get(key, 0) + 1


func _report(title: String) -> void:
	var seen: int = _tally.get("seen", 0)
	var hidden: int = _tally.get("hidden", 0)
	var missed := 0
	for key in _tally:
		if key.begins_with("seen miss"):
			missed += _tally[key]
	var near: int = _tally.get("near", 0)
	var near_missed := 0
	for key in _tally:
		if key.begins_with("near miss"):
			near_missed += _tally[key]
	print("%s: %d looks on a body in plain view, %d missed (%.1f %%); %d through bush or smoke; %d near misses beside"
			% [title, seen, missed, 100.0 * missed / maxf(1.0, seen), hidden, near]
			+ " a body in view, %d marked nobody or another (%.1f %%)" % [near_missed,
			100.0 * near_missed / maxf(1.0, near)])
	for where: String in ["inside", "outside"]:
		for moving: String in ["still", "moving"]:
			var key := "dark %s %s" % [where, moving]
			var n: int = _tally.get(key, 0)
			if n > 0:
				print("    in the dark past night sight, %s the frame, spotter %s: %d looks, %.1f %% marked" % [where,
						moving, n, 100.0 * _tally.get(key + " marked", 0) / n])
	var keys := _tally.keys()
	keys.sort()
	for key: String in keys:
		if key.contains("miss") and not key.begins_with("dark"):
			print("    %s: %d" % [key, _tally[key]])
