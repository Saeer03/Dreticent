class_name FrameAnimator
extends RefCounted
## Plays named frame sequences from a sprite sheet. Pure timing logic; the owner copies
## [method frame] into its Sprite2D(s) every frame.

## Animation name -> {"frames": Array[int], "fps": float, "loop": bool}
var _anims: Dictionary
var _current: StringName = &""
var _time: float = 0.0


func _init(anims: Dictionary) -> void:
	_anims = anims


## Starts [param anim] from its first frame, unless it is already playing.
func play(anim: StringName) -> void:
	assert(_anims.has(anim), "Unknown animation %s" % anim)
	if anim == _current:
		return
	_current = anim
	_time = 0.0


func current() -> StringName:
	return _current


func advance(delta: float) -> void:
	_time += delta


## Sheet index of the frame to show now.
func frame() -> int:
	var anim: Dictionary = _anims[_current]
	var frames: Array = anim["frames"]
	var step := int(_time * float(anim["fps"]))
	if anim["loop"]:
		return frames[step % frames.size()]
	return frames[mini(step, frames.size() - 1)]
