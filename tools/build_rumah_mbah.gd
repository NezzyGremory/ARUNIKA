extends "res://tools/area_builder.gd"
## Builds the inside of Mbah Surya's house. Its story is scripts/cinematic/mbah_story.gd.
##   godot --headless --path . --script res://tools/build_rumah_mbah.gd -- [--force]
## Art: assets/environments/mbah_surya (drawn by the .lua files in its source folder).

const DIR := "res://scenes/areas/gunung/"
const ART := "res://assets/environments/mbah_surya/exports/"
const POSES: Array[StringName] = [&"idle", &"teh", &"buku", &"sembah", &"tongkat", &"berdiri", &"bicara", &"pikir", &"beri"]
const MBAH_X := 258.0


func _init() -> void:
	scenes = DIR
	if ResourceLoader.exists(DIR + "rumah_mbah.tscn") and not "--force" in OS.get_cmdline_user_args():
		print("The house already exists; pass --force to rebuild it.")
		quit(1)
		return
	var ok := _save(_house(), "rumah_mbah")
	print("RUMAH_MBAH=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _house() -> Node:
	var root := _node(Area.new(), "RumahMbah") as Area
	# A small room: the camera comes in, and sees rows 46 to 226 of it.
	root.bounds = Rect2(0, 46, 426, 180)
	root.camera_zoom = 4.0 / 3.0
	root.profile = load("res://resources/areas/raka_house.tres")

	var back := _node(Node2D.new(), "Background", root) as Node2D
	back.z_index = -10
	_box(back, "Gelap", Rect2(-40, -40, 520, 320), Color("17100d"))
	var room := _node(Sprite2D.new(), "Ruang", back) as Sprite2D
	room.texture = load(ART + "dalam.png")
	room.centered = false

	var curtains := _node(Sprite2D.new(), "Tirai", back) as Sprite2D
	curtains.texture = load(ART + "tirai.png")
	curtains.centered = false
	curtains.position = Vector2(182, 92)
	curtains.material = _cloth(curtains, false)

	_solid_ground(root, 426.0)
	var lights := _node(Node2D.new(), "Lights", root)
	_lamp(lights, "Gantung", Vector2(209, 92), 90, 0.75)
	_lamp(lights, "Pintu", Vector2(398, 150), 55, 0.45)
	var air := _node(Node2D.new(), "Effects", root) as Node2D
	air.z_index = 5
	var sun := _rect(air, "Sinar", Rect2(195, 94, 190, 124), "lighting/window_rays")
	var glass := sun.material as ShaderMaterial
	glass.set_shader_parameter("window", Vector4(203, 99, 235, 133))
	glass.set_shader_parameter("glazing", Vector2(219, 116))
	glass.set_shader_parameter("floor_y", 172.0)
	(sun.material as ShaderMaterial).set_shader_parameter("origin", sun.position)
	for spec: Array in [["CahayaLampu", Rect2(134, 30, 150, 130), Color(1.0, 0.72, 0.4), 0.24, 0.12, 3.0],
			["CahayaTungku", Rect2(27, 152, 96, 80), Color(1.0, 0.48, 0.14), 0.42, 0.45, 7.0]]:
		var halo := _rect(air, spec[0], spec[1], "lighting/flame_glow").material as ShaderMaterial
		halo.set_shader_parameter("tint", spec[2])
		halo.set_shader_parameter("strength", spec[3])
		halo.set_shader_parameter("flicker", spec[4])
		halo.set_shader_parameter("speed", spec[5])
	_rect(air, "Uap", Rect2(84, 130, 26, 42), "environment/steam")
	_dust(air)

	var near := _node(Sprite2D.new(), "Depan", root) as Sprite2D
	near.texture = load(ART + "depan.png")
	near.centered = false
	near.z_index = 6
	near.material = _cloth(near, false)

	var mbah := _node(Node2D.new(), "Mbah", root) as Node2D
	mbah.position = Vector2(MBAH_X, FLOOR)
	mbah.z_index = -1
	_shadow(mbah)
	var sprite := _node(AnimatedSprite2D.new(), "Sprite", mbah) as AnimatedSprite2D
	sprite.position = Vector2(0, -32)
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for i in POSES.size():
		frames.add_animation(POSES[i])
		frames.set_animation_speed(POSES[i], 2.0)
		# Four frames a pose: still, breathing in, still, a blink (held short).
		for f in 4:
			var cell := AtlasTexture.new()
			cell.atlas = load(ART + "mbah.png")
			cell.region = Rect2((i * 4 + f) * 48, 0, 48, 64)
			frames.add_frame(POSES[i], cell, 0.3 if f == 3 else 1.0)
	sprite.sprite_frames = frames
	sprite.animation = &"idle"
	sprite.autoplay = "idle"

	var doors := _node(Node.new(), "Interactables", root)
	_door(doors, "Keluar", 398.0, "Keluar ke halaman", "res://scenes/areas/gunung/jalur_gunung.tscn", &"FromHouse")
	var story := _node(Node2D.new(), "Cerita", root) as Node2D
	story.set_script(load("res://scripts/cinematic/mbah_story.gd"))
	var dialogue := _node(Node.new(), "Dialogue", story)
	dialogue.set_script(load("res://scripts/dialogue/dialogue_player.gd"))
	_spawns(root, {"Start": 390.0})
	return root
