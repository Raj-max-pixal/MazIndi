class_name RailGate extends Node3D
## Where a road crosses the railway on the level: a hut with its keeper, red and white arms over the whole road, a bell and red lamps.
## The arms fall when a train is near, cars and people on wheels wait, and after the last coach the road opens again.
const SEE := 260.0
static var at_edge := {}             # street -> [[metres along it, gate]]
static var all: Array = []           # {p, dir, half, w, e, on: [[line, s]], shut, node, arms, lamps}
static var shut_n := 0
var main: Node
var hubs: Hubs
var _scan: Array = []                # [line, s] still to look at
var _raw: Array = []
var _tick := 0.0
var _last: Array = []                # train, until the list is asked again
func open(h: Hubs) -> void:
	hubs = h; at_edge.clear(); for g in all: if is_instance_valid(g.node): g.node.queue_free()
	all.clear(); _raw.clear(); _scan.clear(); for L in h.lines: if L.k == "rail": _scan.append([L, 0.0])
func _look_along() -> void:      # a few hundred metres of rail in each picture until all is known
	var P := World.P; var n := 0
	while _scan.size() > 0 and n < 24:
		n += 1; var q: Array = _scan[0]; var L: Dictionary = q[0]; if q[1] > L.len: _scan.pop_front(); continue
		var c := Hubs.at(L, q[1]); q[1] += 5.0; var e := P.nearest(c[0], 5, 1); if e[0] < 0 or e[2] > 3.6 or P.ebridge(e[0]) and not P.sunk.has(e[0]) or P.ewidth(e[0]) < 3.4: continue
		var a := P.along(e[0], e[1]); if absf(a[1].dot(c[1])) > 0.86 or absf(a[0].y - c[0].y) > 2.2: continue
		var U: Vector3 = a[0]; var s := float(Hubs.project(L, U)[0]); if _raw.any(func(r): return r[0] == L and absf(r[1] - s) < 14.0): continue
		_raw.append([L, s, e[0], e[1], Hubs.at(L, s)[0], a[1]])
	if _scan.is_empty(): _group()
func _group() -> void:      # two tracks side by side have one gate
	for r in _raw:
		var g: Variant = null; for k in all: if k.p.distance_to(r[4]) < 22.0 and absf(k.dir.dot(r[5])) > 0.8: g = k; break
		if g == null: g = {"p": r[4], "dir": r[5], "pts": [], "on": [], "w": World.P.ewidth(r[2]), "e": [], "shut": false, "a": 0.0, "node": null, "broken": {}}; all.append(g)
		g.pts.append(r[4]); g.on.append([r[0], r[1]]); g.e.append([r[2], r[3]])
	for g in all:
		var m := Vector3.ZERO; for p in g.pts: m += p
		g.p = m / g.pts.size(); var h := 0.0; for p in g.pts: h = maxf(h, absf((p - g.p).dot(g.dir)))
		g["half"] = h + 4.6; for q in g.e:
			if not at_edge.has(q[0]): at_edge[q[0]] = []
			at_edge[q[0]].append([q[1], g])
## How fast a car on street e, s metres along it in its own direction, may go because of a closed gate.
static func hold(e: int, s: float, dirn: int) -> float:
	if shut_n == 0 or not at_edge.has(e): return 99.0
	var len: float = World.P.elen[e]; var best := 99.0
	for q in at_edge[e]:
		if not q[1].shut: continue
		var left: float = (q[0] if dirn > 0 else len - q[0]) - s - q[1].half - 2.2; if left > -1.6 and left < 40.0: best = minf(best, maxf(0.0, left) * 0.7)
	return best
func _process(dt: float) -> void:
	if hubs == null or World.P == null: return
	if _scan.size() > 0: _look_along(); return
	_tick -= dt; var eye: Vector3 = main.player.global_position
	if _tick <= 0.0:
		_tick = 0.25; shut_n = 0
		for g in all:
			var was: bool = g.shut; g.shut = false; for t in get_tree().get_nodes_in_group("trains"): if t is Train and t.k == "rail" and _comes(t, g): g.shut = true; break
			if g.shut: shut_n += 1
			var near: bool = g.p.distance_to(eye) < SEE; if near and g.node == null: _build(g)
			elif not near and g.node != null and g.p.distance_to(eye) > SEE + 30.0: g.node.queue_free(); g.node = null
			if g.shut and not was and g.node: Sfx.at("bell", g.p, 0, 1.2)
	for g in all:
		if g.node == null: continue
		g.a = move_toward(g.a, 0.0 if g.shut else 1.0, dt * 0.34); var blink := int(Time.get_ticks_msec() / 420) % 2
		for k in 2: if not g.broken.get(k, false): g.arms[k].rotation.z = g.a * 1.40
		for i in g.lamps.size(): g.lamps[i].visible = g.shut and i % 2 == blink
		if g.snd.playing != (g.shut and g.p.distance_to(eye) < 90.0): g.snd.playing = not g.snd.playing
		_rammed(g)
