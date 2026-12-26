class_name FeastCorner extends Node3D
## What people do on a festival day beside the decorated street: at Pongal three pots boil over between sugar cane, at Diwali lamps and a fire fountain, at Holi plates of colour.
## Season puts one near you. It is gone with the day.
var main: Node
var kind := ""
var _p: Array[CPUParticles3D] = []
var _lit := 0
var _flames: Array[MeshInstance3D] = []
static func make(m: Node, par: Node3D, f: String, at: Vector3, yaw: float) -> void:
	if not f in ["Pongal", "Diwali", "Holi"]: return
	var c := FeastCorner.new(); c.main = m; c.kind = f; par.add_child(c); c.global_position = at; c.rotation.y = yaw; c._build()
func _spot(p: Vector3, label: String, f: Callable) -> void: var s := Fair.Spot.new(); s.label = label; s.f = f; s.position = p; add_child(s)
func _man(look: String, p: Vector3, yaw: float, act: String, n: String, tint := {}) -> Interior.Person: var q := Cast.person(self, main, look, global_transform * p, yaw, act, n, tint); q.position = p; q.rotation.y = yaw; return q
func _glow(p: Vector3, c: Color, e: float) -> void: var l := OmniLight3D.new(); l.position = p; l.light_color = c; l.light_energy = e; l.omni_range = 5.0; l.shadow_enabled = false; l.distance_fade_enabled = true; l.distance_fade_begin = 30; add_child(l)
func _bits(p: Vector3, col: Color, n: int, up: float, size := 0.05, life := 1.2) -> CPUParticles3D:
	var q := CPUParticles3D.new(); q.emitting = false; q.amount = n; q.lifetime = life; q.position = p; q.direction = Vector3.UP; q.spread = 24; q.initial_velocity_min = up * 0.6; q.initial_velocity_max = up; q.gravity = Vector3(0, -5.0, 0); var m := SphereMesh.new(); m.radius = size / 2; m.height = size; m.radial_segments = 5; m.rings = 3
	var t := StandardMaterial3D.new(); t.albedo_color = col; t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.material = t; q.mesh = m; add_child(q); _p.append(q); return q
## A big pattern of powder in rings of petals, 2.4 m across.
func _rangoli(b: MeshBuilder, cols: Array) -> void:
	for ring in 5:
		var n := 6 + ring * 6; var r := 0.16 + ring * 0.24
		for i in n:
			var a := TAU * (i + 0.5 * (ring % 2)) / n; b.xf = Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * r, 0.022, sin(a) * r)); var c: Color = cols[(ring + i % 2) % cols.size()]; var w := PI * r / n * 0.92
			b.quad("flat", Vector3(-0.11, 0, 0), Vector3(0, 0, w), Vector3(0.12, 0, 0), Vector3(0, 0, -w), c); b.quad("flat", Vector3(-0.055, 0.004, 0), Vector3(0, 0.004, w * 0.45), Vector3(0.06, 0.004, 0), Vector3(0, 0.004, -w * 0.45), Color(0.97, 0.97, 0.95))
	b.xf = Transform3D()
