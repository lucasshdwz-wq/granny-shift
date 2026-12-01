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
	elif mode == "all": await all_rooms()
	elif mode == "escape": await escape_test()
	elif mode == "mud": await mud_test()
	elif mode == "extras": await extras_test()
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
	var chk := pl.global_position; var chk_t := 0.0; var side := 0.0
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
		chk_t += get_physics_process_delta_time()
		if chk_t > 0.7:
			if here.distance_to(chk) < 0.15: side = 0.45
			chk = here; chk_t = 0.0
		if side > 0.0:
			side -= get_physics_process_delta_time()
			dir = Vector2(-dir.y, dir.x) if int(t * 0.7) % 2 == 0 else Vector2(dir.y, -dir.x)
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

func K() -> float:
	return room().data.get("scale", 1.0)

func calm() -> void:
	room().granny.disabled = true
	if room().kitty: room().kitty.process_mode = Node.PROCESS_MODE_DISABLED

func roll_under(target: Vector3, appr: Vector3, out: Vector3) -> void:
	var y := nearest("yarn")
	if y == null:
		say("  no yarn ball in this room!"); return
	await walk_to(y.global_position + Vector3(0.5, 0, 0.5), 0.6)
	room().player.become(y)
	await walk_to(appr, 0.3)
	var okt := await walk_to(target, 0.25, 6.0, true)
	say("  rolled to %s ok=%s at %s form=%s" % [target, okt, room().player.global_position.snapped(Vector3.ONE * 0.1), room().player.form])
	await get_tree().create_timer(0.2).timeout
	await walk_to(out, 0.3, 6.0, true)
	room().player.unbecome()

func route_all() -> void:
	game.start_game(int(game._test.get("from", "0")))
	for i in range(int(game._test.get("from", "0")), Levels.ROOMS.size()):
		await wait_room(i)
		calm()
		var d: Dictionary = room().data
		var bu: Array = d.get("bot_under", [-9])
		for ci in d.coins.size():
			var c: Vector3 = d.coins[ci]
			if bu[0] == ci:
				await roll_under(c, bu[1], bu[2])
			else:
				await walk_to(c)
			await get_tree().create_timer(0.15).timeout
		for cn in room().coins:
			if is_instance_valid(cn) and cn.visible: say("  MISSED coin at %s player at %s locked=%s" % [cn.global_position, room().player.global_position, d.get("locked")])
		if game._test.has("stop"): get_tree().quit(); return
		if d.has("ruby"):
			await walk_to(Vector3(d.ruby.x, 0, d.ruby.z + 0.6), 0.3)
		# the secret dentures
		var dn: Vector3 = d.denture
		dn.y = 0
		var ok := await walk_to(dn, 0.35, 10.0)
		if not room().denture_got and bu[0] == -1:
			await roll_under(dn, bu[1], bu[2])
		if not room().has_key: await get_key()
		var smashed := 0
		for g in room().glasses: if g.fallen: smashed += 1
		say("ROOM %d %s: coins %d/%d ruby=%s denture=%s key=%s exit_open=%s glasses_fallen=%d energy=%.2f" % [i + 1, d.name, room().coins_got, room().coins_total, room().has_ruby, room().denture_got, room().has_key, room().exit_open, smashed, room().player.energy])
		await walk_to(Vector3(room().W - 0.7, 0, d.exit_z), 0.3)
		await walk_to(Vector3(room().W + 0.7, 0, d.exit_z), 0.25, 5.0, true)
		say("   in_lift=%s" % room().in_lift)
		room()._ride()
	await get_tree().create_timer(2.5).timeout
	say("final state=%s stars=%d catches=%d" % [game.state, game.total_stars(), game.catches])
	say(game.end_text.text)

func get_key() -> void:
	var host: Prop = room().key_host
	var want: Array = Room.TALL if room().key_need == "tall" else Room.SMALL
	var best: Prop = null; var bd := 1e9
	for n in room().nav.get_children():
		if n is Prop and n.kind in want and n.disguisable:
			var dd: float = n.global_position.distance_to(host.global_position)
			if dd < bd: bd = dd; best = n
	if best == null:
		say("  no %s shape near the key!" % room().key_need); return
	await walk_to(best.global_position + Vector3(0, 0, 0.7), 0.45)
	room().player.become(best)
	var hp := host.global_position
	var ap := Vector3(hp.x, 0, hp.z + host.size.z / 2.0 + (0.45 if room().key_need == "tall" else 0.25))
	var ok := await walk_to(ap, 0.4, 12.0)
	var pp := room().player.global_position
	say("  arrived form=%s energy=%.2f dist=%.2f reach=%.2f need=%s" % [room().player.form, room().player.energy, Vector2(pp.x - hp.x, pp.z - hp.z).length(), max(host.size.x, host.size.z) / 2.0 + 0.75, room().key_need])
	await get_tree().create_timer(0.3).timeout
	say("  key: shape=%s host=%s ok=%s got=%s" % [best.kind, host.get_meta("src"), ok, room().has_key])
	room().player.unbecome(true)

