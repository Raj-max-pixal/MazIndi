class_name ChunkBuilder
## Turns one 100 m square of real map data into meshes, props and collision. Pure data: runs on worker threads.
const FH := 3.2                      # storey height, also used by the wall shader
const PAL := {
	"jaisalmer": [Color(0.90, 0.73, 0.45), Color(0.86, 0.68, 0.40), Color(0.93, 0.78, 0.52), Color(0.82, 0.64, 0.38), Color(0.88, 0.72, 0.48)],      # the golden town
	"jodhpur": [Color(0.42, 0.60, 0.86), Color(0.52, 0.68, 0.90), Color(0.34, 0.52, 0.80), Color(0.90, 0.88, 0.82), Color(0.60, 0.74, 0.90), Color(0.82, 0.66, 0.52), Color(0.46, 0.64, 0.88)],      # the blue town
	"udaipur": [Color(0.95, 0.94, 0.90), Color(0.92, 0.89, 0.82), Color(0.96, 0.95, 0.93), Color(0.90, 0.85, 0.75), Color(0.94, 0.90, 0.84), Color(0.86, 0.80, 0.72)],      # the white town
	"Ladakh": [Color(0.93, 0.91, 0.86), Color(0.90, 0.86, 0.78), Color(0.78, 0.68, 0.54), Color(0.94, 0.92, 0.88), Color(0.70, 0.60, 0.47), Color(0.86, 0.80, 0.70)],
	"Goa": [Color(0.97, 0.80, 0.38), Color(0.94, 0.55, 0.38), Color(0.55, 0.72, 0.84), Color(0.96, 0.94, 0.88), Color(0.90, 0.46, 0.36), Color(0.72, 0.82, 0.62), Color(0.95, 0.86, 0.60)],
	"Rajasthan": [Color(0.93, 0.56, 0.44), Color(0.90, 0.52, 0.40), Color(0.96, 0.64, 0.50), Color(0.86, 0.48, 0.38), Color(0.95, 0.70, 0.55), Color(0.92, 0.58, 0.48), Color(0.90, 0.76, 0.58)],
	"Tamil Nadu": [Color(0.93, 0.84, 0.64), Color(0.86, 0.62, 0.45), Color(0.62, 0.77, 0.72), Color(0.90, 0.88, 0.80), Color(0.92, 0.72, 0.38), Color(0.58, 0.72, 0.82), Color(0.82, 0.55, 0.52), Color(0.70, 0.77, 0.52), Color(0.72, 0.64, 0.76), Color(0.88, 0.86, 0.82), Color(0.80, 0.76, 0.68)],
	"Kerala": [Color(0.93, 0.92, 0.87), Color(0.88, 0.84, 0.70), Color(0.68, 0.78, 0.66), Color(0.84, 0.70, 0.55), Color(0.72, 0.80, 0.84), Color(0.92, 0.80, 0.58), Color(0.80, 0.78, 0.74)],
	"Karnataka": [Color(0.92, 0.84, 0.62), Color(0.86, 0.80, 0.70), Color(0.78, 0.52, 0.40), Color(0.90, 0.89, 0.84), Color(0.70, 0.74, 0.62), Color(0.84, 0.72, 0.58), Color(0.66, 0.74, 0.80)],
	"Telangana": [Color(0.86, 0.80, 0.68), Color(0.80, 0.74, 0.62), Color(0.70, 0.76, 0.74), Color(0.90, 0.86, 0.78), Color(0.76, 0.62, 0.50), Color(0.62, 0.72, 0.66), Color(0.82, 0.78, 0.76)],
	"Puducherry": [Color(0.96, 0.80, 0.42), Color(0.95, 0.93, 0.88), Color(0.93, 0.72, 0.36), Color(0.90, 0.88, 0.82), Color(0.80, 0.84, 0.86), Color(0.92, 0.62, 0.50)],
	"Andhra Pradesh": [Color(0.90, 0.88, 0.84), Color(0.84, 0.76, 0.64), Color(0.66, 0.76, 0.84), Color(0.92, 0.80, 0.56), Color(0.78, 0.60, 0.54), Color(0.74, 0.80, 0.70), Color(0.86, 0.84, 0.86)],
}
const NORTH := [Color(0.90, 0.84, 0.70), Color(0.82, 0.60, 0.46), Color(0.93, 0.90, 0.84), Color(0.74, 0.56, 0.46), Color(0.90, 0.78, 0.52), Color(0.70, 0.78, 0.84), Color(0.84, 0.72, 0.62), Color(0.76, 0.80, 0.70), Color(0.88, 0.68, 0.60)]
## Walls of the old quarter: small houses, each in the strong colour its owner likes. The shader adds the dark foot and wide light window frames.
const OLD := [Color(0.96, 0.52, 0.64), Color(0.68, 0.56, 0.88), Color(0.38, 0.74, 0.56), Color(0.30, 0.64, 0.90), Color(0.98, 0.70, 0.22), Color(0.95, 0.90, 0.78), Color(0.24, 0.72, 0.74), Color(0.93, 0.42, 0.30), Color(0.72, 0.84, 0.36), Color(0.94, 0.92, 0.88), Color(0.80, 0.90, 0.92)]
var _old := -1                       # the paint of the house in hand, or none
class Walls:                         # every wall quad of a chunk or skyline tile
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); var c := PackedColorArray(); var i := PackedInt32Array(); var q := PackedFloat32Array()
var P: Place
var C: Vector2i
var O := Vector3.ZERO                # chunk centre: meshes are local to it
var walls := Walls.new()
var roofs := Walls.new()
var ground := {}                     # material -> PackedVector3Array (local), plus "terrain" arrays
var ter: Array
var base := MeshBuilder.new()
var detail := MeshBuilder.new()
var near := {}                       # goods that are only drawn close by: 25 m square -> MeshBuilder
var _fronts := {}                    # building -> the shops in it that you can enter
var banners := 0
var named := 0                       # boards with a real name
var _said := ""                      # the name on the board just made
var _names: Array = []               # names of the open map for this chunk that no board has yet
var _trades: Array = []              # [position, trade] of the shops so far, so that neighbours differ
var solids: Array = []               # [Transform3D, size]
var hull := PackedVector3Array()     # wall collision
var floor_ := PackedVector3Array()   # ground collision
var inst := {}
var tint := {}
var lights: Array = []
var spots: Array = []                # places people can use: [kind, position, yaw]
var r := RandomNumberGenerator.new()
var _poly: Array = []
var posters: Array = []              # [place, field] of the tall pictures over the shops
var entries: Array[Vector3] = []     # shop fronts and house doors of this block: nothing is built before them

const TALL := {"pole": 8.4, "lamp": 6.6, "neem": 8.0, "rain": 10.0, "palm": 9.0, "oak": 8.0, "jack": 7.0, "bougain": 4.0, "far_neem": 8.0, "far_palm": 9.0, "banana": 3.0}
var _deck := false                   # what is put up now stands on the bridge itself
func add(n: String, p: Vector3, yaw := 0.0, s := 1.0, c := Color.WHITE, solid_ := Vector3.ZERO) -> void:
	if _deck == false and (solid_.y > 1.0 or n in TALL) and P and P.deck_over(O + p, TALL.get(n, maxf(solid_.y, 1.0)) * s): return      # nothing grows through a bridge
	if not inst.has(n): inst[n] = []; tint[n] = []
	inst[n].append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p)); tint[n].append(c)
	if solid_ != Vector3.ZERO: solids.append([Transform3D(Basis(Vector3.UP, yaw), p + Vector3.UP * solid_.y / 2), solid_])
func _put(n: String, q: Vector3, yaw: float, up := 0.0, box := Vector3.ZERO) -> void:
	if not _in(q) or not _free(q.x, q.z) or P.on_road(O + q, 0.35): return
	q.y = H(q.x, q.z) + (0.14 if _paved else 0.0) + up; add(n, q, yaw, 1, Color.WHITE, box)
var _paved := false
var _lots: Array = [[], []]          # sites and the ways from their gates, see Plot
var _kept: Array = []                # ground of the town's own things, see Civic
func solid(c: Vector3, s: Vector3) -> void: solids.append([Transform3D(base.xf.basis, base.xf * c), s])
func H(x: float, z: float) -> float: return P.height(x + O.x, z + O.z)

func build(p: Place, c: Vector2i) -> ChunkBuilder:
	P = p; C = c; O = Vector3((c.x + 0.5) * P.CH - P.R, 0, (c.y + 0.5) * P.CH - P.R); r.seed = hash("%s/%d/%d" % [P.id, c.x, c.y])
	_kept = Civic.near_chunk(P, O); _lots = Plot.near_chunk(P, O); _names = P.names.get(c, []).duplicate(); _ground(); _buildings(true); _streets(); _plants(); return self
## Low-detail version for the skyline: n x n chunks starting at c0.
func build_far(p: Place, c0: Vector2i, n: int) -> ChunkBuilder:
	P = p; O = Vector3((c0.x + n * 0.5) * P.CH - P.R, 0, (c0.y + n * 0.5) * P.CH - P.R); var step := 5
	ter = _terrain(int(c0.x * P.CH / P.G), int(c0.y * P.CH / P.G), int(n * P.CH / P.G / step), step, 0.0)
	for x in n:
		for z in n:
			C = c0 + Vector2i(x, z)
			if not P.has_chunk(C): continue
			r.seed = hash("%s/%d/%d" % [P.id, C.x, C.y]); _buildings(false); var s := P.span("tree", C); var every := 1 if s.y < 40 else (2 if s.y < 80 else 3)
			for i in range(s.x, s.x + s.y, every):
				var o := i * 5; var t := int(P.trees[o + 3]); if t == 6 or P.trees[o + 4] <= 0: continue
				var k: float = P.trees[o + 4] * (1.0 + 0.16 * (every - 1)); var q := Vector3(P.trees[o], P.trees[o + 1], P.trees[o + 2]) - O; add(["far_neem", "far_rain", "far_palm", "far_oak", "far_neem"][t], q, fposmod(q.x * 7.3, TAU), k, _green(i))
	return self
func _green(i: int) -> Color: var a := fposmod(i * 0.618, 1.0); return Color(0.86 + 0.2 * a, 0.92 + 0.12 * a, 0.86)

# --- ground -------------------------------------------------------------------
func _terrain(i0: int, j0: int, m: int, step: int, skirt: float) -> Array:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var idx := PackedInt32Array(); var N := P.N; var h := P.h; var w := m + 1; var g := P.G * step
	for j in w:
		for i in w:
			var a := mini(i0 + i * step, N - 1); var b := mini(j0 + j * step, N - 1); var y := h[b * N + a]
			v.append(Vector3(a * P.G - P.R - O.x, y, b * P.G - P.R - O.z)); var x0 := h[b * N + maxi(a - step, 0)]; var x1 := h[b * N + mini(a + step, N - 1)]; var z0 := h[maxi(b - step, 0) * N + a]; var z1 := h[mini(b + step, N - 1) * N + a]; n.append(Vector3(x0 - x1, 2 * g, z0 - z1).normalized())
	for j in m:
		for i in m: var k := j * w + i; idx.append_array([k, k + 1, k + w + 1, k, k + w + 1, k + w])
	if skirt > 0:
		for e in 4:
			for i in m:
				var a: int = [i, m * w + i + 1, (m - i) * w - w + w, (i) * w + m][e]; var b: int = [i + 1, m * w + i, (m - i - 1) * w, (i + 1) * w + m][e]
				if e == 1: a = m * w + (m - i); b = a - 1
				var k := v.size(); v.append_array([v[a], v[b], v[b] - Vector3(0, skirt, 0), v[a] - Vector3(0, skirt, 0)]); n.append_array([n[a], n[b], n[b], n[a]]); idx.append_array([k, k + 2, k + 1, k, k + 3, k + 2, k, k + 1, k + 2, k, k + 2, k + 3])
	return [v, n, idx]
