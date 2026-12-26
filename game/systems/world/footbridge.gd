class_name FootBridge
## The iron bridge of an Indian station: up the stairs from the platform, over the tracks, down on the other side. Everything on it can be walked.
const TOP := 6.7; const WIDE := 2.2; const RUST := Color(0.36, 0.20, 0.15); const GREY := Color(0.50, 0.53, 0.55)
## Where it can come down beyond the tracks: metres from the middle of the line, or 0 when there is no room.
static func landing(H: Hubs, L: Dictionary, s: float, sd: float, run: float, along: float) -> float:
	var q := Hubs.at(L, s); var dir: Vector3 = q[1]; var side := Vector3.UP.cross(dir).normalized() * sd; var P := World.P
	for k in range(5, 27):
		var good := true
		for j in 6:
			var p: Vector3 = q[0] - side * float(k) + dir * along * (run * j / 5.0); p.y = 0
			for M in H.lines: if M.k == "rail" and Hubs.project(M, p)[1] < 3.0: good = false; break
			if good and P.on_road(p, 1.8): good = false
			var ch := P.chunk_of(p); if good and P.has_chunk(ch) and P.corners_near(ch, Vector2(p.x, p.z), 3.0) > 0: good = false
			if not good: break
		if good: return float(k)
	return 0.0
static func _house(p: Vector3) -> bool:
	if Arrive.inside(World.P, p): return true
	var c := World.P.chunk_of(p); return World.P.has_chunk(c) and World.P.corners_near(c, Vector2(p.x, p.z), 1.2) > 0
## s: place along the line; on this side the stairs start on the platform (h high, its middle `off` from the track).
static func make(H: Hubs, L: Dictionary, f: Dictionary, s: float, sd: float, off: float, h: float, along: float) -> bool:
	var q := Hubs.at(L, s); var dir: Vector3 = q[1]; dir.y = 0; dir = dir.normalized(); var side := Vector3.UP.cross(dir).normalized() * sd; var o: Vector3 = q[0]
	var run_far := 12.4; var k := landing(H, L, s, sd, run_far, along); if k == 0.0: return false
	var b := MeshBuilder.new(); var near := off + 0.9; var foot: Vector3 = o - side * k + dir * along * run_far; var gy := World.P.height(foot.x, foot.z) - o.y
	if absf(gy) > 3.0: return false
	var spots := []; for i in range(-1, 13): spots.append(o - side * k + dir * along * i)      # no house may stand where the stairs or the deck are
	for i in ceili(k + near + 2.0): for w in [0.0, -WIDE]: spots.append(o + side * (float(i) - k) + dir * along * w)
	for i in range(-2, 11): spots.append(o + side * near + dir * along * i)
	for q2 in spots: if _house(q2): return false
	var W := Basis(side, Vector3.UP, side.cross(Vector3.UP)); b.xf = Transform3D()      # x away from the track on the platform side, y up, z along
	var zs := 1.0 if W.z.dot(dir * along) > 0 else -1.0; var run := (TOP - h) * 1.72
	_stairs(H, b, W, o, near, h, run, zs); _stairs(H, b, W, o, -k, gy, run_far, zs)
	var x0 := -k - WIDE / 2; var x1 := near + WIDE / 2; var mid := (x0 + x1) / 2; var ln := x1 - x0; var z0 := -zs * WIDE / 2      # the deck lies behind the top steps
	b.box("concrete", Vector3(mid, TOP - 0.09, z0), Vector3(ln, 0.18, WIDE), Color(0.58, 0.56, 0.53), "fblrtd"); H._solid(o + W * Vector3(mid, TOP - 0.15, z0), Vector3(ln, 0.30, WIDE), W)
	for e in [0, 1]:      # lattice sides; the inner one is open where the stairs arrive
		var z := z0 + (-zs if e == 0 else zs) * WIDE / 2; var parts: Array = [[x0, x1]] if e == 0 else [[-k + WIDE / 2, near - WIDE / 2]]
		for p in parts:
			var l2: float = p[1] - p[0]; var c: float = (p[0] + p[1]) / 2; for y in [TOP + 0.05, TOP + 1.25]: b.box("rail", Vector3(c, y, z), Vector3(l2, 0.09, 0.09), RUST, "fblrtd")
			H._solid(o + W * Vector3(c, TOP + 0.65, z), Vector3(l2, 1.3, 0.1), W); var n := maxi(2, roundi(l2 / 1.3))
			for i in n: var a: float = p[0] + l2 * i / n; var d: float = l2 / n; var up := i % 2 == 0; _bar(b, Vector3(a, TOP + (0.05 if up else 1.25), z), Vector3(a + d, TOP + (1.25 if up else 0.05), z), 0.05, RUST); b.box("rail", Vector3(a, TOP + 0.65, z), Vector3(0.07, 1.2, 0.07), RUST, "fblr")
	for x in [x0, x1]: b.box("tin", Vector3(x, TOP + 0.65, z0), Vector3(0.05, 1.2, WIDE), GREY, "fblrt"); H._solid(o + W * Vector3(x, TOP + 0.65, z0), Vector3(0.1, 1.3, WIDE), W)
	var g := maxi(2, roundi(ln / 3.2)); for i in g + 1: for z in [-1.0, 1.0]: b.box("rail", Vector3(x0 + 0.05 + (ln - 0.1) * i / g, TOP + 1.3, z0 + z * (WIDE / 2 - 0.04)), Vector3(0.08, 2.6, 0.08), GREY, "fblr")
	b.box("tin", Vector3(mid, TOP + 2.68, z0), Vector3(ln + 0.7, 0.08, WIDE + 0.8), Color(0.60, 0.66, 0.69), "fblrtd"); b.box("bulb", Vector3(mid, TOP + 2.56, z0), Vector3(1.2, 0.06, 0.12), Color(0.95, 0.97, 1.0), "fblrd")
	for x in [-k, near]: for z in [-0.9, 0.9]: var y0: float = gy if x < 0 else h; b.box("rail", Vector3(x, (TOP + y0) / 2, z0 + z * WIDE / 2), Vector3(0.24, TOP - y0, 0.24), RUST, "fblr"); H._solid(o + W * Vector3(x, (TOP + y0) / 2, z0 + z * WIDE / 2), Vector3(0.24, TOP - y0, 0.24), W)
	var m := H._mesh(b, 500); m.transform = Transform3D(W, o); f["bridge"] = {"o": o, "b": W, "near": near, "far": -k, "gy": gy, "h": h, "run": run, "run_far": run_far, "zs": zs, "z0": z0}
	return true
