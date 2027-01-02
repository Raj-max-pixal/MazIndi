class_name Guests
## People from models made elsewhere, on our skeleton, so that they walk, talk, sit and fight like everybody else (tools/guest_people.py makes them).
## The files are not part of the public source: where they are missing, everybody simply keeps the figure they have.
## Who has one carries it in the tints under "guest", next to the "who" of their ordinary self.
const DIR := "res://assets/guests/%s.glb"
## looks: whose place they can take; jobs: only these ("" is any but the uniformed); share: how many of a hundred; cloth: surfaces that get a colour, and which.
const ALL := {
	"william": {"looks": ["man_tee", "man_shirt"], "jobs": [], "share": 9, "cloth": {"top": [Color.WHITE, Color(0.55, 0.72, 0.90), Color(0.90, 0.78, 0.45), Color(0.72, 0.36, 0.32), Color(0.45, 0.62, 0.50), Color(0.42, 0.42, 0.46), Color(0.86, 0.62, 0.50)], "bottom": [Color.WHITE, Color(0.75, 0.75, 0.80), Color(0.95, 0.85, 0.72)], "cap": [Color.WHITE, Color(0.95, 0.70, 0.55), Color(0.60, 0.60, 0.60)]}, "skin": [3, 9]},
	"college": {"looks": ["man_tee"], "jobs": ["student", "office worker", "tourist"], "share": 14, "cloth": {"top": [Color.WHITE, Color(1.0, 0.72, 0.62), Color(0.72, 0.95, 0.72), Color(0.62, 0.62, 0.66)], "bottom": [Color.WHITE, Color(0.9, 0.7, 0.6), Color(0.55, 0.55, 0.6)], "shirt": [Color.WHITE, Color(0.7, 0.7, 0.75)]}, "skin": [1, 6]},
	"office": {"looks": ["woman_tee", "woman_kurta"], "jobs": ["office worker", "bank clerk", "teacher", "tourist"], "share": 14, "cloth": {"bottom": [Color.WHITE, Color(0.45, 0.45, 0.50), Color(0.55, 0.80, 1.0)], "shirt": [Color.WHITE, Color(0.72, 0.85, 1.0), Color(1.0, 0.86, 0.80)]}, "skin": [1, 6]},
	"survivor": {"looks": ["man_shirt", "man_work", "man_tee"], "jobs": ["labourer", "mechanic", "mason", "electrician", "driver", "worker", "farmer", "plumber", "painter"], "share": 16, "cloth": {"top": [Color.WHITE, Color(0.85, 0.72, 0.55), Color(0.62, 0.74, 0.88), Color(0.80, 0.55, 0.48), Color(0.62, 0.70, 0.55)], "bottom": [Color.WHITE, Color(0.70, 0.74, 0.85), Color(0.90, 0.80, 0.66)]}, "skin": [3, 9]},
	"coat": {"looks": ["man_shirt", "man_formal", "man_tee"], "jobs": ["office worker", "tourist", "student", "teacher", "bank clerk", "driver"], "share": 8, "cloth": {"top": [Color.WHITE, Color(0.80, 0.72, 0.62), Color(0.60, 0.68, 0.80), Color(0.72, 0.60, 0.55)], "bottom": [Color.WHITE, Color(0.72, 0.76, 0.86), Color(0.90, 0.80, 0.68)], "shirt": [Color.WHITE, Color(0.72, 0.84, 0.95), Color(0.95, 0.80, 0.62)]}, "skin": [1, 7]},
	"man1": {"looks": ["man_tee", "man_shirt"], "jobs": [], "share": 9, "cloth": {"top": [Color.WHITE, Color(0.62, 0.78, 1.0), Color(1.0, 0.66, 0.60), Color(0.66, 0.95, 0.74), Color(0.50, 0.50, 0.54), Color(1.0, 0.90, 0.60)], "bottom": [Color.WHITE, Color(0.62, 0.62, 0.66), Color(1.0, 0.86, 0.70)]}, "skin": [1, 7]},
	"ivan": {"looks": ["man_tee"], "jobs": ["student", "office worker", "tourist"], "share": 6, "cloth": {"top": [Color.WHITE, Color(0.72, 1.0, 0.82), Color(0.82, 0.92, 1.0), Color(0.70, 0.66, 0.70)], "bottom": [Color.WHITE, Color(0.7, 0.66, 0.62)]}, "skin": [1, 6]},
	"family": {"looks": ["man_shirt", "man_formal"], "jobs": ["office worker", "driver", "teacher", "labourer", "tourist"], "share": 6, "cloth": {"top": [Color.WHITE]}, "skin": [1, 7]},
	"citizen": {"looks": ["man_shirt", "man_formal"], "jobs": ["office worker", "driver", "teacher", "retired", "bank clerk"], "share": 8, "cloth": {"top": [Color.WHITE, Color(0.85, 0.80, 0.70)]}, "skin": [2, 8]},
	"woman1": {"looks": ["woman_tee", "woman_kurta"], "jobs": [], "share": 10, "cloth": {"top": [Color.WHITE, Color(1.0, 0.62, 0.68), Color(0.66, 0.86, 1.0), Color(1.0, 0.88, 0.55), Color(0.60, 0.92, 0.78)], "bottom": [Color.WHITE, Color(0.62, 0.62, 0.66)]}, "skin": [1, 6]},
	"woman2": {"looks": ["woman_tee", "woman_kurta"], "jobs": ["office worker", "bank clerk", "teacher", "tourist"], "share": 10, "cloth": {"top": [Color.WHITE, Color(1.0, 0.80, 0.80)], "bottom": [Color.WHITE]}, "skin": [1, 6]},
	"woman3": {"looks": ["woman_tee", "woman_kurta"], "jobs": [], "share": 8, "cloth": {"top": [Color.WHITE, Color(0.90, 0.62, 1.0), Color(1.0, 0.72, 0.50), Color(0.58, 0.90, 0.90)], "bottom": [Color.WHITE, Color(0.66, 0.60, 0.60)]}, "skin": [1, 6]},
	"woman4": {"looks": ["woman_tee"], "jobs": [], "share": 8, "cloth": {"top": [Color.WHITE, Color(1.0, 0.60, 0.56), Color(0.66, 0.74, 1.0)], "bottom": [Color.WHITE]}, "skin": [1, 6]},
	"marina": {"looks": ["woman_tee"], "jobs": ["tourist", "office worker", "student", "teacher"], "share": 6, "cloth": {"top": [Color.WHITE, Color(0.78, 0.86, 1.0)]}, "skin": [1, 5]},
	"euro": {"looks": ["woman_tee", "woman_kurta"], "jobs": [], "share": 8, "cloth": {"top": [Color.WHITE, Color(1.0, 0.72, 0.72), Color(0.72, 0.84, 1.0)]}, "skin": [1, 7]},
	"afro": {"looks": ["woman_tee", "woman_kurta"], "jobs": ["office worker", "tourist", "teacher", "student", "bank clerk", "shopkeeper"], "share": 5, "cloth": {"top": [Color.WHITE, Color(0.75, 0.82, 1.0)], "shoes": [Color(0.14, 0.16, 0.22), Color(0.10, 0.12, 0.15)]}, "skin": [3, 8]},
	"asian": {"looks": ["woman_tee", "woman_kurta"], "jobs": ["office worker", "student", "bank clerk"], "share": 8, "cloth": {"top": [Color.WHITE, Color(1.0, 0.76, 0.70), Color(0.72, 0.90, 0.82)]}, "skin": [1, 6]},
	"masked": {"looks": [], "jobs": [], "share": 0, "cloth": {"hood": [Color(0.10, 0.10, 0.12), Color(0.26, 0.10, 0.10), Color(0.20, 0.23, 0.16), Color(0.14, 0.18, 0.26)], "top": [Color(0.12, 0.13, 0.15), Color(0.22, 0.25, 0.18), Color(0.28, 0.20, 0.14), Color(0.16, 0.20, 0.30)], "shirt": [Color(0.42, 0.42, 0.44), Color(0.10, 0.10, 0.11), Color(0.45, 0.16, 0.14)], "bottom": [Color(0.13, 0.13, 0.15), Color(0.30, 0.27, 0.20), Color(0.14, 0.18, 0.28)]}, "skin": [2, 7]},
	"soldier": {"looks": [], "jobs": [], "share": 0, "cloth": {}, "skin": [2, 7]},
}
const BAKED := ["man1", "woman1", "woman2", "woman3", "woman4", "ivan", "marina", "family"]      # their colour is in the picture
const BUSY := ["woman1", "woman2", "woman3", "woman4", "ivan", "marina", "family"]
const EASY := ["look", "lookup", "nod", "listen", "sleep", "", "own"]
static var _there := {}
static func ready(id: String) -> bool:
	if not _there.has(id): _there[id] = not Web.on() and ResourceLoader.exists(DIR % id)
	return _there[id]
