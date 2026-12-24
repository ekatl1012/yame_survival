shader_type canvas_item;

// 삭망을 쓴 공운루: 앞머리에 가려져 있던 오른쪽 눈이 보인다.
#include "res://scripts/game/unru_eye.gdshaderinc"

void fragment() {
	vec4 raw = texture(TEXTURE, UV);
	if (raw.a > 0.5) {
		COLOR.rgb *= lift_hair(raw.rgb) / max(raw.rgb, vec3(0.001));
	}
}
