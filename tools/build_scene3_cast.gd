extends "res://tools/area_builder.gd"
## Turns the sheets of Fillya, the five young men and the school children into SpriteFrames, and packs Fillya as a
## scene any area can use. Timing comes from the Aseprite tags and durations.
##   godot --headless --path . --script res://tools/build_scene3_cast.gd

const PEOPLE := "res://resources/characters/"
const FILLYA := "res://assets/characters/fillya/exports/fillya"
const GANG := "res://assets/characters/gang/exports/gang"
const PUPILS := "res://assets/characters/anak_sd/exports/anak_sd"
const CHILDREN: Array[String] = ["bima", "dika", "joko", "udin", "sari", "mega", "laras", "wulan", "adik",
	"adikrumah", "adikpagi", "bocah"]
const WHO: Array[String] = ["ketua", "tudung", "selempang", "kalung", "abu"]
## Played once and held on the last frame.
const PLAY_ONCE: Array[String] = ["react", "glasses", "point",
	"kaget", "sadar", "nekat", "senggol", "gapai", "raih"]
## Raka's acting, on top of everything he does in the game.
const RAKA := "res://assets/characters/raka/exports/raka_adegan_sheet"
## The same acting in his house clothes, on top of everything he does in them.
const RAKA_HOME := "res://assets/characters/raka/exports/raka_adegan_santai_sheet"


func _init() -> void:
	var ok := _frames(FILLYA, "", "fillya_frames") == OK
	for who in WHO:
		ok = ok and _frames(GANG, who + "_", "gang_%s_frames" % who) == OK
	for child in CHILDREN:
		ok = ok and _frames(PUPILS, child + "_", "anak_%s_frames" % child) == OK
	ok = ok and _frames(RAKA, "", "raka_adegan_frames", load(PEOPLE + "raka_frames.tres")) == OK
	ok = ok and _frames(RAKA_HOME, "", "raka_adegan_santai_frames", load(PEOPLE + "raka_santai_frames.tres")) == OK
	scenes = "res://scenes/characters/npcs/fillya/"
	ok = ok and _save(_fillya(), "fillya")
	print("CAST=", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func _frames(path: String, prefix: String, out: String, base: SpriteFrames = null) -> Error:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path + ".json"))
	var sheet := load(path + ".png") as Texture2D
	var cells: Array = data["frames"]
	var frames := SpriteFrames.new() if base == null else base.duplicate(true) as SpriteFrames
	if base == null:
		frames.remove_animation(&"default")
	for tag: Dictionary in data["meta"]["frameTags"]:
		var animation := String(tag["name"])
		if not animation.begins_with(prefix):
			continue
		animation = animation.trim_prefix(prefix)
		frames.add_animation(animation)
		frames.set_animation_speed(animation, 1000.0 / float(cells[int(tag["from"])]["duration"]))
		frames.set_animation_loop(animation, animation not in PLAY_ONCE)
		for i in range(int(tag["from"]), int(tag["to"]) + 1):
			var cell: Dictionary = cells[i]["frame"]
			var texture := AtlasTexture.new()
			texture.atlas = sheet
			texture.region = Rect2(cell["x"], cell["y"], cell["w"], cell["h"])
			frames.add_frame(animation, texture)
	return ResourceSaver.save(frames, PEOPLE + out + ".tres")


func _fillya() -> Node:
	var root := Node2D.new()
	var fillya := _person(root, "Fillya", load(PEOPLE + "fillya_frames.tres"), 0.0, "res://scripts/characters/fillya.gd",
			["Fillya", ["Bentar, es tehku belum habis.", "Raka: Katanya ada kelas pagi?", "Hehe. Masih keburu, kok. Tungguin, ya!"],
			["Kampusku nggak jauh dari sini. Kamu pasti suka."]])
	fillya.position = Vector2.ZERO
	(fillya.get_node("Talk") as Interactable).enabled = false
	_steps(fillya)
	root.remove_child(fillya)
	root.free()
	return fillya