func _slice(a: PackedVector3Array, k: String) -> PackedVector3Array:
	var s := P.span(k, C); if s.y == 0: return PackedVector3Array()
	return Transform3D(Basis(), -O) * a.slice(s.x, s.x + s.y)
func _ground() -> void:
	var m := int(P.CH / P.G); ter = _terrain(C.x * m, C.y * m, m, 1, 5.0)
	for i in m * m * 6: floor_.append(ter[0][ter[2][i]])
	for q in [["road", P.road], ["path", P.path], ["walk", P.walk], ["water", P.water], ["apron", P.apron]]: if P.ix.has(q[0]): var a := _slice(q[1], q[0]); if a.size() > 0: ground[q[0]] = a
	if ground.has("walk"): floor_.append_array(Transform3D(Basis(), Vector3(0, 0.15, 0)) * (ground.walk as PackedVector3Array))
	# kerbs: grey sides, black and yellow paint on the main roads
	var s := P.span("kerb", C); var run := 0.0; var paint: bool = P.head.kind == "city" or P.head.kind == "town"
	for i in range(s.x, s.x + s.y):
		var o := i * 6; var a := Vector3(P.kerb[o] - O.x, P.kerb[o + 4], P.kerb[o + 1] - O.z); var b := Vector3(P.kerb[o + 2] - O.x, P.kerb[o + 5], P.kerb[o + 3] - O.z); var L := a.distance_to(b); var up := Vector3(0, 0.152, 0)
		var n := maxi(1, roundi(L / 1.1)) if paint else 1
		for k in n:
			var p := a.lerp(b, float(k) / n); var q := a.lerp(b, float(k + 1) / n); var c := Color(0.56, 0.54, 0.50); if paint: c = Color(0.80, 0.62, 0.10) if int(run / 1.1 + k) % 2 == 0 else Color(0.09, 0.09, 0.09)
			(detail if paint else base).quad("concrete", q, p, p + up, q + up, c.lerp(Color(0.5, 0.47, 0.42), 0.28))
		run += L

# --- buildings ----------------------------------------------------------------
func _wall(w: Walls, a: Vector3, b: Vector3, y0: float, y1: float, ref: float, col: Color, style: int, ctr: Vector2, u0 := 0.0, len := -1.0) -> void:
	var d := b - a; var L := Vector2(d.x, d.z).length(); var n := Vector3(-d.z, 0, d.x) / maxf(L, 0.001); var k := w.v.size(); if len < 0: len = L
	w.v.append_array([Vector3(a.x, y0, a.z), Vector3(b.x, y0, b.z), Vector3(b.x, y1, b.z), Vector3(a.x, y1, a.z)]); w.n.append_array([n, n, n, n]); w.u.append_array([Vector2(u0, y0 - ref), Vector2(u0 + L, y0 - ref), Vector2(u0 + L, y1 - ref), Vector2(u0, y1 - ref)])
	var q := Vector2(minf(len, 990) + style * 1000.0, y1 - ref); w.u2.append_array([q, q, q, q]); w.c.append_array([col, col, col, col]); w.i.append_array([k, k + 2, k + 1, k, k + 3, k + 2]); w.q.append_array([ctr.x, ctr.y, ctr.x, ctr.y, ctr.x, ctr.y, ctr.x, ctr.y])
func _roof(poly: PackedVector2Array, y: float, col: Color, ctr: Vector2) -> void:
	var t := Geometry2D.triangulate_polygon(poly); if t.is_empty(): return
	var k := roofs.v.size()
	for p in poly: roofs.v.append(Vector3(p.x, y, p.y)); roofs.n.append(Vector3.UP); roofs.u.append(p + ctr * 0.1); roofs.c.append(col); roofs.q.append_array([ctr.x, ctr.y])
	for i in range(0, t.size(), 3):
		var a := poly[t[i]]; var b := poly[t[i + 1]]; var c := poly[t[i + 2]]
		if (b - a).cross(c - a) > 0: roofs.i.append_array([k + t[i], k + t[i + 1], k + t[i + 2]])
		else: roofs.i.append_array([k + t[i], k + t[i + 2], k + t[i + 1]])
func _obb(p: PackedVector2Array) -> Array:      # best rectangle: [centre, axis, half length, half width]
	var best := []; var ba := 1e18
	for i in p.size():
		var d := (p[(i + 1) % p.size()] - p[i]).normalized(); var e := Vector2(-d.y, d.x); var a0 := 1e9; var a1 := -1e9; var b0 := 1e9; var b1 := -1e9
		for q in p: var x := q.dot(d); var y := q.dot(e); a0 = minf(a0, x); a1 = maxf(a1, x); b0 = minf(b0, y); b1 = maxf(b1, y)
		var A := (a1 - a0) * (b1 - b0); if A < ba: ba = A; best = [d * (a0 + a1) / 2 + e * (b0 + b1) / 2, d, (a1 - a0) / 2, (b1 - b0) / 2, A]
	if best[3] > best[2]: best = [best[0], Vector2(-best[1].y, best[1].x), best[3], best[2], best[4]]
	return best
func _area(p: PackedVector2Array) -> float: 
	var a := 0.0
	for i in p.size(): a += p[i].cross(p[(i + 1) % p.size()])
	return absf(a) / 2

const MODERN := [Color(0.90, 0.89, 0.86), Color(0.80, 0.79, 0.76), Color(0.93, 0.90, 0.83), Color(0.70, 0.66, 0.60), Color(0.84, 0.86, 0.88), Color(0.78, 0.62, 0.50), Color(0.92, 0.91, 0.90), Color(0.60, 0.64, 0.68)]      # flats of a new quarter
## The lowest ground under the outer walls.
func _foot(poly: PackedVector2Array) -> float:
	var lo := INF; var m := poly.size()
	for i in m:
		var a := poly[i]; var d := poly[(i + 1) % m] - a; var k := maxi(1, int(d.length() / 2.0))
		for j in k: var w := a + d * (float(j) / k); lo = minf(lo, P.height(w.x + O.x, w.y + O.z))
	return lo
func _buildings(near: bool) -> void:
	var new_: bool = P.head.has("modern")
	var s := P.span("bld", C); var pal: Array = PAL.get(P.id, PAL.get(P.head.state, NORTH)); var hot: bool = P.head.kind == "city"
	if near: for f in P.head.get("facilities", []): if f.has("front"): _fronts[f.front.q] = _fronts.get(f.front.q, []) + [f]
	for q in range(s.x, s.x + s.y):
		var o := q * 6; var v0 := P.bi[o]; var n := P.bi[o + 1]; var fl := P.bi[o + 2]; var style := P.bi[o + 3]; var sd := P.bi[o + 4]; var poly := PackedVector2Array(); var org := Vector2(O.x, O.z)
		for i in n: poly.append(P.bv[v0 + i] - org)
		var ctr := Vector2((C.x + 0.5) * P.CH - P.R, (C.y + 0.5) * P.CH - P.R); var g0 := P.bf[q * 4]; var g1 := P.bf[q * 4 + 2]; var ref := g1; var hgt := P.bf[q * 4 + 1]; var seed_ := float(sd % 251) / 251.0
		g0 = minf(g0, _foot(poly) + 0.35)      # the lowest ground anywhere along the walls: on a slope no house stands in the air
		var front := -1; var fl_len := 0.0; for i in n: var L := poly[i].distance_to(poly[(i + 1) % n]); if P.be[v0 + i] & 3 and L * (2 if P.be[v0 + i] & 2 else 1) > fl_len: fl_len = L * (2 if P.be[v0 + i] & 2 else 1); front = i
		if front >= 0 and g1 - g0 > 0.5: var m := (poly[front] + poly[(front + 1) % n]) / 2; ref = clampf(P.height(m.x + O.x, m.y + O.z) + 0.1, g0, g1)
		var col: Color = pal[sd % pal.size()]; var k := 0.82 + 0.24 * float((sd / 7) % 100) / 100.0; col = Color(col.r * k, col.g * k, col.b * k); col = {5: Color(0.86, 0.80, 0.70), 6: Color(0.74, 0.64, 0.50), 3: Color(0.92, 0.90, 0.85), 4: Color(0.92, 0.90, 0.85)}.get(style, col)
		if new_ and fl >= 4 and style in [0, 7]: col = MODERN[sd % MODERN.size()]
		var A := _area(poly); _old = (sd / 3) % OLD.size() if style in [0, 1, 2, 7] and fl <= 3 and A < 190.0 and not P.head.state in ["Rajasthan", "Ladakh"] and P.in_old(poly[0].x + O.x, poly[0].y + O.z) else -1
		if new_ and _old >= 0 and sd % 5: _old = -1
		if _old < 0 and style in [0, 1, 7] and A < 700.0 and P.on_steps(poly[0].x + O.x, poly[0].y + O.z): _old = [0, 4, 5, 7, 9, 4, 3][(sd / 3) % 7]
		if _old >= 0: col = OLD[_old].lerp(Color(0.90, 0.87, 0.80), 0.08 + 0.34 * float((sd / 11) % 100) / 100.0)      # the sun takes the colour away, from one more than from the other
		var gy := col.get_luminance(); col = col.lerp(Color(gy, gy, gy), 0.30 if _old < 0 else 0.06); var lin := col.srgb_to_linear(); lin.a = seed_; var ob := _obb(poly); var pitched: bool = (style == 1 or style == 2) and A > ob[4] * 0.80
		var ws: int = {0: 0, 1: 1, 2: 2 if A < 30 else 0, 3: 3, 4: 3, 5: 5, 6: 6, 7: 4, 8: 9}[style] + (10 if _old >= 0 else 0); var top := maxf(ref + (hgt if style != 2 else 2.7), g1 + 2.5); var par := 0.0 if pitched else 0.86
		for i in n:
			var a := Vector3(poly[i].x, 0, poly[i].y); var b2 := poly[(i + 1) % n]; var b := Vector3(b2.x, 0, b2.y); var L := a.distance_to(b); if L < 0.05: continue
			var shop := near and P.be[v0 + i] & 4 != 0 and L > 2.6 and style in [0, 7] and absf(P.height((a.x + b.x) / 2 + O.x, (a.z + b.z) / 2 + O.z) - ref) < 0.9
			var own: Array = _fronts[q].filter(func(f): return f.front.i == i) if _fronts.has(q) else []; var flag: bool = P.be[v0 + i] & 4 != 0 and L > 2.6 and style in [0, 7]
			_wall(walls, a, b, (ref + FH) if shop or own.size() > 0 else g0 - 0.5, top + par, ref, lin, (7 if ws % 10 == 0 else 8) + (10 if _old >= 0 else 0) if flag and not near else ws, ctr)
			if not shop and own.size() > 0: var bays := maxi(1, int(L / 3.1)); for y in bays: if not own.any(func(f): return f.front.k == y): _wall(walls, a.lerp(b, float(y) / bays), a.lerp(b, float(y + 1) / bays), g0 - 0.5, ref + FH, ref, lin, ws, ctr, L * y / bays, L)
			if near:
				hull.append_array([Vector3(a.x, g0 - 0.5, a.z), Vector3(b.x, top + par, b.z), Vector3(b.x, g0 - 0.5, b.z), Vector3(a.x, g0 - 0.5, a.z), Vector3(a.x, top + par, a.z), Vector3(b.x, top + par, b.z)])
				if not pitched: _wall(walls, b, a, top, top + par, top - 40, lin.darkened(0.1), 1, ctr)
				_front(a, b, L, ref, top, P.be[v0 + i], shop, style, col, sd + i * 31, ob[3], own)
		if pitched: _pitched(ob, top, style, sd, near, ctr)
		else: _roof(poly, top if near else top + par * 0.7, Color(0.80, 0.77, 0.72) if style != 6 else Color(0.72, 0.62, 0.50), ctr)
		if near and style == 8 and A > 120.0: _tower(ob, top + par, ref, sd, front, poly)
		if near:
			_poly.append(poly); var c2 := poly[0].lerp(ob[0], 0.4)
			if not pitched and style in [0, 7] and Geometry2D.is_point_in_polygon(ob[0], poly) and A > 45:   # stair head room, tanks, washing
				var yaw := -atan2(ob[1].y, ob[1].x); base.xf = Transform3D(Basis(Vector3.UP, yaw), Vector3(ob[0].x, top, ob[0].y)); detail.xf = base.xf; var hx: float = ob[2]; var hz: float = ob[3]
				if sd % 3 and hx > 4 and hz > 3: base.box("plaster", Vector3(-hx * 0.4, 1.25, 0), Vector3(2.8, 2.5, 3.0), col.darkened(0.08)); base.box("flat", Vector3(-hx * 0.4 + 1.42, 1.0, 0), Vector3(0.04, 1.95, 0.85), Color(0.30, 0.20, 0.14), "r")
				var tc := Color.WHITE if sd % 4 else Color(3.0, 3.0, 2.9)
				if hx > 3: add("tank", base.xf * Vector3(hx * 0.35, 0.05, hz * 0.2), seed_ * 6, 0.9 + 0.3 * seed_, tc); if A > 160: add("tank", base.xf * Vector3(hx * 0.35 + 1.5, 0.05, hz * 0.2), seed_ * 6, 0.9 + 0.3 * seed_, tc)
				if sd % 5 < 2: for m in 5: detail.quad("wire", Vector3(m * 0.8 - 1, 0.55, -hz * 0.3), Vector3(m * 0.8 - 0.35, 0.55, -hz * 0.3), Vector3(m * 0.8 - 0.35, 1.6, -hz * 0.3), Vector3(m * 0.8 - 1, 1.6, -hz * 0.3), Color.from_hsv(fposmod(seed_ * 9 + m * 0.27, 1.0), 0.6, 0.75))
			base.xf = Transform3D(); detail.xf = base.xf
			if style == 5 and A > 25: _shrine(ob, top)
			if style == 5 and front >= 0: var m := (poly[front] + poly[(front + 1) % n]) / 2; var d := (poly[(front + 1) % n] - poly[front]).normalized(); var nn := Vector3(-d.y, 0, d.x); var w := Vector3(m.x, 0, m.y) + nn * 1.6; spots.append(["temple", O + Vector3(w.x, H(w.x, w.z) + 0.1, w.z), atan2(-nn.x, -nn.z)])

