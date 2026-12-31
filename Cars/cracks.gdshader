shader_type spatial;
// Cracks in the windshield: jagged rays from each hit joined by broken rings, crushed at the middle.
render_mode blend_mix, cull_disabled, depth_draw_never, unshaded, shadows_disabled;

uniform vec4 cracks[3];        // xyz = place on the glass, w = seed (0 = none)
uniform float reach = 0.1;
uniform vec3 to_size = vec3(1.0);

varying vec3 spot;

float hash(float n) { return fract(sin(n * 91.345) * 47453.5453); }

void vertex() {
	spot = VERTEX;
}

void fragment() {
	float line = 0.0;
	for (int c = 0; c < 3; c++) {
		float seed = cracks[c].w;
		if (seed <= 0.0) { continue; }
		vec3 d = (spot - cracks[c].xyz) * to_size;
		vec2 p = vec2(d.x, length(d.yz) * sign(d.y));
		float r = length(p);
		if (r > reach) { continue; }
		float thin = max(reach * 0.007, fwidth(r) * 0.7);
		float angle = atan(p.y, p.x);
		for (int i = 0; i < 13; i++) {
			float n = float(i);
			float ray = (n + hash(n + seed) * 0.8) / 13.0 * TAU + 0.05 * (abs(fract(r / reach * (3.0 + 3.0 * hash(n * 3.0 + seed)) + hash(n)) - 0.5) * 2.0 - 0.5);
			float off = angle - ray;
			float length_here = reach * (0.35 + 0.65 * hash(n * 7.0 + seed));
			if (cos(off) > 0.0 && r < length_here) {
				line = max(line, (1.0 - smoothstep(thin * 0.4, thin * 1.3, r * abs(sin(off)))) * (1.0 - 0.6 * r / length_here));
			}
		}
		float sector = floor((angle / TAU + 0.5) * 13.0);
		for (int k = 0; k < 4; k++) {
			float ring = reach * (0.10 + 0.15 * float(k)) * (0.85 + 0.3 * hash(sector + float(k) * 17.0 + seed));
			if (hash(sector * 2.0 + float(k) * 5.0 + seed) > 0.35) {
				line = max(line, (1.0 - smoothstep(thin * 0.4, thin * 1.2, abs(r - ring))) * 0.7);
			}
		}
		line = max(line, (1.0 - smoothstep(reach * 0.02, reach * 0.055, r)) * 0.85);
	}
	ALBEDO = vec3(0.90, 0.94, 0.96);
	ALPHA = line * 0.85;
}
