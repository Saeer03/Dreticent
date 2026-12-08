class_name StreetScroller
extends Node2D
## Endless street background, drawn in screen-aligned (unrotated) coordinates. Lines up
## just enough copies of the current orientation's tile to cover what the camera sees.

## Portrait tile: repeats vertically. Its left edge sits at [member portrait_origin_x].
@export var portrait_tile: Texture2D
## Wider than the 360 px street so wide screens still see shop fronts at the sides.
@export var portrait_origin_x: float = -90.0
## Landscape tile: repeats horizontally. Its top edge sits at [member landscape_origin_y].
@export var landscape_tile: Texture2D
## Facades and sky above the street, curb and road below it.
@export var landscape_origin_y: float = -300.0

var _camera: Camera2D
var _landscape: bool = false
var _tiles: Array[Sprite2D] = []


func setup(p_camera: Camera2D) -> void:
	_camera = p_camera


func set_landscape(landscape: bool) -> void:
	_landscape = landscape
	for tile in _tiles:
		tile.texture = _texture()


func _process(_delta: float) -> void:
	if _camera == null:
		return
	var view := RunView.global_rect(_camera)
	var tex := _texture()
	var step := float(tex.get_width() if _landscape else tex.get_height())
	var span := view.size.x if _landscape else view.size.y
	var start := view.position.x if _landscape else view.position.y
	var needed := ceili(span / step) + 1
	while _tiles.size() < needed:
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.centered = false
		add_child(sprite)
		_tiles.append(sprite)
	var first := floori(start / step)
	for i in _tiles.size():
		var along := (first + i) * step
		_tiles[i].position = Vector2(along, landscape_origin_y) if _landscape else Vector2(portrait_origin_x, along)


func _texture() -> Texture2D:
	return landscape_tile if _landscape else portrait_tile
