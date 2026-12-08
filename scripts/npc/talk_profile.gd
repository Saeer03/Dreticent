class_name TalkProfile
extends RefCounted
## How one NPC talks: which bubble, how often, how many at once. Built by the
## spawner from GameConfig and the current difficulty.

var bubble_scene: PackedScene
var spec: BubbleSpec
var fire_interval: float
var speed_mult: float
## Bubbles per volley, fanned out over [member burst_spread] radians.
var burst_count: int = 1
var burst_spread: float = 0.0


func _init(p_scene: PackedScene, p_spec: BubbleSpec, p_fire_interval: float, p_speed_mult: float,
		p_burst_count: int = 1, p_burst_spread: float = 0.0) -> void:
	bubble_scene = p_scene
	spec = p_spec
	fire_interval = p_fire_interval
	speed_mult = p_speed_mult
	burst_count = p_burst_count
	burst_spread = p_burst_spread
