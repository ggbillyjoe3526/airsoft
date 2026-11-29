extends GutTest
## BS1 attempt 2 (QA): BotConfig.for_map with sight and spread together, a map file whose bombDefendersSpread isn't a
## bool, BotPlant.spreads outside Plant The Bomb, and Subway's Hard wait reaching Attack / Defend only.


func _map(spread: Variant, sight: float) -> MapData:
	var text := FileAccess.get_file_as_string("res://data/maps/subway.json")
	var d: Dictionary = JSON.parse_string(text)
	d["bombDefendersSpread"] = spread
	d["botSight"] = sight
	return MapData.parse(JSON.stringify(d), PlayTuning.load_default().map_style, 6)


func test_for_map_with_sight_and_spread_takes_both_on_a_copy_and_leaves_the_shared_config() -> void:
	var cfg := BotConfig.new()
	var view := cfg.view_distance
	var out := cfg.for_map(_map(true, view + 17.0))
	assert_ne(out, cfg)
	assert_true(out.plant_defenders_spread)
	assert_almost_eq(out.view_distance, view + 17.0, 0.001)
	assert_false(cfg.plant_defenders_spread, "the shared config is never written")
	assert_eq(cfg.view_distance, view)


func test_for_map_with_spread_alone_keeps_the_view_and_with_sight_alone_keeps_spread_off() -> void:
	var cfg := BotConfig.new()
	var a := cfg.for_map(_map(true, 0.0))
	assert_true(a.plant_defenders_spread)
	assert_eq(a.view_distance, cfg.view_distance)
	var b := cfg.for_map(_map(false, cfg.view_distance + 9.0))
	assert_false(b.plant_defenders_spread)
	assert_almost_eq(b.view_distance, cfg.view_distance + 9.0, 0.001)
	assert_eq(cfg.for_map(_map(false, 0.0)), cfg, "nothing asked: itself")
	assert_eq(cfg.for_map(_map(false, cfg.view_distance)), cfg, "sight equal to the default: itself")


func test_for_map_with_a_config_already_spreading_and_no_sight_is_itself() -> void:
	var cfg := BotConfig.new()
	cfg.plant_defenders_spread = true
	assert_eq(cfg.for_map(_map(true, 0.0)), cfg)
	var seen := cfg.for_map(_map(true, cfg.view_distance + 5.0))
	assert_true(seen.plant_defenders_spread, "kept on the copy")


func test_a_non_bool_bomb_defenders_spread_in_a_map_file_means_off() -> void:
	for v: Variant in ["true", 1, 1.0, null, [true], {"a": 1}, "yes"]:
		assert_false(_map(v, 0.0).bomb_defenders_spread, "value %s" % [v])
	assert_true(_map(true, 0.0).bomb_defenders_spread)
	var gone := JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/subway.json")) as Dictionary
	gone.erase("bombDefendersSpread")
	var m := MapData.parse(JSON.stringify(gone), PlayTuning.load_default().map_style, 6)
	assert_false(m.bomb_defenders_spread, "absent")


func test_spreads_only_in_plant_the_bomb_with_the_flag() -> void:
	var w := BotWorld.new()
	w.cfg = BotConfig.new()
	w.cfg.plant_defenders_spread = true
	for mode: RoundState.Mode in [RoundState.Mode.ELIMINATION, RoundState.Mode.ATTACK_DEFEND]:
		w.mode = mode
		assert_false(BotPlant.spreads(w), "no plant state: not spread")
		assert_eq(BotFlag.respawn_retakers(w), w.cfg.respawn_retakers)
		assert_eq(BotFlag.defend_leash(w), w.cfg.defend_search_radius)
	w.plant = PlantState.new()
	assert_true(BotPlant.spreads(w))
	w.cfg.plant_defenders_spread = false
	assert_false(BotPlant.spreads(w))


func test_subway_hard_wait_is_attack_defend_only_and_plant_the_bomb_keeps_its_own() -> void:
	var base := SimTuning.load_default()
	var entry := MapCatalog.read_file().find("subway")
	var t := MatchOptions.match_tuning(base, entry, null)
	var hard := MatchOptions.level_tuning(t, &"hard")
	assert_almost_eq(hard.rounds.defender_respawn_delay, 14.8, 0.001)
	assert_almost_eq(hard.rounds.plant_defender_respawn_delay, entry.bomb_respawn_hard, 0.001, "Plant The Bomb's own Hard column")
	assert_ne(hard.rounds.plant_defender_respawn_delay, 14.8)
	assert_almost_eq(MatchOptions.level_tuning(t, &"normal").rounds.plant_defender_respawn_delay, entry.bomb_respawn, 0.001)
	assert_eq(base.rounds.defender_respawn_delay, SimTuning.load_default().rounds.defender_respawn_delay, "base unwritten")
	var depot := MatchOptions.level_tuning(MatchOptions.match_tuning(base, MapCatalog.read_file().find("depot"), null), &"hard")
	assert_ne(depot.rounds.defender_respawn_delay, 14.8, "other fields keep the scale")
