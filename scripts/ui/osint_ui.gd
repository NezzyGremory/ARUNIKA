extends CanvasLayer
## Raka's monitor, live: he opens an Ubuntu terminal, starts a browser from it and pieces
## together who knows about Murkala from open sources, while the two of them talk in a plain
## conversation box underneath. Everything on the screen is made up for the story. It plays
## by itself and waits for a press only where somebody speaks.

signal finished
signal skipped_ahead

const SCREEN := Rect2(26, 8, 374, 190)
const PROMPT := "raka@arunika:"
const TYPE_SPEED := 34.0
const PLATES := "res://assets/environments/murkala/exports/buku_tua"

## What happens, in order. kind: term (command, output), say (who, words), web (address,
## lines), skip (words), found.
const STEPS := [
	["term", "~", "sudo apt update", ["[sudo] password for raka: ********", "Hit:1 http://archive.ubuntu.com/ubuntu noble InRelease", "Reading package lists... Done"]],
	["term", "~", "cd ~/riset/murkala", []],
	["term", "~/riset/murkala", "ls", ["arsip/   catatan.txt   sumber-terbuka.txt"]],
	["say", "Fillya", "Kok lewat terminal? Kamu kan cuma mau browsing."],
	["say", "Raka", "Sekalian. Aku mau OSINT, ngumpulin semua jejak dari sumber yang terbuka buat umum."],
	["term", "~/riset/murkala", "firefox --private-window &", ["[1] 4127", "Membuka Firefox..."]],
	["web", "dongeng Murkala Sang Pembalik Nalar", ["Perpustakaan Daerah - Naskah tutur pesisir", "   ...makhluk yang membalik timbangan di kepala manusia...", "", "Forum Sejarah Lokal - Ada yang pernah dengar Murkala?", "   ...kakek saya bilang, tanya saja ke orang gunung...", "", "Arsip Koran Lama - Satu dukuh mendadak aneh (1987)", "   ...warga menyembah saluran air yang pecah..."]],
	["say", "Fillya", "Rak. Yang paling bawah. Saluran air yang pecah..."],
	["web", "arsip-koran / 1987 / satu-dukuh-mendadak-aneh", ["SATU DUKUH MENDADAK ANEH", "", "Sepekan setelah rombongan tontonan singgah, warga", "berubah kasar dan mudah percaya. Talang air yang pecah", "disebut air berkah. Keadaan baru reda setelah seorang", "sesepuh dari gunung, Mbah S., turun ke dukuh itu."]],
	["say", "Raka", "Rombongan tontonan. Air berkah. Ini kejadian yang sama, hampir empat puluh tahun lalu."],
	["say", "Fillya", "Berarti kita cari si Mbah S. ini."],
	["term", "~/riset/murkala", "grep -ri \"mbah s\" arsip/ | cut -d: -f1 | sort | uniq", ["arsip/forum-sejarah-lokal.txt", "arsip/koran-1987.txt", "arsip/naskah-tutur-pesisir.txt"]],
	["say", "Raka", "Tiga sumber yang nggak saling kenal, inisialnya sama. Tinggal dicocokkan satu-satu."],
	["skip", "Dua jam kemudian..."],
	["found"],
	["say", "Fillya", "Mbah Surya..."],
	["say", "Raka", "Orang yang paling paham soal Murkala. Dan beliau masih hidup. Tinggalnya di gunung."],
]

var step := -1
## Where on the screen Raka's monitor is, so the picture can grow out of it.
var from := Vector2(213, 150)

var _root: Control
var _terminal: PackedStringArray = []
var _typing := ""
var _typed := 0.0
var _cwd := "~"
var _mode := "term"
var _address := ""
var _web: Array = []
var _who := ""
var _words := ""
var _said := 0.0
var _clock := 10 * 60 + 12
var _black := 0.0
var _caption := ""
var _time := 0.0
var _pressed := false
var _held := true
var _mono: SystemFont
var _sans: SystemFont
var _photo: AtlasTexture


