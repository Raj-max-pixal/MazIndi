class_name Valet extends Node3D
## You call your own vehicle by phone, and it comes: a man from the garage drives it along the streets to you, you hear it before you see it. He gets out, gives you the keys and walks home.
const SPEED := 11.0
const FROM := 150.0
var main: Node
var v: Vehicle
var way := PackedVector3Array()
var man: Npc
var stats := {"came": 0}
var _s := 0.0
var _long := 0.0
var _v := 0.0
var _snd := AudioStreamPlayer3D.new()
var _rig: CharacterRig
var _go := 0.0
func _ready() -> void: _snd.unit_size = 6.0; _snd.max_distance = 170.0; _snd.volume_db = -4.0; add_child(_snd)
func on() -> bool: return is_instance_valid(v)
func arrive() -> void: v = null; _snd.stop(); way = PackedVector3Array(); if is_instance_valid(man): man.remove_meta("keep")
## False when no street leads here: then it stands at the side of the road as before.
func bring(car: Vehicle) -> bool:
	if car == null or car is Boat or car is Horse or car is Aeroplane or Vehicle.SPECS[car.kind].seat == null: return false
	var P := World.P; var end := car.global_position; var yaw := car.global_rotation.y; way = PackedVector3Array(); for i in 10:
		var a := i * 2.4 + float(car.get_instance_id() % 7); var far := World.clamp_pos(end + Vector3(cos(a), 0, sin(a)) * FROM); var e := P.nearest(far, 8, 4); if e[0] < 0 or P.ewidth(e[0]) < car.size.x + 1.4: continue
		var w := P.route(P.along(e[0], e[1])[0], end); if w.size() < 2: continue
		var n := 0.0; for j in range(1, w.size()): n += w[j].distance_to(w[j - 1])
		if n < 70.0 or n > 420.0: continue
		way = _left(w, P, car.size.x); way.append(end); break
	if way.size() < 3: return false
	_long = 0.0; for j in range(1, way.size()): _long += way[j].distance_to(way[j - 1])
	v = car; v.set_meta("end", [end, yaw]); v.set_physics_process(false); v.collision_layer = 0; _s = 0.0; _v = 0.0; var g := RandomNumberGenerator.new(); g.seed = hash(GameState.day + int(end.x)); _rig = CharacterRig.make("man_work", {"skin": Npc.SKINS[g.randi() % 4], "top": Color(0.16, 0.30, 0.50)}); v.add_child(_rig); var seat: Vector3 = v.spec.seat; _rig.position = seat; _rig.sit = 1.0; _rig.act = "wheel" if v.size.x > 1.0 else "ride"; _rig.set_meta("valet", 1); _rig.animate(0.05)
	_snd.stream = Sfx.stream(v.spec.engine); _snd.play(); _put(0.0); GameState.toast.emit("Your %s is on its way" % v.spec.name, "%d m. You will hear it." % int(_long)); return true
static func _left(w: PackedVector3Array, _P, wide: float) -> PackedVector3Array:
	var o := PackedVector3Array(); for i in w.size():
		var d := (w[mini(i + 1, w.size() - 1)] - w[maxi(i - 1, 0)]) * Vector3(1, 0, 1); d = d.normalized() if d.length() > 0.1 else Vector3.FORWARD; o.append(w[i] - d.cross(Vector3.UP) * clampf(2.4 - wide * 0.5, 0.4, 1.7))
	return o
func _at(s: float) -> Array:
	for j in range(1, way.size()):
		var L := way[j].distance_to(way[j - 1]); if s <= L or j == way.size() - 1: return [way[j - 1].lerp(way[j], clampf(s / maxf(L, 0.01), 0, 1)), (way[j] - way[j - 1]) * Vector3(1, 0, 1)]
		s -= L
	return [way[0], Vector3.FORWARD]
func _put(dt: float) -> void:
	var a := _at(_s); var b := _at(minf(_s + 3.0, _long)); var p: Vector3 = a[0]; var d: Vector3 = (b[0] - p) * Vector3(1, 0, 1); if d.length() < 0.3: d = a[1]
	var y := World.surface(p + Vector3.UP * 1.0, 1.6, 6.0); p.y = (y if y != INF else World.ground(p)) + 0.02; v.global_position = p; v.rotation.y = lerp_angle(v.rotation.y, atan2(d.x, d.z), 1.0 if dt == 0.0 else 1.0 - exp(-5.0 * dt)); for w in v._wheels: v.spin(w, _v * dt, 0.0, v._fork)
	if dt == 0.0: v.reset_physics_interpolation()
func _physics_process(dt: float) -> void:
	if not is_instance_valid(v): v = null; return
	if main.player.vehicle == v: _over(false); return
	var left := _long - _s; var want := minf(SPEED, 1.2 + left * 0.55); var f := Vector3(sin(v.rotation.y), 0, cos(v.rotation.y)); for c in main.traffic.cars: if is_instance_valid(c) and left > 6.0: var q: Vector3 = c.global_position - v.global_position; if q.length() < 11.0 and q.dot(f) > 1.0 and absf(q.dot(f.cross(Vector3.UP))) < 1.6: want = minf(want, c.speed * 0.8 + 0.8)
	if (main.player.global_position - v.global_position).dot(f) > 0.0 and main.player.global_position.distance_to(v.global_position) < 6.0 and left > 4.0 and absf((main.player.global_position - v.global_position).dot(f.cross(Vector3.UP))) < 1.5: want = 0.0
	_v = move_toward(_v, want, dt * (4.0 if want > _v else 9.0)); _s += _v * dt; _put(dt); _snd.global_position = v.global_position; _snd.pitch_scale = 0.75 + _v / 22.0 * 1.25; if v._lamp: v._lamp.visible = World.night > 0.4
	if _s >= _long - 0.15: _over(true)
func _over(out: bool) -> void:
	var e: Array = v.get_meta("end"); v.remove_meta("end"); if out: v.global_position = e[0]; v.rotation.y = e[1]
	v.collision_layer = 8; v.speed = 0.0; v.set_physics_process(true); if is_instance_valid(_rig): _rig.queue_free()
	_snd.stop(); Sfx.at("door", v.global_position, -4); stats.came += 1; if v._lamp: v._lamp.visible = false
	var b := Brain.make(hash("valet") & 0xffffff, World.P.head.state, "labourer"); b.look = "man_work"; var side: Vector3 = v.global_basis.x * (v.size.x * 0.5 + 0.7); var p := v.global_position + side; p.y = World.ground(p + Vector3.UP) + 0.05; if Nav.at(World.P, p) >= 0: p = v.global_position - side
	var n: Npc = main.force.step_out(b, p); if n: n.bark(["Your keys, boss. She runs like butter.", "Here it is. I only scratched... nothing. I scratched nothing.", "Washed it, too. Almost."][randi() % 3], 4.0); man = n
	Sfx.play("horn_beep", -12); GameState.toast.emit(v.spec.name, "It stands beside you. F to drive."); v = null
