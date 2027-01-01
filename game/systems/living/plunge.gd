class_name Plunge extends Node
## What happens at the water: the crown that jumps up when something falls in, rings round whoever wades, and a vehicle that floats, fills and goes down.
## Floating is worked out, not played: the hull pushes as much water away as it is under, water runs in through doors and floor, and the nose goes first because the engine is there.
const G := 9.8
## share of the box that is closed, seconds until it has filled
const HULL := {"car": [0.42, 17.0], "bus": [0.55, 26.0], "lorry": [0.34, 16.0], "auto": [0.16, 4.0]}
var main: Node
var stats := {"splashes": 0, "cars": 0, "rings": 0}
var _rings: Array = []               # [mesh, age, life, from, to]
var _step := 0.0
var _under := false
static var now: Plunge
static var _rm: ShaderMaterial
func _ready() -> void: now = self
## A splash of the strength k: 0.3 a foot, 1 a person, 3 a car at speed.
func splash(p: Vector3, k: float, dir := Vector3.ZERO) -> void:
	stats.splashes += 1; var y := Sea.bath(p); if y > -900.0: p.y = y
	var eye: Camera3D = get_viewport().get_camera_3d(); if eye and eye.global_position.distance_to(p) > 130.0: return
	Sfx.at("splash", p, clampf(-12.0 + k * 5.0, -14.0, 6.0), clampf(1.25 - k * 0.16, 0.6, 1.3))
	for i in 2:      # a crown of thick drops, and a heart that shoots straight up after it
		var d := WaterFx.drops(int(clampf(70.0 * k, 16, 230)) if i == 0 else int(clampf(34.0 * k, 8, 110)), 1.5); (d.mesh as QuadMesh).size = Vector2(0.034, 0.12) * (1.0 + 0.35 * k); d.one_shot = true; d.explosiveness = 0.9 if i == 0 else 0.55; d.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; d.emission_ring_axis = Vector3.UP; d.emission_ring_height = 0.05; d.emission_ring_radius = 0.35 * k + 0.1 if i == 0 else 0.12 * k; d.emission_ring_inner_radius = d.emission_ring_radius * 0.7 if i == 0 else 0.0
		d.direction = (Vector3.UP + dir * 0.35).normalized(); d.spread = 42 if i == 0 else 11; d.initial_velocity_min = (1.6 + 1.2 * k) * (1.0 if i == 0 else 1.3); d.initial_velocity_max = (3.0 + 1.9 * k) * (1.0 if i == 0 else 1.35); _once(d, p)
	var m := VehicleFx.puff(int(clampf(16.0 * k, 5, 46)), 1.1, 0.25 * k, 0.9 * k + 0.3, Color(0.90, 0.95, 0.96, 0.42)); m.one_shot = true; m.explosiveness = 0.85; m.initial_velocity_min = 0.8 * k; m.initial_velocity_max = 2.3 * k + 0.5; m.spread = 50; m.gravity = Vector3(0, -5.5, 0); _once(m, p)
	ring(p, 0.3 * k, 3.4 * k + 1.0, 1.6 + 0.5 * k, 1.0); if k > 0.8: ring(p, 0.1, 2.0 * k + 0.5, 2.6 + 0.4 * k, 0.6)
func _once(d: CPUParticles3D, p: Vector3) -> void:
	main.add_child(d); d.global_position = p; d.restart(); d.emitting = true; get_tree().create_timer(d.lifetime + 0.4).timeout.connect(d.queue_free)