func setup_case(kind: String, ppos: Vector3, gpos: Vector3) -> void:
	if room() == null or room().frozen:
		await get_tree().create_timer(3.0).timeout
	await wait_room(2)
	game.load_room(2)
	await get_tree().create_timer(0.5).timeout
	await wait_room(2)
	var r := room()
	ppos *= K(); gpos *= K()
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
	game.start_game(2)
	await wait_room(2)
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
	var corners := [Vector3(1.7, 0, 1.7) * K(), Vector3(8.3, 0, 1.8) * K(), Vector3(9.3, 0, 6.5) * K(), Vector3(2.2, 0, 6.6) * K()]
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
	for i in [0, 1, 2, 5, 6, 7, 9]:
		if i != 0: game.load_room(i)
		await wait_room(i)
		room().granny.grace = 999
		if room().granny.active == false:
			room().granny.active = true; room().granny.visible = true
		await get_tree().create_timer(2.5).timeout
		await snap("r%d" % (i + 1))
		if i == 1:
			room().player.become(nearest("shoes"))
			await walk_to(Vector3(5.0, 0, 5.0), 0.4, 4.0, true)
			await walk_to(Vector3(7.0, 0, 3.0), 0.4, 4.0, true)
			await snap("r2_prints")
			room().player.unbecome()
		if i == 2:
			await roll_under(Vector3(6.5, 0, 4.3), Vector3(4.9, 0, 4.3), Vector3(6.5, 0, 4.3))
			room().player.become(nearest("yarn")) if room().player.form == "" else null
			await get_tree().create_timer(1.0).timeout
			await snap("r3_table")
		if i == 6:
			await walk_to(Vector3(7.0, 0, 1.4), 0.4)
			room().player.become(nearest("cat"))
			await get_tree().create_timer(1.0).timeout
			await snap("r7_catform")
	game.load_room(4)
	await wait_room(4)
	room().granny.grace = 999
	await walk_to(Vector3(5.6, 0, 1.0), 0.4)
	room().player.become(nearest("lamp"))
	room()._use_power()
	await get_tree().create_timer(1.0).timeout
	await snap("r5_dark")

func all_rooms() -> void:
	game.start_game(0)
	var only: String = game._test.get("only", "")
	for i in Levels.ROOMS.size():
		if only != "" and not str(i) in only.split(","): continue
		if i != 0: game.load_room(i)
		await wait_room(i)
		calm()
		await get_tree().create_timer(1.5).timeout
		await snap("a%d" % (i + 1)); say("shot %d" % i)
		room().follow = false
		var k := 0
		for rm in [0]:
			var cx: float = room().W / 2.0
			room().cam.fov = 50
			room().cam.global_position = Vector3(cx, room().W * 0.75 + 6.0, room().D + room().W * 0.35 + 4.0)
			room().cam.look_at(Vector3(cx, 0, room().D * 0.5))
			await get_tree().create_timer(0.25).timeout
			await snap("o%d_%d" % [i + 1, k]); k += 1

func escape_test() -> void:
	game.start_game(1)
	await wait_room(1)
	var r := room()
	r.granny.active = true; r.granny.visible = true; r.granny.grace = 0.0
	var gp: Vector3 = r.granny.global_position
	r.player.global_position = gp + Vector3(0.5, 0, 0)
	r.granny._start_chase()
	var t := 0.0
	while t < 3.0 and r.granny.state != "dazed" and not r.frozen:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	say("first grab: frozen=%s granny=%s escape_ready=%s" % [r.frozen, r.granny.state, r.escape_ready])
	t = 0.0
	while t < 6.0 and not r.frozen:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	say("standing still after: frozen=%s after %.1fs (expect caught for real)" % [r.frozen, t])
	# energy
	await get_tree().create_timer(3.0).timeout
	await wait_room(1)
	r = room(); calm()
	r.player.become(nearest("lamp"))
	t = 0.0
	while r.player.form != "" and t < 20.0:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	say("lamp held for %.1fs before popping (expect ~8s) energy=%.2f" % [t, r.player.energy])
	t = 0.0
	while r.player.energy < 0.99 and t < 10.0:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	say("refilled in %.1fs (expect ~6s)" % t)

