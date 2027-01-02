class_name TyreMan extends Node3D
## The small puncture shops at the edge of the road: a board, a stack of old tyres, a basin of water, a compressor and a man on a stool.
## Every town has some; each stands at the same place every time. They are only built when you come near.
const NAMES := ["Kumar Puncture", "24 Hours Puncture", "Sri Murugan Tyres", "Anbu Tyre Works", "Highway Puncture", "Baba Tyre Point", "Mani Annan Puncture", "Raja Air and Tyre"]
const GAP := 260.0
var main: Node
var at: Array = []                 # [position, yaw, name]
var _up := {}                      # number -> Node3D
var _t := 0.0
var _town := ""
func arrive() -> void:
	for k in _up: if is_instance_valid(_up[k]): _up[k].queue_free()
	_up = {}; at = []; _town = ""
## Free ground beside the larger streets, never nearer than GAP to the next one.
func _find() -> void:
	_town = World.P.id; var P := World.P; var s: Vector3 = main.spawn_point(); var g := hash(P.id) % 100
	for i in range(2, 90):
		if at.size() >= 14: break
		var a := (i + g) * 2.39996; var q := s + Vector3(cos(a), 0, sin(a)) * 62.0 * sqrt(i); if absf(q.x) > P.R - 40 or absf(q.z) > P.R - 40: continue
		var n := P.nearest(q, 9, 1); if n[0] < 0 or n[2] > 50.0 or P.ebridge(n[0]) or P.elen[n[0]] < 24.0: continue
		var side := 1.0 if i % 2 else -1.0; var m: float = clampf(n[1], 9.0, P.elen[n[0]] - 9.0); var b := P.along(n[0], m); var out: Vector3 = b[1].cross(Vector3.UP).normalized() * side; var p: Vector3 = b[0] + out * (P.ewidth(n[0]) / 2 + 1.9); p.y = P.height(p.x, p.z)
		if at.any(func(o): return o[0].distance_to(p) < GAP) or _taken(p, out): continue
		at.append([p, atan2(-out.x, -out.z), NAMES[(i + g) % NAMES.size()]])
func _taken(p: Vector3, out: Vector3) -> bool:
	var P := World.P; if P.sea and p.y < 0.8 or P.land_at(p.x, p.z) & 15 == 8: return true
	var s := out.cross(Vector3.UP); for x in [-1.5, 0.0, 1.5]: for z in [-0.9, 0.0, 0.9]: var q: Vector3 = p + s * x + out * z; if Nav.at(P, q) >= 0 or P.on_road(q, 0.1) or absf(P.height(q.x, q.z) - p.y) > 0.35: return true
	for f in main.life.facilities() + main.life.homes(): if Life.front(f).distance_to(p) < 5.0: return true
	return false
func nearest(p: Vector3) -> Array:
	var best := []; var bd := INF; for q in at: var d: float = q[0].distance_to(p); if d < bd: bd = d; best = q
	return best
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or main.state != main.PLAY or World.P == null or not World.P.head.has("facilities"): return
	_t = 0.7; if _town != World.P.id: arrive(); _find()
	var p: Vector3 = main.player.global_position
	for i in at.size():
		var d: float = at[i][0].distance_to(p)
		if d < 150.0 and not _up.has(i): _up[i] = _build(at[i]); return
		elif d > 210.0 and _up.has(i): _up[i].queue_free(); _up.erase(i)
