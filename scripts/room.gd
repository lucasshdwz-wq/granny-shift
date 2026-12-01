## One room of Granny's house: builds walls, furniture, lights, camera; runs clicks, coins, exit, tutorial.
class_name Room
extends Node3D

const H := 2.6          # wall height
const REACH := 3.4      # how far you can copy an object from
const BLEND := 2.0      # a copy blends in within this distance of a real one of the same kind

var game
var data: Dictionary
var index := 0
var W := 10.0
var D := 8.0
var player: Player
var granny: Granny
var cam: Camera3D
var nav: NavigationRegion3D
var frozen := false
var kinds := {}           # kind -> Array of Vector3 (real objects)
var coins: Array = []
var coins_total := 0
var coins_got := 0
var ruby: Node3D
var has_ruby := false
var exit_open := false
var door_panel: Node3D
var door_glow: Node3D
var hovered: Prop
var decoys: Array = []
var tut := 0
var _tut_t := 0.0
var _shake := 0.0
var _cam_base := Vector3.ZERO
var _t := 0.0
var follow := true

static func special(src: String) -> Node3D:
	match src:
		"@yarn": return Toy.make_yarn(Color("d9534f"))
		"@yarn2": return Toy.make_yarn(Color("5b8fd9"))
		"@yarn3": return Toy.make_yarn(Color("e6b84a"))
		"@clock": return Toy.make_clock()
	return Node3D.new()

func setup(g, d: Dictionary, i: int) -> void:
	game = g; data = d; index = i
	W = d.size.x; D = d.size.y

func _ready() -> void:
	Sfx.chase(false)
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map, 0.1)
	NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map, 0.1)
	_build_env()
	nav = NavigationRegion3D.new()
	var nm := NavigationMesh.new()
	nm.cell_size = 0.1; nm.cell_height = 0.1
	nm.agent_radius = 0.35; nm.agent_height = 1.4; nm.agent_max_climb = 0.2
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = Prop.L_SOLID | Prop.L_LOW
	nav.navigation_mesh = nm
	add_child(nav)
	_build_shell()
	_build_props()
	_build_window()
	_build_door()
	_build_loot()
	nav.bake_navigation_mesh(false)
	player = Player.new()
	player.room = self
	add_child(player)
	player.global_position = data.start
	player.visual.rotation.y = -PI / 2
	var gc: Dictionary = data.granny
	granny = Granny.new()
	granny.room = self; granny.player = player
	add_child(granny)
	granny.configure(gc)
	granny.global_position = gc.spawn
	var first: Vector3 = gc.patrol[0] - gc.spawn
	if first.length() > 0.1: granny.rotation.y = atan2(-first.x, -first.z)
	if gc.late:
		granny.active = false
		granny.visible = false
	_build_camera()
	_tutorial("start")

# ---------------------------------------------------------------- building
func _build_env() -> void:
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	RenderingServer.set_default_clear_color(Color("12141f"))
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("3a4470")
	e.ambient_light_energy = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.05
	e.glow_enabled = false
	e.glow_intensity = 0.35
	e.glow_bloom = 0.0
	e.glow_hdr_threshold = 1.3
	e.glow_strength = 0.9
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	for gi in 7: e.set_glow_level(gi, 1.0 if gi in [1, 2, 3] else 0.0)
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.08
	e.adjustment_contrast = 1.05
	we.environment = e
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("9fb4ff")
	moon.light_energy = 0.35
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance = 30.0
	moon.rotation_degrees = Vector3(-55, -35, 0)
	add_child(moon)
	for l in data.lights:
		var o := OmniLight3D.new()
		o.position = l[0]; o.light_color = l[1]; o.light_energy = l[2]; o.omni_range = l[3]
		o.shadow_enabled = l[4]
		o.omni_attenuation = 1.2
		add_child(o)

func _box(size: Vector3, pos: Vector3, mat: Material, layer := Prop.L_SOLID, parent: Node = null) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = layer; sb.collision_mask = 0
	var mi := MeshInstance3D.new()
	mi.mesh = Toy.boxm(size); mi.material_override = mat
	sb.add_child(mi)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = size; cs.shape = bs
	sb.add_child(cs)
	(parent if parent else nav).add_child(sb)
	sb.position = pos
	return sb

