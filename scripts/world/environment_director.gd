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
##   group "local_light"   local_light.gd: only those whose light reaches the screen are on
##   any ShaderMaterial    with a "wind", "level", "ambient", "horizon" or "emissive" uniform
##
## The light itself, in layers (after PixelCore's albedo, normal, depth, emissive, light,
## final): the art is the albedo; this CanvasModulate is the ambient; a DirectionalLight2D
## child is the key light (sun, moon, sky), which models sprites that have a normal map;
## local_light.gd lamps and fires add pools of light; emissive.gdshader lets flames and glass
## shine through the dark; far Parallax2D layers fade by depth; the screen shader blooms only
## what is bright, caps the light and dithers it. Each area only sets its profile.
const AreaProfile := preload("res://scripts/world/area_profile.gd")
const Atmosphere := preload("res://scripts/world/atmosphere.gd")
## World minutes between two updates; too small a step to see.
const STEP := 0.2
const OVERCAST := Color(0.76, 0.77, 0.8)
const PALE := Color(0.74, 0.77, 0.8)
## Lamps above this much give real light, below it only a halo.
const LIGHT_FROM := 0.4
## Render quality, for weaker machines. Low: no screen shader, no key light, no halos or
## shafts, few lights. Medium: everything but the shadows lights cast. High: all of it.
enum Quality { LOW, MEDIUM, HIGH }
## At most this many local lights burn at once, the ones nearest the middle of the screen, by
## quality.
const BUDGETS := [5, 9, 14]
## Seconds between two looks at which lights the camera can see.
const BUDGET_EVERY := 0.25

## Dials for weaker machines and for visual tests: 0 off, 1 as authored.
var grade_scale: float = 1.0:
	set(value):
		grade_scale = value
		_dirty = true
var quality: Quality = Quality.HIGH:
	set(value):
		quality = value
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
var _key: DirectionalLight2D
## Parallax2D -> [its own modulate, its depth 0 near .. 1 far].
var _layers := {}
var _budget_wait := 0.0


## Pictures and frame sets already given their normal maps.
var _modelled := {}
## The wrapped sheets, shared so that one path is only ever claimed once.
static var _canvases := {}


func setup(time: Node, weather: Node2D, grade: ColorRect) -> void:
	_time = time
	_weather = weather
	_grade = grade
	_key = DirectionalLight2D.new()
	_key.name = "KeyLight"
	_key.enabled = false
	_key.blend_mode = Light2D.BLEND_MODE_ADD
	add_child(_key)


func enter(area: Area) -> void:
	_area = area
	_profile = area.profile as AreaProfile
	_weather.call("enter", _profile.weathers if _profile else ([] as Array[StringName]))
	# Under open sky the floor shines and splashes in rain.
	var open := _profile != null and not _profile.weathers.is_empty()
	_weather.call("lay", area, area.spawn_position(&"Start").y, area.bounds.end.x if open else 0.0)
	_materials = {&"wind": [], &"level": [], &"ambient": [], &"horizon": [], &"emissive": []}
	_layers = {}
	for layer: Parallax2D in area.find_children("*", "Parallax2D", true, false):
		_layers[layer] = [layer.modulate, clampf(1.0 - layer.scroll_scale.x, 0.0, 1.0)]
	_budget_wait = 0.0
	_model()
	_grass(area)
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


## Gives every picture in the game, places and people alike, the normal map drawn for it
## (<sheet>_n.png beside it), so the lights model it however it was built. Looked over again now
## and then, for people who arrive later and characters who change clothes.
func _model() -> void:
	var game := get_parent()
	for sprite: Sprite2D in game.find_children("*", "Sprite2D", true, false):
		var wrapped := _lit(sprite.texture)
		if wrapped != sprite.texture:
			sprite.texture = wrapped
		_ripple(sprite, sprite.texture)
	for sprite: AnimatedSprite2D in game.find_children("*", "AnimatedSprite2D", true, false):
		var frames := sprite.sprite_frames
		if frames == null:
			continue
		# The frames are changed in place, so scripts still know them by their path.
		if not _modelled.has(frames):
			_modelled[frames] = true
			for animation: StringName in frames.get_animation_names():
				for i in frames.get_frame_count(animation):
					var texture := frames.get_frame_texture(animation, i)
					var wrapped := _lit(texture)
					if wrapped != texture:
						frames.set_frame(animation, i, wrapped, frames.get_frame_duration(animation, i))
		if frames.has_animation(sprite.animation) and frames.get_frame_count(sprite.animation) > 0:
			_ripple(sprite, frames.get_frame_texture(sprite.animation, 0))


