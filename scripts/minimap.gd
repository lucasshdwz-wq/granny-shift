## Small floor plan in the corner: rooms, walls, you, Granny, coins and the key room.
class_name MiniMap
extends Control

var game

func _process(_dt: float) -> void:
	visible = game.room != null and is_instance_valid(game.room) and game.hud.visible and game.room.follow
	if visible: queue_redraw()

func _draw() -> void:
	var r = game.room
	var W: float = r.W; var D: float = r.D
	var s: float = min(size.x / W, size.y / D)
	var off := Vector2(size.x - W * s, 0)
	var P := func(x: float, z: float) -> Vector2: return off + Vector2(x, z) * s
	draw_rect(Rect2(off - Vector2(6, 6), Vector2(W, D) * s + Vector2(12, 12)), Color(0.07, 0.05, 0.12, 0.8))
	var key_room := ""
	if r.data.has("key") and not r.has_key: key_room = r.data.key.room
	for rm in r.data.get("rooms", []):
		var c: Color = Levels.LOOK[rm[4]][3] if rm[4] != "main" else r.data.floor[0]
		var nm: String = Levels.ROOM_NAME.get(rm[4], String(rm[4]).to_upper())
		var rr := Rect2(P.call(rm[0], rm[1]), Vector2(rm[2] - rm[0], rm[3] - rm[1]) * s)
		draw_rect(rr, c.darkened(0.25))
		if nm == key_room:
			draw_rect(rr.grow(-2), Color(1, 0.84, 0.3, 0.35 + 0.2 * sin(Time.get_ticks_msec() / 200.0)))
	draw_rect(Rect2(off, Vector2(W, D) * s), Color("e8dcc6"), false, 2.0)
	for w in r.data.get("walls", []):
		var a: Vector2 = P.call(w[1], w[2]) if w[0] else P.call(w[2], w[1])
		var b: Vector2 = P.call(w[1], w[3]) if w[0] else P.call(w[3], w[1])
		draw_line(a, b, Color("e8dcc6"), 2.0)
	for c in r.coins:
		if is_instance_valid(c): draw_circle(P.call(c.position.x, c.position.z), 2.5, Color("ffd23f"))
	draw_rect(Rect2(P.call(W - 0.2, r.data.exit_z - 0.6), Vector2(4, 1.2 * s)), Color("4aff7a") if r.exit_open else Color("ff5a4a"))
	if r.granny.visible:
		var gp: Vector3 = r.granny.global_position
		var fw: Vector3 = -r.granny.global_transform.basis.z
		var g2: Vector2 = P.call(gp.x, gp.z)
		var a1: Vector2 = Vector2(fw.x, fw.z).rotated(0.45) * r.granny.view_range * s
		var a2: Vector2 = Vector2(fw.x, fw.z).rotated(-0.45) * r.granny.view_range * s
		draw_colored_polygon(PackedVector2Array([g2, g2 + a1, g2 + a2]), Color(1, 0.85, 0.4, 0.25))
		draw_circle(g2, 4.5, Color("ff6ad5"))
	var pp: Vector3 = r.player.global_position
	draw_circle(P.call(pp.x, pp.z), 4.5, Color("5ad1ff"))
