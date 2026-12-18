extends Area
## The ruined castle courtyard, built from assets/environments/dark_castle_ruins. The story in
## it is scripts/cinematic/castle_encounter.gd, which reaches the fires, lights and banners
## through the lists below.

const AreaProfile := preload("res://scripts/world/area_profile.gd")
const Atmosphere := preload("res://scripts/world/atmosphere.gd")
const DIR := "res://assets/environments/dark_castle_ruins/"
const FLOOR := 216.0
const WIDTH := 960.0
## Floor tiles along the walkable row; the rare ones keep the plain stones from repeating.
const PAVING: Array[int] = [0, 1, 2, 0, 1, 4, 0, 2, 1, 5, 0, 1, 2, 6, 0, 1, 0, 4, 2, 1]

## What the encounter stirs up. `veil` darkens everything behind the courtyard's props.
var flames: Array[AnimatedSprite2D] = []
var embers: Array[AnimatedSprite2D] = []
var lights: Array[PointLight2D] = []
var banners: Array[Sprite2D] = []
var veil: ColorRect
## The front of the birdcage; whoever is inside goes just before it.
var cage_front: Sprite2D


func _ready() -> void:
	_mood()
	var sky := _layer("background/sky_blood_moon", 0.0, 0.0, 0)
	sky.material = _emissive(0.55, 0.12)
	var far := _layer("background/skyline_far", 0.12, 40.0, 512)
	far.material = _haze(Color(0.42, 0.06, 0.1), 0.3)
	var keep := _parallax(0.2, 0)
	_sprite(keep, "architecture/keep_cathedral", 250, 214)
	_sprite(keep, "architecture/keep_cathedral_emission", 250, 214).material = _emissive(0.55, 0.0)
	_sprite(keep, "architecture/tower_spire", 40, 220)
	_layer("background/walls_mid", 0.4, 62.0, 512)
	_effect("light_rays_red", Vector2(330, 0)).centered = false

	veil = ColorRect.new()
	veil.name = "Tirai"
	veil.position = Vector2(-200, -40)
	veil.size = Vector2(WIDTH + 400, 320)
	veil.color = Color(0.05, 0.0, 0.03, 0.0)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	_sprite(self, "decorations/tree_dead_b", 30, FLOOR + 8).material = _wind_in_crown()
	_sprite(self, "architecture/arcade_ruin", 150, FLOOR + 2)
	_banner("decorations/banner_a_hung", 86, 44)
	_banner("decorations/banner_c_hung", 200, 44)
	_ground("architecture/column_broken", 318)
	_ground("architecture/gate_portcullis", 850)
	_ground("architecture/stairs_rail", 920)
	_ground("architecture/column_intact", 400)

	_sprite(self, "birdcage/plinth_steps", 590, FLOOR)
	_sprite(self, "birdcage/gantry_chains", 590, FLOOR + 2)
	_effect("glow_red_pulse", Vector2(590, 130))
	_sprite(self, "birdcage/birdcage_back", 590, FLOOR - 22).name = "SangkarBelakang"
	cage_front = _sprite(self, "birdcage/birdcage_front", 590, FLOOR - 22)
	cage_front.name = "SangkarDepan"
	for x: float in [462.0, 718.0]:
		var pillar := _ground("fire_props/brazier_pillar", x)
		# The flame sheet is 112 x 106 with its foot near the bottom middle.
		_flame("fire_flame_open", Vector2(x, pillar.position.y - 31))
		_fire_light(Vector2(x, pillar.position.y + 8), 150.0, 1.25)
		_effect("smoke_rising", Vector2(x, pillar.position.y - 75))
		embers.append(_effect("embers_rising", Vector2(x, pillar.position.y - 45)))
	var stand := _ground("fire_props/torch_stand", 262)
	# The small flame's foot is 37 pixels under the middle of its frame.
	_flame("fire_flame_small", Vector2(272, stand.position.y - 31))
	_fire_light(Vector2(262, stand.position.y - 4), 100.0, 1.0)
	_fire_light(Vector2(590, 150), 110.0, 0.55)
	_ground("decorations/tree_dead_a", 790).material = _wind_in_crown()
	_effect("motes_supernatural", Vector2(590, 80))

	_paving()
	_ground("courtyard/rubble_pile", 190)
	_ground("courtyard/stone_blocks", 370)
	_ground("courtyard/rubble_gravel", 690)
	for spot: Array in [["a", 60.0], ["b", 500.0], ["a", 880.0], ["b", 140.0], ["a", 650.0]]:
		_grass("courtyard/grass_dead_" + spot[0], spot[1])
	_fog()
	for i in 8:
		for j in 2:
			_effect("ash_falling", Vector2(64 + i * 128, 40 + j * 128))
	_solid(Rect2(0, FLOOR, WIDTH, 40))
	_solid(Rect2(-16, 0, 16, 240))
	_solid(Rect2(WIDTH, 0, 16, 240))


## Night lit by fire: a dark red-violet ambient, deeper shade and a closing vignette.
func _mood() -> void:
	var light := Atmosphere.new()
	light.ambient = Color(0.62, 0.42, 0.5)
	light.lamps = 1.0
	light.shade_tint = Color(0.92, 0.8, 0.96)
	light.light_tint = Color(1.1, 0.94, 0.88)
	light.saturation = 1.08
	light.contrast = 0.25
	light.filmic = 0.2
	light.bloom = 0.35
	light.bloom_threshold = 0.6
	light.vignette = 0.5
	light.dither = 0.5
	light.emissive = 1.0
	var world := get_tree().get_first_node_in_group(&"world")
	if world and world.call("has_flag", &"murkala_tamat"):
		light.ambient = Color(0.92, 0.9, 0.98)
		light.vignette = 0.15
		light.saturation = 0.9
	var look := AreaProfile.new()
	look.night = light
	look.wind = 1.3
	look.dust = 0.0
	profile = look


