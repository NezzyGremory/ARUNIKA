extends Node2D
## The landscape behind the menu, built as separate layers: clouds travel, mist lies between the
## ranges, god rays come down past the tree, and each layer drifts by its own depth.

const ART := "res://assets/ui/menu/exports/"
const BIRDS := preload("res://scripts/menu/menu_birds.gd")
const FLIES := preload("res://scripts/menu/menu_fireflies.gd")
const STARS := preload("res://scripts/menu/menu_stars.gd")
const SMOKE := preload("res://scripts/menu/menu_smoke.gd")
const MARGIN := 16.0

@export_range(0.0, 3.0) var wind := 1.0
@export var cloud_speed := 2.6

var _layers: Array = []
var _clouds: Sprite2D
var _time := 0.0
var _lean := 0.0


func _ready() -> void:
	_picture("Langit", "langit", 0.0)
	var stars := STARS.new()
	stars.name = "Bintang"
	add_child(stars)
	var sky := _picture("Awan", "awan", 1.0)
	_clouds = sky.get_child(0) as Sprite2D
	_clouds.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_clouds.region_enabled = true
	_clouds.region_rect = Rect2(0, 0, 458, 150)
	_picture("GunungJauh", "gunung_jauh", 2.0)
	var birds := BIRDS.new()
	birds.name = "Burung"
	add_child(birds)
	_mist("KabutJauh", 128.0, 58.0, 0.6, 0.035)
	_picture("GunungTengah", "gunung_tengah", 4.0)
	_mist("KabutTengah", 160.0, 52.0, 0.62, 0.055)
	_picture("HutanJauh", "hutan_jauh", 6.0)
	_mist("KabutDekat", 180.0, 48.0, 0.5, 0.075)
	_paddies(_picture("HutanDekat", "hutan_dekat", 8.0))
	_rays()
	var front := _picture("Depan", "depan", 11.0)
	_overlay(front, "Bayangan", "menu_shadow")
	_overlay(front, "CahayaBenda", "menu_lamplight")
	_swaying("Tajuk", "tajuk", 11.0, 105.0, 235.0, 2.2, 0.8, 0.0)
	_swaying("RumputBelakang", "rumput_belakang", 11.0, 3.0, 95.0, 2.4, 0.6, 0.6)
	var flies := FLIES.new()
	flies.name = "KunangRumput"
	flies.band = Vector2(150.0, 236.0)
	add_child(flies)
	_swaying("Rumput", "rumput", 15.0, 3.0, 100.0, 3.0, 0.7, 1.7)
	_grade()


func _process(delta: float) -> void:
	_time += delta
	var mouse := get_viewport().get_mouse_position().x / 426.0 - 0.5
	var target := sin(_time * 0.09) * 0.55 + clampf(mouse, -0.5, 0.5) * 0.7
	_lean = lerpf(_lean, target, 1.0 - exp(-3.0 * delta))
	for entry: Array in _layers:
		(entry[0] as Node2D).position.x = -MARGIN - _lean * float(entry[1])
	_clouds.region_rect.position.x = fmod(_time * cloud_speed, 512.0)


func _picture(node_name: String, file: String, depth: float) -> Node2D:
	var layer := Node2D.new()
	layer.name = node_name
	add_child(layer)
	var sprite := Sprite2D.new()
	sprite.texture = load(ART + file + ".png") as Texture2D
	sprite.centered = false
	layer.add_child(sprite)
	layer.position.x = -MARGIN
	_layers.append([layer, depth])
	return layer


func _swaying(node_name: String, file: String, depth: float, from: float, height: float, bend: float, flutter: float, phase: float) -> void:
	var sprite := _picture(node_name, file, depth).get_child(0) as Sprite2D
	# The shader measures height from the sprite's origin: put that on the ground.
	sprite.offset = Vector2(0, -240)
	sprite.position.y = 240.0
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/environment/foliage_wind.gdshader") as Shader
	var values := {"crown_from": from, "tree_height": height, "bend": bend, "flutter": flutter, "wind": wind, "phase": phase, "speed": 0.75}
	for key: String in values:
		material.set_shader_parameter(key, values[key])
	sprite.material = material


func _mist(node_name: String, top: float, height: float, strength: float, speed: float) -> void:
	var band := ColorRect.new()
	band.name = node_name
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.position = Vector2(-MARGIN, top)
	band.size = Vector2(458, height)
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/environment/menu_mist.gdshader") as Shader
	material.set_shader_parameter("size", band.size)
	material.set_shader_parameter("strength", strength)
	material.set_shader_parameter("speed", speed)
	band.material = material
	add_child(band)


## Glints on the flooded fields and smoke from the house, riding on their layer.
func _paddies(layer: Node2D) -> void:
	var water := Sprite2D.new()
	water.name = "KilauAir"
	water.texture = load(ART + "air.png") as Texture2D
	water.centered = false
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/environment/menu_water.gdshader") as Shader
	water.material = material
	layer.add_child(water)
	var smoke := SMOKE.new()
	smoke.name = "Asap"
	smoke.position = Vector2(416, 163)
	layer.add_child(smoke)


## Drawn over the cat and the leaves too, and under the menu's text.
func _grade() -> void:
	var over := CanvasLayer.new()
	over.name = "Grade"
	over.layer = 2
	add_child(over)
	var rect := ColorRect.new()
	rect.size = Vector2(426, 240)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/lighting/menu_grade.gdshader") as Shader
	rect.material = material
	over.add_child(rect)


## A shader laid over a layer, masked by that layer's own art.
func _overlay(layer: Node2D, node_name: String, shader: String) -> void:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = (layer.get_child(0) as Sprite2D).texture
	sprite.centered = false
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/lighting/%s.gdshader" % shader) as Shader
	sprite.material = material
	layer.add_child(sprite)


func _rays() -> void:
	var rays := ColorRect.new()
	rays.name = "SinarDewa"
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.size = Vector2(426, 240)
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/lighting/menu_rays.gdshader") as Shader
	rays.material = material
	add_child(rays)
