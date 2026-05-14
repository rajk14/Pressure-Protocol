extends Node
# res://autoloads/GameManager.gd

signal game_started
signal game_over_triggered
signal score_changed(new_score)
signal round_advanced(new_round)

enum GameState { MENU, PLAYING, PAUSED, GAME_OVER }

var current_state: GameState = GameState.MENU
var score: int = 0
var current_round: int = 1
var suspects_processed: int = 0

# Configurable difficulty parameters
var base_time_per_suspect: float = 15.0
var min_time_per_suspect: float = 5.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # Ensure manager runs even when paused

func start_game() -> void:
	score = 0
	current_round = 1
	suspects_processed = 0
	current_state = GameState.PLAYING
	
	# Reset other global systems
	if PressureManager:
		PressureManager.reset_pressure()
		
	emit_signal("score_changed", score)
	emit_signal("round_advanced", current_round)
	emit_signal("game_started")

func add_score(points: int) -> void:
	if current_state != GameState.PLAYING: return
	score += points
	emit_signal("score_changed", score)

func process_suspect() -> void:
	suspects_processed += 1
	if suspects_processed % 5 == 0: # Advance round every 5 suspects
		current_round += 1
		emit_signal("round_advanced", current_round)

func trigger_game_over() -> void:
	if current_state == GameState.GAME_OVER: return
	current_state = GameState.GAME_OVER
	emit_signal("game_over_triggered")

func get_current_timer_duration() -> float:
	# Timer gets shorter as rounds progress, clamped to a minimum
	var time = base_time_per_suspect - (current_round * 0.5)
	return max(time, min_time_per_suspect)
