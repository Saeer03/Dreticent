class_name Aim
extends RefCounted
## Aiming maths for bubbles.


## Direction a projectile of [param speed] fired from [param origin] must take to meet
## a target at [param target] moving with constant [param target_velocity].
## Falls back to aiming straight at the target when it cannot be caught.
static func intercept(origin: Vector2, speed: float, target: Vector2, target_velocity: Vector2) -> Vector2:
	var to_target := target - origin
	var a := target_velocity.length_squared() - speed * speed
	var b := 2.0 * to_target.dot(target_velocity)
	var c := to_target.length_squared()
	var t := -1.0
	if absf(a) < 0.0001:
		if absf(b) > 0.0001:
			t = -c / b
	else:
		var disc := b * b - 4.0 * a * c
		if disc >= 0.0:
			var root := sqrt(disc)
			var t1 := (-b - root) / (2.0 * a)
			var t2 := (-b + root) / (2.0 * a)
			t = minf(t1, t2) if minf(t1, t2) > 0.0 else maxf(t1, t2)
	if t <= 0.0:
		return to_target.normalized()
	return (to_target + target_velocity * t).normalized()


## Turns [param current] towards [param desired] by at most [param max_angle] radians.
static func turn_toward(current: Vector2, desired: Vector2, max_angle: float) -> Vector2:
	var angle := current.angle_to(desired)
	return current.rotated(clampf(angle, -max_angle, max_angle))


## [param count] directions fanned evenly over [param spread] radians around [param center].
static func fan(center: Vector2, count: int, spread: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if count <= 1:
		out.append(center)
		return out
	for i in count:
		out.append(center.rotated(lerpf(-spread * 0.5, spread * 0.5, float(i) / float(count - 1))))
	return out
