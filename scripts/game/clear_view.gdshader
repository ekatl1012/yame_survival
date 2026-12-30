shader_type canvas_item;

// 그림의 모양 그대로 한 색으로 칠한다. 네 방향으로 한 칸씩 어긋나게 깔아 캐릭터의 외곽선이 된다.
uniform vec4 color : source_color = vec4(1.0, 0.97, 0.86, 1.0);

void fragment() {
	COLOR = vec4(color.rgb, step(0.5, texture(TEXTURE, UV).a) * COLOR.a / max(texture(TEXTURE, UV).a, 0.001));
}
