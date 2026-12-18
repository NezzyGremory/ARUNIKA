shader_type canvas_item;
// Rings spreading across a puddle where drops land, in whole pixels. The texture is the
// puddle itself; only its own pixels are touched.

uniform float seed = 0.0;
uniform vec3 ring : source_color = vec3(0.86, 0.91, 0.95);
uniform float rings = 3.0;
// The puddle's rectangle in the sprite's own pixels, for a puddle cut out of a bigger sheet.
// Left at zero, the whole texture is the puddle.
uniform vec4 area = vec4(0.0);

varying vec2 local;

float hash(float n) {
	return fract(sin(n * 91.3458) * 47453.5453);
}

void vertex() {
	local = VERTEX;
}

void fragment() {
	// COLOR already holds the picture and the sprite's own tint.
	vec4 base = COLOR;
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 p = floor(UV * size);
	if (area.z > 0.0) {
		size = area.zw;
		p = floor(local - area.xy);
	}
	float add = 0.0;
	for (int i = 0; i < 3; i++) {
		if (float(i) >= rings) {
			break;
		}
		float id = float(i) + seed * 7.0;
		float t = TIME / (2.2 + hash(id) * 2.4) + hash(id + 3.0);
		float n = floor(t);
		float ph = fract(t);
		vec2 c = vec2(floor(size.x * (0.2 + 0.6 * hash(id + n * 1.7))), floor(size.y * 0.5));
		float rad = ph * (3.0 + hash(id + n) * 7.0);
		vec2 d = vec2(p.x - c.x, (p.y - c.y) * 3.2);
		add = max(add, step(abs(length(d) - rad), 0.75) * (1.0 - ph));
	}
	// A short glint sliding along the surface.
	float glint = step(0.93, sin((p.x + p.y * 5.0) * 0.21 - TIME * 1.6 + seed * 20.0)) * 0.3;
	COLOR = vec4(mix(base.rgb, ring, max(add * 0.75, glint)), base.a);
}
