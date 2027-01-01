class_name Express extends Node3D
## The Orange Express: four kilometres of real landscape that the train drives through. Villages with rice fields, the green mountains with tunnels, a high arch
## bridge over a gorge, a bridge over the sea, a forest. You sit at the window; V changes the view: beside the train, from above, in front of it.
## Everything stands far above the town (y = 5000) and is built when the ride begins.
const O := Vector3(0, 5000, 0)
const X := [0.0, 3.2, 5.6, 9.0, 14.0, 20.0, 28.0, 38.0, 50.0, 66.0, 88.0, 116.0, 150.0, 196.0, 256.0, 334.0, 436.0, 560.0, 720.0, 900.0]
const LONG := 4200.0
const TUN := [[1180.0, 1290.0], [1560.0, 1680.0]]
const ARCH := [2050.0, 2410.0]                  # feet of the arch
const SEA := [2570.0, 3290.0]                   # the sea bridge
const LIFT := 2930.0
const WATER := -9.0
const SEAT := Vector3(-1.16, 1.16, 0.64)         # where you sit in the third coach: feet on the floor
const TOP := 46.0
const VIEWS := ["seat", "window", "side", "front", "above", "far"]
## From here on: which picture the film shows by itself.
const FILM := [[0.0, "seat"], [330.0, "side"], [520.0, "window"], [780.0, "far"], [960.0, "window"], [1300.0, "side"], [1500.0, "seat"], [1740.0, "above"], [1990.0, "far"], [2290.0, "window"], [2600.0, "side"], [2840.0, "window"], [3100.0, "above"], [3340.0, "seat"], [3640.0, "front"], [3860.0, "side"]]
const SAY := [[60.0, "Villages", "Red roofs and rice fields. The first passenger train of India ran from Bombay to Thane on 16 April 1853."],
	[970.0, "The green mountains", "Water falls from everywhere after the rain. Close the window before the tunnel, the old people say."],
	[1960.0, "The high bridge", "India's highest railway bridge stands 359 metres over the river Chenab. This one is its little sister."],
	[2560.0, "Over the sea", "At Pamban a whole piece of the bridge goes up, so that ships can pass. The new one opened in April 2025."],
	[3360.0, "The forest", "The banyan is the national tree. Its roots come down from the branches and become new trunks."]]
var main: Node
var on := false
var s := 0.0                        # front of the train along the line
var speed := 0.0
var view := "seat"
var auto := true                    # the film chooses the view
var seen := {}                      # views and places so far, for the test
var _said := 0
var took := []                     # milliseconds of building, step by step
var _hour := 9.0
var _built := false
var _noise := FastNoiseLite.new()
var _train := Node3D.new()
var _shell: MeshInstance3D          # the coach you sit in, from outside
var _room: Node3D                   # and from inside
var _lens := Camera3D.new()
var _still := Node3D.new()          # the town keeps its streets here meanwhile
var _look := Vector2.ZERO
var _cars: Array = []
var _light := OmniLight3D.new()
var _wavers: Array = []
var _at := Vector3.ZERO             # where the picture is taken from, soft
var _cut := true

func _ready() -> void: _noise.seed = 7; _noise.frequency = 0.012; _noise.fractal_octaves = 3; position = O; visible = false; add_child(_still); _still.top_level = true
# --- the land --------------------------------------------------------------------------------------------------------
static func _mix(a: float, b: float, v: float) -> float: return smoothstep(a, b, v)
func _n(x: float, z: float) -> float: return _noise.get_noise_2d(x, z)
func _ridge(z: float) -> float:      # how much mountain lies over the line, 0..1
	for t in TUN: if z >= t[0] and z <= t[1]: return minf(1.0, minf(z - t[0], t[1] - z) / 26.0)
	return -1.0
func h(x: float, z: float) -> float:
	var ax := absf(x); var n := _n(x, z); var end := _mix(640, 900, ax)
	var v := -1.5 + _mix(230, 520, ax) * (38.0 + 60.0 * n) + end * 70.0      # villages: flat, then low hills
	var f := -1.4 + _mix(8, 60, ax) * (2.0 + 4.0 * n) + _mix(120, 600, ax) * (46.0 + 50.0 * n) + end * 60.0      # forest
	var m := -1.3                                                          # mountains: a wall on the left, a valley on the right
	if x > 7.0: m += minf((x - 7.0) * 0.95, 30.0 + (x - 7.0) * 0.42) * (1.0 + 0.55 * n)
	elif x < -6.0: var u := -x - 6.0; m += -minf(u * 0.62, 78.0) * (1.0 + 0.25 * n) + _mix(190, 560, u) * (250.0 + 190.0 * n) + _n(x * 2.0, z * 2.0) * 9.0 * _mix(4, 60, u)
	var r := _ridge(z); if r >= 0.0: m = lerpf(m, maxf(m, (13.0 + 19.0 * r + 6.0 * _n(x + 90, z)) * (1.0 if x > -12.0 else maxf(0.0, 1.0 - (-x - 12.0) / 70.0)) - (0.0 if x > -12.0 else (-x - 12.0) * 0.25)), clampf(r * 26.0 / maxf(0.02, (ax - 7.5) * 0.9), 0.0, 1.0))
	var cut := _mix(ARCH[0] - 70, ARCH[0] + 60, z) * (1.0 - _mix(ARCH[1] - 60, ARCH[1] + 70, z)); var bed := z - (ARCH[0] + ARCH[1]) * 0.5 - 60.0 * sin(x * 0.006)      # the gorge, with its river running across
	var g := -1.4 - cut * (118.0 + 34.0 * n) + _mix(60, 420, ax) * (80.0 + 90.0 * n) * (1.0 - 0.75 * cut) + end * 90.0; if absf(bed) < 46.0: g = lerpf(-131.0, g, _mix(20, 46, absf(bed)))
	var se := -1.4 - 24.0 * _mix(SEA[0] - 12, SEA[0] + 70, z) * (1.0 - _mix(SEA[1] - 70, SEA[1] + 12, z)); var dry := 1.0 - _mix(SEA[0] - 110, SEA[0] - 20, z) + _mix(SEA[1] + 20, SEA[1] + 110, z); se += dry * _mix(40, 400, ax) * (22.0 + 30.0 * n)
	var o := lerpf(v, m, _mix(900, 1010, z)); o = lerpf(o, g, _mix(1800, 1960, z)); o = lerpf(o, se, _mix(2470, 2550, z)); o = lerpf(o, f, _mix(3330, 3420, z))
	if r < 0.0 and ax < 7.0 and cut < 0.02 and (z < SEA[0] or z > SEA[1]): o = -1.0      # the bank the line lies on
	return o
func _tone(x: float, z: float, y: float, slope: float) -> Color:
	var n := _n(x * 3.0 + 40, z * 3.0); var ax := absf(x); var c := Color(0.34, 0.47, 0.17).lerp(Color(0.50, 0.53, 0.22), clampf(0.5 + n, 0, 1))
	if z > 930 and z < 2480: c = Color(0.20, 0.38, 0.13).lerp(Color(0.36, 0.50, 0.18), clampf(0.5 + n * 1.3, 0, 1)); var bare := smoothstep(0.95, 1.5, slope + n * 0.5); c = c.lerp(Color(0.46, 0.38, 0.31).lerp(Color(0.34, 0.31, 0.29), clampf(0.5 + n, 0, 1)), bare)
	if z > 1900 and z < 2500 and y < -60: c = c.lerp(Color(0.52, 0.47, 0.38), _mix(-95, -125, y))
	if z > 2490 and z < 3370: c = c.lerp(Color(0.80, 0.70, 0.50), 1.0 - _mix(-3.5, 1.5, y))
	if z > 3370: c = Color(0.24, 0.34, 0.13).lerp(Color(0.42, 0.36, 0.20), clampf(0.4 + n, 0, 1))
	if ax < 7.0 and y > -3.0: c = Color(0.47, 0.38, 0.28)
	return c
