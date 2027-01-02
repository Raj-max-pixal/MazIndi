class_name GunShapes
## The fire-arms of the game as models for the hand: round barrels, bevelled metal, grips at an angle, shaped stocks. Invented makes, no real ones.
## Barrel along -Z, +Y up, the hand closes at the origin.
const K := Color(0.060, 0.062, 0.070)            # blued steel
const P := Color(0.095, 0.095, 0.100)            # polymer
const S := Color(0.46, 0.47, 0.50)               # bright steel
const W := Color(0.34, 0.17, 0.075)              # oiled walnut
const LIST := ["pistol", "revolver", "country", "target", "flare", "smg", "shotgun", "pump", "rifle", "carbine", "guard", "sniper", "dart", "drum", "gilded", "crossbow"]
## A flat piece with an outline, points as (z, y), w wide, with a bevelled edge.
static func plate(b: MeshBuilder, m: String, pts: Array, w: float, col: Color, r := 0.0035, x := 0.0) -> void:
	var n := pts.size(); var area := 0.0; var poly := PackedVector2Array(); for i in n: poly.append(pts[i]); var q: Vector2 = pts[(i + 1) % n]; area += pts[i].x * q.y - q.x * pts[i].y
	if area < 0.0: poly.reverse()
	var inn := PackedVector2Array()
	for i in n:
		var a := (poly[i] - poly[posmod(i - 1, n)]).normalized(); var c := (poly[(i + 1) % n] - poly[i]).normalized(); var v := Vector2(-a.y - c.y, a.x + c.x); inn.append(poly[i] + v.normalized() * r / maxf(0.5, sqrt(maxf(0.0, (1.0 + a.dot(c)) / 2.0))))
	var ix := Geometry2D.triangulate_polygon(inn)
	for s: float in [-1.0, 1.0]:
		var hx := x + s * w / 2; var ex := x + s * (w / 2 - r); var out := Vector3(s, 0, 0)
		for t in range(0, ix.size(), 3): _face(b, m, Vector3(hx, inn[ix[t]].y, inn[ix[t]].x), Vector3(hx, inn[ix[t + 1]].y, inn[ix[t + 1]].x), Vector3(hx, inn[ix[t + 2]].y, inn[ix[t + 2]].x), Vector3.INF, out, col)
		for i in n: var j := (i + 1) % n; var d := poly[j] - poly[i]; _face(b, m, Vector3(hx, inn[i].y, inn[i].x), Vector3(hx, inn[j].y, inn[j].x), Vector3(ex, poly[j].y, poly[j].x), Vector3(ex, poly[i].y, poly[i].x), Vector3(s, -d.x, d.y).normalized(), col.lightened(0.05))
	for i in n: var j := (i + 1) % n; var d := poly[j] - poly[i]; _face(b, m, Vector3(x - w / 2 + r, poly[i].y, poly[i].x), Vector3(x + w / 2 - r, poly[i].y, poly[i].x), Vector3(x + w / 2 - r, poly[j].y, poly[j].x), Vector3(x - w / 2 + r, poly[j].y, poly[j].x), Vector3(0, -d.x, d.y), col)
static func _face(b: MeshBuilder, m: String, p: Vector3, q: Vector3, r: Vector3, s: Vector3, out: Vector3, col: Color) -> void:
	if s == Vector3.INF: s = r
	if (q - p).cross(r - p).dot(out) < 0.0:
		var t := q
		if s == r: q = r; r = t; s = t
		else: q = s; s = t
	b.quad(m, p, q, r, s, col)
## A round piece along the barrel: prof as (radius, distance in front of the hand).
static func tube(b: MeshBuilder, m: String, y: float, prof: Array, col: Color, seg := 12, x := 0.0) -> void:
	var keep := b.xf; b.xf = keep * Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(x, y, 0)); b.lathe(m, Vector3.ZERO, prof, seg, col); b.xf = keep
