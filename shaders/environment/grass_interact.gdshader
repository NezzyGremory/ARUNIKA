shader_type canvas_item;
// Grass that sways in the wind and bends when someone walks through it. Put it on a Sprite2D
// whose art (or region of an atlas) is a clump of grass standing on its bottom row.
// grass_pusher.gd works the bend out for each sprite, as a spring, and sets "push"; this
// shader only lays the rows over by it. Rows move in whole pixels, so the art stays crisp.

// Read by grass_pusher.gd: how near a character must come, in pixels, to bend the grass,
// how far the tips go over at most, and how close it must be vertically.
uniform float push_range = 24.0;
uniform float max_bend = 6.0;
uniform float vertical_range = 20.0;
// Kept for older scenes; the spring lives in grass_pusher.gd now.
uniform float stiffness = 4.0;
// Where the grass is rooted, as a fraction of the piece's height (0 top, 1 bottom).
uniform float root_line = 0.85;
// Wind, set by the environment director.
uniform float wind : hint_range(0.0, 3.0) = 1.0;
// Wind sway at the tips, in pixels, and how fast it goes.
uniform float wind_sway = 2.0;
uniform float wind_speed = 1.4;
// Bend at the tips, in pixels, signed: set every frame by grass_pusher.gd.
uniform float push = 0.0;
// Where the piece lies in its texture (left, top, right, bottom as fractions), for a region
// of an atlas. The whole texture if left alone.
uniform vec4 cell = vec4(0.0, 0.0, 1.0, 1.0);
// Pixels added at both sides so leaning tips are not cut off (world pixels).
uniform float margin = 0.0;
// Texels of the art per world pixel: 1 for pixel art, which moves in whole pixels so it stays
// crisp; more for art painted at a higher resolution, which glides.
uniform float texels = 1.0;
// Old interface: the character's position. Unused by the shader now.
uniform float char_x = -9999.0;
uniform float char_y = -9999.0;

varying float world_x;
// 1 when the texture runs left to right on screen, -1 when the sprite is flipped.
varying float facing;

void vertex() {
	float across = (UV.x - cell.x) / max(cell.z - cell.x, 0.00001);
	float uv_side = across < 0.5 ? -1.0 : 1.0;
	// Sprites made by the area builders are centred on x = 0 (offset of half their width).
	float side = VERTEX.x < 0.0 ? -1.0 : 1.0;
	facing = uv_side * side;
	VERTEX.x += side * margin * texels;
	UV.x += uv_side * margin * texels * TEXTURE_PIXEL_SIZE.x;
	world_x = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).x;
}

void fragment() {
	vec2 local = (UV - cell.xy) / max(cell.zw - cell.xy, vec2(0.00001));
	float height = clamp((root_line - local.y) / max(root_line, 0.001), 0.0, 1.0);
	float lift = height * height;
	float breeze = (sin(TIME * wind_speed + world_x * 0.08) * 0.7
			+ sin(TIME * wind_speed * 2.3 + world_x * 0.21 + local.y * 2.0) * 0.3) * wind_sway * wind;
	float shift = (breeze + push) * lift;
	shift = round(shift * texels);
	vec2 uv = vec2(UV.x - shift * facing * TEXTURE_PIXEL_SIZE.x, UV.y);
	vec4 colour = texture(TEXTURE, uv);
	NORMAL_MAP = texture(NORMAL_TEXTURE, uv).rgb;
	// Nothing from outside the piece: not the neighbour in the atlas, not the margin.
	colour.a *= step(cell.x, uv.x) * step(uv.x, cell.z);
	COLOR = colour * COLOR;
}
