extends CanvasModulate
## Turns time, weather and the area's profile into light. It alone works out the numbers and
## hands them to what draws: the screen shader, shadows, lamps, wind, wet ground and dust.
## Those only obey. Nothing is updated while nothing has changed.
##
## How a thing in an area takes part:
##   group "night_light"   has set_level(level): lamps and halos (local_light.gd, pulse.gd)
##   group "sun_shadow"    has set_sun(slant, strength): cast shadows and leaf shade
##   group "wet"           has a material with "wetness" and "rain"; hidden while dry
##   group "dust"          particles that fade with the profile
##   group "sky_light"     hidden while there is neither a glow on the horizon nor night
##   group "clouds"        Parallax2D that drifts with the profile and the weather
##   any ShaderMaterial    with a "wind", "level", "ambient" or "horizon" uniform

const AreaProfile := preload("res://scripts/world/area_profile.gd")
const Atmosphere := preload("res://scripts/world/atmosphere.gd")
## World minutes between two updates; too small a step to see.
const STEP := 0.2
const OVERCAST := Color(0.76, 0.77, 0.8)
const PALE := Color(0.74, 0.77, 0.8)
## Lamps above this much give real light, below it only a halo.
const LIGHT_FROM := 0.4

## Dials for weaker machines and for visual tests: 0 off, 1 as authored.
var grade_scale: float = 1.0:
	set(value):
		grade_scale = value
		_dirty = true
var light_scale: float = 1.0:
	set(value):
		light_scale = value
		_dirty = true
var particle_scale: float = 1.0:
	set(value):
		particle_scale = value
		_dirty = true
var wind_scale: float = 1.0:
	set(value):
		wind_scale = value
		_dirty = true

var _time: Node
var _weather: Node2D
var _grade: ColorRect
var _area: Area
var _profile: AreaProfile
var _dirty := true
var _minutes: float = -1.0
var _sky := Vector4(-1, -1, -1, -1)
## Uniform -> the materials in this area that have it.
var _materials := {}


func setup(time: Node, weather: Node2D, grade: ColorRect) -> void:
	_time = time
	_weather = weather
	_grade = grade


func enter(area: Area) -> void:
	_area = area
	_profile = area.profile as AreaProfile
	_weather.call("enter", _profile.weathers if _profile else ([] as Array[StringName]))
	_materials = {&"wind": [], &"level": [], &"ambient": [], &"horizon": []}
	var seen := {}
	for item: CanvasItem in area.find_children("*", "CanvasItem", true, false):
		var material := item.material as ShaderMaterial
		if material == null or material.shader == null or seen.has(material):
			continue
		seen[material] = true
		for uniform: Dictionary in material.shader.get_shader_uniform_list():
			if _materials.has(StringName(uniform.name)):
				_materials[StringName(uniform.name)].append(material)
	_update()


func _process(_delta: float) -> void:
	if not is_instance_valid(_area):
		return
	var sky := Vector4(_weather.get("cover"), _weather.get("rain"), _weather.get("wind"), _weather.get("wetness"))
	if _dirty or sky != _sky or absf(float(_time.get("minutes")) - _minutes) >= STEP:
		_update()


func _update() -> void:
	_dirty = false
	_minutes = _time.get("minutes")
	_sky = Vector4(_weather.get("cover"), _weather.get("rain"), _weather.get("wind"), _weather.get("wetness"))
	var light: Atmosphere = _profile.light_at(_minutes) if _profile else null
	if light and _sky.x > 0.0:
		light = _overcast(light, _sky.x)
	color = light.ambient if light else Color.WHITE
	_set_grade(light)
	_set_lamps(light)
	for material: ShaderMaterial in _materials[&"horizon"]:
		material.set_shader_parameter(&"horizon", light.horizon if light else Color(1, 1, 1, 0))
	if light:
		get_tree().call_group(&"sun_shadow", &"set_sun", light.shadow_slant, light.shadow_strength)
	_set_wind()
	for thing: CanvasItem in get_tree().get_nodes_in_group(&"wet"):
		thing.visible = _sky.w > 0.01
		var material := thing.material as ShaderMaterial
		material.set_shader_parameter(&"wetness", _sky.w)
		material.set_shader_parameter(&"rain", _sky.y)
	for dust: CanvasItem in get_tree().get_nodes_in_group(&"dust"):
		var amount := (_profile.dust if _profile else 1.0) * particle_scale * (1.0 - _sky.y)
		dust.visible = amount > 0.01
		dust.modulate = Color(_profile.dust_colour if _profile else Color.WHITE, amount)


## Clouds grey the light, hide the sun and bring the lamps on early.
func _overcast(light: Atmosphere, cover: float) -> Atmosphere:
	var grey := light.duplicate() as Atmosphere
	grey.ambient = light.ambient * Color.WHITE.lerp(OVERCAST, cover)
	# Where lamps are lit their colour must survive the grey.
	grey.saturation = light.saturation * lerpf(1.0, lerpf(0.45, 0.85, light.lamps), cover)
	# The sun goes, and a pale haze hangs over the town instead.
	grey.horizon = light.horizon.lerp(Color(light.ambient * PALE, 0.85), cover)
	grey.rays = light.rays * (1.0 - cover)
	grey.glow = light.glow * (1.0 - cover)
	grey.shadow_strength = light.shadow_strength * lerpf(1.0, 0.25, cover)
	grey.lamps = maxf(light.lamps, 0.6 * cover)
	return grey


## Reading the screen back is the dearest thing drawn, so it is skipped when it would show
## nothing.
func _set_grade(light: Atmosphere) -> void:
	_grade.visible = light != null and light.intensity * grade_scale > 0.0
	if _grade.visible:
		var material := _grade.material as ShaderMaterial
		light.apply(material)
		material.set_shader_parameter(&"intensity", light.intensity * grade_scale)


func _set_lamps(light: Atmosphere) -> void:
	var lamps := light.lamps if light else 0.0
	get_tree().call_group(&"night_light", &"set_level", lamps * light_scale)
	var level := clampf((lamps - LIGHT_FROM) / (1.0 - LIGHT_FROM), 0.0, 1.0) * light_scale
	for material: ShaderMaterial in _materials[&"level"]:
		material.set_shader_parameter(&"level", level)
	var sky_shows := level > 0.0 or (light != null and light.horizon.a > 0.0)
	get_tree().call_group(&"sky_light", &"set_visible", sky_shows)
	for material: ShaderMaterial in _materials[&"ambient"]:
		material.set_shader_parameter(&"ambient", color)


func _set_wind() -> void:
	var strength := (_profile.wind if _profile else 1.0) * _sky.z * wind_scale
	for material: ShaderMaterial in _materials[&"wind"]:
		material.set_shader_parameter(&"wind", strength)
	for clouds: Parallax2D in get_tree().get_nodes_in_group(&"clouds"):
		clouds.autoscroll.x = -(_profile.cloud_speed if _profile else 3.0) * _sky.z
