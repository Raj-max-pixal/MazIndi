class_name HillTour extends Node3D
## Hill towns only: an open jeep, three guests, and three lookouts high on the real roads. At each of them you stop, and the valley is shown.
## The guests love the view and hate the bumps. The boards say how high the place really is.
const SHOT := 6.0
const LOOKS := ["woman_tee", "man_tee", "man_work"]
const GUESTS := [["Nisha", "woman"], ["Dev", "man"], ["Uncle Baby", "man"]]
const SAY := [["Nisha", "\"Stop, stop! Look, the whole valley!\""], ["Uncle Baby", "\"Fifty years ago I walked up here with a sack of tea on my back.\""], ["Dev", "\"My phone has no more space. I do not care. I only want to look.\""]]
const BUMP := ["\"Aiyo! My back!\"", "\"The jeep has springs? Where?\"", "\"My tea is on my shirt now.\""]
var main: Node
var n: Node3D = null
var owner_: Interior.Person = null
var stand := Vector3.INF
var car: Vehicle = null
var points: Array = []               # [place on the road, where it looks, height above the sea]
var at := 0
var bumps := 0
var tours := 0
var _guests: Array[CharacterRig] = []
var _lens: Camera3D = null
var _ft := 0.0
var _still := 0.0
func _ready() -> void: process_mode = Node.PROCESS_MODE_PAUSABLE
func on() -> bool: return main.tasks.job.get("k", "") == "hills"
func arrive() -> void:
	_film_end(); _drop(); if n: n.queue_free()
	n = null; owner_ = null; stand = Vector3.INF; points.clear(); var P := World.P; if P == null or P.head.kind != "hill": return
	_find_stand(); if stand != Vector3.INF: _build()
## Level ground beside a street close to where one arrives.
func _find_stand() -> void:
	var P := World.P; var c: Vector3 = main.spawn_point(); var stalls: Array = P.head.get("own", []) + P.head.get("civic", [])
	for i in 500:
		var a := i * 2.39996; var r := 14.0 + sqrt(i) * 9.0; var q := P.roadside(c + Vector3(cos(a), 0, sin(a)) * r, 1.0 if i % 2 else -1.0, 1.9); var e := P.nearest(q, 8, 2); if e[0] < 0 or q.distance_to(c) < 11.0 or P.ecls(e[0]) > 8 or P.ewidth(e[0]) < 4.5 or P.ebridge(e[0]): continue
		var y := P.height(q.x, q.z); var m: Vector3 = P.along(e[0], e[1])[0]; if absf(y - m.y) > 0.8: continue
		var bad := false; for k in 8: var w := q + Vector3(cos(k * PI / 4), 0, sin(k * PI / 4)) * 1.5; if absf(P.height(w.x, w.z) - y) > 0.4 or P.on_road(w, 0.1, -1, true) or Nav.at(P, w) >= 0 or Arrive.inside(P, w): bad = true; break
		if bad or stalls.any(func(z): return Vector2(z[0] - q.x, z[2] - q.z).length() < 7.5) or P.has_chunk(P.chunk_of(q)) and P.corners_near(P.chunk_of(q), Vector2(q.x, q.z), 2.0) > 0 or P.head.facilities.any(func(z): return Vector2(z.p[0] - q.x, z.p[2] - q.z).length() < 6.0) or main.fair.sites.any(func(s): return s.position.distance_to(q) < s.r + 3.0): continue
		var R := P.route(m, c); if R.size() < 2 or R[-1].distance_to(c) > 30.0: continue      # a lane without a way out is no place for a jeep
		stand = Vector3(q.x, y, q.z); _yaw = atan2(m.x - q.x, m.z - q.z); _road = m; _dir = P.along(e[0], e[1])[1]; return
var _yaw := 0.0
var _road := Vector3.ZERO
var _dir := Vector3.BACK
## How open the land is from here: [angle of the lowest far edge, its direction]. Below nought means you look down on it.
static func view(P: Place, q: Vector3) -> Array:
	var eye := q.y + 2.2; var best := 9.0; var to := 0.0
	for k in 16:
		var a := k * TAU / 16.0; var w := -9.0
		for s in 2: var b := a + (s - 0.5) * 0.36; for d in [14.0, 30.0, 60.0, 110.0, 180.0, 280.0]: var x := clampf(q.x + sin(b) * d, -P.R + 4, P.R - 4); var z := clampf(q.z + cos(b) * d, -P.R + 4, P.R - 4); w = maxf(w, (P.height(x, z) - eye) / d)
		if w < best: best = w; to = a
	return [best, to]
