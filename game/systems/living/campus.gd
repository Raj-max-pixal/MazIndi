class_name Campus extends Node3D
## A university: red wall with election posters, a green gate, brick blocks with two floors of arcades round a yard, the great tree in the middle.
## The student election marches round it with a jeep and a loudspeaker. Lost ID cards, a photo walk, a roll call for a sleeping friend, a canteen. All names are invented.
const NAMES := ["Kural College", "Vaigai University College", "Nila College of Arts", "Banyan Grove University", "Seven Lamps College"]
const PARTY := [["Kite", Color(0.92, 0.36, 0.08), "Higher marks, longer string!"], ["Lantern", Color(0.10, 0.36, 0.66), "Light in every hostel!"], ["Banyan", Color(0.10, 0.44, 0.20), "Shade for everybody!"]]
const BRICK := Color(0.78, 0.36, 0.24)
const TRIM := Color(0.93, 0.89, 0.80)
const GREEN := Color(0.05, 0.30, 0.17)
const WHO := ["Ilakkiya", "Farhan", "Tenzin", "Maria", "Gurdeep"]
const H := 3.9
var main: Node
var s: Fair.Site
var X := 20.0
var Zf := 16.0                        # the front wall, towards the street
var Zb := -16.0
var yard := Vector2(0, 8)             # its middle and half its depth
var cards: Array = []                 # [node, spot]
var found := 0
var shots := {}
var call_ := {}                       # a roll call under way: {n, list, i, bad}
var gate := Vector3.ZERO              # outside the gate, in metres of the world
var _jeep: AnimatableBody3D
var _loop := 0.0
var _march: Array = []
var _bub: Bubble
var _say := 4.0
var _stop := 0.0
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island", "village", "hill"] or F.site("campus"): return
	var dice := F._r.state; F._r.seed = hash(World.P.id) + 31337; var at := Vector3.INF; var R := 0.0
	for r in [32.0, 27.0, 22.5]: for q in [[90.0, 1200.0, 0.07], [90.0, 2600.0, 0.13]]: if at == Vector3.INF: at = F.free_land(r, q[0], q[1], q[2]); R = r
	if at == Vector3.INF: at = F.free_land(20.0, 60.0, 2600.0, 0.15, true); R = 20.0
	F._r.state = dice; if at == Vector3.INF: return
	var st := Fair.Site.new(); st.kind = "campus"; st.r = R; st.fair = F; st.name_ = NAMES[absi(hash(World.P.id)) % NAMES.size()]; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var c := Campus.new(); c.main = F.main; c.s = st; c.name = "campus"; st.add_child(c); c._build()
static func book() -> Dictionary: return GameState.more.get_or_add("campus", {})
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _spot(p: Vector3, label: String, f: Callable) -> Fair.Spot: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = p; add_child(q); return q
func _man(x: float, z: float, yaw: float, look := "", act := "", sit := 0.0, y := INF) -> Interior.Person:
	var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); var n: Interior.Person = s.fair._man(s, q.x, q.z, rotation.y + yaw, look, act, sit); if y != INF: n.position.y = y
	return n
