shader_type canvas_item;
// Draws ground as smooth shapes. Each pixel of the texture is one tile: its color,
// and in the alpha what it is (see Look in ground_picture.gd). The tiles around a
// point vote with soft weights, and where two are even the border runs.

const int GRASS = 1;
const int ROAD = 2;
const int TOWN = 3;
const int SHORE = 4;
const int BRIDGE = 5;
const int ROCK = 6;
const int WATER = 7;
const int CAVE = 8;
const int CAVE_WALL = 9;

uniform bool is_map = false;

varying vec2 world;
varying vec4 tint;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy / 16.0;
	tint = COLOR;
}

// Whole numbers only, so that two neighbors always agree on the corner they share.
float random(vec2 at) {
	ivec2 cell = ivec2(at);
	uint mixed = uint(cell.x) * 1597334677u ^ uint(cell.y) * 3812015801u;
	mixed = (mixed ^ (mixed >> 15u)) * 2246822519u;
	mixed ^= mixed >> 13u;
	return float(mixed & 65535u) / 65535.0;
}

float noise(vec2 at) {
	vec2 cell = floor(at);
	vec2 f = fract(at);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(random(cell), random(cell + vec2(1.0, 0.0)), f.x), mix(random(cell + vec2(0.0, 1.0)), random(cell + vec2(1.0, 1.0)), f.x), f.y);
}

// 1 closer to the border than `limit`.
float band(float away, float limit, float soft) {
	return 1.0 - smoothstep(limit - soft, limit + soft, away);
}

vec3 paint(vec4 me, vec4 other, float away, float soft, vec2 at, float patches) {
	int look = int(me.a * 255.0 / 16.0 + 0.5);
	int next = int(other.a * 255.0 / 16.0 + 0.5);
	vec3 color = me.rgb;
	if (look == GRASS) {
		color *= 1.0 + 0.055 * patches;
		if (next != GRASS) {
			color *= 1.0 - 0.16 * band(away, 0.13, soft);
		}
	} else if (look == ROAD || look == TOWN) {
		color *= 1.0 + 0.035 * patches;
		if (next != ROAD && next != TOWN && next != BRIDGE) {
			color *= 1.0 - 0.17 * band(away, 0.1, soft);
		}
	} else if (look == SHORE) {
		color *= 1.0 + 0.03 * patches;
		if (next == WATER) {
			color *= 1.0 - 0.13 * band(away, 0.2, soft);
		}
	} else if (look == BRIDGE) {
		float plank = abs(fract(at.x * 1.6) - 0.5);
		color *= 1.0 - 0.28 * (1.0 - smoothstep(0.05 - soft, 0.05 + soft, plank));
		color *= 1.0 - 0.5 * band(away, 0.11, soft) * float(next != ROAD && next != TOWN);
	} else if (look == ROCK || look == CAVE_WALL) {
		color *= 1.0 + 0.07 * patches;
		color *= 1.0 + 0.2 * band(away, 0.3, soft);
		color *= 1.0 - 0.58 * band(away, 0.1, soft);
	} else if (look == WATER) {
		if (!is_map) {
			vec2 wave = vec2(at.x * 0.34 + TIME * 0.04, at.y * 0.85);
			vec2 cell = floor(wave);
			vec2 inside = fract(wave) - 0.5;
			float pick = step(0.7, random(cell));
			float line = abs(inside.y - 0.1 * cos(inside.x * 11.0 + random(cell + 7.0) * 6.0));
			color += 0.07 * pick * (1.0 - smoothstep(0.045, 0.06 + soft, line)) * (1.0 - smoothstep(0.26, 0.28, abs(inside.x)));
		}
		if (next != WATER && next != BRIDGE) {
			float swell = is_map ? 0.0 : 0.05 * sin(TIME * 1.3 + (at.x + at.y) * 0.9);
			color = mix(color, color + 0.1, band(away, 0.42 + swell, soft));
			color = mix(color, vec3(0.93, 0.97, 1.0), 0.62 * band(away, 0.13 + swell, soft));
		}
	} else if (look == CAVE) {
		color *= 1.0 + 0.09 * patches;
		color *= 1.0 - 0.3 * band(away, 0.28, soft);
	}
	return color;
}

void fragment() {
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 p = UV * size;
	// One pixel of the screen, in tiles.
	float pixel = max(fwidth(p.x), 0.0001);
	vec2 at = is_map ? p : world;
	float patches = 0.0;
	if (!is_map) {
		p += (vec2(noise(world * 0.8), noise(world * 0.8 + 37.0)) - 0.5) * 0.55;
		// Turned and bent, so no edge runs along the grid of the noise.
		vec2 bent = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * world + 2.2 * vec2(noise(world * 0.31 + 5.0), noise(world * 0.31 + 71.0));
		float n = noise(bent * 0.27 + 11.0) * 0.7 + noise(bent * 0.7) * 0.3;
		float wide = max(fwidth(n), 0.0001);
		patches = smoothstep(0.6 - wide, 0.6 + wide, n) - (1.0 - smoothstep(0.38 - wide, 0.38 + wide, n));
	}
	ivec2 middle = ivec2(floor(p));
	vec2 f = fract(p);
	vec3 across = vec3(0.5 * (1.0 - f.x) * (1.0 - f.x), 0.5 + f.x * (1.0 - f.x), 0.5 * f.x * f.x);
	vec3 down = vec3(0.5 * (1.0 - f.y) * (1.0 - f.y), 0.5 + f.y * (1.0 - f.y), 0.5 * f.y * f.y);
	vec4 near[9];
	float weight[9];
	bool is_plain = true;
	for (int i = 0; i < 9; i++) {
		ivec2 cell = clamp(middle + ivec2(i % 3 - 1, i / 3 - 1), ivec2(0), ivec2(size) - 1);
		near[i] = texelFetch(TEXTURE, cell, 0);
		weight[i] = across[i % 3] * down[i / 3];
		is_plain = is_plain && near[i] == near[0];
	}
	vec3 color;
	if (is_plain) {
		color = paint(near[4], near[4], 9.0, pixel, at, patches);
	} else {
		vec4 first = vec4(-1.0);
		vec4 second = vec4(-1.0);
		float most = -1.0;
		float less = -1.0;
		for (int i = 0; i < 9; i++) {
			if (near[i] == first || near[i] == second) {
				continue;
			}
			float votes = 0.0;
			for (int j = 0; j < 9; j++) {
				votes += near[i] == near[j] ? weight[j] : 0.0;
			}
			if (votes > most) {
				second = first;
				less = most;
				first = near[i];
				most = votes;
			} else if (votes > less) {
				second = near[i];
				less = votes;
			}
		}
		// The votes change by 1.5 per tile across a straight border.
		float away = (most - less) / 1.5;
		vec3 mine = paint(first, second, away, pixel, at, patches);
		vec3 theirs = paint(second, first, 0.0, pixel, at, patches);
		color = mix(theirs, mine, clamp(0.5 + away / pixel, 0.5, 1.0));
	}
	COLOR = vec4(color, 1.0) * tint;
}
