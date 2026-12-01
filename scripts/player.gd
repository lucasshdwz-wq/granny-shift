## The little thief. Sneaks, turns into objects, rolls as yarn, drops ringing clocks.
class_name Player
extends CharacterBody3D

const SPEED := 3.3
const HOP_SPEED := 1.5
const BALL_SPEED := 5.2

var room  # Room
var parts := {}
var visual: Node3D        # thief figure
var disguise: Node3D      # copy of the object we became
var form := ""            # "" = thief, else the kind ("chair", "yarn", "clock"...)
var form_name := ""
var fits := true
var moving := false
var ring: MeshInstance3D
var _t := 0.0
var _step_t := 0.0
var _roll := 0.0
var _squash := 0.0
var shape: CollisionShape3D
var stun := 0.0
var energy := 1.0       # shift energy: drains while disguised, refills as the thief
const SMALL_K := ["yarn", "shoes", "pillow", "gnome", "clock"]
const BIG_K := ["lamp", "coat", "washer", "armchair", "toilet", "speaker", "bush", "tv"]

func shift_cost() -> float:
	if form in SMALL_K: return 0.7
	if form in BIG_K: return 1.5
	return 1.0

func _ready() -> void:
	collision_layer = 16
	collision_mask = Prop.L_SOLID | Prop.L_LOW
	shape = CollisionShape3D.new()
	var cap := CapsuleShape3D.new(); cap.radius = 0.24; cap.height = 1.0
	shape.shape = cap; shape.position.y = 0.5
	add_child(shape)
	parts = Toy.make_thief()
	visual = parts.root
	add_child(visual)
	ring = MeshInstance3D.new()
	ring.mesh = Toy.torus(0.42, 0.5)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.3, 1, 0.45, 0.8)
	ring.material_override = m
	ring.position.y = 0.03; ring.scale = Vector3(1, 0.08, 1)
	ring.visible = false
	add_child(ring)

func is_thief() -> bool:
	return form == ""

func _physics_process(dt: float) -> void:
	if room.can_move():
		if form != "":
			energy -= dt / 12.0 * shift_cost() * {"EASY": 0.7, "HARD": 1.25}.get(String(room.game.get("difficulty")), 1.0)
			if energy <= 0.0:
				energy = 0.0
				if not (form in SMALL_K and _blocked_above()):
					unbecome()
					room.toast("Out of SHIFT energy!  POOF!")
		else:
			energy = min(1.0, energy + dt / 6.0)
	_t += dt
	var inp := Vector2.ZERO
	if room and room.can_move():
		inp = Input.get_vector("left", "right", "up", "down")
	var spd := SPEED
	if form == "yarn": spd = BALL_SPEED
	elif form != "": spd = HOP_SPEED
	if stun > 0.0:
		stun -= dt; inp = Vector2.ZERO
	var want := Vector3(inp.x, 0, inp.y) * spd
	var accel := 18.0 if form != "yarn" else 9.0
	velocity.x = move_toward(velocity.x, want.x, accel * dt * spd)
	velocity.z = move_toward(velocity.z, want.z, accel * dt * spd)
	velocity.y = 0
	move_and_slide()
	global_position.y = 0
	var hv := Vector2(velocity.x, velocity.z)
	moving = hv.length() > 0.25
	if form == "":
		_animate_thief(dt, hv)
	else:
		_animate_disguise(dt, hv)
	fits = true
	if form != "" and room:
		fits = room.blends_in(form, global_position, self)
		ring.visible = true
		var c := Color(0.3, 1, 0.45, 0.85) if fits else Color(1, 0.3, 0.25, 0.9)
		if moving: c = Color(1, 0.8, 0.2, 0.9)
		(ring.material_override as StandardMaterial3D).albedo_color = c
		var s := 1.0 + sin(_t * 6.0) * 0.05
		ring.scale = Vector3(s, 0.08, s)
	else:
		ring.visible = false

