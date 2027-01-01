class_name Strap
## A flat strap that lies on the clothes: over the left shoulder, across the chest and the back, down to the bag at the right hip.
## Where the cloth is, is asked from its triangles, so that it neither sinks into a thick hoodie nor floats over a thin shirt.
const WIDE := 0.017                  # half its width
const N := 30
static var _done := {}               # mesh: the two sides of the strap, seen from the chest bone
static func build(b: MeshBuilder, mesh: Mesh, C: Vector3, c: Color) -> void:
	if mesh == null: return
	var key := mesh.get_instance_id(); if not _done.has(key): _done[key] = _lay(mesh, C)
	var L: Array = _done[key]; var n: int = L[0].size()
	for i in n - 1:
		var a0: Vector3 = L[0][i]; var b0: Vector3 = L[1][i]; var a1: Vector3 = L[0][i + 1]; var b1: Vector3 = L[1][i + 1]; var nn: Vector3 = L[2][i]; var n1: Vector3 = L[2][i + 1]; var h := 0.0035
		b.quad("cloth", b0 + nn * h, b1 + n1 * h, a1 + n1 * h, a0 + nn * h, c); b.quad("cloth", a0 - nn * h, a1 - n1 * h, b1 - n1 * h, b0 - nn * h, c.darkened(0.3))
		b.quad("cloth", a0 + nn * h, a1 + n1 * h, a1 - n1 * h, a0 - nn * h, c.darkened(0.12)); b.quad("cloth", b0 - nn * h, b1 - n1 * h, b1 + n1 * h, b0 + nn * h, c.darkened(0.12))
## The triangles of the clothes near the strap, in columns of 2 cm seen from the front, and seen from above for the shoulder.
static func _lay(mesh: Mesh, C: Vector3) -> Array:
	var T := PackedVector3Array(); var face := {}; var roof := {}
	for si in mesh.get_surface_count():
		var m := mesh.surface_get_material(si); if m and m.resource_name in ["hair", "eyes", "brow", "lash"]: continue
		var A := mesh.surface_get_arrays(si); var v: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var ix := PackedInt32Array()
		if A[Mesh.ARRAY_INDEX]: ix = A[Mesh.ARRAY_INDEX]
		else: for i in v.size(): ix.append(i)
		for i in range(0, ix.size() - 2, 3):
			var p := v[ix[i]] - C; if p.x < -0.27 or p.x > 0.20 or p.y < -0.27 or p.y > 0.36: continue
			var q := v[ix[i + 1]] - C; var r := v[ix[i + 2]] - C; var k := T.size(); T.append_array([p, q, r])
			for x in range(floori(minf(p.x, minf(q.x, r.x)) / 0.02), floori(maxf(p.x, maxf(q.x, r.x)) / 0.02) + 1):
				for y in range(floori(minf(p.y, minf(q.y, r.y)) / 0.02), floori(maxf(p.y, maxf(q.y, r.y)) / 0.02) + 1): face.get_or_add(Vector2i(x, y), []).append(k)
				if p.y > 0.10: for z in range(floori(minf(p.z, minf(q.z, r.z)) / 0.02), floori(maxf(p.z, maxf(q.z, r.z)) / 0.02) + 1): roof.get_or_add(Vector2i(x, z), []).append(k)
	var mid := PackedVector3Array(); var top := _top(T, roof, 0.105, 0.012); var side := {1: [], -1: []}
	for s: int in [1, -1]:      # from the hip up to the shoulder, in front and behind
		var last := 0.05
		for i in N:
			var t := float(i) / N; var x := lerpf(-0.205, 0.108, t); var y := lerpf(-0.170, top - 0.035, t); var z := maxf(maxf(_deep(T, face, x - 0.012, y + 0.008, s), _deep(T, face, x + 0.012, y - 0.008, s)), _deep(T, face, x, y, s)); if z < -8.0: z = lerpf(0.012, last, t * 3.0) if t < 0.15 else last
			side[s].append(Vector3(x, y, z)); last = z
		for pass_ in 2:      # smooth, but never below the cloth
			var was: Array = side[s].duplicate(); for i in range(1, N - 1): side[s][i].z = maxf(was[i].z, (was[i - 1].z + was[i + 1].z) / 2)
		for i in N: var t := float(i) / N; side[s][i].z = lerpf(0.012, side[s][i].z + 0.006 + 0.005 * sin(PI * t), smoothstep(0.0, 0.16, t)) * s
	for q in side[1]: mid.append(q)
	var f: Vector3 = side[1][-1]; var e: Vector3 = side[-1][-1]; for i in range(1, 9): var u := i / 9.0; var z := lerpf(f.z, e.z, smoothstep(0.0, 1.0, u)); var y := maxf(_top(T, roof, 0.100, z), _top(T, roof, 0.114, z)); mid.append(Vector3(0.108, maxf(y + 0.006, lerpf(f.y, e.y, u)), z))
	var back: Array = side[-1]; back.reverse(); for q in back: mid.append(q)
	for pass_ in 2: var was := mid.duplicate(); for i in range(N - 3, N + 11): var g := (was[i - 1] + was[i + 1]) / 2; mid[i] = Vector3(was[i].x, maxf(was[i].y, g.y), was[i].z + (g.z - was[i].z) * 0.5 if absf(g.z) < absf(was[i].z) and i >= N and i < N + 8 else was[i].z)
	var l := PackedVector3Array(); var r := PackedVector3Array(); var nn := PackedVector3Array()
	for i in mid.size():
		var d := (mid[mini(i + 1, mid.size() - 1)] - mid[maxi(i - 1, 0)]).normalized(); var p := mid[i]; var n := Vector3(p.x * 0.9, maxf(0.0, p.y - top + 0.07) * 4.0, p.z); n = (n - d * n.dot(d)).normalized(); var w := d.cross(n).normalized() * WIDE; l.append(p - w); r.append(p + w); nn.append(n)
	return [l, r, nn]
