class_name Uniform
## The police of each state: the shade of the cloth, the cap, and the word that stands on jeep, car and motorbike in the language of the state. No real emblem is shown.
const WORD := {"Tamil Nadu": "காவல்", "Puducherry": "காவல்", "Kerala": "പോലീസ്", "Lakshadweep": "പോലീസ്", "Karnataka": "ಪೊಲೀಸ್", "Andhra Pradesh": "పోలీస్", "Telangana": "పోలీస్", "Maharashtra": "पोलीस", "Goa": "पोलीस", "Uttar Pradesh": "पुलिस", "Uttarakhand": "पुलिस", "Rajasthan": "पुलिस", "Madhya Pradesh": "पुलिस", "Bihar": "पुलिस", "Jharkhand": "पुलिस", "Chhattisgarh": "पुलिस", "Haryana": "पुलिस", "Himachal Pradesh": "पुलिस", "Delhi": "पुलिस", "Chandigarh": "पुलिस"}
## [shirt, trousers, cap, colour of the cap]
const KHAKI := [Color(0.62, 0.50, 0.30), Color(0.58, 0.46, 0.28), "peak", Color(0.36, 0.28, 0.16)]
const CLOTH := {"Karnataka": [Color(0.60, 0.48, 0.28), Color(0.56, 0.44, 0.26), "slouch", Color(0.50, 0.40, 0.24)], "Puducherry": [Color(0.64, 0.52, 0.32), Color(0.60, 0.48, 0.30), "kepi", Color(0.72, 0.05, 0.06)], "West Bengal": [Color(0.93, 0.93, 0.92), Color(0.92, 0.92, 0.90), "peak", Color(0.92, 0.92, 0.90)],
	"Tamil Nadu": [Color(0.60, 0.47, 0.27), Color(0.56, 0.43, 0.25), "peak", Color(0.38, 0.28, 0.15)], "Kerala": [Color(0.66, 0.54, 0.34), Color(0.60, 0.48, 0.30), "beret", Color(0.07, 0.09, 0.20)], "Telangana": [Color(0.66, 0.55, 0.36), Color(0.62, 0.50, 0.32), "peak", Color(0.40, 0.31, 0.18)], "Delhi": [Color(0.58, 0.47, 0.30), Color(0.54, 0.43, 0.27), "beret", Color(0.10, 0.14, 0.36)]}
