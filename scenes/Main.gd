extends Control
# res://scenes/Main.gd — Full visual game UI, built programmatically.

# --- Palette ---
const C_CYAN   := Color(0.0,  0.85, 0.85)
const C_GREEN  := Color(0.15, 0.85, 0.15)
const C_YELLOW := Color(0.90, 0.85, 0.10)
const C_RED    := Color(0.95, 0.15, 0.15)
const C_DARK   := Color(0.04, 0.04, 0.06)
const C_PANEL  := Color(0.06, 0.08, 0.11)
const C_BORDER := Color(0.0,  0.50, 0.50)

# --- UI references ---
var camera: Camera2D
var name_lbl: Label
var origin_lbl: Label
var type_lbl: Label
var clue_lbl: RichTextLabel
var portrait_color: ColorRect
var portrait_tex: TextureRect      # Displays the actual character sprite
var portrait_scan: ColorRect       # animated scan-line inside portrait
var pressure_fill: ColorRect
var pressure_pct: Label
var score_val: Label
var round_val: Label
var timer_lbl: Label
var accept_btn: Button
var quarantine_btn: Button
var eject_btn: Button
var red_alarm: ColorRect
var feedback_lbl: Label
var warn_left: ColorRect
var warn_right: ColorRect
var restart_btn: Button
var title_lbl: Label
var bg_rect: ColorRect             # tintable background

# --- Runtime state ---
var current_suspect: Dictionary = {}
var timer_val: float = 0.0
var is_timer_on: bool = false
var is_panic: bool = false
var alarm_t: float = 0.0
var portrait_scan_y: float = 0.0
var crt_material: ShaderMaterial
var feedback_tw: Tween
var title_tw: Tween
var PRESSURE_BAR_H: float = 0.0   # set after layout

func _ready() -> void:
	_build_scene()
	_connect_signals()
	GameManager.start_game()
	_spawn_next()

# ============================================================
# SCENE BUILDER
# ============================================================
func _build_scene() -> void:
	# Camera for shake
	camera = Camera2D.new()
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(camera)
	VisualEffects.camera = camera

	# Background
	bg_rect = ColorRect.new()
	_full(bg_rect); bg_rect.color = C_DARK
	bg_rect.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg_rect)

	# Background art — safe load: skip if not yet imported by Godot
	var _bg_tex = load("res://assets/sprites/desk_background.png") if ResourceLoader.exists("res://assets/sprites/desk_background.png") else null
	if _bg_tex != null:
		var bg_img = TextureRect.new()
		_full(bg_img)
		bg_img.texture = _bg_tex
		bg_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_img.modulate.a = 0.18
		bg_img.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(bg_img)

	# Margin
	var margin = MarginContainer.new()
	_full(margin)
	for s in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_" + s, 22)
	add_child(margin)

	var root_v = VBoxContainer.new()
	root_v.size_flags_vertical = SIZE_EXPAND_FILL
	root_v.add_theme_constant_override("separation", 10)
	margin.add_child(root_v)

	_build_header(root_v)
	_build_middle(root_v)
	_build_timer_row(root_v)
	_build_buttons(root_v)
	_build_overlays()

	# CRT overlay (topmost)
	_build_crt()

func _build_header(parent: Control) -> void:
	var p = PanelContainer.new()
	p.custom_minimum_size.y = 52
	p.add_theme_stylebox_override("panel", _style(Color(0.03,0.03,0.06), C_CYAN, 1))
	parent.add_child(p)

	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)

	warn_left = _make_warn_light(); h.add_child(warn_left)

	score_val = Label.new()
	score_val.text = "SCORE: 0"
	score_val.add_theme_font_size_override("font_size", 22)
	score_val.add_theme_color_override("font_color", C_GREEN)
	score_val.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(score_val)

	title_lbl = Label.new()
	title_lbl.text = "◆  PRESSURE PROTOCOL  ◆"
	title_lbl.add_theme_font_size_override("font_size", 26)
	title_lbl.add_theme_color_override("font_color", C_CYAN)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(title_lbl)

	round_val = Label.new()
	round_val.text = "ROUND: 1"
	round_val.add_theme_font_size_override("font_size", 22)
	round_val.add_theme_color_override("font_color", C_YELLOW)
	round_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	round_val.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(round_val)

	warn_right = _make_warn_light(); h.add_child(warn_right)

