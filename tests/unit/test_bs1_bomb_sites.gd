extends GutTest
## BS1 (the owner's pick, 2026-11-29): Subway's Plant The Bomb sites in the south train's second car (A) and on the
## north track bed (B), the defenders' posts and respawns spread round both, and a Plant The Bomb defender coming back
## taking the lane fewest of its team hold (RoundPlanner.rejoin), with Plant The Bomb's own leash and retakers, on a
## field whose map asks for it (Subway: MapData.bomb_defenders_spread, BotConfig.for_map).

var loadout: Array[ReplicaConfig] = []


func before_all() -> void:
	loadout.append(ReplicaConfig.new())


func _world(plant: bool, attackers: int, spread: bool = true) -> BotWorld:
	var w := BotWorld.new()
	w.cfg = BotConfig.new()
	w.cfg.plant_defenders_spread = spread
	w.tuning = SimTuning.new()
	w.mode = RoundState.Mode.PLANT_THE_BOMB if plant else RoundState.Mode.ATTACK_DEFEND
	w.attackers = attackers
	w.respawns = true
	if plant:
		w.plant = PlantState.new()
	w.planner = RoundPlanner.new(3)
	# three lanes side by side, end 0 at x -20, end 1 at x 20; lane 0 passes nearest the origin
	for z: float in [0.0, 10.0, 20.0]:
		w.lanes.append(PackedVector3Array([Vector3(-20.0, 0.0, z), Vector3(0.0, 0.0, z), Vector3(10.0, 0.0, z),
				Vector3(20.0, 0.0, z)]))
	return w


## A teammate of team 1 in play on `lane`.
func _mate(w: BotWorld, id: int, lane: int) -> Bot:
	var c := Character.new(id, 1, Vector3(15.0, 0.0, 10.0 * lane), 0.0, loadout)
	c.end = 1
	var m := Bot.new(c, id, BotSkill.new(), 6)
	m.lane = lane
	w.bots.append(m)
	return m


## The bot coming back, at end 1 by lane 0.
func _back(w: BotWorld, team: int) -> Bot:
	var c := Character.new(9, team, Vector3(18.0, 0.0, 1.0), 0.0, loadout)
	c.end = 1
	var b := Bot.new(c, 9, BotSkill.new(), 6)
	w.bots.append(b)
	return b


func test_a_plant_defender_back_takes_the_lane_fewest_of_its_team_hold() -> void:
	var w := _world(true, 0)
	_mate(w, 1, 0)
	_mate(w, 2, 0)
	_mate(w, 3, 1)
	var b := _back(w, 1)
	w.planner.rejoin(b, w)
	assert_eq(b.lane, 2, "the one nobody holds, not lane 0 beside it")


func test_on_a_tie_it_takes_the_lane_nearest_it() -> void:
	var w := _world(true, 0)
	_mate(w, 1, 1)
	var b := _back(w, 1)
	w.planner.rejoin(b, w)
	assert_eq(b.lane, 0, "lanes 0 and 2 both empty: the nearer")


func test_teammates_out_of_play_and_enemies_dont_count() -> void:
	var w := _world(true, 0)
	var gone := _mate(w, 1, 2)
	gone.character.status = Character.Status.OUT
	var enemy := _mate(w, 2, 2)
	enemy.character.team = 0
	_mate(w, 3, 0)
	_mate(w, 4, 1)
	var b := _back(w, 1)
	w.planner.rejoin(b, w)
	assert_eq(b.lane, 2)


func test_attackers_and_attack_defend_take_the_nearest_lane_as_before() -> void:
	var w := _world(true, 1)
	_mate(w, 1, 0)
	_mate(w, 2, 0)
	var attacker := _back(w, 1)
	w.planner.rejoin(attacker, w)
	assert_eq(attacker.lane, 0, "an attacker (team 1 attacks here) walks on from the lane nearest it")
	var ad := _world(false, 0)
	_mate(ad, 1, 0)
	_mate(ad, 2, 0)
	var defender := _back(ad, 1)
	ad.planner.rejoin(defender, ad)
	assert_eq(defender.lane, 0, "Attack / Defend keeps the nearest lane")


