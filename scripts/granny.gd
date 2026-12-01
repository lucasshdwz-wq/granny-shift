## Granny: patrols with her torch, gets suspicious, pokes odd-looking objects, bonks thieves.
class_name Granny
extends CharacterBody3D

const LINES_CATCH := ["GOTCHA, you little rascal!", "Not in MY house!", "Chairs don't BREATHE, dear.", "I may be old, but I'm not BLIND!", "Out! And wipe your feet!"]
const LINES_POKE_CATCH := ["I KNEW that %s looked shifty!", "Since when do %ss have EYES?!", "A %s? Over HERE? Nice try!"]
const LINES_POKE_MISS := ["Hmm. Must be my eyes.", "Where did I put my glasses...", "Silly me."]
const LINES_LOST := ["Hmph. Must've been the cat.", "Bah. Old house, noisy floors.", "I'll find you, whoever you are..."]
const LINES_IDLE := ["Mmm... cookies...", "Who left the lights on?", "Kids these days...", "Where's my knitting?", "*yawn*"]
const LINES_CHASE := ["THERE you are!", "Come back here, you rascal!", "I SEE you!", "Stop, thief!"]
const LINES_CLOCK := ["Who set this alarm?!", "Three in the morning! Honestly!", "Stupid clock!"]

var room
var player: Player
var speed := 1.4
var view_range := 7.0
var view_angle := 32.0
var patrol: Array = []
var _pi := 0
var state := "patrol"
var meter := 0.0         # 0..1 suspicion, 1 = caught
var _wait := 0.0
var _look_base := 0.0
var _target := Vector3.ZERO
var _poke_t := 0.0
var _t := 0.0
var _say_t := 0.0
var _idle_t := 6.0
var parts := {}
var agent: NavigationAgent3D
var bubble: Label3D
var mark: Label3D
var spot: SpotLight3D
var active := true
var _ready_nav := false
var decoy: Node3D
var saw_player := false   # true this frame
var disabled := false
var grace := 5.0          # seconds at room start where she can't spot you
var _last_seen := Vector3.ZERO   # chase: where she last saw you
var _saw_shift := false          # chase: she watched you turn into something
var _prev_form := ""
var chases := 0
var sleep_t := 0.0
var _done_trails := {}           # muddy trails she already followed (each only once)
var _trail := -1
var _trail_end := Vector3.INF
const LINES_TRACK := ["Who's been tracking MUD in my house?!", "Footprints?! Show yourself!", "Muddy shoes! On my clean floor!"]
var _chase_t := 0.0
const CHASE_MAX := 7.0           # then she runs out of breath

func _ready() -> void:
	collision_layer = 32
	collision_mask = Prop.L_SOLID | Prop.L_LOW | 8
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new(); cap.radius = 0.3; cap.height = 1.3
	cs.shape = cap; cs.position.y = 0.65
	add_child(cs)
	parts = Toy.make_granny()
	add_child(parts.root)
	agent = NavigationAgent3D.new()
	agent.radius = 0.35; agent.height = 1.4
	agent.path_desired_distance = 0.3; agent.target_desired_distance = 0.4
	add_child(agent)
	spot = SpotLight3D.new()
	spot.light_color = Color("fff1c4")
	spot.light_energy = 7.0
	spot.spot_range = view_range + 1.5
	spot.spot_angle = view_angle + 2.0
	spot.spot_attenuation = 0.6
	spot.spot_angle_attenuation = 0.5
	spot.shadow_enabled = true
	spot.rotation_degrees = Vector3(-14, 0, 0)
	parts.torch.add_child(spot)
	spot.position = Vector3(0, 0, -0.2)
	bubble = Label3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.no_depth_test = true
	bubble.font_size = 44; bubble.outline_size = 14
	bubble.modulate = Color.WHITE; bubble.outline_modulate = Color("2a2035")
	bubble.position = Vector3(0, 2.0, 0); bubble.pixel_size = 0.0045
	bubble.width = 600.0; bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(bubble)
	mark = Label3D.new()
	mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mark.no_depth_test = true
	mark.font_size = 96; mark.outline_size = 20; mark.pixel_size = 0.006
	mark.position = Vector3(0, 1.75, 0)
	add_child(mark)
	_look_base = rotation.y
	await get_tree().physics_frame
	await get_tree().physics_frame
	_ready_nav = true
	_go_patrol()

