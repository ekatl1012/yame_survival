shader_type canvas_item;

// 스킨을 입은 플레이어: 같은 모습의 적과 헷갈리지 않게 금색 외곽선을 두르고, 흐트러지면 몸에 노란 균열을 그린다.
uniform int frames = 1;
uniform int rows = 1;
uniform float lift = 0.0; // 서 있는 그림보다 발밑의 여백이 더 넓은 만큼(도트)
uniform bool cracked = false;
uniform bool threads = false; // 실라처럼 가는 실을 두르는 모습. 실에는 외곽선을 두르지 않는다.
uniform bool inky = false; // 라 마리오네트 데 헤르메스처럼 먹이 흩날리는 모습. 먹에는 외곽선을 두르지 않는다.
uniform bool wisps = false; // 일 푸모 파사토처럼 연기를 두르는 모습. 살짝 비치게 그린 것(연기, 머리 위의 붉은 눈, 칼 자국)에는 외곽선을 두르지 않는다.
uniform bool eyes_open = false; // 공운루가 삭망을 써서 앞머리에 가린 눈이 보인다.
uniform sampler2D cracks : filter_nearest;
uniform float faint = 1.0; // 시샤의 진혼곡처럼 몸이 거의 사라질 때 외곽선도 함께 흐려진다.
uniform vec4 gold : source_color = vec4(0.94, 0.85, 0.46, 1.0);

#include "res://scripts/game/unru_eye.gdshaderinc"
#include "res://scripts/game/araya_glitch.gdshaderinc"

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

// 가장 까만 색은 먹에만 쓴다.
bool is_ink(vec4 dot) {
	return dot.a > 0.5 && max(dot.r, max(dot.g, dot.b)) < 0.06;
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 grid = vec2(float(frames), float(rows));
	vec2 frame = floor(UV * grid);
	if (glitch > 0.0) {
		COLOR = glitch_color(UV, grid, TEXTURE_PIXEL_SIZE) * tint;
		COLOR.a *= faint;
	} else if (texture(TEXTURE, UV).a < 0.5) {
		for (int i = 0; i < 4; i++) {
			vec2 way = i == 0 ? vec2(1.0, 0.0) : i == 1 ? vec2(-1.0, 0.0) : i == 2 ? vec2(0.0, 1.0) : vec2(0.0, -1.0);
			vec2 at = UV + way * TEXTURE_PIXEL_SIZE;
			if (at.y > 0.0 && at.y < 1.0 && floor(at * grid) == frame && texture(TEXTURE, at).a > 0.5) {
				bool thick = true;
				if (threads) { // 실은 한두 도트로 끊긴다. 도트가 넷 넘게 이어지고 양옆도 차 있어야 몸이다.
					vec2 on = way * TEXTURE_PIXEL_SIZE;
					vec2 side = way.yx * TEXTURE_PIXEL_SIZE;
					thick = texture(TEXTURE, at + on * 2.0).a > 0.5 && texture(TEXTURE, at + on * 3.0).a > 0.5 && texture(TEXTURE, at + on + side).a > 0.5 && texture(TEXTURE, at + on - side).a > 0.5;
				}
				if (inky) { // 먹의 가장자리에는 잿빛도 섞여 있어 안쪽의 두 도트까지 본다.
					vec2 on = way * TEXTURE_PIXEL_SIZE;
					thick = texture(TEXTURE, at + on * 2.0).a > 0.5 && texture(TEXTURE, at + on * 3.0).a > 0.5 && !is_ink(texture(TEXTURE, at)) && !is_ink(texture(TEXTURE, at + on)) && !is_ink(texture(TEXTURE, at + on * 2.0));
				}
				if (wisps) {
					thick = texture(TEXTURE, at).a > 0.99;
				}
				if (thick) {
					COLOR = vec4(gold.rgb, gold.a * faint);
				}
			}
		}
	} else {
		if (eyes_open) {
			vec3 raw = texture(TEXTURE, UV).rgb;
			COLOR.rgb *= lift_hair(raw) / max(raw, vec3(0.001));
		}
		if (cracked) {
			// 균열 그림은 발밑의 가운데에 맞춘다.
			vec2 cell = size / grid;
			vec2 sheet = vec2(textureSize(cracks, 0));
			vec2 at = fract(UV * grid) * cell;
			vec2 dot_at = vec2(at.x - cell.x / 2.0 + sheet.x / 2.0, at.y - cell.y + lift + sheet.y);
			vec4 crack = texture(cracks, dot_at / sheet);
			if (dot_at.x > 0.0 && dot_at.x < sheet.x && dot_at.y > 0.0 && dot_at.y < sheet.y && crack.a > 0.5) {
				COLOR = crack;
			}
		}
	}
}
