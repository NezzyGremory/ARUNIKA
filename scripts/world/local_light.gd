extends PointLight2D
## A light source in the world: a street lamp, a window, a campfire, a lantern, something
## not of this world. Use scenes/objects/local_light.tscn. Every area uses the same kind.
##
## The pool of light is a smooth radial falloff, bright at the heart and fading continuously to
## nothing, drawn with linear filtering so it never shows rings or bands; the art it falls on
## stays nearest-filtered and sharp. Surfaces with a normal map are lit by the height of the
## light. Lamps follow the environment director's lamp level (off by day);
## fires and spirit lights burn whatever the hour. While off it is disabled and costs nothing.

enum Kind { LAMP, FIRE, SPIRIT, WINDOW }

const LIGHT_FROM := 0.4

## What it is, which decides how it lives: lamps and windows by the night, fires flicker,
## spirit light swells slowly.
@export var kind: Kind = Kind.LAMP
## Reach in world pixels. 0 takes it from the texture (scenes built before this existed).
@export var radius: float = 0.0
## Brightness at full strength.
@export var strength: float = 0.8
## Share of the brightness that comes and goes.
@export_range(0.0, 0.5) var variation: float = 0.04
## An old bulb that cuts out now and then. Keep it to one in a place.
@export var flickers: bool = false
## Burns by day too (fires, spirit lights). Lamps and windows are off while it is light.
@export var always_on: bool = false
## Throws shadows from LightOccluder2D nodes. Costly; for a few lights in a place.
@export var casts_shadows: bool = false
## A soft cone of light falling from the source through the air (street lamps, lanterns, a
## window). 0 none.
@export_range(0.0, 1.0) var shaft: float = 0.0
## How far it falls, in pixels; 0 takes 1.1 times the radius.
@export var shaft_length: float = 0.0
## How wide it is at its far end, in pixels; 0 takes the radius.
@export var shaft_width: float = 0.0
## The soft glow in the air around the source: a smooth halo added over what is near,
## following the light's brightness. 0 none. It is part of this
## light, so there is never a separate halo sprite doing the same job.
@export_range(0.0, 1.0) var glow: float = 0.0

var _level: float = 0.0
var _time: float = 0.0
## Set by the environment director when the light is too far from the camera to matter.
var _in_budget := true
var _halo: Sprite2D
## The wide, faint bloom around the halo: a screen-wide blur costs far too much on a weak
## machine, so each bright source carries its own.
var _bloom: Sprite2D
var _quality := 2
var _cone: Sprite2D


func _ready() -> void:
	add_to_group(&"night_light")
	add_to_group(&"local_light")
	_time = global_position.x * 0.13
	if radius <= 0.0 and texture:
		radius = texture.get_width() * 0.5 * texture_scale
	radius = maxf(roundf(radius), 4.0)
	# Normal-mapped surfaces see the light from in front of them, so a flat face still gets
	# most of it and a face turned toward the light gets more (PixelCore's weak normal term).
	if is_zero_approx(height):
		height = clampf(radius * 0.8, 12.0, 160.0)
	texture = pool_texture()
	texture_scale = radius / (POOL_SIZE * 0.5)
	# Light only: the pool is filtered smoothly, whatever the project's default for pixel art.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# The pool lands on whole pixels.
	position = position.round()
	shadow_enabled = casts_shadows
	if casts_shadows:
		shadow_filter = Light2D.SHADOW_FILTER_PCF5
		shadow_filter_smooth = 1.5
		shadow_color = Color(0, 0, 0, 0.55)
	if kind == Kind.FIRE and variation < 0.1:
		variation = 0.16
	if always_on or kind == Kind.FIRE or kind == Kind.SPIRIT:
		always_on = true
		_level = 1.0
	# Every lamp and window glows alike, whether or not its area asked for it.
	if glow <= 0.0 and (kind == Kind.LAMP or kind == Kind.WINDOW):
		glow = DEFAULT_GLOW
	if glow > 0.0:
		_halo = Sprite2D.new()
		_halo.name = "Halo"
		_halo.texture = halo_texture()
		_halo.scale = Vector2.ONE * (radius * 0.8 / (HALO_SIZE * 0.5))
		_halo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_halo.material = add
		add_child(_halo)
		_bloom = Sprite2D.new()
		_bloom.name = "Bloom"
		_bloom.texture = halo_texture()
		_bloom.scale = Vector2.ONE * (radius * 1.9 / (HALO_SIZE * 0.5))
		_bloom.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_bloom.material = _halo.material
		add_child(_bloom)
	if shaft > 0.0:
		var length := maxi(int(shaft_length if shaft_length > 0.0 else radius * 1.1), 8)
		var width := maxi(int(shaft_width if shaft_width > 0.0 else radius), 8)
		_cone = Sprite2D.new()
		_cone.name = "Berkas"
		_cone.texture = cone_texture()
		_cone.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_cone.centered = false
		_cone.scale = Vector2(float(width) / CONE_SIZE.x, float(length) / CONE_SIZE.y)
		_cone.position = Vector2(-width / 2.0, 0.0)
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_cone.material = add
		add_child(_cone)
	set_level(0.0)


