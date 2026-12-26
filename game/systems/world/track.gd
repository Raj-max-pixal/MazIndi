class_name Track
## What a vehicle that steers itself knows about its way: how high the road lies here, how wide it is, and where the houses begin.
## Height of the road at p between the points of the way before and after it: a bridge deck where the way crosses one, the ground everywhere else.
static func height(way: PackedVector3Array, i: int, p: Vector3) -> float:
	var g := World.ground(p); if way.size() < 2: return g
	var best := INF; var y := g
	for k in range(clampi(i - 2, 0, way.size() - 2), clampi(i + 1, 0, way.size() - 2) + 1):
		var a := way[k]; var d := way[k + 1] - a; var f := Vector3(d.x, 0, d.z); var l := f.length_squared(); var u := clampf((p - a).dot(f) / maxf(l, 0.01), 0, 1); var q := a + d * u; var off := Vector2(p.x - q.x, p.z - q.z).length()
		if off < best: best = off; y = q.y
	if best > 12.0 or absf(y - g) < 0.8: return g
	return y if World.surface(Vector3(p.x, y, p.z), 1.0, 1.2) != INF or World.surface(Vector3(p.x, g, p.z), 1.5, 3.0) == INF else g      # a deck is there, or nothing is built yet; on a steep hill the way is only a rough line and the ground counts
## Moves the node along by v and keeps its wheels on the road. False when a house stood in the way: it is then set back onto its side of the wall.
static func go(n: Node3D, size: Vector3, way: PackedVector3Array, i: int, speed: float, dt: float) -> bool:
	var old := n.global_position; var f := Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)); var p := old + f * speed * dt; var free := true; var P := World.P; var s := f.cross(Vector3.UP) * size.x / 2
	if way.size() == 0 or absf(p.y - World.ground(p)) < 2.5:
		var out := Vector3.ZERO; for q in [f * size.z / 2 + s, f * size.z / 2 - s, -f * size.z / 2 + s, -f * size.z / 2 - s]:
			var c: Vector3 = p + q; var b := Nav.at(P, c); if b >= 0: var o := Nav._edge(P, c, b, 0.12) - c; o.y = 0; if o.length() > out.length(): out = o
		if out != Vector3.ZERO: free = false; p += out.limit_length(maxf(0.12, speed * dt * 1.6))
	p.y = height(way, i, p); n.global_position = Vector3(p.x, World.ride(old.y, p, speed, dt, true), p.z); return free
