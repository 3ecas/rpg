shader_type canvas_item;
// Draws the ground for the map, with the same smooth borders as the world.

#include "res://world/generation/tiles.gdshaderinc"

// The same picture that is drawn. It cannot be handed on by its own name.
uniform sampler2D tiles : filter_nearest;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

vec3 paint(vec4 me, vec4 other, float away, float soft, vec2 at) {
	int look = look_of(me);
	int next = look_of(other);
	vec3 color = me.rgb;
	if (look == GRASS) {
		if (next != GRASS) {
			color *= 1.0 - 0.16 * band(away, 0.13, soft);
		}
	} else if (look == ROAD || look == TOWN) {
		if (next != ROAD && next != TOWN && next != BRIDGE) {
			color *= 1.0 - 0.17 * band(away, 0.1, soft);
		}
	} else if (look == SHORE) {
		if (next == WATER) {
			color *= 1.0 - 0.13 * band(away, 0.2, soft);
		}
	} else if (look == BRIDGE) {
		float plank = abs(fract(at.x * 1.6) - 0.5);
		color *= 1.0 - 0.28 * (1.0 - smoothstep(0.05 - soft, 0.05 + soft, plank));
		color *= 1.0 - 0.5 * band(away, 0.11, soft) * float(next != ROAD && next != TOWN);
	} else if (look == ROCK || look == CAVE_WALL) {
		color *= 1.0 + 0.2 * band(away, 0.3, soft);
		color *= 1.0 - 0.58 * band(away, 0.1, soft);
	} else if (look == WATER) {
		if (next != WATER && next != BRIDGE) {
			color = mix(color, color + 0.1, band(away, 0.42, soft));
			color = mix(color, vec3(0.93, 0.97, 1.0), 0.62 * band(away, 0.13, soft));
		}
	} else if (look == CAVE) {
		color *= 1.0 - 0.3 * band(away, 0.28, soft);
	}
	return color;
}

void fragment() {
	vec2 p = UV * vec2(textureSize(tiles, 0));
	// One pixel of the screen, in tiles.
	float pixel = max(fwidth(p.x), 0.0001);
	vec4 first;
	vec4 second;
	float away;
	vote(tiles, p, first, second, away);
	vec3 color = paint(first, second, away, pixel, p);
	if (away < pixel) {
		color = mix(paint(second, first, 0.0, pixel, p), color, clamp(0.5 + away / pixel, 0.5, 1.0));
	}
	COLOR = vec4(color, 1.0) * tint;
}