func mud_test() -> void:
	game.start_game(1)
	await wait_room(1)
	var r := room()
	r.granny.disabled = true
	var s: Prop = nearest("shoes")
	await walk_to(s.global_position + Vector3(0, 0, 0.6), 0.4)
	r.player.become(s)
	var p0 := r.player.global_position
	await walk_to(p0 + Vector3(4.0, 0, 0), 0.3, 8.0, true)
	await walk_to(p0 + Vector3(8.0, 0, 0), 0.3, 8.0, true)
	say("prints made=%d (max 14) mud_left=%d" % [r.prints.size(), r.mud_left])
	var first: Vector3 = r.prints[0].n.global_position
	r.player.unbecome(true)
	r.player.global_position = Vector3(1.0, 0, 1.0)
	var g := r.granny
	g.disabled = false; g.active = true; g.visible = true; g.grace = 999.0
	g.global_position = first + Vector3(-2.5, 0, 0); g.rotation.y = atan2(-1.0, 0.0)
	g.state = "look"; g._wait = 3.0; g._look_base = g.rotation.y
	var t := 0.0
	while g.state != "track" and t < 4.0:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	say("sees trail -> state=%s after %.1fs" % [g.state, t])
	t = 0.0
	while g.state == "track" and t < 15.0:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
	say("followed to end in %.1fs, now %s, at %s" % [t, g.state, g.global_position.snapped(Vector3.ONE * 0.1)])
	g.global_position = first + Vector3(-2.5, 0, 0); g.rotation.y = atan2(-1.0, 0.0)
	g.state = "look"; g._wait = 3.0; g._look_base = g.rotation.y
	t = 0.0
	var again := false
	while t < 2.5:
		await get_tree().physics_frame; t += get_physics_process_delta_time()
		if g.state == "track": again = true
	say("same trail again -> followed again=%s (expect false)" % again)
	await get_tree().create_timer(9.0).timeout
	say("after ~13s prints left=%d (expect 0)" % r.prints.size())


func extras_test() -> void:
	game.start_game(1)
	await wait_room(1)
	var r := room()
	var g := r.granny
	g.grace = 999.0
	await get_tree().create_timer(2.0).timeout
	say("granny state before=%s at %s" % [g.state, g.global_position])
	var spot := g.global_position + Vector3(3.0, 0, 0)
	spot.x = clamp(spot.x, 1.0, r.W - 1.0)
	r.player.global_position = spot + Vector3(-2.0, 0, 2.0)
	r._throw_pebble(spot)
	await get_tree().create_timer(0.9).timeout
	say("after pebble state=%s target=%s pebbles=%d" % [g.state, g._target, r.pebbles])
	await get_tree().create_timer(4.0).timeout
	say("4s later state=%s dist_to_spot=%.2f" % [g.state, g.global_position.distance_to(spot)])
	# locked door squeeze
	g.disabled = true
	var lk = r.data.get("locked")
	if lk == null: say("NO LOCKED DOOR"); return
	var vert: bool = lk[0]; var c: float = lk[1]; var m: float = lk[2]
	var dp := Vector3(c, 0, m) if vert else Vector3(m, 0, c)
	var nrm := Vector3(1, 0, 0) if vert else Vector3(0, 0, 1)
	r.player.unbecome(true)
	r.player.global_position = dp - nrm * 1.2
	await get_tree().create_timer(0.3).timeout
	await walk_to(dp + nrm * 1.2, 0.3, 4.0, true)
	say("thief through locked door? side=%.2f (want <0)" % (r.player.global_position - dp).dot(nrm))
	var y: Prop = nearest("yarn")
	r.player.become(y)
	r.player.global_position = dp - nrm * 1.2
	await get_tree().create_timer(0.3).timeout
	await walk_to(dp + nrm * 1.2, 0.3, 4.0, true)
	say("yarn through locked door? side=%.2f (want >0) form=%s" % [(r.player.global_position - dp).dot(nrm), r.player.form])
	var ok := r.player.unbecome()
	say("stand up inside door blocked? unbecome=%s" % ok)
	get_tree().quit()
