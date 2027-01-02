class_name Feats
## 업적 목록. 은숙님이 정한 것만 적는다. 이루면 한 번만 적히고 오른쪽 위에 알림이 뜬다.

## 레밀 가문의 보스. 인물이 늘면 여기에 더한다.
const REMIL := ["remiel"]

## 벤시인 보스. 과제 내용에는 누구인지 적지 않는다(은숙님).
const BANSHEES := ["sila", "yukino"]
const OUTLAWS := ["rin", "rei", "vector", "dabi"] ## 빌런과 페일러인 보스
const WRATH := ["gayeomae", "unru", "jaro", "jagong"] ## "가치우의 분노"에서 한 판에 쓰러뜨릴 보스
const THESES := 10 ## 유키노의 업적에 필요한 리치의 논문 수

const TRIUMPH_WAVE := 300 ## "인간승리"를 이루는, 쓰러진 웨이브
const QUIT_SINCE := 1798536000 ## 즉사 단축키가 나온 때(v2.0.41, 유닉스 시각). 이보다 앞서 저장한 프로필은 단축키로 쓰러진 것일 수 없다.
const HINT_PRICE := 1 ## 가린 과제 내용 하나를 여는 YAME DICE

## id: 저장에 쓰는 이름(바꾸지 않는다), name: 업적명({nickname}은 플레이어의 닉네임, 정하지 않았으면 nameless), task: 과제 내용
## nicks: 이 가운데 하나로 정할 닉네임. dice_text: YAME DICE의 수를 숫자 대신 적을 글
## 이루는 조건은 하나만 적는다. wave: 도달할 웨이브, trials: 모든 시련을 깬 횟수, stats: 모든 스탯의 값, skin: 얻을 스킨(둘이면 +로 잇는다)
## skins: 모든 스킨, met: 다 채울 도감의 갈래, deed: SaveData.do_deed()로 적는 일
## 보상은 업적 탭에서 받는다. fate: 새 판을 시작할 때마다 더 갖는 운명점, dice: 한 번 받는 YAME DICE, low와 high: 내 피해 주사위의 최솟값과 최댓값에 늘 더하는 값, elf_power와 elf_hurt: 엘프에게 가하고 받는 피해(%),
## index_power, finger_power, gayeomae_power, unru_power: 검지, 다른 손가락, 가여매, 공운루에게 가하는 피해(%, arganess_power부터도 같다. GROUPS의 무리도 된다). office_hurt: 피스 사무소 보스에게 받는 피해(%)가 줄어드는 만큼,
## mourn_power, mourn_guard: 같은 팀 사람이 쓰러져 있는 동안 늘어나는 피해와 줄어드는 받는 피해(%), mending: 받는 회복(%)
## couple: 두 사람의 스킨을 다 얻었거나, 그 스킨을 하나씩 입은 두 사람이 한 팀으로 다인전을 하면 이룬다.
## skin_gift: 받으면 얻는 스킨(둘이면 +로 잇는다), prize: 그 밖의 보상을 적은 글
## secret이면 이루기 전에는 과제 내용을 가린다. HINT_PRICE만큼 YAME DICE를 내면 미리 볼 수 있다. slay: 그 스킨(skins)을 입고 쓰러뜨릴 보스(foes, 이름이나 소속). skill이 있으면 마지막 일격이 그 스킬이어야 하고, skills면 그 가운데 하나여야 한다. 협력전에서는 누가 마지막 일격을 넣어도 모두 쓰러뜨린 것으로 친다. 여러 가지면 하나만 이루면 된다
## learn: 그 스킨(skin)을 입고 새길 별(star). closed: 열지 않았어야 하는 별. fall: 그 스킨(skin)을 입고 쓰러지기. foe면 그 보스(이름이나 소속, 시테러는 seaborn, 벤시는 banshee, 빌런과 페일러는 몹까지 outlaw, 퀸의 판 뒤집기는 queen_flip)에게, theme이면 그 테마에서, alone이면 소환수도 팀원도 없이. also는 함께 쳐주는 스킨. deeds: 여러 판에 걸쳐 모두 해야 하는 일
## lose: 그 스킨(skin)을 입고 등급이 grade 이상인 아이템을 장착했거나 가방에 넣은 채, 나나 같은 팀의 누구든(소환수도) 쓰러지기
## stars: 한 판에 별을 모두 열 테크의 첫 별(all이면 모든 테크). all이 아니면 보상은 새 판을 그 첫 별을 연 채로 시작하는 것이다.
## 아이콘은 who(없으면 skin)가 Crests.LIST의 인물이면 그 오너먼트, 아니면 게임 아이콘이다. item이 있으면 그 아이템의 그림이다.
const LIST: Array[Dictionary] = [
	{"id": "wave_100", "name": "100번의 범람", "task": "WAVE 100 달성하기", "wave": 100, "fate": 1},
	{"id": "all_trials", "name": "시련을 딛고 나아가는", "task": "모든 시련 1회 이상 클리어", "trials": 1, "fate": 1},
	{"id": "stats_100", "name": "대머리신가요?", "task": "모든 능력치 100 이상 달성", "stats": 100, "dice": 1},
	{"id": "skin_tanu", "name": "불스아이네요!!!", "task": "타누 스킨 해금", "skin": "tanu", "dice": 1},
	{"id": "skin_sienaid", "name": "선인이면 태우고 치료하면 됩니다.", "task": "시에나이드 스킨 해금", "skin": "sienaid", "dice": 1},
	{"id": "skin_sila", "name": "AI에게 미움 받는", "task": "실라 스킨 해금", "skin": "sila", "dice": 1},
	{"id": "skin_riche", "name": "예? 지랄의 시작이 여기라고요?", "task": "리케 옐바냐 스킨 해금", "skin": "riche", "dice": 1},
	{"id": "skin_callisto", "name": "절!! 호의!!! 찬!! 스!! 잖아요!!!", "task": "칼리스토 스킨 해금", "skin": "callisto", "dice": 1},
	{"id": "skin_cheonhye", "name": "누군가의 첫사랑?", "task": "이천혜 스킨 해금", "skin": "cheonhye", "dice": 1},
	{"id": "skin_shinwoo", "name": "상호확증파괴", "task": "한신우 스킨 해금", "skin": "shinwoo", "dice": 1},
	{"id": "skin_jagong", "name": "이런, {nickname}보단 내가 한 수 앞섰던 모양이군?", "nameless": "자네", "task": "자공 스킨 해금", "skin": "jagong", "dice": 1},
	{"id": "skin_jaro", "name": "자로롱~", "task": "자로 스킨 해금", "skin": "jaro", "dice": 1},
	{"id": "skin_yoru", "name": "엄마 미워 공간참", "task": "시오미 요루 스킨 해금", "skin": "yoru", "dice": 1},
	{"id": "skin_remiel", "name": "누가 붉은 안개와 합을 이겼다고?", "task": "레밀 레미엘 스킨 해금", "skin": "remiel", "dice": 1},
	{"id": "skin_matthias", "name": "중버러지", "task": "마티아스 스킨 해금", "skin": "matthias", "dice": 1},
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
	{"id": "skin_anastasia", "name": "알코올 중독자", "task": "아냐스타샤 볼코바 스킨 해금", "skin": "anastasia", "dice": 1},
	{"id": "skin_timje", "name": "배신의 아이콘", "task": "팀제 스킨 해금", "skin": "timje", "dice": 1},
	{"id": "skin_sisya", "name": "해파리 아니라고", "task": "시샤 스킨 해금", "skin": "sisya", "dice": 1},
	{"id": "skin_damyeon", "name": "{nickname} 차렷.", "nameless": "담연 누나", "task": "이담연 스킨 해금", "skin": "damyeon", "dice": 1},
	{"id": "skin_pilhyeon", "name": "싸패셨군요!", "task": "표필현 스킨 해금", "skin": "pilhyeon", "dice": 1},
	{"id": "skin_seolui", "name": "성현 좋아 청년", "task": "유설의 스킨 해금", "skin": "seolui", "dice": 1},
	{"id": "skin_seonghyeon", "name": "설의 좋아 청년", "task": "이성현 스킨 해금", "skin": "seonghyeon", "dice": 1},
	{"id": "skin_seolui_seonghyeon", "name": "제발좀고백갈기라고뭐하는데", "task": "유설의, 이성현 스킨 해금", "skin": "seolui+seonghyeon", "item": "couple_ring", "dice": 1},
	{"id": "skin_jinyeong", "name": "이젠 당신이 가장 작네요!", "task": "이진영 스킨 해금", "skin": "jinyeong", "dice": 1},
	{"id": "skin_yehyeon", "name": "서울역 제일의 멘헤라", "task": "이예현 스킨 해금", "skin": "yehyeon", "dice": 1},
	{"id": "skin_yongin", "name": "아니 그걸 왜 쳐먹어", "task": "용인::조감 스킨 해금", "skin": "yongin", "dice": 1},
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
	{"id": "dice_low", "name": "불운의 아이콘!", "task": "3연속 주사위 최솟값", "deed": "dice_low", "low": 1},
	{"id": "dice_high", "name": "행운의 아이콘!", "task": "3연속 주사위 최댓값", "deed": "dice_high", "high": 1},
	{"id": "quit_life", "name": "1구 7,045간 9,505자 1,221해 7,489경", "task": "즉사 단축키로 즉사", "deed": "quit_life", "dice": 1},
	{"id": "fall_300", "name": "인간승리", "task": "WAVE %d 이상에서 즉사 단축키 없이 사망" % TRIUMPH_WAVE, "deed": "fall_300", "dice": 1},
	{"id": "fell_tree_elf", "name": "패륜아", "task": "엘프인 상태로 세계수 부수기", "deed": "fell_tree_elf", "secret": true, "elf_power": 15, "elf_hurt": 5},
	{"id": "fell_tree", "name": "엘프들의 부모킬러", "task": "엘프가 아닌 상태로 세계수 부수기", "deed": "fell_tree", "secret": true, "elf_power": 10},
	{"id": "slay_eka", "name": "잘했다, 딸램!", "task": "이음 스킨을 입고 에카 쓰러뜨리기", "deed": "slay_eka", "slay": [{"skins": ["ieum"], "foes": ["eka"]}], "who": "ieum", "secret": true, "mourn_power": 10},
	{"id": "slay_ieum", "name": "천살[天殺]", "task": "에카 스킨을 입고 이음 쓰러뜨리기", "deed": "slay_ieum", "slay": [{"skins": ["eka"], "foes": ["ieum"]}], "who": "eka", "secret": true, "mourn_guard": 10},
	{"id": "slay_cookie", "name": "하지만 상관 없다, 이제 이 D쫀쿠는 내 것이니까.", "task": "조감 스킨을 입고 에카 쓰러뜨리기", "deed": "slay_cookie", "slay": [{"skins": ["jogam"], "foes": ["eka"]}], "who": "jogam", "secret": true, "mending": 5},
	{"id": "slay_pay", "name": "... 연봉 협상 때 보지", "task": "에카를 뺀 피스 사무소 스킨을 입고 이음 쓰러뜨리기", "deed": "slay_pay", "slay": [{"skins": ["yami", "argia", "jogam", "gayeomae", "ieum"], "foes": ["ieum"]}], "who": "ieum", "secret": true, "office_hurt": 5},
	{"id": "slay_index", "name": "지금만은, 똑똑히 기억해.", "task": "야미 스킨을 입고 단지로 검지 쓰러뜨리기", "deed": "slay_index", "slay": [{"skins": ["yami"], "foes": ["index"], "skill": "danji"}], "who": "yami", "secret": true, "index_power": 10, "finger_power": 5},
	{"id": "slay_gayeomae", "name": "사감은 없답니다", "task": "공운루 스킨을 입고 가여매 쓰러뜨리기", "deed": "slay_gayeomae", "slay": [{"skins": ["unru"], "foes": ["gayeomae"]}], "who": "unru", "secret": true, "gayeomae_power": 5},
	{"id": "slay_unru", "name": "사저의 자리를 계승하는 중입니다", "task": "가여매 스킨을 입고 공운루 쓰러뜨리기", "deed": "slay_unru", "slay": [{"skins": ["gayeomae"], "foes": ["unru"]}], "who": "gayeomae", "secret": true, "unru_power": 5},
	{"id": "slay_arganess", "name": "... 그러게 몸종 취급 하지 말았어야지.", "task": "뤼헨 스킨을 입고 아르가네스 쓰러뜨리기", "deed": "slay_arganess", "slay": [{"skins": ["ruhen"], "foes": ["arganess"]}], "who": "ruhen", "secret": true, "arganess_power": 5},
	{"id": "slay_lady", "name": "{nickname} 여사, 노망났나?", "task": "아르가네스 스킨을 입고 유키노 쓰러뜨리기, 또는 그 반대", "deed": "slay_lady", "slay": [{"skins": ["arganess"], "foes": ["yukino"]}, {"skins": ["yukino"], "foes": ["arganess"]}], "who": "arganess", "secret": true, "lady_power": 5},
	{"id": "slay_terra", "name": "Confrontation", "task": "오태순 스킨을 입고 테라기담 1 소속 인물 쓰러뜨리기", "deed": "slay_terra", "slay": [{"skins": ["taesun"], "foes": ["ruhen", "arganess", "tanu", "taesun", "yukino", "trent"]}], "who": "taesun", "secret": true, "skin_gift": "taesun_dual"},
	{"id": "slay_siren", "name": "이것이, 저의 절망[晢望]입니다.", "task": "시에나이드 스킨을 입고 세이렌::유키노 쓰러뜨리기", "deed": "slay_siren", "slay": [{"skins": ["sienaid"], "foes": ["siren_yukino"]}], "who": "sienaid", "secret": true, "prize": "시에나이드 테크 전부 해금 시 세이렌::유키노의 청정투척창 해금"},
	{"id": "slay_sienaid", "name": "... 결국 너도 절망할 뿐이야.", "task": "세이렌::유키노 스킨을 입고 시에나이드 쓰러뜨리기", "deed": "slay_sienaid", "slay": [{"skins": ["siren_yukino"], "foes": ["sienaid"]}], "who": "siren_yukino", "secret": true, "skin_gift": "siren_yukino_despair"},
	{"id": "slay_same", "name": "결국 너도 똑같아.", "task": "표필현 스킨을 입고 이담연이나 이예현 쓰러뜨리기", "deed": "slay_same", "slay": [{"skins": ["pilhyeon"], "foes": ["damyeon", "yehyeon"]}], "who": "pilhyeon", "secret": true, "skin_gift": "pilhyeon_dosal"},
	{"id": "fall_vector", "name": "삶 자체로, 누군가의 구원이니까", "task": "벡터 스킨을 입고 빌런과 페일러를 해금하지 않은 채 사망", "deed": "fall_vector", "fall": {"skin": "vector", "closed": ["villains", "failer"]}, "who": "vector", "secret": true, "skin_gift": "vector_teacher+dabi_student"},
	{"id": "cure_rei", "name": "생명의 칼날", "task": "키리사키 레이 스킨을 입고 힐 스킬 사용하기", "deed": "cure_rei", "who": "rei", "secret": true, "skin_gift": "rei_doctor"},
	{"id": "fall_unru", "name": "종욕파례위불인(從欲破禮爲不仁)", "task": "공운루 스킨을 입고 보스 공운루에게 사망", "deed": "fall_unru", "fall": {"skin": "unru", "foe": "unru"}, "who": "unru", "secret": true, "skin_gift": "unru_truth"},
	{"id": "fall_eka", "name": "벽을 넘어서지 못한 채로", "task": "에카 스킨을 입고 체스조각 테마에서 사망", "deed": "fall_eka", "fall": {"skin": "eka", "theme": "chess"}, "who": "eka", "secret": true, "skin_gift": "eka_rook"},
	{"id": "slay_taesun", "name": "야만의 극", "task": "타누 스킨을 입고 마검 스킬을 열지 않은 채 오태순 쓰러뜨리기", "deed": "slay_taesun", "slay": [{"skins": ["tanu"], "foes": ["taesun"], "closed": ["bloody", "unpack1", "unpack2", "unpack3"]}], "who": "tanu", "secret": true, "skin_gift": "tanu_savage"},
	{"id": "fall_yami", "name": "지령의 뜻대로", "task": "야미 스킨을 입고 검지에게 사망", "deed": "fall_yami", "fall": {"skin": "yami", "foe": "index"}, "who": "yami", "secret": true, "skin_gift": "yami_index"},
	{"id": "fall_ruen", "name": "내게는 아무것도 없습니다. 그것 말고는...", "task": "뤼엔 스킨을 입고 검지 별을 열지 않은 채 거미집 테마에서 사망", "deed": "fall_ruen", "fall": {"skin": "ruen", "theme": "web", "closed": ["index"]}, "who": "ruen", "secret": true, "skin_gift": "ruen_marionette"},
	{"id": "fall_valentina", "name": "다시 돌아갈 수 있을거라고... 씨발...", "task": "발렌치나 스킨을 입고 엄지 별을 열지 않은 채 거미집 테마에서 사망", "deed": "fall_valentina", "fall": {"skin": "valentina", "theme": "web", "closed": ["thumb"]}, "who": "valentina", "secret": true, "skin_gift": "valentina_fumo"},
	{"id": "slay_knight", "name": "그 애한테, 손대지 말라고 했을 텐데...!", "task": "에카나 조감 스킨을 입고 퀸 보스전에서 나이트 쓰러뜨리기", "deed": "slay_knight", "slay": [{"skins": ["eka", "jogam"], "foes": ["queen_knight"]}], "who": "jogam", "secret": true, "skin_gift": "jogam_vigil"},
	{"id": "lose_matthias", "name": "엄마, 이거 보세요..! 전설의 검이에요!!", "task": "마티아스 스킨을 입고 전설 등급 이상의 아이템을 가진 채 본인이나 아군(소환수 포함)이 사망", "deed": "lose_matthias", "lose": {"skin": "matthias", "grade": 4}, "who": "matthias", "secret": true, "skin_gift": "matthias_peterpan"},
	{"id": "fall_trent", "name": "바다로의 회귀", "task": "트렌트 스킨을 입고 시테러에게 사망", "deed": "fall_trent", "fall": {"skin": "trent", "foe": "seaborn"}, "who": "trent", "secret": true, "skin_gift": "trent_seaborn"},
	{"id": "fall_sila", "name": "버릇 고쳐야겠지?", "task": "실라 스킨을 입고 살카즈에게 사망", "deed": "fall_sila", "fall": {"skin": "sila", "foe": "banshee"}, "who": "sila", "secret": true, "skin_gift": "sila_knot"},
	{"id": "fall_queen", "name": "가족을 위한 희생은... 아프단 걸 알기에", "task": "에카 스킨을 입고 퀸의 '받아들일 수 없는'에 사망", "deed": "fall_queen", "fall": {"skin": "eka", "foe": "queen_flip"}, "who": "eka", "secret": true, "skin_gift": "ieum_end"},
	{"id": "fall_callisto", "name": "당신. ...예술적이지 않네요.", "task": "칼리스토 스킨을 장착한 채로 아군 없이 거미집에서 사망", "deed": "fall_callisto", "fall": {"skin": "callisto", "also": ["callisto_nohat"], "theme": "web", "alone": true}, "who": "callisto", "secret": true, "skin_gift": "callisto_arcas"},
	{"id": "judge_damyeon", "name": "당신이 악(惡)이라 칭한다면", "task": "이담연 스킨을 장착한 채로 죄악을 보는 눈 해금, 또는 표필현 쓰러뜨리기", "deed": "judge_damyeon", "slay": [{"skins": ["damyeon"], "foes": ["pilhyeon"]}], "learn": {"skin": "damyeon", "star": "sie_eye"}, "who": "damyeon", "secret": true, "skin_gift": "damyeon_wings"},
	{"id": "love_ways", "name": "멸망한 세계에서 사랑하는 세가지 방법", "task": "이성현, 유설의 스킨을 장착한 팀원끼리 멀티 플레이, 또는 두 사람의 별 전부 해금, 또는 보스 이성현과 유설의를 1초 이내로 함께 쓰러뜨리기", "deed": "love_ways", "couple": ["seolui", "seonghyeon"], "slay": [{"foes": ["seolui+seonghyeon"]}], "who": "seolui+seonghyeon", "item": "couple_ring", "secret": true, "skin_gift": "seolui_bride+seonghyeon_groom"},
	{"id": "jin_forms", "name": "커진 건지, 작아진 건지 모르겠구나.", "task": "한 전투에서 전인화와 소인화를 도합 30회 이상 사용하고, 이진영의 모든 별 해금", "deed": "jin_forms", "who": "jinyeong", "secret": true, "skin_gift": "jinyeong_baekcheong"},
	{"id": "slay_sila", "name": "'신뢰'하는 동료들에게", "task": "메이블 스킨을 입고 실라 쓰러뜨리기", "deed": "slay_sila", "slay": [{"skins": ["mable"], "foes": ["sila"]}], "who": "mable", "secret": true, "terra2_power": 5},
	{"id": "slay_office", "name": "회자정리 거자필리(會者定離 去者必離)", "task": "가여매 스킨을 입고 다른 피스 사무소 인물을 모두 쓰러뜨리기", "deeds": ["parted_yami", "parted_argia", "parted_eka", "parted_jogam", "parted_ieum"], "who": "gayeomae", "secret": true, "skin_gift": "gayeomae_red"},
	{"id": "slay_remil", "name": "죽은 가족을 위한 장례", "task": "레밀 레미엘 스킨을 입고 레밀 가문 쓰러뜨리기", "deed": "slay_remil", "slay": [{"skins": ["remiel"], "foes": REMIL}], "who": "remiel", "secret": true, "skin_gift": "remiel_erase"},
	{"id": "stars_terra", "name": "희망을 찾아가는, 그런 이야기 말이다.", "task": "한 판에 테라기담 1의 별 전부 열기", "stars": "terra"},
	{"id": "stars_terra2", "name": "당신을 계원으로 초대합니다.", "task": "한 판에 테라기담 2의 별 전부 열기", "stars": "terra2"},
	{"id": "stars_city", "name": "자유란 무엇이고, 가족은 무엇일까?", "task": "한 판에 도시 유람기 1의 별 전부 열기", "stars": "city"},
	{"id": "stars_city2", "name": "이곳, 도시를 유람하기 위해서.", "task": "한 판에 도시 유람기 2의 별 전부 열기", "stars": "city2"},
	{"id": "stars_dragon", "name": "용은 여러분을, 지켜보고 있습니다.", "task": "한 판에 용살기담의 별 전부 열기", "stars": "dragon_tale"},
	{"id": "stars_nahia", "name": "이곳이 나의, 히어로 아카데미아니까.", "task": "한 판에 나히아의 별 전부 열기", "stars": "nahia"},
	{"id": "stars_taedok", "name": "쌓은 설화와 이야기, 그것들이 너가 되는 것.", "task": "한 판에 태독시의 별 전부 열기", "stars": "taedok"},
	{"id": "stars_all", "name": "우리의 TRPG", "task": "한 판에 모든 테크의 모든 별 전부 열기", "stars": "all", "fate": 1},
	{"id": "hell_true", "name": "영원불멸의 지옥도", "task": "업적 \"1구 7,045간 9,505자 1,221해 7,489경\"과 \"인간승리\" 달성", "deeds": ["quit_life", "fall_300"], "who": "taehyeon", "skin_gift": "taehyeon_hell"},
	{"id": "trial_sea", "name": "이곳이 나의 바다이니", "task": "이천혜 스킨을 장착한 채로 바다 위에서 시련 클리어", "deed": "trial_sea", "who": "cheonhye", "secret": true, "skin_gift": "cheonhye_sea"},
	{"id": "robbed_riche", "name": "오히려 더한 지랄을 막았던 걸 지도?", "task": "리케에게 스탯 30% 빼앗기기, 또는 아이템 5개 이상 빼앗기기", "deed": "robbed_riche", "who": "riche", "secret": true, "skin_gift": "riche_yellow"},
	{"id": "war_hero", "name": "그대 또한, 전쟁을 아는가.", "task": "아르가네스 스킨을 장착한 채로 살카즈(유키노, 실라)나 발렌치나, 베르나, 아냐스타샤의 시련 클리어", "deed": "war_hero", "who": "arganess", "secret": true, "skin_gift": "arganess_londinium"},
	{"id": "hell_ride", "name": "나락행 열차", "task": "철도를 걷는 부츠의 열차로 피스 사무소 보스에게 피해 입히기(다인전에서는 아르지아 스킨을 장착한 채로), 또는 아르지아 스킨을 장착한 채로 피스 사무소 스킨을 장착한 아군 사망", "deed": "hell_ride", "who": "argia", "secret": true, "skin_gift": "argia_hell"},
	{"id": "thesis_ten", "name": "졸업 논문은 다 끝났나?", "task": "유키노 스킨을 장착한 채로 인벤토리에 어느 리치의 논문 10개 보유", "deed": "thesis_ten", "who": "yukino", "secret": true, "skin_gift": "yukino_prof"},
	{"id": "noble_gear", "name": "이제 누가 몸종이지?", "task": "뤼헨 스킨을 장착한 채로 아르가네스 전용 아이템과 메이블 전용 아이템으로 장착칸 모두 채우기", "deed": "noble_gear", "who": "ruhen", "secret": true, "skin_gift": "ruhen_noble"},
	{"id": "free_sword", "name": "그 아이는 배우길 좋아하는 아이", "task": "폰(검), 폰(창), 폰(망치) 스킨 중 하나를 장착한 채로 자유의 시련 클리어", "deed": "free_sword", "who": "brainwashed", "secret": true, "skin_gift": "sword_free"},
	{"id": "free_spear", "name": "그 아이는 모험을 좋아하는 아이", "task": "폰(검), 폰(창), 폰(망치) 스킨 중 하나를 장착한 채로 자유의 시련 클리어", "deed": "free_spear", "who": "brainwashed", "secret": true, "skin_gift": "spear_free"},
	{"id": "free_hammer", "name": "그 아이는 곤충을 좋아하는 아이", "task": "폰(검), 폰(창), 폰(망치) 스킨 중 하나를 장착한 채로 자유의 시련 클리어", "deed": "free_hammer", "who": "brainwashed", "secret": true, "skin_gift": "hammer_free"},
	{"id": "free_knight", "name": "그 아이는 뛰놀길 좋아하는 아이", "task": "나이트 스킨을 장착한 채로 자유의 시련 클리어", "deed": "free_knight", "who": "knight", "secret": true, "skin_gift": "knight_free"},
	{"id": "free_bishop", "name": "그 아이는 기도를 좋아하는 아이", "task": "비숍 스킨을 장착한 채로 자유의 시련 클리어", "deed": "free_bishop", "who": "bishop", "secret": true, "skin_gift": "bishop_free"},
	{"id": "free_rook", "name": "그 아이는 운동을 좋아하는 아이", "task": "룩 스킨을 장착한 채로 자유의 시련 클리어", "deed": "free_rook", "who": "rook", "secret": true, "skin_gift": "rook_free"},
	{"id": "free_all", "name": "아이들은 무엇이든 될 수 있기에", "task": "모든 체스조각 - [ 자유의지 ] 스킨 해금", "skin": "sword_free+spear_free+hammer_free+knight_free+bishop_free+rook_free", "who": "brainwashed+knight+bishop+rook", "secret": true,
		"chess_power": 5, "chess_guard": 5, "queen_power": 10, "queen_guard": 10, "prize": "체스조각에게 가하는 피해 +5%, 받는 피해 -5%, 퀸에게 가하는 피해 +10%, 퀸에게 받는 피해 -10%"},
	{"id": "free_queen", "name": "아이들은 무엇을 꿈꾸며 살아가는 걸까?", "task": "업적 \"아이들은 무엇이든 될 수 있기에\" 달성 뒤 체스조각 - [ 자유의지 ] 스킨을 장착한 채로 퀸 처치", "deed": "free_queen", "who": "brainwashed+knight+bishop+rook", "secret": true,
		"queen_xp": 10, "queen_fate": 2, "prize": "퀸 처치 시 획득 경험치 +10%, 추가 운명점 +2 획득"},
	{"id": "fall_rin", "name": "당신의 곁에 설 자격", "task": "시로가네 린 스킨을 장착한 채로 빌런 별을 열지 않고 빌런 혹은 페일러에게 사망", "deed": "fall_rin", "fall": {"skin": "rin", "also": ["rin_mask"], "foe": "outlaw", "closed": ["villains"]}, "who": "rin", "secret": true, "skin_gift": "rin_ironhead"},
	{"id": "despair_apostle", "name": "절망의 사도", "task": "시에나이드 스킨을 장착한 채로 세이렌::유키노의 절망 스킬로 시에나이드 또는 세이렌::유키노 쓰러뜨리기", "deed": "despair_apostle", "who": "sienaid", "secret": true, "slay": [{"skins": ["sienaid"], "foes": ["sienaid", "siren_yukino"], "skill": "srn_strait"}, {"skins": ["sienaid"], "foes": ["sienaid", "siren_yukino"], "skill": "srn_rapier"}], "skin_gift": "sienaid_despair+do_despair"},
	{"id": "trpg_award", "name": "올해의 TRPG 대상", "task": "닉네임을 AdamHada 또는 ㅇㄷㅁㄷ로 설정", "nicks": ["AdamHada", "ㅇㄷㅁㄷ"], "who": "tanu", "secret": true, "skin_gift": "tanu_award", "dice": 10, "dice_text": "2+0+2+6개"},
	{"id": "slay_ceres", "name": "전쟁의 참상", "task": "베르나 디 바르하이트 아래의 스킬을 뺀 베르나의 스킬로 세레스 쓰러뜨리기", "deed": "slay_ceres", "slay": [{"foes": ["ceres"], "skills": ["good_faith", "bloom_field", "warm_wool"]}], "who": "werna", "secret": true, "skin_gift": "werna_sheep"},
	{"id": "slay_timje", "name": "고대의 영혼", "task": "팀제 스킨을 입고 팀제 쓰러뜨리기", "deed": "slay_timje", "slay": [{"skins": ["timje"], "foes": ["timje"]}], "who": "timje", "secret": true, "skin_gift": "timje_possess"},
	{"id": "fair_duel", "name": "총잡이들의 결투는 정정당당해야 하는 법", "task": "세레스 스킨을 장착한 채로 보스 세레스와 1대1 상황에서 둘 중 하나가 사망", "deed": "fair_duel", "who": "ceres", "secret": true, "skin_gift": "ceres_gunner"},
	{"id": "slay_pilhyeon", "name": "에덴 제일의 멘헤라", "task": "이예현 스킨을 착용한 채로 표필현 쓰러뜨리기", "deed": "slay_pilhyeon", "slay": [{"skins": ["yehyeon"], "foes": ["pilhyeon"]}], "who": "yehyeon", "secret": true, "skin_gift": "yehyeon_judge"},
	{"id": "beat_fear", "name": "내 안의 두려움을 이기고", "task": "용인::조감 스킨을 장착한 채로 용기의 시련 클리어", "deed": "beat_fear", "who": "yongin", "secret": true, "skin_gift": "yongin_hero"},
	{"id": "gachiu_wrath", "name": "가치우의 분노", "task": "한 판에 보스 가여매, 공운루, 자로, 자공 모두 쓰러뜨리기", "deed": "gachiu_wrath", "who": "gayeomae+unru+jaro+jagong", "china_lean": Balance.WRATH_LEAN},
	{"id": "saikai", "name": "SAIKAI", "task": "료슈 스킨을 장착한 채로 시오미 요루 보스전 진입", "deed": "saikai", "who": "yoru", "secret": true, "skin_gift": "yoru_araya", "web_lean": Balance.SAIKAI_LEAN},
	{"id": "sober_day", "name": "술 없이 견딜 수 없던 그 날", "task": "아냐스타샤 볼코바 스킨을 장착한 채로 극복의 시련 혹은 무례의 시련 클리어", "deed": "sober_day", "who": "anastasia", "secret": true, "skin_gift": "anastasia_commander"},
]
## 보상이 함께 붙는 보스의 무리
const GROUPS := {"office": ["yami", "argia", "eka", "jogam", "gayeomae", "ieum"], "lady": ["jogam", "yukino", "arganess"], "terra2": ["werna", "ceres", "mable", "sila", "timje", "anastasia", "sisya", "eloise"]}
const REWARDS := {"fate": "시작 운명점 +%d", "dice": "YAME DICE +%d", "low": "주사위 최솟값 +%d", "high": "주사위 최댓값 +%d", "elf_power": "엘프에게 가하는 피해 +%d%%", "elf_hurt": "엘프에게 받는 피해 +%d%%",
	"index_power": "검지에게 가하는 피해 +%d%%", "finger_power": "손가락에게 가하는 피해 +%d%%", "gayeomae_power": "가여매에게 가하는 피해 +%d%%", "unru_power": "공운루에게 가하는 피해 +%d%%",
	"arganess_power": "아르가네스에게 가하는 피해 +%d%%", "lady_power": "조감, 유키노, 아르가네스에게 가하는 피해 +%d%%", "terra2_power": "테라기담 2 소속에게 가하는 피해 +%d%%", "office_hurt": "피스 사무소에게 받는 피해 -%d%%",
	"mourn_power": "사망해 있는 팀원이 있을 경우, 가하는 피해 +%d%%", "mourn_guard": "사망해 있는 팀원이 있을 경우, 받는 피해 -%d%%", "mending": "받는 회복 +%d%%",
	"chess_power": "체스조각에게 가하는 피해 +%d%%", "chess_guard": "체스조각에게 받는 피해 -%d%%", "queen_power": "퀸에게 가하는 피해 +%d%%", "queen_guard": "퀸에게 받는 피해 -%d%%",
	"queen_xp": "퀸 처치 시 획득 경험치 +%d%%", "queen_fate": "퀸 처치 시 추가 운명점 +%d", "china_lean": "홍원을 고르기만 했을 때 나올 확률 +%d%%", "web_lean": "거미집을 고르기만 했을 때 나올 확률 +%d%%"}
