class_name Modes
## 일반전과 시련 말고 따로 고르는 놀이들. Waves.play에 이 이름이 들어 있다.

const NAMES := {"rush": "연속 보스전", "dawn": "새벽까지", "fork": "갈림길", "camp": "모닥불 지키기"}
const TEXTS := { ## 혼자 시작하는 화면의 설명
	"dawn": "%d분 동안 몹이 쉬지 않고 몰려오고, %d분마다 보스가 나옵니다.\n시간이 갈수록 강해집니다. 해가 뜰 때까지 버티면 이깁니다",
	"fork": "%d웨이브로 끝나는 판입니다. %d웨이브마다 테마, 위험, 보상이\n다른 길 세 개 가운데 하나를 고릅니다",
	"camp": "가운데 모닥불을 혼자 지킵니다. 몹이 떨어뜨린 장작을\n주워 불에 가져가세요. 불이 꺼지거나 쓰러지면 끝납니다",
}


static func is_dawn() -> bool:
	return Waves.play == "dawn"


static func is_fork() -> bool:
	return Waves.play == "fork"


## 웨이브 기록과 업적에 섞이지 않고, 최고 기록을 따로 남기는 판인지
static func is_apart() -> bool:
	return is_dawn() or is_fork() or Waves.play == "camp" and not Party.is_on()


static func text(play: String) -> String:
	match play:
		"dawn": return TEXTS.dawn % [int(Balance.DAWN_TIME / 60.0), int(Balance.DAWN_BOSS_EVERY / 60.0)]
		"fork": return TEXTS.fork % [Balance.FORK_LAST, Waves.BLOCK]
	return TEXTS[play]


## 어디까지 갔는지. count는 새벽까지면 버틴 시간(초), 나머지는 웨이브
static func reach_text(play: String, count: int) -> String:
	return UiKit.clock(count) if play == "dawn" else "WAVE %d" % count


## 최고 기록을 적은 글
static func best_text(play: String) -> String:
	var best := int(SaveData.mode_best.get(play, 0))
	if best <= 0:
		return "아직 기록이 없습니다"
	var wins := int(SaveData.mode_best.get(play + "_wins", 0))
	return "최고 기록 %s" % reach_text(play, best) + ("   이긴 횟수 %d" % wins if wins > 0 else "")
