// The dark under a cave's rock (Grotto), as SeaDepth.in_cave works it out: keep the two in step.
// An empty rect (zero size) means no cave.
uniform vec4 cave_rect = vec4(0.0);
uniform float cave_feather = 1.0;
// The hole in the cave's roof: ground x, y and radius (0 none).
uniform vec3 cave_skylight = vec3(0.0);
// 0 to 1: how dark everything is while the wader is inside (SeaDepth.cave_all).
uniform float cave_all = 0.0;

// 0 outside the cave to 1 under its rock, less below the hole in its roof.
float cave_dark(vec2 g) {
	if (cave_rect.z <= 0.0) {
		return 0.0;
	}
	vec2 low = g - cave_rect.xy;
	vec2 high = cave_rect.xy + cave_rect.zw - g;
	float inside = min(min(low.x, high.x), min(low.y, high.y));
	float dark = max(smoothstep(0.0, cave_feather, inside), cave_all);
	if (cave_skylight.z > 0.0) {
		dark *= smoothstep(cave_skylight.z * 0.35, cave_skylight.z, length(g - cave_skylight.xy));
	}
	return dark;
}