const CURES: Array[String] = ["sie_heal", "sila_135", "bloom_field", "firm_bandage", "stitch"] ## 회복이 목적인 스킬. "생명의 칼날"에 쓴다.
const STREAK := 3 ## 주사위가 이만큼 이어서 최솟값이나 최댓값이면 이룬다.

static var _gifts := {} ## 보상의 이름 -> 받은 것의 합
static var _counted := -1 ## _gifts를 셀 때 받은 보상의 수


## 저장된 기록으로 이뤘는지. 스탯은 판에서만 알 수 있어 has_stats()로 따로 본다.
static func is_met(feat: Dictionary) -> bool:
	if feat.has("wave"):
		return SaveData.best_wave >= feat.wave
	if feat.has("nicks"):
		return SaveData.nickname in feat.nicks
	if feat.has("trials"):
		return Trials.LIST.all(func(trial): return SaveData.trial_clears(trial.id) >= feat.trials)
	if feat.has("skins"):
		return Skins.earned().all(func(id): return id in SaveData.skins)
	if feat.has("met"):
		return feat.met.all(func(chapter): return _chapter(chapter).all(func(one): return SaveData.has_met(chapter, one.id)))
	if feat.has("deeds"):
		return feat.deeds.all(func(deed): return deed in SaveData.deeds)
	if feat.has("deed"):
		return feat.deed in SaveData.deeds or feat.has("couple") and feat.couple.all(func(id): return id in SaveData.skins)
	return feat.has("skin") and Array(feat.skin.split("+")).all(func(id): return id in SaveData.skins)