## Steps from y0 up to the deck. They begin `run` metres away and end at z = 0.
static func _stairs(H: Hubs, b: MeshBuilder, W: Basis, o: Vector3, x: float, y0: float, run: float, zs: float) -> void:
	var rise := TOP - y0; var n := roundi(rise / 0.18); var w := WIDE - 0.2
	for i in n: var y := y0 + rise * (i + 1) / n; var z := zs * run * (1.0 - (i + 0.5) / n); b.box("concrete", Vector3(x, y - 0.05, z), Vector3(w, 0.10, run / n + 0.03), Color(0.62, 0.60, 0.56) * (1.0 if i % 2 else 0.92), "fblrtd")
	var A := Vector3(x, y0, zs * run); var E := Vector3(x, TOP, 0); var d := E - A; var R := Basis.looking_at(d.normalized(), Vector3.UP)
	H._solid(o + W * ((A + E) / 2 + W_down(R) * 0.10), Vector3(w, 0.20, d.length() + 0.1), W * R)
	for s in [-1.0, 1.0]:
		var c := Vector3(s * WIDE / 2, 0, 0); _bar(b, A + c - Vector3.UP * 0.05, E + c - Vector3.UP * 0.05, 0.22, RUST); _bar(b, A + c + Vector3.UP * 0.95, E + c + Vector3.UP * 0.95, 0.07, GREY)
		var k := maxi(3, roundi(run / 1.4)); for i in k + 1: var p := A.lerp(E, float(i) / k) + c; b.box("rail", p + Vector3.UP * 0.47, Vector3(0.05, 0.95, 0.05), GREY, "fblr")
		H._solid(o + W * ((A + E) / 2 + c + Vector3.UP * 0.6), Vector3(0.08, 1.2, d.length()), W * R)
static func W_down(R: Basis) -> Vector3: return -R.y
static func _bar(b: MeshBuilder, a: Vector3, e: Vector3, t: float, c: Color) -> void:
	var d := e - a; var keep := b.xf; b.xf = keep * Transform3D(Basis.looking_at(d.normalized(), Vector3.UP), (a + e) / 2); b.box("rail", Vector3.ZERO, Vector3(t, t, d.length()), c, "fblrtd"); b.xf = keep