func _pitched(ob: Array, y: float, style: int, sd: int, near: bool, ctr: Vector2) -> void:
	var d := Vector3(ob[1].x, 0, ob[1].y); var e := Vector3(-d.z, 0, d.x); var hl: float = ob[2] + 0.55; var hw: float = ob[3] + 0.55; var c := Vector3(ob[0].x, y - 0.12, ob[0].y); var rise := hw * (0.62 if style == 1 else 0.22); var hip := minf(hl - 0.1, hw * 0.75) if style == 1 and sd % 3 else 0.0
	var col: Color = Color(0.95, 0.88, 0.84) if style == 1 else [Color(0.75, 0.42, 0.32), Color(0.62, 0.68, 0.72), Color(0.45, 0.58, 0.68)][sd % 3]; var mark := 1.0 if style == 1 else -1.0
	var A := c - d * hl + e * hw; var B := c + d * hl + e * hw; var D := c + d * hl - e * hw; var E := c - d * hl - e * hw; var r0 := c - d * (hl - hip) + Vector3.UP * rise; var r1 := c + d * (hl - hip) + Vector3.UP * rise
	for f in [[A, B, r1, r0], [D, E, r0, r1], [B, D, r1, r1], [E, A, r0, r0]]:
		if hip == 0.0 and f[2] == f[3]:   # gable end
			var m: Vector3 = (f[0] + f[1]) / 2; var a: Vector3 = f[0].lerp(m, 0.0); _tri(roofs, [f[0], f[1], f[2]], Color(0.85, 0.80, 0.70) if _old < 0 else OLD[_old].lerp(Color(0.9, 0.87, 0.8), 0.25), ctr, false); continue
		_tri(roofs, f if f[2] != f[3] else [f[0], f[1], f[2]], col, ctr, style == 1)
	if style == 2 and near: RoofThings.tin(self, c, d, e, hl, hw, rise, sd)
	if style == 1 and near:
		base.xf = Transform3D(); var up := Vector3(0, 0.10, 0); base.quad("flat", r0 + e * 0.16, r1 + e * 0.16, r1 + up, r0 + up, Color(0.50, 0.24, 0.15)); base.quad("flat", r1 - e * 0.16, r0 - e * 0.16, r0 + up, r1 + up, Color(0.50, 0.24, 0.15))
func _tri(w: Walls, f: Array, col: Color, ctr: Vector2, tile: bool) -> void:
	var ex: Vector3 = (f[1] - f[0]).normalized(); var n: Vector3 = ex.cross(f[2] - f[0]).normalized(); var ey := n.cross(ex); var k := w.v.size()
	for p in f: w.v.append(p); w.n.append(n); w.u.append(Vector2((p - f[0]).dot(ex), -(p - f[0]).dot(ey)) * (1.0 if tile else 1.4) + Vector2(0, 0)); w.c.append(Color(col.r, col.g, col.b, 0.0 if tile else 0.5)); w.q.append_array([ctr.x, ctr.y])
	w.i.append_array([k, k + 2, k + 1]); if f.size() > 3: w.i.append_array([k, k + 3, k + 2])
func _shrine(ob: Array, y: float) -> void:     # small painted vimana over a street temple
	base.xf = Transform3D(Basis(Vector3.UP, -atan2(ob[1].y, ob[1].x)), Vector3(ob[0].x, y, ob[0].y)); detail.xf = base.xf; Landmarks.gopuram(self, minf(ob[3] * 1.1, 6.0), minf(ob[3] * 0.9, 5.0), 2, minf(ob[3] * 1.3, 6.5), false); base.xf = Transform3D(); detail.xf = base.xf

## The top and the foot of a glass tower: plant room, cooling units, a mast with a red lamp, and a canopy with pillars over the entrance.
func _tower(ob: Array, top: float, ref: float, sd: int, front: int, poly: PackedVector2Array) -> void:
	base.xf = Transform3D(Basis(Vector3.UP, -atan2(ob[1].y, ob[1].x)), Vector3(ob[0].x, top - 0.86, ob[0].y)); var l: float = ob[2] * 0.42; var w: float = ob[3] * 0.42
	base.box("concrete", Vector3(0, 1.7, 0), Vector3(l, 3.4, w), Color(0.70, 0.70, 0.68), "fblrt"); for i in 3: base.box("metal", Vector3(l * (0.9 + 0.3 * i) * (1 if sd % 2 else -1), 0.9, w * 0.7), Vector3(l * 0.22, 1.5, minf(w * 0.5, 2.4)), Color(0.62, 0.64, 0.66), "fblrt")
	if top - ref > 24.0: base.box("metal", Vector3(0, 6.4, 0), Vector3(0.14, 6.0, 0.14), Color(0.8, 0.8, 0.8), "fblr"); base.box("beacon", Vector3(0, 9.5, 0), Vector3(0.3, 0.3, 0.3), Color(1, 0.15, 0.1), "fblrt")
	if front >= 0:
		var p := poly[front]; var q := poly[(front + 1) % poly.size()]; var L := p.distance_to(q)
		if L > 7.0:
			var d := (q - p) / L; base.xf = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3((p.x + q.x) / 2, ref, (p.y + q.y) / 2)); var cw := minf(L * 0.5, 9.0)
			base.box("metal", Vector3(0, 3.45, 1.1), Vector3(cw, 0.22, 2.2), Color(0.30, 0.31, 0.33), "fblrtd"); base.box("lampw", Vector3(0, 3.33, 1.1), Vector3(cw * 0.8, 0.02, 0.3), Color(1, 0.95, 0.85), "d"); base.box("glass", Vector3(0, 1.25, 0.05), Vector3(minf(3.0, cw * 0.5), 2.5, 0.06), Color(0.75, 0.85, 0.88), "f"); base.box("metal", Vector3(0, 2.56, 0.06), Vector3(minf(3.2, cw * 0.55), 0.1, 0.12), Color(0.75, 0.75, 0.75), "fd")
	base.xf = Transform3D()

## Modelled detail on one wall: sunshades, balconies, pipes, air conditioners, and shops at street level.
func _front(a: Vector3, b: Vector3, L: float, ref: float, top: float, flags: int, shop: bool, style: int, col: Color, sd: int, depth: float, own: Array) -> void:
	if style >= 5 and style != 7 or L < 1.95: return
	var d := (b - a) / L; var n := Vector3(-d.z, 0, d.x); base.xf = Transform3D(Basis(d, Vector3.UP, n), Vector3((a.x + b.x) / 2, ref, (a.z + b.z) / 2)); detail.xf = base.xf; var trim := col.lerp(Color(0.95, 0.94, 0.90), 0.6); var fl := int((top - ref + 0.1) / FH)
	if shop or own.size() > 0:
		var k := maxi(1, roundi(L / 4.6)) if shop else maxi(1, int(L / 3.1)); var w := L / k; var keep := base.xf
		for i in k:
			var mine: Dictionary = {}; for f in own: if f.front.k == i: mine = f
			if not shop and mine.is_empty(): continue
			base.xf = keep.translated_local(Vector3(-L / 2 + w * (i + 0.5), 0, 0)); detail.xf = base.xf; entries.append(base.xf.origin); var t := _shop(w, sd + i * 5, col, minf(1.5, depth * 0.5), mine)
			if POSTER.has(t) and w > 2.5 and top - ref > FH * 1.9 and (sd + i) % 4 < 3: _poster(minf(w / 2 - 1.05, 1.6), t, sd + i)
			var main_: bool = i == 0 or not mine.is_empty() or r.randf() < 0.4; var p := base.xf * Vector3(0, 0, 1.0); spots.append(["shop" if main_ else "trade", O + Vector3(p.x, H(p.x, p.z) + 0.15, p.z), atan2(-n.x, -n.z), t, _said])
		base.xf = keep; detail.xf = keep
		if fl >= 2 and top - ref > FH * 1.7: for i in k: if i % 2 == 0 or w > 3.6: var o_ := Names.take(_names, O + keep * Vector3(-L / 2 + w * (i + 0.5), 0, 0), true); if o_.size() > 0: Names.flag(base, -L / 2 + w * i + 0.28, FH + 1.30, o_); named += 1
	if sd % 3 == 0: var g := _near_at(base.xf.origin); g.xf = base.xf; var sx := (L / 2 - 0.25) * (1 if sd % 2 else -1); var hy := minf(FH, top - ref) - 0.12 + (0.0 if not shop else 0.35); g.box("concrete", Vector3(sx, hy + 0.05, 0.16), Vector3(0.10, 0.07, 0.42), trim, "flrd"); WaterFx.jet(g, Vector3(sx, hy + 0.04, 0.36), Vector3(0, 0, 0.75), sqrt(2 * hy / 9.8), 0.035, 0.11, true); WaterFx.pool(g, Vector3(sx, 0.10, 0.36 + 0.75 * sqrt(2 * hy / 9.8)), 0.42, 0.9, false, true)      # rain runs off the roof through a spout
	if flags & 3 == 0: base.xf = Transform3D(); detail.xf = base.xf; return
	var bays := maxi(1, int(L / 3.1)); var bw := L / bays; var balc := sd % 4
	if fl > 9:      # a tower of flats: one long balcony on each floor, glass or iron before it, instead of four thousand small things
		var deep := 0.95 + 0.25 * (sd % 2); var run := L * (0.94 if sd % 3 else 0.42)
		for f in range(2 if shop or own.size() > 0 else 1, fl):
			for x in ([0.0] if sd % 3 else [-L * 0.26, L * 0.26]):
				base.box("concrete", Vector3(x, f * FH + 0.02, deep / 2), Vector3(run, 0.14, deep), trim, "ftdlr"); base.box("glass" if sd % 2 else "paint", Vector3(x, f * FH + 0.55, deep - 0.03), Vector3(run, 0.92, 0.04), Color(0.52, 0.62, 0.66) if sd % 2 else trim.lerp(col, 0.5), "fb")
		fl = 2
	for f in range(1 if shop else 0, fl):
		for i in bays:
			var q := Vector3(-L / 2 + (i + 0.5) * bw, f * FH, 0); if f == 0 and not shop and own.any(func(e): return e.front.k == i): continue
			if f == 0 and i == int(bays * 0.5): if not shop: detail.box("concrete", q + Vector3(0, 2.32, 0.45), Vector3(1.7, 0.09, 0.9), trim, "ftdlr"); _entry(q, trim.darkened(0.25)); _doorstep(q, sd, L, bays); continue
			if f == 0 and shop: continue
			if (f > 1 or f == 1 and not shop and own.is_empty()) and balc < 2 and (i + balc) % 2 == 0 and bw > 2.3: _balcony(q, bw, trim, col, sd + i)
			else:
				detail.box("concrete", q + Vector3(0, 2.52, 0.24), Vector3(minf(1.9, bw - 0.2), 0.07, 0.5), trim, "ftdlr"); detail.box("concrete", q + Vector3(0, 0.90, 0.06), Vector3(minf(1.55, bw - 0.3), 0.07, 0.14), trim, "ftdlr")
				if (sd + i * 7 + f * 13) % 6 == 0 and not (f == 1 and (shop or not own.is_empty())): detail.box("flat", q + Vector3(0.15, 0.52, 0.22), Vector3(0.82, 0.54, 0.34), Color(0.86, 0.86, 0.82), "ftdlr"); detail.box("flat", q + Vector3(0.05, 0.52, 0.40), Vector3(0.42, 0.42, 0.02), Color(0.22, 0.22, 0.24), "f")
	_dress(L, ref, top, shop or own.size() > 0, bays, bw, balc, trim, col, sd, style in [0, 7])
	if style in [0, 1, 7]: Regional.dress(self, L, top - ref, shop or own.size() > 0, bays, bw, sd, col, trim, style != 1)
	if L > 5: detail.box("flat", Vector3(L / 2 - 0.3, (top - ref) / 2 + (1.6 if shop else 0.0), 0.06), Vector3(0.10, top - ref - (3.2 if shop else 0.0), 0.10), Color(0.52, 0.50, 0.47), "flr")
	base.xf = Transform3D(); detail.xf = base.xf
