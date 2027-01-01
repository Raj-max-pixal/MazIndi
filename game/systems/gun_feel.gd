class_name GunFeel extends Node3D
## How a shot feels: the view jumps up and comes back, holding the trigger costs accuracy, the hand is pushed back, brass shells fly out and ring on the road,
## every material answers in its own way, and the cross in the middle shows all of it.
const SHELLS := 14
const BITS := 6
var A: Arms
var heat := 0.0                    # 0 calm hand, 1 sprayed
var hit := ""                      # "", hit, head, down: what the last round did
var hit_t := 0.0
var _rise := 0.0                   # what is still to be added to the view
var _back := 0.0                   # what will come down again
var _since := 9.0
var _shell: Array = []             # [node, speed, spin, age, has rung]
var _bits: Array[CPUParticles3D] = []
var _k := 0
var _j := 0
func _ready() -> void:
	var b := MeshBuilder.new(); b.lathe("gold", Vector3.ZERO, [Vector2(0, 0), Vector2(0.005, 0), Vector2(0.005, 0.022), Vector2(0.0035, 0.026), Vector2(0, 0.026)], 7, Color(0.85, 0.62, 0.25)); var m := b.commit()
	for i in SHELLS: var o := MeshInstance3D.new(); o.mesh = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visibility_range_end = 14.0; o.hide(); add_child(o); _shell.append([o, Vector3.ZERO, Vector3.ZERO, 99.0, false])
	for i in BITS:
		var p := CPUParticles3D.new(); p.emitting = false; p.one_shot = true; p.explosiveness = 1.0; p.amount = 9; p.lifetime = 0.45; p.local_coords = false; p.gravity = Vector3(0, -9.8, 0); p.scale_amount_min = 0.5; p.scale_amount_max = 1.2; p.visibility_range_end = 70.0; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var q := BoxMesh.new(); q.size = Vector3.ONE * 0.022; var s := StandardMaterial3D.new(); s.vertex_color_use_as_albedo = true; s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; q.material = s; p.mesh = q; add_child(p); _bits.append(p)
## How much wider the next round may go.
func wide() -> float: return (1.0 + heat * (1.1 if A.aiming else 1.8)) * (0.68 if A.player._crouch else 1.0)
func shot(G: Dictionary, grip: bool) -> void:
	var k: float = G.kick * (0.55 if grip else 1.0) * (0.75 if A.player._crouch else 1.0) * (0.35 if Settings.v.calm else 1.0)
	_rise += k * 1.5; _since = 0.0; A.player.cam.yaw += randf_range(-0.35, 0.35) * k; heat = minf(1.0, heat + (0.16 if G.auto else 0.42)); A.player.rig.push_back = minf(1.0, A.player.rig.push_back + clampf(G.kick * 22.0, 0.25, 1.0))
	if A.id != "revolver" and A.id != "country": _throw(Arms.muzzle(A.player.rig) - A.player.rig.global_basis.z * 0.28)
	get_tree().create_timer(0.16).timeout.connect(func(): if World.P and not DayNight.indoors: Sfx.play(G.snd, -20, 0.62))      # the street answers
func _throw(at: Vector3) -> void:
	var q: Array = _shell[_k]; _k = (_k + 1) % SHELLS; var B := A.player.rig.global_basis.orthonormalized(); var o: MeshInstance3D = q[0]; o.show(); o.global_position = at; q[1] = -B.x * randf_range(1.3, 2.1) + Vector3.UP * randf_range(1.6, 2.4) - B.z * randf_range(0.0, 0.5) + A.player.velocity; q[2] = Vector3(randf_range(-20, 20), randf_range(-9, 9), randf_range(-20, 20)); q[3] = 0.0; q[4] = false
## What flies off where a round strikes.
func strike(p: Vector3, n: Vector3, c: Object) -> String:
	var what := "metal" if c is Vehicle or c is TrafficCar or c is RigidBody3D else ("earth" if n.y > 0.75 else "wall"); var q := _bits[_j]; _j = (_j + 1) % BITS; q.global_position = p + n * 0.03; q.direction = n; q.spread = 55.0 if what != "metal" else 70.0
	q.initial_velocity_min = {"metal": 3.0, "earth": 1.5, "wall": 1.2}[what]; q.initial_velocity_max = {"metal": 7.0, "earth": 3.6, "wall": 3.2}[what]; q.color = {"metal": Color(1.0, 0.82, 0.42), "earth": Color(0.42, 0.33, 0.24), "wall": Color(0.74, 0.70, 0.63)}[what]; q.lifetime = 0.28 if what == "metal" else 0.5; q.restart()
	if what == "metal": Sfx.at("hit", p, -6, randf_range(1.7, 2.1))
	return what
