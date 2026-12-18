extends RefCounted
## Sound and display choices, kept in user://settings.cfg: the same file the in-game Esc menu
## uses. All static; load_settings() reads them, set_value() applies and saves one.

const BUSES := {&"master": &"Master", &"music": &"Music", &"sfx": &"SFX"}
const RESOLUTIONS: Array[String] = ["852x480", "1278x720", "1704x960", "2130x1200"]

static var path := "user://settings.cfg"
static var values: Dictionary = {}


static func load_settings() -> void:
	var file := ConfigFile.new()
	file.load(path)
	values = {}
	for key: StringName in BUSES:
		values[key] = clampf(file.get_value("audio", BUSES[key], 1.0), 0.0, 1.0)
	var mode: int = ProjectSettings.get_setting("display/window/size/mode")
	values[&"fullscreen"] = bool(file.get_value("video", "fullscreen", mode >= 3))
	values[&"vsync"] = bool(file.get_value("video", "vsync", true))
	values[&"resolution"] = str(file.get_value("video", "resolution", RESOLUTIONS[1]))
	values[&"hide_ui"] = bool(file.get_value("ui", "hide", false))


static func get_value(key: StringName) -> Variant:
	if values.is_empty():
		load_settings()
	return values[key]


static func set_value(key: StringName, value: Variant) -> void:
	if values.is_empty():
		load_settings()
	values[key] = snappedf(clampf(value, 0.0, 1.0), 0.1) if BUSES.has(key) else value
	apply()
	var file := ConfigFile.new()
	file.load(path)
	for bus: StringName in BUSES:
		file.set_value("audio", BUSES[bus], values[bus])
	for video: StringName in [&"fullscreen", &"vsync", &"resolution"]:
		file.set_value("video", video, values[video])
	file.set_value("ui", "hide", values[&"hide_ui"])
	file.save(path)


static func apply() -> void:
	for key: StringName in BUSES:
		var bus: StringName = BUSES[key]
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
		var index := AudioServer.get_bus_index(bus)
		var level: float = values[key]
		AudioServer.set_bus_mute(index, level <= 0.0)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(level, 0.01)))
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if values[&"vsync"] else DisplayServer.VSYNC_DISABLED)
	var full: bool = values[&"fullscreen"]
	var is_full := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	if full != is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
	if not full:
		var parts: PackedStringArray = str(values[&"resolution"]).split("x")
		var size := Vector2i(int(parts[0]), int(parts[1]))
		if DisplayServer.window_get_size() != size:
			DisplayServer.window_set_size(size)
			var screen := DisplayServer.window_get_current_screen()
			DisplayServer.window_set_position(DisplayServer.screen_get_position(screen) + (DisplayServer.screen_get_size(screen) - size) / 2)
