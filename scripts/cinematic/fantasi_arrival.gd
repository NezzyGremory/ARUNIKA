extends Node2D
## Raka comes through the tear, remembers Fillya, then explores.
## The scene uses only the story beats already requested for this first arrival.

const DONE := &"fantasi_tiba"
## Walking on past the far end of the forest comes out at the ruined castle.
const CASTLE := "res://scenes/areas/kastil/reruntuhan_kastil.tscn"
const WAY_OUT := 1478.0
const KNEEL := {
	"raka_frames": "res://assets/characters/raka/exports/raka_lutut_sheet.png",
	"raka_santai_frames": "res://assets/characters/raka/exports/raka_lutut_santai_sheet.png",
}

var _checked := false
var _world: Node
var _player: Player


func _process(_delta: float) -> void:
	if _checked:
		if _player and is_instance_valid(_player) and _player.position.x >= WAY_OUT \
				and _player.is_physics_processing() and not bool(_world.get("is_transitioning")):
			_world.call("change_area", CASTLE, &"Datang")
		return
	_world = get_tree().get_first_node_in_group(&"world")
	_player = get_tree().get_first_node_in_group(&"player") as Player
	if _world == null or _player == null or bool(_world.get("is_transitioning")):
		if _player and _world and not _world.call("has_flag", DONE):
			(_player.get_node("AnimatedSprite2D") as CanvasItem).visible = false
		return
	_checked = true
	if _world.call("has_flag", DONE):
		return
	_arrive()


func _arrive() -> void:
	_world.call("set_flag", DONE)
	_world.call("hold", true)
	var sprite := _player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var own := sprite.sprite_frames
	var outfit := own.resource_path.get_file().get_basename()
	var acting := own
	if KNEEL.has(outfit):
		acting = own.duplicate() as SpriteFrames
		_add_kneel(acting, load(KNEEL[outfit]) as Texture2D)
	sprite.visible = false
	await get_tree().create_timer(0.7).timeout
	var at := _player.position
	_burst(at + Vector2(0, -20), 60, Color(0.42, 0.26, 0.62, 0.7))
	_burst(at + Vector2(0, -24), 26, Color(0.95, 0.35, 0.55, 0.5), true)
	_shake(0.5, 2.5)
	await get_tree().create_timer(0.25).timeout
	sprite.sprite_frames = acting
	sprite.visible = true
	if acting.has_animation(&"lutut"):
		sprite.play(&"lutut")
	sprite.position.y -= 14.0
	var drop := create_tween()
	drop.tween_property(sprite, "position:y", sprite.position.y + 14.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await drop.finished
	_shake(0.25, 2.0)
	_burst(at + Vector2(0, -2), 24, Color(0.5, 0.46, 0.62, 0.5))
	await get_tree().create_timer(2.4).timeout
	if acting.has_animation(&"turun"):
		sprite.play_backwards(&"turun")
		await sprite.animation_finished
	sprite.sprite_frames = own
	sprite.play(&"idle")
	await _remember_fillya()
	_world.call("hold", false)


func _remember_fillya() -> void:
	var dialogue := Node.new()
	dialogue.name = "PikiranRaka"
	dialogue.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	add_child(dialogue)
	var thought := DialogueData.new()
	thought.lines = PackedStringArray([
		"raka_batin | | Aku... di mana?",
		"raka_batin | | Fillya... dia diculik.",
		"raka_batin | | Aku harus mencarinya.",
	])
	await dialogue.call("play", thought)
	dialogue.queue_free()


## Kneeling frames from the sheet build_lutut.lua draws: turun (going down) and lutut (down).
func _add_kneel(frames: SpriteFrames, sheet: Texture2D) -> void:
	var cell := Vector2i(48, 64)
	for animation: Array in [[&"turun", 0, 3, 9.0, false], [&"lutut", 3, 4, 2.6, true]]:
		frames.add_animation(animation[0])
		frames.set_animation_speed(animation[0], animation[3])
		frames.set_animation_loop(animation[0], animation[4])
		for i in animation[2]:
			var cut := AtlasTexture.new()
			cut.atlas = sheet
			cut.region = Rect2(Vector2i((int(animation[1]) + i) * cell.x, 0), cell)
			frames.add_frame(animation[0], cut)


func _burst(at: Vector2, amount: int, colour: Color, glow: bool = false) -> void:
	var puff := CPUParticles2D.new()
	puff.texture = _puff()
	puff.position = at
	puff.z_index = 3
	puff.one_shot = true
	puff.explosiveness = 0.9
	puff.amount = amount
	puff.lifetime = 1.6
	puff.local_coords = false
	puff.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	puff.emission_rect_extents = Vector2(10, 14)
	puff.spread = 180.0
	puff.gravity = Vector2(0, -8)
	puff.initial_velocity_min = 12.0
	puff.initial_velocity_max = 42.0
	puff.scale_amount_min = 0.3
	puff.scale_amount_max = 0.9
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	fade.colors = PackedColorArray([Color(colour, 0.0), colour, Color(colour, 0.0)])
	puff.color_ramp = fade
	if glow:
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		puff.material = add
	add_child(puff)
	puff.emitting = true
	get_tree().create_timer(2.2).timeout.connect(puff.queue_free)


func _puff() -> Texture2D:
	var soft := GradientTexture2D.new()
	soft.gradient = Gradient.new()
	soft.gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	soft.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	soft.width = 32
	soft.height = 32
	return soft


func _shake(seconds: float, strength: float) -> void:
	var camera := _player.get_node("Camera2D") as Camera2D
	var shake := create_tween()
	var steps := int(seconds / 0.04)
	for i in steps:
		var fall := 1.0 - float(i) / steps
		shake.tween_property(camera, "offset", Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * fall, 0.04)
	shake.tween_property(camera, "offset", Vector2.ZERO, 0.04)
