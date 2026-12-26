class_name BoxTower extends Node3D
## A cycle with a tower of boxes on the carrier. The tower swings like a pendulum that stands on its foot: bends, bumps and hard braking push it,
## and when it leans too far, boxes fall.
const FULL := 14
const SIZE := Vector3(0.52, 0.30, 0.42)
var main: Node
var cycle: Vehicle = null
var boxes := 0
var need := 6                        # fewer than this and the shopkeepers send you back
var th := 0.0                        # how far it leans, in radians
var om := 0.0
var stops: Array = []
var fell := 0
var brought := 0
var _rack: Node3D
var _m: Array[MeshInstance3D] = []
var _loose: Array = []               # boxes that fall: [node, velocity, spin, seconds]
var _said := 0.0
var _v0 := 0.0
var _yaw0 := 0.0
static var _mesh: Array = []
func arrive() -> void: _clear()
func tick() -> bool: return false
func spot(_n: String) -> Vector3: return main.missions.spot("clothes#1")
func _clear() -> void:
	for q in _loose: if is_instance_valid(q[0]): q[0].queue_free()
	_loose.clear(); _m.clear(); boxes = 0; th = 0.0; om = 0.0
	if is_instance_valid(cycle) and main.player.vehicle != cycle: main.vehicles.erase(cycle); cycle.queue_free()
	elif is_instance_valid(_rack): _rack.queue_free()
	cycle = null; _rack = null
static func box(i: int) -> Mesh:
	if _mesh.is_empty(): for k in 4:
		var b := MeshBuilder.new(); var c: Color = [Color(0.68, 0.50, 0.32), Color(0.60, 0.43, 0.27), Color(0.74, 0.58, 0.40), Color(0.64, 0.46, 0.30)][k]; b.box("cloth", Vector3(0, SIZE.y / 2, 0), SIZE * Vector3(0.98, 0.98, 0.98), c, "fblrtd"); b.box("signpaint", Vector3(0, SIZE.y / 2, 0), Vector3(SIZE.x * 1.0, SIZE.y * 1.0, 0.055), Color(0.80, 0.66, 0.42), "fblrt"); b.box("signpaint", Vector3(0.10, SIZE.y * 0.55, SIZE.z / 2), Vector3(0.16, 0.10, 0.008), [Color(0.75, 0.12, 0.08), Color(0.10, 0.32, 0.58), Color(0.12, 0.45, 0.22), Color(0.85, 0.55, 0.08)][k], "f"); _mesh.append(b.commit())
	return _mesh[i % 4]
func begin(_s: Dictionary) -> void:
	_clear(); fell = 0; var c := spot(""); var p := World.P.roadside(c, 1.0, 0.4); p.y = World.ground(p) + 0.1; var e := World.P.nearest(p, 8, 4); var yaw := 0.0; if e[0] >= 0: var d: Vector3 = World.P.along(e[0], e[1])[1]; yaw = atan2(d.x, d.z)
	cycle = Vehicle.make("cycle", Transform3D(Basis(Vector3.UP, yaw), p), Color(0.10, 0.16, 0.12)); cycle.spec = cycle.spec.duplicate(); cycle.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(cycle); main.vehicles.append(cycle); load_up(FULL)
	stops.clear(); for n in ["grocery#1", "pharmacy#1", "hotel#1"]: stops.append(main.missions.spot(n))
	stops.sort_custom(func(a, b): return a.distance_to(p) < b.distance_to(p)); brought = 0
func load_up(n: int) -> void:
	_rack = Node3D.new(); cycle.add_child(_rack); boxes = n; for i in n: var m := MeshInstance3D.new(); m.mesh = box(i * 7 + i / 3); m.visibility_range_end = 220; _rack.add_child(m); _m.append(m)
	_pose(cycle.sway())
## Two boxes on each floor at the bottom, then one: seven floors, taller than the rider.
func _pose(X: Transform3D) -> void:
	_rack.transform = X * Transform3D(Basis(), Vector3(0, 0.86, -0.62)); var y := 0.0; var x := 0.0; var a := 0.0
	for i in _m.size():
		var two := i < 8; var f := float(i / 2) if two else 4.0 + (i - 8); a = th * (0.25 + 0.16 * f); var side := (-0.5 if i % 2 else 0.5) * SIZE.x if two else 0.0
		_m[i].transform = Transform3D(Basis(Vector3.BACK, -a) * Basis(Vector3.UP, 0.06 * sin(i * 2.7)), Vector3(x, y, 0.02 * sin(i * 5.1)) + Basis(Vector3.BACK, -a) * Vector3(side, 0, 0)); if not two or i % 2: x += sin(a) * SIZE.y; y += cos(a) * SIZE.y