## What stands before a house door: a kolam drawn with rice flour in the south, slippers, flower pots, a tulsi stand, water pots. Small things cast no shadow and end early.
const HOT := ["Delhi", "Rajasthan", "Uttar Pradesh", "Punjab", "Haryana", "Gujarat", "Madhya Pradesh", "Maharashtra", "Bihar", "Telangana", "Jharkhand", "Chhattisgarh", "Odisha"]      # dry heat: water coolers before the windows
const SOUTH := ["Tamil Nadu", "Puducherry", "Kerala", "Andhra Pradesh", "Telangana", "Karnataka"]
## A platform before a door, in the space of the front: it stands on the ground however the street falls, has steps when it is high, and carries whoever walks on it.
## Where people walk along the street there is none. y: its top above the floor of the house.
func porch(x: float, w: float, z: float, y: float, c: Color, mat := "plaster", door_x := 0.0, most := 1.3) -> bool:
	var lo := INF; var hi := -INF
	for k in 3:
		var p := base.xf * Vector3(x - w / 2 + w * k / 2.0, 0, z + 0.05); var paved := false
		if P.on_road(O + p, 1.25): var e := P.nearest(O + p, 9, 2); paved = e[0] >= 0 and P.epaved(e[0])
		if P.on_road(O + p, 1.25 if paved else 0.1): return false
		var g: float = H(p.x, p.z) - base.xf.origin.y; lo = minf(lo, g); hi = maxf(hi, g)
	if y - lo > most or hi > y + 0.05: return false
	_slab(Vector3(x, 0, z / 2), w, z, y, lo - 0.25, c, mat); var dp := base.xf * Vector3(door_x, 0, z + 0.3); var dy: float = H(dp.x, dp.z) - base.xf.origin.y; var n := ceili((y - dy) / 0.19) - 1
	for i in n:
		var sz := z + 0.14 + i * 0.28; var sp := base.xf * Vector3(door_x, 0, sz + 0.14); if P.on_road(O + sp, 0.05): break
		_slab(Vector3(door_x, 0, sz), 1.3, 0.28, y - (i + 1) * (y - dy) / (n + 1), dy - 0.3, c.darkened(0.08), mat)
	return true
func _entry(q: Vector3, c: Color) -> void: if not porch(q.x, 1.6, 0.8, 0.16, c, "concrete", q.x, 0.6): base.box("concrete", q + Vector3(0, 0.02, 0.15), Vector3(1.3, 0.28, 0.3), c, "ftlr")
func _slab(p: Vector3, w: float, z: float, y: float, y0: float, c: Color, mat: String) -> void:
	base.box(mat, Vector3(p.x, (y + y0) / 2, p.z), Vector3(w, y - y0, z), c, "flrt"); solid(Vector3(p.x, (y + y0) / 2, p.z), Vector3(w, y - y0, z))
	var A := base.xf * Vector3(p.x - w / 2, y, p.z + z / 2); var B := base.xf * Vector3(p.x + w / 2, y, p.z + z / 2); var C := base.xf * Vector3(p.x + w / 2, y, p.z - z / 2); var D := base.xf * Vector3(p.x - w / 2, y, p.z - z / 2); floor_.append_array([A, C, B, A, D, C])
## A post nobody walks through: four thin walls in the hull of the house.
func post(x: float, z: float, y: float, t: float, r := 0.10) -> void:
	var q := [Vector3(x - r, 0, z - r), Vector3(x + r, 0, z - r), Vector3(x + r, 0, z + r), Vector3(x - r, 0, z + r)]
	for i in 4: var a: Vector3 = base.xf * (q[i] + Vector3.UP * y); var b: Vector3 = base.xf * (q[(i + 1) % 4] + Vector3.UP * y); var u := Vector3.UP * t; hull.append_array([a, b + u, b, a, a + u, b + u])
func _doorstep(q: Vector3, sd: int, L: float, bays: int) -> void:
	entries.append(base.xf * q); var at := base.xf * (q + Vector3(0, 0, 1.55)); if P.on_road(O + at, 0.25): return
	var o := base.xf; var y: float = H(at.x, at.z) - o.origin.y + (0.155 if P.on_road(O + at, 1.7) else 0.02); if absf(y) > 0.7: return
	var g := q + Vector3(0, y, 0); var k := sd % 7
	if P.head.state in SOUTH and k != 3: var z := 0.42 + 0.10 * (sd % 3); detail.quad("kolam", g + Vector3(-z, 0.012, 1.55 + z), g + Vector3(z, 0.012, 1.55 + z), g + Vector3(z, 0.012, 1.55 - z), g + Vector3(-z, 0.012, 1.55 - z), Color(1, 1, 1) if sd % 4 else Color(1.0, 0.72, 0.80))
	for i in sd % 4: var x := 0.98 + 0.26 * i; var c: Color = [Color(0.35, 0.20, 0.12), Color(0.10, 0.10, 0.11), Color(0.15, 0.28, 0.55), Color(0.62, 0.12, 0.14)][(sd + i) % 4]; for s in 2: detail.box("flat", _down(g + Vector3(x + s * 0.11, 0, 0.42 + 0.05 * s)) + Vector3(0, 0.025, 0), Vector3(0.085, 0.03, 0.25), c, "ftlr")
	if bays < 2 and L < 4.2: return
	if k in [0, 2, 5]:      # flower pots along the wall
		for i in 1 + sd % 3:
			var x := -1.10 - 0.42 * i; if x < -L / 2 + 0.25: break
			if (sd + i) % 4 == 1: var pv := _down(g + Vector3(x, 0, 0.34)); add("pot_a" if i % 2 == 0 else "pot_b", o * pv, sd * 1.7 + i, 0.55 if i % 2 == 0 else 1.5); continue
			var v := _down(g + Vector3(x, 0, 0.30)); var r_ := 0.13 + 0.02 * ((sd + i) % 3); detail.lathe("paint", v, [Vector2(r_ * 0.70, 0), Vector2(r_, r_ * 1.7), Vector2(r_ * 1.12, r_ * 1.75), Vector2(r_ * 1.12, r_ * 2.0)], 9, [Color(0.60, 0.27, 0.15), Color(0.86, 0.84, 0.78), Color(0.18, 0.36, 0.52)][(sd + i) % 3]); add("bougain", o * (v + Vector3(0, r_ * 1.9, 0)), sd + i, 0.17 + 0.05 * ((sd + i) % 3))
	if k == 1 and L > 5.0: var t := _down(g + Vector3(minf(1.75, L / 2 - 0.4), 0, 0.55)); detail.box("paint", t + Vector3(0, 0.12, 0), Vector3(0.52, 0.24, 0.52), Color(0.80, 0.30, 0.18), "ftlrb"); detail.box("paint", t + Vector3(0, 0.46, 0), Vector3(0.36, 0.46, 0.36), Color(0.93, 0.80, 0.42), "ftlrb"); detail.box("paint", t + Vector3(0, 0.72, 0), Vector3(0.44, 0.08, 0.44), Color(0.80, 0.30, 0.18), "ftlrb"); add("bougain", o * (t + Vector3(0, 0.72, 0)), sd, 0.24)      # tulsi
	if k in [3, 4, 6]: for i in 1 + sd % 3: var x := 1.42 + 0.34 * i; if x < L / 2 - 0.2: detail.lathe("gloss", _down(g + Vector3(x, 0, 0.34)), [Vector2(0.09, 0), Vector2(0.16, 0.10), Vector2(0.16, 0.20), Vector2(0.07, 0.29), Vector2(0.09, 0.34)], 10, [Color(0.85, 0.35, 0.10), Color(0.12, 0.42, 0.62), Color(0.16, 0.52, 0.26), Color(0.72, 0.12, 0.30)][(sd + i) % 4])
	if sd % 5 < 2 and P.head.state in HOT and L > 4.6 and not k in [0, 2, 5]: _cooler(_down(g + Vector3(maxf(-1.45, -L / 2 + 0.45), 0, 0.42)), sd)
## Sets a small thing on the ground right below it, in the space of the front: the street may fall along the wall.
func _down(v: Vector3) -> Vector3: var w: Vector3 = base.xf * v; return Vector3(v.x, H(w.x, w.z) - base.xf.origin.y + (0.155 if P.on_road(O + w, 1.7) else 0.02), v.z)
## A water cooler on an iron stand: tin box, straw behind slats, a brass tap. One or two drinking water cans stand below it.
func _cooler(q: Vector3, sd: int) -> void:
	var c: Color = [Color(0.78, 0.79, 0.76), Color(0.62, 0.70, 0.74), Color(0.80, 0.76, 0.64)][sd % 3]; var iron := Color(0.20, 0.17, 0.15); var y := 0.62
	for x in [-0.30, 0.30]: for z in [-0.20, 0.20]: detail.box("metal", q + Vector3(x, y / 2, z), Vector3(0.035, y, 0.035), iron, "fblr")
	detail.box("metal", q + Vector3(0, 0.16, 0.20), Vector3(0.60, 0.03, 0.03), iron, "ftd"); base.box("paint", q + Vector3(0, y + 0.40, 0), Vector3(0.70, 0.80, 0.50), c, "flrt"); detail.box("flat", q + Vector3(0, y + 0.45, 0.256), Vector3(0.54, 0.52, 0.01), Color(0.52, 0.40, 0.20), "f")
	for i in 6: detail.box("paint", q + Vector3(0, y + 0.235 + i * 0.086, 0.272), Vector3(0.56, 0.030, 0.022), c.darkened(0.12), "ft")
	for s in [-1.0, 1.0]: detail.box("flat", q + Vector3(s * 0.353, y + 0.45, 0), Vector3(0.008, 0.52, 0.36), Color(0.45, 0.34, 0.17), "l" if s < 0 else "r"); for i in 6: detail.box("paint", q + Vector3(s * 0.362, y + 0.235 + i * 0.086, 0), Vector3(0.02, 0.030, 0.38), c.darkened(0.12), "lrt")
	detail.box("paint", q + Vector3(0.20, y + 0.07, 0.275), Vector3(0.05, 0.04, 0.05), Color(0.72, 0.58, 0.22), "flrtd"); solid(q + Vector3(0, 0.7, 0), Vector3(0.70, 1.4, 0.50))
	var can := [Vector2(0.135, 0), Vector2(0.14, 0.05), Vector2(0.14, 0.33), Vector2(0.06, 0.41), Vector2(0.032, 0.43), Vector2(0.032, 0.48), Vector2(0, 0.48)]
	for i in 1 + sd % 2: detail.lathe("gloss", q + Vector3(-0.14 + i * 0.30, 0.02, -0.02), can, 12, Color(0.42, 0.68, 0.86))