static func _chapter(chapter: String) -> Array:
	return {"boss": Codex.BOSSES, "mob": Codex.MOBS}.get(chapter, []) if chapter != "item" else Items.all()


## 적에게 가하는 피해가 보상으로 늘어나는 비율
static func power_against(enemy: Enemy) -> float:
	var sum := gift("elf_power") if Elvenheim.is_elf(enemy) else 0
	sum += gift(enemy.faction + "_power") if enemy.faction else 0
	sum += gift("terra2_power") if enemy is AyaoMob else 0 # 아야오도 테라기담 2 소속이다.
	sum += gift("chess_power") if enemy is Piece else 0
	if enemy.is_boss:
		sum += gift(enemy.kind_id + "_power") if REWARDS.has(enemy.kind_id + "_power") else 0
		for group: String in GROUPS:
			sum += gift(group + "_power") if enemy.kind_id in GROUPS[group] and REWARDS.has(group + "_power") else 0
	return sum / 100.0


## 적에게 받는 피해의 배수
static func hurt_from(enemy: Enemy) -> float:
	var sum := gift("elf_hurt") if Elvenheim.is_elf(enemy) else 0
	if enemy.is_boss:
		sum -= gift("office_hurt") if enemy.kind_id in GROUPS.office else 0
		sum -= gift("queen_guard") if enemy is Queen else 0
	sum -= gift("chess_guard") if enemy is Piece else 0
	return 1.0 + sum / 100.0


