class_name Birds extends Node3D
## Birds that belong to water and sky: ducks that drift, herons that stand in the shallows, kites that circle on warm air.
## Which species you meet depends on the land, the hour and the state. Only a handful, only near you.
## The binoculars: [\] or from the bag. The wheel brings things closer, and what you look at gets its name in your collection.
var main: Node
var flock: Array = []            # {rig, sp, how, at, h, t, r}
var on := false
var zoom := 16.0
var seen_now := ""
var _t := 0.0
var _hold := 0.0
var _view := 0
var _r := RandomNumberGenerator.new()
var _lay := CanvasLayer.new()
var _mask := ColorRect.new()
var _say := Label.new()
const RING := "shader_type canvas_item; uniform float asp = 1.78; void fragment(){ vec2 p=(UV-0.5)*vec2(asp,1.0); float d=min(length(p-vec2(-0.24,0.0)),length(p+vec2(-0.24,0.0))); float k=smoothstep(0.452,0.468,d); float e=smoothstep(0.40,0.46,d)*0.45; COLOR=vec4(0.01,0.01,0.012,max(k,e)); }"
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _lay.layer = 3; add_child(_lay); _lay.hide(); var s := ShaderMaterial.new(); s.shader = Shader.new(); s.shader.code = RING; _mask.material = s; _mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _mask.mouse_filter = Control.MOUSE_FILTER_IGNORE; _lay.add_child(_mask)
	_say.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); _say.position.y -= 86; _say.grow_horizontal = Control.GROW_DIRECTION_BOTH; _say.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _say.add_theme_font_size_override("font_size", 22); _say.add_theme_color_override("font_color", Style.CREAM); _lay.add_child(_say)
func clear() -> void:
	for b in flock: if is_instance_valid(b.rig): b.rig.queue_free()
	flock.clear(); down()
func arrive() -> void:
	clear(); _r.seed = hash(World.P.id) + GameState.day
	if not GameState.more.has("spy"): GameState.more["spy"] = 1; Goods.give("binoculars")
## The letters of the land at a place, as Species.pick wants them.
static func land(p: Vector3) -> String:
	var P := World.P; var w: int = Life.current.main.pets.woods(p); var o := "w" if w == 2 else ("f" if w == 1 else "t"); if P.head.kind in ["hill", "ruins"]: o += "h"
	if P.head.state in ["Rajasthan", "Gujarat"] and w > 0: o += "d"
	return o
func _count(how: String) -> int: return flock.filter(func(b): return b.how == how).size()
func _new(sp: String, how: String, at: Vector3) -> Dictionary:
	var a := Animal.make(sp); add_child(a); a.global_position = at; a.rotation.y = _r.randf() * TAU; var b := {"rig": a, "sp": sp, "how": how, "at": at, "h": a.rotation.y, "t": _r.randf() * 5, "r": _r.randf_range(16, 34), "s": 1.0 if _r.randf() < 0.5 else -1.0}; flock.append(b); return b
func _fill(p: Vector3) -> void:
	var late := World.night > 0.5
	if _count("sky") < 2 and not late:
		var L := Species.BIRD.filter(func(q): return q[2] == "kite" and (("s" in q[5]) == (Sea.kind == 1 and Sea.shore(p) > -400.0) or "t" in q[5])); var a := _r.randf() * TAU; var at := p + Vector3(cos(a), 0, sin(a)) * _r.randf_range(20, 90); at.y = World.ground(at) + _r.randf_range(26, 60); if L.size() > 0: _new(L[_r.randi() % L.size()][0], "sky", at)
	if Sea.kind <= 0 or SeaLife.edge(p, 60.0) == INF: return
	for i in 5:
		var a := _r.randf() * TAU; var q := p + Vector3(cos(a), 0, sin(a)) * _r.randf_range(16, 58); var d := Sea.depth(q); var salt := "s" if Sea.kind == 1 else "l"
		if d > 0.5 and _count("float") < 5: var sp := _of("duck", salt); if sp != "": var n := 1 + _r.randi() % 3; for j in n: _new(sp, "float", q + Vector3(j * 0.9, 0, j * 0.6))
		elif d > -0.25 and d < 0.32 and _count("wade") < 4 and not World.P.on_road(q, 1.0): var sp2 := _of("wade", salt); if sp2 != "": _new(sp2, "wade", q)
		if flock.size() > 9: return
func _of(how: String, salt: String) -> String:
	var L := Species.BIRD.filter(func(q): return salt in String(q[5]) and (q[2] == "duck" if how == "duck" else q[1] == "b_wader")); var sum := 0.0; for q in L: sum += float(q[6])
	var u := _r.randf() * sum; for q in L: u -= float(q[6]); if u <= 0: return q[0]
	return ""
