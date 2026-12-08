extends Node2D
## The run scene: wires player, spawner, camera and UI together, follows the player
## with the camera, and stages the "...hi" game over.
##
## Debug (debug builds only): pass `-- --debug-game-over-at=<seconds>` to force a
## game over at that time, for screenshots of the game over screen.

@onready var _player: Player = $World/Player
@onready var _npcs: Node2D = $World/NPCs
@onready var _bubbles: Node2D = $World/Bubbles
@onready var _camera: Camera2D = $Camera2D
@onready var _spawner: Spawner = $Spawner
@onready var _street: StreetScroller = $Street
@onready var _game_over: GameOverScreen = $GameOver

var _config: GameConfig
var _debug_game_over_at: float = -1.0


func _ready() -> void:
	# Runs after the player moves each frame, so the camera never lags a frame behind.
	process_priority = 10
	_config = GameManager.config
	_player.setup(_config)
	_player.bubble_hit.connect(GameManager.add_talk)
	_street.setup(_camera)
	_spawner.setup(_config, _npcs, _bubbles, _player, _camera)
	GameManager.run_ended.connect(_on_run_ended)
	_follow_player()
	_read_debug_args()
	GameManager.start_run()


func _process(_delta: float) -> void:
	_follow_player()
	if _debug_game_over_at >= 0.0 and GameManager.elapsed >= _debug_game_over_at:
		_debug_game_over_at = -1.0
		GameManager.add_talk(_config.talk_max)


func _follow_player() -> void:
	_camera.position = Vector2(540.0, _player.position.y - _config.camera_player_offset_y)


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
