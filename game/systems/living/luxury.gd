class_name Luxury extends HouseKinds
## Three costly houses of today, drawn for this game: the Water House with a storey that hangs over the cars and a pool whose edge disappears,
## the Curve House with rounded white floors and hanging gardens, the Courtyard House of brick screens, teak and deep roofs round a tree.
## The ground floor is open: walk in, sit in the lounge, swim in the pool. Each of them can be bought.
const LUX := {"lux_water": ["The Water House", 16.8, 5200], "lux_curve": ["The Curve House", 16.8, 6100], "lux_court": ["The Courtyard House", 16.8, 4300]}
const TEAK := Color(0.46, 0.27, 0.14)
const STONE := Color(0.80, 0.74, 0.65)
const DARK := Color(0.09, 0.09, 0.10)
const WARM := Color(1.0, 0.76, 0.46)
var door := Vector3.ZERO              # where one stands to talk about the house
var pool := []                        # [middle, half size, level], in metres of this node
var lamps: Array = []
static func put(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island", "village"]: return
	var L := LUX.keys(); var o := absi(hash(World.P.id)) % 3; L = [L[o], L[(o + 1) % 3], L[(o + 2) % 3]]; if World.P.head.kind != "city": L = L.slice(0, 1)
	for k: String in L:
		if F.site(k): continue
		var dice := F._r.state; F._r.seed = hash(World.P.id + k) + 77; var at := Vector3.INF; for q in [[70.0, 900.0, 0.08], [70.0, 1900.0, 0.13], [70.0, 3000.0, 0.20]]: if at == Vector3.INF: at = F.free_land(LUX[k][1], q[0], q[1], q[2])
		F._r.state = dice; if at == Vector3.INF: continue
		var st := Fair.Site.new(); st.kind = k; st.r = LUX[k][1]; st.fair = F; st.name_ = LUX[k][0]; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var h := Luxury.new(); h.main = F.main; h.s = st; h.kind = k; h.name = k; st.add_child(h); h._build()
func _build() -> void:
	var P := World.P; var e := P.nearest(s.position, 9, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z); _body.collision_layer = 17; _body.collision_mask = 0; add_child(_body)
	var R := 12.0; _g = -INF; for x in [-R, -6.0, 0.0, 6.0, R]: for z in [-R, -6.0, 0.0, 6.0, R]: _g = maxf(_g, _y(x, z))
	_g += 0.10; b.xf = Transform3D(Basis(), Vector3(0, _g, 0)); _box("concrete", Vector3(0, -0.90, 0), Vector3(R * 2, 1.8, R * 2), Color(0.58, 0.56, 0.53)); var gy := _y(7.6, R + 0.9) - _g
	b.quad("concrete", Vector3(5.2, gy - 0.05, R + 1.8), Vector3(10.2, gy - 0.05, R + 1.8), Vector3(10.2, 0, R - 0.01), Vector3(5.2, 0, R - 0.01), Color(0.52, 0.50, 0.48)); var rs := CollisionShape3D.new(); var cv := ConvexPolygonShape3D.new(); var pts := PackedVector3Array(); for x in [5.2, 10.2]: pts.append_array([Vector3(x, _g + gy - 0.05, R + 1.8), Vector3(x, _g, R), Vector3(x, _g - 1.2, R)])
	cv.points = pts; rs.shape = cv; _body.add_child(rs)
	match kind:
		"lux_water": _water()
		"lux_curve": _curve()
		"lux_court": _court()
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 380; add_child(m)
	for ix in range(-17, 18): for iz in range(-17, 18): var q := s.position + Vector3(ix, 0, iz); var l := Basis(Vector3.UP, -rotation.y) * Vector3(ix, 0, iz); var hx := roundi((q.x + P.R) / P.G); var hz := roundi((q.z + P.R) / P.G); if maxf(absf(l.x), absf(l.z)) < R + 1.5 and hx >= 0 and hz >= 0 and hx < P.N and hz < P.N: P.hard[hz * P.N + hx] = 16
	var sp := Fair.Spot.new(); sp.label = s.name_ + " · ₹%s" % Store.money(main.dwell.price(deed())); sp.f = ask; sp.position = door + Vector3(0, _g, 0); add_child(sp); if pool.size() > 0: Sea.pools.append([global_transform, pool[0], pool[1], global_position.y + pool[2], self])
func deed() -> Dictionary: var w := to_global(door + Vector3(0, _g, 0)); return {"t": "home", "n": s.name_, "p": [w.x, w.y, w.z], "yaw": global_rotation.y, "c": 0, "rk": "villa", "guess": 1, "sale": true, "rent": LUX[kind][2]}
func ask() -> void:
	var L: Life = main.life; var f := deed(); if L.is_mine(f) or main.dwell.owns(f): L.ask(s.name_, "Your own front door. It still feels strange, doesn't it?", [["Go in to the private rooms", func(): L.close(); L.go_in(f)], ["Later", L.close]]); return
	var c: int = main.dwell.price(f); L.ask("Agent Roopa", "%s, drawn for somebody who changed their mind. The ground floor is open today: walk in, touch everything, try the pool. ₹%s, or ₹%s a week." % [s.name_, Store.money(c), Store.money(f.rent)], [["Buy it · ₹%s" % Store.money(c), L._take_home.bind(f, true, c)], ["Rent it · ₹%s" % Store.money(f.rent), L._take_home.bind(f, false, int(f.rent))], ["See the private rooms", func(): L.close(); L.go_in(f)], ["I only look", L.close]])
# --- words all three houses are made of --------------------------------------------------------------------------
func _glow(c: Vector3, z: Vector3) -> void: _deco("lampw", c, z, WARM)
func _light(p: Vector3, far_ := 9.0) -> void: var o := OmniLight3D.new(); o.light_color = Color(1.0, 0.80, 0.56); o.omni_range = far_; o.light_energy = 0.0; o.shadow_enabled = false; o.position = p + Vector3(0, _g, 0); o.distance_fade_enabled = true; o.distance_fade_begin = 70; o.distance_fade_length = 25; add_child(o); lamps.append(o)
var _tl := 0.0
func _process(dt: float) -> void:
	_tl -= dt; if _tl > 0: return
	_tl = 0.8; var on := smoothstep(0.30, 0.75, World.night) * float(not main.fair.cut); for l in lamps: l.light_energy = 2.1 * on; l.visible = on > 0.02
## A wall of glass from a to c with thin dark posts; gap: [from, to] in metres along it that stays open.
func _panes(a: Vector3, c: Vector3, h: float, gap := []) -> void:
	var d := c - a; var L := d.length(); var n := maxi(1, roundi(L / 1.9)); var ax := absf(d.x) > absf(d.z); d /= L
	for i in n:
		var t0 := L * i / n; var t1 := L * (i + 1) / n; var open: bool = gap.size() > 0 and (t0 + t1) / 2 > gap[0] and (t0 + t1) / 2 < gap[1]; var m := a + d * (t0 + t1) / 2 + Vector3.UP * h / 2; var w := t1 - t0; if open: continue
		_deco("pane", m, Vector3(w, h, 0.02) if ax else Vector3(0.02, h, w), Color(0.70, 0.84, 0.88, 0.16)); _wall_(m, Vector3(w, h, 0.10) if ax else Vector3(0.10, h, w))
	for i in n + 1: _deco("metal", a + d * (L * i / n) + Vector3.UP * h / 2, Vector3(0.06, h, 0.06), DARK)
	for y in [0.03, h - 0.03]: if y > 1 or gap.is_empty(): _deco("metal", a + d * L / 2 + Vector3.UP * y, Vector3(L, 0.06, 0.07) if ax else Vector3(0.07, 0.06, L), DARK)
func _slats(c: Vector3, w: float, h: float, turn := false, col := TEAK) -> void:      # upright teak bars, close to each other
	var n := int(w / 0.13); for i in n: var u := -w / 2 + (i + 0.5) * w / n; _deco("wood", c + (Vector3(0, 0, u) if turn else Vector3(u, 0, 0)), Vector3(0.09, h, 0.05) if turn else Vector3(0.05, h, 0.09), col.lightened(0.05 * (i % 3)))
## A basin: tiles, water, steps at its left end, and lights under water. top is the edge, the floor lies deep below it.
func _basin(x0: float, z0: float, x1: float, z1: float, top: float, glass := "") -> void:
	var T := Color(0.16, 0.50, 0.62); var F := 0.03; var c := Vector3((x0 + x1) / 2, 0, (z0 + z1) / 2); var w := x1 - x0; var d := z1 - z0; var lv := top - 0.10; b.box("tile", Vector3(c.x, F, c.z), Vector3(w, 0.05, d), Color(0.36, 0.72, 0.80), "t")
	for q in [[Vector3(x0, top / 2, c.z), Vector3(0.24, top, d + 0.24), "l"], [Vector3(x1, top / 2, c.z), Vector3(0.24, top, d + 0.24), "r"], [Vector3(c.x, top / 2, z0), Vector3(w + 0.24, top, 0.24), "b"], [Vector3(c.x, top / 2, z1), Vector3(w + 0.24, top, 0.24), "f"]]:
		if q[2] == glass: _deco("pane", q[0], q[1] * Vector3(1, 1, 0.3), Color(0.45, 0.80, 0.90, 0.34)); _wall_(q[0], q[1]); _deco("metal", q[0] + Vector3.UP * (top / 2 - 0.02), Vector3(w + 0.24, 0.03, 0.10), Color(0.75, 0.76, 0.78)); continue
		_box("tile", q[0], q[1], T)
	for i in 5: _deco("tile", Vector3(x0 + 0.30 + i * 0.36, (top - 0.22 * (i + 1)) / 2, c.z), Vector3(0.36, top - 0.22 * (i + 1), d - 0.24), T.lightened(0.25))
	var rp := CollisionShape3D.new(); var cv := ConvexPolygonShape3D.new(); cv.points = PackedVector3Array([Vector3(x0 + 0.1, _g + top, z0), Vector3(x0 + 0.1, _g + top, z1), Vector3(x0 + 0.1 + top / 0.61, _g, z0), Vector3(x0 + 0.1 + top / 0.61, _g, z1), Vector3(x0, _g, z0), Vector3(x0, _g, z1)]); rp.shape = cv; _body.add_child(rp)
	var wb := MeshBuilder.new(); wb.quad("swim", Vector3(x0 + 0.1, lv, z1 - 0.05), Vector3(x1 - 0.1, lv, z1 - 0.05), Vector3(x1 - 0.1, lv, z0 + 0.1), Vector3(x0 + 0.1, lv, z0 + 0.1), Color(0.26, 0.70, 0.80)); var m := MeshInstance3D.new(); m.mesh = wb.commit(); m.position.y = _g; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 260; add_child(m)
	for i in 3: _deco("lampw", Vector3(lerpf(x0 + 2.8, x1 - 0.8, i / 2.0), 0.55, z0 + 0.14), Vector3(0.16, 0.16, 0.03), Color(0.70, 0.95, 1.0))
	pool = [c, Vector2(w / 2, d / 2), _g + lv]
func _steps(x: float, z: float, w: float, top: float, dir: Vector3, n := 7) -> void:      # from the yard up to a floor; dir points down the stairs
	var run := 0.34; for i in n: var h := top * (n - i) / (n + 1.0); _deco("concrete", Vector3(x, h / 2, z) + dir * (run * (i + 0.5)), Vector3(w if dir.z != 0 else run, h, run if dir.z != 0 else w), Color(0.70, 0.67, 0.62)); if i % 2 == 0: _glow(Vector3(x, h - 0.05, z) + dir * (run * (i + 1) + 0.005), Vector3(w * 0.9 if dir.z != 0 else 0.01, 0.02, 0.01 if dir.z != 0 else w * 0.9))
	var L := run * (n + 1); var side := Vector3(w / 2, 0, 0) if dir.z != 0 else Vector3(0, 0, w / 2); var q := CollisionShape3D.new(); var cv := ConvexPolygonShape3D.new(); var o := Vector3(x, _g, z); cv.points = PackedVector3Array([o + side + Vector3.UP * top, o - side + Vector3.UP * top, o + side + dir * L, o - side + dir * L, o + side, o - side]); q.shape = cv; _body.add_child(q)
func _sofa(x: float, y: float, z: float, w: float, yaw: float, c: Color) -> void:
	var keep := b.xf; var t := Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z)); b.xf = keep * t; _deco("wood", Vector3(0, 0.07, 0), Vector3(w - 0.2, 0.10, 0.8), DARK); _deco("fabric", Vector3(0, 0.26, 0), Vector3(w, 0.28, 0.95), c); _deco("fabric", Vector3(0, 0.56, -0.38), Vector3(w, 0.42, 0.20), c.darkened(0.05)); for sd in [-1.0, 1.0]: _deco("fabric", Vector3(sd * (w / 2 - 0.09), 0.48, 0.02), Vector3(0.18, 0.28, 0.92), c.darkened(0.08))
	var n := int(w / 0.85); for i in n: _deco("fabric", Vector3(-w / 2 + 0.2 + (i + 0.5) * (w - 0.4) / n, 0.44, 0.06), Vector3((w - 0.44) / n, 0.14, 0.78), c.lightened(0.07)); _deco("cloth", Vector3(-w / 2 + 0.4 + i * (w - 0.8) / maxf(1, n - 1), 0.66, -0.20), Vector3(0.36, 0.34, 0.12), [Color(0.78, 0.50, 0.16), Color(0.12, 0.34, 0.36), Color(0.86, 0.82, 0.74)][i % 3])
	b.xf = keep; var q := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(w, 0.7, 0.95); q.shape = bx; q.transform = t * Transform3D(Basis(), Vector3(0, 0.35, 0)); q.position.y += _g; _body.add_child(q)
	var sp := Fair.Spot.new(); sp.label = "Sit in the lounge"; sp.position = t * Vector3(0, 0, 0.8) + Vector3(0, _g, 0); sp.f = _rest.bind(t * Transform3D(Basis(), Vector3(0, 0, 0.3))); add_child(sp)
