extends GdUnitTestSuite
## ScreenLayout and RunView.to_space: one street space shown upright in portrait and
## turned sideways in landscape.

const EPS := Vector2(0.001, 0.001)


func test_wider_than_tall_is_landscape() -> void:
	assert_bool(ScreenLayout.is_landscape(Vector2(1138, 640))).is_true()


func test_taller_than_wide_is_portrait() -> void:
	assert_bool(ScreenLayout.is_landscape(Vector2(360, 780))).is_false()


func test_square_screen_is_portrait() -> void:
	assert_bool(ScreenLayout.is_landscape(Vector2(640, 640))).is_false()


func test_landscape_rotation_turns_forward_to_the_right() -> void:
	var forward := Vector2(0, -1).rotated(ScreenLayout.world_rotation(true))

	assert_vector(forward).is_equal_approx(Vector2(1, 0), EPS)


func test_portrait_rotation_keeps_forward_up() -> void:
	var forward := Vector2(0, -1).rotated(ScreenLayout.world_rotation(false))

	assert_vector(forward).is_equal_approx(Vector2(0, -1), EPS)


func test_lateral_axis_is_horizontal_in_portrait() -> void:
	var axis := ScreenLayout.lateral_axis(ScreenLayout.world_rotation(false))

	assert_vector(axis).is_equal_approx(Vector2(1, 0), EPS)


func test_lateral_axis_is_vertical_in_landscape() -> void:
	var axis := ScreenLayout.lateral_axis(ScreenLayout.world_rotation(true))

	assert_vector(axis).is_equal_approx(Vector2(0, 1), EPS)


func test_to_space_without_rotation_returns_same_rect() -> void:
	var rect := Rect2(10, -500, 360, 640)

	var out := RunView.to_space(rect, Transform2D.IDENTITY)

	assert_vector(out.position).is_equal_approx(rect.position, EPS)
	assert_vector(out.size).is_equal_approx(rect.size, EPS)


func test_to_space_in_landscape_swaps_width_and_height() -> void:
	# Landscape screen showing global x 0..1138 (forward) and y -220..420 (across).
	var screen := Rect2(0, -220, 1138, 640)
	var world := Transform2D(ScreenLayout.world_rotation(true), Vector2.ZERO)

	var street := RunView.to_space(screen, world)

	# Across the street (x) spans the screen's height; along it (y) spans its width,
	# with forward (screen right) becoming negative y.
	assert_vector(street.position).is_equal_approx(Vector2(-220, -1138), EPS)
	assert_vector(street.size).is_equal_approx(Vector2(640, 1138), EPS)
