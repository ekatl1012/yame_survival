shader_type canvas_item;

// 보스 시오미 요루가 아라야의 모습일 때. 모습이 바뀌는 순간에만 글리치가 낀다.
uniform int frames = 1;
uniform int rows = 1;

#include "res://scripts/game/araya_glitch.gdshaderinc"

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	if (glitch > 0.0) {
		COLOR = glitch_color(UV, vec2(float(frames), float(rows)), TEXTURE_PIXEL_SIZE) * tint;
	}
}
