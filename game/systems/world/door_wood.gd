class_name DoorWood extends Node3D
## A door of old dark wood with carved panels and a steel bolt. The hand takes the handle, the leaf swings into the room, and the
## light of the day (or of the lamps at night) falls through the opening. The leaf turns on its hinge; the hall is on the +z side.
const HOMES := ["home", "flat", "villa", "pent", "nflat", "stairs"]
var leaf := Node3D.new()
var sun: OmniLight3D
var beam: MeshInstance3D
var out := false                       # leads to the open air
static var _leaf: ArrayMesh
static var _frame: ArrayMesh
static func wood() -> Color: return Color(0.23, 0.115, 0.06)
static func _carve() -> void:
	var b := MeshBuilder.new(); var c := wood(); var d := c.darkened(0.35); var l := c.lightened(0.10)      # the leaf hangs at x 0 and reaches to x -1
	b.box("wood", Vector3(-0.49, 1.04, 0), Vector3(0.96, 2.06, 0.05), c, "fblrtd", true)
	for s in [1.0, -1.0]:
		for x in [-0.055, -0.925]: b.box("wood", Vector3(x, 1.04, s * 0.032), Vector3(0.10, 2.04, 0.018), l, "fblrtd", true)
		for y in [0.10, 0.62, 1.12, 1.98]: b.box("wood", Vector3(-0.49, y, s * 0.032), Vector3(0.80, 0.10, 0.018), l, "fblrtd", true)
		for y in [0.36, 0.87, 1.55]:
			var h: float = 0.36 if y < 1.5 else 0.70; b.box("wood", Vector3(-0.49, y, s * 0.028), Vector3(0.66, h, 0.012), d, "fblrtd"); b.box("wood", Vector3(-0.49, y, s * 0.036), Vector3(0.52, h - 0.13, 0.012), c.lightened(0.05), "fblrtd", true)
			for k in 9: b.box("wood", Vector3(-0.49 - 0.29 + k * 0.0725, y + h / 2 - 0.03, s * 0.042), Vector3(0.036, 0.036, 0.012), l, "fblrtd"); b.box("wood", Vector3(-0.49 - 0.29 + k * 0.0725, y - h / 2 + 0.03, s * 0.042), Vector3(0.036, 0.036, 0.012), l, "fblrtd")
			for ring in (2 if h > 0.5 else 1):      # a lotus: petals round a middle
				var n := 8 + ring * 8; for k in n:
					var a := TAU * k / n; var r := 0.075 + ring * 0.085; b.xf = Transform3D(Basis(Vector3.BACK, a), Vector3(-0.49, y, s * 0.044)); b.box("wood", Vector3(r, 0, 0), Vector3(0.075, 0.034, 0.014), l if (k + ring) % 2 else c.lightened(0.18), "fblrtd", true)
			b.xf = Transform3D(Basis(Vector3.RIGHT, s * PI / 2), Vector3(-0.49, y, s * 0.04)); b.lathe("wood", Vector3.ZERO, [Vector2(0.045, 0), Vector2(0.035, 0.014), Vector2(0, 0.02)], 16, l); b.xf = Transform3D()
		b.box("rail", Vector3(-0.90, 1.06, s * 0.05), Vector3(0.045, 0.20, 0.012), Color(0.80, 0.80, 0.80), "fblrtd"); b.box("rail", Vector3(-0.84, 1.06, s * 0.085), Vector3(0.13, 0.022, 0.022), Color(0.86, 0.86, 0.86), "fblrtd"); b.box("rail", Vector3(-0.90, 1.06, s * 0.068), Vector3(0.022, 0.022, 0.05), Color(0.86, 0.86, 0.86), "fblrtd")
	b.box("rail", Vector3(-0.80, 1.36, 0.062), Vector3(0.34, 0.022, 0.022), Color(0.84, 0.85, 0.87), "fblrtd"); for x in [-0.90, -0.70]: b.box("rail", Vector3(x, 1.36, 0.05), Vector3(0.035, 0.06, 0.035), Color(0.72, 0.73, 0.75), "fblrtd")
	b.box("rail", Vector3(-0.66, 1.34, 0.075), Vector3(0.02, 0.07, 0.02), Color(0.84, 0.85, 0.87), "fblrtd"); _leaf = b.commit()
	b = MeshBuilder.new(); for s in [-1.0, 1.0]:
		b.box("wood", Vector3(s * 0.575, 1.09, 0.02), Vector3(0.15, 2.18, 0.13), c, "fblrt", true); for k in 13: b.box("wood", Vector3(s * 0.575, 0.12 + k * 0.165, 0.09), Vector3(0.085, 0.10, 0.014), l if k % 2 else d, "fblrtd", true)
	b.box("wood", Vector3(0, 2.19, 0.02), Vector3(1.36, 0.16, 0.15), c, "fblrtd", true); for k in 9: b.box("wood", Vector3(-0.56 + k * 0.14, 2.19, 0.10), Vector3(0.09, 0.09, 0.014), l if k % 2 else d, "fblrtd", true)
	b.box("wood", Vector3(0, 2.30, 0.04), Vector3(1.46, 0.05, 0.20), d, "fblrtd", true); _frame = b.commit()