func _solid(body: Node3D, xf: Transform3D, c: Vector3, z: Vector3) -> void: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = z; q.shape = x; q.transform = xf * Transform3D(Basis(), c); body.add_child(q)
func _build() -> void:
	var P := World.P; var e := P.nearest(s.position, 10, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z); var R := s.r; X = R * 0.74; Zf = R * 0.62; Zb = -Zf
	var b := MeshBuilder.new(); var d := MeshBuilder.new(); var body := StaticBody3D.new(); body.collision_layer = 17; body.collision_mask = 0; add_child(body); var wings := R > 26.0
	var top := -99.0; for i in 7: for j in 4: top = maxf(top, _y(-X + i * X / 3.0, Zb + j * 3.0))
	var y0 := top + 0.30; var depth := 8.4; var zb := Zb + depth; var W := X * 2 - 1.6
	_block(b, d, body, Transform3D(Basis(), Vector3(0, y0, zb)), W, depth, 2.7)
	var Lw := 0.0
	if wings:
		Lw = (Zf - zb) * 0.52
		for sx: float in [-1.0, 1.0]:
			var tw := -99.0; for i in 4: tw = maxf(tw, _y(sx * (X - 4.0), zb + Lw * i / 3.0))
			_block(b, d, body, Transform3D(Basis(Vector3.UP, -sx * PI / 2), Vector3(sx * (X - 7.2), maxf(y0, tw + 0.3), zb + Lw / 2 + 0.2)), Lw, 6.4, 2.3)
	_porch(b, d, body, Transform3D(Basis(), Vector3(0, y0, zb)))
	yard = Vector2((zb + 3.2 + Zf - 2.0) / 2, (Zf - 2.0 - zb - 3.2) / 2)
	# ground: sand in the yard, a paved way from the gate, a lawn round the tree
	_lay(b, -X + 0.4, zb - 0.2, X - 0.4, Zf, 0.035, "ground", Color(0.80, 0.66, 0.48)); _lay(b, -2.6, zb, 2.6, Zf + 2.6, 0.06, "paving", Color(0.80, 0.68, 0.56))
	var ty := _y(0, yard.x); b.lathe("brick", Vector3(0, ty - 0.3, yard.x), [Vector2(2.9, 0), Vector2(2.9, 0.72), Vector2(2.3, 0.72), Vector2(2.3, 0.62), Vector2(0, 0.62)], 28, BRICK.lightened(0.05)); b.lathe("concrete", Vector3(0, ty + 0.42, yard.x), [Vector2(3.0, 0), Vector2(3.0, 0.08), Vector2(2.25, 0.08), Vector2(2.25, 0)], 28, TRIM); var cy := CollisionShape3D.new(); var cs := CylinderShape3D.new(); cs.radius = 2.95; cs.height = 1.0; cy.shape = cs; cy.position = Vector3(0, ty, yard.x); body.add_child(cy); OwnPlaces.tree(self, "rain", 0.0, yard.x, 1.55); (get_child(-1) as Node3D).position.y = ty + 0.3
	_walls(b, d, body)
	# canteen, cycle stand, notice board
	var qx := -X + 3.6; var qz := Zf - 4.2; var qy := _y(qx, qz); for x in [-1.9, 1.9]: for z in [-1.4, 1.4]: d.box("metal", Vector3(qx + x, qy + 1.25, qz + z), Vector3(0.08, 2.5, 0.08), Color(0.3, 0.3, 0.32), "fblr")
	b.quad("tin", Vector3(qx - 2.3, qy + 2.35, qz + 2.0), Vector3(qx + 2.3, qy + 2.35, qz + 2.0), Vector3(qx + 2.3, qy + 2.85, qz - 1.9), Vector3(qx - 2.3, qy + 2.85, qz - 1.9), Color(0.72, 0.76, 0.80)); b.quad("tin", Vector3(qx + 2.3, qy + 2.33, qz + 2.0), Vector3(qx - 2.3, qy + 2.33, qz + 2.0), Vector3(qx - 2.3, qy + 2.83, qz - 1.9), Vector3(qx + 2.3, qy + 2.83, qz - 1.9), Color(0.5, 0.5, 0.5))
	d.box("wood", Vector3(qx + 1.4, qy + 0.5, qz), Vector3(0.5, 1.0, 2.6), Color(0.46, 0.28, 0.14), "fblrt"); _solid(body, Transform3D(), Vector3(qx + 1.4, qy + 0.5, qz), Vector3(0.5, 1.0, 2.6)); for i in 5: d.lathe("gloss", Vector3(qx + 1.4, qy + 1.0, qz - 1.0 + i * 0.45), [Vector2(0.09, 0), Vector2(0.10, 0.22), Vector2(0, 0.24)], 9, [Color(0.85, 0.2, 0.15), Color(0.92, 0.7, 0.2), Color(0.3, 0.5, 0.2)][i % 3])
	OwnPlaces.text(self, "CANTEEN", Vector3(qx + 1.66, qy + 0.62, qz), 2.0, 0.34, Color(1, 0.94, 0.8), PI / 2); _man(qx + 0.5, qz, PI / 2, "man_lungi", "stir"); _spot(Vector3(qx + 2.1, qy, qz), "Tea and a hot samosa · ₹18", _snack)
	for i in int(R / 5.0): var cx := X - 2.2; var cz := Zf - 2.6 - i * 0.8; var m := Vehicle.model(["cycle", "scooter", "cycle", "bike"][i % 4], [Color(0.2, 0.4, 0.6), Color(0.7, 0.2, 0.15), Color(0.12, 0.12, 0.14)][i % 3]); m.position = Vector3(cx, _y(cx, cz) + 0.03, cz); m.rotation.y = -PI / 2 + 0.06 * (i % 3); add_child(m)
	var nx := 4.6; var nz := zb + 3.4; var ny := _y(nx, nz); for x in [-1.1, 1.1]: d.box("wood", Vector3(nx + x, ny + 1.0, nz), Vector3(0.09, 2.0, 0.09), Color(0.36, 0.22, 0.12), "fblr")
	d.box("wood", Vector3(nx, ny + 1.45, nz), Vector3(2.5, 1.25, 0.08), Color(0.36, 0.22, 0.12), "fblrtd"); d.box("cloth", Vector3(nx, ny + 1.45, nz + 0.045), Vector3(2.3, 1.05, 0.01), Color(0.10, 0.26, 0.18), "f"); for i in 9: d.box("paint", Vector3(nx - 0.92 + (i % 5) * 0.46, ny + 1.70 - (i / 5) * 0.48, nz + 0.055), Vector3(0.30, 0.38, 0.008), [Color(0.95, 0.94, 0.90), Color(0.98, 0.90, 0.60), Color(0.84, 0.92, 0.96)][i % 3], "f")
	_solid(body, Transform3D(), Vector3(nx, ny + 1.0, nz), Vector3(2.4, 2.0, 0.12)); _spot(Vector3(nx, ny, nz + 0.9), "Notice board", board); _spot(Vector3(-4.6, y0, zb + 0.9), "College office", func(): main.learn.office(_college()))
	for q in [b, d]: var m := MeshInstance3D.new(); m.mesh = q.commit(); m.visibility_range_end = 420.0 if q == b else 130.0; add_child(m)
	# students
	for i in 5: var a := -0.9 + i * 0.75; _man(sin(a) * 2.62, yard.x + cos(a) * 2.62, a, ["woman_tee", "man_tee", "woman_kurta", "man_shirt", "woman_salwar"][i], ["talk", "laugh", "scroll", "", "read"][i], 1.0, ty + 0.50)
	for q in [[-8.0, 0.55, 0.6, "man_tee", "film"], [-6.6, 0.60, -2.4, "woman_tee", "dance"], [7.0, 0.3, 2.2, "woman_kurta", "talk"], [7.9, 0.24, -1.2, "man_shirt", "argue"], [6.4, -0.55, 1.0, "man_tee", "thumbs"], [-5.4, -0.6, 2.8, "woman_salwar", "drink"]]: if absf(q[0]) < X - 8.0: _man(q[0], yard.x + q[1] * yard.y, q[2], q[3], q[4])
	for i in 3: var x := -W / 2 + 3.0 + i * W / 3.2; _man(x, zb - 1.3, 0.2 * i, ["man_formal", "woman_sari", "woman_kurta"][i], ["read", "talk", "lookup"][i], 0.0, y0 + 0.02)
	var g := _man(4.4, Zf - 0.9, 0.3, "man_work", "akimbo"); s.bub = Bubble.on(g, 2.0); s.call_ = "ID card, please. No card? Then a good story.|Gate closes at six. I also close at six.|Two-wheelers to the right, love letters to the left."
	gate = global_transform * Vector3(-4.6, 0, Zf + 2.0) if is_inside_tree() else s.position + Basis(Vector3.UP, rotation.y) * Vector3(-4.6, 0, Zf + 2.0); _lost(); _photo(); _start_march()
