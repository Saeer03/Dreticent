class_name RunView
extends RefCounted
## What the camera currently shows, in street space. Spawning, despawning and "is
## this NPC on screen" all ask this, so they work unchanged in both orientations.

var _camera: Camera2D
var _space: Node2D


## [param space] is the node whose local coordinates are street space (the World).
func _init(camera: Camera2D, space: Node2D) -> void:
	_camera = camera
	_space = space


## Visible area in street space.
func street_rect() -> Rect2:
	return RunView.to_space(global_rect(_camera), _space.global_transform)


## Visible area in global (screen-aligned) coordinates.
static func global_rect(camera: Camera2D) -> Rect2:
	var size: Vector2 = camera.get_viewport_rect().size / camera.zoom
	return Rect2(camera.get_screen_center_position() - size * 0.5, size)


## Smallest rect in a space with transform [param space_xform] that holds [param rect].
static func to_space(rect: Rect2, space_xform: Transform2D) -> Rect2:
	var inv := space_xform.affine_inverse()
	var out := Rect2(inv * rect.position, Vector2.ZERO)
	out = out.expand(inv * Vector2(rect.end.x, rect.position.y))
	out = out.expand(inv * Vector2(rect.position.x, rect.end.y))
	return out.expand(inv * rect.end)
