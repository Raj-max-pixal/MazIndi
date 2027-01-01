class_name Drone extends Node3D
## A small camera drone: you stand with the remote in your hands, it flies. Photos go to the phone; once a day a paper pays for a picture of a famous place from above.
const RANGE := 320.0
const FULL := 240.0                   # seconds in the air
var main: Node
var on := false
var body: Node3D
var cam := Camera3D.new()
var focus := Node3D.new()
var left := 0.0
var shots := 0
var v := Vector3.ZERO
var yaw := 0.0
var _tilt := -0.35
var _home := Vector3.ZERO
var _rotor: Array = []
var _lay := CanvasLayer.new()
var _say := Label.new()
var _hum := AudioStreamPlayer3D.new()
var _busy := false
var _far := 0.0
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; cam.far = 9000; cam.near = 0.05; cam.fov = 72; add_child(cam); add_child(focus); _lay.layer = 3; add_child(_lay); _lay.hide()
	_say.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); _say.position.y = 96; _say.grow_horizontal = Control.GROW_DIRECTION_BOTH; _say.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _say.add_theme_font_size_override("font_size", 20); _say.add_theme_color_override("font_outline_color", Color.BLACK); _say.add_theme_constant_override("outline_size", 6); _lay.add_child(_say)
	_hum.stream = Sfx.stream("engine_auto"); _hum.pitch_scale = 2.6; _hum.volume_db = -22; _hum.unit_size = 3; _hum.max_distance = 50; add_child(_hum)
static func model() -> Node3D:
	var n := Node3D.new(); var b := MeshBuilder.new(); var D := Color(0.12, 0.12, 0.13); var W := Color(0.90, 0.91, 0.92); b.lathe("gloss", Vector3(0, -0.03, 0), [Vector2(0, 0), Vector2(0.07, 0.01), Vector2(0.085, 0.04), Vector2(0.05, 0.075), Vector2(0, 0.08)], 16, W); b.box("gloss", Vector3(0, 0.0, 0.07), Vector3(0.07, 0.045, 0.10), W, "fblrtd"); b.lathe("gloss", Vector3(0, -0.075, 0.10), [Vector2(0, 0), Vector2(0.025, 0.01), Vector2(0.025, 0.04), Vector2(0, 0.05)], 10, D); b.box("lampr", Vector3(0, 0.01, -0.085), Vector3(0.04, 0.012, 0.01), Color(1, 0.1, 0.1), "fblrtd")
	for x in [-1.0, 1.0]: for z in [-1.0, 1.0]: ShoreNets.bar(b, "gloss", Vector3(x * 0.04, 0.0, z * 0.05), Vector3(x * 0.17, 0.02, z * 0.16), 0.010, W); b.lathe("metal", Vector3(x * 0.17, 0.0, z * 0.16), [Vector2(0.014, 0), Vector2(0.014, 0.04), Vector2(0, 0.045)], 8, D); ShoreNets.bar(b, "gloss", Vector3(x * 0.06, -0.02, z * 0.05), Vector3(x * 0.07, -0.10, z * 0.05), 0.005, D)
	var m := MeshInstance3D.new(); m.mesh = b.commit(); n.add_child(m)
	for x in [-1.0, 1.0]: for z in [-1.0, 1.0]: var r := MeshBuilder.new(); r.box("flat", Vector3.ZERO, Vector3(0.20, 0.003, 0.018), D, "fblrtd"); var q := MeshInstance3D.new(); q.mesh = r.commit(); q.position = Vector3(x * 0.17, 0.05, z * 0.16); q.name = "r%d%d" % [int(x > 0), int(z > 0)]; n.add_child(q)
	n.scale = Vector3.ONE * 1.5; return n
func can() -> String:
	var P: Player = main.player; if main.life.room or DayNight.indoors or P.global_position.y > 2000.0: return "It needs the open sky."
	if P.vehicle or P.air or main.race.active() or main.fly.on: return "Stand still on your own feet."
	if Weather.rain > 0.35: return "Not in this rain."
	for f in main.life.facilities("airport"): if Vector2(f.p[0] - P.global_position.x, f.p[2] - P.global_position.z).length() < 900.0: return "An airport is near. Drones are not allowed here."
	return ""
func toggle() -> String:
	if on: land(); return ""
	var w := can(); if w != "": return w
	if not main.life.busy.is_empty(): return "Finish what you are doing first."
	var P: Player = main.player; on = true; shots = 0; left = FULL; _far = 0.0; v = Vector3.ZERO; yaw = P.heading; _tilt = -0.25; _home = P.global_position; body = model(); add_child(body); _rotor = body.get_children().slice(1); body.global_position = _home + Vector3(sin(yaw), 1.2, cos(yaw)) * Vector3(1.4, 1, 1.4)
	main.life._do("thumbs", INF, func(): _off()); main.life.busy["drone"] = true; P.cam.active = false; cam.current = true; main.world.focus = focus; _lay.show(); _hum.play(); main.hud.set_prompt(""); main.hud.say_prompt(""); GameState.count("drone"); _place(0.0); return ""
func land() -> void:
	if on and main.life.busy.has("drone"): main.life.busy.left = 0.0; main.life._busy(0.0)
	else: _off()
