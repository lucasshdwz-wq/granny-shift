## Test robot (only runs with --bot). Walks the routes, uses the powers, reports what happened.
extends Node

var game
var log_lines: Array = []

func say(t: String) -> void:
	print("[BOT] ", t)

func _ready() -> void:
	game = get_parent()
	await get_tree().create_timer(0.5).timeout
	var mode: String = game._test.get("bot", "route")
	if mode == "route": await route_all()
	elif mode == "catch": await catch_test()
	elif mode == "shots": await shots()
	say("DONE")
	get_tree().quit()

func room() -> Room:
	return game.room

func wait_room(i: int) -> void:
	while room() == null or room().index != i or game.state != "play":
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout

func walk_to(p: Vector3, tol := 0.35, timeout := 14.0, straight := false) -> bool:
	var t := 0.0
	var pl := room().player
	while t < timeout:
		if room().frozen: _release(); return false
		var here := pl.global_position
		var d := Vector3(p.x - here.x, 0, p.z - here.z)
		if d.length() < tol: _release(); return true
		var aim := p
		if not straight:
			var path := NavigationServer3D.map_get_path(pl.get_world_3d().navigation_map, here, p, true)
			if path.size() > 1:
				aim = path[1]
				if Vector2(aim.x - here.x, aim.z - here.z).length() < 0.15 and path.size() > 2: aim = path[2]
		var dir := Vector2(aim.x - here.x, aim.z - here.z).normalized()
		_release()
		if dir.x > 0.3: Input.action_press("right")
		if dir.x < -0.3: Input.action_press("left")
		if dir.y > 0.3: Input.action_press("down")
		if dir.y < -0.3: Input.action_press("up")
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_release()
	say("  walk_to %s TIMED OUT at %s" % [p, pl.global_position.snapped(Vector3.ONE * 0.1)])
	return false

func _release() -> void:
	for a in ["left", "right", "up", "down"]: Input.action_release(a)

func nearest(kind: String) -> Prop:
	var best: Prop = null; var bd := 1e9
	for n in room().nav.get_children():
		if n is Prop and n.kind == kind:
			var d: float = n.global_position.distance_to(room().player.global_position)
			if d < bd: bd = d; best = n
	return best

