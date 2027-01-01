class_name Snow extends Node3D
## Snow in the high north: it lies on ground, roads, roofs, trees and against the walls, flakes fall around you, feet and wheels leave their marks, and heaps wait for somebody who builds a snowman.
## Leh is white all year, so that whoever travels there finds it. Shimla is white in winter and has some left the rest of the year. In these towns the clouds bring snow instead of rain.
const TOWNS := {"leh": [1.0, 1.0], "srinagar": [1.0, 0.55], "gulmarg": [1.0, 1.0], "manali": [0.95, 0.5], "shimla": [0.9, 0.42]}      # in winter, else
static var lies := 0.0             # how thick it lies here
static var fall := 0.0             # how much is falling now
const FLAKES := "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform; global uniform float night; uniform float fall=0.0; varying float a; " + WaterFx.HASH + WaterFx.DRY + "
void vertex(){ vec3 r=MODEL_MATRIX[3].xyz; vec3 c=CAMERA_POSITION_WORLD; vec3 b=vec3(26.0,15.0,26.0); float sd=fract(r.x*517.0+r.z*91.0); float v=0.75+0.75*sd; vec3 p=r*b*5.0; p.y-=TIME*v; p.x+=TIME*0.35+0.45*sin(TIME*(0.5+sd)+r.z*40.0); p.z+=0.45*cos(TIME*(0.4+sd*0.8)+r.x*40.0)+TIME*0.12; p=c+mod(p-c,b)-b*0.5; vec3 e=p-c; float l=length(e); float w=0.0105+0.0095*sd+0.0011*l;
 a=(1.0-smoothstep(9.0,13.0,l))*smoothstep(0.35,1.1,l)*step(fract(r.z*91.0+r.y*37.0),fall)*step(roof_at(p.xz),p.y)*wet_at(p); vec4 q=VIEW_MATRIX*vec4(p,1.0); q.xy+=VERTEX.xy*w*step(0.001,a)*2.0; VERTEX=q.xyz; NORMAL=vec3(0.0,0.0,1.0); }
void fragment(){ float d=length(UV*2.0-1.0); ALBEDO=mix(vec3(0.93,0.95,0.98),vec3(0.36,0.39,0.46),night); ALPHA=a*smoothstep(1.0,0.35,d)*0.92; }"
const COUNT := 2600
var main: Node
var _mm := MultiMeshInstance3D.new()
var _stuff: Node3D = null
var _in := false
static func here() -> bool: return World.P != null and TOWNS.has(World.P.id)
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var q := QuadMesh.new(); q.size = Vector2.ONE; var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = q; m.instance_count = COUNT; for i in COUNT: m.set_instance_transform(i, Transform3D(Basis(), Vector3(randf(), randf(), randf())))
	_mm.multimesh = m; _mm.material_override = WaterFx.mat("flakes"); _mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _mm.top_level = true; _mm.hide(); add_child(_mm); _push()
func clear() -> void: if _stuff: _stuff.queue_free(); _stuff = null
func _push() -> void: RenderingServer.global_shader_parameter_set("snow", 0.0 if DayNight.indoors else lies)
## How much falls at this hour: it comes and goes, and it never stops for long.
static func sky(day: int, hour: float) -> float: return clampf(0.62 + 0.45 * sin(hour * 0.9 + day * 2.1) + 0.25 * sin(hour * 2.3 + day), 0.25, 1.0)
func arrive() -> void:
	clear(); lies = 0.0; fall = 0.0; if here(): var t: Array = TOWNS[World.P.id]; lies = t[0] if Season.now() == 0 else t[1]; fall = sky(GameState.day, GameState.hour) * (1.0 if lies > 0.6 else 0.25); _heaps()
	_push(); WaterFx.mat("flakes").set_shader_parameter("fall", fall)
func _process(dt: float) -> void:
	if DayNight.indoors != _in: _in = DayNight.indoors; _push()
	if lies <= 0.0: _mm.hide(); return
	fall = move_toward(fall, sky(GameState.day, GameState.hour) * (1.0 if lies > 0.6 else 0.25), dt * 0.05); var c := get_viewport().get_camera_3d(); _mm.visible = c != null and fall > 0.02 and not DayNight.indoors and not DayNight.under
	if _mm.visible: _mm.global_position = Vector3.ZERO; _mm.custom_aabb = AABB(c.global_position - Vector3.ONE * 16, Vector3.ONE * 32); WaterFx.mat("flakes").set_shader_parameter("fall", fall)
	if _stuff: _stuff.visible = main.life.room == null
