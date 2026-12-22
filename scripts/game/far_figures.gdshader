shader_type canvas_item;

// 어둠 위의 공격 예고보다 위에, 어둠 속에 보이던 그대로의 밝기로 그린다. 시야 안은 본래 그림이 보인다.
uniform vec2 center = vec2(0.5);
uniform vec2 view = vec2(1280.0, 720.0);
uniform float radius = 300.0;
uniform float darkness = 0.7;

void fragment() {
	float d = length((SCREEN_UV - center) * view);
	COLOR.rgb = mix(COLOR.rgb, vec3(0.03, 0.022, 0.018), darkness);
	COLOR.a *= smoothstep(radius - 30.0, radius, d);
}
