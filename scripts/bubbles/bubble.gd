class_name Bubble
extends Area2D
## Base for every speech bubble. Lives in street space and moves in a straight line by
## default; subclasses override [method _move] for other paths (homing, etc.). Pops
## when it reaches the player and frees itself once it leaves the view.

var talk_amount: float = 0.0
var speed: float = 0.0
var direction: Vector2 = Vector2.DOWN

var _view: RunView
var _despawn_margin: float = 0.0

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _sprite: Node2D = $Sprite2D


func _ready() -> void:
	area_entered.connect(_on_area_entered)


## Sets the bubble flying. Call after adding it to the tree.
func launch(p_direction: Vector2, p_speed: float, p_talk: float, p_radius: float,
		p_view: RunView, p_despawn_margin: float) -> void:
	direction = p_direction.normalized()
	speed = p_speed
	talk_amount = p_talk
	_view = p_view
	_despawn_margin = p_despawn_margin
	var circle := CircleShape2D.new()
	circle.radius = p_radius
	_shape.shape = circle


func _process(delta: float) -> void:
	_sprite.global_rotation = 0.0
	_move(delta)
	if _view and not _view.street_rect().grow(_despawn_margin).has_point(position):
		queue_free()


## Override for custom movement. Default: straight line.
func _move(delta: float) -> void:
	position += direction * speed * delta


## Breaks the bubble. Effects hook in here later.
func pop() -> void:
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area is Player:
		(area as Player).receive_bubble(talk_amount)
		pop()
