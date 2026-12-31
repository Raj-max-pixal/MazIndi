class_name ShoreNets extends Node3D
## The great shore nets of Kerala: a frame of long poles with a hanging net on a wooden platform, balanced by stones on ropes. It goes down, waits, and comes up again;
## lend a hand at the ropes and a share of the fish is yours.
const N := 4
const CYCLE := 34.0
var main: Node
var nets: Array = []               # [frame, when it began, net number]
var built := false
var shares := 0
var _t := 1.0
var _u := 0.0
func arrive() -> void:
	built = false; nets.clear(); shares = 0; for c in get_children(): c.queue_free()
func _process(dt: float) -> void:
	_t -= dt; if _t <= 0.0: _t = 1.0; look()
	if nets.is_empty() or not visible: return
	_u += dt; for q in nets: var k := low(_u + q[2] * 9.0); q[0].rotation.x = lerpf(-0.06, 0.36, k)
## 1 while the net is in the water, 0 while it hangs in the air.
static func low(t: float) -> float: var u := fmod(t, CYCLE); return smoothstep(0.0, 5.0, u) * (1.0 - smoothstep(20.0, 26.0, u))
func look() -> void:
	if World.P == null or World.P.head.state != "Kerala": return
	var B: Seaside = main.culture.beach; if not B.found(): return
	if not built and B.s.global_position.distance_to(main.player.global_position) < 330.0: _build(B)
	visible = built and B.s.global_position.distance_to(main.player.global_position) < 420.0 and not DayNight.indoors
func _build(B: Seaside) -> void:
	built = true; var n := 0; for u in [44.0, 62.0, -44.0, 80.0, -62.0, 98.0, -80.0, 116.0]:
		if n >= N: break
		var q := B.spot(u, 0.0); var o := Sea.out(q); if o == Vector3.ZERO: continue
		for j in 14:
			var h := World.P.height(q.x, q.z) + 0.15; if absf(h) < 0.10: break
			q += Sea.out(q) * signf(h) * clampf(absf(h) * 7.0, 0.6, 9.0)
		o = Sea.out(q); if absf(World.P.height(q.x, q.z) + 0.15) > 0.5 or World.P.height(q.x - o.x * 9.0, q.z - o.z * 9.0) < 0.2 or main.fair.sites.any(func(z): return z.position.distance_to(q) < z.r + 7.0): continue
		_net(Vector3(q.x, 0.0, q.z), o, n); n += 1
static func bar(b: MeshBuilder, m: String, p: Vector3, q: Vector3, r: float, c: Color, r1 := -1.0) -> void:
	var d := q - p; var L := d.length(); var y := d / L; var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); var keep := b.xf; b.xf = keep * Transform3D(Basis(x, y, x.cross(y)), p); b.lathe(m, Vector3.ZERO, [Vector2(r, 0), Vector2(r if r1 < 0 else r1, L)], 7, c); b.xf = keep
