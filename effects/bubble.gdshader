shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// A shield of six-sided plates around somebody.

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float fade = 1.0;
// Rises for a moment when it takes a blow.
instance uniform float struck = 0.0;

float plates(vec2 at) {
	const vec2 STEP = vec2(1.0, 1.7320508);
	vec4 near = floor(vec4(at, at - vec2(0.5, 1.0)) / STEP.xyxy) + 0.5;
	vec4 away = vec4(at - near.xy * STEP, at - (near.zw + 0.5) * STEP);
	vec2 in_cell = abs(dot(away.xy, away.xy) < dot(away.zw, away.zw) ? away.xy : away.zw);
	return max(dot(in_cell, STEP * 0.5), in_cell.x);
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float lines = smoothstep(0.43, 0.49, plates(UV * vec2(16.0, 9.0)));
	float pulse = 0.5 + 0.5 * sin(UV.y * 14.0 - TIME * 3.0);
	float light = rim * 0.9 + lines * (0.16 + 0.22 * pulse) + 0.05 + struck * (0.5 + lines);
	ALBEDO = tint.rgb * light * 1.5 * fade;
	ALPHA = clamp(light * fade, 0.0, 1.0);
}
