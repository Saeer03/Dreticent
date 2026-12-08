extends GdUnitTestSuite
## DifficultyCurve: values ramp from start to end, threats unlock on time, spawn picks
## respect the weights.


func _config() -> GameConfig:
	var c := GameConfig.new()
	c.difficulty_ramp_time = 100.0
	c.npc_spawn_interval_start = 2.0
	c.npc_spawn_interval_end = 1.0
	c.bubble_speed_mult_start = 1.0
	c.bubble_speed_mult_end = 2.0
	c.unlock_question_at = 20.0
	c.unlock_group_at = 40.0
	c.unlock_phone_at = 60.0
	c.question_npc_weight = 1.0
	c.group_weight = 2.0
	return c


func test_start_of_run_uses_start_values() -> void:
	var curve := DifficultyCurve.new(_config())

	assert_float(curve.npc_spawn_interval(0.0)).is_equal_approx(2.0, 0.0001)
	assert_float(curve.bubble_speed_mult(0.0)).is_equal_approx(1.0, 0.0001)


func test_halfway_is_halfway_between_start_and_end() -> void:
	var curve := DifficultyCurve.new(_config())

	assert_float(curve.npc_spawn_interval(50.0)).is_equal_approx(1.5, 0.0001)
	assert_float(curve.bubble_speed_mult(50.0)).is_equal_approx(1.5, 0.0001)


func test_after_ramp_values_stay_at_end() -> void:
	var curve := DifficultyCurve.new(_config())

	assert_float(curve.npc_spawn_interval(500.0)).is_equal_approx(1.0, 0.0001)


func test_question_and_group_unlock_at_their_times() -> void:
	var curve := DifficultyCurve.new(_config())

	assert_bool(curve.is_unlocked(DifficultyCurve.Spawn.QUESTION, 19.9)).is_false()
	assert_bool(curve.is_unlocked(DifficultyCurve.Spawn.QUESTION, 20.0)).is_true()
	assert_bool(curve.is_unlocked(DifficultyCurve.Spawn.GROUP, 39.9)).is_false()
	assert_bool(curve.is_unlocked(DifficultyCurve.Spawn.GROUP, 40.0)).is_true()


func test_phone_unlocks_at_its_time() -> void:
	var curve := DifficultyCurve.new(_config())

	assert_bool(curve.phone_unlocked(59.9)).is_false()
	assert_bool(curve.phone_unlocked(60.0)).is_true()


func test_before_unlocks_every_pick_is_hi() -> void:
	var curve := DifficultyCurve.new(_config())

	for roll in [0.0, 0.5, 0.99]:
		assert_int(curve.pick_spawn(5.0, roll)).is_equal(DifficultyCurve.Spawn.HI)


func test_after_unlocks_rolls_split_by_weight() -> void:
	# Weights hi 1, question 1, group 2 -> hi [0, .25), question [.25, .5), group [.5, 1)
	var curve := DifficultyCurve.new(_config())

	assert_int(curve.pick_spawn(50.0, 0.1)).is_equal(DifficultyCurve.Spawn.HI)
	assert_int(curve.pick_spawn(50.0, 0.3)).is_equal(DifficultyCurve.Spawn.QUESTION)
	assert_int(curve.pick_spawn(50.0, 0.9)).is_equal(DifficultyCurve.Spawn.GROUP)
