class_name FunFair extends Node3D
## The exhibition ground of a city: a gate of bulbs, a sand road under flags and light chains, a giant wheel, a drop tower, a swinging ship, stalls, and at the end a temple tower drawn only in lights.
const R := 24.0
const WORD := {"ta": "பொருட்காட்சி", "ml": "പ്രദർശനം", "kn": "ವಸ್ತು ಪ್ರದರ್ಶನ", "te": "ఎగ్జిబిషన్", "hi": "मेला"}
const HUB := Vector3(-12.0, 9.6, -8.0)
const RW := 8.2
const CABS := 12
const TOWER := Vector3(12.0, 0, -9.5)
const TOP := 21.0
const SHIP := Vector3(13.0, 7.6, 6.0)
const ARM := 5.9
const PAL := [Color(1.0, 0.22, 0.14), Color(1.0, 0.78, 0.18), Color(0.20, 0.95, 0.45), Color(0.25, 0.55, 1.0), Color(1.0, 0.30, 0.75)]
const STALLS := [["Hot bajji", 30, 0.30, Color(0.80, 0.16, 0.10)], ["Cotton candy", 25, 0.10, Color(0.92, 0.36, 0.60)], ["Delhi appalam", 20, 0.15, Color(0.92, 0.66, 0.10)], ["Bangles and beads", 0, 0.0, Color(0.44, 0.14, 0.50)], ["Ice gola", 20, 0.05, Color(0.10, 0.48, 0.66)], ["Corn in the cup", 40, 0.25, Color(0.24, 0.50, 0.14)]]
const BULB := "shader_type spatial; render_mode unshaded, shadows_disabled, cull_back; global uniform float night; varying vec3 c; varying float on; void vertex(){ c=COLOR.rgb*COLOR.rgb; float m=INSTANCE_CUSTOM.x; float p=INSTANCE_CUSTOM.y; float t=TIME; on=m<0.5?1.0:(m<1.5?step(0.45,fract(p-t*0.8)):(m<2.5?0.35+0.65*step(0.5,fract(p*3.0+t*0.5)):smoothstep(0.0,0.06,fract(t*0.11)-p*0.45)*(1.0-smoothstep(0.90,0.97,fract(t*0.11))))); } void fragment(){ float k=mix(0.55,1.0,night); ALBEDO=mix(c*0.25+vec3(0.10),mix(c,vec3(1.0),0.05+0.30*pow(max(dot(NORMAL,VIEW),0.0),6.0))*mix(1.0,1.5,night),on*k); }"
var main: Node
var s: Fair.Site
var y := 0.0
var wheel := Node3D.new()
var cabs: Array[Node3D] = []
var ring := Node3D.new()
var ship := Node3D.new()
var riding := ""
var _seat := 0
var _t := 0.0                          # the clock of the drop tower
var _a := 0.0                          # and of the ship
var h := 0.9                           # how high the ring stands
var fast := 0.0
var _scream := false
var _bulb: Array = []                  # [place, colour, mode, phase, size]
static func place(f: Fair) -> void:
	if World.P == null or World.P.head.kind != "city" or World.P.id in ["chennai_airport"]: return
	var t0 := Time.get_ticks_msec(); var dice := f._r.state; f._r.seed = hash(World.P.id) + 2207; var at := Vector3.INF; for q in [[90.0, 900.0, 0.07, false], [90.0, 1500.0, 0.09, true], [700.0, 2600.0, 0.13, true]]: if at == Vector3.INF: at = f.free_land(R - (0.0 if not q[3] else 0.5), q[0], q[1], q[2], q[3])
	if at != Vector3.INF: var t := Fair.Site.new(); t.kind = "funfair"; t.r = R; t.fair = f; t.name_ = "Exhibition"; t.position = at; t.process_mode = Node.PROCESS_MODE_PAUSABLE; f.add_child(t); f.sites.append(t); f._level(t); StandEat._face(t); var n := FunFair.new(); n.main = f.main; n.s = t; t.add_child(n); n._build()
	f._r.state = dice; if OS.get_environment("FAIRMS") != "": print("NOTE fair ms ", Time.get_ticks_msec() - t0, " ", at)
static func at(m: Node) -> FunFair:
	var t: Fair.Site = m.fair.site("funfair"); if t == null: return null
	for c in t.get_children(): if c is FunFair: return c
	return null
func _g(x: float, z: float) -> float: var q := s.global_transform * Vector3(x, 0, z); return World.P.height(q.x, q.z) - s.global_position.y
func _put(to: Node3D, b: MeshBuilder, far: float) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = far; to.add_child(m); return m
func _man(x: float, z: float, yaw: float, look: String, act := "") -> Interior.Person: return s.fair._man(s, x, z, yaw, look, act)
func _spot(x: float, z: float, l: String, f: Callable) -> void: var q := Fair.Spot.new(); q.label = l; q.f = f; q.position = Vector3(x, _g(x, z), z); add_child(q)
func _solid(c: Vector3, d: Vector3, layer := 16) -> void: var q := StaticBody3D.new(); q.collision_layer = layer; q.collision_mask = 0; var k := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = d; k.shape = x; q.position = c; q.add_child(k); add_child(q)
func _word(t: String, p: Vector3, w: float, hh: float, c: Color, far := 90.0) -> void:
	var l := Label3D.new(); l.text = t; l.font = Style.font(false, 800); l.font_size = 72; var z := l.font.get_string_size(t, 0, -1, 72); l.pixel_size = minf(w / maxf(1.0, z.x), hh / maxf(1.0, z.y)); l.modulate = c; l.outline_size = 0; l.double_sided = false; l.position = p; l.visibility_range_end = far; add_child(l)
