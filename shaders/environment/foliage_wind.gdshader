shader_type canvas_item;
// A breeze through a tree standing on its local origin: the higher the leaf, the further it
// leans, with a soft ripple running through the crown. Offsets are not rounded, so at the
// window's resolution the leaves glide instead of hopping. Trunks stay put. With
// "silhouette" on it draws the outline flat, dark and soft-edged, for the shadow.

uniform float crown_from = 45.0;
uniform float tree_height = 140.0;
uniform float bend = 5.0;
uniform float flutter = 1.0;
uniform bool silhouette = false;
// Strength of the wind, set by the area: 0 is still air, 1 as authored, 2 a storm.
uniform float wind : hint_range(0.0, 3.0) = 1.0;
uniform float speed = 1.0;
// Seconds ahead of its neighbours, on top of what its place in the world gives.
uniform float phase = 0.0;
// Where the ground is, below the node's origin: 0 for a tree standing on it.
uniform float base = 0.0;
// For a strip that repeats sideways, such as a parallax layer of grass.
uniform bool wraps = false;
// Where the piece lies across its texture, so a swaying crown never shows its neighbour.
uniform vec2 columns = vec2(0.0, 1.0);

varying vec2 local;
varying float world_x;
varying vec4 tint;

void vertex() {
	// Room at both sides for the crown to swing into.
	float side = wraps ? 0.0 : sign(VERTEX.x);
	float room = ceil((bend + flutter) * max(wind, 1.0));
	VERTEX.x += side * room;
	UV.x += side * room * TEXTURE_PIXEL_SIZE.x;
	local = VERTEX;
	world_x = MODEL_MATRIX[3].x;
	tint = COLOR;
}

// 1 inside the piece, 0 over its neighbours on the sheet.
float inside(vec2 uv) {
	return step(columns.x, uv.x) * step(uv.x, columns.y);
}

void fragment() {
	float time = TIME * speed + phase;
	float height = base - local.y;
	float lift = smoothstep(crown_from, tree_height, height);
	// A slow swell with a lighter gust on it, travelling along the street.
	float gust = 0.7 * sin(time * 1.1 - world_x * 0.012) + 0.3 * sin(time * 2.3 - world_x * 0.03);
	float ripple = sin(height * 0.16 + local.x * 0.11 - time * 3.2);
	float shift = (gust * bend * sqrt(lift) + ripple * flutter * lift) * wind;
	vec2 uv = UV - vec2(shift * TEXTURE_PIXEL_SIZE.x, 0.0);
	if (wraps) {
		uv.x = fract(uv.x);
	}
	vec4 colour = vec4(texture(TEXTURE, uv).rgb, texture(TEXTURE, uv).a * inside(uv));
	// The normal map sways with the leaves.
	NORMAL_MAP = texture(NORMAL_TEXTURE, uv).rgb;
	if (silhouette) {
		vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x * 1.5, 0.0);
		vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y * 3.0);
		float soft = texture(TEXTURE, uv).a * inside(uv) * 2.0 + texture(TEXTURE, uv + dx).a * inside(uv + dx) + texture(TEXTURE, uv - dx).a * inside(uv - dx)
				+ texture(TEXTURE, uv + dy).a * inside(uv + dy) + texture(TEXTURE, uv - dy).a * inside(uv - dy);
		colour = vec4(0.07, 0.05, 0.18, soft / 6.0);
	}
	COLOR = colour * tint;
}
