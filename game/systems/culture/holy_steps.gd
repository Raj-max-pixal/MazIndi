class_name HolySteps extends Node3D
## A small temple at the river or the lake, in every inland town with water: slippers off, three dips from the stone steps, a prayer before the lamps,
## something for the money box, a red mark on the forehead, and sweet rice on a leaf. Always with clothes on, as the people here do it.
const W := 7.0                       # half the width of the steps
const RISE := 0.20
const RUN := 0.38
const BACK := 9.0                    # depth of the stone floor behind the steps
var main: Node
var n: Node3D = null                 # +Z points at the water, y 0 is the stone floor
var D := 1.5                         # from the floor down to the water
var bath := Vector3.ZERO             # where you dip: the step with the water at the hips
var folk: Array[Interior.Person] = []
var priest: Interior.Person = null
var stats := {"dips": 0, "marks": 0, "gave": 0, "ate": 0}
var wet := 0.0                       # seconds the clothes still drip
var _glow: OmniLight3D
var _drip: CPUParticles3D
var _rack: Node3D
var _mark = null                       # BoneAttachment3D, freed together with an old figure
var _bell: AudioStreamPlayer3D
var _dip := -1.0
var _dipped := 0
var _slow := 0.0
static var off := false             # your slippers stand in the rack
static func book() -> Dictionary:
	var B: Dictionary = GameState.more.get_or_add("holy_steps", {"day": -1, "dip": false, "pray": false, "gave": 0, "mark": false, "food": false})
	if int(B.day) != GameState.day: B.merge({"day": GameState.day, "dip": false, "pray": false, "gave": 0, "mark": false, "food": false}, true)
	return B
func arrive() -> void:
	if n: n.queue_free()
	off = false; n = null; folk.clear(); priest = null; _dip = -1.0; wet = 0.0; _drip = null; _rack = null
	if World.P == null or Sea.kind != 2 or World.P.id == "varanasi" or World.P.head.kind == "ruins": return
	var q := _find(); if q.size() > 0: _build(q)
## The best piece of free bank: [middle of the steps, way to the water, height of the water, height of the floor, where the steps begin].
func _find() -> Array:
	var P := World.P; var c: Vector3 = main.spawn_point(); var best := []; var bs := -INF; var lost := 0; var L := []
	for x in range(-40, 41): for z in range(-40, 41):
		var p := Vector3(x, 0, z) * 18.0 + c; if maxf(absf(p.x), absf(p.z)) > P.R - 70: continue
		var f := Sea.field(p); if f.x > 2.0 and f.x < 14.0: L.append([c.distance_to(p), p, f.y])
	L.sort_custom(func(a, b): return a[0] < b[0]); var tried := 0
	for q in L:
		if tried > 160 or bs > -q[0] * 0.05: break
		tried += 1; var o := Sea.out(q[1]); if o.length() < 0.5: continue
		var a := o.cross(Vector3.UP); var wy: float = q[2]; var e: Vector3 = q[1]; var k := 0
		while P.height(e.x, e.z) < wy + 0.05 and k < 50: e -= o * 0.5; k += 1
		if k >= 50: continue
		var top := -INF; var low := INF; var bad := false      # the floor lies on the highest ground under it
		for u in [-W - 1.0, -W * 0.5, 0.0, W * 0.5, W + 1.0]:
			for v in [0.0, 3.0, 6.0, BACK]: var g: Vector3 = e + a * u - o * v; var y := P.height(g.x, g.z); top = maxf(top, y); if v > 0.0: low = minf(low, y); if P.on_road(g, 1.0) or Nav.at(P, g) >= 0: bad = true
		if bad or top - wy > 4.0 or top - low > 2.6: continue
		top = maxf(top, wy + 0.5) + 0.08; var z0 := 0.0; var fits := false
		while z0 < 9.0 and not fits:      # the steps start where the ground falls away below them
			fits = true
			for u in [-W, 0.0, W]:
				var z := z0
				while fits and top - (z - z0) * RISE / RUN > wy - 1.3:
					var g: Vector3 = e + a * u + o * z; if P.height(g.x, g.z) > top - (z - z0) * RISE / RUN - RISE - 0.03: fits = false
					z += 0.5
			if not fits: z0 += 0.5
		if not fits: continue
		var m: Vector3 = e - o * BACK * 0.5; if (World.P.head.get("civic", []) + World.P.head.get("own", [])).any(func(z): return Civic._in_box(z, m.x, m.z, 13.0)) or main.fair.sites.any(func(s): return s.position.distance_to(m) < s.r + 13.0) or main.fair.taken.any(func(t): return t[0].distance_to(m) < t[1] + 12.0): continue
		var deep: Vector3 = e + o * (z0 + 7.0); var sc: float = -q[0] * 0.05 - z0 * 0.8 - (top - wy) * 2.0 - (8.0 if Sea.depth(deep) < 0.9 else 0.0) - (top - low) * 2.0
		if sc > bs and lost < 14:
			var c2 := [Vector3(e.x, top, e.z), o, wy, z0]; if way_in(c2): bs = sc; best = c2
			else: lost += 1
	return best
