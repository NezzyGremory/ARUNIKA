extends CanvasLayer
## The old book of tales, open across the screen. The pages are set like print, each in a
## small viewport of its own, and a press turns the leaf: it lifts, bends and lays itself
## down on the other side. Closes after the last spread. It only shows the book: who opens
## it, and what happens afterwards, is the scene's business.

signal finished

const TURN_SOUND := "res://assets/audio/murkala/kertas.wav"
const PLATES := "res://assets/environments/murkala/exports/buku_tua"
const BOOK_AT := Vector2(9, 6)
const PAGE := Vector2(191, 204)
## Top of the spine, from the book's top left corner.
const SPINE := Vector2(204, 11)
const INK := Color(0.13, 0.09, 0.06, 0.92)
const FADED := Color(0.25, 0.19, 0.12, 0.6)
## Pages are set this many times larger and drawn small, so the print stays sharp.
const FINE := 4
const TURN := 1.25
const STRIPS := 36

## Left and right page of each spread: an optional plate, an optional title, then the words.
const SPREADS := [
	[{"plate": "plat_murkala"},
		{"title": "Murkala", "subtitle": "Sang Pembalik Nalar", "text": "Inilah dongeng lama, yang dahulu dituturkan orang-orang tua kepada anak cucunya menjelang tidur.\n\nBarang siapa membacanya, hendaklah ia sesekali berhenti, dan bertanya: masihkah pikiranku ini milikku sendiri?"}],
	[{"plate": "plat_timbangan", "text": "Murkala bukan sekadar makhluk yang menakut-nakuti manusia."},
		{"text": "Kehadirannya membuat manusia perlahan kehilangan kemampuan untuk membedakan\n\nkepedulian dan kelemahan,\n\nkesombongan dan harga diri,\n\nserta kebenaran dan pembenaran.", "centre": true}],
	[{"plate": "plat_desa", "text": "Ia tak datang dengan amarah. Ia datang bersama keramaian dan tontonan."},
		{"text": "Maka yang menolong disebut lemah. Yang merusak merasa berhak. Dan yang terang di depan mata disebut keajaiban.\n\nTak seorang pun merasa tersesat, sebab yang pertama kali ia balik adalah alat untuk menyadarinya."}],
]

var spread := 0
var _pages: Array[Texture2D] = []
var _leaf: Node2D
var _hint: Label
var _turning := false
var _turn := 0.0
var _held := true
var _serif: SystemFont
var _italic: SystemFont


func _ready() -> void:
	layer = 20
	_serif = SystemFont.new()
	_serif.font_names = PackedStringArray(["Georgia", "Times New Roman", "Noto Serif", "serif"])
	_italic = _serif.duplicate() as SystemFont
	_italic.font_italic = true
	var plates := _slices(PLATES)
	for index in SPREADS.size():
		for side in 2:
			_pages.append(_set_page(SPREADS[index][side], plates, index * 2 + side + 1, plates["kertas_kanan" if side else "kertas_kiri"]))
	var dark := ColorRect.new()
	dark.color = Color(0.02, 0.01, 0.02, 0.88)
	dark.size = Vector2(426, 240)
	add_child(dark)
	add_child(PixelStyle.picture(plates["buku_buluk"], Rect2(BOOK_AT, Vector2(408, 228))))
	_leaf = Node2D.new()
	_leaf.position = BOOK_AT + SPINE
	_leaf.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_leaf.draw.connect(_draw_leaves)
	add_child(_leaf)
	_hint = PixelStyle.text(Label.new(), Color("c9b98e"), true)
	_hint.position = Vector2(368, 229)
	add_child(_hint)
	_hint.text = "E - Balik"


func _slices(path: String) -> Dictionary:
	var found := {}
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path + ".json"))
	var sheet := load(path + ".png") as Texture2D
	for slice: Dictionary in data["meta"]["slices"]:
		var box: Dictionary = slice["keys"][0]["bounds"]
		var piece := AtlasTexture.new()
		piece.atlas = sheet
		piece.region = Rect2(box["x"], box["y"], box["w"], box["h"])
		found[slice["name"]] = piece
	return found


## Sets one page in a viewport of its own and hands back its picture.
func _set_page(content: Dictionary, plates: Dictionary, number: int, paper: AtlasTexture) -> Texture2D:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(PAGE) * FINE
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	viewport.add_child(PixelStyle.picture(paper, Rect2(Vector2.ZERO, PAGE * FINE)))
	var y := 30.0
	var plate_only: bool = content.size() == 1 and content.has("plate")
	if content.has("plate"):
		var art: AtlasTexture = plates[content["plate"]]
		var size := art.region.size
		var top := 8.0 if plate_only else 20.0
		viewport.add_child(PixelStyle.picture(art, Rect2(Vector2(floorf((PAGE.x - size.x) / 2.0), top) * FINE, size * FINE)))
		y = top + size.y + 10.0
	if not plate_only:
		_print(viewport, "Dongeng Murkala", _italic, 6, Rect2(20, 7, PAGE.x - 40, 10), FADED, HORIZONTAL_ALIGNMENT_CENTER)
	if content.has("title"):
		_print(viewport, content["title"], _serif, 24, Rect2(16, 26, PAGE.x - 32, 32), INK, HORIZONTAL_ALIGNMENT_CENTER)
		_print(viewport, content["subtitle"], _italic, 10, Rect2(16, 57, PAGE.x - 32, 16), INK, HORIZONTAL_ALIGNMENT_CENTER)
		_print(viewport, "~  *  ~", _serif, 9, Rect2(16, 73, PAGE.x - 32, 14), FADED, HORIZONTAL_ALIGNMENT_CENTER)
		y = 94.0
	if content.has("text"):
		var centred: bool = content.get("centre", false) or content.has("plate")
		if content.get("centre", false):
			y = 40.0
		_print(viewport, content["text"], _italic if content.has("plate") else _serif, 9, Rect2(20, y, PAGE.x - 40, PAGE.y - y - 16),
				INK, HORIZONTAL_ALIGNMENT_CENTER if centred else HORIZONTAL_ALIGNMENT_FILL)
	if not plate_only:
		_print(viewport, str(number), _serif, 7, Rect2(20, PAGE.y - 16, PAGE.x - 40, 10), FADED, HORIZONTAL_ALIGNMENT_CENTER)
	return viewport.get_texture()


