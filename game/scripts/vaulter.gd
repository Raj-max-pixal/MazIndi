class_name Vaulter
## What a body does with the things in its way.
## vault: over a low wall or railing, one hand on the top, the legs go over to the side, down into the knees, up again.
## climb: up something as high as 2.35 m: a compound wall, a bonnet, the roof of a car, a stall. Both hands on the edge, pull, push, a knee over; then stand on it, or down on the other side when it is too thin to stand on.
## roll: down from high while running: over the shoulder and on.
const HIGH := 2.35
const LONG := 0.92
var t := -1.0
var from := Vector3.ZERO
var to := Vector3.ZERO
var top := Vector3.ZERO
var dir := Vector3.ZERO
var pace := 0.0
var count := 0
var _landed := false
var kind := "vault"
var long := LONG
var over_ := false                  # climbed over, not onto
var on_: Node3D = null              # what is climbed may drive away: everything moves with it
var _x0 := Transform3D()
var _y0 := 0.0
func climb(p: Player, d: Vector3) -> bool:
	var sp := p.get_world_3d().direct_space_state; var ray := func(a: Vector3, b: Vector3) -> Dictionary: var q := PhysicsRayQueryParameters3D.create(a, b, 25); q.exclude = [p.get_rid()]; return sp.intersect_ray(q)
	var o := p.global_position; var low := {}; for h in [0.6, 0.85, 1.25, 1.7, 2.05]: if low.is_empty(): low = ray.call(o + Vector3.UP * h, o + Vector3.UP * h + d * 1.0); if not low.is_empty() and (absf(low.normal.y) > 0.72 or (low.normal * Vector3(1, 0, 1)).normalized().dot(d) > -0.45): low = {}
	if low.is_empty(): return false
	var hit: Vector3 = low.position; var cross: Vector3 = -(low.normal * Vector3(1, 0, 1)).normalized(); var above := {}; var deep := 0.0
	for x: float in [0.10, 0.22, 0.38]:
		var c := hit + cross * x; above = ray.call(Vector3(c.x, o.y + HIGH + 0.12, c.z), Vector3(c.x, o.y + 0.38, c.z)); deep = x
		if not above.is_empty() and above.normal.y > 0.66: break
		above = {}
	if above.is_empty(): return false
	var h: float = above.position.y - o.y; if h < 0.42 or h > (HIGH if p.is_on_floor() else 1.35): return false
	if not (ray.call(o + Vector3.UP * 0.9, o + Vector3.UP * (h + 1.0)) as Dictionary).is_empty(): return false      # a roof or balcony over the head
	var room := func(at: Vector3) -> bool: var s := PhysicsShapeQueryParameters3D.new(); var k := CapsuleShape3D.new(); k.radius = 0.24; k.height = 1.45; s.shape = k; s.transform.origin = at + Vector3.UP * 0.85; s.collision_mask = 25; s.exclude = [p.get_rid()]; return sp.intersect_shape(s, 1).is_empty()
	var edge: Vector3 = Vector3(hit.x, above.position.y, hit.z) + cross * minf(deep, 0.10); top = edge; dir = cross; over_ = false
	for x: float in [0.42, 0.30]:      # room for both feet up there
		var c := edge + cross * x; var g: Dictionary = ray.call(c + Vector3.UP * 0.45, c - Vector3.UP * 0.35); var g2: Dictionary = ray.call(c + cross * 0.16 + Vector3.UP * 0.45, c + cross * 0.16 - Vector3.UP * 0.35)
		if not g.is_empty() and not g2.is_empty() and g.normal.y > 0.62 and room.call(g.position): to = g.position + Vector3.UP * 0.02; _hold(low.collider); return true
	for x: float in [0.75, 1.05, 1.4]:
		var c := edge + cross * x; var g: Dictionary = ray.call(c + Vector3.UP * 0.5, Vector3(c.x, o.y - 2.0, c.z)); if g.is_empty() or g.position.y > edge.y - 0.4 or Sea.wade(g.position) > 1.0 or p.global_position.y < 2000.0 and World.P and Nav.at(World.P, g.position) >= 0: continue
		if not room.call(g.position) or not (ray.call(edge + cross * 0.1 + Vector3.UP * 0.35, c + Vector3.UP * 0.35) as Dictionary).is_empty(): continue
		to = g.position + Vector3.UP * 0.02; over_ = true; _hold(low.collider); return true
	return false
