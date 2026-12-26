class_name HerLook
## What Yazhini wears beyond the plain clothes: a black jacket with a peacock on the back, a high ponytail with a gold band, gold bangles and bell earrings.
## Each piece is made once and shared.
static var _jk: Array = []
static var _cut := {}
static var _pm: StandardMaterial3D
static func _pin(rig: CharacterRig, bone: String, m: Mesh, mat: Material = null) -> void: var a := BoneAttachment3D.new(); a.bone_name = bone; a.set_meta("worn", true); rig.skel.add_child(a); var i := MeshInstance3D.new(); i.mesh = m; i.material_override = mat; a.add_child(i)
static func _rest(rig: CharacterRig, n: String) -> Vector3: return rig.skel.get_bone_global_rest(rig.skel.find_bone(n)).origin
# --- the jacket ----------------------------------------------------------------------------------------------------
static func jacket(rig: CharacterRig) -> void:
	if _jk.is_empty(): _jk = _sew(Wardrobe.body("woman_tee").joints)
	for q in _jk: var i := MeshInstance3D.new(); i.mesh = q; i.set_meta("worn", true); rig.skel.add_child(i); i.skin = rig.mesh.skin; i.skeleton = NodePath("..")
static func _sew(J: PackedVector3Array) -> Array:
	var a := Wardrobe.piece("hero_jacket", "top", J); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var b: PackedInt32Array = a[Mesh.ARRAY_BONES]; var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; var nn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	for i in v.size():      # cut to her size: arms and body go closer to their bones
		var p := v[i]; var k := i * 4; var g := Vector3.ZERO; for j in 4:
			var x := b[k + j]; var y := w[k + j]; if y <= 0.0: continue
			var s := 11 if x >= 16 else 0; var n := x - s
			if n in [6, 7]: var A := J[x]; var D := J[x + 1] - A; var t := clampf((p - A).dot(D) / D.length_squared(), 0, 1); g += (A + D * t - p) * y * 0.20 * (smoothstep(0.15, 0.55, t) if n == 6 else 1.0)
			elif n <= 5: g += (1.0 - smoothstep(J[3].y - 0.26, J[3].y - 0.10, p.y)) * Vector3(-p.x * 0.13, 0, (J[1].z - p.z) * (0.06 if p.z > 0.0 else 0.10)) * y
		v[i] = p + g + nn[i] * 0.010 * smoothstep(J[3].y - 0.28, J[3].y - 0.12, p.y)      # room for the shirt at the shoulders
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_CUSTOM0] = null; a[Mesh.ARRAY_COLOR] = null; var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var m := StandardMaterial3D.new(); m.albedo_color = Color(0.030, 0.030, 0.036); m.roughness = 0.62; m.cull_mode = BaseMaterial3D.CULL_DISABLED; o.surface_set_material(0, m)
	return [o, _stitch(a, J)]
