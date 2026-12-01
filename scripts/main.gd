## Game flow and all the screens: title, room cards, HUD, pause, caught, ending.
extends Node

var state := "title"
var room: Room
var room_i := 0
var catches := 0
var room_catches := 0
var play_time := 0.0
var room_stars: Array = []
var story_box: Control
var ui: CanvasLayer
var title_box: Control
var hud: Control
var difficulty := "NORMAL"
var diff_buttons := {}
var energy_box: Control
var energy_fill: ColorRect
var energy_label: Label
var key_label: Label
var tip_panel: PanelContainer
var tip_label: Label
var toast_label: Label
var hover_label: Label
var info_label: Label
var card: Control
var card_title: Label
var card_sub: Label
var fade: ColorRect
var pause_box: Control
var end_box: Control
var end_text: Label
var _toast_t := 0.0
var _test := {}
var _frames := 0

func _ready() -> void:
	_inputs()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv := a.substr(2).split("=")
			_test[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_build_ui()
	if _test.has("bot"):
		var b = load("res://scripts/bot.gd").new(); add_child(b)
	elif _test.has("room"):
		start_game(int(_test.room))
	else:
		_show_title()

func _inputs() -> void:
	var map := {"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN],
		"back": [KEY_SPACE], "power": [KEY_E], "turn_l": [KEY_Q], "turn_r": [KEY_F], "restart": [KEY_R], "pause": [KEY_ESCAPE, KEY_P], "mute": [KEY_M], "throw": [KEY_T]}
	for act in map:
		if not InputMap.has_action(act): InputMap.add_action(act)
		for k in map[act]:
			var e := InputEventKey.new(); e.physical_keycode = k
			InputMap.action_add_event(act, e)

# ---------------------------------------------------------------- UI building
func _panel_style(bg: Color, radius := 18, border := Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.content_margin_left = 22; s.content_margin_right = 22; s.content_margin_top = 14; s.content_margin_bottom = 14
	if border.a > 0:
		s.set_border_width_all(3); s.border_color = border
	s.shadow_color = Color(0, 0, 0, 0.35); s.shadow_size = 10
	return s

func _label(text: String, size: int, col := Color.WHITE, outline := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if outline > 0:
		l.add_theme_constant_override("outline_size", outline)
		l.add_theme_color_override("font_outline_color", Color("1b1526"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 30)
	b.custom_minimum_size = Vector2(320, 64)
	b.add_theme_stylebox_override("normal", _panel_style(Color("f3c94b"), 16))
	b.add_theme_stylebox_override("hover", _panel_style(Color("ffe07a"), 16))
	b.add_theme_stylebox_override("pressed", _panel_style(Color("e0a92c"), 16))
	b.add_theme_stylebox_override("focus", _panel_style(Color("ffe07a"), 16, Color.WHITE))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, Color("2a1d10"))
	b.pressed.connect(func(): Sfx.play("tick", -2.0); cb.call())
	return b

func _build_ui() -> void:
	var vl := CanvasLayer.new(); vl.layer = 0; add_child(vl)
	var vig := ColorRect.new(); vig.set_anchors_preset(Control.PRESET_FULL_RECT); vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vs := Shader.new()
	vs.code = "shader_type canvas_item;\nvoid fragment(){ vec2 d = UV - 0.5; float v = smoothstep(0.45, 0.85, length(d * vec2(1.0, 0.8))); COLOR = vec4(0.05, 0.03, 0.08, v * 0.55); }"
	var vm := ShaderMaterial.new(); vm.shader = vs; vig.material = vm
	vl.add_child(vig)
	ui = CanvasLayer.new(); add_child(ui)
	# HUD
	hud = Control.new(); hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hud)
	info_label = _label("", 21, Color("ffe7a8"), 8)
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info_label.position = Vector2(24, 16)
	hud.add_child(info_label)
	tip_panel = PanelContainer.new()
	tip_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.1, 0.08, 0.16, 0.86), 18, Color("f3c94b")))
	tip_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	tip_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tip_panel.position.y = 14
	tip_label = _label("", 20, Color("fff4dc"))
	tip_panel.add_child(tip_label)
	hud.add_child(tip_panel)
	var keys := _label("WASD sneak    CLICK become    SPACE thief    Q/F turn    E power / elevator    T or RIGHT-CLICK pebble    R restart    ESC pause", 16, Color(1, 1, 1, 0.75), 6)
	keys.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); keys.grow_horizontal = Control.GROW_DIRECTION_BOTH
	keys.position.y = -34
	hud.add_child(keys)
	toast_label = _label("", 28, Color("ffd36b"), 10)
	toast_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); toast_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	toast_label.position.y = -96
	hud.add_child(toast_label)
	hover_label = _label("", 20, Color.WHITE, 8)
	hover_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hud.add_child(hover_label)
	# shift energy bar
	energy_box = Control.new(); energy_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	energy_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	energy_box.position = Vector2(24, -96)
	hud.add_child(energy_box)
	var eb := ColorRect.new(); eb.color = Color(0.08, 0.06, 0.14, 0.85); eb.size = Vector2(260, 26); eb.position = Vector2(0, 30)
	energy_box.add_child(eb)
	energy_fill = ColorRect.new(); energy_fill.color = Color("7be07b"); energy_fill.size = Vector2(252, 18); energy_fill.position = Vector2(4, 34)
	energy_box.add_child(energy_fill)
	energy_label = _label("SHIFT", 18, Color("fff4dc"), 6)
	energy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	energy_label.position = Vector2(0, 0)
	energy_box.add_child(energy_label)
	key_label = _label("", 20, Color("ffd36b"), 7)
	key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	key_label.position = Vector2(0, -32)
	energy_box.add_child(key_label)
	var mm := MiniMap.new(); mm.game = self; mm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mm.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	mm.size = Vector2(260, 170); mm.position = Vector2(-280, -250)
	hud.add_child(mm)
	hud.visible = false
	# room title card
	card = VBoxContainer.new(); card.set_anchors_preset(Control.PRESET_CENTER); card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.grow_vertical = Control.GROW_DIRECTION_BOTH; card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_sub = _label("", 26, Color("f3c94b"), 10); card.add_child(card_sub)
	card_title = _label("", 72, Color.WHITE, 18); card.add_child(card_title)
	card.modulate.a = 0.0
	ui.add_child(card)
	# fade
	fade = ColorRect.new(); fade.color = Color("0d0b14"); fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fade)
	# title
	title_box = _menu_box()
	var t1 := _label("GRANNY", 110, Color("f3c94b"), 24); title_box.add_child(t1)
	var t2 := _label("SHIFT", 110, Color.WHITE, 24); title_box.add_child(t2)
	title_box.add_child(_label("Sneak into Granny's house. Turn into her furniture.\nDon't move while she's looking!", 26, Color("e8def5"), 8))
	title_box.add_child(_spacer(20))
	var play := _button("PLAY", func(): _show_story())
	title_box.add_child(_center(play))
	title_box.add_child(_spacer(8))
	var drow := HBoxContainer.new(); drow.alignment = BoxContainer.ALIGNMENT_CENTER
	drow.add_theme_constant_override("separation", 12)
	for dn in ["EASY", "NORMAL", "HARD"]:
		var db := _button(dn, func(): _set_diff(dn))
		db.custom_minimum_size = Vector2(150, 46); db.add_theme_font_size_override("font_size", 22)
		drow.add_child(db); diff_buttons[dn] = db
	title_box.add_child(drow)
	_set_diff("NORMAL")
	title_box.add_child(_spacer(10))
	title_box.add_child(_label("WASD to sneak   ·   CLICK an object to become it   ·   SPACE to turn back", 20, Color(1, 1, 1, 0.7), 6))
	title_box.add_child(_label("A game for GitHub Game Off 2026 · theme: SHIFT", 16, Color(1, 1, 1, 0.45), 4))
	ui.add_child(title_box)
	# story
	story_box = _menu_box()
	story_box.add_child(_label("THE HEIST", 64, Color("f3c94b"), 18))
	story_box.add_child(_label("Granny Grimsby keeps the biggest RUBY in town\non her bedside table. Upstairs. Past her cat.\n\nYou're a tiny thief with one trick:\nyou can SHIFT into any object in her house.\n\nSneak in through the garden, steal the Ruby,\nand get out through the garden gate.\n10 floors, 1 key on each. 1 grumpy granny. Don't move while she's looking!", 26, Color("e8def5"), 8))
	story_box.add_child(_spacer(18))
	story_box.add_child(_center(_button("LET'S GO", func(): start_game(0))))
	story_box.visible = false
	ui.add_child(story_box)
	# pause
	pause_box = _menu_box()
	pause_box.add_child(_label("PAUSED", 72, Color.WHITE, 18))
	pause_box.add_child(_spacer(16))
	pause_box.add_child(_center(_button("RESUME", func(): _set_pause(false))))
	pause_box.add_child(_spacer(8))
	pause_box.add_child(_center(_button("RESTART ROOM", func(): _set_pause(false); load_room(room_i))))
	pause_box.add_child(_spacer(8))
	pause_box.add_child(_center(_button("QUIT TO TITLE", func(): _set_pause(false); _show_title())))
	pause_box.visible = false
	ui.add_child(pause_box)
	# end
	end_box = _menu_box()
	end_box.add_child(_label("YOU STOLE GRANNY'S RUBY!", 64, Color("ff6b88"), 18))
	end_text = _label("", 21, Color.WHITE, 8)
	end_box.add_child(end_text)
	end_box.add_child(_spacer(16))
	end_box.add_child(_center(_button("PLAY AGAIN", func(): start_game(0))))
	end_box.visible = false
	ui.add_child(end_box)

