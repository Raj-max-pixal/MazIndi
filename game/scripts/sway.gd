class_name Sway extends Node
## Clothes that follow the body: the hem of a shirt lifts and falls with the step, a dhoti or sari swings from side to side, the wind plays with the lower edge.
## Only the few people near the camera get it. The material stays the one the figure already has: the same picture, folds and print are handed to a shader that also moves the cloth.
const NEAR := 13.0
const MOST := 10
const CODE := "shader_type spatial; render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 albedo : source_color = vec4(1.0); uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D ntex : hint_normal, filter_linear_mipmap, repeat_enable; uniform float ns = 1.0; uniform sampler2D ink : source_color, hint_default_transparent, filter_linear_mipmap, repeat_enable; uniform float rough = 0.85; uniform vec3 us = vec3(1.0);instance uniform vec4 sway = vec4(0.0);
global uniform float wind;
uniform float skirt_;
void cloth_(inout vec3 v, in vec3 nn){ vec3 n = nn;
	float k; float side = 1.0 - smoothstep(0.20, 0.27, abs(v.x));
	if (skirt_ > 1.5) k = smoothstep(1.45, 0.75, v.y); else if (skirt_ > 0.5) k = smoothstep(0.92, 0.06, v.y); else k = smoothstep(1.14, 0.72, v.y) * side;
	float air = wind * sway.w; float f = sin(sway.x * 2.0 + v.y * 8.0 + v.x * 9.0 + v.z * 5.0); float g = sin(TIME * (2.2 + 2.0 * wind) + v.y * 7.0 + v.x * 6.0 + sway.z);
	float w = skirt_ > 0.5 ? 1.0 : 0.55;
	n.y = 0.0; v += n * k * ((0.5 + 0.5 * f) * 0.040 * w * sway.y + (0.5 + 0.5 * g) * 0.030 * air);
	w *= skirt_ > 0.5 ? 1.0 : 0.25; v.x += k * w * (sin(sway.x) * 0.060 * sway.y + sin(TIME * 1.7 + sway.z) * 0.022 * air);
	v.z -= k * k * (skirt_ > 0.5 ? 1.0 : 0.0) * sway.y * 0.030;
}
void vertex(){ COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045))); UV *= us.xy; cloth_(VERTEX, NORMAL); }
void fragment(){ vec4 d = texture(ink, UV2); ALBEDO = mix(albedo.rgb * texture(tex, UV).rgb * COLOR.rgb, d.rgb, d.a); ROUGHNESS = rough; NORMAL_MAP = mix(texture(ntex, UV).rgb, vec3(0.5, 0.5, 1.0), d.a); NORMAL_MAP_DEPTH = ns; }
"
# --- long hair: a plait, a pony tail or open hair hangs from the back of the head and follows it late, like a pendulum ---
const HAIR := "shader_type spatial; render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 albedo : source_color = vec4(1.0); uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable; uniform float cut = 0.35; uniform float rough = 0.62; instance uniform vec4 hang = vec4(0.0, 0.0, 9.0, 0.0);
global uniform float wind;
void vertex(){ COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	float d = max(0.0, hang.z - VERTEX.y); float k = d * smoothstep(0.0, 0.22, d); float back = smoothstep(0.07, -0.02, VERTEX.z); float air = wind * hang.w * sin(TIME * 2.3 + VERTEX.y * 6.0 + VERTEX.x * 9.0);
	if (hang.z < 8.0) { VERTEX.x += k * (hang.x + air * 0.08); VERTEX.z += k * (hang.y * (hang.y < 0.0 ? back : 1.0) - abs(air) * 0.05 * back); VERTEX.y += k * 0.5 * dot(hang.xy, hang.xy); } }
void fragment(){ vec4 c = texture(tex, UV); ALBEDO = albedo.rgb * c.rgb * COLOR.rgb; ALPHA = c.a; ALPHA_SCISSOR_THRESHOLD = cut; ROUGHNESS = rough; }
"
static var _hsh: Shader
static var _hm := {}              # std material id -> [ShaderMaterial, std]
static var _top := {}             # mesh id -> highest point of its hair, or -1 when it is too short to swing
static func long_(m: Mesh) -> float:
	var k := m.get_instance_id(); if _top.has(k): return _top[k]
	_top[k] = -1.0
	for i in m.get_surface_count():
		var q := m.surface_get_material(i); if q == null or q.resource_name != "hair": continue
		var v: PackedVector3Array = m.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]; var lo := INF; var hi := -INF; for p in v: lo = minf(lo, p.y); hi = maxf(hi, p.y)
		if hi - lo > 0.30: _top[k] = hi
	return _top[k]