## A wall with a stone coping, posters of three invented parties on it, and the gate.
func _walls(b: MeshBuilder, d: MeshBuilder, body: Node3D) -> void:
	var red := Color(0.62, 0.20, 0.14); var seg := func(a: Vector2, c: Vector2) -> void:
		var L := a.distance_to(c); var n := maxi(1, int(L / 3.4)); var yaw := atan2(c.x - a.x, c.y - a.y) - PI / 2
		for i in n:
			var p := a.lerp(c, (i + 0.5) / n); var y := minf(_y(a.lerp(c, float(i) / n).x, a.lerp(c, float(i) / n).y), _y(a.lerp(c, float(i + 1) / n).x, a.lerp(c, float(i + 1) / n).y)); b.xf = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, y, p.y)); var w := L / n
			b.box("plaster", Vector3(0, 0.75, 0), Vector3(w + 0.02, 3.1, 0.26), red, "fb"); b.box("concrete", Vector3(0, 2.34, 0), Vector3(w + 0.02, 0.10, 0.40), TRIM, "fbtdlr"); b.box("plaster", Vector3(-w / 2, 0.85, 0), Vector3(0.42, 3.4, 0.42), red.darkened(0.12), "fblrt"); b.box("concrete", Vector3(-w / 2, 2.62, 0), Vector3(0.52, 0.12, 0.52), TRIM, "fblrtd"); _solid(body, b.xf, Vector3(0, 0.9, 0), Vector3(w + 0.02, 3.2, 0.3)); b.xf = Transform3D()
	seg.call(Vector2(-X, Zf), Vector2(-3.7, Zf)); seg.call(Vector2(3.7, Zf), Vector2(X, Zf)); seg.call(Vector2(X, Zf), Vector2(X, Zb)); seg.call(Vector2(-X, Zb), Vector2(-X, Zf))
	for i in 10:
		var x := (4.9 + (i / 2) * 2.1) * (1.0 if i % 2 else -1.0); if absf(x) > X - 1.0: continue
		var q: Array = PARTY[(i * 2 + i / 3) % 3]; var y := _y(x, Zf) + 1.25; d.box("paint", Vector3(x, y, Zf + 0.137), Vector3(1.0, 1.3, 0.012), q[1], "f"); d.box("paint", Vector3(x, y - 0.34, Zf + 0.146), Vector3(0.9, 0.42, 0.006), Color(0.97, 0.95, 0.90), "f"); _symbol(d, int(PARTY.find(q)), Vector3(x, y + 0.26, Zf + 0.147)); OwnPlaces.text(self, "VOTE " + String(q[0]).to_upper(), Vector3(x, y - 0.26, Zf + 0.155), 0.84, 0.16, (q[1] as Color).darkened(0.2)); OwnPlaces.text(self, q[2], Vector3(x, y - 0.45, Zf + 0.155), 0.84, 0.09, Color(0.1, 0.1, 0.12))
	for sx: float in [-1.0, 1.0]:
		var x := sx * 3.45; var y := _y(x, Zf); b.box("brick", Vector3(x, y + 1.7, Zf), Vector3(0.95, 5.0, 0.95), BRICK, "fblrt"); b.box("concrete", Vector3(x, y + 4.26, Zf), Vector3(1.2, 0.18, 1.2), TRIM, "fblrtd"); b.lathe("concrete", Vector3(x, y + 4.34, Zf), [Vector2(0.20, 0), Vector2(0.36, 0.24), Vector2(0.30, 0.52), Vector2(0, 0.66)], 14, TRIM); _solid(body, Transform3D(), Vector3(x, y + 2.0, Zf), Vector3(0.95, 5.0, 0.95))
		b.xf = Transform3D(Basis(Vector3.UP, sx * 1.32), Vector3(sx * 2.95, y, Zf - 0.2)); for i in 12: b.box("metal", Vector3(-sx * (0.16 + i * 0.235), 1.25, 0), Vector3(0.035, 2.1 + 0.35 * sin(i * PI / 11.0), 0.035), GREEN, "fblr")      # the leaves stand open
		for h in [0.25, 1.15, 2.1]: b.box("metal", Vector3(-sx * 1.45, h, 0), Vector3(2.75, 0.07, 0.05), GREEN, "fbtdlr")
		b.box("metal", Vector3(-sx * 1.45, 0.68, 0), Vector3(2.7, 0.8, 0.012), GREEN.lightened(0.05), "fb"); _solid(body, b.xf, Vector3(-sx * 1.45, 1.2, 0), Vector3(2.8, 2.4, 0.1)); b.xf = Transform3D()
	var yg := maxf(_y(-3.45, Zf), _y(3.45, Zf)) + 4.55; var N := 14      # the arch with the name
	for i in N: var a := lerpf(-1.0, 1.0, float(i) / N); var c := lerpf(-1.0, 1.0, float(i + 1) / N); b.quad("metal", _arc(yg, a, 0, 0.12), _arc(yg, c, 0, 0.12), _arc(yg, c, 0.85, 0.12), _arc(yg, a, 0.85, 0.12), GREEN); b.quad("metal", _arc(yg, c, 0, -0.12), _arc(yg, a, 0, -0.12), _arc(yg, a, 0.85, -0.12), _arc(yg, c, 0.85, -0.12), GREEN); b.quad("metal", _arc(yg, a, 0.85, 0.12), _arc(yg, c, 0.85, 0.12), _arc(yg, c, 0.85, -0.12), _arc(yg, a, 0.85, -0.12), TRIM); b.quad("metal", _arc(yg, c, 0, 0.12), _arc(yg, a, 0, 0.12), _arc(yg, a, 0, -0.12), _arc(yg, c, 0, -0.12), GREEN.darkened(0.3))
	for k in 2: OwnPlaces.text(self, s.name_.to_upper(), Vector3(0, yg + 1.02, Zf + (0.14 if k == 0 else -0.14)), 4.6, 0.44, Color(0.98, 0.90, 0.62), 0.0 if k == 0 else PI)
