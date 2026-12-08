class_name GameConfig
extends Resource
## Every tunable gameplay number in one place. Values live in res://config/difficulty.tres;
## edit them in the Inspector to balance the game.
##
## Units: pixels of the 360x640 base resolution, seconds. Positions are in "street
## space": x runs across the street (lateral, 0..360), y runs along it and gets
## smaller as Dr. Reticent walks forward. Landscape just rotates this space.

@export_group("Player")
## Forward walking speed (px/s): how fast the street scrolls.
@export var player_walk_speed: float = 100.0
## Lateral move per pixel of finger drag.
@export var player_drag_sensitivity: float = 1.0
## Lateral speed with arrow keys / WASD (browser on PC).
@export var player_keyboard_speed: float = 320.0
## Lateral limits of where the player can walk.
@export var player_min_x: float = 40.0
@export var player_max_x: float = 320.0
## Radius of the player's hit circle.
@export var player_hit_radius: float = 14.0

@export_group("Camera")
## Portrait: distance from the player to the screen centre, along the street.
## Bigger = more look-ahead.
@export var camera_lead_portrait: float = 190.0
## Portrait: street-space x the camera is centred on.
@export var camera_center_x_portrait: float = 180.0
## Landscape: look-ahead along the street (the player sits towards the left edge).
@export var camera_lead_landscape: float = 330.0
## Landscape: street-space x shown at the screen's vertical centre. Lower than the
## street's middle so the building facades show above it.
@export var camera_center_x_landscape: float = 100.0

@export_group("Talk Meter")
## The meter is full (game over) at this value.
@export var talk_max: float = 100.0

@export_group("Spawning")
## Quiet time at the start of a run before the first NPC.
@export var first_spawn_delay: float = 1.2
## Seconds between NPC spawns at the start of a run.
@export var npc_spawn_interval: float = 1.7
## NPCs spawn this far ahead of the visible area.
@export var npc_spawn_margin: float = 50.0
## Lateral ranges of the two sidewalks where NPCs stand.
@export var npc_left_x_range: Vector2 = Vector2(20.0, 50.0)
@export var npc_right_x_range: Vector2 = Vector2(310.0, 340.0)
## Objects this far behind the visible area are removed.
@export var despawn_margin: float = 90.0

@export_group("NPC")
## Delay between an NPC coming into view and its first bubble.
@export var npc_first_shot_delay: float = 0.35
## Seconds between bubbles from one NPC.
@export var npc_fire_interval: float = 2.4
## NPCs only talk while at least this far ahead of the player.
@export var npc_min_lead: float = 45.0
## How long an NPC keeps its mouth open after talking.
@export var npc_talk_frame_time: float = 0.3

@export_group("Hi Bubble")
## Speed of a "Hi" bubble (px/s).
@export var hi_speed: float = 127.0
## Talk Meter gained when a "Hi" bubble hits.
@export var hi_talk: float = 14.0
## Random aim error (degrees, +/-) so bubbles are dodgeable but not trivially.
@export var hi_aim_spread_deg: float = 7.0
## Hit circle radius of the bubble.
@export var hi_radius: float = 10.0

@export_group("Game Over")
## Length of the "...hi" moment before the results panel appears.
@export var game_over_reveal_delay: float = 1.1