func configure(cfg: Dictionary) -> void:
	speed = cfg.speed; view_range = cfg.range
	patrol = cfg.patrol
	if spot:
		spot.spot_range = view_range + 1.5

func say(t: String, dur := 2.6) -> void:
	bubble.text = t
	_say_t = dur

func _go_patrol() -> void:
	state = "patrol"
	room.escape_ready = true
	if patrol.size() > 0:
		agent.target_position = patrol[_pi]

func _physics_process(dt: float) -> void:
	_t += dt
	_say_t -= dt
	bubble.visible = _say_t > 0.0
	if not active or not _ready_nav or disabled:
		_animate(dt, 0.0)
		return
	if room.frozen:
		_animate(dt, 0.0)
		return
	grace -= dt
	if state == "sleep":
		sleep_t -= dt
		parts.body.rotation.x = lerp(parts.body.rotation.x, 0.35, 0.1)
		parts.head.rotation.x = 0.4
		mark.visible = true; mark.text = "zZz"; mark.modulate = Color("9fd3ff"); mark.scale = Vector3.ONE * (0.9 + sin(_t * 2.0) * 0.1)
		if int(_t * 10) % 25 == 0 and _say_t < 0: Sfx.play("snore", -6.0)
		if sleep_t <= 0.0:
			parts.head.rotation.x = 0.0
			meter = 0.0
			say("*snort* Wha-? Was I asleep?", 2.2)
			_go_patrol()
		velocity = Vector3.ZERO
		return
	if state == "dazed":
		_wait -= dt
		velocity = Vector3.ZERO
		parts.body.rotation.x = 0.3 + sin(_t * 8.0) * 0.08
		mark.visible = true; mark.text = "@#!"; mark.modulate = Color("ffd23f")
		if _wait <= 0.0:
			parts.body.rotation.x = 0.0
			_start_chase()
		_animate(dt, 0.0)
		return
	saw_player = grace <= 0.0 and not room.player_safe() and _can_see_player()
	# footprints: she must follow them to the end before anything else
	if state in ["patrol", "look", "suspicious", "investigate"]:
		var fwd := -global_transform.basis.z; fwd.y = 0
		var fp = room.visible_print(global_position, fwd, _range(), view_angle + 10.0, _done_trails)
		if fp != null:
			_trail = fp.trail; _trail_end = fp.n.global_position
			state = "track"
			say(LINES_TRACK.pick_random(), 2.4)
			Sfx.play("huh", -4.0)
	if state == "track":
		_track_logic(dt)
		return
	if state in ["chase", "search", "puff"]:
		_chase_logic(dt)
		return
	_update_meter(dt)
	var move_to := Vector3.INF
	var spd := speed
	match state:
		"patrol":
			if agent.is_navigation_finished() or global_position.distance_to(patrol[_pi]) < 0.45:
				state = "look"; _wait = randf_range(1.6, 2.6); _look_base = rotation.y
			else:
				move_to = agent.get_next_path_position()
			_idle_t -= dt
			if _idle_t < 0.0:
				_idle_t = randf_range(9.0, 15.0)
				say(LINES_IDLE.pick_random(), 2.2)
		"look":
			_wait -= dt
			rotation.y = _look_base + sin(_t * 1.6) * 0.9
			if _wait <= 0.0:
				_pi = (_pi + 1) % patrol.size()
				_go_patrol()
		"suspicious":
			_face(player.global_position, dt, 6.0)
			if meter <= 0.02:
				say(LINES_LOST.pick_random())
				_go_patrol()
		"investigate":
			agent.target_position = _target
			if global_position.distance_to(_target) < 1.05:
				state = "poke"; _poke_t = 0.9
				Sfx.play("huh", -6.0, 0.8)
			else:
				move_to = agent.get_next_path_position()
				spd = speed * 1.15
		"poke":
			_face(_target, dt, 8.0)
			_poke_t -= dt
			if _poke_t <= 0.0:
				if player.form != "" and player.global_position.distance_to(_target) < 1.3:
					room.caught(LINES_POKE_CATCH.pick_random() % player.form_name.to_upper())
				else:
					say(LINES_POKE_MISS.pick_random())
					meter = 0.0
					_go_patrol()
		"lured":
			if decoy == null or not is_instance_valid(decoy):
				_go_patrol()
			else:
				agent.target_position = decoy.global_position
				if global_position.distance_to(decoy.global_position) < 1.0:
					state = "silence"; _wait = 1.4
					_face(decoy.global_position, dt, 10.0)
				else:
					move_to = agent.get_next_path_position()
					spd = speed * 1.3
		"silence":
			_wait -= dt
			if decoy and is_instance_valid(decoy): _face(decoy.global_position, dt, 8.0)
			if _wait <= 0.0:
				say(LINES_CLOCK.pick_random())
				if decoy and is_instance_valid(decoy):
					room.remove_decoy(decoy)
				decoy = null
				_go_patrol()
	var v := Vector3.ZERO
	if move_to != Vector3.INF:
		var d := move_to - global_position; d.y = 0
		if d.length() > 0.01:
			v = d.normalized() * spd
			_face(global_position + d, dt, 7.0)
	velocity = v
	move_and_slide()
	global_position.y = 0
	_animate(dt, v.length())

