extends "res://tests/look9.gd"
## How much the picture memory and the working memory grow over a long stay on Low: towns, people, rooms. --script=vram
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Settings.use_preset("LOW"); Settings.v.auto = false; P = main.player; while main.state != 0: await get_tree().process_frame
	show_("menu"); get_viewport().disable_3d = true
	for id in ["madurai", "leh", "madurai", "ooty", "madurai", "leh", "madurai"]:
		if main.state == 0: main.new_game(id)
		else: main.travel(id); await get_tree().process_frame
		while main.state != 2: await get_tree().process_frame
		await secs(3.0); show_(id)
	var L: Life = main.life; for i in 12:
		for f in L.facilities(["cloth", "hotel", "food", "mall", "cinema", "hospital"][i % 6]).slice(0, 1): L.go_in(f); await secs(1.0); L.go_out(); await secs(0.6)
		if i % 6 == 5: show_("six rooms")
	get_tree().quit()
func show_(n: String) -> void:
	var R := RenderingServer; print("VRAM ", n, " all %d MB, textures %d, shapes %d, working %d, objects %d" % [R.get_rendering_info(R.RENDERING_INFO_VIDEO_MEM_USED) >> 20, R.get_rendering_info(R.RENDERING_INFO_TEXTURE_MEM_USED) >> 20, R.get_rendering_info(R.RENDERING_INFO_BUFFER_MEM_USED) >> 20, OS.get_static_memory_usage() >> 20, Performance.get_monitor(Performance.OBJECT_COUNT)])
