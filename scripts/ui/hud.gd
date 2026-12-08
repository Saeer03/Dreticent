class_name Hud
extends CanvasLayer
## In-run HUD: seconds of silence and the Talk Meter. Listens to GameManager only.

## Talk Meter fill colour when calm, and when about to burst.
@export var calm_color: Color = Color("#6CC6A0")
@export var danger_color: Color = Color("#E2574C")

var _bar_tween: Tween
var _fill: StyleBoxFlat

@onready var _score_label: Label = %ScoreLabel
@onready var _talk_bar: ProgressBar = %TalkBar


func _ready() -> void:
	# Own copy of the fill style so its colour can change without touching the scene file.
	_fill = (_talk_bar.get_theme_stylebox("fill") as StyleBoxFlat).duplicate()
	_talk_bar.add_theme_stylebox_override("fill", _fill)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.talk_changed.connect(_on_talk_changed)
	_on_score_changed(0)
	_set_bar(0.0)


func _on_score_changed(score: int) -> void:
	_score_label.text = "%ds" % score


func _on_talk_changed(value: float, max_value: float) -> void:
	_talk_bar.max_value = max_value
	if _bar_tween:
		_bar_tween.kill()
	_bar_tween = create_tween()
	# Keeps animating after game over pauses the tree, so the final hit shows a full meter.
	_bar_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_bar_tween.tween_method(_set_bar, _talk_bar.value, value, 0.18).set_ease(Tween.EASE_OUT)


func _set_bar(value: float) -> void:
	_talk_bar.value = value
	_fill.bg_color = calm_color.lerp(danger_color, clampf(value / _talk_bar.max_value, 0.0, 1.0))
