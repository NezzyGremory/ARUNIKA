extends "res://scripts/cinematic/market_walk.gd"
## Through Pasar Arunika with his sister. It is the road's walk again, as far as the following,
## the places where she speaks and the remarks she makes go; only the settings differ. It runs
## while the world has the flag "market_reached" and not yet "market_toured". The words are in
## resources/dialogue/pasar. At the far end she says her last piece and is left to wander with
## him; nothing is forced after that, and the clock stays at sunset while he is in the market.

const TOURED := &"market_toured"
const MARKET_BEATS := [[250.0, "gerbang"], [560.0, "batik"], [900.0, "jajan"], [1180.0, "kuliner"], [1680.0, "harian"], [2060.0, "sanggar"]]
const MARKET_REMARKS := [
	"Mas, lampionnya bagus-bagus, ya.",
	"Wangi gorengan, Mas...",
	"Mas, itu kainnya goyang-goyang kena angin!",
	"Ramai sekali. Aku nggak boleh lepas, ya?",
	"Mas, nanti kita lewat jajanan lagi, ya?",
	"Hihi, bapak itu lucu, ngomongnya kenceng.",
	"Mas, itu ada kucing di bawah meja!",
]
const MARKET_END_X := 2330.0


func _configure() -> void:
	flag = &"market_reached"
	done_flag = TOURED
	talks_dir = "res://resources/dialogue/pasar/"
	beats = MARKET_BEATS
	end_x = MARKET_END_X
	remarks = MARKET_REMARKS


func _begin(world: Node) -> void:
	super(world)
	world.call("mission", "Pasar Arunika", "Keliling sesukamu. Ajak Adik, atau bicara dengan para pedagang.")


## The last of her words: she is tired and asks to go home, and he agrees. Then the evening ends
## in a cut to black and the next morning (morning_call.gd, which outlives the market).
func _arrive(world: Node) -> void:
	_talking = true
	await _say(world, "penutup")
	told.append("penutup")
	arrived = true
	world.call("set_flag", TOURED)
	var morning := (load("res://scripts/cinematic/morning_call.gd") as GDScript).new() as Node
	morning.name = "MorningCall"
	world.add_child(morning)
	morning.call("play", world)
