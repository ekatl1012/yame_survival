shader_type canvas_item;

// 소환된 아군과 그 공격을 흑백으로 그린다.
void fragment() {
	COLOR.rgb = vec3(dot(COLOR.rgb, vec3(0.299, 0.587, 0.114)));
}