func _arc(yg: float, u: float, up: float, z: float) -> Vector3: return Vector3(u * 3.4, yg + up + 0.75 * (1.0 - u * u), Zf + z)
func _symbol(d: MeshBuilder, k: int, p: Vector3) -> void:
	var w := Color(0.98, 0.96, 0.90)
	match k:
		0: d.quad("paint", p + Vector3(0, -0.20, 0), p + Vector3(0.17, 0.02, 0), p + Vector3(0, 0.22, 0), p + Vector3(-0.17, 0.02, 0), w); d.box("paint", p + Vector3(0.05, -0.24, 0), Vector3(0.10, 0.02, 0.002), w, "f")
		1: d.box("paint", p, Vector3(0.20, 0.26, 0.002), w, "f"); d.box("paint", p + Vector3(0, 0.17, 0), Vector3(0.28, 0.05, 0.002), w, "f"); d.box("paint", p + Vector3(0, -0.15, 0), Vector3(0.28, 0.05, 0.002), w, "f"); d.box("paint", p + Vector3(0, 0, 0.002), Vector3(0.07, 0.15, 0.002), Color(0.95, 0.65, 0.12), "f")
		2: d.box("paint", p + Vector3(0, -0.12, 0), Vector3(0.06, 0.20, 0.002), w, "f"); d.box("paint", p + Vector3(0, 0.06, 0), Vector3(0.38, 0.16, 0.002), w, "f"); d.box("paint", p + Vector3(0, 0.16, 0), Vector3(0.24, 0.10, 0.002), w, "f"); for x in [-0.13, 0.13]: d.box("paint", p + Vector3(x, -0.08, 0), Vector3(0.015, 0.16, 0.002), w, "f")
func _lay(b: MeshBuilder, x0: float, z0: float, x1: float, z1: float, up: float, mat: String, c: Color) -> void:
	var nx := maxi(1, int((x1 - x0) / 2.6)); var nz := maxi(1, int((z1 - z0) / 2.6))
	for i in nx: for j in nz: var a := lerpf(x0, x1, float(i) / nx); var e := lerpf(x0, x1, float(i + 1) / nx); var f := lerpf(z0, z1, float(j) / nz); var g := lerpf(z0, z1, float(j + 1) / nz); b.quad(mat, Vector3(a, _y(a, g) + up, g), Vector3(e, _y(e, g) + up, g), Vector3(e, _y(e, f) + up, f), Vector3(a, _y(a, f) + up, f), c)
## Two floors of brick: an open arcade in front, class rooms behind it. Front at z = 0 looking to +z, the gallery is gal deep.
func _block(b: MeshBuilder, d: MeshBuilder, body: Node3D, xf: Transform3D, w: float, depth: float, gal: float) -> void:
	b.xf = xf; d.xf = xf; var n := maxi(2, roundi(w / 3.1)); var bw := w / n; var op := bw - 0.72; var leg := 1.95; var rise := minf(op * 0.42, 1.25); var T := 0.44
	b.box("concrete", Vector3(0, -1.5, -depth / 2 + 0.15), Vector3(w + 0.3, 3.0, depth + 0.3), Color(0.72, 0.68, 0.62), "fblrt"); _solid(body, xf, Vector3(0, -1.5, -depth / 2 + 0.15), Vector3(w + 0.3, 3.0, depth + 0.3)); b.box("concrete", Vector3(0, -1.66, 0.62), Vector3(w + 0.3, 3.0, 0.7), Color(0.66, 0.62, 0.56), "fblrt"); _solid(body, xf * Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(0, -0.22, 0.62)), Vector3.ZERO, Vector3(w, 0.3, 1.1))
	_solid(body, xf, Vector3(0, H, -(gal + depth) / 2), Vector3(w, H * 2, depth - gal)); _solid(body, xf, Vector3(0, H, -gal / 2), Vector3(w, 0.3, gal)); _solid(body, xf, Vector3(0, H * 2, -gal / 2), Vector3(w, 0.3, gal))
	for f in 2:
		var y := f * H; if f > 0: b.box("concrete", Vector3(0, y - 0.14, -gal / 2), Vector3(w, 0.28, gal), Color(0.86, 0.82, 0.74), "td")
		b.box("brick", Vector3(0, y + H / 2, -(gal + depth) / 2), Vector3(w, H, depth - gal), BRICK, "fblr"); for sx: float in [-1.0, 1.0]: b.box("brick", Vector3(sx * (w / 2 - 0.15), y + H - 0.35, -gal / 2), Vector3(0.3, 0.7, gal), BRICK, "lr")
		for i in n:      # the wall behind: a door, two windows, a door
			var x := -w / 2 + (i + 0.5) * bw
			if i % 3 == 1: d.box("wood", Vector3(x, y + 1.15, -gal + 0.03), Vector3(1.25, 2.3, 0.06), GREEN.lightened(0.05), "flrt"); d.box("wood", Vector3(x, y + 1.15, -gal + 0.07), Vector3(0.04, 2.2, 0.02), GREEN.darkened(0.4), "f"); d.box("paint", Vector3(x, y + 2.52, -gal + 0.05), Vector3(0.7, 0.2, 0.02), TRIM, "f"); d.box("glass", Vector3(x, y + 2.95, -gal + 0.03), Vector3(1.25, 0.4, 0.03), Color(0.2, 0.28, 0.32), "f")
			else: d.box("plaster", Vector3(x, y + 1.75, -gal + 0.02), Vector3(1.66, 1.66, 0.05), TRIM, "flrtd"); d.box("glass", Vector3(x, y + 1.75, -gal + 0.05), Vector3(1.46, 1.46, 0.03), Color(0.16, 0.22, 0.26), "f"); for k in 4: d.box("metal", Vector3(x - 0.55 + k * 0.366, y + 1.75, -gal + 0.08), Vector3(0.025, 1.46, 0.025), GREEN, "flr")
		for i in n + 1: var x := -w / 2 + i * bw; b.box("brick", Vector3(x, y + H / 2, -T / 2), Vector3(0.72 if i > 0 and i < n else 0.36, H, T), BRICK, "fblr"); b.box("concrete", Vector3(x, y + leg, -T / 2 + 0.02), Vector3(0.84, 0.14, T + 0.10), TRIM, "fblrtd"); _solid(body, xf, Vector3(x, y + H / 2, -T / 2), Vector3(0.72, H, T))
		for i in n:
			var x := -w / 2 + (i + 0.5) * bw; var N := 10
			for k in N:
				var a := PI * k / N; var e := PI * (k + 1) / N; var p := Vector2(x + cos(a) * op / 2, y + leg + sin(a) * rise); var q := Vector2(x + cos(e) * op / 2, y + leg + sin(e) * rise); var t := y + H
				b.quad("brick", Vector3(q.x, q.y, 0), Vector3(p.x, p.y, 0), Vector3(p.x, t, 0), Vector3(q.x, t, 0), BRICK); b.quad("brick", Vector3(p.x, p.y, -T), Vector3(q.x, q.y, -T), Vector3(q.x, t, -T), Vector3(p.x, t, -T), BRICK); b.quad("brick", Vector3(p.x, p.y, 0), Vector3(q.x, q.y, 0), Vector3(q.x, q.y, -T), Vector3(p.x, p.y, -T), BRICK.darkened(0.15))
				var p2 := Vector2(x + cos(a) * (op / 2 + 0.16), y + leg + sin(a) * (rise + 0.16)); var q2 := Vector2(x + cos(e) * (op / 2 + 0.16), y + leg + sin(e) * (rise + 0.16)); d.quad("plaster", Vector3(q.x, q.y, 0.03), Vector3(p.x, p.y, 0.03), Vector3(p2.x, p2.y, 0.03), Vector3(q2.x, q2.y, 0.03), TRIM)
			b.box("concrete", Vector3(x, y + leg + rise + 0.10, 0.05), Vector3(0.26, 0.42, 0.12), TRIM, "flrtd")
			if f > 0: b.box("concrete", Vector3(x, y + 0.98, -T / 2), Vector3(op, 0.10, 0.22), TRIM, "fbtd"); for k in 7: d.lathe("concrete", Vector3(x - op / 2 + (k + 0.5) * op / 7.0, y, -T / 2), [Vector2(0.07, 0), Vector2(0.05, 0.12), Vector2(0.095, 0.40), Vector2(0.045, 0.75), Vector2(0.07, 0.94)], 7, TRIM)
			if f > 0: _solid(body, xf, Vector3(x, y + 0.5, -T / 2), Vector3(op, 1.0, 0.2))
		b.box("concrete", Vector3(0, y + H - 0.02, 0.06), Vector3(w + 0.4, 0.22, 0.34), TRIM, "fblrtd")
	b.box("concrete", Vector3(0, H * 2 + 0.02, -depth / 2), Vector3(w + 0.5, 0.24, depth + 0.5), TRIM, "fblrtd")
	for q in [[Vector3(0, H * 2 + 0.55, 0.02), Vector3(w + 0.1, 0.9, 0.24)], [Vector3(0, H * 2 + 0.55, -depth), Vector3(w + 0.1, 0.9, 0.24)], [Vector3(-w / 2, H * 2 + 0.55, -depth / 2), Vector3(0.24, 0.9, depth)], [Vector3(w / 2, H * 2 + 0.55, -depth / 2), Vector3(0.24, 0.9, depth)]]: b.box("brick", q[0], q[1], BRICK, "fblrt")
	b.box("gloss", Vector3(w * 0.3, H * 2 + 1.0, -depth * 0.6), Vector3(1.5, 1.6, 1.5), Color(0.07, 0.07, 0.08), "fblrt"); b.xf = Transform3D(); d.xf = Transform3D()