## Bulbs along a line: mode 0 steady, 1 running, 2 blinking, 3 the picture that draws itself.
func bulbs(a: Vector3, c: Vector3, gap: float, col, mode := 0, phase := 0.0, sag := 0.0, size := 0.07) -> void:
	var n := maxi(1, int(a.distance_to(c) / gap)); for i in n + 1: var t := float(i) / n; _bulb.append([a.lerp(c, t) - Vector3.UP * 4.0 * sag * t * (1.0 - t), PAL[i % PAL.size()] if col == null else col, mode, fposmod(phase + t * (1.0 if mode != 1 else n / 8.0), 1.0) if mode != 3 else phase + t * 0.02, size])
func _light_up(L: Array, to: Node3D, far: float) -> void:
	if L.is_empty(): return
	var b := SphereMesh.new(); b.radius = 0.5; b.height = 1.0; b.radial_segments = 6; b.rings = 3; var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.use_custom_data = true; m.mesh = b; m.instance_count = L.size()
	for i in L.size(): m.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * L[i][4] * 1.5), L[i][0])); m.set_instance_color(i, L[i][1]); m.set_instance_custom_data(i, Color(L[i][2], L[i][3], 0))
	var q := MultiMeshInstance3D.new(); q.multimesh = m; q.material_override = Mats.shader(BULB, {}); q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.visibility_range_end = far; to.add_child(q)
# --- building -------------------------------------------------------------------------------------------------------
func _build() -> void:
	y = _g(0, 0); var b := MeshBuilder.new(); var st := Color(0.86, 0.88, 0.90); var blue := Color(0.12, 0.30, 0.56); var red := Color(0.72, 0.10, 0.10)
	for i in 15: var z := 20.5 - i * 2.0; b.quad("ground", Vector3(-3.0, _g(-3, z) + 0.05, z), Vector3(3.0, _g(3, z) + 0.05, z), Vector3(3.0, _g(3, z - 2) + 0.05, z - 2.0), Vector3(-3.0, _g(-3, z - 2) + 0.05, z - 2.0), Color(0.72, 0.58, 0.38))
	# the gate: two turrets and a bow, all outlined
	for sx in [-1.0, 1.0]:
		var g := _g(sx * 4.0, 21.0); b.box("plaster", Vector3(sx * 4.0, g + 2.4, 21.0), Vector3(1.4, 5.2, 1.0), Color(0.94, 0.86, 0.66), "fblr"); b.box("paint", Vector3(sx * 4.0, g + 5.1, 21.0), Vector3(1.7, 0.3, 1.3), red, "fblrtd"); b.lathe("gloss", Vector3(sx * 4.0, g + 5.25, 21.0), [Vector2(0.62, 0), Vector2(0.74, 0.35), Vector2(0.55, 0.80), Vector2(0.16, 1.15), Vector2(0.04, 1.6), Vector2(0, 1.6)], 18, Color(0.94, 0.68, 0.12)); _solid(Vector3(sx * 4.0, g + 2.4, 21.0), Vector3(1.4, 5.2, 1.0))
		for ex in [-0.7, 0.7]: bulbs(Vector3(sx * 4.0 + ex, g + 0.3, 21.53), Vector3(sx * 4.0 + ex, g + 4.9, 21.53), 0.22, null, 1, 0.0)
	var gy := _g(0, 21) + 4.5; b.box("signpaint", Vector3(0, gy + 0.3, 21.0), Vector3(6.7, 1.5, 0.3), Color(0.36, 0.04, 0.20), "fblrtd"); _word(WORD.get(StandEat.lang(), WORD.hi), Vector3(0, gy + 0.55, 21.17), 5.8, 0.72, Color(1.0, 0.86, 0.35)); _word("EXHIBITION  ·  %s" % World.P.head.name.to_upper(), Vector3(0, gy - 0.15, 21.17), 5.8, 0.34, Color(1, 1, 0.92))
	for i in 24: var a := PI * i / 23.0; _bulb.append([Vector3(cos(a) * 3.5, gy + 1.05 + sin(a) * 1.1, 21.1), PAL[i % 5], 1, i / 8.0, 0.09])
	for e in [-0.45, 1.05]: bulbs(Vector3(-3.3, gy + e, 21.18), Vector3(3.3, gy + e, 21.18), 0.24, Color(1.0, 0.85, 0.4), 1)
	# poles, chains of light across the road, flags between them
	for i in 6:
		var z := 17.0 - i * 5.0; for sx in [-1.0, 1.0]: b.lathe("metal", Vector3(sx * 3.5, _g(sx * 3.5, z), z), [Vector2(0.05, 0), Vector2(0.035, 5.2), Vector2(0, 5.25)], 8, st); _bulb.append([Vector3(sx * 3.5, _g(sx * 3.5, z) + 5.3, z), Color(1, 0.9, 0.6), 0, 0.0, 0.16])
		var g := _g(0, z); bulbs(Vector3(-3.5, g + 5.1, z), Vector3(3.5, g + 5.1, z), 0.26, null, 2, i * 0.2, 0.45)
		if i < 5: for sx in [-1.0, 1.0]: bulbs(Vector3(sx * 3.5, g + 5.0, z), Vector3(-sx * 3.5, _g(0, z - 5) + 5.0, z - 5.0), 0.30, Color(1.0, 0.80, 0.42), 0, 0.0, 0.5); for k in 11: var t := (k + 0.5) / 11.0; var p := Vector3(sx * 3.5, lerpf(g, _g(0, z - 5.0), t) + 4.5 - 1.2 * t * (1.0 - t), z - 5.0 * t); b.quad("cloth", p + Vector3(0, 0, 0.16), p - Vector3(0, 0, 0.16), p - Vector3(0, 0.34, 0), p - Vector3(0, 0.34, 0), PAL[k % 5].darkened(0.15)); b.quad("cloth", p - Vector3(0, 0, 0.16), p + Vector3(0, 0, 0.16), p - Vector3(0, 0.34, 0), p - Vector3(0, 0.34, 0), PAL[k % 5].darkened(0.3))
	_stalls(b); _wheel_(b, st, blue); _tower(b, st, red); _ship_(b, st, blue); _gopuram(); _put(self, b, 420.0); _light_up(_bulb, self, 420.0); _folk()
	for p in [Vector3(0, 4.4, 12), Vector3(0, 4.4, 2), Vector3(-9, 5.0, -4), Vector3(9, 5.0, -3), Vector3(0, 4.4, 24)]: var l := OmniLight3D.new(); l.position = p + Vector3.UP * y; l.light_color = Color(1.0, 0.80, 0.52); l.light_energy = 4.2; l.omni_range = 15.0; l.shadow_enabled = false; l.distance_fade_enabled = true; l.distance_fade_begin = 70.0; l.distance_fade_length = 20.0; l.add_to_group("fairlight"); add_child(l); _lamps.append(l)
