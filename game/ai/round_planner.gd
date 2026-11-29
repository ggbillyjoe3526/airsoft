class_name RoundPlanner
## Each round's plan per team (the browser game's ai/roundPlanner.ts and teamPlan.ts): where each team starts and which
## way its enemy is, the team plan (split over the lanes, a pair on one, or all stacked on one) and the lane each bot
## walks, bots on a shared lane setting off a moment apart; in Attack / Defend the attackers walk theirs to the middle
## (then make for the pole) and the defenders only to their first or second point, where they hold. Between plans it
## answers where a bot stands (ahead of its team?) and picks hunt spots from the team's memory. Its own seeded stream,
## apart from each bot's. Route variety (RV1) on two streams of their own: each team's tempo, each bot's lane shift,
## and the rolls for crossing lanes mid-round.

enum Plan { SPLIT, PAIR, STACK }
## A team's pace this round (RV1): quick, steady or slow pauses at lane points.
enum Tempo { QUICK, STEADY, SLOW }

## Per team: this round's plan, the middle of its spawns, the way its enemy is (yaw), and the unit way there (x, z).
var plans: Array[Plan] = [Plan.SPLIT, Plan.SPLIT]
## Per team: this round's tempo and the scale it puts on its bots' pauses.
var tempos: Array[Tempo] = [Tempo.STEADY, Tempo.STEADY]
var paces: PackedFloat64Array = PackedFloat64Array([1.0, 1.0])
var spawn_centre: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var enemy_yaw: PackedFloat64Array = PackedFloat64Array([0.0, 0.0])
var attack_dir: Array[Vector2] = [Vector2.RIGHT, Vector2.LEFT]
## Attack / Defend on a map with two poles (AB1): the one the attacking bots go for this round once their lanes are
## swept (BotFlag.in_play), drawn each round; 0 with one pole.
var attack_flag: int = 0
## The field's walkable extent (x, z) and the height over every floor, for drawing hunt spots.
var bounds_lo: Vector2 = Vector2.ZERO
var bounds_hi: Vector2 = Vector2.ZERO
var top_y: float = 0.0

var _rng: RandomNumberGenerator = null
## Route variety's streams (Seeds.variety_seed, Seeds.crossing_seed): each round's tempos, lane shifts and pushed
## defender; and the rolls for crossing lanes mid-round, apart so that how a round played never moves the next one's.
var _variety: RandomNumberGenerator = null
var _crossing: RandomNumberGenerator = null
## Scratch for dealing lanes (reused each round).
var _order: PackedInt32Array = PackedInt32Array()
var _members: Array[Bot] = []
var _dealt: PackedInt32Array = PackedInt32Array()


func _init(match_seed: int) -> void:
	_rng = Seeds.stream(Seeds.plan_seed(match_seed))
	_variety = Seeds.stream(Seeds.variety_seed(match_seed))
	_crossing = Seeds.stream(Seeds.crossing_seed(match_seed))