func _range() -> float:
	return view_range * (0.4 if room.is_dark() else 1.0)

func _update_meter(dt: float) -> void:
	var rate := 0.0
	var dist := global_position.distance_to(player.global_position)
	if saw_player and state != "lured" and state != "silence":
		if player.form == "cat":
			rate = 0.0
			if _say_t < -4.0 and dist < 4.0:
				say(["Here kitty kitty...", "Oh, Mittens. There you are.", "Shoo, cat."].pick_random(), 1.8)
		elif player.form == "":
			rate = 2.6 if dist > 3.0 else 4.0
		elif player.moving:
			rate = 1.6
		elif player.fits and dist < 3.6 and state not in ["investigate", "poke"]:
			# she remembers her house: staring at a "new" object makes her wonder
			rate = 0.17
			if meter > 0.6:
				state = "investigate"; _target = player.global_position
				say("Hmm... I don't remember that %s being THERE." % player.form_name, 2.4)
				Sfx.play("huh", -4.0)
		elif not player.fits:
			# odd object! go and poke it
			if state != "investigate" and state != "poke":
				state = "investigate"; _target = player.global_position
				say("Hm? Was that %s always there?" % _a(player.form_name), 2.4)
				Sfx.play("huh", -4.0)
			rate = 0.0
	# bumping right into the thief
	if dist < 0.85 and player.form == "" and state != "silence" and grace <= 0.0 and not room.player_safe():
		rate = 20.0
	if saw_player and player.form == "" and state == "lured":
		rate = 1.2
	if rate > 0.0:
		if meter < 0.05: Sfx.play("huh", -6.0)
		meter += rate * dt
		if state in ["patrol", "look"] and meter > 0.15:
			state = "suspicious"
			say(["Hm?", "Who's there?", "Eh?", "What was that?"].pick_random(), 1.4)
	else:
		meter = max(0.0, meter - 0.35 * dt)
	if meter >= 1.0:
		meter = 1.0
		if state not in ["chase", "search", "puff"] and (player.form == "" or player.moving):
			_start_chase()
	mark.visible = meter > 0.02 or state in ["investigate", "poke"]
	if state in ["investigate", "poke"]:
		mark.text = "?"; mark.modulate = Color("ffd23f")
	else:
		mark.text = "?" if meter < 0.7 else "!"
		mark.modulate = Color("ffd23f").lerp(Color("ff3b30"), meter)
	mark.scale = Vector3.ONE * (0.6 + meter * 0.7 + sin(_t * 12.0) * 0.04)

