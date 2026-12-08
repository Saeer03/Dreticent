class_name PhoneWarning
extends Node2D
## The "!" sign that blinks at the edge of the screen, level with the player, before a
## phone ring flies in from off screen on that side. Lives in street space.

## How fast the sign blinks (blinks per second).
@export var blink_rate: float = 8.0

var _config: GameConfig
var _target: Node2D
var _bubble_parent: Node
var _view: RunView
var _bubble_scene: PackedScene
var _speed_mult: float = 1.0
## -1 = comes from the low-x side of the street, +1 = from the high-x side.
var _side: int = -1
var _time_left: float = 0.0
## Distance from the screen edge to the sign.
var _edge_inset: float = 14.0

@onready var _sprite: Sprite2D = $Sprite2D


func setup(config: GameConfig, target: Node2D, bubble_parent: Node, view: RunView,
		bubble_scene: PackedScene, speed_mult: float, side: int) -> void:
	_config = config
	_target = target
	_bubble_parent = bubble_parent
	_view = view
	_bubble_scene = bubble_scene
	_speed_mult = speed_mult
	_side = side
	_time_left = config.phone_warning_time


func _ready() -> void:
	# Placed now, not on the first _process, so the first drawn frame is already at
	# the screen edge.
	if _config != null:
		_place(_view.street_rect())


func _process(delta: float) -> void:
	if _config == null:
		return
	var view := _view.street_rect()
	_place(view)
	_time_left -= delta
	if _time_left <= 0.0:
		_ring(view)
		queue_free()


## Keeps the sign at the screen edge, level with the player, upright and blinking.
## Each blink starts in the visible phase, so the warning shows from its first frame.
func _place(view: Rect2) -> void:
	var edge_x := view.position.x + _edge_inset if _side < 0 else view.end.x - _edge_inset
	position = Vector2(edge_x, _target.position.y)
	_sprite.global_rotation = 0.0
	var elapsed := _config.phone_warning_time - _time_left
	_sprite.visible = fmod(elapsed * blink_rate, 1.0) < 0.65


func _ring(view: Rect2) -> void:
	var spec := _config.phone_bubble
	var start_x := view.position.x - spec.radius * 2.0 if _side < 0 else view.end.x + spec.radius * 2.0
	var origin := Vector2(start_x, _target.position.y)
	var target_velocity := Vector2(0.0, -_config.player_walk_speed)
	var aim := Aim.intercept(origin, spec.speed * _speed_mult, _target.position, target_velocity)
	var bubble := _bubble_scene.instantiate() as Bubble
	_bubble_parent.add_child(bubble)
	bubble.position = origin
	bubble.launch(aim, spec, _speed_mult, _view, _config.despawn_margin + view.size.x)