# --- heaps and snowmen ------------------------------------------------------------------------------------------
var heaps: Array = []
func _heaps() -> void:
	_stuff = Node3D.new(); add_child(_stuff); heaps = []; var P := World.P; var r := RandomNumberGenerator.new(); r.seed = 7; var c: Vector3 = main.player.global_position
	for t in 400:
		if heaps.size() >= 9: break
		var p := c + Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)) * (30.0 + t * 0.7); var e := P.nearest(p, 6, 2); if e[0] < 0 or P.ebridge(e[0]): continue
		var q := P.roadside(p, 1.0 if t % 2 else -1.0, 1.9); if P.on_road(q, 1.0) or Nav.at(P, q) >= 0 or Arrive.inside(P, q) or heaps.any(func(h): return h.p.distance_to(q) < 22.0) or Sea.wade(q) > 0.0: continue
		q.y = World.ground(q + Vector3.UP); var at: Vector3 = P.along(e[0], e[1])[0]; var h := {"p": q, "yaw": atan2(at.x - q.x, at.z - q.z), "man": heaps.size() % 3 == 0, "node": null, "col": Color.from_hsv(r.randf(), 0.75, 0.75)}; heaps.append(h); _show(h)
func _show(h: Dictionary) -> void:
	if h.node: h.node.queue_free()
	var n := Node3D.new(); _stuff.add_child(n); n.global_transform = Transform3D(Basis(Vector3.UP, h.yaw), h.p); h.node = n; var b := MeshBuilder.new(); man(b, h.col) if h.man else heap(b)
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 140.0; n.add_child(m)
	var s := Fair.Spot.new(); s.label = "Put your arm around the snowman" if h.man else "Build a snowman"; s.f = func(): _build(h); n.add_child(s); s.position = Vector3(0, 0, 1.0)
func _build(h: Dictionary) -> void:
	var P: Player = main.player
	if h.man: P.play_act("selfie", 2.5); GameState.toast.emit("A cold friend", "He holds still for the photo. He holds still for everything."); return
	main.life._do("kneel", 4.5, func(): h.man = true; GameState.count("snowman"); _show(h); Sfx.play("complete", -8); GameState.toast.emit("A snowman", "Carrot from the vegetable man, scarf from you. He looks at the mountains."))
const W := Color(0.80, 0.85, 0.92)
static func heap(b: MeshBuilder) -> void: for q in [[Vector3(0, 0, 0), 0.75, 0.48], [Vector3(0.45, 0, 0.1), 0.5, 0.30], [Vector3(-0.4, 0, -0.1), 0.55, 0.34]]: b.lathe("plaster", q[0] - Vector3(0, 0.05, 0), [Vector2(q[1], 0), Vector2(q[1] * 0.86, q[2] * 0.45), Vector2(q[1] * 0.5, q[2] * 0.85), Vector2(0, q[2])], 14, W)
static func ball(b: MeshBuilder, c: Vector3, r: float) -> void:
	var pr := []
	for i in 9: var a := PI * i / 8.0; pr.append(Vector2(sin(a) * r if i % 8 else 0.0, r - cos(a) * r))
	b.lathe("plaster", c, pr, 18, W)
static func man(b: MeshBuilder, scarf: Color) -> void:
	ball(b, Vector3(0, -0.08, 0), 0.44); ball(b, Vector3(0, 0.66, 0), 0.31); ball(b, Vector3(0, 1.18, 0), 0.21); b.lathe("cloth", Vector3(0, 1.18, 0), [Vector2(0.18, 0), Vector2(0.235, 0.03), Vector2(0.22, 0.09), Vector2(0.17, 0.10)], 16, scarf); b.box("cloth", Vector3(0.12, 1.02, 0.29), Vector3(0.10, 0.36, 0.03), scarf * 0.9, "fblrt")
	for s in [-1.0, 1.0]: b.box("gloss", Vector3(s * 0.075, 1.45, 0.195), Vector3(0.035, 0.035, 0.03), Color(0.03, 0.03, 0.03), "fblrt"); b.xf = Transform3D(Basis(Vector3.BACK, -s * 1.05), Vector3(s * 0.27, 1.02, 0)); b.lathe("wood", Vector3.ZERO, [Vector2(0.018, 0), Vector2(0.012, 0.5), Vector2(0, 0.56)], 6, Color(0.36, 0.22, 0.12)); b.xf = Transform3D()
	for i in 3: b.box("gloss", Vector3(0, 0.80 + i * 0.13, 0.30 - 0.02 * absi(i - 1)), Vector3(0.035, 0.035, 0.03), Color(0.03, 0.03, 0.03), "fblrt")
	b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 1.39, 0.19)); b.lathe("paint", Vector3.ZERO, [Vector2(0.028, 0), Vector2(0.016, 0.10), Vector2(0, 0.19)], 8, Color(0.95, 0.42, 0.08)); b.xf = Transform3D(); b.lathe("cloth", Vector3(0, 1.53, -0.01), [Vector2(0.19, 0), Vector2(0.20, 0.05), Vector2(0.15, 0.13), Vector2(0, 0.17)], 14, scarf * 0.8)