func _land() -> void:
	var cols := []; for i in range(X.size() - 1, 0, -1): cols.append(-X[i])
	cols.append_array(X); var rows := []; var z := -120.0
	while z <= LONG + 200.0:
		rows.append(z)
		for t in TUN: for q in t: if z <= q and z + 10.0 > q: rows.append(q - 0.02); rows.append(q + 0.02)      # the cut edge of a mountain: two rows, one below and one above
		z += 10.0 if z > 880 and z < 2600 else 16.0
	var W := cols.size(); var v := PackedVector3Array(); var c := PackedColorArray(); var n := PackedVector3Array(); var uv := PackedVector2Array()
	for zz: float in rows:
		for x: float in cols:
			var y := h(x, zz); var e := 2.0 + absf(x) * 0.04; var dx := (h(x + e, zz) - h(x - e, zz)) / (2 * e); var dz := (h(x, zz + 4.0) - h(x, zz - 4.0)) / 8.0; v.append(Vector3(x, y, zz)); n.append(Vector3(-dx, 1.0, -dz).normalized()); c.append(_tone(x, zz, y, Vector2(dx, dz).length())); uv.append(Vector2(x, zz) * 0.07)
	var mat := Mats.get_mat("ground"); var step := 42; var j0 := 0
	while j0 < rows.size() - 1:
		var j1 := mini(j0 + step, rows.size() - 1); var ix := PackedInt32Array()
		for j in range(j0, j1):
			for i in W - 1:
				if rows[j + 1] - rows[j] < 0.1 and absf(cols[i]) < 6.0 and absf(cols[i + 1]) < 6.0: continue      # the mouth of a tunnel
				var k := (j - j0) * W + i; ix.append_array([k, k + 1, k + W, k + 1, k + W + 1, k + W])
		var a := []; a.resize(Mesh.ARRAY_MAX); var p0 := j0 * W; var p1 := (j1 + 1) * W; a[Mesh.ARRAY_VERTEX] = v.slice(p0, p1); a[Mesh.ARRAY_NORMAL] = n.slice(p0, p1); a[Mesh.ARRAY_COLOR] = c.slice(p0, p1); a[Mesh.ARRAY_TEX_UV] = uv.slice(p0, p1); a[Mesh.ARRAY_INDEX] = ix
		var T := PackedFloat32Array(); for q in p1 - p0: T.append_array([1.0, 0.0, 0.0, 1.0])
		a[Mesh.ARRAY_TANGENT] = T; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(0, mat); _put(m); j0 = j1
func _put(m: Mesh, p := Vector3.ZERO, yaw := 0.0, shadow := false) -> MeshInstance3D:
	var q := MeshInstance3D.new(); q.mesh = m; q.position = p; q.rotation.y = yaw; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); return q
func _many(m: Mesh, L: Array, near := 0.0, far := 0.0) -> void:
	if L.is_empty(): return
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = m; mm.instance_count = L.size(); for i in L.size(): mm.set_instance_transform(i, L[i][0]); mm.set_instance_color(i, L[i][1])
	var q := MultiMeshInstance3D.new(); q.multimesh = mm; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.visibility_range_begin = near; q.visibility_range_end = far; add_child(q)
# --- water -----------------------------------------------------------------------------------------------------------
const SHINE := "shader_type spatial; render_mode specular_schlick_ggx; uniform sampler2D noise : filter_linear_mipmap, repeat_enable; uniform vec3 deep : source_color; uniform vec3 thin : source_color; uniform float flow=0.0; varying highp vec3 w; void vertex(){ w=VERTEX; } void fragment(){ highp vec2 p=w.xz; float d=length(CAMERA_POSITION_WORLD-(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz); vec2 a=texture(noise,p*0.021+vec2(TIME*0.012+flow*TIME*0.05,TIME*0.008)).rg-0.5; vec2 b=texture(noise,p*0.073-vec2(TIME*0.02-flow*TIME*0.1,TIME*0.014)).rg-0.5; vec2 s=(a*0.9+b*0.6)*mix(1.0,0.25,clamp(d/900.0,0.0,1.0)); vec3 n=normalize(vec3(s.x,1.6,s.y)); NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz); float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),4.0); ALBEDO=mix(deep,thin,clamp(0.35+a.x*1.4+f*0.5,0.0,1.0)); float foam=smoothstep(0.27,0.36,a.x+b.y*0.7)*(1.0-smoothstep(120.0,500.0,d)); ALBEDO=mix(ALBEDO,vec3(0.86),foam*0.40); ROUGHNESS=mix(0.10,0.28,clamp(d/700.0,0.0,1.0))+foam*0.4; SPECULAR=0.6; }"
func _water(p: Vector3, size: Vector2, deep: Color, thin: Color, flow: float) -> void:
	var m := PlaneMesh.new(); m.size = size; m.subdivide_width = 24; m.subdivide_depth = 12; var q := _put(m, p); q.material_override = Mats.shader(SHINE, {"noise": Mats.tex("noise.png"), "deep": deep, "thin": thin, "flow": flow})
# --- the line --------------------------------------------------------------------------------------------------------
func _line() -> void:
	var b := MeshBuilder.new(); var z := -100.0
	while z < LONG + 180:
		var on_bridge := z > ARCH[0] - 66 and z < ARCH[1] + 66 or z > SEA[0] - 14 and z < SEA[1] + 14
		if not on_bridge: b.quad("ballast", Vector3(-2.9, -0.95, z + 20), Vector3(-1.75, -0.32, z + 20), Vector3(-1.75, -0.32, z), Vector3(-2.9, -0.95, z), Color(0.72, 0.68, 0.64)); b.quad("ballast", Vector3(1.75, -0.32, z + 20), Vector3(2.9, -0.95, z + 20), Vector3(2.9, -0.95, z), Vector3(1.75, -0.32, z), Color(0.72, 0.68, 0.64)); b.quad("ballast", Vector3(-1.75, -0.32, z + 20), Vector3(1.75, -0.32, z + 20), Vector3(1.75, -0.32, z), Vector3(-1.75, -0.32, z), Color(0.72, 0.68, 0.64))
		for x in [-0.84, 0.84]: b.box("rail", Vector3(x, -0.08, z + 10), Vector3(0.07, 0.16, 20), Color(0.55, 0.50, 0.46), "lrt")
		for x in [-0.25, 0.25]: b.box("wire", Vector3(x * 0.2, 5.35 if x < 0 else 6.2, z + 10), Vector3(0.03, 0.03, 20), Color(0.16, 0.16, 0.17), "lrtd")
		z += 20.0
	_put(b.commit()); var sl := []; z = -90.0; while z < LONG + 150: sl.append([Transform3D(Basis(), Vector3(0, -0.22, z)), Color(0.66, 0.64, 0.60)]); z += 0.9
	var one := MeshBuilder.new(); one.box("concrete", Vector3.ZERO, Vector3(2.5, 0.18, 0.26), Color.WHITE, "fblrt"); for k in range(0, sl.size(), 250): _sleepers(one, sl.slice(k, k + 250))
	var mast := MeshBuilder.new(); var G := Color(0.62, 0.64, 0.65); mast.box("metal", Vector3(3.3, 3.2, 0), Vector3(0.2, 8.4, 0.2), G, "fblrt"); mast.box("metal", Vector3(1.75, 6.55, 0), Vector3(3.3, 0.08, 0.08), G, "fbtd"); mast.xf = Transform3D(Basis(Vector3.BACK, 0.30), Vector3(1.75, 5.95, 0)); mast.box("metal", Vector3.ZERO, Vector3(3.2, 0.06, 0.06), G, "fbtd"); mast.xf = Transform3D(); mast.box("paint", Vector3(3.0, 6.0, 0), Vector3(0.3, 0.14, 0.14), Color(0.42, 0.16, 0.10), "fblrtd")
	var M := []; for i in 83: if _ridge(i * 52.0 - 60.0) < 0.0: M.append([Transform3D(Basis(), Vector3(0, 0, i * 52.0 - 60.0)), Color.WHITE])
	_many(mast.commit(), M, 0.0, 1100.0)
var _sleeper: ArrayMesh
func _sleepers(b: MeshBuilder, L: Array) -> void:
	if _sleeper == null: _sleeper = b.commit()
	_many(_sleeper, L, 0.0, 420.0)