var _lamps: Array[OmniLight3D] = []
func _stalls(b: MeshBuilder) -> void:
	for i in 6:
		var sx := -1.0 if i % 2 == 0 else 1.0; var z := 15.0 - (i / 2) * 4.6; var S: Array = STALLS[i]; var c := Vector3(sx * 6.4, _g(sx * 6.4, z), z); var k: Color = S[3]; b.xf = Transform3D(Basis(Vector3.UP, -sx * PI / 2), c)
		b.box("paint", Vector3(0, 0.5, 0.8), Vector3(3.2, 1.0, 0.08), k, "fblrt"); b.box("wood", Vector3(0, 1.03, 0.62), Vector3(3.3, 0.05, 0.6), Color(0.55, 0.38, 0.22), "fblrtd"); for x in [-1.6, 1.6]: for zz in [-1.1, 1.1]: b.box("wood", Vector3(x, 1.3, zz), Vector3(0.07, 2.6, 0.07), Color(0.36, 0.24, 0.14), "fblr")
		b.box("cloth", Vector3(0, 1.35, -1.1), Vector3(3.2, 2.5, 0.03), Color(0.92, 0.86, 0.70), "fb"); for q in 8: b.quad("cloth", Vector3(-1.75 + q * 0.4375, 2.45, 1.5), Vector3(-1.75 + (q + 1) * 0.4375, 2.45, 1.5), Vector3(-1.75 + (q + 1) * 0.4375, 2.95, -1.2), Vector3(-1.75 + q * 0.4375, 2.95, -1.2), k if q % 2 else Color(0.96, 0.94, 0.88)); b.quad("cloth", Vector3(-1.75 + (q + 1) * 0.4375, 2.44, 1.5), Vector3(-1.75 + q * 0.4375, 2.44, 1.5), Vector3(-1.75 + q * 0.4375, 2.94, -1.2), Vector3(-1.75 + (q + 1) * 0.4375, 2.94, -1.2), k.darkened(0.3))
		for q in 9:
			var p := Vector3(-1.3 + q * 0.325, 1.06, 0.55); match i:
				0, 2, 5: b.lathe("cloth", p, [Vector2(0.09, 0), Vector2(0.11, 0.05), Vector2(0.05, 0.11), Vector2(0, 0.12)], 9, Color(0.86, 0.56, 0.16).darkened(0.05 * (q % 3)))
				1: b.lathe("linen", p + Vector3(0, 0.22, 0), [Vector2(0.03, 0), Vector2(0.15, 0.10), Vector2(0.16, 0.22), Vector2(0.08, 0.34), Vector2(0, 0.36)], 10, Color(0.98, 0.62, 0.78) if q % 2 else Color(0.72, 0.86, 0.98)); b.box("wood", p + Vector3(0, 0.11, 0), Vector3(0.012, 0.24, 0.012), Color(0.8, 0.7, 0.5), "fblr")
				3: for e in 4: b.lathe("gloss", p + Vector3(0, 0.035 * e, 0), [Vector2(0.055, 0), Vector2(0.065, 0.015), Vector2(0.055, 0.03)], 14, PAL[(q + e) % 5].darkened(0.15))
				4: b.lathe("gloss", p, [Vector2(0.05, 0), Vector2(0.06, 0.20), Vector2(0.025, 0.24), Vector2(0.025, 0.30), Vector2(0, 0.30)], 10, PAL[q % 5])
		b.xf = Transform3D(); var f := Transform3D(Basis(Vector3.UP, -sx * PI / 2), c); bulbs(f * Vector3(-1.7, 2.42, 1.52), f * Vector3(1.7, 2.42, 1.52), 0.26, null, 2, i * 0.17, 0.08); _solid(c + Vector3(0, 1.0, 0), Vector3(2.0, 2.0, 3.3))
		var l := Label3D.new(); l.text = S[0]; l.font = Style.font(true, 800); l.font_size = 64; l.pixel_size = 0.0044; l.modulate = Color(1, 0.96, 0.86); l.outline_size = 0; l.double_sided = false; l.transform = f * Transform3D(Basis(), Vector3(0, 0.55, 0.85)); l.visibility_range_end = 45.0; add_child(l)
		var m := _man(sx * 6.9, z, -sx * PI / 2, ["man_shirt", "woman_sari", "man_veshti", "woman_kurta", "man_tee", "woman_sari"][i], "fill"); m.position.y = c.y; _spot(sx * 5.0, z, "%s%s" % [S[0], " · ₹%d" % S[1] if S[1] > 0 else ""], buy.bind(i))