## The three best lookouts that a jeep can reach, far enough from each other.
func plan() -> Array:
	if points.size() > 0: return points
	var P := World.P; var L := []
	for e in P.elen.size():
		if P.ecls(e) > 8 or P.ebridge(e) or P.ewidth(e) < 3.4 or P.elen[e] < 12.0: continue
		var a := P.along(e, P.elen[e] * 0.5); var q: Vector3 = a[0]; var d := q.distance_to(stand); if d < 260.0 or d > 1150.0 or maxf(absf(q.x), absf(q.z)) > P.R - 90.0: continue
		var v := view(P, q); L.append([(q.y - stand.y) * 0.012 - v[0] * 4.0 - d * 0.0005, q, v[1]])
	L.sort_custom(func(x, y): return x[0] > y[0])
	for w in L:
		if points.size() >= 3: break
		if points.any(func(o): return o[0].distance_to(w[1]) < 240.0): continue
		var r := P.route(_road, w[1]); var l := 0.0; for i in range(1, r.size()): l += r[i].distance_to(r[i - 1])
		if r.size() < 2 or r[-1].distance_to(w[1]) > 25.0 or l > 3200.0: continue
		points.append([w[1], w[2], roundi(w[1].y)])
	points.sort_custom(func(x, y): return x[0].distance_to(stand) < y[0].distance_to(stand)); return points
func _build() -> void:
	n = Node3D.new(); n.position = stand; n.rotation.y = _yaw; add_child(n); n.reset_physics_interpolation(); main.fair.taken.append([stand, 2.4]); var b := MeshBuilder.new(); var W := Color(0.42, 0.28, 0.16)
	for x in [-1.05, 1.05]: b.lathe("wood", Vector3(x, 0, -0.75), [Vector2(0.06, -0.3), Vector2(0.05, 2.5)], 8, W)
	b.box("wood", Vector3(0, 2.02, -0.75), Vector3(2.4, 0.95, 0.07), Color(0.12, 0.30, 0.20), "fblrtd"); for y in [1.52, 2.52]: b.box("wood", Vector3(0, y, -0.73), Vector3(2.5, 0.07, 0.12), W, "fblrtd")
	b.box("wood", Vector3(-0.35, 0.44, -0.35), Vector3(1.3, 0.06, 0.38), W.lightened(0.1), "fblrtd"); for x in [-0.9, 0.2]: b.box("wood", Vector3(x, 0.20, -0.35), Vector3(0.07, 0.44, 0.32), W, "fblr")
	for i in 3: b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2 - 0.16 * i), Vector3(1.15 + 0.02 * i, 0.34 + i * 0.03, -0.52 + i * 0.22)); b.lathe("flat", Vector3.ZERO, [Vector2(0.20, -0.1), Vector2(0.33, -0.1), Vector2(0.36, 0.0), Vector2(0.33, 0.1), Vector2(0.20, 0.1), Vector2(0.20, -0.1)], 16, Color(0.06, 0.06, 0.06)); b.xf = Transform3D()
	Tales.mesh(n, b, 200); var B := Tales.body(n, 16); Tales.solid(B, Vector3(0, 1.2, -0.75), Vector3(2.3, 2.4, 0.15)); Tales.solid(B, Vector3(-0.35, 0.23, -0.35), Vector3(1.3, 0.46, 0.38))
	_text(n, "JEEP TO THE HILLS", Vector3(0, 2.20, -0.705), 0.0027, Color(1.0, 0.92, 0.66)); _text(n, "3 VIEW POINTS  ·  TEA  ·  FRESH AIR", Vector3(0, 1.86, -0.705), 0.0015, Color(0.92, 0.95, 0.88))
	owner_ = Tales.who(n, main.player, Vector3(0.45, 0, 0.35), 0.0, "man_work", "akimbo", {"top": Color(0.30, 0.38, 0.24)}); Tales.use(n, Vector3(0.45, 0, 1.0), "Drive guests to the view points", ask)
static func _text(to: Node3D, t: String, p: Vector3, px: float, c: Color) -> Label3D:
	var l := Label3D.new(); l.text = t; l.font = Style.font(false, 800); l.font_size = 72; l.pixel_size = px; l.position = p; l.modulate = c; l.outline_size = 0; l.double_sided = false; l.visibility_range_end = 70; to.add_child(l); return l
func ask() -> void:
	main.life.ask("Jeep owner", "\"My knees are finished, but the jeep is not. Three guests want to see the hills. Three view points, then home. They pay for a quiet ride, not for a fast one.\"", [["I drive them", func(): main.life.close(); begin()], ["Another day", func(): main.life.close()]])