func _ready() -> void:
	layer = 20
	_mono = SystemFont.new()
	_mono.font_names = PackedStringArray(["Ubuntu Mono", "Consolas", "Courier New", "monospace"])
	_sans = SystemFont.new()
	_sans.font_names = PackedStringArray(["Ubuntu", "Segoe UI", "Arial", "sans-serif"])
	_photo = _slice("foto_mbah")
	_root = Control.new()
	_root.size = Vector2(426, 240)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.draw.connect(_paint)
	add_child(_root)
	_root.pivot_offset = from
	_root.scale = Vector2(0.12, 0.12)
	_root.modulate.a = 0.0
	var zoom := create_tween().set_parallel()
	zoom.tween_property(_root, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	zoom.tween_property(_root, "modulate:a", 1.0, 0.5)
	await zoom.finished
	_play()


func _slice(wanted: String) -> AtlasTexture:
	var piece := AtlasTexture.new()
	piece.atlas = load(PLATES + ".png") as Texture2D
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLATES + ".json"))
	for slice: Dictionary in data["meta"]["slices"]:
		if slice["name"] == wanted:
			var box: Dictionary = slice["keys"][0]["bounds"]
			piece.region = Rect2(box["x"], box["y"], box["w"], box["h"])
	return piece


func _process(delta: float) -> void:
	_time += delta
	_typed += delta * TYPE_SPEED
	_said += delta * TYPE_SPEED
	var down := Input.is_action_pressed("dialogue_advance") or Input.is_action_pressed("interact")
	if down and not _held:
		_pressed = true
	_held = down
	_root.queue_redraw()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _play() -> void:
	for i in STEPS.size():
		step = i
		var now: Array = STEPS[i]
		match now[0]:
			"term":
				_mode = "term"
				_cwd = now[1]
				_typed = 0.0
				_typing = now[2]
				await _wait(_typing.length() / TYPE_SPEED + 0.5)
				_terminal.append("%s%s$ %s" % [PROMPT, _cwd, _typing])
				_typing = ""
				for line: String in now[3]:
					await _wait(0.35)
					_terminal.append(line)
				await _wait(0.8)
			"web":
				_mode = "web"
				_address = now[1]
				_web = []
				_typed = 0.0
				await _wait(_address.length() / TYPE_SPEED + 0.5)
				for line: String in now[2]:
					_web.append(line)
					await _wait(0.22)
				await _wait(1.2)
			"say":
				_who = now[1]
				_words = now[2]
				_said = 0.0
				await get_tree().process_frame
				_pressed = false
				while true:
					await get_tree().process_frame
					if _pressed:
						_pressed = false
						if _said < _words.length():
							_said = 999.0
						else:
							break
				_who = ""
			"skip":
				var dark := create_tween()
				dark.tween_property(self, "_black", 1.0, 0.8)
				await dark.finished
				_caption = now[1]
				await _wait(2.4)
				_clock += 122
				_mode = "found"
				skipped_ahead.emit()
				_caption = ""
				var light := create_tween()
				light.tween_property(self, "_black", 0.0, 0.8)
				await light.finished
			"found":
				_mode = "found"
				await _wait(2.6)
	var out := create_tween().set_parallel()
	out.tween_property(_root, "scale", Vector2(0.12, 0.12), 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	out.tween_property(_root, "modulate:a", 0.0, 0.9)
	await out.finished
	finished.emit()


func _write(at: Vector2, words: String, colour: Color, size: int = 7, font: Font = null) -> void:
	_root.draw_string(font if font else _mono, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)


func _paint() -> void:
	_root.draw_rect(Rect2(0, 0, 426, 240), Color(0.02, 0.02, 0.04, 0.9))
	# the monitor
	_root.draw_rect(SCREEN.grow(7), Color("14121a"))
	_root.draw_rect(SCREEN.grow(6), Color("2b2833"), false, 1.0)
	_root.draw_rect(Rect2(196, 205, 34, 14), Color("1b1922"))
	_root.draw_rect(Rect2(160, 217, 106, 6), Color("24212c"))
	_root.draw_rect(SCREEN, Color("2c001e"))
	_root.draw_rect(Rect2(SCREEN.position, Vector2(SCREEN.size.x, 9)), Color("171016"))
	_write(SCREEN.position + Vector2(5, 7), "Activities", Color("d8d0d6"), 6, _sans)
	_write(SCREEN.position + Vector2(176, 7), "%02d:%02d" % [_clock / 60, _clock % 60], Color("d8d0d6"), 6, _sans)
	match _mode:
		"term":
			_paint_terminal()
		"web":
			_paint_web()
		"found":
			_paint_found()
	# faint scan lines, so it reads as a screen
	for y in range(int(SCREEN.position.y), int(SCREEN.end.y), 3):
		_root.draw_rect(Rect2(SCREEN.position.x, y, SCREEN.size.x, 1), Color(0, 0, 0, 0.06))
	if _who != "":
		var box := Rect2(38, 190, 350, 44)
		_root.draw_rect(box, Color(0.07, 0.06, 0.1, 0.96))
		_root.draw_rect(box, Color("c9a24a"), false, 1.0)
		var mine := _who == "Raka"
		_write(box.position + Vector2(9, 13), _who, Color("f2c45a") if mine else Color("e79ab4"), 8, _sans)
		_root.draw_multiline_string(_sans, box.position + Vector2(9, 25), _words.left(int(_said)),
				HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 18, 8, 3, Color("f6ead0"))
	if _black > 0.0:
		_root.draw_rect(Rect2(0, 0, 426, 240), Color(0, 0, 0, _black))
		if _caption != "":
			_root.draw_string(_sans, Vector2(0, 124), _caption, HORIZONTAL_ALIGNMENT_CENTER, 426, 14, Color("f6ead0"))


func _window(rect: Rect2, title: String, fill: Color) -> void:
	_root.draw_rect(Rect2(rect.position - Vector2(0, 11), Vector2(rect.size.x, 11)), Color("3b3a3f"))
	_write(rect.position + Vector2(6, -3), title, Color("e4e0e4"), 6, _sans)
	for n in 3:
		_root.draw_circle(rect.position + Vector2(rect.size.x - 8 - n * 10, -5.5), 2.6, [Color("e95420"), Color("77767b"), Color("77767b")][n])
	_root.draw_rect(rect, fill)


func _paint_terminal() -> void:
	var inside := Rect2(SCREEN.position + Vector2(12, 25), Vector2(350, 156))
	_window(inside, "raka@arunika: " + _cwd, Color("300a24"))
	var rows := _terminal.duplicate()
	var cursor := "_" if fmod(_time, 1.0) < 0.55 else ""
	rows.append("%s%s$ %s%s" % [PROMPT, _cwd, _typing.left(int(_typed)), cursor])
	var first := maxi(0, rows.size() - 15)
	for i in range(first, rows.size()):
		var row: String = rows[i]
		var at := inside.position + Vector2(5, 11 + (i - first) * 10)
		if row.begins_with(PROMPT):
			var cut := row.find("$")
			_write(at, row.left(cut + 1), Color("8ae234"))
			_write(at + Vector2(_mono.get_string_size(row.left(cut + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x, 0), row.substr(cut + 1), Color("ffffff"))
		else:
			_write(at, row, Color("c8c0c6"))


func _paint_web() -> void:
	var inside := Rect2(SCREEN.position + Vector2(12, 25), Vector2(350, 156))
	_window(inside, "Mozilla Firefox (Private Browsing)", Color("f4f2f6"))
	_root.draw_rect(Rect2(inside.position, Vector2(350, 17)), Color("2b2540"))
	_root.draw_rect(Rect2(inside.position + Vector2(8, 3), Vector2(334, 11)), Color("453c5e"))
	_write(inside.position + Vector2(14, 11), _address.left(int(_typed)), Color("f0ecf8"), 7, _sans)
	for i in _web.size():
		var line: String = _web[i]
		var quote := line.begins_with("   ")
		var colour := Color("5a5660") if quote else (Color("2b2b33") if _address.begins_with("arsip") else Color("1a0dab"))
		_write(inside.position + Vector2(14, 33 + i * 14), line, colour, 7 if quote else 8, _sans)


func _paint_found() -> void:
	var inside := Rect2(SCREEN.position + Vector2(12, 25), Vector2(350, 156))
	_window(inside, "osint - hasil pencocokan", Color("101820"))
	var photo := Rect2(inside.position + Vector2(14, 16), Vector2(92, 116))
	_root.draw_texture_rect(_photo, photo, false)
	var x := inside.position.x + 120
	var y := inside.position.y + 30
	_write(Vector2(x, y), "MBAH SURYA", Color("f2c45a"), 14, _sans)
	var facts := ["Sesepuh, penyimpan naskah dongeng lama", "Tinggal: dukuh di lereng gunung", "Tercatat meredakan kejadian serupa, 1987", "Sumber yang cocok: 3 dari 3", "", "> status: ditemukan"]
	for i in facts.size():
		_write(Vector2(x, y + 24 + i * 14), facts[i], Color("8ae234") if i == 5 else Color("cfd8dc"), 7)