func route_all() -> void:
	game.start_game(0)
	# ---- kitchen, granny asleep for the route test
	await wait_room(0)
	room().granny.disabled = true
	for c in [Vector3(3.0, 0, 5.8), Vector3(9.6, 0, 1.7), Vector3(8.6, 0, 6.9)]:
		var ok := await walk_to(c)
		await get_tree().create_timer(0.2).timeout
		say("  coin at %s reached=%s got=%d" % [c, ok, room().coins_got])
	say("kitchen coins %d/%d exit_open=%s" % [room().coins_got, room().coins_total, room().exit_open])
	var chair := nearest("chair")
	await walk_to(chair.global_position + Vector3(0.0, 0, 0.9), 0.4)
	room().player.become(chair)
	await get_tree().create_timer(0.3).timeout
	say("became %s fits=%s" % [room().player.form, room().player.fits])
	room().player.unbecome()
	await walk_to(Vector3(room().W - 0.2, 0, room().data.exit_z), 0.3)
	# ---- living room
	await wait_room(1)
	room().granny.disabled = true
	var yarn := nearest("yarn")
	await walk_to(yarn.global_position + Vector3(0.5, 0, 0.5), 0.5)
	room().player.become(yarn)
	say("became %s mask=%d" % [room().player.form, room().player.collision_mask])
	await walk_to(Vector3(4.7, 0, 3.4), 0.3)
	await walk_to(Vector3(6.0, 0, 3.4), 0.25, 6.0, true)
	say("under table: coins %d, can stand up? %s" % [room().coins_got, not room().player._blocked_above()])
	await walk_to(Vector3(6.0, 0, 2.2), 0.3, 6.0, true)
	room().player.unbecome()
	say("stood up: form='%s'" % room().player.form)
	var clock := nearest("clock")
	await walk_to(clock.global_position + Vector3(1.0, 0, 0), 0.5)
	room().player.become(clock)
	room()._drop_decoy()
	say("decoy dropped, decoys=%d granny state=%s" % [room().decoys.size(), room().granny.state])
	for c in [Vector3(11.2, 0, 3.0), Vector3(1.5, 0, 2.0)]:
		await walk_to(c)
	say("living coins %d/%d exit_open=%s" % [room().coins_got, room().coins_total, room().exit_open])
	await walk_to(Vector3(room().W - 0.2, 0, room().data.exit_z), 0.3)
	# ---- dining room
	await wait_room(2)
	room().granny.disabled = true
	for c in [Vector3(1.2, 0, 2.0), Vector3(12.1, 0, 1.7), Vector3(8.6, 0, 8.0)]:
		var ok2 := await walk_to(c)
		say("  dining coin %s reached=%s got=%d" % [c, ok2, room().coins_got])
	var y2 := nearest("yarn")
	await walk_to(y2.global_position + Vector3(0.5, 0, 0.5), 0.5)
	room().player.become(y2)
	await walk_to(Vector3(6.05, 0, 2.3), 0.3)
	await walk_to(Vector3(6.05, 0, 4.0), 0.25, 6.0, true)
	await walk_to(Vector3(6.05, 0, 5.8), 0.3, 6.0, true)
	room().player.unbecome()
	say("dining coins %d/%d exit_open=%s" % [room().coins_got, room().coins_total, room().exit_open])
	await walk_to(Vector3(room().W - 0.2, 0, room().data.exit_z), 0.3)
	# ---- bedroom
	await wait_room(3)
	room().granny.disabled = true
	await walk_to(Vector3(6.85, 0, 0.95), 0.3)
	say("ruby=%s exit_open=%s" % [room().has_ruby, room().exit_open])
	await walk_to(Vector3(room().W - 0.2, 0, room().data.exit_z), 0.3)
	await get_tree().create_timer(1.5).timeout
	say("final state=%s catches=%d" % [game.state, game.catches])

func setup_case(kind: String, ppos: Vector3, gpos: Vector3) -> void:
	if room() == null or room().frozen:
		await get_tree().create_timer(3.0).timeout
	await wait_room(0)
	game.load_room(0)
	await get_tree().create_timer(0.5).timeout
	await wait_room(0)
	var r := room()
	r.granny.active = true; r.granny.visible = true; r.granny.grace = 1.0
	r.player.global_position = ppos
	var p := nearest(kind)
	if p: r.player.become(p)
	r.granny.global_position = gpos
	var d := ppos - gpos
	r.granny.rotation.y = atan2(-d.x, -d.z)
	r.granny.patrol = [gpos]
	r.granny._pi = 0
	r.granny.state = "look"

func watch(secs: float, keys: Array = []) -> float:
	var t := 0.0
	for k in keys: Input.action_press(k)
	while not room().frozen and t < secs:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	_release()
	return t

