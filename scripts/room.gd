## One room of Granny's house: builds walls, furniture, lights, camera; runs clicks, coins, exit, tutorial.
class_name Room
extends Node3D

const H := 2.6          # wall height
const REACH := 3.4      # how far you can copy an object from
const BLEND := 2.5      # a copy blends in within this distance of a real one of the same kind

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
const L_GBAR := 8         # elevator doorway: blocks Granny and the cat, not the thief
var lift_doors: Array = []
var lift_lamp: MeshInstance3D
var in_lift := false
var lights: Array = []    # [light, normal energy]
var dark_t := 0.0
var lamp_cd := 0.0
var speaker_used := false
var prints: Array = []    # footprints: {n: Node3D, t: float}
var _print_dist := 0.0
var _print_side := 1.0
var _last_pp := Vector3.ZERO
var _print_id := 0
var kitty: Kitty
var denture: Node3D
var denture_got := false
var room_time := 0.0
var key_host: Prop
var key_node: Node3D
var has_key := true
var key_need := ""
var _key_cd := 0.0
var escape_ready := true
var pebbles := 3
const TALL := ["lamp", "coat", "speaker"]
const SMALL := ["yarn", "shoes", "pillow", "gnome", "clock"]
var glasses: Array = []   # fragile things on tables: {n, table: Prop, fallen}

static func special(src: String) -> Node3D:
	match src:
		"@yarn": return Toy.make_yarn(Color("d9534f"))
		"@yarn2": return Toy.make_yarn(Color("5b8fd9"))
		"@yarn3": return Toy.make_yarn(Color("e6b84a"))
		"@clock": return Toy.make_clock()
		"@shoes": return Toy.make_shoes()
		"@cat": return Toy.make_cat(Color("8a8a96")).root
		"@bush": return Toy.make_bush()
		"@gnome": return Toy.make_gnome()
		"@glass": return Toy.make_glass(false)
		"@vase": return Toy.make_glass(true)
	return Node3D.new()

func setup(g, d: Dictionary, i: int) -> void:
	game = g; data = Levels.grow(d); index = i
	W = data.size.x; D = data.size.y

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
	nm.geometry_collision_mask = Prop.L_SOLID | Prop.L_LOW | L_GBAR
	nav.navigation_mesh = nm
	add_child(nav)
	_build_shell()
	_build_plan()
	_build_locked()
	_build_props()
	_build_decor()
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
	match String(game.get("difficulty")):
		"EASY":
			granny.speed *= 0.82; granny.view_range *= 0.8
		"HARD":
			granny.speed *= 1.18; granny.view_range *= 1.15
	if granny.spot: granny.spot.spot_range = granny.view_range + 1.5
	granny.global_position = gc.spawn
	var first: Vector3 = gc.patrol[0] - gc.spawn
	if first.length() > 0.1: granny.rotation.y = atan2(-first.x, -first.z)
	if gc.late:
		granny.active = false
		granny.visible = false
	if data.has("cat"):
		kitty = Kitty.new()
		kitty.room = self; kitty.player = player; kitty.granny = granny
		add_child(kitty)
		kitty.patrol = data.cat.patrol
		kitty.global_position = data.cat.spawn
	_build_camera()
	_tutorial("start")
	if data.has("key"):
		get_tree().create_timer(2.4).timeout.connect(func():
			if is_instance_valid(self) and game.room == self and follow and game.state == "play" and not has_key: toast("KEY CLUE: the elevator key is " + key_clue()))

# ---------------------------------------------------------------- building
func _build_env() -> void:
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	RenderingServer.set_default_clear_color(Color("12141f"))
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("6a5a70")
	e.ambient_light_energy = 0.6
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.05
	e.glow_enabled = true
	e.glow_intensity = 0.55
	e.glow_bloom = 0.04
	e.glow_hdr_threshold = 1.05
	e.glow_strength = 0.9
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	for gi in 7: e.set_glow_level(gi, 1.0 if gi in [1, 2, 3] else 0.0)
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.14
	e.adjustment_contrast = 1.08
	we.environment = e
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("9fb4ff")
	moon.light_energy = 0.35
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance = 30.0
	moon.rotation_degrees = Vector3(-55, -35, 0)
	if data.get("outdoor", false):
		moon.light_energy = 0.6
		e.ambient_light_energy = 0.65
	add_child(moon)
	lights.append([moon, moon.light_energy])
	for l in data.lights:
		var o := OmniLight3D.new()
		o.position = l[0]; o.light_color = l[1]; o.light_energy = l[2]; o.omni_range = l[3]
		o.shadow_enabled = l[4]
		o.omni_attenuation = 1.2
		add_child(o)
		lights.append([o, o.light_energy])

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
	# invisible front wall so nobody walks off the edge
	var fw := _box(Vector3(W + 0.4, H, 0.3), Vector3(W / 2, H / 2, D + 0.15), wm)
	fw.get_child(0).visible = false
	# skirting along the front edge so the cut-away looks finished
	var edge := Toy.mat(Color("2b2230"), 0.8)
	var mi := MeshInstance3D.new(); mi.mesh = Toy.boxm(Vector3(W + 0.4, 0.42, 0.06)); mi.material_override = edge
	mi.position = Vector3(W / 2, -0.19, D + 0.13); add_child(mi)

