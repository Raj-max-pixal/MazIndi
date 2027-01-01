class_name TempleTank extends Node3D
## The temple tank of a southern town: a square pond with steps on all sides, a small stone pavilion in the water, a gate tower at each end,
## a long painted hall with coloured pillars, a great stone bull under its own roof, and at night hundreds of oil lamps, drums and men who swing fire.
## All of it is invented; no real temple is copied. The floor lies higher than the ground, so that the pond needs no hole in the map.
const R := 23.0                      # radius of the land it needs
const E := 16.0                      # half the stone floor
const PX := -1.0                     # middle of the pond
const PW := Vector2(8.6, 8.8)        # half of the pond at the upper edge
const STEP := Vector2(0.42, 0.20)
const N := 6
const WATER := -0.52
const RAISE := 1.45                  # floor over the highest ground
const HUES := [Color(0.82, 0.13, 0.10), Color(0.96, 0.70, 0.10), Color(0.06, 0.42, 0.52), Color(0.12, 0.48, 0.24)]
var main: Node
var s: Fair.Site
var down := 1.5                      # steps before the front gate
var stats := {"lamps": 0, "fire": 0, "touch": 0}
var boats: Array = []                # [node, drift]
var night_folk: Array = []
var day_folk: Array = []
var sticks: Array = []               # [person or null, node that turns, speed]
var _flames: Node3D
var _lights: Array[OmniLight3D] = []
var _drum := AudioStreamPlayer3D.new()
var _was := -1
var _mine: Node3D = null             # the stick in your own hands
var _mt := 0.0
static func here(m: Node) -> TempleTank: var q: Fair.Site = m.fair.site("kulam"); return q.get_node_or_null("tank") if q else null
static func place(F: Fair) -> void:
	var H: Dictionary = World.P.head; if not H.kind in ["city", "town"] or TempleKit.style_of(H.get("state", "")) == "north" or F.site("kulam"): return
	var t0 := Time.get_ticks_msec(); var dice: int = F._r.state; F._r.seed = hash(World.P.id) + 2266; var at := Vector3.INF; var bd := INF; var home: Vector3 = F.main.spawn_point()      # of several pieces of land the one near a street and not far out
	for q in [[90.0, 500.0, 0.06], [90.0, 700.0, 0.06], [90.0, 900.0, 0.07], [90.0, 900.0, 0.07], [90.0, 1200.0, 0.08], [90.0, 1800.0, 0.08], [90.0, 1800.0, 0.09], [90.0, 2400.0, 0.10], [90.0, 2600.0, 0.11, 1]]:
		if at != Vector3.INF and q[1] > 1000.0: break
		var p: Vector3 = F.free_land(R, q[0], q[1], q[2], q.size() > 3); if p == Vector3.INF: continue
		var d: float = World.P.nearest(p, 8, 3)[2] + p.distance_to(home) * 0.03; if d < bd: bd = d; at = p
	for i in 6:      # a crowded old town: further out, with other dice each time
		if at != Vector3.INF: break
		F._r.seed = hash(World.P.id) + 2266 + i * 31; for q in [[90.0, 900.0, 0.06], [90.0, 1800.0, 0.08], [90.0, 3000.0, 0.11]]: if at == Vector3.INF: at = F.free_land(R, q[0], q[1], q[2])
	F._r.state = dice; if OS.is_debug_build(): print("tank land: ", World.P.id, " ", Time.get_ticks_msec() - t0, " ms")
	if at == Vector3.INF: return
	var t := Fair.Site.new(); t.kind = "kulam"; t.r = R; t.fair = F; t.position = at; t.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(t); F.sites.append(t); F._level(t); var k := TempleTank.new(); k.main = F.main; k.s = t; k.name = "tank"; t.add_child(k); k._build()
