shader_type canvas_item;

// 도트 크기로 끊어 그린 원형 시야. 밖으로 갈수록 네 단계로 어두워진다.
uniform vec2 center = vec2(0.5);
uniform vec2 view = vec2(1280.0, 720.0);
uniform float radius = 300.0;
uniform float darkness = 0.95; // 시야 밖을 얼마나 가리는지
const float PX = 3.0;

void fragment() {
	vec2 cell = floor((UV * view - center * view) / PX);
	float d = length(cell + 0.5) * PX;
	float edge = radius + PX * floor(1.5 * sin(TIME * 5.0) + 0.5);
	float checker = mod(cell.x + cell.y, 2.0) * 0.5;
	float t = clamp((d - edge + 30.0) / 36.0, 0.0, 1.0);
	float dark = min(floor(t * 4.0 + checker), 4.0) / 4.0 * darkness;
	float warm = floor((1.0 - smoothstep(0.0, edge, d)) * 5.0 + checker) / 5.0 * 0.09;
	COLOR = vec4(mix(vec3(0.03, 0.022, 0.018), vec3(1.0, 0.6, 0.2), warm / max(warm + dark, 0.001)), max(dark, warm));
}