static func _deep(T: PackedVector3Array, face: Dictionary, x: float, y: float, s: int) -> float:
	var best := -9.0
	for k: int in face.get(Vector2i(floori(x / 0.02), floori(y / 0.02)), []): var w := _in(x, y, Vector2(T[k].x, T[k].y), Vector2(T[k + 1].x, T[k + 1].y), Vector2(T[k + 2].x, T[k + 2].y)); if w.x > -0.5: best = maxf(best, (T[k].z * w.x + T[k + 1].z * w.y + T[k + 2].z * w.z) * s)
	return best
static func _top(T: PackedVector3Array, roof: Dictionary, x: float, z: float) -> float:
	var best := -9.0
	for k: int in roof.get(Vector2i(floori(x / 0.02), floori(z / 0.02)), []): var w := _in(x, z, Vector2(T[k].x, T[k].z), Vector2(T[k + 1].x, T[k + 1].z), Vector2(T[k + 2].x, T[k + 2].z)); if w.x > -0.5: best = maxf(best, T[k].y * w.x + T[k + 1].y * w.y + T[k + 2].y * w.z)
	return best if best > 0.1 else 0.27
## Where a point lies in a triangle, as three shares; x is -1 outside.
static func _in(x: float, y: float, a: Vector2, b: Vector2, c: Vector2) -> Vector3:
	var d := (b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y); if absf(d) < 1e-9: return Vector3(-1, 0, 0)
	var u := ((b.y - c.y) * (x - c.x) + (c.x - b.x) * (y - c.y)) / d; var v := ((c.y - a.y) * (x - c.x) + (a.x - c.x) * (y - c.y)) / d
	return Vector3(u, v, 1.0 - u - v) if u > -0.001 and v > -0.001 and u + v < 1.001 else Vector3(-1, 0, 0)
