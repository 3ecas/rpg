shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
// Circles and lines of light on the ground.

instance uniform vec4 tint : source_color = vec4(1.0);
// What it is, see Kind in ground_mark.gd.
instance uniform int kind = 0;
// From 0 to 1: how far it is.
instance uniform float progress = 0.0;
// Half of its size in meters, so that edges are equally wide on all of them.
instance uniform float reach = 1.0;
instance uniform float fade = 1.0;

const float TURN = 6.2831853;

float ring(float away, float at, float wide) {
	return smoothstep(wide, wide * 0.35, abs(away - at));
}

void fragment() {
	vec2 at = (UV - 0.5) * 2.0;
	float away = length(at);
	float angle = atan(at.y, at.x);
	float meter = 1.0 / reach;
	float light = 0.0;
	if (kind == 0) {
		// A warning: a rim, a circle that fills it, and marks that turn.
		light = ring(away, 1.0 - 0.07 * meter, 0.07 * meter);
		light += 0.1 * step(away, 1.0 - 0.07 * meter);
		float inner = progress * (1.0 - 0.07 * meter);
		light += 0.16 * step(away, inner) + 0.6 * ring(away, inner, 0.05 * meter);
		float ticks = smoothstep(0.32, 0.4, abs(fract(angle / TURN * 12.0 + TIME * 0.12) - 0.5));
		light += 0.45 * ticks * ring(away, 1.0 - 0.28 * meter, 0.1 * meter);
	} else if (kind == 1) {
		// A wave that runs outward and breaks up.
		float front = sqrt(progress);
		float rough = 0.04 * sin(angle * 9.0) + 0.03 * sin(angle * 23.0 + 1.0);
		float band = smoothstep(front - 0.42, front - 0.04, away + rough * progress) * step(away, front);
		light = band * (1.0 - progress) + 0.15 * step(away, front) * pow(1.0 - progress, 3.0);
	} else if (kind == 2) {
		// Around the feet of somebody.
		light = ring(away, 0.86, 0.1) + 0.2 * smoothstep(0.25, 0.9, away) * step(away, 0.86);
	} else if (kind == 3) {
		// The way of a charge, with arrows that run along it. UV.y goes forward.
		float side = abs(at.x);
		light = 0.18 + 0.7 * smoothstep(0.88, 0.97, side);
		float arrows = fract((UV.y * 2.0 * reach - side * 0.5) * 0.8 - TIME * 2.5);
		light += 0.5 * smoothstep(0.55, 0.7, arrows) * smoothstep(1.0, 0.9, arrows);
		light *= smoothstep(1.0, 0.85, UV.y);
	} else if (kind == 4) {
		// The ring of a stronghold. The bright part grows with its flag.
		float turned = fract(angle / TURN + 0.25);
		float done = step(turned, progress);
		light = ring(away, 1.0 - 0.09 * meter, 0.09 * meter) * mix(0.25, 1.0, done);
		light += 0.05 * smoothstep(0.5, 1.0, away) * step(away, 1.0);
	} else if (kind == 5) {
		// A field that stays: slow clouds inside a soft rim.
		float cloud = 0.5 + 0.25 * sin(at.x * 7.0 + TIME * 1.7 + 2.0 * sin(at.y * 5.0 - TIME)) + 0.25 * sin(at.y * 8.0 - TIME * 1.3 + 2.0 * sin(at.x * 4.0));
		light = (0.2 + 0.4 * cloud * smoothstep(1.0, 0.3, away)) * smoothstep(1.0, 0.94, away) + 0.7 * ring(away, 1.0 - 0.06 * meter, 0.06 * meter);
	} else {
		// A scorched or frozen spot.
		float edge = 0.86 + 0.07 * sin(angle * 5.0) + 0.06 * sin(angle * 11.0 + 2.0);
		light = smoothstep(edge, edge * 0.45, away);
	}
	ALBEDO = tint.rgb * (kind == 6 ? 1.0 : 1.7);
	ALPHA = clamp(light * tint.a * fade, 0.0, 1.0);
}
