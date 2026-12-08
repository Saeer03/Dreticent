class_name GameOverScreen
extends CanvasLayer
## Results panel after the "...hi" moment. Runs while the tree is paused.

@onready var _root: Control = $Root
@onready var _panel: Control = %Panel
@onready var _score_label: Label = %ScoreLabel
@onready var _best_label: Label = %BestLabel
@onready var _retry_button: Button = %RetryButton


func _ready() -> void:
	_root.hide()
	_retry_button.pressed.connect(GameManager.retry)


func show_result(score: int, best: int) -> void:
	_score_label.text = "Silent for %ds" % score
	_best_label.text = ("New best!" if score >= best and score > 0 else "Best: %ds" % best)
	_root.show()
	_root.modulate.a = 0.0
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.85, 0.85)
	var tween := create_tween().set_parallel()
	tween.tween_property(_root, "modulate:a", 1.0, 0.25)
	tween.tween_property(_panel, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_retry_button.grab_focus()