static func _comes(t: Train, g: Dictionary) -> bool:
	for q in g.on:
		if q[0] != t.L: continue
		var c: float = q[1] if t.dir > 0 else t.L.len - q[1]; var left: float = c - t.s; if left < 70.0 + t.speed * 13.0 and t.s - t.total < c + 9.0: return true
	return false
## Through a closed arm: it snaps, and the railway writes a bill.
func _rammed(g: Dictionary) -> void:
	var v: Vehicle = main.player.vehicle; if v == null or g.a > 0.25 or absf(v.speed) < 3.0: return
	var q: Vector3 = g.node.to_local(v.global_position); if absf(q.x) > g.w / 2 + 1.0: return
	for k in 2:
		if g.broken.get(k, false) or absf(q.z - (g.half if k == 0 else -g.half)) > v.size.z / 2: continue
		g.broken[k] = true; g.arms[k].rotation.z = 0.0; g.arms[k].rotation.y += 0.9; g.arms[k].position.y -= 0.75; Sfx.at("crash", v.global_position, -4, 1.3); v.speed *= 0.72; var fine := mini(1000, GameState.coins); GameState.coins -= fine; GameState.count("gatebroken"); GameState.toast.emit("You broke the railway gate", "The keeper writes down your number: ₹%d." % fine)