## The cat (or something else) tells her where you are.
func alert(pos: Vector3, chase: bool) -> void:
	if not active or state in ["sleep", "lured", "silence", "poke", "dazed"]: return
	if chase:
		if state not in ["chase", "search"]:
			_start_chase()
			say("What is it, Mittens?! WHO'S THERE?", 2.2)
		_last_seen = pos
		_saw_shift = player.form != ""
		_prev_form = player.form
	elif state not in ["chase", "investigate"]:
		state = "investigate"; _target = pos
		say("Mittens? What did you find?", 2.0)
		_set_mark()

## A noise (a thrown pebble): she goes to look if she's close enough and not busy.
func hear(pos: Vector3) -> void:
	if not active or disabled: return
	if state not in ["patrol", "look", "suspicious", "track"]: return
	if global_position.distance_to(pos) > 11.0: return
	state = "investigate"; _target = pos
	say(["What was THAT?!", "Who's there? Hello?", "Mittens, did you knock something over?"].pick_random(), 2.2)
	Sfx.play("huh", -4.0)
	_set_mark()

## She grabbed you but you wriggled free: she needs a moment.
func daze(t: float) -> void:
	state = "dazed"; _wait = t
	meter = 1.0
	velocity = Vector3.ZERO

func fall_asleep(t: float) -> void:
	if state in ["chase", "search", "puff"]: Sfx.chase(false)
	state = "sleep"; sleep_t = t
	meter = 0.0
	say("Ooh... that's my favourite song... zzz", 2.5)

## Following footprints to the very end of the trail.
func _track_logic(dt: float) -> void:
	var end: Vector3 = room.trail_end(_trail)
	if end == Vector3.INF: end = _trail_end      # dried up: go where she last saw it end
	else: _trail_end = end
	if end == Vector3.INF:
		_done_trails[_trail] = true
		_go_patrol(); return
	agent.target_position = end
	var v := Vector3.ZERO
	if global_position.distance_to(end) < 0.7 or agent.is_navigation_finished():
		_done_trails[_trail] = true
		state = "look"; _wait = 2.2; _look_base = rotation.y
		say(["Hmph. The trail ends here...", "Where did those feet go?!", "Mud everywhere. Somebody's in for it."].pick_random(), 2.2)
	else:
		var d := agent.get_next_path_position() - global_position; d.y = 0
		if d.length() > 0.01:
			v = d.normalized() * speed * 1.2
			_face(global_position + d, dt, 8.0)
	# bumping into the thief still counts
	if player.form == "" and global_position.distance_to(player.global_position) < 0.85 and not room.player_safe():
		meter = 1.0; _start_chase()
	mark.visible = true; mark.text = "?"; mark.modulate = Color("c98a4a")
	velocity = v
	move_and_slide()
	global_position.y = 0
	_animate(dt, v.length())

var _slip_cd := 1.5

