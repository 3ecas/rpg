shader_type canvas_item;
// A glass ball with something liquid in it.

uniform float fill : hint_range(0.0, 1.0) = 1.0;
uniform vec4 deep : source_color;
uniform vec4 bright : source_color;

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float away = length(at);
	float soft = fwidth(away);
	float surface = 1.0 - 2.0 * fill;
	if (fill > 0.001 && fill < 0.999) {
		surface += 0.035 * sin(at.x * 6.0 + TIME * 2.0) + 0.02 * sin(at.x * 13.0 - TIME * 3.1);
	}
	vec3 empty = vec3(0.045, 0.035, 0.05);
	float swirl = 0.5 + 0.5 * sin(at.x * 4.0 + 1.6 * sin(at.y * 4.0 + TIME * 0.8) + TIME * 0.5);
	// A few flat tones with clean borders.
	float tone = (0.14 + 0.36 * swirl + 0.45 * (1.0 - away)) * 5.0;
	float wide = max(fwidth(tone), 0.001);
	tone = (floor(tone) + smoothstep(0.0, wide, fract(tone)) - 0.5) / 5.0;
	vec3 liquid = mix(deep.rgb, bright.rgb, clamp(tone, 0.0, 1.0));
	liquid += bright.rgb * 0.4 * (1.0 - smoothstep(0.05 - soft, 0.05 + soft, at.y - surface)) * step(0.001, 0.999 - fill);
	vec3 color = mix(empty, liquid, smoothstep(-soft, soft, at.y - surface));
	color *= 1.0 - 0.65 * pow(away, 5.0);
	// The light on the glass.
	float shine = length((at - vec2(-0.3, -0.52)) * mat2(vec2(0.9, 0.5), vec2(-0.9, 1.6)));
	color += vec3(0.3) * (1.0 - smoothstep(0.3 - soft, 0.3 + soft * 2.0, shine));
	COLOR = vec4(color, 1.0 - smoothstep(1.0 - soft, 1.0, away));
}