func _hold(o: Object) -> void: on_ = o as Node3D if o is PhysicsBody3D and (o as PhysicsBody3D).collision_layer & 8 else null; _x0 = on_.global_transform if on_ else Transform3D()
func roll(p: Player) -> void: kind = "roll"; long = 0.80; t = 0.0; on_ = null; p.rig.play("roll", long); Sfx.play("step1", 0, 0.6); GameState.count("roll")
func on() -> bool: return t >= 0.0
## Looks for something between knee and chest height straight ahead with free ground behind it.
func find(p: Player, d: Vector3) -> bool:
	var sp := p.get_world_3d().direct_space_state; var ray := func(a: Vector3, b: Vector3) -> Dictionary: var q := PhysicsRayQueryParameters3D.create(a, b, 17); q.exclude = [p.get_rid()]; return sp.intersect_ray(q)
	var o := p.global_position; var low := {}; for h in [0.72, 0.5, 0.95]: if low.is_empty(): low = ray.call(o + Vector3.UP * h, o + Vector3.UP * h + d * 1.25)
	if low.is_empty() or absf(low.normal.y) > 0.6 or low.normal.dot(d) > -0.35: return false
	var hit: Vector3 = low.position; var cross: Vector3 = -(low.normal * Vector3(1, 0, 1)).normalized()      # straight across, however slanted the run was
	var above: Dictionary = ray.call(hit + cross * 0.07 + Vector3.UP * (o.y + 1.65 - hit.y), hit + cross * 0.07 + Vector3.UP * (o.y + 0.30 - hit.y)); if above.is_empty(): return false
	var h: float = above.position.y - o.y; if h < 0.42 or h > 1.38: return false
	if not (ray.call(o + Vector3.UP * (h + 0.45), o + Vector3.UP * (h + 0.45) + cross * 2.2) as Dictionary).is_empty(): return false
	for deep: float in [1.05, 1.35, 1.7]:
		var c: Vector3 = hit + cross * deep; var g: Dictionary = ray.call(Vector3(c.x, o.y + h + 0.4, c.z), Vector3(c.x, o.y - 2.2, c.z)); if g.is_empty(): continue
		if g.position.y > o.y + h - 0.32: continue      # still on top of it
		var s := PhysicsShapeQueryParameters3D.new(); var k := CapsuleShape3D.new(); k.radius = 0.28; k.height = 1.5; s.shape = k; s.transform.origin = g.position + Vector3.UP * 1.0; s.collision_mask = 25; s.exclude = [p.get_rid()]; if sp.intersect_shape(s, 1).size() > 0: continue
		if Sea.wade(g.position) > 1.0: continue
		top = Vector3(hit.x, above.position.y, hit.z) + cross * 0.05; to = g.position + Vector3.UP * 0.03; dir = cross; return true
	return false
func start(p: Player, v: Vector3) -> bool:
	var d := v.normalized() if v.length() > 0.6 else Vector3(sin(p.heading), 0, cos(p.heading)); 
	if find(p, d) and p.is_on_floor(): kind = "vault"; long = LONG; on_ = null
	elif climb(p, d): kind = "climb"; long = 0.50 + 0.42 * (top.y - p.global_position.y) + (0.40 if over_ else 0.0); _y0 = p.global_position.y
	else: return false
	t = 0.0; from = p.global_position; pace = v.length(); _landed = false; count += 1; p.velocity = Vector3.ZERO; p._stance = 0.0; p._emote = ""; p._jump_buf = 0.0; p._coyote = 0.0; p.rig.play("climbover" if kind == "climb" and over_ else kind, long); Sfx.play("jump", -8); GameState.count(kind); return true
