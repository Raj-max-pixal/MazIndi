class_name MapView extends Control
## The street layer of the big map: every road, house and street name of the place. The drawing is prepared beside the game (a second thread) and
## then only moved and scaled, so dragging costs nothing; while a new one is prepared the old one stays on the screen.
var main: Node
var at := Vector2.ZERO           # map metres in the middle of the view
var zoom := 0.35                 # pixels per metre
var under := true                # kept for older callers
const LAND := [Color("f3efe6"), Color("d3e8c6"), Color("b9dfae"), Color("cde8bd"), Color("dcebc0"), Color("fbf0cf"), Color("e4e1dc"), Color("eceae6"), Color("a5d2e8"), Color("cfe9c2")]
const COLS := [Color("e2ddd3"), Color("e6d3c8"), Color("d6d6da"), Color("dfdcf0"), Color("d6ebdb"), Color("f3e0bd"), Color("ddd3c2"), Color("dedad2")]
const EDGE := 0.35               # how much more than the view is drawn, on each side
static var _pic := {}
var _mi := MeshInstance2D.new()
var _nm := Control.new()
var _have := {}                  # the drawing on the screen: {at, zoom, lo, hi, names}
var _job := -1
var _out := {}                   # written by the thread, read when it is done
var _stop := false
func _ready() -> void:
	clip_contents = true; mouse_filter = Control.MOUSE_FILTER_IGNORE; var p: Vector3 = main.player.global_position; at = Vector2(p.x, p.z); add_child(_mi); add_child(_nm); _nm.mouse_filter = Control.MOUSE_FILTER_IGNORE; _nm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _nm.draw.connect(_names)
func _exit_tree() -> void: _stop = true; if _job >= 0: WorkerThreadPool.wait_for_task_completion(_job); _job = -1
func to(x: float, z: float) -> Vector2: return (Vector2(x, z) - at) * zoom + size / 2
## After every change of the view.
func moved() -> void: _place(); _ask(); queue_redraw(); _nm.queue_redraw()
func busy() -> bool: return _job >= 0
func _place() -> void:
	_mi.visible = not _have.is_empty(); if not _mi.visible: return
	_mi.position = ((_have.at as Vector2) - at) * zoom + size / 2; _mi.scale = Vector2.ONE * (zoom / float(_have.zoom))
func _ask() -> void:
	if _job >= 0 or not visible or size.x < 8.0: return
	var half := size / 2 / zoom; var lo := (at - half).clampf(-World.P.R, World.P.R); var hi := (at + half).clampf(-World.P.R, World.P.R)
	if not _have.is_empty():
		var k: float = zoom / float(_have.zoom); if k > 0.84 and k < 1.19 and lo.x >= _have.lo.x and lo.y >= _have.lo.y and hi.x <= _have.hi.x and hi.y <= _have.hi.y: return
	_out = {}; _job = WorkerThreadPool.add_task(_work.bind(World.P, at, zoom, half * (1.0 + EDGE * 2.0)), true, "map")
func _process(_dt: float) -> void:
	if _job < 0 or not WorkerThreadPool.is_task_completed(_job): return
	WorkerThreadPool.wait_for_task_completion(_job); _job = -1; if not _out.has("at"): return
	if _out.has("pic"): _pic.clear(); _pic[_out.id] = ImageTexture.create_from_image(_out.pic)
	var m := ArrayMesh.new(); if (_out.ti as PackedInt32Array).size() > 0: var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = _out.tp; A[Mesh.ARRAY_COLOR] = _out.tc; A[Mesh.ARRAY_INDEX] = _out.ti; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	_mi.mesh = m; _have = {"at": _out.at, "zoom": _out.zoom, "lo": _out.lo, "hi": _out.hi, "names": _out.names}; _out = {}; moved()
func _draw() -> void:
	var P := World.P; var r := Rect2(to(-P.R, -P.R), Vector2.ONE * 2 * P.R * zoom)
	if _pic.has(P.id): draw_texture_rect(_pic[P.id], r, false)
	else: draw_rect(r, LAND[0])