## The entrance in the middle: a gabled front with a clock, one floor higher than the rest.
func _porch(b: MeshBuilder, d: MeshBuilder, body: Node3D, xf: Transform3D) -> void:
	b.xf = xf; d.xf = xf; var w := 6.4; var z := 1.5; var h := H * 2 + 2.3
	for sx: float in [-1.0, 1.0]: b.box("brick", Vector3(sx * (w / 2 - 0.5), h / 2 - 0.6, z / 2), Vector3(1.0, h + 1.2, z), BRICK, "fblr"); _solid(body, xf, Vector3(sx * (w / 2 - 0.5), 3, z / 2), Vector3(1.0, 8, z)); b.box("concrete", Vector3(sx * (w / 2 - 0.5), 3.0, z / 2 + 0.03), Vector3(1.14, 0.16, z + 0.1), TRIM, "fblrtd")
	var op := w - 2.0; for f in 2:
		var y := f * 4.3; var leg := 2.2 if f == 0 else 1.5; var t := 4.3 if f == 0 else h; var N := 14; for k in N: var a := PI * k / N; var e := PI * (k + 1) / N; var p := Vector2(cos(a) * op / 2, y + leg + sin(a) * 1.5); var q := Vector2(cos(e) * op / 2, y + leg + sin(e) * 1.5); b.quad("brick", Vector3(q.x, q.y, z), Vector3(p.x, p.y, z), Vector3(p.x, t, z), Vector3(q.x, t, z), BRICK); b.quad("brick", Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), Vector3(q.x, q.y, 0), Vector3(p.x, p.y, 0), BRICK.darkened(0.18)); d.quad("plaster", Vector3(q.x, q.y, z + 0.02), Vector3(p.x, p.y, z + 0.02), Vector3(p.x * 1.08, y + leg + (p.y - y - leg) * 1.13, z + 0.02), Vector3(q.x * 1.08, y + leg + (q.y - y - leg) * 1.13, z + 0.02), TRIM)
		if f == 0: b.box("concrete", Vector3(0, 4.3, z / 2), Vector3(w, 0.24, z + 0.14), TRIM, "fblrtd")
	b.box("glass", Vector3(0, 6.2, 0.06), Vector3(op, 3.6, 0.03), Color(0.16, 0.22, 0.26), "f"); for i in 5: d.box("metal", Vector3(-op / 2 + (i + 0.5) * op / 5, 6.2, 0.1), Vector3(0.06, 3.6, 0.05), TRIM, "flr")
	b.quad("brick", Vector3(-w / 2 - 0.1, h, z), Vector3(w / 2 + 0.1, h, z), Vector3(0.02, h + 2.1, z), Vector3(-0.02, h + 2.1, z), BRICK); b.quad("brick", Vector3(w / 2, h, 0), Vector3(-w / 2, h, 0), Vector3(-0.02, h + 2.1, 0), Vector3(0.02, h + 2.1, 0), BRICK)
	for sx: float in [-1.0, 1.0]: var A := Vector3(sx * (w / 2 + 0.35), h - 0.12, z + 0.25); var C := Vector3(0, h + 2.25, z + 0.25); var D := Vector3(0, 0, -z - 0.5); var L := [A, C, C + D, A + D] if sx < 0 else [C, A, A + D, C + D]; b.quad("rooftile", L[1], L[0], L[3], L[2], Color(0.62, 0.30, 0.20)); b.quad("rooftile", L[0], L[1], L[2], L[3], Color(0.62, 0.30, 0.20)); b.quad("concrete", A - Vector3(0, 0.16, 0) if sx < 0 else C - Vector3(0, 0.16, 0), C - Vector3(0, 0.16, 0) if sx < 0 else A - Vector3(0, 0.16, 0), C if sx < 0 else A, A if sx < 0 else C, TRIM)
	d.lathe("paint", Vector3.ZERO, [Vector2(0, -50), Vector2(0, -50.01)], 4, TRIM); var keep := d.xf; d.xf = xf * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, h + 0.72, z + 0.02)); d.lathe("metal", Vector3.ZERO, [Vector2(0.66, 0), Vector2(0.66, 0.07), Vector2(0.58, 0.07)], 24, GREEN); d.lathe("paint", Vector3.ZERO, [Vector2(0.58, 0.05), Vector2(0, 0.05)], 24, Color(0.97, 0.95, 0.90)); for i in 12: var a := i * TAU / 12; d.box("paint", Vector3(sin(a) * 0.48, 0.056, cos(a) * 0.48), Vector3(0.05, 0.01, 0.05), Color(0.1, 0.1, 0.1), "t")
	d.box("paint", Vector3(0, 0.060, -0.17), Vector3(0.04, 0.01, 0.40), Color(0.08, 0.08, 0.08), "t"); d.box("paint", Vector3(0.12, 0.062, 0.04), Vector3(0.28, 0.01, 0.05), Color(0.08, 0.08, 0.08), "t"); d.xf = Transform3D(); b.xf = Transform3D()
	var l := OwnPlaces.text(self, s.name_.to_upper(), xf.origin + Vector3(0, 4.66, z + 0.10), 5.6, 0.40, TRIM); l.visibility_range_end = 260

