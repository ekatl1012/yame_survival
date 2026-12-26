// 공운루의 오른쪽 눈을 덮은 앞머리 도트에는 파란색 끝자리에 아래의 색이 적혀 있다. 그 도트면 앞머리를 걷은 색을 돌려준다.
vec3 lift_hair(vec3 raw) {
	ivec3 dot_color = ivec3(round(raw * 255.0));
	int code = 0;
	if (dot_color.r == 220 && dot_color.g == 216) {
		code = 220 - dot_color.b;
	} else if (dot_color.r == 156 && dot_color.g == 150) {
		code = 162 - dot_color.b;
	}
	if (code == 1) { // 살
		return vec3(253.0, 240.0, 236.0) / 255.0;
	}
	if (code == 2) { // 속눈썹
		return vec3(43.0, 32.0, 48.0) / 255.0;
	}
	if (code == 3) { // 눈동자
		return vec3(90.0, 200.0, 204.0) / 255.0;
	}
	if (code == 4) { // 눈동자의 그늘
		return vec3(55.0, 124.0, 126.0) / 255.0;
	}
	if (code == 5) { // 앞머리. 가려진 동안만 결의 그늘이 진다.
		return vec3(220.0, 216.0, 220.0) / 255.0;
	}
	if (code == 6) { // 흰자
		return vec3(255.0, 252.0, 250.0) / 255.0;
	}
	if (code == 7) { // 눈동자의 빛
		return vec3(168.0, 240.0, 238.0) / 255.0;
	}
	return raw;
}
