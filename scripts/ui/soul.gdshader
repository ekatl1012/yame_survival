shader_type canvas_item;

// 캐릭터를 별빛으로 된 영혼처럼 그린다. 발끝으로 갈수록 흩어진다.
uniform int rows = 3; // 그림 한 장에 세로로 들어 있는 방향의 수
uniform float tall = 42.0; // 한 칸의 높이. 큰 칸은 둘레의 여백이 고르게 늘어나 있다.

void fragment() {
	vec4 dot_color = texture(TEXTURE, UV);
	float light = dot(dot_color.rgb, vec3(0.333));
	float height = (fract(UV.y * float(rows)) * tall - (tall - 42.0) / 2.0) / 42.0;
	vec2 cell = floor(UV / TEXTURE_PIXEL_SIZE);
	float shimmer = floor(2.0 * sin(TIME * 2.0 - cell.y * 0.7) + 0.5) * 0.06;
	float fade = 1.0 - smoothstep(0.74, 1.0, height);
	vec3 color = mix(vec3(0.2, 0.25, 0.72), vec3(0.9, 0.94, 1.0), clamp(light * light * 1.2 + shimmer, 0.0, 1.0));
	COLOR = vec4(color, dot_color.a * fade * (0.78 + shimmer));
}