func _build(q: Array) -> Node3D:
	var n := StaticBody3D.new(); n.collision_layer = 16; n.collision_mask = 0; add_child(n); n.global_position = q[0]; n.rotation.y = q[1]; var b := MeshBuilder.new(); var R := Color(0.07, 0.07, 0.075)
	for i in 5: _tyre(b, Transform3D(Basis(Vector3.UP, i * 0.7), Vector3(-1.25, 0.10 + i * 0.19, -0.35)), R)
	for i in 3: _tyre(b, Transform3D(Basis(Vector3.RIGHT, 1.28) * Basis(Vector3.UP, i), Vector3(-0.35 + i * 0.34, 0.33, -0.75)), R.lightened(0.04 * i))
	b.xf = Transform3D(); for x in [-1.55, 1.55]: b.lathe("paint", Vector3(x, 0, -0.95), [Vector2(0.035, 0), Vector2(0.035, 2.35)], 8, Color(0.30, 0.33, 0.36))
	b.box("signpaint", Vector3(0, 2.32, -0.95), Vector3(3.2, 0.66, 0.05), Color(0.95, 0.78, 0.10), "fblrtd"); b.box("tin", Vector3(0, 2.02, -0.30), Vector3(3.3, 0.03, 1.5), Color(0.55, 0.60, 0.64), "fblrtd")
	b.box("gloss", Vector3(1.05, 0.42, -0.45), Vector3(0.62, 0.34, 0.34), Color(0.72, 0.12, 0.09), "fblrtd", true); b.lathe("gloss", Vector3(1.05, 0.60, -0.45), [Vector2(0.10, 0), Vector2(0.11, 0.16), Vector2(0.06, 0.24), Vector2(0, 0.25)], 10, Color(0.16, 0.17, 0.19)); for x in [0.82, 1.28]: b.lathe("paint", Vector3(x, 0, -0.45), [Vector2(0.03, 0), Vector2(0.03, 0.26)], 6, Color(0.12, 0.12, 0.13))
	b.lathe("gloss", Vector3(0.35, 0, 0.25), [Vector2(0.20, 0), Vector2(0.28, 0.16), Vector2(0.30, 0.17), Vector2(0.26, 0.13), Vector2(0, 0.13)], 14, Color(0.28, 0.46, 0.62)); b.box("wood", Vector3(-0.30, 0.20, 0.05), Vector3(0.34, 0.05, 0.26), Color(0.42, 0.28, 0.17), "fblrtd"); for x in [-0.43, -0.17]: b.box("wood", Vector3(x, 0.09, 0.05), Vector3(0.05, 0.18, 0.22), Color(0.36, 0.24, 0.15), "fblr")
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 170; n.add_child(m)
	for s in [[q[2], 2.42, 60, Color(0.55, 0.08, 0.06)], ["PUNCTURE  ·  AIR  ·  பஞ்சர்", 2.17, 38, Color(0.08, 0.10, 0.16)]]:
		var l := Label3D.new(); l.text = s[0]; l.font = Style.font(true, 800); l.font_size = s[2]; l.pixel_size = 0.0042; l.modulate = s[3]; l.outline_size = 0; l.position = Vector3(0, s[1], -0.92); l.double_sided = false; l.visibility_range_end = 90; n.add_child(l)
	var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(3.0, 1.0, 0.8); c.shape = x; c.position = Vector3(0, 0.5, -0.6); n.add_child(c)
	var r := Interior.Person.new(); var g := absi(hash(q[2])); r.rig = CharacterRig.make("man_shirt", {"skin": Npc.SKINS[g % 4], "top": [Color(0.24, 0.30, 0.42), Color(0.46, 0.40, 0.30), Color(0.34, 0.20, 0.16)][g % 3], "bottom": Color(0.16, 0.16, 0.18)}); r.add_child(r.rig); r.act = "pick"; r.player = main.player; r.who = q[2].get_slice(" ", 0); n.add_child(r); r.position = Vector3(0.35, 0, -0.18); r.yaw = q[1]; r.rotation.y = 0.0; r.set_meta("tyre", true)
	return n
static func _tyre(b: MeshBuilder, x: Transform3D, c: Color) -> void:
	b.xf = x; b.lathe("flat", Vector3(0, -0.09, 0), [Vector2(0.19, 0.02), Vector2(0.28, 0.0), Vector2(0.32, 0.04), Vector2(0.325, 0.09), Vector2(0.32, 0.14), Vector2(0.28, 0.18), Vector2(0.19, 0.16), Vector2(0.19, 0.02)], 16, c); b.xf = Transform3D()

# --- what he does ----------------------------------------------------------------------------------------------------
func _mine(p: Vector3) -> Vehicle:
	if main.player.vehicle: return main.player.vehicle
	var best: Vehicle = null; var bd := 14.0; for v in main.vehicles: if is_instance_valid(v) and v.spec.engine != "": var d: float = v.global_position.distance_to(p); if d < bd: bd = d; best = v
	return best
func tick() -> bool:
	if at.is_empty() or main.life.room or main.life.asking() or main.life.busy.size() > 0: return false
	var p: Vector3 = main.player.global_position; var v: Vehicle = main.player.vehicle; var q := nearest(p); if q.is_empty() or q[0].distance_to(p) > (7.5 if v else 2.9) or v and absf(v.speed) > 1.5: return false
	var car := _mine(q[0]); var n: int = main.garage.state(car).tyres.filter(func(t): return t <= 0).size() if car else 0
	main.hud.set_prompt("%s%s" % [q[2], "  ·  mend the tyre" if n > 0 else ""], "Get out" if v else ""); if GameInput.just("interact"): menu(q, car, n)
	elif v and GameInput.just("vehicle"): main.player.want_out = true
	return true
func menu(q: Array, v: Vehicle, n: int) -> void:
	var L: Life = main.life; var o := []
	if v and n > 0: o.append(["Mend %s · ₹%d" % ["the tyre" if n == 1 else "%d tyres" % n, 80 * n], _work.bind(v, 80 * n, true)])
	if v: o.append(["Air in all tyres · ₹10", _work.bind(v, 10, false)])
	var k := Goods.info("puncture"); o.append(["A puncture kit for the way · ₹%d" % int(k.p), func(): if L.pay(int(k.p), k.n): Goods.give("puncture"); L.close(); GameState.toast.emit(k.n, "In your bag.")]); o.append(["Nothing, thank you", L.close])
	L.ask(q[2], ("Ah, a nail. Ten minutes, have a tea." if n > 0 else "Tyres are good. A little air never hurts.") if v else "No vehicle? Then you walk on good soles.", o)
func _work(v: Vehicle, cost: int, mend: bool) -> void:
	var L: Life = main.life; if not L.pay(cost, "Puncture shop"): return
	L.close(); Sfx.play("whistle" if not mend else "hit", -14, 0.6); var s: Dictionary = main.garage.state(v)
	var f := func(): if mend: s.tyres = [100.0, 100.0, 100.0, 100.0]; GameState.count("tyre")
	var g := func(): f.call(); s["psi"] = 100.0; GameState.toast.emit("Tyre mended" if mend else "32 all round", "He spits on the valve, listens, and nods.")
	if main.player.vehicle: g.call()
	else: L._do("watch", 3.0, g, Vector3.INF, INF, "He finds the hole in the basin: bubbles" if mend else "The compressor rattles")