func _build(g: Dictionary) -> void:
	Watchdog.mark("railway gate"); var n := Node3D.new(); n.position = g.p; n.rotation.y = atan2(g.dir.x, g.dir.z); n.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(n); g.node = n; g["arms"] = []; g["lamps"] = []; g.broken = {}; g.a = 0.0 if g.shut else 1.0
	var b := MeshBuilder.new(); var hw: float = g.w / 2 + 0.5; var gy := func(x: float, z: float) -> float: var p := n.to_global(Vector3(x, 0, z)); return World.ground(p) - g.p.y
	for k in 2:
		var sg := 1.0 if k == 0 else -1.0; var z: float = g.half * sg; var x: float = -hw * sg; var y: float = gy.call(x, z)
		b.box("concrete", Vector3(x, y + 0.15, z), Vector3(0.8, 0.5, 0.8), Color(0.72, 0.70, 0.66), "fblrt"); b.box("paint", Vector3(x, y + 0.85, z), Vector3(0.34, 1.1, 0.34), Color(0.90, 0.62, 0.06), "fblrt"); b.box("paint", Vector3(-x, y * 0.0 + gy.call(-x, z) + 0.5, z), Vector3(0.14, 1.0, 0.14), Color(0.92, 0.92, 0.90), "fblrt")
		b.box("paint", Vector3(x, y + 1.9, z + sg * 0.3), Vector3(0.09, 3.8, 0.09), Color(0.86, 0.86, 0.84), "fblrt"); for i in 2: b.box("paint", Vector3(x, y + 3.25, z + sg * 0.36), Vector3(1.25, 0.17, 0.03), Color(0.95, 0.95, 0.93) if i == 0 else Color(0.78, 0.07, 0.06), "fblrtd") if i == 0 else b.box("paint", Vector3(x, y + 3.25, z + sg * 0.40), Vector3(0.17, 1.15, 0.03), Color(0.78, 0.07, 0.06), "fblrtd")
		b.box("paint", Vector3(x, y + 2.55, z + sg * 0.34), Vector3(0.80, 0.30, 0.06), Color(0.05, 0.05, 0.06), "fblrtd")
		for i in 2: var l := MeshInstance3D.new(); var lb := MeshBuilder.new(); lb.box("lampr", Vector3.ZERO, Vector3(0.20, 0.20, 0.05), Color(2.2, 0.15, 0.08), "fb"); l.mesh = lb.commit(); l.position = Vector3(x + (i * 2 - 1) * 0.22, y + 2.55, z + sg * 0.385); n.add_child(l); g.lamps.append(l)
		var arm := Node3D.new(); arm.position = Vector3(x, y + 1.12, z); arm.rotation.y = 0.0 if k == 0 else PI; n.add_child(arm); g.arms.append(arm); var ab := MeshBuilder.new(); var long: float = hw * 2 - 0.1; var bits := maxi(4, int(long / 0.7))
		for i in bits: ab.box("paint", Vector3((i + 0.5) * long / bits, 0, 0), Vector3(long / bits, 0.11, 0.09), Color(0.80, 0.06, 0.05) if i % 2 == 0 else Color(0.95, 0.94, 0.90), "fblrtd")
		ab.box("metal", Vector3(-0.45, 0, 0), Vector3(0.6, 0.34, 0.26), Color(0.20, 0.21, 0.23), "fblrtd"); ab.box("lampr", Vector3(long * 0.5, 0.0, 0.055 if k == 0 else 0.055), Vector3(0.24, 0.24, 0.02), Color(0.9, 0.08, 0.05), "fb")
		for i in int(long / 0.35): ab.box("metal", Vector3(0.3 + i * 0.35, -0.42, 0), Vector3(0.02, 0.76, 0.02), Color(0.75, 0.75, 0.74), "fblr")      # the short chains that keep the goats out
		var am := MeshInstance3D.new(); am.mesh = ab.commit(); arm.add_child(am); arm.rotation.z = g.a * 1.40
	var hx := 0.0; var side := 0.0; for sx in [1.0, -1.0]: for k in [1.0, -1.0]:      # the hut stands where nothing else is
		var q := n.to_global(Vector3(sx * (hw + 3.0), 0, k * (g.half + 2.6))); if side == 0.0 and not World.P.on_road(q, 1.6) and Nav.at(World.P, q) < 0: side = sx; hx = k
	if side != 0.0:
		var c := Vector3(side * (hw + 3.0), 0, hx * (g.half + 2.6)); var y: float = gy.call(c.x, c.z); var wall := Color(0.93, 0.78, 0.36)
		b.box("plaster", c + Vector3(0, y + 1.2, 0), Vector3(2.4, 2.6, 2.4), wall, "fblr"); b.box("concrete", c + Vector3(0, y + 2.58, 0), Vector3(3.0, 0.16, 3.0), Color(0.66, 0.64, 0.60), "fblrtd"); b.box("wood", c + Vector3(-side * 1.21, y + 0.98, 0.3), Vector3(0.05, 1.95, 0.85), Color(0.22, 0.36, 0.30), "lr"); b.box("glass", c + Vector3(-side * 1.21, y + 1.5, -0.7), Vector3(0.04, 0.7, 0.6), Color(0.3, 0.4, 0.45), "lr"); b.box("plaster", c + Vector3(0, y + 0.25, 0), Vector3(2.44, 0.7, 2.44), Color(0.55, 0.16, 0.12), "fblr")
		var sb := StaticBody3D.new(); sb.collision_layer = 16; sb.collision_mask = 0; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(2.4, 2.8, 2.4); cs.shape = bx; cs.position = c + Vector3(0, y + 1.3, 0); sb.add_child(cs); n.add_child(sb)
		var keeper := Cast.person(n, main, "man_shirt", n.to_global(Vector3(c.x - side * 1.75, y + 0.03, c.z - hx * 0.9)), 0.0, "look", "gate keeper", {"top": Color(0.16, 0.24, 0.42), "bottom": Color(0.14, 0.15, 0.20)}); keeper.yaw = -PI / 2 * side; keeper.rotation.y = keeper.yaw
		for sd in [1.0, -1.0]: var t := Label3D.new(); t.text = "LEVEL CROSSING No. %d" % (11 + absi(hash(g.p.snapped(Vector3.ONE))) % 180); t.font = Style.font(false, 800); t.font_size = 48; t.pixel_size = 0.0038; t.modulate = Color(0.10, 0.10, 0.12); t.outline_size = 0; t.shaded = true; t.double_sided = false; t.position = c + Vector3(0, y + 2.25, sd * 1.215); t.rotation.y = 0.0 if sd > 0 else PI; t.visibility_range_end = 45; n.add_child(t)
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = SEE; n.add_child(m); var s := AudioStreamPlayer3D.new(); s.stream = Sfx.stream("ring_bells"); s.unit_size = 6; s.max_distance = 90; s.volume_db = -10; s.position.y = 2.5; n.add_child(s); g["snd"] = s
