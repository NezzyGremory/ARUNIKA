extends SceneTree
## Turns the Aseprite sheet and its JSON into the SpriteFrames resource the player uses.
## Animation names and timing come from the Aseprite tags and frame durations.

const SHEET := "res://assets/characters/raka/exports/raka_sheet.png"
const DATA := "res://assets/characters/raka/exports/raka_sheet.json"
const OUT := "res://resources/characters/raka_frames.tres"
# The id player.tscn refers to; saving from a script would otherwise drop it.
const OUT_UID := "uid://ds0q1napfkajh"
const PLAY_ONCE: Array[String] = ["jump", "interact", "fidget"]


func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	var sheet := load(SHEET) as Texture2D
	var cells: Array = data["frames"]
	var sprite_frames := SpriteFrames.new()
	sprite_frames.remove_animation(&"default")
	for tag: Dictionary in data["meta"]["frameTags"]:
		var animation: String = tag["name"]
		var base_ms: float = cells[int(tag["from"])]["duration"]
		sprite_frames.add_animation(animation)
		sprite_frames.set_animation_speed(animation, 1000.0 / base_ms)
		sprite_frames.set_animation_loop(animation, animation not in PLAY_ONCE)
		for i in range(int(tag["from"]), int(tag["to"]) + 1):
			var rect: Dictionary = cells[i]["frame"]
			var texture := AtlasTexture.new()
			texture.atlas = sheet
			texture.region = Rect2(rect["x"], rect["y"], rect["w"], rect["h"])
			sprite_frames.add_frame(animation, texture, float(cells[i]["duration"]) / base_ms)
	var error := ResourceSaver.save(sprite_frames, OUT)
	if error == OK:
		error = ResourceSaver.set_uid(OUT, ResourceUID.text_to_id(OUT_UID))
	print("SPRITE_FRAMES=", error_string(error))
	quit(0 if error == OK else 1)
