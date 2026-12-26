extends "res://tests/look9.gd"
## Which pictures fill the memory of the graphics chip? --script=texuse
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Settings.use_preset("MEDIUM"); Settings.v.auto = false; P = main.player; while main.state != 0: await get_tree().process_frame
	show_("menu"); main.new_game("chennai"); while main.state != 2: await get_tree().process_frame
	await secs(1.0); show_("chennai"); get_tree().quit()
func show_(n: String) -> void:
	var R := RenderingServer; print(n, " all %d MB, textures %d, shapes %d" % [R.get_rendering_info(R.RENDERING_INFO_VIDEO_MEM_USED) >> 20, R.get_rendering_info(R.RENDERING_INFO_TEXTURE_MEM_USED) >> 20, R.get_rendering_info(R.RENDERING_INFO_BUFFER_MEM_USED) >> 20])
	var seen_ := {}; var by := {}
	for x in main.get_tree().root.find_children("*", "", true, false):
		var m: Mesh = null; if x is MeshInstance3D: m = x.mesh
		elif x is MultiMeshInstance3D and x.multimesh: m = x.multimesh.mesh; by["MULTIMESH"] = by.get("MULTIMESH", 0) + x.multimesh.instance_count * 80
		if m == null or seen_.has(m): continue
		var b := size(m); seen_[m] = b; var k := str(main.get_path_to(x)).get_slice("/", 0) + " " + m.resource_path.get_file(); by[k] = by.get(k, 0) + b
	var t := 0; for m in seen_: t += seen_[m]
	print("  in the scene %d MB in %d shapes" % [t >> 20, seen_.size()]); var K := by.keys(); K.sort_custom(func(a, b): return by[a] > by[b]); for k in K.slice(0, 25): print("  %7.1f MB  %s" % [by[k] / 1048576.0, k])
	for q in [["Lite figures", Lite._ps], ["Lite vehicles", Lite._c], ["Props", Props._c], ["head sources", People._src], ["heads", People._heads], ["unpacked faces", People._open], ["hair", People._hair], ["body kinds", CharacterRig._cache], ["body near", CharacterRig._hm], ["kn", CharacterRig._kn], ["wardrobe src", Wardrobe._src], ["wardrobe made", Wardrobe._done], ["folk", Folk._made], ["vehicle pools", Vehicle._pools]]:
		var u := 0; var c := 0; for v in deep(q[1], 0): if not seen_.has(v): seen_[v] = 1; u += size(v); c += 1
		print("  kept %s: %d MB more in %d" % [q[0], u >> 20, c])
static func deep(v, d: int) -> Array:
	if v is Mesh: return [v]
	var o := []; if d > 5: return o
	if v is Dictionary: for x in v.values(): o.append_array(deep(x, d + 1))
	elif v is Array: for x in v: o.append_array(deep(x, d + 1))
	elif v is Node: for x in v.find_children("*", "MeshInstance3D", true, false): if x.mesh: o.append(x.mesh)
	elif v is PackedScene: var n: Node = v.instantiate(); o = deep(n, d + 1); n.free()
	return o
static func size(m: Mesh) -> int:
	var b := 0; var r := m.get_rid(); for i in RenderingServer.mesh_get_surface_count(r):
		var d := RenderingServer.mesh_get_surface(r, i); for k in ["vertex_data", "attribute_data", "skin_data", "index_data", "blend_shape_data"]: if d.has(k): b += d[k].size()
		for l in d.get("lods", []): b += l.index_data.size()
	return b
