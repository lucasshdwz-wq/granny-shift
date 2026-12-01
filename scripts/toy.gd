## Builds the smooth "wooden toy" figures and small props out of rounded shapes.
class_name Toy
extends RefCounted

static var _mats := {}

static func mat(c: Color, rough := 0.55, emit := 0.0) -> StandardMaterial3D:
	var key := "%s_%s_%s" % [c.to_html(), rough, emit]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	_mats[key] = m
	return m

static func part(parent: Node3D, mesh: Mesh, c: Color, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE, rough := 0.55) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(c, rough)
	mi.position = pos
	mi.rotation_degrees = rot
	mi.scale = scl
	parent.add_child(mi)
	return mi

static func sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0
	s.radial_segments = 32; s.rings = 16
	return s

static func capsule(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new(); c.radius = r; c.height = h
	c.radial_segments = 32; c.rings = 8
	return c

static func cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new(); c.top_radius = top; c.bottom_radius = bottom; c.height = h
	c.radial_segments = 32
	return c

static func torus(inner: float, outer: float) -> TorusMesh:
	var t := TorusMesh.new(); t.inner_radius = inner; t.outer_radius = outer
	t.rings = 32; t.ring_segments = 12
	return t

## The thief: small, round, striped jumper, black eye mask, red beanie. Faces -Z.
static func make_thief() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new(); root.add_child(body)
	var navy := Color("2b3150"); var stripe := Color("e9e3d3"); var skin := Color("f2c29b")
	var torso := part(body, capsule(0.24, 0.62), navy, Vector3(0, 0.5, 0))
	for i in 3:
		part(body, cyl(0.245, 0.245, 0.045), stripe, Vector3(0, 0.36 + i * 0.11, 0))
	var head := Node3D.new(); head.position = Vector3(0, 0.92, 0); body.add_child(head)
	part(head, sphere(0.22), skin, Vector3.ZERO)
	part(head, cyl(0.226, 0.226, 0.085), Color("16161c"), Vector3(0, 0.02, 0))  # eye mask
	for x in [-0.08, 0.08]:
		part(head, sphere(0.045), Color.WHITE, Vector3(x, 0.025, -0.195), Vector3.ZERO, Vector3(1, 1, 0.5))
		part(head, sphere(0.022), Color("16161c"), Vector3(x, 0.025, -0.215))
	part(head, sphere(0.05), Color("eaa27f"), Vector3(0, -0.05, -0.21))  # nose
	var hat := part(head, sphere(0.225), Color("c8423b"), Vector3(0, 0.07, 0.0), Vector3.ZERO, Vector3(1, 0.75, 1))
	part(head, cyl(0.232, 0.232, 0.06), Color("a8322c"), Vector3(0, 0.07, 0))
	part(head, sphere(0.07), Color("efe6d2"), Vector3(0, 0.27, 0.02))  # pompom
	var sack := part(body, sphere(0.2), Color("b08a58"), Vector3(0, 0.62, 0.24), Vector3.ZERO, Vector3(1, 1.1, 0.8))
	part(body, sphere(0.06), Color("8f6c42"), Vector3(0, 0.84, 0.25))
	var feet: Array[MeshInstance3D] = []
	for x in [-0.11, 0.11]:
		feet.append(part(root, sphere(0.09), Color("1d1d24"), Vector3(x, 0.07, -0.03), Vector3.ZERO, Vector3(1, 0.7, 1.35)))
	var hands: Array[MeshInstance3D] = []
	for x in [-0.28, 0.28]:
		hands.append(part(body, sphere(0.075), skin, Vector3(x, 0.45, -0.04)))
	return {"root": root, "body": body, "head": head, "feet": feet, "hands": hands}

## Granny: lavender nightgown, pink shawl, grey bun, big round glasses, torch. Faces -Z.
static func make_granny() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new(); root.add_child(body)
	var gown := Color("9b8ac4"); var skin := Color("f0c6a8")
	part(body, cyl(0.2, 0.36, 0.85), gown, Vector3(0, 0.47, 0))
	part(body, cyl(0.362, 0.362, 0.05), Color("f3eee4"), Vector3(0, 0.07, 0))  # lace hem
	part(body, sphere(0.27), Color("e48aa0"), Vector3(0, 0.86, 0), Vector3.ZERO, Vector3(1.05, 0.55, 1.0))  # shawl
	var head := Node3D.new(); head.position = Vector3(0, 1.18, 0); body.add_child(head)
	part(head, sphere(0.21), skin, Vector3.ZERO)
	part(head, sphere(0.215), Color("cfcfd6"), Vector3(0, 0.05, 0.04), Vector3.ZERO, Vector3(1.02, 0.92, 1.0))  # hair
	part(head, sphere(0.1), Color("d9d9e0"), Vector3(0, 0.2, 0.12))  # bun
	part(head, sphere(0.045), Color("e5a98e"), Vector3(0, -0.02, -0.205))  # nose
	for x in [-0.085, 0.085]:
		part(head, torus(0.052, 0.07), Color("3a3340"), Vector3(x, 0.03, -0.19), Vector3(90, 0, 0), Vector3.ONE, 0.3)
		part(head, sphere(0.028), Color("2a2430"), Vector3(x, 0.03, -0.185))
	part(head, sphere(0.05), Color("ef9a9a"), Vector3(-0.14, -0.06, -0.15), Vector3.ZERO, Vector3(1, 0.6, 0.5))
	part(head, sphere(0.05), Color("ef9a9a"), Vector3(0.14, -0.06, -0.15), Vector3.ZERO, Vector3(1, 0.6, 0.5))
	# arm + torch (right hand, pointing forward)
	var arm := Node3D.new(); arm.position = Vector3(0.26, 0.86, -0.05); body.add_child(arm)
	part(arm, capsule(0.065, 0.36), gown, Vector3(0, -0.05, -0.12), Vector3(-70, 0, 0))
	part(arm, sphere(0.07), skin, Vector3(0, -0.11, -0.28))
	var torch := Node3D.new(); torch.position = Vector3(0, -0.1, -0.34); arm.add_child(torch)
	part(torch, cyl(0.045, 0.045, 0.24), Color("3c3c46"), Vector3(0, 0, 0), Vector3(-90, 0, 0), Vector3.ONE, 0.3)
	part(torch, cyl(0.07, 0.05, 0.08), Color("c9c9d2"), Vector3(0, 0, -0.14), Vector3(-90, 0, 0), Vector3.ONE, 0.25)
	var lens := MeshInstance3D.new(); lens.mesh = cyl(0.062, 0.062, 0.01)
	lens.material_override = mat(Color("fff6c8"), 0.2, 4.0)
	lens.rotation_degrees = Vector3(-90, 0, 0); lens.position = Vector3(0, 0, -0.185); torch.add_child(lens)
	part(body, sphere(0.07), skin, Vector3(-0.27, 0.6, -0.02))  # other hand
	var feet: Array[MeshInstance3D] = []
	for x in [-0.12, 0.12]:
		feet.append(part(root, sphere(0.09), Color("f2a7c3"), Vector3(x, 0.06, -0.12), Vector3.ZERO, Vector3(1, 0.6, 1.4)))
	return {"root": root, "body": body, "head": head, "torch": torch, "feet": feet}

## Yarn ball (the rolling power). Sits on the floor, ~0.32 tall.
static func make_yarn(c := Color("d9534f")) -> Node3D:
	var root := Node3D.new()
	var ball := part(root, sphere(0.17), c, Vector3(0, 0.17, 0), Vector3.ZERO, Vector3.ONE, 0.9)
	for i in 4:
		part(ball, torus(0.165, 0.18), c.darkened(0.15), Vector3.ZERO, Vector3(i * 45, i * 30, 20), Vector3.ONE, 0.9)
	part(root, cyl(0.012, 0.012, 0.3), Color("c8b9a6"), Vector3(0.12, 0.3, 0), Vector3(0, 0, 35))
	return root

## Old twin-bell alarm clock (the lure power). ~0.4 tall.
static func make_clock() -> Node3D:
	var root := Node3D.new()
	var brass := Color("d4a948"); var face := Color("f7f1e1")
	var b := Node3D.new(); b.position = Vector3(0, 0.2, 0); root.add_child(b)
	part(b, cyl(0.15, 0.15, 0.09), Color("b23a3a"), Vector3.ZERO, Vector3(90, 0, 0), Vector3.ONE, 0.35)
	part(b, cyl(0.125, 0.125, 0.095), face, Vector3(0, 0, -0.002), Vector3(90, 0, 0), Vector3.ONE, 0.4)
	part(b, Toy.boxm(Vector3(0.015, 0.09, 0.01)), Color("222222"), Vector3(0, 0.035, -0.05), Vector3(0, 0, 0))
	part(b, Toy.boxm(Vector3(0.012, 0.07, 0.01)), Color("222222"), Vector3(0.025, 0.0, -0.05), Vector3(0, 0, -70))
	for x in [-0.09, 0.09]:
		part(b, sphere(0.06), brass, Vector3(x, 0.15, 0), Vector3.ZERO, Vector3(1, 0.7, 1), 0.25)
		part(b, cyl(0.012, 0.012, 0.2), brass, Vector3(x * 1.1, -0.12, 0), Vector3(0, 0, -x * 200), Vector3.ONE, 0.25)
	part(b, cyl(0.01, 0.01, 0.1), brass, Vector3(0, 0.15, 0), Vector3(0, 0, 90), Vector3.ONE, 0.25)
	return root

## Gold coin, spins in the room.
static func make_coin() -> Node3D:
	var root := Node3D.new()
	var c := part(root, cyl(0.17, 0.17, 0.05), Color("ffcf4a"), Vector3.ZERO, Vector3(90, 0, 0), Vector3.ONE, 0.2)
	c.material_override = mat(Color("ffcc33"), 0.2, 0.9)
	var r := part(root, torus(0.13, 0.17), Color("ffdd77"), Vector3.ZERO, Vector3(90, 0, 0), Vector3.ONE, 0.2)
	r.material_override = mat(Color("ffd860"), 0.15, 1.2)
	return root

## Granny's ruby on a little cushion.
static func make_ruby() -> Node3D:
	var root := Node3D.new()
	part(root, cyl(0.16, 0.18, 0.06), Color("6a2a8a"), Vector3(0, 0.03, 0), Vector3.ZERO, Vector3.ONE, 0.8)
	var gem := MeshInstance3D.new()
	var s := SphereMesh.new(); s.radius = 0.12; s.height = 0.24; s.radial_segments = 6; s.rings = 3
	gem.mesh = s; gem.material_override = mat(Color("ff2e55"), 0.05, 1.6)
	gem.position = Vector3(0, 0.17, 0); gem.scale = Vector3(1, 1.25, 1); gem.name = "Gem"
	root.add_child(gem)
	return root

static func boxm(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new(); b.size = size
	return b

## A pair of sneakers (the footprint power). ~0.15 tall.
static func make_shoes() -> Node3D:
	var root := Node3D.new()
	for sx in [-0.09, 0.09]:
		var s := Node3D.new(); s.position = Vector3(sx, 0, 0); s.rotation_degrees.y = sx * 60; root.add_child(s)
		part(s, boxm(Vector3(0.12, 0.04, 0.3)), Color("f4f1ea"), Vector3(0, 0.02, 0))
		part(s, capsule(0.06, 0.28), Color("d9534f"), Vector3(0, 0.08, 0.01), Vector3(90, 0, 0), Vector3(1, 1, 0.8))
		part(s, capsule(0.045, 0.12), Color("d9534f"), Vector3(0, 0.12, 0.08), Vector3(0, 0, 0))
		part(s, boxm(Vector3(0.1, 0.01, 0.1)), Color("ffffff"), Vector3(0, 0.125, -0.03))
	return root

## A cat. Used for Granny's real cat and for the cat costume.
static func make_cat(c := Color("e8964a")) -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new(); root.add_child(body)
	part(body, capsule(0.12, 0.46), c, Vector3(0, 0.17, 0), Vector3(90, 0, 0))
	part(body, capsule(0.1, 0.2), Color("fff3e0"), Vector3(0, 0.13, -0.12), Vector3(90, 0, 0), Vector3(0.9, 1, 0.8))
	var head := Node3D.new(); head.position = Vector3(0, 0.3, -0.24); body.add_child(head)
	part(head, sphere(0.11), c, Vector3.ZERO)
	for ex in [-0.06, 0.06]:
		part(head, cyl(0.0, 0.045, 0.08), c, Vector3(ex, 0.1, 0), Vector3(0, 0, -ex * 200))
		part(head, sphere(0.022), Color("2a2a2a"), Vector3(ex * 0.8, 0.02, -0.095), Vector3.ZERO, Vector3.ONE, 0.2)
	part(head, sphere(0.015), Color("e88a9a"), Vector3(0, -0.02, -0.11))
	var tail := Node3D.new(); tail.position = Vector3(0, 0.22, 0.22); body.add_child(tail)
	part(tail, capsule(0.03, 0.3), c, Vector3(0, 0.12, 0.04), Vector3(-25, 0, 0))
	var feet := []
	for p in [Vector3(-0.07, 0.04, -0.13), Vector3(0.07, 0.04, -0.13), Vector3(-0.07, 0.04, 0.13), Vector3(0.07, 0.04, 0.13)]:
		feet.append(part(body, capsule(0.035, 0.1), c, p))
	return {"root": root, "body": body, "head": head, "tail": tail, "feet": feet}

## Garden bush (round, leafy).
static func make_bush() -> Node3D:
	var root := Node3D.new()
	var g := Color("3f7a3a")
	for p in [Vector3(0, 0.32, 0), Vector3(0.22, 0.24, 0.05), Vector3(-0.2, 0.25, -0.04), Vector3(0.02, 0.24, 0.2), Vector3(0, 0.5, -0.05)]:
		part(root, sphere(0.26), g.lightened(randf_range(-0.05, 0.12)), p, Vector3.ZERO, Vector3.ONE, 0.9)
	return root

## Garden gnome with a red hat.
static func make_gnome() -> Node3D:
	var root := Node3D.new()
	part(root, cyl(0.1, 0.13, 0.26), Color("3f6fb5"), Vector3(0, 0.13, 0))
	part(root, sphere(0.09), Color("f2c29b"), Vector3(0, 0.33, 0))
	part(root, cyl(0.07, 0.1, 0.14), Color("f4f1ea"), Vector3(0, 0.27, -0.05), Vector3(-20, 0, 0))
	part(root, cyl(0.0, 0.1, 0.26), Color("d9534f"), Vector3(0, 0.5, 0), Vector3(-10, 0, 0))
	return root

## Golden false teeth: the secret in every room.
static func make_denture() -> Node3D:
	var root := Node3D.new()
	var gum := Color("e8768a"); var gold := Color("ffcc33")
	part(root, torus(0.07, 0.11), gum, Vector3(0, 0.05, 0), Vector3.ZERO, Vector3(1, 1.6, 0.8), 0.4)
	for i in 7:
		var a := deg_to_rad(-70 + i * 23.3)
		var tooth := part(root, boxm(Vector3(0.035, 0.05, 0.03)), gold, Vector3(sin(a) * 0.09, 0.09, -cos(a) * 0.07), Vector3(0, -rad_to_deg(a), 0))
		tooth.material_override = mat(gold, 0.2, 1.2)
	return root

## Wine glass / vase that sits on tables and can fall off.
static func make_glass(tall := false) -> Node3D:
	var root := Node3D.new()
	var gm := StandardMaterial3D.new(); gm.albedo_color = Color(0.75, 0.9, 1.0, 0.45)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gm.roughness = 0.05
	if tall:
		var v := part(root, cyl(0.06, 0.08, 0.28), Color.WHITE, Vector3(0, 0.14, 0)); v.material_override = mat(Color("6aa0d8"), 0.2)
		part(root, sphere(0.05), Color("ff8fb0"), Vector3(0, 0.32, 0))
		part(root, sphere(0.04), Color("ffe06a"), Vector3(0.04, 0.3, 0.02))
	else:
		var a := part(root, cyl(0.045, 0.02, 0.09), Color.WHITE, Vector3(0, 0.15, 0)); a.material_override = gm
		var b := part(root, cyl(0.008, 0.008, 0.1), Color.WHITE, Vector3(0, 0.06, 0)); b.material_override = gm
		var c := part(root, cyl(0.035, 0.035, 0.01), Color.WHITE, Vector3(0, 0.005, 0)); c.material_override = gm
	return root

## Granny's flying slipper.
static func make_slipper() -> Node3D:
	var root := Node3D.new()
	part(root, capsule(0.07, 0.3), Color("e88aa8"), Vector3.ZERO, Vector3(90, 0, 0), Vector3(1, 1, 0.5))
	part(root, sphere(0.06), Color("ffffff"), Vector3(0, 0.04, -0.08))
	return root
