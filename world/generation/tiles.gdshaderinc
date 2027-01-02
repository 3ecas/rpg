// Shared by everything that looks at the tiles of the ground. Each pixel of the
// texture is one tile: its color, and in the alpha what it is (see Look in
// ground_tiles.gd).

const int GRASS = 1;
const int ROAD = 2;
const int TOWN = 3;
const int SHORE = 4;
const int BRIDGE = 5;
const int ROCK = 6;
const int WATER = 7;
const int CAVE = 8;
const int CAVE_WALL = 9;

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

int look_of(vec4 tile) {
	return int(tile.a * 255.0 / 16.0 + 0.5);
}

// Bends every border a little. The same is in ground_shape.gd, so the cliffs
// stand where their color is.
vec2 warp(vec2 world) {
	return (vec2(noise(world * 0.8), noise(world * 0.8 + 37.0)) - 0.5) * 0.55;
}

vec3 tile_weights(float f) {
	return vec3(0.5 * (1.0 - f) * (1.0 - f), 0.5 + f * (1.0 - f), 0.5 * f * f);
}

// The tiles around a point vote with soft weights. Gives the two that are
// strongest and how far the point is from the border between them, in tiles.
void vote(sampler2D tiles, vec2 p, out vec4 first, out vec4 second, out float away) {
	ivec2 middle = ivec2(floor(p));
	vec3 across = tile_weights(fract(p.x));
	vec3 down = tile_weights(fract(p.y));
	ivec2 last = textureSize(tiles, 0) - 1;
	vec4 near[9];
	float weight[9];
	bool is_plain = true;
	for (int i = 0; i < 9; i++) {
		near[i] = texelFetch(tiles, clamp(middle + ivec2(i % 3 - 1, i / 3 - 1), ivec2(0), last), 0);
		weight[i] = across[i % 3] * down[i / 3];
		is_plain = is_plain && near[i] == near[0];
	}
	first = near[4];
	second = near[4];
	away = 9.0;
	if (is_plain) {
		return;
	}
	first = vec4(-1.0);
	second = vec4(-1.0);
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
	away = (most - less) / 1.5;
}
