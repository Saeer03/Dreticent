class_name PlayerSkills
extends Node
## Dr. Reticent's two skills. Hood Up blocks every bubble for a moment; Nod pops the
## small bubbles around him (not the big "?" ones). Triggered by the HUD buttons or
## the keyboard (Q / Space = hood, E / F = nod).

signal hood_raised
signal nodded(popped: int)

var hood: SkillCooldown
var nod: SkillCooldown

var _nod_area: Area2D


func setup(config: GameConfig, nod_area: Area2D) -> void:
	hood = SkillCooldown.new(config.hood_duration, config.hood_cooldown)
	nod = SkillCooldown.new(config.nod_pose_time, config.nod_cooldown)
	_nod_area = nod_area
	var circle := CircleShape2D.new()
	circle.radius = config.nod_radius
	(nod_area.get_node("CollisionShape2D") as CollisionShape2D).shape = circle


func _process(delta: float) -> void:
	if hood == null:
		return
	hood.advance(delta)
	nod.advance(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.SKILL_HOOD):
		use_hood()
	elif event.is_action_pressed(InputActions.SKILL_NOD):
		use_nod()


func is_hood_up() -> bool:
	return hood != null and hood.is_active()


func is_nodding() -> bool:
	return nod != null and nod.is_active()


func use_hood() -> bool:
	if hood == null or not GameManager.is_playing() or not hood.try_activate():
		return false
	hood_raised.emit()
	return true


func use_nod() -> bool:
	if nod == null or not GameManager.is_playing() or not nod.try_activate():
		return false
	var popped := 0
	for area in _nod_area.get_overlapping_areas():
		if area is Bubble and (area as Bubble).is_nod_poppable():
			(area as Bubble).pop()
			popped += 1
	nodded.emit(popped)
	return true