func at(x: float, y: float, z: float) -> Vector3: return global_transform * Vector3(x, y, z)
func _build() -> void:
	Watchdog.mark("temple tank"); var P := World.P; var o := s.position; var e := P.nearest(o, 8, 3); if e[0] >= 0: var q: Vector3 = P.along(e[0], e[1])[0]; rotation.y = atan2(q.x - o.x, q.z - o.z)
	var B := Basis(Vector3.UP, rotation.y); var g := func(x: float, z: float) -> float: var v := B * Vector3(x, 0, z); return P.height(o.x + v.x, o.z + v.z) - o.y
	var hi := -INF; var lo := INF; for x in range(-16, 17, 4): for z in range(-16, 17, 4): hi = maxf(hi, g.call(x, z)); lo = minf(lo, g.call(x, z))
	position.y = hi + RAISE; s.name_ = "The temple tank"; var S := Tales.body(self, 17); var b := MeshBuilder.new(); var st := Color(0.74, 0.68, 0.60); var deep := maxf(3.6, hi - lo + RAISE + 1.0)      # the walls reach the lowest ground round it
	# --- the floor round the pond, the pond, and the wall in the red and white of the south
	var x0 := PX - PW.x; var x1 := PX + PW.x; var zz := PW.y
	for q in [[-E, x0, -E, E], [x1, E, -E, E], [x0, x1, -E, -zz], [x0, x1, zz, E]]:
		var c := Vector3((q[0] + q[1]) / 2, -deep / 2, (q[2] + q[3]) / 2); var z := Vector3(q[1] - q[0], deep, q[3] - q[2]); Tales.solid(S, c, z); var nx := maxi(1, int(z.x / 1.6)); var nz := maxi(1, int(z.z / 1.6))
		for i in nx: for j in nz: var a := Vector3(lerpf(q[0], q[1], float(i) / nx), 0, lerpf(q[2], q[3], float(j + 1) / nz)); var d := Vector3(z.x / nx, 0, -z.z / nz); b.quad("templestone", a, a + Vector3(d.x, 0, 0), a + d, a + Vector3(0, 0, d.z), st.lightened(0.10 * (absi(hash([i, j, q[0]])) % 10) / 10.0))
	for i in N:
		var a := i * STEP.x; var y := -i * STEP.y; var w := PW - Vector2.ONE * a; var v := w - Vector2.ONE * STEP.x; var yy := y - STEP.y; var c := st.darkened(0.05 * (i % 2)) if yy > WATER - 0.05 else Color(0.34, 0.38, 0.27); var red := Color(0.72, 0.22, 0.16).lerp(st, 0.35) if i % 2 == 0 and yy > WATER - 0.05 else c * 0.86
		for k in 4:
			var X := b.xf; b.xf = Transform3D(Basis(Vector3.UP, k * PI / 2), Vector3(PX, 0, 0)); var hw: float = w.x if k % 2 == 0 else w.y; var hd: float = w.y if k % 2 == 0 else w.x; var iw: float = v.x if k % 2 == 0 else v.y; var id: float = v.y if k % 2 == 0 else v.x
			b.quad("sandstone", Vector3(-hw, yy, -hd), Vector3(hw, yy, -hd), Vector3(hw, y, -hd), Vector3(-hw, y, -hd), red); b.quad("sandstone", Vector3(-iw, yy, -id), Vector3(iw, yy, -id), Vector3(hw, yy, -hd), Vector3(-hw, yy, -hd), c); b.xf = X
	var bw := PW - Vector2.ONE * STEP.x * N; var by := -STEP.y * N; b.quad("sandstone", Vector3(PX - bw.x, by, bw.y), Vector3(PX + bw.x, by, bw.y), Vector3(PX + bw.x, by, -bw.y), Vector3(PX - bw.x, by, -bw.y), Color(0.20, 0.26, 0.18)); Tales.solid(S, Vector3(PX, by - 1.0, 0), Vector3(bw.x * 2 + 0.6, 2.0, bw.y * 2 + 0.6))
	for k in [-1.0, 1.0]: RiverSteps._ramp(S, Vector3(PX + k * PW.x, 0, 0), Vector3(PX + k * bw.x, by, 0), PW.y * 2); RiverSteps._ramp(S, Vector3(PX, 0, k * PW.y), Vector3(PX, by, k * bw.y), PW.x * 2)
	var wb := MeshBuilder.new(); var ww := PW - Vector2.ONE * STEP.x * (absf(WATER) / STEP.y); wb.quad("pool", Vector3(PX - ww.x, WATER, ww.y), Vector3(PX + ww.x, WATER, ww.y), Vector3(PX + ww.x, WATER, -ww.y), Vector3(PX - ww.x, WATER, -ww.y), Color(0.10, 0.34, 0.26)); wb.quad("pane", Vector3(PX - ww.x, WATER - 0.05, ww.y), Vector3(PX + ww.x, WATER - 0.05, ww.y), Vector3(PX + ww.x, WATER - 0.05, -ww.y), Vector3(PX - ww.x, WATER - 0.05, -ww.y), Color(0.07, 0.22, 0.13, 0.80)); var wm := Tales.mesh(self, wb, 420.0); wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 4:
		var X := b.xf; b.xf = Transform3D(Basis(Vector3.UP, k * PI / 2), Vector3.ZERO); var n := 40
		for i in n:
			var x := -E + (i + 0.5) * E * 2 / n; var mid := k % 2 == 0 and absf(x) < 4.3; var h0 := 0.95 if not mid else -0.02; b.box("plaster", Vector3(x, (h0 - deep) / 2, E), Vector3(E * 2 / n, h0 + deep, 0.34), Color(0.72, 0.16, 0.12) if i % 2 else Color(0.95, 0.92, 0.86), "fb" if not mid else "f", true)
		for sd in ([0.0] if k % 2 else [-1.0, 1.0]): var l := E * 2 + 0.34 if k % 2 else E - 4.3; var cx: float = sd * (4.3 + l / 2); b.box("templestone", Vector3(cx, 1.02, E), Vector3(l, 0.14, 0.50), st.lightened(0.15), "fblrtd"); var T := Transform3D(b.xf.basis, b.xf * Vector3(cx, 0.5, E)); Tales.solid(S, T.origin, Vector3(l, 1.1, 0.34), T.basis)
		b.xf = X
	# --- steps before both gates
	for k in [1.0, -1.0]:
		var n := 0; var z := E + 0.17; var y := 0.0
		while n < 60 and y > g.call(0.0, k * (z + 0.3)) - position.y + 0.02: y -= 0.17; n += 1; b.box("templestone", Vector3(0, y - 1.1, k * (z + 0.17)), Vector3(6.4, 2.2, 0.34), st.lightened(0.12 if n % 2 else 0.05), "fblrt"); z += 0.34
		if k > 0: down = z - E
		if n > 0: RiverSteps._ramp(S, Vector3(0, 0, k * (E + 0.10)), Vector3(0, y, k * z), 6.4)
		for sd in [-1.0, 1.0]: b.box("templestone", Vector3(sd * 3.45, y / 2 - 0.75, k * (E + 0.17 + (z - E) / 2)), Vector3(0.5, -y + 1.5, z - E), st, "fblrt")
	# --- the small pavilion in the water
	var kit := _kit(5); var kb := kit.b; kb.box("templestone", Vector3(PX, by / 2 + 0.05, 0), Vector3(3.6, -by + 0.10, 3.6), st, "fblrt"); Tales.solid(S, Vector3(PX, by / 2 + 0.05, 0), Vector3(3.6, -by + 0.10, 3.6))
	for x in [-1.25, 1.25]: for z in [-1.25, 1.25]: kb.lathe("templestone", Vector3(PX + x, 0.1, z), [Vector2(0.26, 0), Vector2(0.26, 0.28), Vector2(0.16, 0.38), Vector2(0.15, 1.9), Vector2(0.24, 2.1), Vector2(0.30, 2.4), Vector2(0.30, 2.5)], 10, Color(0.88, 0.82, 0.72)); Tales.solid(S, Vector3(PX + x, 1.3, z), Vector3(0.34, 2.5, 0.34))
	kb.box("plaster", Vector3(PX, 2.72, 0), Vector3(3.9, 0.24, 3.9), HUES[1], "fblrtd"); kb.box("plaster", Vector3(PX, 2.92, 0), Vector3(3.4, 0.18, 3.4), Color(0.95, 0.90, 0.80), "fblrt")
	for i in 4:
		var w := 2.9 - i * 0.58; var y := 3.01 + i * 0.66; kb.box("plaster", Vector3(PX, y + 0.25, 0), Vector3(w, 0.50, w), HUES[[0, 2, 0, 3][i]], "fblr"); kb.box("plaster", Vector3(PX, y + 0.58, 0), Vector3(w + 0.18, 0.15, w + 0.18), HUES[[1, 0, 1, 1][i]], "fblrtd")
		for k in 4: for j in 4 - i: var v := Basis(Vector3.UP, k * PI / 2) * Vector3((j - (3 - i) / 2.0) * 0.66, 0, w / 2 + 0.10); kit.fig(Vector3(PX + v.x, y, v.z), 0.50, k * PI / 2)
	kit._pot(kb, Vector3(PX, 5.64, 0), 1.5); _emit(self, kit)
	# --- the gate towers, each with its face to the outside
	for k in [0, 1]:
		var h := Node3D.new(); h.rotation.y = k * PI; add_child(h); var t := _kit(11 + k); t.gate(E - 2.3); _emit(h, t); for q in t.solids: var T := Transform3D(h.basis, h.basis * (q[0] as Vector3)); Tales.solid(S, T.origin, q[1], T.basis)
	_hall(S); _bull(S); _lamps(b); Tales.mesh(self, b, 460.0); _people()
	OwnPlaces.text(self, {"Tamil Nadu": "தெப்பக்குளம்", "Kerala": "അമ്പലക്കുളം", "Karnataka": "ಕಲ್ಯಾಣಿ"}.get(World.P.head.get("state", ""), "TEMPLE TANK"), Vector3(0, 4.62, E + 0.22), 2.5, 0.52, Color(1.0, 0.86, 0.40))
	for q in [Vector3(PX, 0, PW.y - 1.2), Vector3(PX, 0, -PW.y + 1.2), Vector3(x1 - 1.2, 0, 3.0), Vector3(x0 + 1.2, 0, 3.0)]: Tales.use(self, q + Vector3(0, -0.45, 0), "Set a lamp on the water  ·  ₹5", lamp.bind(q))
	Tales.use(self, Vector3(-9.95, 0.1, 0), "Whisper a wish into the ear of the bull", whisper); Tales.use(self, Vector3(-9.2, 0.1, 12.6), "Swing the fire stick", swing)
