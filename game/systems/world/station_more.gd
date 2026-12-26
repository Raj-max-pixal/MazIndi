class_name StationMore
## An Indian platform in full: the yellow board in the language of the state, in Hindi and in English, blue platform numbers, red benches, a drinking water stand, coach marks and the clock.
const N := {"Chennai Light House": ["கலங்கரை விளக்கம்", "लाइट हाउस"], "Light House": ["கலங்கரை விளக்கம்", "लाइट हाउस"], "Mundakakanni Amman Koil": ["முண்டகக்கண்ணி அம்மன் கோயில்", "मुंडकक्कण्णी अम्मन कोइल"], "Thirumayilai": ["திருமயிலை", "तिरुमयिलै"], "Coimbatore Junction": ["கோயம்புத்தூர் சந்திப்பு", "कोयंबत्तूर जंक्शन"],
	"Kanniyakumari": ["கன்னியாகுமரி", "कन्याकुमारी"], "Kozhikode": ["കോഴിക്കോട്", "कोषिक्कोड"], "Vellayil": ["വെള്ളയിൽ", "वेल्लयिल"], "Madurai Junction": ["மதுரை சந்திப்பு", "मदुरै जंक्शन"], "Churchgate": ["चर्चगेट", "चर्चगेट"], "Marine Lines": ["मरीन लाइन्स", "मरीन लाइन्स"], "Byculla": ["भायखळा", "भायखला"], "Colaba": ["कुलाबा", "कोलाबा"], "Mumbai CSMT": ["मुंबई छ. शि. म. ट.", "मुंबई छ. शि. म. ट."],
	"Nagercoil Junction": ["நாகர்கோவில் சந்திப்பு", "नागरकोइल जंक्शन"], "Nagercoil Town": ["நாகர்கோவில் டவுன்", "नागरकोइल टाउन"], "Udhagamandalam": ["உதகமண்டலம்", "उदगमंडलम"], "Rameswaram": ["இராமேஸ்வரம்", "रामेश्वरम"], "Srirangam": ["ஸ்ரீரங்கம்", "श्रीरंगम"], "Suchindram": ["சுசீந்திரம்", "सुचिंद्रम"], "Thiruvananthapuram Central": ["തിരുവനന്തപുരം സെൻട്രൽ", "तिरुवनंतपुरम सेंट्रल"], "Thiruvananthapuram Pettah": ["തിരുവനന്തപുരം പേട്ട", "तिरुवनंतपुरम पेट्टा"], "Veli": ["വേളി", "वेली"],
	"Aralvaymozhi": ["ஆரல்வாய்மொழி", "आरलवायमोषि"], "Tirusulam": ["திரிசூலம்", "तिरुशूलम"], "Meenambakkam": ["மீனம்பாக்கம்", "मीनंबाक्कम"], "Palavanthangal": ["பழவந்தாங்கல்", "पलवंतांगल"], "Parassala": ["പാറശ്ശാല", "पाराश्शाला"], "Kuzhithura": ["குழித்துறை", "कुषित्तुरै"], "Neyyattinkara": ["നെയ്യാറ്റിൻകര", "नेय्याट्टिनकरा"], "Mangaluru Central": ["ಮಂಗಳೂರು ಸೆಂಟ್ರಲ್", "मंगलूरु सेंट्रल"], "Puducherry": ["புதுச்சேரி", "पुदुच्चेरी"], "Thanjavur Junction": ["தஞ்சாவூர் சந்திப்பு", "तंजावूर जंक्शन"], "Tirupati": ["తిరుపతి", "तिरुपति"], "Valliyur": ["வள்ளியூர்", "वल्लियूर"], "Vijayawada Junction": ["విజయవాడ జంక్షన్", "विजयवाड़ा जंक्शन"], "Shivaji Bridge": ["शिवाजी ब्रिज", "शिवाजी ब्रिज"], "Tilak Bridge": ["तिलक ब्रिज", "तिलक ब्रिज"], "Mugalsarai Junction": ["मुगलसराय जंक्शन", "मुगलसराय जंक्शन"]}
const YELLOW := Color(0.98, 0.78, 0.05)
static func plain(n: String) -> String: return n.replace(" railway station", "").replace(" Railway Station", "").replace(" (West)", "").replace("-East Entrance", "").replace("Railway Station-Vijayawada", "Vijayawada Junction").replace("Vijayawada Railway", "Vijayawada Junction").strip_edges()
## Three lines for the board. Where we do not know the name for certain, only the English one stands there.
static func lines(n: String) -> PackedStringArray:
	var k := plain(n); if not N.has(k): return PackedStringArray([k.to_upper()])
	var q: Array = N[k]; return PackedStringArray([q[0], k.to_upper()] if q[0] == q[1] else [q[0], q[1], k.to_upper()])
