class_name Reel extends Node
## The film camera, F6: you play on, and the picture is cut like a film. Low from the side of the road, round you, close on the face, past a trunk,
## through palm leaves, over a fire, beside the wheel, from a roof. A shot that sees nothing of you is cut at once. F9 records it.
const WALK := ["drain", "circle", "trunk", "face", "leaves", "fire", "roof", "back"]
const RIDE := ["drain", "wheel", "leaves", "front", "roof", "circle", "trunk", "chase"]
var main: Node
var on := false
var kind := ""
var seen := {}                     # kind -> how often
var blind := 0.0                   # seconds the last shot saw nothing of you
var _n := 0
var _left := 0.0
var _t := 0.0
var _p := Vector3.ZERO             # where the camera stands, in the world or beside you
var _a := 0.0
var _side := 1.0
var _r := RandomNumberGenerator.new()
func _ready() -> void: process_priority = 15; process_mode = PROCESS_MODE_PAUSABLE
func can() -> bool: return main.state == main.PLAY and main.cam.active and main.player.air == null and not main.life.room and not main.life.asking() and main.player.visible
func toggle() -> void:
	if on: end(); return
	if not can(): GameState.toast.emit("Film camera", "Out in the street, on foot or in a vehicle."); return
	on = true; seen = {}; _n = _r.randi() % 3; _left = 0.0; GameState.toast.emit("Film camera", "Just play. F6 ends it, F9 records it.")
func end() -> void:
	on = false; kind = ""; if main.film.last == "reel": main.film.stop()
func _unhandled_input(e: InputEvent) -> void: if e.is_action_pressed("cine"): toggle()
func target() -> Vector3: var v: Vehicle = main.player.vehicle; return v.global_position + Vector3.UP * minf(1.0, v.size.y * 0.55) if v else main.player.global_position + Vector3.UP * 1.25
func _dir() -> Vector3: var v: Vehicle = main.player.vehicle; return v.global_basis.z * (-1.0 if v.speed < -1.0 else 1.0) if v else Vector3(sin(main.player.heading), 0, cos(main.player.heading))
func _pace() -> float: return absf(main.player.vehicle.speed) if main.player.vehicle else Vector2(main.player.velocity.x, main.player.velocity.z).length()
## The nearest tree ahead: [foot, kind, height factor]. Kind 2 is a palm.
func _tree(c: Vector3, palm: bool) -> Array:
	var P := World.P; var best := 30.0; var o := []; var d := _dir(); var done := {}
	var L := PackedInt32Array()
	for m in 9:
		var w := c + Vector3(m % 3 - 1, 0, m / 3 - 1) * 30.0; var ck := P.chunk_of(w); if not P.has_chunk(ck) or done.has(ck): continue
		done[ck] = true; var sp := P.span("tree", ck); for j in range(sp.x, sp.x + sp.y): L.append(j * 5)
	for i in L:
		if P.trees[i + 4] <= 0.0 or absf(P.trees[i] - c.x) > 30.0 or absf(P.trees[i + 2] - c.z) > 30.0 or (int(P.trees[i + 3]) == 2) != palm or int(P.trees[i + 3]) > 4: continue
		var q := Vector3(P.trees[i], P.trees[i + 1], P.trees[i + 2]); var far := Vector2(q.x - target().x, q.z - target().z).length(); var g := far - 4.0 * (q - target()).normalized().dot(d); if g < best and far > 2.0: best = g; o = [q, int(P.trees[i + 3]), P.trees[i + 4]]
	return o
func _fire(c: Vector3) -> Vector3:
	for k in ["fire", "campfire"]: for n in get_tree().get_nodes_in_group(k): if n is Node3D and n.is_visible_in_tree() and n.global_position.distance_to(c) < 9.0 and n.global_position.distance_to(c) > 1.2: return n.global_position
	return Vector3.INF
