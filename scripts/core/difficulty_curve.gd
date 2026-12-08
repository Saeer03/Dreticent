class_name DifficultyCurve
extends RefCounted
## Turns run time into difficulty values from GameConfig. Pure: give it a time,
## get numbers back.

enum Spawn { HI, QUESTION, GROUP }

var _config: GameConfig


func _init(config: GameConfig) -> void:
	_config = config


## 0.0 at the start of a run, 1.0 from [member GameConfig.difficulty_ramp_time] on.
func progress(t: float) -> float:
	if _config.difficulty_ramp_time <= 0.0:
		return 1.0
	return clampf(t / _config.difficulty_ramp_time, 0.0, 1.0)


func npc_spawn_interval(t: float) -> float:
	return lerpf(_config.npc_spawn_interval_start, _config.npc_spawn_interval_end, progress(t))


func npc_fire_interval(t: float) -> float:
	return lerpf(_config.npc_fire_interval_start, _config.npc_fire_interval_end, progress(t))


func bubble_speed_mult(t: float) -> float:
	return lerpf(_config.bubble_speed_mult_start, _config.bubble_speed_mult_end, progress(t))


func phone_interval(t: float) -> float:
	return lerpf(_config.phone_interval_start, _config.phone_interval_end, progress(t))


func is_unlocked(kind: Spawn, t: float) -> bool:
	match kind:
		Spawn.QUESTION:
			return t >= _config.unlock_question_at
		Spawn.GROUP:
			return t >= _config.unlock_group_at
	return true


func phone_unlocked(t: float) -> bool:
	return t >= _config.unlock_phone_at


## Picks what to spawn next. [param roll] is a uniform random number in [0, 1).
func pick_spawn(t: float, roll: float) -> Spawn:
	var weights := {Spawn.HI: 1.0}
	if is_unlocked(Spawn.QUESTION, t):
		weights[Spawn.QUESTION] = _config.question_npc_weight
	if is_unlocked(Spawn.GROUP, t):
		weights[Spawn.GROUP] = _config.group_weight
	var total := 0.0
	for w: float in weights.values():
		total += w
	var target := roll * total
	for kind: Spawn in [Spawn.HI, Spawn.QUESTION, Spawn.GROUP]:
		if not weights.has(kind):
			continue
		target -= weights[kind]
		if target < 0.0:
			return kind
	return Spawn.HI
