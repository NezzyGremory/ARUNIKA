extends Resource
## How one area looks and feels through the day. Set it as `profile` on the area's root;
## the environment director does the rest. See docs/ENVIRONMENT_RENDERING.md.

const Atmosphere := preload("res://scripts/world/atmosphere.gd")
## [hour, part of the day]: the light rests between two equal entries and changes between
## two different ones.
const DAY := [[0.0, &"night"], [4.5, &"night"], [6.5, &"morning"], [9.0, &"morning"], [11.5, &"afternoon"],
		[14.5, &"afternoon"], [16.75, &"golden"], [17.5, &"golden"], [19.25, &"night"], [24.0, &"night"]]

@export_group("Light")
## Any left empty borrows from the others, so a room with one light needs only one.
@export var morning: Atmosphere
@export var afternoon: Atmosphere
@export var golden: Atmosphere
@export var night: Atmosphere
@export_group("Wind")
## 0 still air, 1 a breeze.
@export_range(0.0, 3.0) var wind: float = 1.0
## Pixels per second.
@export_range(0.0, 40.0) var cloud_speed: float = 3.0
@export_group("Weather")
## Kinds allowed here, the first being the usual one: clear, cloudy, light_rain, heavy_rain.
## Empty for indoors, where there is no weather.
@export var weathers: Array[StringName] = [&"clear"]
@export_group("Particles")
## How visible the dust in the air is.
@export_range(0.0, 1.0) var dust: float = 1.0
@export var dust_colour: Color = Color.WHITE


## The light at a moment, in minutes since midnight. Null when none is set.
func light_at(minutes: float) -> Atmosphere:
	var hour := minutes / 60.0
	for i in range(1, DAY.size()):
		if hour <= DAY[i][0]:
			var from := _light(DAY[i - 1][1])
			var to := _light(DAY[i][1])
			if from == null or from == to:
				return from
			var amount := inverse_lerp(DAY[i - 1][0], DAY[i][0], hour)
			return from.mixed(to, smoothstep(0.0, 1.0, amount)) as Atmosphere
	return _light(&"night")


func _light(part: StringName) -> Atmosphere:
	for light: Atmosphere in [get(part), golden, afternoon, morning, night]:
		if light:
			return light
	return null