## 보스를 쓰러뜨렸다. skill은 마지막 일격의 스킬
static func slay(costume: String, kind: String, faction: String, skill: String, techs: TechTree) -> void:
	var skin := Skins.base(costume)
	for feat in LIST:
		for way: Dictionary in feat.get("slay", []):
			if skin in way.get("skins", [skin]) and (kind in way.foes or faction in way.foes) and way.get("skill", skill) == skill and skill in way.get("skills", [skill]) and not way.get("closed", []).any(techs.has):
				SaveData.do_deed(feat.deed)
	if skin == "gayeomae" and kind in GROUPS.office and kind != skin:
		SaveData.do_deed("parted_" + kind)


## 퀸이 쓰러졌다. 퀸은 판 뒤집기까지 끝나야 쓰러지므로 slay()와 따로 본다. costume은 바탕 스킨이 아니라 입은 그 스킨이다. "아이들은 무엇이든 될 수 있기에"를 먼저 이뤄야 한다.
static func free_queen(costume: String) -> void:
	if SaveData.has_feat("free_all") and costume in LIST[LIST.find_custom(func(feat): return feat.id == "free_all")].skin.split("+"):
		SaveData.do_deed("free_queen")


## 쓰러졌다. foes는 쓰러뜨린 보스의 이름과 소속(시테러면 seaborn)
static func fall(costume: String, foes: Array[String], theme: String, techs: TechTree, is_alone := false) -> void:
	if foes.any(BANSHEES.has):
		foes.append("banshee")
	if foes.any(OUTLAWS.has):
		foes.append("outlaw")
	for feat in LIST:
		var way: Dictionary = feat.get("fall", {})
		if way.is_empty() or way.skin != Skins.base(costume) and costume not in way.get("also", []) or way.has("alone") and not is_alone or way.get("theme", theme) != theme:
			continue
		if (not way.has("foe") or way.foe in foes) and not way.get("closed", []).any(techs.has):
			SaveData.do_deed(feat.deed)


