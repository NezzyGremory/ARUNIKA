// Shared by emissive.gdshader and emissive_add.gdshader; see emissive.gdshader.
uniform vec4 ambient = vec4(1.0);
// From the profile: how far emitters shine through the dark (0 darkened like the rest).
uniform float emissive = 1.0;
// This piece's own strength, on top of the profile's.
uniform float gain = 1.0;
// Only pixels at least this bright glow; darker ones (a lantern's frame, a wick) stay lit
// like the rest of the world. 0 makes the whole sprite glow.
uniform float from_luma = 0.0;

void fragment() {
	vec4 albedo = texture(TEXTURE, UV) * COLOR;
	float luma = dot(albedo.rgb, vec3(0.299, 0.587, 0.114));
	float glows = step(from_luma, luma) * clamp(emissive * gain, 0.0, 1.5);
	vec3 lift = 1.0 / max(ambient.rgb, vec3(0.08));
	vec3 lit = albedo.rgb * mix(vec3(1.0), lift, min(glows, 1.0));
	// Past 1, a little brighter than its own colour, for the bloom to catch.
	lit *= 1.0 + max(glows - 1.0, 0.0);
	COLOR = vec4(lit, albedo.a);
}
