shader_type canvas_item;
// 화면에 튄 피. 내 둘레는 비워 두고, 튀는 순간 가운데에서 바깥으로 퍼지며 천천히 흘러내린다.

uniform vec2 dots = vec2(640.0, 360.0);
uniform vec2 hole = vec2(0.5);
uniform float radius = 46.0;
uniform float spread = 1.0;
uniform float slide = 0.0;

void fragment() {
	vec2 at = floor(UV * dots) + 0.5;
	vec2 from = at - vec2(0.0, floor(slide * 1.2));
	vec4 blood = texture(TEXTURE, from / dots);
	float away = distance(at, hole * dots);
	if (away < radius || distance(at, dots * 0.5) > length(dots) * 0.5 * spread + 8.0) {
		blood.a = 0.0;
	}
	COLOR = vec4(blood.rgb, blood.a * COLOR.a);
}
