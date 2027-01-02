class_name Engines extends AudioStreamPlayer3D
## The voice of every engine. Thirteen kinds of engines and the whine of an electric one, each made from its own firing order (tools/build_engines.py):
## one loop at rest and one at work. Gears make the sound climb and fall back. A model has its own pitch, so two cars of one kind do not sound alike.
## Vehicles of the street are heard as well: the four nearest ones get a player.
const KIND := {"cargoauto": "auto", "shareauto": "auto", "parcel": "diesel", "container": "heavy", "garbage": "heavy", "hydra": "heavy", "roller": "slow", "foodtruck": "diesel", "gaslorry": "heavy", "minibus": "diesel", "ebus": "electric", "limo": "six", "harvester": "slow", "towtruck": "diesel", "vajra": "heavy", "icecream": "triple", "canelorry": "heavy", "asura": "six", "vaanam": "six", "kuthirai": "eight", "minvetta": "eight", "kaatru": "eight", "bike": "single", "police_bike": "twin", "trail": "single", "cruiser": "thump", "streetbike": "twin", "racer": "four_bike", "scooter": "scooter", "moped": "scooter", "vandi": "single", "auto": "auto", "pickup": "diesel", "kutti": "triple", "hatch": "triple", "car": "four", "taxi": "diesel", "sedan": "four", "luxury": "six",
	"sport": "eight", "suv": "diesel", "police": "diesel", "ambulance": "diesel", "van": "diesel", "jeep": "diesel", "buggy": "four", "raja": "old", "rani": "old", "begum": "eight", "bus": "heavy", "coach": "heavy", "tourer": "heavy", "lorry": "heavy", "tipper": "heavy", "fire_engine": "heavy", "digger": "heavy", "tractor": "slow", "escooter": "electric", "erick": "electric", "traveller": "diesel", "mixer": "heavy", "tanker": "heavy", "schoolbus": "heavy", "decker": "heavy", "hyper": "eight"}
## Where each gear ends, as a part of the top speed. Scooters have a belt and no gears.
const GEARS := {"single": [0.20, 0.36, 0.54, 0.76, 1.0], "thump": [0.22, 0.40, 0.60, 0.80, 1.0], "twin": [0.20, 0.34, 0.49, 0.65, 0.82, 1.0], "four_bike": [0.24, 0.38, 0.52, 0.67, 0.83, 1.0], "auto": [0.22, 0.44, 0.70, 1.0], "triple": [0.18, 0.34, 0.55, 0.77, 1.0], "four": [0.18, 0.33, 0.52, 0.75, 1.0], "six": [0.14, 0.25, 0.39, 0.56, 0.76, 1.0], "eight": [0.20, 0.33, 0.47, 0.63, 0.80, 1.0], "old": [0.24, 0.48, 1.0], "diesel": [0.16, 0.31, 0.51, 0.74, 1.0], "heavy": [0.13, 0.24, 0.39, 0.57, 0.78, 1.0], "slow": [0.30, 0.60, 1.0]}
var _v: Vehicle
var kind := "four"
var gear := 0
var rev := 0.0            # 0 at rest, 1 where the gear ends
var load_ := 0.0
var _own := 1.0
var _cut := 0.0
static func of(k: String) -> String: return KIND.get(k, "four")
static func own(k: String, tint: Color) -> float: return 0.94 + 0.13 * float(hash(k + tint.to_html()) % 100) / 100.0
## [gear, revs] at that speed. It changes up where the gear ends and down a good deal below, so it does not hunt.
static func turn(eng: String, part: float, g: int) -> Array:
	var G: Array = GEARS.get(eng, [1.0]); g = clampi(g, 0, G.size() - 1)
	while g < G.size() - 1 and part > G[g] * 0.96: g += 1
	while g > 0 and part < G[g - 1] * 0.72: g -= 1
	return [g, clampf(part / float(G[g]), 0.0, 1.08)]
static func put(v: Vehicle) -> Engines:
	if v.has_meta("eng") and is_instance_valid(v.get_meta("eng")): return v.get_meta("eng")
	var q := Engines.new(); q._v = v; q.kind = of(v.kind); q._own = own(v.kind, v.tint); v.set_meta("eng", q); q.unit_size = 5; q.max_distance = 60; q.volume_db = -60; v.add_child(q)
	if q.kind != "electric": q.stream = Sfx.stream("eng_%s_i" % q.kind)
	v._engine.stream = Sfx.stream("eng_%s_r" % q.kind); return q