func _rest(t: Transform3D) -> void:
	var w := global_transform * (Transform3D(Basis(), Vector3(0, _g, 0)) * t); var P: Player = main.player; var bk := P.global_position; main.life._do("", 4.0, func(): GameState.energy = minf(1.0, GameState.energy + 0.10); GameState.toast.emit(s.name_, ["So this is how a cloud sits.", "From here even the traffic looks expensive.", "The cushions cost more than your first bike."][randi() % 3]), Vector3.INF, INF, "You sit in the lounge"); main.life.busy.merge({"sit": 1.0, "at": w.origin, "yaw": w.basis.get_euler().y, "back": bk, "back_yaw": P.heading}, true)
func _lounge(y: float, x0: float, z0: float, x1: float, z1: float, h: float, c: Color) -> void:      # a furnished room: sofas, a low table, a screen, a kitchen bar, art, hanging lamps
	var mx := (x0 + x1) / 2; var mz := (z0 + z1) / 2; _deco("marble", Vector3(mx, y + 0.01, mz), Vector3(x1 - x0, 0.03, z1 - z0), Color(0.60, 0.57, 0.52)); var sx := x0 + 3.1; var sz := z0 + 2.4
	_deco("fabric", Vector3(sx, y + 0.03, sz), Vector3(4.4, 0.03, 3.4), Color(0.72, 0.66, 0.56)); _deco("fabric", Vector3(sx, y + 0.046, sz), Vector3(4.0, 0.01, 3.0), Color(0.62, 0.24, 0.16)); _deco("fabric", Vector3(sx, y + 0.052, sz), Vector3(3.5, 0.01, 2.5), Color(0.80, 0.74, 0.63))
	_sofa(sx, y, sz + 1.15, 3.0, PI, c); _sofa(x0 + 0.95, y, sz - 0.1, 1.9, PI / 2, c); _box("marble", Vector3(sx + 0.1, y + 0.34, sz - 0.1), Vector3(1.3, 0.05, 0.75), Color(0.16, 0.16, 0.17)); for q in [[-0.5, -0.25], [0.5, -0.25], [-0.5, 0.25], [0.5, 0.25]]: _deco("gold", Vector3(sx + 0.1 + q[0], y + 0.16, sz - 0.1 + q[1]), Vector3(0.04, 0.32, 0.04), Color(0.84, 0.66, 0.34))
	_deco("cloth", Vector3(sx - 0.1, y + 0.39, sz - 0.15), Vector3(0.34, 0.04, 0.26), Color(0.14, 0.32, 0.42)); b.lathe("gloss", Vector3(sx + 0.45, y + 0.36, sz), [Vector2(0.06, 0), Vector2(0.10, 0.10), Vector2(0.05, 0.22), Vector2(0.06, 0.24), Vector2(0, 0.24)], 12, Color(0.84, 0.82, 0.78))
	_deco("wood", Vector3(sx, y + h / 2, z0 + 0.14), Vector3(3.6, h - 0.1, 0.06), TEAK.darkened(0.2)); _deco("gloss", Vector3(sx, y + 1.45, z0 + 0.20), Vector3(2.3, 1.25, 0.05), Color(0.02, 0.02, 0.025)); _deco("wood", Vector3(sx, y + 0.36, z0 + 0.38), Vector3(3.2, 0.30, 0.42), DARK); _glow(Vector3(sx, y + 2.16, z0 + 0.19), Vector3(2.3, 0.02, 0.03)); _glow(Vector3(sx, y + 0.18, z0 + 0.50), Vector3(3.1, 0.02, 0.02))
	var kx := x1 - 1.9; _box("marble", Vector3(kx, y + 0.47, z0 + 2.5), Vector3(2.6, 0.94, 0.85), Color(0.93, 0.92, 0.90)); _deco("marble", Vector3(kx, y + 0.96, z0 + 2.5), Vector3(2.8, 0.06, 1.0), Color(0.18, 0.18, 0.19)); _deco("wood", Vector3(kx, y + h / 2, z0 + 0.36), Vector3(3.4, h - 0.1, 0.60), Color(0.20, 0.21, 0.22)); _wall_(Vector3(kx, y + h / 2, z0 + 0.36), Vector3(3.4, h, 0.6)); _deco("marble", Vector3(kx, y + 1.25, z0 + 0.64), Vector3(2.0, 0.60, 0.06), Color(0.90, 0.89, 0.86)); _glow(Vector3(kx, y + 1.57, z0 + 0.70), Vector3(2.0, 0.02, 0.03)); _deco("metal", Vector3(kx + 1.3, y + 1.0, z0 + 0.68), Vector3(0.72, 1.9, 0.03), Color(0.62, 0.63, 0.65))
	for i in 3:      # stools at the bar, a lamp over each
		var bx := kx - 0.85 + i * 0.85; b.lathe("metal", Vector3(bx, y + 0.02, z0 + 3.3), [Vector2(0.18, 0), Vector2(0.03, 0.03), Vector2(0.025, 0.62)], 10, Color(0.80, 0.64, 0.34)); b.lathe("fabric", Vector3(bx, y + 0.62, z0 + 3.3), [Vector2(0.17, 0), Vector2(0.19, 0.05), Vector2(0, 0.08)], 12, c.darkened(0.3)); _deco("metal", Vector3(bx, y + h - 0.55, z0 + 2.5), Vector3(0.015, 1.1, 0.015), DARK); b.lathe("lampw", Vector3(bx, y + h - 1.28, z0 + 2.5), [Vector2(0.02, 0.2), Vector2(0.10, 0.14), Vector2(0.11, 0.06), Vector2(0, 0)], 12, WARM)
	var ax := (sx + 2.4 + kx - 2.0) / 2; for i in 3: _deco("wood", Vector3(ax, y + 1.7, z0 + 0.12), Vector3(1.5, 1.1, 0.05), DARK) if i == 0 else _deco("paint", Vector3(ax - 0.34 + (i - 1) * 0.66, y + 1.7, z0 + 0.155), Vector3(0.62, 0.98, 0.02), [Color(0.84, 0.40, 0.14), Color(0.12, 0.30, 0.36)][i - 1])
	b.lathe("paint", Vector3(ax - 0.1, y + 1.72, z0 + 0.17), [Vector2(0, 0), Vector2(0, 0.001)], 4, WARM); var n := int((x1 - x0) / 1.6); for i in n: for z in [z0 + 1.4, z1 - 1.0]: _deco("bulb", Vector3(x0 + (i + 0.5) * (x1 - x0) / n, y + h - 0.02, z), Vector3(0.10, 0.02, 0.10), Color(1.0, 0.90, 0.72))
	var tx := mx + 0.6; var tz := z1 - 1.5; _box("wood", Vector3(tx + 1.2, y + 0.74, tz), Vector3(2.2, 0.06, 0.95), TEAK); for q in [-0.8, 0.8]: _deco("metal", Vector3(tx + 1.2 + q, y + 0.37, tz), Vector3(0.05, 0.72, 0.7), DARK)
	for i in 3: for sd in [-1.0, 1.0]: var px := tx + 0.5 + i * 0.7; _deco("fabric", Vector3(px, y + 0.45, tz + sd * 0.72), Vector3(0.44, 0.06, 0.44), Color(0.86, 0.82, 0.74)); _deco("fabric", Vector3(px, y + 0.72, tz + sd * 0.93), Vector3(0.44, 0.48, 0.05), Color(0.86, 0.82, 0.74)); _deco("metal", Vector3(px, y + 0.22, tz + sd * 0.72), Vector3(0.38, 0.42, 0.03), DARK)
	_light(Vector3(sx, y + h - 0.6, sz), 8.0); _light(Vector3(kx - 0.5, y + h - 0.6, mz), 8.0)
