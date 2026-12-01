## Granny's cat: wanders, meows when it sees the thief, sniffs out disguises and hisses at fake cats.
class_name Kitty
extends CharacterBody3D

var room
var player: Player
var granny: Granny
var patrol: Array = []
var _pi := 0
var parts := {}
var agent: NavigationAgent3D
var mark: Label3D
var _t := 0.0
var _wait := 0.0
var _cd := 8.0            # starts calm so it can't spot you the moment you arrive
var _sniff := 0.0
var sleep_t := 0.0
var speed := 1.5
var view_range := 4.5
var view_angle := 70.0
var _ready_nav := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = Prop.L_SOLID | 8
	var cs := CollisionShape3D.new(); var sh := SphereShape3D.new(); sh.radius = 0.18; cs.shape = sh; cs.position.y = 0.18
	add_child(cs)
	parts = Toy.make_cat()
	add_child(parts.root)
	agent = NavigationAgent3D.new(); agent.radius = 0.2; agent.height = 0.4
	agent.path_desired_distance = 0.3; agent.target_desired_distance = 0.35
	add_child(agent)
	mark = Label3D.new(); mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED; mark.no_depth_test = true
	mark.font_size = 64; mark.outline_size = 16; mark.pixel_size = 0.005; mark.position = Vector3(0, 0.75, 0)
	add_child(mark)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_ready_nav = true
	if patrol.size() > 0: agent.target_position = patrol[0]

func fall_asleep(t: float) -> void:
	sleep_t = t
	mark.text = "zZ"; mark.modulate = Color("9fd3ff")

func _physics_process(dt: float) -> void:
	_t += dt
	_cd -= dt
	if not _ready_nav or room.frozen:
		_anim(0.0); return
	if sleep_t > 0.0:
		sleep_t -= dt
		mark.visible = true; mark.text = "zZ"
		parts.body.rotation.z = lerp(parts.body.rotation.z, 1.3, 0.1)
		if sleep_t <= 0.0: parts.body.rotation.z = 0.0
		return
	mark.visible = _cd > 1.5 and _cd < 8.0
	_look()
	var v := Vector3.ZERO
	if _wait > 0.0:
		_wait -= dt
		rotation.y += sin(_t * 1.3) * dt * 1.2
	elif patrol.size() > 0:
		if agent.is_navigation_finished() or global_position.distance_to(patrol[_pi]) < 0.4:
			_pi = (_pi + 1) % patrol.size()
			agent.target_position = patrol[_pi]
			_wait = randf_range(1.0, 2.5)
		else:
			var d := agent.get_next_path_position() - global_position; d.y = 0
			if d.length() > 0.01:
				v = d.normalized() * speed
				rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-8.0 * dt))
	velocity = v
	move_and_slide()
	global_position.y = 0
	_anim(v.length())

func _look() -> void:
	if _cd > 0.0 or room.player_safe(): return
	var to := player.global_position - global_position; to.y = 0
	var dist := to.length()
	# fake cat: hiss at it from close by
	if player.form == "cat" and dist < 2.3:
		_alarm("hiss", false, "HSSSS!")
		return
	if dist > view_range: return
	var fwd := -global_transform.basis.z; fwd.y = 0
	if dist > 0.6 and rad_to_deg(fwd.angle_to(to)) > view_angle: return
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 0.3, 0), player.global_position + Vector3(0, 0.25, 0), Prop.L_SOLID)
	if not get_world_3d().direct_space_state.intersect_ray(q).is_empty(): return
	if player.form == "" or (player.moving and player.form != "cat"):
		_alarm("meow", true, "MEOW!!")
	elif player.form != "cat" and dist < 1.4:
		# sniffing a suspicious object
		_sniff += get_physics_process_delta_time()
		rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), 0.2)
		if _sniff > 1.2:
			_sniff = 0.0
			_alarm("hiss", false, "sniff... HSSS!")
	else:
		_sniff = max(0.0, _sniff - get_physics_process_delta_time())

func _alarm(snd: String, chase: bool, txt: String) -> void:
	_cd = 5.0
	Sfx.play(snd, 0.0, randf_range(0.95, 1.1))
	mark.text = txt; mark.modulate = Color("ffb030") if not chase else Color("ff4a3a")
	mark.visible = true
	var to := player.global_position - global_position
	rotation.y = atan2(-to.x, -to.z)
	_wait = 1.5
	if granny and granny.active:
		granny.alert(player.global_position, chase)

func _anim(spd: float) -> void:
	var sp: float = clamp(spd / 1.5, 0.0, 1.5)
	var cyc := _t * 14.0
	var f: Array = parts.feet
	for i in 4:
		f[i].position.y = 0.04 + max(0.0, sin(cyc + i * PI * 0.5)) * 0.04 * sp
	parts.tail.rotation.x = sin(_t * 3.0) * 0.3
	parts.head.rotation.y = sin(_t * 0.9) * 0.4 * (1.0 - sp * 0.5)