## The embroidery lies on the same cloth, a hair above it: once big on the back, once small on the heart side.
static func _stitch(a: Array, J: PackedVector3Array) -> ArrayMesh:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var q := []; q.resize(Mesh.ARRAY_MAX); var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var B := PackedInt32Array(); var W := PackedFloat32Array(); var I := PackedInt32Array()
	var c := J[3]; for part in [[Vector2(0, c.y - 0.185), 0.31, -1.0], [Vector2(0.088, c.y - 0.125), 0.075, 1.0]]:
		var at := {}; var mid: Vector2 = part[0]; var size: float = part[1]; var side: float = part[2]
		for t in range(0, ix.size(), 3):
			var M := (n[ix[t]] + n[ix[t + 1]] + n[ix[t + 2]]) / 3.0; if M.z * side < 0.30: continue
			var P3 := (v[ix[t]] + v[ix[t + 1]] + v[ix[t + 2]]) / 3.0; if (P3.z - J[2].z) * side < 0.0 or absf(P3.x - mid.x) > size * 0.62 or absf(P3.y - mid.y) > size * 0.62: continue
			for k in 3:
				var i := ix[t + k]; if not at.has(i):
					at[i] = V.size(); V.append(v[i] + n[i] * 0.0022); N.append(n[i]); U.append(Vector2(0.5 + (v[i].x - mid.x) / size * side, 0.5 - (v[i].y - mid.y) / size)); for j in 4: B.append(a[Mesh.ARRAY_BONES][i * 4 + j]); W.append(a[Mesh.ARRAY_WEIGHTS][i * 4 + j])
				I.append(at[i])
	q[Mesh.ARRAY_VERTEX] = V; q[Mesh.ARRAY_NORMAL] = N; q[Mesh.ARRAY_TEX_UV] = U; q[Mesh.ARRAY_BONES] = B; q[Mesh.ARRAY_WEIGHTS] = W; q[Mesh.ARRAY_INDEX] = I; var o := ArrayMesh.new(); if I.is_empty(): return o
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q); var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/people/peacock.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.alpha_scissor_threshold = 0.4; m.texture_repeat = false; m.roughness = 0.85; m.metallic_specular = 0.15; m.cull_mode = BaseMaterial3D.CULL_DISABLED; o.surface_set_material(0, m); return o
# --- hair ----------------------------------------------------------------------------------------------------------
## The tail of the plain ponytail is taken off, and a full one starts high on the back of the head.
static func ponytail(rig: CharacterRig, col: Color) -> void:
	if rig.hair == null or rig.hair.mesh == null: return
	var E := Wardrobe.eyes(rig); var C := E + Vector3(0, 0.030, -0.095); var src := rig.hair.mesh as ArrayMesh; if not _cut.has(src): _cut[src] = _trim(src, C)
	var keep := rig.hair.get_surface_override_material(0); rig.hair.mesh = _cut[src]; rig.hair.set_surface_override_material(0, keep)
	var H := _rest(rig, "head"); var d := Vector3(0, 0.72, -0.69); var base := C + d * 0.112 - H; if _pm == null or _pm.get_meta("c") != col: _pm = _strands(col)
	var b := MeshBuilder.new(); for i in 9:
		var a := TAU * i / 8.0; var r := 0.0 if i == 8 else 0.014; var o := Vector3(cos(a) * r, sin(a) * r * 0.6, sin(a) * r * 0.5); var sp := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 8 else 0.011); var L := 0.92 + 0.08 * sin(i * 2.4)
		Wardrobe.tube(b, "hair", [base - d * 0.012 + o * 0.7, base + d * 0.022 + o * 0.8, base + Vector3(0, 0.036, -0.052) + o + sp * 0.5, base + Vector3(0, 0.012, -0.092) + o + sp, base + Vector3(0, -0.075 * L, -0.108) + o + sp * 1.2, base + Vector3(0, -0.150 * L, -0.100) + o + sp * 1.3, base + Vector3(0, -0.225 * L, -0.088) + o * 0.7 + sp, base + Vector3(0, -0.290 * L, -0.080) + sp * 0.4], [0.011, 0.013, 0.021, 0.024, 0.023, 0.020, 0.014, 0.002], Color.WHITE, 7)
	_pin(rig, "head", b.commit(), _pm); var g := MeshBuilder.new(); g.xf = Transform3D(Basis(Vector3.RIGHT, -0.76), base + d * 0.006); for k in 3: g.lathe("metal", Vector3(0, -0.010 + k * 0.009, 0), [Vector2(0.021, 0), Vector2(0.0275, 0.002), Vector2(0.0275, 0.006), Vector2(0.021, 0.008)], 22, Color(0.95, 0.72, 0.24)); _pin(rig, "head", g.commit(), _gold())