func _bedsit(y: float, x: float, z: float) -> void:      # seen from outside behind the glass of an upper floor
	_deco("wood", Vector3(x, y + 0.20, z), Vector3(2.1, 0.22, 2.2), TEAK.darkened(0.2)); _deco("cloth", Vector3(x, y + 0.42, z), Vector3(1.9, 0.24, 2.0), Color(0.95, 0.94, 0.91)); _deco("cloth", Vector3(x, y + 0.56, z + 0.45), Vector3(1.96, 0.05, 1.1), Color(0.20, 0.36, 0.40)); _deco("wood", Vector3(x, y + 0.85, z - 1.12), Vector3(3.2, 1.3, 0.08), TEAK); for sd in [-0.5, 0.5]: _deco("cloth", Vector3(x + sd, y + 0.62, z - 0.75), Vector3(0.66, 0.16, 0.38), Color(0.97, 0.96, 0.93))
	for sd in [-1.35, 1.35]: b.lathe("lampw", Vector3(x + sd, y + 0.85, z - 0.95), [Vector2(0.14, 0), Vector2(0.09, 0.26), Vector2(0, 0.26)], 12, WARM)
func _palm(x: float, y: float, z: float, h: float, r: RandomNumberGenerator) -> void:      # a slim garden palm
	b.lathe("plaster", Vector3(x, y, z), [Vector2(0.17, 0), Vector2(0.11, 0.35), Vector2(0.085, h * 0.6), Vector2(0.10, h), Vector2(0, h + 0.1)], 9, Color(0.52, 0.44, 0.34)); _wall_(Vector3(x, y + 1.0, z), Vector3(0.25, 2, 0.25))
	for i in 15: var a := i * 2.4; var up := 0.75 - i * 0.055; FishFarm.leaf(b, Vector3(x, y + h, z), Vector3(cos(a), 0, sin(a)) * r.randf_range(1.3, 1.8), up, 0.17, Color(0.12, 0.30, 0.09).lightened(r.randf() * 0.10), 1.0)