static func hair_on(rig: CharacterRig) -> void:
	var o := rig.hair; if o == null or o.mesh == null or o.has_meta("hang") or long_(o.mesh) < 0.0: return
	for i in o.mesh.get_surface_count():
		if o.mesh.surface_get_material(i).resource_name != "hair": continue
		var m := o.get_surface_override_material(i) as StandardMaterial3D; if m == null: continue
		var k := m.get_instance_id(); if not _hm.has(k) or not is_instance_valid(_hm[k][1]):
			if _hsh == null: _hsh = Shader.new(); _hsh.code = HAIR
			var q := ShaderMaterial.new(); q.shader = _hsh; q.resource_name = "hair"; if _hm.size() > 160: _hm.clear()
			for p in [["albedo", m.albedo_color], ["tex", m.albedo_texture], ["cut", m.alpha_scissor_threshold], ["rough", m.roughness]]: q.set_shader_parameter(p[0], p[1])
			_hm[k] = [q, m]
		o.set_meta("hang", [i, m, _hm[k][0]]); o.set_surface_override_material(i, _hm[k][0]); return
static func hair_off(rig: CharacterRig) -> void:
	if not is_instance_valid(rig) or rig.hair == null or not rig.hair.has_meta("hang"): return
	var q: Array = rig.hair.get_meta("hang"); if q[0] < rig.hair.get_surface_override_material_count() and rig.hair.get_surface_override_material(q[0]) == q[2]: rig.hair.set_surface_override_material(q[0], q[1])
	rig.hair.remove_meta("hang"); rig.remove_meta("pend")
## The pendulum. The back is in the way, so hair swings out freely behind and hardly into the body. Returns how far it leans: sideways, forwards.
static func swing(rig: CharacterRig, dt: float) -> Vector2:
	var p := (rig.skel.global_transform * rig.skel.get_bone_global_pose(rig._b["head"])).origin; dt = clampf(dt, 0.001, 0.033)
	var s: Array = rig.get_meta("pend") if rig.has_meta("pend") else [p, Vector3.ZERO, Vector2.ZERO, Vector2.ZERO]; if p.distance_to(s[0]) > 1.0: s = [p, Vector3.ZERO, Vector2.ZERO, Vector2.ZERO]
	var v: Vector3 = (p - s[0]) / dt; v = s[1].lerp(v, 1.0 - exp(-18.0 * dt)); var acc: Vector3 = ((v - s[1]) / dt).limit_length(14.0); var B := rig.global_transform.basis.orthonormalized(); var f: Vector3 = (acc + v * 0.9) * B
	var a: Vector2 = s[2]; var w: Vector2 = s[3]; w += (Vector2(-f.x, -f.z) * 2.2 - a * 30.0 - w * 4.5) * dt; a += w * dt
	var b := a.clamp(Vector2(-0.45, -0.6), Vector2(0.45, 0.06)); for i in 2: if b[i] != a[i]: w[i] = 0.0
	rig.set_meta("pend", [p, v, b, w]); return b
static var _made := {}            # std material id + kind -> [ShaderMaterial, std]
static var _sh: Shader
var main: Node
var on_: Array = []               # [rig, seed]
var _t := 0.0
static func can() -> bool: return DisplayServer.get_name() != "headless"
## 0 a shirt, 1 a long skirt, sari or dhoti, 2 a shawl; -1 is not cloth that swings.
static func kind(rig: CharacterRig, n: String) -> int:
	if n in ["bottom", "band"]: return 1 if rig.skirt else -1
	if n in ["accent", "drape"]: return 2 if rig.skirt else -1
	return 0 if n == "top" else -1
