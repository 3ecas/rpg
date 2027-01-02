shader_type spatial;
render_mode specular_schlick_ggx;
// The water of one chunk: waves, foam at the banks, and glow when it is lava.

#include "res://world/generation/tiles.gdshaderinc"

uniform sampler2D tiles : filter_nearest;
uniform vec2 start;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at = place.xz;
	vec2 p = at - start + warp(at);
	ivec2 middle = ivec2(floor(p));
	vec3 across = tile_weights(fract(p.x));
	vec3 down = tile_weights(fract(p.y));
	float share = 0.0;
	vec3 color = vec3(0.0);
	for (int i = 0; i < 9; i++) {
		vec4 tile = texelFetch(tiles, clamp(middle + ivec2(i % 3 - 1, i / 3 - 1), ivec2(0), textureSize(tiles, 0) - 1), 0);
		if (look_of(tile) == WATER) {
			float weight = across[i % 3] * down[i / 3];
			share += weight;
			color += tile.rgb * weight;
		}
	}
	if (share < 0.3) {
		discard;
	}
	color /= share;
	float is_lava = smoothstep(0.15, 0.45, color.r - color.b);
	// Two layers of slow waves that cross each other.
	float a = noise(at * 0.9 + vec2(TIME * 0.35, TIME * 0.12));
	float b = noise(at * 1.7 - vec2(TIME * 0.22, TIME * 0.3) + 50.0);
	float crest = smoothstep(0.06, 0.0, abs(a - b) - 0.015);
	float deep = smoothstep(0.62, 1.0, share);
	vec3 water = color * mix(1.25, 0.92, deep) + 0.12 * crest * (0.4 + 0.6 * deep) + 0.06 * (a - 0.5);
	float shore = share + 0.035 * sin(TIME * 1.1 + (at.x + at.y) * 0.8) + 0.05 * (b - 0.5);
	float foam = smoothstep(0.735, 0.7, shore) + 0.5 * smoothstep(0.03, 0.0, abs(shore - 0.79));
	water = mix(water, vec3(0.93, 0.97, 1.0), 0.75 * foam * (1.0 - is_lava));
	// Lava has a dark crust that breaks open.
	float crack = 1.0 - smoothstep(0.02, 0.16, abs(a - b));
	vec3 lava = mix(color * 0.42, vec3(1.0, 0.72, 0.25), crack);
	ALBEDO = pow(max(mix(water, lava, is_lava), vec3(0.0)), vec3(2.2));
	EMISSION = pow(max(lava, vec3(0.0)), vec3(2.2)) * is_lava * (0.6 + 2.2 * crack);
	float tilt = 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4((a - 0.5) * tilt, 1.0, (b - 0.5) * tilt, 0.0)).xyz);
	ROUGHNESS = mix(0.18, 0.9, max(is_lava, foam));
	SPECULAR = 0.6;
	ALPHA = mix(mix(0.72, 0.93, deep), 1.0, max(is_lava, foam));
}