func _wheel_(b: MeshBuilder, st: Color, blue: Color) -> void:
	var o := HUB + Vector3.UP * y; for z in [-1.5, 1.5]: for x in [-4.0, 4.0]: TempleKit._limb(b, Vector3(HUB.x + x, y - 0.4, HUB.z + z * 1.5), o + Vector3(0, 0, z), 0.20, 0.14, 10, blue, "metal")
	for z in [-1.5, 1.5]: bulbs(Vector3(HUB.x - 4.0, y + 0.3, HUB.z + z * 1.5 + 0.2), o + Vector3(0, 0, z + 0.2), 0.45, Color(0.4, 0.7, 1.0), 1); bulbs(Vector3(HUB.x + 4.0, y + 0.3, HUB.z + z * 1.5 + 0.2), o + Vector3(0, 0, z + 0.2), 0.45, Color(0.4, 0.7, 1.0), 1)
	wheel.position = o; add_child(wheel); var r := MeshBuilder.new(); var L := _bulb; _bulb = []; TempleKit._limb(r, Vector3(0, 0, -1.9), Vector3(0, 0, 1.9), 0.28, 0.28, 14, Color(0.9, 0.7, 0.2), "metal")
	for z in [-1.05, 1.05]:
		for i in 48: var a := TAU * i / 48; var e := TAU * (i + 1) / 48; var d := Vector3(cos(a), sin(a), 0); var f := Vector3(cos(e), sin(e), 0); TempleKit._limb(r, d * RW + Vector3(0, 0, z), f * RW + Vector3(0, 0, z), 0.075, 0.075, 6, st, "metal"); TempleKit._limb(r, d * RW * 0.55 + Vector3(0, 0, z), f * RW * 0.55 + Vector3(0, 0, z), 0.05, 0.05, 5, st, "metal"); bulbs(d * (RW + 0.12) + Vector3(0, 0, z * 1.05), f * (RW + 0.12) + Vector3(0, 0, z * 1.05), 0.36, PAL[i / 4 % 5], 1, i / 8.0, 0.0, 0.10)
		for i in CABS: var a := TAU * i / CABS; var d := Vector3(cos(a), sin(a), 0); TempleKit._limb(r, Vector3(0, 0, z), d * RW + Vector3(0, 0, z), 0.07, 0.055, 6, st, "metal"); bulbs(d * 0.8 + Vector3(0, 0, z * 1.08), d * RW + Vector3(0, 0, z * 1.08), 0.42, PAL[i % 5], 2, i * 0.13, 0.0, 0.09)
	for i in CABS: var d := Vector3(cos(TAU * i / CABS), sin(TAU * i / CABS), 0) * RW; TempleKit._limb(r, d + Vector3(0, 0, -1.05), d + Vector3(0, 0, 1.05), 0.05, 0.05, 6, st, "metal")
	_put(wheel, r, 420.0); _light_up(_bulb, wheel, 420.0); _bulb = L
	for i in CABS:
		var c := MeshBuilder.new(); var k: Color = PAL[i % 5].darkened(0.18); c.lathe("paint", Vector3(0, -2.05, 0), [Vector2(0, 0), Vector2(0.62, 0), Vector2(0.84, 0.22), Vector2(0.86, 0.74), Vector2(0.80, 0.74), Vector2(0.76, 0.26), Vector2(0.58, 0.08), Vector2(0, 0.08)], 18, k); c.lathe("paint", Vector3(0, -0.30, 0), [Vector2(1.02, 0), Vector2(0.5, 0.26), Vector2(0, 0.34)], 18, Color(0.95, 0.94, 0.90)); c.lathe("paint", Vector3(0, -0.33, 0), [Vector2(1.03, 0), Vector2(1.03, 0.06), Vector2(0, 0.03)], 18, k)
		for a in 4: var q := Vector3(cos(a * PI / 2 + PI / 4), 0, sin(a * PI / 2 + PI / 4)) * 0.80; c.box("metal", q + Vector3(0, -0.82, 0), Vector3(0.035, 1.04, 0.035), st, "fblr")
		c.lathe("wood", Vector3(0, -1.97, 0), [Vector2(0.72, 0), Vector2(0.72, 0.36), Vector2(0.36, 0.36), Vector2(0.36, 0)], 16, Color(0.45, 0.30, 0.18)); var n := Node3D.new(); add_child(n); _put(n, c, 300.0); cabs.append(n)
	_turn(0.0); b.box("concrete", Vector3(HUB.x, y + 0.02, HUB.z), Vector3(9.5, 0.5, 5.2), Color(0.62, 0.60, 0.56), "fblrt"); _solid(Vector3(HUB.x, y + 0.02, HUB.z), Vector3(9.5, 0.5, 5.2), 1); _man(HUB.x + 3.4, HUB.z + 3.5, 0.4, "man_shirt", "point"); _spot(HUB.x, HUB.z + 3.6, "Ride the giant wheel · ₹60", ride.bind("wheel", 60))
	for x in [-4.6, 4.6]: b.box("metal", Vector3(HUB.x + x, y + 0.85, HUB.z + 2.6), Vector3(0.05, 1.1, 0.05), st, "fblr")
