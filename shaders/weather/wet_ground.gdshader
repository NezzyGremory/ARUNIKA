shader_type canvas_item;
render_mode unshaded;
// Rain on the street, a little at a time: the pavement only darkens and glints, puddles gather
// on the road and spread with `water`, mirroring what stands above with rings where drops
// land. Put it on a ColorRect whose top edge is the line the feet stand on, drawn after the
// ground and before people. Unshaded: the screen it reads already has the light of the hour.

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest, repeat_disable;
// Size of the rect in game pixels.
uniform vec2 size = vec2(1536.0, 40.0);
uniform vec4 damp : source_color = vec4(0.55, 0.62, 0.8, 1.0);
uniform vec4 sheen : source_color = vec4(0.82, 0.9, 1.0, 1.0);
// Set by the weather.
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform float rain : hint_range(0.0, 1.0) = 0.0;
uniform float water : hint_range(0.0, 1.0) = 0.0;
// Rows of pavement under the feet that never pool.
uniform float pavement = 9.0;

varying vec2 local;

void vertex() {
	local = UV * size;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5453);
}

// Smooth noise, for puddle shapes.
float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x),
			mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 pixel = floor(local) + 0.5;
	vec2 unit = vec2(dFdx(SCREEN_UV.x) / dFdx(local.x), dFdy(SCREEN_UV.y) / dFdy(local.y));
	// The mirror: rows further down the ground show things higher up, shaken by the water.
	float wobble = floor(sin(pixel.y * 1.7 + pixel.x * 0.11 + TIME * 2.3) * (0.7 + rain) + 0.5);
	vec2 wanted = vec2(pixel.x + wobble, -pixel.y * 1.8);
	vec3 above = texture(screen_texture, SCREEN_UV + (wanted - local) * unit).rgb;
	vec3 below = texture(screen_texture, SCREEN_UV).rgb;

	// Puddles gather in the low spots of the road and spread as the water rises.
	float low = noise(pixel / vec2(34.0, 6.0)) * 0.75 + noise(pixel / vec2(11.0, 3.0)) * 0.25;
	float level = mix(0.0, 0.56, water);
	float puddle = step(1.0 - level, low) * step(pavement, pixel.y) * step(0.02, water);
	// A pale rim where a puddle meets the dry stone.
	float rim = puddle * (1.0 - step(1.0 - level + 0.035, low));
	vec3 damp_stone = below * mix(vec3(1.0), damp.rgb, 0.45);
	float bright = max(max(above.r, above.g), above.b);
	vec3 lamps = above * smoothstep(0.65, 1.0, bright);
	vec3 pool = mix(below * damp.rgb, above, 0.55) + lamps * 0.3;
	vec3 colour = mix(damp_stone + lamps * 0.12, pool, puddle);
	colour += sheen.rgb * rim * 0.16;

	// Glints sliding along, and a wet line where the feet are.
	float lane = hash(vec2(floor((pixel.x + TIME * 7.0 + pixel.y * 3.0) / 7.0), pixel.y));
	colour += sheen.rgb * step(0.95, lane) * (0.1 + 0.12 * sin(TIME * 3.0 + lane * 60.0));

	vec2 cell = floor(pixel / vec2(11.0, 5.0));
	float beat = fract(TIME * 2.2 + hash(cell));
	vec2 from_drop = (pixel - (cell + 0.5) * vec2(11.0, 5.0)) * vec2(1.0, 2.4);
	float ring = step(abs(length(from_drop) - beat * 6.0), 0.7) * (1.0 - beat) * step(hash(cell + 4.0), rain * 0.8);
	colour += sheen.rgb * ring * 0.45 * puddle;

	COLOR = vec4(colour, smoothstep(0.0, 0.3, wetness));
}
