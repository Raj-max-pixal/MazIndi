extends "res://tests/look9.gd"
## What each step of loading adds on the graphics chip. --script=keptuse
var last := [0, 0]
func mem(n: String) -> void:
	var R := RenderingServer; var a := R.get_rendering_info(R.RENDERING_INFO_TEXTURE_MEM_USED) >> 10; var b := R.get_rendering_info(R.RENDERING_INFO_BUFFER_MEM_USED) >> 10
	print("MEM %-28s textures +%.1f  shapes +%.1f   all %d / %d MB" % [n, (a - last[0]) / 1024.0, (b - last[1]) / 1024.0, a >> 10, b >> 10]); last = [a, b]
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Settings.use_preset("LOW"); mem("begin"); while main.warm.left() > 0: await get_tree().process_frame
	mem("files loaded"); var n := 0
	for p in Warm.kept: if Warm.kept[p] is PackedScene: n += 1
	print("scenes ", n); var ps: PackedScene = Warm.kept["res://assets/guests/afro.glb"]; var t := ps.instantiate(); print("afro ", t, t.find_children("*", "", true, false).slice(0, 5)); t.free()
	while main.state != 0: await get_tree().process_frame
	mem("menu")
	for i in 5:
		var r := CharacterRig.make(["man_shirt", "man_tee", "woman_sari", "woman_kurta", "man_formal"][i]); add_child(r); await secs(0.3); mem("one more person"); r.queue_free(); await secs(0.2); mem("gone again")
	get_tree().quit()