func _tunnel(a: float, e: float) -> void:
	var b := MeshBuilder.new(); var R := 3.75; var S := Color(0.50, 0.47, 0.43); var N := 12
	var arc := []; for i in N + 1: var w := PI * i / N; arc.append(Vector2(cos(w) * R, 3.0 + sin(w) * R))
	arc.push_front(Vector2(R, -1.0)); arc.append(Vector2(-R, -1.0))      # from the right foot over the top to the left foot
	for i in arc.size() - 1: b.quad("brick", Vector3(arc[i].x, arc[i].y, a), Vector3(arc[i].x, arc[i].y, e), Vector3(arc[i + 1].x, arc[i + 1].y, e), Vector3(arc[i + 1].x, arc[i + 1].y, a), Color(0.34, 0.32, 0.30))
	b.quad("dirt", Vector3(-R, -0.9, e), Vector3(R, -0.9, e), Vector3(R, -0.9, a), Vector3(-R, -0.9, a), Color(0.3, 0.27, 0.24))
	for q in [[a - 0.35, -1.0], [e + 0.35, 1.0]]:      # the stone face with its arch
		var z: float = q[0]; var H := 15.5; var W := 7.4
		for i in arc.size() - 1:
			var p0: Vector2 = arc[i]; var p1: Vector2 = arc[i + 1]; var o0 := _rim(p0, W, H); var o1 := _rim(p1, W, H); var V := [Vector3(p0.x, p0.y, z), Vector3(o0.x, o0.y, z), Vector3(o1.x, o1.y, z), Vector3(p1.x, p1.y, z)]; if q[1] < 0: V.reverse()
			b.quad("brick", V[0], V[1], V[2], V[3], S)
			var r0 := p0 + (p0 - Vector2(0, 3.0)).normalized() * 0.55; var r1 := p1 + (p1 - Vector2(0, 3.0)).normalized() * 0.55; var K := [Vector3(p0.x, p0.y, z + q[1] * 0.12), Vector3(r0.x, r0.y, z + q[1] * 0.12), Vector3(r1.x, r1.y, z + q[1] * 0.12), Vector3(p1.x, p1.y, z + q[1] * 0.12)]; if q[1] < 0: K.reverse()
			b.quad("concrete", K[0], K[1], K[2], K[3], Color(0.72, 0.69, 0.62))
			b.quad("brick", Vector3(p0.x, p0.y, minf(z, a)), Vector3(p0.x, p0.y, maxf(z, a) if q[1] < 0 else maxf(z, e)), Vector3(p1.x, p1.y, maxf(z, a) if q[1] < 0 else maxf(z, e)), Vector3(p1.x, p1.y, minf(z, a) if q[1] < 0 else minf(z, e)), S)
		b.box("concrete", Vector3(0, H + 0.2, z + q[1] * 0.2), Vector3(W * 2 + 0.8, 0.7, 1.2), Color(0.66, 0.63, 0.57), "fblrtd")
	var z := a + 9.0; while z < e - 5: b.box("lamp", Vector3(-R + 0.12, 3.1, z), Vector3(0.12, 0.28, 0.6), Color(1, 0.82, 0.5), "r"); b.box("lamp", Vector3(R - 0.12, 3.1, z), Vector3(0.12, 0.28, 0.6), Color(1, 0.82, 0.5), "l"); z += 14.0
	_put(b.commit())
func _rim(p: Vector2, W: float, H: float) -> Vector2:      # the point of the outer frame that belongs to one of the arch
	var d := p - Vector2(0, 3.0); if d.y <= -3.9: return Vector2(W * signf(p.x), p.y)
	var k := minf(W / maxf(absf(d.x), 0.001), (H - 3.0) / maxf(d.y, 0.001)); return Vector2(0, 3.0) + d * k if d.y > 0 else Vector2(W * signf(p.x), p.y)
func _bars(b: MeshBuilder, p: Vector3, q: Vector3, w: float, c: Color) -> void:      # a straight steel beam
	var d := (q - p); var L := d.length(); var y := d / L; var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); var k := b.xf; b.xf = Transform3D(Basis(x, y, x.cross(y)), (p + q) / 2); b.box("paint", Vector3.ZERO, Vector3(w, L, w), c, "fblr"); b.xf = k
func _arch() -> void:
	var b := MeshBuilder.new(); var C := Color(0.60, 0.62, 0.64); var N := 24; var z0: float = ARCH[0]; var z1: float = ARCH[1]; var top := -7.5; var low := -102.0
	var f := func(i: float) -> Vector2: var u := i / N; var k := 2.0 * u - 1.0; return Vector2(lerpf(z0, z1, u), top + (low - top) * k * k)
	for sd in [-1.0, 1.0]:
		for i in N:
			var a: Vector2 = f.call(i); var c: Vector2 = f.call(i + 1); var wa: float = 4.2 + 5.5 * absf(2.0 * i / N - 1.0); var wc: float = 4.2 + 5.5 * absf(2.0 * (i + 1) / N - 1.0); var d := 5.0
			var A := Vector3(sd * wa, a.y, a.x); var B := Vector3(sd * wc, c.y, c.x); var A2 := A + Vector3.DOWN * d; var B2 := B + Vector3.DOWN * d; _bars(b, A, B, 0.9, C); _bars(b, A2, B2, 0.9, C); _bars(b, A2, B if i % 2 else B2 + Vector3.UP * d, 0.4, C.darkened(0.08)); _bars(b, A, A2, 0.45, C)
			if sd > 0: _bars(b, A, Vector3(-wc, B.y, B.z), 0.35, C.darkened(0.12)); _bars(b, A2, Vector3(-wa, A2.y, A2.z), 0.4, C.darkened(0.1))
			if i % 2 == 0 and a.y < -11.0: _bars(b, A, Vector3(sd * 3.4, -2.6, a.x), 0.75, C)
	for i in range(0, N + 1, 2):
		var a: Vector2 = f.call(i); for k in 8: if -14.0 * (k + 1) > a.y + 3.0: _bars(b, Vector3(-3.9, -14.0 * (k + 1), a.x), Vector3(3.9, -14.0 * (k + 1), a.x), 0.3, C.darkened(0.1))
	for z in [z0 - 44.0, z1 + 44.0]: for x in [-3.0, 3.0]: b.box("concrete", Vector3(x, (-3.0 + h(0, z) - 4) / 2, z), Vector3(2.2, absf(h(0, z) - 1.0), 2.6), Color(0.70, 0.68, 0.63), "fblr")
	for z in [z0, z1]: b.box("concrete", Vector3(0, low - 7, z), Vector3(26, 16, 15), Color(0.68, 0.66, 0.61), "fblrt")
	_deck(b, z0 - 70.0, z1 + 70.0, C); _put(b.commit(), Vector3.ZERO, 0.0, true)
func _deck(b: MeshBuilder, a: float, e: float, c: Color) -> void:
	b.box("concrete", Vector3(0, -0.62, (a + e) / 2), Vector3(8.2, 0.55, e - a), Color(0.68, 0.66, 0.61), "fblrt"); for x in [-3.3, 3.3]: b.box("paint", Vector3(x, -1.75, (a + e) / 2), Vector3(0.5, 1.9, e - a), c, "fblrd")
	for x in [-4.0, 4.0]: for y in [0.25, 0.7]: b.box("paint", Vector3(x, y, (a + e) / 2), Vector3(0.06, 0.06, e - a), c.lightened(0.15), "lrtd")
	for i in int((e - a) / 4.0): for x in [-4.0, 4.0]: b.box("paint", Vector3(x, 0.15, a + i * 4.0), Vector3(0.07, 1.1, 0.07), c.lightened(0.15), "fblr")
