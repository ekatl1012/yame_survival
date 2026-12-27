class_name Feats
## 업적 목록. 은숙님이 정한 것만 적는다. 이루면 한 번만 적히고 오른쪽 위에 알림이 뜬다.

## id: 저장에 쓰는 이름(바꾸지 않는다), name: 업적명({nickname}은 플레이어의 닉네임, 정하지 않았으면 nameless), task: 과제 내용
## 이루는 조건은 하나만 적는다. wave: 도달할 웨이브, trials: 모든 시련을 깬 횟수, stats: 모든 스탯의 값, skin: 얻을 스킨(둘이면 +로 잇는다)
## skins: 모든 스킨, met: 다 채울 도감의 갈래, deed: SaveData.do_deed()로 적는 일
## 보상은 업적 탭에서 받는다. fate: 새 판을 시작할 때마다 더 갖는 운명점, dice: 한 번 받는 YAME DICE
## 아이콘은 who(없으면 skin)가 Crests.LIST의 인물이면 그 오너먼트, 아니면 게임 아이콘이다. item이 있으면 그 아이템의 그림이다.
const LIST: Array[Dictionary] = [
	{"id": "wave_100", "name": "100번의 범람", "task": "WAVE 100 달성하기", "wave": 100, "fate": 1},
	{"id": "all_trials", "name": "시련을 딛고 나아가는", "task": "모든 시련 1회 이상 클리어", "trials": 1, "fate": 1},
	{"id": "stats_100", "name": "대머리신가요?", "task": "모든 능력치 100 이상 달성", "stats": 100, "dice": 1},
	{"id": "skin_tanu", "name": "불스아이네요!!!", "task": "타누 스킨 해금", "skin": "tanu", "dice": 1},
	{"id": "skin_sienaid", "name": "선인이면 태우고 치료하면 됩니다.", "task": "시에나이드 스킨 해금", "skin": "sienaid", "dice": 1},
	{"id": "skin_sila", "name": "AI에게 미움 받는", "task": "실라 스킨 해금", "skin": "sila", "dice": 1},
	{"id": "skin_yami", "name": "이걸 참네", "task": "야미 스킨 해금", "skin": "yami", "dice": 1},
	{"id": "skin_jogam", "name": "하루배... 백야백야", "task": "조감 스킨 해금", "skin": "jogam", "dice": 1},
	{"id": "skin_argia", "name": "기차에 치여 죽었다고요?", "task": "아르지아 스킨 해금", "skin": "argia", "dice": 1},
	{"id": "skin_gayeomae", "name": "나도 제자란 말이다", "task": "가여매 스킨 해금", "skin": "gayeomae", "dice": 1},
	{"id": "skin_eka", "name": "아비가 셋", "task": "에카 스킨 해금", "skin": "eka", "dice": 1},
	{"id": "skin_ieum", "name": "이 미친 새끼", "task": "이음 스킨 해금", "skin": "ieum", "dice": 1},
	{"id": "skin_unru", "name": "홍원에 필요한 것은 가치우", "task": "공운루 스킨 해금", "skin": "unru", "dice": 1},
	{"id": "skin_ruen", "name": "포크 숟가락? 숟가락 포크!", "task": "뤼엔 스킨 해금", "skin": "ruen", "dice": 1},
	{"id": "skin_valentina", "name": "루치오야, 이게 어렵니?", "task": "발렌치나 스킨 해금", "skin": "valentina", "dice": 1},
	{"id": "skin_ruhen", "name": "몸종(강제)이 되셨네요!", "task": "뤼헨 스킨 해금", "skin": "ruhen", "dice": 1},
	{"id": "skin_arganess", "name": "천상천하 유아독존", "task": "아르가네스 스킨 해금", "skin": "arganess", "dice": 1},
	{"id": "skin_taesun", "name": "냥냥체 안 힘드세요?", "task": "오태순 스킨 해금", "skin": "taesun", "dice": 1},
	{"id": "skin_yukino", "name": "논문 쓰러 가야지...", "task": "유키노 스킨 해금", "skin": "yukino", "dice": 1},
	{"id": "skin_trent", "name": "나는 여기서? 죽지 않는 선택을 해버려", "task": "트렌트 스킨 해금", "skin": "trent", "dice": 1},
	{"id": "skin_werna", "name": "하나, 둘, 셋! 배꼽인사!", "task": "베르나 스킨 해금", "skin": "werna", "dice": 1},
	{"id": "skin_ceres", "name": "화끈한 불꽃놀이!", "task": "세레스 스킨 해금", "skin": "ceres", "dice": 1},
	{"id": "skin_mable", "name": "ㅅ,ㅅㅅㅅㅅ사람??!!", "task": "메이블 스킨 해금", "skin": "mable", "dice": 1},
	{"id": "skin_damyeon", "name": "{nickname} 차렷.", "nameless": "담연 누나", "task": "이담연 스킨 해금", "skin": "damyeon", "dice": 1},
	{"id": "skin_pilhyeon", "name": "싸패셨군요!", "task": "표필현 스킨 해금", "skin": "pilhyeon", "dice": 1},
	{"id": "skin_seolui", "name": "성현 좋아 청년", "task": "유설의 스킨 해금", "skin": "seolui", "dice": 1},
	{"id": "skin_seonghyeon", "name": "설의 좋아 청년", "task": "이성현 스킨 해금", "skin": "seonghyeon", "dice": 1},
	{"id": "skin_seolui_seonghyeon", "name": "제발좀고백갈기라고뭐하는데", "task": "유설의, 이성현 스킨 해금", "skin": "seolui+seonghyeon", "item": "couple_ring", "dice": 1},
	{"id": "skin_jinyeong", "name": "이젠 당신이 가장 작네요!", "task": "이진영 스킨 해금", "skin": "jinyeong", "dice": 1},
	{"id": "skin_yehyeon", "name": "서울역 제일의 멘헤라", "task": "이예현 스킨 해금", "skin": "yehyeon", "dice": 1},
	{"id": "skin_taehyeon", "name": "{nickname}, 나 좋은 생각이 났다.", "nameless": "산초야", "task": "이태현 스킨 해금", "skin": "taehyeon", "dice": 1},
	{"id": "skin_rin", "name": "아이자와빼고진심다뒤졌으면", "task": "시로가네 린 스킨 해금", "skin": "rin", "dice": 1},
	{"id": "skin_rei", "name": "개성이 있었는데요? 없었습니다!", "task": "키리사키 레이 스킨 해금", "skin": "rei", "dice": 1},
	{"id": "skin_vector", "name": "아니 죽는게 구원이라니까?", "task": "벡터 스킨 해금", "skin": "vector", "dice": 1},
	{"id": "skin_dabi", "name": "무고한 세뇌의 피해자", "task": "다비 스킨 해금", "skin": "dabi", "dice": 1},
	{"id": "skin_luna", "name": "영원히 함께야♥", "task": "루나 스킨 해금", "skin": "luna", "dice": 1},
	{"id": "skin_do", "name": "... 내 주인은 미친놈인가보다.", "task": "도 스킨 해금", "skin": "do", "who": "do_slash", "dice": 1},
	{"id": "skin_siren_yukino", "name": "멘탈이 쿠크다스보다 약하시네", "task": "세이렌::유키노 스킨 해금", "skin": "siren_yukino", "dice": 1},
	{"id": "guest", "name": "마시멜로는 셀프인가요?", "task": "모닥불에 손님 부르기", "deed": "guest", "dice": 1},
	{"id": "all_skins", "name": "풀소유", "task": "모든 스킨 해금", "skins": true, "fate": 1},
	{"id": "wave_10", "name": "보스는 어떠셨나요?", "task": "처음으로 WAVE 10 클리어", "deed": "wave_10", "dice": 1},
	{"id": "all_foes", "name": "훤히 다 보여", "task": "모든 보스와 몹 도감 채우기", "met": ["boss", "mob"], "fate": 1},
	{"id": "all_items", "name": "없는 거 빼고 다 있는", "task": "모든 아이템 도감 채우기", "met": ["item"], "fate": 1},
	{"id": "party", "name": "TRPG는 친구와 함께", "task": "처음으로 멀티 플레이 하기", "deed": "party", "dice": 1},
]


