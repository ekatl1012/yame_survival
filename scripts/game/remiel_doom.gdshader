shader_type canvas_item;
// 사의 경계에서 4: 검붉게 가라앉은 화면에 가로로 붉은 띠가 흐른다. 도트 크기로 끊어 그린다.

uniform vec2 dots = vec2(427.0, 240.0);
uniform float depth = 0.0;
uniform float passed = 0.0;

float dice(float seed) {
	return fract(sin(seed * 91.7) * 4375.5);
}

void fragment() {
	vec2 at = floor(UV * dots);
	float grain = mod(at.x + at.y, 2.0) * 0.05;
	vec2 off = abs((at + 0.5) / dots - 0.5) * 2.0;
	float edge = floor((length(off * vec2(0.75, 0.9)) + grain) * 7.0) / 7.0;
	float glow = 0.0;
	for (int i = 0; i < 2; i++) { // 굵은 띠와 가는 띠
		float tall = i == 0 ? 19.0 : 7.0;
		float row = floor(at.y / tall) + float(i) * 40.0;
		float wide = 110.0 + 150.0 * dice(row + 3.0);
		float pace = (90.0 + 220.0 * dice(row)) * (dice(row + 9.0) < 0.25 ? -1.0 : 1.0);
		float x = at.x - floor(passed * pace) + dice(row + 5.0) * 400.0;
		float seat = floor(x / wide);
		float has = step(i == 0 ? 0.42 : 0.62, dice(seat * 7.0 + row));
		glow += has * (i == 0 ? 0.42 : 0.3) * (0.6 + 0.4 * dice(seat + row * 3.0));
	}
	glow *= clamp(1.25 - edge, 0.0, 1.0);
	vec3 color = mix(vec3(0.07, 0.01, 0.025), vec3(0.72, 0.05, 0.11), glow);
	COLOR = vec4(color, clamp(0.58 + edge * 0.24, 0.0, 0.86) * depth);
}
