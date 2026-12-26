class_name Ink
## Tattoos. Seven designs of our own, drawn with sums and not taken from anywhere, on the forearms, the upper arms and the back of the hand.
## The picture lies on the triangles of the skin itself, a hair above it: it bends with the arm, and a sleeve that hides the skin hides it too.
const DESIGNS := {"lotus": "Lotus", "wheel": "Sun wheel", "kolam": "Kolam knot", "vine": "Vine with leaves", "waves": "Three waves", "feather": "Peacock feather", "tiger": "Tiger stripes"}
const PLACES := {"forearm_L": "Left forearm", "forearm_R": "Right forearm", "upperarm_L": "Left upper arm", "upperarm_R": "Right upper arm"}
const NEXT := {"forearm_L": "hand_L", "forearm_R": "hand_R", "upperarm_L": "forearm_L", "upperarm_R": "forearm_R"}
const PRICE := 400
static var _tex := {}
static func book() -> Dictionary: return GameState.more.get_or_add("ink", {})
static func _line(d: float, w: float) -> float: return 1.0 - smoothstep(w * 0.55, w, absf(d))
## How dark the ink is at x, y (-1..1 across, -2..2 along the arm).
static func dark(k: String, x: float, y: float) -> float:
	var r := Vector2(x, y).length(); var a := atan2(y, x)
	match k:
		"lotus":
			var v := 0.0; for q: Array in [[0.0, 1.05, 0.34], [0.55, 0.98, 0.32], [-0.55, 0.98, 0.32], [1.05, 0.86, 0.28], [-1.05, 0.86, 0.28]]:
				var c := cos(q[0]); var s := sin(q[0]); var u := x * c + (y + 0.45) * s; var t := (-x * s + (y + 0.45) * c) / float(q[1]); if t < 0.0 or t > 1.0: continue
				var half: float = q[2] * sin(PI * pow(t, 0.8)); v = maxf(v, _line(absf(u) - half, 0.055)); if absf(u) < half: v = maxf(v, 0.28 * (1.0 - t)); v = maxf(v, _line(u, 0.02) * float(t < 0.7))
			for i in 3: v = maxf(v, _line(y + 0.62 + 0.13 * i + 0.05 * cos(x * 6.0), 0.04) * float(absf(x) < 0.75 - 0.18 * i))
			return v
		"wheel":
			var v := maxf(maxf(_line(r - 0.42, 0.05), _line(r - 0.52, 0.03)), 1.0 - smoothstep(0.07, 0.10, r)); var ray := fposmod(a, PI / 6.0) / (PI / 6.0)
			if r < 0.42: v = maxf(v, _line((fposmod(a + PI / 12.0, PI / 6.0) - PI / 12.0) * r, 0.022))
			elif r > 0.56 and absf(ray - 0.5) < 0.42 * (1.0 - (r - 0.56) / 0.36): v = 1.0
			return v
		"kolam":
			var v := 0.0; for i in range(-1, 2): for j in range(-2, 3): var d := Vector2(x - i * 0.5, y - j * 0.5).length(); v = maxf(v, 1.0 - smoothstep(0.035, 0.06, d))
			var u := x * TAU; var w := y * TAU; if absf(x) < 0.80 and absf(y) < 1.30: v = maxf(v, _line(sin(u) + sin(w), 0.36) if (int(floor(x * 2.0 + 20.0)) + int(floor(y * 2.0 + 20.0))) % 2 != 0 else _line(sin(u) - sin(w), 0.36))
			return v
		"vine":
			var cx := 0.28 * sin(y * 3.2); var v := _line(x - cx, 0.055) * float(absf(y) < 1.6); for i in range(-4, 5):
				var s := 1.0 if i % 2 == 0 else -1.0; var o := Vector2(0.28 * sin(i * 0.38 * 3.2) + s * 0.27, i * 0.38 + 0.10); var p := (Vector2(x, y) - o).rotated(-s * 0.6); var e := absf(p.y) - 0.13 * (1.0 - pow(clampf(p.x / 0.27, -1, 1), 2.0)); if absf(p.x) < 0.27: v = maxf(v, 1.0 - smoothstep(0.0, 0.03, e)); if absf(p.y) < 0.012: v = 0.15
			return v
		"waves":
			var v := 0.0; for i in 3: v = maxf(v, _line(y - (i - 1) * 0.42 - 0.15 * sin(x * 5.0 + i * 1.3) - 0.04 * sin(x * 15.0), 0.085 - 0.02 * i))
			for i in 5: v = maxf(v, 1.0 - smoothstep(0.03, 0.05, Vector2(x + 0.7 - i * 0.35, y - 0.86 - 0.06 * (i % 2)).length()))
			return v
		"feather":
			var stem := _line(x - 0.10 * sin(y * 1.4), 0.035) * float(y > -1.7 and y < 0.7); var p := Vector2(x, (y - 0.85) * 0.80); var e := p.length(); var v := maxf(stem, maxf(_line(e - 0.48, 0.05), _line(e - 0.32, 0.04))); var h := Vector2(x, y - 0.80).length(); if h < 0.17: v = 1.0
			if y > -1.5 and y < 0.9: var t := clampf((y + 1.5) / 2.4, 0, 1); var wide := 0.16 + 0.50 * t; if absf(x) < wide and e > 0.52: v = maxf(v, _line(fposmod(y * 9.0 - absf(x) * 7.0, 1.0) - 0.5, 0.22) * (1.0 - 0.4 * absf(x) / wide))
			return v
		_: var f := 0.34 * sin(y * 5.5 + absf(x) * 2.2) + 0.10 * sin(y * 13.0); var m := fposmod(y * 2.1 + absf(x) * 0.8 + f * 0.4, 1.0); return smoothstep(0.0, 0.04, 0.42 * (absf(x) + 0.12) - absf(m - 0.5)) * float(absf(x) < 0.95) * float(absf(y) < 1.6)
	return 0.0
