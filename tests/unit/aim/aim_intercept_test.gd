extends GdUnitTestSuite
## Aim.intercept: bubbles lead a moving player so they meet him, not where he was.

const SPEED := 380.0


func test_stationary_target_aims_straight_at_it() -> void:
	var dir := Aim.intercept(Vector2.ZERO, SPEED, Vector2(300, 400), Vector2.ZERO)

	assert_vector(dir).is_equal_approx(Vector2(0.6, 0.8), Vector2(0.0001, 0.0001))


func test_moving_target_is_met_at_the_predicted_point() -> void:
	var origin := Vector2(100, -900)
	var target := Vector2(540, 0)
	var velocity := Vector2(0, -300)

	var dir := Aim.intercept(origin, SPEED, target, velocity)

	# Simulate both until the bubble is closest to the player; they must meet.
	var closest := INF
	for i in 400:
		var t := i * 0.01
		var bubble := origin + dir * SPEED * t
		var player := target + velocity * t
		closest = minf(closest, bubble.distance_to(player))
	assert_float(closest).is_less(5.0)


func test_moving_target_leads_ahead_of_current_position() -> void:
	var origin := Vector2(100, -900)
	var target := Vector2(540, 0)

	var naive := (target - origin).normalized()
	var led := Aim.intercept(origin, SPEED, target, Vector2(0, -300))

	# The player walks up (towards the NPC), so the lead aim points higher (smaller y).
	assert_float(led.y).is_less(naive.y)


func test_uncatchable_target_falls_back_to_direct_aim() -> void:
	var origin := Vector2.ZERO
	var target := Vector2(0, 100)

	var dir := Aim.intercept(origin, 10.0, target, Vector2(0, 500))

	assert_vector(dir).is_equal_approx(Vector2(0, 1), Vector2(0.0001, 0.0001))


func test_turn_toward_is_limited_by_max_angle() -> void:
	var dir := Aim.turn_toward(Vector2.RIGHT, Vector2.DOWN, deg_to_rad(30.0))

	assert_float(rad_to_deg(Vector2.RIGHT.angle_to(dir))).is_equal_approx(30.0, 0.01)


func test_turn_toward_reaches_target_when_close_enough() -> void:
	var desired := Vector2.RIGHT.rotated(deg_to_rad(10.0))

	var dir := Aim.turn_toward(Vector2.RIGHT, desired, deg_to_rad(30.0))

	assert_vector(dir).is_equal_approx(desired, Vector2(0.0001, 0.0001))


func test_fan_spreads_evenly_around_center() -> void:
	var dirs := Aim.fan(Vector2.DOWN, 3, deg_to_rad(40.0))

	assert_int(dirs.size()).is_equal(3)
	assert_float(rad_to_deg(Vector2.DOWN.angle_to(dirs[0]))).is_equal_approx(-20.0, 0.01)
	assert_vector(dirs[1]).is_equal_approx(Vector2.DOWN, Vector2(0.0001, 0.0001))
	assert_float(rad_to_deg(Vector2.DOWN.angle_to(dirs[2]))).is_equal_approx(20.0, 0.01)


func test_fan_of_one_is_the_center() -> void:
	var dirs := Aim.fan(Vector2.UP, 1, deg_to_rad(40.0))

	assert_int(dirs.size()).is_equal(1)
	assert_vector(dirs[0]).is_equal_approx(Vector2.UP, Vector2(0.0001, 0.0001))
