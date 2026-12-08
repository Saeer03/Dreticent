class_name InputActions
extends RefCounted
## Registers the keyboard actions used on PC/browser. Kept in code so project.godot
## stays free of hand-serialized InputEvent objects.

const MOVE_LEFT := &"move_left"
const MOVE_RIGHT := &"move_right"
const MOVE_UP := &"move_up"
const MOVE_DOWN := &"move_down"


static func ensure_defaults() -> void:
	_ensure(MOVE_LEFT, [KEY_LEFT, KEY_A])
	_ensure(MOVE_RIGHT, [KEY_RIGHT, KEY_D])
	_ensure(MOVE_UP, [KEY_UP, KEY_W])
	_ensure(MOVE_DOWN, [KEY_DOWN, KEY_S])


## Arrow/WASD direction on screen (not normalized per axis).
static func screen_vector() -> Vector2:
	return Input.get_vector(MOVE_LEFT, MOVE_RIGHT, MOVE_UP, MOVE_DOWN)


static func _ensure(action: StringName, keys: Array[Key]) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for key: Key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
