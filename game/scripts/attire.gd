class_name Attire
## The dresses of young women, cut out of the bodies that are already there: half sari, lehenga, anarkali with churidar, kurti with jeans,
## and the woven wrap skirts of the north-east. Every style is one mesh for all who wear it; only the colours differ.
## A dress travels in the tints as who.o (the style) and who.oc (the colour of the shawl or the woven bands).
const STYLES := {"half": "woman_sari", "lehenga": "woman_sari", "puan": "woman_tee", "mekhela": "woman_sari", "anarkali": "woman_salwar", "kurti": "woman_kurta", "maxi": "woman_tee", "longskirt": "woman_tee", "rara": "woman_tee"}
const SKIRTS := ["half", "lehenga", "puan", "mekhela", "anarkali", "maxi", "longskirt", "rara"]
const NE := ["Assam", "Meghalaya", "Mizoram", "Nagaland", "Manipur", "Tripura", "Arunachal Pradesh", "Sikkim"]
static var _m := {}
static func base(s: String) -> String: return STYLES[s]
## Which patterns lie on which piece.
static func prints(w: Dictionary) -> Dictionary:
	var o := {"bottom": [w.get("a", ""), w.get("ai", 0)], "top": ["", 0]}
	match String(w.o):
		"kurti": o = {"top": [w.a, w.ai], "bottom": ["denim", 0]}
		"anarkali": o = {"top": [w.a, w.ai], "bottom": ["", 0]}
		"puan": o = {"bottom": ["ikat", w.ai], "band": ["zigzag", 0], "top": ["", 0]}
		"mekhela": o = {"bottom": ["temple" if w.ai % 2 else "", w.ai], "drape": [["buti", "paisley", "bloom", "buti"][w.ai], 0]}
		"maxi": o = {"bottom": [w.a, w.ai], "top": [w.a, w.ai]}
		"longskirt": o = {"bottom": [w.a, w.ai], "top": ["", 0]}
		"half": o = {"bottom": [w.a, w.ai], "drape": ["dots" if w.ai == 1 else "", 0]}
	return o