func _names() -> void:
	if zoom <= 0.8 or _have.is_empty(): return
	var taken: Array[Rect2] = []; var f := Style.font(false, 700); var n := 0
	for q in _have.names:
		var s := to(q[1].x, q[1].y); if s.x < 40 or s.y < 20 or s.x > size.x - 40 or s.y > size.y - 10 or q[3] * zoom < 60: continue
		var w: float = f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x; var rc := Rect2(s - Vector2(w / 2, 8), Vector2(w, 16)); var hit := false; for t in taken: if t.intersects(rc): hit = true; break
		if hit: continue
		taken.append(rc); n += 1; _nm.draw_set_transform(s, q[2]); _nm.draw_string_outline(f, Vector2(-w / 2, 5), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color(Style.CREAM, 0.95)); _nm.draw_string(f, Vector2(-w / 2, 5), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Style.INK); if n > 90: break
	_nm.draw_set_transform(Vector2.ZERO)
# ---- on the second thread: only reads the place, writes only to these and to _out ----
var _tp := PackedVector2Array()
var _tc := PackedColorArray()
var _ti := PackedInt32Array()
func _fill(p: PackedVector2Array, t: PackedInt32Array, c: Color) -> void:
	var b := _tp.size(); _tp.append_array(p); for i in p.size(): _tc.append(c)
	for i in t: _ti.append(b + i)
func _band(p: PackedVector2Array, c: Color, w: float) -> void:
	for i in p.size() - 1:
		var d := (p[i + 1] - p[i]).normalized() * w * 0.5; var n := d.orthogonal(); var e := d * 0.4; var b := _tp.size()
		_tp.append(p[i] - e + n); _tp.append(p[i + 1] + e + n); _tp.append(p[i + 1] + e - n); _tp.append(p[i] - e - n); for j in 4: _tc.append(c)
		_ti.append(b); _ti.append(b + 1); _ti.append(b + 2); _ti.append(b); _ti.append(b + 2); _ti.append(b + 3)