func _kit(n: int) -> TempleKit: var k := TempleKit.new(); k.style = TempleKit.style_of(World.P.head.state); k.r.seed = hash(World.P.id) + n; k.pal = [[HUES[2], HUES[1], HUES[0], Color(0.94, 0.90, 0.80)], [HUES[0], HUES[1], HUES[2], Color(0.94, 0.90, 0.80)]][n % 2]; return k
func _emit(n: Node3D, k: TempleKit) -> void:
	Tales.mesh(n, k.b, 620.0); if not k.h.surfs.is_empty(): Tales.mesh(n, k.h, 120.0)
	var F_ := TempleKit.figures(); for v in 6: var L := k.figs.filter(func(w): return w[0] == v).map(func(w): return [w[1], w[2]]); if L.size() > 0: _multi(n, k.many(L, F_[v], true), 140.0)
	if k.flowers.size() > 0: _multi(n, k.many(k.flowers.map(func(w): return [Transform3D(Basis(Vector3.UP, w[0].x * 9.0).scaled(Vector3.ONE * w[1] * 0.62), w[0]), w[2]]), TempleKit.flower_mesh(), true), 60.0)
func _multi(n: Node3D, m: MultiMesh, far: float) -> void: var q := MultiMeshInstance3D.new(); q.multimesh = m; q.visibility_range_end = far; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(q)
## The long hall on the right side of the pond: coloured pillars, a painted ceiling, painted panels along the wall, open to the water.
func _hall(S: StaticBody3D) -> void:
	var k := _kit(3); var b := k.b; var xa := 9.9; var xb := 15.6; var L := 10.6; var H := 4.1; var m := (xa + xb) / 2; var w := xb - xa; var c := Color(0.82, 0.76, 0.66)
	b.box("templestone", Vector3(m, 0.12, 0), Vector3(w, 0.24, L * 2), c, "fblrt"); Tales.solid(S, Vector3(m, 0.0, 0), Vector3(w, 0.48, L * 2)); RiverSteps._ramp(S, Vector3(xa + 0.1, 0.24, 0), Vector3(xa - 0.45, 0.0, 0), L * 2); b.box("templestone", Vector3(xa - 0.2, 0.06, 0), Vector3(0.4, 0.12, L * 2), c.lightened(0.08), "fblrt")
	for i in 8:
		var z := lerpf(-L + 0.9, L - 0.9, i / 7.0)
		for x in [xa + 0.55, xb - 0.75]:
			var u: Color = HUES[i % 4]; var v: Color = HUES[(i + 1) % 4]; var W := Color(0.96, 0.93, 0.84); var p := Vector3(x, 0.24, z); b.box("plaster", p + Vector3(0, 0.26, 0), Vector3(0.66, 0.52, 0.66), v, "fblrt"); b.box("plaster", p + Vector3(0, 0.56, 0), Vector3(0.74, 0.10, 0.74), W, "fblrtd")
			for q in [[0.60, 1.00, 0.27, W], [1.00, 1.62, 0.25, u], [1.62, 1.74, 0.29, HUES[1]], [1.74, 2.36, 0.24, u], [2.36, 2.48, 0.28, W], [2.48, 2.90, 0.23, v]]: b.lathe("plaster", p + Vector3(0, q[0], 0), [Vector2(q[2], 0), Vector2(q[2] * 0.97, q[1] - q[0])], 14, q[3]); b.lathe("plaster", p + Vector3(0, q[1] - 0.012, 0), [Vector2(q[2] * 1.06, 0), Vector2(q[2] * 1.06, 0.024)], 14, q[3].darkened(0.25))
			b.lathe("plaster", p + Vector3(0, 2.90, 0), [Vector2(0.24, 0), Vector2(0.30, 0.14), Vector2(0.44, 0.34), Vector2(0.46, 0.42)], 14, HUES[1]); b.box("plaster", p + Vector3(0, 3.42, 0), Vector3(1.0, 0.22, 1.0), u, "fblrtd"); Tales.solid(S, p + Vector3(0, 1.9, 0), Vector3(0.58, 3.8, 0.58))
	for x in [xa + 0.55, xb - 0.75]: b.box("plaster", Vector3(x, H - 0.12, 0), Vector3(0.56, 0.30, L * 2), HUES[0], "fblrd"); for i in 42: b.box("plaster", Vector3(x - 0.29 if x < m else x - 0.29, H - 0.12, -L + (i + 0.5) * L / 21.0), Vector3(0.02, 0.16, 0.24), HUES[1], "l")
	for i in 7:      # the ceiling: fields with a flower in each
		var z := lerpf(-L + 0.9, L - 0.9, (i + 0.5) / 7.0); var d := (L * 2 - 1.8) / 14.0; var u: Color = HUES[(i + 2) % 4]; b.box("plaster", Vector3(m, H + 0.02, z), Vector3(w - 1.8, 0.03, d * 1.86), u.lerp(Color.WHITE, 0.18), "d"); b.box("plaster", Vector3(m, H + 0.035, z), Vector3(w - 1.4, 0.03, d * 2), HUES[1], "d")
		for q in [[1.10, 12, HUES[i % 4]], [0.80, 10, Color(0.97, 0.94, 0.86)], [0.48, 8, HUES[1]], [0.22, 6, HUES[0]]]: b.lathe("plaster", Vector3(m, H - 0.01 - 0.02 * (1.2 - q[0]), z), [Vector2(0, -0.01), Vector2(q[0], 0.0)], q[1], q[2], q[2].darkened(0.1))
	b.box("plaster", Vector3(m, H + 0.18, 0), Vector3(w + 0.9, 0.28, L * 2 + 0.9), Color(0.95, 0.91, 0.80), "fblrtd"); Tales.solid(S, Vector3(m, H + 0.18, 0), Vector3(w, 0.3, L * 2)); b.box("plaster", Vector3(xb - 0.12, H / 2, 0), Vector3(0.24, H, L * 2), Color(0.95, 0.88, 0.70), "fblr"); Tales.solid(S, Vector3(xb - 0.12, H / 2, 0), Vector3(0.24, H, L * 2))
	for i in 7:      # painted fields on the wall, each with a figure on a small step
		var z := lerpf(-L + 0.9, L - 0.9, (i + 0.5) / 7.0); b.box("plaster", Vector3(xb - 0.27, 1.95, z), Vector3(0.06, 2.3, 2.1), HUES[i % 4], "fblrtd"); b.box("plaster", Vector3(xb - 0.31, 1.95, z), Vector3(0.03, 2.06, 1.86), [Color(0.96, 0.84, 0.52), Color(0.70, 0.86, 0.84), Color(0.97, 0.90, 0.78)][i % 3], "fblrtd"); b.box("templestone", Vector3(xb - 0.5, 0.56, z), Vector3(0.6, 0.64, 1.3), c, "fblrt"); Tales.solid(S, Vector3(xb - 0.5, 0.7, z), Vector3(0.6, 1.0, 1.3)); k.fig(Vector3(xb - 0.5, 0.88, z), 1.45, -PI / 2, i % 6)
	for i in 15: var z := -L + (i + 0.5) * L * 2 / 15.0; b.box("plaster", Vector3(xa - 0.30, H + 0.62, z), Vector3(0.30, 0.60, 0.95), HUES[i % 4], "fblrt"); k.fig(Vector3(xa - 0.52, H + 0.34, z), 0.62, -PI / 2)
	for i in 7: var za := lerpf(-L + 0.9, L - 0.9, i / 7.0); var zb := lerpf(-L + 0.9, L - 0.9, (i + 1) / 7.0); k.swag(Vector3(xa + 0.22, 3.55, za), Vector3(xa + 0.22, 3.55, zb), 0.34, 26)
	_emit(self, k)