func _process(dt: float) -> void:
	if main.state != main.PLAY or not World.P: if on: down()
	if main.state != main.PLAY or not World.P: return
	var p: Vector3 = main.player.global_position; _t -= dt
	if _t <= 0:
		_t = 1.4
		for b in flock.duplicate(): if b.rig.global_position.distance_to(p) > (150.0 if b.how == "sky" else 85.0): b.rig.queue_free(); flock.erase(b)
		if Settings.v.npcs > 0 and main.life.room == null and not main.fly.on: _fill(p)
	for b in flock: _move(b, dt, p)
	if on: _glass(dt)
func _move(b: Dictionary, dt: float, p: Vector3) -> void:
	var a: Animal = b.rig; b.t += dt; var at := a.global_position; var gap := (at - p) * Vector3(1, 0, 1); var near := gap.length()
	if b.how == "sky":
		b.h += b.s * dt * 7.0 / float(b.r); var d := Vector3(sin(b.h), 0, cos(b.h)); at += d * 7.0 * dt; at.y += sin(b.t * 0.23) * 0.5 * dt; a.act = "fly"; a.speed = 0.0; a.rotation = Vector3(0, b.h, -b.s * 0.32); a.global_position = at; a.animate(dt); return
	if b.how != "away" and near < 6.5 and main.player.pace() > 1.6 or b.how != "away" and near < 14.0 and main.player.vehicle and absf(main.player.vehicle.speed) > 5: b.how = "away"; b.h = atan2(gap.x, gap.z) + _r.randf_range(-0.6, 0.6); b.t = 0.0; a.k.flap = 12.0; Sfx.at("chirp", at, -10, 0.6)
	if b.how == "away":      # it takes off, and the next one comes later
		var d := Vector3(sin(b.h), 0, cos(b.h)); at += d * minf(8.0, 2.0 + b.t * 3.0) * dt; at.y += minf(3.0, b.t * 2.4) * dt; a.act = "fly"; a.speed = 0.0; a.rotation = Vector3(-0.15, b.h, 0); a.global_position = at; if near < 70: a.animate(dt)
		if b.t > 12.0: b.at = INF * Vector3.ONE; a.global_position.y += 400.0
		return
	if b.how == "float":
		b.h += sin(b.t * 0.31 + b.r) * dt * 0.5; var d := Vector3(sin(b.h), 0, cos(b.h)); var to := at + d * 0.28 * dt; if Sea.depth(to + d * 1.5) < 0.4: b.h += dt * 2.5; to = at
		a.global_position = Vector3(to.x, Sea.height(to) - a.k.leg * a.scale.y * 0.98 - 0.02 * a.scale.y, to.z); a.rotation = Vector3(0, b.h, 0); a.act = "graze" if fmod(b.t, 11.0) > 9.2 else ""; a.speed = 0.0; if near < 45: a.animate(dt)
		return
	var step := fmod(b.t, 14.0) > 11.0; a.speed = 0.0
	if step: b.h += sin(b.t * 0.7) * dt * 0.7; var d := Vector3(sin(b.h), 0, cos(b.h)); var to := at + d * 0.35 * dt; var w := Sea.depth(to + d * 0.5); if w > 0.34 * a.scale.y or w < -0.4: b.h += dt * 3.0 
	if step: var d := Vector3(sin(b.h), 0, cos(b.h)); var to := at + d * 0.35 * dt; var w := Sea.depth(to); if w < 0.36 * a.scale.y and w > -0.5: at = to; a.speed = 0.35
	a.global_position = Vector3(at.x, World.ground(at), at.z); a.rotation = Vector3(0, b.h, 0); a.act = "graze" if not step and fmod(b.t, 14.0) > 8.8 and fmod(b.t, 14.0) < 9.9 else ""; if near < 45: a.animate(dt)
# --- the binoculars -------------------------------------------------------------------------
func toggle() -> String:
	if on: down(); return ""
	if Goods.count("binoculars") <= 0: GameState.toast.emit("No binoculars", "The shop for bags and gifts sells them."); return ""
	if main.life.room or main.player.vehicle or main.player.air or not main.cam.can_first(): GameState.toast.emit("Binoculars", "Stand outside, on your own feet."); return ""
	on = true; _view = main.cam.view; main.cam.look_from(2); _lay.show(); zoom = 16.0; _hold = 0.0; Sfx.play("click", -10); return ""
func down() -> void:
	if not on: return
	on = false; _lay.hide(); heat = false; _warm(false); main.cam.scope = 0.0; main.cam.look_from(_view); seen_now = ""
