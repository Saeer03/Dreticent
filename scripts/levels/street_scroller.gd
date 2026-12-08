class_name StreetScroller
extends Node2D
## Endless street background: lines up just enough copies of [member tile_texture]
## to cover what the camera sees, every frame.

@export var tile_texture: Texture2D
## World x of the tile's left edge. The tile is wider than 1080 so wide screens
## (PC browser, tablets) still see shop fronts at the sides.
@export var tile_origin_x: float = -270.0

var _camera: Camera2D
var _tiles: Array[Sprite2D] = []


func setup(p_camera: Camera2D) -> void:
	_camera = p_camera


func _process(_delta: float) -> void:
	if _camera == null or tile_texture == null:
		return
	var view := ViewBounds.of(_camera)
	var tile_h := float(tile_texture.get_height())
	var needed := ceili(view.size.y / tile_h) + 1
	while _tiles.size() < needed:
		var sprite := Sprite2D.new()
		sprite.texture = tile_texture
		sprite.centered = false
		add_child(sprite)
		_tiles.append(sprite)
	var first := floori(view.position.y / tile_h)
	for i in _tiles.size():
		_tiles[i].position = Vector2(tile_origin_x, (first + i) * tile_h)
