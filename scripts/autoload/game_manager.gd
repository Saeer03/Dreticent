extends Node
## Global run state for Dreticent: the config, the Talk Meter, the score and the
## run lifecycle. Scenes talk to it through its methods and listen to its signals;
## it never reaches into scenes itself.

signal run_started
signal run_ended(final_score: int)
signal score_changed(score: int)
signal talk_changed(value: float, max_value: float)

enum State { IDLE, PLAYING, OVER }

const CONFIG_PATH := "res://config/difficulty.tres"

var config: GameConfig
var state: State = State.IDLE
## Seconds survived in the current run.
var elapsed: float = 0.0
var best_score: int = 0

var _meter: TalkMeter
var _last_score: int = -1


func _ready() -> void:
	config = load(CONFIG_PATH) as GameConfig
	assert(config != null, "Missing GameConfig at %s" % CONFIG_PATH)
	_meter = TalkMeter.new(config.talk_max)
	InputActions.ensure_defaults()


func _process(delta: float) -> void:
	if state != State.PLAYING:
		return
	elapsed += delta
	var current := score()
	if current != _last_score:
		_last_score = current
		score_changed.emit(current)


## Starts a fresh run. Called by the game scene when it loads.
func start_run() -> void:
	_meter = TalkMeter.new(config.talk_max)
	elapsed = 0.0
	_last_score = -1
	state = State.PLAYING
	run_started.emit()
	talk_changed.emit(_meter.value, _meter.max_value)


## Seconds survived in silence, as shown to the player.
func score() -> int:
	return int(elapsed)


func is_playing() -> bool:
	return state == State.PLAYING


func talk_ratio() -> float:
	return _meter.ratio()


## A bubble got through: raise the Talk Meter and end the run when it is full.
func add_talk(amount: float) -> void:
	if state != State.PLAYING:
		return
	_meter.add(amount)
	talk_changed.emit(_meter.value, _meter.max_value)
	if _meter.is_full():
		_end_run()


## Calms the Talk Meter down (quiet zones).
func reduce_talk(amount: float) -> void:
	if state != State.PLAYING:
		return
	_meter.reduce(amount)
	talk_changed.emit(_meter.value, _meter.max_value)


## Instant restart: unpause and reload the current scene, which starts a new run.
func retry() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _end_run() -> void:
	state = State.OVER
	var final_score := score()
	best_score = maxi(best_score, final_score)
	run_ended.emit(final_score)
