class_name CaveTemple extends Node3D
## A temple cut out of one great granite rock: an open hall with four pillars, figures on the back wall, a lamp in the niche,
## and two small towers beside it, each made of a single stone. A stone cutter still works there and lets you try the chisel. All of it is our own invention.
const R := 15.0
const HALL := Vector3(4.6, 3.4, 5.2)      # half width, height, depth
const FRONT := 3.4                        # where the rock face stands
const LIFT := 0.36
const PAY := 250
var main: Node
var s: Fair.Site
var g0 := 0.0
var cuts := 0
var _body := StaticBody3D.new()
var _lamp: OmniLight3D
var _flame: MeshInstance3D
static func here(m: Node) -> CaveTemple: var q: Fair.Site = m.fair.site("cavetemple"); return q.get_node_or_null("cave") if q else null
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["island", "ruins"] or not World.P.head.state in ["Tamil Nadu", "Kerala", "Karnataka", "Andhra Pradesh", "Telangana", "Maharashtra", "Puducherry"] or F.site("cavetemple"): return
	var dice := F._r.state; F._r.seed = hash(World.P.id) + 8087; var at := Vector3.INF; for q in [[150.0, 1000.0, 0.12], [100.0, 2000.0, 0.20], [100.0, 3000.0, 0.28]]: if at == Vector3.INF: at = F.free_land(R, q[0], q[1], q[2])
	if at == Vector3.INF: at = F.free_land(R - 1.5, 100.0, 3000.0, 0.28, true)      # a big old city: look longer
	F._r.state = dice; if at == Vector3.INF: return
	var st := Fair.Site.new(); st.kind = "cavetemple"; st.r = R; st.fair = F; st.name_ = "Cave temple"; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var t := CaveTemple.new(); t.main = F.main; t.s = st; t.name = "cave"; st.add_child(t); t._build()
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func book() -> Dictionary: var B: Dictionary = GameState.more.get_or_add("caves", {}); return B.get_or_add(World.P.id, {})
func _build() -> void:
	var P := World.P; var e := P.nearest(s.position, 9, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z)
	g0 = -INF; for x in [-9.0, -4.0, 0.0, 4.0, 9.0]: for z in [-7.0, -2.0, 3.0, 7.0]: g0 = maxf(g0, _y(x, z))
	_body.collision_layer = 17; _body.collision_mask = 0; add_child(_body); _rock(); _hall(); _towers(); _yard(); _light()
## One triangle whose face looks away from c.
static func tri(b: MeshBuilder, mat: String, p: Vector3, q: Vector3, r: Vector3, col: Color, c: Vector3) -> void:
	var n := (r - p).cross(q - p); if n.length_squared() < 1e-10: return
	n = n.normalized(); if n.dot((p + q + r) / 3.0 - c) < 0.0: var k := q; q = r; r = k; n = -n
	var v := b.surf(mat); var i := v.v.size(); var tx := n.cross(Vector3.FORWARD); if tx.length() < 0.1: tx = Vector3.RIGHT
	tx = tx.normalized(); for o in [p, q, r]: v.v.append(o); v.n.append(n); v.t.append_array([tx.x, tx.y, tx.z, 1.0]); v.u.append(Vector2(o.x + o.z, o.y) * 0.4); v.c.append(col)
	v.i.append_array([i, i + 1, i + 2])
static var _gr: StandardMaterial3D
static func _grey() -> StandardMaterial3D:      # the same rock as the hill, washed grey by many rains
	if _gr == null: _gr = RockHill._stone().duplicate(); _gr.albedo_color = Color(1.02, 1.22, 1.42)
	return _gr