func catch_test() -> void:
	game.start_game(0)
	await wait_room(0)
	await setup_case("", Vector3(4.0, 0, 6.0), Vector3(8.5, 0, 6.0))
	var t := await watch(10.0)
	say("A thief in the open, granny 4.5m away looking: caught=%s at %.1fs (expect caught fast)" % [room().frozen, t])
	await setup_case("chair", Vector3(5.6, 0, 3.6), Vector3(9.0, 0, 3.6))
	say("   chair fits=%s" % room().player.fits)
	t = await watch(10.0)
	say("B chair still next to chairs, granny looking: caught=%s at %.1fs (expect NOT caught)" % [room().frozen, t])
	await setup_case("chair", Vector3(5.6, 0, 3.6), Vector3(9.0, 0, 3.6))
	t = await watch(10.0, ["left"])
	say("C chair hopping while she looks: caught=%s at %.1fs (expect caught)" % [room().frozen, t])
	await setup_case("box", Vector3(4.0, 0, 6.0), Vector3(8.5, 0, 6.0))
	say("   box in open fits=%s" % room().player.fits)
	t = await watch(15.0)
	say("D box in open middle, still: caught=%s at %.1fs state=%s (expect she walks over and pokes = caught)" % [room().frozen, t, room().granny.state])
	await setup_case("box", Vector3(10.0, 0, 3.3), Vector3(6.0, 0, 3.3))
	say("   box next to boxes fits=%s" % room().player.fits)
	t = await watch(10.0)
	say("E box next to real boxes, still: caught=%s at %.1fs (expect NOT caught)" % [room().frozen, t])
	# F: spotted, she chases; we outrun her far away -> she should give up
	await setup_case("", Vector3(4.0, 0, 6.0), Vector3(8.5, 0, 6.0))
	t = 0.0
	while room().granny.state != "chase" and t < 5.0:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	say("F chase started=%s after %.1fs" % [room().granny.state == "chase", t])
	# flee: keep running to whichever room corner is safest
	var corners := [Vector3(1.7, 0, 1.7), Vector3(8.3, 0, 1.8), Vector3(9.3, 0, 6.5), Vector3(2.2, 0, 6.6)]
	var ft := 0.0
	while ft < 9.0 and not room().frozen:
		var me := room().player.global_position; var gp := room().granny.global_position
		var best: Vector3 = corners[0]; var bs := -1e9
		for c in corners:
			var sc: float = gp.distance_to(c) - me.distance_to(c) * 1.2
			if me.distance_to(c) < 1.0: sc -= 5.0
			if sc > bs: bs = sc; best = c
		await walk_to(best, 0.8, 0.25)
		ft += 0.25
	say("  F fled for %.1fs, granny state=%s frozen=%s" % [ft, room().granny.state, room().frozen])
	var st := []
	t = 0.0
	while not room().frozen and t < 12.0:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
		if st.is_empty() or st[-1] != room().granny.state: st.append(room().granny.state)
	say("F after running: caught=%s states=%s" % [room().frozen, st])
	# G: spotted, stand still as thief -> she runs over and catches
	await setup_case("", Vector3(4.0, 0, 6.0), Vector3(8.5, 0, 6.0))
	t = await watch(10.0)
	say("G thief stays put during chase: caught=%s at %.1fs dist=%.2f" % [room().frozen, t, room().granny.global_position.distance_to(room().player.global_position)])

func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(game._test.get("dir", "/tmp") + "/" + n + ".png")

func shots() -> void:
	game.start_game(0)
	await wait_room(0)
	await get_tree().create_timer(2.0).timeout
	await walk_to(Vector3(3.0, 0, 5.8))
	await get_tree().create_timer(2.5).timeout
	room().granny.grace = 999
	await walk_to(Vector3(5.6, 0, 3.6), 0.3)
	room().player.become(nearest("chair"))
	await get_tree().create_timer(2.0).timeout
	await snap("s1_chair")
	room().player.unbecome()
	game.load_room(1)
	await wait_room(1)
	room().granny.grace = 999
	await get_tree().create_timer(2.0).timeout
	await walk_to(Vector3(3.6, 0, 5.2), 0.4)
	room().player.become(nearest("yarn"))
	await get_tree().create_timer(1.5).timeout
	await snap("s2_yarn")
	Input.action_press("right")
	await get_tree().create_timer(0.45).timeout
	await snap("s2b_roll1")
	await get_tree().create_timer(0.3).timeout
	await snap("s2b_roll2")
	_release()
	game.load_room(2)
	await wait_room(2)
	room().granny.grace = 999
	await get_tree().create_timer(4.0).timeout
	await snap("s3_dining")
	await walk_to(Vector3(9.0, 0, 3.0), 0.4)
	await get_tree().create_timer(1.0).timeout
	await snap("s3b_dining_mid")
	game.load_room(3)
	await wait_room(3)
	await get_tree().create_timer(5.0).timeout
	await snap("s4_bed")