static func _of(m: StandardMaterial3D, k: int) -> ShaderMaterial:
	if m.next_pass or m.grow or m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: return null
	var key := "%d/%d" % [m.get_instance_id(), k]; var q: ShaderMaterial
	if _made.has(key) and is_instance_valid(_made[key][1]): q = _made[key][0]
	else:
		if _sh == null: _sh = Shader.new(); _sh.code = CODE
		q = ShaderMaterial.new(); q.shader = _sh; q.resource_name = m.resource_name; if _made.size() > 240: _made.clear()
		_made[key] = [q, m]
	for p in [["skirt_", float(k)], ["albedo", m.albedo_color], ["tex", m.albedo_texture], ["ntex", m.normal_texture if m.normal_enabled else null], ["ns", m.normal_scale], ["ink", m.detail_albedo if m.detail_enabled else null], ["rough", m.roughness], ["us", m.uv1_scale]]: q.set_shader_parameter(p[0], p[1])
	return q
static func put(rig: CharacterRig) -> void:
	var L := {}; for i in rig.mesh.mesh.get_surface_count():
		var m := rig.mesh.get_surface_override_material(i) as StandardMaterial3D; if m == null: continue
		var src := rig.mesh.mesh.surface_get_material(i); var n := src.resource_name if src else m.resource_name; var k := kind(rig, n); if k < 0: continue
		var q := _of(m, k); if q: L[i] = [m, q]; rig.mesh.set_surface_override_material(i, q)
	rig.set_meta("sway", L)
## Back to the plain materials; everything that wants to change them calls this first.
static func off(rig: CharacterRig) -> void:
	if not is_instance_valid(rig) or not rig.has_meta("sway"): return
	var L: Dictionary = rig.get_meta("sway"); for i in L: if i < rig.mesh.get_surface_override_material_count() and rig.mesh.get_surface_override_material(i) == L[i][1]: rig.mesh.set_surface_override_material(i, L[i][0])
	rig.remove_meta("sway")
static func whole(rig: CharacterRig) -> bool:
	if not rig.has_meta("sway"): return false
	var L: Dictionary = rig.get_meta("sway"); for i in L: if i >= rig.mesh.get_surface_override_material_count() or rig.mesh.get_surface_override_material(i) != L[i][1]: return false
	return true
func _process(dt: float) -> void:
	if not can() or main.state != main.PLAY:
		if not on_.is_empty(): for q in on_: off(q[0]); hair_off(q[0])
		on_.clear(); return
	_t -= dt; if _t <= 0.0: _t = 0.4; _pick()
	var air := 0.0 if DayNight.indoors else 1.0
	for q in on_:
		if not is_instance_valid(q[0]): continue
		var r: CharacterRig = q[0]; var free := (1.0 - clampf(r.sit * 3.0, 0, 1)) * (1.0 - clampf(r.down * 3.0, 0, 1)) * (0.0 if r.rag else 1.0); q[2] = lerpf(q[2], smoothstep(0.1, 2.6, maxf(r.speed, r._asp)) * free, 1.0 - exp(-5.0 * dt)); r.mesh.set_instance_shader_parameter("sway", Vector4(r._phase, q[2], q[1], air * free))
		if r.hair and r.hair.has_meta("hang"): var h := swing(r, dt); var up := (r.skel.get_bone_global_pose(r._b["head"]).origin.y - r.skel.get_bone_global_rest(r._b["head"]).origin.y) * r.skel.scale.y; r.hair.set_instance_shader_parameter("hang", Vector4(h.x, h.y, long_(r.hair.mesh) + up - 0.20 if r.down < 0.1 and not r.rag else 9.0, air * free))
func _pick() -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	var c := cam.global_position; var L := []; var all: Array = main.traffic.people.map(func(n): return n.rig if is_instance_valid(n) else null); all.append(main.player.rig); for s in main.fair.sites: if is_instance_valid(s) and s.position.distance_to(c) < s.r + NEAR: for f in s.folk: if is_instance_valid(f): all.append(f.rig)
	for r in all: if is_instance_valid(r) and r.is_visible_in_tree() and r.mesh and r.global_position.distance_to(c) < NEAR: L.append(r)
	L.sort_custom(func(x, y): return x.global_position.distance_squared_to(c) < y.global_position.distance_squared_to(c)); L = L.slice(0, MOST if Settings.v.shadows > 0 else 6)
	for q in on_: if is_instance_valid(q[0]) and not L.has(q[0]): off(q[0]); hair_off(q[0])
	var old := {}; for q in on_: if is_instance_valid(q[0]): old[q[0]] = q
	on_ = L.map(func(r): return old.get(r, [r, float(r.get_instance_id() % 97), 0.0])); for r in L: hair_on(r); if not whole(r): off(r); put(r)
