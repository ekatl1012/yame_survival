shader_type canvas_item;

// 시야 안은 바닥에 그린 예고가 보이므로, 어둠 위에는 시야 밖만 그린다.
uniform vec2 center = vec2(0.5);
uniform vec2 view = vec2(1280.0, 720.0);
uniform float radius = 300.0;

void fragment() {
	float d = length((SCREEN_UV - center) * view);
	COLOR.a *= 0.75 * smoothstep(radius - 30.0, radius, d);
}
