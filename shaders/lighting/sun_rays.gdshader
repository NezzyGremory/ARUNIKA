shader_type canvas_item;
render_mode blend_add, unshaded;
// The light of a low, big sun over the whole picture. Mostly round: a bloom that spreads from the
// sun in smooth rings, a hot ring of haze close in, and underneath it a few very broad, soft
// shafts that drift slowly, so the light has a direction without turning into spikes. Put it on a
// ColorRect the size of the screen inside a CanvasLayer, so it stays where the sun is in the sky.
// In whole steps with an ordered dither, like the rest of the picture.

uniform vec2 size = vec2(426.0, 240.0);
// Where the sun is, in game pixels from the top left of the screen.
uniform vec2 origin = vec2(112.0, 88.0);
uniform vec4 tint : source_color = vec4(1.0, 0.84, 0.52, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.4;
// How far the light carries, in pixels.
uniform float reach = 330.0;
// How much of the light is in shafts rather than in the round bloom.
uniform float shafts : hint_range(0.0, 1.0) = 0.25;
uniform float shimmer = 0.12;
uniform float levels = 12.0;

float bayer(vec2 pixel) {
	float table[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	vec2 q = mod(pixel, 4.0);
	return table[int(q.y) * 4 + int(q.x)] / 16.0;
}

void fragment() {
	vec2 pixel = floor(UV * size) + 0.5;
	vec2 d = pixel - origin;
	float r = length(d);
	float a = atan(d.y, d.x);
	float t = TIME * shimmer;
	// Round light: a tight core, a wide bloom and a faint, very wide veil.
	float core = exp(-pow(r / 34.0, 1.4));
	float bloom = exp(-r / 80.0) * 0.42;
	float veil = exp(-r / (reach * 0.55)) * 0.22;
	// Broad shafts: four or five wide lobes, never thin.
	float lobe = sin(a * 5.0 + sin(a * 2.0 + t * 2.0) * 1.1 + t) * 0.5 + 0.5;
	lobe = smoothstep(0.2, 1.0, lobe);
	float shaft = lobe * exp(-r / (reach * 0.5)) * smoothstep(8.0, 70.0, r);
	float v = (core * 0.9 + bloom + veil) * (1.0 - shafts) + (core * 0.5 + bloom * 0.5 + shaft * 1.1) * shafts;
	v = clamp(v * strength, 0.0, 1.0);
	v = floor(v * levels + bayer(pixel) * 0.999) / levels;
	COLOR = vec4(tint.rgb, v);
}
