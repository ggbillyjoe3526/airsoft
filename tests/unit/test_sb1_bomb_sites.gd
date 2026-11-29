extends GutTest
## SB1 (the owner's pick, 2026-11-29): Subway's Plant The Bomb sites in the south train's second car (A) and on the
## north track bed (B), the defenders' posts and respawns spread round both, and a Plant The Bomb defender coming back
## taking the lane fewest of its team hold (RoundPlanner.rejoin), with Plant The Bomb's own leash and retakers.

var loadout: Array[ReplicaConfig] = []


func before_all() -> void:
	loadout.append(ReplicaConfig.new())


func _world(plant: bool, attackers: int) -> BotWorld:
	var w := BotWorld.new()
	w.cfg = BotConfig.new()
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


func test_plant_the_bomb_has_its_own_leash_and_retakers() -> void:
	var cfg := BotConfig.new()
	assert_lt(cfg.plant_defend_search_radius, cfg.defend_search_radius, "a fight at one site pulls in fewer")
	assert_lt(cfg.plant_respawn_retakers, cfg.respawn_retakers)
	assert_gt(cfg.plant_respawn_retakers, cfg.retakers, "still more than with one life")


# --- Subway's layout ---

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
