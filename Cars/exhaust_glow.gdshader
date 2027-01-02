shader_type spatial;
// The light a nitrous flame throws into the air around it: a soft spot that always faces the camera.
render_mode blend_add, cull_disabled, depth_draw_never, unshaded, shadows_disabled, fog_disabled;

uniform float heat = 0.0;    // as in exhaust_flame.gdshader
uniform float rich = 0.0;

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]);
}

void fragment() {
	float near = max(1.0 - 2.0 * length(UV - vec2(0.5)), 0.0);
	vec3 colour = mix(vec3(0.20, 0.48, 1.0), vec3(1.0, 0.52, 0.18), rich * 0.8);
	ALBEDO = colour * (near * near * 0.75 + pow(near, 6.0) * 0.8) * heat;
}
