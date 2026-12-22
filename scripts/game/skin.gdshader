shader_type canvas_item;

// 스킨을 입은 플레이어: 같은 모습의 적과 헷갈리지 않게 금색 외곽선을 두르고, 흐트러지면 몸에 노란 균열을 그린다.
uniform int frames = 1;
uniform bool cracked = false;
uniform sampler2D cracks : filter_nearest;
uniform vec4 gold : source_color = vec4(0.94, 0.85, 0.46, 1.0);

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	float frame = floor(UV.x * float(frames));
	if (texture(TEXTURE, UV).a < 0.5) {
		for (int i = 0; i < 4; i++) {
			vec2 way = i == 0 ? vec2(1.0, 0.0) : i == 1 ? vec2(-1.0, 0.0) : i == 2 ? vec2(0.0, 1.0) : vec2(0.0, -1.0);
			vec2 at = UV + way * TEXTURE_PIXEL_SIZE;
			if (at.y > 0.0 && at.y < 1.0 && floor(at.x * float(frames)) == frame && texture(TEXTURE, at).a > 0.5) {
				COLOR = gold;
			}
		}
	} else if (cracked) {
		// 균열 그림은 발밑의 가운데에 맞춘다.
		vec2 cell = vec2(size.x / float(frames), size.y);
		vec2 sheet = vec2(textureSize(cracks, 0));
		vec2 dot_at = vec2(fract(UV.x * float(frames)) * cell.x - cell.x / 2.0 + sheet.x / 2.0, UV.y * size.y - size.y + sheet.y);
		vec4 crack = texture(cracks, dot_at / sheet);
		if (dot_at.x > 0.0 && dot_at.x < sheet.x && dot_at.y > 0.0 && crack.a > 0.5) {
			COLOR = crack;
		}
	}
}
