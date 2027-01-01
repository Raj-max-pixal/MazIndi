extends Node
var main: Node
## Looks through every town: streets that lie under water, and buildings whose walls do not reach the ground. -- --script=wetscan
func _ready() -> void:
	var ids: Array = Place.index().keys(); ids.sort()
	var out := {}
	for id in ids:
		var P := Place.load_place(id); if P == null: continue
		World.P = P; Sea.load_for(P); var wet := []; var bank := []; var n := 0; var deep := 0.0
		if Sea.kind > 0:
			for e in P.elen.size():
				if P.ebridge(e): continue
				var L: float = P.elen[e]; var s := 2.0
				while s < L - 1.0:
					var w := P.along(e, s, 1); var q: Vector3 = w[0]; var sd: Vector3 = w[1].cross(Vector3.UP).normalized(); var hw := P.ewidth(e) / 2.0; n += 1
					for k in [0.0, -0.85, 0.85]:
						var d: float = Sea.height(q + sd * hw * k) - q.y; if d > 0.05: wet.append([e, roundi(q.x), roundi(q.z), snappedf(d, 0.01), P.ecls(e)]); deep = maxf(deep, d)
					if P.ecls(e) <= 9:
						for k in [-1.0, 1.0]:
							for m in [1.5, 3.5, 5.5]:
								var g: Vector3 = q + sd * k * (hw + m); if Sea.kind == 2 and Sea.depth(g) > 0.5 and not P.on_road(g, 0.0, e, true): bank.append([e, int(k), roundi(s), m]); break
					s += 4.0
		var gaps := []; var nb := P.bi.size() / 6
		for q in nb:
			var v0: int = P.bi[q * 6]; var m: int = P.bi[q * 6 + 1]; var lo := INF
			for i in m:
				var a: Vector2 = P.bv[v0 + i]; var b: Vector2 = P.bv[v0 + (i + 1) % m]; var K := maxi(1, int(a.distance_to(b) / 2.0))
				for k in K: var w := a.lerp(b, float(k) / K); lo = minf(lo, P.height(w.x, w.y))
			var g: float = P.bf[q * 4] - 0.5; if lo < g - 0.02: gaps.append([q, snappedf(g - lo, 0.01), P.bi[q * 6 + 3], roundi(P.bv[v0].x), roundi(P.bv[v0].y)])
		gaps.sort_custom(func(a, b): return a[1] > b[1]); wet.sort_custom(func(a, b): return a[3] > b[3])
		if wet.size() > 0 or bank.size() > 0: out[id] = {"wet": wet, "bank": bank}
		print("WET ", id, " kind ", Sea.kind, " streets ", wet.size(), "/", P.elen.size(), " deepest ", snappedf(deep, 0.01), " ", wet.slice(0, 5), " | BANK ", bank.size(), " ", bank.slice(0, 2), " | GAP ", gaps.size(), "/", nb, " ", gaps.slice(0, 4))
	var f := FileAccess.open("user://wetscan.json", FileAccess.WRITE); f.store_string(JSON.stringify(out)); print("WRITTEN ", f.get_path_absolute()); f.close(); get_tree().quit()
