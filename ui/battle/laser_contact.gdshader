shader_type canvas_item;

// Light caught by the struck surface, in sprite-local pixels. The ink and
// transparent margins keep their shape as the light travels into the target.
uniform vec2 contact_local = vec2(0.0);
uniform bool on_skinned_painting = false;
uniform float radius = 1.0;
uniform float phase : hint_range(0.0, 1.0) = 1.0;
uniform vec4 laser_tint : source_color = vec4(0.58, 0.94, 0.85, 1.0);
varying vec2 sprite_position;

void vertex() {
	sprite_position = VERTEX;
}

void fragment() {
	if (phase < 1.0) {
		vec2 position_on_body = on_skinned_painting ? UV / TEXTURE_PIXEL_SIZE : sprite_position;
		vec2 offset = (position_on_body - contact_local) / radius;
		float along = offset.x + 0.20 * offset.y;
		float across = abs(offset.y - 0.12 * offset.x);
		float distance_to_hit = abs(along) * 0.86 + across * 1.38;
		float footprint = 1.0 - smoothstep(0.83, 0.95, distance_to_hit);
		float front = mix(0.30, 0.92, phase);
		float lit_side = 1.0 - smoothstep(front - 0.11, front, along);
		float inner = 1.0 - smoothstep(0.43, 0.54, distance_to_hit);
		float paint = smoothstep(0.035, 0.22, max(COLOR.r, max(COLOR.g, COLOR.b)));
		float fade = 1.0 - smoothstep(0.08, 1.0, phase);
		float light = (0.42 + 0.32 * inner) * footprint * lit_side * paint * fade;
		COLOR.rgb = mix(COLOR.rgb, laser_tint.rgb, light);
	}
}
