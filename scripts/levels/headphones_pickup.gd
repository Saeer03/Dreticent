class_name HeadphonesPickup
extends Area2D
## Rare pickup. Walking into it puts headphones on Dr. Reticent: nobody talks to him
## for a few seconds. Lives in street space.

## Bobbing height and speed of the floating icon.
@export var bob_height: float = 3.0
@export var bob_speed: float = 4.0

var _config: GameConfig
var _view: RunView
var _time: float = 0.0

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func setup(config: GameConfig, view: RunView) -> void:
	_config = config
	_view = view
	var circle := CircleShape2D.new()
	circle.radius = config.headphones_radius
	_shape.shape = circle


func _process(delta: float) -> void:
	_time += delta
	_sprite.global_rotation = 0.0
	_sprite.global_position = global_position + Vector2(0.0, sin(_time * bob_speed) * bob_height)
	if _config and position.y > _view.street_rect().end.y + _config.despawn_margin:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area is Player:
		GameManager.start_headphones(_config.headphones_duration)
		queue_free()
