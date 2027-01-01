class_name Stadium extends Node3D
## The cricket stadium of a big city: a ring of stands with a roof, a tunnel for a gate, floodlights, a big screen and thousands of seats.
## A match is played ball by ball. Buy a ticket, sit down, or go to the rope and bat one over for the home side.
## The teams are invented. Where it stands was searched once (tests/sitefind.gd): open ground of the real map, no street, no house, no water.
const AT := {"amritsar": [-1401, -132, 78], "bengaluru": [751, -50, 78], "chennai": [771, -390, 78], "chennai_anna": [-286, -1267, 70], "chennai_central": [-1088, -989, 78], "chennai_guindy": [1270, 802, 78], "chennai_omr": [-980, -116, 78], "coimbatore": [-599, -95, 78], "gurugram": [64, -1205, 78], "hyderabad_hitec": [1477, -116, 78], "jaipur": [-36, -954, 54], "kochi": [-606, 1293, 62], "kolkata": [-1249, 857, 70], "mumbai_bkc": [-944, -719, 78], "mysuru": [566, -640, 78], "nagercoil": [1384, 925, 78], "thiruvananthapuram": [-374, -1292, 78], "vijayawada": [1309, 13, 78]}
const SECT := 60
const ROW := 1.2
const UP := 0.55
const LOW := 1.1                 # the wall at the edge of the field
const TUNNEL := 8                # from this row on the stand goes over the gate
const NICK := ["Banyans", "Conches", "Monsoons", "Herons", "Comets", "Chariots", "Drummers", "Lanterns"]
const KIT := [Color(0.90, 0.42, 0.06), Color(0.06, 0.26, 0.62), Color(0.62, 0.06, 0.12), Color(0.02, 0.42, 0.34), Color(0.38, 0.12, 0.50), Color(0.86, 0.66, 0.06)]
const TICKET := 150
var main: Node
var s: Fair.Site
var F := 50.0                    # where the field ends
var out := 72.0                  # where the seats end
var rows := 18
var y0 := 0.0                    # height of the grass
var top := 11.0
var home := ""; var away := ""; var c1 := Color.WHITE; var c2 := Color.WHITE
var stats := {"balls": 0, "runs": 0, "wickets": 0, "sixes": 0}
var _body := StaticBody3D.new()
var _gate: StaticBody3D
var _r := RandomNumberGenerator.new()
var _crowd: ShaderMaterial
var _hum: AudioStreamPlayer3D
var _field: ShaderMaterial
var _lamps: Array[SpotLight3D] = []
var _board: Array[Label3D] = []
static func here(m: Node) -> Stadium: var q: Fair.Site = m.fair.site("stadium"); return q.get_node_or_null("stadium") if q else null
static func place(f: Fair) -> void:
	if World.P == null or not AT.has(World.P.id) or f.site("stadium"): return
	var q: Array = AT[World.P.id]; var at := Vector3(q[0], World.P.height(q[0], q[1]), q[1]); if not f.open_at(at, q[2] - 1.0): print("no room for the stadium in ", World.P.id); return
	var st := Fair.Site.new(); st.kind = "stadium"; st.r = q[2]; st.fair = f; st.name_ = "Cricket stadium"; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; f.add_child(st); f.sites.append(st); f._level(st)
	var c := Stadium.new(); c.main = f.main; c.s = st; c.name = "stadium"; st.add_child(c); c._build()
static func book() -> Dictionary: return GameState.more.get_or_add("stadium", {})
static func way(a: float) -> Vector3: return Vector3(sin(a), 0, cos(a))
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _spot(p: Vector3, label: String, f: Callable) -> Fair.Spot: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = p; add_child(q); return q
func seat(a: float, k: int) -> Vector3: return way(a) * (F + ROW * (k + 0.62)) + Vector3.UP * (y0 + LOW + UP * k)

# --- the building ------------------------------------------------------------------------------------------------
func _build() -> void:
	var P := World.P; var e := P.nearest(s.position, 14, 3); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z)
	_r.seed = hash(P.id) + 11; var R := s.r; F = R * 0.64; rows = int((R - 6.0 - F) / ROW); out = F + rows * ROW; top = LOW + UP * rows; y0 = -INF
	for i in 16: for q in [0.25, 0.6, 0.9]: var v := way(TAU * i / 16.0) * R * float(q); y0 = maxf(y0, _y(v.x, v.z))
	y0 += 0.08; var h := absi(hash(P.id)); home = "%s %s" % [String(P.head.name).get_slice(" ", 0), NICK[h % 8]]; away = "%s %s" % [["Capital", "Coast", "Hill", "Delta", "Desert"][h / 8 % 5], NICK[(h + 3) % 8]]; c1 = KIT[h / 64 % 6]; c2 = KIT[(h / 64 + 1 + h / 512 % 4) % 6]
	for i in range(0, P.trees.size(), 5):      # nothing hides the gate
		var v := Basis(Vector3.UP, -rotation.y) * Vector3(P.trees[i] - s.position.x, 0, P.trees[i + 2] - s.position.z); if absf(v.x) < 13.0 and v.z > 0.0 and v.z < R + 22.0: P.trees[i + 4] = 0.0
	_body.collision_layer = 17; _body.collision_mask = 0; add_child(_body)
	_grass(); _stands(); _outside(); _screen(); _masts(); _people(); _gates()
	_hum = AudioStreamPlayer3D.new(); _hum.stream = Sfx.stream("crowd"); _hum.unit_size = 24.0; _hum.max_distance = 210.0; _hum.volume_db = -10.0; _hum.position.y = y0 + 8.0; _hum.finished.connect(_hum.play); add_child(_hum)
	_start()