func _sea_bridge() -> void:
	var b := MeshBuilder.new(); var C := Color(0.66, 0.68, 0.70); _deck(b, SEA[0] - 18, SEA[1] + 18, C); var T := Color(0.80, 0.33, 0.10)
	for e in [-38.0, 38.0]:
		var z: float = LIFT + e
		for x in [-5.6, 5.6]: for dz in [-2.4, 2.4]: _bars(b, Vector3(x, WATER - 4, z + dz), Vector3(x * 0.92, 33, z + dz), 0.7, T)
		for y in [9.0, 15.0, 21.0, 27.0, 33.0]: for dz in [-2.4, 2.4]: _bars(b, Vector3(-5.3, y, z + dz), Vector3(5.3, y, z + dz), 0.4, T); _bars(b, Vector3(-5.3, y, z + dz), Vector3(5.3, minf(y + 6, 33), z + dz), 0.25, T)
		for y in range(-3, 33, 6): for x in [-5.4, 5.4]: _bars(b, Vector3(x, y, z - 2.4), Vector3(x, minf(y + 6, 33), z + 2.4), 0.25, T)
		b.box("paint", Vector3(0, 34.2, z), Vector3(13, 2.2, 7), T.darkened(0.15), "fblrtd"); b.box("concrete", Vector3(0, WATER - 1, z), Vector3(16, 6, 10), Color(0.66, 0.64, 0.60), "fblrt")
	for x in [-4.6, 4.6]:      # the piece that goes up
		for i in 12: var z := LIFT - 34.5 + i * 5.75; _bars(b, Vector3(x, -0.6, z), Vector3(x, 7.4, z), 0.32, C); _bars(b, Vector3(x, -0.6 if i % 2 else 7.4, z), Vector3(x, 7.4 if i % 2 else -0.6, z + 5.75), 0.26, C)
		_bars(b, Vector3(x, 7.4, LIFT - 34.5), Vector3(x, 7.4, LIFT + 34.5), 0.5, C)
	for i in 13: var z := LIFT - 34.5 + i * 5.75; _bars(b, Vector3(-4.6, 7.4, z), Vector3(4.6, 7.4, z), 0.28, C)
	_put(b.commit(), Vector3.ZERO, 0.0, true); var P := []; for i in 48: var z: float = SEA[0] + 4.0 + i * 15.0; if absf(z - LIFT) > 44: P.append([Transform3D(Basis(), Vector3(0, 0, z)), Color.WHITE])
	var p := MeshBuilder.new(); p.box("concrete", Vector3(0, -3.2, 0), Vector3(7.6, 1.1, 2.0), Color(0.70, 0.68, 0.63), "fblrtd"); for x in [-2.6, 2.6]: p.lathe("concrete", Vector3(x, 0, 0), [Vector2(0.95, -34), Vector2(0.95, -3.6)], 12, Color(0.66, 0.64, 0.59)); p.lathe("concrete", Vector3(x, 0, 0), [Vector2(1.0, WATER - 1.5), Vector2(1.0, WATER + 1.2)], 12, Color(0.30, 0.31, 0.26))
	_many(p.commit(), P); _put(ShoreWalk.ship_mesh(), Vector3(-430, WATER - 0.4, 2990), 0.35)
	var r := RandomNumberGenerator.new(); r.seed = 5; for i in 9: _put(_boat(i), Vector3(-r.randf_range(26, 190) if i % 3 else r.randf_range(30, 160), WATER - 0.1, r.randf_range(SEA[0] + 90, SEA[1] - 90)), r.randf() * TAU)
func _boat(i: int) -> Mesh:
	var b := MeshBuilder.new(); var c: Color = [Color(0.10, 0.36, 0.62), Color(0.72, 0.16, 0.12), Color(0.10, 0.48, 0.34), Color(0.88, 0.62, 0.12)][i % 4]; var S := [[-3.6, 0.75, 0.95], [-1.5, 1.0, 0.8], [1.2, 1.0, 0.85], [3.2, 0.6, 1.15], [4.4, 0.04, 1.7]]
	for k in S.size() - 1:
		var p: Array = S[k]; var q: Array = S[k + 1]
		for sd in [-1.0, 1.0]:
			var V := [Vector3(sd * p[1] * 0.6, -0.3, p[0]), Vector3(sd * q[1] * 0.6, -0.3, q[0]), Vector3(sd * q[1], q[2], q[0]), Vector3(sd * p[1], p[2], p[0])]; if sd > 0: V = [V[1], V[0], V[3], V[2]]
			b.quad("paint", V[0], V[1], V[2], V[3], c.lightened(0.2), c); b.quad("paint", V[1], V[0], V[3], V[2], Color(0.45, 0.36, 0.25))
		b.quad("wood", Vector3(-p[1] * 0.7, 0.15, p[0]), Vector3(-q[1] * 0.7, 0.15, q[0]), Vector3(q[1] * 0.7, 0.15, q[0]), Vector3(p[1] * 0.7, 0.15, p[0]), Color(0.5, 0.4, 0.3))
	b.quad("paint", Vector3(-0.75, -0.3, -3.6), Vector3(0.75, -0.3, -3.6), Vector3(0.75, 0.95, -3.6), Vector3(-0.75, 0.95, -3.6), c); b.quad("paint", Vector3(0.75, -0.3, -3.6), Vector3(-0.75, -0.3, -3.6), Vector3(-0.75, 0.95, -3.6), Vector3(0.75, 0.95, -3.6), c)
	if i % 2 == 0:
		var t := Vector3(0.06, 4.7, 0.3); var p := Vector3(0.06, 1.0, 0.4); var q := Vector3(0.9, 1.1, -3.0); b.box("wood", Vector3(0, 2.4, 0.4), Vector3(0.1, 4.8, 0.1), Color(0.45, 0.35, 0.25), "fblrt"); b.quad("cloth", p, q, t, t, Color(0.90, 0.86, 0.74)); b.quad("cloth", q, p, t, t, Color(0.90, 0.86, 0.74))
	return b.commit()
# --- villages and trees ----------------------------------------------------------------------------------------------
func _village() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 11; var b := MeshBuilder.new(); var w := MeshBuilder.new(); var homes: Array = []
	for i in 30:
		var z := r.randf_range(40, 900); var x := r.randf_range(26, 70) * (1.0 if i % 3 == 0 else -1.0)
		if i < 12: x = -r.randf_range(30, 66); z = 380.0 + i * 15.0 + r.randf() * 5.0
		if homes.any(func(q): return q.distance_to(Vector2(x, z)) < 15.0) or absf(z - 620) < 14: continue
		homes.append(Vector2(x, z)); _house(b, Vector3(x, -1.5, z), r)
	for sd: float in [-1.0, 1.0]:
		for iz in 29:
			for ix in 9: _field(b, w, homes, sd, 10.0 + iz * 30.0, 11.0 + ix * 22.0, r)
	# the temple of the village
	var t := Transform3D(Basis(), Vector3(-92, -1.5, 548)); b.xf = t; b.box("sandstone", Vector3(0, 0.5, 0), Vector3(22, 1.0, 26), Color(0.80, 0.72, 0.60)); b.box("sandstone", Vector3(0, 3.0, 3), Vector3(13, 4.4, 15), Color(0.86, 0.79, 0.68)); var y := 1.0; var tw := 8.0
	b.xf = t * Transform3D(Basis(), Vector3(0, 0, -9)); for k in 6: b.taper("templecarve", y, y + 3.0, tw, tw * 0.72, tw * 0.88, tw * 0.62, [Color(0.86, 0.66, 0.42), Color(0.62, 0.74, 0.74), Color(0.88, 0.72, 0.56)][k % 3]); y += 3.0; tw *= 0.86
	for k in 5: b.lathe("gold", Vector3(-1.4 + k * 0.7, y, 0), [Vector2(0.05, 0), Vector2(0.22, 0.25), Vector2(0.06, 0.55), Vector2(0, 0.9)], 8, Color.WHITE)
	# the road that waits at the gate
	b.xf = Transform3D(); b.quad("asphalt", Vector3(-150, -1.30, 624), Vector3(-4, -0.75, 624), Vector3(-4, -0.75, 616), Vector3(-150, -1.30, 616), Color(0.45, 0.44, 0.43)); b.quad("asphalt", Vector3(4, -0.75, 624), Vector3(150, -1.30, 624), Vector3(150, -1.30, 616), Vector3(4, -0.75, 616), Color(0.45, 0.44, 0.43)); b.quad("asphalt", Vector3(-4, -0.14, 624), Vector3(4, -0.14, 624), Vector3(4, -0.14, 616), Vector3(-4, -0.14, 616), Color(0.45, 0.44, 0.43))
	for sd in [-1.0, 1.0]:
		b.box("concrete", Vector3(sd * 5.6, -0.3, 615), Vector3(0.4, 1.8, 0.4), Color(0.9, 0.9, 0.88)); for k in 9: b.box("signpaint", Vector3(sd * 5.6, 0.35, 615.6 + k * 1.05), Vector3(0.09, 0.14, 1.05), Color(0.85, 0.10, 0.06) if k % 2 else Color(0.95, 0.95, 0.92), "fblrtd")
		b.box("plaster", Vector3(sd * 9.0, 0.3, 612), Vector3(2.6, 3.0, 2.6), Color(0.93, 0.80, 0.42))
	_put(b.commit(), Vector3.ZERO, 0.0, true); var pond := _put(w.commit()); pond.material_override = Mats.shader(SHINE, {"noise": Mats.tex("noise.png"), "deep": Color(0.20, 0.26, 0.20), "thin": Color(0.45, 0.52, 0.50), "flow": 0.0})
	for q in [["auto", -8.4, 622.0], ["scooter", -7.4, 618.2], ["car", -13.0, 622.2], ["scooter", 7.6, 618.0], ["auto", 9.0, 622.0]]: _put(Props.mesh(q[0]), Vector3(q[1], lerpf(-0.75, -1.3, (absf(q[1]) - 4) / 146.0) + 0.02, q[2]), -PI / 2 * signf(q[1]))
	for q in [[-6.6, 616.6, "man_shirt"], [-6.9, 619.9, "woman_kurta"], [-7.2, 625.6, "man_shirt"], [6.7, 620.0, "man_shirt"], [-6.2, 430.0, "woman_kurta"], [-6.5, 432.0, "man_shirt"]]:
		var g := CharacterRig.make(q[2], {"top": Color.from_hsv(r.randf(), 0.55, 0.7), "bottom": Color(0.2, 0.2, 0.25)}); g.position = Vector3(q[0], -0.9 if absf(q[1] - 620) < 5 else -1.0, q[1]); g.rotation.y = PI / 2 if q[0] < 0 else -PI / 2; add_child(g); _wavers.append(g)