## 보스 세레스와의 1대1이 끝났다. 이겼든 졌든 세레스의 스킨을 입고 있으면 이룬다.
static func showdown(costume: String) -> void:
	if Skins.base(costume) == Ceres.ID:
		SaveData.do_deed("fair_duel")


## 나나 같은 팀의 누군가가 쓰러졌다. 소환수도 센다. items는 내가 장착했거나 가방에 넣은 것들
static func lose(costume: String, items: Array) -> void:
	for feat in LIST:
		var way: Dictionary = feat.get("lose", {})
		if not way.is_empty() and way.skin == Skins.base(costume) and items.any(func(item): return item.grade >= way.grade):
			SaveData.do_deed(feat.deed)


## 아르지아의 스킨을 입고 있는데, 피스 사무소의 스킨을 입은 아군이 쓰러졌다.
static func lose_mate(costume: String, mate: String) -> void:
	if Skins.base(costume) == "argia" and Skins.base(mate) in GROUPS.office:
		SaveData.do_deed("hell_ride")


## 철도를 걷는 부츠의 열차가 적을 쳤다. 다인전에서는 아르지아의 스킨을 입은 사람만 이룬다.
static func ride(costume: String, enemy: Enemy) -> void:
	if Party.is_on() and Skins.base(costume) != "argia":
		return
	if enemy.is_boss and enemy is not Rival and enemy.kind_id in GROUPS.office and not RolePlay.is_on():
		SaveData.do_deed("hell_ride")