## What makes a flat wall look built and lived in: floor edges, corner piers, window cages, cable bundles, meter boxes, posters, painted advertisements and dishes.
func _dress(L: float, ref: float, top: float, shop: bool, bays: int, bw: float, balc: int, trim: Color, col: Color, sd: int, flat: bool) -> void:
	var h := top - ref; var fl := int((h + 0.1) / FH); var edge := trim.lerp(col, 0.35)
	for f in range(1, fl + 1 if flat else fl): base.box("concrete", Vector3(0, f * FH + (0.07 if f < fl else 0.02), 0.07), Vector3(L + 0.12, 0.17 if f < fl else 0.24, 0.16 if f < fl else 0.30), edge, "ftdlr")
	if flat: base.box("concrete", Vector3(0, h + 0.88, -0.04), Vector3(L + 0.14, 0.09, 0.30), edge, "ftdlr")
	if flat and sd % 3 and L > 4.5: for s in [-1, 1]: base.box("plaster", Vector3(s * (L / 2 - 0.17), h / 2 + (FH / 2 if shop else 0.0), 0.05), Vector3(0.34, h - (FH if shop else 0.0), 0.12), col.lightened(0.10) if sd % 2 else col.darkened(0.16), "flr")
	var iron := [Color(0.10, 0.10, 0.11), Color(0.80, 0.80, 0.76), Color(0.12, 0.22, 0.20)][sd % 3] as Color
	for f in range(1 if shop else 0, fl):      # window cages: they stand out from the wall and throw real shadows
		for i in bays:
			if (sd + i * 5 + f * 3) % 5 > 1 or (f == 0 and i == int(bays * 0.5)) or (f > 0 and balc < 2 and (i + balc) % 2 == 0 and bw > 2.3) or (sd + i * 7 + f * 13) % 6 == 0 or bw < 2.2: continue
			var q := Vector3(-L / 2 + (i + 0.5) * bw, f * FH, 0); for k in 3: detail.box("metal", q + Vector3(0, 1.02 + k * 0.66, 0.30), Vector3(1.46, 0.03, 0.03), iron, "ftd"); for s in [-0.73, 0.73]: detail.box("metal", q + Vector3(s, 1.02 + k * 0.66, 0.15), Vector3(0.03, 0.03, 0.30), iron, "tlr")
			for k in 9: var x := -0.72 + k * 0.18; detail.quad("metal", q + Vector3(x, 1.02, 0.31), q + Vector3(x + 0.022, 1.02, 0.31), q + Vector3(x + 0.022, 2.34, 0.31), q + Vector3(x, 2.34, 0.31), iron)
			if (sd + f) % 3 == 0: for k in 2: detail.box("flat", q + Vector3(-0.35 + k * 0.6, 1.14, 0.18), Vector3(0.2, 0.2, 0.18), Color(0.56, 0.26, 0.15), "ftlr"); add("bougain", detail.xf * (q + Vector3(-0.35 + k * 0.6, 1.02, 0.18)), k, 0.2)
	if L > 3.5:      # cables along the front, and the meter board they end in
		var y := FH - 0.18 if not shop else FH + 1.62; var n := int(L / 2.4) + 1
		for c in 2: for k in n: var a := -L / 2 + L * k / n; var b := -L / 2 + L * (k + 1) / n; var m := (a + b) / 2; for s in [[a, m, 0.0, -0.10], [m, b, -0.10, 0.0]]: detail.quad("wire", Vector3(s[0], y + s[2] - c * 0.07, 0.19), Vector3(s[1], y + s[3] - c * 0.07, 0.19), Vector3(s[1], y + s[3] + 0.028 - c * 0.07, 0.19), Vector3(s[0], y + s[2] + 0.028 - c * 0.07, 0.19), Color(0.06, 0.06, 0.07))
	if not shop and L > 4.5: var mx := -L / 2 + (int(bays * 0.5) + 0.5) * bw + 1.0; detail.box("flat", Vector3(mx, 1.55, 0.07), Vector3(0.42, 0.55, 0.12), Color(0.42, 0.44, 0.42), "ftdlr"); detail.box("flat", Vector3(mx, 1.62, 0.135), Vector3(0.18, 0.16, 0.01), Color(0.72, 0.76, 0.74), "f"); detail.box("flat", Vector3(mx, 2.3, 0.04), Vector3(0.04, 0.95, 0.04), Color(0.30, 0.30, 0.30), "flr")
	if not shop and sd % 3 == 0 and bays > 1:      # posters pasted in a row next to a window
		var x0 := -L / 2 + 0.25
		for k in 1 + sd % 4:
			if x0 + k * 0.5 > -L / 2 + bw * 0.5 - 0.72: break
			var u := (sd + k / 2) % 3; var t := sin(sd * 1.7 + k * 2.3) * 0.035
			detail.quad("signs", Vector3(x0 + k * 0.5, 0.75 + t, 0.125), Vector3(x0 + 0.46 + k * 0.5, 0.75 - t, 0.125), Vector3(x0 + 0.46 + k * 0.5, 1.44 - t, 0.125), Vector3(x0 + k * 0.5, 1.44 + t, 0.125), Color.WHITE, Color(0, 0, 0, 0), Rect2(0.5 + u * 0.0859, 0.876, 0.0830, 0.123))
	if fl >= 3 and L > 9 and sd % 5 == 0 and not shop:      # an advertisement board between two floors
		var g := sd % 16; var w := minf(L - 2.0, 7.0); detail.box("flat", Vector3(0, FH * 2 - 0.02, 0.22), Vector3(w + 0.1, w * 0.1875 + 0.1, 0.2), Color(0.14, 0.14, 0.15), "tdlr"); base.quad("signs", Vector3(-w / 2, FH * 2 - w * 0.094, 0.33), Vector3(w / 2, FH * 2 - w * 0.094, 0.33), Vector3(w / 2, FH * 2 + w * 0.094, 0.33), Vector3(-w / 2, FH * 2 + w * 0.094, 0.33), Color.WHITE, Color(0, 0, 0, 0), Rect2((g % 2) * 0.5, (g / 2) * 0.09375, 0.5, 0.09375))
	if flat and fl >= 2 and sd % 11 == 3 and L > 9 and P.head.kind == "city":      # a hoarding on the roof
		var w := minf(L - 1.0, 11.0); var y0 := h + 1.3; var hh := w * 0.25; for s in [-0.42, -0.14, 0.14, 0.42]: base.box("metal", Vector3(s * w, y0 + hh / 2 - 0.6, -0.55), Vector3(0.09, hh + 1.3, 0.09), Color(0.30, 0.30, 0.32)); base.quad("metal", Vector3(s * w - 0.04, h, -2.2), Vector3(s * w + 0.04, h, -2.2), Vector3(s * w + 0.04, y0 + hh * 0.8, -0.6), Vector3(s * w - 0.04, y0 + hh * 0.8, -0.6), Color(0.30, 0.30, 0.32))
		base.box("metal", Vector3(0, y0 + hh / 2, -0.47), Vector3(w + 0.12, hh + 0.12, 0.05), Color(0.35, 0.35, 0.36), "btdlr"); base.quad("signs", Vector3(-w / 2, y0, -0.43), Vector3(w / 2, y0, -0.43), Vector3(w / 2, y0 + hh, -0.43), Vector3(-w / 2, y0 + hh, -0.43), Color.WHITE, Color(0, 0, 0, 0), Rect2(0, 0.876, 0.4995, 0.123))
	if flat and sd % 4 == 1: detail.lathe("flat", Vector3(L / 2 - 1.2, h + 1.05, -0.25), [Vector2(0.03, 0.0), Vector2(0.25, 0.05), Vector2(0.40, 0.16)], 10, Color(0.72, 0.72, 0.70))
func _balcony(q: Vector3, w: float, trim: Color, col: Color, sd: int) -> void:
	base.box("concrete", q + Vector3(0, 0.0, 0.55), Vector3(w - 0.12, 0.15, 1.1), trim, "ftdlr"); detail.box("concrete", q + Vector3(0, 2.72, 0.5), Vector3(w - 0.1, 0.09, 1.0), trim, "ftdlr")
	if sd % 5 < 2:
		base.box("plaster", q + Vector3(0, 0.52, 1.05), Vector3(w - 0.12, 0.9, 0.10), col.darkened(0.12), "ftb"); for s in [-1, 1]: base.box("plaster", q + Vector3(s * (w / 2 - 0.11), 0.52, 0.5), Vector3(0.1, 0.9, 1.0), col.darkened(0.12), "tlr")
	else:
		var m := Color(0.14, 0.14, 0.16) if sd % 3 else Color(0.55, 0.58, 0.60); detail.box("metal", q + Vector3(0, 0.98, 1.05), Vector3(w - 0.12, 0.05, 0.05), m, "ftbd"); for s in [-1, 1]: detail.box("metal", q + Vector3(s * (w / 2 - 0.08), 0.98, 0.52), Vector3(0.04, 0.05, 1.05), m, "tlr")
		for k in int(w / 0.30): detail.quad("metal", q + Vector3(-w / 2 + 0.12 + k * 0.30, 0.07, 1.05), q + Vector3(-w / 2 + 0.145 + k * 0.30, 0.07, 1.05), q + Vector3(-w / 2 + 0.145 + k * 0.30, 0.97, 1.05), q + Vector3(-w / 2 + 0.12 + k * 0.30, 0.97, 1.05), m)
	if sd % 4 == 0: for k in 3: detail.box("flat", q + Vector3(-0.8 + k * 0.42, 1.12, 1.03), Vector3(0.22, 0.22, 0.18), Color(0.56, 0.26, 0.15)); add("bougain", detail.xf * (q + Vector3(-0.8 + k * 0.42, 0.98, 1.03)), k, 0.24)
	if sd % 7 == 0: for k in 3: detail.quad("wire", q + Vector3(-0.8 + k * 0.6, 0.35, 1.13), q + Vector3(-0.3 + k * 0.6, 0.35, 1.13), q + Vector3(-0.3 + k * 0.6, 1.0, 1.10), q + Vector3(-0.8 + k * 0.6, 1.0, 1.10), Color.from_hsv(fposmod(sd * 0.13 + k * 0.31, 1.0), 0.6, 0.72))
func _near_at(p: Vector3) -> MeshBuilder:
	var c := Vector2i(floori(p.x / 25.0), floori(p.z / 25.0)); if not near.has(c): near[c] = MeshBuilder.new()
	return near[c]
