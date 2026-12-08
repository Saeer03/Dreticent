class_name GameConfig
extends Resource
## Every tunable gameplay number in one place. Values live in res://config/difficulty.tres;
## edit them in the Inspector to balance the game.
##
## Units: pixels of the 360x640 base resolution, seconds. Positions are in "street
## space": x runs across the street (lateral, 0..360), y runs along it and gets
## smaller as Dr. Reticent walks forward. Landscape just rotates this space.
##
## Difficulty: values named *_start / *_end move linearly from start to end over
## [member difficulty_ramp_time] seconds of a run, then stay at the end value.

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
@export var camera_lead_portrait: float = 190.0
## Portrait: street-space x the camera is centred on.
@export var camera_center_x_portrait: float = 180.0
## Landscape: look-ahead along the street (the player sits towards the left edge).
@export var camera_lead_landscape: float = 330.0
## Landscape: street-space x shown at the screen's vertical centre (facades show above).
@export var camera_center_x_landscape: float = 100.0

@export_group("Talk Meter")
## The meter is full (game over) at this value.
@export var talk_max: float = 100.0

@export_group("Difficulty")
## Seconds of a run until every *_end value is reached.
@export var difficulty_ramp_time: float = 150.0
## Seconds between NPC spawns.
@export var npc_spawn_interval_start: float = 1.9
@export var npc_spawn_interval_end: float = 0.75
## Seconds between one NPC's bubbles.
@export var npc_fire_interval_start: float = 2.6
@export var npc_fire_interval_end: float = 1.5
## Multiplier on every bubble's speed.
@export var bubble_speed_mult_start: float = 1.0
@export var bubble_speed_mult_end: float = 1.6
## Run time (s) when each threat first appears.
@export var unlock_question_at: float = 20.0
@export var unlock_group_at: float = 40.0
@export var unlock_phone_at: float = 60.0
## Spawn weights once unlocked (a plain "Hi" NPC always has weight 1).
@export var question_npc_weight: float = 0.35
@export var group_weight: float = 0.25

@export_group("Spawning")
## Quiet time at the start of a run before the first NPC.
@export var first_spawn_delay: float = 1.2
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
## NPCs only talk while at least this far ahead of the player...
@export var npc_min_lead: float = 45.0
## ...and no further ahead than this. Keeps landscape (which sees further) as hard as portrait.
@export var npc_max_lead: float = 470.0
## How long an NPC keeps its mouth open after talking.
@export var npc_talk_frame_time: float = 0.3
## "?" NPCs ask less often than they say hi (multiplier on the fire interval).
@export var question_fire_interval_mult: float = 1.6

@export_group("Group")
## NPCs per group.
@export var group_size_min: int = 3
@export var group_size_max: int = 4
## Distance between group members along the sidewalk.
@export var group_spacing: float = 26.0
## Bubbles per member per volley, fanned out over the spread angle.
@export var group_burst_count: int = 3
@export var group_burst_spread_deg: float = 34.0
## Multiplier on the fire interval for group members.
@export var group_fire_interval_mult: float = 1.3

@export_group("Phone Ring")
## Seconds between phone rings once unlocked.
@export var phone_interval_start: float = 9.0
@export var phone_interval_end: float = 4.5
## Warning sign time before the ring flies in.
@export var phone_warning_time: float = 0.9

@export_group("Bubbles")
@export var hi_bubble: BubbleSpec
@export var question_bubble: BubbleSpec
@export var small_bubble: BubbleSpec
@export var phone_bubble: BubbleSpec

@export_group("Skills")
## Hood Up: blocks every bubble for this long...
@export var hood_duration: float = 2.0
## ...and can be used again this long after it was raised.
@export var hood_cooldown: float = 6.0
## Nod: pops small bubbles within this radius.
@export var nod_radius: float = 46.0
@export var nod_cooldown: float = 1.5
## How long the nod pose shows.
@export var nod_pose_time: float = 0.25

@export_group("Headphones")
## Average seconds between headphone pickups (rare), +/- the jitter.
@export var headphones_interval: float = 28.0
@export var headphones_interval_jitter: float = 6.0
## NPCs stay quiet this long after pickup.
@export var headphones_duration: float = 5.0
@export var headphones_radius: float = 14.0

@export_group("Quiet Zones")
## Average seconds between quiet zones (rare and short), +/- the jitter.
@export var quiet_zone_interval: float = 34.0
@export var quiet_zone_interval_jitter: float = 8.0
## Length of a zone along the street.
@export var quiet_zone_length: float = 240.0
## Talk Meter drained per second while inside.
@export var quiet_zone_drain_per_sec: float = 14.0

@export_group("Game Over")
## Length of the "...hi" moment before the results panel appears.
@export var game_over_reveal_delay: float = 1.1