func _field(b: MeshBuilder, w: MeshBuilder, homes: Array, sd: float, z: float, x: float, r: RandomNumberGenerator) -> void:
	var c := r.randf(); var dz := 30.0; var dx := 22.0; var mid := Vector2(sd * (x + dx / 2), z + dz / 2); var pick := r.randi() % 5
	if homes.any(func(q): return absf(q.x - mid.x) < 17 and absf(q.y - mid.y) < 20) or absf(mid.y - 620) < 20 or Vector2(mid.x + 92, mid.y - 545).length() < 30: return
	var x0 := minf(sd * x, sd * (x + dx - 1.0)); var x1 := maxf(sd * x, sd * (x + dx - 1.0)); var y := -1.34; var z1 := z + dz - 1.0
	if c < 0.22: w.quad("paint", Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z), Vector3(x0, y, z), Color(0.5, 0.6, 0.6)); return
	var g: Color = [Color(0.36, 0.56, 0.12), Color(0.46, 0.62, 0.16), Color(0.58, 0.60, 0.18), Color(0.30, 0.50, 0.14), Color(0.42, 0.33, 0.20)][pick]; b.quad("ground", Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z), Vector3(x0, y, z), g)
	if x < 60: for q in 7: b.box("ground", Vector3(x0 + 1.6 + q * 3.0, y + 0.14, (z + z1) / 2), Vector3(1.3, 0.28, dz - 3.0), g.lightened(0.10), "fblrt", true)
func _house(b: MeshBuilder, p: Vector3, r: RandomNumberGenerator) -> void:
	var w := r.randf_range(6.0, 8.5); var d := r.randf_range(8.0, 11.0); var H := r.randf_range(2.9, 3.4); var c: Color = [Color(0.94, 0.91, 0.84), Color(0.82, 0.88, 0.76), Color(0.96, 0.82, 0.60), Color(0.74, 0.84, 0.88), Color(0.92, 0.74, 0.70)][r.randi() % 5]; var k := b.xf; b.xf = Transform3D(Basis(Vector3.UP, (r.randi() % 4) * PI / 2 + r.randf_range(-0.12, 0.12)), p)
	b.box("plaster", Vector3(0, H / 2, 0), Vector3(w, H, d), c, "fblr", true); var R := Color(0.72, 0.34, 0.22).lerp(Color(0.60, 0.30, 0.22), r.randf()); var e := w / 2 + 0.8; var t := H + w * 0.34; var l := d / 2 + 0.6; var lo := H - 0.28
	b.quad("rooftile", Vector3(e, lo, l), Vector3(e, lo, -l), Vector3(0, t, -l), Vector3(0, t, l), R); b.quad("rooftile", Vector3(-e, lo, -l), Vector3(-e, lo, l), Vector3(0, t, l), Vector3(0, t, -l), R); b.quad("wood", Vector3(e, lo, -l), Vector3(e, lo, l), Vector3(0, t, l), Vector3(0, t, -l), Color(0.35, 0.26, 0.18)); b.quad("wood", Vector3(-e, lo, l), Vector3(-e, lo, -l), Vector3(0, t, -l), Vector3(0, t, l), Color(0.35, 0.26, 0.18))
	for s in [-1.0, 1.0]: b.quad("plaster", Vector3(-s * w / 2, H, s * d / 2), Vector3(s * w / 2, H, s * d / 2), Vector3(0, t - 0.2, s * d / 2), Vector3(0, t - 0.2, s * d / 2), c)
	for f in [["r", w / 2 + 0.02], ["l", -w / 2 - 0.02]]: for z in [-d * 0.28, d * 0.28]: b.box("wood", Vector3(f[1], 1.6, z), Vector3(0.05, 1.1, 1.0), Color(0.16, 0.34, 0.30), f[0])
	for f in [["f", d / 2 + 0.02], ["b", -d / 2 - 0.02]]: b.box("wood", Vector3(0, 1.05, f[1]), Vector3(1.1, 2.1, 0.05), Color(0.34, 0.20, 0.12), f[0]); for x in [-w * 0.3, w * 0.3]: b.box("wood", Vector3(x, 1.6, f[1]), Vector3(1.0, 1.1, 0.05), Color(0.16, 0.34, 0.30), f[0])
	b.xf = k
## Far trees are crossed photographs; here they must not hide themselves where a street of the town is loaded.
static func _far(n: String) -> Mesh:
	var m: Mesh = Props.mesh(n).duplicate(); for i in m.get_surface_count():
		var q := m.surface_get_material(i); if q is ShaderMaterial: var c: ShaderMaterial = q.duplicate(); c.set_shader_parameter("is_far", false); m.surface_set_material(i, c)
	return m
func _trees() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 23; var far := {}; var near := {}
	for i in 9000:
		var z := r.randf_range(-60, LONG + 150) if i < 5200 else r.randf_range(3390, LONG + 150); var u := r.randf(); var x := lerpf(8.5, 420.0, u * u) * (1.0 if r.randf() < 0.45 else -1.0); var ax := absf(x); var y := h(x, z); var wood := z > 3390
		if z > 2480 and z < 3330 and y < 0.5 or y < -115.0 or absf(z - 620) < 9 or _ridge(z) >= 0.0 and ax < 12: continue
		if z < 930 and ax < 215 and not (ax < 11 and r.randf() < 0.25) and r.randf() < 0.93: continue
		var steep := absf(h(x + 3, z) - h(x - 3, z)) / 6.0; if steep > 1.5 or ARCH[0] - 40 < z and z < ARCH[1] + 40 and ax < 14: continue
		var kind: String = "palm" if z < 960 and r.randf() < 0.75 or z > 2450 and z < 3380 else ("rain" if r.randf() < 0.07 else ("oak" if z < 2480 and y > 40 and r.randf() < 0.5 else "neem")); var k := r.randf_range(0.75, 1.35) * (1.25 if wood else 1.0); var g := r.randf_range(0.72, 1.05); var c := Color(g, g * r.randf_range(0.95, 1.06), g * 0.92)
		var T := Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * k), Vector3(x, y - 0.15, z)); var cell := int(z / 420.0); var close := ax < 34.0
		if close: _add(near, [kind, cell], [T, c])
		_add(far, ["far_" + kind, cell, close], [T, c * 1.5 if kind != "palm" else c])
	for k in far: _many(_far_mesh(k[0]), far[k], 60.0 if k[2] else 0.0, 1900.0)
	for k in near: _near_trees(k[0], near[k])
	_banyan(Vector3(-30, h(-30, 3560) - 0.2, 3560)); _banyan(Vector3(24, h(24, 3745) - 0.2, 3745))
	var bush := []
	for i in 1500:
		var z := r.randf_range(0, LONG); var x := r.randf_range(5.5, 26) * (1.0 if r.randf() < 0.4 else -1.0)
		if z > 2480 and z < 3330 or _ridge(z) >= 0 or ARCH[0] - 60 < z and z < ARCH[1] + 60 or absf(z - 620) < 8 or z < 920 and absf(x) > 10: continue
		bush.append([Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.7, 1.7)), Vector3(x, h(x, z) - 0.05, z)), Color(0.8, 0.9, 0.7)])
	var by := {}; for q in bush: _add(by, int(q[0].origin.z / 300.0), q)
	for k in by: _bushes(by[k])
