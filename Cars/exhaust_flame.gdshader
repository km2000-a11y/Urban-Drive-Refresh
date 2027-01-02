shader_type spatial;
// One nitrous flame: a soft cone, blue at the pipe and orange where fuel is still burning in the air.
render_mode blend_mix, cull_back, depth_draw_never, unshaded, shadows_disabled;

uniform float heat = 0.0;    // 0 = out, 1 = burning
uniform float rich = 0.0;    // 1 = a burst of unburnt fuel: orange all the way
uniform float seed = 0.0;
varying float along;         // 0 at the pipe, 1 at the tip
varying vec3 pointing;       // where the flame points, as the camera sees it

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	along = UV.y;
	pointing = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz;
	float t = TIME * 26.0 + seed * 17.0;
	// The further from the pipe, the more the air throws it about.
	VERTEX.xy *= 0.88 + 0.24 * noise(vec2(UV.y * 2.0 - t * 0.5, UV.x * 4.0));
	VERTEX.x += (noise(vec2(t * 0.6, seed)) - 0.5) * along * along * 0.9;
	VERTEX.y += (noise(vec2(t * 0.5, seed + 9.0)) - 0.4) * along * along * 0.9;
}

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	// From straight behind you look down the flame: its whole glow lies in front of you.
	float end_on = abs(dot(normalize(pointing), normalize(VIEW)));
	float wisps = noise(vec2(UV.x * 6.0, along * 4.0 - TIME * 17.0 + seed));
	vec3 blue = mix(vec3(0.92, 0.97, 1.0), vec3(0.16, 0.42, 1.0), smoothstep(0.05, 0.45, along));
	vec3 orange = mix(vec3(1.0, 0.86, 0.50), vec3(1.0, 0.36, 0.06), smoothstep(0.1, 0.9, along));
	ALBEDO = mix(blue, orange, max(min(rich * 1.5, 1.0), smoothstep(0.45, 0.80, along + (wisps - 0.5) * 0.3)));
	float body = mix(smoothstep(0.0, 0.85, facing), 0.95, end_on * end_on) * (1.0 - smoothstep(0.50, 1.0, along + (wisps - 0.5) * 0.45));
	ALPHA = clamp(body * heat * (1.3 + 0.4 * rich), 0.0, 1.0);
}
