shader_type canvas_item;

uniform vec2 center = vec2(0.5);
uniform vec2 view = vec2(1280.0, 720.0);
uniform float radius = 300.0;

void fragment() {
	float d = distance(UV * view, center * view);
	float edge = radius + 3.0 * sin(TIME * 6.0) + 2.0 * sin(TIME * 15.0);
	float dark = smoothstep(edge - 34.0, edge + 6.0, d) * 0.94;
	float warm = (1.0 - smoothstep(0.0, edge, d)) * 0.09;
	COLOR = vec4(mix(vec3(0.03, 0.022, 0.018), vec3(1.0, 0.6, 0.2), warm / max(warm + dark, 0.001)), max(dark, warm));
}
