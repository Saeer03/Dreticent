class_name Hud
extends CanvasLayer
## In-run HUD: seconds of silence, the Talk Meter, the headphones timer and the two
## skill buttons with their cooldowns. Listens to GameManager; the buttons drive the
## [PlayerSkills] given to [method setup].

## Talk Meter fill colour when calm, and when about to burst.
@export var calm_color: Color = Color("#6CC6A0")
@export var danger_color: Color = Color("#E2574C")
## Button tint while the hood is up.
@export var active_color: Color = Color("#FFE48A")

var _skills: PlayerSkills
var _bar_tween: Tween
var _fill: StyleBoxFlat

@onready var _score_label: Label = %ScoreLabel
@onready var _talk_bar: ProgressBar = %TalkBar
@onready var _headphones_row: Control = %HeadphonesRow
@onready var _headphones_label: Label = %HeadphonesLabel
@onready var _hood_button: Button = %HoodButton
@onready var _nod_button: Button = %NodButton
@onready var _hood_cooldown: Control = %HoodCooldown
@onready var _nod_cooldown: Control = %NodCooldown


func _ready() -> void:
	# Own copy of the fill style so its colour can change without touching the scene file.
	_fill = (_talk_bar.get_theme_stylebox("fill") as StyleBoxFlat).duplicate()
	_talk_bar.add_theme_stylebox_override("fill", _fill)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.talk_changed.connect(_on_talk_changed)
	GameManager.headphones_changed.connect(_on_headphones_changed)
	_on_score_changed(0)
	_set_bar(0.0)
	_headphones_row.hide()


## Connects the skill buttons to the player's skills.
func setup(skills: PlayerSkills) -> void:
	_skills = skills
	_hood_button.pressed.connect(func() -> void: _skills.use_hood())
	_nod_button.pressed.connect(func() -> void: _skills.use_nod())


## Whether a screen position is on a HUD button (so a touch there must not steer).
func is_over_control(screen_pos: Vector2) -> bool:
	for button: Control in [_hood_button, _nod_button]:
		if button.get_global_rect().has_point(screen_pos):
			return true
	return false


func _process(_delta: float) -> void:
	if _skills == null or _skills.hood == null:
		return
	_show_cooldown(_hood_cooldown, _skills.hood.cooldown_ratio())
	_show_cooldown(_nod_cooldown, _skills.nod.cooldown_ratio())
	_hood_button.self_modulate = active_color if _skills.is_hood_up() else Color.WHITE


func _show_cooldown(shade: Control, ratio: float) -> void:
	shade.visible = ratio > 0.0
	shade.anchor_top = 1.0 - ratio


func _on_score_changed(score: int) -> void:
	_score_label.text = "%ds" % score


func _on_headphones_changed(seconds_left: float) -> void:
	_headphones_row.visible = seconds_left > 0.0
	_headphones_label.text = "%ds" % ceili(seconds_left)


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
