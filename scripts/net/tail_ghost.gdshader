shader_type canvas_item;

// 꼬리잡기의 잔상: 그림의 모양만 남기고 준 색 하나로 채운다.
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	COLOR = vec4(tint.rgb, tint.a * step(0.5, texture(TEXTURE, UV).a));
}