## The bull: three metres long, of dark polished stone, lying with its legs folded, a garland and a bell round the neck.
func _bull(S: StaticBody3D) -> void:
	var k := _kit(7); var b := k.b; var c := Vector3(-12.9, 0, 0); var K := Color(0.15, 0.145, 0.15); b.box("templestone", c + Vector3(0, 0.30, 0), Vector3(4.6, 0.60, 3.6), Color(0.78, 0.72, 0.62), "fblrt"); b.box("templestone", c + Vector3(0, 0.66, 0), Vector3(4.2, 0.12, 3.2), Color(0.70, 0.20, 0.14), "fblrt"); Tales.solid(S, c + Vector3(0, 0.36, 0), Vector3(4.6, 0.72, 3.6)); Tales.solid(S, c + Vector3(0, 1.5, 0), Vector3(3.2, 1.6, 1.7))
	var X := b.xf; b.xf = Transform3D(Basis(Vector3.UP, PI / 2).scaled(Vector3.ONE * 1.9), c + Vector3(-0.15, 0.72, 0)); var ball := func(p: Vector3, z: Vector3, n := 18) -> void: TempleKit._ball(b, p, z, K, n, "gloss")
	ball.call(Vector3(0, 0.34, -0.25), Vector3(0.36, 0.34, 0.62), 22); ball.call(Vector3(0, 0.40, 0.18), Vector3(0.33, 0.36, 0.34)); ball.call(Vector3(0, 0.74, 0.05), Vector3(0.14, 0.15, 0.20)); ball.call(Vector3(0, 0.70, 0.42), Vector3(0.18, 0.30, 0.20)); ball.call(Vector3(0, 0.92, 0.58), Vector3(0.16, 0.16, 0.18)); ball.call(Vector3(0, 0.84, 0.76), Vector3(0.11, 0.10, 0.15)); ball.call(Vector3(0, 0.82, 0.86), Vector3(0.10, 0.07, 0.06))
	for x in [-1.0, 1.0]:
		ball.call(Vector3(x * 0.30, 0.16, -0.48), Vector3(0.15, 0.17, 0.32)); ball.call(Vector3(x * 0.26, 0.08, 0.46), Vector3(0.10, 0.08, 0.28)); ball.call(Vector3(x * 0.25, 0.94, 0.50), Vector3(0.13, 0.05, 0.06), 10); TempleKit._limb(b, Vector3(x * 0.09, 1.02, 0.52), Vector3(x * 0.20, 1.20, 0.54), 0.045, 0.030, 9, K, "gloss"); TempleKit._limb(b, Vector3(x * 0.20, 1.20, 0.54), Vector3(x * 0.15, 1.36, 0.56), 0.030, 0.010, 9, K, "gloss"); TempleKit._ball(b, Vector3(x * 0.118, 0.96, 0.685), Vector3(0.022, 0.028, 0.02), Color(0.92, 0.88, 0.78), 8, "gloss"); TempleKit._ball(b, Vector3(x * 0.126, 0.96, 0.70), Vector3(0.012, 0.016, 0.014), Color(0.02, 0.02, 0.02), 6, "gloss")
	TempleKit._limb(b, Vector3(0.05, 0.40, -0.84), Vector3(0.26, 0.10, -0.80), 0.03, 0.02, 7, K, "gloss"); b.lathe("gold", Vector3(0, 0.50, 0.66), [Vector2(0.06, 0), Vector2(0.055, 0.05), Vector2(0.03, 0.09), Vector2(0, 0.10)], 10, Color.WHITE); for i in 20: var a := TAU * i / 20.0; b.box("gold", Vector3(cos(a) * 0.215, 0.60 - sin(a) * 0.05, 0.42 + sin(a) * 0.235), Vector3(0.045, 0.045, 0.045), Color.WHITE, "fblrtd")
	b.xf = X; for i in 34: var a := TAU * i / 34.0; k.flower(c + Vector3(-0.15 + 0.80 + sin(a) * 0.62, 0.72 + 1.28 - sin(a) * 0.34, cos(a) * 0.52), 0.085)
	for x in [-1.9, 1.9]: for z in [-1.45, 1.45]: b.lathe("templestone", c + Vector3(x, 0.72, z), [Vector2(0.24, 0), Vector2(0.24, 0.3), Vector2(0.16, 0.4), Vector2(0.15, 2.9), Vector2(0.24, 3.1), Vector2(0.32, 3.4), Vector2(0.32, 3.5)], 10, Color(0.86, 0.80, 0.70)); Tales.solid(S, c + Vector3(x, 2.4, z), Vector3(0.36, 3.5, 0.36))
	b.box("plaster", c + Vector3(0, 4.34, 0), Vector3(5.2, 0.26, 4.3), HUES[0], "fblrtd"); b.box("plaster", c + Vector3(0, 4.56, 0), Vector3(4.6, 0.20, 3.7), Color(0.95, 0.91, 0.80), "fblrt"); b.box("plaster", c + Vector3(0, 4.96, 0), Vector3(3.2, 0.62, 2.4), HUES[2], "fblr"); b.box("plaster", c + Vector3(0, 5.32, 0), Vector3(3.5, 0.16, 2.7), HUES[1], "fblrtd"); for x in [-0.9, 0.0, 0.9]: k._pot(b, c + Vector3(x, 5.38, 0), 0.9)
	for q in 4: for j in 3: var v := Basis(Vector3.UP, q * PI / 2) * Vector3((j - 1) * 0.85, 0, 1.32 if q % 2 == 0 else 1.72); k.fig(c + Vector3(v.x, 4.65, v.z), 0.60, q * PI / 2)
	k.swag(c + Vector3(1.95, 4.1, -1.3), c + Vector3(1.95, 4.1, 1.3), 0.40, 30); TempleKit.lamp(b, c + Vector3(2.1, 0.60, -1.1), 0.8); TempleKit.lamp(b, c + Vector3(2.1, 0.60, 1.1), 0.8); _emit(self, k)
