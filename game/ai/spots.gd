class_name Spots
extends RefCounted
## Spotted (CW1, owner 2026-11-15, after Battlefield's spotting): a tap of the order wheel's key (or letting it go on
## the wheel's middle) marks the enemy under your view for your team. The simulation raises a PING event with value2
## PING_SPOT; BotController.observe hands it here. The enemy is the one your crosshair is on (ZS1, owner 2026-11-29: "a
## single tap of Z when the crosshair is over a bot enemy" must spot "at all times"): the first hit volume your view
## meets within `crosshair_reach_in` (as far as the view draws, the haze at night), any part of them, with nothing drawn
## in front, by day or night, through a bush too; at night a body the haze has hidden is met only by a lit torch, its
## holder's body or the glare at its lens (lens_point), as far as by day; only smoke thicker than the bots see through,
## a teammate in front or a flash's dazzle hides them. Off every body, the one a ping would mark, a little more
## forgivingly (PingConfig.spot_cone_deg, and past the cover the view meets in front of them), and only one the bots'
## sight rules let you see; framed in the crosshair (spot_dark_cone_deg) the dark hides nobody. Nobody, nothing happens.
## They stay marked PingConfig.spot_time (seconds of match time; spotted again, the time starts over), until they are
## out, or until the round ends; the HUD draws an arrow over their head meanwhile, through walls (HudSpotArrows). While
## they are marked, the spotter's bot teammates within spot_share_radius of them hear where they are now, at once and
## every spot_share_gap after (share): as a teammate's call heard there, so each goes after them or watches them from
## its post as its own play decides (BotBrain); one further off, out, fighting or already seeing someone carries on. The
## book is made once a match and refilled; it allocates nothing.

## Spots placed this match (the serial the next one gets) and the id of the character who placed the last one: the
## sound hears a new one of yours by them (SimAudio.on_spot).
var placed: int = 0
var last_spotter: int = -1
## By character id: until when (s of match time) they are marked (-INF: not), and the team that marked them.
var _until := PackedFloat64Array()
var _by := PackedInt32Array()
## When the marked are next told to the spotters' teammates (s of match time).
var _next_share: float = -INF
var _cfg: PingConfig = null
## under_view's hit volume and level ray, reused.
var _volume: Hitbox.Volume = Hitbox.Volume.new()
var _hit: RayHit = RayHit.new()


## A book for every character in `characters`, with `cfg`'s numbers.
func _init(characters: Array[Character], cfg: PingConfig) -> void:
	_cfg = cfg
	var most := -1
	for c in characters:
		most = maxi(most, c.id)
	_until.resize(most + 1)
	_by.resize(most + 1)
	clear()


## Whether the character `id` is marked at `now` (s of match time).
func is_spotted(id: int, now: float) -> bool:
	return id >= 0 and id < _until.size() and now < _until[id]


## The team that marked the character `id` (-1: nobody, or an id the book doesn't hold).
func spotted_by(id: int) -> int:
	return _by[id] if id >= 0 and id < _by.size() else -1


## How long (s) the character `id` stays marked after `now` (0: not marked).
func time_left(id: int, now: float) -> float:
	return maxf(0.0, _until[id] - now) if is_spotted(id, now) else 0.0


## A new round: nobody marked.
func clear() -> void:
	_until.fill(-INF)
	_by.fill(-1)
	_next_share = -INF


## A PING event `e` with value2 PING_SPOT (Simulation) at `now`: the enemy `under_view` finds (the body first under
## the crosshair, where a teammate hides whoever is behind; else framed in the crosshair, the dark apart; else the
## spot_cone_deg cone with the dark) is marked for the pinger's team and told to their bot teammates near them at once.
## Returns them, or null when nobody is under the view or the pinger is out.
func place(e: GameEvent, now: float, w: BotWorld, pings: Pings) -> Character:
	var spotter := w.character(e.actor)
	if spotter == null or not Elimination.is_in_play(spotter) or e.value == Pings.ON_MAP:
		return null
	var enemy := under_view(spotter, e.position, e.direction, w, pings, e.frame_deg)
	if enemy == null or enemy.id >= _until.size():
		return null
	_until[enemy.id] = now + _cfg.spot_time
	_by[enemy.id] = spotter.team
	placed += 1
	last_spotter = spotter.id
	share(w, enemy, spotter.team, _cfg.spot_share_radius)
	return enemy


