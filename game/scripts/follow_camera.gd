class_name FollowCamera extends Node3D
## Third-person orbit camera. A swept sphere keeps it out of walls.
var target: Node3D
var yaw := 0.0
var pitch := -0.16
var crouch := 0.0
var cam := Camera3D.new()
var active := true
var side := 0.42                     # how far the camera stands beside the shoulder
var _dist := 3.4
var _want := 3.4
var _height := 1.55
var _pivot := Vector3.ZERO
var _veh: Vehicle
var _idle := 0.0
var _probe := SphereShape3D.new()

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; cam.near = 0.12; cam.far = 5000; add_child(cam); _probe.radius = 0.22; process_priority = 10
func snap() -> void: _pivot = target.global_position + Vector3.UP * _height; _dist = _want
func follow_vehicle(v: Vehicle) -> void: _veh = v; _want = v.spec.cam_dist; _height = v.spec.cam_height; pitch = -0.2; _idle = 9
func follow_player() -> void: side = 0.42; _veh = null; _want = 3.4; _height = 1.55
## [V] goes round: behind, further behind, through the eyes (first person), from the front looking at you (second person), from high above (eagle).
## Walking and driving keep their direction in every view: only the picture is taken from another side.
const VIEWS := ["Behind you", "Behind you, further away", "Through your own eyes", "From the front: you see your face", "Eagle eye, from high above"]
var view := 0
func seen_as() -> int: return 0 if view >= 3 and (scope > 0 or _want <= 1.6 or DayNight.indoors and view == 4 or (target as Player).air or get_parent().get("arms") and get_parent().arms.aiming) else view
var _was := false
var _vy := 0.0
func can_first() -> bool: var p := target as Player; return p != null and p.air == null and p.rig.visible and p.resting.is_empty() and not _veh is Aeroplane and not (_veh and (_veh.spec.has("water") or _veh.spec.seat == null))
func look_from(v: int) -> void:
	if v == 2 and get_parent().get("film"): get_parent().film.stop()      # whoever wants to see through the eyes gets it at once
	_fv = null; view = v; yaw = _veh.rotation.y + PI if v == 2 and _veh else yaw; _vy = _veh.rotation.y if _veh else 0.0; pitch = -0.04 if v == 2 else pitch
## Seen from the seat you look a little down at first, so that wheel or handlebar and your hands are in the picture.
var _fv: Node3D = null
var _bare: CharacterRig = null      # on two wheels the eyes sit back behind the bar, so your own head and hair would be in the way
func _headless(r: CharacterRig, on: bool) -> void:
	if _bare and is_instance_valid(_bare) and (not on or _bare != r): _bare.skel.set_bone_pose_scale(_bare.skel.find_bone("head"), Vector3.ONE); _bare = null
	if on: _bare = r; r.skel.set_bone_pose_scale(r.skel.find_bone("head"), Vector3.ONE * 0.01)
func _first(dt: float) -> void:
	if _veh != _fv: pitch = -0.04 if _veh == null else (-0.17 if _veh.size.x > 1.0 else -0.42); _fv = _veh
	var p := target as Player; var s := p.rig.skel; var h: Vector3 = (s.global_transform * s.get_bone_global_pose(s.find_bone("head"))).origin
	if not _was: _was = true; cam.near = 0.04; _vy = _veh.rotation.y if _veh else 0.0
	if _veh: yaw += wrapf(_veh.rotation.y - _vy, -PI, PI); _vy = _veh.rotation.y; if _idle > 2.5 and absf(_veh.speed) > 2: yaw = lerp_angle(yaw, _veh.rotation.y + PI, 1 - exp(-3.0 * dt))
	var b := Basis.from_euler(Vector3(pitch, yaw, 0)); var flat := Vector3(-b.z.x, 0, -b.z.z).normalized(); h += Vector3.UP * 0.085 + flat * (0.17 if _veh == null or _veh.size.x > 1.0 else 0.0); _headless(p.rig, _veh != null and _veh.size.x <= 1.0); _pivot = h
	if _veh and _veh.has_meta("st"): var q: Dictionary = _veh.get_meta("st"); h += Vector3(sin(_veh.rotation.y), 0, cos(_veh.rotation.y)) * float(q.get("seat_z", 0.0)) + Vector3.UP * float(q.get("seat_y", 0.0))
	cam.global_transform = Transform3D(b, h); cam.fov = lerpf(cam.fov, scope if scope > 0 else Settings.v.fov + 6.0 + shake_fov() * 0.4, 1 - exp(-10 * dt))
## Standing for the mirror: the figure is shown from the front, in the free part of the picture beside a list that is `list` wide (of the drawn width).
## h: how high the camera looks, d: how far it stands, fov: how narrow it looks. The camera turns aside instead of moving aside, so no wall comes between.
var frame := {}
var _fr := {}
func pose_for(h: float, d: float, fov: float, list := 560.0) -> void:
	frame = {"h": h, "d": d, "fov": fov, "list": list}; if _fr.is_empty(): _fr = frame.duplicate()
func pose_off() -> void: frame = {}; _fr = {}
func _framed(dt: float) -> void:
	var k := 1.0 - exp(-7.0 * dt); for q in ["h", "d", "fov"]: _fr[q] = lerpf(_fr[q], frame[q], k)
	if _was: _was = false; cam.near = 0.12; _headless(null, false)
	var dir := Vector3(sin(yaw), 0, cos(yaw)); var sz := get_viewport().get_visible_rect().size; var turn := atan(float(frame.list) / sz.x * (sz.x / sz.y) * tan(deg_to_rad(_fr.fov) * 0.5))
	_pivot = target.global_position + Vector3.UP * _fr.h; _dist = _fr.d; if target is Player: (target as Player).rig.visible = true
	cam.fov = _fr.fov; cam.global_transform = Transform3D(Basis(Vector3.UP, yaw + turn), _pivot + dir * _fr.d)
