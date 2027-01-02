shader_type canvas_item;
// A glass ball with something liquid in it, in large pixels like the rest of the UI.

uniform float fill : hint_range(0.0, 1.0) = 1.0;
uniform vec4 deep : source_color;
uniform vec4 bright : source_color;
uniform float pixels = 48.0;

void fragment() {
	vec2 at = (floor(UV * pixels) + 0.5) / pixels * 2.0 - 1.0;
	float away = length(at);
	float surface = 1.0 - 2.0 * fill;
	if (fill > 0.001 && fill < 0.999) {
		surface += 0.035 * sin(at.x * 6.0 + TIME * 2.0) + 0.02 * sin(at.x * 13.0 - TIME * 3.1);
	}
	vec3 color = vec3(0.045, 0.035, 0.05);
	if (at.y > surface) {
		float swirl = 0.5 + 0.5 * sin(at.x * 4.0 + 1.6 * sin(at.y * 4.0 + TIME * 0.8) + TIME * 0.5);
		float tone = 0.12 + 0.38 * swirl + 0.45 * (1.0 - away);
		tone = floor(tone * 7.0) / 7.0;
		color = mix(deep.rgb, bright.rgb, clamp(tone, 0.0, 1.0));
		color += bright.rgb * 0.45 * (1.0 - smoothstep(0.0, 0.07, at.y - surface)) * step(0.001, 0.999 - fill);
	}
	color *= 1.0 - 0.7 * pow(away, 4.0);
	float shine = 1.0 - smoothstep(0.0, 0.42, length((at - vec2(-0.32, -0.5)) * vec2(0.8, 1.3)));
	color += vec3(0.5) * floor(shine * 4.0) / 4.0 * 0.6;
	COLOR = vec4(color, away <= 1.0 ? 1.0 : 0.0);
}
