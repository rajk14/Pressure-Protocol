extends Node
# res://autoloads/VisualEffects.gd
# Central hub for all CRT, glitch, shake, and pressure visual effects.

var crt_overlay: ColorRect
var red_alarm: ColorRect
var camera: Camera2D

# CRT shader material reference (set from Main.gd)
var crt_material: ShaderMaterial = null

# Shake state
var shake_strength: float = 0.0
var is_panic: bool = false
var alarm_t: float = 0.0

# Glitch state
var glitch_timer: float = 0.0
var glitch_interval: float = 4.0

func _process(delta: float) -> void:
	_process_shake(delta)
	_process_alarm(delta)
	_process_glitch(delta)

func _process_shake(delta: float) -> void:
	if not camera: return
	if shake_strength > 0.1:
		camera.offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
		if not is_panic:
			shake_strength = lerp(shake_strength, 0.0, delta * 7.0)
	else:
		if not is_panic:
			camera.offset = Vector2.ZERO

func _process_alarm(delta: float) -> void:
	if not red_alarm: return
	if is_panic:
		alarm_t += delta * 5.5
		red_alarm.color = Color(1.0, 0.0, 0.0, (sin(alarm_t) * 0.5 + 0.5) * 0.28)
		shake_strength = lerp(shake_strength, 8.0, delta * 3.0)

func _process_glitch(delta: float) -> void:
	if not crt_material: return
	glitch_timer -= delta
	if glitch_timer <= 0:
		_trigger_glitch()
		glitch_timer = glitch_interval * randf_range(0.5, 1.5)

func _trigger_glitch() -> void:
	if not crt_material: return
	# Spike chromatic aberration briefly
	var old_ab = crt_material.get_shader_parameter("aberration")
	crt_material.set_shader_parameter("aberration", randf_range(4.0, 10.0))
	await get_tree().create_timer(0.05).timeout
	crt_material.set_shader_parameter("aberration", old_ab)

func set_pressure_level(normalized: float) -> void:
	if not crt_material: return
	# Scale CRT intensity with pressure
	var ab = lerp(1.0, 4.0, normalized)
	var flicker = lerp(0.01, 0.06, normalized)
	var noise = lerp(0.01, 0.08, normalized)
	crt_material.set_shader_parameter("aberration", ab)
	crt_material.set_shader_parameter("flicker", flicker)
	crt_material.set_shader_parameter("noise_amount", noise)
	# Glitch more frequently at high pressure
	glitch_interval = lerp(6.0, 0.8, normalized)

func trigger_shake(strength: float) -> void:
	shake_strength = max(shake_strength, strength)

func enter_panic() -> void:
	is_panic = true
	if crt_material:
		crt_material.set_shader_parameter("curvature", 4.0)

func exit_panic() -> void:
	is_panic = false
	shake_strength = 0.0
	if camera: camera.offset = Vector2.ZERO
	if red_alarm: red_alarm.color = Color(1, 0, 0, 0)
	if crt_material:
		crt_material.set_shader_parameter("curvature", 6.0)

func flash_wrong() -> void:
	trigger_shake(16.0)
	if red_alarm:
		red_alarm.color = Color(1.0, 0.0, 0.0, 0.45)
		var tw = red_alarm.create_tween()
		tw.tween_property(red_alarm, "color:a", 0.0, 0.35)