## A fresh round for every bot: per team a plan and a tempo, the lanes dealt in a random order, bots sharing a lane
## setting off lane_follow_delay apart (scaled by the tempo), each bot that walks its lane on a shift of its own; on a
## map with two poles, the one the attackers go for. Call after the round's respawn (spawns and ends are this round's).
func plan(w: BotWorld) -> void:
	_measure_ends(w.characters)
	var cfg := w.cfg
	var lane_count := w.lanes.size()
	var flag := RoundState.has_sides(w.mode) and w.attackers >= 0
	attack_flag = _rng.randi_range(0, w.flags.size() - 1) if flag and w.flags.size() > 1 else 0
	for team in 2:
		_members.clear()
		for b in w.bots:
			if b.character.team == team:
				_members.append(b)
		var defending := flag and team != w.attackers
		var attacking := flag and team == w.attackers
		var p := _pick_plan(cfg)
		# Three bots holding one lane point would stand in a heap.
		if defending and p == Plan.STACK:
			p = Plan.PAIR
		# With fewer than three bots (the player makes up the team) a pair would be a stack: split instead.
		if p == Plan.PAIR and _members.size() < 3:
			p = Plan.SPLIT
		plans[team] = p
		tempos[team] = _pick_tempo(cfg)
		paces[team] = _tempo_pace(tempos[team], cfg)
		_shuffle_lanes(lane_count)
		_dealt.resize(_members.size())
		for i in _members.size():
			var lane := -1
			if lane_count > 0:
				var slot := 0 if p == Plan.STACK else ((0 if i < 2 else i - 1) if p == Plan.PAIR else i)
				lane = _order[slot % lane_count]
			_dealt[i] = lane
		# Not on defence: defenders hold the points they were dealt.
		if not defending:
			_take_own_lanes(w.lanes)
		# Drawn for both teams every round, so one team's role never moves the other's draws.
		var pusher := _variety.randi_range(0, maxi(0, _members.size() - 1))
		if _variety.randf() >= cfg.defend_push_chance or not defending:
			pusher = -1
		pusher = _pushed_member(pusher)
		for i in _members.size():
			var b := _members[i]
			var lane := _dealt[i]
			var ahead := 0
			for k in i:
				if _dealt[k] == lane:
					ahead += 1
			var hold := 0.0
			for k in ahead:
				hold += b.pick(cfg.lane_follow_delay)
			hold *= paces[team]
			var points := w.lanes[lane].size() if lane >= 0 else 0
			if points > 0 and defending:
				# The first on a lane, or anyone sharing one with team play, holds its second point (a defender alone on
				# its lane only sometimes, defend_forward_chance); the others hold the first.
				var shared := _dealt.count(lane) > 1
				var forward := ahead == 0 and (shared or _rng.randf() < cfg.defend_forward_chance)
				points = mini(points, defend_points(b.style.post, forward or (shared and b.skill.team_play)))
				if i == pusher:
					points = _pushed_post(w.lanes[lane], team, b.character.end, points, cfg)
			elif points > 0:
				points = walk_points(b, lane, w)
			# Drawn for every bot, defender or not, so one team's roles never move the other's draws.
			var shift := _variety.randf_range(-1.0, 1.0) * cfg.lane_shift
			b.reset(lane, points, hold, cfg)
			b.pace = paces[team]
			# Defenders and anchors hold authored posts: they walk their lanes as drawn.
			if not defending and not (b.style.holds and w.mode == RoundState.Mode.ELIMINATION):
				b.lane_shift = shift


## A bot back in the round mid-way (RS1, Respawns): a fresh life (Bot.reset) on the lane passing nearest where it came
## back (a Plant The Bomb defender where they spread, BotPlant.spreads: the lane fewest of its team hold,
## _emptiest_lane), walked on from the point ahead
## of it there (BotMovement.resume_point) as its team's plan walks a lane:
## defending, to its first or, with defend_forward_chance, second point, where it holds; otherwise as walk_points says.
## It sets off at once at its team's pace. Its draws are its own (Bot.rng), so a respawn never moves the plan's streams.
func rejoin(b: Bot, w: BotWorld) -> void:
	var c := b.character
	var lane := nearest_lane(c.position, w.lanes)
	if BotPlant.spreads(w) and w.attackers >= 0 and c.team != w.attackers:
		lane = _emptiest_lane(b, w, lane)
	var points := 0
	if lane >= 0:
		var defending := RoundState.has_sides(w.mode) and w.attackers >= 0 and c.team != w.attackers
		if defending:
			var forward := b.rng.randf() < w.cfg.defend_forward_chance
			points = mini(w.lanes[lane].size(), defend_points(b.style.post, forward))
		else:
			points = walk_points(b, lane, w)
	# A Plant The Bomb defender dealt a site of its own to guard (BotPlant._post_defenders, once a round) guards it again
	# on coming back, or the open site would stand unguarded once its guards' first lives were gone (BP11).
	var guard := b.site_guard
	b.reset(lane, points, 0.0, w.cfg)
	b.site_guard = guard
	b.pace = paces[c.team] if c.team >= 0 and c.team < paces.size() else 1.0
	if lane >= 0 and points > 0:
		b.lane_index = 0 if b.lane_dir > 0 else w.lanes[lane].size() - 1
		b.lane_index = BotMovement.resume_point(b, w) - b.lane_dir


## The points a defender walks to its post (PS1, bots.md › Defends): the second (forward) one when the plan's draw says
## so (`forward`), the first when not; one that defends deep always the first. One that defends forward holds what the
## plan deals it: it is the round's pushed post it takes first (_pushed_member). Holding the second point every round
## as well left the attackers 40 % of Plant The Bomb on Depot (main 51 %).
static func defend_points(post: BotsFile.Post, forward: bool) -> int:
	if post == BotsFile.Post.DEEP:
		return 1
	return 2 if forward else 1