func _print(on: Node, words: String, font: Font, size: int, rect: Rect2, colour: Color, align: HorizontalAlignment) -> void:
	var label := Label.new()
	label.text = words
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = align
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size * FINE)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_constant_override("line_spacing", FINE)
	on.add_child(label)
	label.position = rect.position * FINE
	label.size = rect.size * FINE


func _process(_delta: float) -> void:
	_leaf.queue_redraw()
	var down := Input.is_action_pressed("dialogue_advance") or Input.is_action_pressed("interact")
	if down and not _held:
		advance()
	_held = down


## Turns to the next spread, or closes the book after the last one.
func advance() -> void:
	if _turning:
		return
	if spread + 1 >= SPREADS.size():
		set_process(false)
		finished.emit()
		return
	_turning = true
	_hint.visible = false
	var rustle := AudioStreamPlayer.new()
	rustle.stream = load(TURN_SOUND) as AudioStream
	rustle.volume_db = -6.0
	add_child(rustle)
	rustle.finished.connect(rustle.queue_free)
	rustle.play()
	var tween := create_tween()
	tween.tween_property(self, "_turn", 1.0, TURN).from(0.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	spread += 1
	_turn = 0.0
	_turning = false
	_hint.text = "E - Tutup" if spread == SPREADS.size() - 1 else "E - Balik"
	_hint.visible = true


func _draw_leaves() -> void:
	var left := spread * 2
	var right := spread * 2 + 1
	if not _turning:
		_flat(_pages[left], -PAGE.x)
		_flat(_pages[right], 0.0)
		return
	_flat(_pages[left], -PAGE.x)
	_flat(_pages[right + 2], 0.0)
	var theta := _turn * PI
	# The leaf as a chain of strips out from the spine; its free edge lags behind.
	var points: Array[Vector2] = [Vector2.ZERO]
	var angles := PackedFloat32Array()
	var step := PAGE.x / STRIPS
	for i in STRIPS:
		var s := (i + 0.5) / STRIPS
		var angle := clampf(theta - 1.05 * sin(theta) * pow(s, 1.6), 0.0, PI)
		angles.append(angle)
		points.append(points[i] + Vector2(cos(angle), sin(angle)) * step)
	# Its shadow on the page below.
	var reach := points[STRIPS].x
	if absf(reach) > 1.0:
		var shade := 0.34 * sin(theta)
		var far := reach + signf(reach) * 18.0 * sin(theta)
		far = clampf(far, -PAGE.x, PAGE.x)
		_leaf.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(far, 0), Vector2(far, PAGE.y), Vector2(0, PAGE.y)]),
				PackedColorArray([Color(0, 0, 0, shade), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, shade)]))
	var order := range(STRIPS)
	order.sort_custom(func(a: int, b: int) -> bool: return points[a].y + points[a + 1].y < points[b].y + points[b + 1].y)
	for i: int in order:
		var a := _corner(points[i])
		var b := _corner(points[i + 1])
		if absf(a[0].x - b[0].x) < 0.05:
			continue
		var quad := PackedVector2Array([a[0], b[0], b[1], a[1]])
		var light := 1.0 - 0.42 * sin(angles[i])
		var front := angles[i] < PI / 2.0
		var u0 := float(i) / STRIPS
		var u1 := float(i + 1) / STRIPS
		if not front:
			u0 = 1.0 - u0
			u1 = 1.0 - u1
		var uv := PackedVector2Array([Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1)])
		var ink := Color(light, light, light)
		_leaf.draw_polygon(quad, PackedColorArray([ink, ink, ink, ink]), uv, _pages[right if front else left + 2])


## Top and bottom of the leaf at a point of its curve: what is lifted is nearer, so larger.
func _corner(point: Vector2) -> Array[Vector2]:
	var near := 1.0 + point.y / 900.0
	var middle := PAGE.y / 2.0 - point.y * 0.05
	return [Vector2(point.x, middle - PAGE.y / 2.0 * near), Vector2(point.x, middle + PAGE.y / 2.0 * near)]


func _flat(page: Texture2D, x: float) -> void:
	_leaf.draw_texture_rect(page, Rect2(Vector2(x, 0), PAGE), false)