func _shader(path: String, parameters: Dictionary) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load(path)
	for key: String in parameters:
		material.set_shader_parameter(key, parameters[key])
	return material


func _emissive(gain: float, from_luma: float) -> ShaderMaterial:
	return _shader("res://shaders/lighting/emissive.gdshader", {"gain": gain, "from_luma": from_luma})


func _haze(colour: Color, amount: float) -> ShaderMaterial:
	return _shader("res://shaders/environment/background_haze.gdshader",
			{"haze": colour, "amount": amount})


func _wind_in_crown() -> ShaderMaterial:
	return _shader("res://shaders/environment/foliage_wind.gdshader",
			{"crown_from": 40.0, "tree_height": 140.0, "bend": 3.0, "flutter": 1.0})


func _banner(art: String, x: float, y: float) -> void:
	var banner := Sprite2D.new()
	banner.set_script(load(DIR + "preview/banner.gd"))
	banner.texture = load(DIR + art + ".png")
	banner.centered = false
	banner.position = Vector2(x, y)
	banner.material = _shader(DIR + "preview/banner_cloth.gdshader", {"size": banner.texture.get_size()})
	add_child(banner)
	banners.append(banner)


## Sets a prop down so that its feet, not only its lowest corner, reach the floor. The art is
## drawn a little from above, so the lowest point is a front corner; what hangs under the floor
## line is covered by the paving.
func _ground(art: String, x: float) -> Sprite2D:
	var sprite := _sprite(self, art, x, FLOOR)
	var image := sprite.texture.get_image()
	var feet: Array[int] = []
	for column in image.get_width():
		for row in range(image.get_height() - 1, int(image.get_height() * 0.6), -1):
			if image.get_pixel(column, row).a > 0.5:
				feet.append(row)
				break
	feet.sort()
	sprite.position.y = FLOOR - feet[feet.size() / 5] - 1
	return sprite


## Dead grass on the project's grass shader; the environment director adds the pusher that
## bends it when Raka walks through.
func _grass(art: String, x: float) -> void:
	var grass := Sprite2D.new()
	grass.texture = load(DIR + art + ".png")
	grass.position = Vector2(x, FLOOR - grass.texture.get_height() / 2 + 3)
	grass.material = _shader("res://shaders/environment/grass_interact.gdshader",
			{"root_line": 1.0, "margin": 6.0, "vertical_range": 40.0, "push_range": 30.0})
	add_child(grass)


func _fog() -> void:
	var fog := ColorRect.new()
	fog.position = Vector2(0, FLOOR - 38)
	fog.size = Vector2(WIDTH, 40)
	fog.material = _shader("res://shaders/environment/ground_fog.gdshader", {"size": fog.size,
			"colour": Color(0.55, 0.14, 0.16, 0.6), "warm": Color(1.0, 0.4, 0.2), "density": 0.6})
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fog)


## The flames keep their own colour in the dark.
func _flame(effect: String, at: Vector2) -> void:
	var flame := _effect(effect, at)
	flame.material = _emissive(1.0, 0.35)
	flames.append(flame)


func _fire_light(at: Vector2, radius: float, strength: float) -> void:
	# Made here rather than from local_light.tscn: swapping that scene's placeholder texture
	# as it enters the tree makes the renderer print an error.
	var light := PointLight2D.new()
	light.set_script(load("res://scripts/world/local_light.gd"))
	light.position = at
	light.color = Color(1.0, 0.3, 0.16)
	light.set("radius", radius)
	light.set("strength", strength)
	light.set("kind", 1)
	light.set("glow", 0.22)
	add_child(light)
	lights.append(light)


func _parallax(scroll: float, repeat: int) -> Parallax2D:
	var layer := Parallax2D.new()
	layer.scroll_scale = Vector2(scroll, 1.0)
	if repeat > 0:
		layer.repeat_size = Vector2(repeat, 0)
		layer.repeat_times = 3
	add_child(layer)
	return layer


func _layer(art: String, scroll: float, y: float, repeat: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(DIR + art + ".png")
	sprite.centered = false
	sprite.position = Vector2(0, y)
	_parallax(scroll, repeat).add_child(sprite)
	return sprite


## Stands a picture with the middle of its bottom edge on (x, base).
func _sprite(parent: Node, art: String, x: float, base: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(DIR + art + ".png")
	sprite.centered = false
	sprite.position = Vector2(x - sprite.texture.get_width() / 2, base - sprite.texture.get_height())
	parent.add_child(sprite)
	return sprite


func _effect(effect: String, at: Vector2) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = load(DIR + "exports/" + effect + ".tres")
	sprite.position = at.round()
	add_child(sprite)
	sprite.play(&"default")
	sprite.frame = randi() % sprite.sprite_frames.get_frame_count(&"default")
	return sprite


func _paving() -> void:
	var tiles: Texture2D = load(DIR + "courtyard/floor_tiles_16.png")
	for column in int(WIDTH / 16):
		for row in 2:
			var index := PAVING[column % PAVING.size()] if row == 0 else 8 + (column * 3 + column / 4) % 4
			var tile := Sprite2D.new()
			tile.texture = tiles
			tile.region_enabled = true
			tile.region_rect = Rect2(index % 8 * 16, index / 8 * 16, 16, 16)
			tile.centered = false
			tile.position = Vector2(column * 16, FLOOR + row * 16)
			# Over the sunk feet of the props; Raka stands on top of this line.
			tile.z_index = 1
			add_child(tile)


func _solid(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	body.position = rect.get_center()
	body.add_child(shape)
	add_child(body)