func _bush(x: float, y: float, z: float, r: RandomNumberGenerator, k := 1.0, c := Color(0.12, 0.30, 0.09)) -> void:
	for i in 22: FishFarm.leaf(b, Vector3(x + r.randf_range(-0.2, 0.2) * k, y, z + r.randf_range(-0.2, 0.2) * k), Vector3(cos(i * 2.4), 0.5, sin(i * 2.4)) * r.randf_range(0.35, 0.75) * k, r.randf_range(0.3, 0.8) * k, 0.06 * k, c.lightened(r.randf() * 0.12), 0.6)
func _lawn(x0: float, z0: float, x1: float, z1: float) -> void: b.box("cloth", Vector3((x0 + x1) / 2, 0.03, (z0 + z1) / 2), Vector3(x1 - x0, 0.08, z1 - z0), Color(0.20, 0.36, 0.10), "fblrt")
## The wall towards the street: low, of stone, with a light line under its coping, and a sliding gate that stands open.
func _front(c: Color) -> void:
	var R := 11.9; for q in [[Vector3(-3.5, 0.55, R), Vector3(16.9, 1.1, 0.26)], [Vector3(11.1, 0.55, R), Vector3(1.8, 1.1, 0.26)], [Vector3(-R, 0.55, 0), Vector3(0.26, 1.1, R * 2)], [Vector3(R, 0.55, 0), Vector3(0.26, 1.1, R * 2)], [Vector3(0, 0.95, -R), Vector3(R * 2, 1.9, 0.26)]]:
		_box("sandstone", q[0], q[1], c); _deco("concrete", q[0] + Vector3.UP * (q[1].y / 2 + 0.04), q[1] * Vector3(1, 0, 1) + Vector3(0.10, 0.08, 0.10), DARK.lightened(0.15))
	_glow(Vector3(-3.5, 1.06, R + 0.14), Vector3(16.6, 0.03, 0.02)); for i in 30: _deco("wood", Vector3(0.2 + i * 0.16, 0.95, R - 0.28), Vector3(0.11, 1.8, 0.05), TEAK.darkened(0.15)); _deco("metal", Vector3(2.6, 1.9, R - 0.28), Vector3(5.0, 0.08, 0.08), DARK); _wall_(Vector3(2.6, 0.95, R - 0.28), Vector3(5.0, 1.9, 0.1))
	_deco("concrete", Vector3(4.5, 1.35, R + 0.02), Vector3(0.9, 2.7, 0.5), DARK.lightened(0.10)); _wall_(Vector3(4.5, 1.35, R), Vector3(0.9, 2.7, 0.5)); var l := OwnPlaces.text(self, s.name_.to_upper(), Vector3(4.5, _g + 1.9, R + 0.28), 0.8, 0.13, Color(0.96, 0.86, 0.62)); l.visibility_range_end = 40

