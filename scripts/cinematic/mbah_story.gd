extends Node2D
## Inside Mbah Surya's house. Raka and Fillya come in, he hears them out, hands over his keris
## and tells them where Murkala has to be ended. Runs once, until "mbah_done" is set.

const FILLYA := preload("res://scenes/characters/npcs/fillya/fillya.tscn")
const DIALOGUE_DATA := preload("res://scripts/dialogue/dialogue_data.gd")
const KERIS := preload("res://assets/environments/mbah_surya/exports/keris.png")
const DONE := &"mbah_done"
const ITEM := "keris_utaman"
const FLOOR := 192.0
const RAKA_X := 306.0
const FILLYA_X := 342.0

const SALAM := [
	"cue | sembah",
	"mbah | | Monggo, monggo. Lenggah dulu, Le, Nduk. Jalan ke sini pasti bikin capek.",
	"cue | idle",
	"raka | | Matur nuwun, Mbah. Saya Raka, ini Fillya. Maaf datang tanpa kabar.",
	"fillya | normal | Kami mau tanya sesuatu, Mbah. Mungkin kedengarannya nggak masuk akal...",
	"cue | teh",
	"mbah | | Orang-orang di bawah mulai menyebut yang salah itu benar. Begitu, to?",
	"fillya | surprised | ...Mbah sudah tahu?",
	"cue | idle",
	"mbah | | Sejak rombongan karnaval itu masuk Arunika, Mbah sudah sadar. Yang datang bukan tontonan.",
	"raka | | Murkala.",
	"mbah | | Iya, Murkala. Mbah nggak kaget, Le. Mbah cuma menunggu, siapa yang pikirannya masih utuh buat naik ke sini.",
]
const KISAH := [
	"fillya | confused | Kenapa kami nggak ikut berubah, Mbah? Padahal kami lihat hal yang sama.",
	"cue | buku",
	"mbah | | Murkala itu makan dari orang yang berhenti bertanya. Kalian masih heran, masih nggak enak hati.",
	"mbah | | Selama kamu masih bisa bilang \"ini nggak benar\", dia belum punya pintu masuk.",
	"raka | | Ibu saya sudah kena, Mbah. Beliau percaya air pipa bocor itu air berkah.",
	"cue | tongkat",
	"mbah | | Jangan marah sama ibumu. Orang yang nalarnya dibalik itu bukan bodoh, dia sedang disandera.",
	"mbah | | Tahun delapan tujuh juga begini. Waktu itu Mbah cuma bisa menidurkan dia. Dan yang tidur, suatu hari bangun.",
	"fillya | scared | Berarti kali ini nggak cukup diredakan...",
	"mbah | | Kali ini harus diakhiri.",
	"raka | | Caranya?",
	"cue | pikir",
	"mbah | | ...Sebentar. Ada titipan yang sudah terlalu lama Mbah simpan.",
	"cue | beri",
]
const TITIPAN := [
	"mbah | | Keris Urtaman Ketip. Pusaka legenda dari Pekalongan, turun dari eyangnya eyang Mbah.",
	"mbah | | Murkala bisa membalik kata, membalik saksi, membalik ingatan. Bilah ini nggak bisa dia balik.",
	"raka | | Kenapa saya, Mbah?",
	"cue | bicara",
	"mbah | | Karena pertanyaan pertamamu bukan \"apa untungnya buat saya\". Kamu naik ke sini gara-gara ibumu.",
	"fillya | relieved | Terus, kami cari dia di mana?",
	"cue | berdiri",
	"mbah | | Di atas. Di gunung ini. Siang dia ikut keramaian, tapi sarangnya di atas, di tempat yang nggak ada orang buat membantahnya.",
	"mbah | | Naik ke sana, temukan dia, dan bunuh dia dengan keris itu.",
	"mbah | | Satu pesan. Dia nggak akan melawanmu dengan cakar dulu. Dia akan membuatmu merasa kamu yang salah.",
	"mbah | | Kalau sampai situ, jangan percaya kepalamu sendirian. Tanya dia yang berdiri di sampingmu.",
	"fillya | happy | Aku nggak akan ke mana-mana, Rak.",
	"raka | | ...Matur nuwun, Mbah. Kami berangkat.",
	"cue | sembah",
	"mbah | | Sing ati-ati, Le, Nduk. Gusti mberkahi.",
]