func _drop() -> void:
	if _m.is_empty(): return
	var m: MeshInstance3D = _m.pop_back(); boxes = _m.size(); fell += 1; var g := m.global_transform; m.reparent(main); m.global_transform = g; var r := cycle.global_basis.x * signf(th); _loose.append([m, r * 1.6 + Vector3(sin(cycle.rotation.y), 0, cos(cycle.rotation.y)) * cycle.speed * 0.6 + Vector3.UP * 0.8, Vector3(randf_range(-4, 4), randf_range(-2, 2), -4.0 * signf(th)), 0.0])
	th *= 0.55; om *= -0.3; Sfx.at("hit", g.origin, -4, 0.7); if _said <= 0: _said = 5.0; GameState.toast.emit("A box fell down!", "%d left. Slower in the bends." % boxes)
func _physics_process(dt: float) -> void:
	for q in _loose.duplicate():
		if not is_instance_valid(q[0]): _loose.erase(q); continue
		q[3] += dt; var n: MeshInstance3D = q[0]; var gy := World.ground(n.global_position); if q[3] < 6.0 and (n.global_position.y > gy + 0.02 or q[1].y > 0): q[1].y -= 9.8 * dt; n.global_position += q[1] * dt; n.global_basis = Basis.from_euler(q[2] * dt) * n.global_basis; if n.global_position.y <= gy: n.global_position.y = gy; q[1] = Vector3.ZERO; q[2] = Vector3.ZERO; n.global_basis = Basis(Vector3.UP, q[3] * 5.0); Sfx.at("step0", n.global_position, -2, 0.6)
		if q[3] > 25.0: n.queue_free(); _loose.erase(q)
	if not is_instance_valid(cycle) or not is_instance_valid(_rack): return
	_said -= dt; var v := cycle.speed; var w := angle_difference(_yaw0, cycle.rotation.y) / maxf(dt, 0.001); _yaw0 = cycle.rotation.y; var brake := absf(v - _v0) / maxf(dt, 0.001); _v0 = v; var tall := clampf(boxes / float(FULL), 0.15, 1.0)
	cycle.spec.top = lerpf(6.6, 4.6, tall); if v > cycle.spec.top: cycle.speed = move_toward(v, cycle.spec.top, 4 * dt)
	# the ropes pull it back up to a point; past that its own weight wins
	var lat := clampf(v * w, -7.0, 7.0); var a := -13.0 * th + 34.0 * th * th * th * 2.0 - 1.35 * om + lat * 0.62 * tall; if absf(v) > 0.6: a += sin(Time.get_ticks_msec() * 0.0021) * 0.55 * tall + (randf() - 0.5) * (1.5 + 0.5 * minf(brake, 12.0)) * tall
	om += a * dt; th = clampf(th + om * dt, -0.62, 0.62); if absf(th) > 0.46 and boxes > 0: _drop()
	if cycle.tipped != 0.0: while boxes > 0: _drop()
	_pose(cycle.sway())
	if absf(th) > 0.27 and _said <= 0: _said = 4.0; Voice.say(["The boxes! The boxes!", "Slowly, brother, slowly!", "It will fall!"][randi() % 3], 12, false, 0.9, false)
func step(s: Dictionary, _dt: float) -> int:
	if not is_instance_valid(cycle): return -1
	var P: Player = main.player
	if boxes < need - brought * 2: Tales.toast("Too many boxes are broken", "Go back. He packs the tower again and shakes his head.", true); return -1
	if P.vehicle != cycle: main.missions.marker = cycle.global_position; main.missions.objective.emit("Get on the loaded cycle", main.missions.mission().title); return 0
	var to: Vector3 = stops[brought]; main.missions.marker = to; main.missions.objective.emit("%s  %d of 3   Boxes %d   %s" % [s.objective, brought + 1, boxes, ["steady", "it sways", "careful!"][clampi(int(absf(th) * 7.0), 0, 2)]], main.missions.mission().title)
	if Vector2(to.x - cycle.global_position.x, to.z - cycle.global_position.z).length() < 11.0 and absf(cycle.speed) < 1.2:
		brought += 1; for i in mini(3, _m.size() - (0 if brought == 3 else 1)): var m: MeshInstance3D = _m.pop_back(); m.queue_free()
		boxes = _m.size(); Sfx.play("coin", -4); GameState.coins += 60 + boxes * 10; GameState.toast.emit("Three boxes delivered", "\"Nothing broken? I do not believe it!\""); if brought >= 3: return 1
	return 0
func stop() -> void:
	if is_instance_valid(cycle): for m in _m: m.queue_free()
	_m.clear(); boxes = 0