func _build() -> void:
	var b := MeshBuilder.new(); match kind:
		"Pongal":
			_rangoli(b, [Color(0.95, 0.95, 0.92), Color(0.86, 0.16, 0.22), Color(0.98, 0.74, 0.10), Color(0.16, 0.50, 0.24)])
			for i in 3:
				var c := Vector3(-0.85 + i * 0.85, 0, -1.75); for k in 3: var a := TAU * k / 3.0 + 0.5; b.xf = Transform3D(Basis(Vector3.UP, -a), c + Vector3(cos(a) * 0.17, 0.09, sin(a) * 0.17)); b.box("brick", Vector3.ZERO, Vector3(0.22, 0.18, 0.11), Color(0.62, 0.26, 0.16), "fblrt")
				b.xf = Transform3D(); for k in 5: b.box("wood", c + Vector3(-0.10 + 0.05 * k, 0.035, 0.20), Vector3(0.035, 0.035, 0.42), Color(0.30, 0.20, 0.12), "fblrt"); b.box("bulb", c + Vector3(-0.08 + 0.04 * k, 0.09, 0.0), Vector3(0.03, 0.10 + 0.03 * (k % 2), 0.03), Color(1.0, 0.46, 0.08), "fblrt")
				b.lathe("flat", c + Vector3(0, 0.19, 0), [Vector2(0.05, 0), Vector2(0.17, 0.06), Vector2(0.205, 0.15), Vector2(0.17, 0.25), Vector2(0.115, 0.30), Vector2(0.145, 0.34), Vector2(0.12, 0.34), Vector2(0, 0.31)], 20, Color(0.66, 0.30, 0.17)); b.lathe("flat", c + Vector3(0, 0.365, 0), [Vector2(0.198, 0), Vector2(0.200, 0.022), Vector2(0.194, 0.028)], 20, Color(0.95, 0.94, 0.90))
				b.lathe("cloth", c + Vector3(0, 0.49, 0), [Vector2(0.13, 0), Vector2(0.15, 0.03), Vector2(0.12, 0.08), Vector2(0.05, 0.10), Vector2(0, 0.10)], 12, Color(0.97, 0.95, 0.88))
				for k in 4: b.box("cloth", c + Vector3(cos(k * 1.7) * 0.155, 0.45 - 0.03 * k, sin(k * 1.7) * 0.155), Vector3(0.035, 0.13, 0.035), Color(0.97, 0.95, 0.88), "fblrt", true)
				for k in 6: b.box("leaf_solid", c + Vector3(cos(k * 1.05) * 0.15, 0.50, sin(k * 1.05) * 0.15), Vector3(0.03, 0.10, 0.03), Color(0.30, 0.46, 0.10), "fblrt")
				_glow(c + Vector3(0, 0.25, 0.3), Color(1.0, 0.55, 0.20), 0.5); var s := _bits(c + Vector3(0, 0.62, 0), Color(0.97, 0.96, 0.92), 22, 1.1, 0.04, 0.7); s.spread = 40
			for q in [Vector3(-1.75, 0, -2.0), Vector3(1.75, 0, -2.0)]: for k in 4: var t := Basis(Vector3.UP, k * 1.4) * Basis(Vector3.RIGHT, 0.10); for h in 7: b.xf = Transform3D(t, q); b.box("flat", Vector3(0.05, 0.16 + h * 0.32, 0), Vector3(0.045, 0.30, 0.045), Color(0.34, 0.10, 0.22) if h % 2 else Color(0.42, 0.18, 0.24), "fblr"); if h > 4: b.quad("leaf_solid", Vector3(0.05, 0.3 + h * 0.32, 0), Vector3(0.09, 0.3 + h * 0.32, 0.03), Vector3(0.75, 0.15 + h * 0.32, 0.1 * k), Vector3(0.72, 0.13 + h * 0.32, 0.1 * k), Color(0.26, 0.46, 0.12))
			b.xf = Transform3D(); _man("woman_sari", Vector3(0.45, 0, -2.45), 0.0, "fill", "Selvi", {"bottom": Color(0.80, 0.16, 0.12), "top": Color(0.95, 0.74, 0.22)}); _man("man_veshti", Vector3(-1.35, 0, -2.5), 0.2, "clap", "Murugan"); _man("woman_kurta", Vector3(1.5, 0, 0.5), -2.4, "clap", "Kavya"); _spot(Vector3(0, 0.3, -1.05), "Stir the pot until it boils over", pongal)
		"Diwali":
			_rangoli(b, [Color(0.90, 0.20, 0.42), Color(0.98, 0.62, 0.08), Color(0.24, 0.32, 0.72), Color(0.98, 0.84, 0.18)])
			for i in 12: var a := TAU * i / 12.0; var c := Vector3(cos(a) * 1.45, 0, sin(a) * 1.45); b.lathe("flat", c, [Vector2(0.035, 0), Vector2(0.075, 0.035), Vector2(0.06, 0.037), Vector2(0, 0.02)], 10, Color(0.62, 0.30, 0.16)); var m := MeshInstance3D.new(); var g := MeshBuilder.new(); g.lathe("bulb", Vector3.ZERO, [Vector2(0.008, 0), Vector2(0.018, 0.025), Vector2(0, 0.085)], 6, Color(1.0, 0.72, 0.22)); m.mesh = g.commit(); m.position = c + Vector3(0, 0.035, 0); m.visible = i % 3 == 0; add_child(m); _flames.append(m)
			b.lathe("cloth", Vector3(0, 0, 2.6), [Vector2(0.10, 0), Vector2(0.02, 0.24), Vector2(0, 0.24)], 14, Color(0.80, 0.12, 0.14)); var s := _bits(Vector3(0, 0.26, 2.6), Color(1.0, 0.80, 0.36), 120, 6.5, 0.045, 1.5); s.spread = 14; _glow(Vector3(0, 0.5, 0), Color(1.0, 0.66, 0.26), 0.8)
			_man("woman_sari", Vector3(-1.5, 0, -1.5), 0.8, "greet", "Radha", {"bottom": Color(0.55, 0.08, 0.36), "top": Color(0.93, 0.70, 0.22)}); _man("man_kurta", Vector3(1.7, 0, -1.2), -0.9, "clap", "Arjun", {"top": Color(0.96, 0.78, 0.30)}); _spot(Vector3(-0.9, 0.3, 1.5), "Light the lamps", lamps); _spot(Vector3(0.9, 0.3, 2.2), "Light the fire fountain", fountain)
		"Holi":
			var C := [Color(0.92, 0.08, 0.42), Color(0.98, 0.74, 0.04), Color(0.10, 0.62, 0.24), Color(0.14, 0.34, 0.86), Color(0.94, 0.38, 0.05)]; b.box("wood", Vector3(0, 0.74, 0), Vector3(1.9, 0.05, 0.7), Color(0.46, 0.30, 0.17), "fblrtd"); for x in [-0.85, 0.85]: for z in [-0.28, 0.28]: b.box("wood", Vector3(x, 0.36, z), Vector3(0.06, 0.72, 0.06), Color(0.40, 0.26, 0.15), "fblr")
			for i in 5: b.lathe("rail", Vector3(-0.72 + i * 0.36, 0.765, 0.0), [Vector2(0, 0), Vector2(0.15, 0.005), Vector2(0.165, 0.02), Vector2(0.14, 0.012)], 18, Color(0.82, 0.82, 0.83)); b.lathe("flat", Vector3(-0.72 + i * 0.36, 0.775, 0.0), [Vector2(0.135, 0), Vector2(0.06, 0.07), Vector2(0, 0.10)], 16, C[i]); b.lathe("flat", Vector3(-1.3 + i * 0.66, 0.012, 0.9 + 0.3 * (i % 2)), [Vector2(0.36, 0), Vector2(0.0, 0.004)], 14, C[i].lightened(0.15)); var s := _bits(Vector3(-0.72 + i * 0.36, 1.1, 0.5), C[i], 34, 3.4, 0.09, 1.3); s.one_shot = true; s.explosiveness = 0.9; s.gravity = Vector3(0, -2.0, 0); s.spread = 60
			for i in 3: var q := _man(["man_kurta", "woman_kurta", "man_tee"][i], [Vector3(-1.7, 0, 0.9), Vector3(1.6, 0, 1.3), Vector3(0.2, 0, -1.2)][i], [1.4, -1.8, 0.0][i], ["dance", "laugh", "clap"][i], ["Rohan", "Pinky", "Vikram"][i], {"top": Color(0.96, 0.96, 0.94), "bottom": Color(0.94, 0.94, 0.92), "plain": true}); splash(q.rig, i)
			_spot(Vector3(0, 0.3, 1.5), "Play with colours", holi)
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 80; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
func pongal() -> void:
	main.life._do("fill", 4.0, func():
		for q in _p: q.emitting = true
		Sfx.play("complete", -6); GameState.toast.emit("Pongalo Pongal!", "It boils over: the year will be good. A leaf full of sweet rice for everybody.")
		if int(GameState.more.get("pongal_pot", -1)) != GameState.day: GameState.more["pongal_pot"] = GameState.day; GameState.hunger = maxf(0, GameState.hunger - 0.35); Deeds.add(1), Vector3.INF, INF, "Round and round, slowly")