func _show(b: MeshBuilder, far: float, shade := true) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = far; if not shade: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m); return m
func _solid(c: Vector3, z: Vector3, b := Basis()) -> void: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = z; q.shape = x; q.transform = Transform3D(b, c); _body.add_child(q)
const GRASS := "shader_type spatial; render_mode diffuse_burley; uniform float edge; uniform float lit = 0.0; varying vec3 p;
float h(vec2 q) { return fract(sin(dot(q, vec2(12.9, 78.2))) * 4375.5); }
float n(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { p = VERTEX; }
void fragment() {
	float r = length(p.xz); float m = mix(0.86, 1.10, step(0.5, fract(p.x / 9.0))); vec3 c = vec3(0.115, 0.265, 0.050) * m * (0.82 + 0.25 * n(p.xz * 0.7) + 0.16 * n(p.xz * 9.0));
	vec2 a = abs(p.xz); float pitch = step(a.x, 1.55) * step(a.y, 11.4); c = mix(c, vec3(0.50, 0.38, 0.22) * (0.84 + 0.22 * n(p.xz * 3.0)), pitch);
	float line = step(a.x, 1.5) * (step(abs(a.y - 10.0), 0.035) + step(abs(a.y - 8.8), 0.035)); float ring = step(abs(r - 24.0), 0.05); c = mix(c, vec3(0.86), clamp(line + ring * 0.8, 0.0, 1.0));
	c = mix(c, vec3(0.36, 0.30, 0.20), step(edge, r)); ALBEDO = c; EMISSION = c * lit; ROUGHNESS = 0.95; SPECULAR = 0.15; }"
func _grass() -> void:
	var b := MeshBuilder.new(); var pr := [Vector2(out + 2.0, 0.0), Vector2(F, 0.0), Vector2(F * 0.5, 0.0), Vector2(0.01, 0.0)]; b.lathe("concrete", Vector3.ZERO, pr, 60, Color.WHITE); var m := _show(b, 900, false); m.position.y = y0; var q := ShaderMaterial.new(); _field = q; q.shader = Shader.new(); q.shader.code = GRASS; q.set_shader_parameter("edge", F - 0.6); m.material_override = q
	var c := CollisionShape3D.new(); var z := CylinderShape3D.new(); z.radius = out + 2.0; z.height = 2.0; c.shape = z; c.position.y = y0 - 1.0; _body.add_child(c)
	var d := MeshBuilder.new(); d.lathe("linen", Vector3(0, y0 + 0.02, 0), [Vector2(F - 2.9, 0), Vector2(F - 2.95, 0.14), Vector2(F - 3.15, 0.14), Vector2(F - 3.2, 0)], 60, Color(0.95, 0.94, 0.90))      # the rope
	for sz in [-1.0, 1.0]: for k in 3: d.box("gloss", Vector3((k - 1) * 0.115, y0 + 0.36, sz * 10.05), Vector3(0.04, 0.72, 0.04), c1.lightened(0.2), "fblrt")
	_show(d, 260, false)
## Every sixtieth part: the wall with its boards, the steps with the seats, the gallery behind. Seats stop at the stairs.
func _stands() -> void:
	var b := MeshBuilder.new(); var g := MeshBuilder.new(); var tri := PackedVector3Array(); var quad := func(p: Vector3, q: Vector3, r: Vector3, t: Vector3) -> void: tri.append_array([p, q, r, p, r, t])
	var gray := Color(0.66, 0.65, 0.62); var ads := [c1, Color(0.93, 0.92, 0.88), Color(0.05, 0.10, 0.20), Color(0.93, 0.92, 0.88), c2]
	for i in SECT:
		var a0 := (i - 0.5) * TAU / SECT; var a1 := (i + 0.5) * TAU / SECT; var d0 := way(a0); var d1 := way(a1); var u := Vector3.UP * y0; var k0 := TUNNEL if i == 0 else 0; var at := func(d: Vector3, r: float, y: float) -> Vector3: return d * r + u + Vector3.UP * y
		if i != 0: b.quad("signpaint", at.call(d1, F, 0.0), at.call(d0, F, 0.0), at.call(d0, F, LOW), at.call(d1, F, LOW), ads[(i / 2) % 5]); if i != 1 and i != SECT - 1: quad.call(at.call(d1, F, 0.0), at.call(d0, F, 0.0), at.call(d0, F, LOW), at.call(d1, F, LOW))
		var gap := 0.62 if i % 5 == 0 else 0.06; var stand := c1 if (i / 10) % 2 == 0 else c2.lerp(Color(0.9, 0.9, 0.9), 0.25)
		for k in range(k0, rows):
			var r0 := F + k * ROW; var r1 := r0 + ROW; var y := LOW + k * UP
			if k > 0: var yb := y - UP if k > k0 else y - 0.9; b.quad("concrete", at.call(d1, r0, yb), at.call(d0, r0, yb), at.call(d0, r0, y), at.call(d1, r0, y), gray.darkened(0.12))
			b.quad("concrete", at.call(d1, r0, y), at.call(d0, r0, y), at.call(d0, r1, y), at.call(d1, r1, y), gray)
			var s0 := way(a0 + gap / r1); var s1 := way(a1 - 0.06 / r1); var col := stand.darkened(0.08 * float((k + i) % 3)); if (k / 3 + i) % 11 == 0: col = Color(0.90, 0.89, 0.85)
			g.quad("gloss", at.call(s1, r1 - 0.52, y), at.call(s0, r1 - 0.52, y), at.call(s0, r1 - 0.52, y + 0.42), at.call(s1, r1 - 0.52, y + 0.42), col.darkened(0.3)); g.quad("gloss", at.call(s1, r1 - 0.52, y + 0.42), at.call(s0, r1 - 0.52, y + 0.42), at.call(s0, r1 - 0.10, y + 0.42), at.call(s1, r1 - 0.10, y + 0.42), col)
			g.quad("gloss", at.call(s1, r1 - 0.10, y + 0.42), at.call(s0, r1 - 0.10, y + 0.42), at.call(s0, r1 - 0.06, y + 0.80), at.call(s1, r1 - 0.06, y + 0.80), col.lightened(0.06))
		b.quad("concrete", at.call(d1, out, top), at.call(d0, out, top), at.call(d0, out + 2.0, top), at.call(d1, out + 2.0, top), gray.lightened(0.05)); quad.call(at.call(d1, out, top), at.call(d0, out, top), at.call(d0, out + 2.0, top), at.call(d1, out + 2.0, top))
		var rk := F + k0 * ROW; var lo := LOW + k0 * UP; quad.call(at.call(d1, rk, lo - 0.1), at.call(d0, rk, lo - 0.1), at.call(d0, out, top), at.call(d1, out, top))
		if i == 0:      # the tunnel: a ceiling, and the wall above the way in
			var cy := lo - 0.9; b.quad("concrete", at.call(d0, rk, cy), at.call(d1, rk, cy), at.call(d1, out + 2.0, cy), at.call(d0, out + 2.0, cy), gray.darkened(0.3)); quad.call(at.call(d1, rk, cy), at.call(d0, rk, cy), at.call(d0, rk, lo + 1.0), at.call(d1, rk, lo + 1.0))
			b.box("bulb", u + Vector3(0, cy - 0.08, (rk + out) / 2), Vector3(0.25, 0.08, out - rk - 2.0), Color(1.0, 0.96, 0.86), "fblrd"); b.box("paint", at.call(way(0), rk, lo + 0.45), Vector3(F * TAU / SECT, 0.08, 0.08), Color(0.85, 0.86, 0.88))
			for sd in [[d0, 1.0], [d1, -1.0]]:
				var d: Vector3 = sd[0]; var P := [at.call(d, F, 0.0), at.call(d, out + 2.0, 0.0), at.call(d, out + 2.0, top), at.call(d, out, top), at.call(d, F, LOW)]; var wall := [P[0], P[1], P[3], P[4]]; if sd[1] < 0.0: wall = [P[1], P[0], P[4], P[3]]
				b.quad("plaster", wall[0], wall[1], wall[2], wall[3], Color(0.90, 0.88, 0.82)); quad.call(P[0], P[1], P[3], P[4]); quad.call(P[1], P[2], P[3], P[3])
	# from the grass up to the first row, on both sides of the tunnel
	for sg in [1.0, -1.0]:
		var d := way(sg * TAU / SECT); var n := d.cross(Vector3.UP); for k in 3: _step(b, d, F - 0.3 - k * 0.45, LOW - (k + 1) * LOW / 4.0, gray)
		quad.call(d * (F + 0.1) - n * 1.3 + Vector3.UP * (y0 + LOW), d * (F + 0.1) + n * 1.3 + Vector3.UP * (y0 + LOW), d * (F - 2.1) + n * 1.3 + Vector3.UP * y0, d * (F - 2.1) - n * 1.3 + Vector3.UP * y0)
	_show(b, 900); _show(g, 420, false); var q := CollisionShape3D.new(); var c := ConcavePolygonShape3D.new(); c.backface_collision = true; c.set_faces(tri); q.shape = c; _body.add_child(q)
func _step(b: MeshBuilder, d: Vector3, r: float, y: float, col: Color) -> void: b.xf = Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), d * r + Vector3.UP * y0); b.box("concrete", Vector3(0, y / 2, 0), Vector3(2.6, y, 0.62), col, "fblrt"); b.xf = Transform3D()
## The wall to the street with its ribs and bands, and the roof over the upper rows.
func _outside() -> void:
	var b := MeshBuilder.new(); var t := MeshBuilder.new(); var R0 := out + 2.0; var H := top + 5.5; var cream := Color(0.90, 0.87, 0.80); var tri := PackedVector3Array()
	for i in SECT:
		var a0 := (i - 0.5) * TAU / SECT; var a1 := (i + 0.5) * TAU / SECT; var d0 := way(a0); var d1 := way(a1); var u := Vector3.UP * y0; var at := func(d: Vector3, r: float, y: float) -> Vector3: return d * r + u + Vector3.UP * y
		var lo := -3.0 if i != 0 else LOW + TUNNEL * UP - 0.9; var tower := absi(wrapi(i - SECT / 2, -30, 30)) < 4
		for q in [[lo, 1.0, "concrete", cream.darkened(0.35)], [1.0, 3.0, "plaster", cream], [3.0, 4.6, "plaster", c1], [4.6, top - 1.2, "plaster", cream], [top - 1.2, top + 1.1, "plaster", c2]]:
			var y1: float = maxf(q[0], lo); if q[1] <= y1: continue
			b.quad(q[2], at.call(d0, R0, y1), at.call(d1, R0, y1), at.call(d1, R0, q[1]), at.call(d0, R0, q[1]), q[3])
			if q[1] > top: b.quad(q[2], at.call(d1, R0 - 0.02, y1), at.call(d0, R0 - 0.02, y1), at.call(d0, R0 - 0.02, q[1]), at.call(d1, R0 - 0.02, q[1]), q[3])
		if i != 0 and top > 6.5:      # openings between the ribs: the stairs inside lie in the dark
			var m := way(i * TAU / SECT); b.xf = Transform3D(Basis(Vector3.UP, atan2(m.x, m.z)), m * (R0 + 0.01) + u); var wy := (4.6 + top - 1.2) / 2; var wh := top - 1.2 - 4.6 - 0.8; var ww := R0 * TAU / SECT - 2.4; if wh > 1.0: b.box("flat", Vector3(0, wy, 0), Vector3(ww, wh, 0.05), Color(0.06, 0.07, 0.09), "f"); for k in 4: b.box("metal", Vector3(0, wy - wh / 2 + wh * (k + 0.5) / 4.0, 0.05), Vector3(ww, 0.10, 0.08), Color(0.72, 0.73, 0.75), "ftd")
			b.xf = Transform3D()
		b.xf = Transform3D(Basis(Vector3.UP, atan2(d0.x, d0.z)), d0 * R0 + u); b.box("concrete", Vector3(0, (H - 3.0) / 2, 0.45), Vector3(0.55, H + 3.0, 1.1), cream.darkened(0.06), "flrt"); b.box("concrete", Vector3(0, (top + H) / 2, -0.25), Vector3(0.4, H - top, 0.4), cream.darkened(0.1), "fblr"); b.xf = Transform3D()
		if i != 0: tri.append_array([at.call(d0, R0, -3.0), at.call(d1, R0, -3.0), at.call(d1, R0, top + 1.1), at.call(d0, R0, -3.0), at.call(d1, R0, top + 1.1), at.call(d0, R0, top + 1.1)])
		if i == 0: var cy := LOW + TUNNEL * UP - 0.9; tri.append_array([at.call(d0, R0, cy), at.call(d1, R0, cy), at.call(d1, R0, top + 1.1), at.call(d0, R0, cy), at.call(d1, R0, top + 1.1), at.call(d0, R0, top + 1.1)])
		if tower: continue      # no roof where the big screen stands
		var ri := out - minf(11.0, (out - F) * 0.5); var hi := H + 2.2; var white := Color(0.93, 0.93, 0.92) if i % 2 else Color(0.86, 0.87, 0.88)
		t.quad("tin", at.call(d0, R0 + 1.2, H), at.call(d1, R0 + 1.2, H), at.call(d1, ri, hi), at.call(d0, ri, hi), white); t.quad("tin", at.call(d1, R0 + 1.2, H - 0.12), at.call(d0, R0 + 1.2, H - 0.12), at.call(d0, ri, hi - 0.12), at.call(d1, ri, hi - 0.12), white.darkened(0.25))
		t.quad("signpaint", at.call(d1, ri, hi - 1.0), at.call(d0, ri, hi - 1.0), at.call(d0, ri, hi), at.call(d1, ri, hi), c1 if i % 4 < 2 else Color(0.95, 0.94, 0.90)); t.quad("signpaint", at.call(d0, R0 + 1.2, H - 0.7), at.call(d1, R0 + 1.2, H - 0.7), at.call(d1, R0 + 1.2, H), at.call(d0, R0 + 1.2, H), c2)
		StationHall._beam(t, at.call(d0, R0 - 0.3, H - 0.2), at.call(d0, ri, hi - 0.25), 0.22, Color(0.80, 0.81, 0.83)); StationHall._beam(t, at.call(d0, out, top + 3.2), at.call(d0, lerpf(out, ri, 0.5), lerpf(H, hi, 0.55)), 0.16, Color(0.80, 0.81, 0.83))
	var z := Transform3D(Basis(), Vector3(0, y0, R0)); b.xf = z; var ny := LOW + TUNNEL * UP + 1.2; b.box("signpaint", Vector3(0, ny, 1.15), Vector3(15.0, 2.4, 0.3), Color(0.05, 0.07, 0.14), "fblrtd"); b.box("gold", Vector3(0, ny + 1.25, 1.15), Vector3(15.3, 0.12, 0.4), Color(1.0, 0.80, 0.35)); b.box("gold", Vector3(0, ny - 1.25, 1.15), Vector3(15.3, 0.12, 0.4), Color(1.0, 0.80, 0.35)); b.xf = Transform3D()
	OwnPlaces.text(self, String(World.P.head.name).to_upper() + " CRICKET STADIUM", Vector3(0, y0 + ny + 0.35, R0 + 1.32), 14.0, 1.1, Color(1.0, 0.92, 0.70)).visibility_range_end = 320.0; OwnPlaces.text(self, "Home of the " + home, Vector3(0, y0 + ny - 0.62, R0 + 1.32), 11.0, 0.62, Color.WHITE).visibility_range_end = 160.0
	# the way in may lie higher than the street
	var low := INF; for k in 5: low = minf(low, _y((k - 2) * 1.8, R0 + 5.0))
	var w := 3.9; var A := Vector3(-w, y0, R0 - 0.2); var B := Vector3(w, y0, R0 - 0.2); var C := Vector3(w, low - 0.05, R0 + 6.0); var D := Vector3(-w, low - 0.05, R0 + 6.0); b.quad("paving", D, C, B, A, Color(0.78, 0.74, 0.68)); tri.append_array([D, C, B, D, B, A]); for sd in [[D, A], [B, C]]: var q0: Vector3 = sd[0]; var q1: Vector3 = sd[1]; b.quad("concrete", q0 - Vector3.UP * 2.0, q1 - Vector3.UP * 2.0, q1, q0, cream.darkened(0.3))
	_show(b, 900); _show(t, 900); var q := CollisionShape3D.new(); var c := ConcavePolygonShape3D.new(); c.backface_collision = true; c.set_faces(tri); q.shape = c; _body.add_child(q)