static func barrel(b: MeshBuilder, y: float, z0: float, z1: float, r0: float, r1: float, col := K) -> void:
	tube(b, "metal", y, [Vector2(0, z0), Vector2(r0, z0), Vector2(r1, z1 - 0.004), Vector2(r1 * 0.92, z1), Vector2(r1 * 0.55, z1), Vector2(r1 * 0.5, z1 - 0.02), Vector2(0, z1 - 0.02)], col)
static func scope(b: MeshBuilder, y: float, z0: float, z1: float, r := 0.014) -> void:
	tube(b, "metal", y, [Vector2(r * 1.05, z0), Vector2(r * 1.15, z0 + 0.03), Vector2(r, z0 + 0.05), Vector2(r, z1 - 0.07), Vector2(r * 1.5, z1 - 0.045), Vector2(r * 1.5, z1)], K, 14); tube(b, "glass", y, [Vector2(0, z1 - 0.004), Vector2(r * 1.45, z1 - 0.004)], Color(0.25, 0.32, 0.50), 14); tube(b, "glass", y, [Vector2(r, z0 + 0.003), Vector2(0, z0 + 0.003)], Color(0.10, 0.12, 0.18), 14)
	tube(b, "metal", y, [Vector2(0, (z0 + z1) / 2 - 0.012), Vector2(r * 1.3, (z0 + z1) / 2 - 0.012), Vector2(r * 1.3, (z0 + z1) / 2 + 0.012), Vector2(0, (z0 + z1) / 2 + 0.012)], K, 12)
	for z in [z0 + 0.06, z1 - 0.08]: b.box("metal", Vector3(0, y - r * 1.15, -z), Vector3(0.014, 0.018, 0.018), K)
static func guard(b: MeshBuilder, y: float, z0: float, z1: float) -> void:      # the bow round the trigger, and the trigger
	plate(b, "metal", [Vector2(-z1, y), Vector2(-z1, y - 0.030), Vector2(-z0, y - 0.030), Vector2(-z0, y), Vector2(-z0 - 0.004, y), Vector2(-z0 - 0.004, y - 0.026), Vector2(-z1 + 0.004, y - 0.026), Vector2(-z1 + 0.004, y)], 0.009, K, 0.001); plate(b, "metal", [Vector2(-(z0 + z1) / 2 - 0.004, y), Vector2(-(z0 + z1) / 2 + 0.004, y), Vector2(-(z0 + z1) / 2 - 0.002, y - 0.020), Vector2(-(z0 + z1) / 2 - 0.007, y - 0.019)], 0.006, S, 0.001)
static func grip(b: MeshBuilder, m: String, col: Color, y := 0.02, h := 0.105, w := 0.030, z := 0.0) -> void:
	plate(b, m, [Vector2(z - 0.022, y), Vector2(z + 0.026, y + 0.004), Vector2(z + 0.046, y - h * 0.95), Vector2(z + 0.040, y - h), Vector2(z + 0.002, y - h), Vector2(z - 0.004, y - h * 0.55), Vector2(z - 0.012, y - h * 0.40)], w, col, 0.006)
static func stock(b: MeshBuilder, m: String, col: Color, z0: float, z1: float, y: float, thumb := false) -> void:      # wrist, comb and butt with a rubber pad
	var L := z1 - z0; plate(b, m, [Vector2(z0, y + 0.020), Vector2(z0, y - 0.022), Vector2(z0 + L * 0.30, y - 0.040), Vector2(z1, y - 0.100), Vector2(z1, y + 0.012), Vector2(z0 + L * 0.42, y + 0.016), Vector2(z0 + L * 0.28, y + 0.004)] if not thumb else [Vector2(z0, y + 0.020), Vector2(z0, y - 0.018), Vector2(z0 + L * 0.5, y - 0.030), Vector2(z1, y - 0.095), Vector2(z1, y + 0.018)], 0.036, col, 0.009); plate(b, "flat", [Vector2(z1, y + 0.014), Vector2(z1, y - 0.102), Vector2(z1 + 0.014, y - 0.102), Vector2(z1 + 0.014, y + 0.014)], 0.034, Color(0.03, 0.03, 0.03), 0.004)
