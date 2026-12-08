class_name GameConfig
extends Resource
## Every tunable gameplay number in one place. Values live in res://config/difficulty.tres;
## edit them in the Inspector to balance the game. Distances are in pixels of the
## 1080x1920 base resolution, times in seconds.

@export_group("Player")
## Upward walking speed (px/s): how fast the street scrolls.
@export var player_walk_speed: float = 300.0
## Horizontal move per pixel of finger drag.
@export var player_drag_sensitivity: float = 1.0
## Horizontal speed when using arrow keys / A-D (browser on PC).
@export var player_keyboard_speed: float = 950.0
## Leftmost and rightmost x the player can stand on.
@export var player_min_x: float = 120.0
@export var player_max_x: float = 960.0
## Radius of the player's hit circle.
@export var player_hit_radius: float = 46.0

@export_group("Camera")
## How far below the screen centre the player sits (px). Bigger = more look-ahead.
@export var camera_player_offset_y: float = 560.0

@export_group("Talk Meter")
## The meter is full (game over) at this value.
@export var talk_max: float = 100.0

@export_group("Spawning")
## Quiet time at the start of a run before the first NPC.
@export var first_spawn_delay: float = 1.2
## Seconds between NPC spawns at the start of a run.
@export var npc_spawn_interval: float = 1.7
## NPCs spawn this far above the top edge of the screen.
@export var npc_spawn_margin_y: float = 160.0
## x range of the left and right sidewalks where NPCs stand.
@export var npc_left_x_range: Vector2 = Vector2(60.0, 170.0)
@export var npc_right_x_range: Vector2 = Vector2(910.0, 1020.0)
## Objects this far below the bottom edge are removed.
@export var despawn_margin_y: float = 260.0

@export_group("NPC")
## Delay between an NPC coming on screen and its first bubble.
@export var npc_first_shot_delay: float = 0.35
## Seconds between bubbles from one NPC.
@export var npc_fire_interval: float = 2.4
## NPCs only talk while at least this far above the player (they talk ahead, not behind).
@export var npc_min_lead_y: float = 140.0

@export_group("Hi Bubble")
## Speed of a "Hi" bubble (px/s).
@export var hi_speed: float = 380.0
## Talk Meter gained when a "Hi" bubble hits.
@export var hi_talk: float = 14.0
## Random aim error (degrees, +/-) so bubbles are dodgeable but not trivially.
@export var hi_aim_spread_deg: float = 7.0
## Hit circle radius of the bubble.
@export var hi_radius: float = 34.0

@export_group("Game Over")
## Length of the "...hi" moment before the results panel appears.
@export var game_over_reveal_delay: float = 1.1
