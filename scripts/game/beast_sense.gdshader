shader_type canvas_item;
// 그림의 모양만 남기고 어두운 보랏빛으로 칠한다.

void fragment() {
	COLOR = vec4(0.27, 0.23, 0.42, texture(TEXTURE, UV).a * 0.85);
}
