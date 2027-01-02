// 아라야의 모습이 바뀌는 순간: 두 모습의 가로 띠를 섞어 어긋나게 놓고, 둘레에 빨강과 하늘색을 어긋나게 깐다.
// 두 그림은 칸과 줄이 같아 지금 장면이 그대로 이어진다.
uniform float glitch = 0.0; // 0이면 섞지 않는다.
uniform float glitch_seed = 0.0;
uniform sampler2D glitch_from : filter_nearest;
uniform sampler2D glitch_to : filter_nearest;
uniform vec3 glitch_left : source_color = vec3(1.0, 0.157, 0.275);
uniform vec3 glitch_right : source_color = vec3(0.235, 0.863, 1.0);

float glitch_noise(float a, float b) {
	return fract(sin(a * 12.9898 + b * 78.233) * 43758.5453);
}

vec4 glitch_dot(vec2 uv, vec2 grid, vec2 pixel) {
	float cell = 1.0 / grid.y / pixel.y;
	float y = floor(fract(uv.y * grid.y) * cell);
	float band = floor((y + floor(glitch_noise(floor(y / 13.0), glitch_seed) * 5.0)) / 5.0);
	float shift = floor(glitch_noise(band, glitch_seed + 3.1) * 6.0);
	vec2 at = uv + vec2((shift < 1.0 ? -4.0 : shift < 2.0 ? -2.0 : shift < 4.0 ? 0.0 : shift < 5.0 ? 2.0 : 4.0) * pixel.x, 0.0);
	if (at.x < 0.0 || at.x > 1.0 || floor(at.x * grid.x) != floor(uv.x * grid.x)) {
		return vec4(0.0);
	}
	return glitch_noise(band, glitch_seed + 7.7) < 0.5 ? texture(glitch_from, at) : texture(glitch_to, at);
}

vec4 glitch_color(vec2 uv, vec2 grid, vec2 pixel) {
	vec4 found = glitch_dot(uv, grid, pixel);
	if (found.a < 0.5) {
		vec2 off = vec2(2.0 * pixel.x, 0.0);
		float column = floor(uv.x * grid.x);
		if (floor((uv.x - off.x) * grid.x) == column && glitch_dot(uv - off, grid, pixel).a > 0.5) {
			found = vec4(glitch_right, 1.0);
		} else if (floor((uv.x + off.x) * grid.x) == column && glitch_dot(uv + off, grid, pixel).a > 0.5) {
			found = vec4(glitch_left, 1.0);
		}
	}
	return found;
}