func _unhandled_input(e: InputEvent) -> void:
	if main.state != main.PLAY: return
	if on and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: zoom = clampf(zoom * (0.84 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.19), 4.0, 26.0); get_viewport().set_input_as_handled()
	elif e.is_action_pressed("spy"): toggle()
	elif on and e.is_action_pressed("recenter"): heat = not heat; _warm(heat); Sfx.play("click", -12, 1.4); get_viewport().set_input_as_handled()
## Warm bodies shine through the glasses: everything that lives near you gets a marking colour, and the picture turns it into heat.
const WARM := "shader_type spatial; render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never; void fragment(){ ALPHA=0.999; ALBEDO=vec3(1.0,0.0,1.0)*(0.45+0.55*pow(clamp(dot(NORMAL,VIEW),0.0,1.0),0.8)); }"
const HEAT := "shader_type canvas_item; uniform sampler2D s: hint_screen_texture, filter_linear; void fragment(){ vec3 c=texture(s,SCREEN_UV).rgb; float m=min(c.r,c.b)-c.g; float l=dot(c,vec3(0.3,0.6,0.1)); vec3 cold=mix(vec3(0.01,0.02,0.10),vec3(0.10,0.34,0.52),l); float h=clamp((m-0.25)*1.35,0.0,1.0); vec3 hot=mix(vec3(0.85,0.16,0.05),vec3(1.0,0.95,0.55),h); COLOR=vec4(mix(cold,hot,smoothstep(0.18,0.30,m)),1.0); }"
var heat := false
var _ht := 0.0
var _hot: Array = []
var _hm: ShaderMaterial
var _hr: ColorRect
func bodies(p: Vector3, far: float) -> Array:
	var o := []; for b in flock: o.append(b.rig)
	for b in main.pets.strays: o.append(b)
	for n in get_tree().get_nodes_in_group("npc"): o.append(n)
	for s in main.fair.sites: for b in s.beasts: o.append(b[0])
	return o.filter(func(n): return is_instance_valid(n) and n is Node3D and n.is_visible_in_tree() and n.global_position.distance_to(p) < far)
func _warm(yes: bool) -> void:
	for g in _hot: if is_instance_valid(g): g.material_overlay = null
	_hot.clear(); if _hr: _hr.visible = yes
	if not yes: return
	if _hm == null: _hm = ShaderMaterial.new(); _hm.shader = Shader.new(); _hm.shader.code = WARM; _hr = ColorRect.new(); var q := ShaderMaterial.new(); q.shader = Shader.new(); q.shader.code = HEAT; _hr.material = q; _hr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _hr.mouse_filter = Control.MOUSE_FILTER_IGNORE; _lay.add_child(_hr); _lay.move_child(_hr, 0)
	for n in bodies(main.cam.cam.global_position, 220.0): for g in n.find_children("*", "GeometryInstance3D", true, false): if g.material_overlay == null: g.material_overlay = _hm; _hot.append(g)
func _glass(dt: float) -> void:
	if main.life.room or main.player.vehicle or main.player.air: down(); return
	main.cam.scope = zoom; (_mask.material as ShaderMaterial).set_shader_parameter("asp", _mask.size.x / maxf(1.0, _mask.size.y)); var c: Camera3D = main.cam.cam; var o := c.global_position; var f := -c.global_basis.z; var best := ""; var ba := deg_to_rad(zoom * 0.30); var bd := 0.0; var id := ""; var page := ""
	for q in around(o, 260.0): var to: Vector3 = q[0] - o; var a := to.angle_to(f); if a < ba: ba = a; best = q[1]; bd = to.length(); id = q[2]; page = q[3]
	_hold = _hold + dt if best != "" and best == seen_now else 0.0; seen_now = best; var mag := 75.0 / zoom
	_say.text = "%s   %d m      %.0f ×" % [best, int(bd), mag] if best != "" else "%.0f ×      Wheel: closer. V: warm bodies. \\ puts them away." % mag
	_ht -= dt; if heat and _ht <= 0.0: _ht = 0.6; _warm(true)
	if _hold > 0.7 and page != "" and not Seen.book()[page].has(id): Seen.add(page, id); GameState.count("spotted")
## Everything alive that can be named: [where, name, id, page of the collection].
func around(p: Vector3, far: float) -> Array:
	var o := []
	for b in flock: if b.how != "gone" and b.rig.global_position.distance_to(p) < far: o.append([b.rig.global_position + Vector3.UP * float(b.rig.k.look) * 0.6, b.sp, b.sp, "bird"])
	for b in main.pets.strays: if is_instance_valid(b) and b.global_position.distance_to(p) < far: var s: String = b.sp; o.append([b.global_position + Vector3.UP * float(b.rig.k.look) * 0.6, s if s != "" else String(b.rig.k.name).capitalize(), s if s != "" else b.kind, Species.all()[s].set if s != "" else "animal"])
	return o
