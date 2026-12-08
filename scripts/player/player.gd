class_name Player
extends Area2D
## Dr. Reticent. Walks forward on his own; the player steers him across the street by
## dragging (or arrows / WASD): left-right in portrait, up-down in landscape. Bubbles
## report hits through [method receive_bubble]; unless his hood is up, he turns them
## into [signal bubble_hit]. His skills live in the [PlayerSkills] child.
##
## Art: two 6-frame sheets per view (body + grayscale hoodie), frame order
## idle, walk_1, walk_2, hood_up, nod, game_over. Front view in portrait, side view
## (facing right) in landscape.

## A bubble got through. The game scene forwards this to the Talk Meter.
signal bubble_hit(talk_amount: float)

const ANIMS := {
	&"idle": {"frames": [0], "fps": 1.0, "loop": true},
	&"walk": {"frames": [1, 2], "fps": 6.0, "loop": true},
	&"hood_up": {"frames": [3], "fps": 1.0, "loop": true},
	&"nod": {"frames": [4], "fps": 1.0, "loop": false},
	&"game_over": {"frames": [5], "fps": 1.0, "loop": false},
}

@export var front_body: Texture2D
@export var front_hoodie: Texture2D
@export var side_body: Texture2D
@export var side_hoodie: Texture2D
## Tint applied to the grayscale hoodie layer (skins).
@export var hoodie_color: Color = Color(0.24, 0.27, 0.36)

var config: GameConfig
## Returns true for a screen position where a drag must not steer (the skill buttons).
var drag_filter: Callable = func(_pos: Vector2) -> bool: return false

var _alive: bool = true
var _pending_drag: float = 0.0
## Touch index of the finger that steers, or -1.
var _drag_index: int = -1
var _flash_tween: Tween
var _animator := FrameAnimator.new(ANIMS)

@onready var skills: PlayerSkills = $Skills
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _visual: Node2D = $Visual
@onready var _body: Sprite2D = $Visual/Body
@onready var _hoodie: Sprite2D = $Visual/Hoodie
@onready var _hi_line: Control = $Visual/HiLine


func _ready() -> void:
	_hoodie.self_modulate = hoodie_color
	_hi_line.hide()
	set_side_view(false)
	_play(&"walk")


## Injects the tuning values. Must be called before the first frame.
func setup(p_config: GameConfig) -> void:
	config = p_config
	var circle := CircleShape2D.new()
	circle.radius = config.player_hit_radius
	_shape.shape = circle
	skills.setup(config, $NodArea)


## Side view (landscape) or front view (portrait). Also keeps the art upright when
## the street is rotated.
func set_side_view(side: bool) -> void:
	_body.texture = side_body if side else front_body
	_hoodie.texture = side_hoodie if side else front_hoodie
	_visual.global_rotation = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _drag_index < 0 and not drag_filter.call(touch.position):
			_drag_index = touch.index
		elif not touch.pressed and touch.index == _drag_index:
			_drag_index = -1
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _drag_index:
			_pending_drag += drag.relative.dot(_lateral_axis())


func _process(delta: float) -> void:
	_animator.advance(delta)
	if _alive:
		_play_state_anim()
	_show_frame()
	if not _alive or config == null:
		_pending_drag = 0.0
		return
	var dx := _pending_drag * config.player_drag_sensitivity
	dx += InputActions.screen_vector().dot(_lateral_axis()) * config.player_keyboard_speed * delta
	_pending_drag = 0.0
	position.x = clampf(position.x + dx, config.player_min_x, config.player_max_x)
	position.y -= config.player_walk_speed * delta


## Called by a bubble that touched the player. Returns true when it counted as a hit
## (false when the hood blocked it).
func receive_bubble(bubble: Bubble) -> bool:
	if not _alive or skills.is_hood_up():
		return false
	bubble_hit.emit(bubble.talk_amount())
	_flash()
	return true


## The "...hi" moment: stop, show the forced greeting. Runs while the tree is paused.
func play_game_over() -> void:
	_alive = false
	_play(&"game_over")
	_hi_line.show()
	_hi_line.pivot_offset = _hi_line.size * Vector2(0.5, 1.0)
	_hi_line.scale = Vector2(0.2, 0.2)
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_hi_line, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _lateral_axis() -> Vector2:
	return ScreenLayout.lateral_axis(get_parent().global_rotation)


func _flash() -> void:
	if _flash_tween:
		_flash_tween.kill()
	_visual.modulate = Color(1.0, 0.55, 0.55)
	_flash_tween = create_tween()
	_flash_tween.tween_property(_visual, "modulate", Color.WHITE, 0.25)


func _play_state_anim() -> void:
	if skills.is_hood_up():
		_animator.play(&"hood_up")
	elif skills.is_nodding():
		_animator.play(&"nod")
	else:
		_animator.play(&"walk")


func _play(anim: StringName) -> void:
	_animator.play(anim)
	_show_frame()


func _show_frame() -> void:
	var f := _animator.frame()
	_body.frame = f
	_hoodie.frame = f
