class_name Parts
## What is bolted on: roof glass, fin, lips, sills, fog lamps, pipes, bull bars, spare wheel, roof carrier, scoops; on two wheels carriers, crash bars, screens, bags and boxes.
## Which of them a model has is drawn from its name once and stays.
const FITS := {
	"small": [["pano", 0.25], ["fin", 0.45], ["sill", 0.35], ["fog", 0.55], ["lip", 0.35], ["strip", 0.3], ["rack", 0.08]],
	"family": [["pano", 0.4], ["fin", 0.6], ["sill", 0.25], ["fog", 0.5], ["pipes", 0.45], ["lip", 0.45], ["strip", 0.45]],
	"tall": [["pano", 0.35], ["fin", 0.6], ["sill", 0.7], ["fog", 0.6], ["pipes", 0.35], ["guard", 0.28], ["spare", 0.24], ["steps", 0.45], ["rack", 0.16]],
	"fast": [["fin", 0.2], ["sill", 0.5], ["pipes", 0.8], ["scoop", 0.5], ["splitter", 0.6]],
	"rough": [["fog", 0.7], ["guard", 0.6], ["steps", 0.5], ["scoop", 0.3], ["rack", 0.3]],
	"old": [["fog", 0.4], ["pipes", 0.3], ["strip", 0.7], ["rack", 0.15]]}
const SORT := {"hatch": "small", "kutti": "small", "car": "family", "sedan": "family", "luxury": "family", "suv": "tall", "sport": "fast", "hyper": "fast", "jeep": "rough", "pickup": "rough", "van": "old", "raja": "old", "rani": "old", "begum": "old"}
const TWOS := [["carrier", 0.35], ["bars", 0.45], ["screen", 0.35], ["bags", 0.22], ["box", 0.22], ["mud", 0.4]]
static func list(id: String) -> Array:
	var k: String = Motors.CAT[id][2]; var r := RandomNumberGenerator.new(); r.seed = hash("parts " + id); var o := []; var L: Array = FITS.get(SORT.get(k, ""), TWOS if Vehicle.SPECS[k].size.x < 1.0 and k != "cycle" else [])
	for q in L: if r.randf() < q[1]: o.append(q[0])
	if k in ["racer"]: o.erase("carrier"); o.erase("bags"); o.erase("box"); o.erase("bars"); o.erase("screen")
	if "rack" in o: o.erase("fin"); o.erase("pano")
	if "r" in Makers.extras(id) or "d" in Makers.extras(id): o.erase("pano"); o.erase("rack")
	if "s" in Makers.extras(id): o.erase("lip")
	if "sill" in o or k == "pickup": o.erase("steps")
	return o