## Her secret weapon: the flying slipper. A hit stuns you for a second.
func _throw_slipper(target: Vector3) -> void:
	say(["Take THAT!", "SLIPPER!", "Catch this, you rascal!"].pick_random(), 1.4)
	Sfx.play("whoosh", -3.0)
	var sl: Node3D = Toy.make_slipper()
	room.add_child(sl)
	var from := global_position + Vector3(0, 1.3, 0)
	sl.global_position = from
	target.y = 0.08
	var t := create_tween()
	t.tween_method(func(k: float):
		if not is_instance_valid(sl): return
		var p := from.lerp(target, k); p.y = lerp(from.y, target.y, k) + sin(k * PI) * 1.2
		sl.global_position = p; sl.rotation.y = k * 14.0; sl.rotation.x = k * 6.0, 0.0, 1.0, 0.7)
	t.tween_callback(func():
		if not is_instance_valid(sl): return
		if not room.frozen and not room.player_safe() and Vector2(player.global_position.x - target.x, player.global_position.z - target.z).length() < 0.75:
			player.stun = 1.0
			room.poof(player.global_position + Vector3(0, 0.6, 0), Color("ffd54a"))
			room.toast("BONK! Slipper to the head!")
			Sfx.play("smash", -6.0, 1.6)
		else:
			Sfx.play("click", -6.0)
		var tw := sl.create_tween(); tw.tween_interval(1.5); tw.tween_property(sl, "scale", Vector3.ZERO, 0.3); tw.tween_callback(sl.queue_free))

func _start_chase() -> void:
	state = "chase"
	meter = 1.0
	_last_seen = player.global_position
	_saw_shift = false
	_prev_form = player.form
	_chase_t = 0.0
	chases += 1
	say(LINES_CHASE.pick_random(), 1.8)
	Sfx.play("huh", 0.0, 1.35)
	Sfx.chase(true)
	room.chase_started()
	_set_mark()

func chase_speed() -> float:
	return min(speed * 1.8, 3.0)

func _end_chase(line: String) -> void:
	meter = 0.45
	say(line)
	Sfx.chase(false)
	_go_patrol()

## Chasing: she runs to where she last saw you. Get out of sight and hide in a spot that fits, and she loses you.
func _chase_logic(dt: float) -> void:
	if state == "puff":
		# out of breath: harmless for a moment
		_wait -= dt
		parts.body.rotation.x = 0.35 + sin(_t * 9.0) * 0.06
		if _wait <= 0.0:
			_end_chase("Hmph. I'll get you next time...")
			meter = 0.3
		_set_mark()
		return
	_chase_t += dt
	if _chase_t > CHASE_MAX:
		state = "puff"; _wait = 3.0
		Sfx.chase(false)
		say("*huff* *puff* ...too old for this...", 2.8)
		velocity = Vector3.ZERO
		_set_mark()
		return
	var sees: bool = grace <= 0.0 and not room.player_safe() and _can_see_player(_range() + 2.5, 80.0)
	if player.form != _prev_form:
		if sees: _saw_shift = true     # she watched you turn into it
		_prev_form = player.form
	if player.form == "": _saw_shift = false
	elif sees and player.moving: _saw_shift = true   # she saw that thing move: it's you
	var knows: bool = sees and (player.form == "" or player.moving or _saw_shift)
	if player.form == "cat" and not _saw_shift: knows = false
	var dist := global_position.distance_to(player.global_position)
	_slip_cd -= dt
	if knows and _slip_cd <= 0.0 and dist > 2.0 and dist < 6.0:
		_slip_cd = randf_range(3.5, 5.0)
		_throw_slipper(player.global_position + player.velocity * 0.45)
	if knows:
		_last_seen = player.global_position
		if dist < 0.75:
			if player.form == "":
				Sfx.chase(false)
				room.caught(LINES_CATCH.pick_random())
			else:
				Sfx.chase(false)
				room.caught(LINES_POKE_CATCH.pick_random() % player.form_name.to_upper())
			_animate(dt, 0.0)
			return
		if state == "search":
			state = "chase"
			say(LINES_CHASE.pick_random(), 1.4)
	elif sees and player.form != "" and not player.fits:
		# she lost you, but that object looks wrong... go poke it
		Sfx.chase(false)
		meter = 0.5
		state = "investigate"; _target = player.global_position
		say("Hm? Was that %s always there?" % _a(player.form_name), 2.4)
		_set_mark()
		_animate(dt, 0.0)
		return
	var v := Vector3.ZERO
	if state == "chase":
		agent.target_position = _last_seen
		if global_position.distance_to(_last_seen) < 0.6 or (agent.is_navigation_finished() and not knows):
			state = "search"; _wait = 2.8; _look_base = rotation.y
			say(["Where did you go?!", "Hmm?! Where are you?", "I know you're here..."].pick_random(), 2.0)
		else:
			var nxt := agent.get_next_path_position()
			var d := nxt - global_position; d.y = 0
			if knows and dist < 1.6:
				d = player.global_position - global_position; d.y = 0
			if d.length() > 0.01:
				v = d.normalized() * chase_speed()
				_face(global_position + d, dt, 10.0)
	else: # search: look around where she lost you
		_wait -= dt
		rotation.y = _look_base + sin(_t * 2.2) * 1.3
		if _wait <= 0.0:
			_end_chase(LINES_LOST.pick_random())
	velocity = v
	move_and_slide()
	global_position.y = 0
	_set_mark()
	_animate(dt, v.length())

