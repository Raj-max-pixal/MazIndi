class_name BankRail extends Node3D
## A steel rail with red and white reflectors wherever a street runs beside deep water, so that nobody drives into a canal in the dark.
## The places come from data/water_edges.json (tests/wetscan.gd). Every fifth piece is left out: people on foot go through there, a car does not.
const PIECE := 4.0
const HIGH := 0.72
const REACH := 230.0
var main: Node
var rows: Array = []               # [from, to, towards the water, number in its row]
var _have := {}                    # cell -> node
var _cells := {}
var _t := 0.0
func arrive() -> void:
	for c in get_children(): c.queue_free()
	rows.clear(); _have.clear(); _cells.clear(); var P := World.P; if P == null or Sea.kind != 2: return
	for r in Sea.edges(P.id).get("bank", []):
		var e := int(r[0]); var sd: float = r[1]; var s: float = r[2]; var k := 0; if e >= P.elen.size(): continue
		while s < float(r[3]) - 1.0:
			var s1 := minf(s + PIECE, r[3]); k += 1
			if k % 5 != 0:
				var A := _at(P, e, s, sd); var B := _at(P, e, s1, sd); var m: Vector3 = (A[0] + B[0]) / 2
				if absf(A[0].y - B[0].y) < 1.2 and not main.fair.sites.any(func(q): return q.position.distance_to(m) < q.r + 2.0) and not P.on_road(m, 0.35, e, true) and Nav.at(P, m) < 0 and not Arrive.inside(P, m):
					var c := Vector2i(floori(m.x / 64.0), floori(m.z / 64.0)); rows.append([A[0], B[0], A[1]]); if not _cells.has(c): _cells[c] = []
					_cells[c].append(rows.size() - 1)
			s = s1
func _at(P: Place, e: int, s: float, sd: float) -> Array:
	var a := P.along(e, s); var n: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized() * sd; var p: Vector3 = a[0] + n * (P.ewidth(e) / 2 + 0.55); p.y = P.height(p.x, p.z); return [p, n]
func _process(dt: float) -> void:
	_t += dt; if _t < 0.4 or _cells.is_empty(): return
	_t = 0.0; var me: Vector3 = main.player.global_position; var built := 0
	for c: Vector2i in _cells:
		var d := Vector2((c.x + 0.5) * 64.0 - me.x, (c.y + 0.5) * 64.0 - me.z).length()
		if d < REACH and not _have.has(c) and built < 1: _have[c] = _build(c); built += 1
		elif d > REACH + 60.0 and _have.has(c): _have[c].queue_free(); _have.erase(c)
func _build(c: Vector2i) -> Node3D:
	var n := Node3D.new(); add_child(n); var S := Tales.body(n, 17); var b := MeshBuilder.new(); var steel := Color(0.66, 0.68, 0.69); var dark := Color(0.40, 0.42, 0.43)
	for i: int in _cells[c]:
		var A: Vector3 = rows[i][0]; var B: Vector3 = rows[i][1]; var d := (B - A); var L := d.length(); var f := d / L; var side: Vector3 = rows[i][2]; var out := f.cross(Vector3.UP).normalized(); if out.dot(side) < 0.0: out = -out
		var X := Transform3D(Basis(out, Vector3.UP, out.cross(Vector3.UP)), A); var z: float = -1.0 if X.basis.z.dot(f) < 0.0 else 1.0; var X0 := b.xf; b.xf = X; var up := B.y - A.y
		for k in 2: var t := k * 0.5; b.box("metal", Vector3(0.10, t * up + HIGH / 2 - 0.25, z * L * t), Vector3(0.07, HIGH + 0.5, 0.11), dark, "fblrt")
		for w in [[0.0, 0.09], [0.15, 0.09]]:      # the two waves of the rail
			var y0: float = HIGH - 0.20 + w[0]
			_rail(b, y0, w[1], up, z * L, steel)
		b.box("lampr" if i % 2 else "lampw", Vector3(-0.045, HIGH - 0.075, z * 0.02), Vector3(0.02, 0.10, 0.06), Color(0.9, 0.12, 0.08) if i % 2 else Color(0.95, 0.95, 0.9), "l", true)
		b.xf = X0
		var mid := (A + B) / 2 + Vector3.UP * (HIGH / 2); Tales.solid(S, mid + out * 0.05, Vector3(0.16, HIGH + 0.3, L), Basis.looking_at(f, Vector3.UP))
	Tales.mesh(n, b, REACH); return n
## One wave: a band that stands out towards the street in its middle, seen from both sides.
func _rail(b: MeshBuilder, y: float, h: float, up: float, l: float, c: Color) -> void:
	var a := Vector3(0.05, y, 0); var m := Vector3(-0.03, y + h / 2, 0); var t := Vector3(0.05, y + h, 0); var e := Vector3(0, up, l)
	for q in [[a, m, c.darkened(0.18)], [m, t, c.lightened(0.10)]]:
		var u: Vector3 = q[0]; var v: Vector3 = q[1]
		if l > 0.0: b.quad("metal", u, u + e, v + e, v, q[2]); b.quad("metal", u + e, u, v, v + e, c.darkened(0.3))
		else: b.quad("metal", u + e, u, v, v + e, q[2]); b.quad("metal", u, u + e, v + e, v, c.darkened(0.3))
