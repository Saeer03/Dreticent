extends Node2D
## The run scene: wires player, spawner, camera and UI together, applies the screen
## orientation (portrait: vertical street; landscape: side-scrolling street), follows
## the player with the camera, and stages the "...hi" game over.
##
## Debug (debug builds only): pass `-- --debug-game-over-at=<seconds>` to force a
## game over at that time, for screenshots of the game over screen.

@onready var _world: Node2D = $World
@onready var _player: Player = $World/Player
@onready var _zones: Node2D = $World/Zones
@onready var _pickups: Node2D = $World/Pickups
@onready var _npcs: Node2D = $World/NPCs
@onready var _bubbles: Node2D = $World/Bubbles
@onready var _camera: Camera2D = $Camera2D
@onready var _spawner: Spawner = $Spawner
@onready var _phone_ringer: PhoneRinger = $PhoneRinger
@onready var _extras: ExtrasSpawner = $Extras
@onready var _hud: Hud = $HUD
@onready var _street: StreetScroller = $Street
@onready var _game_over: GameOverScreen = $GameOver

var _config: GameConfig
var _view: RunView
var _landscape: bool = false
var _debug_game_over_at: float = -1.0


func _ready() -> void:
	# Runs after the player moves each frame, so the camera never lags a frame behind.
	process_priority = 10
	_config = GameManager.config
	_view = RunView.new(_camera, _world)
	var curve := DifficultyCurve.new(_config)
	_player.setup(_config)
	_player.bubble_hit.connect(GameManager.add_talk)
	_player.drag_filter = _hud.is_over_control
	_hud.setup(_player.skills)
	_street.setup(_camera)
	_spawner.setup(_config, curve, _npcs, _bubbles, _zones, _player, _view)
	_phone_ringer.setup(_config, curve, _bubbles, _player, _view)
	_extras.setup(_config, _zones, _pickups, _view)
	GameManager.run_ended.connect(_on_run_ended)
	get_viewport().size_changed.connect(_apply_orientation)
	_apply_orientation(true)
	_read_debug_args()
	GameManager.start_run()


func _process(_delta: float) -> void:
	_follow_player()
	if _debug_game_over_at >= 0.0 and GameManager.elapsed >= _debug_game_over_at:
		_debug_game_over_at = -1.0
		GameManager.add_talk(_config.talk_max)


func _apply_orientation(force: bool = false) -> void:
	var landscape := ScreenLayout.is_landscape(get_viewport().get_visible_rect().size)
	if landscape == _landscape and not force:
		return
	_landscape = landscape
	_world.rotation = ScreenLayout.world_rotation(landscape)
	_street.set_landscape(landscape)
	_player.set_side_view(landscape)
	_follow_player()


func _follow_player() -> void:
	var lead := _config.camera_lead_landscape if _landscape else _config.camera_lead_portrait
	var center_x := _config.camera_center_x_landscape if _landscape else _config.camera_center_x_portrait
	_camera.global_position = _world.to_global(Vector2(center_x, _player.position.y - lead))


func _on_run_ended(final_score: int) -> void:
	_player.play_game_over()
	get_tree().paused = true
	await get_tree().create_timer(_config.game_over_reveal_delay).timeout
	_game_over.show_result(final_score, GameManager.best_score)


func _read_debug_args() -> void:
	if not OS.is_debug_build():
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--debug-game-over-at="):
			_debug_game_over_at = arg.get_slice("=", 1).to_float()
