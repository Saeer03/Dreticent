class_name Bubble
extends Area2D
## A speech bubble flying through street space. Its [BubbleSpec] sets speed, Talk
## Meter damage, size, homing and lifetime, so one script serves every bubble type;
## each type's scene only changes the art. Pops when it reaches the player (whether
## or not the hood blocked it), when its lifetime ends, or when nodded away.

var spec: BubbleSpec
var speed: float = 0.0
var direction: Vector2 = Vector2.DOWN

var _view: RunView
var _despawn_margin: float = 0.0
var _target: Node2D
var _age: float = 0.0

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _sprite: Node2D = $Sprite2D


func _ready() -> void:
	area_entered.connect(_on_area_entered)


## Sets the bubble flying. Call after adding it to the tree. [param target] is only
## needed for homing bubbles.
func launch(p_direction: Vector2, p_spec: BubbleSpec, speed_mult: float, p_view: RunView,
		p_despawn_margin: float, target: Node2D = null) -> void:
	spec = p_spec
	direction = p_direction.normalized()
	speed = spec.speed * speed_mult
	_view = p_view
	_despawn_margin = p_despawn_margin
	_target = target
	var circle := CircleShape2D.new()
	circle.radius = spec.radius
	_shape.shape = circle


func talk_amount() -> float:
	return spec.talk


func is_nod_poppable() -> bool:
	return spec.nod_poppable


func _process(delta: float) -> void:
	_sprite.global_rotation = 0.0
	if spec == null:
		return
	_age += delta
	if spec.lifetime > 0.0 and _age >= spec.lifetime:
		pop()
		return
	_move(delta)
	if _view and not _view.street_rect().grow(_despawn_margin).has_point(position):
		queue_free()


func _move(delta: float) -> void:
	if spec.homing_deg_per_sec > 0.0 and is_instance_valid(_target):
		var desired := (_target.position - position).normalized()
		direction = Aim.turn_toward(direction, desired, deg_to_rad(spec.homing_deg_per_sec) * delta)
	position += direction * speed * delta


## Breaks the bubble. Effects hook in here later.
func pop() -> void:
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area is Player:
		(area as Player).receive_bubble(self)
		pop()
