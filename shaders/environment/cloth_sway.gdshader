shader_type canvas_item;
// Cloth in a light breeze. Hung from above (a banner) its foot swings; fixed at the side
// (a pennant on a pole) its free edge ripples. The fixed edge never moves, so poles and
// nails stay put. Whole game pixels only, and never past the piece's own cell on the sheet.

// Size of the piece in game pixels.
uniform vec2 size = vec2(20.0, 52.0);
// Top left corner of the piece, measured from its node.
uniform vec2 corner = vec2(-10.0, -52.0);
// On: fixed along the left side. Off: fixed along the top.
uniform bool from_side = false;
// Pixels from the fixed edge that do not move.
uniform float fixed_pixels = 4.0;
uniform float sway = 2.0;
uniform float speed = 2.0;
// Strength of the wind, set by the area.
uniform float wind : hint_range(0.0, 3.0) = 1.0;
// How strongly folds lighten and darken the cloth.
uniform float folds : hint_range(0.0, 0.3) = 0.1;
// The piece's cell on its texture, as from.xy and to.xy.
uniform vec4 cell = vec4(0.0, 0.0, 1.0, 1.0);

varying vec2 local;
varying float world_x;
varying vec4 tint;

void vertex() {
	local = VERTEX - corner;
	world_x = MODEL_MATRIX[3].x;
	tint = COLOR;
}

void fragment() {
	// In steps of four pixels, so hems and outlines move as one instead of fraying.
	float along = floor((from_side ? local.x : local.y) / 4.0) * 4.0;
	float span = from_side ? size.x : size.y;
	float loose = clamp((along - fixed_pixels) / max(span - fixed_pixels, 1.0), 0.0, 1.0);
	float wave = sin(TIME * speed - along * (from_side ? 0.45 : 0.09) - world_x * 0.02);
	float shift = floor(wave * sway * wind * loose + 0.5);
	vec2 uv = UV - (from_side ? vec2(0.0, shift) : vec2(shift, 0.0)) * TEXTURE_PIXEL_SIZE;
	vec4 colour = texture(TEXTURE, uv);
	colour.a *= step(cell.x, uv.x) * step(uv.x, cell.z) * step(cell.y, uv.y) * step(uv.y, cell.w);
	colour.rgb *= 1.0 + folds * loose * floor(wave * 2.0 + 0.5) * 0.5;
	COLOR = colour * tint;
}
