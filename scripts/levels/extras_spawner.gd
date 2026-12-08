class_name ExtrasSpawner
extends Node
## Places the rare good things just ahead of the visible area: headphone pickups in
## the middle of the street, and short quiet zones (park or library).

@export var headphones_scene: PackedScene
@export var quiet_zone_scene: PackedScene

var config: GameConfig

var _zone_parent: Node
var _pickup_parent: Node
var _view: RunView
var _headphones_timer: float = 0.0
var _zone_timer: float = 0.0


func setup(p_config: GameConfig, zone_parent: Node, pickup_parent: Node, view: RunView) -> void:
	config = p_config
	_zone_parent = zone_parent
	_pickup_parent = pickup_parent
	_view = view
	_headphones_timer = _jittered(config.headphones_interval, config.headphones_interval_jitter)
	_zone_timer = _jittered(config.quiet_zone_interval, config.quiet_zone_interval_jitter)


func _process(delta: float) -> void:
	if config == null or not GameManager.is_playing():
		return
	_headphones_timer -= delta
	if _headphones_timer <= 0.0:
		_headphones_timer = _jittered(config.headphones_interval, config.headphones_interval_jitter)
		_spawn_headphones()
	_zone_timer -= delta
	if _zone_timer <= 0.0:
		_zone_timer = _jittered(config.quiet_zone_interval, config.quiet_zone_interval_jitter)
		_spawn_zone()


func _ahead_y() -> float:
	return _view.street_rect().position.y - config.npc_spawn_margin


func _spawn_headphones() -> void:
	var pickup := headphones_scene.instantiate() as HeadphonesPickup
	pickup.position = Vector2(randf_range(config.player_min_x + 20.0, config.player_max_x - 20.0), _ahead_y())
	_pickup_parent.add_child(pickup)
	pickup.setup(config, _view)


func _spawn_zone() -> void:
	var zone := quiet_zone_scene.instantiate() as QuietZone
	_zone_parent.add_child(zone)
	var kind := QuietZone.Kind.PARK if randf() < 0.5 else QuietZone.Kind.LIBRARY
	zone.setup(config, _view, kind, _ahead_y() - config.quiet_zone_length)


static func _jittered(base: float, jitter: float) -> float:
	return maxf(base + randf_range(-jitter, jitter), 1.0)