## One by one, so that only the trees beside the window are drawn in full.
func _near_trees(kind: String, L: Array) -> void:
	for q in L: var m := MeshInstance3D.new(); m.mesh = Props.mesh(kind); m.transform = q[0]; m.visibility_range_end = 62.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
func _bushes(L: Array) -> void:
	for i in range(0, L.size(), 12): _many(Props.mesh("shrub_a"), L.slice(i, i + 12), 0.0, 0.0)
var _fm := {}
func _far_mesh(n: String) -> Mesh:
	if not _fm.has(n): _fm[n] = _far(n)
	return _fm[n]
static func _add(d: Dictionary, k: Variant, v: Variant) -> void:
	if not d.has(k): d[k] = []
	d[k].append(v)
func _banyan(p: Vector3) -> void:
	var b := MeshBuilder.new(); var r := RandomNumberGenerator.new(); r.seed = int(p.z); var C := Color(0.62, 0.55, 0.47); b.lathe("treebark", Vector3.ZERO, [Vector2(3.0, -0.5), Vector2(1.9, 1.2), Vector2(1.5, 4.0), Vector2(1.7, 6.5)], 12, C)
	for i in 9: var a := i * TAU / 9 + r.randf() * 0.4; var e := Vector3(cos(a) * 9.5, r.randf_range(7.5, 9.0), sin(a) * 9.5); ShoreNets.bar(b, "treebark", Vector3(cos(a), 4.6, sin(a)), e, 0.55, C, 0.22); for k in 5: var q := Vector3(cos(a), 4.6, sin(a)).lerp(e, r.randf_range(0.35, 1.0)); ShoreNets.bar(b, "treebark", q, Vector3(q.x + r.randf_range(-0.4, 0.4), -0.3, q.z + r.randf_range(-0.4, 0.4)), 0.05 + 0.13 * r.randf(), C, 0.16)
	_put(b.commit(), p); for i in 9: var a := i * TAU / 9; var m := _put(Props.mesh("rain"), p + Vector3(cos(a) * 7.0, 3.6 + (i % 2) * 1.2, sin(a) * 7.0), a); m.scale = Vector3(1.5, 1.25, 1.5); m.visibility_range_end = 700
	var top := _put(Props.mesh("rain"), p + Vector3(0, 5.0, 0)); top.scale = Vector3(1.9, 1.5, 1.9)
func _falls() -> void:      # white water on the far side of the valley, and one that comes close
	for q in [[-262.0, 1090.0, 120.0, 9.0], [-300.0, 1400.0, 150.0, 12.0], [-240.0, 1800.0, 100.0, 8.0], [17.0, 1430.0, 22.0, 3.0]]:
		var b := MeshBuilder.new(); var x: float = q[0]; var z: float = q[1]; var n := 9; var sg := 1.0 if x < 0 else -1.0; var pts := []
		for i in n + 1: var xx: float = x - sg * (q[2] * 0.9) * (1.0 - float(i) / n); pts.append(Vector3(xx + sg * 1.6, h(xx, z) + 1.0, z))
		for i in n: var w0: float = q[3] * (0.55 + 0.45 * i / n); var w1: float = q[3] * (0.55 + 0.45 * (i + 1) / n); var a: Vector3 = pts[i + 1]; var c: Vector3 = pts[i]; var V := [a + Vector3(0, 0, -w1 * sg), a + Vector3(0, 0, w1 * sg), c + Vector3(0, 0, w0 * sg), c + Vector3(0, 0, -w0 * sg)]; b.quad("cloth", V[1], V[0], V[3], V[2], Color(0.5, 0.5, 0.5), Color(0, 0, 0, 0), Rect2(0, float(i) / n, 1, 1.0 / n))
		var m := _put(b.commit()); m.material_override = Mats.shader(WHITE, {"noise": Mats.tex("noise.png"), "tall": float(q[2]) / 9.0})
const WHITE := "shader_type spatial; render_mode cull_disabled, blend_mix, diffuse_burley; uniform sampler2D noise : filter_linear_mipmap, repeat_enable; uniform float tall=8.0; void fragment(){ float a=texture(noise,vec2(UV.x*0.9,UV.y*tall*0.10-TIME*0.16)).r; float b=texture(noise,vec2(UV.x*2.3+0.3,UV.y*tall*0.22-TIME*0.27)).g; float e=smoothstep(0.0,0.28,UV.x)*smoothstep(1.0,0.72,UV.x); float k=clamp((a+b-0.55)*1.6,0.0,1.0); ALBEDO=mix(vec3(0.62,0.72,0.76),vec3(0.97),k); ROUGHNESS=0.6; ALPHA=e*mix(0.55,0.97,k); }"
# --- the train -------------------------------------------------------------------------------------------------------
const PROF := [Vector2(1.38, 0.62), Vector2(1.56, 1.05), Vector2(1.60, 1.75), Vector2(1.60, 2.95), Vector2(1.52, 3.42), Vector2(1.18, 3.82), Vector2(0.62, 4.02), Vector2(0.0, 4.08)]
const ORANGE := Color(0.90, 0.36, 0.06)
const CREAM := Color(0.86, 0.83, 0.76)
static func body(nose: bool) -> Mesh:
	var b := MeshBuilder.new(); var L := 21.4; var Z := []; var z1 := L / 2; var R := []
	if nose: for i in 15: Z.append([z1 - 6.2 + 6.2 * i / 14.0, i / 14.0])
	Z.push_front([-z1, 0.0])
	for q in Z:
		var t: float = q[1]; var w := sqrt(maxf(0.0, 1.0 - pow(t, 2.6) * 0.82)); var row := []; for p: Vector2 in PROF: var y := 0.62 + (p.y - 0.62) * (1.0 - 0.60 * pow(t, 1.7)); row.append(Vector3(p.x * w, y, q[0]))
		for i in range(PROF.size() - 2, -1, -1): row.append(Vector3(-row[i].x, row[i].y, q[0]))
		R.append(row)
	if not nose: R.append(_other(R[0], z1))
	var n: int = R[0].size()
	for j in R.size() - 1:
		for i in n - 1:
			var lvl := mini(i, n - 2 - i); var t: float = Z[mini(j, Z.size() - 1)][1]; var c := CREAM if lvl in [1, 2] else ORANGE; var mt := "gloss"; if lvl == 0: c = Color(0.24, 0.23, 0.23)
			if nose and j > 0:
				if lvl >= 4 and t > 0.20 and t < 0.66: mt = "carglass"; c = Color.WHITE
				elif lvl == 3 and t > 0.12 and t < 0.5: c = Color(0.10, 0.10, 0.11)
				elif t >= 0.66: c = ORANGE if lvl < 3 or t > 0.80 else CREAM
			var a: Vector3 = R[j][i]; var d: Vector3 = R[j][i + 1]; var e: Vector3 = R[j + 1][i + 1]; var f: Vector3 = R[j + 1][i]; b.quad(mt, a, d, e, f, c); var s := b.surf(mt); var k := s.n.size()
			for q in [[0, j, i], [1, j, i + 1], [2, j + 1, i + 1], [3, j + 1, i]]: s.n[k - 4 + q[0]] = _nrm(R, q[1], q[2])
	for e in ([-1.0] if nose else [-1.0, 1.0]):      # the flat ends
		var row: Array = R[0] if e < 0 else R[-1]
		for i in n - 1:
			var V := [Vector3(0, 1.8, row[0].z), row[i], row[i + 1], row[i + 1]]; if e < 0: V = [V[0], V[2], V[1], V[1]]
			b.quad("gloss", V[0], V[1], V[2], V[3], CREAM.darkened(0.3))
		b.box("paint", Vector3(0, 2.1, e * (z1 + 0.28)), Vector3(1.9, 2.6, 0.56), Color(0.10, 0.10, 0.10), "lrt")
	for sd: float in [-1.0, 1.0]:
		var f := "r" if sd > 0 else "l"; var Xs := sd * 1.612; var z0 := -z1 + 2.6; var zz := z1 - 2.6 if not nose else z1 - 9.0
		b.box("gloss", Vector3(Xs, 2.35, (z0 + zz) / 2), Vector3(0.02, 1.16, zz - z0 + 0.6), Color(0.09, 0.09, 0.10), f); var k := int((zz - z0) / 2.2); for i in k: var z := z0 + (i + 0.5) * (zz - z0) / k; b.box("trainwin", Vector3(Xs + sd * 0.012, 2.35, z), Vector3(0.02, 0.96, 1.9), Color.WHITE, f)
		for z in [-z1 + 1.1, (z1 - 1.1 if not nose else z1 - 7.4)]: b.box("gloss", Vector3(Xs, 2.05, z), Vector3(0.03, 2.1, 1.0), Color(0.34, 0.34, 0.35), f); b.box("trainwin", Vector3(Xs + sd * 0.015, 2.45, z), Vector3(0.02, 0.9, 0.45), Color.WHITE, f)
		b.box("gloss", Vector3(sd * 1.606, 1.42, 0), Vector3(0.02, 0.13, L - (7.0 if nose else 0.2)), ORANGE, f)
		if nose: b.box("lampw", Vector3(sd * 0.72, 1.48, z1 - 0.16), Vector3(0.34, 0.15, 0.4), Color.WHITE, "fblrt"); b.box("lampr", Vector3(sd * 0.74, 1.30, z1 - 0.12), Vector3(0.28, 0.06, 0.36), Color.WHITE, "fblrt")
	if nose: b.box("paint", Vector3(0, 0.42, z1 - 0.9), Vector3(2.3, 0.34, 1.7), Color(0.32, 0.32, 0.33), "fblrtd")
	b.box("paint", Vector3(0, 0.72, 0 if not nose else -1.5), Vector3(2.5, 0.5, L * 0.42), Color(0.20, 0.20, 0.21), "fblrd"); b.box("paint", Vector3(0, 4.16, 2.0), Vector3(1.5, 0.22, 4.2), Color(0.72, 0.70, 0.66), "fblrt")
	for z in [-z1 + 3.4, z1 - (3.4 if not nose else 4.6)]:
		b.box("paint", Vector3(0, 0.52, z), Vector3(2.3, 0.40, 3.4), Color(0.17, 0.17, 0.18), "fblrtd"); for dz in [-1.2, 1.2]: for x in [-0.84, 0.84]: b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x, 0.46, z + dz)); b.lathe("rail", Vector3.ZERO, [Vector2(0.0, -0.07), Vector2(0.46, -0.07), Vector2(0.46, 0.07), Vector2(0.0, 0.07)], 16, Color(0.36, 0.35, 0.35))
		b.xf = Transform3D()
	return b.commit()