func _turn(a: float) -> void:
	wheel.rotation.z = a; for i in cabs.size(): cabs[i].position = cab(i)
func cab(i: int) -> Vector3: var a := wheel.rotation.z + TAU * i / CABS; return wheel.position + Vector3(cos(a), sin(a), 0) * RW
func _tower(b: MeshBuilder, st: Color, red: Color) -> void:
	var g := _g(TOWER.x, TOWER.z); for sx in [-0.55, 0.55]: for sz in [-0.55, 0.55]: b.box("metal", Vector3(TOWER.x + sx, g + 12.0, TOWER.z + sz), Vector3(0.13, 24.0, 0.13), red, "fblrt")
	for i in 20:
		var q := g + 0.6 + i * 1.2; for k in 4: var A := Vector3([-0.55, 0.55, 0.55, -0.55][k], 0, [-0.55, -0.55, 0.55, 0.55][k]); var B := Vector3([0.55, 0.55, -0.55, -0.55][k], 0, [-0.55, 0.55, 0.55, -0.55][k]); TempleKit._limb(b, Vector3(TOWER.x, q, TOWER.z) + A, Vector3(TOWER.x, q + 1.2, TOWER.z) + B, 0.035, 0.035, 5, red, "metal"); b.box("metal", Vector3(TOWER.x, q, TOWER.z) + (A + B) / 2, Vector3(maxf(0.06, absf(A.x - B.x)), 0.06, maxf(0.06, absf(A.z - B.z))), red, "fblrtd")
	for sx in [-0.64, 0.64]: for sz in [-0.64, 0.64]: bulbs(Vector3(TOWER.x + sx, g + 0.8, TOWER.z + sz), Vector3(TOWER.x + sx, g + 24.0, TOWER.z + sz), 0.34, PAL[3] if sx * sz > 0 else PAL[0], 1, 0.0, 0.0, 0.10)
	b.lathe("gloss", Vector3(TOWER.x, g + 24.0, TOWER.z), [Vector2(1.1, 0), Vector2(1.25, 0.25), Vector2(0.6, 0.9), Vector2(0.1, 1.5), Vector2(0, 2.4)], 16, Color(0.95, 0.72, 0.15)); b.lathe("concrete", Vector3(TOWER.x, g - 0.1, TOWER.z), [Vector2(4.2, 0), Vector2(4.2, 0.35), Vector2(0, 0.35)], 28, Color(0.62, 0.60, 0.56)); _solid(Vector3(TOWER.x, g + 0.08, TOWER.z), Vector3(6.2, 0.35, 6.2), 1); _solid(Vector3(TOWER.x, g + 12.0, TOWER.z), Vector3(1.4, 24.0, 1.4))
	ring.position = Vector3(TOWER.x, g + h, TOWER.z); add_child(ring); var r := MeshBuilder.new(); r.lathe("paint", Vector3(0, -0.20, 0), [Vector2(0.95, 0), Vector2(1.15, 0), Vector2(1.15, 1.5), Vector2(0.95, 1.5)], 24, Color(0.16, 0.20, 0.34)); r.lathe("paint", Vector3(0, 1.36, 0), [Vector2(0.95, 0), Vector2(1.5, 0.06), Vector2(1.5, 0.20), Vector2(0.95, 0.30)], 24, Color(0.95, 0.72, 0.15))
	for i in 12: var a := TAU * i / 12; r.xf = Transform3D(Basis(Vector3.UP, a), Vector3(sin(a), 0, cos(a)) * 1.42); r.box("cloth", Vector3(0, 0.0, 0.04), Vector3(0.44, 0.09, 0.46), PAL[i % 5].darkened(0.3), "fblrtd"); r.box("cloth", Vector3(0, 0.42, -0.20), Vector3(0.44, 0.84, 0.10), PAL[i % 5].darkened(0.3), "fblrtd"); for x in [-0.19, 0.19]: r.box("metal", Vector3(x, 0.55, 0.10), Vector3(0.06, 0.55, 0.06), Color(0.95, 0.8, 0.2), "fblrtd")
	r.xf = Transform3D(); _put(ring, r, 420.0); var L := _bulb; _bulb = []; for i in 30: var a := TAU * i / 30; _bulb.append([Vector3(sin(a) * 1.53, 1.48, cos(a) * 1.53), PAL[i % 5], 1, i / 6.0, 0.10])
	_light_up(_bulb, ring, 420.0); _bulb = L; for i in 5: var a := TAU * (i * 2 + 2) / 12; _aboard(ring, Vector3(sin(a), 0, cos(a)) * 1.46 + Vector3(0, 0.045, 0), a, ["man_tee", "woman_tee", "man_shirt", "woman_kurta", "man_tee"][i])
	_man(TOWER.x - 3.0, TOWER.z + 4.0, 0.0, "man_tee", "hands"); _spot(TOWER.x, TOWER.z + 3.6, "The drop tower · ₹80", ride.bind("drop", 80))
