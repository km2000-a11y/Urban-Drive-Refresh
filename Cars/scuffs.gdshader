shader_type spatial;
// Drawn over the paint (material_overlay): scratches and bare patches where the car was hit,
// and a few light scratches everywhere once it has taken a lot.
render_mode blend_mix, cull_back, depth_draw_never;

uniform vec4 marks[10];        // xyz = place on the mesh, w = size (0 = none)
uniform float amount = 0.0;    // total damage, 0 to 1
uniform vec3 to_size = vec3(1.0);

varying vec3 spot;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	spot = VERTEX;
}

void fragment() {
	vec3 p = spot * to_size;
	float near = 0.0;
	for (int i = 0; i < 10; i++) {
		if (marks[i].w > 0.0) {
			float d = length(p - marks[i].xyz * to_size) / marks[i].w;
			near = max(near, 1.0 - smoothstep(0.25, 1.0, d));
		}
	}
	// Scratches run along the car, patches are blotchy.
	vec2 side = vec2(p.z + p.x * 0.7, p.y + p.x * 0.35);
	float streaks = noise(vec2(side.x * 14.0, side.y * 190.0)) * 0.65 + noise(vec2(side.x * 40.0, side.y * 420.0)) * 0.35;
	float blotch = noise(side * vec2(26.0, 90.0)) * 0.6 + noise(side * vec2(70.0, 210.0)) * 0.4;
	float wear = near * 0.62 + amount * 0.10;
	float scratch = smoothstep(0.80 - wear * 0.62, 0.90 - wear * 0.50, streaks);
	float bare = smoothstep(0.96 - near * 0.40, 1.02 - near * 0.36, blotch) * step(0.05, near);
	float cover = max(scratch * (0.35 + 0.5 * near), bare * 0.92) * step(0.001, amount);
	vec3 primer = mix(vec3(0.50, 0.50, 0.49), vec3(0.16, 0.15, 0.15), smoothstep(0.66, 0.80, noise(side * vec2(40.0, 120.0))));
	ALBEDO = mix(vec3(0.74, 0.74, 0.73), primer, bare);
	ROUGHNESS = 0.85;
	METALLIC = 0.15;
	ALPHA = clamp(cover, 0.0, 0.95);
}
