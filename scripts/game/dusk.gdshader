shader_type canvas_item;
// 만상서고의 티끌: 화면 가장자리부터 어두워진다. depth 0은 그대로, 1은 가운데만 남는다.
uniform float depth = 0.0;

void fragment() {
	vec2 at = (UV - 0.5) * vec2(1.78, 1.0);
	float away = floor(length(at) * 40.0) / 40.0;
	float edge = mix(1.15, 0.16, depth);
	COLOR = vec4(0.03, 0.02, 0.06, smoothstep(edge - 0.12, edge + 0.1, away) * 0.96);
}