static func fit(g: MeshBuilder, p: Dictionary, k: String, id: String, top: float, S: Vector3, at: Callable) -> bool:
	if id == "" or not SORT.has(k): return false
	var L := list(id); var f := Shapes.facts(k); if L.is_empty() or f.is_empty(): return false
	var box: AABB = p.box; var z0: float = box.position.z; var z1: float = box.end.z; var mid := (z0 + z1) / 2; var chrome := Color(0.80, 0.82, 0.85); var black := Color(0.035, 0.035, 0.04); var X := S.x / 2; var len: float = f.fa - f.ra - f.r * 2.6; var mz: float = (f.fa + f.ra) / 2
	var up := 0.014 + 0.05 * absf(Shapes.plan(id).slope)
	for n in L:
		match n:
			"pano":
				var z := mid + S.z * 0.09; while z > mid - S.z * 0.20:
					var a: float = at.call(p.t, z, 0.15, 0.0); var c: float = at.call(p.t, z - 0.15, 0.15, 0.0); if a > top - 0.07 and c > top - 0.07: g.quad("gloss", Vector3(-X * 0.50, a + up, z), Vector3(X * 0.50, a + up, z), Vector3(X * 0.50, c + up, z - 0.15), Vector3(-X * 0.50, c + up, z - 0.15), Color(0.015, 0.018, 0.022))
					z -= 0.15
			"fin": var z := mid - S.z * 0.19; var y: float = at.call(p.t, z, 0.15, top); g.box("gloss", Vector3(0, y + 0.028, z), Vector3(0.03, 0.06, 0.13), black, "fblrt")
			"sill": for sd in [-1.0, 1.0]: g.box("gloss", Vector3(sd * (X - 0.012), f.r * 0.86, mz), Vector3(0.05, 0.13, len), black, "fblrtd")
			"strip": for sd in [-1.0, 1.0]: g.box("metal", Vector3(sd * (X + 0.004), f.r * 1.75, mz), Vector3(0.018, 0.028, len * 0.97), chrome, "fblrtd")
			"steps": for sd in [-1.0, 1.0]: g.box("metal", Vector3(sd * (X + 0.05), f.r * 0.82, mz), Vector3(0.11, 0.035, len * 0.94), Color(0.45, 0.46, 0.48), "fblrtd"); for e in [-0.35, 0.35]: g.box("gloss", Vector3(sd * (X - 0.02), f.r * 0.82, mz + e * len), Vector3(0.12, 0.03, 0.04), black, "fbtd")
			"fog": var y := 0.33 if k != "jeep" else 0.60; var z: float = at.call(p.f, y, 0.08, S.z / 2); for sd in [-1.0, 1.0]: g.box("gloss", Vector3(sd * X * 0.68, y, z - 0.05), Vector3(0.17, 0.10, 0.09), black, "flrtd"); g.box("lampw", Vector3(sd * X * 0.68, y, z - 0.002), Vector3(0.09, 0.055, 0.012), Color(0.95, 0.94, 0.86), "f")
			"pipes": var z: float = at.call(p.b, 0.28, 0.08, -S.z / 2); for sd in [-1.0, 1.0]: g.box("metal", Vector3(sd * X * 0.62, 0.235, z - 0.02), Vector3(0.13, 0.055, 0.13), chrome, "blrtd"); g.box("gloss", Vector3(sd * X * 0.62, 0.235, z - 0.086), Vector3(0.105, 0.035, 0.002), Color(0.01, 0.01, 0.01), "b")
			"lip": var y: float = minf(at.call(p.t, z0 + 0.15, 0.15, 0.9), at.call(p.t, z0 + 0.01, 0.15, 0.9)); g.box("gloss", Vector3(0, y + 0.02, z0 + 0.13), Vector3(S.x * 0.68, 0.022, 0.13), black, "fblrtd"); for e in [-0.5, 0.0, 0.5]: g.box("gloss", Vector3(e * S.x * 0.5, y + 0.01, z0 + 0.15), Vector3(0.04, 0.04, 0.06), black, "fblr")
			"splitter": var z: float = at.call(p.f, 0.20, 0.08, S.z / 2); g.box("gloss", Vector3(0, 0.145, z - 0.16), Vector3(S.x * 0.74, 0.022, 0.30), black, "flrtd")
			"scoop": var z: float = f.g1 + (z1 - f.g1) * 0.42; var y: float = at.call(p.t, z, 0.15, 0.8); g.box("gloss", Vector3(0, y + 0.03, z), Vector3(S.x * 0.24, 0.07, 0.34), black, "fblrt")
			"guard":
				var z: float = maxf(at.call(p.f, 0.48, 0.08, S.z / 2), at.call(p.f, 0.72, 0.08, S.z / 2)) + 0.09; for y in [0.36, 0.56, 0.80]: g.box("metal", Vector3(0, y, z), Vector3(S.x * (0.70 if y < 0.7 else 0.44), 0.042, 0.042), chrome, "fblrtd")
				for sd in [-1.0, 1.0]: g.box("metal", Vector3(sd * S.x * 0.20, 0.57, z), Vector3(0.042, 0.46, 0.04), chrome, "fblr"); g.box("gloss", Vector3(sd * S.x * 0.20, 0.42, z - 0.10), Vector3(0.05, 0.06, 0.20), black, "lrtd")
			"spare":
				var y := S.y * 0.56; var z: float = at.call(p.b, y, 0.08, -S.z / 2); g.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, y, z)); g.lathe("gloss", Vector3.ZERO, [Vector2(0.31, 0.02), Vector2(0.325, 0.06), Vector2(0.325, 0.16), Vector2(0.30, 0.19), Vector2(0.0, 0.195)], 22, Color(0.03, 0.03, 0.033)); g.lathe("metal", Vector3.ZERO, [Vector2(0.315, 0.186), Vector2(0.29, 0.199), Vector2(0.27, 0.199)], 22, chrome); g.xf = Transform3D()
			"rack":
				var z := mid - S.z * 0.06; var y := top + 0.10; for sd in [-1.0, 1.0]: g.box("metal", Vector3(sd * X * 0.62, y, z), Vector3(0.028, 0.028, S.z * 0.32), Color(0.5, 0.51, 0.53), "fblrtd"); for e in [-0.5, 0.5]: g.box("metal", Vector3(sd * X * 0.62, y - 0.06, z + e * S.z * 0.30), Vector3(0.028, 0.14, 0.028), Color(0.4, 0.4, 0.42), "fblr")
				for i in 6: g.box("metal", Vector3(0, y - 0.01, z + (i - 2.5) * S.z * 0.06), Vector3(X * 1.24, 0.018, 0.024), Color(0.5, 0.51, 0.53), "fbtd")
				g.box("linen", Vector3(-0.12, y + 0.12, z - 0.1), Vector3(0.52, 0.20, 0.72), Color(0.24, 0.20, 0.13), "fblrt"); g.box("gloss", Vector3(0.28, y + 0.10, z + 0.12), Vector3(0.24, 0.16, 0.44), Color(0.34, 0.06, 0.06), "fblrt")
	return true
