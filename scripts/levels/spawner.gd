class_name Spawner
extends Node
## Places NPCs on the sidewalks just above the top of the screen at a steady rhythm.

@export var npc_scene: PackedScene

var config: GameConfig

var _npc_parent: Node
var _bubble_parent: Node
var _target: Node2D
var _camera: Camera2D
var _timer: float = 0.0


func setup(p_config: GameConfig, p_npc_parent: Node, p_bubble_parent: Node,
		p_target: Node2D, p_camera: Camera2D) -> void:
	config = p_config
	_npc_parent = p_npc_parent
	_bubble_parent = p_bubble_parent
	_target = p_target
	_camera = p_camera
	_timer = config.first_spawn_delay


func _process(delta: float) -> void:
	if config == null or not GameManager.is_playing():
		return
	_timer -= delta
	if _timer <= 0.0:
		_spawn_npc()
		_timer += config.npc_spawn_interval


func _spawn_npc() -> void:
	var view := ViewBounds.of(_camera)
	var side: Vector2 = config.npc_left_x_range if randf() < 0.5 else config.npc_right_x_range
	var npc := npc_scene.instantiate() as Npc
	npc.position = Vector2(randf_range(side.x, side.y), view.position.y - config.npc_spawn_margin_y)
	npc.setup(config, _target, _bubble_parent, _camera)
	_npc_parent.add_child(npc)
