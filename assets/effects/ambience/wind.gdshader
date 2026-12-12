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
// Where the piece lies across its texture, so a swaying crown never shows its neighbour.
uniform vec2 columns = vec2(0.0, 1.0);

varying vec2 local;
varying float world_x;
varying vec4 tint;

void vertex() {
	// Room at both sides for the crown to swing into.
	float side = sign(VERTEX.x);
	float room = ceil(bend + flutter);
	VERTEX.x += side * room;
	UV.x += side * room * TEXTURE_PIXEL_SIZE.x;
	local = VERTEX;
	world_x = MODEL_MATRIX[3].x;
	tint = COLOR;
}

float alpha_at(sampler2D picture, vec2 uv) {
	return (uv.x < columns.x || uv.x > columns.y) ? 0.0 : texture(picture, uv).a;
}

void fragment() {
	float height = -local.y;
	float lift = smoothstep(crown_from, tree_height, height);
	// A slow swell with a lighter gust on it, travelling along the street.
	float gust = 0.7 * sin(TIME * 1.1 - world_x * 0.012) + 0.3 * sin(TIME * 2.3 - world_x * 0.03);
	float ripple = sin(height * 0.16 + local.x * 0.11 - TIME * 3.2);
	float shift = gust * bend * sqrt(lift) + ripple * flutter * lift;
	vec2 uv = UV - vec2(shift * TEXTURE_PIXEL_SIZE.x, 0.0);
	vec4 colour = vec4(texture(TEXTURE, uv).rgb, alpha_at(TEXTURE, uv));
	if (silhouette) {
		vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x * 1.5, 0.0);
		vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y * 3.0);
		float soft = alpha_at(TEXTURE, uv) * 2.0 + alpha_at(TEXTURE, uv + dx) + alpha_at(TEXTURE, uv - dx)
				+ alpha_at(TEXTURE, uv + dy) + alpha_at(TEXTURE, uv - dy);
		colour = vec4(0.07, 0.05, 0.18, soft / 6.0);
	}
	COLOR = colour * tint;
}
