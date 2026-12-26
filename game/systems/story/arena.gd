class_name Arena extends Node3D
## A piece of land of its own, high above the map like the rooms: sand dunes, the battlefield of a dream. Only one exists at a time.
const UP := 3000.0
const HALF := 120.0                  # as far as feet can go
static var now: Arena = null
var main: Node
var h: Callable                      # height over UP at (x, z), also far outside, so that the land goes on to the horizon
var back := Vector3.INF
var back_yaw := 0.0
var home := Vector3.ZERO
var _was := 0.0
const GROUND := "shader_type spatial; render_mode diffuse_burley; uniform vec3 a : source_color; uniform vec3 b : source_color; uniform float rip; varying vec3 w; float h(vec2 p){ p=mod(p,617.0); return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); } float n(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); } void vertex(){ w=VERTEX; } void fragment(){ float d=length(VERTEX); float k=n(w.xz*0.035)*0.55+n(w.xz*0.21)*0.25+n(w.xz*1.7)*0.2; vec3 c=mix(a,b,k); float fr=1.0-smoothstep(12.0,60.0,d); float r=sin((w.x*0.75+w.z*0.55+n(w.xz*0.35)*2.6+n(w.xz*1.1)*0.7)*15.0); c*=1.0+0.085*r*rip*fr; c*=0.93+0.14*n(w.xz*23.0)*(1.0-smoothstep(4.0,22.0,d))+0.03; ALBEDO=c; ROUGHNESS=0.96; SPECULAR=0.15; }"
static func open(m: Node, height: Callable, a: Color, b: Color, ripples := 1.0) -> Arena:
	shut(); var A := Arena.new(); A.main = m; A.h = height; A.process_mode = Node.PROCESS_MODE_PAUSABLE; now = A; m.add_child(A); A.global_position = Vector3(0, UP, 0); A._ground(a, b, ripples); return A
static func shut() -> void: if now and is_instance_valid(now): now.leave()
static func on() -> bool: return now != null
func y(x: float, z: float) -> float: return UP + float(h.call(x, z))
func at(x: float, z: float, up := 0.0) -> Vector3: return Vector3(x, y(x, z) + up, z)
func _ground(a: Color, b: Color, ripples: float) -> void:
	var g := PackedFloat32Array(); var far: Array[float] = []; var s := HALF; var st := 4.0
	while s < 1500.0: s += st; st *= 1.32; far.append(s)
	for i in range(far.size() - 1, -1, -1): g.append(-far[i])
	var i0 := g.size(); var N := 80; for i in N + 1: g.append(-HALF + i * HALF * 2 / N)
	for q in far: g.append(q)
	var n := g.size(); var V := PackedVector3Array(); var M := PackedVector3Array(); var I := PackedInt32Array()
	for j in n: for i in n:
		var x := g[i]; var z := g[j]; V.append(Vector3(x, h.call(x, z), z)); var e := 1.2 if absf(x) < HALF and absf(z) < HALF else 9.0; M.append(Vector3(float(h.call(x - e, z)) - float(h.call(x + e, z)), 2 * e, float(h.call(x, z - e)) - float(h.call(x, z + e))).normalized())
	var F := PackedVector3Array()
	for j in n - 1: for i in n - 1:
		var k := j * n + i; I.append_array([k, k + 1, k + n, k + 1, k + n + 1, k + n]); if i >= i0 and i < i0 + N and j >= i0 and j < i0 + N: for q in [k, k + 1, k + n, k + 1, k + n + 1, k + n]: F.append(V[q])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = M; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var sm := Mats.shader(GROUND, {"rip": ripples}); sm.set_shader_parameter("a", a); sm.set_shader_parameter("b", b); mi.material_override = sm; add_child(mi)
	var c := CollisionShape3D.new(); var sh := ConcavePolygonShape3D.new(); sh.backface_collision = true; sh.set_faces(F); c.shape = sh; var bo := StaticBody3D.new(); bo.collision_layer = 1; bo.collision_mask = 0; bo.add_child(c); add_child(bo)
func enter(x: float, z: float, yaw: float) -> void:
	var P: Player = main.player; if P.vehicle: P.leave_vehicle()
	back = P.global_position; back_yaw = P.heading; home = at(x, z, 0.1); P.teleport(home, yaw)
func leave() -> void:
	now = null; set_physics_process(false); var P: Player = main.player; if P.vehicle: P.leave_vehicle()
	P.riding = null; if back != Vector3.INF: P.teleport(back + Vector3.UP * 0.2, back_yaw)
	queue_free()
func _physics_process(_dt: float) -> void:
	var P: Player = main.player; var p: Vector3 = P.vehicle.global_position if P.vehicle else P.global_position; if back == Vector3.INF: return
	if now != self: return
	if p.y < UP - 40: P.teleport(home, P.heading); return
	if absf(p.x) > HALF - 5 or absf(p.z) > HALF - 5:
		var q := Vector3(clampf(p.x, -HALF + 6, HALF - 6), 0, clampf(p.z, -HALF + 6, HALF - 6)); q.y = y(q.x, q.z) + 0.1
		if P.vehicle: P.vehicle.global_position = q; P.vehicle.speed = 0.0
		else: P.global_position = q
		if Time.get_ticks_msec() * 0.001 - _was > 6.0: _was = Time.get_ticks_msec() * 0.001; GameState.toast.emit("Far enough", "Nobody goes out there without water. Turn back.")