func _screen() -> void:
	var b := MeshBuilder.new(); var z := -(out + 0.6); var y := y0 + top + 6.2; b.box("paint", Vector3(0, y, z - 0.5), Vector3(18.6, 9.0, 0.9), Color(0.10, 0.10, 0.12)); b.box("screen", Vector3(0, y, z), Vector3(17.8, 8.2, 0.08), Color(0.02, 0.05, 0.16), "f"); for x in [-7.5, 0.0, 7.5]: b.box("metal", Vector3(x, y0 + top + 0.8, z - 0.5), Vector3(0.5, 2.6, 0.5), Color(0.5, 0.52, 0.55), "fblr")
	b.box("screen", Vector3(0, y + 3.35, z + 0.02), Vector3(17.8, 1.5, 0.08), c1, "f"); _show(b, 700)
	for q in [[3.35, 0.95, Color.WHITE], [1.35, 1.9, Color(1.0, 0.92, 0.45)], [-0.75, 0.95, Color.WHITE], [-2.35, 0.95, Color(0.65, 0.90, 1.0)]]: var l := OwnPlaces.text(self, "-", Vector3(0, y + q[0], z + 0.12), 17.0, q[1], q[2]); l.visibility_range_end = 220.0; _board.append(l)
func _masts() -> void:
	var b := MeshBuilder.new(); for i in 4:
		var d := way(PI / 4 + i * PI / 2); var R0 := out + 3.6; var h := top + 24.0; var g := _y(d.x * R0, d.z * R0); b.xf = Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.z)), d * R0 + Vector3.UP * y0); b.lathe("metal", Vector3(0, g - y0 - 1.0, 0), [Vector2(0.75, 0), Vector2(0.38, h - g + y0 + 1.0)], 10, Color(0.80, 0.81, 0.82)); b.box("paint", Vector3(0, h + 2.6, 0.2), Vector3(8.4, 5.6, 0.35), Color(0.35, 0.36, 0.38))
		for x in 6: for y in 4: b.box("lampw", Vector3((x - 2.5) * 1.32, h + 0.65 + y * 1.3, 0.42), Vector3(1.0, 0.95, 0.10), Color(1.0, 0.98, 0.92), "f")
		b.xf = Transform3D(); _solid(d * R0 + Vector3.UP * (y0 + 3.0), Vector3(1.4, 9.0, 1.4)); var l := SpotLight3D.new(); l.position = d * (R0 - 1.0) + Vector3.UP * (y0 + h + 2.0); l.spot_range = 150.0; l.spot_angle = 34.0; l.light_energy = 26.0; l.spot_attenuation = 0.35; l.spot_angle_attenuation = 0.5; l.light_color = Color(0.95, 0.97, 1.0); l.shadow_enabled = false; l.visible = false; add_child(l); _lamps.append(l)
	_show(b, 900)

