class_name QuietZone
extends Area2D
## A short calm stretch of street (an empty park or a library) across the full street
## width. While the player is inside, the Talk Meter slowly drains. No NPCs spawn in it.
## Lives in street space: position.y is the zone's far edge (ahead), and it extends
## [member length] back toward the player.

enum Kind { PARK, LIBRARY }

@export var park_tile: Texture2D
@export var library_tile: Texture2D
@export var park_prop: Texture2D
@export var library_prop: Texture2D
@export var park_sign: Texture2D
@export var library_sign: Texture2D
## Street width covered by the zone.
@export var width: float = 360.0
## Distance between props along each edge.
@export var prop_spacing: float = 60.0
## Lateral positions of the two prop rows.
@export var prop_xs: Vector2 = Vector2(28.0, 332.0)

var length: float = 240.0

var _config: GameConfig
var _view: RunView
var _player_inside: bool = false

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _ground: Sprite2D = $Ground
@onready var _props: Node2D = $Props
@onready var _sign: Sprite2D = $Sign


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _on_area_entered(area: Area2D) -> void:
	if area is Player:
		_player_inside = true


func _on_area_exited(area: Area2D) -> void:
	if area is Player:
		_player_inside = false


## [param far_y]: street-space y of the zone's far (ahead) edge.
func setup(config: GameConfig, view: RunView, kind: Kind, far_y: float) -> void:
	_config = config
	_view = view
	length = config.quiet_zone_length
	position = Vector2(0.0, far_y)
	var park := kind == Kind.PARK
	_ground.texture = park_tile if park else library_tile
	_ground.region_rect = Rect2(0.0, 0.0, width, length)
	_sign.texture = park_sign if park else library_sign
	_sign.position = Vector2(width * 0.5, 0.0)
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width, length)
	_shape.shape = rect
	_shape.position = Vector2(width * 0.5, length * 0.5)
	var prop := park_prop if park else library_prop
	var y := prop_spacing * 0.5
	while y < length:
		for x in [prop_xs.x, prop_xs.y]:
			var sprite := Sprite2D.new()
			sprite.texture = prop
			sprite.position = Vector2(x, y)
			_props.add_child(sprite)
		y += prop_spacing


## Whether street-space [param y] lies inside the zone.
func covers_y(y: float) -> bool:
	return y >= position.y and y <= position.y + length


func _process(delta: float) -> void:
	_sign.global_rotation = 0.0
	if _config == null:
		return
	if _player_inside:
		GameManager.reduce_talk(_config.quiet_zone_drain_per_sec * delta)
	if position.y > _view.street_rect().end.y + _config.despawn_margin:
		queue_free()