func _aboard(to: Node3D, p: Vector3, yaw: float, look: String) -> void:
	var q := _man(0, 0, yaw, look); q.reparent(to, false); q.position = p; q.yaw = yaw; q.rotation = Vector3(0, yaw, 0); q.sit = 1.0; q.drop = 0.44; q.player = null; q.set_meta("float", 1)
func _ship_(b: MeshBuilder, st: Color, blue: Color) -> void:
	var o := SHIP + Vector3.UP * y; for z in [-1.9, 1.9]: for x in [-3.4, 3.4]: TempleKit._limb(b, Vector3(SHIP.x + x, y - 0.4, SHIP.z + z), o + Vector3(0, 0, z), 0.16, 0.12, 9, Color(0.92, 0.70, 0.14), "metal"); bulbs(Vector3(SHIP.x + x, y + 0.3, SHIP.z + z + 0.15 * signf(z)), o + Vector3(0, 0, z + 0.15 * signf(z)), 0.34, null, 2, 0.0)
	TempleKit._limb(b, o + Vector3(0, 0, -2.1), o + Vector3(0, 0, 2.1), 0.14, 0.14, 10, st, "metal"); ship.position = o; add_child(ship); var r := MeshBuilder.new(); var n := 16; var W := Color(0.50, 0.16, 0.08); var P := []
	for i in n + 1: var t := -1.0 + 2.0 * i / n; var w := 1.15 * pow(1.0 - pow(absf(t), 3.2), 0.5) + 0.06; var k := -ARM + 1.25 * pow(absf(t), 2.6); P.append([t * 4.2, w, k - 0.9 + 0.55 * absf(t), k + 0.25 + 0.7 * pow(absf(t), 3.0)])
	for i in n:
		var A: Array = P[i]; var B: Array = P[i + 1]; for u in [1.0, -1.0]:
			var q := [Vector3(A[0], A[2], A[1] * 0.45 * u), Vector3(B[0], B[2], B[1] * 0.45 * u), Vector3(B[0], B[3], B[1] * u), Vector3(A[0], A[3], A[1] * u)]; var c := W if i % 2 else W.lightened(0.06)
			if u > 0: r.quad("wood", q[0], q[1], q[2], q[3], c); r.quad("wood", q[1], q[0], q[3], q[2], c.darkened(0.4))
			else: r.quad("wood", q[1], q[0], q[3], q[2], c); r.quad("wood", q[0], q[1], q[2], q[3], c.darkened(0.4))
			TempleKit._limb(r, q[3], q[2], 0.07, 0.07, 6, Color(0.95, 0.74, 0.18), "gold")
		r.quad("wood", Vector3(A[0], A[2] + 0.25, A[1] * 0.6), Vector3(B[0], B[2] + 0.25, B[1] * 0.6), Vector3(B[0], B[2] + 0.25, -B[1] * 0.6), Vector3(A[0], A[2] + 0.25, -A[1] * 0.6), Color(0.46, 0.32, 0.20)); r.quad("wood", Vector3(A[0], A[2], -A[1] * 0.45), Vector3(B[0], B[2], -B[1] * 0.45), Vector3(B[0], B[2], B[1] * 0.45), Vector3(A[0], A[2], A[1] * 0.45), W.darkened(0.3))
	for i in 8: var x := -2.8 + i * 0.8; r.box("cloth", Vector3(x, -ARM - 0.30 + 0.10 * absf(x), 0), Vector3(0.42, 0.08, 1.7), blue.lightened(0.1), "fblrtd"); r.box("cloth", Vector3(x + 0.20 * signf(x), -ARM + 0.02 + 0.10 * absf(x), 0), Vector3(0.07, 0.60, 1.7), blue.lightened(0.1), "fblrtd")
	for x in [-3.4, 3.4]: for z in [-0.75, 0.75]: TempleKit._limb(r, Vector3(x, -ARM + 0.75, z), Vector3(0, 0, z * 1.4), 0.07, 0.07, 7, st, "metal")
	TempleKit._limb(r, Vector3(4.2, -ARM + 1.9, 0), Vector3(4.9, -ARM + 2.7, 0), 0.20, 0.10, 9, Color(0.95, 0.74, 0.18), "gold"); TempleKit._ball(r, Vector3(5.0, -ARM + 2.95, 0), Vector3(0.24, 0.28, 0.20), Color(0.95, 0.74, 0.18), 12, "gold"); TempleKit._limb(r, Vector3(5.15, -ARM + 2.9, 0), Vector3(5.5, -ARM + 2.75, 0), 0.07, 0.02, 7, Color(0.90, 0.35, 0.10), "gold")
	_put(ship, r, 420.0); var L := _bulb; _bulb = []; for i in n: for u in [1.0, -1.0]: bulbs(Vector3(P[i][0], P[i][3] - 0.2, (P[i][1] + 0.06) * u), Vector3(P[i + 1][0], P[i + 1][3] - 0.2, (P[i + 1][1] + 0.06) * u), 0.27, null, 1, i / 4.0)
	for x in [-3.4, 3.4]: for z in [-0.75, 0.75]: bulbs(Vector3(x, -ARM + 0.9, z * 1.1), Vector3(0, 0, z * 1.5), 0.36, Color(1.0, 0.8, 0.4), 0)
	_light_up(_bulb, ship, 420.0); _bulb = L; for i in 6: var x: float = -2.8 + (i if i < 3 else i + 2) * 0.8; var sg := 1.0 if x < 0 else -1.0; _aboard(ship, Vector3(x + 0.05 * sg, -ARM - 0.26 + 0.10 * absf(x), -0.35 if i % 2 else 0.35), PI / 2 * sg, ["man_tee", "woman_kurta", "man_shirt", "woman_tee", "man_tee", "woman_salwar"][i])
	_man(SHIP.x - 4.6, SHIP.z + 2.0, -PI / 2, "man_shirt", "clap"); _spot(SHIP.x - 3.8, SHIP.z + 3.0, "The swinging ship · ₹50", ride.bind("ship", 50)); _solid(Vector3(SHIP.x, y + 0.5, SHIP.z), Vector3(9.5, 1.0, 2.6))
