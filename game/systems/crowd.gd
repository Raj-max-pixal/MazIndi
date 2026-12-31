class_name Crowd extends Node
## Everybody who is part of a scene and not a walker of the street (processions, dancers, stall people, people exercising, queues, parades) lives in the same world as the vehicles:
## they step aside for one that comes slowly and go back to their place when it has passed. Hit fast, a grown-up falls and is hurt like anybody else. Children always get away in time.
const HIT := 4.0                    # m/s: slower than this nobody falls
static var figs := {}               # every figure in the scene: rig -> true
static var near_: Array[Vector3] = []      # where the figures of scenes stand, for drivers
var main: Node
var hurt := 0                       # how many have fallen, for the tests
var _t := 0
var _cars: Array = []
var _mine := []
var _back := []
static func kid(r: CharacterRig) -> bool:
	if r.global_basis.get_scale().y < 0.86 or r.tints.get("kid", false) or r.has_meta("child"): return true
	var q := r.get_parent(); return q != null and (q.has_meta("child") or q.has_meta("kid"))
## Not a walker, not the player, nobody who sits in or on something that drives.
static func loose(r: CharacterRig) -> bool:
	if r.has_meta("loose"): return r.get_meta("loose")
	var q := r.get_parent(); var o := r.ride.is_empty(); while q and o: o = not (q is Npc or q is Player or q is Vehicle or q is TrafficCar or q is Responder or q is Errand or q is Train or q is CanvasLayer or q is SubViewport); q = q.get_parent()
	r.set_meta("loose", o); return o
func _physics_process(dt: float) -> void:
	_t += 1; if not World.P or main.state != main.PLAY: return
	var me: Vector3 = main.player.global_position; if _t % 20 == 0: _look(me)
	if _t % 2 or _mine.is_empty() and _back.is_empty(): return
	if _t % 6 == 0: _wheels(me)
	dt *= 2.0; var ps: Vehicle = main.player.vehicle
	for q: Variant in _mine:
		if not is_instance_valid(q): continue
		var r: CharacterRig = q; if not r.is_visible_in_tree() or not r.body.visible or r.has_meta("seat"): continue
		var off: Vector3 = r.aside; var home := r.global_position; var at := home + off; var want := Vector3.ZERO; var haste := 1.3; var k := kid(r)
		for c: Array in _cars:
			if not is_instance_valid(c[0]): continue
			var v: Node3D = c[0]
			var d := at - v.global_position; if absf(d.y) > 1.7 or d.length_squared() > 420.0: continue
			var f := Vector3(sin(v.rotation.y), 0, cos(v.rotation.y)); var s := f.cross(Vector3.UP); var sp: float = v.speed; var hx: float = c[1].x / 2; var hz: float = c[1].z / 2; var z := d.dot(f) * (1.0 if sp >= 0 else -1.0); var x := d.dot(s); var a := absf(sp)
			if v == ps and a > HIT and z > -hz and z < hz + 0.2 + a * dt and absf(x) < hx + 0.18 and not k and v.tipped == 0.0: _down(r, at, v, a); want = Vector3.INF; break
			if z < -hz - 0.4 or z > hz + 0.9 + a * (1.4 if k else (0.8 if a < HIT else (0.45 if r.get_instance_id() % 2 and not r.has_meta("dreams") else 0.0))) or absf(x) > hx + 0.95: continue
			var hd := home - v.global_position; var hs := hd.dot(s); var sd := signf(x) if absf(x) > 0.05 else (1.0 if r.get_instance_id() % 2 else -1.0); var to := hx + (0.75 if a < 1.0 else 1.05)
			if sd * hs < to: want = s * (sd * to - hs); haste = maxf(haste, 6.5 if k else (1.4 + a * 0.3 if a < HIT else 2.4))
			if Nav.at(World.P, home + want) >= 0: want = s * (-sd * to - hs) if Nav.at(World.P, home - s * (sd * to + hs)) < 0 else want * 0.6
		if want == Vector3.INF: continue
		if off == Vector3.ZERO and want == Vector3.ZERO: continue
		var n := off.move_toward(want, haste * dt); r.step_to(n, (n - off).length() / dt, dt); if n != Vector3.ZERO and not r in _back: _back.append(r)
	for i in range(_back.size() - 1, -1, -1):
		if not is_instance_valid(_back[i]): _back.remove_at(i); continue
		var r: CharacterRig = _back[i]; if r.aside == Vector3.ZERO: _back.remove_at(i)
		elif not r in _mine: r.step_to(Vector3.ZERO, 0.0, dt)
func _look(me: Vector3) -> void:
	_mine.clear(); near_.clear(); if me.y > 2000.0: return
	for r: CharacterRig in figs: if is_instance_valid(r) and r.is_inside_tree() and r.global_position.distance_squared_to(me) < 3600.0 and loose(r) and r.is_visible_in_tree() and r.body.visible: _mine.append(r); near_.append(r.global_position + r.aside)
func _wheels(me: Vector3) -> void:
	_cars.clear(); for v in main.vehicles: if is_instance_valid(v) and v.global_position.distance_squared_to(me) < 4200.0 and not v is Boat and not v is Aeroplane: _cars.append([v, v.size])
	for v in get_tree().get_nodes_in_group("traffic"): if v.global_position.distance_squared_to(me) < 4200.0 and "size" in v and "speed" in v: _cars.append([v, v.size])
## From here on it is a person like the others: lies there, is helped, limps, goes to hospital or dies.
func _down(r: CharacterRig, at: Vector3, v: Vehicle, a: float) -> void:
	var T: Traffic = main.traffic; var w: String = r.tints.get("who", {}).get("k", "man_shirt"); if not Npc.LOOKS.has(w): w = "man_shirt"
	var b := Brain.make(randi() & 0xffffff, World.P.head.state, "devotee"); b.look = w; b.tints = r.tints.duplicate(); var n := Npc.make(b); n.mgr = T; n.player = main.player; T.add_child(n); n.global_position = at; n._heading = r.global_rotation.y; n.rotation.y = n._heading; n.rig.scale = r.global_basis.get_scale(); n._resume(); T.people.append(n)
	r.body.hide(); r.set_meta("loose", false); if r.freight: r.freight.hide()
	n.struck(v.global_position, a, v.driver); v.speed *= 0.8; Sfx.play("hit", -3, 0.7); hurt += 1
	for q in _mine:      # the others get out of the way
		if is_instance_valid(q) and q != r and q.global_position.distance_squared_to(at) < 80.0 and q.speed < 0.1: q.flinch()
