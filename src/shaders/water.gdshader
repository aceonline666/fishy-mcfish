shader_type canvas_item;
// Beach, seabed and water of a fishing spot in 2:1 isometric projection, following the camera.
// Works in ground coordinates, so the tile grid and caustics follow the perspective.
// Must match Iso (src/scenes/world/iso.gd).

// Screen size of this rect, the screen position of the world origin, and the world zoom.
uniform vec2 rect_size = vec2(1080.0, 1920.0);
uniform vec2 world_origin = vec2(0.0, 0.0);
uniform float zoom = 1.0;
// Ground y of the waterline; the beach is where ground y is smaller.
uniform float shore_y = 0.0;
// Ground y beyond which the beach turns into dunes.
uniform float dunes_y = -760.0;
uniform float tile_size = 140.0;
uniform float depth_range = 3200.0;
uniform vec4 sand_color : source_color = vec4(0.95, 0.85, 0.6, 1.0);
uniform vec4 wet_sand_color : source_color = vec4(0.8, 0.69, 0.47, 1.0);
uniform vec4 dune_color : source_color = vec4(0.82, 0.78, 0.5, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.32, 0.78, 0.8, 1.0);
uniform vec4 deep_color : source_color = vec4(0.07, 0.33, 0.55, 1.0);
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// Beyond the open water the sea fades into the dark of the deep sea.
uniform float abyss_start = 3000.0;
uniform float abyss_end = 6600.0;
uniform vec4 abyss_color : source_color = vec4(0.01, 0.03, 0.09, 1.0);
// The trench at the far end of the sea: at ground y trench_y (give or take TRENCH_WOBBLE, so the
// edge is not ruler-straight) the floor ends at a cliff. Its rock face hangs straight down the
// screen from the edge: craggy ridges and ledges, lit at the top (and by the lamp), sinking into
// the black within CLIFF_HEIGHT (ground units, ragged by CLIFF_RAGGED). The last TRENCH_LIP before
// the edge catch a little light.
uniform float trench_y = 1.0e9;
const float TRENCH_WOBBLE = 22.0;
const float TRENCH_LIP = 26.0;
const float CLIFF_HEIGHT = 300.0;
const float CLIFF_RAGGED = 0.45;
// A cave's open space (GrottoScene): two ground rects (x, y, width, height; zero width: none).
// Past ROOM_MARGIN outside them the rock is solid: black, over ROOM_FADE, and the lamp stops.
uniform vec4 room_a = vec4(0.0);
uniform vec4 room_b = vec4(0.0);
const float ROOM_MARGIN = 70.0;
const float ROOM_FADE = 90.0;