## Can one walk from a street to the back of the floor? Steps nobody can reach are not built.
func way_in(q: Array) -> bool:
	var g: Vector3 = q[0] - q[1] * (BACK + 2.0); var block: Array = main.fair.sites.filter(func(s): return is_instance_valid(s) and s.kind != "holysteps" and s.kind != "beach").map(func(s): return [Vector2(s.position.x, s.position.z), s.r]); return Plot.way(World.P, g, block, 1500).size() > 0
func at(x: float, y: float, z: float) -> Vector3: return n.global_transform * Vector3(x, y, z) if n else Vector3.INF
func _build(q: Array) -> void:
	Watchdog.mark("holy steps"); n = Node3D.new(); n.position = q[0]; var o: Vector3 = q[1]; n.rotation.y = atan2(o.x, o.z); n.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(n); n.reset_physics_interpolation(); D = q[0].y - q[2]; var z0: float = q[3]
	var kit := TempleKit.new(); kit.style = TempleKit.style_of(World.P.head.state); kit.r.seed = hash(World.P.id) + 3; kit.pal = [Color(0.86, 0.30, 0.20), Color(0.96, 0.80, 0.42), Color(0.20, 0.50, 0.56), Color(0.94, 0.90, 0.80)]; var b := kit.b; var S := Tales.body(n, 1); var st := Color(0.78, 0.70, 0.60)
	var dz := BACK + z0; b.box("paving", Vector3(0, -2.5, (z0 - BACK) / 2), Vector3(W * 2, 5.0, dz), st, "fblrt"); Tales.solid(S, Vector3(0, -2.5, (z0 - BACK) / 2), Vector3(W * 2, 5.0, dz))
	var y := 0.0; var z := z0; var N := ceili((D + 1.5) / RISE)
	for i in N:
		y -= RISE; var c := st.lightened(0.05 * (i % 3 - 1)) if y > -D + 0.08 else Color(0.34, 0.37, 0.27)
		if i % 2 == 0 and y > -D: c = Color(0.72, 0.26, 0.20).lerp(c, 0.45)      # every second edge is painted red, as at many tanks
		b.quad("sandstone", Vector3(-W, y, z), Vector3(W, y, z), Vector3(W, y + RISE, z), Vector3(-W, y + RISE, z), c * 0.85); b.quad("sandstone", Vector3(-W, y, z + RUN), Vector3(W, y, z + RUN), Vector3(W, y, z), Vector3(-W, y, z), st.lightened(0.04 * (i % 2)) if y > -D + 0.08 else Color(0.36, 0.39, 0.29)); z += RUN
		if bath == Vector3.ZERO or y > -D - 0.78: bath = Vector3(0, y, z - RUN / 2)
	RiverSteps._ramp(S, Vector3(0, 0, z0), Vector3(0, y, z), W * 2)
	for s in [-1.0, 1.0]:      # low walls on both sides, with a round stone on top at the head of the steps
		_slope(b, s, z0, z, y, st)
		b.lathe("sandstone", Vector3(s * (W + 0.25), 0.45, z0 - 0.3), [Vector2(0.30, -0.45), Vector2(0.30, 0.0), Vector2(0.20, 0.06), Vector2(0.28, 0.24), Vector2(0.16, 0.42), Vector2(0.0, 0.50)], 12, st.lightened(0.1))
	var low := 0.0; for u in [-4.0, 0.0, 4.0]: var g := at(u, 0, -BACK - 0.8); low = minf(low, World.P.height(g.x, g.z) - q[0].y)
	if low < -0.12: var k := ceili(-low / RISE); for i in k: b.box("sandstone", Vector3(0, -RISE * (i + 1) - 1.0, -BACK - RUN * (i + 0.5)), Vector3(8.0, 2.0, RUN), st.lightened(0.04 * (i % 2)), "fblrt")
	if low < -0.12: RiverSteps._ramp(S, Vector3(0, 0, -BACK), Vector3(0, low - 0.1, -BACK - RUN * (ceili(-low / RISE) + 0.5)), 8.0)
	# the shrine: a stone room open to the front, four pillars, a painted tower on the roof
	var sx := -W + 3.2; var sz := -BACK + 2.9; b.box("templestone", Vector3(sx, 0.20, sz + 0.5), Vector3(5.6, 0.40, 5.2), st.lightened(0.05), "fblrt"); Tales.solid(S, Vector3(sx, 0.20, sz + 0.5), Vector3(5.6, 0.40, 5.2)); b.box("templestone", Vector3(sx, 0.10, sz + 3.3), Vector3(3.0, 0.20, 0.5), st, "fblrt"); RiverSteps._ramp(S, Vector3(sx, 0.40, sz + 3.1), Vector3(sx, 0.0, sz + 4.0), 3.0)
	for r in [[Vector3(sx, 1.9, sz - 1.8), Vector3(4.2, 3.0, 0.3)], [Vector3(sx - 1.95, 1.9, sz - 0.5), Vector3(0.3, 3.0, 2.6)], [Vector3(sx + 1.95, 1.9, sz - 0.5), Vector3(0.3, 3.0, 2.6)]]: b.box("plaster", r[0], r[1], Color(0.94, 0.74, 0.36), "fblrtd"); Tales.solid(S, r[0], r[1])
	for x in [-2.2, 2.2]: for zz in [0.9, 2.6]: b.lathe("templestone", Vector3(sx + x, 0.40, sz + zz), [Vector2(0.24, 0), Vector2(0.24, 0.3), Vector2(0.15, 0.4), Vector2(0.14, 2.3), Vector2(0.20, 2.45), Vector2(0.28, 2.75), Vector2(0.28, 3.0)], 10, Color(0.90, 0.86, 0.76)); Tales.solid(S, Vector3(sx + x, 1.9, sz + zz), Vector3(0.36, 3.0, 0.36))
	b.box("plaster", Vector3(sx, 3.53, sz + 0.5), Vector3(5.4, 0.26, 5.2), Color(0.86, 0.30, 0.20), "fblrtd"); b.box("plaster", Vector3(sx, 3.74, sz + 0.5), Vector3(5.0, 0.18, 4.8), Color(0.96, 0.90, 0.78), "fblrt")
	for i in 4: var w := 3.3 - i * 0.66; var yy := 3.83 + i * 0.62; b.box("plaster", Vector3(sx, yy + 0.24, sz - 0.3), Vector3(w, 0.48, w * 0.8), kit.pal[[1, 2, 1, 0][i]], "fblr"); b.box("plaster", Vector3(sx, yy + 0.55, sz - 0.3), Vector3(w + 0.16, 0.14, w * 0.8 + 0.16), kit.pal[[0, 3, 2, 1][i]], "fblrtd"); for j in 4 - i: kit.fig(Vector3(sx + (j - (3 - i) / 2.0) * 0.72, yy, sz - 0.3 + w * 0.4 + 0.10), 0.52)
	kit._pot(b, Vector3(sx, 6.30, sz - 0.3), 1.4); kit.small_deity(["ganesha", "devi", "shiva"][absi(hash(World.P.id + "h")) % 3], Transform3D(Basis.from_scale(Vector3.ONE * 0.72), Vector3(sx, 0.40, sz - 1.05)))
	kit.swag(Vector3(sx - 2.2, 3.3, sz + 2.85), Vector3(sx, 3.3, sz + 2.85), 0.22); kit.swag(Vector3(sx, 3.3, sz + 2.85), Vector3(sx + 2.2, 3.3, sz + 2.85), 0.22); kit.leaves(b, Vector3(sx - 2.1, 3.38, sz + 2.9), Vector3(sx + 2.1, 3.38, sz + 2.9), 16); for x in [-1.25, 1.25]: TempleKit.lamp(kit.h, Vector3(sx + x, 0.40, sz + 0.35), 0.8)
	b.box("metal", Vector3(sx + 2.9, 0.55, sz + 3.4), Vector3(0.42, 1.1, 0.42), Color(0.62, 0.10, 0.08), "fblrt"); b.box("metal", Vector3(sx + 2.9, 1.12, sz + 3.4), Vector3(0.46, 0.06, 0.46), Color(0.9, 0.7, 0.2), "fblrt"); Tales.solid(S, Vector3(sx + 2.9, 0.55, sz + 3.4), Vector3(0.42, 1.1, 0.42))
	# the other side: a holy fig tree with a round seat, a slipper rack, clothes drying on a rope
	b.lathe("sandstone", Vector3(W - 2.6, 0, -BACK + 2.8), [Vector2(1.7, 0), Vector2(1.7, 0.45), Vector2(1.55, 0.52), Vector2(0.3, 0.52)], 18, Color(0.90, 0.84, 0.74)); var cyl := CollisionShape3D.new(); var cs := CylinderShape3D.new(); cs.radius = 1.7; cs.height = 0.52; cyl.shape = cs; cyl.position = Vector3(W - 2.6, 0.26, -BACK + 2.8); S.add_child(cyl); Tales.solid(S, Vector3(W - 2.6, 1.8, -BACK + 2.8), Vector3(0.5, 3.0, 0.5))
	var tree := MeshInstance3D.new(); tree.mesh = Props.mesh("rain"); tree.position = Vector3(W - 2.6, 0.45, -BACK + 2.8); tree.scale = Vector3.ONE * 0.85; tree.visibility_range_end = 320; n.add_child(tree)
	b.box("wood", Vector3(1.0, 0.16, -BACK + 1.2), Vector3(2.0, 0.05, 0.34), Color(0.42, 0.28, 0.16), "fblrtd"); b.box("wood", Vector3(1.0, 0.46, -BACK + 1.2), Vector3(2.0, 0.05, 0.34), Color(0.42, 0.28, 0.16), "fblrtd"); for x in [0.02, 1.98]: b.box("wood", Vector3(x, 0.25, -BACK + 1.2), Vector3(0.05, 0.5, 0.34), Color(0.36, 0.24, 0.14), "fblrt")
	for i in 7: if i != 3: TempleSite._pair(b, Vector3(0.22 + (i % 4) * 0.5, 0.19 if i < 4 else 0.49, -BACK + 1.2), [Color(0.5, 0.16, 0.1), Color(0.1, 0.1, 0.12), Color(0.2, 0.35, 0.6), Color.WHITE, Color(0.75, 0.6, 0.3), Color(0.6, 0.1, 0.3), Color(0.3, 0.2, 0.12)][i])
	for x in [W - 0.5, W - 4.7]: b.lathe("wood", Vector3(x, 0, z0 - 0.9), [Vector2(0.04, 0), Vector2(0.03, 1.9)], 6, Color(0.45, 0.32, 0.20))
	ShoreNets.bar(b, "wire", Vector3(W - 0.5, 1.85, z0 - 0.9), Vector3(W - 4.7, 1.85, z0 - 0.9), 0.008, Color(0.8, 0.78, 0.7))
	for i in 4:
		var x := W - 1.0 - i * 1.02; var c2: Color = [Color(0.80, 0.14, 0.20), Color(0.95, 0.93, 0.86), Color(0.10, 0.42, 0.50), Color(0.93, 0.62, 0.10)][i]; var A := Vector3(x - 0.42, 1.86, z0 - 0.9); var C := Vector3(x + 0.42, 1.86, z0 - 0.9); var dn := Vector3(0, -0.95 + 0.12 * (i % 3), 0.03)
		b.quad("linen", A + dn, C + dn, C, A, c2); b.quad("linen", C + dn - Vector3(0, 0, 0.02), A + dn - Vector3(0, 0, 0.02), A - Vector3(0, 0, 0.02), C - Vector3(0, 0, 0.02), c2)
	Tales.mesh(n, b, 420); Tales.mesh(n, kit.h, 90); var F_ := TempleKit.figures(); for v in 6: var L := kit.figs.filter(func(w): return w[0] == v).map(func(w): return [w[1], w[2]]); if L.size() > 0: _multi(kit.many(L, F_[v], true), 120)
	_multi(kit.many(kit.flowers.map(func(w): return [Transform3D(Basis(Vector3.UP, w[0].x * 9.0).scaled(Vector3.ONE * w[1] * 0.62), w[0]), w[2]]), TempleKit.flower_mesh(), true), 60)
	_glow = OmniLight3D.new(); _glow.light_color = Color(1.0, 0.72, 0.38); _glow.omni_range = 7.0; _glow.light_energy = 1.8; _glow.position = Vector3(sx, 2.6, sz + 0.6); _glow.distance_fade_enabled = true; _glow.distance_fade_begin = 45; n.add_child(_glow)
	_rack = Node3D.new(); _rack.position = Vector3(0.22 + 3 * 0.5, 0.19, -BACK + 1.2); n.add_child(_rack); _bell = AudioStreamPlayer3D.new(); _bell.position = Vector3(sx, 2.8, sz + 2.0); _bell.max_distance = 60; _bell.volume_db = -6; n.add_child(_bell); _mine()
	_people(sx, sz, z0)
	Tales.use(n, Vector3(1.0, 0.1, -BACK + 1.9), "Slippers off, or on again", shoes); Tales.use(n, bath + Vector3(0, 0.1, 0), "Three dips in the holy water", dip); Tales.use(n, Vector3(sx, 0.5, sz + 1.5), "Pray", pray); Tales.use(n, Vector3(sx + 2.9, 0.1, sz + 4.1), "Put something in the money box", give); Tales.use(n, Vector3(W - 2.6, 0.1, -BACK + 5.0), "Food from the temple kitchen", food)
	main.fair.taken.append([at(0, 0, -2.0), 15.0])
	var site := Fair.Site.new(); site.kind = "holysteps"; site.r = 12.0; site.name_ = "Temple at the water"; site.fair = main.fair; site.position = at(0, 0, -2.0); site.process_mode = Node.PROCESS_MODE_PAUSABLE; main.fair.add_child(site); main.fair.sites.append(site)      # for the map, the compass and Mina