## One texture for each of the three shapes, made once and shared: a smooth pool of light, the
## glow around a lit thing, and a cone of light. All are drawn at a fixed high resolution and
## scaled to the light's radius with linear filtering, so the falloff stays continuous at any
## size or window scale, with no rings. A trace of noise (under one level of 8 bits) is baked
## in so the gradient cannot band on the way to the screen.
## The halo given to a lamp or window that was not built with one of its own.
const DEFAULT_GLOW := 0.2
## How strong the wide bloom is next to the halo it surrounds.
const BLOOM_SHARE := 0.3
const POOL_SIZE := 256
const HALO_SIZE := 128
const CONE_SIZE := Vector2i(64, 128)
static var _pool: ImageTexture
static var _glow_disc: ImageTexture
static var _beam: ImageTexture


static func _grain(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = (h ^ (h >> 13)) * 1274126177 & 0x7fffffff
	return (float(h & 0xffff) / 65535.0 - 0.5) / 255.0


## The pool: bright heart, long smooth shoulder, exactly zero at the rim.
static func pool_texture() -> ImageTexture:
	if _pool:
		return _pool
	var image := Image.create(POOL_SIZE, POOL_SIZE, false, Image.FORMAT_RGBA8)
	var half := POOL_SIZE * 0.5
	for y in POOL_SIZE:
		for x in POOL_SIZE:
			var d := Vector2(x + 0.5 - half, y + 0.5 - half).length() / half
			var v := exp(-4.4 * d * d) * smoothstep(1.0, 0.62, d)
			v = clampf(v + _grain(x, y), 0.0, 1.0)
			image.set_pixel(x, y, Color(v, v, v, 1.0))
	_pool = ImageTexture.create_from_image(image)
	return _pool


## The glow in the air around a light.
static func halo_texture() -> ImageTexture:
	if _glow_disc:
		return _glow_disc
	var image := Image.create(HALO_SIZE, HALO_SIZE, false, Image.FORMAT_RGBA8)
	var half := HALO_SIZE * 0.5
	for y in HALO_SIZE:
		for x in HALO_SIZE:
			var d := Vector2(x + 0.5 - half, y + 0.5 - half).length() / half
			var v := pow(maxf(1.0 - d, 0.0), 2.6)
			v = clampf(v + _grain(x, y), 0.0, 1.0)
			image.set_pixel(x, y, Color(1, 1, 1, v))
	_glow_disc = ImageTexture.create_from_image(image)
	return _glow_disc


## A cone of light, narrow at the top, widening and fading as it falls.
static func cone_texture() -> ImageTexture:
	if _beam:
		return _beam
	var image := Image.create(CONE_SIZE.x, CONE_SIZE.y, false, Image.FORMAT_RGBA8)
	for y in CONE_SIZE.y:
		var t := float(y) / float(CONE_SIZE.y)
		var half := lerpf(0.06, 1.0, t) * CONE_SIZE.x * 0.5
		for x in CONE_SIZE.x:
			var side := absf(x + 0.5 - CONE_SIZE.x * 0.5) / half
			var v := 0.0
			if side < 1.0:
				v = pow(1.0 - t, 1.3) * pow(1.0 - side * side, 1.6)
			image.set_pixel(x, y, Color(1, 1, 1, clampf(v + _grain(x, y), 0.0, 1.0)))
	_beam = ImageTexture.create_from_image(image)
	return _beam


func set_level(lamps: float) -> void:
	if not always_on:
		_level = clampf((lamps - LIGHT_FROM) / (1.0 - LIGHT_FROM), 0.0, 1.0)
	_apply()


## Called by the environment director's light budget.
func set_in_budget(inside: bool) -> void:
	if inside != _in_budget:
		_in_budget = inside
		_apply()


func _apply() -> void:
	enabled = _level > 0.01 and _in_budget
	set_process(enabled)
	energy = strength * _level
	_show_halo()


## Set by the environment director: 0 low, 1 medium, 2 high. Shadows only on high; the halo and
## the shaft are left out on low.
func set_quality(quality: int) -> void:
	if quality == _quality:
		return
	_quality = quality
	shadow_enabled = casts_shadows and quality >= 2
	_show_halo()


func _show_halo() -> void:
	if _cone:
		_cone.visible = enabled and _quality >= 1
		_cone.modulate = Color(color, shaft * minf(energy / maxf(strength, 0.01), 1.3))
	if _bloom:
		_bloom.visible = enabled and _quality >= 1
		_bloom.modulate = Color(color, glow * BLOOM_SHARE * minf(energy / maxf(strength, 0.01), 1.3))
	if _halo:
		_halo.visible = enabled and _quality >= 1
		_halo.modulate = Color(color, glow * minf(energy / maxf(strength, 0.01), 1.3))


func _process(delta: float) -> void:
	_time += delta
	var now := 1.0
	match kind:
		Kind.FIRE:
			# Two quick flickers over a slow breath: never the same twice in a row.
			now = 1.0 + (sin(_time * 9.3) * 0.5 + sin(_time * 15.7 + 1.3) * 0.3 + sin(_time * 2.1) * 0.6) / 1.4 * variation
		Kind.SPIRIT:
			now = 1.0 + sin(_time * 0.8) * variation
		_:
			now = 1.0 + sin(_time * 1.7) * variation
			# A short double blink every eleven seconds.
			if flickers and fmod(_time, 11.0) < 0.5 and int(fmod(_time, 11.0) * 12.0) % 3 == 0:
				now = 0.25
	energy = strength * _level * now
	_show_halo()
