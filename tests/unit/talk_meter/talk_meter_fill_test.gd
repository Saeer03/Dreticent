extends GdUnitTestSuite
## TalkMeter: filling, clamping, reducing and the game-over threshold.

const MAX := 100.0


func test_new_meter_starts_empty() -> void:
	var meter := TalkMeter.new(MAX)

	assert_float(meter.value).is_equal(0.0)
	assert_bool(meter.is_full()).is_false()


func test_add_increases_value() -> void:
	var meter := TalkMeter.new(MAX)

	meter.add(14.0)

	assert_float(meter.value).is_equal(14.0)


func test_add_past_max_clamps_and_is_full() -> void:
	var meter := TalkMeter.new(MAX)

	meter.add(70.0)
	meter.add(70.0)

	assert_float(meter.value).is_equal(MAX)
	assert_bool(meter.is_full()).is_true()


func test_reaching_max_exactly_is_full() -> void:
	var meter := TalkMeter.new(MAX)

	meter.add(MAX)

	assert_bool(meter.is_full()).is_true()


func test_one_below_max_is_not_full() -> void:
	var meter := TalkMeter.new(MAX)

	meter.add(MAX - 1.0)

	assert_bool(meter.is_full()).is_false()


func test_negative_add_is_ignored() -> void:
	var meter := TalkMeter.new(MAX)
	meter.add(20.0)

	meter.add(-50.0)

	assert_float(meter.value).is_equal(20.0)


func test_reduce_lowers_value_but_not_below_zero() -> void:
	var meter := TalkMeter.new(MAX)
	meter.add(10.0)

	meter.reduce(4.0)
	assert_float(meter.value).is_equal(6.0)

	meter.reduce(50.0)
	assert_float(meter.value).is_equal(0.0)


func test_ratio_is_value_over_max() -> void:
	var meter := TalkMeter.new(200.0)

	meter.add(50.0)

	assert_float(meter.ratio()).is_equal_approx(0.25, 0.0001)


func test_reset_empties_meter() -> void:
	var meter := TalkMeter.new(MAX)
	meter.add(MAX)

	meter.reset()

	assert_float(meter.value).is_equal(0.0)
	assert_bool(meter.is_full()).is_false()
