class_name HillBlocks extends Node3D
## Yellow and black blocks along the valley side of the hill roads, and a low wall with arrows in the sharp bends. They hold a car back; who walks goes between them.
const STEP := 2.7
const CELL := 120.0
var main: Node
var count := 0
var bends := 0
var at: PackedVector3Array = []
static func here() -> bool: return World.P != null and World.P.head.kind == "hill"
const MOST := 2600                    # more would cost too much: the roads nearest to the town get them first
const WORK := 1200                     # microseconds in one picture
var _todo: Array = []
var _cells := {}
func arrive() -> void:
	for c in get_children(): c.queue_free()
	count = 0; bends = 0; at.clear(); _todo.clear(); _cells = {}; set_process(here()); if not here(): return
	var P := World.P; var o: Vector3 = main.spawn_point()
	for e in P.elen.size(): if P.ecls(e) <= 6 and not P.ebridge(e) and P.elen[e] > 14.0 and P.ewidth(e) >= 4.0: _todo.append([P.along(e, P.elen[e] / 2)[0].distance_squared_to(o), e, 4.0, 0])
	_todo.sort_custom(func(x, y): return x[0] > y[0])
func busy() -> bool: return not _todo.is_empty() or not _cells.is_empty()
func _process(_dt: float) -> void:
	var t := Time.get_ticks_usec()
	while not _todo.is_empty() and count < MOST and Time.get_ticks_usec() - t < WORK: _step(_todo[-1])
	if count >= MOST: _todo.clear()
	if not _todo.is_empty() or Time.get_ticks_usec() - t > WORK: return
	if _cells.is_empty(): set_process(false); return
	var c = _cells.keys()[0]; _cell(_cells[c]); _cells.erase(c)
func _step(q: Array) -> void:
	var P := World.P; var e: int = q[1]; var s: float = q[2]; var a := P.along(e, s); var d: Vector3 = a[1]; var n := d.cross(Vector3.UP).normalized(); var w: float = P.ewidth(e) / 2; var turn := -1.0
	for side: float in [1.0, -1.0]:
		var p: Vector3 = a[0] + n * side * (w + 0.36); var y := P.height(p.x, p.z); var o := p + n * side * 4.5
		if y - P.height(o.x, o.z) < 1.25 or P.on_road(p, 0.25, e) or P.on_road(p, -0.02) or P.on_road(o, 0.0) or Arrive.inside(P, p) or Arrive.inside(P, o): continue
		if turn < 0.0: turn = absf(d.signed_angle_to(P.along(e, minf(s + 7.0, P.elen[e]))[1], Vector3.UP))
		var c := Vector2i(floori(p.x / CELL), floori(p.z / CELL)); if not _cells.has(c): _cells[c] = [[], []]
		var T := Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), Vector3(p.x, y, p.z)); count += 1; at.append(T.origin)
		if turn > 0.55: _cells[c][1].append([T, side]); bends += 1
		else: _cells[c][0].append([T, q[3]])
	q[2] += STEP; q[3] += 1; if q[2] > P.elen[e] - 4.0: _todo.pop_back()
static var _block: ArrayMesh
static var _wall: ArrayMesh
static func _shapes() -> void:
	if _block: return
	var b := MeshBuilder.new(); b.box("concrete", Vector3(0, 0.18, 0), Vector3(0.34, 0.62, 0.95), Color.WHITE, "fblrt", true); _block = b.commit()
	b = MeshBuilder.new(); b.box("concrete", Vector3(0, 0.30, 0), Vector3(0.30, 0.86, STEP), Color.WHITE, "fblrt"); b.box("concrete", Vector3(0, 0.76, 0), Vector3(0.38, 0.10, STEP), Color(0.95, 0.75, 0.10), "fblrt"); _wall = b.commit()
func _cell(L: Array) -> void:
	_shapes(); var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; var x := BoxShape3D.new(); x.size = Vector3(0.34, 0.62, 0.95); var z := BoxShape3D.new(); z.size = Vector3(0.34, 0.90, STEP); add_child(body)
	for i in 2:
		if L[i].is_empty(): continue
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.mesh = _block if i == 0 else _wall; m.instance_count = L[i].size()
		for j in L[i].size():
			var q: Array = L[i][j]; m.set_instance_transform(j, q[0]); m.set_instance_color(j, (Color(0.95, 0.72, 0.06) if int(q[1]) % 2 == 0 else Color(0.07, 0.07, 0.07)) if i == 0 else Color(0.90, 0.89, 0.85))
			var c := CollisionShape3D.new(); c.shape = x if i == 0 else z; c.transform = (q[0] as Transform3D).translated_local(Vector3(0, 0.22 if i == 0 else 0.32, 0)); body.add_child(c)
		var v := MultiMeshInstance3D.new(); v.multimesh = m; v.visibility_range_end = 260.0; v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(v)
