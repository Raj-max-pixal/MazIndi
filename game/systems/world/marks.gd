class_name Marks extends Node3D
## Traces that fade: footprints in sand and on wet earth, the marks of shots, blows and hard knocks. Two buffers of fixed size, one draw call each: the oldest makes room for the newest.
const N := 160
const CODE := "shader_type spatial; render_mode unshaded, depth_draw_never, shadows_disabled, blend_mix; uniform float now; varying vec4 q; void vertex(){ q=INSTANCE_CUSTOM; } void fragment(){ vec2 p=UV*2.0-1.0; float age=now-q.x; float life=q.y; float f=clamp(1.0-age/max(life,0.01),0.0,1.0); f=min(1.0,f*1.6); float a; vec3 c; if(q.z<0.5){ vec2 b=(p-vec2(0.0,0.34))*vec2(1.25,1.9); vec2 h=(p+vec2(0.0,0.62))*vec2(1.7,3.0); vec2 m=p*vec2(1.9,1.4); float d=min(min(length(b),length(h)),length(m)); a=smoothstep(1.0,0.62,d)*0.42; c=vec3(0.10,0.07,0.04); } else if(q.z<1.5){ float d=length(p); float r=smoothstep(0.34,0.24,d); a=max(r,smoothstep(1.0,0.2,d)*0.45); c=mix(vec3(0.42,0.39,0.36),vec3(0.03),r); } else { float an=atan(p.y,p.x); float d=length(p)*(1.0+0.22*sin(an*5.0+q.w*9.0)+0.12*sin(an*11.0)); a=smoothstep(1.0,0.45,d)*0.62; c=vec3(0.16,0.13,0.11); } ALBEDO=c; ALPHA=a*f; if(ALPHA<0.01) discard; }"
var main: Node
var _m: Array = []
var _mat := ShaderMaterial.new()
var _i := [0, 0]
var _side := 1.0
var _now := 0.0
var _last := 0.0                 # when the youngest mark is gone, nothing is drawn any more
static var it: Marks
func _ready() -> void:
	it = self; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var s := Shader.new(); s.code = CODE; _mat.shader = s
	for k in 2:
		var x := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2.ONE; q.orientation = PlaneMesh.FACE_Y; mm.mesh = q; mm.instance_count = N
		for i in N: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -900, 0)))
		x.multimesh = mm; x.material_override = _mat; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.custom_aabb = AABB(Vector3(-6000, -950, -6000), Vector3(12000, 5000, 12000)); x.hide(); add_child(x); _m.append(x)
func arrive() -> void:
	for k in 2: for i in N: _m[k].multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -900, 0)))
func _process(dt: float) -> void:
	_now += dt; var on := _now < _last; for x in _m: x.visible = on
	if on: _mat.set_shader_parameter("now", _now)
func _put(k: int, t: Transform3D, life: float, kind: float) -> void:
	var mm: MultiMesh = _m[k].multimesh; var i: int = _i[k]; mm.set_instance_transform(i, t); mm.set_instance_custom_data(i, Color(_now, life, kind, randf())); _i[k] = (i + 1) % N; _last = maxf(_last, _now + life)
## Soft ground that keeps a foot: the beach, the dunes, and earth in the rain.
static func soft(p: Vector3) -> bool:
	var P := World.P; if P == null or p.y > World.ground(p) + 0.12 or P.on_road(p, 0.3) and Snow.lies < 0.6: return false
	if Sea.kind == 1 and P.height(p.x, p.z) < 2.6 and SeaLife.edge(p, 45.0) < INF: return Sea.wade(p) < 0.03
	if P.head.state == "Rajasthan": return true
	if Snow.lies > 0.35: return true
	return Weather.rain > 0.3 and P.land_at(p.x, p.z) != 0 and P.land_at(p.x, p.z) != 16
func foot(p: Vector3, yaw: float, size := 1.0) -> void:
	_side = -_side; if not soft(p): return
	var f := Vector3(sin(yaw), 0, cos(yaw)); var at := p + f.cross(Vector3.UP) * 0.10 * _side; at.y = World.ground(at) + 0.02; var up := Vector3(World.ground(at - Vector3(0.3, 0, 0)) - World.ground(at + Vector3(0.3, 0, 0)), 0.6, World.ground(at - Vector3(0, 0, 0.3)) - World.ground(at + Vector3(0, 0, 0.3))).normalized(); var x := up.cross(f).normalized()
	_put(0, Transform3D(Basis(x * 0.115 * size, up, -x.cross(up).normalized() * 0.30 * size), at), 45.0, 0.0)
## A mark on a wall or a road: kind 1 = shot, 2 = blow or knock.
func hit(p: Vector3, n: Vector3, kind := 1, size := 0.16) -> void:
	if n.length() < 0.5: return
	var x := (n.cross(Vector3.UP) if absf(n.y) < 0.9 else n.cross(Vector3.RIGHT)).normalized(); _put(1, Transform3D(Basis(x * size, n, x.cross(n) * size).rotated(n, 0.0), p + n * 0.012), 40.0, float(kind))