## A smooth step of u between a and b.
static func _s(a: float, b: float, u: float) -> float: return smoothstep(a, b, u)
func _climbing(p: Player, dt: float) -> void:
	t += dt; var u := clampf(t / long, 0, 1); var w := u / (0.70 if over_ else 1.0); var m := on_.global_transform * _x0.affine_inverse() if is_instance_valid(on_) else Transform3D()
	var h := top.y - from.y; var face := top - dir * 0.36; var hang := maxf(from.y, top.y - 1.92); var push := maxf(from.y, top.y - 0.62); var q := Vector3.ZERO
	var a := _s(0.0, 0.26, w); var b := _s(0.24, 0.62, w); var c := _s(0.56, 0.96, w); var up := top + dir * 0.12 if over_ else to
	q = from.lerp(Vector3(face.x, hang, face.z), a); q.y = maxf(q.y, lerpf(from.y, hang, a)); q = q.lerp(Vector3(face.x, push, face.z) + dir * 0.10, b); q = q.lerp(up, c); q.y = lerpf(lerpf(lerpf(from.y, hang, a), push, b), up.y - (0.20 if over_ else 0.0), _s(0.50, 0.86, w))
	if over_ and u > 0.68: var k := clampf((u - 0.68) / 0.26, 0, 1); q = (up - Vector3.UP * 0.20).lerp(to, k); q.y = lerpf(up.y - 0.20, to.y, k * k) + 0.10 * sin(k * PI)
	p.global_position = m * q; var d := m.basis * dir; p.heading = lerp_angle(p.heading, atan2(d.x, d.z), 1 - exp(-16 * dt)); var r := p.rig; r.rotation = Vector3(0, p.heading, 0); r.position = Vector3.ZERO; r.speed = 0.0; r.airborne = 0.0; r.stance = 0.0; r.crouch = 0.0
	var let := 0.80 if over_ else 0.74
	if w > 0.06 and w < let:
		var side := d.cross(Vector3.UP); r.arm_override = {}; for z in ["L", "R"]: var e := r.reach(z, r.global_transform.affine_inverse() * (m * top + d * 0.05 + Vector3.UP * 0.03 - side * (0.23 if z == "L" else -0.23))); r.arm_override[z.to_lower() + "u"] = e[0]; r.arm_override[z.to_lower() + "f"] = e[1]
		r.fist.l = 0.45; r.fist.r = 0.45; r.override_w = minf(r.override_w + dt * 10.0, 1.0)
	else: r.override_w = move_toward(r.override_w, 0.0, dt * 7.0)
	if u > (0.92 if over_ else 0.80) and not _landed: _landed = true; Sfx.play("step1", -4, 0.8)
	r.animate(dt)
	if u >= 1.0: t = -1.0; r.arm_override = {}; r.override_w = 0.0; p.velocity = d * minf(pace, 2.5) * 0.4; p._fall_v = 0.0
func _rolling(p: Player, dt: float) -> void:
	t += dt; var u := clampf(t / long, 0, 1); var r := p.rig; var f := Vector3(sin(p.heading), 0, cos(p.heading)); var v := lerpf(maxf(pace, 3.4), 2.2, u); p.velocity = Vector3(f.x * v, p.velocity.y - 18.0 * dt if not p.is_on_floor() else -1.0, f.z * v); p.move_and_slide()
	var a := TAU * _s(0.06, 0.78, u); var tuck := sin(PI * clampf(u / 0.92, 0, 1)); var mid := Vector3.UP * lerpf(0.75, 0.40, tuck); r.basis = Basis(Vector3.UP, p.heading) * Basis(Vector3.RIGHT, a); r.position = mid - r.basis * (Vector3.UP * lerpf(0.75, 0.50, tuck)) - Vector3.UP * 0.02 * tuck; r.speed = 0.0; r.airborne = 0.0; r.stance = 0.0; r.crouch = lerpf(0.4, 1.0, tuck); r.animate(dt)
	if u >= 1.0: t = -1.0; r.rotation = Vector3(0, p.heading, 0); r.position = Vector3.ZERO; r.crouch = 0.35; p._fall_v = 0.0
func tick(p: Player, dt: float) -> void:
	if kind == "climb": _climbing(p, dt); return
	if kind == "roll": _rolling(p, dt); return
	t += dt; var u := clampf(t / LONG, 0, 1); var k := clampf(u / 0.72, 0, 1); var q := from.lerp(to, k); var peak := maxf(top.y - 0.66 - (from.y + to.y) * 0.5, 0.14); q.y = lerpf(from.y, to.y, k) + peak * 4.0 * k * (1.0 - k); p.global_position = q
	p.heading = lerp_angle(p.heading, atan2(dir.x, dir.z), 1 - exp(-16 * dt)); var r := p.rig; r.rotation = Vector3(0, p.heading, 0); r.position = Vector3.ZERO; r.speed = 0.0; r.airborne = 0.0; r.crouch = 0.0; r.stance = 0.0
	if u > 0.08 and u < 0.50: var side := dir.cross(Vector3.UP); var a := r.reach("L", r.global_transform.affine_inverse() * (top - side * 0.34)); r.arm_override = {"lu": a[0], "lf": a[1]}; r.fist.l = 0.5; r.override_w = minf(r.override_w + dt * 9.0, 1.0)
	else: r.override_w = move_toward(r.override_w, 0.0, dt * 7.0)
	if u > 0.70 and not _landed: _landed = true; Sfx.play("step1", -4, 0.8)
	r.animate(dt)
	if u >= 1.0: t = -1.0; r.arm_override = {}; r.override_w = 0.0; p.velocity = dir * minf(pace, 4.0) * 0.5; p._fall_v = 0.0; p.reset_physics_interpolation()
