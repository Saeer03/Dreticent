class_name ViewBounds
extends RefCounted
## World-space rectangle the camera currently shows. Works with the "expand" aspect,
## where taller or wider screens see more of the world than the 1080x1920 base.


static func of(camera: Camera2D) -> Rect2:
	var size: Vector2 = camera.get_viewport_rect().size / camera.zoom
	return Rect2(camera.get_screen_center_position() - size * 0.5, size)