static func picture(k: String) -> Texture2D:
	if _tex.has(k): return _tex[k]
	var W := 72; var H := 144; var im := Image.create(W, H, false, Image.FORMAT_RGBA8); var c := Color(0.045, 0.075, 0.085)
	for j in H: for i in W: var x := (i + 0.5) / W * 2.0 - 1.0; var y := 2.0 - (j + 0.5) / H * 4.0; var edge := (1.0 - smoothstep(0.90, 1.0, absf(x))) * (1.0 - smoothstep(1.85, 2.0, absf(y))); im.set_pixel(i, j, Color(c, clampf(dark(k, x, y), 0.0, 1.0) * 0.86 * edge))
	im.generate_mipmaps(); _tex[k] = ImageTexture.create_from_image(im); return _tex[k]
static func _bone_of(rig: CharacterRig, i: int) -> int:
	var s := rig.mesh.skin; if s == null: return i
	var n := s.get_bind_name(i); return rig.skel.find_bone(n) if n != &"" else (s.get_bind_bone(i) if s.get_bind_bone(i) >= 0 else i)
## The triangles of the skin that belong to one bone, with the picture laid round them.
static func patch(rig: CharacterRig, place: String) -> ArrayMesh:
	var bone := rig.skel.find_bone(place); var a0 := rig.skel.get_bone_global_rest(bone).origin; var a1 := rig.skel.get_bone_global_rest(rig.skel.find_bone(NEXT[place])).origin; var ax := a1 - a0; var L := ax.length(); ax /= L
	var left := place.ends_with("L"); var up := place.begins_with("upper"); var face := (Vector3(1.0 if left else -1.0, 0, 0.35) if up else Vector3(0.45 if left else -0.45, 0, 1.0)); face = (face - ax * face.dot(ax)).normalized(); var side := ax.cross(face)
	var o := ArrayMesh.new(); for si in rig.mesh.mesh.get_surface_count():
		if rig.mesh.mesh.surface_get_material(si).resource_name != "skin": continue
		var A := rig.mesh.mesh.surface_get_arrays(si); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]; var B = A[Mesh.ARRAY_BONES]; var G = A[Mesh.ARRAY_WEIGHTS]; var I = A[Mesh.ARRAY_INDEX]; if B == null or V.is_empty(): continue
		var per: int = B.size() / V.size(); var on := PackedByteArray(); on.resize(V.size()); var uv := PackedVector2Array(); uv.resize(V.size()); var P := PackedVector3Array(); P.resize(V.size())
		for i in V.size():
			var w := 0.0; for k in per: if _bone_of(rig, B[i * per + k]) == bone: w += G[i * per + k]
			var d := V[i] - a0; var t := d.dot(ax) / L; if w < 0.25 or t < -0.1 or t > 1.1: continue
			on[i] = 1; var q := d - ax * t * L; var ang := atan2(q.dot(side), q.dot(face)); var mid := 0.45 if up else 0.48; uv[i] = Vector2(0.5 + ang / 2.5, 0.5 + (t - mid) / 0.62); P[i] = V[i] + N[i] * 0.0008
		var J := PackedInt32Array(); var n: int = I.size() if I != null else V.size()
		for i in range(0, n, 3):
			var t0: int = I[i] if I != null else i; var t1: int = I[i + 1] if I != null else i + 1; var t2: int = I[i + 2] if I != null else i + 2; if on[t0] + on[t1] + on[t2] < 3: continue
			var u0 := uv[t0].x; var u1 := uv[t1].x; var u2 := uv[t2].x; if maxf(u0, maxf(u1, u2)) - minf(u0, minf(u1, u2)) > 0.8: continue      # the seam at the back of the arm
			J.append_array([t0, t1, t2])
		if J.is_empty(): continue
		var R := []; R.resize(Mesh.ARRAY_MAX); R[Mesh.ARRAY_VERTEX] = P; R[Mesh.ARRAY_NORMAL] = N; R[Mesh.ARRAY_TEX_UV] = uv; R[Mesh.ARRAY_BONES] = B; R[Mesh.ARRAY_WEIGHTS] = G; R[Mesh.ARRAY_INDEX] = J
		o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, R, [], {}, Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if per == 8 else 0)
	return o
static func wear(rig: CharacterRig) -> void:
	var par := rig.mesh.get_parent(); for c in par.get_children(): if c.has_meta("ink"): par.remove_child(c); c.queue_free()
	for place: String in book():
		if not PLACES.has(place) or not DESIGNS.has(book()[place]): continue
		var m := patch(rig, place); if m.get_surface_count() == 0: continue
		var q := MeshInstance3D.new(); q.mesh = m; q.transform = rig.mesh.transform; q.skin = rig.mesh.skin; q.skeleton = rig.mesh.skeleton; q.layers = rig.mesh.layers; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.set_meta("ink", place)
		var t := StandardMaterial3D.new(); t.albedo_texture = picture(book()[place]); t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; t.texture_repeat = false; t.roughness = 0.55; t.render_priority = 1; q.material_override = t; par.add_child(q)
## Is there bare skin at this place in the clothes one wears now?
static func seen(rig: CharacterRig, place: String) -> bool:
	var m := patch(rig, place); for i in m.get_surface_count():
		var A := m.surface_get_arrays(i); var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]; var J: PackedInt32Array = A[Mesh.ARRAY_INDEX]
		for k in range(0, J.size(), 3): if ((U[J[k]] + U[J[k + 1]] + U[J[k + 2]]) / 3.0).distance_to(Vector2(0.5, 0.5)) < 0.14: return true
	return false
