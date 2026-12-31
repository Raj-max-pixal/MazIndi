class_name KiteWing extends Node3D
## Evening kites over the roofs, and one kite that is big enough to carry a person: hold the bar, run, and the wind takes you up; then glide over the town and land on your feet.
const COLOURS := [Color(0.92, 0.18, 0.14), Color(0.98, 0.74, 0.10), Color(0.14, 0.44, 0.82), Color(0.16, 0.62, 0.30), Color(0.90, 0.34, 0.62), Color(0.96, 0.96, 0.92), Color(0.46, 0.22, 0.66)]
const N := 22
const FLY := "shader_type spatial; render_mode unshaded, cull_disabled; uniform float up = 0.0; varying vec3 c;
void vertex(){ vec4 k=INSTANCE_CUSTOM; float t=TIME*(0.35+0.25*k.x)+k.y*40.0; float lean=0.55*sin(t*1.9)+0.25*sin(t*4.3); vec3 v=VERTEX; float tail=smoothstep(-0.45,-1.7,v.y); v.x+=tail*0.35*sin(TIME*5.0+k.y*30.0+v.y*4.0); float s=sin(lean); float o=cos(lean); v=vec3(v.x*o-v.y*s,v.x*s+v.y*o,v.z); VERTEX=v*2.6*up+vec3(6.0*sin(t),3.4*sin(t*2.0+k.x*6.0),4.0*cos(t*0.7)); c=COLOR.rgb*k.z; }
void fragment(){ ALBEDO=c; }"
var main: Node
var trips := 0
var best := 0.0
var _mm: MultiMeshInstance3D
var _m := ShaderMaterial.new()
var _at := Vector3.INF
var _t := 0.0
var _r := RandomNumberGenerator.new()
func _ready() -> void:
	var b := MeshBuilder.new(); b.quad("flat", Vector3(0, -0.5, 0), Vector3(0.40, 0.06, 0), Vector3(0, 0.42, 0), Vector3(-0.40, 0.06, 0), Color.WHITE); for i in 5: b.quad("flat", Vector3(-0.035, -0.5 - i * 0.24, 0), Vector3(0.035, -0.5 - i * 0.24, 0), Vector3(0.035, -0.70 - i * 0.24, 0), Vector3(-0.035, -0.70 - i * 0.24, 0), Color(0.85, 0.85, 0.85))
	var s := Shader.new(); s.code = FLY; _m.shader = s; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = b.commit(); mm.instance_count = N; _mm = MultiMeshInstance3D.new(); _mm.multimesh = mm; _mm.material_override = _m; _mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _mm.custom_aabb = AABB(Vector3(-190, -30, -190), Vector3(380, 160, 380)); add_child(_mm); _mm.hide()
## Children fly them from four until the sun is gone.
static func share(h: float) -> float: var x := fposmod(h - 12.0, 24.0); return smoothstep(3.6, 4.6, x) * (1.0 - smoothstep(12.6, 13.6, x)) * (1.0 - smoothstep(0.1, 0.4, Weather.rain))
func _process(dt: float) -> void:
	_t -= dt; if _t > 0.0 or World.P == null: return
	_t = 1.0; var k := share(GameState.hour) if not DayNight.indoors and not World.P.head.kind in ["ruins", "island"] else 0.0; _mm.visible = k > 0.02; _m.set_shader_parameter("up", k); if k <= 0.02: return
	var p: Vector3 = main.player.global_position; if _at.distance_to(p) < 110.0: return
	_at = p; _r.seed = hash(Vector2i(roundi(p.x / 100.0), roundi(p.z / 100.0))); _mm.global_position = Vector3(p.x, World.P.height(p.x, p.z), p.z); for i in N:
		var a := _r.randf() * TAU; var d := _r.randf_range(28.0, 130.0); var h := _r.randf_range(20.0, 34.0) + d * 0.16; _mm.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 0.8 + _r.randf_range(-0.7, 0.7)), Vector3(cos(a) * d, h, sin(a) * d))); _mm.multimesh.set_instance_color(i, COLOURS[_r.randi() % COLOURS.size()]); _mm.multimesh.set_instance_custom_data(i, Color(_r.randf(), _r.randf(), 1.0, 0))
## The big one: two sails on a bamboo cross, a long tail, and a bar to hold.
static func wing() -> Node3D:
	var n := Node3D.new(); var b := MeshBuilder.new(); var R := Color(0.90, 0.20, 0.12); var Y := Color(0.98, 0.76, 0.12); var top := Vector3(0, 1.55, 1.5); var tail := Vector3(0, 1.05, -2.1); for sd in [-1.0, 1.0]:
		var tip := Vector3(sd * 2.6, 1.45, -0.1); var mid := Vector3(sd * 1.25, 1.62, 0.65); var low := Vector3(sd * 1.25, 1.28, -1.1); var C := Vector3(0, 1.34, -0.1); for q in [[top, mid, C, R], [mid, tip, C, Y], [tip, low, C, R], [low, tail, C, Y]]: b.quad("cloth", q[0], q[1], q[2], q[2], q[3]); b.quad("cloth", q[1], q[0], q[2], q[2], (q[3] as Color).darkened(0.12))
		ShoreNets.bar(b, "wood", Vector3(sd * 0.30, 0.72, 0.05), Vector3(sd * 0.12, 1.36, -0.05), 0.012, Color(0.9, 0.9, 0.9))
	ShoreNets.bar(b, "wood", top, tail, 0.022, Color(0.66, 0.55, 0.30)); ShoreNets.bar(b, "wood", Vector3(-2.6, 1.45, -0.1), Vector3(2.6, 1.45, -0.1), 0.022, Color(0.66, 0.55, 0.30)); ShoreNets.bar(b, "wood", Vector3(-0.42, 0.72, 0.05), Vector3(0.42, 0.72, 0.05), 0.018, Color(0.45, 0.30, 0.16)); for i in 9: b.quad("cloth", Vector3(-0.07, 1.05 - i * 0.04, -2.1 - i * 0.34), Vector3(0.07, 1.05 - i * 0.04, -2.1 - i * 0.34), Vector3(0.07, 1.01 - i * 0.04, -2.42 - i * 0.34), Vector3(-0.07, 1.01 - i * 0.04, -2.42 - i * 0.34), [R, Y, Color(0.95, 0.95, 0.9)][i % 3])
	var m := MeshInstance3D.new(); m.mesh = b.commit(); n.add_child(m); return n
func can() -> String:
	var P: Player = main.player; if P.air or P.vehicle or DayNight.indoors or main.life.room: return "Only outside and on your own feet."
	if Weather.rain > 0.3: return "Wet paper does not fly."
	var q := PhysicsRayQueryParameters3D.create(P.global_position + Vector3.UP * 1.2, P.global_position + Vector3.UP * 26.0, 17); return "Find a place with open sky above you." if not P.get_world_3d().direct_space_state.intersect_ray(q).is_empty() else ""
## Up into the wind. It works anywhere under the open sky, also from a roof or off the back of a horse.
func launch() -> bool:
	var w := can(); if w != "": GameState.toast.emit("The big kite", w); return false
	main.sky_dive.kite(); trips += 1; GameState.count("kitewing"); GameState.toast.emit("The big kite", "Hold tight! [A] [D] steer, [W] faster, [S] slow, [F] let go."); return true
func hire() -> void:
	if can() != "": launch()
	elif main.life.pay(150, "The big kite"): var o := Sea.out(main.player.global_position); main.player.heading = atan2(-o.x, -o.z) if o.length() > 0.1 else main.player.heading; launch()