func _rock() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 77; var b := MeshBuilder.new(); var xs := [-11.4, -11.0, -10.0, -8.6, -7.0, -5.8, -HALL.x, -3.0, -1.5, 0.0, 1.5, 3.0, HALL.x, 5.8, 7.0, 8.6, 10.0, 11.0, 11.4]; var rows := []; var top := LIFT + HALL.y
	for x: float in xs:
		var k := pow(maxf(0.0, 1.0 - pow(absf(x) / 11.4, 2.8)), 0.45); var hole: bool = absf(x) <= HALL.x + 0.01; var row := []
		for q in [[0.0, FRONT + 0.5], [top, FRONT], [top + 1.1, FRONT + 0.35], [top + 2.3, FRONT - 0.5], [top + 3.3, 1.0], [top + 3.9, -1.6], [top + 3.2, -4.6], [top + 1.5, -6.9], [2.4, -7.9], [0.0, -8.3]]:
			var i := row.size(); var y: float = q[0] * k; var z: float = -1.6 + (float(q[1]) + 1.6) * lerpf(0.25, 1.0, k); var j := 0.26 if not (hole and i <= 1) else 0.0
			if hole and i == 1: y = top; z = FRONT
			var p := Vector3(x + g.randf_range(-j, j) * 0.7, y + g.randf_range(-j, j) * float(i in range(1, 9)) + 0.30 * sin(x * 1.3 + i) * float(i > 1 and i < 9) * k, z + g.randf_range(-j, j)); if i in [0, 9]: p.y = _y(p.x, p.z) - g0 - 0.5
			row.append(p + Vector3.UP * g0)
		rows.append(row)
	var c := Vector3(0, g0 + 2.0, -2.4)
	for i in rows.size() - 1:
		for j in 9:
			if j == 0 and xs[i] >= -HALL.x - 0.01 and xs[i + 1] <= HALL.x + 0.01: continue      # the open front of the hall
			var col := Color(0.88, 0.82, 0.76).darkened(0.08 + 0.08 * sin(i * 0.9 + j) + g.randf() * 0.05); tri(b, "granite", rows[i][j], rows[i + 1][j], rows[i + 1][j + 1], col, c); tri(b, "granite", rows[i][j], rows[i + 1][j + 1], rows[i][j + 1], col, c)
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 380; m.set_surface_override_material(0, _grey()); add_child(m); var t: ConcavePolygonShape3D = m.mesh.create_trimesh_shape(); t.backface_collision = true; var q := CollisionShape3D.new(); q.shape = t; _body.add_child(q)
func _box(b: MeshBuilder, mat: String, c: Vector3, z: Vector3, col: Color, hard := true, faces := "fblrtd") -> void:
	b.box(mat, c, z, col, faces); if hard: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = z; q.shape = x; q.position = c; _body.add_child(q)
const ST := Color(0.66, 0.58, 0.50)
func _hall() -> void:
	var b := MeshBuilder.new(); var f := g0 + LIFT; var w := HALL.x; var h := HALL.y; var back := FRONT - HALL.z
	_box(b, "templestone", Vector3(0, f - 0.6, FRONT - HALL.z / 2 + 0.5), Vector3(w * 2 + 0.4, 1.2, HALL.z + 1.4), ST); _box(b, "templestone", Vector3(0, f - 0.78, FRONT + 1.55), Vector3(4.4, 1.2, 0.9), ST.darkened(0.06))
	_box(b, "templestone", Vector3(0, f + h + 0.14, FRONT - HALL.z / 2), Vector3(w * 2 + 0.5, 0.3, HALL.z), ST.darkened(0.20)); _box(b, "templestone", Vector3(0, f + h / 2, back - 0.15), Vector3(w * 2 + 0.5, h, 0.3), ST.darkened(0.08))
	for sx: float in [-1.0, 1.0]: _box(b, "templestone", Vector3(sx * (w + 0.1), f + h / 2, FRONT - HALL.z / 2), Vector3(0.24, h, HALL.z), ST.darkened(0.12))
	b.box("templecarve", Vector3(0, f + h + 0.05, FRONT + 0.10), Vector3(w * 2 + 0.6, 0.42, 0.36), ST, "fblrtd"); for i in 9: b.lathe("templestone", Vector3((i - 4) * 1.05, f + h + 0.24, FRONT + 0.16), [Vector2(0.24, 0), Vector2(0.27, 0.10), Vector2(0.16, 0.26), Vector2(0.03, 0.34), Vector2(0, 0.36)], 10, ST.lightened(0.06))      # a row of small round roofs over the edge
	for x: float in [-3.4, -1.15, 1.15, 3.4]:      # a squatting base, an eight-sided shaft, a cushion and a bracket
		var p := Vector3(x, f, FRONT - 0.45); _box(b, "templestone", p + Vector3(0, 0.30, 0), Vector3(0.74, 0.60, 0.74), ST); b.box("templecarve", p + Vector3(0, 0.34, 0.0), Vector3(0.78, 0.36, 0.78), ST.lightened(0.05), "fblr"); _box(b, "templestone", p + Vector3(0, 1.6, 0), Vector3(0.36, 2.2, 0.36), ST, true, "")
		b.lathe("templestone", p + Vector3.UP * 0.6, [Vector2(0.30, 0), Vector2(0.27, 0.12), Vector2(0.25, 1.0), Vector2(0.28, 1.06), Vector2(0.25, 1.12), Vector2(0.24, 1.72), Vector2(0.36, 1.90), Vector2(0.40, 2.04), Vector2(0.30, 2.18), Vector2(0.24, 2.24)], 8, ST.lightened(0.04)); b.box("templestone", p + Vector3(0, h - 0.24, 0), Vector3(1.10, 0.48, 0.50), ST, "fblrd")
	# the back wall: a niche with a stone, and two panels with dancers and animals
	b.box("flat", Vector3(0, f + 1.15, back + 0.02), Vector3(1.5, 2.3, 0.05), Color(0.10, 0.08, 0.07), "f"); for sx: float in [-1.0, 1.0]: b.box("templecarve", Vector3(sx * 0.95, f + 1.25, back + 0.12), Vector3(0.36, 2.5, 0.26), ST.lightened(0.06), "fblrt"); _panel(b, Vector3(sx * 2.9, f + 1.55, back + 0.02), sx)
	b.box("templecarve", Vector3(0, f + 2.62, back + 0.14), Vector3(2.5, 0.34, 0.30), ST.lightened(0.08), "fblrtd"); b.lathe("templestone", Vector3(0, f, back + 0.55), [Vector2(0.40, 0), Vector2(0.44, 0.12), Vector2(0.28, 0.20), Vector2(0.28, 0.62), Vector2(0.20, 0.84), Vector2(0, 0.92)], 16, Color(0.19, 0.18, 0.17)); b.lathe("cloth", Vector3(0, f + 0.42, back + 0.55), [Vector2(0.30, 0), Vector2(0.325, 0.05), Vector2(0.30, 0.11)], 14, Color(0.96, 0.56, 0.06))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 260; add_child(m)
