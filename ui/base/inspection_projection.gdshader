shader_type canvas_item;
void fragment() {
	vec4 gear = texture(TEXTURE, UV);
	float value = dot(gear.rgb, vec3(0.30, 0.59, 0.11));
	float band = step(0.45, fract(UV.y * 27.0));
	COLOR = vec4(mix(vec3(0.08, 0.53, 0.52),vec3(0.78, 1.0, 0.93), value), gear.a * (0.70 + 0.16 * band));
}