# --- the three houses ----------------------------------------------------------------------------------------------
func _water() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 3; var W := Color(0.94, 0.93, 0.91); var T := 1.55; _front(STONE)
	# the raised floor: four parts round the basin
	_box("sandstone", Vector3(-4.0, T / 2, -5.4), Vector3(14.6, T, 11.0), STONE); _box("sandstone", Vector3(-0.3, T / 2, 4.3), Vector3(7.2, T, 8.4), STONE); _box("sandstone", Vector3(-11.0, T / 2, 4.3), Vector3(0.6, T, 8.4), STONE); _deco("wood", Vector3(0.0, T + 0.02, 4.3), Vector3(6.5, 0.04, 8.3), TEAK.lightened(0.14)); for i in 34: _deco("wood", Vector3(0.0, T + 0.045, 0.26 + i * 0.245), Vector3(6.5, 0.006, 0.02), TEAK.darkened(0.5))
	_basin(-10.7, 0.15, -3.9, 8.4, T, "f"); _steps(3.3, 2.6, 3.4, T, Vector3.RIGHT, 6)
	# the living floor, open to the deck
	var H := 3.3; _box("sandstone", Vector3(-4.0, T + H / 2, -10.7), Vector3(14.4, H, 0.3), STONE.darkened(0.06)); _box("sandstone", Vector3(-11.1, T + H / 2, -5.9), Vector3(0.3, H, 9.6), STONE.darkened(0.06)); _panes(Vector3(-10.9, T, -1.2), Vector3(3.1, T, -1.2), H, [7.4, 11.2]); _panes(Vector3(3.1, T, -10.5), Vector3(3.1, T, -1.2), H); _lounge(T, -10.9, -10.5, 3.0, -1.3, H, Color(0.86, 0.83, 0.77))
	# the roof of the living floor, and the storey that hangs over the cars
	_box("concrete", Vector3(-4.2, T + H + 0.16, -5.4), Vector3(15.4, 0.32, 11.8), W, "fblrtd"); _deco("wood", Vector3(-4.0, T + H - 0.01, -0.35), Vector3(14.4, 0.03, 1.5), TEAK.lightened(0.05)); _glow(Vector3(-4.0, T + H - 0.03, 0.42), Vector3(14.2, 0.02, 0.05))
	var u := T + H + 0.32; var hh := 3.1; for q in [[Vector3(4.2, u + 0.14, -4.6), Vector3(14.2, 0.28, 9.4)], [Vector3(4.2, u + hh + 0.14, -4.6), Vector3(14.2, 0.28, 9.4)], [Vector3(-2.76, u + hh / 2, -4.6), Vector3(0.28, hh, 9.4)], [Vector3(11.16, u + hh / 2, -4.6), Vector3(0.28, hh, 9.4)], [Vector3(4.2, u + hh / 2, -9.2), Vector3(14.2, hh, 0.24)]]: _box("plaster", q[0], q[1], W, "fblrtd")
	_panes(Vector3(-2.6, u + 0.28, -1.3), Vector3(11.0, u + 0.28, -1.3), hh - 0.28); _rail(Vector3(-2.6, u + 0.28, 0.0), Vector3(11.0, u + 0.28, 0.0), true); _slats(Vector3(9.4, u + hh / 2 + 0.14, -1.15), 3.0, hh - 0.3); _deco("wood", Vector3(7.1, u - 0.02, -4.6), Vector3(8.0, 0.03, 9.2), TEAK); for x in [4.6, 7.1, 9.6]: _glow(Vector3(x, u - 0.045, -4.6), Vector3(0.05, 0.02, 8.0)); _bedsit(u + 0.28, 0.6, -6.6); _bedsit(u + 0.28, 6.0, -6.6)
	for i in 9: _deco("cloth", Vector3(-2.3 + i * 0.16, u + hh / 2 + 0.14, -1.55 - 0.05 * (i % 2)), Vector3(0.17, hh - 0.35, 0.03), Color(0.93, 0.90, 0.84))
	for z in [-8.4, -0.9]: _box("concrete", Vector3(10.6, u / 2, z), Vector3(0.5, u, 0.5), DARK.lightened(0.12))
	_box("wood", Vector3(6.9, u / 2, -9.0), Vector3(7.5, u, 0.3), TEAK.darkened(0.2)); _light(Vector3(7.0, u - 0.5, -4.0), 9.0)
	# the roof garden
	var v := u + hh + 0.28; _rail(Vector3(-2.6, v, 0.0), Vector3(11.0, v, 0.0), true); for x in [-2.0, 2.4]: for z in [-8.0, -4.0]: _deco("wood", Vector3(x, v + 1.25, z), Vector3(0.14, 2.5, 0.14), TEAK); for i in 14: _deco("wood", Vector3(0.2, v + 2.55, -8.4 + i * 0.36), Vector3(5.2, 0.14, 0.05), TEAK)
	for q in [[5.5, -7.5], [8.5, -7.0], [10.0, -2.0], [6.0, -1.0]]: _deco("concrete", Vector3(q[0], v + 0.25, q[1]), Vector3(1.1, 0.5, 1.1), W); _bush(q[0], v + 0.5, q[1], r, 1.2)
	# loungers, palms, lawn, cars
	for z in [3.6, 5.4]: _deco("wood", Vector3(-1.5, T + 0.28, z), Vector3(1.9, 0.10, 0.70), TEAK); _deco("cloth", Vector3(-1.5, T + 0.38, z), Vector3(1.8, 0.10, 0.64), Color(0.95, 0.94, 0.90)); _deco("cloth", Vector3(-0.72, T + 0.56, z), Vector3(0.46, 0.30, 0.60), Color(0.95, 0.94, 0.90)); _deco("metal", Vector3(-1.5, T + 0.12, z), Vector3(1.5, 0.22, 0.5), DARK)
	_lawn(-11.6, 8.8, 4.0, 11.6); for x in [-10.4, -6.6, -2.8, 1.0]: _palm(x, 0.05, 10.3, r.randf_range(3.6, 4.8), r); _bush(x + 1.8, 0.05, 10.5, r, 0.9); _deco("lampw", Vector3(x + 0.5, 0.18, 10.0), Vector3(0.10, 0.20, 0.10), WARM)
	_car("sport", 6.0, -4.0, 0.0, Color(0.78, 0.05, 0.05)); _car("begum", 8.6, -4.2, 0.0, Color(0.03, 0.03, 0.04)); _car("rani", 9.4, 6.0, 0.10, Color(0.90, 0.90, 0.88)); door = Vector3(2.0, T, 1.4); var a := _who(1.0, 1.0, 0.5, "woman_formal" if Npc.LOOKS.has("woman_formal") else "woman_kurta", "talk"); a.position.y = _g + T + 0.04