func _build_shell() -> void:
	var fm := ShaderMaterial.new(); fm.shader = load("res://scripts/floor.gdshader")
	fm.set_shader_parameter("c1", data.floor[0]); fm.set_shader_parameter("c2", data.floor[1])
	_box(Vector3(W + 0.4, 0.4, D + 0.3), Vector3(W / 2, -0.2, D / 2 - 0.05), fm)
	var wm := ShaderMaterial.new(); wm.shader = load("res://scripts/wall.gdshader")
	wm.set_shader_parameter("paper_a", data.paper[0]); wm.set_shader_parameter("paper_b", data.paper[1])
	wm.set_shader_parameter("panel", data.panel)
	_box(Vector3(W + 0.4, H, 0.2), Vector3(W / 2, H / 2, -0.1), wm)
	_box(Vector3(0.2, H, D + 0.2), Vector3(-0.1, H / 2, D / 2), wm)
	# east wall with a doorway gap
	var ez: float = data.exit_z; var gap := 1.2
	var a := ez - gap / 2; var b := ez + gap / 2
	_box(Vector3(0.2, H, a + 0.2), Vector3(W + 0.1, H / 2, a / 2 - 0.1), wm)
	_box(Vector3(0.2, H, D - b), Vector3(W + 0.1, H / 2, (b + D) / 2), wm)
	_box(Vector3(0.2, H - 2.1, gap), Vector3(W + 0.1, 2.1 + (H - 2.1) / 2, ez), wm)
	# skirting along the front edge so the cut-away looks finished
	var edge := Toy.mat(Color("2b2230"), 0.8)
	var mi := MeshInstance3D.new(); mi.mesh = Toy.boxm(Vector3(W + 0.4, 0.42, 0.06)); mi.material_override = edge
	mi.position = Vector3(W / 2, -0.19, D + 0.13); add_child(mi)

func _build_props() -> void:
	for row in data.props:
		var model: String = row[0]
		var flags: String = row[4] if row.size() > 4 else ""
		var kind: String = row[5] if row.size() > 5 else ""
		var y: float = row[6] if row.size() > 6 else 0.0
		var disg := flags.contains("d")
		var low := flags.contains("l")
		var solid := not flags.contains("n")
		var src = Room.special(model) if model.begins_with("@") else model
		var p := Prop.new()
		p.setup(src, kind, _nice(kind), disg, low, solid)
		p.set_meta("src", model)
		nav.add_child(p)
		p.position = Vector3(row[1], y, row[2])
		p.rotation_degrees.y = row[3]
		if disg:
			if not kinds.has(kind): kinds[kind] = []
			kinds[kind].append(Vector3(row[1], 0, row[2]))

func _nice(k: String) -> String:
	return {"chair": "chair", "bin": "bin", "plant": "plant", "lamp": "lamp", "box": "box", "speaker": "speaker",
		"armchair": "armchair", "yarn": "yarn ball", "clock": "alarm clock"}.get(k, k)

