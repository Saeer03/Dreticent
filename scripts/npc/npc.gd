class_name Npc
extends Node2D
## A chatty passer-by. Once on screen it fires [member bubble_scene] at the player
## every few seconds while it is still ahead of him, and frees itself once it has
## scrolled off the bottom.

## Cosmetic shirt colours, picked at random.
const SHIRT_COLORS: Array[Color] = [
	Color("#E0715A"), Color("#5AA0E0"), Color("#E0C05A"),
	Color("#7AC074"), Color("#B07AD0"), Color("#E08AB4"),
]

## The bubble this NPC says.
@export var bubble_scene: PackedScene
## Where the bubble leaves from, relative to the NPC (its mouth).
@export var mouth_offset: Vector2 = Vector2(0.0, -28.0)

var config: GameConfig

var _target: Node2D
var _bubble_parent: Node
var _camera: Camera2D
var _active: bool = false
var _shot_timer: float = 0.0

@onready var _shirt: Sprite2D = $Shirt


func _ready() -> void:
	_shirt.self_modulate = SHIRT_COLORS.pick_random()


## Injects what the NPC needs. [param bubble_parent] receives the fired bubbles.
func setup(p_config: GameConfig, p_target: Node2D, p_bubble_parent: Node, p_camera: Camera2D) -> void:
	config = p_config
	_target = p_target
	_bubble_parent = p_bubble_parent
	_camera = p_camera


func _process(delta: float) -> void:
	if config == null:
		return
	var view := ViewBounds.of(_camera)
	if global_position.y > view.end.y + config.despawn_margin_y:
		queue_free()
		return
	if not _active:
		if view.has_point(global_position):
			_active = true
			_shot_timer = config.npc_first_shot_delay
		return
	_shot_timer -= delta
	if _shot_timer <= 0.0 and global_position.y < _target.global_position.y - config.npc_min_lead_y:
		_fire()
		_shot_timer = config.npc_fire_interval


func _fire() -> void:
	var origin := global_position + mouth_offset
	var spread := deg_to_rad(randf_range(-config.hi_aim_spread_deg, config.hi_aim_spread_deg))
	var target_velocity := Vector2(0.0, -config.player_walk_speed)
	var aim := Aim.intercept(origin, config.hi_speed, _target.global_position, target_velocity).rotated(spread)
	var bubble := bubble_scene.instantiate() as Bubble
	_bubble_parent.add_child(bubble)
	bubble.global_position = origin
	bubble.launch(aim, config.hi_speed, config.hi_talk, config.hi_radius, _camera, config.despawn_margin_y)
