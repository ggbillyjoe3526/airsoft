extends GutTest
## BP14 part 2 (the Beta 3 pass's balance): Woodland's Attack / Defend defenders wait 13 s against Hard bots (the
## scale's 20.9 s gave the attackers 64.3 % on 64 seeds; 13 s 54.3 %, 15 s 57.3 %, 17 s 60.3 %), and Subway's bomb
## defenders 8 s against Hard bots (5 s ran out the clock in 25.3 % of rounds; 8 s 19.9 % on 64 seeds, attackers
## 47.0 %).


func _played(id: String) -> Array[SimTuning]:
	var base := SimTuning.load_default()
	var entry := MapCatalog.shared().find(id)
	var played: Array[SimTuning] = [MatchOptions.match_tuning(base, entry, null),
			MatchOptions.match_tuning(base, entry, CustomRules.new()), MatchRunner.sized_for(id)]
	return played


func test_woodland_s_defenders_wait_13_s_against_hard_bots_in_every_way_it_is_played() -> void:
	var woodland := MapCatalog.shared().find("woodland")
	assert_almost_eq(woodland.defender_respawn_hard, 13.0, 0.001)
	var scale: Dictionary[StringName, float] = SimTuning.load_default().rounds.defender_respawn_scale
	for t in _played("woodland"):
		assert_almost_eq(MatchOptions.level_tuning(t, &"hard").rounds.defender_respawn_delay, 13.0, 0.001)
		assert_eq(MatchOptions.level_tuning(t, &"normal").rounds.defender_respawn_delay, woodland.defender_respawn)
		assert_almost_eq(MatchOptions.level_tuning(t, &"easy").rounds.defender_respawn_delay,
				woodland.defender_respawn * scale[&"easy"], 0.001, "Easy keeps the scale")
		assert_almost_eq(MatchOptions.level_tuning(t, &"hard").rounds.plant_defender_respawn_delay,
				woodland.bomb_respawn_hard, 0.001, "Plant The Bomb keeps its own Hard column")


func test_subway_s_bomb_defenders_wait_8_s_against_hard_bots_and_attack_defend_keeps_its_own() -> void:
	var subway := MapCatalog.shared().find("subway")
	assert_almost_eq(subway.bomb_respawn_hard, 8.0, 0.001)
	for t in _played("subway"):
		var hard := MatchOptions.level_tuning(t, &"hard").rounds
		assert_almost_eq(hard.plant_defender_respawn_delay, 8.0, 0.001)
		assert_almost_eq(hard.defender_respawn_delay, subway.defender_respawn_hard, 0.001)
		assert_eq(MatchOptions.level_tuning(t, &"normal").rounds.plant_defender_respawn_delay, subway.bomb_respawn)