func _build_window() -> void:
	var x: float = data.window_x
	var root := Node3D.new(); root.position = Vector3(x, 1.55, 0.02); add_child(root)
	var pane := MeshInstance3D.new(); pane.mesh = Toy.boxm(Vector3(1.3, 1.1, 0.02))
	var pm := StandardMaterial3D.new(); pm.albedo_color = Color("1d2a52"); pm.emission_enabled = true
	pm.emission = Color("39508f"); pm.emission_energy_multiplier = 0.9
	pane.material_override = pm; root.add_child(pane)
	var moon := MeshInstance3D.new(); moon.mesh = Toy.sphere(0.13)
	moon.material_override = Toy.mat(Color("fff6d8"), 0.5, 3.0); moon.position = Vector3(0.32, 0.25, 0.0); moon.scale = Vector3(1, 1, 0.1)
	root.add_child(moon)
	for i in 6:
		var st := MeshInstance3D.new(); st.mesh = Toy.sphere(0.012)
		st.material_override = Toy.mat(Color.WHITE, 0.5, 4.0)
		st.position = Vector3(randf_range(-0.6, 0.6), randf_range(-0.45, 0.5), 0.012); root.add_child(st)
	var fr := Toy.mat(Color("efe7d6"), 0.6)
	for s in [[Vector3(1.46, 0.08, 0.08), Vector3(0, 0.59, 0.03)], [Vector3(1.46, 0.1, 0.14), Vector3(0, -0.6, 0.05)],
			[Vector3(0.08, 1.2, 0.08), Vector3(-0.69, 0, 0.03)], [Vector3(0.08, 1.2, 0.08), Vector3(0.69, 0, 0.03)],
			[Vector3(0.04, 1.1, 0.05), Vector3(0, 0, 0.03)], [Vector3(1.3, 0.04, 0.05), Vector3(0, 0.05, 0.03)]]:
		var b := MeshInstance3D.new(); b.mesh = Toy.boxm(s[0]); b.material_override = fr; b.position = s[1]; root.add_child(b)
	var cm := Toy.mat(data.paper[0].darkened(0.35).lerp(Color("b05a5a"), 0.5), 0.9)
	for sx in [-0.85, 0.85]:
		var c := MeshInstance3D.new(); c.mesh = Toy.capsule(0.13, 1.5); c.material_override = cm
		c.position = Vector3(sx, -0.05, 0.1); c.scale = Vector3(1.2, 1, 0.5); root.add_child(c)
	var rod := MeshInstance3D.new(); rod.mesh = Toy.cyl(0.02, 0.02, 2.1); rod.material_override = Toy.mat(Color("6b4a2e"))
	rod.rotation_degrees.z = 90; rod.position = Vector3(0, 0.72, 0.12); root.add_child(rod)
	# moonlight patch on the floor
	var sp := SpotLight3D.new(); sp.light_color = Color("a9bcff"); sp.light_energy = 1.4; sp.spot_range = 7.0
	sp.spot_angle = 24.0; sp.position = Vector3(x, 2.4, 0.3); sp.rotation_degrees = Vector3(-55, 0, 0)
	add_child(sp)

func _build_door() -> void:
	var ez: float = data.exit_z
	var root := Node3D.new(); root.position = Vector3(W, 0, ez); add_child(root)
	var fr := Toy.mat(Color("f0e6d2"), 0.6)
	for s in [[Vector3(0.3, 2.2, 0.1), Vector3(0, 1.1, -0.64)], [Vector3(0.3, 2.2, 0.1), Vector3(0, 1.1, 0.64)], [Vector3(0.3, 0.12, 1.38), Vector3(0, 2.16, 0)]]:
		var b := MeshInstance3D.new(); b.mesh = Toy.boxm(s[0]); b.material_override = fr; b.position = s[1]; root.add_child(b)
	door_panel = StaticBody3D.new()
	door_panel.collision_layer = Prop.L_SOLID
	var dm := MeshInstance3D.new(); dm.mesh = Toy.boxm(Vector3(0.08, 2.08, 1.18)); dm.material_override = Toy.mat(Color("7a4b2e"), 0.5)
	door_panel.add_child(dm)
	for py in [0.55, 1.45]:
		var pan := MeshInstance3D.new(); pan.mesh = Toy.boxm(Vector3(0.1, 0.62, 0.86)); pan.material_override = Toy.mat(Color("6a3f25"), 0.5)
		pan.position.y = py - 1.04; door_panel.add_child(pan)
	var knob := MeshInstance3D.new(); knob.mesh = Toy.sphere(0.05); knob.material_override = Toy.mat(Color("e0b64a"), 0.25)
	knob.position = Vector3(-0.08, -0.05, 0.42); door_panel.add_child(knob)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(0.2, 2.1, 1.2); cs.shape = bs
	door_panel.add_child(cs)
	door_panel.position = Vector3(0, 1.04, 0)
	root.add_child(door_panel)
	door_glow = Node3D.new(); root.add_child(door_glow)
	var gm := MeshInstance3D.new(); gm.mesh = Toy.boxm(Vector3(0.05, 2.05, 1.15))
	gm.material_override = Toy.mat(Color("ffd98a"), 0.5, 2.5); gm.position = Vector3(0.12, 1.03, 0)
	door_glow.add_child(gm)
	var gl := OmniLight3D.new(); gl.light_color = Color("ffcf7a"); gl.light_energy = 2.0; gl.omni_range = 3.0
	gl.position = Vector3(-0.4, 1.2, 0); door_glow.add_child(gl)
	var lab := Label3D.new(); lab.text = "EXIT"; lab.font_size = 64; lab.outline_size = 16; lab.pixel_size = 0.006
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; lab.modulate = Color("ffe28a"); lab.outline_modulate = Color("3a2410")
	lab.position = Vector3(-0.2, 2.6, 0); door_glow.add_child(lab)
	door_glow.visible = false
	var area := Area3D.new(); area.collision_layer = 0; area.collision_mask = 16
	var ac := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(0.9, 2, 1.2); ac.shape = sh
	area.add_child(ac); area.position = Vector3(W - 0.35, 1, ez)
	add_child(area)
	area.body_entered.connect(func(b): if b is Player and exit_open and not frozen: _leave())

