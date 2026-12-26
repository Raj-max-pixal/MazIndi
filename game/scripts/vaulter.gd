class_name Vaulter
## Over a low wall or railing: one hand on the top, the legs go over to the side, down into the knees, up again.
const LONG := 0.92
var t := -1.0
var from := Vector3.ZERO
var to := Vector3.ZERO
var top := Vector3.ZERO
var dir := Vector3.ZERO
var pace := 0.0
var count := 0
var _landed := false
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
	var d := v.normalized() if v.length() > 0.6 else Vector3(sin(p.heading), 0, cos(p.heading)); if not find(p, d): return false
	t = 0.0; from = p.global_position; pace = v.length(); _landed = false; count += 1; p.velocity = Vector3.ZERO; p._stance = 0.0; p._emote = ""; p._jump_buf = 0.0; p._coyote = 0.0; p.rig.play("vault", LONG); Sfx.play("jump", -8); GameState.count("vault"); return true
func tick(p: Player, dt: float) -> void:
	t += dt; var u := clampf(t / LONG, 0, 1); var k := clampf(u / 0.72, 0, 1); var q := from.lerp(to, k); var peak := maxf(top.y - 0.66 - (from.y + to.y) * 0.5, 0.14); q.y = lerpf(from.y, to.y, k) + peak * 4.0 * k * (1.0 - k); p.global_position = q
	p.heading = lerp_angle(p.heading, atan2(dir.x, dir.z), 1 - exp(-16 * dt)); var r := p.rig; r.rotation = Vector3(0, p.heading, 0); r.position = Vector3.ZERO; r.speed = 0.0; r.airborne = 0.0; r.crouch = 0.0; r.stance = 0.0
	if u > 0.08 and u < 0.50: var side := dir.cross(Vector3.UP); var a := r.reach("L", r.global_transform.affine_inverse() * (top - side * 0.34)); r.arm_override = {"lu": a[0], "lf": a[1]}; r.fist.l = 0.5; r.override_w = minf(r.override_w + dt * 9.0, 1.0)
	else: r.override_w = move_toward(r.override_w, 0.0, dt * 7.0)
	if u > 0.70 and not _landed: _landed = true; Sfx.play("step1", -4, 0.8)
	r.animate(dt)
	if u >= 1.0: t = -1.0; r.arm_override = {}; r.override_w = 0.0; p.velocity = dir * minf(pace, 4.0) * 0.5; p._fall_v = 0.0; p.reset_physics_interpolation()
