class_name PhoneRinger
extends Node
## Once unlocked, rings the player's phone every few seconds: a warning sign at a
## screen edge, then a very fast bubble from off screen on that side.

@export var warning_scene: PackedScene
@export var phone_bubble_scene: PackedScene

var config: GameConfig

var _curve: DifficultyCurve
var _parent: Node
var _target: Node2D
var _view: RunView
var _timer: float = -1.0


func setup(p_config: GameConfig, curve: DifficultyCurve, parent: Node, target: Node2D, view: RunView) -> void:
	config = p_config
	_curve = curve
	_parent = parent
	_target = target
	_view = view


func _process(delta: float) -> void:
	if config == null or not GameManager.is_playing():
		return
	var t := GameManager.elapsed
	if not _curve.phone_unlocked(t):
		return
	if _timer < 0.0:
		_timer = _curve.phone_interval(t) * 0.5
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = _curve.phone_interval(t)
	if GameManager.is_talk_muted():
		return
	var warning := warning_scene.instantiate() as PhoneWarning
	warning.setup(config, _target, _parent, _view, phone_bubble_scene, _curve.bubble_speed_mult(t),
			-1 if randf() < 0.5 else 1)
	_parent.add_child(warning)