## A temple tower, drawn in bulbs on a frame, as at every festival: it writes itself from below, stands, and goes out.
func _gopuram() -> void:
	var z := -19.0; var g := _g(0, z); var tiers := 6; for t in tiers:
		var w := 4.6 - t * 0.55; var y0 := g + 0.5 + t * 1.9; var y1 := y0 + 1.5; var c: Color = PAL[t % 5]; var ph := float(t) / tiers
		for q in [[-w, y0, w, y0], [-w * 0.94, y1, w * 0.94, y1], [-w, y0, -w * 0.94, y1], [w, y0, w * 0.94, y1]]: bulbs(Vector3(q[0], q[1], z), Vector3(q[2], q[3], z), 0.17, c, 3, ph, 0.0, 0.085)
		for k in range(-2, 3): var x: float = k * w * 0.36; var hw := w * 0.11; for i in 9: var a := PI * i / 8.0; _bulb.append([Vector3(x + cos(a) * hw, y0 + 0.75 + sin(a) * 0.42, z), PAL[(t + 2) % 5], 3, ph + 0.05, 0.08])
		for k in range(-2, 3): for u in [-1.0, 1.0]: var x: float = k * w * 0.36 + u * w * 0.11; bulbs(Vector3(x, y0 + 0.12, z), Vector3(x, y0 + 0.75, z), 0.16, PAL[(t + 2) % 5], 3, ph + 0.05, 0.0, 0.08)
	var h0 := g + 0.5 + tiers * 1.9; for k in range(-2, 3): bulbs(Vector3(k * 0.55, h0, z), Vector3(k * 0.55, h0 + 0.9, z), 0.16, Color(1.0, 0.85, 0.35), 3, 0.98, 0.0, 0.10)
	for i in 25: var a := PI * i / 24.0; _bulb.append([Vector3(cos(a) * 1.4, h0 + sin(a) * 0.5, z), Color(1.0, 0.85, 0.35), 3, 0.97, 0.10])
	var b := MeshBuilder.new(); for x in [-4.7, -2.3, 0.0, 2.3, 4.7]: b.box("wood", Vector3(x, g + 6.0 - absf(x) * 0.6, z - 0.12), Vector3(0.10, 12.6 - absf(x) * 1.2, 0.10), Color(0.30, 0.22, 0.15), "fblr"); _solid(Vector3(x, g + 1.5, z - 0.12), Vector3(0.2, 3.0, 0.2))
	for i in 6: b.box("wood", Vector3(0, g + 0.5 + i * 2.1, z - 0.18), Vector3(9.4 - i * 1.15, 0.08, 0.06), Color(0.30, 0.22, 0.15), "fbtd")
	_put(self, b, 200.0)