static func _trim(m: ArrayMesh, C: Vector3) -> ArrayMesh:
	var a := m.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var I := PackedInt32Array(); for t in range(0, ix.size(), 3):
		var far := false; for k in 3: var p := v[ix[t + k]] - C; far = far or Vector3(p.x / 0.100, p.y / 0.125, p.z / 0.128).length() > 1.12 and p.z < -0.02
		if not far: I.append_array([ix[t], ix[t + 1], ix[t + 2]])
	a[Mesh.ARRAY_INDEX] = I; a[Mesh.ARRAY_CUSTOM0] = null; var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); o.surface_set_material(0, m.surface_get_material(0)); return o
static func _strands(col: Color) -> StandardMaterial3D:
	var im := Image.create_empty(64, 16, false, Image.FORMAT_RGB8); var r := RandomNumberGenerator.new(); r.seed = 4; for x in 64: var f := r.randf_range(0.45, 1.25); for y in 16: im.set_pixel(x, y, Color(f, f, f) * r.randf_range(0.92, 1.0) * 0.75)
	im.generate_mipmaps(); var m := StandardMaterial3D.new(); m.albedo_texture = ImageTexture.create_from_image(im); m.albedo_color = Color(col.r, col.g, col.b) * 0.62; m.roughness = 0.42; m.uv1_scale = Vector3(1, 0.6, 1); m.set_meta("c", col); return m
# --- gold ----------------------------------------------------------------------------------------------------------
static var _gm: StandardMaterial3D
static func _gold() -> StandardMaterial3D:
	if _gm == null: _gm = StandardMaterial3D.new(); _gm.albedo_color = Color(0.93, 0.66, 0.20); _gm.metallic = 0.75; _gm.roughness = 0.26; _gm.emission_enabled = true; _gm.emission = Color(0.20, 0.12, 0.02)
	return _gm
static func gold(rig: CharacterRig, what: String, c: Color) -> void:
	match what:
		"bangles":
			for s in ["L", "R"]:
				var b := MeshBuilder.new(); var d := _rest(rig, "hand_" + s) - _rest(rig, "forearm_" + s); var y := d.normalized(); var x := Vector3.BACK.cross(y).normalized(); for k in 4: b.xf = Transform3D(Basis(x, y, x.cross(y)), d * (0.80 + 0.045 * k)); b.lathe("metal", Vector3.ZERO, [Vector2(0.0315, 0), Vector2(0.0345, 0.0015), Vector2(0.0345, 0.005), Vector2(0.0315, 0.0065)], 22, c)
				_pin(rig, "forearm_" + s, b.commit(), _gold())
		"jhumka":
			var E := Wardrobe.eyes(rig); var H := _rest(rig, "head"); var x := 0.070; var z := E.z - 0.092; var y := E.y - 0.052
			for i in rig.head.mesh.get_surface_count(): if (rig.head.mesh as ArrayMesh).surface_get_name(i) == "skin": for p: Vector3 in rig.head.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]: if absf(p.y - y) < 0.012 and absf(p.z - z) < 0.026 and absf(p.x) > x and absf(p.x) < 0.1: x = absf(p.x); z = p.z
			var b := MeshBuilder.new(); for s in [-1.0, 1.0]: var o := Vector3(s * (x + 0.002), y, z) - H; b.lathe("metal", o + Vector3(0, -0.004, 0), [Vector2(0, -0.004), Vector2(0.005, 0), Vector2(0, 0.004)], 10, c); b.lathe("metal", o + Vector3(0, -0.012, 0), [Vector2(0.0012, 0), Vector2(0.0012, 0.008)], 6, c); b.lathe("metal", o + Vector3(0, -0.027, 0), [Vector2(0.0, 0.002), Vector2(0.0115, 0.0), Vector2(0.0105, 0.006), Vector2(0.006, 0.012), Vector2(0.0, 0.015)], 14, c); for k in 7: b.lathe("metal", o + Vector3(cos(TAU * k / 7) * 0.0095, -0.031, sin(TAU * k / 7) * 0.0095), [Vector2(0, -0.0022), Vector2(0.0022, 0), Vector2(0, 0.0022)], 6, c)
			_pin(rig, "head", b.commit(), _gold())
