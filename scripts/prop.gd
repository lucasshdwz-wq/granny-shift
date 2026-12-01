## A piece of furniture or a small object in the room. Disguisable ones can be copied by the thief.
class_name Prop
extends StaticBody3D

const SCALE := 2.0
const L_SOLID := 1      # walls, tall furniture (blocks thief, ball, granny, sight)
const L_PICK := 2       # things you can click to become
const L_LOW := 4        # tables, beds: block thief + granny, ball rolls under

var kind := ""          # e.g. "chair"; copies blend in near real ones of the same kind
var nice_name := ""
var disguisable := false
var low := false
var model: Node3D
var size := Vector3.ONE
var _hover := false
static var _glow: ShaderMaterial

static func glow_mat() -> ShaderMaterial:
	if _glow == null:
		_glow = ShaderMaterial.new()
		_glow.shader = load("res://scripts/glow.gdshader")
	return _glow

## Builds the visual from a Kenney model name (or a ready Node3D) and centres it on its footprint.
static func build_visual(src) -> Node3D:
	var holder := Node3D.new()
	var inner: Node3D
	if src is String:
		inner = load("res://models/furniture/%s.glb" % src).instantiate()
		inner.scale = Vector3.ONE * SCALE
	else:
		inner = src
	holder.add_child(inner)
	var ab := aabb_of(inner, inner.transform)
	inner.position -= Vector3(ab.position.x + ab.size.x / 2.0, ab.position.y, ab.position.z + ab.size.z / 2.0)
	holder.set_meta("size", ab.size)
	return holder

func setup(src, k := "", name_ := "", disg := false, is_low := false, collide := true) -> Prop:
	kind = k; nice_name = name_ if name_ != "" else k; disguisable = disg; low = is_low
	model = Prop.build_visual(src)
	add_child(model)
	size = model.get_meta("size")
	collision_layer = (L_LOW if low else L_SOLID) | (L_PICK if disguisable else 0)
	collision_mask = 0
	if collide or disguisable:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		var sz := size
		if low:
			sz.y = max(sz.y, 0.5)
		bs.size = Vector3(max(sz.x, 0.12), max(sz.y, 0.12), max(sz.z, 0.12))
		cs.shape = bs; cs.position.y = bs.size.y / 2.0
		add_child(cs)
		if not collide:
			# only clickable, not solid (small things on counters)
			collision_layer = L_PICK
	return self

func set_hover(on: bool) -> void:
	if on == _hover: return
	_hover = on
	for mi in Prop.meshes_of(model):
		mi.material_overlay = Prop.glow_mat() if on else null

static func meshes_of(n: Node) -> Array:
	var out := []
	if n is MeshInstance3D: out.append(n)
	for c in n.get_children(): out.append_array(meshes_of(c))
	return out

static func aabb_of(n: Node, xf: Transform3D) -> AABB:
	var r := AABB(); var first := true
	if n is MeshInstance3D and n.mesh:
		r = xf * n.get_aabb(); first = false
	for c in n.get_children():
		if c is Node3D:
			var a := aabb_of(c, xf * c.transform)
			if a.size != Vector3.ZERO:
				if first: r = a; first = false
				else: r = r.merge(a)
	return r
