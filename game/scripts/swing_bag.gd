class_name SwingBag extends Node3D
## A shoulder bag that hangs from its strap at the hip and swings with every step, turn and stop. A plain damped pendulum, no physics body.
const LONG := 0.26                    # metres from the strap to the middle of the bag
var _v := Vector3.ZERO
var _p := Vector3.INF
var a := Vector2.ZERO                 # swing to the front, swing to the side
var _w := Vector2.ZERO
static func make(c: Color) -> SwingBag:
	var s := SwingBag.new(); s.position = Vector3(-0.205, -0.170, -0.010); var b := MeshBuilder.new(); var D := c.darkened(0.25)
	for z in [-1, 1]: b.box("cloth", Vector3(-0.012, -0.045, z * 0.098), Vector3(0.012, 0.11, 0.034), D, "fblrtd"); b.box("metal", Vector3(-0.012, -0.092, z * 0.098), Vector3(0.016, 0.012, 0.042), Color(0.42, 0.40, 0.36))
	b.box("cloth", Vector3(-0.036, -0.200, 0), Vector3(0.080, 0.215, 0.260), c, "fblrtd", true); b.box("cloth", Vector3(-0.081, -0.150, 0), Vector3(0.014, 0.130, 0.268), c.lightened(0.05), "fblrtd", true)      # the bag and its flap
	b.box("cloth", Vector3(-0.038, -0.089, 0), Vector3(0.090, 0.012, 0.268), c.lightened(0.05), "fblrtd"); b.box("cloth", Vector3(-0.090, -0.190, 0), Vector3(0.006, 0.085, 0.024), D, "fblrtd"); b.box("metal", Vector3(-0.094, -0.215, 0), Vector3(0.004, 0.020, 0.030), Color(0.55, 0.50, 0.40), "fblrtd")
	var m := MeshInstance3D.new(); m.mesh = b.commit(); s.add_child(m); return s
func _process(dt: float) -> void:
	var p: Vector3 = (get_parent() as Node3D).global_transform * position; dt = minf(dt, 0.05)
	if dt <= 0.0: return
	if _p == Vector3.INF or p.distance_to(_p) > 1.5: _p = p; _v = Vector3.ZERO; return      # just put on, or carried far away in one step
	var v := (p - _p) / dt; var acc := ((v - _v) / dt).limit_length(28.0); _p = p; _v = v
	var B := (get_parent() as Node3D).global_transform.basis.orthonormalized(); var f := acc * B; var g := Vector3.DOWN * B
	var to := Vector2(atan2(g.z, maxf(0.2, -g.y)), atan2(-g.x, maxf(0.2, -g.y)))      # where straight down is, seen from the chest
	_w += (Vector2(-f.z, f.x) * 0.35 / LONG + (to - a) * 9.8 / LONG - _w * 4.2) * dt; a += _w * dt
	a.x = clampf(a.x, -0.75, 0.75); if a.y < 0.0: a.y = 0.0; _w.y = maxf(0.0, _w.y)      # the hip is in the way
	a.y = minf(a.y, 0.6); rotation = Vector3(-a.x, 0, -a.y)