func _set_mark() -> void:
	mark.visible = meter > 0.02 or state in ["investigate", "poke", "chase", "search"]
	if state == "chase":
		mark.text = "!"; mark.modulate = Color("ff3b30")
		mark.scale = Vector3.ONE * (1.4 + sin(_t * 16.0) * 0.12)
	elif state == "search":
		mark.text = "?"; mark.modulate = Color("ff8a30")
		mark.scale = Vector3.ONE * 1.2
	elif state == "puff":
		mark.text = "~"; mark.modulate = Color("9fd3ff")
		mark.scale = Vector3.ONE * 1.0

func _a(n: String) -> String:
	return ("an " if n.substr(0, 1).to_lower() in ["a", "e", "i", "o", "u"] else "a ") + n

func _can_see_player(rng := -1.0, ang := -1.0) -> bool:
	if rng < 0.0: rng = _range()
	if ang < 0.0: ang = view_angle
	var to := player.global_position - global_position; to.y = 0
	var dist := to.length()
	if dist > rng: return false
	var fwd := -global_transform.basis.z; fwd.y = 0
	if dist > 0.7 and rad_to_deg(fwd.angle_to(to)) > ang: return false
	var space := get_world_3d().direct_space_state
	var eye := global_position + Vector3(0, 1.25, 0)
	var heights := [0.3, 0.8] if player.form != "yarn" else [0.17]
	for h in heights:
		var q := PhysicsRayQueryParameters3D.create(eye, player.global_position + Vector3(0, h, 0), Prop.L_SOLID)
		if space.intersect_ray(q).is_empty():
			return true
	return false

func lure(d: Node3D) -> void:
	if state == "sleep": return
	if state in ["chase", "search", "puff"]:
		Sfx.chase(false)
		meter = 0.5
	decoy = d
	state = "lured"
	say("Eh?! What's that racket?", 1.8)

func _face(p: Vector3, dt: float, k: float) -> void:
	var d := p - global_position
	if Vector2(d.x, d.z).length() < 0.01: return
	var target := atan2(-d.x, -d.z)
	rotation.y = lerp_angle(rotation.y, target, 1.0 - exp(-k * dt))

func _animate(dt: float, spd: float) -> void:
	var body: Node3D = parts.body
	var sp: float = clamp(spd / 1.5, 0.0, 1.4)
	var cyc := _t * 8.0
	body.rotation.z = sin(cyc) * 0.09 * sp
	body.position.y = abs(sin(cyc)) * 0.03 * sp
	var feet: Array = parts.feet
	feet[0].position.z = -0.12 + sin(cyc) * 0.12 * sp
	feet[1].position.z = -0.12 - sin(cyc) * 0.12 * sp
	if state == "poke":
		body.rotation.x = -0.25 + sin(_t * 18.0) * 0.08
	elif state == "puff":
		pass
	else:
		body.rotation.x = lerp(body.rotation.x, 0.0, 1.0 - exp(-8.0 * dt))
	parts.head.rotation.y = sin(_t * 0.7) * 0.15
