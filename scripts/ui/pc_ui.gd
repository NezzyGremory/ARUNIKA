extends CanvasLayer
## Raka's computer, full screen: a lock screen, a desktop in the look of an ordinary desktop
## operating system (no real logo or product name), a text editor in which he types out an
## analysis script from the first letter, the output of running it and a chart that draws
## itself. Everything is built here and plays itself; hold the interact key to type faster.
## The desktop, its programs and the file are all invented for the game.

signal finished

const W := 426.0
const H := 240.0
const DESK_A := Color("0d3b6e")
const DESK_B := Color("2a8fd8")
const BAR := Color("14161c")
const PANEL := Color("23252e")
const EDITOR := Color("1d1f27")
const GUTTER := Color("181a21")
const TEXT := Color("d5d8e2")
const DIM := Color("6c7086")
const GREEN := Color("8fd98a")
const BLUE := Color("7ab4f5")
const ORANGE := Color("f0a868")
const PINK := Color("e58ab8")
const ACCENT := Color("2a8fd8")

## The script he writes: [indent text, bbcode colouring is added after typing, plain text].
const CODE: Array[String] = [
	"import pandas as pd",
	"import matplotlib.pyplot as plt",
	"",
	"# harga vs jumlah terjual",
	"df = pd.read_csv(\"penjualan_2026.csv\")",
	"df = df.dropna()",
	"r = df[\"harga\"].corr(df[\"terjual\"])",
	"print(\"korelasi:\", round(r, 2))",
	"",
	"plt.scatter(df[\"harga\"], df[\"terjual\"])",
	"plt.show()",
]
const KEYWORDS := ["import", "as", "print", "round"]
const OUTPUT: Array[String] = [
	"> python analisis_penjualan.py",
	"Membaca penjualan_2026.csv ...",
	"1.204 baris, 6 kolom",
	"Membuang 17 baris kosong ... selesai",
	"korelasi: -0.62",
]
const TYPE_SPEED := 22.0
const FAST := 4.0

var done := false
var typed_chars := 0
var chart_points := 0
var stage := &"start"

var _root: Control
var _clock: Label
var _cursor: Control
var _window: Control
var _lines: Array[RichTextLabel] = []
var _gutter_numbers: Array[Label] = []
var _terminal: Control
var _out_lines: Array[Label] = []
var _chart: Control
var _toast: Control
var _status: Label
var _font: Font
var _random := RandomNumberGenerator.new()
var _points: Array[Vector2] = []
var _draw_to := 0.0
var _line_t := 0.0


func _ready() -> void:
	layer = 24
	_random.seed = 20261215
	_font = load(PixelStyle.DIR + "pixel_font.fnt") as Font
	_root = Control.new()
	_root.size = Vector2(W, H)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_make_points()
	_run()


func _make_points() -> void:
	# Dearer, fewer sold: the scatter the chart will show, with some honest scatter in it.
	for i in 46:
		var x := _random.randf()
		var y := 1.0 - x * 0.72 + _random.randfn(0.0, 0.11)
		_points.append(Vector2(x, clampf(y, 0.04, 0.98)))


# ------------------------------------------------------------------ the show

