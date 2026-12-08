extends GdUnitTestSuite
## FrameAnimator: looping, one-shot clamping and restarting.

const ANIMS := {
	&"walk": {"frames": [1, 2], "fps": 4.0, "loop": true},
	&"nod": {"frames": [4, 5, 6], "fps": 10.0, "loop": false},
}


func test_play_starts_on_first_frame() -> void:
	var anim := FrameAnimator.new(ANIMS)

	anim.play(&"walk")

	assert_int(anim.frame()).is_equal(1)


func test_looping_animation_wraps_around() -> void:
	var anim := FrameAnimator.new(ANIMS)
	anim.play(&"walk")

	anim.advance(0.25)
	assert_int(anim.frame()).is_equal(2)

	anim.advance(0.25)
	assert_int(anim.frame()).is_equal(1)


func test_one_shot_holds_last_frame() -> void:
	var anim := FrameAnimator.new(ANIMS)
	anim.play(&"nod")

	anim.advance(5.0)

	assert_int(anim.frame()).is_equal(6)


func test_switching_animation_restarts_time() -> void:
	var anim := FrameAnimator.new(ANIMS)
	anim.play(&"walk")
	anim.advance(0.3)

	anim.play(&"nod")

	assert_int(anim.frame()).is_equal(4)


func test_replaying_current_animation_keeps_its_time() -> void:
	var anim := FrameAnimator.new(ANIMS)
	anim.play(&"walk")
	anim.advance(0.3)

	anim.play(&"walk")

	assert_int(anim.frame()).is_equal(2)