func _ok(p: Vector3, c: Vector3) -> bool: return p.y > World.surface(p, 1.5, 14.0) + 0.05 and main.film.clear_(c, p)
## Finds the place for one kind of shot. false = it does not work here.
func _try(k: String) -> bool:
	var c := target(); var d := _dir(); var s := d.cross(Vector3.UP).normalized(); var v: Vehicle = main.player.vehicle; var ahead := clampf(_pace() * 2.2, 3.5, 34.0); _a = atan2(d.x, d.z) + 0.6 * _side
	match k:
		"drain":
			for q in [[1.0, 1.0], [-1.0, 1.0], [0.3, 1.0], [0.6, 0.6], [-0.6, 0.6]]: _p = c + d * ahead * float(q[1]) + s * _side * float(q[0]) * (2.6 if v == null else 3.6); _p.y = World.surface(_p, 2.0, 6.0) + 0.16; if _ok(_p, c): return true
			return false
		"trunk", "leaves":
			var t := _tree(c + d * ahead * 0.5, k == "leaves"); if t.is_empty(): return false
			var q: Vector3 = (t[0] - c) * Vector3(1, 0, 1); if q.length() < (8.0 if k == "leaves" else 2.0): return false
			q = q.normalized(); _p = t[0] + q * (2.7 if k == "trunk" else 2.6) + q.cross(Vector3.UP) * (1.05 if k == "trunk" else 1.7) * _side; _p.y = t[0].y + (1.35 if k == "trunk" else 7.0 * float(t[2])); return _ok(_p, c)
		"fire": var f := _fire(c); if f == Vector3.INF: return false
		"roof":
			for q in [[7.0, 9.0], [4.0, 10.0], [1.5, 8.0]]: _p = c + d * ahead * 0.6 + s * _side * float(q[0]) + Vector3.UP * float(q[1]); if _ok(_p, c): return true
			return false
		"back", "chase", "front", "circle", "wheel", "face": return _ok(_at(k), c)
	if k == "fire": var f2 := _fire(c); _p = f2 + ((f2 - c) * Vector3(1, 0, 1)).normalized() * 1.5 + Vector3.UP * 0.75; return _ok(_p, c)
	return true
## Shots that go along with you.
func _at(k: String) -> Vector3:
	var c := target(); var d := _dir(); var s := d.cross(Vector3.UP).normalized(); var v: Vehicle = main.player.vehicle; var z: Vector3 = v.size if v else Vector3(0.6, 1.7, 0.6)
	match k:
		"circle": var r := 2.9 if v == null else z.z * 0.5 + 3.4; return c + Vector3(sin(_a), 0.16, cos(_a)) * r
		"face": return c + Vector3.UP * 0.33 + d * 0.95 + s * _side * 0.42
		"back": return c - d * 2.6 + s * _side * 0.9 - Vector3.UP * 0.75
		"chase": return c - d * (z.z * 0.5 + 3.0) + s * _side * 1.6 - Vector3.UP * 0.35
		"front": return c + d * (z.z * 0.5 + 2.4) + s * _side * 1.2 - Vector3.UP * 0.30
		"wheel": return c - d * (z.z * 0.5 + 0.35) + s * _side * (z.x * 0.5 + 0.75) - Vector3.UP * 0.42
	return _p
func _look() -> Vector3:
	var c := target(); var v: Vehicle = main.player.vehicle
	match kind:
		"face": return c + Vector3.UP * 0.36
		"wheel": return c + _dir() * 2.4
		"drain": return c + Vector3.UP * (0.0 if v else -0.1)
	return c
const LENS := {"face": 34.0, "drain": 52.0, "trunk": 40.0, "leaves": 46.0, "roof": 46.0, "wheel": 62.0, "circle": 50.0, "chase": 58.0, "front": 52.0, "back": 52.0, "fire": 44.0}
func next() -> void:
	var L: Array = RIDE if main.player.vehicle else WALK
	for i in L.size():
		_n += 1; var k: String = L[_n % L.size()]; if k == "face" and _pace() > 3.5 or k == kind: continue
		_side = -1.0 if _r.randf() < 0.5 else 1.0
		var good := _try(k); if not good: _side = -_side; good = _try(k)
		if not good and k == "circle": for j in 6: if not good: _a += TAU / 7.0; good = _ok(_at(k), target())
		if good: kind = k; seen[k] = seen.get(k, 0) + 1; _t = 0.0; blind = 0.0; _left = _r.randf_range(3.6, 5.4); return
	kind = ""; _left = 0.6; main.film.stop()      # no place for a camera here: the normal view for a moment
func _process(dt: float) -> void:
	if not on: return
	if not can(): end(); return
	_t += dt; _left -= dt; if _left <= 0.0: next()
	if kind == "": return
	_a += dt * 0.30 * _side; var c := target(); var p := _at(kind); var fixed := kind in ["drain", "trunk", "leaves", "roof", "fire"]; if kind == "trunk": p += (c - _p).cross(Vector3.UP).normalized() * _side * (_t - 2.0) * 0.16
	if kind == "fire": p += Vector3.UP * _t * 0.05
	var see: bool = main.film.clear_(c, p); blind = 0.0 if see else blind + dt; if blind > 0.45 or fixed and p.distance_to(c) > 46.0 or not fixed and p.y < World.surface(p, 1.5, 6.0) + 0.06: next(); return
	var to := _look(); if p.distance_to(to) < 0.2: return
	var fov: float = LENS[kind]; if fixed: fov = clampf(fov * 9.0 / maxf(p.distance_to(c), 9.0) + 8.0, 22.0, fov)      # far away the lens comes closer
	main.film.shot(Transform3D(Basis.looking_at(to - p, Vector3.UP), p), fov, 0.5, "reel"); main.film.shots -= 1
