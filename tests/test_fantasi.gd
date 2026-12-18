extends SceneTree
## The forest beyond the tear: the area loads, its path is soil and not paving, and the grass
## Raka walks through bends the way he goes and settles again once he has passed.
## Run through tests/run_tests.ps1.

const GAME := "res://scenes/world/game.tscn"
const FOREST := "res://scenes/areas/fantasi/hutan_fantasi.tscn"
const GRASS := "res://shaders/environment/grass_interact.gdshader"
const WATERFALL := "res://shaders/environment/waterfall_interact.gdshader"

var _passed := 0
var _failed := 0
var _game: Node


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  ok   ", label)
	else:
		_failed += 1
		print("  FAIL ", label)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _grass(area: Node) -> Array[Sprite2D]:
	var found: Array[Sprite2D] = []
	for sprite: Sprite2D in area.find_children("*", "Sprite2D", true, false):
		var material := sprite.material as ShaderMaterial
		if material and material.shader and material.shader.resource_path == GRASS:
			found.append(sprite)
	return found


## The bend of the grass nearest x, and the largest bend of any grass.
func _bend_at(grass: Array[Sprite2D], x: float) -> float:
	var best: Sprite2D = null
	for sprite in grass:
		if best == null or absf(sprite.global_position.x - x) < absf(best.global_position.x - x):
			best = sprite
	return _push(best)


func _push(sprite: Sprite2D) -> float:
	var value: Variant = (sprite.material as ShaderMaterial).get_shader_parameter(&"push")
	return 0.0 if value == null else float(value)


func _largest(grass: Array[Sprite2D]) -> float:
	var most := 0.0
	for sprite in grass:
		most = maxf(most, absf(_push(sprite)))
	return most


