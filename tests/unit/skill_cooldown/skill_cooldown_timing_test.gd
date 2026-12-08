extends GdUnitTestSuite
## SkillCooldown: Hood Up style timing — active for a while, usable again after cooldown.

const DURATION := 2.0
const COOLDOWN := 6.0


func test_new_skill_is_ready_and_inactive() -> void:
	var skill := SkillCooldown.new(DURATION, COOLDOWN)

	assert_bool(skill.is_ready()).is_true()
	assert_bool(skill.is_active()).is_false()


func test_activate_makes_it_active_for_duration() -> void:
	var skill := SkillCooldown.new(DURATION, COOLDOWN)

	assert_bool(skill.try_activate()).is_true()
	skill.advance(1.9)
	assert_bool(skill.is_active()).is_true()

	skill.advance(0.2)
	assert_bool(skill.is_active()).is_false()


func test_cannot_activate_again_during_cooldown() -> void:
	var skill := SkillCooldown.new(DURATION, COOLDOWN)
	skill.try_activate()

	skill.advance(5.9)

	assert_bool(skill.try_activate()).is_false()


func test_ready_again_after_cooldown() -> void:
	var skill := SkillCooldown.new(DURATION, COOLDOWN)
	skill.try_activate()

	skill.advance(6.0)

	assert_bool(skill.is_ready()).is_true()
	assert_bool(skill.try_activate()).is_true()


func test_cooldown_ratio_falls_from_one_to_zero() -> void:
	var skill := SkillCooldown.new(DURATION, COOLDOWN)
	skill.try_activate()

	assert_float(skill.cooldown_ratio()).is_equal_approx(1.0, 0.0001)
	skill.advance(3.0)
	assert_float(skill.cooldown_ratio()).is_equal_approx(0.5, 0.0001)
	skill.advance(3.0)
	assert_float(skill.cooldown_ratio()).is_equal_approx(0.0, 0.0001)


func test_cooldown_is_never_shorter_than_duration() -> void:
	var skill := SkillCooldown.new(3.0, 1.0)

	assert_float(skill.cooldown).is_equal(3.0)