## A ring of foam that runs outwards on the water.
func ring(p: Vector3, a: float, b: float, life: float, strong: float) -> void:
	if _rings.size() > 26: return
	stats.rings += 1; if _rm == null: _rm = Mats.shader("shader_type spatial; render_mode depth_draw_never, shadows_disabled, cull_disabled, specular_schlick_ggx; uniform sampler2D noise : filter_linear_mipmap, repeat_enable; instance uniform vec2 st=vec2(0.0,1.0); global uniform float night; varying vec3 w; void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; } void fragment(){ vec2 q=UV*2.0-1.0; float r=length(q); float t=st.x; float n=texture(noise,w.xz*0.55).g*0.6+texture(noise,w.xz*1.7).r*0.4; float w1=mix(0.16,0.05,t); float e=(1.0-smoothstep(0.0,w1,abs(r-0.88+0.10*(n-0.5)))); float e2=(1.0-smoothstep(0.0,w1*0.8,abs(r-0.58+0.14*(n-0.5))))*0.55; float in_=smoothstep(0.88,0.2,r)*(1.0-t)*smoothstep(0.42,0.62,n)*0.8; float a=max(max(e,e2)*(0.35+0.65*smoothstep(0.3,0.6,n)),in_)*pow(1.0-t,1.4)*st.y; ALBEDO=mix(vec3(0.86,0.91,0.92),vec3(0.55,0.62,0.66),night); ROUGHNESS=0.6; ALPHA=clamp(a,0.0,1.0)*0.85; }", {"noise": Mats.tex("noise.png")})
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(2, 2); m.mesh = q; m.material_override = _rm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; main.add_child(m); m.global_position = Vector3(p.x, p.y + 0.03, p.z); m.scale = Vector3(a, 1, a); m.set_instance_shader_parameter("st", Vector2(0, strong)); _rings.append([m, 0.0, life, a, b, strong])
func _process(dt: float) -> void:
	for i in range(_rings.size() - 1, -1, -1):
		var r: Array = _rings[i]; r[1] += dt; var t: float = r[1] / r[2]; if t >= 1.0 or not is_instance_valid(r[0]): if is_instance_valid(r[0]): r[0].queue_free()
		if t >= 1.0 or not is_instance_valid(r[0]): _rings.remove_at(i); continue
		var z := lerpf(r[3], r[4], 1.0 - pow(1.0 - t, 2.2)); r[0].scale = Vector3(z, 1, z); var y := Sea.bath(r[0].global_position); if y > -900.0: r[0].global_position.y = y + 0.03
		r[0].set_instance_shader_parameter("st", Vector2(t, r[5]))
func arrive() -> void: for r in _rings: if is_instance_valid(r[0]): r[0].queue_free()
func leave() -> void: arrive(); _rings.clear(); _under = false
func _physics_process(dt: float) -> void:
	var P: Player = main.player; if P == null or P.vehicle or P.air or World.P == null: _under = false; return
	var p := P.global_position; var wet := Sea.bath(p) - p.y; if wet < -50.0: _under = false; return
	if P.rig.rag and wet > 1.3: P._get_up()      # water carries: nobody lies on the bottom
	var v := P.velocity; var fast := Vector2(v.x, v.z).length()
	if wet > 0.12 and not _under:
		_under = true; var fall := -v.y; if fall > 1.5 or fast > 2.5: splash(p, clampf(0.25 + fall * 0.10 + fast * 0.04, 0.3, 1.9), Vector3(v.x, 0, v.z) * 0.15)
	elif wet < 0.02: _under = false
	_step -= dt * (0.5 + fast); if wet > 0.08 and wet < 2.2 and _step < 0.0 and fast > 0.4:
		_step = 1.15; var q := Vector3(p.x, p.y + wet, p.z); ring(q, 0.15, 0.9 + 0.25 * fast, 1.3, 0.55); if fast > 1.8 or P._swim > 0.5: var d := WaterFx.drops(18, 0.8); d.one_shot = true; d.explosiveness = 0.8; d.direction = Vector3(v.x * 0.3, 1.2, v.z * 0.3); d.initial_velocity_min = 1.0; d.initial_velocity_max = 2.4; _once(d, q)
		if wet < 0.9: Sfx.at("splash", q, -20.0, randf_range(1.4, 1.8))

