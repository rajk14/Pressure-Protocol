extends Node
# res://autoloads/PressureManager.gd

signal pressure_changed(current_pressure, max_pressure)
signal panic_mode_entered
signal panic_mode_exited

var max_pressure: float = 100.0
var current_pressure: float = 0.0

var panic_threshold: float = 75.0 # When visual/audio distortion starts getting severe
var is_in_panic_mode: bool = false

func _ready() -> void:
	pass

func reset_pressure() -> void:
	current_pressure = 0.0
	is_in_panic_mode = false
	emit_signal("pressure_changed", current_pressure, max_pressure)
	emit_signal("panic_mode_exited")

func add_pressure(amount: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING: return
	
	current_pressure += amount
	current_pressure = clamp(current_pressure, 0.0, max_pressure)
	
	emit_signal("pressure_changed", current_pressure, max_pressure)
	
	_check_panic_state()
	
	if current_pressure >= max_pressure:
		GameManager.trigger_game_over()

func relieve_pressure(amount: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING: return
	
	current_pressure -= amount
	current_pressure = clamp(current_pressure, 0.0, max_pressure)
	
	emit_signal("pressure_changed", current_pressure, max_pressure)
	_check_panic_state()

func _check_panic_state() -> void:
	if current_pressure >= panic_threshold and not is_in_panic_mode:
		is_in_panic_mode = true
		emit_signal("panic_mode_entered")
	elif current_pressure < panic_threshold and is_in_panic_mode:
		is_in_panic_mode = false
		emit_signal("panic_mode_exited")

func get_pressure_normalized() -> float:
	return current_pressure / max_pressure