static func draw(b: MeshBuilder, n: String) -> void:
	match n:
		"pistol":
			plate(b, "metal", [Vector2(-0.165, 0.034), Vector2(-0.165, 0.058), Vector2(-0.158, 0.064), Vector2(0.026, 0.064), Vector2(0.030, 0.058), Vector2(0.030, 0.034)], 0.027, K, 0.004); plate(b, "flat", [Vector2(-0.155, 0.016), Vector2(-0.155, 0.034), Vector2(0.026, 0.034), Vector2(0.030, 0.018), Vector2(-0.050, 0.012)], 0.025, P, 0.003)
			barrel(b, 0.049, 0.150, 0.174, 0.008, 0.008, S); grip(b, "flat", P); guard(b, 0.016, 0.030, 0.085); for k in 5: b.box("metal", Vector3(0, 0.049, 0.004 + k * 0.005), Vector3(0.0285, 0.022, 0.0018), K.lightened(0.10), "fblrtd")
			b.box("metal", Vector3(0, 0.067, -0.152), Vector3(0.004, 0.007, 0.006), S); b.box("metal", Vector3(0, 0.067, 0.018), Vector3(0.016, 0.007, 0.007), K)
		"revolver":
			barrel(b, 0.056, 0.05, 0.205, 0.0095, 0.0085, S); plate(b, "metal", [Vector2(-0.19, 0.038), Vector2(-0.19, 0.047), Vector2(-0.05, 0.050), Vector2(-0.05, 0.036)], 0.013, S, 0.002); plate(b, "metal", [Vector2(-0.056, 0.014), Vector2(-0.056, 0.072), Vector2(0.018, 0.072), Vector2(0.030, 0.048), Vector2(0.026, 0.012)], 0.016, S, 0.003)
			tube(b, "metal", 0.043, [Vector2(0, 0.008), Vector2(0.0215, 0.008), Vector2(0.0215, 0.040), Vector2(0.019, 0.048), Vector2(0, 0.048)], S.darkened(0.15), 12); for k in 6: tube(b, "metal", 0.043 + sin(k * PI / 3) * 0.0205, [Vector2(0, 0.020), Vector2(0.0042, 0.022), Vector2(0.0042, 0.0482), Vector2(0, 0.0482)], K, 6, cos(k * PI / 3) * 0.0205)
			plate(b, "metal", [Vector2(0.020, 0.058), Vector2(0.036, 0.074), Vector2(0.040, 0.068), Vector2(0.028, 0.050)], 0.006, K, 0.001); grip(b, "gloss", W, 0.022, 0.100, 0.029, 0.010); guard(b, 0.014, 0.016, 0.060); b.box("metal", Vector3(0, 0.069, -0.195), Vector3(0.003, 0.010, 0.014), K)
		"country":
			barrel(b, 0.050, 0.02, 0.25, 0.014, 0.0135, Color(0.22, 0.20, 0.18)); plate(b, "flat", [Vector2(-0.13, 0.022), Vector2(-0.13, 0.042), Vector2(0.030, 0.048), Vector2(0.034, 0.016)], 0.032, W.darkened(0.3), 0.006); grip(b, "flat", W.darkened(0.25), 0.030, 0.10, 0.032, 0.006); guard(b, 0.020, 0.022, 0.066); plate(b, "metal", [Vector2(0.018, 0.052), Vector2(0.034, 0.078), Vector2(0.040, 0.072), Vector2(0.030, 0.046)], 0.008, S.darkened(0.4), 0.001)
			for z in [0.06, 0.115]: tube(b, "metal", 0.047, [Vector2(0.0175, z), Vector2(0.0175, z + 0.010)], S.darkened(0.2), 10)      # wire round the barrel
		"target":
			barrel(b, 0.052, 0.04, 0.265, 0.0085, 0.0085, S); plate(b, "metal", [Vector2(-0.075, 0.022), Vector2(-0.075, 0.064), Vector2(0.040, 0.064), Vector2(0.040, 0.022)], 0.024, K, 0.004); plate(b, "metal", [Vector2(-0.255, 0.036), Vector2(-0.255, 0.043), Vector2(-0.075, 0.043), Vector2(-0.075, 0.026)], 0.011, K, 0.002)
			grip(b, "gloss", W, 0.026, 0.118, 0.040, 0.004); plate(b, "gloss", [Vector2(-0.016, -0.072), Vector2(0.056, -0.090), Vector2(0.056, -0.102), Vector2(-0.016, -0.086)], 0.056, W, 0.005); guard(b, 0.022, 0.018, 0.068); b.box("metal", Vector3(0, 0.067, -0.255), Vector3(0.003, 0.013, 0.008), K); b.box("metal", Vector3(0, 0.071, 0.032), Vector3(0.020, 0.012, 0.006), K)
		"flare":
			var O := Color(0.92, 0.30, 0.05); tube(b, "gloss", 0.050, [Vector2(0, 0.0), Vector2(0.018, 0.0), Vector2(0.019, 0.05), Vector2(0.021, 0.14), Vector2(0.024, 0.145), Vector2(0.024, 0.165), Vector2(0.015, 0.165), Vector2(0.014, 0.12), Vector2(0, 0.12)], O, 14); plate(b, "gloss", [Vector2(-0.070, 0.016), Vector2(-0.070, 0.040), Vector2(0.030, 0.052), Vector2(0.032, 0.016)], 0.028, O, 0.004); grip(b, "gloss", O, 0.024, 0.100, 0.030); guard(b, 0.018, 0.022, 0.066); plate(b, "metal", [Vector2(0.010, 0.060), Vector2(0.030, 0.076), Vector2(0.036, 0.070), Vector2(0.024, 0.050)], 0.008, K, 0.001)
		"smg":
			plate(b, "metal", [Vector2(-0.27, 0.030), Vector2(-0.27, 0.074), Vector2(0.055, 0.080), Vector2(0.060, 0.030), Vector2(-0.04, 0.022)], 0.040, K, 0.006); barrel(b, 0.056, 0.26, 0.385, 0.0095, 0.0085); tube(b, "metal", 0.056, [Vector2(0.015, 0.27), Vector2(0.017, 0.275), Vector2(0.017, 0.335), Vector2(0.015, 0.34)], K.lightened(0.06), 12)
			plate(b, "metal", [Vector2(-0.125, 0.030), Vector2(-0.085, 0.030), Vector2(-0.078, -0.180), Vector2(-0.114, -0.184)], 0.022, P, 0.003); plate(b, "flat", [Vector2(-0.135, 0.032), Vector2(-0.075, 0.032), Vector2(-0.078, -0.020), Vector2(-0.130, -0.020)], 0.032, P, 0.004); grip(b, "flat", P, 0.024, 0.105, 0.030, 0.006); guard(b, 0.024, 0.020, 0.072)
			for s in [-0.015, 0.015]: b.box("metal", Vector3(s, 0.060, 0.155), Vector3(0.005, 0.007, 0.20), K)
			plate(b, "metal", [Vector2(0.245, 0.070), Vector2(0.245, -0.030), Vector2(0.258, -0.030), Vector2(0.258, 0.070)], 0.036, K, 0.003); plate(b, "metal", [Vector2(-0.258, 0.074), Vector2(-0.262, 0.100), Vector2(-0.250, 0.100), Vector2(-0.240, 0.074)], 0.006, K, 0.001); b.box("metal", Vector3(0, 0.088, 0.035), Vector3(0.022, 0.016, 0.010), K); b.box("metal", Vector3(0.024, 0.060, -0.13), Vector3(0.014, 0.008, 0.012), S)
		"shotgun":
			for s in [-0.0125, 0.0125]: tube(b, "metal", 0.064, [Vector2(0, 0.05), Vector2(0.0135, 0.05), Vector2(0.0115, 0.716), Vector2(0.0095, 0.72), Vector2(0.008, 0.70), Vector2(0, 0.70)], K, 12, s)
			b.box("metal", Vector3(0, 0.074, -0.39), Vector3(0.007, 0.006, 0.64), K); plate(b, "gloss", [Vector2(-0.32, 0.030), Vector2(-0.33, 0.046), Vector2(-0.055, 0.058), Vector2(-0.055, 0.026), Vector2(-0.10, 0.022)], 0.040, W, 0.008); plate(b, "metal", [Vector2(-0.058, 0.022), Vector2(-0.058, 0.076), Vector2(0.018, 0.074), Vector2(0.062, 0.046), Vector2(0.062, 0.014)], 0.038, S.darkened(0.25), 0.005); stock(b, "gloss", W, 0.055, 0.375, 0.036); guard(b, 0.020, 0.0, 0.060)
			for s in [-0.011, 0.011]: plate(b, "metal", [Vector2(0.014, 0.072), Vector2(0.030, 0.090), Vector2(0.037, 0.084), Vector2(0.030, 0.064)], 0.007, K, 0.001, s)
		"pump":
			barrel(b, 0.074, 0.05, 0.70, 0.0125, 0.0115); tube(b, "metal", 0.044, [Vector2(0, 0.05), Vector2(0.0115, 0.05), Vector2(0.0115, 0.62), Vector2(0.0135, 0.625), Vector2(0.0135, 0.65), Vector2(0, 0.652)], K, 12); tube(b, "flat", 0.044, [Vector2(0.012, 0.24), Vector2(0.023, 0.245), Vector2(0.023, 0.42), Vector2(0.012, 0.425)], P, 12); for k in 9: tube(b, "flat", 0.044, [Vector2(0.0245, 0.262 + k * 0.018), Vector2(0.0245, 0.270 + k * 0.018)], P.lightened(0.05), 12)
			plate(b, "metal", [Vector2(-0.13, 0.030), Vector2(-0.13, 0.088), Vector2(0.060, 0.088), Vector2(0.085, 0.060), Vector2(0.085, 0.024)], 0.036, K, 0.005); b.box("metal", Vector3(0.0185, 0.068, -0.045), Vector3(0.002, 0.018, 0.065), S.darkened(0.35)); grip(b, "flat", P, 0.030, 0.105, 0.032, 0.062); stock(b, "flat", P, 0.080, 0.375, 0.050, true); guard(b, 0.028, 0.0, 0.055); tube(b, "metal", 0.090, [Vector2(0, 0.690), Vector2(0.003, 0.691), Vector2(0.003, 0.696), Vector2(0, 0.697)], Color(0.9, 0.7, 0.2), 6); tube(b, "metal", 0.059, [Vector2(0.026, 0.600), Vector2(0.026, 0.612)], K, 10)
		"rifle", "sniper":
			var far := n == "sniper"; var L := 0.98 if far else 0.86; var C := Color(0.20, 0.22, 0.17) if far else W; barrel(b, 0.066, 0.10, L, 0.0135 if far else 0.011, 0.0095 if far else 0.0075); plate(b, "metal", [Vector2(-0.14, 0.048), Vector2(-0.14, 0.080), Vector2(0.075, 0.080), Vector2(0.085, 0.048)], 0.030, K, 0.005)
			plate(b, "flat" if far else "gloss", [Vector2(-0.455, 0.034), Vector2(-0.465, 0.060), Vector2(-0.05, 0.064), Vector2(0.085, 0.060), Vector2(0.090, 0.012), Vector2(0.0, 0.014), Vector2(-0.15, 0.016), Vector2(-0.25, 0.026)], 0.038, C, 0.005); stock(b, "flat" if far else "gloss", C, 0.080, 0.385, 0.038); guard(b, 0.016, -0.022, 0.045)
			var keep := b.xf; b.xf = keep * Transform3D(Basis(Vector3.BACK, -PI / 2 - 0.5), Vector3(0.012, 0.064, 0.052)); b.lathe("metal", Vector3.ZERO, [Vector2(0, 0), Vector2(0.0045, 0), Vector2(0.0038, 0.045), Vector2(0.0085, 0.052), Vector2(0.0085, 0.062), Vector2(0, 0.066)], 9, S); b.xf = keep
			scope(b, 0.116 if far else 0.110, -0.075, 0.25 if far else 0.15, 0.016 if far else 0.0125)
			if far: plate(b, "metal", [Vector2(-0.10, 0.020), Vector2(-0.03, 0.020), Vector2(-0.03, -0.040), Vector2(-0.10, -0.044)], 0.024, K, 0.003); tube(b, "metal", 0.066, [Vector2(0.010, 0.955), Vector2(0.0165, 0.96), Vector2(0.0165, 1.035), Vector2(0.007, 1.04)], K, 12)
			if far: for s in [-1.0, 1.0]: b.xf = keep * Transform3D(Basis(Vector3.BACK, s * 0.34), Vector3(s * 0.016, 0.040, -0.43)); b.lathe("metal", Vector3(0, -0.20, 0), [Vector2(0.007, 0), Vector2(0.0075, 0.012), Vector2(0.0045, 0.016), Vector2(0.0045, 0.11), Vector2(0.006, 0.112), Vector2(0.006, 0.20)], 8, K); b.xf = keep
		"carbine":
			barrel(b, 0.064, 0.28, 0.60, 0.0095, 0.0080); plate(b, "gloss", [Vector2(-0.385, 0.040), Vector2(-0.385, 0.074), Vector2(-0.13, 0.082), Vector2(-0.13, 0.026)], 0.040, W, 0.009); plate(b, "metal", [Vector2(-0.145, 0.026), Vector2(-0.145, 0.086), Vector2(0.095, 0.086), Vector2(0.110, 0.060), Vector2(0.110, 0.022)], 0.036, K, 0.005); stock(b, "gloss", W, 0.100, 0.365, 0.044, true); grip(b, "gloss", W, 0.028, 0.105, 0.031, 0.050)
			plate(b, "metal", [Vector2(-0.115, 0.028), Vector2(-0.055, 0.028), Vector2(-0.064, -0.105), Vector2(-0.122, -0.092)], 0.023, K, 0.003); guard(b, 0.026, -0.018, 0.042); tube(b, "metal", 0.088, [Vector2(0, 0.14), Vector2(0.006, 0.145), Vector2(0.006, 0.45), Vector2(0, 0.455)], K, 8); plate(b, "metal", [Vector2(-0.575, 0.070), Vector2(-0.580, 0.108), Vector2(-0.572, 0.108), Vector2(-0.555, 0.070)], 0.007, K, 0.001)
			b.box("metal", Vector3(0.0185, 0.070, -0.030), Vector3(0.002, 0.016, 0.055), S.darkened(0.35)); b.box("metal", Vector3(0.026, 0.074, -0.065), Vector3(0.016, 0.007, 0.010), S); b.box("metal", Vector3(0, 0.094, 0.055), Vector3(0.020, 0.016, 0.010), K)
		"guard":
			var G := Color(0.13, 0.15, 0.105); plate(b, "flat", [Vector2(-0.46, 0.044), Vector2(-0.46, 0.082), Vector2(-0.15, 0.088), Vector2(-0.15, 0.032)], 0.044, G, 0.008); for k in 6: for s in [-0.0222, 0.0222]: b.box("flat", Vector3(s, 0.064, -0.19 - k * 0.045), Vector3(0.0015, 0.012, 0.026), K)
			barrel(b, 0.066, 0.44, 0.62, 0.0095, 0.0085); tube(b, "metal", 0.066, [Vector2(0.009, 0.60), Vector2(0.0135, 0.605), Vector2(0.0135, 0.665), Vector2(0.006, 0.67)], K, 12); plate(b, "metal", [Vector2(-0.155, 0.026), Vector2(-0.155, 0.090), Vector2(0.105, 0.090), Vector2(0.115, 0.060), Vector2(0.105, 0.024)], 0.040, K, 0.005); grip(b, "flat", P, 0.028, 0.108, 0.031, 0.052)
			plate(b, "flat", [Vector2(-0.130, 0.028), Vector2(-0.062, 0.028), Vector2(-0.072, -0.080), Vector2(-0.096, -0.155), Vector2(-0.160, -0.138), Vector2(-0.138, -0.070)], 0.026, P, 0.004); guard(b, 0.026, -0.018, 0.044); tube(b, "metal", 0.066, [Vector2(0.012, -0.27), Vector2(0.012, -0.10)], K, 10); stock(b, "flat", G, 0.190, 0.375, 0.062, true)
			b.box("metal", Vector3(0, 0.095, -0.15), Vector3(0.018, 0.009, 0.46), K); for k in 18: b.box("metal", Vector3(0, 0.101, 0.065 - k * 0.025), Vector3(0.020, 0.005, 0.011), K); tube(b, "metal", 0.122, [Vector2(0.015, -0.035), Vector2(0.018, -0.03), Vector2(0.018, 0.035), Vector2(0.015, 0.04)], K, 14); tube(b, "glass", 0.122, [Vector2(0, 0.034), Vector2(0.0165, 0.034)], Color(0.45, 0.12, 0.10), 14); b.box("metal", Vector3(0.022, 0.070, -0.035), Vector3(0.002, 0.016, 0.060), S.darkened(0.35))
		"drum":      # a round magazine under a ribbed jacket, and a front handle of wood
			barrel(b, 0.060, 0.28, 0.52, 0.0095, 0.0085); tube(b, "metal", 0.060, [Vector2(0.014, 0.20), Vector2(0.021, 0.205), Vector2(0.021, 0.44), Vector2(0.014, 0.445)], K.lightened(0.05), 14); for k in 9: tube(b, "metal", 0.060, [Vector2(0.0215, 0.215 + k * 0.024), Vector2(0.0245, 0.218 + k * 0.024), Vector2(0.0245, 0.226 + k * 0.024), Vector2(0.0215, 0.229 + k * 0.024)], K, 14)
			plate(b, "metal", [Vector2(-0.21, 0.030), Vector2(-0.21, 0.086), Vector2(0.090, 0.086), Vector2(0.105, 0.060), Vector2(0.100, 0.024)], 0.042, K, 0.006); tube(b, "metal", -0.042, [Vector2(0, 0.075), Vector2(0.066, 0.078), Vector2(0.072, 0.086), Vector2(0.072, 0.120), Vector2(0.066, 0.128), Vector2(0, 0.131)], P.lightened(0.03), 26); for k in 8: tube(b, "metal", -0.042 + sin(k * PI / 4) * 0.052, [Vector2(0.006, 0.1305), Vector2(0, 0.1335)], S, 6, cos(k * PI / 4) * 0.052)
			grip(b, "gloss", W, 0.028, 0.108, 0.031, 0.030); stock(b, "gloss", W, 0.098, 0.370, 0.050); guard(b, 0.026, -0.016, 0.046); plate(b, "gloss", [Vector2(-0.345, 0.040), Vector2(-0.300, 0.040), Vector2(-0.290, -0.055), Vector2(-0.325, -0.060)], 0.030, W, 0.006); b.box("metal", Vector3(0, 0.096, 0.050), Vector3(0.022, 0.018, 0.012), K); plate(b, "metal", [Vector2(-0.470, 0.066), Vector2(-0.475, 0.100), Vector2(-0.465, 0.100), Vector2(-0.445, 0.066)], 0.007, K, 0.001); b.box("metal", Vector3(0.026, 0.072, -0.02), Vector3(0.014, 0.010, 0.014), S)
		"gilded":
			var G := Color(1.0, 0.74, 0.30); plate(b, "gold", [Vector2(-0.195, 0.034), Vector2(-0.195, 0.060), Vector2(-0.186, 0.068), Vector2(0.028, 0.068), Vector2(0.033, 0.060), Vector2(0.033, 0.034)], 0.029, G, 0.004); plate(b, "gold", [Vector2(-0.178, 0.014), Vector2(-0.178, 0.034), Vector2(0.028, 0.034), Vector2(0.032, 0.016), Vector2(-0.050, 0.010)], 0.026, G.darkened(0.12), 0.003); barrel(b, 0.051, 0.170, 0.206, 0.0085, 0.0085, S); guard(b, 0.014, 0.030, 0.088)
			grip(b, "gold", G.darkened(0.1), 0.020, 0.108, 0.027); for s in [-0.0145, 0.0145]: plate(b, "gloss", [Vector2(-0.012, 0.006), Vector2(0.022, 0.008), Vector2(0.036, -0.076), Vector2(0.010, -0.076), Vector2(0.002, -0.040)], 0.005, Color(0.93, 0.90, 0.82), 0.002, s)
			for e in 5: b.box("gold", Vector3(0, 0.051, 0.004 + e * 0.006), Vector3(0.0305, 0.024, 0.002), G.darkened(0.3), "fblrtd")
			b.box("gold", Vector3(0, 0.072, -0.182), Vector3(0.004, 0.008, 0.007), G); b.box("gold", Vector3(0, 0.072, 0.020), Vector3(0.017, 0.008, 0.008), G)
			for k in 6: for s in [-0.0150, 0.0150]: b.box("gold", Vector3(s, 0.050 + 0.006 * (k % 2), -0.045 - k * 0.020), Vector3(0.001, 0.006, 0.012), G.darkened(0.45))
		"crossbow":
			plate(b, "gloss", [Vector2(-0.44, 0.040), Vector2(-0.44, 0.066), Vector2(0.06, 0.070), Vector2(0.10, 0.050), Vector2(0.09, 0.016), Vector2(-0.12, 0.022)], 0.040, W, 0.008); stock(b, "gloss", W, 0.085, 0.365, 0.040, true); grip(b, "gloss", W, 0.024, 0.100, 0.031, 0.040); guard(b, 0.018, -0.018, 0.040); b.box("metal", Vector3(0, 0.070, -0.18), Vector3(0.012, 0.004, 0.50), S)
			for s in [-1.0, 1.0]:      # the two arms, bent back, and the string to the catch
				var p := Vector3(0, 0.056, -0.43); for e in 6: var q := Vector3(s * 0.30 * (e + 1) / 6.0, 0.056, -0.43 + 0.11 * pow((e + 1) / 6.0, 2.0)); TempleKit._limb(b, p, q, 0.013 - 0.0013 * e, 0.0117 - 0.0013 * e, 7, K, "metal"); p = q
				TempleKit._limb(b, p, Vector3(0, 0.076, -0.02), 0.0016, 0.0016, 4, Color(0.90, 0.86, 0.74), "cloth"); b.box("metal", p, Vector3(0.012, 0.022, 0.016), S)
			tube(b, "gloss", 0.080, [Vector2(0, 0.02), Vector2(0.0045, 0.02), Vector2(0.0045, 0.44), Vector2(0.007, 0.445), Vector2(0, 0.485)], Color(0.75, 0.60, 0.34), 7); for a in 3: b.box("cloth", Vector3([0.0, 0.010, -0.010][a], [0.094, 0.077, 0.077][a], -0.05), Vector3([0.0015, 0.016, 0.016][a], [0.020, 0.0015, 0.0015][a], 0.06), Color(0.80, 0.12, 0.10), "fblrtd"); scope(b, 0.116, -0.060, 0.11, 0.0115); b.xf = b.xf
		"dart":
			var G := Color(0.06, 0.30, 0.18); barrel(b, 0.066, 0.10, 0.66, 0.0105, 0.0105, S); tube(b, "metal", 0.038, [Vector2(0, 0.10), Vector2(0.013, 0.11), Vector2(0.013, 0.34), Vector2(0.008, 0.36), Vector2(0, 0.362)], Color(0.75, 0.60, 0.20), 12); plate(b, "gloss", [Vector2(-0.13, 0.020), Vector2(-0.13, 0.084), Vector2(0.075, 0.084), Vector2(0.095, 0.056), Vector2(0.095, 0.018)], 0.040, G, 0.007); grip(b, "flat", P, 0.024, 0.105, 0.031, 0.040); stock(b, "gloss", G, 0.090, 0.355, 0.044, true); guard(b, 0.020, -0.018, 0.038)
			scope(b, 0.118, -0.070, 0.13, 0.0125); tube(b, "gloss", 0.066, [Vector2(0.011, 0.60), Vector2(0.015, 0.605), Vector2(0.015, 0.63), Vector2(0.011, 0.635)], Color(0.9, 0.5, 0.1), 10)