func _build_loot() -> void:
	for c in data.coins:
		var n := Toy.make_coin()
		var holder := Node3D.new(); holder.add_child(n); n.position.y = 0.3
		add_child(holder); holder.position = c
		var area := Area3D.new(); area.collision_layer = 0; area.collision_mask = 16
		var cs := CollisionShape3D.new(); var sh := SphereShape3D.new(); sh.radius = 0.45; cs.shape = sh; cs.position.y = 0.4
		area.add_child(cs); holder.add_child(area)
		area.body_entered.connect(func(b): if b is Player: _get_coin(holder))
		coins.append(holder)
	coins_total = coins.size()
	if data.has("ruby"):
		ruby = Toy.make_ruby()
		add_child(ruby); ruby.position = data.ruby
		var gl := OmniLight3D.new(); gl.light_color = Color("ff3a60"); gl.light_energy = 1.2; gl.omni_range = 1.6
		gl.position.y = 0.3; ruby.add_child(gl)
		var area := Area3D.new(); area.collision_layer = 0; area.collision_mask = 16
		var cs := CollisionShape3D.new(); var sh := SphereShape3D.new(); sh.radius = 0.75; cs.shape = sh
		area.add_child(cs); add_child(area); area.position = Vector3(data.ruby.x, 0.5, data.ruby.z + 0.45)
		area.body_entered.connect(func(b): if b is Player: _get_ruby())

func _build_camera() -> void:
	cam = Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	_cam_base = Vector3(W / 2, 9.6, D + 5.6)
	cam.position = _cam_base
	cam.look_at(Vector3(W / 2, 0, D / 2 + 0.35))
	cam.current = true

# ---------------------------------------------------------------- play
func can_move() -> bool:
	return not frozen and game.state == "play"

func _process(dt: float) -> void:
	_t += dt
	for c in coins:
		if is_instance_valid(c) and c.get_child_count() > 0:
			c.get_child(0).rotation.y += dt * 2.5
			c.get_child(0).position.y = 0.3 + sin(_t * 3.0 + c.position.x) * 0.04
	if ruby and not has_ruby:
		ruby.get_node("Gem").rotation.y += dt * 1.5
	# gentle camera follow + shake
	var target := _cam_base
	if follow:
		target += Vector3((player.global_position.x - W / 2) * 0.18, 0, (player.global_position.z - D / 2) * 0.12)
	else:
		target += Vector3(sin(_t * 0.15) * 1.5, 0, 0)
	_shake = max(0.0, _shake - dt * 2.5)
	var sh := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.15
	cam.position = cam.position.lerp(target, 1.0 - exp(-3.0 * dt)) + sh
	_update_hover()
	if tut > 0:
		_tut_t += dt
		_tutorial_tick()
	for d in decoys:
		if is_instance_valid(d):
			d.rotation.z = sin(_t * 60.0) * 0.12
			d.position.y = abs(sin(_t * 30.0)) * 0.04