## Which one this person is, {} for none. Always the same for the same person; two with the same face are never in the streets at the same time (near: the colours of those who are).
static func pick(b: Brain, near: Array = []) -> Dictionary:
	if b.job == "goon" and b.look in ["man_tee", "man_shirt"] and ready("masked"): return wear("masked", b.id) if absi(hash([b.id, "mask"])) % 100 < 35 else {}      # every third of a gang hides the face
	if b.npc and b.npc.named != "" or b.job in ["police", "traffic police", "security guard", "postman", "fireman", "doctor", "nurse", "goon", "sweeper"] or Work.LOOK.has(b.job): return {}
	var x := absi(hash([b.id, "guest"])) % 40; var at := 0
	var K := ALL.keys(); var from := absi(hash([b.id, "turn"])) % K.size()
	for i in K.size():
		var id: String = K[(from + i) % K.size()]; var G: Dictionary = ALL[id]; if G.share == 0 or not b.look in G.looks or not G.jobs.is_empty() and not b.job in G.jobs: continue
		at += G.share; if x >= at: continue
		if not ready(id): return {}
		if near.any(func(t): return t.get("guest", {}).get("id", "") == id): continue      # somebody here looks like that already: the next one
		return wear(id, b.id)
	return {}
static func wear(id: String, seed_: int) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = hash([seed_, id]); var G: Dictionary = ALL[id]; var o := {"id": id, "n": seed_ % 97, "skin": Color.WHITE if id in BAKED else People.TONES[r.randi_range(G.skin[0], G.skin[1])]}
	for n: String in G.cloth: o[n] = G.cloth[n][r.randi() % G.cloth[n].size()]
	return o