## The other rooms on this floor: their own floor (and wallpaper at the back), low walls with doorways.
func _build_plan() -> void:
	var outdoor: bool = data.get("outdoor", false)
	for rm in data.get("rooms", []):
		if rm[4] == "main": continue
		var look: Array = Levels.LOOK[rm[4]]
		var x0: float = rm[0]; var z0: float = rm[1]; var x1: float = rm[2]; var z1: float = rm[3]
		var fm := ShaderMaterial.new(); fm.shader = load("res://scripts/floor.gdshader")
		fm.set_shader_parameter("c1", look[3]); fm.set_shader_parameter("c2", look[4])
		var fl := MeshInstance3D.new(); fl.mesh = Toy.boxm(Vector3(x1 - x0, 0.01, z1 - z0)); fl.material_override = fm
		fl.position = Vector3((x0 + x1) / 2.0, 0.005, (z0 + z1) / 2.0); add_child(fl)
		if not outdoor and z0 < 0.01:
			var wm := ShaderMaterial.new(); wm.shader = load("res://scripts/wall.gdshader")
			wm.set_shader_parameter("paper_a", look[0]); wm.set_shader_parameter("paper_b", look[1]); wm.set_shader_parameter("panel", look[2])
			var wp := MeshInstance3D.new(); wp.mesh = Toy.boxm(Vector3(x1 - x0, H, 0.02)); wp.material_override = wm
			wp.position = Vector3((x0 + x1) / 2.0, H / 2.0, 0.011); add_child(wp)
		var lb := Label3D.new()
		lb.text = Levels.ROOM_NAME.get(rm[4], String(rm[4]).to_upper())
		lb.font_size = 80; lb.pixel_size = 0.006; lb.modulate = Color(1, 1, 1, 0.2); lb.outline_size = 0
		lb.rotation_degrees.x = -90
		lb.position = Vector3((x0 + x1) / 2.0, 0.02, z1 - 0.45)
		add_child(lb)
	var wmat := Toy.mat(Color("3f6b34") if outdoor else Color("e8dcc6"), 0.85)
	var cap := Toy.mat(Color("2f5428") if outdoor else Color("7a5a3e"), 0.7)
	var hgt := 1.0
	for w in data.get("walls", []):
		var vert: bool = w[0]; var c: float = w[1]; var ln: float = w[3] - w[2]; var m: float = (w[2] + w[3]) / 2.0
		var sz := Vector3(0.2, hgt, ln) if vert else Vector3(ln, hgt, 0.2)
		var sb := StaticBody3D.new(); sb.collision_layer = Prop.L_SOLID; sb.collision_mask = 0
		var mi := MeshInstance3D.new(); mi.mesh = Toy.boxm(sz); mi.material_override = wmat
		mi.position.y = hgt / 2.0; sb.add_child(mi)
		var top := MeshInstance3D.new(); top.mesh = Toy.boxm(Vector3(sz.x + 0.04, 0.06, sz.z + 0.04)); top.material_override = cap
		top.position.y = hgt; sb.add_child(top)
		var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(sz.x, 2.2, sz.z); cs.shape = bs
		cs.position.y = 1.1; sb.add_child(cs)
		nav.add_child(sb)
		sb.position = Vector3(c, 0, m) if vert else Vector3(m, 0, c)

## The locked shortcut door: only something small fits through the gap underneath.
func _build_locked() -> void:
	var lk = data.get("locked")
	if lk == null: return
	var vert: bool = lk[0]; var c: float = lk[1]; var m: float = lk[2]
	var sb := StaticBody3D.new(); sb.collision_layer = Prop.L_LOW; sb.collision_mask = 0
	var wood := Toy.mat(Color("b5462f"), 0.6)
	var sz := Vector3(0.12, 1.75, 1.6) if not vert else Vector3(0.12, 1.75, 1.6)
	var panel := MeshInstance3D.new(); panel.mesh = Toy.boxm(sz); panel.material_override = wood
	panel.position.y = 0.38 + sz.y / 2.0; sb.add_child(panel)
	for k in 2:
		var pl := MeshInstance3D.new(); pl.mesh = Toy.boxm(Vector3(0.14, 0.6, 0.55)); pl.material_override = Toy.mat(Color("8c3322"), 0.65)
		pl.position = Vector3(0, 0.85 + k * 0.8, 0); sb.add_child(pl)
	var lockm := MeshInstance3D.new(); lockm.mesh = Toy.boxm(Vector3(0.22, 0.24, 0.2))
	lockm.material_override = Toy.mat(Color("d4a531"), 0.3, 0.4)
	lockm.position = Vector3(0, 1.2, 0.55); sb.add_child(lockm)
	var lb := Label3D.new(); lb.text = "LOCKED\nsqueeze under\nas something small!"; lb.font_size = 44; lb.pixel_size = 0.006
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED; lb.modulate = Color(1, 0.9, 0.6); lb.outline_size = 8
	lb.position.y = 2.45; sb.add_child(lb)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(0.14, 2.2, 1.6); cs.shape = bs
	cs.position.y = 1.1; sb.add_child(cs)
	nav.add_child(sb)
	sb.position = Vector3(c, 0, m) if vert else Vector3(m, 0, c)
	if not vert: sb.rotation.y = PI / 2.0

## Windows and pictures on the back wall wherever nothing tall stands in front.
func _build_decor() -> void:
	if data.get("outdoor", false): return
	var rng := RandomNumberGenerator.new(); rng.seed = hash(data.name) + 3
	for rm in data.get("rooms", []):
		if rm[4] == "main" or rm[1] > 0.01: continue
		var x0: float = rm[0]; var x1: float = rm[2]
		var spots := []
		var x := x0 + 1.0
		while x <= x1 - 1.0:
			var free := 9.0
			for p in nav.get_children():
				if p is Prop and p.position.z < 1.0 and p.size.y + p.position.y > 0.98:
					free = min(free, abs(p.position.x - x) - p.size.x / 2.0)
			spots.append([x, free])
			x += 0.25
		spots.sort_custom(func(a, b): return a[1] > b[1])
		var used := []
		for s in spots:
			if used.size() >= 3 or s[1] < 0.45: break
			var clash := false
			for u in used: if abs(u - s[0]) < 1.7: clash = true
			if clash: continue
			used.append(s[0])
			if used.size() == 1 and s[1] > 0.75 and rm[4] != "bathroom":
				_build_window(s[0])
			else:
				_picture(Vector3(s[0], 1.65, 0.03), rng)