## 가진 것이 바뀌었다. 유키노의 스킨을 입고 리치의 논문을 열 편 가지면 업적을 이룬다. items는 내가 장착했거나 가방에 넣은 것들
static func gather(costume: String, items: Array) -> void:
	if Skins.base(costume) == "yukino" and items.filter(func(item): return item.get("id", "") == "lich_thesis").size() >= THESES:
		SaveData.do_deed("thesis_ten")


## 장비가 바뀌었다. 뤼헨이 다섯 칸을 모두 아르가네스와 메이블의 전용 아이템으로 채웠는지. 두 사람의 것이 하나씩은 있어야 한다.
static func gear(costume: String, equipment: Dictionary) -> void:
	if Skins.base(costume) != "ruhen" or not equipment.has_all(Items.SLOTS):
		return
	var owners := equipment.values().map(func(item): return item.get("owner", ""))
	if owners.has("arganess") and owners.has("mable") and owners.all(func(owner): return owner in ["arganess", "mable"]):
		SaveData.do_deed("noble_gear")


## 스킬을 썼다.
static func cast(costume: String, skill: String) -> void:
	if Skins.base(costume) == "rei" and skill in CURES:
		SaveData.do_deed("cure_rei")


## 다인전을 하고 있다. mates는 같은 팀 사람들이 입은 스킨. 두 스킨 중 하나를 입은 사람만 이룬다.
static func meet(costume: String, mates: Array) -> void:
	var mine := Skins.base(costume)
	for feat in LIST:
		var couple: Array = feat.get("couple", [])
		if mine in couple and mates.any(func(mate): return Skins.base(mate) in couple and Skins.base(mate) != mine):
			SaveData.do_deed(feat.deed)