## Figures that stand half out of the wall: heads, bodies, bent arms and knees, out of round pieces.
func _panel(b: MeshBuilder, c: Vector3, sx: float) -> void:
	b.box("templestone", c, Vector3(2.5, 2.3, 0.06), ST.darkened(0.18), "f"); for e in [[0.0, 1.2, 2.7, 0.12], [0.0, -1.2, 2.7, 0.12], [1.3, 0.0, 0.12, 2.4], [-1.3, 0.0, 0.12, 2.4]]: b.box("templecarve", c + Vector3(e[0], e[1], 0.05), Vector3(e[2], e[3], 0.12), ST.lightened(0.04), "fblrtd")
	var limb := func(p: Vector3, q: Vector3, r: float) -> void: Wardrobe.tube(b, "templestone", [p, (p + q) / 2.0, q], [r, r * 1.05, r * 0.75], ST.lightened(0.10), 7)
	for i in 3:
		var o := c + Vector3((i - 1) * 0.80, -0.98, 0.09); var d := 1.0 if (i + int(sx)) % 2 else -1.0; var k := 0.92 + 0.1 * float(i == 1); var at := func(x: float, y: float, z := 0.0) -> Vector3: return o + Vector3(x * d, y, z) * k
		limb.call(at.call(0.06, 0.95), at.call(0.20, 0.52, 0.06), 0.085); limb.call(at.call(0.20, 0.52, 0.06), at.call(0.10, 0.06), 0.06); limb.call(at.call(-0.06, 0.95), at.call(-0.28, 0.66, 0.08), 0.085); limb.call(at.call(-0.28, 0.66, 0.08), at.call(-0.06, 0.40, 0.04), 0.06)
		limb.call(at.call(0.0, 0.92), at.call(0.03, 1.42), 0.125); limb.call(at.call(0.13, 1.42), at.call(0.33, 1.28, 0.05), 0.05); limb.call(at.call(0.33, 1.28, 0.05), at.call(0.28, 1.62, 0.05), 0.04); limb.call(at.call(-0.10, 1.42), at.call(-0.34, 1.52, 0.04), 0.05); limb.call(at.call(-0.34, 1.52, 0.04), at.call(-0.24, 1.84, 0.02), 0.04)
		b.lathe("templestone", at.call(0.04, 1.52), [Vector2(0.03, 0), Vector2(0.10, 0.07), Vector2(0.105, 0.16), Vector2(0.13, 0.20), Vector2(0.09, 0.30), Vector2(0.03, 0.42), Vector2(0, 0.44)], 9, ST.lightened(0.12))