func _menu_box() -> VBoxContainer:
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	return v

func _spacer(h: int) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(0, h); return c

func _center(c: Control) -> Control:
	var m := CenterContainer.new(); m.add_child(c); return m

# ---------------------------------------------------------------- flow
func _set_diff(d: String) -> void:
	difficulty = d
	for k in diff_buttons:
		diff_buttons[k].modulate = Color.WHITE if k == d else Color(1, 1, 1, 0.45)

func _show_title() -> void:
	state = "title"
	if room: room.queue_free(); room = null
	hud.visible = false; end_box.visible = false; pause_box.visible = false; story_box.visible = false
	title_box.visible = true
	_backdrop()
	_fade_to(0.55, 0.6)

func _backdrop() -> void:
	# a living room behind the title, with Granny wandering
	room = Room.new()
	room.setup(self, Levels.ROOMS[3], 3)
	add_child(room)
	room.tut = 0
	room.follow = false
	room.player.visible = false
	room.player.global_position = Vector3(-50, 0, -50)

func _show_story() -> void:
	title_box.visible = false
	story_box.visible = true
	Sfx.play("click", -4.0)

func start_game(i: int) -> void:
	Sfx.start_music()
	catches = 0; play_time = 0.0
	room_stars = []
	for k in Levels.ROOMS.size(): room_stars.append(0)
	title_box.visible = false; end_box.visible = false; story_box.visible = false
	load_room(i)