## 별을 새겼다.
static func learn(costume: String, star: String) -> void:
	for feat in LIST:
		var way: Dictionary = feat.get("learn", {})
		if not way.is_empty() and way.skin == Skins.base(costume) and way.star == star:
			SaveData.do_deed(feat.deed)


static func has_stats(feat: Dictionary, stats: PlayerStats) -> bool:
	return feat.has("stats") and stats.full().values().min() >= feat.stats


## 이번 판에 그 업적의 별을 모두 열었는지. 매초 보므로 연 수가 모자라면 바로 그만둔다.
static func has_stars(feat: Dictionary, techs: TechTree) -> bool:
	if not feat.has("stars") or not (feat.stars == "all" or techs.has(feat.stars)):
		return false
	return _has_all(feat, techs.opened().size(), techs.has)


## 별을 모두 연 갈래들(업적의 stars). 전적에 함께 적어, 나중에 별이 더해져도 그때 다 연 것으로 남긴다.
static func full_of(techs: TechTree) -> Array:
	return LIST.filter(func(feat): return has_stars(feat, techs)).map(func(feat): return feat.stars)


## 업적이 생기기 전에 저장한 프로필에 "인간승리"를 이룬 판이 있는지
static func has_old_fall() -> bool:
	return SaveData.records.any(func(record):
		var wave := int(record.get("wave", 0))
		if wave < TRIUMPH_WAVE or wave > SaveData.best_wave or record.get("trial", "") != "" or record.get("play", "") != "": # 최고 웨이브로 남은 판만
			return false
		return _saved_at(record) < QUIT_SINCE)