var _world: Node
var _player: Player
var _fillya: Node2D
var _started := false

@onready var _dialogue: Node = $Dialogue
@onready var _mbah: Node2D = $"../Mbah"


func _ready() -> void:
	_dialogue.connect(&"cue", func(pose: String) -> void:
		(_mbah.get_node("Sprite") as AnimatedSprite2D).play(StringName(pose)))


func _process(_delta: float) -> void:
	if _started:
		return
	_world = get_tree().get_first_node_in_group(&"world")
	_player = get_tree().get_first_node_in_group(&"player") as Player
	if _world == null or _player == null or bool(_world.get("is_transitioning")):
		return
	_started = true
	_fillya = FILLYA.instantiate() as Node2D
	_fillya.name = "Fillya"
	add_child(_fillya)
	_fillya.call("direct", true)
	var talk := _fillya.get_node_or_null("Talk") as Interactable
	if talk:
		talk.enabled = false
	_dialogue.set("speakers", {
		"fillya": {"name": "Fillya", "node": _fillya, "bust": true},
		"mbah": {"name": "Mbah Surya", "node": _mbah, "head": 18},
	})
	if _world.call("has_flag", DONE):
		_fillya.position = Vector2(FILLYA_X, FLOOR)
		_fillya.call("face", RAKA_X)
		return
	_play()


func _play() -> void:
	_world.call("hold", true)
	_fillya.position = Vector2(_player.position.x + 26.0, FLOOR)
	_fillya.call("go_to", FILLYA_X)
	await _world.call("walk_player", RAKA_X, 38.0)
	while _fillya.call("is_moving"):
		await get_tree().process_frame
	_fillya.call("face", _mbah.position.x)
	_world.call("face_player", _mbah.position.x)
	await _wait(0.8)
	await _say(SALAM)
	await _say(KISAH)
	await _show_keris()
	_world.get_node("Inventory").call("add_item", ITEM)
	_world.call("notice", "Keris Urtaman Ketip masuk ke tas.")
	await _wait(0.8)
	await _say(TITIPAN)
	_world.call("set_flag", DONE)
	_world.call("mission", "Murkala", "Naik ke atas gunung dan akhiri Murkala dengan Keris Urtaman Ketip.")
	_world.call("notice", "Bersambung...")
	_world.call("hold", false)


func _say(lines: Array) -> void:
	var data := DIALOGUE_DATA.new()
	data.lines = PackedStringArray(lines)
	await _dialogue.call("play", data)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


## The keris itself, held up large over the darkened room for a moment.
func _show_keris() -> void:
	var card := CanvasLayer.new()
	card.name = "KartuKeris"
	card.layer = 15
	add_child(card)
	var stage := Control.new()
	stage.size = Vector2(426, 240)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.modulate.a = 0.0
	card.add_child(stage)
	var dark := ColorRect.new()
	dark.size = stage.size
	dark.color = Color(0.03, 0.02, 0.02, 0.78)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(dark)
	var glow := Sprite2D.new()
	var light := GradientTexture2D.new()
	light.gradient = Gradient.new()
	light.gradient.colors = PackedColorArray([Color(1.0, 0.78, 0.36, 0.55), Color(1.0, 0.78, 0.36, 0.0)])
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5, 0.5)
	light.fill_to = Vector2(1.0, 0.5)
	light.width = 230
	light.height = 230
	glow.texture = light
	glow.position = Vector2(213, 104)
	stage.add_child(glow)
	var blade := Sprite2D.new()
	blade.texture = KERIS
	blade.position = Vector2(213, 110)
	blade.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage.add_child(blade)
	var title := PixelStyle.text(Label.new(), PixelStyle.CREAM)
	title.text = "Keris Urtaman Ketip"
	title.position = Vector2(0, 198)
	title.size = Vector2(426, 14)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(title)
	var fade := create_tween().set_parallel()
	fade.tween_property(stage, "modulate:a", 1.0, 0.8)
	fade.tween_property(blade, "position:y", 100.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await fade.finished
	var waited := 0.0
	while waited < 6.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
		glow.modulate.a = 0.8 + 0.2 * sin(waited * 2.4)
		if waited > 0.8 and Input.is_action_just_pressed("dialogue_advance"):
			break
	var out := create_tween()
	out.tween_property(stage, "modulate:a", 0.0, 0.5)
	await out.finished
	card.queue_free()