## Clay lamps along the edge and on every second step; they burn when it is dark.
func _lamps(b: MeshBuilder) -> void:
	var f := MeshBuilder.new(); _flames = Node3D.new(); add_child(_flames)
	for r: Array in [[0.35, 0.0, 0.62], [-STEP.x * 1.5, -STEP.y * 2, 0.84]]:
		var w: Vector2 = PW + Vector2.ONE * float(r[0])
		for k in 4:
			var hw: float = w.x if k % 2 == 0 else w.y; var hd: float = w.y if k % 2 == 0 else w.x; var n := int(hw * 2 / float(r[2])); var B := Basis(Vector3.UP, k * PI / 2)
			for i in n: var p := Vector3(PX, r[1], 0) + B * Vector3(-hw + (i + 0.5) * hw * 2 / n, 0, hd); b.lathe("flat", p, [Vector2(0.03, 0), Vector2(0.055, 0.025), Vector2(0.045, 0.028)], 6, Color(0.55, 0.25, 0.13)); TempleKit.flame(f, p + Vector3(0, 0.02, 0), 1.0)
	for q in [Vector3(-5.2, 0, 11.2), Vector3(5.2, 0, 11.2), Vector3(-5.2, 0, -11.2), Vector3(5.2, 0, -11.2)]:      # four fire bowls on stone feet
		b.lathe("templestone", q, [Vector2(0.34, 0), Vector2(0.28, 0.2), Vector2(0.14, 0.35), Vector2(0.14, 0.75), Vector2(0.42, 1.02), Vector2(0.46, 1.10), Vector2(0.38, 1.04), Vector2(0, 0.98)], 14, Color(0.45, 0.42, 0.40)); var fire := _fire(0.34, 26); fire.position = q + Vector3(0, 1.08, 0); _flames.add_child(fire)
	Tales.mesh(_flames, f, 260.0)
	for q in [Vector3(PX, 1.6, 6.5), Vector3(PX, 1.6, -6.5), Vector3(-10.5, 2.2, 11.5), Vector3(12.0, 2.9, 0)]: var l := OmniLight3D.new(); l.position = q; l.light_color = Color(1.0, 0.62, 0.26); l.omni_range = 11.0; l.light_energy = 2.2; l.shadow_enabled = false; l.distance_fade_enabled = true; l.distance_fade_begin = 60.0; add_child(l); _lights.append(l)
