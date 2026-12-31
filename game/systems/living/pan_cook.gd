class_name PanCook extends CanvasLayer
## Food that was not clean: for a while the world is green and sways. And whoever goes back to complain meets the cook,
## who holds the iron pan before the face like a shield: quick punches only ring on it, a kick or a heavy punch gets through.
const CODE := "shader_type canvas_item; render_mode unshaded; uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear; uniform float k=0.0; uniform float sway=1.0;
void fragment(){ vec2 u=SCREEN_UV; vec2 w=vec2(sin(u.y*7.0+TIME*1.7),cos(u.x*6.0+TIME*1.3))*0.011*k*sway; vec3 c=textureLod(scr,u+w,0.0).rgb; vec3 d=textureLod(scr,u-w*1.6+vec2(0.006,0.0)*k*sway,0.0).rgb; c=mix(c,(c+d)*0.5,k*0.8); float l=dot(c,vec3(0.3,0.59,0.11)); float ed=smoothstep(0.25,0.85,length(u-0.5)); COLOR=vec4(mix(c,vec3(l*0.55,l*1.08,l*0.42),k*(0.42+0.40*ed)),1.0); }"
const RAGE := ["My food? BAD? My grandmother's recipe!", "Forty years I cook here!", "Come, taste THIS!", "You have the stomach of a pigeon!"]
var main: Node
var green := 0.0                    # seconds left
var wins := 0
var cook: Npc
var _r := ColorRect.new()
var _m := ShaderMaterial.new()
var _stall := Vector3.INF
var _back := 0
var _say := 0.0
func _ready() -> void:
	layer = 1; var s := Shader.new(); s.code = CODE; _m.shader = s; _r.material = _m; _r.mouse_filter = Control.MOUSE_FILTER_IGNORE; _r.visible = false; add_child(_r); _r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func ate(at: Vector3) -> void: _stall = at
## The stomach has turned.
func sick() -> void:
	green = 38.0; if _stall == Vector3.INF or main.tasks.busy() or _stall.distance_to(main.player.global_position) > 400.0 or not (Settings.persist or main.street_life.auto): return
	main.street_life.asking.ask("You", "That stall made you ill. Go back and ask for your money?", func(yes: bool): if yes: begin(_stall))
func on() -> bool: return main.tasks.job.get("k", "") == "pancook"
func begin(at: Vector3) -> bool:
	var T: Tasks = main.tasks; if T.busy() or main.player.vehicle: return false
	var b := Brain.make(randi() & 0xffffff, World.P.head.state, "labourer"); b.job = "goon"; b.look = "man_veshti"; b.brave = 0.75; b.health = 120.0; var q: Vector3 = Nav.free_(World.P, at + Vector3(0.8, 0.1, 0.8)); q.y = World.ground(q + Vector3.UP) + 0.1; cook = main.force.step_out(b, q); cook.set_meta("keep", true); cook.set_meta("trade", "cook"); cook._leave(); cook.state = "stand"; cook._t = 600.0; cook.rig.hold("pan"); cook.fi["pan"] = true
	T.job = {"k": "pancook", "who": null, "title": "The cook", "pay": 300, "left": -1.0}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); T._point(q); T._say("Ask the cook for your money"); _back = 0; return true
func work(dt: float) -> void:
	var T: Tasks = main.tasks; _say -= dt; if not is_instance_valid(cook) or cook.dead: T._end(false, "The cook is gone."); return
	var d := cook.global_position.distance_to(main.player.global_position); if _back == 0:
		cook.state = "stand"; cook._t = 60.0; if d < 3.4 and main.player.vehicle == null: _back = 1; cook.bark(RAGE[0], 3.5); T._say("Kick, or hold the punch: the pan stops quick blows"); cook._leave(); cook.target = main.player; cook.state = "fight"; cook._t = 60.0; Sfx.at("hit", cook.global_position, 0, 2.4)
		return
	if cook.state == "down" and cook.brain.health <= 0.0 or cook.brain.health <= 0.0: wins += 1; GameState.count("pancook"); cook.bark("Enough! Take it. Tomorrow I wash everything.", 4.0); T._end(true, "Money back, and something for the doctor."); return
	if d > 30.0: T._end(false, "The cook laughs behind you and goes on stirring."); return
	if cook.state != "fight" and cook.state != "down" and cook.state != "held" and cook.brain.health > 0.0: cook._leave(); cook.target = main.player; cook.state = "fight"
	cook._t = maxf(cook._t, 10.0); cook.fi["pan"] = true; if _say < 0.0: _say = randf_range(5.0, 8.0); cook.bark(RAGE[1 + randi() % 3], 2.5)
	if GameState.health < 15.0: T._end(false, "Beaten by a frying pan. Nobody has to know.")
func _process(dt: float) -> void:
	if not on() and is_instance_valid(cook) and cook.has_meta("keep"): cook.remove_meta("keep"); cook.fi.erase("pan"); if cook.state == "fight": cook._resume()
	if green <= 0.0: if _r.visible: _r.visible = false
	if green <= 0.0: return
	if main.state == main.PLAY: green -= dt
	var k := smoothstep(0.0, 6.0, green) * smoothstep(38.0, 35.0, green); _m.set_shader_parameter("k", k); _m.set_shader_parameter("sway", 0.0 if Settings.v.calm else 1.0); _r.visible = k > 0.01 and main.state == main.PLAY