static func _other(row: Array, z: float) -> Array:
	var o := []; for p: Vector3 in row: o.append(Vector3(p.x, p.y, z))
	return o
static func _nrm(R: Array, j: int, i: int) -> Vector3:
	var n: int = R[0].size(); var u: Vector3 = R[j][mini(i + 1, n - 1)] - R[j][maxi(i - 1, 0)]; var v: Vector3 = R[mini(j + 1, R.size() - 1)][i] - R[maxi(j - 1, 0)][i]; var q := u.cross(v); return q.normalized() if q.length() > 0.0001 else Vector3.BACK
func _make_train() -> void:
	add_child(_train); var A := body(true); var B := body(false)
	for i in 8:
		var n := Node3D.new(); n.position.z = -11.0 - i * 22.0; var m := MeshInstance3D.new(); m.mesh = A if i in [0, 7] else B; if i == 7: m.rotation.y = PI
		n.add_child(m); _train.add_child(n); _cars.append(n)
		if i > 0 and i < 7: for sd in [-1, 1]: var l := Label3D.new(); l.text = "ऑरेंज एक्सप्रेस    ORANGE EXPRESS"; l.font = Style.font(false, 800); l.font_size = 64; l.outline_size = 0; l.pixel_size = 0.004; l.modulate = Color(0.35, 0.12, 0.03); l.shaded = true; l.double_sided = false; l.position = Vector3(sd * 1.60, 3.12, 0); l.rotation.y = sd * PI / 2; l.visibility_range_end = 70; n.add_child(l)
		if i == 2: _shell = m
	_room = Node3D.new(); _cars[2].add_child(_room); var b := MeshBuilder.new(); var W := Color(0.88, 0.86, 0.82); var L := 21.0; var P := 2.2
	b.box("tile", Vector3(0, 1.12, 0), Vector3(3.1, 0.06, L), Color(0.42, 0.42, 0.45), "t"); b.box("flat", Vector3(0, 3.62, 0), Vector3(3.1, 0.06, L), Color(0.93, 0.92, 0.88), "d"); b.box("room_light", Vector3(0, 3.58, 0), Vector3(0.34, 0.03, L - 1.0), Color(0.80, 0.78, 0.72), "d")
	for sd: float in [-1.0, 1.0]:
		var f := "l" if sd > 0 else "r"; var x := sd * 1.50; b.box("flat", Vector3(x, 1.46, 0), Vector3(0.10, 0.68, L), W, f + "t"); b.box("flat", Vector3(x, 3.22, 0), Vector3(0.10, 0.80, L), W, f + "d"); b.box("gloss", Vector3(sd * 1.44, 1.80, 0), Vector3(0.14, 0.04, L), ORANGE, f + "tdlr")
		for i in 11: b.box("flat", Vector3(x, 2.32, -L / 2 + i * P - 0.5), Vector3(0.10, 1.06, 0.30), W, "fb" + f)
		b.box("metal", Vector3(sd * 1.20, 3.02, 0), Vector3(0.50, 0.03, L - 1.4), Color(0.72, 0.73, 0.74), "fblrtd"); for i in 14: if (i * 5 + int(sd)) % 3: b.box("cloth", Vector3(sd * 1.20, 3.16, -9.0 + i * 1.4), Vector3(0.38, 0.25, 0.62), [Color(0.55, 0.14, 0.12), Color(0.12, 0.22, 0.40), Color(0.22, 0.30, 0.18), Color(0.35, 0.28, 0.20)][i % 4], "fblrtd")
	for e in [-1.0, 1.0]: b.box("flat", Vector3(0, 2.35, e * L / 2), Vector3(3.1, 2.5, 0.05), W.darkened(0.1), "b" if e > 0 else "f"); b.box("gloss", Vector3(0, 2.15, e * (L / 2 - 0.04)), Vector3(0.9, 2.0, 0.05), Color(0.30, 0.31, 0.33), "b" if e > 0 else "f")
	var st := MeshBuilder.new(); var S := Color(0.14, 0.24, 0.42); st.box("fabric", Vector3(0, 0.44, 0.02), Vector3(0.47, 0.13, 0.48), S, "fblrtd"); st.xf = Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 0.50, -0.24)); st.box("fabric", Vector3(0, 0.36, 0), Vector3(0.47, 0.74, 0.11), S, "fblrtd"); st.box("linen", Vector3(0, 0.62, 0.062), Vector3(0.38, 0.24, 0.02), Color(0.92, 0.90, 0.86), "fblrt"); st.xf = Transform3D()
	for x in [-0.255, 0.255]: st.box("gloss", Vector3(x, 0.60, 0.02), Vector3(0.05, 0.05, 0.42), Color(0.14, 0.14, 0.15), "fblrtd")
	st.box("metal", Vector3(0, 0.2, 0), Vector3(0.34, 0.40, 0.08), Color(0.35, 0.35, 0.36), "fblr"); var Q := []; var rows := []; for i in 18: var z := -9.3 + i * 1.1; rows.append(z); for x in [-1.16, -0.64, 0.64, 1.16]: Q.append([Transform3D(Basis(), Vector3(x, 1.15, z)), Color.WHITE])
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = st.commit(); mm.instance_count = Q.size(); for i in Q.size(): mm.set_instance_transform(i, Q[i][0])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; _room.add_child(mi); var w := MeshInstance3D.new(); w.mesh = b.commit(); _room.add_child(w)
	var r := RandomNumberGenerator.new(); r.seed = 3; for q in [[-0.64, 11, 0], [0.64, 11, 1], [1.16, 11, 0], [-1.16, 12, 1], [0.64, 13, 0], [1.16, 7, 1], [-0.64, 7, 0]]:
		var g := CharacterRig.make("woman_kurta" if q[2] else "man_shirt", {"top": Color.from_hsv(r.randf(), 0.5, 0.65), "bottom": Color(0.22, 0.20, 0.24)}); g.sit = 1.0; g.act = ["read", "scroll", "talk", "", "scroll", "look", ""][_wavers.size() % 7]; g.position = Vector3(q[0], 0.80, rows[q[1]] + 0.04); g.set_meta("loose", false); _room.add_child(g); _wavers.append(g)
	_light.light_energy = 0.55; _light.omni_range = 7.0; _light.light_color = Color(1, 0.94, 0.84); _light.position = Vector3(0, 3.3, 2.0); _room.add_child(_light)
