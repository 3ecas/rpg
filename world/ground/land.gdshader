shader_type spatial;
// The ground of one chunk. Its shape comes from ground_shape.gd, and its color
// from the tiles, with smooth borders between them.

#include "res://world/generation/tiles.gdshaderinc"
#include "res://stage/see_through.gdshaderinc"

uniform sampler2D tiles : filter_nearest;
// The first tile of the texture, in the world.
uniform vec2 start;

varying vec3 place;
varying flat float for_camera;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	for_camera = step(distance(INV_VIEW_MATRIX[3].xyz, MAIN_CAM_INV_VIEW_MATRIX[3].xyz), 0.01);
}

vec3 paint(vec4 me, vec4 other, float away, float soft, vec2 at, float patches, float grain) {
	int look = look_of(me);
	int next = look_of(other);
	vec3 color = me.rgb;
	if (look == GRASS) {
		// Short strokes of lighter and darker blades.
		color *= 1.0 + 0.06 * patches + 0.07 * (grain - 0.5);
		if (next != GRASS) {
			color *= 1.0 - 0.2 * band(away, 0.12, soft + 0.04);
		}
	} else if (look == ROAD || look == TOWN) {
		// Flat stones, set apart by thin gaps.
		vec2 cell = at * (look == TOWN ? 1.7 : 1.25);
		cell.x += 0.5 * mod(floor(cell.y), 2.0);
		vec2 inside = abs(fract(cell) - 0.5);
		float pick = random(floor(cell) + 300.0);
		float is_stone = step(look == TOWN ? 0.12 : 0.62, pick);
		float rim = smoothstep(0.36, 0.44, max(inside.x, inside.y) + 0.05 * (grain - 0.5));
		color *= 1.0 + 0.04 * patches + 0.05 * (grain - 0.5);
		color *= mix(1.0, mix(1.05 + 0.14 * (pick - 0.5), 0.84, rim), is_stone);
		if (next != ROAD && next != TOWN && next != BRIDGE) {
			color *= 1.0 - 0.2 * band(away, 0.1, soft + 0.03);
		}
	} else if (look == SHORE) {
		float ripple = sin(at.y * 7.0 + at.x * 2.0 + 3.0 * noise(at * 0.7));
		color *= 1.0 + 0.03 * patches + 0.025 * ripple + 0.04 * (grain - 0.5);
		if (next == WATER) {
			color *= 1.0 - 0.2 * band(away, 0.25, soft + 0.1);
		}
	} else if (look == BRIDGE) {
		float board = at.x * 2.2;
		float plank = abs(fract(board) - 0.5);
		color *= 1.0 + 0.16 * (random(vec2(floor(board), 9.0)) - 0.5) + 0.06 * (grain - 0.5);
		color *= 1.0 - 0.45 * smoothstep(0.42 - soft, 0.46 + soft, plank);
		color *= 1.0 - 0.35 * band(away, 0.1, soft) * float(next != ROAD && next != TOWN);
	} else if (look == CAVE) {
		// Old slabs, some of them broken.
		vec2 cell = at * 0.85 + 0.1 * vec2(noise(at), noise(at + 40.0));
		cell.x += 0.5 * mod(floor(cell.y), 2.0);
		vec2 inside = abs(fract(cell) - 0.5);
		float pick = random(floor(cell) + 90.0);
		color *= 1.0 + 0.09 * patches + 0.18 * (pick - 0.5) + 0.07 * (grain - 0.5);
		color *= 1.0 - 0.3 * smoothstep(0.43, 0.48, max(inside.x, inside.y));
		color *= 1.0 - 0.3 * band(away, 0.28, soft + 0.1);
	} else if (look == WATER) {
		// The bed below the water.
		color = mix((next == WATER ? me.rgb * 1.2 : other.rgb * 0.72), me.rgb * 0.55, smoothstep(0.0, 0.6, away));
	}
	return color;
}

// Cliffs: bands of stone on the sides, light and a bit green on top.
vec3 paint_rock(vec4 me, float up, vec2 at, float high, float patches, float grain) {
	float layer = high * 2.6 + 0.35 * noise(at * 0.9 + 20.0);
	float seam = smoothstep(0.4, 0.5, abs(fract(layer) - 0.5));
	vec3 side = me.rgb * (0.86 + 0.16 * random(vec2(floor(layer) + 50.0, 3.0))) * (1.0 - 0.22 * seam);
	vec3 top = me.rgb * (1.14 + 0.08 * patches + 0.1 * (grain - 0.5));
	return mix(side, top, smoothstep(0.62, 0.82, up));
}

void fragment() {
	vec3 normal = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	normal *= sign(dot(normal, VIEW));
	if (place.y > 0.35 && for_camera > 0.5 && is_cut_out(place, INV_VIEW_MATRIX[3].xyz, FRAGCOORD.xy)) {
		discard;
	}
	vec2 at = place.xz;
	float pixel = max(fwidth(at.x), 0.0001);
	// Turned and bent, so no edge runs along the grid of the noise.
	vec2 bent = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * at + 2.2 * vec2(noise(at * 0.31 + 5.0), noise(at * 0.31 + 71.0));
	float n = noise(bent * 0.27 + 11.0) * 0.7 + noise(bent * 0.7) * 0.3;
	float patches = smoothstep(0.54, 0.64, n) - (1.0 - smoothstep(0.35, 0.45, n));
	float grain = noise(vec2(at.x * 9.0, at.y * 4.5)) * 0.6 + noise(at * 21.0) * 0.4;
	vec4 first;
	vec4 second;
	float away;
	vote(tiles, at - start + warp(at), first, second, away);
	float up = (INV_VIEW_MATRIX * vec4(normal, 0.0)).y;
	int look = look_of(first);
	vec3 color;
	if (look == ROCK || look == CAVE_WALL) {
		color = paint_rock(first, up, at, place.y, patches, grain);
	} else {
		color = paint(first, second, away, pixel, at, patches, grain);
		int next = look_of(second);
		if (next != ROCK && next != CAVE_WALL) {
			vec3 theirs = paint(second, first, 0.0, pixel, at, patches, grain);
			color = mix(theirs, color, clamp(0.5 + away / (pixel + 0.03), 0.5, 1.0));
		} else {
			// Dust and shade gather at the foot of a cliff.
			color *= 1.0 - 0.28 * band(away, 0.16, 0.16);
		}
	}
	ALBEDO = pow(max(color, vec3(0.0)), vec3(2.2));
	NORMAL = normal;
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
}
