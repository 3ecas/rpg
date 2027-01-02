shader_type spatial;
// Every model is painted with this. The color is in the corners of the model. Its
// first map says which color of the game replaces it (x) and how much it glows
// (y), the second how much it is metal (x) and how far the wind moves it (y).

#include "res://stage/see_through.gdshaderinc"

// The same order as in models/source/kit.py, from 1.
instance uniform vec3 tint_main : source_color = vec3(0.7);
instance uniform vec3 tint_second : source_color = vec3(1.0, 0.75, 0.35);
instance uniform vec3 tint_skin : source_color = vec3(0.91, 0.72, 0.58);
instance uniform vec3 tint_hair : source_color = vec3(0.3, 0.19, 0.12);
instance uniform vec3 tint_legs : source_color = vec3(0.3, 0.29, 0.34);
instance uniform vec3 tint_boots : source_color = vec3(0.33, 0.22, 0.15);
instance uniform vec3 tint_hands : source_color = vec3(0.5, 0.35, 0.22);
// A color over everything, and how strong: hurt, frozen or winding up.
instance uniform vec4 flash : source_color = vec4(0.0);
// From 0 to 1 it crumbles away.
instance uniform float gone = 0.0;
// 1 for big things that can stand between the hero and the camera.
instance uniform float hides = 0.0;

varying vec3 spot;
varying vec3 place;
varying flat float for_camera;

float random(vec3 at) {
	return fract(sin(dot(floor(at), vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void vertex() {
	spot = VERTEX;
	vec3 root = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	if (UV2.y > 0.0) {
		float gust = sin(TIME * 1.7 + root.x * 0.35 + root.z * 0.23) + 0.5 * sin(TIME * 3.9 + root.x + VERTEX.x * 2.0 + VERTEX.y * 1.5);
		VERTEX.x += gust * UV2.y;
		VERTEX.z += 0.6 * gust * UV2.y;
	}
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Shadows are drawn from the sun and keep their full shape.
	for_camera = step(distance(INV_VIEW_MATRIX[3].xyz, MAIN_CAM_INV_VIEW_MATRIX[3].xyz), 0.01);
}

void fragment() {
	if (hides > 0.5 && for_camera > 0.5 && is_cut_out(place, INV_VIEW_MATRIX[3].xyz, FRAGCOORD.xy)) {
		discard;
	}
	int part = int(UV.x * 8.0);
	vec3 color = COLOR.rgb;
	if (part == 1) {
		color *= tint_main;
	} else if (part == 2) {
		color *= tint_second;
	} else if (part == 3) {
		color *= tint_skin;
	} else if (part == 4) {
		color *= tint_hair;
	} else if (part == 5) {
		color *= tint_legs;
	} else if (part == 6) {
		color *= tint_boots;
	} else if (part == 7) {
		color *= tint_hands;
	}
	float glow = UV.y;
	if (gone > 0.0) {
		float grain = random(spot * 22.0) * 0.8 + random(spot * 60.0) * 0.2;
		if (grain < gone) {
			discard;
		}
		glow += smoothstep(0.1, 0.0, grain - gone);
	}
	float metal = UV2.x;
	ALBEDO = mix(color, flash.rgb, flash.a);
	EMISSION = color * glow * 2.2 + flash.rgb * flash.a * 0.5;
	METALLIC = metal * 0.55;
	ROUGHNESS = mix(0.82, 0.38, metal);
	SPECULAR = 0.35;
	RIM = 0.22 * (1.0 - metal);
	RIM_TINT = 0.6;
}