func _towers() -> void:
	var b := MeshBuilder.new()
	for q in [[-8.6, 8.0, 1.0, 3], [8.9, 7.4, 0.8, 2]]:
		var k: float = q[2]; var y := _y(q[0], q[1]); var o := Vector3(q[0], y, q[1]); var w := 2.5 * k; _box(b, "templestone", o + Vector3(0, 0.1, 0), Vector3(w + 0.7, 0.9, w + 0.7), ST.darkened(0.06)); _box(b, "templestone", o + Vector3(0, 0.55 + k * 0.95, 0), Vector3(w, 1.9 * k, w), ST)
		b.box("flat", o + Vector3(0, 0.55 + k * 0.72, w / 2 + 0.01), Vector3(0.75 * k, 1.44 * k, 0.03), Color(0.09, 0.08, 0.07), "f"); for sx: float in [-1.0, 1.0]: b.box("templecarve", o + Vector3(sx * w * 0.36, 0.55 + k * 0.95, w / 2 + 0.03), Vector3(0.34 * k, 1.9 * k, 0.16), ST.lightened(0.05), "fblr")
		var h := 0.55 + 1.9 * k; var z := w
		for i in int(q[3]): b.box("templecarve", o + Vector3(0, h + 0.14 * k, 0), Vector3(z + 0.35 * k, 0.28 * k, z + 0.35 * k), ST.lightened(0.05), "fblrtd"); z *= 0.74; b.box("templestone", o + Vector3(0, h + 0.56 * k, 0), Vector3(z, 0.62 * k, z), ST.darkened(0.04), "fblrt"); for a in 4: b.lathe("templestone", o + Vector3([-1, 1, 1, -1][a] * z * 0.56, h + 0.28 * k, [-1, -1, 1, 1][a] * z * 0.56), [Vector2(0.20 * k, 0), Vector2(0.22 * k, 0.14 * k), Vector2(0.10 * k, 0.32 * k), Vector2(0, 0.40 * k)], 8, ST.lightened(0.04)); if a == 3: h += 0.86 * k
		b.lathe("templestone", o + Vector3(0, h, 0), [Vector2(z * 0.52, 0), Vector2(z * 0.66, 0.24 * k), Vector2(z * 0.56, 0.62 * k), Vector2(z * 0.22, 0.90 * k), Vector2(0.10 * k, 1.0 * k), Vector2(0.14 * k, 1.14 * k), Vector2(0.03 * k, 1.40 * k), Vector2(0, 1.44 * k)], 8, ST.lightened(0.05))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 320; add_child(m)
func _spot(p: Vector3, label: String, f: Callable) -> void: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = p; add_child(q)
func _man(x: float, z: float, yaw: float, look: String, act := "", up := 0.0) -> Interior.Person:
	var q := s.fair._man(s, 0, 0, 0, look, act); q.position = Basis(Vector3.UP, rotation.y) * Vector3(x, (g0 + up) if up > 0.0 else _y(x, z), z); q.yaw = rotation.y + yaw; q.rotation.y = q.yaw; return q
func _yard() -> void:
	var f := g0 + LIFT; var back := FRONT - HALL.z; var b := MeshBuilder.new(); var at := Vector3(5.4, _y(5.4, 7.6), 7.6)
	# the working place of the stone cutter: a half finished pillar on two beams, chips, a shade of cloth
	for x in [-0.8, 0.8]: b.box("wood", at + Vector3(x, 0.12, 0), Vector3(0.18, 0.24, 0.9), Color(0.40, 0.27, 0.16), "fblrt")
	b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), at + Vector3(1.2, 0.48, 0)); b.lathe("templestone", Vector3.ZERO, [Vector2(0.26, 0), Vector2(0.28, 0.5), Vector2(0.22, 0.6), Vector2(0.22, 1.5), Vector2(0.30, 1.7), Vector2(0.30, 2.4)], 8, ST.lightened(0.16)); b.xf = Transform3D(); var g := RandomNumberGenerator.new(); g.seed = 4; for i in 26: var k := g.randf_range(0.04, 0.13); b.box("concrete", at + Vector3(g.randf_range(-1.7, 1.7), k * 0.4, g.randf_range(-1.1, 1.2)), Vector3(k * 1.5, k, k), ST.lightened(0.2).darkened(g.randf() * 0.2), "fblrt")
	for q in [[-1.9, -1.2], [1.9, -1.2], [-1.9, 1.3], [1.9, 1.3]]: b.box("wood", at + Vector3(q[0], 1.15, q[1]), Vector3(0.07, 2.3, 0.07), Color(0.45, 0.32, 0.20), "fblr")
	b.box("cloth", at + Vector3(0, 2.32, 0.05), Vector3(4.1, 0.03, 2.8), Color(0.78, 0.68, 0.48), "td"); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 120; add_child(m); var qs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(2.4, 0.9, 0.6); qs.shape = bx; qs.position = at + Vector3(0, 0.45, 0); _body.add_child(qs)
	var p := _man(5.2, 6.7, 0.0, "man_veshti", "drum"); p.rig.hold("rod"); s.fair._voice(s, p, "My father cut this step. His father cut the one below.|The rock knows already what it wants to be. I only take away the rest.|One wrong blow and a hundred days are gone. So: no wrong blow."); _spot(at + Vector3(-1.0, 0.9, 1.2), "Talk to the stone cutter", cutter)
	_man(-2.6, 6.6, PI, "woman_sari"); _man(-3.3, 6.3, PI - 0.5, "man_shirt", "talk")
	_spot(Vector3(0, f + 0.9, back + 1.5), "Light the lamp", light); _spot(Vector3(2.9, f + 0.9, back + 1.3), "Look at the figures", figures)