# --- the crowd: one small figure drawn as often as there are people ------------------------------------------------
const FOLK := "shader_type spatial; render_mode diffuse_burley, cull_back; uniform float cheer = 0.0; uniform float lit = 0.0; uniform float wave = -9.0; uniform vec3 team; varying vec3 c;
void vertex() {
	float ph = fract(INSTANCE_CUSTOM.a); float a = floor(INSTANCE_CUSTOM.a) / 60.0 * 6.28318; float d = abs(mod(a - wave + 9.42478, 6.28318) - 3.14159); float up = max(cheer * step(ph, 0.3 + cheer), wave > -8.0 ? smoothstep(0.35, 0.0, d) : 0.0);
	float part = floor(COLOR.r * 4.0 + 0.5); if (part == 3.0) { VERTEX.y = mix(0.62, VERTEX.y, up); VERTEX.x *= mix(0.7, 1.0, up); }
	if (part == 4.0) { float f = step(0.965, ph); VERTEX = mix(vec3(0.0, 0.5, 0.0), VERTEX + vec3(0.0, 0.0, 0.14) * sin(TIME * 5.0 + VERTEX.x * 7.0 + ph * 90.0) * smoothstep(0.1, 0.5, VERTEX.x), f); }
	VERTEX.y += up * (0.30 + 0.16 * abs(sin(TIME * 7.0 + ph * 40.0))); float tone = fract(ph * 7.0); vec3 skin = mix(vec3(0.30, 0.17, 0.10), vec3(0.66, 0.44, 0.31), tone);
	c = part < 0.5 ? INSTANCE_CUSTOM.rgb : (part < 1.5 || part == 3.0 ? skin : (part == 4.0 ? team : vec3(0.02, 0.018, 0.016))); if (part == 1.0 && COLOR.g > 0.5) c = mix(vec3(0.10, 0.11, 0.16), vec3(0.42, 0.38, 0.32), fract(ph * 13.0)); }