# --- what there is to do ---------------------------------------------------------------------------------------
func _college() -> Dictionary:
	var L: Array = main.life.facilities("college"); if L.size() > 0 and L[0] is Dictionary: var f: Dictionary = (L[0] as Dictionary).duplicate(); f["n"] = s.name_; return f
	return {"t": "college", "n": s.name_, "p": [global_position.x, global_position.y, global_position.z], "yaw": rotation.y}
func _snack() -> void:
	if main.life.pay(18, "College canteen"): GameState.hunger = maxf(0.0, GameState.hunger - 0.18); GameState.energy = minf(1.0, GameState.energy + 0.06); main.life._do("drink", 2.6, func(): GameState.toast.emit("Canteen", ["The samosa is hotter than the exam.", "Anna says: pay tomorrow is not a currency."][randi() % 2]), Vector3.INF, INF, "Tea")
func board() -> void:
	var B := book(); var D := GameState.day; var o := []
	if int(B.get("cards", -1)) != D: o.append(["Five lost ID cards (%d found)" % found, func(): main.life.close(); GameState.toast.emit("Lost ID cards", "They glow blue: look on the wall, under the arches and by the gate.")])
	if int(B.get("walk", -1)) != D: o.append(["Photo walk for the magazine (%d of 4)" % shots.size(), func(): main.life.close(); GameState.toast.emit("Photo walk", "Four places: the gate, the great tree, the clock, the arcade.")])
	if int(B.get("ride", -1)) != D and ride.is_empty(): o.append(["Hall tickets: a scooter against the clock", start_ride])
	if int(B.get("roll", -1)) != D: o.append(["Answer the roll call for Karthi", roll])
	if int(B.get("vote", -1)) < 0 or int(B.get("vote", -1)) < D: o.append(["Student election: vote", vote])
	var t := "Timetable, a lost umbrella, a poem nobody signed."; if B.has("won") and int(B.get("vote", -1)) < D: t = "The %s party won by %d votes. %s" % [PARTY[int(B.won)][0], int(B.by), "You voted for them." if int(B.won) == int(B.get("for", -1)) else "Next year again."]
	o.append(["Good bye", main.life.close]); main.life.ask("Notice board", t, o)
func vote() -> void: main.life.ask("Returning officer, third year maths", "One student, one vote, no biryani before the box is closed.", PARTY.map(func(q): return [q[0] + ": \"" + q[2] + "\"", _voted.bind(PARTY.find(q))]))
func _voted(k: int) -> void:
	var B := book(); var r := RandomNumberGenerator.new(); r.seed = hash([World.P.id, GameState.day]); B["vote"] = GameState.day; B["for"] = k; B["won"] = r.randi() % 3; B["by"] = r.randi_range(1, 214); main.life.close(); GameState.count("campus_vote"); GameState.toast.emit("Ink on your finger", "The result hangs on the notice board tomorrow.")
