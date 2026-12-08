class_name Npc
extends Node2D
## A chatty passer-by on a sidewalk. Once in view it talks at the player following its
## [TalkProfile] while he is within talking range ahead, stays quiet while he wears
## headphones, and frees itself once left behind. Lives in street space.

## Cosmetic shirt colours, picked at random.
const SHIRT_COLORS: Array[Color] = [
	Color("#E0715A"), Color("#5AA0E0"), Color("#E0C05A"),
	Color("#7AC074"), Color("#B07AD0"), Color("#E08AB4"),
]

## Body sheets (2 frames: mouth closed, mouth open); one is picked at random.
@export var body_variants: Array[Texture2D] = []

var config: GameConfig

var _target: Node2D
var _bubble_parent: Node
var _view: RunView
var _profile: TalkProfile
var _active: bool = false
var _shot_timer: float = 0.0
var _mouth_timer: float = 0.0

@onready var _visual: Node2D = $Visual
@onready var _body: Sprite2D = $Visual/Body
@onready var _shirt: Sprite2D = $Visual/Shirt


func _ready() -> void:
	if not body_variants.is_empty():
		_body.texture = body_variants.pick_random()
	_shirt.self_modulate = SHIRT_COLORS.pick_random()


## Injects what the NPC needs. [param bubble_parent] receives the fired bubbles and
## must share this NPC's street space.
func setup(p_config: GameConfig, p_target: Node2D, p_bubble_parent: Node, p_view: RunView,
		p_profile: TalkProfile) -> void:
	config = p_config
	_target = p_target
	_bubble_parent = p_bubble_parent
	_view = p_view
	_profile = p_profile


func _process(delta: float) -> void:
	_visual.global_rotation = 0.0
	if config == null:
		return
	_mouth_timer = maxf(_mouth_timer - delta, 0.0)
	_body.frame = 1 if _mouth_timer > 0.0 else 0
	var view := _view.street_rect()
	if position.y > view.end.y + config.despawn_margin:
		queue_free()
		return
	if not _active:
		if view.has_point(position):
			_active = true
			_shot_timer = config.npc_first_shot_delay
		return
	_shot_timer -= delta
	if _shot_timer <= 0.0 and _in_talking_range() and not GameManager.is_talk_muted():
		_fire()
		_shot_timer = _profile.fire_interval


func _in_talking_range() -> bool:
	var lead := _target.position.y - position.y
	return lead >= config.npc_min_lead and lead <= config.npc_max_lead


func _fire() -> void:
	var spec := _profile.spec
	var speed := spec.speed * _profile.speed_mult
	var target_velocity := Vector2(0.0, -config.player_walk_speed)
	var aim := Aim.intercept(position, speed, _target.position, target_velocity)
	for dir in Aim.fan(aim, _profile.burst_count, _profile.burst_spread):
		var jitter := deg_to_rad(randf_range(-spec.aim_spread_deg, spec.aim_spread_deg))
		var bubble := _profile.bubble_scene.instantiate() as Bubble
		_bubble_parent.add_child(bubble)
		bubble.position = position
		bubble.launch(dir.rotated(jitter), spec, _profile.speed_mult, _view, config.despawn_margin, _target)
	_mouth_timer = config.npc_talk_frame_time