# --- a vehicle in the water ----------------------------------------------------------------------
static func kind(v: Vehicle) -> String: return "bus" if v.size.z > 7.0 else ("auto" if v.kind == "auto" or v.size.x < 1.5 else ("lorry" if v.kind in ["lorry", "tractor", "tempo"] else "car"))
## Called by the vehicle itself before it looks for the road. True when the water carries it.
func carry(v: Vehicle, dt: float) -> bool:
	var p := v.global_position; var top := Sea.height(p); var bed := World.P.height(p.x, p.z); var F: Dictionary = v.get_meta("float", {})
	if F.is_empty():
		if Sea.wade(p) < minf(0.55, v.size.y * 0.5): return false
		F = {"full": 0.0, "vy": minf(-absf(v.speed) * 0.05, 0.0), "pitch": 0.0, "t": 0.0, "told": false}; v.set_meta("float", F); stats.cars += 1; var f0 := Vector3(sin(v.rotation.y), 0, cos(v.rotation.y)); var s := absf(v.speed)
		splash(p + f0 * v.size.z * 0.45 * signf(v.speed + 0.01), clampf(0.9 + s * 0.13, 0.9, 3.2), f0 * clampf(s * 0.05, 0, 1.2)); for x in [-1.0, 1.0]: if s > 5.0: splash(p + f0.cross(Vector3.UP) * v.size.x * 0.6 * x, clampf(s * 0.08, 0.5, 1.8), f0.cross(Vector3.UP) * x + f0 * 0.5)
	if F.has("done"): return true
	F.t += dt; if F.t > 50.0 and F.full >= 1.0 and v.driver == null: F["done"] = true; v.speed = 0.0; v.push = Vector3.ZERO
	var H: Array = HULL[kind(v)] if v.size.x > 1.0 else [0.02, 0.6]; var m: float = Vehicle.MASS.get(v.kind, 1200.0); var box := v.size.x * v.size.y * v.size.z
	var deep := clampf((top - p.y) / v.size.y, 0.0, 1.0); F.full = minf(1.0, F.full + dt * deep * 1.7 / float(H[1])); var hollow: float = box * float(H[0]) * (1.0 - F.full) + m / 7800.0      # the steel itself pushes a little water away too
	var up: float = 1000.0 * hollow * deep * G / m; var vy: float = F.vy; var a: float = up - G - vy * absf(vy) * (1.2 if deep > 0.05 else 0.0) - vy * 1.6 * deep; F.vy = clampf(vy + a * dt, -6.0, 3.0); var y: float = p.y + F.vy * dt
	var on_bed: bool = y <= bed; if on_bed: y = bed; F.vy = maxf(F.vy, 0.0)
	if on_bed and top - bed < minf(0.45, v.size.y * 0.35): v.remove_meta("float"); return false      # shallow: the wheels hold again
	var f := Vector3(sin(v.rotation.y), 0, cos(v.rotation.y)); var w := f * v.speed + v.push; var k := 0.45 + 0.9 * deep; w = w.move_toward(Vector3.ZERO, (k * w.length() * w.length() * 0.35 + w.length() * 0.8 + (4.0 if on_bed else 0.1)) * dt); v.speed = w.dot(f); v.push = w - f * v.speed; v.velocity = w; v.move_and_slide(); v.spin_ = lerpf(v.spin_, 0.0, 1 - exp(-1.5 * dt)); v.rotation.y += v.spin_ * dt
	v.global_position.y = y; var go: float = clampf(F.full * 1.5, 0.0, 1.0) * 0.55 * (1.0 if not on_bed else 0.25) + 0.05 * sin(F.t * 1.7) * (1.0 - F.full); F.pitch = lerpf(F.pitch, go, 1 - exp(-1.6 * dt)); v._model.rotation.x = F.pitch; v._model.rotation.z = 0.06 * sin(F.t * 1.3 + 1.0) * (1.0 - F.full)
	v._fall = 0.0; v._slope = 0.0; v._engine.stop(); v._lamp.visible = F.t < 6.0 and v.driver != null
	F["r"] = float(F.get("r", 0.0)) - dt; if F.r <= 0.0 and deep < 0.98: F.r = 0.7; ring(Vector3(p.x, top, p.z), v.size.x * 0.7, v.size.z * 0.75 + 0.6, 1.8, 0.45 if F.t > 2.0 else 0.9)
	if deep >= 0.97 and not on_bed and F.r <= 0.0 or deep >= 0.97 and F.t < 60.0 and F.r <= 0.0: F.r = 0.5; var c := WaterFx.drops(10, 0.5); c.one_shot = true; c.initial_velocity_max = 1.1; _once(c, Vector3(p.x, top, p.z)); ring(Vector3(p.x + randf_range(-0.6, 0.6), top, p.z + randf_range(-0.6, 0.6)), 0.05, 0.5, 0.9, 0.8)      # air comes up
	if v.driver:
		if not F.told and F.t > 0.6: F.told = true; GameState.toast.emit("In the water", "The engine is dead and the car is filling. Get out with F and swim."); if main.get("garage"): var s := Garage.state(v); s.on = false; s.engine = minf(s.engine, 8.0); s["drowned"] = true
		if v.size.x < 1.0 and F.t > 0.35 or deep > 0.93 or F.full > 0.9: var d := v.driver; d.leave_vehicle(); d.global_position = Vector3(v.global_position.x, maxf(top - 1.35, bed + 0.1), v.global_position.z) + v.global_transform.basis.x * (v.size.x * 0.5 + 0.7); d.velocity = Vector3(0, 1.5, 0)
	return true