## The side wall follows the steps down into the water.
func _slope(b: MeshBuilder, s: float, z0: float, z: float, y: float, st: Color) -> void:
	var x := s * (W + 0.25); var c := st.darkened(0.12); var a := Vector3(x, 0.15, z0); var e := Vector3(x, y + 0.15, z); var u := Vector3(0.25, 0, 0); var dn := Vector3(0, -3.0, 0)
	b.quad("sandstone", e - u, e + u, a + u, a - u, c.lightened(0.1)); b.quad("sandstone", e + u + dn, a + u + dn, a + u, e + u, c); b.quad("sandstone", a - u + dn, e - u + dn, e - u, a - u, c); b.box("sandstone", Vector3(x, -1.0, z0 - 0.3), Vector3(0.5, 2.3, 0.7), c, "fblrt")
func _multi(m: MultiMesh, far: float) -> void: var q := MultiMeshInstance3D.new(); q.multimesh = m; q.visibility_range_end = far; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(q)
func _people(sx: float, sz: float, z0: float) -> void:
	var P: Player = main.player; var saffron := {"bottom": Color(0.95, 0.90, 0.78), "top": Color(0.95, 0.46, 0.08), "accent": Color(0.70, 0.10, 0.05)}
	priest = Tales.who(n, P, Vector3(sx + 0.95, 0.42, sz + 0.9), 0.0, "man_veshti", "", saffron); folk.append(priest)
	for i in 5:      # bathers with the water at the knees and the hips
		var k := 1.0 + (i % 2) * 0.55; var x: float = [-5.4, -3.1, 2.6, 4.3, 5.9][i]; var stp := int((D + 0.35 * k) / RISE); folk.append(Tales.who(n, P, Vector3(x, -RISE * (stp + 1), z0 + RUN * (stp + 0.5)), [-0.3, 0.2, 0.0, 0.4, -0.5][i], ["man_lungi", "woman_sari", "man_veshti", "woman_salwar", "man_lungi"][i], ["splash", "pray", "pray", "splash", "wipe"][i]))
	folk.append(Tales.who(n, P, Vector3(-5.6, -RISE, z0 + RUN * 0.5), 0.3, "woman_sari", "fold")); folk.append(Tales.who(n, P, Vector3(sx - 0.7, 0.42, sz + 2.0), PI, "woman_salwar", "pray")); folk.append(Tales.who(n, P, Vector3(W - 1.2, 0.54, -BACK + 3.9), 0.4, "man_veshti", "read", {}, 1.0)); folk[-1].drop = 0.34; folk[-1].rig.cross = 1.0
	folk.append(Tales.who(n, P, Vector3(W - 2.6, 0.0, -BACK + 5.9), 0.0, "man_veshti", "", {"bottom": Color(0.95, 0.93, 0.86)})); folk.append(Tales.who(n, P, Vector3(2.4, 0.0, -BACK + 2.0), PI, "woman_kurta", "kneel"))
	for w in folk: w.rig.until(70)
