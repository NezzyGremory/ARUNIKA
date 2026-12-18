extends SceneTree
## Films one trailer shot from the real game with Godot's movie maker:
##   godot --path . --resolution 1920x1080 --fixed-fps 60 --write-movie out.avi --script res://trailer/capture.gd -- <shot>
## Prints "START <frame>" where the usable take begins. Nothing in the game is changed.

const AREAS := "res://scenes/areas/"
const FPS := 60
const SCREEN := Vector2(426, 240)
const METRIKS := "res://assets/ui/logos/metriks_studio.png"
const NEZZY := "res://assets/ui/logos/nezzy.png"

## cam = [x0, x1, zoom0, zoom1, y]; "follow" adds Raka's x to x0..x1.
const SHOTS := {
	"sawah": {"area": "jalan_sawah/jalan_sawah", "minutes": 385, "x": 640, "walk": 1, "cam": [700, 820, 1.0, 1.0, 120], "secs": 4.5},
	"gunung": {"area": "gunung/jalur_gunung", "minutes": 430, "x": 1150, "walk": 1, "cam": [1080, 1330, 1.0, 1.0, 120], "secs": 4.0},
	"kabut": {"area": "gunung/lereng_kabut", "minutes": 420, "x": 1500, "walk": 1, "cam": [1420, 1560, 1.12, 1.0, 120], "secs": 3.5},
	"desa": {"area": "desa_pendek/desa_pendek", "minutes": 570, "x": 560, "walk": 1, "cam": [30, 10, 1.0, 1.0, 120], "follow": true, "secs": 4.0},
	"desa_dekat": {"area": "desa_pendek/desa_pendek", "minutes": 600, "x": 900, "walk": -1, "cam": [-30, 0, 1.75, 1.6, 158], "follow": true, "secs": 3.0},
	"kampus": {"area": "uniru/university_arunika", "minutes": 1150, "x": 700, "walk": 1, "cam": [760, 960, 1.0, 1.08, 118], "secs": 4.0},
	"kota_hujan": {"area": "kota/pusat_kota", "minutes": 1230, "x": 300, "walk": 1, "cam": [50, 40, 1.3, 1.2, 148], "follow": true, "sky": "heavy_rain", "secs": 4.5},
	"senja": {"area": "alun_alun/aloen_aloen_arunika", "minutes": 1050, "x": 1330, "walk": 1, "cam": [1240, 1420, 1.0, 1.0, 120], "secs": 4.0},
	"hutan": {"area": "fantasi/hutan_fantasi_hd", "minutes": 600, "x": 420, "walk": 1, "cam": [430, 640, 1.0, 1.05, 120], "secs": 4.5},
	"hutan_dekat": {"area": "fantasi/hutan_fantasi_hd", "minutes": 600, "x": 760, "walk": 1, "cam": [20, 0, 1.6, 1.75, 156], "follow": true, "secs": 3.5},
	"kastil": {"area": "kastil/reruntuhan_kastil", "minutes": 1380, "x": 250, "walk": 0, "cam": [330, 590, 1.0, 1.0, 120], "secs": 4.5},
	"raka_dekat": {"area": "kastil/reruntuhan_kastil", "minutes": 1380, "x": 300, "walk": 1, "cam": [18, 6, 2.3, 2.7, 182], "follow": true, "secs": 2.5},
	"murkala": {"area": "kastil/reruntuhan_kastil", "minutes": 1380, "x": 470, "walk": 0, "cam": [682, 640, 2.0, 1.15, 150], "secs": 5.0},
	"duel": {"area": "kastil/reruntuhan_kastil", "minutes": 1380, "x": 590, "walk": 0, "cam": [620, 645, 1.35, 1.5, 162], "secs": 4.5},
	"jurus": {"area": "kastil/reruntuhan_kastil", "minutes": 1380, "x": 540, "walk": 0, "cam": [600, 640, 1.2, 1.05, 140], "secs": 4.5},
}

var _shot := ""
var _spec: Dictionary
var _game: Node
var _player: Node2D
var _camera: Camera2D
var _from := 0
var _length := 0
var _rolling := false


func _initialize() -> void:
	_shot = OS.get_cmdline_user_args()[0]
	# The player's own settings (volume, hidden UI, full screen) stay out of the film.
	load("res://scripts/systems/game_settings.gd").set("path", "user://trailer_settings.cfg")
	if _shot in ["godot", "studio", "judul"]:
		_card.call_deferred()
	else:
		_film.call_deferred()


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _start(seconds: float) -> void:
	_from = Engine.get_process_frames()
	_length = int(seconds * FPS)
	_rolling = true
	print("START ", _from)