## Who a Spotted by `spotter` looking along `dir` (unit) from `eye` marks (null: nobody). First whoever the crosshair is
## on (_first_under): an enemy is marked, a teammate there hides whoever is behind them. Else, as far as a Spotted
## reaches (`reach_in`), not only to what the view meets (owner, 2026-11-20: one tap should spot), the one a ping would
## mark (Pings.enemy_under_view): a view on the crate they peek over, or the trunk beside them, still marks them, by the
## bots' sight rules. Framed in the crosshair (frame_cone_deg, ZS1: `drawn_deg` the crosshair's reach as the player's
## screen drew it, -1 not given) the night's dark hides nobody; out to spot_cone_deg it does, as the bots' night sight
## has it.
func under_view(spotter: Character, eye: Vector3, dir: Vector3, w: BotWorld, pings: Pings,
		drawn_deg: float = -1.0) -> Character:
	var first := _first_under(spotter, eye, dir, w)
	if first != null:
		return first if first.team != spotter.team else null
	var frame := frame_cone_deg(spotter, drawn_deg)
	var framed := pings.enemy_under_view(spotter, eye, dir, reach_in(w), frame, w, false)
	if framed != null:
		return framed
	return pings.enemy_under_view(spotter, eye, dir, reach_in(w), _cfg.spot_cone_deg, w)


## How far off the view (degrees) the crosshair frames someone at night: `drawn_deg`, its reach as the player's screen
## drew it (PlayerCommand.spot_frame_deg), or framed_deg when none was given; at least dark_floor_deg (with the sight
## up no crosshair shows, and a dot or a small cross is a fine mark), at most spot_cone_deg (PingConfig).
func frame_cone_deg(spotter: Character, drawn_deg: float = -1.0) -> float:
	var frame := drawn_deg if drawn_deg >= 0.0 else framed_deg(spotter)
	var floor_deg := dark_floor_deg(spotter)
	return clampf(frame, floor_deg, maxf(_cfg.spot_cone_deg, floor_deg))


## The least the crosshair frames at night (degrees): spot_dark_cone_deg as the screen shows it, so through a
## magnifying optic, the sight up (aim_raise past Accuracy.CROSSHAIR_HIDDEN_RAISE), it narrows with the zoom (the
## glass magnifies about its middle: at 6x the same 1 degree on screen is a sixth of it in the world).
func dark_floor_deg(spotter: Character) -> float:
	var zoom := spotter.armament.zoom_now() if spotter.aim_raise >= Accuracy.CROSSHAIR_HIDDEN_RAISE else 1.0
	if zoom <= 1.0:
		return _cfg.spot_dark_cone_deg
	return rad_to_deg(atan(tan(deg_to_rad(_cfg.spot_dark_cone_deg)) / zoom))


## The crosshair's reach worked out from the simulation alone (degrees), for a Spotted that carries none (a bot, a test,
## a probe): the default dynamic cross, its gap (Accuracy.crosshair_spread, as the HUD draws it while the sight is down)
## and its arms (spot_dark_arm_deg); with the sight up or holstered none shows, only dark_floor_deg; clamped as
## frame_cone_deg.
func framed_deg(spotter: Character) -> float:
	var floor_deg := dark_floor_deg(spotter)
	if spotter.aim_raise >= Accuracy.CROSSHAIR_HIDDEN_RAISE or spotter.armament.holstered:
		return floor_deg
	var gap := rad_to_deg(Accuracy.crosshair_spread(spotter))
	return clampf(gap + _cfg.spot_dark_arm_deg, floor_deg, maxf(_cfg.spot_cone_deg, floor_deg))


## How far a Spotted reaches in `w` (m) beside a body, the frame and the cone: spot_reach, as far as the view draws, or
## spot_night_reach at night, where a quarter of a body still shows through the haze.
func reach_in(w: BotWorld) -> float:
	return _cfg.spot_night_reach if w.night != null else _cfg.spot_reach


## How far the crosshair on a body reaches in `w` (m): spot_reach, or spot_night_crosshair_reach at night, where the
## haze has hidden it.
func crosshair_reach_in(w: BotWorld) -> float:
	return _cfg.spot_night_crosshair_reach if w.night != null else _cfg.spot_reach


## The enemy whose hit volume is the first body under the crosshair (_first_under), else null: a teammate first, or
## nobody. The crosshair rule alone, for the tests; the game asks `under_view`.
func on_crosshair(spotter: Character, eye: Vector3, dir: Vector3, w: BotWorld) -> Character:
	var first := _first_under(spotter, eye, dir, w)
	return first if first != null and first.team != spotter.team else null


## The character in play, either team, whose hit volume (Hitbox, as their figure is drawn: legs, arms and all) is the
## first body `dir` (unit) meets from `eye` within `crosshair_reach_in`, with no level surface in front as sight meets
## it (sight_ray: the props and leaf cards as drawn, through glass) and no more smoke than smoke_see_through; null when
## nobody, or `spotter` is dazzled. The bots' view cone, night sight and counted bush leaves play no part: the ray
## reaching a body is a gap the player sees it through (LF1's misses behind counted leaves the drawn bush shows
## through). A lit torch (Torch.lit) is drawn through the night's haze from any side (TorchBeams' glare skips the fog),
## so its holder is met as far as spot_reach, by their body or by the lens's glare (`_lens_t`), which sits off the body
## when they are turned away. Allocates nothing.
func _first_under(spotter: Character, eye: Vector3, dir: Vector3, w: BotWorld) -> Character:
	if spotter.dazzle_left > 0.0:
		return null
	var first: Character = null
	var first_t := INF
	var far := crosshair_reach_in(w)
	for c in w.characters:
		if c == spotter or not Elimination.is_in_play(c):
			continue
		var lit := Torch.lit(c)
		var reach := minf(_cfg.spot_reach if lit else far, first_t)
		if lit:
			var lens_t := _lens_t(c, eye, dir, reach, w.tuning)
			if lens_t < first_t:
				first_t = lens_t
				first = c
				reach = lens_t
		if not Hitbox.may_touch(c, eye, dir, reach, w.tuning.hits):
			continue
		Hitbox.build_volume(c, w.tuning.hits, _volume)
		var t := Hitbox.ray_character(eye, dir, reach, _volume)
		if t < first_t:
			first_t = t
			first = c
	if first == null:
		return null
	var at := eye + dir * first_t
	if w.query.sight_ray(eye, at, _hit):
		return null
	return first if BotSenses.smoke_clear(w, eye, at) else null