func _light() -> void:
	_lamp = OmniLight3D.new(); _lamp.light_color = Color(1.0, 0.66, 0.30); _lamp.omni_range = 6.5; _lamp.light_energy = 1.6; _lamp.shadow_enabled = false; _lamp.position = Vector3(0.0, g0 + LIFT + 1.3, FRONT - HALL.z + 1.2); add_child(_lamp); _lamp.distance_fade_enabled = true; _lamp.distance_fade_begin = 45.0; _lamp.distance_fade_length = 12.0
	_flame = MeshInstance3D.new(); var b := MeshBuilder.new(); b.lathe("gold", Vector3(0.62, 0, 0), [Vector2(0.14, 0), Vector2(0.04, 0.05), Vector2(0.03, 0.55), Vector2(0.12, 0.62), Vector2(0.10, 0.66), Vector2(0, 0.64)], 12, Color(0.86, 0.66, 0.26)); var st := MeshInstance3D.new(); st.mesh = b.commit(); var at := Vector3(0, g0 + LIFT, FRONT - HALL.z + 0.75); st.position = at; st.visibility_range_end = 60; add_child(st)
	var c := MeshBuilder.new(); for i in 5: var a := i * TAU / 5; TempleKit.flame(c, Vector3(0.62 + cos(a) * 0.09, 0.66, sin(a) * 0.09), 1.1)
	_flame.mesh = c.commit(); _flame.position = at; _flame.visibility_range_end = 90; add_child(_flame); _show()
func _show() -> void: var on: bool = int(book().get("lamp", -9)) == GameState.day; _lamp.visible = on; _flame.visible = on
func light() -> void:
	if int(book().get("lamp", -9)) == GameState.day: GameState.toast.emit("The lamp burns", "It lasts until tomorrow."); return
	main.life._do("pray", 2.6, func(): book()["lamp"] = GameState.day; _show(); GameState.count("cavelamp"); GameState.energy = minf(1.0, GameState.energy + 0.05); GameState.toast.emit("Warm light on old stone", "The figures on the wall seem to move."))
func figures() -> void:
	var f := g0 + LIFT; var p := to_global(Vector3(1.9, f + 1.35, FRONT - HALL.z + 2.3)); var t := to_global(Vector3(2.9, f + 1.55, FRONT - HALL.z)); main.film.shot(Transform3D(Basis.looking_at(t - p, Vector3.UP), p), 50.0, 4.0, "done", global_basis.x * 0.22)
	var first: bool = not book().has("seen"); book()["seen"] = 1; GameState.toast.emit("Three dancers", "Cut by hand, out of the wall itself. Nobody knows who they were." if first else "The one in the middle still dances best.")
func cutter() -> void:
	main.life.ask("Muthu the stone cutter", "\"You want to hold the chisel? Small blows, in time. Listen to the stone.\"" if cuts == 0 else "\"Back again? The pillar waits for nobody, but for you it waits a little.\"", [["Try the chisel", func(): main.life.close(); chisel()], ["Who made this hall?", func(): main.life.close(); main.life.ask("Muthu the stone cutter", "\"One rock, from the top down. They never could put a piece back. That is why I respect them more than the king who paid.\"", [["Thank you", main.life.close]])], ["Not today", main.life.close]])
func chisel() -> void: main.play.begin("stones", [], _carved)
func _carved(share: float) -> void:
	cuts += 1; var n := int(PAY * share); var day: bool = int(book().get("paid", -9)) != GameState.day
	if day and n > 0: book()["paid"] = GameState.day; GameState.coins += n; main.life.note("Stone work", n)
	GameState.toast.emit("A flower in stone" if share > 0.6 else "A very flat flower", ("₹%d for the work of today." % n) if day and n > 0 else "\"Today the money is finished, the stone is not.\"")