func _update_hover() -> void:
	var h: Prop = null
	if can_move():
		var mp := get_viewport().get_mouse_position()
		var from := cam.project_ray_origin(mp)
		var to := from + cam.project_ray_normal(mp) * 60.0
		var q := PhysicsRayQueryParameters3D.create(from, to, Prop.L_PICK)
		var r := get_world_3d().direct_space_state.intersect_ray(q)
		if not r.is_empty() and r.collider is Prop:
			h = r.collider
	if h != hovered:
		if hovered and is_instance_valid(hovered): hovered.set_hover(false)
		hovered = h
		if hovered:
			hovered.set_hover(true)
			Sfx.play("tick", -8.0)
	if hovered:
		var near := player.global_position.distance_to(hovered.global_position) <= REACH
		var what := hovered.nice_name.to_upper()
		var extra := ""
		if hovered.kind == "yarn": extra = "\nrolls fast, fits under tables"
		elif hovered.kind == "clock": extra = "\nE = leave a ringing clock"
		game.show_hover(("CLICK: become %s" % what) + extra if near else "%s · too far, sneak closer" % what, near)
	else:
		game.show_hover("", false)

func _unhandled_input(ev: InputEvent) -> void:
	if not can_move(): return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		if hovered:
			if player.global_position.distance_to(hovered.global_position) <= REACH:
				if player.form == "yarn" and player._blocked_above():
					toast("Roll out from under there first!")
				else:
					player.become(hovered)
					_tutorial("disguised")
			else:
				toast("Too far away. Sneak closer!")
	elif ev.is_action_pressed("back"):
		if player.unbecome():
			_tutorial("undisguised")
	elif ev.is_action_pressed("power"):
		if player.form == "clock":
			_drop_decoy()
		elif player.form == "":
			toast("Turn into an ALARM CLOCK first, then press E.")
		else:
			toast("This object has no power. Only the ALARM CLOCK does (E).")

func blends_in(kind: String, pos: Vector3, _who) -> bool:
	if not kinds.has(kind): return false
	for p in kinds[kind]:
		if Vector2(p.x - pos.x, p.z - pos.z).length() <= BLEND:
			return true
	return false

func _drop_decoy() -> void:
	if decoys.size() > 0:
		toast("Granny is still busy with your last clock!")
		return
	var d := Node3D.new()
	d.add_child(Toy.make_clock())
	add_child(d)
	d.global_position = player.global_position
	decoys.append(d)
	var p := Sfx.play("ring", -2.0)
	d.set_meta("snd", p)
	player.form = "clock"
	player.unbecome()
	if granny.active:
		granny.lure(d)
	_tutorial("decoy")

func remove_decoy(d: Node3D) -> void:
	var p = d.get_meta("snd", null)
	if p and is_instance_valid(p): p.stop()
	decoys.erase(d)
	poof(d.global_position + Vector3(0, 0.2, 0))
	d.queue_free()

func _get_coin(h: Node3D) -> void:
	if frozen or not coins.has(h): return
	coins.erase(h)
	coins_got += 1
	Sfx.play("coin", -3.0, 1.0 + coins_got * 0.06)
	poof(h.global_position + Vector3(0, 0.45, 0), Color("ffd54a"))
	h.queue_free()
	game.update_hud()
	if coins_got == 1 and not granny.active:
		granny.visible = true
		granny.active = true
		granny.say("Who's in my kitchen?!", 2.5)
		Sfx.play("huh", -2.0, 0.8)
	_tutorial("coin")
	if coins.is_empty():
		_open_exit()

func _get_ruby() -> void:
	if frozen or has_ruby: return
	has_ruby = true
	Sfx.play("ruby", -2.0)
	poof(ruby.global_position + Vector3(0, 0.2, 0), Color("ff4a6a"))
	ruby.queue_free(); ruby = null
	granny.say("My RUBY! THIEF!", 2.5)
	granny.speed *= 1.15
	game.update_hud()
	_tutorial("ruby")
	_open_exit()

func _open_exit() -> void:
	exit_open = true
	Sfx.play("door", -3.0)
	door_panel.queue_free(); door_panel = null
	door_glow.visible = true
	toast("The door is open! Sneak out!")

func _leave() -> void:
	frozen = true
	Sfx.play("door", -3.0, 1.2)
	game.room_done()