func _work(P: Place, a: Vector2, zm: float, half: Vector2) -> void:
	_tp = PackedVector2Array(); _tc = PackedColorArray(); _ti = PackedInt32Array(); var lo := a - half; var hi := a + half; var o := {"id": P.id, "zoom": zm, "lo": lo, "hi": hi}
	if not _pic.has(P.id):
		var raw := PackedByteArray(); raw.resize(P.N * P.N * 3); var C := []; for c: Color in LAND + [Color("8ec6e6")]: C.append([c.r8, c.g8, c.b8])
		for k in P.N * P.N:
			var c: Array = C[10] if P.sea and P.h[k] < -0.1 else C[mini(P.land[k] & 15, 9)]; raw[k * 3] = c[0]; raw[k * 3 + 1] = c[1]; raw[k * 3 + 2] = c[2]
		o["pic"] = Image.create_from_data(P.N, P.N, false, Image.FORMAT_RGB8, raw)
	if zm > 0.55:
		var c0 := P.chunk_of(Vector3(lo.x, 0, lo.y)); var c1 := P.chunk_of(Vector3(hi.x, 0, hi.y))
		for x in range(maxi(c0.x, 0), mini(c1.x, P.nc - 1) + 1):
			for z in range(maxi(c0.y, 0), mini(c1.y, P.nc - 1) + 1):
				if _stop: return
				var sp := P.span("bld", Vector2i(x, z))
				for q in range(sp.x, sp.x + sp.y):
					var pts := PackedVector2Array(); for i in range(P.bi[q * 6], P.bi[q * 6] + P.bi[q * 6 + 1]): pts.append((Vector2(P.bv[i].x, P.bv[i].y) - a) * zm)
					var col: Color = COLS[clampi(P.bi[q * 6 + 3], 0, 7)]; _fill(pts, Geometry2D.triangulate_polygon(pts), col)
					if zm > 1.2: pts.append(pts[0]); _band(pts, col.darkened(0.16), 1.0)
	var see := PackedInt32Array(); var names := []; var said := {}
	for e in P.elen.size():
		var k := P.ecls(e); if k > 8 and zm < 0.5: continue
		var m := P.ep[P.ei[e * 8 + 2]]; if m.x < lo.x - P.elen[e] or m.x > hi.x + P.elen[e] or m.z < lo.y - P.elen[e] or m.z > hi.y + P.elen[e]: continue
		see.append(e); if zm < 0.65 or P.elen[e] * zm < 50: continue
		var n := P.ename(e); if n == "" or said.get(n, 0) > 2: continue
		said[n] = said.get(n, 0) + 1; var q: Array = P.along(e, P.elen[e] / 2); var ang := atan2(q[1].z, q[1].x); if absf(ang) > PI / 2: ang += PI
		names.append([n, Vector2(q[0].x, q[0].z), ang, P.elen[e]])
	for pass_ in 2:
		for e in see:
			if _stop: return
			var k := P.ecls(e); if pass_ == 0 and (zm <= 0.4 or k > 8): continue
			var f := P.ei[e * 8 + 2]; var pts := PackedVector2Array(); for i in range(f, f + P.ei[e * 8 + 3]): pts.append((Vector2(P.ep[i].x, P.ep[i].z) - a) * zm)
			var w := maxf(P.ewidth(e) * zm, 3.0 if k <= 2 else (1.8 if k <= 5 else 1.0))
			if pass_ == 0: _band(pts, (Color("e0a63a") if k <= 2 else Color("b9b6b0")), w + 2.0)
			else: _band(pts, Color("ffdd85") if k <= 2 else (Color.WHITE if k <= 8 else Color("e3dccd")), w)
	for i in range(0, P.apron.size() - 2, 3):
		var t := PackedVector2Array(); for j in 3: t.append((Vector2(P.apron[i + j].x, P.apron[i + j].z) - a) * zm)
		if absf((t[1] - t[0]).cross(t[2] - t[0])) > 0.5: _fill(t, PackedInt32Array([0, 1, 2]), Color("8c8f96"))
	for l in P.head.get("rails", []):
		var pts := PackedVector2Array(); for i in range(0, l.p.size(), 3): pts.append((Vector2(l.p[i], l.p[i + 2]) - a) * zm)
		if pts.size() > 1: _band(pts, Color("2b2530") if l.k == "rail" else Color("7a3fa0"), 4.0); _band(pts, Color("f2f2f2") if l.k == "rail" else Color("d8b8f0"), 1.5)
	o["tp"] = _tp; o["tc"] = _tc; o["ti"] = _ti; o["names"] = names; o["at"] = a; _out = o
## The start of a mission: a yellow drop with "!" and its name. Later steps keep only the ring.
static func mission_mark(c: Control, main: Node, s: Vector2, k: float) -> void:
	var M: Missions = main.missions; if GameState.step > 0 or M.mission().is_empty() or not M.here(M.step()): return
	var f := Style.font(true, 800); var t: String = M.mission().title; c.draw_colored_polygon(PackedVector2Array([s, s + Vector2(-8, -17) * k, s + Vector2(8, -17) * k]), Style.INK); c.draw_circle(s + Vector2(0, -23) * k, 13 * k, Style.INK); c.draw_circle(s + Vector2(0, -23) * k, 11 * k, Style.MARI); c.draw_string(f, s + Vector2(-3, -17) * k, "!", HORIZONTAL_ALIGNMENT_LEFT, -1, int(18 * k), Style.INK)
	c.draw_string_outline(f, s + Vector2(17, -17) * k, t, HORIZONTAL_ALIGNMENT_LEFT, -1, int(17 * k), 6, Style.INK); c.draw_string(f, s + Vector2(17, -17) * k, t, HORIZONTAL_ALIGNMENT_LEFT, -1, int(17 * k), Style.MARI)