void fragment() { ALBEDO = c; EMISSION = c * lit; ROUGHNESS = 0.9; SPECULAR = 0.1; }"
func _people() -> void:
	var b := MeshBuilder.new(); var C := func(k: float, g := 0.0) -> Color: return Color(k / 4.0, g, 0)
	b.box("flat", Vector3(0, 0.38, 0.0), Vector3(0.36, 0.52, 0.20), C.call(0), "flrt"); b.box("flat", Vector3(0, 0.08, 0.24), Vector3(0.32, 0.15, 0.46), C.call(1, 1.0), "ft"); b.box("flat", Vector3(0, -0.16, 0.44), Vector3(0.30, 0.42, 0.12), C.call(1, 1.0), "f")
	b.lathe("flat", Vector3(0, 0.68, 0.02), [Vector2(0.05, 0), Vector2(0.105, 0.09), Vector2(0.09, 0.19)], 6, C.call(1)); b.lathe("flat", Vector3(0, 0.80, -0.005), [Vector2(0.115, 0), Vector2(0.10, 0.10), Vector2(0.0, 0.15)], 6, C.call(2))
	for sd in [-1.0, 1.0]: b.box("flat", Vector3(sd * 0.24, 0.90, 0.04), Vector3(0.08, 0.56, 0.08), C.call(3), "flr")
	b.quad("flat", Vector3(0.24, 1.15, 0.05), Vector3(0.94, 1.15, 0.05), Vector3(0.94, 1.60, 0.05), Vector3(0.24, 1.60, 0.05), C.call(4))
	var mesh := b.commit(); _crowd = ShaderMaterial.new(); _crowd.shader = Shader.new(); _crowd.shader.code = FOLK; _crowd.set_shader_parameter("team", Vector3(c1.r, c1.g, c1.b)); for i in mesh.get_surface_count(): mesh.surface_set_material(i, _crowd)
	var n := 1300; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = n; var used := {}; var i := 0; var tries := 0
	while i < n and tries < n * 4:
		tries += 1; var q := _r.randi() % SECT; var k := _r.randi() % rows; var wide := (F + k * ROW) * TAU / SECT; var c := int(wide / 0.58); var j := _r.randi() % c; var key := [q, k, j]; if used.has(key) or q == 0 and k < TUNNEL or q == 2 and k in [4, 5, 6, 7] or q % 5 == 0 and j < 2: continue
		used[key] = true; var a := (q - 0.5 + (j + 0.5) / c) * TAU / SECT; var col: Color = (c1 if _r.randf() < 0.55 else (c2 if _r.randf() < 0.3 else Color.from_hsv(_r.randf(), _r.randf_range(0.2, 0.7), _r.randf_range(0.5, 0.95)))).lightened(0.12)
		mm.set_instance_color(i, Color.WHITE); mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a + PI), seat(a, k) + Vector3.UP * 0.42 + way(a) * 0.12)); mm.set_instance_custom_data(i, Color(col.r, col.g, col.b, q + _r.randf_range(0.01, 0.99))); i += 1
	_full = i; _seen = mm; _fill(); var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.visibility_range_end = 330.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)