# --- what one can do --------------------------------------------------------------------------------------------------
func _free() -> bool: return n != null and main.life.busy.is_empty() and main.player.vehicle == null
func _bare() -> bool:
	if off: return true
	GameState.toast.emit("Slippers off first", "The rack stands at the back, beside the tree."); return false
func shoes() -> void:
	if not _free(): return
	var on := off; main.life._do("kneel", 1.4, func(): wear(on); GameState.toast.emit("Slippers on again" if on else "Barefoot", "\"Go and come back!\"" if on else "The stone is warm. First the water, then the lamps."), Vector3.INF, n.rotation.y + PI)
func wear(on: bool) -> void: off = not on; Goods.dress(main.player); _mine()
func _mine() -> void:
	if not is_instance_valid(_rack): return
	for c in _rack.get_children(): c.queue_free()
	if off: var b := MeshBuilder.new(); TempleSite._pair(b, Vector3.ZERO, Goods.info(GameState.worn.get("shoes", "sneaker")).get("c", Color.WHITE)); Tales.mesh(_rack, b, 40)
func dip() -> void:
	if not _free() or not _bare(): return
	main.player.teleport(at(bath.x, bath.y + 0.02, bath.z), n.rotation.y); _dip = 0.0; _dipped = 0; main.life._do("pray", 7.2, _done, Vector3.INF, n.rotation.y, "Three dips, with the clothes on. Hold your breath!")
