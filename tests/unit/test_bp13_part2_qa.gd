extends GutTest
## BP13 part 2: Subway's Hard Attack / Defend wait came from the field's wait times the Hard scale (13.3 s), from the
## real row; since BS1 (its defenders' posts spread round the bomb sites) the row sets its own, 14.8 s.


func _delay(level: StringName, mode: RoundState.Mode, team: int) -> float:
	var base := SimTuning.load_default()
	var entry := MapCatalog.read_file().find("subway")
	var t := MatchOptions.level_tuning(MatchOptions.match_tuning(base, entry, null), level)
	var rs := RoundState.new()
	rs.mode = mode
	rs.attackers = 0
	return Respawns.delay(rs, t.rounds, team)


func test_subway_has_its_own_hard_defender_wait_since_bs1() -> void:
	assert_almost_eq(MapCatalog.read_file().find("subway").defender_respawn_hard, 14.8, 0.001)


func test_subway_hard_attack_defend_defenders_wait_the_fields_own_hard_wait() -> void:
	var base := SimTuning.load_default()
	var field := MapCatalog.read_file().find("subway").defender_respawn
	var scaled := minf(field * base.rounds.defender_respawn_scale[&"hard"], maxf(field, base.rounds.defender_respawn_most))
	assert_almost_eq(scaled, 13.3, 0.001, "the scale's, which BS1's posts left the attackers 40.7 % at")
	assert_almost_eq(_delay(&"hard", RoundState.Mode.ATTACK_DEFEND, 1), 14.8, 0.001)


func test_subway_normal_and_easy_waits_are_the_fields_own() -> void:
	var field := MapCatalog.read_file().find("subway").defender_respawn
	assert_almost_eq(_delay(&"normal", RoundState.Mode.ATTACK_DEFEND, 1), field, 0.001)
	var easy: float = field * SimTuning.load_default().rounds.defender_respawn_scale[&"easy"]
	assert_almost_eq(easy, 5.25, 0.001, "7 s x 0.75")
	assert_almost_eq(_delay(&"easy", RoundState.Mode.ATTACK_DEFEND, 1), easy, 0.001)
