class_name Skyline
## Big cities look like big cities: along the wide streets and on the large plots stand office towers of glass and flats of ten to forty floors.
## The ground plans and streets are those of the open map; heights that nobody has measured are free, and here they are made city-like. Old temple towns stay low.
# place -> [share of the large houses that grow, most floors]
const BIG := {"chennai": [0.50, 26], "chennai_anna": [0.62, 32], "chennai_guindy": [0.60, 32], "chennai_omr": [0.72, 34], "chennai_tnagar": [0.50, 24], "chennai_central": [0.42, 22], "mumbai": [0.55, 38], "mumbai_bkc": [0.75, 44], "bengaluru": [0.60, 32],
	"hyderabad": [0.45, 26], "hyderabad_hitec": [0.80, 44], "gurugram": [0.80, 42], "delhi": [0.38, 24], "kolkata": [0.42, 30], "visakhapatnam": [0.42, 22], "coimbatore": [0.38, 18], "kochi": [0.45, 24], "thiruvananthapuram": [0.32, 16], "kozhikode": [0.30, 16],
	"mangaluru": [0.35, 18], "vijayawada": [0.32, 16], "mysuru": [0.20, 12], "nagercoil": [0.26, 13], "jaipur": [0.18, 12], "amritsar": [0.18, 12], "madurai": [0.16, 11]}
const FLOOR := 3.2
static var off := false
static var count := {}               # place -> [towers, highest in metres], for the tests
static func raise(p: Place) -> void:
	if off or not BIG.has(p.id) or p.bf.is_empty(): return
	var B: Array = BIG[p.id]; var n := p.bi.size() / 6; var keep := {}; var holy: Array = []; for f in p.head.get("facilities", []): if f.has("front"): keep[int(f.front.q)] = true
	for l in p.head.get("landmarks", []): holy.append(Vector2(l.p[0], l.p[2]))
	var run: Array = p.head.get("runways", []); var c := 0; var hi := 0.0
	for q in n:
		var o := q * 6; var style := p.bi[o + 3]; if not style in [0, 7, 8]: continue
		var v0 := p.bi[o]; var m := p.bi[o + 1]; var A := 0.0; var wide := false; var mid := Vector2.ZERO
		for i in m: var a := p.bv[v0 + i]; var b := p.bv[v0 + (i + 1) % m]; A += a.cross(b); mid += a; if p.be[v0 + i] & 2: wide = true
		A = absf(A) / 2.0; if A < 190.0 or A < 330.0 and not wide: continue
		mid /= m; var sd := p.bi[o + 4]; var z := float((sd / 17) % 1000) / 1000.0; var share: float = B[0] * (1.0 if wide else 0.55) * clampf(A / 420.0, 0.55, 1.25); if z > share: continue
		if holy.any(func(h): return h.distance_to(mid) < 75.0) or run.size() > 0: continue
		var u := float((sd / 1013) % 1000) / 1000.0; var fl := 7 + int((int(B[1]) - 7) * pow(u, 1.5) * clampf(A / 520.0, 0.45, 1.0)); if fl <= p.bi[o + 2]: continue
		p.bi[o + 2] = fl; p.bf[q * 4 + 1] = fl * FLOOR; c += 1; hi = maxf(hi, fl * FLOOR)
		if not keep.has(q): p.bi[o + 3] = 8 if (sd / 7) % 100 < 52 and A > 260.0 else 7
		elif style == 0: p.bi[o + 3] = 7
	count[p.id] = [c, hi]