## The team member (index in _members) who holds the round's pushed post, from `drawn` (the variety stream's pick, -1
## for none): a personality that defends forward takes it first (the first such from `drawn` on, round the team), and
## one that defends deep never does (the next that doesn't, or none). The same draws whoever takes it.
func _pushed_member(drawn: int) -> int:
	if drawn < 0:
		return -1
	var n := _members.size()
	var fallback := -1
	for k in n:
		var i := (drawn + k) % n
		var post := _members[i].style.post
		if post == BotsFile.Post.FORWARD:
			return i
		if fallback < 0 and post != BotsFile.Post.DEEP:
			fallback = i
	return fallback


## The lane (index) fewest of `b`'s team in play hold, `near` (the one passing nearest it) on a tie, -1 with no lanes
## (SB1): a Plant The Bomb defender coming back takes it where they spread (Subway), or every respawn walked to the
## lanes nearest its spawn and the defenders stood in two or three huddles one sweep cleared.
static func _emptiest_lane(b: Bot, w: BotWorld, near: int) -> int:
	var best := near
	var best_n := w.bots.size() + 1
	for i in w.lanes.size():
		var n := 0
		for m in w.bots:
			if m != b and m.lane == i and m.character.team == b.character.team and Elimination.is_in_play(m.character):
				n += 1
		if n < best_n or (n == best_n and i == near):
			best_n = n
			best = i
	return best


## The lane (index) passing nearest `at` on the flat, -1 with none.
static func nearest_lane(at: Vector3, lanes: Array[PackedVector3Array]) -> int:
	var best := -1
	var best_d := INF
	var flat := Vector3(at.x, 0.0, at.z)
	for i in lanes.size():
		var points := lanes[i]
		for k in points.size():
			var a := Vector3(points[k].x, 0.0, points[k].z)
			var d := a.distance_squared_to(flat)
			if k + 1 < points.size():
				var e := Vector3(points[k + 1].x, 0.0, points[k + 1].z)
				d = Geometry3D.get_closest_point_to_segment(flat, a, e).distance_squared_to(flat)
			if d < best_d:
				best_d = d
				best = i
	return best


## How many points of `lane` bot `b` walks from its end before it is done with it (not a defender, who holds a post):
## in Attack / Defend an attacker walks to the first past the middle (then makes for the pole), in Elimination an anchor
## (bots.md › Holds until) only to the last short of the middle, where it holds (BotPersonality.anchor_holding); anyone
## else all of them. 0 with no such lane.
func walk_points(b: Bot, lane: int, w: BotWorld) -> int:
	if lane < 0 or lane >= w.lanes.size():
		return 0
	var points := w.lanes[lane]
	var team := b.character.team
	if RoundState.has_sides(w.mode) and w.attackers >= 0 and team == w.attackers:
		return _points_to_middle(points, team, b.character.end)
	if b.style.holds and w.mode == RoundState.Mode.ELIMINATION:
		return maxi(1, _points_to_middle(points, team, b.character.end) - 1)
	return points.size()


## The points a pushed defender (RV1, defend_push_chance) walks: defend_push_share of the way from `post` (the points it
## would walk) to the last point short of the middle (a share outside 0 to 1 is held to it), never fewer than `post`.
func _pushed_post(points: PackedVector3Array, team: int, end: int, post: int, cfg: BotConfig) -> int:
	var short := _points_to_middle(points, team, end) - 1
	return maxi(post, post + roundi((short - post) * clampf(cfg.defend_push_share, 0.0, 1.0)))


## A roll in [0, 1) on the crossings' stream, for a bot choosing whether to cross lanes (BotMovement).
func variety_roll() -> float:
	return _crossing.randf()


## True if `b` is more than team_spread ahead (towards the enemy) of its rearmost bot teammate in play.
func ahead_of_team(b: Bot, w: BotWorld) -> bool:
	var me := b.character
	var rear := INF
	for o in w.bots:
		var c := o.character
		# An anchor holds short of the middle, a defender at its post, a bot under a squad order goes its own way: nobody
		# waits for them.
		if c == me or c.team != me.team or not Elimination.is_in_play(c) or BotFlag.holds_post(o, w) \
				or o.order != SquadOrder.Kind.NONE:
			continue
		rear = minf(rear, _progress(c))
	return _progress(me) - rear > w.cfg.team_spread