static func mesh(s: String) -> ArrayMesh:
	if _m.has(s): return _m[s]
	var k := base(s); var B := Wardrobe.body(k); var J: PackedVector3Array = B.joints; var o := ArrayMesh.new(); var src: ArrayMesh = B.mesh
	var add := func(n: String, a: Array, own := false) -> void:
		if a.is_empty() or (a[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty(): return
		o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var m: StandardMaterial3D = null; for q in [n, "bottom"]: if m == null and B.at.has(q): m = src.surface_get_material(B.at[q]).duplicate()
		if own: m.albedo_texture = null; m.normal_enabled = false; m.ao_enabled = false; m.ao_texture = null; m.detail_enabled = false; m.emission_enabled = false; m.roughness_texture = null; m.metallic_texture = null; m.roughness = 0.72
		m.resource_name = n; m.cull_mode = BaseMaterial3D.CULL_DISABLED if n in ["bottom", "band", "drape"] and s in SKIRTS else m.cull_mode; o.surface_set_material(o.get_surface_count() - 1, m)
	for n in B.at:
		var a: Array = src.surface_get_arrays(B.at[n])
		match s:
			"half", "lehenga", "mekhela":
				if n == "accent": _long(a, J)
				elif n in ["bottom", "top"]: a = _keep(a, 0.40); if n == "bottom": n = "drape"      # the shawl stays, the wrapped cloth below goes
			"anarkali":
				if n == "top": _bell(a, J)
				elif n == "bottom": _tight(a, J)
			"kurti":
				if n == "accent": continue
				if n == "bottom": var T := Wardrobe.body("woman_tee"); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, Wardrobe.piece("woman_tee", "bottom", J)); o.surface_set_material(o.get_surface_count() - 1, (T.mesh as Mesh).surface_get_material(T.at.bottom)); continue
				if n == "top": _short(a, J); a[Mesh.ARRAY_COLOR] = _light(a[Mesh.ARRAY_COLOR])
			"maxi", "longskirt", "rara":      # the shirt is tucked in: what would lie below the waistband goes inward
				if n == "top": _tuck(a, J)
		add.call(n, a)
	match s:
		"half": _skirt(add, J, 0.275, 0.30, 34, [[0.0, 0.155, "top"], [0.19, 0.205, "top"]])
		"lehenga": _skirt(add, J, 0.385, 0.42, 44, [[0.0, 0.10, "top"], [0.14, 0.165, "top"], [0.30, 0.318, "top"], [0.45, 0.462, "top"]])
		"mekhela": _skirt(add, J, 0.215, 0.10, 10, [[0.0, 0.13, "top"]])
		"maxi": _skirt(add, J, 0.330, 0.34, 22, [])                     # one long dress, top and skirt of the same cloth
		"longskirt": _skirt(add, J, 0.300, 0.40, 36, [[0.0, 0.07, "accent"], [0.11, 0.125, "accent"]])      # block print, with a border
		"rara": _skirt(add, J, 0.400, 0.44, 48, [[0.0, 0.05, "accent"], [0.26, 0.285, "accent"], [0.52, 0.54, "accent"]])      # in tiers, each with a ribbon
		"puan": _skirt(add, J, 0.200, 0.04, 6, [[0.0, 0.05, "accent"], [0.16, 0.30, "band"], [0.42, 0.47, "accent"], [0.60, 0.66, "band"]])
	_m[s] = o; return o
static func _tuck(a: Array, J: PackedVector3Array) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var y0 := J[1].y + 0.088; var c := J[1].z + 0.02
	for i in v.size(): if v[i].y < y0 and absf(v[i].x) < 0.24: v[i].x *= 0.80; v[i].z = c + (v[i].z - c) * 0.80
	a[Mesh.ARRAY_VERTEX] = v
## Only what reaches above a height: whole pieces, not single triangles.
static func _keep(a: Array, y0: float) -> Array:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var up := PackedInt32Array(); up.resize(v.size()); var at := {}
	for i in v.size(): var q := Vector3i((v[i] * 2000.0).round()); up[i] = at.get(q, i); at[q] = up[i]
	var root := func(i: int) -> int:
		while up[i] != i: i = up[i]
		return i
	var t := 0
	while t < ix.size():
		var r: int = root.call(ix[t]); for j in [1, 2]: var q: int = root.call(ix[t + j]); if q != r: up[q] = r
		t += 3
	var low := {}; for i in v.size(): var r: int = root.call(i); low[r] = minf(low.get(r, 9.0), v[i].y)
	var out := PackedInt32Array(); t = 0
	while t < ix.size():
		if low[root.call(ix[t])] > y0: out.append(ix[t]); out.append(ix[t + 1]); out.append(ix[t + 2])
		t += 3
	a[Mesh.ARRAY_INDEX] = out; return a
static func _light(c: PackedColorArray) -> PackedColorArray:      # the shade of the shawl that is gone
	for i in c.size(): c[i] = c[i].lerp(Color.WHITE, 0.8)
	return c
static func _long(a: Array, J: PackedVector3Array) -> void:      # the blouse goes down to the skirt
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var y0 := J[2].y + 0.06; var lo := 9.0
	for p in v: if absf(p.x) < 0.14: lo = minf(lo, p.y)
	for i in v.size(): if absf(v[i].x) < 0.19 and v[i].y < y0: var t := (y0 - v[i].y) / (y0 - lo); v[i].y = y0 - t * (y0 - J[1].y - 0.005); v[i].z += 0.006 * signf(v[i].z - J[1].z) * t
	a[Mesh.ARRAY_VERTEX] = v
static func _bell(a: Array, J: PackedVector3Array) -> void:      # from the waist down the kurta opens like a bell
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var y0 := J[1].y + 0.10; var lo := 0.38
	for i in v.size():
		if v[i].y >= y0 or absf(v[i].x) > 0.26: continue
		var t := clampf((y0 - v[i].y) / (y0 - lo), 0, 1); var c := Vector3(0, v[i].y, J[1].z + 0.035); var r := v[i] - c; var an := atan2(r.x, r.z); v[i] = c + r * (1.0 + 0.62 * pow(t, 1.2) + 0.030 * sin(an * 12.0) * t); v[i].y -= 0.055 * t
	a[Mesh.ARRAY_VERTEX] = v
static func _tight(a: Array, J: PackedVector3Array) -> void:      # churidar: close to the leg, folds at the ankle
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in v.size(): var o := 0 if v[i].x > 0 else 11; var t := clampf((J[13 + o].y - v[i].y) / (J[13 + o].y - J[14 + o].y), 0, 1); var c := J[13 + o].lerp(J[14 + o], t); var k := lerpf(0.86, 0.70, t) + 0.05 * sin(v[i].y * 190.0) * smoothstep(0.55, 0.8, t); v[i].x = lerpf(c.x, v[i].x, k); v[i].z = lerpf(c.z, v[i].z, lerpf(0.90, 0.84, t))
	a[Mesh.ARRAY_VERTEX] = v
static func _short(a: Array, J: PackedVector3Array) -> void:      # ends above the knee
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var y0 := J[0].y
	for i in v.size(): if v[i].y < y0 and absf(v[i].x) < 0.26: v[i].y = y0 - (y0 - v[i].y) * 0.62
	a[Mesh.ARRAY_VERTEX] = v
## A skirt from the waist to the ankles: hem is its radius below, deep how much the folds stand out, bands lie on it (from, to: heights above the hem; name of the cloth).
static func _skirt(add: Callable, J: PackedVector3Array, hem: float, deep: float, folds: int, bands: Array) -> void:
	var top := J[1].y + 0.082; var bot := 0.075; var Y := [top]; var n := folds * 2 if folds > 12 else 40; var F: Dictionary = Folk.profile("woman_tee"); var dy: float = F.J.spine.y - J[1].y
	for q in bands: Y.append(bot + q[0]); Y.append(bot + q[1])
	for i in range(1, 11): var y := lerpf(top, bot, i / 11.0); if not Y.any(func(p): return absf(p - y) < 0.035): Y.append(y)
	Y.append(bot); Y.sort(); Y.reverse(); var U := []; for y in Y: if U.is_empty() or absf(U[-1] - y) > 0.001: U.append(y)
	var S := {}; var at := func(i: int, y: float) -> Vector3:
		var a := TAU * i / n; var t := clampf((top - y) / (top - bot), 0, 1); var near := Folk.reach(F, y + dy, a) if y > 0.74 else 0.0; var w := lerpf(0.150, 0.190, smoothstep(0.0, 0.18, t)); var r := lerpf(w, hem, pow(t, 0.95)); var e := 1.0 / sqrt(pow(sin(a), 2) + pow(cos(a) / lerpf(0.80, 0.98, t), 2)); r = maxf(r * e, near + 0.012)
		r *= 1.0 + deep * 0.13 * (0.25 + 0.75 * t) * (1.0 if i % 2 == 0 else -1.0) * float(folds > 12) + 0.02 * sin(a * 3.0 + 1.0) * t; return Vector3(sin(a) * r, y, cos(a) * r + lerpf(J[1].z + 0.022, 0.030, t))
	for j in U.size() - 1:
		var m: float = (U[j] + U[j + 1]) * 0.5 - bot; var k := "bottom"; for q in bands: if m > q[0] and m < q[1]: k = q[2]
		if not S.has(k): S[k] = [PackedVector3Array(), PackedVector3Array(), PackedFloat32Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array(), PackedFloat32Array(), PackedInt32Array()]
		var s: Array = S[k]; var o: int = s[0].size()
		for y in [U[j], U[j + 1]]:
			for i in n + 1:
				var p: Vector3 = at.call(i, y); var q: Vector3 = at.call(i + 1, y) - at.call(i - 1, y); var d: Vector3 = at.call(i, y - 0.05) - at.call(i, y + 0.05); var a := TAU * i / n; s[0].append(p); s[1].append(d.cross(q).normalized()); var x := q.normalized(); s[2].append_array(PackedFloat32Array([x.x, x.y, x.z, 1.0])); s[3].append(Vector2(float(i) / n * 5.0, y * 3.1)); s[4].append(Color.WHITE if i % 2 == 0 or folds < 13 else Color(0.66, 0.66, 0.68))
				var leg := smoothstep(top - 0.02, top - 0.34, y) * 0.92; var l := smoothstep(-0.10, 0.10, p.x); var sh := smoothstep(0.52, 0.38, y) * 0.65; var W := [[12, leg * l * (1.0 - sh)], [23, leg * (1.0 - l) * (1.0 - sh)], [13, leg * l * sh], [24, leg * (1.0 - l) * sh], [0, 1.0 - leg]]; W.sort_custom(func(u, v): return u[1] > v[1]); var sum := 0.0; for z in 4: sum += W[z][1]
				for z in 4: s[5].append(W[z][0]); s[6].append(W[z][1] / sum)
		for i in n: s[7].append_array(PackedInt32Array([o + i, o + i + 1, o + n + 1 + i, o + i + 1, o + n + 2 + i, o + n + 1 + i]))
	for k in S: var s: Array = S[k]; var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = s[0]; a[Mesh.ARRAY_NORMAL] = s[1]; a[Mesh.ARRAY_TANGENT] = s[2]; a[Mesh.ARRAY_TEX_UV] = s[3]; a[Mesh.ARRAY_TEX_UV2] = s[3]; a[Mesh.ARRAY_COLOR] = s[4]; a[Mesh.ARRAY_BONES] = s[5]; a[Mesh.ARRAY_WEIGHTS] = s[6]; a[Mesh.ARRAY_INDEX] = s[7]; add.call(k, a, true)
# --- who wears what -------------------------------------------------------------------------------------------------
const PAIR := [[Color(0.72, 0.05, 0.20), Color(0.06, 0.42, 0.26)], [Color(0.10, 0.16, 0.50), Color(0.94, 0.42, 0.56)], [Color(0.92, 0.56, 0.08), Color(0.62, 0.05, 0.30)], [Color(0.04, 0.42, 0.40), Color(0.95, 0.68, 0.16)], [Color(0.46, 0.10, 0.44), Color(0.98, 0.78, 0.62)], [Color(0.94, 0.86, 0.62), Color(0.70, 0.06, 0.12)], [Color(0.86, 0.22, 0.42), Color(0.44, 0.74, 0.70)], [Color(0.20, 0.46, 0.16), Color(0.93, 0.82, 0.26)], [Color(0.60, 0.74, 0.88), Color(0.28, 0.16, 0.42)], [Color(0.96, 0.62, 0.60), Color(0.16, 0.36, 0.44)]]
const WOVEN := [[Color(0.10, 0.09, 0.10), Color(0.78, 0.08, 0.10)], [Color(0.62, 0.06, 0.10), Color(0.95, 0.93, 0.86)], [Color(0.12, 0.20, 0.36), Color(0.94, 0.70, 0.16)], [Color(0.92, 0.88, 0.78), Color(0.70, 0.08, 0.12)], [Color(0.08, 0.34, 0.24), Color(0.95, 0.60, 0.14)]]
const ZARI := Color(0.90, 0.66, 0.20)
## Which style a young woman picks this morning; "" keeps the clothes of her kind.
static func pick(kind: String, r: RandomNumberGenerator, reg: String, state: String) -> String:
	var x := r.randf(); if state in NE: return "" if kind == "woman_kurta" else (("puan" if x < 0.60 else "") if kind == "woman_tee" else ("mekhela" if state == "Assam" or x < 0.3 else ""))
	match kind:
		"woman_sari": return "half" if x < {"south": 0.50, "kerala": 0.34}.get(reg, 0.08) else ("lehenga" if x > {"desert": 0.55, "punjab": 0.72, "west": 0.78}.get(reg, 0.86) else "")
		"woman_salwar": return "anarkali" if x < 0.55 else ""
		"woman_kurta": return "kurti" if x < 0.60 else ""
		"woman_tee": return "maxi" if x < 0.20 else ("longskirt" if x < 0.38 else ("rara" if x < 0.44 or reg == "desert" and x < 0.60 else ""))
	return ""
static func put_on(t: Dictionary, s: String, r: RandomNumberGenerator) -> void:
	var w: Dictionary = t.who; w["o"] = s; var P: Array = PAIR[r.randi() % PAIR.size()]; var x: Array = w.get("x", []); w.d = ""
	match s:
		"half", "lehenga": t.bottom = P[0]; w["oc"] = P[1]; t.top = ZARI; t.accent = P[1].darkened(0.12) if r.randf() < 0.6 else P[0].darkened(0.10); w.a = [["buti", "paisley", "temple", "bloom", ""], ["buti", "bloom", "paisley", "buti", "leaf"]][int(s == "lehenga")][r.randi() % 5]; w.ai = 1; w.h = ["plait", "bun", "plait", "ponytail01", "braid01"][r.randi() % 5]; w.fl = true; w.m = ["dot", "small", "dot", "kajal"][r.randi() % 4]; x += ["jhumka", "gold"] + (["tikka"] if s == "lehenga" or r.randf() < 0.25 else [])
		"mekhela": var q: Array = WOVEN[[1, 3, 4, 3, 1][r.randi() % 5]]; t.bottom = Color(0.93, 0.88, 0.74) if r.randf() < 0.6 else q[0]; w["oc"] = Color(0.95, 0.91, 0.80) if r.randf() < 0.5 else q[1]; t.top = Color(0.70, 0.07, 0.10); t.accent = q[1] if q[1].get_luminance() < 0.5 else q[0]; w.h = "bun" if r.randf() < 0.6 else "long01"; w.fl = true; w.m = ["big", "dot", ""][r.randi() % 3]; x += ["jhumka", "gold"]
		"puan": var q: Array = WOVEN[r.randi() % WOVEN.size()]; t.bottom = q[0]; w["oc"] = q[1]; t.accent = Color(0.92, 0.90, 0.84); t.top = [Color(0.94, 0.93, 0.90), Color(0.10, 0.10, 0.11), q[1], Color(0.70, 0.76, 0.86)][r.randi() % 4]; w.h = ["long01", "ponytail01", "bob02", "braid01"][r.randi() % 4]; w.m = "lips" if r.randf() < 0.4 else ""; w.a = ""; x += ["redrings" if r.randf() < 0.6 else "hoops", "beadrow"] + (["crown"] if r.randf() < 0.5 else [])
		"maxi": t.bottom = People.KURTA[r.randi() % People.KURTA.size()]; t.top = t.bottom; t.accent = t.bottom.darkened(0.2); w.a = ["petals", "dots", "leaf", "", "bloom"][r.randi() % 5]; w.ai = r.randi() % 3; w.h = ["long01", "bob02", "ponytail01", "long01"][r.randi() % 4]; x += [["hoops", "jhumka"][r.randi() % 2]]
		"longskirt": t.top = [Color(0.95, 0.94, 0.90), Color(0.10, 0.10, 0.11), Color(0.74, 0.20, 0.18), Color(0.86, 0.78, 0.62)][r.randi() % 4]; t.bottom = P[0]; t.accent = P[1]; w.a = ["buti", "bandhani", "leaf", "ikat", "paisley"][r.randi() % 5]; w.ai = r.randi() % 3; x += ["jhumka"]
		"rara": t.top = [Color(0.95, 0.94, 0.90), Color(0.10, 0.10, 0.11), P[1]][r.randi() % 3]; t.bottom = P[0]; t.accent = ZARI; w.a = ["bandhani", "buti", "dots"][r.randi() % 3]; w.ai = r.randi() % 3; x += ["jhumka", "gold"]
		"anarkali": t.bottom = t.accent if r.randf() < 0.5 else Color(0.96, 0.94, 0.88); w.h = "long01" if w.h == "veil" else w.h; x += ["jhumka"]
		"kurti": t.bottom = People.JEANS[r.randi() % 4]; w.h = ["long01", "ponytail01", "braid01", "bob02", "long01"][r.randi() % 5]; x += [["hoops", "jhumka", "nath"][r.randi() % 3]]
	w["x"] = x
