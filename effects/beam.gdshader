shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
// A pillar of light, or a ray that lies. UV.y is 0 at its top.

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float fade = 1.0;
// Meters per second that its stripes climb.
instance uniform float climbs = 1.0;
// 1 for a ray: it is equally bright from end to end.
instance uniform float lies = 0.0;

varying float side;

void vertex() {
	vec3 to_eye = normalize(CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
	side = abs(dot(normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz), normalize(mix(vec3(to_eye.x, 0.0, to_eye.z), to_eye, lies))));
}

void fragment() {
	float low = mix(pow(UV.y, 1.4), 1.1 * smoothstep(0.0, 0.05, UV.y), lies);
	float stripes = 0.72 + 0.28 * sin(UV.x * 50.0 + sin(UV.y * 9.0 + TIME * climbs * 4.0) * 2.0);
	float light = low * stripes * smoothstep(0.0, 0.7, side) * smoothstep(1.0, 0.97, UV.y);
	ALBEDO = tint.rgb * 1.6 * light * fade;
	ALPHA = clamp(light * tint.a * fade, 0.0, 1.0);
}
