class_name PixelStyle
extends RefCounted
## The shared look of the in-game UI: pixel font, wooden frames and small pieces.

const DIR := "res://assets/ui/pixel/"
const CREAM := Color("f6ead0")
const GOLD := Color("f2c45a")
const INK := Color("1b1424")


static func box(file: String, margin: int, content: Vector4 = Vector4.ZERO) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = load(DIR + file + ".png") as Texture2D
	style.set_texture_margin_all(margin)
	style.content_margin_left = content.x
	style.content_margin_top = content.y
	style.content_margin_right = content.z
	style.content_margin_bottom = content.w
	return style


static func text(label: Label, colour: Color = CREAM, shadow: bool = true) -> Label:
	label.add_theme_font_override("font", load(DIR + "pixel_font.fnt") as Font)
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_constant_override("line_spacing", 1)
	if shadow:
		label.add_theme_color_override("font_shadow_color", INK)
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


static func picture(texture: Texture2D, rect: Rect2) -> TextureRect:
	var picture_rect := TextureRect.new()
	picture_rect.texture = texture
	picture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture_rect.position = rect.position
	picture_rect.size = rect.size
	picture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return picture_rect


## Head and shoulders cut from a character's first idle frame.
static func portrait(frame: AtlasTexture, head: Rect2) -> AtlasTexture:
	var cut := AtlasTexture.new()
	cut.atlas = frame.atlas
	cut.region = Rect2(frame.region.position + head.position, head.size)
	return cut


static func raka_portrait() -> AtlasTexture:
	var cut := AtlasTexture.new()
	cut.atlas = load("res://assets/characters/raka/exports/raka_sheet.png") as Texture2D
	cut.region = Rect2(12, 11, 24, 24)
	return cut