## 저장한 프로필 가운데, 저장하던 때에 있던 그 업적의 별을 모두 연 것이 있는지. 게임을 켤 때만 본다.
static func has_old_stars(feat: Dictionary) -> bool:
	return feat.has("stars") and SaveData.records.any(func(record):
		if record.get("full") is Array:
			return feat.stars in record.full
		var opened = record.get("stars")
		if not opened is Array or opened.is_empty():
			return false
		var saved := _saved_at(record)
		var later := [] # 저장한 뒤에 더해진 별
		for step: Array in Techs.ADDED:
			if saved < Time.get_unix_time_from_datetime_string(step[0] + ":00"):
				later.append_array(step[1])
		return _has_all(feat, opened.size() + later.size(), func(id): return id in opened or id in later))


## 전적을 저장한 때(유닉스 시각). 전적에는 그 컴퓨터의 시각으로 적혀 있다. 모르면 INF
static func _saved_at(record: Dictionary) -> float:
	var date := str(record.get("date", ""))
	return Time.get_unix_time_from_datetime_string(date + ":00") - int(Time.get_time_zone_from_system().bias) * 60.0 if date.length() == 16 else INF


static func _has_all(feat: Dictionary, count: int, has: Callable) -> bool:
	return Techs.LIST.all(func(tech): return feat.stars not in ["all", tech.stars[0].id] or count >= tech.stars.size() and tech.stars.all(func(star): return star.has("waits_for") or has.call(star.id)))


## 보상으로 받은, 새 판을 연 채로 시작하는 별들. 시작 운명점처럼 시련과 RP 모드에는 없다.
static func start_stars() -> Array:
	if Waves.trial != "" or RolePlay.is_on():
		return []
	var ids := LIST.filter(func(feat): return feat.has("stars") and feat.id in SaveData.feat_gifts).map(func(feat): return feat.stars)
	return Techs.LIST.map(func(tech): return tech.stars[0]).filter(func(star): return star.id in ids)


## 업적의 주인들이 Crests.LIST의 몇 번째인지. 인물과 상관없으면 비어 있다.
static func people(feat: Dictionary) -> Array:
	var who: String = feat.get("who", feat.get("skin", ""))
	return Array(who.split("+", false)).map(func(id): return Crests.LIST.find_custom(func(one): return one.id == id))


static func title(feat: Dictionary, nickname := SaveData.nickname) -> String:
	return feat.name.replace("{nickname}", nickname if nickname else feat.get("nameless", "")).strip_edges()


## 그 사람의 머리 위에 띄울 업적명. 띄우지 않으면 빈 문자열
static func honor(id: String, nickname: String) -> String:
	var at := LIST.find_custom(func(feat): return feat.id == id)
	return title(LIST[at], nickname) if at >= 0 else ""


static func reward_text(feat: Dictionary) -> String:
	if feat.has("skin_gift"):
		var given := skin_gifts(feat).map(func(id): return "스킨 " + Skins.LIST[id].name)
		if feat.has("dice"):
			given.append("YAME DICE " + feat.get("dice_text", "+%d" % feat.dice))
		if feat.has("web_lean"):
			given.append(REWARDS.web_lean % feat.web_lean)
		return ", ".join(given)
	if feat.has("prize"):
		return feat.prize
	if feat.get("stars", "all") != "all":
		return "%s 별을 연 채로 시작" % Techs.LIST.filter(func(tech): return tech.stars[0].id == feat.stars)[0].name
	return ", ".join(REWARDS.keys().filter(func(key): return feat.has(key)).map(func(key): return REWARDS[key] % feat[key]))


## 업적에 딸린 대사: 보상으로 주는 스킨의 것. 없으면 빈 목록
static func lines(feat: Dictionary) -> Array:
	return Skins.LIST[skin_gifts(feat)[0]].get("lines", []) if feat.has("skin_gift") else []


## 보상으로 주는 스킨들
static func skin_gifts(feat: Dictionary) -> Array:
	return Array(feat.get("skin_gift", "").split("+", false))


## 그 스킨을 보상으로 주는 업적. 없으면 빈 사전
static func of_skin(id: String) -> Dictionary:
	var at := LIST.find_custom(func(feat): return id in skin_gifts(feat))
	return LIST[at] if at >= 0 else {}


## 받을 수 있는 보상의 수
static func gifts() -> int:
	return LIST.filter(SaveData.can_claim).size()


## 보상으로 받은 시작 운명점
static func start_fate() -> int:
	return gift("fate")


## 보상으로 받은, 판마다 붙는 것(dice 말고 모두)의 합. 시련과 RP 모드에는 붙지 않는다.
static func gift(key: String) -> int:
	if Waves.trial != "" or RolePlay.is_on():
		return 0
	if _counted != SaveData.feat_gifts.size():
		_counted = SaveData.feat_gifts.size()
		_gifts = {}
		for kind: String in REWARDS:
			_gifts[kind] = 0
		for feat in LIST:
			for name: String in _gifts:
				if feat.id in SaveData.feat_gifts:
					_gifts[name] += feat.get(name, 0)
	return _gifts[key]