static var _mats := {}
static func build(r: CharacterRig) -> void:
	var g: Dictionary = r.tints.guest.duplicate(); if not g.has("skin") and not g.id in BAKED: g["skin"] = People.TONES[6]      # never the bare white of the model
	var m: Node3D = load(DIR % g.id).instantiate(); r.add_child(m); r.body = m
	r.skel = m.find_children("*", "Skeleton3D", true, false)[0]; r.mesh = m.find_children("*", "MeshInstance3D", true, false)[0]; r.mesh.lod_bias = 3.0; r.skirt = false; if g.id in BUSY: r.set_meta("busy", true)
	r._setup()
	for i in r.mesh.mesh.get_surface_count():
		var n: String = r.mesh.mesh.surface_get_material(i).resource_name; var c: Color = g.get(n, Color.WHITE); var k := "%s/%s/%s" % [g.id, n, c.to_html()]
		if not _mats.has(k):
			var q: StandardMaterial3D = r.mesh.mesh.surface_get_material(i).duplicate(); q.albedo_color = c; _mats[k] = q
			if n in ["skin", "eyes"]: People.lit(q, 0.34 if n == "skin" else 0.55)
			if n == "skin": q.backlight_enabled = true; q.backlight = Color(0.06, 0.018, 0.010)
		r.mesh.set_surface_override_material(i, _mats[k])
	var v := RandomNumberGenerator.new(); v.seed = hash(str(g)) + int(g.get("n", 0)); var h: int = r._b.head; r.skel.set_bone_pose_scale(h, Vector3(v.randf_range(0.93, 1.05), v.randf_range(0.96, 1.05), v.randf_range(0.95, 1.05)))      # a narrower, rounder or longer face
	Lite.person(r, "guest " + String(g.id))