func _run() -> void:
	var game := (load(GAME) as PackedScene).instantiate()
	_game = game
	game.set("play_intro", false)
	root.add_child(game)
	await _frames(5)
	game.call("set_flag", &"fantasi_tiba")
	await game.call("change_area", FOREST, &"Datang")
	await _frames(30)
	var area := game.get("area") as Node
	_check(area != null and area.scene_file_path == FOREST, "the forest loads")
	if area == null:
		_finish()
		return
	var grass := _grass(area)
	_check(grass.size() >= 120, "the path is lined with plenty of grass (%d clumps)" % grass.size())
	var kinds := {}
	for sprite in grass:
		kinds["%s:%s" % [sprite.texture.resource_path, sprite.region_rect]] = true
	_check(kinds.size() >= 8, "the grass comes in many shapes (%d)" % kinds.size())
	_check(area.find_children("RumputDepan", "Node2D", true, false).size() == 1, "short grass stands in front of Raka")
	_check(area.find_child("GrassPusher", true, false) != null, "something bends the grass")
	_check(area.find_children("Jamur*", "Sprite2D", true, false).size() >= 3, "mushrooms grow in the damp")
	var waterfall := area.get_node_or_null("AirTerjun/Air") as AnimatedSprite2D
	_check(waterfall != null and waterfall.material is ShaderMaterial
		and (waterfall.material as ShaderMaterial).shader.resource_path == WATERFALL,
		"the waterfall uses its springy pixel response shader")
	var flies := area.get_node_or_null("KunangKunang") as CPUParticles2D
	_check(flies != null and flies.color_ramp != null and flies.amount >= 40,
		"fireflies drift and pulse across the forest")
	var leaves := area.get_node_or_null("Angin/Daun") as CPUParticles2D
	var leaf_frame := leaves.texture as AtlasTexture if leaves else null
	_check(leaf_frame != null and leaf_frame.atlas.resource_path.ends_with("/ambience/leaf.png")
		and leaves.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
		"falling leaves use the existing crisp pixel leaf")
	var ground := area.find_child("Ground", true, false)
	_check(ground is StaticBody2D, "the ground still holds")
	var ledges := area.find_children("Tepi*", "Sprite2D", true, false)
	_check(ledges.size() >= 2, "the textured soil repeats across the whole ledge (%d strips)" % ledges.size())
	if not ledges.is_empty():
		_check(is_equal_approx((ledges[0] as Sprite2D).position.y, 171.0), "the soil surface lines up with the walking floor")
	_check(area.get_node_or_null("OborDiTanah") == null, "no torch waits at the arrival point")
	var fog := area.get_node_or_null("KabutJauh") as ColorRect
	_check(fog != null and fog.material is ShaderMaterial
		and (fog.material as ShaderMaterial).shader.resource_path == "res://shaders/weather/volumetric_fog.gdshader",
		"distant fog uses the existing volumetric shader")
	var crows := area.get_node_or_null("Gagak")
	var crow_frames: Array = crows.get("bird_frames") if crows else []
	_check(crows != null and crow_frames.size() == 4, "the forest reuses the mountain crows")

	var player := get_first_node_in_group(&"player") as CharacterBody2D
	player.global_position.x = 560.0
	await _frames(90)
	_check(crows.get_child_count() >= 2, "a small animated crow flock passes overhead")
	if crows.get_child_count() > 0:
		var bird := crows.get_child(0) as Sprite2D
		var voice := crows.call("_call_bird", bird) as AudioStreamPlayer2D
		_check(voice != null and voice.get_parent() == bird and voice.bus == &"SFX"
			and voice.stream.resource_path.ends_with("/fantasi/gagak.wav"),
			"the forest crow call follows its bird on the SFX bus")
		if voice:
			voice.stop()
			voice.queue_free()
	var still := _largest(grass)
	Input.action_press(&"move_right")
	await _frames(40)
	var x := player.global_position.x
	_check(x > 580.0, "Raka walks through the grass")
	_check(_bend_at(grass, x) > 0.8, "the grass at his feet bends the way he walks (%.2f)" % _bend_at(grass, x))
	_check(_bend_at(grass, x - 12.0) > 0.3, "and the grass just behind him too (%.2f)" % _bend_at(grass, x - 12.0))
	_check(absf(_bend_at(grass, x + 120.0)) < 0.05, "grass far ahead is left to the wind")
	Input.action_release(&"move_right")
	await _frames(20)
	player.global_position.x = 1450.0
	await _frames(20)
	var swinging := _bend_at(grass, x)
	await _frames(150)
	_check(absf(_bend_at(grass, x)) < 0.15, "it springs back once he has gone (%.2f, then %.2f)" % [swinging, _bend_at(grass, x)])
	_check(still <= 1.0, "standing still in it presses it a pixel at most (%.2f)" % still)
	Input.action_press(&"move_left")
	await _frames(40)
	Input.action_release(&"move_left")
	_check(_bend_at(grass, player.global_position.x + 4.0) < -0.5, "walking back bends it the other way")
	player.global_position = Vector2(1098.0, 192.0)
	await _frames(2)
	for i in 12:
		player.global_position.x += 1.0
		await _frames(1)
	var fall_push := float((waterfall.material as ShaderMaterial).get_shader_parameter(&"push"))
	_check(fall_push > 0.05, "the waterfall moves smoothly as Raka passes (%.2f px)" % fall_push)
	game.call("clear_flag", &"fantasi_tiba")
	await game.call("change_area", FOREST, &"Datang")
	await _frames(8)
	for frame in 1000:
		Input.action_press(&"dialogue_advance")
		await process_frame
		Input.action_release(&"dialogue_advance")
		await process_frame
		if game.call("has_flag", &"fantasi_tiba") and player.is_physics_processing():
			break
	var visuals := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_check(game.call("has_flag", &"fantasi_tiba") and player.is_physics_processing()
		and visuals.animation == &"idle", "Raka remembers Fillya and can explore")
	_check(player.get_node_or_null("CahayaObor") == null, "Raka carries no torch light")
	_finish()


func _finish() -> void:
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	if is_instance_valid(_game):
		_game.queue_free()
	await process_frame
	quit(1 if _failed > 0 else 0)
