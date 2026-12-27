class_name Hangul
## 한글을 낱자로 푼다. 아직 다 적지 않은 글자로도 찾을 수 있게 한다.

const LEADS := ["ㄱ", "ㄲ", "ㄴ", "ㄷ", "ㄸ", "ㄹ", "ㅁ", "ㅂ", "ㅃ", "ㅅ", "ㅆ", "ㅇ", "ㅈ", "ㅉ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"]
const VOWELS := ["ㅏ", "ㅐ", "ㅑ", "ㅒ", "ㅓ", "ㅔ", "ㅕ", "ㅖ", "ㅗ", "ㅗㅏ", "ㅗㅐ", "ㅗㅣ", "ㅛ", "ㅜ", "ㅜㅓ", "ㅜㅔ", "ㅜㅣ", "ㅠ", "ㅡ", "ㅡㅣ", "ㅣ"]
const TAILS := ["", "ㄱ", "ㄲ", "ㄱㅅ", "ㄴ", "ㄴㅈ", "ㄴㅎ", "ㄷ", "ㄹ", "ㄹㄱ", "ㄹㅁ", "ㄹㅂ", "ㄹㅅ", "ㄹㅌ", "ㄹㅍ", "ㄹㅎ", "ㅁ", "ㅂ", "ㅂㅅ", "ㅅ", "ㅆ", "ㅇ", "ㅈ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"]


## "검" -> "ㄱㅓㅁ". 한글이 아닌 글자는 그대로 둔다.
static func split(text: String) -> String:
	var out := ""
	for letter in text:
		var code := letter.unicode_at(0) - 0xAC00
		if code < 0 or code >= LEADS.size() * VOWELS.size() * TAILS.size():
			out += letter
		else:
			out += LEADS[code / (VOWELS.size() * TAILS.size())] + VOWELS[code / TAILS.size() % VOWELS.size()] + TAILS[code % TAILS.size()]
	return out