## The outline of a floor with round ends, as [x, z] points; k makes it smaller.
func _shape(w: float, d: float, rr: float, cx: float, cz: float) -> PackedVector2Array:
	var o := PackedVector2Array(); for c in 4: var px: float = cx + (w / 2 - rr) * [1, -1, -1, 1][c]; var pz: float = cz + (d / 2 - rr) * [1, 1, -1, -1][c]; for i in 9: var a := PI / 2 * (c + i / 8.0); o.append(Vector2(px + cos(a) * rr, pz + sin(a) * rr))
	return o
func _plate(o: PackedVector2Array, y: float, h: float, m: String, c: Color, under := Color(0, 0, 0, 0)) -> void:
	var mid := Vector2.ZERO; for q in o: mid += q / o.size()
	for i in o.size():
		var p := o[i]; var q := o[(i + 1) % o.size()]; if p.is_equal_approx(q): continue
		b.quad(m, Vector3(q.x, y, q.y), Vector3(p.x, y, p.y), Vector3(p.x, y + h, p.y), Vector3(q.x, y + h, q.y), c); b.quad(m, Vector3(q.x, y + h, q.y), Vector3(p.x, y + h, p.y), Vector3(mid.x, y + h, mid.y), Vector3(mid.x, y + h, mid.y), c); b.quad("wood" if under.a > 0 else m, Vector3(p.x, y, p.y), Vector3(q.x, y, q.y), Vector3(mid.x, y, mid.y), Vector3(mid.x, y, mid.y), under if under.a > 0 else c.darkened(0.06))
func _round_glass(o: PackedVector2Array, y: float, h: float, skip := Rect2()) -> void:
	for i in o.size():
		var p := o[i]; var q := o[(i + 1) % o.size()]; var L := p.distance_to(q); if L < 0.05: continue
		var n := maxi(1, roundi(L / 2.0)); for k in n:
			var a := p.lerp(q, float(k) / n); var c := p.lerp(q, float(k + 1) / n); _deco("metal", Vector3(a.x, y + h / 2, a.y), Vector3(0.06, h, 0.06), DARK) if n > 1 or i % 2 == 0 else null
			if skip.has_point((a + c) / 2): continue
			b.quad("pane", Vector3(c.x, y, c.y), Vector3(a.x, y, a.y), Vector3(a.x, y + h, a.y), Vector3(c.x, y + h, c.y), Color(0.70, 0.84, 0.88, 0.16)); b.quad("pane", Vector3(a.x, y, a.y), Vector3(c.x, y, c.y), Vector3(c.x, y + h, c.y), Vector3(a.x, y + h, a.y), Color(0.70, 0.84, 0.88, 0.16))
			var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(a.distance_to(c), h, 0.08); cs.shape = bx; cs.transform = Transform3D(Basis(Vector3.UP, -atan2(c.y - a.y, c.x - a.x)), Vector3((a.x + c.x) / 2, _g + y + h / 2, (a.y + c.y) / 2)); _body.add_child(cs)