static func state() -> String: return World.P.head.get("state", "") if World.P else "Tamil Nadu"
static func cloth() -> Array: return CLOTH.get(state(), KHAKI)
static func word() -> String: return WORD.get(state(), "POLICE")
static func tint() -> Dictionary: var c := cloth(); return {"top": c[0], "bottom": c[1], "plain": true}
static var _caps := {}
## The cap of the state on this head. The peaked one is the one everybody had until now.
static func cap(rig: CharacterRig) -> void:
	var c := cloth(); if c[2] == "peak" and c[3].r < 0.5: rig.wear_cap(); return
	var k := "%s%s" % [c[2], c[3].to_html()]; var col: Color = c[3]; if not _caps.has(k):
		var b := MeshBuilder.new(); match c[2]:
			"slouch":      # a wide brim, one side turned up
				b.lathe("cloth", Vector3.ZERO, [Vector2(0.104, -0.02), Vector2(0.106, 0.03), Vector2(0.098, 0.085), Vector2(0.06, 0.10), Vector2(0, 0.095)], 20, col); b.lathe("cloth", Vector3(0, -0.012, 0), [Vector2(0.106, 0.012), Vector2(0.175, -0.004), Vector2(0.176, -0.010), Vector2(0.104, 0.002)], 24, col.darkened(0.08)); b.lathe("cloth", Vector3(0, -0.004, 0), [Vector2(0.1075, 0), Vector2(0.1075, 0.026)], 20, Color(0.32, 0.05, 0.06)); b.xf = Transform3D(Basis(Vector3.BACK, 1.25), Vector3(0.112, 0.045, 0)); b.box("cloth", Vector3.ZERO, Vector3(0.09, 0.008, 0.17), col.darkened(0.05), "fblrtd"); b.xf = Transform3D()
			"kepi": b.lathe("cloth", Vector3.ZERO, [Vector2(0.101, -0.03), Vector2(0.101, 0.012)], 20, Color(0.04, 0.05, 0.14)); b.lathe("cloth", Vector3.ZERO, [Vector2(0.1015, 0.012), Vector2(0.094, 0.082), Vector2(0.0, 0.086)], 20, col); b.lathe("gold", Vector3(0, 0.010, 0), [Vector2(0.1028, 0), Vector2(0.1028, 0.008)], 20, Color(0.9, 0.7, 0.3)); b.box("flat", Vector3(0, -0.024, 0.112), Vector3(0.14, 0.008, 0.065), Color(0.03, 0.03, 0.035), "fblrtd")
			"beret": b.lathe("cloth", Vector3.ZERO, [Vector2(0.101, -0.026), Vector2(0.102, -0.008)], 20, Color(0.03, 0.03, 0.035)); b.xf = Transform3D(Basis(Vector3.BACK, 0.20), Vector3(-0.012, 0.004, 0)); b.lathe("cloth", Vector3.ZERO, [Vector2(0.102, -0.008), Vector2(0.128, 0.022), Vector2(0.115, 0.048), Vector2(0.06, 0.060), Vector2(0, 0.060)], 20, col); b.xf = Transform3D(); b.box("rail", Vector3(0.045, 0.030, 0.100), Vector3(0.030, 0.034, 0.008), Color(0.85, 0.80, 0.55), "fblrtd")
			_: b.lathe("flat", Vector3.ZERO, [Vector2(0.100, -0.03), Vector2(0.101, 0.018)], 18, Color(0.05, 0.05, 0.06)); b.lathe("cloth", Vector3.ZERO, [Vector2(0.102, 0.018), Vector2(0.128, 0.052), Vector2(0.122, 0.066), Vector2(0, 0.076)], 18, col); b.box("flat", Vector3(0, -0.026, 0.108), Vector3(0.15, 0.008, 0.07), Color(0.05, 0.05, 0.06), "fblrtd")
		_caps[k] = b.commit()
	var a := BoneAttachment3D.new(); a.bone_name = "head"; rig.skel.add_child(a); var m := MeshInstance3D.new(); m.mesh = _caps[k]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.transform = Transform3D(Basis(Vector3.RIGHT, 0.10).scaled(Vector3(0.96, 1.0, 1.12)), Vector3(0, 0.106, 0.010)); a.add_child(m)
## The word on both sides and behind; "POLICE" in small letters below it where the word is in another script.
static func letter(m: Node3D, k: String) -> void:
	var jeep := Livery.file(k) != k; var w := word(); var blue := Color(0.03, 0.07, 0.30); var L: Array      # [text, place, turn, width, height]
	if k == "police_bike": L = [[w, Vector3(0.385, 0.76, -0.72), PI / 2, 0.34, 0.12], [w, Vector3(-0.385, 0.76, -0.72), -PI / 2, 0.34, 0.12]]
	elif jeep: L = [[w, Vector3(0.0, 1.17, 0.67), 0.0, 1.0, 0.17], [w, Vector3(-0.47, 0.92, -1.93), PI, 0.40, 0.18], [w, Vector3(0.0, 1.93, 0.40), 0.0, 0.8, 0.26, 1]]
	else: L = [[w, Vector3(0.918, 0.50, -0.15), PI / 2, 1.2, 0.27], [w, Vector3(-0.918, 0.50, -0.15), -PI / 2, 1.2, 0.27], [w, Vector3(0, 0.86, -2.03), PI, 0.7, 0.16]]
	for q: Array in L:
		var l := Label3D.new(); l.text = q[0]; l.font = Style.font(false, 800); l.font_size = 64; l.outline_size = 0 if q.size() < 6 else 26; l.modulate = blue if q.size() < 6 else Color.WHITE; l.outline_modulate = blue; l.double_sided = false; var s := l.font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_CENTER, -1, 64); l.pixel_size = minf(float(q[3]) / maxf(s.x, 1), float(q[4]) / maxf(s.y * 0.62, 1)); l.position = q[1]; l.rotation.y = q[2]; l.visibility_range_end = 45; l.name = "word"; m.add_child(l)