func load_room(i: int) -> void:
	state = "loading"
	await _fade_to(1.0, 0.35)
	if room: room.queue_free(); room = null
	await get_tree().process_frame
	room_i = i; room_catches = 0
	room = Room.new()
	room.setup(self, Levels.ROOMS[i], i)
	add_child(room)
	hud.visible = true
	update_hud()
	card_title.text = Levels.ROOMS[i].name; card_sub.text = Levels.ROOMS[i].sub
	state = "play"
	_fade_to(0.0, 0.5)
	var tw := create_tween()
	tw.tween_property(card, "modulate:a", 1.0, 0.3)
	tw.tween_interval(1.4)
	tw.tween_property(card, "modulate:a", 0.0, 0.5)

func room_score() -> int:
	return 1 + (1 if room_catches == 0 else 0) + (1 if room and room.denture_got else 0)

func total_stars() -> int:
	var t := 0
	for v in room_stars: t += v
	return t

func room_done() -> void:
	if room_stars.size() > room_i:
		room_stars[room_i] = max(room_stars[room_i], room_score())
		var st: int = room_stars[room_i]
		toast("Room cleared!  " + "★".repeat(st) + "☆".repeat(3 - st))
	if room_i >= Levels.ROOMS.size() - 1:
		_ending()
	else:
		load_room(room_i + 1)

func on_caught() -> void:
	catches += 1
	room_catches += 1
	await get_tree().create_timer(2.0).timeout
	if state == "play":
		load_room(room_i)

func _ending() -> void:
	state = "end"
	await _fade_to(0.7, 0.8)
	hud.visible = false
	var m := int(play_time) / 60; var s := int(play_time) % 60
	var stars := total_stars()
	var mx := Levels.ROOMS.size() * 3
	var rank := "Clumsy Burglar"
	if stars >= mx: rank = "LEGENDARY GRANNY ROBBER"
	elif stars >= 24: rank = "Master of Disguise"
	elif stars >= 18: rank = "Furniture Ninja"
	elif stars >= 13: rank = "Sneaky Lamp"
	var rows := ""
	for k in room_stars.size():
		rows += "%s  %s\n" % [("★".repeat(room_stars[k]) + "☆".repeat(3 - room_stars[k])), Levels.ROOMS[k].name]
	end_text.text = "%s\nStars  %d / %d      Time  %d:%02d      Caught  %d time%s\n\nRANK:  %s\n\n(Stars: 1 for each room, +1 if Granny never caught you there,\n+1 for finding her secret GOLDEN DENTURES.)" % [rows, stars, mx, m, s, catches, "" if catches == 1 else "s", rank]
	end_box.visible = true

