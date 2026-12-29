shader_type spatial;
uniform sampler2D blades : source_color, repeat_enable, filter_linear_mipmap;
varying vec2 place;
void vertex() { place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	float detail = dot(texture(blades, place * 0.31).rgb, vec3(0.33));
	float patches = sin(place.x * 0.21 + sin(place.y * 0.17) * 2.0) * sin(place.y * 0.19 + place.x * 0.05);
	vec3 tint = mix(vec3(0.125, 0.185, 0.082), vec3(0.16, 0.225, 0.1), patches * 0.5 + 0.5);
	ALBEDO = tint * mix(0.82, 1.35, clamp(detail * 3.0, 0.0, 1.0));
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