func _curve() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 8; var W := Color(0.95, 0.95, 0.94); _front(Color(0.90, 0.89, 0.86)); var T := 0.45; var H := 3.3
	_plate(_shape(17.0, 13.5, 3.4, -3.0, -4.6), 0.0, T, "marble", Color(0.88, 0.87, 0.84)); _wall_(Vector3(-3.0, T / 2, -4.6), Vector3(16.0, T, 12.5)); _steps(-1.2, 2.0, 5.0, T, Vector3.BACK, 2)
	var g := _shape(13.6, 9.6, 2.6, -3.4, -6.2); _round_glass(g, T, H, Rect2(-3.2, -2.2, 3.8, 1.6)); _lounge(T, -9.4, -10.4, 2.6, -1.9, H, Color(0.34, 0.42, 0.42)); _box("marble", Vector3(-3.4, T + H / 2, -10.7), Vector3(9.0, H, 0.24), Color(0.84, 0.82, 0.78))
	for q in [[-9.0, 0.6], [3.6, 0.6], [-9.6, -9.0], [3.8, -9.0]]: b.lathe("plaster", Vector3(q[0], T, q[1]), [Vector2(0.24, 0), Vector2(0.24, H * 0.7), Vector2(0.55, H)], 18, W); _wall_(Vector3(q[0], T + H / 2, q[1]), Vector3(0.4, H, 0.4))
	# three white floors, each turned a little, with gardens in their edges
	for f in 3:
		var y := T + H + f * 3.5; var ox: float = [-2.4, -4.0, -2.0][f]; var oz: float = [-4.4, -5.2, -5.8][f]; var w: float = [18.2, 15.6, 11.6][f]; var d: float = [14.0, 12.0, 9.0][f]; var o := _shape(w, d, d * 0.36, ox, oz); _plate(o, y, 0.34, "plaster", W, TEAK if f == 0 else Color(0, 0, 0, 0)); _wall_(Vector3(ox, y + 0.17, oz), Vector3(w - 2, 0.34, d - 2))
		var lip := _shape(w, d, d * 0.36, ox, oz); for i in lip.size():      # a low white edge that is also a planter
			var p := lip[i]; var q := lip[(i + 1) % lip.size()]; if p.distance_to(q) < 0.05: continue
			var p2 := p.lerp(Vector2(ox, oz), 0.05); var q2 := q.lerp(Vector2(ox, oz), 0.05); var yy := y + 0.34; b.quad("plaster", Vector3(q.x, yy, q.y), Vector3(p.x, yy, p.y), Vector3(p.x, yy + 0.5, p.y), Vector3(q.x, yy + 0.5, q.y), W); b.quad("plaster", Vector3(p2.x, yy, p2.y), Vector3(q2.x, yy, q2.y), Vector3(q2.x, yy + 0.5, q2.y), Vector3(p2.x, yy + 0.5, p2.y), W); b.quad("plaster", Vector3(q.x, yy + 0.5, q.y), Vector3(p.x, yy + 0.5, p.y), Vector3(p2.x, yy + 0.5, p2.y), Vector3(q2.x, yy + 0.5, q2.y), W)
			b.quad("lampw", Vector3(q.x, y - 0.02, q.y) * Vector3(1, 1, 1), Vector3(p.x, y - 0.02, p.y), Vector3(p.x, y + 0.02, p.y) * Vector3(1.0, 1, 1.0), Vector3(q.x, y + 0.02, q.y), WARM)
			var n := maxi(1, int(p.distance_to(q) / 0.55)); for k in n: var t := p.lerp(q, (k + r.randf()) / n); var out := (t - Vector2(ox, oz)).normalized(); if out.y > -0.35: for j in 4: FishFarm.leaf(b, Vector3(t.x, yy + 0.5, t.y), Vector3(out.x + r.randf_range(-0.5, 0.5), 0, out.y + r.randf_range(-0.5, 0.5)) * r.randf_range(0.25, 0.5), r.randf_range(0.18, 0.45), 0.13, Color(0.13, 0.34, 0.09).lightened(r.randf() * 0.15), 1.9)
		if f < 2: var gl := _shape(w - 4.6, d - 4.4, d * 0.24, ox + [-0.8, 0.6][f], oz - 0.6); _round_glass(gl, y + 0.34, 3.16); _bedsit(y + 0.34, ox - 2.6, oz - 1.0); _bedsit(y + 0.34, ox + 2.4, oz - 1.0); _light(Vector3(ox, y + 2.6, oz), 8.0); _slats(Vector3(ox + (w - 4.6) * 0.28, y + 1.9, oz + d / 2 - 2.55), 2.8, 3.0)
	var top := T + H + 7.0 + 0.34; for i in 3: _bush(-5.0 + i * 3.0, top, -6.5, r, 1.7); _deco("plaster", Vector3(-2.0, top + 1.2, -8.0), Vector3(3.6, 2.4, 2.2), W)
	_basin(-11.2, 5.0, -2.4, 9.4, 1.5); _box("plaster", Vector3(-1.5, 0.74, 7.2), Vector3(1.6, 1.48, 4.6), W); _steps(-0.7, 7.2, 3.6, 1.48, Vector3.RIGHT, 6); _lawn(-11.6, 9.8, 4.0, 11.6); _lawn(-11.6, 2.9, -3.2, 4.7)
	for x in [-10.6, -5.0, 0.6]: _palm(x, 0.05, 10.7, r.randf_range(3.8, 5.0), r); _bush(x + 2.4, 0.05, 10.7, r, 1.0, Color(0.30, 0.12, 0.20))
	_car("luxury", 9.3, 5.4, 0.1, Color(0.05, 0.10, 0.20)); _car("sport", 9.0, -2.0, 0.0, Color(0.92, 0.62, 0.05)); door = Vector3(1.8, T, 1.0); var a := _who(2.6, 1.0, 0.0, "man_formal", "talk"); a.position.y = _g + T + 0.02