var _full := 0; var _seen: MultiMesh
func _fill() -> void: _seen.visible_instance_count = mini(_full, clampi(int(Settings.v.npcs) * 34, 260, 1300))      # fewer on a weak computer

# --- what you can do -----------------------------------------------------------------------------------------------
func ticket() -> bool: return book().get("day", -1) == GameState.day
func _gates() -> void:
	_gate = StaticBody3D.new(); _gate.collision_layer = 17; _gate.collision_mask = 0; var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(8.0, 2.4, 0.3); q.shape = x; q.position = Vector3(0, y0 + 1.2, out + 1.2); _gate.add_child(q); var b := MeshBuilder.new(); for i in 5: b.box("metal", Vector3((i - 2) * 1.5, y0 + 0.55, out + 1.2), Vector3(0.28, 1.1, 0.9), Color(0.72, 0.74, 0.77)); b.box("paint", Vector3((i - 2) * 1.5 + 0.7, y0 + 0.9, out + 1.2), Vector3(1.1, 0.06, 0.06), Color(0.80, 0.10, 0.08))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 120.0; _gate.add_child(m); add_child(_gate); _open()
	var t := _spot(Vector3(0, y0, out + 2.6), "Buy a ticket for the match (₹%d)" % TICKET, _buy); _tick = t
	_spot(seat(TAU * 2.0 / SECT, 5) + Vector3.UP * 0.1, "Take your seat", _sit); _spot(Vector3(2.6, y0, F - 2.4), "Bat one over for the %s" % home.get_slice(" ", 1), _bat); _spot(Vector3(-2.3, y0, out - 4.0), "Buy tea and snacks", func(): main.store.open(["tea"], "Stadium canteen")); _spot(Vector3(2.3, y0, out - 6.0), "Go to your seat", _sit)
var _tick: Fair.Spot
func _open() -> void: var o := ticket(); _gate.collision_layer = 0 if o else 17; _gate.visible = not o; if _tick: _tick.label = "" if o else "Buy a ticket for the match (₹%d)" % TICKET
func _buy() -> void:
	if ticket() or not main.life.pay(TICKET, "Stadium ticket"): return
	book()["day"] = GameState.day; _open(); Sfx.play("coin", -8); GameState.toast.emit("Ticket bought", "%s against %s. Go through the gate." % [home, away])
func _sit() -> void:
	var P: Player = main.player; var L: Life = main.life; if L.busy.size() > 0 or main.play.on: return
	var a := TAU * 2.0 / SECT; var at := to_global(seat(a, 5) + way(a) * 0.14 + Vector3.UP * 0.02); var yaw := global_rotation.y + a + PI
	L.busy = {"act": "", "sit": 1.0, "left": INF, "at": at, "yaw": yaw, "line": "[F]  Get up", "back": to_global(seat(a, 5) + Vector3.UP * 0.25), "back_yaw": yaw, "up": 0.02}; L._hold_player(); P.cam.yaw = yaw + PI; P.cam.pitch = -0.12; P.cam.snap(); GameState.count("stadium"); _sat = true
var _sat := false
func _bat() -> void:
	if main.play.on or main.life.busy.size() > 0: return
	if book().get("bat", -1) == GameState.day: GameState.toast.emit("You have batted today", "The captain wants to see you again tomorrow."); return
	book()["bat"] = GameState.day; main.play.begin("cricket", [], func(x: float) -> void:
		_cheer = 1.0 if x >= 0.5 else 0.3; runs += int(x * 24.0); _write(); var win := int(600 * x) if x >= 0.5 else 0; if win > 0: GameState.coins += win; main.life.note("Guest batsman", win)
		GameState.toast.emit("%d runs in your over" % int(x * 24.0), ("The stand shouts your name. You get ₹%d." % win) if win > 0 else "They clap politely."))

# --- the match -----------------------------------------------------------------------------------------------------
var men := {}                      # name -> Interior.Person
var near: Array = []               # the people on the seats round yours
var runs := 0; var wk := 0; var balls := 0; var goal := 0
var _phase := "wait"; var _t := 2.0; var _cheer := 0.0; var _wave := -9.0; var _next_wave := 40.0
var _ball: MeshInstance3D; var _from := Vector3.ZERO; var _to := Vector3.ZERO; var _peak := 0.0; var _fly := 1.0; var _what := 0; var _chaser := ""; var _made := false; var _far := 0.0; var _word := ""
func _start() -> void:
	goal = _r.randi_range(150, 205); balls = _r.randi_range(54, 84); runs = int(goal * balls / 120.0 * _r.randf_range(0.85, 1.1)); wk = _r.randi_range(1, 4); _write()
	_ball = MeshInstance3D.new(); var m := SphereMesh.new(); m.radius = 0.075; m.height = 0.15; m.radial_segments = 8; m.rings = 4; var q := StandardMaterial3D.new(); q.albedo_color = Color(0.95, 0.95, 0.92); q.emission_enabled = true; q.emission = Color(0.5, 0.5, 0.46); m.material = q; _ball.mesh = m; _ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _ball.visible = false; add_child(_ball)
func _write() -> void:
	var L := ["%s  v  %s" % [home, away], "%d / %d" % [runs, wk], "Overs %d.%d     Target %d" % [balls / 6, balls % 6, goal], _word if _word != "" else "Need %d from %d balls" % [maxi(0, goal - runs), maxi(0, 120 - balls)]]
	for i in 4: _board[i].text = L[i]; var w := _board[i].font.get_string_size(L[i], 0, -1, _board[i].font_size).x * _board[i].pixel_size; if w > 16.8: _board[i].pixel_size *= 16.8 / w
func spot_of(k: String) -> Vector3:
	match k:
		"bat": return Vector3(0.55, 0, -8.9)
		"run": return Vector3(-1.9, 0, 8.9)
		"bowl": return Vector3(0.5, 0, 24.0)
		"keep": return Vector3(0.2, 0, -16.5)
		"slip": return Vector3(2.2, 0, -16.0)
		"ump": return Vector3(-0.9, 0, 12.6)
		"ump2": return Vector3(19.0, 0, -9.0)
	var i := int(k.trim_prefix("f")); return way([0.55, 1.25, 1.9, 2.6, 3.75, 4.45, 5.15, 5.8][i]) * ([26.0, F - 8.0][i % 2] if i != 3 else F - 9.0)
