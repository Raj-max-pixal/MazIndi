class_name EarSwing extends Node3D
## An ear-ring that hangs from the ear and swings after the head: a small damped pendulum, only counted while somebody is close enough to see it.
const LONG := 0.045
var _v := Vector3.ZERO
var _p := Vector3.INF
var a := Vector2.ZERO
var _w := Vector2.ZERO
static func hang(on_: Node3D, at: Vector3, m: Mesh) -> EarSwing:
	var d := EarSwing.new(); d.position = at; var o := MeshInstance3D.new(); o.mesh = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visibility_range_end = Lite.near(true); d.add_child(o); on_.add_child(d); return d
func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d(); var P := get_parent() as Node3D; var p := P.global_transform * position
	if cam == null or cam.global_position.distance_squared_to(p) > 80.0 or not is_visible_in_tree(): _p = Vector3.INF; return
	dt = minf(dt, 0.033); if dt <= 0.0: return
	if _p == Vector3.INF or p.distance_to(_p) > 1.0: _p = p; _v = Vector3.ZERO; return
	var v := (p - _p) / dt; var acc := ((v - _v) / dt).limit_length(20.0); _p = p; _v = v; var B := P.global_transform.basis.orthonormalized(); var f := acc * B; var g := Vector3.DOWN * B
	var to := Vector2(atan2(g.z, maxf(0.2, -g.y)), atan2(-g.x, maxf(0.2, -g.y))); _w += (Vector2(-f.z, f.x) * 0.16 / LONG + (to - a) * 9.8 / LONG - _w * 5.0) * dt; a += _w * dt
	a = a.clamp(Vector2(-0.8, -0.5), Vector2(0.8, 0.5)); rotation = Vector3(-a.x, 0, -a.y)