## The picture with its normal map attached, or the picture itself when none was drawn.
func _lit(texture: Texture2D) -> Texture2D:
	if texture == null or texture is CanvasTexture:
		return texture
	if _modelled.has(texture):
		return _modelled[texture]
	var slice := texture as AtlasTexture
	if slice:
		var sheet := _lit(slice.atlas)
		if sheet == slice.atlas:
			return texture
		var copy := slice.duplicate() as AtlasTexture
		copy.atlas = sheet
		_modelled[texture] = copy
		return copy
	var path := texture.resource_path
	var normal := path.get_basename() + "_n.png"
	if path.is_empty() or not ResourceLoader.exists(normal):
		return texture
	var both := _canvases.get(path) as CanvasTexture
	if both == null:
		both = CanvasTexture.new()
		both.diffuse_texture = texture
		both.normal_texture = load(normal) as Texture2D
		# Scripts know a picture by the end of its path; the front keeps this one its own.
		both.resource_path = "lit::" + path
		_canvases[path] = both
	_modelled[texture] = both
	return both


## Puddles painted as plain pictures get the rippling water shader.
func _ripple(sprite: Node2D, texture: Texture2D) -> void:
	if sprite.material != null or texture == null or not String(sprite.name).to_lower().begins_with("genangan"):
		return
	var size := texture.get_size()
	if sprite is Sprite2D:
		size = (sprite as Sprite2D).get_rect().size
	var corner: Vector2 = sprite.get("offset")
	if sprite.get("centered"):
		corner -= size / 2.0
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/environment/puddle_ripple.gdshader")
	material.set_shader_parameter(&"seed", fposmod(sprite.position.x * 0.013, 1.0))
	material.set_shader_parameter(&"area", Vector4(corner.x, corner.y, size.x, size.y))
	sprite.material = material


## Makes all grass react alike: scenes built before the shader knew about atlas slices are told
## which slice is theirs, and every area with grass gets something to bend it.
func _grass(area: Area) -> void:
	var found := false
	for sprite: Sprite2D in area.find_children("*", "Sprite2D", true, false):
		var material := sprite.material as ShaderMaterial
		if material == null or material.shader == null or not material.shader.resource_path.ends_with("grass_interact.gdshader"):
			continue
		found = true
		if sprite.region_enabled and sprite.texture and material.get_shader_parameter(&"cell") == null:
			var sheet := sprite.texture.get_size()
			var part := sprite.region_rect
			material.set_shader_parameter(&"cell", Vector4(part.position.x / sheet.x, part.position.y / sheet.y,
					part.end.x / sheet.x, part.end.y / sheet.y))
			material.set_shader_parameter(&"root_line", 1.0)
			material.set_shader_parameter(&"margin", 6.0)
	if found and area.find_child("GrassPusher", true, false) == null:
		var pusher := preload("res://scripts/world/grass_pusher.gd").new()
		pusher.name = "GrassPusher"
		area.add_child(pusher)


func _process(delta: float) -> void:
	if not is_instance_valid(_area):
		return
	_budget_wait -= delta
	if _budget_wait <= 0.0:
		_budget_wait = BUDGET_EVERY
		_budget()
		_model()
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
	get_tree().call_group(&"local_light", &"set_quality", int(quality))
	_set_key(light)
	_set_depth(light)
	for material: ShaderMaterial in _materials[&"emissive"]:
		material.set_shader_parameter(&"emissive", light.emissive if light else 1.0)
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
	grey.key_energy = light.key_energy * lerpf(1.0, 0.3, cover)
	return grey


## Reading the screen back is the dearest thing drawn, so it is skipped when it would show
## nothing.
func _set_grade(light: Atmosphere) -> void:
	_grade.visible = light != null and light.intensity * grade_scale > 0.0 and quality != Quality.LOW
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


## The key light falls from where the sun or moon is on the screen.
func _set_key(light: Atmosphere) -> void:
	var energy := (light.key_energy if light else 0.0) * light_scale
	_key.enabled = energy > 0.01 and quality != Quality.LOW
	if not _key.enabled:
		return
	_key.energy = energy
	_key.color = light.sunlight
	_key.height = light.key_height
	var travel := Vector2(0.5, 0.75) - light.sun
	_key.rotation = atan2(-travel.x, travel.y)


## Far layers take on the far tint by how little they scroll.
func _set_depth(light: Atmosphere) -> void:
	var tint := light.far_tint if light else Color(1, 1, 1, 0)
	for layer: Parallax2D in _layers:
		if is_instance_valid(layer):
			var own: Color = _layers[layer][0]
			layer.modulate = own * Color.WHITE.lerp(Color(tint, 1.0), tint.a * float(_layers[layer][1]))


## Lights whose pool cannot reach the screen are switched off; of the rest, the nearest
## BUDGET to the middle burn.
func _budget() -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var centre := camera.get_screen_center_position()
	var half := get_viewport().get_visible_rect().size / camera.zoom * 0.5
	var near: Array = []
	for node in get_tree().get_nodes_in_group(&"local_light"):
		var lamp := node as PointLight2D
		var reach: float = lamp.get("radius")
		var offset := (lamp.global_position - centre).abs() - half
		var visible := offset.x < reach and offset.y < reach
		if visible:
			near.append([lamp.global_position.distance_squared_to(centre), lamp])
		else:
			lamp.call(&"set_in_budget", false)
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for i in near.size():
		(near[i][1] as Node).call(&"set_in_budget", i < int(BUDGETS[quality]))