func _off() -> void:
	if not on: return
	on = false; _lay.hide(); _hum.stop(); if is_instance_valid(body): body.queue_free()
	body = null; main.player.cam.active = true; main.player.cam.cam.current = true; main.player.cam.snap(); main.world.focus = main.player; main.player.rig.act = ""
func _process(dt: float) -> void:
	if not on: return
	if main.state != main.PLAY: return
	if not main.life.busy.has("drone"): _off(); return
	_place(dt); var g := GameInput
	if g.just("interact") or g.just("punch"): photo()
	elif g.just("vehicle") or left <= 0.0: land(); GameState.toast.emit("The drone is back in your hand" if left > 0.0 else "Battery empty", "%d photos, %d m away at the farthest." % [shots, int(_far)])
func _place(dt: float) -> void:
	var g := GameInput; if dt > 0.0: var l := g.look_delta(dt); yaw -= l.x; _tilt = clampf(_tilt - l.y, -1.5, 0.35); left -= dt
	var mv := g.move_vector() if dt > 0.0 else Vector2.ZERO; var up := float(g.held("jump")) - float(g.held("crouch")); var f := Vector3(sin(yaw), 0, cos(yaw)); var r := -f.cross(Vector3.UP); var fast := 17.0 if g.held("sprint") else 9.0; var wind := Vector3(sin(left * 0.7), 0.4 * sin(left * 1.3), cos(left * 0.5)) * 0.18
	v = v.lerp((f * -mv.y - r * mv.x) * fast + Vector3.UP * up * 5.5 + wind, 1.0 - exp(-2.6 * dt)); var p := body.global_position; var to := p + v * dt
	if dt > 0.0:      # walls and roofs stop it, it bumps back a little
		var q := PhysicsRayQueryParameters3D.create(p, to + v.normalized() * 0.4, 17); var h := get_world_3d().direct_space_state.intersect_ray(q); if not h.is_empty(): v = v.bounce(h.normal) * 0.35 + h.normal * 0.6; to = p; Sfx.at("click", p, -8)
	to = World.clamp_pos(to); to.y = clampf(to.y, World.ground(to) + 0.5, World.ground(to) + 160.0); var d := to - _home; if Vector2(d.x, d.z).length() > RANGE: to = p; v *= -0.3
	body.global_position = to; _far = maxf(_far, to.distance_to(_home)); focus.global_position = to; body.rotation = Vector3(clampf(-mv.y * 0.25, -0.3, 0.3), yaw, clampf(mv.x * 0.25, -0.3, 0.3)); for q in _rotor: q.rotate_y(dt * 60.0)
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(_tilt, yaw + PI, 0)), to + f * 0.24 + Vector3.DOWN * 0.10); _hum.global_position = to; _hum.pitch_scale = 2.5 + v.length() * 0.03
	_say.text = Touch.say("%d m high   %d m away   battery %d %%\n[W] [A] [S] [D] fly   [SPACE] up   [CTRL] down   [E] photo   [F] bring it back" % [int(to.y - World.ground(to)), int(Vector2(d.x, d.z).length()), int(100.0 * maxf(0.0, left) / FULL)])
## What the camera looks at: the famous building or the site of ours nearest to the middle of the picture.
func subject() -> String:
	var o := cam.global_position; var f := -cam.global_basis.z; var best := ""; var ba := 0.42
	for l in World.P.head.get("landmarks", []): var to := Vector3(l.p[0], l.p[1] + 8.0, l.p[2]) - o; if to.length() < 420.0 and to.angle_to(f) < ba: ba = to.angle_to(f); best = String(l.get("name", l.get("n", "")))
	for s in main.fair.sites: if s.r >= 12.0: var to: Vector3 = s.global_position + Vector3.UP * 3.0 - o; if to.length() < 260.0 and to.angle_to(f) < ba: ba = to.angle_to(f); best = s.name_ if s.name_ != "" else Kinds.title(s.kind)
	return best
func photo() -> void:
	if _busy: return
	_busy = true; var what := subject(); _lay.hide(); var was: bool = main.hud.visible; main.hud.hide(); for i in 2: await get_tree().process_frame
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(Phone.PHOTOS); var n := Phone.PHOTOS + "%s_%d.jpg" % [World.P.id, int(Time.get_unix_time_from_system() * 10)]; var im := get_viewport().get_texture().get_image() if DisplayServer.get_name() != "headless" else null; if im: im.save_jpg(n, 0.92)
	main.hud.visible = was; _lay.visible = on; shots += 1; GameState.count("photo"); Sfx.play("click", -2, 0.7); _busy = false
	if what == "": GameState.toast.emit("Photo %d" % shots, "In Photos on your phone."); return
	Seen.add("place", what); var B: Dictionary = GameState.more.get_or_add("drone", {}); if int(B.get(what, -1)) == GameState.day: GameState.toast.emit(what, "From above. The paper has this one already today."); return
	B[what] = GameState.day; var high: bool = cam.global_position.y - World.ground(cam.global_position) > 18.0; var pay := 220 if high else 90; GameState.coins += pay; GameState.toast.emit(what, "From above! The paper pays ₹%d." % pay if high else "From the side: ₹%d. Higher up it is worth more." % pay)