## Where along `dir` (unit) from `eye`, within `reach`, the view meets the glare of `c`'s lit torch, else INF: a ball of
## PingConfig.spot_lens_radius at its lens (lens_point).
func _lens_t(c: Character, eye: Vector3, dir: Vector3, reach: float, tuning: SimTuning) -> float:
	var to := lens_point(c, tuning) - eye
	var along := to.dot(dir)
	var off_sq := to.length_squared() - along * along
	var r_sq := _cfg.spot_lens_radius * _cfg.spot_lens_radius
	if along <= 0.0 or off_sq > r_sq:
		return INF
	var t := along - sqrt(r_sq - off_sq)
	return t if t <= reach else INF


## Where `c`'s torch lens is drawn, worked out in the simulation (PingConfig.spot_lens_*): from their leaned eye, the
## arm's pivot for the replica in hand's class (a rifle's, a sniper's or a pistol's), moved by their crouch, the lens
## swung up on the arm by their pitch, rolled with the upper body by their lean, all turned by their yaw. No allocation.
static func lens_point(c: Character, tuning: SimTuning) -> Vector3:
	var cfg := tuning.pings
	var r := c.armament.replica()
	var kind := r.site_class if r != null else &"rifle"
	var pivot := cfg.spot_lens_rifle_pivot
	var arm := cfg.spot_lens_rifle_arm
	if kind == &"pistol":
		pivot = cfg.spot_lens_pistol_pivot
		arm = cfg.spot_lens_pistol_arm
	elif kind == &"sniper":
		pivot = cfg.spot_lens_sniper_pivot
		arm = cfg.spot_lens_sniper_arm
	var low := cfg.spot_lens_crouch * c.crouch_amount
	var swing := c.pitch * arm.z + arm.y + low.w
	var forward := pivot.x + low.x + arm.x * cos(swing)
	var right := pivot.y + low.y
	var up := pivot.z + low.z + arm.x * sin(swing)
	var roll := -c.lean * (cfg.spot_lens_lean.x if c.lean >= 0.0 else cfg.spot_lens_lean.y)
	var rolled_right := right * cos(roll) - up * sin(roll)
	var rolled_up := right * sin(roll) + up * cos(roll)
	var ahead := Vector3(-sin(c.yaw), 0.0, -cos(c.yaw))
	var side := Vector3(cos(c.yaw), 0.0, -sin(c.yaw))
	return Lean.eye(c, tuning.body, tuning.hits) + ahead * forward + side * rolled_right + Vector3.UP * rolled_up


## Before the bots think: a marked enemy who is out is marked no longer, and every spot_share_gap each one still marked
## is told again where they are now.
func step(w: BotWorld) -> void:
	var tell := w.time >= _next_share
	if tell:
		_next_share = w.time + _cfg.spot_share_gap
	for c in w.characters:
		if not is_spotted(c.id, w.time):
			continue
		if not Elimination.is_in_play(c):
			_until[c.id] = -INF
			_by[c.id] = -1
		elif tell and w.live:
			share(w, c, _by[c.id], _cfg.spot_share_radius)


## `enemy`'s position now, told to `team`'s bots in play within `radius` m of them (flat) that are neither fighting
## nor seeing someone: their last-known spot, as a teammate's call heard there (BotRadio.tell's), a threat. A bot
## that saw someone itself within BotConfig.hearing_contact_time keeps its own news (as BotRadio.tell leaves it): the
## enemy it just ducked from matters more than one spotted elsewhere.
static func share(w: BotWorld, enemy: Character, team: int, radius: float) -> void:
	var reach_sq := radius * radius
	var at := enemy.position
	for m in w.bots:
		if m.character.team != team or m.target_visible or m.mode == Bot.Mode.FIGHT \
				or not Elimination.is_in_play(m.character):
			continue
		var p := m.character.position
		if Vector2(at.x - p.x, at.z - p.z).length_squared() > reach_sq:
			continue
		if m.has_last_known and m.target_id != enemy.id and w.time - m.last_seen_at() < w.cfg.hearing_contact_time:
			continue
		m.last_known = at
		m.has_last_known = true
		m.heard_at = w.time
		m.last_threat_at = w.time