func mark(k: String) -> void: hit = k; hit_t = 0.35 if k == "down" else 0.2
func _process(dt: float) -> void:
	_since += dt; hit_t -= dt; heat = move_toward(heat, 0.0, dt * (1.6 if _since > 0.14 else 0.0)); var P: Player = A.player; if P == null: return
	P.rig.push_back = move_toward(P.rig.push_back, 0.0, dt * 6.0)
	if _rise > 0.0005: var s := minf(_rise, _rise * (1.0 - exp(-38.0 * dt)) + 0.0002); _rise -= s; _back += s * 0.72; P.cam.pitch = minf(0.5, P.cam.pitch + s)
	elif _back > 0.0005 and _since > 0.10: var s := minf(_back, _back * (1.0 - exp(-7.0 * dt)) + 0.0002); _back -= s; P.cam.pitch -= s
	for q in _shell:
		if q[3] > 4.0: continue
		q[3] += dt; var o: MeshInstance3D = q[0]; if q[3] > 4.0: o.hide(); continue
		if q[1] == Vector3.ZERO: continue
		q[1].y -= 9.8 * dt; o.position += q[1] * dt; o.rotation += q[2] * dt; var g := P.global_position.y + 0.012
		if q[1].y < 0.0 and o.global_position.y < g:
			o.global_position.y = g; if not q[4]: q[4] = true; q[1] = Vector3(q[1].x * 0.4, -q[1].y * 0.32, q[1].z * 0.4); Sfx.at("coin", g_(o), -24, randf_range(2.4, 2.9))
			else: q[1] = Vector3.ZERO; o.rotation = Vector3(PI / 2, randf() * TAU, 0)
static func g_(o: Node3D) -> Vector3: return o.global_position
## Raising the gun looks for whoever attacks you close to the middle, and turns the view to them: a touchpad is no mouse. Nobody else is ever chosen.
func help(dt: float, since: float) -> void:
	if since > 0.22: return
	var c := A.player.cam.cam.global_position; var f := Vector3(-sin(A.player.cam.yaw) * cos(A.player.cam.pitch), sin(A.player.cam.pitch), -cos(A.player.cam.yaw) * cos(A.player.cam.pitch)); var best := foe(c, f); if best == null: return
	var d := (best.global_position + Vector3.UP * 1.15 - c).normalized(); var k := 1.0 - exp(-16.0 * dt); A.player.cam.yaw = lerp_angle(A.player.cam.yaw, atan2(-d.x, -d.z), k); A.player.cam.pitch = lerpf(A.player.cam.pitch, asin(d.y), k)
func foe(c: Vector3, f: Vector3) -> Npc:
	var best: Npc = null; var ba := 0.24
	for n in A.main.traffic.people:
		if n.dead or n.state == "down" or not n.state in ["fight", "arrest"] or n.target != A.player: continue
		var q: Vector3 = n.global_position + Vector3.UP * 1.15 - c; if q.length() > 45.0: continue
		var a := q.normalized().angle_to(f); if a < ba and Arms.ray(c + q.normalized() * 2.2, q.normalized(), q.length() - 2.6, 17).is_empty(): best = n; ba = a
	return best
func draw(H: Control, g: float, loading: float) -> void:
	var c := H.size / 2; if loading > 0.0: H.draw_arc(c, 17.0, -PI / 2, -PI / 2 + TAU * (1.0 - loading), 28, Color(0, 0, 0, 0.5), 5.0); H.draw_arc(c, 17.0, -PI / 2, -PI / 2 + TAU * (1.0 - loading), 28, Style.MARI, 2.5); return
	for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: H.draw_line(c + d * g, c + d * (g + 9), Color(0, 0, 0, 0.6), 4.0); H.draw_line(c + d * g, c + d * (g + 9), Style.CREAM, 2.0)
	H.draw_circle(c, 1.6, Style.CREAM); if hit_t <= 0.0 or hit == "": return
	var col: Color = {"hit": Style.CREAM, "head": Style.MARI, "down": Style.VERM}[hit]; var L := 11.0 if hit == "down" else 8.0
	for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: var u: Vector2 = d.normalized(); H.draw_line(c + u * 6.0, c + u * (6.0 + L), Color(0, 0, 0, 0.6), 4.5); H.draw_line(c + u * 6.0, c + u * (6.0 + L), col, 2.5)