## A tall picture over the shop: models that are our own figures, names that nobody has. Numbers: fields of assets/posters.jpg.
const POSTER := {"silks": [0, 2, 1], "readymade": [5, 4, 2], "jewel": [1], "salon": [3], "tailor": [6], "mobile": [7], "bags": [2, 6], "footwear": [5, 7], "books": [7]}
## It hangs on brackets in front of the sunshades, which reach out half a metre.
func _poster(x: float, t: String, sd: int) -> void:
	var n: int = POSTER[t][absi(sd) % POSTER[t].size()]; var w := 1.86; var h := 2.48; var y := FH + 0.60
	detail.box("metal", Vector3(x, y + h / 2, 0.53), Vector3(w + 0.10, h + 0.10, 0.07), Color(0.16, 0.16, 0.17), "ftdlr"); for s in [-1.0, 1.0]: detail.box("metal", Vector3(x + s * w * 0.36, y + h * 0.85, 0.25), Vector3(0.04, 0.04, 0.50), Color(0.25, 0.25, 0.26), "tdlr")
	base.quad("posters", Vector3(x - w / 2, y, 0.57), Vector3(x + w / 2, y, 0.57), Vector3(x + w / 2, y + h, 0.57), Vector3(x - w / 2, y + h, 0.57), Color.WHITE, Color(0, 0, 0, 0), Rect2((n % 4) * 0.25, (n / 4) * 0.5, 0.25, 0.5)); posters.append([O + base.xf * Vector3(x, y, 0.57), n])
## One shop: its trade follows from the map, and is never the one of the shop next door. f: the shop you can enter here, if any.
func _shop(W: float, sd: int, col: Color, D: float, f: Dictionary) -> String:
	var here := base.xf.origin; var t: String = Shops.trade_of(f) if not f.is_empty() else ""; var village: bool = P.head.kind in ["village", "hill", "ruins"]
	var nm: Array = Names.take(_names, here + O, false) if t == "" else []; if nm.size() > 0: t = nm[3]
	if t == "":
		var k := absi(hash(Vector2i(roundi(here.x + O.x), roundi(here.z + O.z)))) + sd
		for i in 40:
			t = Shops.STREET[(k + i) % Shops.STREET.size()]
			if (village and t in ["computers", "electronics", "coffee", "fastfood", "jewel", "sports", "bags"]) or _trades.any(func(q): return q[1] == t and q[0].distance_squared_to(here) < 900.0): continue
			break
	_said = nm[0] if nm.size() > 0 else ""; _trades.append([here, t]); var b := _near_at(here); b.xf = base.xf; Shops.build(base, b, W, D, FH, t, col, absi(sd) + absi(roundi(here.x * 3.0)), Hubs.SIGN.get(f.t, Color(0.2, 0.2, 0.25)) if not f.is_empty() else (Shops.NONE if nm.is_empty() else Names.paint_of(nm[0]))); if nm.size() > 0: Names.board(base, W, FH, nm); named += 1
	return t

# --- streets ------------------------------------------------------------------
func _free(x: float, z: float) -> bool:
	if _kept.size() > 0 and Civic.keep(_kept, x + O.x, z + O.z) or Plot.keep(_lots, x + O.x, z + O.z): return false
	var p := Vector2(x, z); for q in _poly: if Geometry2D.is_point_in_polygon(p, q): return false
	return true
func _in(p: Vector3) -> bool: return absf(p.x) <= P.CH / 2 and absf(p.z) <= P.CH / 2
func _streets() -> void:
	var seen := {}; var city: bool = P.head.kind in ["city", "town"]; var c0 := Vector2i(floori((O.x - 50) / 50), floori((O.z - 50) / 50)); var es: Array[int] = []
	for x in 3: for z in 3: for e in P.grid.get(c0 + Vector2i(x, z), []): if not seen.has(e): seen[e] = 1; es.append(e)
	for e in es:
		var cls := P.ecls(e); var L := P.elen[e]; var w := P.ewidth(e); var paved := P.epaved(e); _paved = paved; var rr := RandomNumberGenerator.new(); rr.seed = hash(e) + 7
		if P.ebridge(e): _bridge(e)
		elif P.flats.has(e): _level(e)
		Holes.draw(self, e); if city and not P.ebridge(e): Boulevard.lanes(self, e, L, w); Boulevard.draw(self, e)
		if not P.ebridge(e): SeaRoad.draw(self, e)
		if cls <= 3 and w > 7 and not P.eoneway(e):      # centre line
			for m in range(0, int((L - 6) / 6) + 1): var p: Vector3 = P.along(e, 3 + m * 6.0)[0] - O; if _in(p): _dash(e, 3 + m * 6.0, 2.6, 0.0, 0.07, Color(0.84, 0.82, 0.76))
		if cls <= 2: 
			for m in range(0, int(L / 8)): var p: Vector3 = P.along(e, m * 8.0)[0] - O; if _in(p): _dash(e, m * 8.0, 8.0, w / 2 - 0.35, 0.05, Color(0.78, 0.76, 0.70)); _dash(e, m * 8.0, 8.0, 0.35 - w / 2, 0.05, Color(0.78, 0.76, 0.70))
		if cls <= 3:                                     # zebra crossings at real junctions
			for end in 2:
				if P.nodes[P.enode(e, end)].size() < 3 or L < 25: continue
				var a := P.along(e, 7.0, 1 if end == 0 else -1); var p: Vector3 = a[0] - O; if not _in(p): continue
				var n := int(w / 0.95); for k in n: _dash(e, (5.6 if end == 0 else L - 8.2), 2.6, -w / 2 + (k + 0.5) * w / n, 0.23, Color(0.80, 0.79, 0.74), detail)
				if paved and not P.ebridge(e): for sd: float in [-1.0, 1.0]: for k in 4:      # posts along the kerb behind the crossing keep bikes off the footpath
					var c := P.along(e, 9.2 + k * 1.5, 1 if end == 0 else -1); var nn: Vector3 = (c[1] as Vector3).cross(Vector3.UP).normalized(); var q: Vector3 = c[0] + nn * sd * (w / 2 + 0.22) - O; if not _in(q) or not _free(q.x, q.z) or P.on_road(O + q, 0.05): continue
					q.y = H(q.x, q.z) + 0.14; add("bollard", q, 0.0, 1, Color.WHITE, Vector3(0.14, 0.8, 0.14))
		if StreetMore.tin(P, e): StreetMore.tin_lane(self, e, L, w)
		if P.ebridge(e) or cls > 6: continue
		if city: Civic.drains(self, e, L, w, cls, paved)
		StreetMore.dress(self, e, L, w, cls, paved, city)
		var lamp := cls <= 5 and (paved or city); var s0 := rr.randf_range(3, 16); var k := 0
		while s0 < L - 3 and (lamp or cls <= 5):         # lamps on one side, power poles with sagging wires on the other
			var a := P.along(e, s0); var t: Vector3 = a[1]; var n := t.cross(Vector3.UP).normalized(); var q: Vector3 = a[0] + n * (w / 2 + 0.55) - O; k += 1
			if lamp and not P.mid.has(e) and _in(q) and _free(q.x, q.z) and not P.on_road(O + q, 0.15): q.y = H(q.x, q.z) + (0.14 if paved else 0.0); add("lamp", q, atan2(-n.x, -n.z), 1, Color.WHITE, Vector3(0.2, 3, 0.2)); lights.append(O + q + Vector3(0, 6.1, 0) - n * 1.7)
			var pq: Vector3 = a[0] - n * (w / 2 + 0.45) - O
			if lamp and P.mid.has(e) and Boulevard.at(P, e, s0).is_empty() and _in(pq) and _free(pq.x, pq.z) and not P.on_road(O + pq, 0.15): pq.y = H(pq.x, pq.z) + (0.14 if paved else 0.0); add("lamp", pq, atan2(n.x, n.z), 1, Color.WHITE, Vector3(0.2, 3, 0.2)); lights.append(O + pq + Vector3(0, 6.1, 0) + n * 1.7)
			if cls >= 3 and _in(pq) and _free(pq.x, pq.z) and not P.on_road(O + pq, 0.15):
				pq.y = H(pq.x, pq.z) + (0.14 if paved else 0.0); add("pole", pq, atan2(-n.x, -n.z), 1, Color.WHITE, Vector3(0.3, 4, 0.3)); var a2 := P.along(e, minf(s0 + 34, L)); var n2: Vector3 = a2[1].cross(Vector3.UP).normalized(); var q2: Vector3 = a2[0] - n2 * (w / 2 + 0.45) - O; q2.y = H(q2.x, q2.z) + 0.1
				if L > 20 and _free(q2.x, q2.z) and not P.on_road(O + q2, 0.15): _wires(pq, q2, n)
			s0 += 34.0
		if city and cls >= 3 and cls <= 6: _edges(e, L, w, cls, paved, rr.randi())
		# parked vehicles, carts and benches
		if cls <= 5 and w >= 5:
			for m in int(L / (26.0 if city else 70.0)):
				var s := rr.randf_range(6, maxf(7, L - 8)); var sd := -1.0 if rr.randf() < 0.5 else 1.0; if P.mid.has(e): sd = -1.0
				var a := P.along(e, s); var t: Vector3 = a[1]; var n := t.cross(Vector3.UP).normalized() * sd; var x := rr.randf(); var p: Vector3 = a[0] + n * (w / 2 - 0.55) - O; if not _in(p): continue
				var yaw := atan2(t.x, t.z) + (PI if sd < 0 else 0.0); p.y = H(p.x, p.z) + 0.04
				if x < 0.62:
					for g in rr.randi_range(1, 4):
						var pp := p + t * g * 0.85 + (n * 0.35 if w < 6.5 else Vector3.ZERO); pp.y = H(pp.x, pp.z) + 0.04; if P.on_road(O + pp, 0.9, e): continue
						add("scooter", pp, yaw + 0.9 + rr.randf_range(-0.1, 0.1), 1, [Color(0.55, 0.05, 0.05), Color(0.08, 0.12, 0.28), Color(0.75, 0.75, 0.72), Color(0.08, 0.08, 0.09), Color(0.08, 0.32, 0.30)][rr.randi() % 5], Vector3(0.6, 1, 1.5))
				elif w >= 7.5 and x < 0.78:
					if not P.on_road(O + p, 1.0, e): add("auto", p - n * 0.25, yaw, 1, Color.WHITE, Vector3(1.3, 1.6, 2.6))
				elif w >= 8 and x < 0.90:
					if not P.on_road(O + p, 1.4, e): add("car", p - n * 0.45, yaw, 1, [Color(0.75, 0.75, 0.73), Color(0.35, 0.04, 0.05), Color(0.25, 0.27, 0.30), Color(0.06, 0.10, 0.22)][rr.randi() % 4], Vector3(1.65, 1.4, 3.8))
				else:
					var q: Vector3 = a[0] + n * (w / 2 + 1.1) - O; if not _free(q.x, q.z) or P.on_road(O + q, 0.6): continue
					q.y = H(q.x, q.z) + (0.15 if paved else 0.02); var tea := rr.randf() < 0.55; add("stall", q, atan2(-n.x, -n.z), 1, Color.WHITE, Vector3(1.8, 2, 1.1)); _put("chair", q + t * 1.7 - n * 0.3, yaw + 0.5 + x); _put("chair", q + t * 2.45 + n * 0.1, yaw - 0.6 + x); _put("crate", q - t * 1.35 + n * 0.1, yaw + x); if tea: _put("crate", q - t * 1.38 + n * 0.12, yaw + x + 0.2, 0.25)
					spots.append(["tea" if tea else "stall", O + q - n * 1.15, atan2(n.x, n.z)]); spots.append(["vendor", O + q + n * 0.75, atan2(-n.x, -n.z)])
		# things people leave along the street
		if cls <= 6 and w >= 4.5 and not P.ebridge(e):
			for m in int(L / (30.0 if city or paved else 85.0)):
				var a := P.along(e, rr.randf_range(6, maxf(7, L - 6))); var t: Vector3 = a[1]; var sd := -1.0 if rr.randf() < 0.5 else 1.0; var n := t.cross(Vector3.UP).normalized() * sd; var q: Vector3 = a[0] + n * (w / 2 + 1.45) - O; var y := atan2(-n.x, -n.z); var pick := rr.randi() % 7
				match pick:
					0, 1: _put("box_a" if pick == 0 else "box_b", q, y, 0.0, Vector3(0.6 if pick == 0 else 0.9, 1.1, 0.4))
					2: _put("tyre", q, y); _put("tyre", q + t * 0.72, y + 0.3)
					3: _put("cement", q, y, 0.0, Vector3(0.6, 0.5, 0.7)); _put("cement", q, y + 0.12, 0.17); _put("cement", q + t * 0.02, y - 0.1, 0.34); _put("cement", q + t * 0.6, y + 0.4)
					4: _put("wood_crate", q, y + PI / 2, 0.0, Vector3(0.55, 0.5, 1.1)); _put("crate", q + t * 1.1, y + 0.3); _put("crate", q + t * 1.12, y + 0.4, 0.25)
					5: _put("trash", q, y); _put("trash", q + t * 0.55 + n * 0.1, y + 2.0)
					6: _put("chair", q, y + 0.2); _put("chair", q + t * 0.8, y - 0.25)
	for b in P.head.stops:      # real bus stops
		var p := Vector3(b[0], b[1], b[2]) - O; if not _in(p) or not _free(p.x, p.z) or P.on_road(O + p, 0.7): continue
		base.xf = Transform3D(Basis(Vector3.UP, b[3]), p + Vector3(0, 0.15, 0)); for x in [-1.6, 1.6]: base.box("metal", Vector3(x, 1.25, -0.55), Vector3(0.09, 2.5, 0.09), Color(0.35, 0.37, 0.40))
		var roof: Color = [Color(0.10, 0.42, 0.20), Color(0.62, 0.16, 0.13), Color(0.12, 0.40, 0.22), Color(0.10, 0.28, 0.52)][absi(int(b[0]) + int(b[2])) % 4]
		for i in 4:      # a roof that curves down over the bench, and a light edge
			var z0 := -0.78 + i * 0.4; var z1 := z0 + 0.4; var y0 := 2.44 + 0.22 * sin(i / 4.0 * PI * 0.62 + 0.35); var y1 := 2.44 + 0.22 * sin((i + 1) / 4.0 * PI * 0.62 + 0.35); base.quad("metal", Vector3(-1.85, y0, z0), Vector3(-1.85, y1, z1), Vector3(1.85, y1, z1), Vector3(1.85, y0, z0), roof); base.quad("metal", Vector3(1.85, y0 - 0.05, z0), Vector3(1.85, y1 - 0.05, z1), Vector3(-1.85, y1 - 0.05, z1), Vector3(-1.85, y0 - 0.05, z0), roof.darkened(0.4))
		base.box("flat", Vector3(0, 2.62, 0.83), Vector3(3.7, 0.22, 0.05), roof.lightened(0.12), "fblrtd"); base.box("flat", Vector3(0, 1.35, -0.58), Vector3(3.1, 1.3, 0.04), Color(0.30, 0.45, 0.52)); base.box("concrete", Vector3(0, 0.44, -0.3), Vector3(2.6, 0.08, 0.42), Color.WHITE, "fblrtd"); for x in [-1.0, 1.0]: base.box("concrete", Vector3(x, 0.2, -0.3), Vector3(0.14, 0.42, 0.36))
		solid(Vector3(0, 1.2, -0.58), Vector3(3.2, 2.4, 0.12)); var f := base.xf.basis.z; spots.append(["bus", O + p + f * 0.7 + Vector3(0, 0.15, 0), b[3]]); spots.append(["bench", O + base.xf * Vector3(-0.6, 0, -0.2), b[3]]); spots.append(["bench", O + base.xf * Vector3(0.6, 0, -0.2), b[3]]); base.xf = Transform3D()