func lamps() -> void:
	if _lit >= 1: GameState.toast.emit("All twelve are burning", "The whole corner is gold."); return
	main.life._do("kneel", 3.0, func():
		_lit = 1; for q in _flames: q.show()
		Deeds.add(1); GameState.toast.emit("Happy Diwali!", "Twelve small lamps. Together they are brighter than the street light."), Vector3.INF, INF, "One flame lights the next")
func fountain() -> void:
	if _p[0].emitting: return
	_p[0].emitting = true; Sfx.at("cracker", global_position, -8, 1.3); GameState.toast.emit("Step back!", "Arms length is not enough. Three steps, better four."); get_tree().create_timer(7.0, false).timeout.connect(func(): if is_instance_valid(self): _p[0].emitting = false)
func holi() -> void:
	main.life._do("clap", 2.2, func():
		for q in _p: q.restart(); q.emitting = true
		Sfx.at("splash", global_position, -10, 1.4); GameState.more["holi"] = GameState.day; splash(main.player.rig, GameState.day); GameState.count("holi"); GameState.toast.emit("Happy Holi!", "Nobody asks who you are today. Everybody has the same colours. A bath takes them off."), Vector3.INF, INF, "A handful of pink, a handful of blue")
static var _blot := {}
## Splashes of colour over cloth and skin.
static func splash(rig: CharacterRig, seed_ := 0) -> void:
	var k := posmod(seed_, 3); if not _blot.has(k):
		var im := Image.create(128, 128, false, Image.FORMAT_RGBA8); var r := RandomNumberGenerator.new(); r.seed = 90 + k; var C := [Color(0.92, 0.08, 0.42), Color(0.98, 0.74, 0.04), Color(0.10, 0.62, 0.24), Color(0.14, 0.34, 0.86)]; var L := []; for i in 26: L.append([Vector2(r.randf(), r.randf()) * 128.0, r.randf_range(5.0, 17.0), C[r.randi() % 4]])
		for j in 128: for i in 128:
			var c := Color(0, 0, 0, 0); for q in L: var d: Vector2 = Vector2(i, j) - q[0]; var a := atan2(d.y, d.x); var e: float = float(q[1]) * (1.0 + 0.22 * sin(a * 5.0 + q[1]) + 0.12 * sin(a * 11.0)); var v := (1.0 - smoothstep(e * 0.55, e, d.length())) * 0.82; if v > c.a: c = Color(q[2], v)
			im.set_pixel(i, j, c)
		im.generate_mipmaps(); var t := StandardMaterial3D.new(); t.albedo_texture = ImageTexture.create_from_image(im); t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; t.roughness = 0.95; t.uv1_triplanar = true; t.uv1_scale = Vector3(1.6, 1.6, 1.6); _blot[k] = t
	for m in rig.find_children("*", "MeshInstance3D", true, false): if m == rig.mesh or m == rig.head: m.material_overlay = _blot[k]
static func again(rig: CharacterRig) -> void:
	if int(GameState.more.get("holi", -1)) == GameState.day: splash(rig, GameState.day)
	elif rig.mesh.material_overlay in _blot.values(): rig.mesh.material_overlay = null