## The long board that stands across the platform end, on two yellow posts.
static func board(H: Hubs, f: Dictionary, p: Vector3, yaw: float) -> void:
	var b := MeshBuilder.new(); b.box("signpaint", Vector3(0, 1.95, 0), Vector3(3.7, 1.7, 0.10), YELLOW, "fblrtd"); for z in [0.055, -0.055]: for y in [1.14, 2.76]: b.box("flat", Vector3(0, y, z), Vector3(3.6, 0.04, 0.004), Color(0.05, 0.05, 0.05), "fb")
	for x in [-1.92, 1.92]: b.box("paint", Vector3(x, 1.45, 0), Vector3(0.15, 2.95, 0.15), YELLOW, "fblrt"); for i in 4: b.box("flat", Vector3(x, 0.1 + i * 0.26, 0), Vector3(0.155, 0.13, 0.155), Color(0.05, 0.05, 0.05), "fblr")
	var m := H._mesh(b, 260); m.transform = Transform3D(Basis(Vector3.UP, yaw), p); var L := lines(f.n if f.n != "" else World.P.head.name); var h := 1.5 / L.size()
	for back in 2: for i in L.size(): var t := H._text(L[i], 3.3, h * 0.86, Color(0.04, 0.04, 0.04), 0.006); t.position = Vector3(0, 1.95 + 0.75 - h * (i + 0.5), 0.056 if back == 0 else -0.056); t.rotation.y = PI * back; m.add_child(t)
## One piece of platform, 12 m long: x across, with the track at -on; h the height of its floor.
static func dress(mb: MeshBuilder, i: int, n: int, on: float, W: float, L2: float, h: float, roof: bool) -> void:
	if roof and i % 2 == 1:      # red bench, back to back, on a grey foot
		for sd in [-1.0, 1.0]: mb.box("gloss", Vector3(on * 1.3 + sd * 0.27, h + 0.45, 1.0), Vector3(0.42, 0.05, 1.9), Color(0.72, 0.07, 0.06), "fblrtd"); mb.box("gloss", Vector3(on * 1.3 + sd * 0.05, h + 0.73, 1.0), Vector3(0.05, 0.42, 1.9), Color(0.72, 0.07, 0.06), "fblrt")
		for z in [0.3, 1.7]: mb.box("concrete", Vector3(on * 1.3, h + 0.21, z), Vector3(0.5, 0.42, 0.12), Color(0.5, 0.5, 0.5), "fblr")
	if roof and i % 4 == 0:      # drinking water: a tiled block with taps
		var c := Vector3(on * (W / 2 - 0.55), h, -3.2); mb.box("tile", c + Vector3(0, 0.45, 0), Vector3(0.7, 0.9, 1.9), Color(0.88, 0.92, 0.95), "fblrt"); mb.box("tile", c + Vector3(on * 0.27, 1.15, 0), Vector3(0.16, 0.6, 1.9), Color(0.55, 0.75, 0.86), "fblrt")
		for k in 4: mb.box("rail", c + Vector3(on * 0.12, 1.12, -0.66 + k * 0.44), Vector3(0.16, 0.04, 0.04), Color(0.8, 0.8, 0.82), "fblrtd"); mb.box("rail", c + Vector3(on * 0.05, 1.07, -0.66 + k * 0.44), Vector3(0.03, 0.09, 0.03), Color(0.8, 0.8, 0.82), "fblrd")
	for k in 6: mb.box("tile", Vector3(-on * (W / 2 - 0.85), h + 0.042, -L2 / 2 + (k + 0.5) * L2 / 6), Vector3(0.28, 0.02, L2 / 6 - 0.10), Color(0.60, 0.16, 0.10), "t")      # red tiles beside the yellow line
## Hanging signs under the roof: the blue disc with the number, the coach letters, the clock.
static func signs(H: Hubs, m: Node3D, i: int, n: int, on: float, W: float, h: float, num: int) -> void:
	var y := h + 2.95; var b := MeshBuilder.new(); var mid := i == n / 2
	if i % 2 == 0 or mid:
		b.xf = Transform3D(Basis(), Vector3(-on * 0.5, y, 0)); for s in [1.0, -1.0]: for k in 20: var a := k * TAU / 20; var e := (k + 1) * TAU / 20; var A := Vector3(cos(a) * 0.34, sin(a) * 0.34, 0.03 * s); var E := Vector3(cos(e) * 0.34, sin(e) * 0.34, 0.03 * s); var o := Vector3(0, 0, 0.03 * s); var c := Color(0.03, 0.16, 0.50); if s > 0: b.quad("signpaint", o, A, E, o, c)
		b.xf = Transform3D(Basis(Vector3.UP, PI), Vector3(-on * 0.5, y, 0)); for k in 20: var a := k * TAU / 20; var e := (k + 1) * TAU / 20; var o := Vector3(0, 0, 0.03); b.quad("signpaint", o, Vector3(cos(a) * 0.34, sin(a) * 0.34, 0.03), Vector3(cos(e) * 0.34, sin(e) * 0.34, 0.03), o, Color(0.03, 0.16, 0.50))
		b.xf = Transform3D(); b.box("rail", Vector3(-on * 0.5, y + 0.48, 0), Vector3(0.03, 0.36, 0.03), Color(0.5, 0.5, 0.5), "fblr"); var q := H._mesh(b, 90); m.add_child(_take(q)); for back in 2: var t := H._text(str(num), 0.4, 0.46, Color.WHITE, 0.006); t.position = Vector3(-on * 0.5, y, 0.04 if back == 0 else -0.04); t.rotation.y = PI * back; m.add_child(t)
	if i % 2 == 1: var t := H._text(["S%d" % (i / 2 + 1), "B1", "GEN"][0 if i < n - 2 else 2], 0.6, 0.3, Color(1.0, 0.75, 0.1), 0.005); t.position = Vector3(-on * (W / 2 - 1.0), h + 3.3, 0); t.rotation.y = on * PI / 2; m.add_child(t)
static func _take(q: Node3D) -> Node3D: q.get_parent().remove_child(q); return q