static func tick(v: Vehicle, dt: float, th: float) -> void:
	if v.spec.engine == "" and not v.kind in ["escooter", "erick", "ebus"]: return
	var q := put(v); var p := v._engine; var part := absf(v.speed) / float(v.spec.top); var was := q.gear; var t := turn(q.kind, part, q.gear); q.gear = t[0]
	if q.gear > was and part > 0.05: q._cut = 0.16      # the clutch: the sound dips while the gear changes
	q._cut = maxf(0.0, q._cut - dt); q.load_ = lerpf(q.load_, clampf(absf(th), 0, 1) if q._cut <= 0.0 else 0.0, 1.0 - exp(-dt * 9.0))
	q.rev = lerpf(q.rev, maxf(float(t[1]), 0.20 * absf(th)), 1.0 - exp(-dt * (7.0 if q.kind != "heavy" else 4.0)))
	if q.kind == "electric": p.pitch_scale = 0.35 + part * 1.5; p.volume_db = linear_to_db(clampf(part * 2.0, 0.0, 1.0) * 0.16 + 0.0001); return
	var w := smoothstep(0.06, 0.34, q.rev); p.pitch_scale = (0.46 + 1.02 * q.rev) * q._own; p.volume_db = linear_to_db(w * (0.20 + 0.26 * q.load_ + 0.10 * q.rev) + 0.0001)
	q.pitch_scale = (0.96 + 1.1 * q.rev) * q._own; q.volume_db = linear_to_db((1.0 - w) * 0.24 + 0.0001)
	if p.playing and not q.playing: q.play(randf())
func _physics_process(_dt: float) -> void:
	if playing and not _v._engine.playing: stop()

# --- the street -------------------------------------------------------------------------------------------------
class Passing extends Node3D:
	const N := 4
	var mgr: Traffic
	var _p: Array[AudioStreamPlayer3D] = []
	var _c: Array = [null, null, null, null]
	var _g := [0, 0, 0, 0]
	var _rev := [0.0, 0.0, 0.0, 0.0]
	var _t := 0.0
	func _ready() -> void:
		for i in N: var q := AudioStreamPlayer3D.new(); q.unit_size = 4; q.max_distance = 42; q.volume_db = -60; q.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_PHYSICS_STEP; add_child(q); _p.append(q)
	func heard() -> int: return _p.filter(func(q): return q.playing).size()
	func _physics_process(dt: float) -> void:
		_t -= dt
		if _t <= 0.0: _t = 0.4; _pick()
		for i in N:
			var c = _c[i]
			if c == null or not is_instance_valid(c) or (c as Node).is_queued_for_deletion(): _c[i] = null; if _p[i].playing: _p[i].stop()
			if _c[i] == null: continue
			var k := Engines.of(c.kind); var part: float = clampf(absf(c.speed) / (float(TrafficCar.CRUISE.get(c.kind, 12.0)) * 1.7), 0, 1); var t := Engines.turn(k, part, _g[i]); _g[i] = t[0]; _rev[i] = lerpf(_rev[i], float(t[1]), 1.0 - exp(-dt * 5.0))
			var moving: bool = absf(c.speed) > 0.6; _p[i].global_position = c.global_position + Vector3.UP * 0.6; var idle := k + ("i" if not moving else "r")
			if k == "electric": _p[i].pitch_scale = 0.35 + part * 1.4; _p[i].volume_db = linear_to_db(part * 0.14 + 0.0001)
			else: _p[i].pitch_scale = (0.52 + 0.85 * _rev[i] if moving else 1.0) * Engines.own(c.kind, c.tint); _p[i].volume_db = linear_to_db((0.18 + 0.18 * _rev[i] if moving else 0.10) * Sfx.hush)
			if str(_p[i].get_meta("snd", "")) != idle or not _p[i].playing: _p[i].set_meta("snd", idle); _p[i].stream = Sfx.stream("eng_%s_%s" % [k, "r" if moving or k == "electric" else "i"]); _p[i].play(randf())
	func _pick() -> void:
		var cam := get_viewport().get_camera_3d(); if cam == null: return
		var near := []; var o := cam.global_position
		for c in mgr.cars:
			if not is_instance_valid(c) or c.kind in ["cycle", "bullock", "horse", "camel"]: continue
			var d: float = c.global_position.distance_to(o) + (0.0 if absf(c.speed) > 0.6 else 12.0); if d < 42.0: near.append([d, c])
		near.sort_custom(func(a, b): return a[0] < b[0]); var want := near.slice(0, N).map(func(q): return q[1])
		for i in N: if _c[i] != null and not _c[i] in want: _c[i] = null; _p[i].stop()
		for c in want: if not c in _c: for i in N: if _c[i] == null: _c[i] = c; _g[i] = 0; _rev[i] = 0.3; break