func _court() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 15; var K := Color(0.95, 0.56, 0.40); var C := Color(0.90, 0.86, 0.78); _front(K); var T := 0.50; var H := 3.2
	_box("concrete", Vector3(-3.0, T / 2, -4.4), Vector3(17.6, T, 14.6), Color(0.42, 0.40, 0.38)); _steps(0.4, 2.9, 4.0, T, Vector3.BACK, 2)
	# back wing: living hall. right wing: brick screen. left wing: rooms. the middle is open to the sky
	_lounge(T, -11.4, -11.3, 5.4, -4.6, H, Color(0.56, 0.38, 0.24)); _box("brick", Vector3(-3.0, T + H / 2, -11.5), Vector3(17.2, H, 0.3), K); _deco("brick", Vector3(-3.0, T + H + 1.12, -11.5), Vector3(17.2, 2.24, 0.3), K); for sd in [-11.5, 5.5]: _box("brick", Vector3(sd, T + H / 2, -8.0), Vector3(0.3, H, 7.0), K)
	_panes(Vector3(-11.3, T, -4.5), Vector3(5.3, T, -4.5), H, [7.0, 10.6]); _panes(Vector3(-6.4, T, -4.4), Vector3(-6.4, T, 2.4), H); _box("brick", Vector3(-9.0, T + H / 2, 2.6), Vector3(5.2, H, 0.3), K); _win(Vector3(-9.0, T + 1.6, 2.76), 2.6, 1.7, 0, TEAK, false); _bedsit(T, -9.0, -1.6); _box("brick", Vector3(-11.5, T + H / 2, -1.0), Vector3(0.3, H, 7.0), K)
	for iy in 13:      # the brick screen: every second brick is missing
		for i in 15: if (i + iy) % 2 == 0: _deco("brick", Vector3(5.5, T + 0.12 + iy * 0.245, -4.2 + i * 0.46), Vector3(0.24, 0.235, 0.46), K.lightened(0.06 * ((i * 7 + iy) % 3)))
	_wall_(Vector3(5.5, T + H / 2, -1.0), Vector3(0.24, H, 6.8)); for q in [[5.5, 2.5], [-0.4, 2.5], [-6.4, 2.5], [5.5, -4.4], [-0.4, -4.4]]: b.lathe("wood", Vector3(q[0], T, q[1]), [Vector2(0.20, 0), Vector2(0.20, 0.25), Vector2(0.13, 0.32), Vector2(0.13, H - 0.3), Vector2(0.22, H - 0.1), Vector2(0.22, H)], 14, TEAK); _wall_(Vector3(q[0], T + 1.5, q[1]), Vector3(0.3, 3, 0.3))
	# roofs: each falls towards the court, deep eaves, tiles above, teak below
	var y := T + H; var roof := func(a: Vector3, c: Vector3, d: Vector3, e: Vector3) -> void:
		b.quad("rooftile", a, c, d, e, Color(0.58, 0.28, 0.18)); b.quad("wood", c - Vector3.UP * 0.14, a - Vector3.UP * 0.14, e - Vector3.UP * 0.14, d - Vector3.UP * 0.14, TEAK.lightened(0.04))
		for q in [[a, c], [c, d], [d, e], [e, a]]: b.quad("wood", q[0] - Vector3.UP * 0.16, q[1] - Vector3.UP * 0.16, q[1] + Vector3.UP * 0.02, q[0] + Vector3.UP * 0.02, TEAK.darkened(0.3)); b.quad("wood", q[1] - Vector3.UP * 0.16, q[0] - Vector3.UP * 0.16, q[0] + Vector3.UP * 0.02, q[1] + Vector3.UP * 0.02, TEAK.darkened(0.3))
	roof.call(Vector3(-12.2, y, -3.6), Vector3(6.2, y, -3.6), Vector3(6.2, y + 2.5, -12.2), Vector3(-12.2, y + 2.5, -12.2)); roof.call(Vector3(-5.6, y, -3.6), Vector3(-5.6, y, 3.6), Vector3(-5.6, y, 3.6), Vector3(-5.6, y, -3.6)) if false else null
	roof.call(Vector3(-12.2, y + 1.5, 3.6), Vector3(-5.6, y, 3.6), Vector3(-5.6, y, -4.0), Vector3(-12.2, y + 1.5, -4.0)); roof.call(Vector3(2.8, y, 3.6), Vector3(6.2, y + 0.9, 3.6), Vector3(6.2, y + 0.9, -4.0), Vector3(2.8, y, -4.0)); _wall_(Vector3(-3, y + 1.0, -8.0), Vector3(18, 1.2, 8)); for q in [[Vector3(-11.5, y, 3.0), 1.5], [Vector3(5.5, y, 3.0), 0.9]]: _deco("brick", q[0] + Vector3(0, 0.1, -0.5), Vector3(0.28, 0.4, 0.28), K)
	b.quad("brick", Vector3(-11.4, y, 2.74), Vector3(-6.4, y, 2.74), Vector3(-6.4, y + 0.1, 2.74), Vector3(-11.4, y + 1.25, 2.74), K); for sd in [-11.5, 5.5]: b.quad("brick", Vector3(sd - 0.16, y, -11.6), Vector3(sd - 0.16, y, -3.8), Vector3(sd - 0.16, y, -3.8), Vector3(sd - 0.16, y + 2.2, -11.6), K); b.quad("brick", Vector3(sd + 0.16, y, -3.8), Vector3(sd + 0.16, y, -11.6), Vector3(sd + 0.16, y + 2.2, -11.6), Vector3(sd + 0.16, y, -3.8), K)
	# the court: a tree in a ring of stone, a swing, a pond with lotus
	OwnPlaces.tree(self, "neem", -1.0, -1.4, 0.75); (get_child(-1) as Node3D).position.y = _g + T; b.lathe("concrete", Vector3(-1.0, T, -1.4), [Vector2(1.0, 0), Vector2(1.0, 0.34), Vector2(0.8, 0.34), Vector2(0.8, 0.26), Vector2(0, 0.26)], 24, Color(0.56, 0.54, 0.50)); _wall_(Vector3(-1.0, T + 0.5, -1.4), Vector3(1.7, 1.0, 1.7))
	b.quad("pool", Vector3(-5.9, T + 0.03, 1.8), Vector3(-3.0, T + 0.03, 1.8), Vector3(-3.0, T + 0.03, -3.4), Vector3(-5.9, T + 0.03, -3.4), Color(0.16, 0.34, 0.30)); for q in [[-4.45, 1.85, 3.0, 0.14], [-4.45, -3.45, 3.0, 0.14], [-5.95, -0.8, 0.14, 5.4], [-2.95, -0.8, 0.14, 5.4]]: _deco("concrete", Vector3(q[0], T + 0.05, q[1]), Vector3(q[2], 0.14, q[3]), Color(0.60, 0.57, 0.52))
	for i in 9: var lx := r.randf_range(-5.5, -3.4); var lz := r.randf_range(-3.0, 1.4); b.lathe("cloth", Vector3(lx, T + 0.045, lz), [Vector2(0.24, 0), Vector2(0, 0.012)], 12, Color(0.15, 0.36, 0.14)); if i % 2 == 0: for k in 9: FishFarm.leaf(b, Vector3(lx, T + 0.08, lz), Vector3(cos(k * 0.7), 0, sin(k * 0.7)) * 0.13, 0.16, 0.05, Color(0.90, 0.46, 0.60), 0.3)
	_deco("wood", Vector3(2.4, T + 0.55, 0.6), Vector3(1.8, 0.08, 0.66), TEAK); for q in [[-0.8, -0.28], [0.8, -0.28], [-0.8, 0.28], [0.8, 0.28]]: _deco("gold", Vector3(2.4 + q[0], T + 1.85, 0.6 + q[1]), Vector3(0.025, 2.6, 0.025), Color(0.72, 0.55, 0.26)); _deco("wood", Vector3(2.4, T + 3.18, 0.6), Vector3(2.4, 0.14, 0.9), TEAK)
	_basin(-11.2, 5.4, -1.6, 8.6, 1.5); _box("concrete", Vector3(-0.8, 0.74, 7.0), Vector3(1.5, 1.48, 3.6), Color(0.52, 0.49, 0.45)); _steps(0.0, 7.0, 3.0, 1.48, Vector3.RIGHT, 6); _lawn(-11.6, 9.0, 4.0, 11.6); _light(Vector3(-1.0, T + 2.6, 0.4), 8.0)
	for x in [-10.0, -4.4, 1.4]: _palm(x, 0.05, 10.4, r.randf_range(3.4, 4.6), r); _bush(x + 2.2, 0.05, 10.5, r, 1.1)
	for i in 4: _bush(-10.4 + i * 1.6, 0.0, 3.9, r, 0.9, Color(0.22, 0.30, 0.08)); _car("raja", 8.6, -3.0, 0.0, Color(0.40, 0.05, 0.07)); _car("suv", 9.2, 5.6, 0.1, Color(0.86, 0.84, 0.78)); door = Vector3(1.6, T, 2.2); var a := _who(2.9, 2.0, 0.2, "woman_sari", "talk"); a.position.y = _g + T + 0.02
