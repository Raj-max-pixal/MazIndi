class_name LeafFall extends MultiMeshInstance3D
## Leaves on the ground below the street trees near you: brown and yellow in winter, green after the rains, the red flowers of the flame tree in summer.
const MOST := 5200
const REACH := 46.0
const PER := 190
const MUCH := [1.0, 0.55, 0.15, 0.6]             # how many lie there, by season
const TINT := [[Color(0.62, 0.42, 0.13), Color(0.72, 0.55, 0.16), Color(0.45, 0.25, 0.10), Color(0.80, 0.66, 0.22)], [Color(0.80, 0.16, 0.06), Color(0.86, 0.30, 0.08), Color(0.66, 0.46, 0.16)], [Color(0.30, 0.30, 0.10), Color(0.40, 0.32, 0.12)], [Color(0.36, 0.44, 0.12), Color(0.60, 0.56, 0.16), Color(0.46, 0.32, 0.12)]]
var main: Node
var count := 0
var _from := Vector3.INF
var _todo: Array = []
var _got: Array = []
var _t := 0.0
var _put := -1
var _next: MultiMesh
var _of: Place = null
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var b := MeshBuilder.new()
	b.quad("cloth", Vector3(-0.045, 0.012, 0), Vector3(0, 0, -0.075), Vector3(0, 0, 0.065), Vector3(0, 0, 0.065), Color.WHITE); b.quad("cloth", Vector3(0, 0, -0.075), Vector3(0.045, 0.014, 0), Vector3(0, 0, 0.065), Vector3(0, 0, 0.065), Color.WHITE)
	var me := b.commit(); var k: BaseMaterial3D = me.surface_get_material(0).duplicate() as BaseMaterial3D if me.surface_get_material(0) is BaseMaterial3D else StandardMaterial3D.new(); k.cull_mode = BaseMaterial3D.CULL_DISABLED; k.vertex_color_use_as_albedo = true; k.roughness = 0.85; material_override = k
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.mesh = me; m.instance_count = MOST; m.visible_instance_count = 0; multimesh = m; _next = MultiMesh.new(); _next.transform_format = m.transform_format; _next.use_colors = true; _next.mesh = me; _next.instance_count = MOST; _next.visible_instance_count = 0; custom_aabb = AABB(Vector3(-70, -30, -70), Vector3(140, 60, 140))
func arrive() -> void: _from = Vector3.INF; _todo.clear(); _got.clear(); _put = -1; count = 0; multimesh.visible_instance_count = 0; position = Vector3.ZERO
func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	var c: Vector3 = main.player.global_position; visible = c.y < 2000.0 and main.life.room == null; if not visible: return
	if _put >= 0: _write(); return
	if not _todo.is_empty():
		if World.P == _of: _work()
		else: _todo.clear()
		return
	_t -= dt; if _t > 0.0: return
	_t = 0.5; if c.distance_to(_from) < 15.0: return
	_from = c; _got.clear(); var P := World.P; _of = P; if P.head.kind in ["ruins", "desert"] or P.head.get("snow", false): return
	var near := []; for i in range(0, P.trees.size(), 5):
		if P.trees[i + 4] <= 0.0 or int(P.trees[i + 3]) in [2, 5, 6]: continue
		var d := Vector2(P.trees[i] - c.x, P.trees[i + 2] - c.z).length(); if d < REACH: near.append([d, i])
	near.sort_custom(func(a, b): return a[0] > b[0]); _todo = near
func _work() -> void:
	var P := World.P; var left := 40; var s := Season.now()
	while left > 0 and not _todo.is_empty() and _got.size() < MOST:
		left -= 8; var q: Array = _todo.back(); var i: int = q[1]; if q.size() < 3: q.append(0)
		var n := int(PER * MUCH[s]); for j in range(int(q[2]), mini(int(q[2]) + 8, n)):
			var h := hash(i * 131 + j * 7); var a := (h % 6283) * 0.001; var r := (0.35 + 3.3 * sqrt(float((h >> 13) % 1000) * 0.001)) * clampf(P.trees[i + 4], 0.7, 1.4); var x := P.trees[i] + cos(a) * r; var z := P.trees[i + 2] + sin(a) * r
			var y := World.surface(Vector3(x, P.trees[i + 1], z), 1.2, 3.0); if y == INF: continue
			if absf(y - P.trees[i + 1]) > 1.6 or Nav.at(P, Vector3(x, y, z)) >= 0: continue
			var k := 1.05 + ((h >> 7) % 100) * 0.010; var C: Array = TINT[s]; _got.append([Transform3D(Basis(Vector3.UP, a * 5.0).rotated(Vector3.RIGHT, ((h >> 9) % 30 - 15) * 0.012).scaled(Vector3.ONE * k), Vector3(x, y + 0.018, z)), C[(h >> 4) % C.size()] * (0.8 + ((h >> 11) % 40) * 0.01)])
		q[2] = int(q[2]) + 8; if int(q[2]) >= n: _todo.pop_back()
	if _got.size() >= MOST: _todo.clear()
	if _todo.is_empty(): _put = 0
## The new leaves are written into a second heap, a few hundred in each picture, and then the two change places.
func _write() -> void:
	var n := mini(_got.size(), MOST); var e := mini(n, _put + 400)
	for j in range(_put, e): var t: Transform3D = _got[j][0]; t.origin -= _from; _next.set_instance_transform(j, t); _next.set_instance_color(j, _got[j][1])
	_put = e; if e < n: return
	_next.visible_instance_count = n; global_position = _from; var was := multimesh; multimesh = _next; _next = was; count = n; _put = -1