## True if `b` is past halfway from its team's spawns to the enemy's.
func in_enemy_half(b: Bot) -> bool:
	var me := b.character
	var home := spawn_centre[me.team]
	var enemy := spawn_centre[1 - me.team]
	return _progress(me) > Vector2(enemy.x - home.x, enemy.z - home.z).length() * 0.5


## True if `at` is past halfway from `team`'s spawns to the enemy's.
func in_enemy_half_at(at: Vector3, team: int) -> bool:
	if team < 0 or team >= spawn_centre.size():
		return false
	var home := spawn_centre[team]
	var enemy := spawn_centre[1 - team]
	return Vector2(at.x - home.x, at.z - home.z).dot(attack_dir[team]) \
			> Vector2(enemy.x - home.x, enemy.z - home.z).length() * 0.5


## A walkable spot worth checking for `b`'s team into b.hunt_goal: of a few random walkable spots, the one in the sector
## the team checked longest ago (a check older than the skill's hunt_memory counts as never), nearer the middle of the
## field first: there the other team, sweeping its own lane the other way, comes back through. A spot the bot sees empty
## from where it stands is checked there and then, and picked only if every spot drawn was one. A spot is on the highest
## walkable floor over it a route from the bot reaches (inside a hut, not on its roof); one with none is drawn again. At
## night a bot that keeps dark moves its pick out of the light. A spot in the area a player of its team covers (Watching
## here, BotWorld.covered) is never picked, nor one in wading water (NavGrid.wade, BP9: nobody stands in a stream, and a
## route to its bed is the dearest search there is). False if none turned up.
func hunt_point(b: Bot, w: BotWorld) -> bool:
	var cfg := w.cfg
	var team := b.character.team
	var mid := (spawn_centre[0] + spawn_centre[1]) * 0.5
	var stale := w.time - b.skill.hunt_memory
	var best := INF
	var in_view := INF
	var found := 0
	var tries := 0
	var home := w.nav.nearest_walkable(b.character.position, w.nav.snap)
	while found < cfg.hunt_candidates and tries < cfg.hunt_candidates * cfg.hunt_tries_per_candidate:
		tries += 1
		var spot := Vector3(b.rng.randf_range(bounds_lo.x, bounds_hi.x), top_y, b.rng.randf_range(bounds_lo.y, bounds_hi.y))
		var k := _reached_floor(w.nav, home, w.nav.node_at(spot))
		if k < 0 or (not w.nav.wade.is_empty() and w.nav.wade[k] == 1):
			continue
		spot.y = w.nav.floor_y[k]
		# Watching here (BP8): the area a teammate player covers is theirs; the bot hunts elsewhere.
		if w.covered(team, spot):
			continue
		found += 1
		var score := maxf(w.visited_at(team, spot), stale) + Vector2(spot.x - mid.x, spot.z - mid.z).length() \
				* cfg.hunt_middle_bias
		# Spreading out (BG1): away from teammates and their own hunt spots.
		if BotSpread.hunt_crowded(b, w, spot):
			score += cfg.hunt_crowd_penalty
		if cfg.hunt_clear_range > 0.0 and BotSenses.sees_spot(b.character, spot, cfg.hunt_clear_range, w):
			w.mark_visited(team, spot)
			if best == INF and score < in_view:
				in_view = score
				b.hunt_goal = spot
			continue
		if score < best:
			best = score
			b.hunt_goal = spot
	if best == INF and in_view == INF:
		return false
	# At night it hunts out of the light pools (BotWorld.out_of_light).
	b.hunt_goal = w.out_of_light(b.hunt_goal)
	return true


## The highest walkable floor of `top`'s cell at or under `top` a route from node `home` reaches (on foot or vaulting;
## any walkable one when `home` is -1), or -1.
static func _reached_floor(nav: NavGrid, home: int, top: int) -> int:
	if top < 0:
		return -1
	var c := nav.node_cell[top]
	for k in range(top, nav.cell_start[c] - 1, -1):
		if nav.walkable[k] == 1 and (home < 0 or nav.linked(home, k, true)):
			return k
	return -1