func _run() -> void:
	await _lock_screen()
	_desktop()
	await _wait(0.8)
	stage = &"open"
	await _move_cursor(Vector2(28, 76), 0.9)
	await _click()
	await _click()
	await _open_editor()
	stage = &"typing"
	await _type_code()
	stage = &"run"
	await _wait(0.5)
	await _move_cursor(_window.position + Vector2(262, 16), 0.7)
	await _click()
	await _show_output()
	stage = &"chart"
	await _show_chart()
	stage = &"done"
	await _toast_done()
	await _wait(1.2)
	var hint := _label("E - Tutup", Vector2(0, 8), GREEN)
	hint.size = Vector2(W - 8, 10)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_root.add_child(hint)
	while not Input.is_action_just_pressed("interact"):
		await get_tree().process_frame
	done = true
	finished.emit()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _lock_screen() -> void:
	var back := _rect(Rect2(0, 0, W, H), Color("0a2a50"))
	_root.add_child(back)
	var wall := Wall.new()
	wall.size = Vector2(W, H)
	wall.top = Color("0a2a50")
	wall.bottom = Color("1f6fb0")
	back.add_child(wall)
	var time := _label("13:12", Vector2(0, 72), Color.WHITE)
	time.add_theme_font_size_override("font_size", 28)
	time.size = Vector2(W, 34)
	time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	back.add_child(time)
	var date := _label("Selamat siang, Raka", Vector2(0, 108), Color("cfe4f8"))
	date.size = Vector2(W, 12)
	date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	back.add_child(date)
	var user := _label("Raka", Vector2(0, 160), Color.WHITE)
	user.size = Vector2(W, 12)
	user.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	back.add_child(user)
	var circle := Disc.new()
	circle.position = Vector2(W / 2.0, 140)
	circle.colour = Color("e4eef8")
	circle.radius = 0.0
	back.add_child(circle)
	back.modulate.a = 0.0
	var fade := create_tween()
	fade.tween_property(back, "modulate:a", 1.0, 0.5)
	await fade.finished
	await _wait(1.1)
	var out := create_tween()
	out.tween_property(back, "modulate:a", 0.0, 0.45)
	await out.finished
	back.queue_free()


func _desktop() -> void:
	var wall := Wall.new()
	wall.size = Vector2(W, H)
	wall.top = DESK_A
	wall.bottom = DESK_B
	wall.rays = true
	_root.add_child(wall)
	var icons := [["Sampah", Color("9fb4c8"), 12], ["Dokumen", Color("f2c45a"), 44], ["TulisKode", Color("7ab4f5"), 76]]
	for spec: Array in icons:
		var icon := Control.new()
		icon.position = Vector2(8, spec[2])
		_root.add_child(icon)
		icon.add_child(_rect(Rect2(6, 0, 16, 16), spec[1]))
		icon.add_child(_rect(Rect2(6, 0, 16, 3), (spec[1] as Color).lightened(0.35)))
		var name_label := _label(spec[0], Vector2(-2, 18), Color.WHITE)
		name_label.size = Vector2(32, 10)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_size_override("font_size", 8)
		icon.add_child(name_label)
	_taskbar()
	_cursor = Cursor.new()
	_cursor.position = Vector2(300, 150)
	_cursor.z_index = 50
	_root.add_child(_cursor)


func _taskbar() -> void:
	var bar := _rect(Rect2(0, H - 14, W, 14), BAR)
	_root.add_child(bar)
	# A ring, nothing like any real logo.
	var ring := Disc.new()
	ring.position = Vector2(8, 7)
	ring.colour = Color("e4eef8")
	ring.radius = 3.5
	ring.hollow = true
	bar.add_child(ring)
	bar.add_child(_rect(Rect2(20, 2, 74, 10), Color("2b2e38")))
	var search := _label("Cari di sini", Vector2(24, 2), DIM)
	search.add_theme_font_size_override("font_size", 8)
	bar.add_child(search)
	bar.add_child(_rect(Rect2(100, 11, 14, 2), ACCENT))
	bar.add_child(_rect(Rect2(102, 3, 10, 7), Color("7ab4f5")))
	_clock = _label("13:12", Vector2(W - 54, 2), Color.WHITE)
	_clock.size = Vector2(50, 10)
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bar.add_child(_clock)