func test_a_field_that_doesnt_spread_its_bomb_defenders_keeps_the_nearest_lane() -> void:
	var w := _world(true, 0, false)
	_mate(w, 1, 0)
	_mate(w, 2, 0)
	var b := _back(w, 1)
	w.planner.rejoin(b, w)
	assert_eq(b.lane, 0, "Depot and Woodland: as before BS1")
	assert_false(BotPlant.spreads(w))


func test_only_subway_spreads_its_bomb_defenders() -> void:
	var cfg := BotConfig.new()
	assert_false(cfg.plant_defenders_spread, "off unless the map asks")
	for id: String in ["depot", "woodland", "subway"]:
		var m := MapData.load_map(id, PlayTuning.load_default().map_style, 6)
		assert_eq(cfg.for_map(m).plant_defenders_spread, id == "subway", id)
	var sub := MapData.load_map("subway", PlayTuning.load_default().map_style, 6)
	var on := cfg.for_map(sub)
	assert_ne(on, cfg, "a copy: the shared config stays as it was")
	assert_eq(on.view_distance, sub.bot_sight, "its bot sight still taken")
	assert_eq(cfg.for_map(null), cfg)


func test_a_spreading_field_s_defenders_have_a_shorter_leash() -> void:
	var w := _world(true, 0)
	assert_eq(BotFlag.defend_leash(w), w.cfg.plant_defend_search_radius, "Subway's: a fight at one site pulls in fewer")
	assert_lt(BotFlag.defend_leash(w), w.cfg.defend_search_radius)
	assert_eq(BotFlag.defend_leash(_world(true, 0, false)), w.cfg.defend_search_radius, "Depot, Woodland: as before")
	assert_eq(BotFlag.defend_leash(_world(false, 0)), w.cfg.defend_search_radius, "Attack / Defend: as before")


## Eight defenders in play round the site in play, the bomb being armed: with respawns three go for the planter where
## the field spreads its defenders, six where it doesn't, and the rest hold.
func _retakers(spread: bool) -> int:
	var w := _world(true, 0, spread)
	w.flags[0].position = Vector3(10.0, 0.0, 0.0)
	w.flag_index = 0
	for k in 8:
		var m := _mate(w, k + 1, k % 3)
		m.character.position = Vector3(10.0 + k, 0.0, 2.0)
	BotFlag.pick_retakers(w)
	var n := 0
	for b in w.bots:
		if b.retake:
			n += 1
	return n


func test_a_spreading_field_sends_fewer_defenders_for_the_planter() -> void:
	var cfg := BotConfig.new()
	assert_eq(_retakers(true), cfg.plant_respawn_retakers, "Subway: three")
	assert_eq(_retakers(false), cfg.respawn_retakers, "Depot, Woodland: six, as before")
	assert_gt(cfg.plant_respawn_retakers, cfg.retakers, "still more than with one life")


## The personalities' posts (PS1, bots.md › Defends) still hold on the lane the respawn takes: one that defends deep
## holds the lane's last point, one that defends forward the one before when the draw says so.
func test_the_personalities_hold_their_own_posts_on_the_emptiest_lane() -> void:
	for post: BotsFile.Post in [BotsFile.Post.DEEP, BotsFile.Post.FORWARD]:
		var w := _world(true, 0)
		w.cfg.defend_forward_chance = 1.0
		_mate(w, 1, 0)
		_mate(w, 2, 1)
		var b := _back(w, 1)
		b.style = BotsFile.Style.new()
		b.style.post = post
		w.planner.rejoin(b, w)
		assert_eq(b.lane, 2, "the emptiest lane")
		assert_eq(b.lane_points, 1 if post == BotsFile.Post.DEEP else 2, "its own post on it: %s" % post)


func _subway() -> MapData:
	var m := MapData.load_map("subway", PlayTuning.load_default().map_style, 6)
	assert_true(m.ok())
	return m


