class_name StreetRun extends Node3D
## A vehicle that comes along the real streets because somebody ordered it: keeps left, waits behind others, stops at the kerb.
var main: Node
var kind := "bike"
var top := 11.5
var way := PackedVector3Array()
var len := 0.0
var at := 0.0
var v := 0.0
var hold := true                 # stands until it is sent
var kerb := 1.5                  # metres from the middle of the street at the end of the way
var size := Vector3.ONE
var skip: Array = []             # nobody here is in the way
var _stuck := 0.0
var _still := 0.0
static func make(m: Node, k: String, tint: Color) -> StreetRun:
	var r := StreetRun.new(); r.main = m; r.kind = k; r.size = Vehicle.SPECS[k].size; r.add_child(Vehicle.model(k, tint)); r.top = 11.5 if r.two() else 12.5; m.add_child(r); return r
func two() -> bool: return size.x < 1.1
## A street way to a place from somewhere out of sight. Empty when no street leads there.
static func way_to(me: Vector3, least := 110.0, most := 750.0, from := Vector3.INF) -> PackedVector3Array:
	var P := World.P; var n := P.nearest(me, 9, 2); if n[0] < 0 or n[2] > 70.0: return PackedVector3Array()
	var tries := [from] if from != Vector3.INF else []
	for k in 16: tries.append(me + Vector3(cos(k * 2.4), 0, sin(k * 2.4)) * (least + 80.0 + k * 9.0))
	for s: Vector3 in tries:
		if absf(s.x) > P.R - 30 or absf(s.z) > P.R - 30: continue
		var w := P.route(s, me); var L := long(w); if w.size() < 2 or L < least or L > most or w[0].distance_to(me) < least * 0.6: continue
		var spot: Vector3 = P.along(n[0], n[1])[0]; if w[-1].distance_to(spot) > 2.0 and w[-1].distance_to(me) > 9.0: w.append(spot)
		return w
	return PackedVector3Array()
static func long(w: PackedVector3Array) -> float:
	var L := 0.0; for i in range(1, w.size()): L += w[i - 1].distance_to(w[i])
	return L
func send(w: PackedVector3Array, fresh := true) -> void:
	way = w; len = long(w); at = 0.0; hold = false; _stuck = 0.0; _still = 0.0; var n := World.P.nearest(w[-1], 9, 2); kerb = clampf(World.P.ewidth(n[0]) / 2 - size.x / 2 - 0.35, 1.5, 6.0) if n[0] >= 0 else 1.5
	if fresh: v = 0.0; _place(0.0)
func there() -> bool: return not hold and (len - at < 1.0 or len - at < 14.0 and _still > 1.2)
func left() -> float: return maxf(0.0, len - at)
## Drives on, out of sight, and is gone.
func away() -> void:
	var d := global_basis.z; var n := World.P.route(global_position, global_position + d * 240.0); if n.size() < 2: n = PackedVector3Array([global_position, global_position + d * 60.0])
	n[0] = global_position - d.cross(Vector3.UP) * -1.5; send(n, false); set_meta("away", true)
func point(s: float) -> Array:
	for i in range(1, way.size()):
		var d := way[i] - way[i - 1]; d.y = 0; var L := d.length(); if s <= L or i == way.size() - 1: return [way[i - 1] + d * clampf(s / maxf(L, 0.01), 0, 1), d / maxf(L, 0.01)]
		s -= L
	return [way[0], Vector3.FORWARD]
func _place(dt: float) -> void:
	var a := point(at); var ahead := point(minf(at + 4.0 + size.z * 0.5, len)); var d: Vector3 = (ahead[0] - a[0]) * Vector3(1, 0, 1); d = d.normalized() if d.length() > 0.2 else a[1]; var off := lerpf(kerb, 1.5 if two() else 1.75, smoothstep(2.0, 16.0, len - at)) if not has_meta("away") else 1.6; var p: Vector3 = a[0] - d.cross(Vector3.UP) * off
	var yaw := atan2(d.x, d.z); var was := rotation.y; rotation.y = lerp_angle(was, yaw, 1.0 if dt == 0.0 else 1.0 - exp(-(6.0 if two() else 3.4) * dt)); var y := World.ground(p); var z := size.z * 0.34; var f := World.ground(p + d * z); var r := World.ground(p - d * z)
	if dt == 0.0: global_position = Vector3(p.x, y, p.z)
	else: var q := global_position.lerp(Vector3(p.x, y, p.z), 1.0 - exp(-9.0 * dt)); global_position = Vector3(q.x, maxf(q.y, World.ground(q)), q.z)
	rotation.x = lerp_angle(rotation.x, -atan2(f - r, z * 2.0), 1.0 if dt == 0.0 else 1.0 - exp(-8.0 * dt)); if two(): rotation.z = clampf(-wrapf(yaw - was, -PI, PI) * v * 0.10, -0.35, 0.35)
## Metres of free street ahead, up to 12. Nobody is run over.
func free_() -> float:
	var f := global_basis.z; var p := global_position; var best := 12.0; var L: Array = main.vehicles + get_tree().get_nodes_in_group("traffic") + [main.player]
	for q in L: if is_instance_valid(q) and q is Node3D and q != self and not q in skip: var d: Vector3 = q.global_position - p; if absf(d.y) < 2.0 and d.length() < 16.0: var z := d.dot(f); var x := absf(d.dot(f.cross(Vector3.UP))); var hz: float = q.size.z / 2 if "size" in q else 0.3; if z > 0.5 and x < size.x / 2 + 0.75 + (q.size.x / 2 if "size" in q else 0.0) * 0.6: best = minf(best, z - hz - size.z / 2)
	return best
func _physics_process(dt: float) -> void:
	if main.state != main.PLAY: return
	if hold: v = 0.0; return
	var rest := len - at; var fr := free_(); _stuck = _stuck + dt if fr < 1.0 and rest > 4.0 else 0.0; if _stuck > 9.0: fr = 12.0      # squeezes past, as they do
	var want := minf(top, sqrt(maxf(0.0, 6.0 * (rest if not has_meta("away") else 40.0)))); want = minf(want, maxf(0.0, fr - 0.8) * 1.3)
	var bend: float = absf(wrapf(atan2(point(minf(at + 9.0, len))[1].x, point(minf(at + 9.0, len))[1].z) - rotation.y, -PI, PI)); want = minf(want, lerpf(top, 4.5, clampf(bend / 1.2, 0, 1)))
	v = move_toward(v, want, dt * (3.0 if want > v else 6.5)); at = minf(at + v * dt, len); _still = _still + dt if v < 0.2 else 0.0; _place(dt)
	if has_meta("away") and (len - at < 0.5 or global_position.distance_to(main.player.global_position) > 130.0): queue_free()