func _done() -> void:
	_dip = -1.0; stats.dips += 1; book().dip = true; wet = 45.0; main.body.wash(); GameState.count("holydip"); GameState.energy = minf(1.0, GameState.energy + 0.05); GameState.toast.emit("Cold, and wide awake", "Now to the shrine. The water runs out of your sleeves.")
func pray() -> void:
	if not _free() or not _bare(): return
	if not book().dip: GameState.toast.emit("First the water", "\"Three dips, then come to the lamp,\" says the priest."); return
	main.player.teleport(at(-W + 3.2, 0.42, -BACK + 4.6), n.rotation.y + PI); priest.act = "aarti"; ring(); main.life._do("pray", 6.0, _prayed, Vector3.INF, n.rotation.y + PI)
func ring() -> void: _bell.stream = Sfx.stream("temple_bell"); _bell.play(); GameState.count("bell")
func _prayed() -> void:
	var B := book(); var first: bool = not B.pray; B.pray = true; B.mark = true; priest.act = ""; stats.marks += 1; mark(); if first: GameState.count("pray"); Deeds.add(1); GameState.energy = minf(1.0, GameState.energy + 0.08)
	GameState.toast.emit("A red mark on your forehead", "The priest smiles. \"All will be well. Did you eat?\"")
## The pottu: a small red dot with a line of ash, for the rest of the day.
func mark() -> void:
	if is_instance_valid(_mark): _mark.queue_free()
	_mark = null; if not book().mark: return
	var b := MeshBuilder.new(); b.lathe("flat", Vector3.ZERO, [Vector2(0.0095, 0.0), Vector2(0.007, 0.0022), Vector2(0.0, 0.003)], 10, Color(0.70, 0.03, 0.04)); b.box("flat", Vector3(0, 0.0003, -0.012), Vector3(0.034, 0.0012, 0.0045), Color(0.90, 0.88, 0.84), "fblrt")
	_mark = BoneAttachment3D.new(); _mark.bone_name = "head"; main.player.rig.skel.add_child(_mark); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 25; m.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2 - 0.22), brow(main.player.rig)); _mark.add_child(m)