func test_subway_sites_stand_in_the_south_train_and_on_the_north_track_bed() -> void:
	var m := _subway()
	assert_eq(m.bomb_sites.size(), 2)
	var a := m.bomb_sites[0]
	var b := m.bomb_sites[1]
	assert_gt(a.z, 9.0, "A on the south track's line, in the train")
	assert_almost_eq(a.y, 0.9, 0.05, "on the car's floor, level with the platform")
	assert_lt(b.z, -9.0, "B on the north track's line")
	assert_almost_eq(b.y, 0.0, 0.05, "on the track bed, a step down off the platform")
	for i in 2:
		assert_lt(m.bomb_site_radii[i], 2.0, "a ring the width of a car or a track bed, not out over a platform")


func test_subway_defender_posts_spread_round_both_sites() -> void:
	var m := _subway()
	var posts: Array[Vector3] = []
	var owner: Array[int] = []
	for i in m.lanes.size():
		var lane := m.lanes[i]
		for k: int in [lane.size() - 1, lane.size() - 2]:
			posts.append(lane[k])
			owner.append(i)
	for p in posts.size():
		for q in range(p + 1, posts.size()):
			if owner[p] != owner[q]:
				assert_gt(posts[p].distance_to(posts[q]), 3.0, "no two lanes' posts on one spot: %s %s" % [posts[p],
						posts[q]])
	for s in m.bomb_sites:
		var near := 0
		for p in posts:
			if Vector2(p.x - s.x, p.z - s.z).length() < 12.5:
				near += 1
		assert_true(near >= 2, "at least two posts near the site at %s" % s)


func test_subway_tunnel_end_forward_spawns_spread_their_spots() -> void:
	var m := _subway()
	var gaps: Array[float] = []
	for f in m.ends[1].forward:
		var nearest := INF
		for s in f.spots:
			for t in f.spots:
				if s != t:
					nearest = minf(nearest, s.position.distance_to(t.position))
		gaps.append(nearest)
	assert_eq(gaps.size(), 3)
	for g in gaps:
		assert_gt(g, 0.95, "each spot at least a metre from the next")
	assert_true(gaps.max() > 1.9, "2 m apart where the floor allows")


# --- QA: the hunt ---

func _character_at(end: int, team: int, pick: int, id: int = 0) -> Character:
	var c := Character.new(id, team, Vector3.ZERO, 0.0, loadout)
	c.end = end
	c.spawn_pick = pick
	return c


func test_a_pick_of_the_fourth_place_resolves_to_the_north_tunnel_when_clear() -> void:
	var m := _subway()
	var rs := RoundState.new()
	rs.mode = RoundState.Mode.PLANT_THE_BOMB
	rs.attackers = 0
	var rounds: RoundConfig = SimTuning.new().rounds
	var none: Array[Character] = []
	var me := _character_at(1, 0, 3)
	assert_eq(m.ends[1].forward.size(), 3)
	assert_eq(Respawns.resolve(me, rs, m.ends, none, rounds), 3, "the third forward spawn, key 4")
	assert_eq(m.ends[1].forward[2].name, "North tunnel")
	var foe := _character_at(1, 1, 0, 1)
	foe.position = m.ends[1].forward[2].centre
	var both: Array[Character] = [me, foe]
	assert_eq(Respawns.resolve(me, rs, m.ends, both, rounds), 0, "shut with an enemy by it: the start area")
	me.spawn_pick = 4
	assert_eq(Respawns.resolve(me, rs, m.ends, none, rounds), 0, "a pick past the last: the start area")


func test_the_panel_with_four_chips_fits_960_wide_and_names_each_place() -> void:
	var m := _subway()
	var rounds: RoundConfig = SimTuning.new().rounds
	var rs := RoundState.new()
	rs.mode = RoundState.Mode.PLANT_THE_BOMB
	rs.phase = RoundState.Phase.LIVE
	rs.attackers = 0
	var me := _character_at(1, 0, 3)
	me.status = Character.Status.OUT
	me.respawn_left = 5.0
	var panel := HudRespawn.new()
	add_child_autofree(panel)
	var none: Array[Character] = []
	panel.show_for(me, rs, m.ends, none, rounds)
	assert_true(panel.visible)
	assert_eq(panel.place_names().size(), 4)
	assert_eq(panel.lit_place(), 3)
	assert_lt(panel.get_combined_minimum_size().x, 960.0, "the row of four chips fits the smallest window")


