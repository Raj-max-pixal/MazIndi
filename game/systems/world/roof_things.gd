class_name RoofThings extends RefCounted
## What lies on the sheds of an Indian street: old tyres and stones against the wind, a blue sheet over the leak, moss where the rain stays.
static func tin(b: ChunkBuilder, c: Vector3, d: Vector3, e: Vector3, hl: float, hw: float, rise: float, sd: int) -> void:
	var r := RandomNumberGenerator.new(); r.seed = sd * 7 + 3; if hl < 1.2 or hw < 1.0: return
	var m := b.base; var keep := m.xf; var run := Vector2(hw, rise).length()
	for side: float in [1.0, -1.0]:
		# x along the ridge, y out of the sheet, z down the slope
		var z := (e * side * hw - Vector3.UP * rise).normalized(); var x := (Vector3.UP.cross(z)).normalized(); var y := z.cross(x).normalized(); m.xf = Transform3D(Basis(x, y, z), c + Vector3.UP * rise)
		for i in r.randi_range(1, 3) if r.randf() < 0.62 else 0: _tyre(m, Vector3(r.randf_range(-hl + 0.7, hl - 0.7), 0.02, r.randf_range(0.5, maxf(0.55, run - 0.6))), r)
		for i in r.randi_range(2, 6) if r.randf() < 0.55 else 0:
			var s := r.randf_range(0.07, 0.15); m.lathe("concrete", Vector3(r.randf_range(-hl + 0.3, hl - 0.3), 0, r.randf_range(0.3, maxf(0.35, run - 0.3))), [Vector2(s, 0), Vector2(s * 0.95, s * 0.6), Vector2(0, s * 0.9)], 6, Color(0.50, 0.44, 0.38) * r.randf_range(0.8, 1.1))
		if r.randf() < 0.30 and hl > 1.9 and run > 1.7:      # the sheet over the leak, held by bricks
			var w := r.randf_range(0.8, minf(1.7, hl - 0.9)); var l := r.randf_range(0.6, minf(1.2, run * 0.42)); var o := Vector3(r.randf_range(-hl + w, hl - w), 0.018, run * 0.5); var col: Color = [Color(0.06, 0.24, 0.56), Color(0.07, 0.30, 0.62), Color(0.72, 0.42, 0.06), Color(0.16, 0.18, 0.20)][r.randi() % 4]
			m.quad("cloth", o + Vector3(-w, 0, l), o + Vector3(w, 0, l * 0.94), o + Vector3(w * 0.97, 0, -l), o + Vector3(-w * 0.95, 0, -l * 0.96), col)
			for k in 4: m.box("brick", o + Vector3(w * (0.86 if k % 2 else -0.86), 0.045, l * (0.82 if k > 1 else -0.82)), Vector3(0.21, 0.08, 0.10), Color(0.62, 0.30, 0.20), "fblrt")
		for i in r.randi_range(2, 5) if r.randf() < 0.5 else 0:      # moss creeps up from the edge
			var w := r.randf_range(0.25, 0.9); var h := r.randf_range(0.18, 0.6); var q := Vector3(r.randf_range(-hl + w, hl - w), 0.011, run - 0.05); var g := Color(0.16, 0.24, 0.07).lerp(Color(0.30, 0.34, 0.10), r.randf())
			for k in 4: var u := (k - 1.5) * w * 0.5; var t := h * r.randf_range(0.45, 1.0); m.quad("flat", q + Vector3(u - w * 0.26, 0, 0), q + Vector3(u + w * 0.26, 0, 0), q + Vector3(u + w * 0.16, 0, -t), q + Vector3(u - w * 0.18, 0, -t * 0.9), g)
	m.xf = keep
static func _tyre(m: MeshBuilder, p: Vector3, r: RandomNumberGenerator) -> void:
	var k := r.randf_range(0.8, 1.15); m.lathe("flat", p, [Vector2(0.17, 0.02) * k, Vector2(0.28, 0.0) * k, Vector2(0.315, 0.05) * k, Vector2(0.315, 0.12) * k, Vector2(0.28, 0.17) * k, Vector2(0.19, 0.155) * k, Vector2(0.17, 0.10) * k, Vector2(0.17, 0.02) * k], 14, Color(0.055, 0.055, 0.06))