func _build_middle(parent: Control) -> void:
	var h = HBoxContainer.new()
	h.size_flags_vertical = SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 14)
	parent.add_child(h)

	# Suspect dossier card
	var card = PanelContainer.new()
	card.size_flags_horizontal = SIZE_EXPAND_FILL
	card.size_flags_stretch_ratio = 3.0
	card.add_theme_stylebox_override("panel", _style(C_PANEL, C_CYAN, 2))
	h.add_child(card)

	var cm = MarginContainer.new()
	for s in ["left","right","top","bottom"]:
		cm.add_theme_constant_override("margin_" + s, 14)
	card.add_child(cm)

	var cv = VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	cm.add_child(cv)

	# Section label
	var sec = Label.new()
	sec.text = "▸ SUSPECT DOSSIER"
	sec.add_theme_font_size_override("font_size", 15)
	sec.add_theme_color_override("font_color", C_CYAN)
	cv.add_child(sec)

	# Portrait row
	var portrait_panel = PanelContainer.new()
	portrait_panel.custom_minimum_size = Vector2(0, 110)
	portrait_panel.add_theme_stylebox_override("panel", _style(Color(0.04,0.04,0.07), C_BORDER, 1))
	cv.add_child(portrait_panel)

	var ph = HBoxContainer.new()
	ph.add_theme_constant_override("separation", 12)
	portrait_panel.add_child(ph)

	# Portrait box
	var portrait_wrap = Control.new()
	portrait_wrap.custom_minimum_size = Vector2(88, 88)
	ph.add_child(portrait_wrap)

	portrait_color = ColorRect.new()
	portrait_color.set_anchors_preset(PRESET_FULL_RECT)
	portrait_color.color = Color(0.15, 0.28, 0.32)
	portrait_wrap.add_child(portrait_color)

	portrait_tex = TextureRect.new()
	portrait_tex.set_anchors_preset(PRESET_FULL_RECT)
	portrait_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait_wrap.add_child(portrait_tex)

	# Scan line inside portrait
	portrait_scan = ColorRect.new()
	portrait_scan.color = Color(0.0, 1.0, 1.0, 0.08)
	portrait_scan.size = Vector2(88, 6)
	portrait_wrap.add_child(portrait_scan)

	# Info column
	var iv = VBoxContainer.new()
	iv.size_flags_horizontal = SIZE_EXPAND_FILL
	iv.size_flags_vertical = SIZE_SHRINK_CENTER
	iv.add_theme_constant_override("separation", 5)
	ph.add_child(iv)

	name_lbl = _info_label("Name: ---", 22, Color.WHITE)
	origin_lbl = _info_label("Origin: ---", 18, Color(0.7,0.7,0.7))
	type_lbl = _info_label("Type: ---", 18, C_YELLOW)
	for lbl in [name_lbl, origin_lbl, type_lbl]:
		iv.add_child(lbl)

	# Notes
	var nh = Label.new()
	nh.text = "━━━  SYSTEM NOTES  ━━━"
	nh.add_theme_font_size_override("font_size", 15)
	nh.add_theme_color_override("font_color", C_YELLOW)
	nh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cv.add_child(nh)

	clue_lbl = RichTextLabel.new()
	clue_lbl.bbcode_enabled = true
	clue_lbl.size_flags_vertical = SIZE_EXPAND_FILL
	clue_lbl.add_theme_font_size_override("normal_font_size", 18)
	clue_lbl.add_theme_color_override("default_color", Color(0.88, 0.88, 0.65))
	clue_lbl.scroll_active = false
	cv.add_child(clue_lbl)

	# Pressure gauge
	var gp = PanelContainer.new()
	gp.custom_minimum_size.x = 120
	gp.add_theme_stylebox_override("panel", _style(C_PANEL, Color(0.6,0.1,0.1), 2))
	h.add_child(gp)

	var gm = MarginContainer.new()
	for s in ["left","right","top","bottom"]:
		gm.add_theme_constant_override("margin_" + s, 10)
	gp.add_child(gm)

	var gv = VBoxContainer.new()
	gv.add_theme_constant_override("separation", 8)
	gm.add_child(gv)

	var gt = Label.new()
	gt.text = "⚠ PRESSURE"
	gt.add_theme_font_size_override("font_size", 15)
	gt.add_theme_color_override("font_color", C_RED)
	gt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gv.add_child(gt)

	# Bar bg
	var bar_bg = ColorRect.new()
	bar_bg.color = Color(0.08, 0.08, 0.08)
	bar_bg.size_flags_vertical = SIZE_EXPAND_FILL
	bar_bg.size_flags_horizontal = SIZE_SHRINK_CENTER
	bar_bg.custom_minimum_size = Vector2(55, 180)
	gv.add_child(bar_bg)

	PRESSURE_BAR_H = 180.0
	pressure_fill = ColorRect.new()
	pressure_fill.color = C_GREEN
	pressure_fill.size = Vector2(55, 0)
	pressure_fill.position = Vector2(0, PRESSURE_BAR_H)
	bar_bg.add_child(pressure_fill)

	pressure_pct = Label.new()
	pressure_pct.text = "0%"
	pressure_pct.add_theme_font_size_override("font_size", 26)
	pressure_pct.add_theme_color_override("font_color", C_GREEN)
	pressure_pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gv.add_child(pressure_pct)