func _fade_to(a: float, t: float) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", a, t)
	await tw.finished

func _set_pause(on: bool) -> void:
	if on and state != "play": return
	state = "paused" if on else "play"
	pause_box.visible = on
	get_tree().paused = false

func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("mute"):
		Sfx.toggle_mute(); toast("Sound off" if Sfx.muted else "Sound on")
	elif ev.is_action_pressed("pause"):
		if state == "play": _set_pause(true)
		elif state == "paused": _set_pause(false)
	elif ev.is_action_pressed("restart") and state == "play" and room and not room.frozen:
		load_room(room_i)

func _process(dt: float) -> void:
	_frames += 1
	if state == "play":
		play_time += dt
		if _frames % 15 == 0: _hud_time()
	if room and is_instance_valid(room) and room.player and hud.visible:
		var e: float = room.player.energy
		energy_fill.size.x = 252.0 * e
		var low := e < 0.3 and room.player.form != ""
		energy_fill.color = Color("ff5a4a") if e < 0.3 else (Color("ffd23f") if e < 0.6 else Color("7be07b"))
		energy_fill.modulate.a = (0.45 + 0.55 * abs(sin(play_time * 10.0))) if low else 1.0
		energy_label.text = ("SHIFT  —  you are a %s" % room.player.form_name.to_upper()) if room.player.form != "" else ("SHIFT" if e >= 0.15 else "SHIFT  (recharging...)")
		if room.player.form == "shoes": energy_label.text += "   ·   MUD: %d steps left" % room.mud_left
	_toast_t -= dt
	toast_label.modulate.a = clamp(_toast_t * 2.0, 0.0, 1.0)
	if hover_label.text != "":
		hover_label.position = get_viewport().get_mouse_position() + Vector2(22, 18)
	if _test.has("log") and _frames % 60 == 0 and room and room.granny:
		var g = room.granny
		print("t=%d granny %s state=%s meter=%.2f nav_done=%s player %s form=%s" % [_frames / 60, g.global_position.snapped(Vector3.ONE * 0.1), g.state, g.meter, g.agent.is_navigation_finished(), room.player.global_position.snapped(Vector3.ONE * 0.1), room.player.form])
	if _test.has("shot") and _frames == int(_test.get("frames", "90")):
		get_viewport().get_texture().get_image().save_png(_test.shot)
		get_tree().quit()

# ---------------------------------------------------------------- called by Room
func update_hud() -> void:
	if room == null: return
	var t: String = Levels.ROOMS[room_i].name
	if room.coins_total > 0:
		t += "\nCoins  %d / %d" % [room.coins_got, room.coins_total]
	else:
		t += "\nRuby  %s" % ("GOT IT!" if room.has_ruby else "not yet")
	if room.data.has("ruby") and room.coins_total > 0:
		t += "\nRuby  %s" % ("GOT IT!" if room.has_ruby else "not yet")
	if room.data.has("key"):
		t += "\nKey  %s" % ("GOT IT!" if room.has_key else "not yet")
		key_label.text = "KEY:  GOT IT!" if room.has_key else "KEY CLUE:  " + room.key_clue()
	else:
		key_label.text = ""
	t += "\nSecret  %s" % ("★ found!" if room.denture_got else "?")
	t += "\nPebbles  %d" % room.pebbles
	t += "\nStars  %d" % total_stars()
	info_label.text = t

func _hud_time() -> void:
	if room == null or not hud.visible: return
	var m := int(play_time) / 60; var s := int(play_time) % 60
	var lines := info_label.text.split("\n")
	var base := []
	for l in lines:
		if not l.begins_with("Time"): base.append(l)
	base.append("Time  %d:%02d" % [m, s])
	info_label.text = "\n".join(base)

func tip(t: String, flash := false) -> void:
	tip_label.text = t
	tip_panel.reset_size()
	tip_panel.position.x = -tip_panel.size.x / 2.0 + get_viewport().get_visible_rect().size.x / 2.0
	tip_panel.modulate = Color(1.6, 1.4, 0.8) if flash else Color.WHITE
	var tw := create_tween()
	tip_panel.scale = Vector2(0.96, 0.96)
	tip_panel.pivot_offset = tip_panel.size / 2.0
	tw.tween_property(tip_panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(tip_panel, "modulate", Color.WHITE, 0.6)

func toast(t: String) -> void:
	toast_label.text = t
	_toast_t = 2.2

func show_hover(t: String, ok: bool) -> void:
	hover_label.text = t
	hover_label.add_theme_color_override("font_color", Color("b8ffbf") if ok else Color("ffb0a0"))
