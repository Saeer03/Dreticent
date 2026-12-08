class_name Player
extends Area2D
## Dr. Reticent. Walks up the street on his own; the player steers him left and right
## by dragging a finger (or arrow keys / A-D on PC). Bubbles report hits through
## [method receive_bubble]; the player turns them into [signal bubble_hit].

## A bubble got through. The game scene forwards this to the Talk Meter.
signal bubble_hit(talk_amount: float)

## Tint applied to the grayscale hoodie layer (skins).
@export var hoodie_color: Color = Color(0.24, 0.27, 0.36)

var config: GameConfig

var _alive: bool = true
var _pending_drag_x: float = 0.0
var _flash_tween: Tween

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _visual: Node2D = $Visual
@onready var _body: AnimatedSprite2D = $Visual/Body
@onready var _hoodie: AnimatedSprite2D = $Visual/Hoodie
@onready var _hi_line: Control = $Visual/HiLine


func _ready() -> void:
	_hoodie.self_modulate = hoodie_color
	_hi_line.hide()
	_play(&"walk")


## Injects the tuning values. Must be called before the first frame.
func setup(p_config: GameConfig) -> void:
	config = p_config
	var circle := CircleShape2D.new()
	circle.radius = config.player_hit_radius
	_shape.shape = circle


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		_pending_drag_x += (event as InputEventScreenDrag).relative.x


func _process(delta: float) -> void:
	if not _alive or config == null:
		_pending_drag_x = 0.0
		return
	var dx := _pending_drag_x * config.player_drag_sensitivity
	dx += Input.get_axis(InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT) * config.player_keyboard_speed * delta
	_pending_drag_x = 0.0
	position.x = clampf(position.x + dx, config.player_min_x, config.player_max_x)
	position.y -= config.player_walk_speed * delta


## Called by a bubble that touched the player. Returns true when it counted as a hit.
func receive_bubble(talk_amount: float) -> bool:
	if not _alive:
		return false
	bubble_hit.emit(talk_amount)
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


func _flash() -> void:
	if _flash_tween:
		_flash_tween.kill()
	_visual.modulate = Color(1.0, 0.55, 0.55)
	_flash_tween = create_tween()
	_flash_tween.tween_property(_visual, "modulate", Color.WHITE, 0.25)


func _play(anim: StringName) -> void:
	_body.play(anim)
	_hoodie.play(anim)
