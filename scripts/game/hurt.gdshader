shader_type canvas_item;
// 도트 크기로 끊어진 붉은 테두리. 가운데는 옅어서 싸움이 그대로 보인다.

uniform float depth = 0.0;
uniform vec3 tint = vec3(0.82, 0.05, 0.05);
const vec2 DOTS = vec2(320.0, 180.0);

void fragment() {
	vec2 at = floor(UV * DOTS);
	vec2 off = abs((at + 0.5) / DOTS - 0.5) * 2.0;
	float edge = smoothstep(0.1, 1.05, length(off));
	float grain = mod(at.x + at.y, 2.0) * 0.06;
	float level = floor((edge + grain) * 8.0) / 8.0;
	COLOR = vec4(tint, (0.2 + level * 0.7) * depth);
}
