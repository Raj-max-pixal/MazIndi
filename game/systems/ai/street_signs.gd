class_name StreetSigns extends Node3D
## Two small signs in the street. A green line around the vehicle you can take now, and a "?" over an officer who is not sure about you:
## somebody has shouted, but nobody has reported you yet, or they have lost sight of you. "!" the moment one of them sees you.
const LINE := "shader_type spatial; render_mode unshaded, cull_front, shadows_disabled, fog_disabled; uniform float w = 0.03;
void vertex() { float d = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); VERTEX += NORMAL * w * clamp(d * 0.22, 0.5, 2.0); }
void fragment() { ALBEDO = vec3(0.16, 0.92, 0.36); }"
var main: Node
var stats := {"asked": 0, "seen": 0}
var line: MeshInstance3D = null      # the green line
var _of: Node3D = null
var _mat: ShaderMaterial = null
var _t := 0.0
var _stars := 0
var _now := 0.0
func arrive() -> void: around(null)
## The vehicle beside you, or nothing.
func around(v: Node3D) -> void:
	if v == _of and (v == null or is_instance_valid(line)): return
	if is_instance_valid(line): line.queue_free()
	line = null; _of = null; if v == null or not is_instance_valid(v): return
	var lite := v.find_child("lite", true, false) as MeshInstance3D; if lite == null or lite.mesh == null or lite.mesh.get_surface_count() == 0: return
	if _mat == null: _mat = ShaderMaterial.new(); _mat.shader = Shader.new(); _mat.shader.code = LINE
	_of = v; line = MeshInstance3D.new(); line.mesh = lite.mesh; line.material_override = _mat; line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lite.get_parent().add_child(line); line.transform = lite.transform
func _process(dt: float) -> void:
	if main.state != main.PLAY or not World.P: return
	if _of and (not is_instance_valid(_of) or main.player.vehicle != null or _of.global_position.distance_to(main.player.global_position) > 9.0): around(null)
	_now += dt; _t -= dt; if _t > 0.0: return
	_t = 0.3; var L: Law = main.traffic.law; var n := L.stars(); var doubt := n == 0 and L.pending > 0.2 or n > 0 and L.blind > 3.0; var now := n > _stars; _stars = n; var p: Vector3 = main.player.global_position
	for o: Npc in main.traffic.people:
		var s := o.get_node_or_null("sign") as Label3D
		if o.brain.job != "police" or o.dead:
			if s: s.queue_free()
			continue
		var near := o.global_position.distance_to(p) < 32.0; var want := "" if not near else ("!" if now else ("?" if doubt else ""))
		if want == "":
			if s and (not near or float(s.get_meta("till")) < _now): s.queue_free()
			continue
		if s and s.text == want: s.set_meta("till", _now + 0.9); continue
		if s and s.text == "!" and float(s.get_meta("till")) > _now: continue
		if s == null: s = Label3D.new(); s.name = "sign"; s.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.font = Style.font(false, 800); s.font_size = 96; s.outline_size = 22; s.pixel_size = 0.0052; s.position.y = 2.25; s.no_depth_test = true; o.add_child(s)
		s.text = want; s.modulate = Color(1.0, 0.82, 0.16) if want == "?" else Color(1.0, 0.26, 0.16); s.set_meta("till", _now + 1.5); stats["asked" if want == "?" else "seen"] += 1
