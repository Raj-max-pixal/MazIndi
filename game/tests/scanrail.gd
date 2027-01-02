extends Node
## Clear height between every road bridge and the rails below it, in all towns. godot --headless --script res://tests/scanrail.gd
var main: Node
func _ready() -> void:
	while main.state != 0: await get_tree().process_frame
	var ids: Array = Place.index().keys(); var all := 0; var bad := 0
	var part := 0; for a in OS.get_cmdline_user_args(): if a.begins_with("--part="): part = a.get_slice("=", 1).to_int()
	for id in ids.filter(func(x): return ids.find(x) % 3 == part):
		await get_tree().process_frame
		if not FileAccess.file_exists(Place.path_of(id, ".place")): continue
		var P: Place = Place.load_place(id); var B := []
		for e in P.elen.size(): if P.ebridge(e): B.append(e)
		if B.is_empty() or P.head.get("rails", []).is_empty(): continue
		var hit := {}
		for l in P.head.rails:
			if l.k == "metro": continue
			for i in range(3, l.p.size() - 2, 3):
				var a := Vector2(l.p[i - 3], l.p[i - 1]); var b := Vector2(l.p[i], l.p[i + 2])
				for e in B:
					var o := P.ei[e * 8 + 2]
					for j in range(o, o + P.ei[e * 8 + 3] - 1):
						var c := Vector2(P.ep[j].x, P.ep[j].z); var d := Vector2(P.ep[j + 1].x, P.ep[j + 1].z); var x = Geometry2D.segment_intersects_segment(a, b, c, d); if x == null: continue
						var deck := lerpf(P.ep[j].y, P.ep[j + 1].y, c.distance_to(x) / maxf(c.distance_to(d), 0.01)); var rail := lerpf(l.p[i - 2], l.p[i + 1], a.distance_to(x) / maxf(a.distance_to(b), 0.01))
						if not hit.has(e) or absf(hit[e][0]) > absf(deck - rail): hit[e] = [deck - rail, x, rail - P.height(x.x, x.y), P.elen[e], P.ewidth(e), P.ecls(e)]
		for e in hit: all += 1; if hit[e][0] > -3.0 and hit[e][0] < 6.6: bad += 1
		print("N ", id, " flats ", P.flats.size()); if hit.size(): print("X ", id, " ", hit.values().map(func(h): return "%.1f@%d,%d g%.1f L%d w%.0f c%d" % [h[0], h[1].x, h[1].y, h[2], h[3], h[4], h[5]]))
	print("ALL ", all, " too low ", bad); get_tree().quit()
