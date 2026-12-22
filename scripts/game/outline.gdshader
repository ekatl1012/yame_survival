shader_type canvas_item;

// 어두운 바닥에서도 보이도록 몸 둘레에 도트 한 칸의 밝은 외곽선을 두른다.
uniform int frames = 1; // 옆 장면의 도트가 묻어나지 않게 한다.
uniform vec4 color : source_color = vec4(0.62, 0.68, 0.78, 1.0);

void fragment() {
	if (texture(TEXTURE, UV).a < 0.5) {
		float frame = floor(UV.x * float(frames));
		for (int i = 0; i < 4; i++) {
			vec2 way = i == 0 ? vec2(1.0, 0.0) : i == 1 ? vec2(-1.0, 0.0) : i == 2 ? vec2(0.0, 1.0) : vec2(0.0, -1.0);
			vec2 at = UV + way * TEXTURE_PIXEL_SIZE;
			if (at.y > 0.0 && at.y < 1.0 && floor(at.x * float(frames)) == frame && texture(TEXTURE, at).a > 0.5) {
				COLOR = color;
			}
		}
	}
}