# ---------------------------------------------------------------- shots in the game

func _film() -> void:
	_spec = SHOTS[_shot]
	_game = (load("res://scenes/world/game.tscn") as PackedScene).instantiate()
	_game.set_script(load("res://scripts/dev/area_preview.gd"))
	_game.set("first_area", load(AREAS + String(_spec.area) + ".tscn"))
	_game.set("hour", int(_spec.minutes) / 60)
	var flags := PackedStringArray()
	var castle := String(_spec.area).begins_with("kastil")
	if not castle:
		flags.append("jelajah")
	elif _shot in ["duel", "jurus"]:
		flags.append_array(["kastil_tiba", "kastil_bertemu"])
	else:
		flags.append("kastil_tiba")
	_game.set("flags", flags)
	root.add_child(_game)
	current_scene = _game
	await _frames(30)
	_player = get_first_node_in_group(&"player") as Node2D
	var area := _game.get_node("Area")
	var clock := _game.get_node("WorldTime")
	clock.set("minutes", float(_spec.minutes))
	clock.set("running", false)
	var weather := _game.get_node("Weather")
	weather.call("set_now", StringName(_spec.get("sky", "clear")))
	weather.set("water", 1.0 if _spec.has("sky") else 0.0)
	var chatter := area.get_node_or_null("Chatter")
	if chatter:
		chatter.process_mode = Node.PROCESS_MODE_DISABLED
		(chatter as Node).call("hush") if chatter.has_method("hush") else null
	var meeting := area.get_node_or_null("Pertemuan")
	if meeting and not flags.has("kastil_bertemu"):
		# The cinematic is directed from here instead, without its words.
		meeting.set("running", true)
	_player.position.x = float(_spec.x)
	_camera = Camera2D.new()
	area.add_child(_camera)
	if _shot in ["duel", "jurus"]:
		await _ready_fight(area, meeting)
	process_frame.connect(_direct)
	await _frames(60)
	if int(_spec.walk) != 0:
		Input.action_press(&"move_right" if int(_spec.walk) > 0 else &"move_left")
		if _shot == "raka_dekat":
			Input.action_release(&"run")
	await _frames(30)
	_start(float(_spec.secs) + 0.6)
	match _shot:
		"murkala":
			await _rise(meeting)
		"duel":
			await _duel(area)
		"jurus":
			await _art(area)
		"kastil":
			await _frames(120)
			meeting.call("_surge", 1.0)
	while Engine.get_process_frames() - _from < _length:
		await process_frame
	quit()


## Every frame: the camera moves, and whatever belongs to the interface is put away.
func _direct() -> void:
	var t := clampf(float(Engine.get_process_frames() - _from) / maxf(_length, 1.0), 0.0, 1.0) if _rolling else 0.0
	var eased := smoothstep(0.0, 1.0, t) * 0.6 + t * 0.4
	var cam: Array = _spec.cam
	var zoom: float = lerpf(cam[2], cam[3], eased)
	var x: float = lerpf(cam[0], cam[1], eased)
	if _spec.get("follow", false):
		x += _player.position.x
	var area := _game.get_node("Area")
	var bounds: Rect2 = area.get("bounds")
	var half := SCREEN / zoom / 2.0
	var y: float = cam[4]
	if bounds.size.y >= SCREEN.y:
		y = clampf(y, half.y, SCREEN.y - half.y)
	_camera.zoom = Vector2(zoom, zoom)
	_camera.position = Vector2(clampf(x, bounds.position.x + half.x, bounds.end.x - half.x), y)
	# The fight shakes Raka's camera; the film's camera shakes with it.
	_camera.offset = (_player.get_node("Camera2D") as Camera2D).offset * 0.6
	_camera.make_current()
	for layer: Node in _game.find_children("*", "CanvasLayer", true, false):
		var script := layer.get_script() as Script
		if layer.name in [&"HUD", &"TutorialUI", &"VisualDebug"] or (script and (script.resource_path.begins_with("res://scripts/ui/")
				or script.resource_path.begins_with("res://scripts/dialogue/"))):
			(layer as CanvasLayer).visible = false
	for label: Node in _game.find_children("*", "Control", true, false):
		if label is PanelContainer or label is Label:
			(label as Control).visible = false


