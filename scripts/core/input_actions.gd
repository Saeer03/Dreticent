class_name InputActions
extends RefCounted
## Registers the keyboard actions used on PC/browser. Kept in code so project.godot
## stays free of hand-serialized InputEvent objects.

const MOVE_LEFT := &"move_left"
const MOVE_RIGHT := &"move_right"


static func ensure_defaults() -> void:
	_ensure(MOVE_LEFT, [KEY_LEFT, KEY_A])
	_ensure(MOVE_RIGHT, [KEY_RIGHT, KEY_D])


static func _ensure(action: StringName, keys: Array[Key]) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for key: Key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