func _build_timer_row(parent: Control) -> void:
	var cc = CenterContainer.new()
	cc.custom_minimum_size.y = 52
	parent.add_child(cc)

	var tp = PanelContainer.new()
	tp.custom_minimum_size = Vector2(320, 48)
	tp.add_theme_stylebox_override("panel", _style(Color(0.06,0.03,0.03), C_YELLOW, 2))
	cc.add_child(tp)

	timer_lbl = Label.new()
	timer_lbl.text = "⏱  TIME: 15.0"
	timer_lbl.add_theme_font_size_override("font_size", 30)
	timer_lbl.add_theme_color_override("font_color", C_YELLOW)
	timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tp.add_child(timer_lbl)

func _build_buttons(parent: Control) -> void:
	var cc = CenterContainer.new()
	cc.custom_minimum_size.y = 68
	parent.add_child(cc)

	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 22)
	cc.add_child(h)

	accept_btn    = _make_btn("✔  ACCEPT",     C_GREEN,  Color(0.06,0.13,0.06))
	quarantine_btn = _make_btn("⚠  QUARANTINE", C_YELLOW, Color(0.13,0.11,0.04))
	eject_btn     = _make_btn("✖  EJECT",      C_RED,    Color(0.15,0.04,0.04))
	restart_btn   = _make_btn("↺  RESTART",    C_CYAN,   Color(0.04,0.09,0.09))
	restart_btn.visible = false

	for btn in [accept_btn, quarantine_btn, eject_btn, restart_btn]:
		h.add_child(btn)

func _build_overlays() -> void:
	# Red alarm
	red_alarm = ColorRect.new()
	_full(red_alarm)
	red_alarm.color = Color(1,0,0,0)
	red_alarm.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(red_alarm)
	VisualEffects.red_alarm = red_alarm

	# Feedback popup
	feedback_lbl = Label.new()
	feedback_lbl.text = ""
	feedback_lbl.add_theme_font_size_override("font_size", 52)
	feedback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_lbl.vertical_alignment   = VERTICAL_ALIGNMENT_CENTER
	_full(feedback_lbl)
	feedback_lbl.mouse_filter = MOUSE_FILTER_IGNORE
	feedback_lbl.modulate.a = 0.0
	add_child(feedback_lbl)

func _build_crt() -> void:
	if not ResourceLoader.exists("res://shaders/crt_terminal.gdshader"):
		return
	crt_material = ShaderMaterial.new()
	crt_material.shader = load("res://shaders/crt_terminal.gdshader")
	crt_material.set_shader_parameter("aberration",   1.5)
	crt_material.set_shader_parameter("scan_intensity", 0.10)
	crt_material.set_shader_parameter("flicker",      0.012)
	crt_material.set_shader_parameter("curvature",    6.0)
	crt_material.set_shader_parameter("vignette_str", 0.55)
	crt_material.set_shader_parameter("noise_amount", 0.015)

	var overlay = ColorRect.new()
	_full(overlay)
	overlay.material = crt_material
	overlay.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(overlay)
	VisualEffects.crt_material = crt_material

# ============================================================
# HELPERS
# ============================================================
func _full(c: Control) -> void:
	c.set_anchors_preset(PRESET_FULL_RECT)

func _style(bg: Color, border: Color, w: int) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg; s.border_color = border
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		s.set_border_width(side, w)
	s.corner_radius_top_left = 4; s.corner_radius_top_right = 4
	s.corner_radius_bottom_left = 4; s.corner_radius_bottom_right = 4
	s.content_margin_left = 8; s.content_margin_right = 8
	s.content_margin_top = 4; s.content_margin_bottom = 4
	return s