func _pick_plan(cfg: BotConfig) -> Plan:
	var total := cfg.plan_split_weight + cfg.plan_pair_weight + cfg.plan_stack_weight
	var r := _rng.randf() * total
	if r < cfg.plan_split_weight:
		return Plan.SPLIT
	if r < cfg.plan_split_weight + cfg.plan_pair_weight:
		return Plan.PAIR
	return Plan.STACK


func _pick_tempo(cfg: BotConfig) -> Tempo:
	var total := cfg.tempo_quick_weight + cfg.tempo_steady_weight + cfg.tempo_slow_weight
	if total <= 0.0:
		return Tempo.STEADY
	var r := _variety.randf() * total
	if r < cfg.tempo_quick_weight:
		return Tempo.QUICK
	if r < cfg.tempo_quick_weight + cfg.tempo_steady_weight:
		return Tempo.STEADY
	return Tempo.SLOW


static func _tempo_pace(t: Tempo, cfg: BotConfig) -> float:
	match t:
		Tempo.QUICK:
			return cfg.tempo_quick_pace
		Tempo.SLOW:
			return cfg.tempo_slow_pace
	return 1.0


## A bot that keeps a lane of its own (bots.md › Own lane) and was dealt one a teammate shares in _dealt takes the free
## lane furthest from the lanes the others walk, if there is one.
func _take_own_lanes(lanes: Array[PackedVector3Array]) -> void:
	for i in _members.size():
		var lane := _dealt[i]
		if not _members[i].style.own_lane or lane < 0 or _dealt.count(lane) < 2:
			continue
		var best := -1
		var best_gap := -1.0
		for free in lanes.size():
			if _dealt.has(free) or lanes[free].is_empty():
				continue
			var mid := _lane_middle(lanes[free])
			var gap := INF
			for j in _members.size():
				if j != i and _dealt[j] >= 0 and not lanes[_dealt[j]].is_empty():
					gap = minf(gap, mid.distance_to(_lane_middle(lanes[_dealt[j]])))
			if gap > best_gap:
				best_gap = gap
				best = free
		if best >= 0:
			_dealt[i] = best


## The middle of a lane's points (x, z).
static func _lane_middle(points: PackedVector3Array) -> Vector2:
	var sum := Vector2.ZERO
	for q in points:
		sum += Vector2(q.x, q.z)
	return sum / points.size()


## How many of `points` a bot of `team` walking from `end` passes to reach the first one past the middle of the field
## (all of them if none is).
func _points_to_middle(points: PackedVector3Array, team: int, end: int) -> int:
	var home := spawn_centre[team]
	var enemy := spawn_centre[1 - team]
	var half := Vector2(enemy.x - home.x, enemy.z - home.z).length() * 0.5
	var dir := attack_dir[team]
	var n := points.size()
	for k in n:
		# From end 0 the points go first to last, from end 1 last to first (Bot.reset).
		var q := points[k if end == 0 else n - 1 - k]
		if Vector2(q.x - home.x, q.z - home.z).dot(dir) >= half:
			return k + 1
	return n


## _order = 0..count-1 shuffled (Fisher-Yates on the planner's stream).
func _shuffle_lanes(count: int) -> void:
	_order.resize(count)
	for i in count:
		_order[i] = i
	for i in range(count - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t := _order[i]
		_order[i] = _order[j]
		_order[j] = t


## Where each team starts this round (its spawns' middle), and which way its enemy is.
func _measure_ends(chars: Array[Character]) -> void:
	for team in 2:
		var centre := Vector3.ZERO
		var n := 0
		for c in chars:
			if c.team == team:
				centre += c.spawn_position
				n += 1
		spawn_centre[team] = centre / maxi(1, n)
	var blue := spawn_centre[0]
	var orange := spawn_centre[1]
	enemy_yaw[0] = BotAim.look_yaw(blue, orange)
	enemy_yaw[1] = BotAim.look_yaw(orange, blue)
	var way := Vector2(orange.x - blue.x, orange.z - blue.z)
	var u := way / maxf(1e-6, way.length())
	attack_dir[0] = u
	attack_dir[1] = -u


## How far `c` is from its team's spawns towards the enemy's (m).
func _progress(c: Character) -> float:
	var home := spawn_centre[c.team]
	return Vector2(c.position.x - home.x, c.position.z - home.z).dot(attack_dir[c.team])