static func _fire(size: float, n: int) -> CPUParticles3D:
	var box := Node3D.new(); var s := Tales.smoke(box, Vector3.ZERO, Color(1.0, 0.55, 0.14, 0.9), size, n, 1.5); box.remove_child(s); box.free(); s.lifetime = 0.55; s.local_coords = false; var c := Curve.new(); c.add_point(Vector2(0, 1.0)); c.add_point(Vector2(1, 0.15)); s.scale_amount_curve = c
	var g := Gradient.new(); g.set_color(0, Color(1.0, 0.88, 0.45, 0.95)); g.add_point(0.4, Color(1.0, 0.50, 0.10, 0.8)); g.set_color(g.get_point_count() - 1, Color(0.7, 0.12, 0.03, 0.0)); s.color_ramp = g; ((s.mesh as PrimitiveMesh).material as StandardMaterial3D).blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.visibility_range_end = 130.0; s.add_to_group("fire"); return s
static func stick() -> Node3D:
	var n := Node3D.new(); var b := MeshBuilder.new(); b.lathe("wood", Vector3(0, -0.85, 0), [Vector2(0.017, 0), Vector2(0.017, 1.7)], 7, Color(0.30, 0.18, 0.10)); for y in [-0.85, 0.85]: b.lathe("flat", Vector3(0, y - 0.07, 0), [Vector2(0, 0), Vector2(0.045, 0.02), Vector2(0.045, 0.12), Vector2(0, 0.14)], 8, Color(0.06, 0.05, 0.05))
	Tales.mesh(n, b, 60.0); for y in [-0.88, 0.88]: var f := _fire(0.24, 22); f.position.y = y; n.add_child(f)
	return n
