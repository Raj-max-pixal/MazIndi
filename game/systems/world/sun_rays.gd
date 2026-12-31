class_name SunRays extends CanvasLayer
## Rays of a low sun between houses, palms and hills: bright sky near the sun is drawn out over what stands before it. Only while the sun is low and in view, never indoors or in rain.
## "Sun rays" in the settings: Auto is on from High upwards, because it reads the whole picture once more. Premium has real light in the haze and does not need it.
const CODE := "shader_type canvas_item; render_mode unshaded, blend_add; uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear_mipmap; uniform vec2 sun = vec2(0.5); uniform float power = 0.0; uniform vec3 tone : source_color = vec3(1.0,0.72,0.42); uniform float asp = 1.78;
void fragment(){ vec2 d=(sun-SCREEN_UV)*0.86/18.0; vec2 p=SCREEN_UV+d*fract(sin(dot(FRAGCOORD.xy,vec2(12.98,78.23)))*43758.5); float s=0.0; float w=1.0; for(int i=0;i<18;i++){ vec3 c=textureLod(scr,p,2.0).rgb; vec2 q=(p-sun)*vec2(asp,1.0); s+=smoothstep(0.62,0.98,max(c.r,max(c.g,c.b)))*smoothstep(0.62,0.04,length(q))*w; w*=0.94; p+=d; } float far=length((SCREEN_UV-sun)*vec2(asp,1.0)); vec3 u=textureLod(scr,SCREEN_UV,0.0).rgb; float l=max(u.r,max(u.g,u.b)); COLOR=vec4(tone*s/18.0*power*smoothstep(1.35,0.15,far)*(1.0-0.80*smoothstep(0.35,0.95,l)),1.0); }"
var main: Node
var _r := ColorRect.new()
var _m := ShaderMaterial.new()
var force := false
func _ready() -> void:
	layer = 0; var s := Shader.new(); s.code = CODE; _m.shader = s; _r.material = _m; _r.mouse_filter = Control.MOUSE_FILTER_IGNORE; _r.visible = false; add_child(_r); _r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
static func wanted() -> bool: var k := int(Settings.v.get("rays", 0)); return k == 1 or k == 0 and Settings.v.shadows >= 3 and not DayNight.rich()
## How strong they are now: 0 at noon, at night, in rain and in rooms; strongest in the mist of the morning.
static func strength(h: float) -> float:
	var el := sin(DayNight.sun_angle(h)); return smoothstep(0.0, 0.06, el) * (1.0 - smoothstep(0.30, 0.62, el)) * (1.0 - Weather.rain) * (0.85 + 0.15 * Season.fog(h)) * (0.0 if DayNight.indoors else 1.0)
func _process(_dt: float) -> void:
	var on: bool = (force or wanted()) and World.P != null and main.state == main.PLAY; var p := strength(GameState.hour) if on else 0.0; var cam := get_viewport().get_camera_3d()
	if p > 0.01 and cam:
		var d: Vector3 = main.sky.sun.global_basis.z; var a := DayNight.sun_angle(GameState.hour); d = Vector3(cos(a), sin(a), 0.42).normalized(); var f := d.dot(-cam.global_basis.z)
		if f > 0.25: var at := cam.unproject_position(cam.global_position + d * 400.0); var sz := get_viewport().get_visible_rect().size; var uv := at / sz; var out := maxf(absf(uv.x - 0.5), absf(uv.y - 0.5)); p *= smoothstep(1.05, 0.55, out); _m.set_shader_parameter("sun", uv); _m.set_shader_parameter("asp", sz.x / sz.y); _m.set_shader_parameter("tone", Color(1.0, 0.86, 0.66).lerp(Color(1.0, 0.62, 0.34), 1.0 - smoothstep(0.05, 0.4, sin(a))))
		else: p = 0.0
	else: p = 0.0
	_m.set_shader_parameter("power", p * 1.15); _r.visible = p > 0.015