## Two wheels: at the front wheel z is half the axle distance, the seat ends over the rear wheel.
static func two(g: MeshBuilder, k: String, id: String) -> void:
	if id == "": return
	var S: Vector3 = Vehicle.SPECS[k].size; var base: float = Vehicle.SPECS[k].base; var chrome := Color(0.78, 0.80, 0.83); var black := Color(0.035, 0.035, 0.04); var step := k in ["moped", "scooter", "escooter", "vandi"]; var zr := -base / 2
	for n in list(id):
		match n:
			"carrier": for sd in [-1.0, 1.0]: g.box("metal", Vector3(sd * 0.10, 0.86, zr - 0.16), Vector3(0.018, 0.018, 0.34), chrome, "fblrtd"); for e in 3: g.box("metal", Vector3(0, 0.86, zr - 0.30 + e * 0.13), Vector3(0.20, 0.016, 0.018), chrome, "fbtd")
			"box": g.box("gloss", Vector3(0, 1.02, zr - 0.22), Vector3(0.38, 0.28, 0.34), black, "fblrtd"); g.box("gloss", Vector3(0, 1.17, zr - 0.22), Vector3(0.34, 0.03, 0.30), Color(0.07, 0.07, 0.075), "fblrt"); g.box("lampr", Vector3(0, 0.98, zr - 0.392), Vector3(0.26, 0.05, 0.006), Color(0.6, 0.03, 0.03), "b"); g.box("metal", Vector3(0, 0.87, zr - 0.20), Vector3(0.16, 0.02, 0.30), chrome, "lrbd")
			"bags": if not step: for sd in [-1.0, 1.0]: g.box("linen", Vector3(sd * 0.23, 0.62, zr + 0.02), Vector3(0.14, 0.28, 0.40), Color(0.15, 0.09, 0.05), "fblrtd"); g.box("linen", Vector3(sd * 0.232, 0.71, zr + 0.02), Vector3(0.15, 0.12, 0.42), Color(0.20, 0.12, 0.07), "fblrt"); g.box("metal", Vector3(sd * 0.31, 0.62, zr + 0.02), Vector3(0.006, 0.05, 0.04), chrome, "lr")
			"bars": if not step: for sd in [-1.0, 1.0]: g.box("metal", Vector3(sd * 0.20, 0.52, base * 0.20), Vector3(0.24, 0.026, 0.026), chrome, "fbtd"); g.box("metal", Vector3(sd * 0.32, 0.42, base * 0.20), Vector3(0.026, 0.22, 0.026), chrome, "fblrtd"); g.box("metal", Vector3(sd * 0.20, 0.32, base * 0.20), Vector3(0.24, 0.026, 0.026), chrome, "fbtd")