func _net(e: Vector3, o: Vector3, k: int) -> void:      # e on the water's edge, +z out to sea
	var n := Node3D.new(); n.position = e; n.rotation.y = atan2(o.x, o.z); add_child(n); var b := MeshBuilder.new(); var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; n.add_child(body); var W := Color(0.40, 0.29, 0.19); var D := 1.45
	var land := World.P.height(e.x - o.x * 10.0, e.z - o.z * 10.0); for i in 22: b.box("wood", Vector3(0, D, -5.8 + i * 0.5), Vector3(3.6, 0.07, 0.44), W.lightened(0.10 * fmod(i * 0.37, 1.0)), "fblrtd")
	for z in [-5.6, -2.0, 1.6, 4.9]: for x in [-1.6, 1.6]: bar(b, "wood", Vector3(x, -2.4, z), Vector3(x, D + (0.95 if z < 4 else 0.0), z), 0.10, W.darkened(0.2))
	for x in [-1.6, 1.6]: bar(b, "wood", Vector3(x, D + 0.85, -5.6), Vector3(x, D + 0.85, 1.6), 0.045, W)
	var run := 10.6 - 5.9; var rise := D - land; b.xf = Transform3D(Basis(Vector3.RIGHT, -atan2(rise, run)), Vector3(0, (D + land) / 2, -8.25)); b.box("wood", Vector3.ZERO, Vector3(1.8, 0.07, Vector2(run, rise).length()), W, "fblrtd"); _solid(body, Transform3D(b.xf.basis, b.xf.origin), Vector3(1.8, 0.10, Vector2(run, rise).length() + 0.3)); b.xf = Transform3D()
	_solid(body, Transform3D(Basis(), Vector3(0, D, -0.3)), Vector3(3.6, 0.10, 11.2)); for x in [-1.65, 1.65]: _solid(body, Transform3D(Basis(), Vector3(x, D + 0.5, -2.0)), Vector3(0.1, 1.0, 7.2))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 260; n.add_child(m)
	var fr := Node3D.new(); fr.position = Vector3(0, D + 0.1, 4.7); n.add_child(fr); b = MeshBuilder.new(); var A := Vector3(0, 6.4, 6.6); var K := Vector3(0, 7.6, -4.4); var C := [Vector3(-4.6, 2.5, 1.6), Vector3(4.6, 2.5, 1.6), Vector3(4.6, 2.5, 11.4), Vector3(-4.6, 2.5, 11.4)]
	for x in [-1.5, 1.5]: bar(b, "wood", Vector3(x, 0, 0), A, 0.12, W, 0.07); bar(b, "wood", Vector3(x, 0, 0), K, 0.11, W, 0.07)
	bar(b, "wood", A, K, 0.05, W); bar(b, "wood", Vector3(-1.7, 0, 0), Vector3(1.7, 0, 0), 0.12, W); for c: Vector3 in C:      # four long ribs that bend outwards under the weight
		var last := A; for i in 6: var t := (i + 1) / 6.0; var p := A.lerp(c, t) + Vector3(c.x * 0.16, 1.1, (c.z - A.z) * 0.16) * 4.0 * t * (1.0 - t) * 0.6; bar(b, "wood", last, p, 0.065 - 0.006 * i, W.lightened(0.1)); last = p
	for i in 3: var p := K.lerp(A, 0.05 + 0.10 * i); bar(b, "wire", p, p - Vector3(0, 3.4 + 0.7 * i, 0), 0.018, Color(0.62, 0.55, 0.40)); b.lathe("concrete", p - Vector3(0, 4.0 + 0.7 * i, 0), [Vector2(0, 0), Vector2(0.24, 0.10), Vector2(0.30, 0.34), Vector2(0.18, 0.58), Vector2(0, 0.62)], 9, Color(0.46, 0.44, 0.40))
	m = MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 260; fr.add_child(m)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var G := 10; var f := func(i: int, j: int) -> Vector3: var u := float(i) / G; var v := float(j) / G; return Vector3(lerpf(-4.6, 4.6, u), 2.5 - 2.3 * pow(4.0 * u * (1.0 - u), 0.7) * pow(4.0 * v * (1.0 - v), 0.7) * 0.8, lerpf(1.6, 11.4, v))
	for i in G: for j in G: for t in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: st.set_normal(Vector3.UP); st.set_uv(Vector2(i + t[0], j + t[1]) * 3.0); st.add_vertex(f.call(i + t[0], j + t[1]))
	m = MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = _mesh_mat(); m.visibility_range_end = 220; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fr.add_child(m); nets.append([fr, 0.0, k])
	for i in 3 if k < 2 else 1: var p := Cast.person(n, main, "man_lungi", n.global_transform * Vector3(-0.7 + i * 0.7, D + 0.05, -1.2 - i * 1.3), n.rotation.y + PI, "climb" if i == 0 else "haul", "", {"top": [Color(0.72, 0.70, 0.62), Color(0.30, 0.46, 0.62), Color(0.78, 0.40, 0.18)][i]}); p.position = Vector3(-0.7 + i * 0.7, D + 0.05, -1.2 - i * 1.3); p.yaw = 0.0; p.act = "haul"
	var sp := Fair.Spot.new(); sp.label = "Pull the net up with them"; sp.f = pull.bind(k); sp.position = Vector3(0.9, D + 0.1, 1.0); n.add_child(sp)
func _solid(body: StaticBody3D, x: Transform3D, size: Vector3) -> void: var q := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = size; q.shape = s; q.transform = x; body.add_child(q)
static var _mat: StandardMaterial3D
static func _mesh_mat() -> StandardMaterial3D:
	if _mat: return _mat
	var im := Image.create(32, 32, true, Image.FORMAT_RGBA8); im.fill(Color(0.30, 0.36, 0.34, 0.0)); for i in 32: for w in 3: im.set_pixel(i, w, Color(0.30, 0.36, 0.34, 0.9)); im.set_pixel(w, i, Color(0.30, 0.36, 0.34, 0.9))
	im.generate_mipmaps(); _mat = StandardMaterial3D.new(); _mat.albedo_texture = ImageTexture.create_from_image(im); _mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _mat.cull_mode = BaseMaterial3D.CULL_DISABLED; _mat.roughness = 0.9; return _mat
func pull(k: int) -> void:
	var T: Dictionary = GameState.more.get("nets", {"day": -1, "n": 0}); var had: int = int(T.n) if int(T.day) == GameState.day else 0
	main.life._do("haul", 8.0, func():
		var hit := randf() < 0.75; GameState.energy = maxf(0.0, GameState.energy - 0.04); GameState.count("nets"); shares += 1
		if had >= 5 or not hit: GameState.toast.emit("Seaweed and one sandal", "The sea gives, and sometimes it only laughs." if not hit else "Enough for today, the others want a turn."); return
		GameState.more["nets"] = {"day": GameState.day, "n": had + 1}; Goods.give("fishes"); GameState.toast.emit("Silver in the net", "Your share: one fresh fish. Cook it, or sell it at the market."), Vector3.INF, INF, "Pull! And again! Pull!")