# --- the ride --------------------------------------------------------------------------------------------------------
func build() -> void:
	if _built: return
	_built = true; var T := Time.get_ticks_msec(); var ms := []; _land(); ms.append(Time.get_ticks_msec() - T); _line(); _tunnel(TUN[0][0], TUN[0][1]); _tunnel(TUN[1][0], TUN[1][1]); ms.append(Time.get_ticks_msec() - T)
	_arch(); _sea_bridge(); _water(Vector3(0, WATER, (SEA[0] + SEA[1]) / 2), Vector2(9000, SEA[1] - SEA[0] + 20), Color(0.02, 0.17, 0.24), Color(0.10, 0.38, 0.42), 0.0); _water(Vector3(0, -127.5, (ARCH[0] + ARCH[1]) / 2), Vector2(1900, 300), Color(0.03, 0.20, 0.17), Color(0.16, 0.42, 0.36), 1.0)
	ms.append(Time.get_ticks_msec() - T); _village(); ms.append(Time.get_ticks_msec() - T); _trees(); ms.append(Time.get_ticks_msec() - T); _falls(); _make_train(); ms.append(Time.get_ticks_msec() - T); took = ms
func begin() -> void:
	build(); on = true; visible = true; s = 170.0; speed = 6.0; view = "seat"; auto = true; seen = {"seat": true}; _said = 0; _look = Vector2.ZERO; _hour = GameState.hour; _cut = true; if GameState.hour < 7.5 or GameState.hour > 16.5: GameState.hour = 9.0
	DayNight.indoors = false; main.sky.update(); if _lens.get_parent() == null: add_child(_lens); _lens.near = 0.06; _lens.far = 6000.0
	_hud(0.0); _still.global_position = main.life.out_at; main.world.focus = _still; main.cam.active = false; _lens.current = true; _place(0.0)
func end() -> void:
	if not on: return
	on = false; _hud(1.0); main.player.rig.visible = true; GameState.hour = _hour; _lens.current = false; main.world.focus = main.player; main.cam.active = true; main.cam.cam.current = true; for c in get_children(): if c != _still: c.queue_free()
	visible = false; _built = false; _cars = []; _wavers = []; _sleeper = null; _fm = {}; _train = Node3D.new(); _lens = Camera3D.new(); _light = OmniLight3D.new()
func _hud(a: float) -> void: for c in main.hud.root.get_children(): if not c in [main.hud._side, main.hud._prompt, main.hud._banner, main.hud._card] and c is CanvasItem: c.modulate.a = a
## The place where you sit, in the world.
func seat() -> Transform3D: return _train.global_transform * Transform3D(Basis(), Vector3(0, 0, -55.0) + SEAT)
func inside() -> bool: return _ridge(s - 54.0) >= 0.0 or _ridge(s - 20.0) >= 0.0 or _ridge(s - 90.0) >= 0.0
func step(dt: float) -> bool:      # false when the way is over
	speed = move_toward(speed, 0.0 if s > LONG - 130.0 else TOP, dt * (4.0 if s < 1000 else 9.0)); if s > LONG - 130.0 and speed < 4.0: return false
	s += speed * dt; if _said < SAY.size() and s > SAY[_said][0]: GameState.toast.emit(SAY[_said][1], SAY[_said][2]); seen[SAY[_said][1]] = true; _said += 1
	if GameInput.just("recenter"): auto = false; view = VIEWS[(VIEWS.find(view) + 1) % VIEWS.size()]; _cut = true; _look = Vector2.ZERO; seen[view] = true
	elif auto:
		for q in FILM: if s > q[0] and q[0] > s - speed * dt - 0.01: view = q[1]; _cut = true; _look = Vector2.ZERO; seen[view] = true
	var l := GameInput.look_delta(dt); _look = Vector2(clampf(_look.x - l.x, -1.9, 1.9), clampf(_look.y - l.y, -0.6, 0.5)); _place(dt)
	for g: CharacterRig in _wavers: if g.get_parent() == self: g.visible = absf(g.position.z - s + 60) < 260; g.act = "wave" if g.position.z < s + 70 and g.position.z > s - 190 else ""
	for g: CharacterRig in _wavers: if g.is_visible_in_tree(): g.animate(dt)
	return true
func _place(dt: float) -> void:
	_train.position = Vector3(0, 0.0, s); var v := view; var dark := inside(); var sit := v in ["seat", "window"]; if dark and not sit: v = "seat"; sit = true
	_shell.visible = not sit; _room.visible = sit; main.player.rig.visible = v == "seat"; _lens.fov = 66.0 if sit else 52.0; var P := Vector3.ZERO; var to := Vector3.ZERO; var mid := Vector3(0, 2.4, s - 60.0)
	match v:
		"window": P = Vector3(-1.08, 2.44, s - 55.0 + SEAT.z + 0.12) + Vector3(0, sin(s * 0.52) * 0.006, 0); to = P + Basis(Vector3.UP, -PI / 2 + 0.16 + _look.x) * Vector3(0, -0.05 + _look.y, 1.0) * 10.0
		"seat": var j := Vector3(0, sin(s * 0.52) * 0.006, 0); P = Vector3(0.62, 2.50, s - 55.0 + SEAT.z - 0.55) + j; var d := Basis(Vector3.UP, -PI / 2 + 0.10 + _look.x) * Basis(Vector3.RIGHT, 0.0) * Vector3(0, -0.07 + _look.y, 1.0); to = P + d * 10.0
		"side": var a := -1.05 + _look.x; var q := Vector3(sin(a), 0, cos(a)) * 46.0; P = mid + Vector3(q.x, 13.0 - _look.y * 24.0, q.z + 20.0); to = Vector3(0, 2.0, s - 40.0)
		"above": P = Vector3(-20.0 * cos(_look.x) - 6.0, 52.0, s - 130.0 + sin(_look.x) * 40.0); to = Vector3(0, 0, s - 10.0)
		"front": P = Vector3(-4.6 - _look.x * 2.0, 2.5, s + 21.0); to = Vector3(-0.4, 2.1, s - 30.0)
		"far": var z := 1040.0 if s < 1500 else (2235.0 if s < 2700 else s - 60); P = Vector3(-16.0, 5.0, z) if s < 1500 else Vector3(-205.0, 6.0, z); to = mid.lerp(Vector3(0, -14, z), 0.45 if s > 1500 else 0.0)
	if not sit: P.y = maxf(P.y, h(P.x, P.z) + 2.4)
	if not sit and absf(P.x) < 3.4 and P.z < s + 4: P.y = maxf(P.y, 7.0)
	_at = P if _cut or sit or v == "far" or dt == 0.0 else Vector3(lerpf(_at.x, P.x, 1 - exp(-3 * dt)), lerpf(_at.y, P.y, 1 - exp(-2 * dt)), lerpf(_at.z + speed * dt, P.z, 1 - exp(-4 * dt))); _cut = dark != _was; _was = dark
	_lens.position = _at; _lens.look_at_from_position(global_position + _at, global_position + to, Vector3.UP); _light.light_energy = 1.1 if dark else 0.45
var _was := false