func _lost() -> void:
	if int(book().get("cards", -1)) == GameState.day: return
	var zb := Zb + 8.4; var at := [Vector3(1.2, 0.62, yard.x + 2.5), Vector3(-X + 2.6, 0.0, zb + 1.9), Vector3(3.0, 0.0, Zf - 1.4), Vector3(X * 0.45, 0.33, zb - 1.0), Vector3(-X + 1.0, 0.0, Zf - 7.6)]
	for i in 5:
		var p: Vector3 = at[i]; p.y += _y(p.x, p.z) + 0.06; if i == 3: p.y = maxf(p.y, _top(p) + 0.06)
		var n := Node3D.new(); add_child(n); n.position = p; var m := MeshInstance3D.new(); var b := MeshBuilder.new(); b.box("paint", Vector3(0, 0.0, 0), Vector3(0.11, 0.012, 0.16), Color(0.94, 0.95, 0.97), "fblrt"); b.box("paint", Vector3(0, 0.008, -0.05), Vector3(0.11, 0.004, 0.04), Color(0.10, 0.34, 0.72), "t"); m.mesh = b.commit(); m.rotation = Vector3(0.25, i * 1.3, 0); n.add_child(m)
		var g := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.9, 0.9); g.mesh = q; var t := GradientTexture2D.new(); t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(0.5, 0.0); t.gradient = Gradient.new(); t.gradient.set_color(0, Color(0.35, 0.70, 1.0, 0.75)); t.gradient.set_color(1, Color(0.2, 0.5, 1.0, 0.0)); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.albedo_texture = t; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; q.material = mt; g.position.y = 0.12; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(g)
		var sp := _spot(p, "Pick up %s's ID card" % WHO[i], _card.bind(i)); cards.append([n, sp, false])
func _top(p: Vector3) -> float: var q: Vector3 = global_transform * p; var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q + Vector3.UP * 3, q + Vector3.DOWN * 3, 1)) if is_inside_tree() else {}; return (to_local(r.position).y if r.size() > 0 else p.y)
func _card(i: int) -> void:
	if cards[i][2]: return
	cards[i][2] = true; cards[i][0].hide(); cards[i][1].label = ""; cards[i][1].hide(); found += 1; Sfx.play("coin", -6); main.life._do("grab", 0.6, func(): pass, Vector3.INF, INF, "ID card")
	if found < 5: GameState.toast.emit("%s's ID card" % WHO[i], "%d of 5. The photo looks like a passport of a tired owl." % found); return
	book()["cards"] = GameState.day; GameState.coins += 500; GameState.skill += 1; GameState.count("campus_cards"); GameState.toast.emit("All five cards are back", "Five students can enter again, and you can study one level better.")
func _photo() -> void:
	var zb := Zb + 8.4; for q in [["gate", Vector3(0, 0, Zf + 3.2)], ["tree", Vector3(-3.9, 0, yard.x + 1.6)], ["clock", Vector3(-1.2, 0, zb + 5.4)], ["arcade", Vector3(X * 0.5, 0, zb + 1.8)]]: var p: Vector3 = q[1]; p.y = _y(p.x, p.z); _spot(p, "Photo: the " + q[0], _shoot.bind(q[0]))
func _shoot(k: String) -> void:
	main.life._do("selfie", 2.0, func():
		shots[k] = true; Seen.add("place", s.name_)
		if shots.size() < 4 or int(book().get("walk", -1)) == GameState.day: GameState.toast.emit("Click", "%d of 4 for the magazine." % mini(4, shots.size())); return
		book()["walk"] = GameState.day; GameState.coins += 300; GameState.count("campus_walk"); GameState.toast.emit("Cover picture!", "The college magazine pays ₹300 and prints your name almost right."), Vector3.INF, INF, "A photo")
## Karthi sleeps. His number is called once, among others that sound like it.
func roll() -> void:
	var n: int = [47, 63, 28, 56][randi() % 4]; var L := [n / 10 * 10 + 1, n % 10 * 10 + n / 10, n - 10, n + 1]; L.shuffle(); L.insert(1 + randi() % 4, n); call_ = {"n": n, "list": L, "i": 0, "bad": 0}
	main.life.ask("Karthi, asleep on the desk", "Number %d... say present... only for %d... zzz..." % [n, n], [["Sit down in the last row", _next]])
func _next() -> void:
	if call_.is_empty(): return
	if int(call_.i) >= (call_.list as Array).size(): _rolled(); return
	main.life.ask("Professor Mythili", "Roll number %d?" % int(call_.list[call_.i]), [["\"Present, ma'am!\"", _answer.bind(true)], ["Say nothing", _answer.bind(false)]])
func _answer(yes: bool) -> void:
	var right: bool = yes == (int(call_.list[call_.i]) == int(call_.n)); call_.i += 1
	if not right: call_ = {}; book()["roll"] = GameState.day; main.life.ask("Professor Mythili", "Interesting. Number %s has grown since yesterday. Both of you, outside." % "that", [["Go quickly", main.life.close]]); GameState.count("campus_caught"); return
	_next()
func _rolled() -> void: call_ = {}; book()["roll"] = GameState.day; GameState.coins += 200; GameState.count("campus_roll"); main.life.ask("Karthi, awake now", "You are a legend. Here, ₹200 and half a samosa. Next week I answer for you.", [["Sleep well", main.life.close]])

## The printer has the hall tickets, the exam begins soon: there and back on the college scooter.
var ride := {}                        # {to, back, t, full, v}
func start_ride() -> void:
	main.life.close(); var me := gate; var L: Array = []; for k in ["books", "library", "bank", "grocery", "food", "clothes", "pharmacy", "hospital"]: for f in main.life.facilities(k): var d := Life.front(f).distance_to(me); if d > 180.0 and d < 900.0: L.append([absf(d - 400.0), f])
	L.sort_custom(func(a, b): return a[0] < b[0]); if L.is_empty(): GameState.toast.emit("Hall tickets", "The printer is too far away today."); return
	var f: Dictionary = L[0][1]; var to := Life.front(f, 2.0); var far := 0.0; var w := World.P.route(me, to); for i in range(1, w.size()): far += w[i - 1].distance_to(w[i])
	var n := World.P.nearest(me, 9, 2); var q: Array = World.P.along(n[0], n[1]); var p: Vector3 = q[0] - (q[1] as Vector3).cross(Vector3.UP) * (World.P.ewidth(n[0]) / 2 - 0.9); p.y = World.ground(p) + 0.1; var v := Vehicle.make("scooter", Transform3D(Basis(Vector3.UP, atan2(q[1].x, q[1].z)), p), Color(0.86, 0.20, 0.14)); v.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(v); main.vehicles.append(v)
	var full := clampf(maxf(far, L[0][0]) * 2.0 / 8.5 + 45.0, 70.0, 300.0); ride = {"to": to, "back": p, "t": full, "full": full, "v": v, "n": Life.title(f), "got": false}; main.nav.go(to, Life.title(f)); GameState.toast.emit("Hall tickets", "The red scooter stands at the gate. %s and back in %d seconds!" % [Life.title(f), int(full)])