## The middle of the forehead, measured on the face itself.
static func brow(rig: CharacterRig) -> Vector3:
	var i := rig.skel.find_bone("head"); var o := rig.skel.get_bone_global_rest(i).origin; var best := Vector3(0, 0.052, 0.10); var z := -INF; var eye := INF
	for s in rig.mesh.mesh.get_surface_count():
		var v: PackedVector3Array = rig.mesh.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
		for p in v: var q := p - o; if absf(q.x) < 0.012 and q.y > 0.044 and q.y < 0.060 and q.z > z and q.z < 0.20: z = q.z; eye = q.y
	if z > -INF: best = Vector3(0, eye, z + 0.0015)
	return best
func give() -> void:
	if _free(): main.life.ask("Money box", "For the steps, the lamps and the free meal.", [10, 50, 100, 500].map(func(v): return ["₹%d" % v, _gave.bind(v)]) + [["Not now", main.life.close]])
func _gave(v: int) -> void:
	main.life.close(); if not main.life.pay(v, "Temple at the water"): return
	book().gave = int(book().gave) + v; stats.gave += v; Sfx.play("coin", -6); if v >= 50: Deeds.add(1)
	GameState.toast.emit("It falls into the box", "Nobody looks how much. Somebody will eat from it.")
func food() -> void:
	if not _free(): return
	if book().food: GameState.toast.emit("One leaf for everybody", "\"Tomorrow again, with more cashews!\""); return
	if not book().pray: GameState.toast.emit("First the prayer, then the rice", "The man with the big pot points at the shrine."); return
	main.life._do("eat", 5.0, func(): book().food = true; stats.ate += 1; main.life.eat(0.35, 14); GameState.toast.emit("Sweet pongal on a leaf", "Rice, jaggery, ghee, and one whole cashew."), Vector3.INF, n.rotation.y + PI)
