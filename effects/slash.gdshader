shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
// The trail of a blow. UV.x runs along the swing and UV.y from the hand outward.

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float progress = 0.0;

void fragment() {
	float head = progress * 1.55;
	float behind = head - UV.x;
	float body = step(0.0, behind) * smoothstep(0.62, 0.0, behind);
	float edge = pow(UV.y, 1.6) * smoothstep(1.0, 0.94, UV.y);
	float streak = 0.72 + 0.28 * sin(UV.y * 34.0 + UV.x * 5.0);
	float tip = smoothstep(0.12, 0.0, abs(behind - 0.05)) * 1.4;
	float light = body * edge * streak + tip * edge;
	light *= smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x);
	ALBEDO = mix(tint.rgb, vec3(1.0), 0.45 * edge) * light * 1.9;
	ALPHA = clamp(light * tint.a, 0.0, 1.0);
}
