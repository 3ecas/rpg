// Cuts holes into things that stand between the camera and the hero.

global uniform vec3 hero_place;

bool is_cut_out(vec3 place, vec3 eye, vec2 pixel) {
	vec3 way = hero_place - eye;
	float far = length(way);
	way /= far;
	float along = dot(place - eye, way);
	if (along > far - 0.55) {
		return false;
	}
	float away = length(place - eye - way * along);
	ivec2 at = ivec2(pixel) % 4;
	float grain = float((at.x * 5 + at.y * 7 + (at.x ^ at.y) * 3) % 16) / 16.0;
	return smoothstep(0.7, 1.7, away) < grain + 0.04;
}
