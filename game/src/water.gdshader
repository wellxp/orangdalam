shader_type spatial;
render_mode cull_disabled;
varying vec2 place;
void vertex() { place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	// UV.x crosses the channel, so both edges darken under the embankment.
	float edge = abs(UV.x * 2.0 - 1.0);
	// Short bands across the current, broken up by a slower wave.
	float band = sin(place.y * 5.2 - TIME * 1.6 + sin(place.x * 1.9 + place.y * 0.6) * 1.2);
	float broken = sin(place.x * 2.3 + place.y * 0.8 + TIME * 0.3) * sin(place.y * 0.55 - TIME * 0.35);
	float ripple = band * smoothstep(0.1, 0.7, broken);
	vec3 tint = mix(vec3(0.075, 0.235, 0.25), vec3(0.03, 0.12, 0.14), smoothstep(0.62, 1.0, edge));
	tint += vec3(0.06, 0.11, 0.11) * smoothstep(0.45, 1.0, ripple);
	ALBEDO = tint;
	ROUGHNESS = 0.45;
	SPECULAR = 0.25;
}
