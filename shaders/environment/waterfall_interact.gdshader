shader_type canvas_item;
render_mode unshaded;

// Water runs downward in broad, stepped bands. GrassPusher adds a small horizontal spring
// near the foot of the falls; the lower rows take more of that movement than the crest.
uniform float push_range = 72.0;
uniform float max_bend = 5.0;
uniform float vertical_range = 26.0;
uniform float push = 0.0;
uniform float texels = 1.0;
uniform float flow_speed = 2.0;
uniform float band_strength : hint_range(0.0, 0.3) = 0.1;
uniform float outline_strength : hint_range(0.0, 1.0) = 0.55;
uniform vec4 outline_colour : source_color = vec4(0.08, 0.12, 0.23, 1.0);
uniform vec4 foam_colour : source_color = vec4(0.78, 0.92, 0.98, 1.0);

// The environment director updates these two uniforms just like the shared emissive shader.
uniform vec4 ambient = vec4(1.0);
uniform float emissive = 1.0;
uniform float gain = 0.55;
uniform float from_luma = 0.62;

void fragment() {
	float down = clamp(UV.y, 0.0, 1.0);
	float lower_flow = smoothstep(0.02, 1.0, down);
	float bands = sin(UV.y * 44.0 - TIME * flow_speed + sin(UV.x * 9.0) * 1.2);
	float cross_current = sin(UV.y * 13.0 - TIME * 0.8 + UV.x * 21.0) * 0.35;
	float shove = push * lower_flow * lower_flow;
	float drift = bands * 0.32 + cross_current + shove;
	float texel_shift = round(drift * texels);
	vec2 uv = vec2(UV.x - texel_shift * TEXTURE_PIXEL_SIZE.x, UV.y);
	vec4 albedo = texture(TEXTURE, uv) * COLOR;

	// A one-texel dark edge keeps the silhouette crisp while the stream moves.
	vec2 px = TEXTURE_PIXEL_SIZE * texels;
	float nearby_alpha = min(min(texture(TEXTURE, uv + vec2(px.x, 0.0)).a,
		texture(TEXTURE, uv - vec2(px.x, 0.0)).a),
		min(texture(TEXTURE, uv + vec2(0.0, px.y)).a,
		texture(TEXTURE, uv - vec2(0.0, px.y)).a));
	float rim = step(0.01, albedo.a) * (1.0 - step(0.01, nearby_alpha));
	vec3 colour = mix(albedo.rgb, outline_colour.rgb, rim * outline_strength);

	// Light-catching horizontal bands and broken foam where the fall meets the river.
	colour *= 1.0 + bands * band_strength;
	float foam_zone = smoothstep(0.78, 1.0, down);
	float foam_line = smoothstep(0.46, 0.86,
		0.5 + 0.5 * sin(UV.x * 110.0 + sin(UV.x * 28.0 + TIME) * 2.5));
	colour = mix(colour, foam_colour.rgb, foam_zone * foam_line * 0.2);

	float luma = dot(colour, vec3(0.299, 0.587, 0.114));
	float glows = step(from_luma, luma) * clamp(emissive * gain, 0.0, 1.5);
	vec3 lit = colour * mix(vec3(1.0), 1.0 / max(ambient.rgb, vec3(0.08)), min(glows, 1.0));
	lit *= 1.0 + max(glows - 1.0, 0.0);
	COLOR = vec4(lit, albedo.a);
}