float trench_edge(float x) {
	return trench_y + (sin(x * 0.011) * 0.7 + sin(x * 0.037 + 1.3) * 0.3) * TRENCH_WOBBLE;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

float outside_rect(vec2 g, vec4 r) {
	if (r.z <= 0.0) {
		return 1.0e9;
	}
	vec2 half_size = r.zw * 0.5;
	return length(max(abs(g - r.xy - half_size) - half_size, vec2(0.0)));
}
// A painted seabed tile of the location (assets/sprites/seafloor), repeated every floor_tile ground
// units. It shows through clearly in the shallows and fades into the water colour with depth.
uniform sampler2D floor_texture : source_color, repeat_enable, filter_linear_mipmap;
uniform float floor_tile = 900.0;
// 0 hides the seabed tile (the grid of the plain seabed is shown instead).
uniform float floor_strength = 0.0;
// A painted sand tile of the location (assets/sprites/beach), repeated every sand_tile ground
// units; 0 strength keeps the plain sand colours and the tile grid.
uniform sampler2D sand_texture : source_color, repeat_enable, filter_linear_mipmap;
uniform float sand_tile = 900.0;
uniform float sand_strength = 0.0;
// A current (fishing_scene.gd, CURRENTS): between these ground y the caustics drift along
// `current_flow` (ground units per second) and faint streaks run with it. No band, no current.
uniform vec2 current_band = vec2(0.0, 0.0);
uniform vec2 current_flow = vec2(0.0, 0.0);
// How far into the band the current fades in, at both edges.
const float CURRENT_FADE = 160.0;
// How much sunlight gets through the clouds (Weather): the caustics fade under them.
uniform float sun = 1.0;
#include "res://src/shaders/spotlight.gdshaderinc"
#include "res://src/shaders/waves.gdshaderinc"
#include "res://src/shaders/cave.gdshaderinc"

// The heavy swell of the open sea is drawn on the surface, over the fish: swell.gdshader.

vec2 to_ground(vec2 screen) {
	float a = screen.x / 0.70710678;
	float b = screen.y / 0.35355339;
	return vec2(a + b, b - a) * 0.5;
}

float caustic_lines(vec2 p, float t) {
	float a = sin(p.x * 1.3 + t * 0.8 + sin(p.y * 1.7 + t * 0.5) * 1.2);
	float b = sin(p.y * 1.1 - t * 0.6 + sin(p.x * 1.9 - t * 0.4) * 1.2);
	return pow(1.0 - clamp(abs(a + b) * 0.5, 0.0, 1.0), 8.0);
}

void fragment() {
	vec2 g = to_ground((UV * rect_size - world_origin) / zoom);
	// Distance from the waterline into the water, with gently lapping waves.
	float d = g.y - shore_y + shore_wave(g);

#ifdef LOW_DETAIL
	// Slow devices (Platform.low_end) draw the water without its finer details: no tile grid, no
	// caustics or current streaks, and a plain cliff face.
	float grid = 0.0;
#else
	vec2 cell = abs(fract(g / tile_size) - 0.5);
	float grid = smoothstep(0.46, 0.5, max(cell.x, cell.y));
#endif

	vec3 color;
	if (d < 0.0) {
		vec3 sand = mix(sand_color.rgb, texture(sand_texture, g / sand_tile).rgb, sand_strength);
		// Wet sand at the waterline is darker.
		color = sand * mix(vec3(1.0), wet_sand_color.rgb / sand_color.rgb, smoothstep(-70.0, 0.0, d));
		color = mix(color, dune_color.rgb, smoothstep(dunes_y + 40.0, dunes_y - 40.0, g.y) * (1.0 - sand_strength * 0.5));
		color *= 1.0 - grid * 0.06 * (1.0 - sand_strength);
	} else {
		// The trench: the edge straight above this point on screen (moving down the screen adds the
		// same to ground x and y) and how far below it the point lies on the cliff's face.
		float along = g.x - g.y;
		float edge = trench_edge(along + trench_y);
		edge = trench_edge(along + edge);
		float below = g.y - edge;
		float u = along + edge;
		float face = smoothstep(-2.0, 3.0, below);
		float drop = 0.0;
		float face_shade = 1.0;
#ifdef LOW_DETAIL
		drop = smoothstep(0.0, CLIFF_HEIGHT, below);
		face = 0.0;
#endif
		if (face > 0.0) {
			// Ridges run down the face, ledges across it; its bottom is ragged.
			float ridges = value_noise(vec2(u * 0.045, below * 0.008)) * 0.6 + value_noise(vec2(u * 0.13, below * 0.02)) * 0.4;
			float ledges = value_noise(vec2(u * 0.012, below * 0.045));
			// Deep clefts between the ridges, light on the ledges' tops and along the rim.
			face_shade = (0.15 + 1.1 * smoothstep(0.2, 0.8, ridges)) * (0.75 + 0.5 * smoothstep(0.55, 0.75, ledges))
					+ 0.5 * exp(-below / 30.0);
			float height = CLIFF_HEIGHT * (1.0 - CLIFF_RAGGED + CLIFF_RAGGED * 2.0 * value_noise(vec2(u * 0.02, 3.7)));
			drop = smoothstep(0.0, height, below);
		}
		float lip = smoothstep(edge - TRENCH_LIP, edge - 4.0, g.y) * (1.0 - smoothstep(edge - 4.0, edge + 6.0, g.y));
		float solid = room_a.z > 0.0
				? smoothstep(ROOM_MARGIN, ROOM_MARGIN + ROOM_FADE, min(outside_rect(g, room_a), outside_rect(g, room_b)))
				: 0.0;
		float lit = spotlight(g) * (1.0 - drop) * (1.0 - solid);
		float depth = clamp(d / depth_range, 0.0, 1.0) * (1.0 - lit * 0.6);
		color = mix(shallow_color.rgb, deep_color.rgb, pow(depth, 0.7));
		// The seabed shows through where the water is shallow.
		vec3 seabed = texture(floor_texture, g / floor_tile).rgb;
		color = mix(color, seabed * mix(vec3(1.0), shallow_color.rgb * 1.4, 0.25), floor_strength * pow(1.0 - depth, 1.4));
		color *= 1.0 - grid * 0.12 * (1.0 - depth) * (1.0 - floor_strength);
#ifndef LOW_DETAIL
		// One layer of caustics: phones fill the whole screen with this shader every frame.
		float caustics = caustic_lines(g / 130.0, TIME);
		float current = smoothstep(current_band.x, current_band.x + CURRENT_FADE, g.y)
				* (1.0 - smoothstep(current_band.y - CURRENT_FADE, current_band.y, g.y));
		if (current > 0.0) {
			// The same light pattern, carried along, and long thin streaks in the flow's direction.
			vec2 carried = g - current_flow * TIME;
			caustics = mix(caustics, caustic_lines(carried / 130.0, TIME * 0.5), current);
			vec2 along = normalize(current_flow);
			vec2 p = vec2(dot(carried, along), dot(g, vec2(-along.y, along.x)));
			float lane = pow(1.0 - abs(sin(p.y * 0.045 + sin(p.x * 0.004) * 1.5)), 8.0);
			float dash = smoothstep(0.2, 0.9, sin(p.x * 0.012 + floor(p.y * 0.045 / 3.14159) * 2.1));
			color = mix(color, vec3(0.85, 1.0, 1.0), lane * dash * 0.3 * current * (1.0 - depth * 0.5));
		}
		color = mix(color, vec3(0.85, 1.0, 1.0), clamp(caustics * 0.22 * sun * (1.0 - depth * 0.6), 0.0, 1.0));
#endif
		// The deep sea's dark, or a cave's (SeaDepth).
		float dark = max(smoothstep(abyss_start, abyss_end, d), cave_dark(g));
		color = mix(color, abyss_color.rgb, dark * 0.92 * (1.0 - lit * 0.85));
		// The beam itself shows a little in the dark water.
		color += vec3(0.05, 0.08, 0.08) * lit * dark;
		color += vec3(0.1, 0.13, 0.14) * lip * (0.35 + lit);
		// The cliff's face: the rock's own grain (the floor texture, stretched down the face) shaded
		// by its ridges and ledges, the lamp catching its top.
		if (face > 0.0) {
			vec3 rock = texture(floor_texture, vec2(u, below * 1.3) / floor_tile).rgb * vec3(0.6, 0.68, 0.72);
			vec3 face_color = (color * 0.9 + rock * (0.12 + spotlight(g) * 0.5)) * face_shade;
			color = mix(color, face_color, face);
		}
		color = mix(color, vec3(0.0), max(drop, solid));
		color = mix(color, foam_color.rgb, (1.0 - smoothstep(0.0, 24.0, d)) * 0.85);
	}
	COLOR = vec4(color, 1.0);
}