func begin() -> bool:
	var T: Tasks = main.tasks; if T.busy() or stand == Vector3.INF or plan().size() < 2: return false
	if World.night > 0.5: GameState.toast.emit("Jeep owner", "At night you see nothing up there but your own breath."); return false
	_drop(); car = Vehicle.make("jeep", Transform3D(Basis(Vector3.UP, atan2(_dir.x, _dir.z)), _road + _dir.cross(Vector3.UP).normalized() * -0.6 + Vector3.UP * 0.2), Color(0.20, 0.33, 0.22)); car.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(car); main.vehicles.append(car)
	main.player.enter_vehicle(car); for i in 3: var r := CharacterRig.make(LOOKS[i], Tales.col(LOOKS[i], 311 + i * 7)); Seats.put(car, r); _guests.append(r)
	T.job = {"k": "hills", "who": null, "title": "Jeep to the hills", "pay": 0, "left": -1.0}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); at = 0; bumps = 0; _still = 0.0; _out = 0.0; _next(); GameState.toast.emit("Uncle Baby", "\"Slowly, slowly. The hills do not run away.\""); return true
var _out := 0.0
func _next() -> void:
	var T: Tasks = main.tasks; var home := at >= points.size(); var to: Vector3 = _road if home else points[at][0]; T._point(to); main.way = World.P.route(car.global_position, to); T._say("Bring the guests back to the jeep stand" if home else "View point %d of %d, %d m above the sea" % [at + 1, points.size(), points[at][2]])
func work(dt: float) -> void:
	var T: Tasks = main.tasks; if not is_instance_valid(car): _film_end(); T._end(false, "The jeep is gone."); return
	if _lens: _run(dt); return
	if main.player.vehicle != car:
		_out += dt; if _out > 25.0: T._end(false, "The guests called another jeep."); _later()
		return
	_out = 0.0; if car.get("bumped_") == true:
		car.bumped_ = false; bumps += 1; for r in _guests: if is_instance_valid(r): r.flinch()
		GameState.toast.emit(GUESTS[bumps % 3][0], BUMP[bumps % 3])
	_still = _still + dt if absf(car.speed) < 0.8 and T._gap(T.job.to) < 12.0 else 0.0; if _still < 0.4: return
	_still = 0.0
	if at < points.size(): _film()
	else: var pay := maxi(150, 260 + 110 * points.size() - bumps * 25); T.job.pay = pay; tours += 1; GameState.count("hills"); _off(); T._end(true, "\"%s\"" % ("Not one bump! Come and live with us." if bumps == 0 else "A beautiful day. My back will remember it too.")); _later()
## The valley, slowly from one side to the other.
func _film() -> void:
	_ft = 0.0; _lens = Camera3D.new(); _lens.fov = 58; _lens.near = 0.1; _lens.far = 4000; add_child(_lens); _lens.current = true; _run(0.0); main.cam.active = false; main.hud.visible = false; GameInput.enabled = false; Sfx.play("objective", -10)
func _run(dt: float) -> void:
	_ft += dt; if _ft > SHOT or _ft > 0.6 and Input.is_action_just_pressed("interact"): var q: Array = SAY[at % 3]; _film_end(); at += 1; GameState.toast.emit(q[0], q[1]); _next(); return
	var k := smoothstep(0.0, 1.0, _ft / SHOT); var a: float = points[at][1] + lerpf(0.55, -0.55, k); var p: Vector3 = points[at][0] + Vector3(sin(points[at][1]), 0, cos(points[at][1])) * (3.0 + k); p.y = maxf(World.ground(p), points[at][0].y) + 2.6 + 1.2 * k
	_lens.look_at_from_position(p, p + Vector3(sin(a), -0.17, cos(a)) * 10.0, Vector3.UP)
func _film_end() -> void:
	if _lens == null: return
	_lens.queue_free(); _lens = null; GameInput.enabled = true; main.cam.active = true; main.hud.visible = true; main.cam.cam.current = true; main.cam.snap()
func _off() -> void:
	for r in _guests: if is_instance_valid(r): r.queue_free()
	_guests.clear()
func _later() -> void: _off(); var c := car; car = null; main.get_tree().create_timer(30.0, false).timeout.connect(_take.bind(c))      # the owner drives it away when nobody sits in it
func _take(c: Variant) -> void: if is_instance_valid(c) and main.player.vehicle != c: main.vehicles.erase(c); c.queue_free()
func _drop() -> void:
	_off(); if is_instance_valid(car) and main.player.vehicle != car: _take(car)
	car = null
func _process(_dt: float) -> void:
	if car and not on(): _film_end(); _later()      # the job was given up