## The direction with the most room before the figure: the camera has to stand there. Starts with the one you look into already.
func free_side(from: float, d: float) -> float:
	var best := from; var most := -1.0; var q := PhysicsShapeQueryParameters3D.new(); q.shape = _probe; q.collision_mask = 1 | 4 | 8 | 16; if target is CollisionObject3D: q.exclude = [(target as CollisionObject3D).get_rid()]
	for i in 16:
		var a := from + (i + 1) / 2 * (TAU / 16.0) * (1 if i % 2 else -1); q.transform.origin = target.global_position + Vector3.UP * 1.3; q.motion = Vector3(sin(a), 0, cos(a)) * (d + 0.15); var f: float = get_world_3d().direct_space_state.cast_motion(q)[0]; if f > most + 0.02: most = f; best = a
		if most > 0.99: break
	return best
func fly(dist: float, h: float) -> void: _veh = null; _want = dist; _height = h
var _bs := 0.0
var _n := 0.0
var scope := 0.0                 # looking through a rifle scope
func shake_fov() -> float: return 0.0 if Settings.v.calm else _bs * 9.0 + clampf(((_veh.speed if _veh else (target as Player).velocity.length()) - 5) * 0.55, 0, 12)
func _process(dt: float) -> void:
	if not active or not target: return
	if not frame.is_empty(): _framed(dt); return
	var l := GameInput.look_delta(dt); yaw -= l.x; pitch = clampf(pitch - l.y, -1.15, 0.55); _idle = 0.0 if l.length() > 0.0005 else _idle + dt
	if GameInput.just("recenter"):
		if view == 2 or not can_first(): yaw = (target as Player).heading + PI
		look_from((view + 1) % 5); GameState.toast.emit(VIEWS[view], "")
	if view == 2 and can_first() and _want > 1.6: _first(dt); return
	if _was: _was = false; cam.near = 0.12; _headless(null, false); snap()
	if _veh is Aeroplane and _idle > 0.8: yaw = lerp_angle(yaw, _veh.rotation.y + PI, 1 - exp(-2.2 * dt)); pitch = lerpf(pitch, clampf(_veh.pitch * 0.6 - 0.13, -0.6, 0.3), 1 - exp(-1.6 * dt))
	if _veh and _idle > 1.2 and absf(_veh.speed) > 1.5: yaw = lerp_angle(yaw, _veh.rotation.y + (PI if _veh.speed > 0 else 0.0), 1 - exp(-2.6 * dt))
	if (target as Player).air and _idle > 1.5 and (target as Player).air.state != Skydive.PLANE: yaw = lerp_angle(yaw, (target as Player).heading + PI, 1 - exp(-1.8 * dt))
	var base := target.get_global_transform_interpolated().origin if not _veh else _veh.get_global_transform_interpolated().origin
	var p := base + Vector3.UP * (_height - crouch * 0.5); _pivot.x = p.x; _pivot.z = p.z; _pivot.y = lerpf(_pivot.y, p.y, 1 - exp(-14 * dt))
	var sv := seen_as(); var b := Basis.from_euler(Vector3(pitch if sv != 4 else clampf(pitch - 1.0, -1.45, -0.95), yaw + (PI if sv == 3 else 0.0), 0)); var side := b.x * (side if not _veh and sv < 3 else 0.0); var W := _want * (0.74 if DayNight.indoors and not _veh else 1.0) * (7.5 if sv == 4 and not _veh else (4.2 if sv == 4 else 1.0)) * (0.8 if sv == 3 and not _veh else 1.0) * (1.75 if view == 1 and _want > 1.6 and scope == 0 else 1.0); var back := b.z * W + side
	var q := PhysicsShapeQueryParameters3D.new(); q.shape = _probe; q.collision_mask = 17 if _veh else 25; q.transform.origin = _pivot; q.motion = back
	var f: float = get_world_3d().direct_space_state.cast_motion(q)[0]; var d := maxf(0.35, W * f)
	_dist = d if d < _dist else lerpf(_dist, d, 1 - exp(-5 * dt))
	if target is Player and not _veh: (target as Player).rig.visible = (_dist > 0.95 or TalkScene.on is FilmScene) and not (TalkScene.on is FilmScene and TalkScene.on._gone.has("You")) and not ((target as Player).air and (target as Player).air.state == Skydive.PLANE)      # pressed against a wall: look past the character
	_bs = move_toward(_bs, _veh.boost if _veh else 0.0, dt * 3.5); _n += dt; var sh := (clampf((absf(_veh.speed) - 18) / 30.0, 0, 1) * 0.010 + _bs * 0.014) if _veh and not Settings.v.calm and not _veh is Aeroplane else 0.0; var jig := Vector3(sin(_n * 47) + sin(_n * 31), cos(_n * 53) + sin(_n * 23), 0) * sh
	cam.global_transform = Transform3D(b * Basis(Vector3.BACK, (_veh._slip * -0.10 if _veh and not Settings.v.calm else 0.0)), _pivot + back * (_dist / W) + b * jig + _push()); cam.fov = lerpf(cam.fov, scope if scope > 0 else Settings.v.fov + shake_fov() + (7.0 if DayNight.indoors else 0.0), 1 - exp((-14 if scope > 0 else -5) * dt))
func _push() -> Vector3: var m = get_parent().get("impact"); return m.off if m else Vector3.ZERO