func test_a_smoke_throw_in_play_is_not_eaten_by_the_pick() -> void:
	var input := PlayerInput.new()
	input.setup(ControlsConfig.new(), 1.5)
	add_child_autofree(input)
	input.active = true
	input._bomb_latch = Grenade.Kind.SMOKE
	var cmd := PlayerCommand.new()
	input.fill(cmd, 0, Grenades.Hand.new(), false, false)
	assert_eq(cmd.ready_grenade, Grenade.Kind.SMOKE, "spawn_pick isn't called in play: the press reaches the command")


func test_a_smoke_press_while_out_picks_a_place_and_readies_nothing_on_coming_back() -> void:
	var input := PlayerInput.new()
	input.setup(ControlsConfig.new(), 1.5)
	add_child_autofree(input)
	input.active = true
	input._bomb_latch = Grenade.Kind.SMOKE
	assert_eq(input.spawn_pick(1, 3), 1, "no fourth place here: the pick stays")
	var cmd := PlayerCommand.new()
	input.fill(cmd, 0, Grenades.Hand.new(), false, false)
	assert_eq(cmd.ready_grenade, Grenade.Kind.NONE, "the press went to the pick, not to a smoke readied on coming back")


func test_rejoin_with_no_lanes_and_with_a_stale_own_lane() -> void:
	var w := _world(true, 0)
	w.lanes.clear()
	var b := _back(w, 1)
	w.planner.rejoin(b, w)
	assert_eq(b.lane, -1, "no lanes: none, no failure")
	var w2 := _world(true, 0)
	var stale := _back(w2, 1)
	stale.lane = 0
	_mate(w2, 1, 1)
	_mate(w2, 2, 2)
	w2.planner.rejoin(stale, w2)
	assert_eq(stale.lane, 0, "its own old lane doesn't count against it: the one empty")


func test_all_lanes_equal_takes_the_nearest() -> void:
	var w := _world(true, 0)
	_mate(w, 1, 0)
	_mate(w, 2, 1)
	_mate(w, 3, 2)
	var b := _back(w, 1)
	w.planner.rejoin(b, w)
	assert_eq(b.lane, 0)


func test_subway_forward_spawn_spots_are_all_walkable_on_the_nav_grid() -> void:
	var t := SimTuning.new()
	var m := _subway()
	var nav := NavGrid.build(m, t.nav, t.body)
	for f in m.ends[1].forward:
		for s in f.spots:
			assert_true(nav.nearest_walkable(s.position, nav.snap) >= 0, "%s %s walkable" % [f.name, s.position])
			assert_true(nav.is_walkable_at(s.position), "%s %s stands on a walkable node" % [f.name, s.position])


func test_subway_site_rings_cover_their_floors_in_height() -> void:
	var m := _subway()
	var ps := PlantState.new()
	for i in m.bomb_sites.size():
		ps.sites.append(m.bomb_sites[i])
		ps.radii.append(m.bomb_site_radii[i])
	var cfg := PlantConfig.new()
	for i in m.bomb_sites.size():
		assert_eq(Plant.site_at(ps, m.bomb_sites[i], cfg), i, "the site's centre is in its own ring")
		var floor_y := m.bomb_sites[i].y
		assert_eq(Plant.site_at(ps, m.bomb_sites[i] + Vector3(m.bomb_site_radii[i] * 0.8, 0.0, 0.0), cfg), i)
		assert_eq(Plant.site_at(ps, m.bomb_sites[i] + Vector3(0.0, cfg.reach_height + 0.5, 0.0), cfg), -1,
				"a roof or deck over it is not the site (floor %.2f)" % floor_y)