func _people() -> void:
	var P: Player = main.player; var bare := {"bottom": Color(0.94, 0.90, 0.80), "top": Color(0.78, 0.22, 0.10)}; var y2 := -STEP.y * 3.0
	for q in [[Vector3(PX - 5.0, y2, PW.y - 1.05), PI, "man_veshti", "pray"], [Vector3(PX - 3.6, y2, PW.y - 1.05), PI + 0.3, "woman_sari", "splash"], [Vector3(PX + 4.6, y2, -PW.y + 1.05), 0.2, "woman_sari", "pray"], [Vector3(PX + 6.0, 0, -PW.y - 0.8), 0.0, "man_shirt", "film"], [Vector3(-10.0, 0, 1.2), -PI / 2, "woman_salwar", "pray"], [Vector3(11.9, 0.24, -5.2), -PI / 2, "woman_sari", "talk"], [Vector3(11.9, 0.24, 2.4), 0.6, "man_shirt", "look"], [Vector3(12.6, 0.24, 3.5), PI + 0.6, "woman_kurta", "talk"], [Vector3(4.6, 0, 10.2), 2.6, "man_veshti", "sweep"]]: day_folk.append(Tales.who(self, P, q[0], q[1], q[2], q[3]))
	for z in [-7.4, -6.3]: var w := Tales.who(self, P, Vector3(11.4, 0.24, z), -PI / 2, "man_veshti" if z < -7 else "woman_sari", "read" if z < -7 else "", {}, 1.0); w.drop = 0.42; w.rig.cross = 1.0; day_folk.append(w)
	# the night: two who swing fire, two with drums, and those who came to see it
	for q in [[Vector3(-12.3, 0, 12.3), 0.9, "man_veshti", "wave"], [Vector3(-9.6, 0, 9.9), 0.9, "man_veshti", "wave"], [Vector3(-14.4, 0, 9.8), 1.1, "man_veshti", "clap"], [Vector3(-14.6, 0, 13.6), 1.6, "man_veshti", "clap"]]: night_folk.append(Tales.who(self, P, q[0], q[1], q[2], q[3], bare))
	for i in 2: var k := stick(); k.position = Vector3(0.0, 1.28, 0.52); night_folk[i].add_child(k); sticks.append([night_folk[i], k, [7.5, -8.5][i]])
	for i in 2: var b := MeshBuilder.new(); b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0.30, 1.0, 0.30)); b.lathe("wood", Vector3.ZERO, [Vector2(0, 0), Vector2(0.15, 0.0), Vector2(0.20, 0.30), Vector2(0.15, 0.60), Vector2(0, 0.60)], 14, Color(0.50, 0.20, 0.10)); Tales.mesh(night_folk[2 + i], b, 50.0)
	var W := [[-7.2, 13.9, "woman_sari", "clap"], [-6.5, 13.0, "man_shirt", "film"], [-6.4, 12.0, "woman_salwar", "clap"], [-7.0, 10.6, "man_tee", "point"], [-10.6, 14.8, "woman_kurta", "clap"], [-9.4, 14.7, "man_veshti", "talk"], [-8.2, 14.5, "woman_sari", "pray"]]
	for q in W: night_folk.append(Tales.who(self, P, Vector3(q[0], 0, q[1]), atan2(-11.4 - q[0], 11.2 - q[1]), q[2], q[3]))
	s.call_ = "Round and round! Do not stand so near!|One lamp for every wish. Count your wishes first.|The bull listens. He never answers."; s.bub = Bubble.on(day_folk[8], 2.0)
	_drum.stream = Sfx.stream("procession"); _drum.position = Vector3(-14.0, 1.4, 11.6); _drum.max_distance = 90.0; _drum.volume_db = -4.0; add_child(_drum)
