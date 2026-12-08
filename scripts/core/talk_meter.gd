class_name TalkMeter
extends RefCounted
## How close Dr. Reticent is to being forced to talk. Pure logic: no nodes, no signals,
## so it can be unit-tested and owned by whoever runs the game.

var max_value: float
var value: float = 0.0


func _init(p_max_value: float) -> void:
	max_value = maxf(p_max_value, 0.001)


## Adds talk pressure. Negative amounts are ignored; use [method reduce] instead.
func add(amount: float) -> void:
	if amount <= 0.0:
		return
	value = minf(value + amount, max_value)


## Lowers the meter (quiet zones), never below zero.
func reduce(amount: float) -> void:
	if amount <= 0.0:
		return
	value = maxf(value - amount, 0.0)


func is_full() -> bool:
	return value >= max_value


## 0.0 (silent) to 1.0 (about to say "...hi").
func ratio() -> float:
	return value / max_value


func reset() -> void:
	value = 0.0
