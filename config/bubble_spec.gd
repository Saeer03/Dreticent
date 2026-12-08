class_name BubbleSpec
extends Resource
## Stats for one kind of speech bubble. Edited inside difficulty.tres.

## Base speed (px/s). Multiplied by the difficulty's speed factor when fired.
@export var speed: float = 120.0
## Talk Meter gained on a hit.
@export var talk: float = 10.0
## Hit circle radius.
@export var radius: float = 8.0
## Random aim error, +/- degrees.
@export var aim_spread_deg: float = 6.0
## Whether a Nod pops it. Big bubbles ("?") cannot be nodded away.
@export var nod_poppable: bool = true
## Seconds before it fades on its own (0 = only when off screen).
@export var lifetime: float = 0.0
## Homing turn rate in degrees per second (0 = flies straight).
@export var homing_deg_per_sec: float = 0.0
