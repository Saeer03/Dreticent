class_name SkillCooldown
extends RefCounted
## A skill that is active for [member duration] seconds and can be used again
## [member cooldown] seconds after it was triggered. Pure timing logic.

var duration: float
var cooldown: float

var _active_left: float = 0.0
var _cooldown_left: float = 0.0


func _init(p_duration: float, p_cooldown: float) -> void:
	duration = p_duration
	cooldown = maxf(p_cooldown, p_duration)


## Triggers the skill if it is ready. Returns whether it fired.
func try_activate() -> bool:
	if not is_ready():
		return false
	_active_left = duration
	_cooldown_left = cooldown
	return true


func advance(delta: float) -> void:
	_active_left = maxf(_active_left - delta, 0.0)
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)


func is_active() -> bool:
	return _active_left > 0.0


func is_ready() -> bool:
	return _cooldown_left <= 0.0


## 1.0 right after use, falling to 0.0 when ready again.
func cooldown_ratio() -> float:
	if cooldown <= 0.0:
		return 0.0
	return _cooldown_left / cooldown