const ALL := ["bat", "run", "bowl", "keep", "slip", "ump", "ump2", "f0", "f1", "f2", "f3", "f4", "f5", "f6", "f7"]
func _come() -> void:      # the players, one in every picture
	_made = true; _fill(); for k in ALL:
		await get_tree().process_frame; if not is_inside_tree() or not _made: return
		var col := c1 if k in ["bat", "run"] else (Color(0.93, 0.92, 0.88) if k.begins_with("ump") else c2); var q := Interior.Person.new(); q.rig = CharacterRig.make("man_tee" if not k.begins_with("ump") else "man_formal", {"skin": Npc.SKINS[ALL.find(k) % 4], "top": col, "bottom": col.darkened(0.25) if not k.begins_with("ump") else Color(0.10, 0.10, 0.12), "plain": true}); q.add_child(q.rig); q.set_process(false); q.position = spot_of(k) + Vector3.UP * y0; q.yaw = atan2(-q.position.x, -q.position.z) if k != "run" else PI; if k == "bat": q.yaw = -0.35
		q.rotation.y = q.yaw; add_child(q); men[k] = q; if k in ["bat", "run"]: q.rig.hold("bat")
	for i in 9:      # real people round your seat
		await get_tree().process_frame; if not is_inside_tree() or not _made: return
		var a: float = TAU * 2.0 / SECT + float([-0.030, 0.018, 0.034, -0.014, 0.010, 0.030, -0.034, -0.016, 0.022][i]); var k: int = [5, 5, 5, 4, 4, 4, 6, 6, 6][i]; var p := seat(a, k) + way(a) * 0.14; var w := Basis(Vector3.UP, rotation.y) * p; var m := s.fair._man(s, w.x, w.z, rotation.y + a + PI, ["man_tee", "woman_kurta", "man_shirt", "woman_tee", "man_shirt", "woman_sari", "man_tee", "man_kurta", "woman_salwar"][i], "", 1.0, {"top": c1} if i % 3 == 0 else {}); m.position.y = p.y; m.rig.position.y = -0.36; m.set_meta("float", true); s.folk.erase(m); m.slow = 2; near.append(m)
func _leave() -> void:
	_made = false; for k in men: if is_instance_valid(men[k]): men[k].queue_free()
	for q in near: if is_instance_valid(q): q.queue_free()
	men.clear(); near.clear(); _phase = "wait"; _t = 2.0; _ball.visible = false
func _go(k: String, p: Vector3, v: float) -> void: if men.has(k): men[k].go = Vector3(p.x, 0, p.z); men[k].pace = v
func _move(k: String, q: Interior.Person, dt: float, skip: bool) -> void:
	var v := 0.0; if q.go != Vector3.INF:
		var w := q.go - q.position; w.y = 0; if w.length() < 0.15: q.go = Vector3.INF; q.yaw = atan2(-q.position.x, -q.position.z) if absf(q.position.x) + absf(q.position.z) > 14.0 else q.yaw
		else: q.position += w.limit_length(q.pace * dt); q.rotation.y = lerp_angle(q.rotation.y, atan2(w.x, w.z), 1.0 - exp(-10.0 * dt)); v = q.pace
	if v == 0.0: q.rotation.y = lerp_angle(q.rotation.y, q.yaw, 1.0 - exp(-8.0 * dt))
	q.rig.speed = lerpf(q.rig.speed, v, 0.3); q.rig.act = q.act if v == 0.0 or k == "bowl" else ""
	if not skip: q.rig.animate(dt * 2.0 if _far > 45.0 else dt)
func _process(dt: float) -> void:
	var P: Player = main.player; var l := to_local(P.global_position); _far = Vector2(l.x, l.z).length(); var inside: bool = main.life.room == null and absf(l.y) < 80.0; var on := inside and _far < s.r + 60.0
	var lit := on and DayNight.dark(); if _lamps[0].visible != lit: _field.set_shader_parameter("lit", 0.38 if lit else 0.0); _crowd.set_shader_parameter("lit", 0.30 if lit else 0.0); for q in _lamps: q.visible = lit; q.look_at(to_global(Vector3(0, y0, 0) - Vector3(q.position.x, 0, q.position.z).normalized() * 6.0))
	if on and not _hum.playing: _hum.play()
	elif not on and _hum.playing: _hum.stop()
	if on and not _made and men.is_empty(): _come()
	elif _made and not (inside and _far < s.r + 110.0): _leave()
	if not on: return
	_cheer = move_toward(_cheer, 0.0, dt * 0.28); _next_wave -= dt; if _next_wave < 0.0: _next_wave = 70.0; _wave = 0.0
	if _wave > -8.0:
		_wave += dt * 0.9; if _wave > TAU * 2.0: _wave = -9.0
	_crowd.set_shader_parameter("cheer", clampf(_cheer, 0.0, 1.0)); _crowd.set_shader_parameter("wave", -9.0 if _wave < -8.0 else fposmod(_wave, TAU)); _hum.volume_db = lerpf(-12.0, -3.0, clampf(_cheer, 0.0, 1.0))
	for q in near: if is_instance_valid(q): q.act = "cheer" if _cheer > 0.45 else ("clap" if _cheer > 0.1 else "")
	if men.size() < ALL.size(): return
	var odd := Engine.get_process_frames() % 2; var i := 0; for k in men: i += 1; _move(k, men[k], dt, _far > 45.0 and i % 2 == odd)
	_match(dt)
	if _sat and main.life.busy.is_empty(): _sat = false; main.hud.set_dialogue("", "")
