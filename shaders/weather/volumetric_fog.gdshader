shader_type canvas_item;
render_mode unshaded;
// Fog with depth to it: banks of noise rolling over each other, heavier towards the ground,
// with slow shafts of paler air through it, and lit from inside when lightning strikes.
// Put it on a ColorRect that stays in front of the camera.
// Optional beam pattern adapted from PixelCore's shafts pass:
// https://github.com/xikhar/pixelcore/blob/main/skills/pixelcore/assets/engine/gfx/passes/shafts.js
// MIT License, Copyright (c) 2026 Shikhar
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

uniform vec2 size = vec2(520.0, 150.0);
uniform float scroll = 0.0;
uniform vec4 colour : source_color = vec4(0.42, 0.48, 0.6, 1.0);
uniform vec4 lit : source_color = vec4(0.78, 0.76, 1.0, 1.0);
uniform float density : hint_range(0.0, 1.0) = 0.6;
uniform float speed = 9.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform float beam_structure : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float noise_line(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(hash(vec2(i, 77.0)), hash(vec2(i + 1.0, 77.0)), f);
}

float bayer(vec2 pixel) {
	float table[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	vec2 q = mod(pixel, 4.0);
	return table[int(q.y) * 4 + int(q.x)] / 16.0;
}

void fragment() {
	vec2 pixel = floor(UV * size);
	vec2 p = vec2(pixel.x + scroll + TIME * speed, pixel.y * 1.9) / 90.0;
	vec2 warp = vec2(vnoise(p * 0.7 + TIME * 0.03), vnoise(p * 0.7 + 5.2 - TIME * 0.02)) * 0.9;
	float n = vnoise(p + warp) * 0.55 + vnoise((p + warp) * 2.3 + vec2(TIME * 0.06, 3.0)) * 0.3 + vnoise(p * 5.1) * 0.15;
	float height = smoothstep(0.0, 0.75, UV.y);
	float shaft = pow(vnoise(vec2((pixel.x + scroll - pixel.y * 0.45) / 58.0 + TIME * 0.05, 1.0)), 3.0);
	// Three lateral scales keep beams coherent along their direction as the air drifts.
	if (beam_structure > 0.0) {
		float across = (pixel.x + scroll - pixel.y * 0.45) / 52.0;
		float beams = 0.46 * noise_line(across + TIME * 0.018)
			+ 0.24 * noise_line(across * 2.37 - TIME * 0.013)
			+ 0.30 * noise_line(across * 0.41 + TIME * 0.009);
		shaft = mix(shaft, smoothstep(0.30, 0.70, beams), beam_structure);
	}
	float a = clamp((n * 1.5 - 0.35) * height + shaft * 0.5 * (1.0 - UV.y * 0.5), 0.0, 1.0) * density;
	a *= smoothstep(0.0, 0.18, UV.y);
	a = floor(a * 12.0 + bayer(pixel) * 0.999) / 12.0;
	vec3 rgb = mix(colour.rgb, lit.rgb, clamp(flash * (0.45 + n) + shaft * 0.35, 0.0, 1.0));
	COLOR = vec4(rgb, a);
}