# --- what one can do ---------------------------------------------------------------------------------------------------
func _free() -> bool: return main.life.busy.is_empty() and main.player.vehicle == null and _mine == null
func lamp(p: Vector3) -> void:
	if not _free(): return
	if GameState.coins < 5: GameState.toast.emit("No money for a lamp", "Five rupees. The water takes no credit."); return
	GameState.coins -= 5; var c := Vector3(PX, 0, 0) - p; main.life._do("kneel", 1.8, func(): _float(p + c.normalized() * 2.6), Vector3.INF, rotation.y + atan2(c.x, c.z))
func _float(p: Vector3) -> void:
	var n := Node3D.new(); var b := MeshBuilder.new(); b.lathe("flat", Vector3.ZERO, [Vector2(0, 0.0), Vector2(0.13, 0.015), Vector2(0.19, 0.05), Vector2(0.17, 0.045), Vector2(0, 0.02)], 9, Color(0.16, 0.38, 0.12)); b.lathe("flat", Vector3(0, 0.02, 0), [Vector2(0.03, 0), Vector2(0.055, 0.03), Vector2(0, 0.03)], 7, Color(0.55, 0.25, 0.13)); TempleKit.flame(b, Vector3(0, 0.05, 0), 1.1); for i in 6: var a := i * TAU / 6; TempleKit._ball(b, Vector3(cos(a) * 0.10, 0.05, sin(a) * 0.10), Vector3(0.028, 0.02, 0.028), Color(1.0, 0.52, 0.04), 6)
	Tales.mesh(n, b, 120.0); n.position = Vector3(p.x, WATER + 0.01, p.z); add_child(n); var v := Vector3(PX, 0, 0) - n.position; v.y = 0; boats.append([n, v.normalized() * 0.16]); stats.lamps += 1; GameState.count("lamp")
	if boats.size() > 24: boats[0][0].queue_free(); boats.remove_at(0)
	GameState.toast.emit("Your lamp floats", ["For Amma.", "For the exam that is long over.", "For a friend.", "For rain, but not today.", "You did not say the wish aloud. Good."][stats.lamps % 5])
func whisper() -> void:
	if not _free(): return
	stats.touch += 1; main.life._do("pray", 2.2, func(): GameState.toast.emit("The bull listens", ["He heard it. He hears about forty a day.", "Warm stone, cold ear.", "An old woman says: now tell nobody."][stats.touch % 3]); GameState.count("bull"), Vector3.INF, rotation.y - PI / 2)
func swing() -> void:
	if not _free(): return
	if not DayNight.dark(): GameState.toast.emit("The fire men sleep", "They come when it is dark, after two."); return
	_mine = stick(); add_child(_mine); _mt = 5.0; main.player.play_act("wave", 5.0); Sfx.play("swing", -8, 0.7); GameState.toast.emit("Round and round", "Arms long. Hair back. Do not think about it.")
func _process(dt: float) -> void:
	if not s.visible: _drum.stop(); return
	var P: Player = main.player; var far := P.global_position.distance_to(global_position); var dark: bool = DayNight.dark(); var st := int(dark) + (2 if far < 75.0 else 0)
	if st != _was:
		_was = st; _flames.visible = dark; for l in _lights: l.visible = dark
		for q in day_folk: q.visible = far < 75.0 and not dark; q.set_process(q.visible)
		for q in night_folk: q.visible = far < 75.0 and dark; q.set_process(q.visible)
	var loud := dark and far < 90.0; if loud != _drum.playing: _drum.playing = loud
	if dark: for l in _lights: l.light_energy = 2.0 + 0.35 * sin(Time.get_ticks_msec() * 0.009 + l.position.z)
	if dark and far < 75.0: for q in sticks: q[1].rotation.z += dt * q[2]
	for q in boats: var n: Node3D = q[0]; var r := Vector3(n.position.x - PX, 0, n.position.z); if r.length() < 3.0: q[1] = Vector3(-r.z, 0, r.x).normalized() * 0.05 if r.length() > 0.1 else Vector3.ZERO
	for q in boats: q[0].position += q[1] * dt; q[0].position.y = WATER + 0.01 + 0.006 * sin(Time.get_ticks_msec() * 0.002 + q[0].position.x * 5.0)
	if _mine:
		_mt -= dt; var f := Vector3(sin(P.rig.global_rotation.y), 0, cos(P.rig.global_rotation.y)); _mine.global_position = P.rig.global_position + Vector3.UP * 1.28 + f * 0.52; _mine.global_rotation = Vector3(0, P.rig.global_rotation.y, _mine.global_rotation.z + dt * 8.0)
		if _mt <= 0.0 or P.vehicle: _mine.queue_free(); _mine = null; if _mt <= 0.0: stats.fire += 1; GameState.count("firestick"); Sfx.play("cheer", -8); GameState.toast.emit("They clap!", "Your eyebrows are still there. Mostly.")