func _open_editor() -> void:
	_window = Control.new()
	_window.position = Vector2(54, 12)
	_window.size = Vector2(314, 198)
	_window.pivot_offset = Vector2(157, 99)
	_root.add_child(_window)
	_window.add_child(_rect(Rect2(-1, -1, 316, 200), Color("0b0c10")))
	_window.add_child(_rect(Rect2(0, 0, 314, 12), Color("2a2d38")))
	var title := _label("analisis_penjualan.py - TulisKode", Vector2(5, 1), TEXT)
	title.add_theme_font_size_override("font_size", 8)
	_window.add_child(title)
	for i in 3:
		var button := _label(["-", "o", "x"][i], Vector2(278 + i * 12, 1), TEXT if i < 2 else Color("e87070"))
		button.add_theme_font_size_override("font_size", 8)
		_window.add_child(button)
	_window.add_child(_rect(Rect2(0, 12, 314, 10), PANEL))
	var menu := _label("Berkas   Sunting   Lihat   Jalankan   Bantuan", Vector2(6, 12), DIM)
	menu.add_theme_font_size_override("font_size", 8)
	_window.add_child(menu)
	# Run button.
	_window.add_child(_rect(Rect2(246, 13, 34, 8), Color("2f7d5b")))
	var run := _label("> Jalan", Vector2(249, 12), Color.WHITE)
	run.add_theme_font_size_override("font_size", 8)
	_window.add_child(run)
	_window.add_child(_rect(Rect2(0, 22, 314, 166), EDITOR))
	_window.add_child(_rect(Rect2(0, 22, 18, 166), GUTTER))
	_window.add_child(_rect(Rect2(0, 188, 314, 10), ACCENT))
	_status = _label("Baris 1, Kol 1      Python      UTF-8", Vector2(5, 187), Color.WHITE)
	_status.add_theme_font_size_override("font_size", 8)
	_window.add_child(_status)
	for i in CODE.size():
		var number := _label(str(i + 1), Vector2(0, 24 + i * 11), DIM)
		number.size = Vector2(14, 10)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		number.add_theme_font_size_override("font_size", 8)
		number.visible = false
		_window.add_child(number)
		_gutter_numbers.append(number)
		var line := RichTextLabel.new()
		line.bbcode_enabled = true
		line.fit_content = false
		line.scroll_active = false
		line.autowrap_mode = TextServer.AUTOWRAP_OFF
		line.position = Vector2(23, 24 + i * 11)
		line.size = Vector2(286, 11)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_theme_font_override("normal_font", _font)
		line.add_theme_font_size_override("normal_font_size", 8)
		line.add_theme_color_override("default_color", TEXT)
		line.text = _colour(CODE[i])
		line.visible_characters = 0
		_window.add_child(line)
		_lines.append(line)
	_window.scale = Vector2(0.6, 0.6)
	_window.modulate.a = 0.0
	var open := create_tween().set_parallel(true)
	open.tween_property(_window, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	open.tween_property(_window, "modulate:a", 1.0, 0.2)
	await open.finished
	await _wait(0.4)


## The line with its keywords, strings and comments coloured.
func _colour(code: String) -> String:
	var plain := code.replace("[", "[lb]")
	if plain.strip_edges().begins_with("#"):
		return "[color=#%s]%s[/color]" % [DIM.to_html(false), plain]
	var out := ""
	var in_string := false
	var word := ""
	for ch in plain:
		if ch == "\"":
			if in_string:
				out += "\"[/color]"
			else:
				out += _flush(word) + "[color=#%s]\"" % GREEN.to_html(false)
			word = ""
			in_string = not in_string
		elif in_string:
			out += ch
		elif ch.to_lower() != ch.to_upper() or ch == "_":
			word += ch
		else:
			out += _flush(word) + ch
			word = ""
	return out + _flush(word)


func _flush(word: String) -> String:
	if word == "":
		return ""
	if word in KEYWORDS:
		return "[color=#%s]%s[/color]" % [PINK.to_html(false), word]
	if word in ["pd", "plt", "df"]:
		return "[color=#%s]%s[/color]" % [BLUE.to_html(false), word]
	return word


## Types it letter by letter, quicker on the easy stretches, with a stumble or two.
func _type_code() -> void:
	var caret := _rect(Rect2(0, 0, 3, 8), Color.WHITE)
	_window.add_child(caret)
	var blink := create_tween().set_loops()
	blink.tween_property(caret, "modulate:a", 0.0, 0.01).set_delay(0.45)
	blink.tween_property(caret, "modulate:a", 1.0, 0.01).set_delay(0.45)
	for i in CODE.size():
		_gutter_numbers[i].visible = true
		var line := _lines[i]
		var text := CODE[i]
		for c in text.length():
			line.visible_characters = c + 1
			typed_chars += 1
			caret.position = Vector2(23 + _font.get_string_size(text.substr(0, c + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x, 25 + i * 11)
			_status.text = "Baris %d, Kol %d      Python      UTF-8" % [i + 1, c + 2]
			var speed := TYPE_SPEED * (FAST if Input.is_action_pressed("interact") else 1.0)
			var pause := 1.0 / speed * _random.randf_range(0.5, 1.5)
			if text[c] in " (,.\"":
				pause *= 1.4
			await _wait(pause)
		line.visible_characters = -1
		caret.position = Vector2(23 + _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x, 25 + i * 11)
		# A breath at the end of a thought.
		await _wait(0.12 if text == "" else (0.45 if i in [3, 7] else 0.2))
	blink.kill()
	caret.queue_free()


func _show_output() -> void:
	_terminal = Control.new()
	_terminal.position = Vector2(0, 126)
	_terminal.size = Vector2(314, 62)
	_window.add_child(_terminal)
	_terminal.add_child(_rect(Rect2(0, 0, 314, 62), Color("0c0e12")))
	_terminal.add_child(_rect(Rect2(0, 0, 314, 1), ACCENT))
	for i in OUTPUT.size():
		var colour := GREEN if i == 0 else (ORANGE if i == OUTPUT.size() - 1 else TEXT)
		var out := _label(OUTPUT[i], Vector2(5, 3 + i * 9), colour)
		out.add_theme_font_size_override("font_size", 8)
		out.visible_characters = 0
		_terminal.add_child(out)
		_out_lines.append(out)
	for out in _out_lines:
		for c in out.text.length():
			out.visible_characters = c + 1
			await _wait(0.012)
		# The slow part of reading a file.
		await _wait(0.35 if out == _out_lines[1] else 0.2)
	await _wait(0.7)


func _show_chart() -> void:
	_chart = ChartWindow.new()
	_chart.position = Vector2(196, 34)
	_chart.size = Vector2(190, 148)
	_chart.set("points", _points)
	_root.add_child(_chart)
	_chart.scale = Vector2(0.7, 0.7)
	_chart.pivot_offset = Vector2(95, 74)
	_chart.modulate.a = 0.0
	var open := create_tween().set_parallel(true)
	open.tween_property(_chart, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	open.tween_property(_chart, "modulate:a", 1.0, 0.2)
	await open.finished
	await _wait(0.3)
	for i in _points.size():
		chart_points = i + 1
		_chart.set("shown", chart_points)
		_chart.queue_redraw()
		await _wait(0.07 if i < 30 else 0.04)
	await _wait(0.4)
	var line := create_tween()
	line.tween_method(func(t: float) -> void:
		_chart.set("line_to", t)
		_chart.queue_redraw(), 0.0, 1.0, 1.1)
	await line.finished
	_chart.set("labelled", true)
	_chart.queue_redraw()
	await _wait(0.6)


func _toast_done() -> void:
	_toast = Control.new()
	_toast.position = Vector2(W + 4, 186)
	_root.add_child(_toast)
	_toast.add_child(_rect(Rect2(0, 0, 118, 32), PANEL))
	_toast.add_child(_rect(Rect2(0, 0, 2, 32), GREEN))
	var head := _label("TulisKode", Vector2(6, 2), DIM)
	head.add_theme_font_size_override("font_size", 8)
	_toast.add_child(head)
	var body := _label("Analisis selesai.\nKorelasi kuat negatif.", Vector2(6, 12), Color.WHITE)
	body.add_theme_font_size_override("font_size", 8)
	_toast.add_child(body)
	var slide := create_tween()
	slide.tween_property(_toast, "position:x", W - 122.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await slide.finished


# ------------------------------------------------------------------ the mouse

func _move_cursor(to: Vector2, seconds: float) -> void:
	var move := create_tween()
	move.tween_property(_cursor, "position", to, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await move.finished


func _click() -> void:
	(_cursor as Cursor).pressed = true
	_cursor.queue_redraw()
	await _wait(0.09)
	(_cursor as Cursor).pressed = false
	_cursor.queue_redraw()
	await _wait(0.12)


# ------------------------------------------------------------------ small pieces

func _rect(rect: Rect2, colour: Color) -> ColorRect:
	var block := ColorRect.new()
	block.position = rect.position
	block.size = rect.size
	block.color = colour
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return block


func _label(text: String, at: Vector2, colour: Color) -> Label:
	var label := PixelStyle.text(Label.new(), colour, false)
	label.text = text
	label.position = at
	return label


## A gradient with, if asked, wide soft beams across it.
class Wall extends Control:
	var top := Color.BLACK
	var bottom := Color.WHITE
	var rays := false

	func _draw() -> void:
		var steps := 30
		for i in steps:
			var t := float(i) / (steps - 1)
			draw_rect(Rect2(0, i * size.y / steps, size.x, size.y / steps + 1.0), top.lerp(bottom, t))
		if rays:
			for beam: Array in [[260.0, 120.0, 0.10], [330.0, 80.0, 0.07], [150.0, 60.0, 0.05]]:
				var x: float = beam[0]
				var w: float = beam[1]
				draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + w * 0.4, 0),
						Vector2(x + w * 0.4 - 140.0, size.y), Vector2(x - 140.0 - w * 0.3, size.y)]), Color(1, 1, 1, beam[2]))


class Disc extends Control:
	var colour := Color.WHITE
	var radius := 4.0
	var hollow := false

	func _draw() -> void:
		if hollow:
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 20, colour, 1.2)
		elif radius > 0.0:
			draw_circle(Vector2.ZERO, radius, colour)
		else:
			# The round picture of the user, drawn as a head and shoulders.
			draw_circle(Vector2(0, 0), 14.0, colour)
			draw_circle(Vector2(0, -4), 5.0, Color("5a7aa0"))
			draw_circle(Vector2(0, 9), 8.0, Color("5a7aa0"))


class Cursor extends Control:
	var pressed := false

	func _draw() -> void:
		var shape := PackedVector2Array([Vector2(0, 0), Vector2(0, 10), Vector2(3, 8), Vector2(5, 12), Vector2(7, 11), Vector2(5, 7), Vector2(8, 7)])
		draw_colored_polygon(shape, Color.WHITE)
		draw_polyline(shape + PackedVector2Array([shape[0]]), Color.BLACK, 1.0)
		if pressed:
			draw_arc(Vector2(0, 0), 6.0, 0.0, TAU, 16, Color(1, 1, 1, 0.8), 1.0)


## The scatter chart: axes, points that have appeared so far and the fitted line.
class ChartWindow extends Control:
	var points: Array[Vector2] = []
	var shown := 0
	var line_to := 0.0
	var labelled := false

	func _draw() -> void:
		draw_rect(Rect2(-1, -1, size.x + 2, size.y + 2), Color("0b0c10"))
		draw_rect(Rect2(0, 0, size.x, 12), Color("2a2d38"))
		draw_rect(Rect2(0, 12, size.x, size.y - 12), Color("f4f2ec"))
		var font := load(PixelStyle.DIR + "pixel_font.fnt") as Font
		draw_string(font, Vector2(5, 9), "Gambar 1 - Harga vs Terjual", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5d8e2"))
		var plot := Rect2(24, 24, size.x - 36, size.y - 52)
		draw_rect(plot, Color("ffffff"))
		for i in 5:
			var y := plot.position.y + plot.size.y * i / 4.0
			draw_line(Vector2(plot.position.x, y), Vector2(plot.end.x, y), Color("e2e4ea"), 1.0)
			var x := plot.position.x + plot.size.x * i / 4.0
			draw_line(Vector2(x, plot.position.y), Vector2(x, plot.end.y), Color("e2e4ea"), 1.0)
		draw_rect(plot, Color("5a5d6a"), false, 1.0)
		for i in shown:
			var p := points[i]
			var at := Vector2(plot.position.x + p.x * plot.size.x, plot.end.y - p.y * plot.size.y)
			draw_circle(at, 2.2, Color("2a6fc8"))
			draw_circle(at, 1.0, Color("8fb8f0"))
		if line_to > 0.0:
			var a := Vector2(plot.position.x, plot.end.y - 1.0 * plot.size.y)
			var b := Vector2(plot.end.x, plot.end.y - 0.28 * plot.size.y)
			draw_line(a, a.lerp(b, line_to), Color("e0503c"), 1.5)
		if labelled:
			draw_string(font, Vector2(plot.position.x + 6, plot.end.y - 8), "r = -0.62", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("e0503c"))
		draw_string(font, Vector2(plot.position.x, size.y - 8), "harga", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("3a3d4a"))
		draw_string(font, Vector2(4, plot.position.y + 6), "jual", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("3a3d4a"))
