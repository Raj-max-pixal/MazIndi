class_name ColonyMore
## The yellow lines of the lane, cement blocks that are left from some work, and a climbing tower beside the swing.
static func build(c: Colony, b: MeshBuilder, rock: StaticBody3D) -> void:
	var W := 2.5; var yellow := Color(0.92, 0.70, 0.10); var z := -10.4
	while z < 13.6:
		for sx in [-1.0, 1.0]: var x0: float = sx * (W - 0.20) - 0.045; b.quad("flat", Vector3(x0, c.g(x0, z + 0.7) + 0.078, z + 0.7), Vector3(x0 + 0.09, c.g(x0 + 0.09, z + 0.7) + 0.078, z + 0.7), Vector3(x0 + 0.09, c.g(x0 + 0.09, z) + 0.078, z), Vector3(x0, c.g(x0, z) + 0.078, z), yellow.darkened(0.12 * absf(sin(z * 3.0))))
		z += 0.7
	var r := RandomNumberGenerator.new(); r.seed = 9; var o := Vector3(3.95, c.g(3.95, -5.2), -5.2)      # the blocks: three rows, the top one not full
	for k in 3: for i in 4 - k: for j in 2: if k < 2 or j == 0: var p := o + Vector3(-0.22 + j * 0.44, 0.10 + k * 0.205, (i - (3 - k) * 0.5) * 0.43) + Vector3(r.randf_range(-0.02, 0.02), 0, r.randf_range(-0.02, 0.02)); b.box("concrete", p, Vector3(0.40, 0.19, 0.39), Color(0.60, 0.59, 0.57).darkened(0.12 * r.randf()), "fblrtd"); for q in [-0.09, 0.09]: b.box("flat", p + Vector3(0, 0.0965, q), Vector3(0.24, 0.002, 0.11), Color(0.16, 0.16, 0.16), "t")
	c._solid(rock, o + Vector3(0, 0.3, 0), Vector3(0.9, 0.62, 1.75)); frame(c, b, rock, Vector3(-7.1, c.g(-7.1, 9.2), 9.2))
## Two towers with a roof, a bridge of ropes between them, a dome of pipes, a blue and a yellow slide.
static func frame(c: Colony, b: MeshBuilder, rock: StaticBody3D, o: Vector3) -> void:
	var red := Color(0.82, 0.14, 0.12); var yel := Color(0.94, 0.72, 0.10); var blue := Color(0.10, 0.38, 0.84); var green := Color(0.14, 0.54, 0.30); var low := minf(c.g(o.x - 1.8, o.z), c.g(o.x + 1.8, o.z)) - o.y
	b.box("flat", o + Vector3(0, low * 0.5 + 0.02, 0), Vector3(4.2, 0.16 - low, 3.4), Color(0.08, 0.46, 0.46), "fblrt")
	for t in [-1.05, 1.05]:
		for sx in [-0.42, 0.42]: for sz in [-0.42, 0.42]: ShoreNets.bar(b, "metal", o + Vector3(t + sx, 0.05, sz), o + Vector3(t + sx, 2.25, sz), 0.035, red)
		b.box("flat", o + Vector3(t, 1.20, 0), Vector3(0.90, 0.06, 0.90), yel, "fblrtd"); for sz in [-0.43]: for h in [1.5, 1.75]: ShoreNets.bar(b, "metal", o + Vector3(t - 0.42, h, sz), o + Vector3(t + 0.42, h, sz), 0.02, yel)
		for k in 4: var a := k * PI / 2; var d := a + PI / 2; b.quad("cloth", o + Vector3(t, 2.25, 0) + Vector3(cos(a + PI / 4), 0, sin(a + PI / 4)) * 0.72, o + Vector3(t, 2.25, 0) + Vector3(cos(d + PI / 4), 0, sin(d + PI / 4)) * 0.72, o + Vector3(t, 2.80, 0), o + Vector3(t, 2.80, 0), [blue, green][int(t > 0)]); b.quad("cloth", o + Vector3(t, 2.25, 0) + Vector3(cos(d + PI / 4), 0, sin(d + PI / 4)) * 0.72, o + Vector3(t, 2.25, 0) + Vector3(cos(a + PI / 4), 0, sin(a + PI / 4)) * 0.72, o + Vector3(t, 2.80, 0), o + Vector3(t, 2.80, 0), [blue, green][int(t > 0)].darkened(0.3))
		for i in 4: ShoreNets.bar(b, "metal", o + Vector3(t - 0.3, 0.28 + i * 0.28, -0.52), o + Vector3(t + 0.3, 0.28 + i * 0.28, -0.52), 0.022, yel)
		for sx in [-0.3, 0.3]: ShoreNets.bar(b, "metal", o + Vector3(t + sx, 0.05, -0.56), o + Vector3(t + sx, 1.5, -0.48), 0.022, yel)
		var col: Color = blue if t < 0 else yel; var was := b.xf; var n := 6      # the slide, flat at its end
		for i in n: var u := float(i) / n; var v := float(i + 1) / n; var A := o + Vector3(t, 1.22 - 1.05 * smoothstep(0.0, 1.0, u), 0.45 + 1.25 * u); var B := o + Vector3(t, 1.22 - 1.05 * smoothstep(0.0, 1.0, v), 0.45 + 1.25 * v); var w := Vector3(0.27, 0, 0); b.quad("gloss", B - w, B + w, A + w, A - w, col); b.quad("gloss", B + w, B - w, A - w, A + w, col.darkened(0.3)); for sd in [-1.0, 1.0]: var e: Vector3 = w * sd; b.quad("gloss", A + e, B + e, B + e + Vector3.UP * 0.16, A + e + Vector3.UP * 0.16, col); b.quad("gloss", B + e, A + e, A + e + Vector3.UP * 0.16, B + e + Vector3.UP * 0.16, col)
		b.xf = was; c._solid(rock, o + Vector3(t, 0.65, 0), Vector3(0.9, 1.25, 0.9)); c._solid(rock, o + Vector3(t, 0.55, 1.05), Vector3(0.56, 0.06, 1.65), 0.0)
	for i in 5: var x := -0.48 + i * 0.24; b.box("wood", o + Vector3(x, 1.14 - 0.12 * cos(x / 0.55 * PI / 2), 0), Vector3(0.16, 0.035, 0.62), Color(0.50, 0.33, 0.18), "fblrtd")      # the bridge
	for sz in [-0.34, 0.34]: for i in 4: var x0 := -0.60 + i * 0.30; var x1 := x0 + 0.30; ShoreNets.bar(b, "flat", o + Vector3(x0, 1.72 - 0.10 * cos(x0 / 0.6 * PI / 2), sz), o + Vector3(x1, 1.72 - 0.10 * cos(x1 / 0.6 * PI / 2), sz), 0.016, Color(0.80, 0.74, 0.58))