func _make_btn(lbl: String, col: Color, bg: Color) -> Button:
	var b = Button.new()
	b.text = lbl
	b.custom_minimum_size = Vector2(175, 58)
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_stylebox_override("normal",  _style(bg, col, 2))
	b.add_theme_stylebox_override("hover",   _style(bg.lightened(0.25), col.lightened(0.2), 3))
	b.add_theme_stylebox_override("pressed", _style(col.darkened(0.3), col, 2))
	b.add_theme_color_override("font_color",         col)
	b.add_theme_color_override("font_hover_color",   col.lightened(0.25))
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	return b

func _make_warn_light() -> ColorRect:
	var r = ColorRect.new()
	r.custom_minimum_size = Vector2(14, 14)
	r.color = Color(0.25, 0.0, 0.0)
	return r

func _info_label(txt: String, font_sz: int, col: Color) -> Label:
	var l = Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", font_sz)
	l.add_theme_color_override("font_color", col)
	return l

# ============================================================
# SIGNALS
# ============================================================
func _connect_signals() -> void:
	GameManager.score_changed.connect(_on_score)
	GameManager.round_advanced.connect(_on_round)
	GameManager.game_over_triggered.connect(_on_game_over)
	PressureManager.pressure_changed.connect(_on_pressure)
	PressureManager.panic_mode_entered.connect(_on_panic_entered)
	PressureManager.panic_mode_exited.connect(_on_panic_exited)
	accept_btn.pressed.connect(func(): _decide("ACCEPT"))
	quarantine_btn.pressed.connect(func(): _decide("QUARANTINE"))
	eject_btn.pressed.connect(func(): _decide("EJECT"))
	restart_btn.pressed.connect(_restart)

# ============================================================
# GAME LOOP
# ============================================================
func _spawn_next() -> void:
	current_suspect = SuspectGenerator.generate_suspect(GameManager.current_round)
	name_lbl.text   = "Name: %s %s" % [current_suspect.first_name, current_suspect.last_name]
	origin_lbl.text = "Origin: %s"  % current_suspect.origin
	type_lbl.text   = "Type: %s"    % current_suspect.type
	clue_lbl.text   = "[center]%s[/center]" % current_suspect.clue

	# Setup portrait sprite
	var tex = load("res://assets/sprites/suspect_portraits.png") if ResourceLoader.exists("res://assets/sprites/suspect_portraits.png") else null
	if tex:
		var index = current_suspect.portrait_index # 0 to 5
		var atlas = AtlasTexture.new()
		atlas.atlas = tex
		var cw = tex.get_width() / 3
		var ch = tex.get_height() / 2
		var px = (index % 3) * cw
		var py = (index / 3) * ch
		atlas.region = Rect2(px, py, cw, ch)
		portrait_tex.texture = atlas
		portrait_color.visible = false
	else:
		portrait_color.color = Color.from_hsv(randf(), 0.45, 0.32)
		portrait_color.visible = true

	# Animate portrait: flash bright, fade back
	var tw = create_tween()
	portrait_wrap.modulate = Color(2.0, 2.0, 2.0, 1.0)
	tw.tween_property(portrait_wrap, "modulate", Color.WHITE, 0.4)

	timer_val   = GameManager.get_current_timer_duration()
	is_timer_on = true

func _decide(choice: String) -> void:
	if not is_timer_on: return
	is_timer_on = false
	var imp = current_suspect.is_imposter
	var correct = false

	match choice:
		"ACCEPT":
			if imp:   PressureManager.add_pressure(40.0)
			else:     GameManager.add_score(100); PressureManager.relieve_pressure(5.0); correct = true
		"QUARANTINE":
			if imp:   GameManager.add_score(150); PressureManager.relieve_pressure(10.0); correct = true
			else:     PressureManager.add_pressure(15.0)
		"EJECT":
			if imp:   GameManager.add_score(200); PressureManager.relieve_pressure(15.0); correct = true
			else:     PressureManager.add_pressure(50.0)

	_show_feedback(correct)
	if not correct:
		VisualEffects.flash_wrong()

	GameManager.process_suspect()
	if GameManager.current_state == GameManager.GameState.PLAYING:
		_spawn_next()

func _show_feedback(correct: bool) -> void:
	if feedback_tw and feedback_tw.is_running(): feedback_tw.kill()
	feedback_lbl.text = "✔  CORRECT!" if correct else "✖  WRONG!"
	feedback_lbl.add_theme_color_override("font_color", C_GREEN if correct else C_RED)
	feedback_lbl.modulate.a = 1.0
	feedback_lbl.scale = Vector2(1.3, 1.3)
	feedback_tw = create_tween().set_parallel()
	feedback_tw.tween_property(feedback_lbl, "scale", Vector2.ONE, 0.15)
	feedback_tw.tween_property(feedback_lbl, "modulate:a", 0.0, 0.6).set_delay(0.25)