## Along town streets: compound walls in front of open plots, with gates, painted advertisements and creepers over the top, and trees that shade the footpath.
func _edges(e: int, L: float, w: float, cls: int, paved: bool, sd: int) -> void:
	var rr := RandomNumberGenerator.new(); rr.seed = sd; var stops: Array = P.head.stops
	if sd % 4 == 0 and L > 45.0 and w < 13.0 and not P.ebridge(e):      # a festival, a sale: a cloth banner over the road
		var o_ := P.along(e, L * 0.42); var m_: Vector3 = o_[0] - O; var sd_: Vector3 = o_[1].cross(Vector3.UP).normalized() * (w / 2 + 0.65); var A := m_ - sd_; var B := m_ + sd_
		if _in(m_) and _free(A.x, A.z) and _free(B.x, B.z) and not P.on_road(O + A, 0.2) and not P.on_road(O + B, 0.2) and not _near_stop(O + m_, stops, 12.0): A.y = H(A.x, A.z); B.y = H(B.x, B.z); base.xf = Transform3D(); Names.banner(base, P.head.state, A, B, sd / 4); banners += 1; for q in [A, B]: solid(q + Vector3.UP * 1.5, Vector3(0.14, 3.0, 0.14))
	for side in [-1.0, 1.0]:
		var s := rr.randf_range(4.0, 9.0); var run := 0; var col: Color = [Color(0.90, 0.84, 0.66), Color(0.86, 0.86, 0.82), Color(0.80, 0.62, 0.50), Color(0.66, 0.78, 0.76), Color(0.92, 0.74, 0.46)][rr.randi() % 5]; var hh := rr.randf_range(1.35, 1.9)
		while s < L - 9.0:
			var a := P.along(e, s); var b := P.along(e, s + 5.0); var n: Vector3 = a[1].cross(Vector3.UP).normalized() * side; var n2: Vector3 = b[1].cross(Vector3.UP).normalized() * side; var off := w / 2 + (2.75 if paved else 2.1); var p: Vector3 = a[0] + n * off - O; var q: Vector3 = b[0] + n2 * off - O; s += 5.0; run += 1
			var m := (p + q) / 2; if not _in(m): continue
			if rr.randf() < 0.30 and run % 3 == 0 and paved:      # a street tree in its own patch of earth
				var t: Vector3 = a[0] + n * (w / 2 + 1.75) - O
				if _free(t.x, t.z) and not P.on_road(O + t, 0.6) and not _near_stop(O + t, stops, 7.0): t.y = H(t.x, t.z) + 0.05; var k := rr.randf_range(0.55, 0.85); var kind := rr.randi() % 3; var g := _green(rr.randi() % 50); add(["neem", "rain", "neem"][kind], t, rr.randf() * 6.0, k, g, Vector3(0.35, 3, 0.35)); add(["far_neem", "far_rain", "far_neem"][kind], t, rr.randf() * 6.0, k, g); base.xf = Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), t); for z in [-0.6, 0.6]: base.box("concrete", Vector3(0, 0.16, z), Vector3(1.3, 0.24, 0.10), Color(0.75, 0.72, 0.66), "fbtlr"); base.box("concrete", Vector3(z, 0.16, 0), Vector3(0.10, 0.24, 1.1), Color(0.75, 0.72, 0.66), "fbtlr")
			base.xf = Transform3D(); if run % 7 == 6 or P.land_at(m.x + O.x, m.z + O.z) & 15 != 0: continue      # a gateway, or ground that is not a building plot
			var ok := not _near_stop(O + m, stops, 9.0)
			for z in [0.0, 0.5, 1.0]:
				var c := p.lerp(q, z); if P.on_road(O + c, 0.9): ok = false; break
				for y in [0.0, 2.0, 4.5, 7.5]: if not _free(c.x + n.x * y, c.z + n.z * y) or P.on_road(O + c + n * y, 0.3): ok = false
			if not ok: continue
			p.y = H(p.x, p.z); q.y = H(q.x, q.z); if absf(p.y - q.y) > 0.35: continue
			q.y = p.y; var u := Vector3.UP * hh; var i := n * 0.18; var lin := col.darkened(0.12).srgb_to_linear(); lin.a = 0.3 + 0.6 * rr.randf(); var ctr := Vector2(O.x, O.z)
			if side > 0: _wall(walls, p, q, p.y - 0.3, p.y + hh, p.y, lin, 0, ctr, s, 1.8); _wall(walls, q + i, p + i, p.y - 0.3, p.y + hh, p.y, lin, 0, ctr, s, 1.8); base.quad("concrete", p + u - n * 0.05, q + u - n * 0.05, q + i + u + n * 0.05, p + i + u + n * 0.05, Color(0.80, 0.78, 0.72))
			else: _wall(walls, q, p, p.y - 0.3, p.y + hh, p.y, lin, 0, ctr, s, 1.8); _wall(walls, p + i, q + i, p.y - 0.3, p.y + hh, p.y, lin, 0, ctr, s, 1.8); base.quad("concrete", q + u - n * 0.05, p + u - n * 0.05, p + i + u + n * 0.05, q + i + u + n * 0.05, Color(0.80, 0.78, 0.72))
			hull.append_array([p, q, q + u, p, q + u, p + u]); var yaw := atan2(-n.x, -n.z); base.xf = Transform3D(Basis(Vector3.UP, yaw), p + n * 0.09); base.box("plaster", Vector3(0, hh / 2 + 0.05, 0), Vector3(0.34, hh + 0.35, 0.34), col.darkened(0.18), "fblrt", true)
			detail.xf = Transform3D(Basis(Vector3.UP, yaw), (p + q) / 2 - n * 0.02)
			var f := rr.randf(); if f < 0.22: var g := rr.randi() % 16; detail.quad("signs", Vector3(-2.0, hh * 0.32, 0), Vector3(2.0, hh * 0.32, 0), Vector3(2.0, hh * 0.32 + 0.75, 0), Vector3(-2.0, hh * 0.32 + 0.75, 0), Color.WHITE, Color(0, 0, 0, 0), Rect2((g % 2) * 0.5, (g / 2) * 0.09375, 0.5, 0.09375))
			elif f < 0.40:
				for k in 5: var x := -1.6 + k * 0.52; var g := rr.randi() % 3; detail.quad("signs", Vector3(x, 0.55, 0), Vector3(x + 0.46, 0.55, 0), Vector3(x + 0.46, 1.23, 0), Vector3(x, 1.23, 0), Color.WHITE, Color(0, 0, 0, 0), Rect2(0.5 + g * 0.0859, 0.876, 0.0830, 0.123))
			if rr.randf() < 0.35: for k in 3: add("bougain", p.lerp(q, 0.2 + k * 0.3) + n * 0.35 + Vector3.UP * (hh - 0.55), k * 2.0, rr.randf_range(0.6, 1.0))
			elif rr.randf() < 0.45: var kind_: String = ["hibiscus", "marigold", "jasmine"][rr.randi() % 3]; for k in (3 if kind_ == "marigold" else 2):
				var g := p.lerp(q, 0.25 + k * (0.18 if kind_ == "marigold" else 0.42)) - n * 0.42; g.y = H(g.x, g.z) - 0.03; if not P.on_road(O + g, 0.15): add(kind_, g, k * 2.1, rr.randf_range(0.7, 1.05))
			base.xf = Transform3D(); detail.xf = base.xf
func _near_stop(p: Vector3, stops: Array, d: float) -> bool: return stops.any(func(b): return Vector2(b[0] - p.x, b[2] - p.z).length() < d)
func _dash(e: int, s: float, len: float, off: float, hw: float, c: Color, to: MeshBuilder = null) -> void:
	var a := P.along(e, s); var b := P.along(e, s + len); var na: Vector3 = a[1].cross(Vector3.UP).normalized(); var nb: Vector3 = b[1].cross(Vector3.UP).normalized(); var pts := [a[0] + na * (off + hw), b[0] + nb * (off + hw), b[0] + nb * (off - hw), a[0] + na * (off - hw)]
	for i in 4: pts[i] -= O; pts[i].y = H(pts[i].x, pts[i].z) + 0.062
	(to if to else base).quad("lines", pts[3], pts[0], pts[1], pts[2], c)      # seen from above