func _process(dt: float) -> void:
	if n == null or main.state != main.PLAY: return
	var P: Player = main.player; var d := P.global_position.distance_to(n.global_position); n.visible = d < 430.0 and not DayNight.indoors
	if off and d > 60.0: wear(true); GameState.toast.emit("Your slippers", "Somebody ran after you with them.")
	if _dip >= 0.0: _sink(dt)
	if wet > 0.0: wet -= dt; _drops(P)
	elif _drip: _drip.emitting = false
	_slow -= dt; if _slow > 0.0: return
	_slow = 0.6; var h := GameState.hour; var on := d < 90.0 and n.visible and (h > 5.0 and h < 23.0)
	for i in folk.size(): var w := folk[i]; w.visible = on and (i == 0 or i % 2 == 1 or h > 6.0 and h < 11.0 or h > 16.0 and h < 20.0); w.set_process(w.visible and d < 70.0)
	if book().mark and (not is_instance_valid(_mark) or _mark.get_parent() != P.rig.skel): mark()      # new clothes, or a loaded game
	elif not book().mark and is_instance_valid(_mark): _mark.queue_free(); _mark = null
## Down, up, and again: the body goes under, the camera stays above the water.
func _sink(dt: float) -> void:
	_dip += dt; if main.life.busy.is_empty(): _dip = -1.0; return
	var u := fmod(_dip, 2.3) / 2.3; var deep := 0.95 * smoothstep(0.15, 0.42, u) * (1.0 - smoothstep(0.56, 0.85, u)); var p := at(bath.x, bath.y + 0.02 - deep, bath.z); main.life.busy.at = p; main.player.global_position = p
	var k := int(_dip / 2.3 + 0.55); if k > _dipped and k <= 3: _dipped = k; Sfx.play("splash", -8, 1.1 - 0.08 * k); main.life.busy.line = "%d of 3" % k
func _drops(P: Player) -> void:
	if _drip == null: _drip = WaterFx.drops(26, 0.5); _drip.emitting = false; n.add_child(_drip)
	_drip.emitting = true; _drip.global_position = P.global_position + Vector3.UP * 0.9