func _rise(meeting: Node) -> void:
	await _frames(40)
	meeting.call("_surge", 1.0)
	meeting.call("_thunder")
	await _frames(20)
	meeting.call("_show_murkala", 0.0)
	var murkala := meeting.get("murkala") as Node2D
	var rise := create_tween().set_parallel()
	rise.tween_property(murkala, "modulate:a", 1.0, 1.1)
	rise.tween_property(murkala, "scale:y", 1.0, 1.1).from(0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await rise.finished
	meeting.call("_pulse")
	meeting.call("gesture", 0.8)
	await _frames(100)
	meeting.call("_pulse")


## Through the boss's own opening, then he waits to be told what to do.
func _ready_fight(area: Node, meeting: Node) -> void:
	var boss := area.get_node("Puncak")
	boss.set("quiet", true)
	for i in 900:
		await process_frame
		if int(boss.get("phase")) == 2 and boss.get("duel") != null:
			break
	boss.set("quiet", true)
	meeting.set("framing", false)
	_player.position.x = float(_spec.x)
	(meeting.get("murkala") as Node2D).position.x = 682.0
	await _frames(30)


func _duel(area: Node) -> void:
	var duel: Node = area.get_node("Puncak").get("duel")
	duel.call("warn", &"sapu")
	await _frames(30)
	duel.call("roll", -1.0)
	await _frames(55)
	for swing in 3:
		_player.position.x = (area.get_node("Pertemuan").get("murkala") as Node2D).position.x - 62.0
		duel.call("attack")
		await _frames(18)
	await _frames(40)
	duel.call("warn", &"tusuk")


func _art(area: Node) -> void:
	var duel: Node = area.get_node("Puncak").get("duel")
	await _frames(20)
	duel.set("energy", 100.0)
	duel.call("unleash")


# ---------------------------------------------------------------- cards

func _card() -> void:
	var stage := CanvasLayer.new()
	root.add_child(stage)
	var black := ColorRect.new()
	black.size = SCREEN
	black.color = Color.BLACK
	stage.add_child(black)
	await _frames(20)
	match _shot:
		"godot":
			_start(3.2)
			var robot := _picture(stage, load("res://icon.svg"), Rect2(189, 76, 48, 48))
			var name_label := _text(stage, "GODOT ENGINE", 16, 132, Color("e8eef8"))
			_fade(robot, 0.2, 0.7, 1.4, 0.6)
			_fade(name_label, 0.5, 0.7, 1.1, 0.6)
		"studio":
			_start(4.4)
			var glow := _glow(stage)
			var metriks := _picture(stage, load(METRIKS), Rect2(46, 84, 138, 72))
			var times := _text(stage, "×", 22, 104, Color("cfd4e4"))
			var nezzy := _picture(stage, load(NEZZY), Rect2(246, 92, 136, 40))
			var garage := _text(stage, "G A R A G E", 11, 136, Color("e8e8f0"))
			garage.position.x = 246.0 - 145.0
			for item: CanvasItem in [glow, metriks, times, nezzy, garage]:
				_fade(item, 0.1, 1.1, 2.1, 0.8)
		"judul":
			_start(11.0)
			var title := _text(stage, "ARUNIKA", 38, 62, Color("f3ece2"))
			var under := _text(stage, "LANGIT YANG TERLUPAKAN", 13, 108, Color("e2b866"))
			var studio := _text(stage, "Metriks Studio × Nezzy Garage", 10, 138, Color("c9c4d8"))
			var line := _text(stage, "Some stories are never truly forgotten.", 10, 176, Color("f3ece2"))
			_fade(title, 0.4, 1.6, 7.4, 1.4)
			_fade(under, 1.4, 1.4, 6.6, 1.4)
			_fade(studio, 3.0, 1.2, 5.2, 1.4)
			_fade(line, 5.0, 1.4, 3.6, 1.0)
	while Engine.get_process_frames() - _from < _length:
		await process_frame
	quit()


func _fade(item: CanvasItem, wait: float, rise: float, hold: float, fall: float) -> void:
	item.modulate.a = 0.0
	var tween := item.create_tween()
	tween.tween_interval(wait)
	tween.tween_property(item, "modulate:a", 1.0, rise)
	tween.tween_interval(hold)
	tween.tween_property(item, "modulate:a", 0.0, fall)


func _picture(parent: Node, texture: Texture2D, rect: Rect2) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	picture.position = rect.position
	picture.size = rect.size
	parent.add_child(picture)
	return picture


func _text(parent: Node, words: String, size: int, y: float, colour: Color) -> Label:
	# The main menu's own lettering.
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Courier New", "Courier", "monospace"])
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
	var label := Label.new()
	label.text = words
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(0, y)
	label.size = Vector2(SCREEN.x, size + 8)
	parent.add_child(label)
	return label


func _glow(parent: Node) -> TextureRect:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(0.25, 0.45, 0.8, 0.22), Color(0.25, 0.45, 0.8, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 256
	texture.height = 256
	var glow := _picture(parent, texture, Rect2(20, 20, 386, 200))
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	return glow