func _picture(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new(); root.position = pos; add_child(root)
	var w := rng.randf_range(0.5, 0.85); var h := rng.randf_range(0.4, 0.65)
	var fr := MeshInstance3D.new(); fr.mesh = Toy.boxm(Vector3(w + 0.1, h + 0.1, 0.04))
	fr.material_override = Toy.mat([Color("c9a24a"), Color("5a3a22"), Color("2b2b2b")][rng.randi() % 3], 0.4); root.add_child(fr)
	var sky: Color = [Color("f0c27a"), Color("8fb8de"), Color("e8a0a0"), Color("b8d8a8")][rng.randi() % 4]
	var cv := MeshInstance3D.new(); cv.mesh = Toy.boxm(Vector3(w, h, 0.02)); cv.material_override = Toy.mat(sky, 0.9)
	cv.position.z = 0.02; root.add_child(cv)
	for i in 3:
		var b := MeshInstance3D.new(); b.mesh = Toy.boxm(Vector3(w * rng.randf_range(0.2, 0.5), h * rng.randf_range(0.15, 0.45), 0.01))
		b.material_override = Toy.mat(Color.from_hsv(rng.randf(), 0.45, rng.randf_range(0.35, 0.8)), 0.9)
		b.position = Vector3(rng.randf_range(-w, w) * 0.25, -h * 0.5 + b.mesh.size.y * 0.5 + 0.01, 0.032); root.add_child(b)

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
		if flags.contains("KEY"): key_host = p
		if model.begins_with("lamp"):
			# a warm glowing bulb so lamps look switched on
			var bulb := MeshInstance3D.new(); bulb.mesh = Toy.sphere(0.07 if model.contains("Floor") else 0.05)
			var bm := StandardMaterial3D.new(); bm.albedo_color = Color("fff1c9"); bm.emission_enabled = true
			bm.emission = Color("ffcf7a"); bm.emission_energy_multiplier = 3.0
			bulb.material_override = bm
			bulb.position.y = p.size.y * (0.86 if model.contains("Floor") else 0.7)
			p.add_child(bulb)
		if disg:
			if not kinds.has(kind): kinds[kind] = []
			kinds[kind].append(Vector3(row[1], 0, row[2]))
		if low and flags.contains("g"):
			# fragile things on top of this table
			for k in 2:
				var gl := Room.special("@vase" if k == 0 else "@glass")
				add_child(gl)
				var off := Vector3((k - 0.5) * p.size.x * 0.45, p.size.y, randf_range(-0.15, 0.15)).rotated(Vector3.UP, p.rotation.y)
				gl.position = p.position + off
				glasses.append({"n": gl, "table": p, "fallen": false, "base": gl.position})

func _nice(k: String) -> String:
	return {"chair": "chair", "bin": "bin", "plant": "plant", "lamp": "lamp", "box": "box", "speaker": "speaker",
		"armchair": "armchair", "yarn": "yarn ball", "clock": "alarm clock", "shoes": "pair of shoes", "cat": "cat",
		"bush": "bush", "gnome": "garden gnome", "tv": "TV", "washer": "washing machine", "towel": "towel",
		"bear": "teddy bear", "coat": "coat rack", "toilet": "toilet"}.get(k, k)

func _build_window(x := -1.0) -> void:
	if x < 0.0: x = data.get("window_x", -1.0)
	if x < 0.0: return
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

## The exit is a little elevator in the east wall. Granny can't get in.
func _build_door() -> void:
	var ez: float = data.exit_z
	var LD := 1.3
	var metal := Toy.mat(Color("9aa1b4"), 0.3)
	var trim := Toy.mat(Color("d4a948"), 0.25)
	_box(Vector3(LD, H, 0.12), Vector3(W + 0.1 + LD / 2, H / 2, ez - 0.66), metal)
	_box(Vector3(LD, H, 0.12), Vector3(W + 0.1 + LD / 2, H / 2, ez + 0.66), metal)
	_box(Vector3(0.12, H, 1.44), Vector3(W + 0.16 + LD, H / 2, ez), metal)
	var fl := MeshInstance3D.new(); fl.mesh = Toy.boxm(Vector3(LD + 0.1, 0.06, 1.24))
	fl.material_override = Toy.mat(Color("4a3a5a"), 0.6); fl.position = Vector3(W + 0.1 + LD / 2, -0.03, ez); add_child(fl)
	var bar := _box(Vector3(0.12, H, 1.24), Vector3(W + 0.12, H / 2, ez), metal, L_GBAR)
	bar.get_child(0).visible = false
	# gold frame + floor sign
	for zz in [-0.63, 0.63]:
		var f := MeshInstance3D.new(); f.mesh = Toy.boxm(Vector3(0.26, 2.15, 0.08)); f.material_override = trim
		f.position = Vector3(W + 0.05, 1.07, ez + zz); add_child(f)
	var top := MeshInstance3D.new(); top.mesh = Toy.boxm(Vector3(0.26, 0.1, 1.34)); top.material_override = trim
	top.position = Vector3(W + 0.05, 2.16, ez); add_child(top)
	lift_lamp = MeshInstance3D.new(); lift_lamp.mesh = Toy.sphere(0.07)
	lift_lamp.material_override = Toy.mat(Color("ff4a4a"), 0.3, 2.0); lift_lamp.position = Vector3(W - 0.02, 2.35, ez); add_child(lift_lamp)
	# sliding doors (solid until the loot is taken)
	for side in [-1, 1]:
		var d := StaticBody3D.new(); d.collision_layer = Prop.L_SOLID
		var dm := MeshInstance3D.new(); dm.mesh = Toy.boxm(Vector3(0.06, 2.05, 0.6)); dm.material_override = Toy.mat(Color("c9ced9"), 0.2)
		d.add_child(dm)
		var ln := MeshInstance3D.new(); ln.mesh = Toy.boxm(Vector3(0.07, 2.05, 0.02)); ln.material_override = trim
		ln.position.z = -side * 0.29; d.add_child(ln)
		var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(0.12, 2.05, 0.6); cs.shape = bs
		d.add_child(cs)
		add_child(d)
		d.position = Vector3(W + 0.02, 1.03, ez + side * 0.3)
		d.set_meta("side", side)
		lift_doors.append(d)
	door_glow = Node3D.new(); add_child(door_glow)
	var gl := OmniLight3D.new(); gl.light_color = Color("ffe9b0"); gl.light_energy = 2.2; gl.omni_range = 2.6
	gl.position = Vector3(W + 0.75, 1.8, ez); door_glow.add_child(gl)
	var lab := Label3D.new(); lab.text = data.get("exit_label", "ELEVATOR"); lab.font_size = 56; lab.outline_size = 16; lab.pixel_size = 0.006
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; lab.modulate = Color("ffe28a"); lab.outline_modulate = Color("3a2410")
	lab.position = Vector3(W - 0.2, 2.75, ez); door_glow.add_child(lab)
	door_glow.visible = false

func _lift_doors(open: bool) -> void:
	for d in lift_doors:
		var side: float = d.get_meta("side")
		var tw := create_tween()
		tw.tween_property(d, "position:z", data.exit_z + side * (0.88 if open else 0.3), 0.6).set_trans(Tween.TRANS_SINE)

func player_safe() -> bool:
	return in_lift

func _ride() -> void:
	if frozen: return
	frozen = true
	player.velocity = Vector3.ZERO
	_lift_doors(false)
	Sfx.play("ding", -2.0)
	granny.say(["Come back here!", "NO! Not the elevator!", "I'll get you next floor!"].pick_random(), 2.0)
	await get_tree().create_timer(1.1).timeout
	game.room_done()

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
	if key_host and data.has("key"):
		has_key = false
		key_need = data.key.need
		key_node = Node3D.new(); add_child(key_node)
		var gold := Toy.mat(Color("ffcc33"), 0.2, 1.4)
		var ring := MeshInstance3D.new(); ring.mesh = Toy.torus(0.05, 0.09); ring.material_override = gold
		ring.rotation_degrees.x = 90; ring.position.x = -0.12; key_node.add_child(ring)
		var shaft := MeshInstance3D.new(); shaft.mesh = Toy.boxm(Vector3(0.22, 0.03, 0.03)); shaft.material_override = gold
		shaft.position.x = 0.05; key_node.add_child(shaft)
		for t in [0.1, 0.15]:
			var tooth := MeshInstance3D.new(); tooth.mesh = Toy.boxm(Vector3(0.03, 0.03, 0.06)); tooth.material_override = gold
			tooth.position = Vector3(t, 0, 0.04); key_node.add_child(tooth)
		var gl := OmniLight3D.new(); gl.light_color = Color("ffd76a"); gl.light_energy = 0.9; gl.omni_range = 1.1
		gl.position.y = 0.15; key_node.add_child(gl)
		var y := key_host.position.y + key_host.size.y + 0.05 if key_need == "tall" else 0.06
		key_node.position = Vector3(key_host.position.x, y, key_host.position.z)
		key_node.scale = Vector3.ONE * 1.4
	if data.has("denture"):
		denture = Node3D.new(); var dn := Toy.make_denture(); denture.add_child(dn)
		add_child(denture); denture.position = data.denture
		var sp := OmniLight3D.new(); sp.light_color = Color("ffd76a"); sp.light_energy = 0.6; sp.omni_range = 1.0; sp.position.y = 0.2
		denture.add_child(sp)
		var area := Area3D.new(); area.collision_layer = 0; area.collision_mask = 16
		var cs := CollisionShape3D.new(); var sh := SphereShape3D.new(); sh.radius = 0.45; cs.shape = sh; cs.position.y = 0.3
		area.add_child(cs); denture.add_child(area)
		area.body_entered.connect(func(b): if b is Player and not denture_got: _get_denture())
	if data.has("ruby"):
		ruby = Toy.make_ruby()
		add_child(ruby); ruby.position = data.ruby
		var gl := OmniLight3D.new(); gl.light_color = Color("ff3a60"); gl.light_energy = 1.2; gl.omni_range = 1.6
		gl.position.y = 0.3; ruby.add_child(gl)
		var area := Area3D.new(); area.collision_layer = 0; area.collision_mask = 16
		var cs := CollisionShape3D.new(); var sh := SphereShape3D.new(); sh.radius = 0.75; cs.shape = sh
		area.add_child(cs); add_child(area); area.position = Vector3(data.ruby.x, 0.5, data.ruby.z + 0.45)
		area.body_entered.connect(func(b): if b is Player: _get_ruby())

const CAM_OFF := Vector3(0, 10.4, 9.6)

## Where the camera looks: follows the player but never shows much past the walls.
func _cam_focus(p: Vector3) -> Vector3:
	var hx := 5.4
	var x: float = W / 2 if W <= hx * 2 else clamp(p.x, hx, W - hx + 0.8)
	var z: float = D / 2 if D <= 8.8 else clamp(p.z, 4.4, D - 4.4)
	return Vector3(x, 0, z + 0.35)

func _build_camera() -> void:
	cam = Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	_cam_base = _cam_focus(data.start) + CAM_OFF
	cam.position = _cam_base
	cam.look_at(cam.position - CAM_OFF)
	cam.current = true

# ---------------------------------------------------------------- play
func can_move() -> bool:
	return not frozen and game.state == "play"

func _process(dt: float) -> void:
	_t += dt
	if can_move(): room_time += dt
	if denture and not denture_got:
		denture.get_child(0).rotation.y += dt * 2.0
		denture.get_child(0).position.y = 0.1 + sin(_t * 3.0) * 0.03
	# elevator
	var was := in_lift
	in_lift = exit_open and player.global_position.x > W + 0.25 and abs(player.global_position.z - data.exit_z) < 0.6
	if in_lift and not was and not frozen:
		toast("Safe in the elevator! Press  E  to ride it to the next room.")
	# lights out
	if dark_t > 0.0:
		dark_t -= dt
		if dark_t <= 0.0:
			for l in lights: l[0].light_energy = l[1]
			Sfx.play("click", -4.0, 0.8)
			granny.say("Ah, there we go. Pesky fuses.", 2.0)
	lamp_cd = max(0.0, lamp_cd - dt)
	_update_prints(dt)
	_update_glasses(dt)
	_update_key(dt)
	for c in coins:
		if is_instance_valid(c) and c.get_child_count() > 0:
			c.get_child(0).rotation.y += dt * 2.5
			c.get_child(0).position.y = 0.3 + sin(_t * 3.0 + c.position.x) * 0.04
	if ruby and not has_ruby:
		ruby.get_node("Gem").rotation.y += dt * 1.5
	# gentle camera follow + shake
	var target := _cam_base
	if follow:
		target = _cam_focus(player.global_position) + CAM_OFF
	else:
		target = _cam_focus(Vector3(W / 2 + sin(_t * 0.15) * W * 0.3, 0, D / 2)) + CAM_OFF
	# never let the thief wander out of the house
	var pp := player.global_position
	if follow and not frozen:
		var lift_zone: bool = abs(pp.z - data.exit_z) < 0.6 and pp.x < W + 1.4
		var nx: float = clamp(pp.x, 0.2, (W + 1.3) if lift_zone else (W - 0.2))
		var nz: float = clamp(pp.z, 0.2, D - 0.2)
		if nx != pp.x or nz != pp.z: player.global_position = Vector3(nx, pp.y, nz)
	_shake = max(0.0, _shake - dt * 2.5)
	var sh := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.15
	cam.position = cam.position.lerp(target, 1.0 - exp(-3.0 * dt)) + sh
	_update_hover()
	if tut > 0:
		_tut_t += dt
		_tutorial_tick()
	for d in decoys:
		if is_instance_valid(d):
			d.get_child(0).rotation.z = sin(_t * 60.0) * 0.06
			d.get_child(0).position.y = abs(sin(_t * 30.0)) * 0.03
			var sp = d.get_meta("snd", null)
			if sp == null or not is_instance_valid(sp) or not sp.playing:
				d.set_meta("snd", Sfx.play(d.get_meta("kind", "ring"), -1.0))
			var fl = d.get_meta("flicker", null)
			if fl: fl.light_energy = 1.2 + randf() * 1.8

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
		extra = {"yarn": "\nrolls fast, fits under tables", "clock": "\nE = leave a ringing clock",
			"tv": "\nE = leave a blaring TV", "washer": "\nE = leave a rumbling washer", "lamp": "\nE = lights out!",
			"speaker": "\nE = lullaby (sends Granny to sleep, once)", "shoes": "\nleaves a short muddy trail Granny follows once",
			"cat": "\nGranny ignores cats (the real cat doesn't)"}.get(hovered.kind, "")
		game.show_hover(("CLICK: become %s" % what) + extra if near else "%s · too far, sneak closer" % what, near)
	else:
		game.show_hover("", false)

func _unhandled_input(ev: InputEvent) -> void:
	if not can_move(): return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		if hovered:
			if in_lift:
				toast("You're in the elevator! Press E to ride it.")
			elif player.global_position.distance_to(hovered.global_position) <= REACH:
				if player.energy < 0.15:
					toast("Too tired to shift! Wait for the SHIFT bar to fill.")
				elif player.form in Player.SMALL_K and player._blocked_above():
					toast("Roll out from under there first!")
				else:
					player.become(hovered)
					_tutorial("disguised")
			else:
				toast("Too far away. Sneak closer!")
	elif ev.is_action_pressed("throw") or (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT):
		_throw_pebble()
	elif ev.is_action_pressed("back"):
		if player.unbecome():
			_tutorial("undisguised")
	elif ev.is_action_pressed("turn_l"):
		player.turn(1)
	elif ev.is_action_pressed("turn_r"):
		player.turn(-1)
	elif ev.is_action_pressed("power"):
		if in_lift:
			_ride()
		else:
			_use_power()

## E: what the object you are can do.
func _use_power() -> void:
	match player.form:
		"clock", "tv", "washer":
			_drop_decoy(player.form)
		"lamp":
			if dark_t > 0.0 or lamp_cd > 0.0:
				toast("The lamp needs a moment to cool down...")
			else:
				_lights_out()
		"speaker":
			if speaker_used:
				toast("The speaker's batteries are flat. One lullaby per room!")
			else:
				_lullaby()
		"shoes":
			toast("Just walk! %d muddy steps left. If Granny sees a NEW trail she follows it to the end (once)." % mud_left)
		"yarn":
			if hold_sneeze(): return
			toast("Yarn balls have no E power, but they roll fast and fit under tables!")
		"cat":
			toast("You're a cat! Granny ignores cats... but the REAL cat will hiss at you.")
		"":
			toast("Turn into an object first. Some objects have a power on  E.")
		_:
			toast("This object has no power. Try a clock, lamp, TV, speaker or washing machine.")

## Toss a pebble where the mouse points. The clack draws Granny over to look.
func _throw_pebble(at = null) -> void:
	if player.form != "":
		toast("Only the thief can throw pebbles. Press SPACE to turn back first."); return
	if pebbles <= 0:
		toast("No pebbles left on this floor!"); return
	var mp := get_viewport().get_mouse_position()
	var o := cam.project_ray_origin(mp); var n := cam.project_ray_normal(mp)
	if n.y > -0.01: return
	var hit: Vector3 = o + n * (-o.y / n.y)
	if at is Vector3: hit = at
	var from := player.global_position
	var d := hit - from; d.y = 0
	if d.length() > 7.0: d = d.normalized() * 7.0
	var to := from + d
	to.x = clamp(to.x, 0.3, W - 0.3); to.z = clamp(to.z, 0.3, D - 0.3)
	pebbles -= 1
	game.update_hud()
	Sfx.play("whoosh", -6.0, 1.4)
	var pb := MeshInstance3D.new(); pb.mesh = Toy.sphere(0.06); pb.material_override = Toy.mat(Color("9a9aa6"), 0.7)
	add_child(pb)
	var start := from + Vector3(0, 1.0, 0)
	var tw := create_tween()
	tw.tween_method(func(k: float):
		if is_instance_valid(pb):
			var p := start.lerp(to, k); p.y = lerp(start.y, 0.06, k) + sin(k * PI) * 1.4
			pb.global_position = p, 0.0, 1.0, 0.55)
	tw.tween_callback(func():
		Sfx.play("click", 0.0, 0.7)
		Sfx.play("tick", -2.0, 0.6)
		poof(to + Vector3(0, 0.1, 0), Color("c9c9d6"))
		granny.hear(to)
		var fade := pb.create_tween(); fade.tween_interval(4.0); fade.tween_property(pb, "scale", Vector3.ZERO, 0.4); fade.tween_callback(pb.queue_free))
	toast("Pebble! (%d left)" % pebbles)

func _lights_out() -> void:
	dark_t = 7.0; lamp_cd = 16.0
	for l in lights: l[0].light_energy = l[1] * 0.12
	Sfx.play("click", -2.0)
	granny.say(["Who turned off the lights?!", "Eh?! I can't see a thing!", "Blasted fuses!"].pick_random(), 2.2)
	toast("Lights out! Granny can barely see for 7 seconds.")
	_tutorial("power")

func _lullaby() -> void:
	speaker_used = true
	Sfx.play("lullaby", 0.0)
	var slept := false
	if granny.active and granny.global_position.distance_to(player.global_position) < 8.0:
		granny.fall_asleep(9.0); slept = true
	if kitty and kitty.global_position.distance_to(player.global_position) < 8.0:
		kitty.fall_asleep(9.0); slept = true
	toast("Lullaby! " + ("Night night... she's asleep for a few seconds. GO!" if slept else "...but nobody was close enough to hear it."))
	_tutorial("power")

func is_dark() -> bool:
	return dark_t > 0.0

# ---------------------------------------------------------------- footprints (shoes)
const MUD_STEPS := 14       # footprints per pair of shoes
const MUD_TIME := 12.0      # seconds a footprint lasts
var _trail := 0
var mud_left := 0
var _last_form := ""

func _update_prints(dt: float) -> void:
	if player.form == "shoes" and _last_form != "shoes":
		_trail += 1; mud_left = MUD_STEPS
	_last_form = player.form
	if player.form == "shoes" and player.moving and can_move() and mud_left > 0:
		var pp := player.global_position
		_print_dist += Vector2(pp.x - _last_pp.x, pp.z - _last_pp.z).length()
		if _print_dist > 0.3:
			_print_dist = 0.0
			_print_side *= -1.0
			var v := Vector2(player.velocity.x, player.velocity.z)
			var ang := atan2(v.x, v.y)
			var side := Vector3(cos(ang), 0, -sin(ang)) * 0.08 * _print_side
			var n := MeshInstance3D.new(); n.mesh = Toy.cyl(0.05, 0.05, 0.01)
			var m := StandardMaterial3D.new(); m.albedo_color = Color("3a2618"); m.roughness = 0.9
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			n.material_override = m
			n.scale = Vector3(0.75, 1, 1.5); n.rotation.y = ang
			add_child(n); n.global_position = pp + side + Vector3(0, 0.012, 0)
			_print_id += 1
			mud_left -= 1
			prints.append({"n": n, "t": 0.0, "id": _print_id, "trail": _trail})
			if mud_left == 0: toast("Out of mud! Become the shoes again for a fresh trail.")
	_last_pp = player.global_position
	for i in range(prints.size() - 1, -1, -1):
		var f = prints[i]
		f.t += dt
		if f.t > MUD_TIME - 3.0:
			(f.n.material_override as StandardMaterial3D).albedo_color.a = clamp((MUD_TIME - f.t) / 3.0, 0.0, 1.0)
		if f.t > MUD_TIME:
			f.n.queue_free(); prints.remove_at(i)

## The newest footprint Granny can see from where she stands, from a trail she hasn't followed yet.
func visible_print(from: Vector3, fwd: Vector3, rng: float, ang: float, done: Dictionary):
	for i in range(prints.size() - 1, -1, -1):
		if done.has(prints[i].trail): continue
		var p: Vector3 = prints[i].n.global_position
		var to := p - from; to.y = 0
		if to.length() < rng and rad_to_deg(fwd.angle_to(to)) < ang:
			return prints[i]
	return null

## Where a trail ends (its newest footprint), or INF if it has faded away.
func trail_end(trail: int) -> Vector3:
	for i in range(prints.size() - 1, -1, -1):
		if prints[i].trail == trail: return prints[i].n.global_position
	return Vector3.INF

# ---------------------------------------------------------------- glasses on tables
var _ut: Prop = null          # glass table we're hiding under
var _wob := 0.0
var _sneeze_t := 4.0
var _sneeze_win := 0.0
var _wob_lab: Label3D
var _bump_cd := 0.0

func _glass_tables() -> Array:
	var out := []
	for g in glasses:
		if not g.fallen and not out.has(g.table): out.append(g.table)
	return out

func _under(t: Prop) -> bool:
	var local := t.to_local(player.global_position)
	return abs(local.x) < t.size.x * 0.5 + 0.05 and abs(local.z) < t.size.z * 0.5 + 0.05

## Under a table with glasses on top: keep steady (don't move, hold in sneezes with E) or they fall.
func _update_glasses(dt: float) -> void:
	_bump_cd -= dt
	if frozen: return
	# bumping into a glass table hard knocks them over
	if _bump_cd <= 0.0 and player.velocity.length() > 2.0:
		for i in player.get_slide_collision_count():
			var col = player.get_slide_collision(i).get_collider()
			if col is Prop and _glass_tables().has(col):
				_bump_cd = 1.0
				if col.has_meta("bumped"):
					_wobble_table(col, 1.0)
				else:
					col.set_meta("bumped", true)
					_wobble_table(col, 0.55)
	var now: Prop = null
	if player.form == "yarn":
		for t in _glass_tables():
			if _under(t): now = t; break
	if now != _ut:
		_ut = now; _wob = 0.0 if now else _wob
		_sneeze_t = randf_range(2.5, 4.0); _sneeze_win = 0.0
		if now:
			if player.velocity.length() > 4.2: _wob = 0.45
			if not _wob_lab:
				_wob_lab = Label3D.new(); _wob_lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				_wob_lab.font_size = 48; _wob_lab.outline_size = 14; _wob_lab.pixel_size = 0.006; _wob_lab.no_depth_test = true
				add_child(_wob_lab)
	if _wob_lab: _wob_lab.visible = _ut != null
	if _ut == null:
		return
	_wob += dt * (0.55 if player.moving else -0.2)
	_sneeze_t -= dt
	if _sneeze_t <= 0.0 and _sneeze_win <= 0.0:
		_sneeze_win = 1.1
		Sfx.play("wobble", -6.0, 1.4)
	if _sneeze_win > 0.0:
		_sneeze_win -= dt
		if _sneeze_win <= 0.0:
			_wob += 0.6; _sneeze_t = randf_range(3.0, 5.0)
			toast("ACHOO! The glasses rattle!")
			Sfx.play("wobble", -2.0)
	_wob = clamp(_wob, 0.0, 1.0)
	for g in glasses:
		if g.table == _ut and not g.fallen:
			g.n.rotation.z = sin(_t * 30.0) * 0.12 * _wob
	var bars := int(round((1.0 - _wob) * 6))
	_wob_lab.position = _ut.global_position + Vector3(0, _ut.size.y + 0.75, 0)
	if _sneeze_win > 0.0:
		_wob_lab.text = "Ah... ahh...  press E!"; _wob_lab.modulate = Color("ffd54a")
	else:
		_wob_lab.text = "STEADY  [" + "|".repeat(bars * 2) + " ".repeat((6 - bars) * 2) + "]"; _wob_lab.modulate = Color("8affb0").lerp(Color("ff5a4a"), _wob)
	if _wob >= 1.0:
		_wobble_table(_ut, 1.0)

func hold_sneeze() -> bool:
	if _ut == null or _sneeze_win <= 0.0: return false
	_sneeze_win = 0.0; _sneeze_t = randf_range(3.0, 5.5)
	toast("...phew. Held it in!")
	return true

func _wobble_table(t: Prop, amount: float) -> void:
	if amount < 1.0:
		# a nudge: they wobble, and fall if it was a big bump
		for g in glasses:
			if g.table == t and not g.fallen:
				var tw := create_tween()
				tw.tween_property(g.n, "rotation:z", 0.35, 0.08); tw.tween_property(g.n, "rotation:z", -0.25, 0.1); tw.tween_property(g.n, "rotation:z", 0.0, 0.12)
		Sfx.play("wobble", -4.0)
		if amount < 0.7: 
			toast("Careful! You bumped the table!")
			if t == _ut: _wob += amount
			return
	# CRASH
	var first := true
	for g in glasses:
		if g.table == t and not g.fallen:
			g.fallen = true
			var side := Vector3(randf_range(-1, 1), 0, 0.9).normalized() * (t.size.z * 0.5 + 0.25)
			var tw := create_tween().set_parallel(true)
			tw.tween_property(g.n, "position", Vector3(g.n.position.x + side.x, 0.05, g.n.position.z + side.z), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_property(g.n, "rotation:x", PI / 2, 0.35)
			if first:
				first = false
				get_tree().create_timer(0.33).timeout.connect(func(): poof(g.n.global_position, Color("cfe8ff")))
	Sfx.play("smash", 0.0)
	_shake = 0.6
	toast("CRASH! The glasses fell! Granny's coming!")
	_ut = null
	if _wob_lab: _wob_lab.visible = false
	granny.alert(t.global_position + Vector3(0, 0, t.size.z * 0.5 + 0.5), false)
	granny.say(["MY CRYSTAL!", "Who broke my good glasses?!", "That was my WEDDING glass!"].pick_random(), 2.4)

func blends_in(kind: String, pos: Vector3, _who) -> bool:
	if not kinds.has(kind): return false
	for p in kinds[kind]:
		if Vector2(p.x - pos.x, p.z - pos.z).length() <= BLEND:
			return true
	return false

func _drop_decoy(kind := "clock") -> void:
	if decoys.size() > 0:
		toast("Granny is still busy with your last trick!")
		return
	var d := Node3D.new()
	var snd := "ring"
	match kind:
		"tv":
			d.add_child(Prop.build_visual("televisionVintage")); snd = "tv"
			var gl := OmniLight3D.new(); gl.light_color = Color("8fd0ff"); gl.light_energy = 2.0; gl.omni_range = 2.5; gl.position = Vector3(0, 0.4, -0.5)
			d.add_child(gl); d.set_meta("flicker", gl)
		"washer":
			d.add_child(Prop.build_visual("washer")); snd = "spin"
		_:
			d.add_child(Toy.make_clock())
	add_child(d)
	d.global_position = player.global_position
	d.rotation.y = player.disguise.rotation.y if player.disguise else 0.0
	decoys.append(d)
	var p := Sfx.play(snd, -1.0)
	d.set_meta("snd", p)
	d.set_meta("kind", snd)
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
		granny.say(data.granny.get("late_line", "Who's in my house?!"), 2.5)
		Sfx.play("huh", -2.0, 0.8)
	player.energy = min(1.0, player.energy + 0.35)
	_tutorial("coin")
	_check_exit()

func _update_key(dt: float) -> void:
	_key_cd -= dt
	if key_node == null or has_key: return
	key_node.rotation.y += dt * 1.5
	if not can_move(): return
	var hp := key_host.global_position; var pp := player.global_position
	var reach: float = max(key_host.size.x, key_host.size.z) / 2.0 + (0.85 if key_need == "tall" else 1.0)
	if Vector2(hp.x - pp.x, hp.z - pp.z).length() > reach: return
	var ok: bool = player.form in (TALL if key_need == "tall" else SMALL)
	if ok:
		_get_key()
	elif _key_cd <= 0.0:
		_key_cd = 4.0
		if key_need == "tall":
			toast("The key is up there, out of reach! Become something TALL (lamp, coat rack).")
		else:
			toast("The key is under there, too low! Become something SMALL (yarn, shoes, pillow).")

func key_clue() -> String:
	if not data.has("key"): return ""
	if key_need == "tall": return "up HIGH in the %s.  Be TALL!" % data.key.room
	return "UNDER something in the %s.  Be SMALL!" % data.key.room

func _get_key() -> void:
	has_key = true
	Sfx.play("sparkle", -2.0)
	poof(key_node.global_position, Color("ffd54a"))
	var tw := create_tween()
	tw.tween_property(key_node, "global_position", player.global_position + Vector3(0, 1.4, 0), 0.35)
	tw.tween_property(key_node, "scale", Vector3.ZERO, 0.25)
	tw.tween_callback(key_node.queue_free)
	toast("You got the ELEVATOR KEY!" + ("" if coins.is_empty() else "  Now grab the rest of the coins."))
	game.update_hud()
	_check_exit()

func _check_exit() -> void:
	if exit_open: return
	if not has_key:
		if coins.is_empty(): toast("All the coins! Now find the elevator KEY.  Clue: " + key_clue())
		return
	if not coins.is_empty(): return
	if data.has("ruby") and not has_ruby: return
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
	_check_exit()

func _open_exit() -> void:
	exit_open = true
	Sfx.play("ding", -3.0)
	_lift_doors(true)
	lift_lamp.material_override = Toy.mat(Color("4aff7a"), 0.3, 2.0)
	door_glow.visible = true
	toast("The %s is open! Get inside and press E." % ("gate" if "GATE" in data.get("exit_label", "") else "elevator"))

func _get_denture() -> void:
	denture_got = true
	Sfx.play("sparkle", -2.0)
	poof(denture.global_position + Vector3(0, 0.2, 0), Color("ffd54a"))
	denture.queue_free(); denture = null
	toast("SECRET! Granny's GOLDEN DENTURES! (+1 star)")
	game.update_hud()

func caught(line: String) -> void:
	if frozen: return
	if escape_ready:
		escape_ready = false
		granny.say(line + "  ...OOF, my BACK!", 2.4)
		_shake = 0.8
		Sfx.play("bonk", -2.0)
		if player.form != "": player.unbecome(true)
		player.stun = 0.0
		granny.daze(2.4)
		poof(player.global_position + Vector3(0, 0.6, 0), Color("ffd54a"))
		toast("She GRABBED you... but you wriggled FREE!  RUN and hide!")
		return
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
	var done := "The way out is open! Get INSIDE and press  E."
	match index:
		0:
			if ev == "start":
				tut = 1; game.tip("Granny's house. Her RUBY is upstairs.\nSneak with  W A S D  and grab the gold coins!")
			elif ev == "coin" and tut == 1:
				tut = 2; game.tip("Uh oh, Granny's out with her torch!\nPoint your mouse at a BUSH or GNOME and CLICK to become it.\nThen DON'T MOVE.", true)
			elif ev == "disguised" and tut == 2:
				tut = 3; _tut_t = 0.0
				game.tip("Granny only notices things that MOVE...\n...or things that look OUT OF PLACE.\nGREEN ring = you blend in.  RED ring = she'll come and poke you.\nQ / F  turns you round.")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip(done)
		1:
			if ev == "start":
				tut = 1; game.tip("New trick: SHOES (by the door mat).\nWalk as shoes and you leave a short MUDDY TRAIL (it dries up fast).\nIf Granny spots a new trail she follows it to the END. Lure her away!")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip(done + "\nGranny can't follow you into the elevator.")
		2:
			if ev == "start":
				tut = 1; game.tip("Careful! Tables have GLASSES on top.\nBump a table and they SMASH... and Granny comes running.\nHiding under one as the yarn ball? Keep it STEADY.")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip(done)
		3:
			if ev == "start":
				tut = 1; game.tip("The YARN BALL rolls FAST and slips UNDER tables.\nOne coin is under the coffee table!\nBecome the ALARM CLOCK or a TV and press  E  to leave a noisy decoy.")
			elif ev == "decoy":
				tut = 4; game.tip("Now's your chance. Grab the coins while she's busy!")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip(done)
		4:
			if ev == "start":
				tut = 1; game.tip("The Dining Room. 4 coins, one under the big table.\nTip: become a LAMP and press  E  for LIGHTS OUT. She can barely see in the dark!")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip("The elevator goes UPSTAIRS. Get in and press  E.")
		5:
			if ev == "start":
				tut = 1; game.tip("Upstairs lives MITTENS the cat.\nCats sniff out disguises up close, and MEOW for Granny.\nKeep your distance!")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip(done)
		6:
			if ev == "start":
				tut = 1; game.tip("Become the WASHING MACHINE and press  E  for a rumbling decoy.\nOr find the CAT costume: Granny ignores cats...\n...but Mittens will HISS at an impostor!")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip(done)
		7:
			if ev == "start":
				tut = 1; game.tip("Grandpa's SPEAKERS! Become one and press  E\nto play a LULLABY. Granny and Mittens fall asleep.\nOnly works ONCE, so pick your moment!")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip(done)
		8:
			if ev == "start":
				tut = 1; game.tip("Granny's RUBY sits on her bedside table.\nSteal it! She's extra grumpy in here.")
			elif ev == "ruby":
				tut = 9; game.tip("You've got the Ruby! RUN for the elevator!")
		9:
			if ev == "start":
				tut = 1; game.tip("LAST STRETCH! Grab the coins and get out\nthrough the GARDEN GATE with the Ruby!")
			elif ev == "coin" and coins.is_empty():
				tut = 9; game.tip("The gate is open! GO GO GO!")

func _tutorial_tick() -> void:
	if index == 0 and tut == 3 and (_tut_t > 8.0 or (player.form == "" and _tut_t > 1.0)):
		tut = 4
		game.tip("SPACE turns you back into the thief.\nGrab the other 2 coins. If her torch spots you she'll CHASE you:\nrun, get out of her sight, and hide as something that fits!")
