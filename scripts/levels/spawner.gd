class_name Spawner
extends Node
## Places talkers just ahead of the visible area at a rhythm that speeds up over the
## run: single "Hi" NPCs, "?" askers once unlocked, then chatty groups. Never inside
## a quiet zone.

@export var npc_scene: PackedScene
@export var hi_bubble_scene: PackedScene
@export var question_bubble_scene: PackedScene
@export var small_bubble_scene: PackedScene

var config: GameConfig

var _curve: DifficultyCurve
var _npc_parent: Node
var _bubble_parent: Node
var _zone_parent: Node
var _target: Node2D
var _view: RunView
var _timer: float = 0.0


func setup(p_config: GameConfig, curve: DifficultyCurve, npc_parent: Node, bubble_parent: Node,
		zone_parent: Node, target: Node2D, view: RunView) -> void:
	config = p_config
	_curve = curve
	_npc_parent = npc_parent
	_bubble_parent = bubble_parent
	_zone_parent = zone_parent
	_target = target
	_view = view
	_timer = config.first_spawn_delay


func _process(delta: float) -> void:
	if config == null or not GameManager.is_playing():
		return
	_timer -= delta
	if _timer <= 0.0:
		var t := GameManager.elapsed
		_spawn(t)
		_timer += _curve.npc_spawn_interval(t)


func _spawn(t: float) -> void:
	var y := _view.street_rect().position.y - config.npc_spawn_margin
	var mult := _curve.bubble_speed_mult(t)
	var interval := _curve.npc_fire_interval(t)
	var side := _pick_side()
	match _curve.pick_spawn(t, randf()):
		DifficultyCurve.Spawn.QUESTION:
			var profile := TalkProfile.new(question_bubble_scene, config.question_bubble,
					interval * config.question_fire_interval_mult, mult)
			_spawn_npc(Vector2(randf_range(side.x, side.y), y), profile)
		DifficultyCurve.Spawn.GROUP:
			var profile := TalkProfile.new(small_bubble_scene, config.small_bubble,
					interval * config.group_fire_interval_mult, mult,
					config.group_burst_count, deg_to_rad(config.group_burst_spread_deg))
			for i in randi_range(config.group_size_min, config.group_size_max):
				_spawn_npc(Vector2(randf_range(side.x, side.y), y - i * config.group_spacing), profile)
		_:
			var profile := TalkProfile.new(hi_bubble_scene, config.hi_bubble, interval, mult)
			_spawn_npc(Vector2(randf_range(side.x, side.y), y), profile)


func _pick_side() -> Vector2:
	return config.npc_left_x_range if randf() < 0.5 else config.npc_right_x_range


func _spawn_npc(pos: Vector2, profile: TalkProfile) -> void:
	if _in_quiet_zone(pos.y):
		return
	var npc := npc_scene.instantiate() as Npc
	npc.position = pos
	npc.setup(config, _target, _bubble_parent, _view, profile)
	_npc_parent.add_child(npc)


func _in_quiet_zone(y: float) -> bool:
	for zone in _zone_parent.get_children():
		if zone is QuietZone and (zone as QuietZone).covers_y(y):
			return true
	return false