## at: middle of the sill, +z into the room. air: outside is the open air.
static func make(room: Node3D, at: Transform3D, air: bool) -> DoorWood:
	if _leaf == null: _carve()
	var D := DoorWood.new(); D.transform = at; D.out = air; room.add_child(D); var m := MeshInstance3D.new(); m.mesh = _leaf; D.leaf.add_child(m); D.leaf.position = Vector3(0.49, 0, 0.03); D.add_child(D.leaf); var fr := MeshInstance3D.new(); fr.mesh = _frame; D.add_child(fr)
	for q in [m, fr]: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	D.sun = OmniLight3D.new(); D.sun.position = Vector3(0, 1.5, 0.55); D.sun.omni_range = 5.5; D.sun.light_energy = 0; D.sun.shadow_enabled = false; D.sun.visible = false; D.add_child(D.sun); return D
## Puts one over the plain door through which this room was entered.
static func dress(room: Interior) -> void:
	if not room.kind in HOMES: return
	var z: float = Interior.SIZE[room.kind].z / 2; var D := make(room, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, z - 0.135)), room.kind != "nflat" or not room.f.has("back")); room.set_meta("door", D)
	var b := MeshBuilder.new(); b.box("daylight", Vector3(0, 1.05, 0.012), Vector3(0.98, 2.1, 0.004), Color(0.95, 0.96, 0.98) if not DayNight.dark() else Color(0.16, 0.20, 0.32), "f"); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visible = false; D.add_child(m); D.set_meta("sky", m)
## Light that lies on the floor and stands in the air behind the open leaf.
func _shine(on: float) -> void:
	var night := DayNight.dark() or not out; sun.visible = on > 0.01; sun.light_energy = on * (1.1 if night else 4.2); sun.light_color = Color(1.0, 0.82, 0.58) if not out else (Color(0.55, 0.66, 1.0) if night else Color(1.0, 0.93, 0.78))
	if beam == null:
		var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.vertex_color_use_as_albedo = true
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_material(mt); var A := Color(1, 1, 1, 0.42); var Z := Color(1, 1, 1, 0.0)
		var quad := func(p: Array, c: Array) -> void: for i in [0, 1, 2, 0, 2, 3]: st.set_color(c[i]); st.add_vertex(p[i])
		quad.call([Vector3(-0.48, 0.03, 0.05), Vector3(0.48, 0.03, 0.05), Vector3(1.15, 0.03, 3.2), Vector3(-1.15, 0.03, 3.2)], [A, A, Z, Z])
		for x in [-0.40, -0.13, 0.13, 0.40]: var h := Color(1, 1, 1, 0.10); quad.call([Vector3(x, 0.03, 0.08), Vector3(x, 2.08, 0.08), Vector3(x * 1.7, 1.2, 2.1), Vector3(x * 1.7, 0.03, 2.6)], [h, h, Z, Z])
		beam = MeshInstance3D.new(); beam.mesh = st.commit(); beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(beam)
	beam.visible = on > 0.01; var c := sun.light_color * (0.30 if night else 1.0) * on; c.a = 1.0; (beam.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color = c
	if has_meta("sky"): get_meta("sky").visible = on > 0.01
func turn(to: float, secs := 0.85) -> void:      # 1 = wide open
	Sfx.play("lock", -10); var a := leaf.rotation.y / -1.5; var t := create_tween(); t.tween_method(func(v: float): leaf.rotation.y = -1.5 * v; _shine(v), a, to, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
func is_open() -> bool: return leaf.rotation.y < -0.7
## The way out: the hand on the handle, the leaf opens, then go. false when this room has no such door.
static func leave(L: Life, go: Callable) -> bool:
	if L.room == null or not L.room.has_meta("door"): return false
	var D: DoorWood = L.room.get_meta("door"); if L.busy.size() > 0: return true
	var z: float = Interior.SIZE[L.room.kind].z / 2; L._do("fill", 0.95, go, Vector3(0.12, 0, z - 1.25), 0.0); D.turn(1.0, 0.8); return true