func _wires(a: Vector3, b: Vector3, n: Vector3) -> void:
	for h in [[7.98, -0.75], [7.98, 0.75], [7.38, 0.0], [6.6, 0.15]]:
		var p: Vector3 = a + Vector3.UP * h[0] + n * h[1]; var q: Vector3 = b + Vector3.UP * h[0] + n * h[1]
		for k in 6: var t0 := k / 6.0; var t1 := (k + 1) / 6.0; var s := 0.9 * 4; var q0 := p.lerp(q, t0) - Vector3.UP * s * t0 * (1 - t0); var q1 := p.lerp(q, t1) - Vector3.UP * s * t1 * (1 - t1); detail.quad("wire", q0, q1, q1 + Vector3.UP * 0.03, q0 + Vector3.UP * 0.03, Color(0.05, 0.05, 0.05))
## Lines, painted kerbs and lamps on a road bridge.
func _deck_things(e: int, a: Vector3, b: Vector3, na: Vector3, nb: Vector3, w: float, run: float) -> void:
	var L := a.distance_to(b); var s0 := run - L; var up := Vector3.UP * 0.085; var s := ceilf(s0 / 6.0) * 6.0
	while s < run:      # the broken line in the middle
		var t0 := (s - s0) / L; var t1 := minf(1.0, t0 + 2.6 / L); var p := a.lerp(b, t0) + up; var q := a.lerp(b, t1) + up; var k := na * 0.07; if t1 - t0 > 0.02: base.quad("lines", p - k, p + k, q + k, q - k, Color(0.86, 0.84, 0.78))
		s += 6.0
	var m := maxi(1, roundi(L / 1.5)); for i in m:      # kerbs in black and yellow
		var dark := (floori((s0 + L * i / m) / 1.5) % 2) == 0; var c := Color(0.07, 0.07, 0.07) if dark else Color(0.88, 0.66, 0.08)
		for sd: float in [-1.0, 1.0]:
			var n0 := na.lerp(nb, float(i) / m) * sd; var n1 := na.lerp(nb, float(i + 1) / m) * sd; var p := a.lerp(b, float(i) / m); var q := a.lerp(b, float(i + 1) / m); var hi := Vector3.UP * 0.30; var p0 := p + n0 * (w - 0.42); var q0 := q + n1 * (w - 0.42); var p1 := p + n0 * (w - 0.18); var q1 := q + n1 * (w - 0.18)
			if [0.0, 1.0].any(func(t): return P.on_road(O + (p0 as Vector3).lerp(q0, t) + n0 * 0.5, -0.1, e, true)): continue
			if sd > 0: base.quad("paint", q0, p0, p0 + hi, q0 + hi, c); base.quad("paint", q0 + hi, p0 + hi, p1 + hi, q1 + hi, c)
			else: base.quad("paint", p0, q0, q0 + hi, p0 + hi, c); base.quad("paint", p0 + hi, q0 + hi, q1 + hi, p1 + hi, c)
	s = ceilf(s0 / 28.0) * 28.0
	while s < run:
		var t := (s - s0) / L; var sd := 1.0 if int(s / 28.0) % 2 == 0 else -1.0; var n := na.lerp(nb, t) * sd; var q := a.lerp(b, t) + n * (w - 0.12)
		if not P.on_road(O + q, 0.2, e, true): _deck = true; add("lamp", q + Vector3.UP * 0.06, atan2(-n.x, -n.z)); _deck = false; lights.append(O + q + Vector3(0, 6.1, 0) - n * 1.6)
		s += 28.0
## A street that crosses the rails on the level where the map had a short bridge.
func _level(e: int) -> void:
	var o := P.ei[e * 8 + 2]; var n := P.ei[e * 8 + 3]; var w := P.ewidth(e) / 2 + 0.2
	for i in range(o, o + n - 1):
		var a := P.ep[i] - O; var b := P.ep[i + 1] - O; if not _in((a + b) / 2): continue
		var na := ((P.ep[i + 1] - P.ep[maxi(i - 1, o)]) * Vector3(1, 0, 1)).normalized().cross(Vector3.UP) * w; var nb := ((P.ep[mini(i + 2, o + n - 1)] - P.ep[i]) * Vector3(1, 0, 1)).normalized().cross(Vector3.UP) * w
		var g := func(p: Vector3) -> Vector3: return Vector3(p.x, P.height(p.x + O.x, p.z + O.z) - O.y + 0.06, p.z)
		base.quad("asphalt" if P.epaved(e) and P.ecls(e) < 9 else "concrete", g.call(a - na), g.call(a + na), g.call(b + nb), g.call(b - nb), Color(0.55, 0.55, 0.56))
func _bridge(e: int) -> void:
	var o := P.ei[e * 8 + 2]; var n := P.ei[e * 8 + 3]; var w := P.ewidth(e) / 2 + 0.3; var big := P.ecls(e) < 9; var run := 0.0
	for i in range(o, o + n - 1):
		run += Vector2(P.ep[i].x - P.ep[i + 1].x, P.ep[i].z - P.ep[i + 1].z).length(); var a := P.ep[i] - O; var b := P.ep[i + 1] - O; if not _in((a + b) / 2): continue
		Flyover.build(self, e, P.ep[i], P.ep[i + 1], run - Vector2(P.ep[i].x - P.ep[i + 1].x, P.ep[i].z - P.ep[i + 1].z).length())
		var na := ((P.ep[i + 1] - P.ep[maxi(i - 1, o)]) * Vector3(1, 0, 1)).normalized().cross(Vector3.UP); var nb := ((P.ep[mini(i + 2, o + n - 1)] - P.ep[i]) * Vector3(1, 0, 1)).normalized().cross(Vector3.UP); var u := Vector3(0, 0.06, 0); var A := a + na * w + u; var B := b + nb * w + u; var D := b - nb * w + u; var E := a - na * w + u; var dn := Vector3(0, 0.7 if big else 0.3, 0)
		base.quad("asphalt" if big else "concrete", E, A, B, D, Color(0.36, 0.36, 0.38) if big else Color(0.55, 0.55, 0.56)); base.quad("concrete", A - dn, B - dn, B, A); base.quad("concrete", D - dn, E - dn, E, D); base.quad("concrete", B - dn, A - dn, E - dn, D - dn, Color(0.5, 0.5, 0.5)); floor_.append_array([A, E, D, A, D, B, A, D, E, A, B, D])
		if big: _deck_things(e, a, b, na, nb, w, run)
		for s in [[B, A, nb, na], [E, D, -na, -nb]]:
			if P.sunk.has(e) and RailOver.rail(P, O + (s[0] + s[1]) / 2, 4.2): continue      # the rails run through here
			if [0.0, 0.25, 0.5, 0.75, 1.0].any(func(t): return P.on_road(O + s[0].lerp(s[1], t), -0.1, e, true)): continue      # no wall across a street that joins the bridge
			var h := Vector3(0, 0.95, 0); base.quad("plaster", s[1], s[0], s[0] + h, s[1] + h, Color(0.86, 0.84, 0.76)); base.quad("plaster", s[0] - s[2] * 0.2, s[1] - s[3] * 0.2, s[1] - s[3] * 0.2 + h, s[0] - s[2] * 0.2 + h, Color(0.86, 0.84, 0.76)); base.quad("concrete", s[1] + h, s[0] + h, s[0] - s[2] * 0.2 + h, s[1] - s[3] * 0.2 + h, Color(0.7, 0.68, 0.62)); hull.append_array([s[0], s[1], s[1] + h, s[0], s[1] + h, s[0] + h])

func _plants() -> void:
	var s := P.span("tree", C)
	for i in range(s.x, s.x + s.y):
		var o := i * 5; var t := int(P.trees[o + 3]); var k := P.trees[o + 4]; if k <= 0: continue
		var p := Vector3(P.trees[o], P.trees[o + 1], P.trees[o + 2]) - O; var yaw := fposmod(p.x * 7.3, TAU)
		if t == 6 and P.on_road(O + p, 1.6 * k): continue
		if t == 6: add("boulder_a" if i % 3 else "boulder_b", p - Vector3(0, 0.18 * k, 0), yaw, k * (0.9 if i % 3 else 2.4), Color.WHITE.darkened(fposmod(i * 0.37, 0.25)), Vector3(1.7, 1.15, 2.0) * k * 0.9); continue
		if P.on_road(O + p, 0.35): continue
		add(["neem", "rain", "palm", "oak", "jack"][t], p, yaw, k, _green(i), Vector3(0.45, 3, 0.45)); if t != 3 or i % 3 == 0: add(["far_neem", "far_rain", "far_palm", "far_oak", "far_neem"][t], p, yaw, k, _green(i))
	var kind := P.land_at(O.x, O.z) & 15; var n := {"village": 22, "hill": 18, "ruins": 16, "town": 6, "city": 3}[P.head.kind] as int
	for i in n:
		var x := r.randf_range(-48, 48); var z := r.randf_range(-48, 48); var l := P.land_at(x + O.x, z + O.z); if l in [3, 5, 8] or l > 15 or not _free(x, z) or P.nearest(O + Vector3(x, 0, z), 10, 0)[2] < 5: continue
		if P.sea and H(x, z) < 0.5 or Sea.kind == 2 and Sea.depth(O + Vector3(x, 0, z)) > -0.2: continue      # ferns and bushes do not grow in the sea
		var p := Vector3(x, H(x, z) - 0.03, z); var u := r.randf(); if u < 0.5: add("shrub_a", p, u * 60, r.randf_range(0.6, 1.15), _green(i))
		elif u < 0.8: for m in 4: var q := p + Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)); q.y = H(q.x, q.z); add("fern", q, m * 2.0, r.randf_range(1.2, 2.2), _green(i))
		elif u < 0.9:
			add(["hibiscus", "marigold", "jasmine"][i % 3], p, u * 60, r.randf_range(0.8, 1.25))
			for m in 5: var q := p + Vector3(cos(m * 2.4 + u * 9.0), 0, sin(m * 2.4 + u * 9.0)) * (0.7 + 0.28 * m); q.y = H(q.x, q.z) - 0.02; add(["periwinkle", "gazania", "sorrel"][(i + m / 3) % 3], q, m * 2.0, 0.95 + 0.14 * (m % 4))      # wild flowers around it
		else: add("rock", p, u * 60, r.randf_range(1.0, 3.5))
	# banana clumps behind houses and along fields, where it is warm and wet enough; dice of their own, so that all other plants stay where they were
	if P.head.state in ["Rajasthan", "Ladakh", "Himachal Pradesh", "Delhi", "Haryana", "Punjab", "Jammu and Kashmir", "Uttarakhand"] or P.head.kind in ["ruins", "island"]: return
	var d := RandomNumberGenerator.new(); d.seed = hash(C) + 77
	for i in {"village": 9, "hill": 4, "town": 4, "city": 2}.get(P.head.kind, 2) as int:
		var x := d.randf_range(-46, 46); var z := d.randf_range(-46, 46); var l := P.land_at(x + O.x, z + O.z); if l in [3, 5, 8] or l > 15 or not _free(x, z) or P.nearest(O + Vector3(x, 0, z), 10, 0)[2] < 4 or H(x, z) < 1.2 and P.sea or Sea.kind == 2 and Sea.depth(O + Vector3(x, 0, z)) > -0.3: continue
		for j in 1 + d.randi() % 3: var q := Vector3(x + j * 1.9, 0, z + sin(j * 2.0) * 0.9); q.y = H(q.x, q.z) - 0.02; if _free(q.x, q.z) and _free(q.x + 2.2, q.z) and _free(q.x - 2.2, q.z) and _free(q.x, q.z + 2.2) and _free(q.x, q.z - 2.2) and not P.on_road(O + q, 1.2): add("banana", q, d.randf() * TAU, d.randf_range(0.85, 1.25), _green(i), Vector3(0.3, 1.6, 0.3))