func _folk() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 31; var S := TempleSite.stills(); var L := {}; for i in 34:
		var x := g.randf_range(-2.6, 2.6); var z := g.randf_range(-13.0, 19.0); if i % 3 == 0: x = g.randf_range(-9.0, 7.5); z = g.randf_range(-15.5, -3.5) if i % 2 else g.randf_range(-4.0, 2.0)
		if absf(x) < 0.9 or Vector2(x - HUB.x, z - HUB.z).length() < 6.5 or Vector2(x - TOWER.x, z - TOWER.z).length() < 5.0: continue
		L.get_or_add([0, 1, 2, 4, 5][g.randi() % 5], []).append(Transform3D(Basis(Vector3.UP, g.randf() * TAU), Vector3(x, _g(x, z) + 0.05, z)))
	for k in L:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = S[k][0]; m.instance_count = L[k].size(); for i in L[k].size(): m.set_instance_transform(i, L[k][i])
		var q := MultiMeshInstance3D.new(); q.multimesh = m; q.visibility_range_end = 90.0; add_child(q)
	for q in [[-1.4, 9.0, 0.3, "woman_sari", "laugh"], [1.5, 7.6, -2.4, "man_shirt", "talk"], [1.8, -3.0, 1.2, "woman_kurta", "selfie"], [-1.8, -9.0, PI, "man_veshti", "lookup"]]: _man(q[0], q[1], q[2], q[3], q[4])
	s.fair._voice(s, s.folk[0], "Hot bajji! Hot, hot, hot!|Wheel, tower, ship! Tickets here!|Hold your children by the hand!|Delhi appalam, as big as your face!")
func buy(i: int) -> void:
	var S: Array = STALLS[i]; if i == 3: main.store.open(["access"], "Bangles and beads"); return
	if not main.life.pay(S[1], S[0]): return
	main.player.rig.hold("plate"); Sfx.play("coin", -8); main.life._do("eat", 4.0, func(): main.player.rig.hold(""); main.life.eat(S[2], 10.0); GameState.count("fairfood"), Vector3.INF, main.player.heading, "")
# --- rides ----------------------------------------------------------------------------------------------------------
func ride(k: String, cost: int) -> void:
	if riding != "" or main.player.carrying or not main.life.pay(cost, "Ride"): return
	main.life.close(); riding = k; var back: Vector3 = main.player.global_position; if k == "wheel": var low := 1e9; for i in CABS: if cab(i).y < low: low = cab(i).y; _seat = i
	if k == "drop": _t = 0.0; _scream = false
	if k == "ship": _a = 0.0
	main.life._do("hands" if k == "ship" else "", {"wheel": 75.0, "drop": 27.0, "ship": 44.0}[k], _down.bind(k), Vector3.INF, global_rotation.y, "[F]  Get off" if k == "wheel" else "Hold tight!"); main.life.busy["sit"] = 1.0; main.life.busy["back"] = back; main.life.busy["back_yaw"] = global_rotation.y + PI; main.life.busy["fair"] = k; Sfx.play("coin", -10); _carry()
func _carry() -> void:
	var L: Dictionary = main.life.busy; if L.get("fair", "") != riding: riding = ""; return
	match riding:
		"wheel": L.at = global_transform * (cab(_seat) + Vector3(0.0, -1.62, -0.45)); L.yaw = global_rotation.y
		"drop": L.at = ring.global_transform * Vector3(0, 0.05, 1.46); L.yaw = global_rotation.y
		"ship": L.at = ship.global_transform * Vector3(-2.75, -ARM + 0.06, 0.0); L.yaw = global_rotation.y + PI / 2
	main.player.global_position = L.at; main.player.heading = L.yaw; if riding == "wheel" and (GameInput.just("vehicle") or GameInput.just("jump")): riding = ""; main.life._stop_busy()
func _down(k: String) -> void:
	riding = ""; GameState.energy = minf(1.0, GameState.energy + 0.05); GameState.count("ride"); GameState.count("fair_" + k)
	GameState.toast.emit("Down again", {"wheel": "From the top the whole city was a carpet of lamps.", "drop": "Your stomach arrives a little later.", "ship": "The ground still swings. Give it a minute."}[k])
## The ring of the tower: up slowly, a long breath at the top, a free fall, and the brakes.
func lift(t: float) -> float:
	if t < 3.0: return 0.9
	if t < 15.0: return lerpf(0.9, TOP, smoothstep(0.0, 1.0, (t - 3.0) / 12.0))
	if t < 19.0: return TOP
	var f := t - 19.0; var a := TOP - 4.9 * f * f; if a > 7.0: return a
	var t0 := sqrt((TOP - 7.0) / 4.9); var v := 9.8 * t0; var T := 2.0 * (7.0 - 0.9) / v; var u := clampf((f - t0) / T, 0.0, 1.0); return 7.0 - v * T * (u - u * u / 2.0)
func swing(t: float) -> float: return 1.02 * smoothstep(0.0, 16.0, t) * (1.0 - smoothstep(34.0, 44.0, t)) * sin(t * 1.28)
func _process(dt: float) -> void:
	if not s.visible or main.life.room: return
	if riding != "" and not main.life.busy.has("fair"): riding = ""
	_turn(fposmod(wheel.rotation.z + dt * TAU / 75.0, TAU)); _t += dt; if _t > 27.0 and riding != "drop": _t = 0.0; _scream = false
	var old := h; h = lift(_t); fast = (old - h) / maxf(dt, 0.001); ring.position.y = _g(TOWER.x, TOWER.z) + h
	if fast > 5.0 and not _scream: _scream = true; Sfx.at("crowd" if ResourceLoader.exists("res://assets/audio/crowd.wav") else "whoosh", ring.global_position, -2, 1.25)
	_a += dt; if _a > 46.0 and riding != "ship": _a = 0.0
	ship.rotation.z = swing(_a); var n := World.night > 0.1; for l in _lamps: l.visible = n
	if riding != "": _carry()