func _restart() -> void:
	for b in [accept_btn, quarantine_btn, eject_btn]:
		b.disabled = false
	restart_btn.visible = false
	is_panic = false
	VisualEffects.exit_panic()
	GameManager.start_game()
	_spawn_next()

# ============================================================
# PROCESS
# ============================================================
func _process(delta: float) -> void:
	# Timer
	if is_timer_on:
		timer_val -= delta
		if timer_val <= 0.0:
			timer_val   = 0.0
			is_timer_on = false
			PressureManager.add_pressure(30.0)
			GameManager.process_suspect()
			if GameManager.current_state == GameManager.GameState.PLAYING:
				_spawn_next()
		_update_timer()

	# Portrait scan line bounce
	if portrait_scan:
		portrait_scan_y += delta * 60.0
		if portrait_scan_y > 88.0: portrait_scan_y = -6.0
		portrait_scan.position.y = portrait_scan_y

	# Panic warning lights
	if is_panic:
		alarm_t += delta * 6.0
		var v = sin(alarm_t) * 0.5 + 0.5
		warn_left.color  = Color(v, 0, 0)
		warn_right.color = Color(v, 0, 0)
	else:
		warn_left.color  = Color(0.25, 0, 0)
		warn_right.color = Color(0.25, 0, 0)

func _update_timer() -> void:
	timer_lbl.text = "⏱  TIME: %.1f" % timer_val
	if timer_val < 4.0:
		timer_lbl.add_theme_color_override("font_color", C_RED)
		timer_lbl.visible = int(timer_val * 7) % 2 == 0
	else:
		timer_lbl.add_theme_color_override("font_color", C_YELLOW)
		timer_lbl.visible = true

# ============================================================
# CALLBACKS
# ============================================================
func _on_score(val: int) -> void:
	score_val.text = "SCORE: %d" % val

func _on_round(val: int) -> void:
	round_val.text = "ROUND: %d" % val

func _on_pressure(cur: float, mx: float) -> void:
	var pct = cur / mx
	pressure_pct.text = "%d%%" % int(pct * 100)

	# Bar height grows upward
	var h = pct * PRESSURE_BAR_H
	pressure_fill.position.y = PRESSURE_BAR_H - h
	pressure_fill.size.y = h

	# Color: green → yellow → red
	var col: Color
	if pct < 0.5:  col = C_GREEN.lerp(C_YELLOW, pct * 2.0)
	else:          col = C_YELLOW.lerp(C_RED, (pct - 0.5) * 2.0)
	pressure_fill.color = col
	pressure_pct.add_theme_color_override("font_color", col)

	# Drive CRT shader intensity
	VisualEffects.set_pressure_level(pct)

	# Background tint redder with pressure
	bg_rect.color = C_DARK.lerp(Color(0.12, 0.02, 0.02), pct * 0.7)

func _on_panic_entered() -> void:
	is_panic = true
	VisualEffects.enter_panic()

func _on_panic_exited() -> void:
	is_panic = false
	VisualEffects.exit_panic()

func _on_game_over() -> void:
	is_timer_on = false
	timer_lbl.visible = true
	is_panic = false
	VisualEffects.exit_panic()
	red_alarm.color = Color(1, 0, 0, 0.8)

	name_lbl.text   = "STATION MELTDOWN"
	name_lbl.add_theme_color_override("font_color", C_RED)
	origin_lbl.text = "All systems offline."
	type_lbl.text   = "Final Score: %d" % GameManager.score
	clue_lbl.text   = "[center][color=red]Catastrophic failure detected.[/color][/center]"
	timer_lbl.text  = "⏱  OFFLINE"

	for b in [accept_btn, quarantine_btn, eject_btn]:
		b.disabled = true

	# Intense death sequence
	VisualEffects.trigger_shake(30.0)
	if VisualEffects.crt_material:
		VisualEffects.crt_material.set_shader_parameter("aberration", 12.0)
		VisualEffects.crt_material.set_shader_parameter("noise_amount", 0.15)
	
	# Delay before restart is allowed
	await get_tree().create_timer(1.5).timeout
	restart_btn.visible = true
	red_alarm.color = Color(1, 0, 0, 0.42)
	VisualEffects.trigger_shake(0.0)