func _ride(dt: float) -> void:
	ride.t -= dt; var p: Vector3 = main.player.global_position; var goal: Vector3 = ride.back if ride.got else ride.to
	if main.life.room == null and Vector2(p.x - goal.x, p.z - goal.z).length() < 7.0:
		if not ride.got: ride.got = true; Sfx.play("coin", -6); main.nav.go(ride.back, s.name_); GameState.toast.emit("240 hall tickets, still warm", "Back to the gate! %d seconds." % int(ride.t)); return
		var left: float = ride.t; _ride_end(); book()["ride"] = GameState.day; GameState.coins += 400 + int(left) * 4; GameState.count("campus_ride"); GameState.toast.emit("In time!", "The exam can begin. Nobody is happy, but you get ₹%d." % (400 + int(left) * 4)); return
	if ride.t <= 0.0: _ride_end(); book()["ride"] = GameState.day; GameState.toast.emit("Too late", "The exam is moved to next week. Some students call you a hero."); return
	if Engine.get_process_frames() % 20 == 0: main.hud.say_prompt("%s    %d s" % ["Back to the gate" if ride.got else String(ride.n), ceili(ride.t)])
func _ride_end() -> void: ride = {}; main.nav.stop(); main.hud.say_prompt("")

# --- the march -------------------------------------------------------------------------------------------------
func _start_march() -> void:
	var k := GameState.day % 3; var q: Array = PARTY[k]; _jeep = AnimatableBody3D.new(); _jeep.sync_to_physics = false; _jeep.collision_layer = 16; _jeep.collision_mask = 0; add_child(_jeep); _jeep.add_child(Vehicle.model("jeep", q[1])); var z: Vector3 = Vehicle.SPECS.jeep.size; _solid(_jeep, Transform3D(), Vector3(0, z.y / 2, 0), z); var dr := TrafficCar.driver("jeep", 11); if dr: _jeep.add_child(dr)
	var b := MeshBuilder.new(); for sx in [-0.7, 0.7]: b.box("metal", Vector3(sx, 2.0, -1.5), Vector3(0.03, 2.2, 0.03), Color(0.8, 0.8, 0.8), "fblr"); b.quad("cloth", Vector3(sx, 2.5, -1.5), Vector3(sx, 2.5, -2.4), Vector3(sx, 3.1, -2.4), Vector3(sx, 3.1, -1.5), q[1]); b.quad("cloth", Vector3(sx, 2.5, -2.4), Vector3(sx, 2.5, -1.5), Vector3(sx, 3.1, -1.5), Vector3(sx, 3.1, -2.4), q[1])
	b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 1.42, 1.2)); b.lathe("metal", Vector3.ZERO, [Vector2(0.06, 0), Vector2(0.09, 0.15), Vector2(0.24, 0.42), Vector2(0.20, 0.42), Vector2(0.05, 0.16)], 14, Color(0.82, 0.82, 0.84)); b.xf = Transform3D(); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 120; _jeep.add_child(m)
	for i in 9: var r := CharacterRig.make(["man_tee", "woman_tee", "man_shirt", "woman_kurta"][i % 4], People.wear(["man_tee", "woman_tee", "man_shirt", "woman_kurta"][i % 4], 4100 + i * 13 + GameState.day, 20)); add_child(r); r.set_meta("loose", false); r.until(95.0); _march.append([r, ["clap", "wave", "shout", ""][i % 4], i])
	_bub = Bubble.on(_jeep, 2.9); _walk(0.0)
func _ring(t: float) -> Array:      # the way round the tree: [place, direction]
	var a := minf(X * 0.60, 15.0); var c := maxf(5.0, yard.y * 0.78); var p := Vector3(sin(t) * a, 0, yard.x + cos(t) * c); var d := Vector3(cos(t) * a, 0, -sin(t) * c); return [p, d.normalized(), d.length()]
func _walk(dt: float) -> void:
	var q := _ring(_loop); var me: Vector3 = to_local(main.player.global_position); var ahead: Vector3 = me - q[0]; ahead.y = 0; _stop = 1.0 if ahead.length() < 4.6 and ahead.normalized().dot(q[1]) > 0.35 else maxf(0.0, _stop - dt); var v := 0.0 if _stop > 0.0 else 0.95; _loop += v * dt / float(q[2])
	q = _ring(_loop); _jeep.position = Vector3(q[0].x, _y(q[0].x, q[0].z) + 0.05, q[0].z); _jeep.rotation.y = atan2(q[1].x, q[1].z)
	for w in _march:
		var i: int = w[2]; var s_ := 3.2 + (i / 3) * 1.25; var at := _ring(_loop - s_ / float(q[2])); var p: Vector3 = at[0] + (at[1] as Vector3).cross(Vector3.UP) * ((i % 3) - 1) * 0.85; var r: CharacterRig = w[0]; r.position = Vector3(p.x, _y(p.x, p.z) + 0.05, p.z); r.rotation.y = atan2(at[1].x, at[1].z); r.speed = v; r.act = w[1]; if dt > 0.0: r.animate(dt)
func _process(dt: float) -> void:
	if ride.size() > 0: _ride(dt)
	if not is_instance_valid(_jeep): return
	var d: float = main.player.global_position.distance_to(global_position); var on: bool = not DayNight.dark() and d < 130.0; _jeep.visible = on; for w in _march: w[0].visible = on
	if not on: return
	_walk(dt); _say -= dt; if _say <= 0.0 and d < 60.0: _say = randf_range(6.0, 10.0); var q: Array = PARTY[GameState.day % 3]; var t: String = [q[2], "Vote for %s!" % q[0], "Who fixed the fan? %s!" % q[0], "%s, %s, %s!" % [q[0], q[0], q[0]]][randi() % 4]; _bub.put(t, 3.0); if d < 32.0: Voice.say(t, 210 + GameState.day % 3, false, 1.0, true)