## 저장된 기록으로 이뤘는지. 스탯은 판에서만 알 수 있어 has_stats()로 따로 본다.
static func is_met(feat: Dictionary) -> bool:
	if feat.has("wave"):
		return SaveData.best_wave >= feat.wave
	if feat.has("trials"):
		return Trials.LIST.all(func(trial): return SaveData.trial_clears(trial.id) >= feat.trials)
	if feat.has("skins"):
		return SaveData.skins.size() >= Skins.LIST.size()
	if feat.has("met"):
		return feat.met.all(func(chapter): return _chapter(chapter).all(func(one): return SaveData.has_met(chapter, one.id)))
	if feat.has("deed"):
		return feat.deed in SaveData.deeds
	return feat.has("skin") and Array(feat.skin.split("+")).all(func(id): return id in SaveData.skins)


static func _chapter(chapter: String) -> Array:
	return {"boss": Codex.BOSSES, "mob": Codex.MOBS}.get(chapter, []) if chapter != "item" else Items.all()


static func has_stats(feat: Dictionary, stats: PlayerStats) -> bool:
	return feat.has("stats") and stats.full().values().min() >= feat.stats


## 업적의 주인들이 Crests.LIST의 몇 번째인지. 인물과 상관없으면 비어 있다.
static func people(feat: Dictionary) -> Array:
	var who: String = feat.get("who", feat.get("skin", ""))
	return Array(who.split("+", false)).map(func(id): return Crests.LIST.find_custom(func(one): return one.id == id))


static func title(feat: Dictionary) -> String:
	return feat.name.replace("{nickname}", SaveData.nickname if SaveData.nickname else feat.get("nameless", ""))


static func reward_text(feat: Dictionary) -> String:
	return "시작 운명점 +%d" % feat.fate if feat.has("fate") else "YAME DICE +%d" % feat.dice


## 받을 수 있는 보상의 수
static func gifts() -> int:
	return LIST.filter(SaveData.can_claim).size()


## 보상으로 받은 시작 운명점. 시련에는 붙지 않는다.
static func start_fate() -> int:
	var sum := 0
	for feat in LIST:
		if feat.id in SaveData.feat_gifts:
			sum += feat.get("fate", 0)
	return sum
