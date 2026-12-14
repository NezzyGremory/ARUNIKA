shader_type canvas_item;
// Lamps and windows that shine in a picture, found by their exact palette colours, so the art
// needs no second layer. Painted lights brighten with the night; dark panes are lit house by
// house, each at its own moment. The rest of the picture is untouched.

// 0 by day, 1 at night.
uniform float level : hint_range(0.0, 1.0) = 0.0;
// The CanvasModulate colour of the moment: what shines is divided by it, so it stays bright.
uniform vec4 ambient = vec4(1.0);
// Palette colours of things that give light.
uniform vec4 lights[4] : source_color;
uniform int light_count = 0;
// Palette colours of dark glass.
uniform vec4 panes[6] : source_color;
uniform int pane_count = 0;
uniform vec4 lit : source_color = vec4(0.96, 0.78, 0.46, 1.0);
// Left edges of the houses in the picture, in its pixels, in rising order.
uniform float houses[12];
uniform int house_count = 0;
// Share of the houses with somebody home.
uniform float at_home : hint_range(0.0, 1.0) = 0.75;
// Shading from the foot of a building to its roof, so walls do not read flat. 0 for none.
uniform float depth_shade : hint_range(0.0, 1.0) = 0.0;
// Where the ground is, in the sprite's own pixels: 0 when its origin is at its foot.
uniform float ground = 0.0;
// Shade thrown over the whole place by what stands opposite: opaque where the sun does not
// reach. As large as the area, one pixel to one. 0 for none.
uniform sampler2D roof_mask : filter_nearest, repeat_disable;
uniform float roof_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec3 roof_shade = vec3(0.62, 0.64, 0.84);
uniform vec3 roof_sun = vec3(1.2, 1.1, 0.9);

varying vec4 tint;
varying vec2 place;
varying float across;
varying vec2 world;

void vertex() {
	tint = COLOR;
	place = VERTEX;
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	across = world.x;
}

bool same(vec3 a, vec3 b) {
	vec3 d = abs(a - b);
	return max(d.r, max(d.g, d.b)) < 0.006;
}

void fragment() {
	vec4 colour = texture(TEXTURE, UV);
	bool shining = false;
	if (level > 0.0 && colour.a > 0.5) {
		vec3 shade = max(ambient.rgb, vec3(0.1));
		for (int i = 0; i < light_count; i++) {
			if (same(colour.rgb, lights[i].rgb)) {
				colour.rgb = mix(colour.rgb, colour.rgb * 1.1 / shade, level);
				shining = true;
				break;
			}
		}
		for (int i = 0; i < pane_count; i++) {
			if (same(texture(TEXTURE, UV).rgb, panes[i].rgb)) {
				float house = 0.0;
				for (int h = 0; h < house_count; h++) {
					house += step(houses[h], UV.x / TEXTURE_PIXEL_SIZE.x);
				}
				float who = fract(sin(house * 12.9898 + 4.1) * 43758.5453);
				float on = step(who, at_home) * step(0.25 + who * 0.7, level);
				// Keep the painted streaks on the glass: lighter panes shine more.
				float sheen = 0.72 + 0.6 * dot(colour.rgb, vec3(0.333));
				colour.rgb = mix(colour.rgb, lit.rgb * sheen / shade, on);
				shining = on > 0.5;
				break;
			}
		}
	}
	if (depth_shade > 0.0 && !shining) {
		vec2 pixel = floor(place);
		// Whole steps with a checker between them, as a painter would lay them.
		float step_dither = mod(pixel.x + pixel.y, 2.0) * 3.0;
		float height = floor((ground - pixel.y + step_dither) / 6.0) * 6.0;
		float up = smoothstep(0.0, 108.0, height);
		// Cool and deep near the ground, warm where the sky and the lamps reach.
		vec3 wash = mix(vec3(0.66, 0.64, 0.86), vec3(1.2, 1.09, 0.96), up);
		wash *= mix(0.82, 1.0, smoothstep(0.0, 12.0, height));
		// Slow bands of shade, as thin cloud passes the moon or the sun.
		float cloud = sin(across * 0.021 + TIME * 0.22) + sin(across * 0.008 - TIME * 0.13);
		wash *= 1.0 - 0.07 * smoothstep(0.2, 1.6, cloud);
		colour.rgb *= mix(vec3(1.0), wash, depth_shade);
	}
	if (roof_strength > 0.0) {
		float covered = texture(roof_mask, (floor(world) + 0.5) / vec2(textureSize(roof_mask, 0))).a;
		colour.rgb *= mix(vec3(1.0), mix(roof_sun, roof_shade, covered), roof_strength);
	}
	COLOR = colour * tint;
}
