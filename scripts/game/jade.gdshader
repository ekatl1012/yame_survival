shader_type canvas_item;

// 보스 공운루가 베낀 공격을 본래의 밝기만 남기고 청록색으로 그린다.
void fragment() {
	float light = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	COLOR.rgb = mix(vec3(0.05, 0.36, 0.38), vec3(0.86, 1.0, 0.98), smoothstep(0.1, 0.95, light));
}