func _say(t: String) -> void: if _sat: main.hud.set_dialogue("Commentary", t)
func _match(dt: float) -> void:
	_t -= dt; var bat: Interior.Person = men.bat; var bowl: Interior.Person = men.bowl
	match _phase:
		"wait":      # everybody goes back to his place
			if _t > 0.0: return
			_ball.visible = false; _word = ""; if wk >= 10 or balls >= 120 or runs >= goal: _over(); return
			_write(); _say(""); bat.act = ""; bowl.yaw = PI; bat.yaw = -0.35; _phase = "run"; _t = 3.1; bowl.act = ""; _go("bowl", Vector3(0.6, 0, 10.6), 5.0)
		"run":
			if _t < 0.55: bowl.act = "bowl"
			if _t > 0.0: return
			_what = [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 4, 4, 6, -1, 0][_r.randi() % 16]; _throw(Vector3(0.45, y0 + 2.15, 10.2), Vector3(0.15 if _what != -1 else 0.0, y0 + 0.62, -8.7 if _what != -1 else -10.0), 0.62, -0.35); _phase = "ball"; _t = 0.62; Sfx.at("swing", bowl.global_position, -14, 1.3)
		"ball":
			if _t < 0.20 and _what != 0 and bat.rig.playing() != "swing": bat.rig.play("swing", 0.5)
			if _t > 0.0: return
			bowl.act = ""; stats.balls += 1; balls += 1; _hit(bat)
		"field":
			if _t > 0.0: return
			_phase = "wait"; _t = 3.2; _back()
func _throw(a: Vector3, b: Vector3, secs: float, peak: float) -> void: _from = a; _to = b; _fly = secs; _peak = peak; _ball.visible = true; var w := create_tween(); w.tween_method(func(u: float) -> void: _ball.position = _from.lerp(_to, u) + Vector3.UP * (4.0 * _peak * u * (1.0 - u)) if _peak >= 0.0 else _from.lerp(_to, u) + Vector3.UP * minf(0.0, -0.9 * sin(u * PI)) * (1.0 if u < 0.75 else 0.6), 0.0, 1.0, secs)
func _hit(bat: Interior.Person) -> void:
	_phase = "field"; var o := bat.position + Vector3(0.1, 0.6, 0.3); var a := _r.randf_range(-1.9, 1.9); _chaser = ""
	if _what != -1 and _what != 0: Sfx.at("bat", bat.global_position, 2, _r.randf_range(0.95, 1.1))
	match _what:
		0: _throw(Vector3(0.15, y0 + 0.62, -8.7), Vector3(0.2, y0 + 0.9, -16.2), 0.5, 0.2); _t = 1.6; men.keep.act = "clap"
		1, 2:
			var p := way(a) * _r.randf_range(18.0, F - 9.0); p.y = y0 + 0.1; var far := o.distance_to(p); _throw(o, p, far / 15.0, 0.5); var bd := INF; for k in men: if k.begins_with("f"): var d: float = Vector2(men[k].position.x - p.x, men[k].position.z - p.z).length(); if d < bd: bd = d; _chaser = k
			_go(_chaser, p, clampf(bd / maxf(far / 15.0, 0.8), 2.5, 6.0)); _t = 3.0 * _what + 0.6; runs += _what; stats.runs += _what; _word = "%d run%s" % [_what, "s" if _what > 1 else ""]; _runs(_what); _cheer = maxf(_cheer, 0.12)
		4: var p := way(a) * (F - 2.6); p.y = y0 + 0.12; _throw(o, p, 1.9, 0.9); _t = 3.4; runs += 4; stats.runs += 4; _word = "FOUR!"; _roar(0.8, 1.5, "Four! Through the gap and over the rope.")
		6: var p := way(a) * (F + ROW * 6.0); p.y = y0 + LOW + UP * 7.0; _throw(o, p, 2.9, 19.0); _t = 4.6; runs += 6; stats.runs += 6; stats.sixes += 1; _word = "SIX!!"; _roar(1.25, 2.1, "That is huge! Six, into the crowd!")
		-1: wk += 1; stats.wickets += 1; _word = "OUT!"; _t = 4.2; Sfx.at("hit", bat.global_position, -2, 1.5); _roar(0.55, 0.1, "Bowled him! The stumps are flying."); for k in ["bowl", "keep", "slip"]: men[k].act = "cheer"
	_write()
func _runs(n: int) -> void:
	for i in n:
		_go("bat", Vector3(0.9, 0, 8.9) if i % 2 == 0 else Vector3(0.9, 0, -8.9), 6.4); _go("run", Vector3(-0.9, 0, -8.9) if i % 2 == 0 else Vector3(-0.9, 0, 8.9), 6.4); await get_tree().create_timer(3.0, false).timeout; if not is_inside_tree() or men.size() < ALL.size(): return
	if n % 2 == 1: var q = men.bat; men["bat"] = men.run; men["run"] = q; men.bat.yaw = -0.35; men.run.yaw = PI      # they have changed ends
func _roar(k: float, late: float, t: String) -> void: get_tree().create_timer(late, false).timeout.connect(_roar2.bind(k, t))
func _roar2(k: float, t: String) -> void:
	_cheer = maxf(_cheer, k); _write(); if _far < s.r + 40.0: Sfx.at("cheer", to_global(Vector3(0, y0 + 8.0, 0)), 8); _say(t)
func _back() -> void:
	for k in ALL: if men.has(k): men[k].act = ""; _go(k, spot_of(k), 1.9 if k != "bowl" else 4.6)
	if _what == -1: men.bat.position = Vector3(8.0, y0, -20.0); _go("bat", spot_of("bat"), 3.0)      # the next one comes in
func _over() -> void:
	var won := runs >= goal; _word = ("%s WIN!" % home.to_upper()) if won else ("%s win by %d" % [away, goal - runs]); _write(); _cheer = 1.6 if won else 0.3; if _far < s.r + 40.0: Sfx.at("cheer", to_global(Vector3(0, y0 + 8.0, 0)), 8)
	_say("And that is the match! " + _word); await get_tree().create_timer(14.0, false).timeout; if not is_inside_tree(): return
	goal = _r.randi_range(150, 205); runs = 0; wk = 0; balls = 0; _word = ""; _t = 4.0; _write()