func caught(line: String) -> void:
	if frozen: return
	frozen = true
	granny.say(line, 3.0)
	granny.meter = 1.0
	_shake = 1.0
	Sfx.play("bonk", 0.0)
	await get_tree().create_timer(0.25).timeout
	Sfx.play("caught", -3.0)
	if player.form != "": player.unbecome()
	player._squash = 1.0
	game.on_caught()

func poof(pos: Vector3, c := Color(1, 1, 1)) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true; p.emitting = false; p.amount = 18; p.lifetime = 0.6; p.explosiveness = 0.95
	var m := Toy.sphere(0.09)
	var mm := StandardMaterial3D.new(); mm.albedo_color = c; mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mm.vertex_color_use_as_albedo = true
	m.material = mm
	p.mesh = m
	p.direction = Vector3.UP; p.spread = 180.0
	p.initial_velocity_min = 1.2; p.initial_velocity_max = 2.6
	p.gravity = Vector3(0, 1.5, 0); p.damping_min = 3.0; p.damping_max = 4.0
	p.scale_amount_min = 0.6; p.scale_amount_max = 1.4
	var cr := Curve.new(); cr.add_point(Vector2(0, 1)); cr.add_point(Vector2(1, 0)); p.scale_amount_curve = cr
	var gr := Gradient.new(); gr.set_color(0, Color(c, 1)); gr.set_color(1, Color(c, 0)); p.color_ramp = gr
	add_child(p); p.global_position = pos
	p.emitting = true
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)

var _chase_told := false
func chase_started() -> void:
	_shake = max(_shake, 0.35)
	if not _chase_told:
		_chase_told = true
		toast("She's CHASING you! Run, get out of her sight, then hide as something that fits.")

func toast(t: String) -> void:
	game.toast(t)

# ---------------------------------------------------------------- tutorial
func _tutorial(ev: String) -> void:
	match index:
		0:
			if ev == "start":
				tut = 1; game.tip("Sneak with  W A S D.\nGrab the gold coin!")
			elif ev == "coin" and tut == 1:
				tut = 2; game.tip("Uh oh, Granny's coming!\nPoint your mouse at a CHAIR and CLICK to become one.\nThen DON'T MOVE.", true)
			elif ev == "disguised" and tut == 2:
				tut = 3; _tut_t = 0.0
				game.tip("You're a chair! Granny only notices things that MOVE...\n...or things that look OUT OF PLACE.\nGREEN ring = you blend in.  RED ring = she'll come and poke you.")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip("The door is open! Get to the glowing EXIT.")
		1:
			if ev == "start":
				tut = 1; game.tip("New trick: the YARN BALL.\nBecome it to roll FAST and slip UNDER tables.\nOne coin is under the coffee table!")
			elif ev == "disguised" and player.form == "yarn" and tut == 1:
				tut = 2; game.tip("Rolling! Get under the coffee table for the coin.\n(You can't stand up while you're under there.)")
			elif ev == "coin" and tut <= 2 and coins_got >= 1:
				tut = 3; game.tip("New trick: the ALARM CLOCK on the little side table (left wall).\nBecome it, then press  E  to leave a RINGING clock.\nGranny will go and switch it off. Sneak past her!")
			elif ev == "decoy" and tut == 3:
				tut = 4; game.tip("RIIING! Now's your chance. Grab the coins while she's busy.")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip("The door is open! Get to the glowing EXIT.")
		2:
			if ev == "start":
				tut = 1; game.tip("The Dining Room. 4 coins (one is under the big table), and Granny is quicker now.\nUse every trick: chairs, the yarn ball, the alarm clock.\nTip: the bookshelves block her view. Duck behind them!")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip("The door is open! Get to the glowing EXIT.")
		3:
			if ev == "start":
				tut = 1; game.tip("Granny's RUBY sits on her bedside table.\nSteal it and escape! She's extra grumpy in here.")
			elif ev == "ruby":
				tut = 9; game.tip("You've got the Ruby! RUN for the EXIT!")

func _tutorial_tick() -> void:
	if index == 0 and tut == 3 and (_tut_t > 7.0 or (player.form == "" and _tut_t > 1.0)):
		tut = 4
		game.tip("SPACE turns you back into the thief.\nGrab the other 2 coins. If her torch spots you she'll CHASE you:\nrun, get out of her sight, and hide as something that fits!")
