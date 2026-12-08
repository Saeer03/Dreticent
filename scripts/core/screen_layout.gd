class_name ScreenLayout
extends RefCounted
## Orientation rules. Gameplay always happens in street space (x across the street,
## y along it, forward = -y). Portrait shows street space as is; landscape rotates it
## a quarter turn clockwise, so "forward" points right and the street runs sideways.


static func is_landscape(screen_size: Vector2) -> bool:
	return screen_size.x > screen_size.y


## Rotation to give the World node (street space -> screen).
static func world_rotation(landscape: bool) -> float:
	return PI * 0.5 if landscape else 0.0


## Screen-space direction that moves the player across the street (+x in street space).
static func lateral_axis(world_rot: float) -> Vector2:
	return Vector2.RIGHT.rotated(world_rot)