func _animate_thief(dt: float, hv: Vector2) -> void:
	var body: Node3D = parts.body
	if hv.length() > 0.1:
		var target := atan2(-hv.x, -hv.y)
		visual.rotation.y = lerp_angle(visual.rotation.y, target, 1.0 - exp(-14.0 * dt))
	var sp := hv.length() / SPEED
	var cyc := _t * 13.0
	body.position.y = abs(sin(cyc)) * 0.06 * sp
	body.rotation.x = -0.18 * sp
	body.rotation.z = sin(cyc) * 0.06 * sp
	var feet: Array = parts.feet
	feet[0].position.z = -0.03 + sin(cyc) * 0.13 * sp
	feet[1].position.z = -0.03 - sin(cyc) * 0.13 * sp
	feet[0].position.y = 0.07 + max(0.0, sin(cyc)) * 0.06 * sp
	feet[1].position.y = 0.07 + max(0.0, -sin(cyc)) * 0.06 * sp
	var hands: Array = parts.hands
	hands[0].position.z = -0.04 - sin(cyc) * 0.1 * sp
	hands[1].position.z = -0.04 + sin(cyc) * 0.1 * sp
	if sp < 0.1:
		body.position.y = sin(_t * 2.5) * 0.012
	_squash = move_toward(_squash, 0.0, dt * 3.0)
	visual.scale = Vector3(1.0 + _squash * 0.4, 1.0 - _squash * 0.5, 1.0 + _squash * 0.4)
	_step_t -= dt * sp
	if sp > 0.3 and _step_t <= 0.0:
		_step_t = 0.24
		Sfx.play("step", -14.0, randf_range(0.9, 1.15))

func _animate_disguise(dt: float, hv: Vector2) -> void:
	if disguise == null: return
	if form == "yarn":
		_roll += hv.length() * dt / 0.17
		if hv.length() > 0.1:
			disguise.rotation.y = atan2(hv.x, hv.y)
		# spin the ball around its own middle (spinning the whole model sank it into the floor)
		var inner: Node3D = disguise.get_child(0).get_child(0)
		if inner.get_child_count() > 0:
			(inner.get_child(0) as Node3D).rotation.x = _roll
		disguise.position.y = 0
	else:
		# hops along like a sneaky piece of furniture
		if hv.length() > 0.1:
			var hop: float = abs(sin(_t * 9.0))
			disguise.position.y = hop * 0.12
			disguise.rotation.z = sin(_t * 9.0) * 0.08
			if hop < 0.12 and _step_t <= 0.0:
				_step_t = 0.2
				Sfx.play("step", -10.0, 0.7)
		else:
			disguise.position.y = lerp(disguise.position.y, 0.0, 1.0 - exp(-20.0 * dt))
			disguise.rotation.z = lerp(disguise.rotation.z, 0.0, 1.0 - exp(-20.0 * dt))
		_step_t -= dt
	_squash = move_toward(_squash, 0.0, dt * 3.0)
	var s := 1.0 + _squash
	disguise.scale = Vector3(s, 1.0 - _squash * 0.6, s)

func become(p: Prop) -> void:
	if disguise:
		disguise.queue_free()
	form = p.kind
	form_name = p.nice_name
	var src = p.get_meta("src")
	var holder: Node3D
	if src is String and src.begins_with("@"):
		holder = Prop.build_visual(Room.special(src))
	else:
		holder = Prop.build_visual(src)
	disguise = Node3D.new()
	disguise.add_child(holder)
	disguise.rotation.y = p.rotation.y
	add_child(disguise)
	visual.visible = false
	_squash = 0.5
	if form in SMALL_K:
		collision_mask = Prop.L_SOLID
		(shape.shape as CapsuleShape3D).radius = 0.17
		(shape.shape as CapsuleShape3D).height = 0.34
		shape.position.y = 0.17
	else:
		_restore_shape()
	room.poof(global_position + Vector3(0, 0.5, 0))
	Sfx.play("poof", -4.0, randf_range(0.95, 1.1))

## Q / F: turn the object you've become.
func turn(dir: int) -> void:
	if disguise == null:
		return
	var tw := create_tween()
	tw.tween_property(disguise, "rotation:y", disguise.rotation.y + dir * PI / 4.0, 0.15)
	_squash = 0.25
	Sfx.play("tick", -6.0, 0.8)

func unbecome(force := false) -> bool:
	if form == "": return false
	if form in SMALL_K and _blocked_above() and not force:
		room.toast("No room to stand up under here! Roll out first.")
		return false
	if disguise:
		disguise.queue_free(); disguise = null
	form = ""; form_name = ""
	visual.visible = true
	_squash = 0.6
	_restore_shape()
	room.poof(global_position + Vector3(0, 0.5, 0))
	Sfx.play("unpoof", -4.0)
	return true

func _restore_shape() -> void:
	collision_mask = Prop.L_SOLID | Prop.L_LOW
	(shape.shape as CapsuleShape3D).radius = 0.24
	(shape.shape as CapsuleShape3D).height = 1.0
	shape.position.y = 0.5

func _blocked_above() -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new(); cap.radius = 0.22; cap.height = 1.0
	q.shape = cap
	q.transform = Transform3D(Basis(), global_position + Vector3(0, 0.5, 0))
	q.collision_mask = Prop.L_LOW
	return get_world_3d().direct_space_state.intersect_shape(q, 1).size() > 0
