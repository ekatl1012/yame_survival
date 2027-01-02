class_name Skins
extends RefCounted
## 테크 하나의 갈래를 끝까지 열면 얻는 스킨. 얻은 스킨은 SaveData에 남아 죽어도 사라지지 않는다.

const PEOPLE := 5 ## 사람 그림의 장면 수. 서기, 걷기, 준비, 공격, 흐트러짐
const PIECES := 3 ## 체스 기물 그림의 장면 수. 서기, 준비, 공격

## 갈래의 첫 별 id -> 스킨. id가 별과 다르면 star에 적는다. base는 업적으로 얻는 다른 모습의 본래 스킨이고, 동작과 인물은 그것을 따른다. lines는 얻으면 스킨 탭에 보이는 대사(*별표*로 감싸면 기울임), fx는 이 스킨을 입으면 바뀌는 연출의 그림, song은 입은 사람이 있는 판에서 모두에게 들리는 노래(SkinSong), crown은 머리 위로 솟은 무기가 있을 때 머리끝이 그림의 위에서 몇 번째 도트인지, face는 얼굴이 가운데에 없을 때 얼굴 칸의 왼쪽 위, threads는 가는 실이나 오선에 외곽선을 두르지 않을지이다.
const LIST := {
	"sword": {"name": "폰(검)", "sheet": preload("res://assets/sprites/pawn_sword.png"), "frames": PIECES},
	"sword_free": {"name": "폰(검) - [ 자유의지 ]", "sheet": preload("res://assets/sprites/boss_sword_free.png"), "frames": PEOPLE, "base": "sword", "left": true,
		"lines": ["참 똑부러지고 착한 아이죠?", "저렇게 공부를 좋아하니 뭐든 될 수 있겠네요."]},
	"spear": {"name": "폰(창)", "sheet": preload("res://assets/sprites/pawn_spear.png"), "frames": PIECES},
	"spear_free": {"name": "폰(창) - [ 자유의지 ]", "sheet": preload("res://assets/sprites/boss_spear_free.png"), "frames": PEOPLE, "base": "spear", "left": true,
		"lines": ["참 탐험적이고 거침없는 아이죠?", "저렇게 모험을 좋아하니 뭐든 될 수 있겠네요."]},
	"hammer": {"name": "폰(망치)", "sheet": preload("res://assets/sprites/pawn_hammer.png"), "frames": PIECES},
	"hammer_free": {"name": "폰(망치) - [ 자유의지 ]", "sheet": preload("res://assets/sprites/boss_hammer_free.png"), "frames": PEOPLE, "base": "hammer", "left": true,
		"lines": ["참 호기심 넘치고 독특한 아이죠?", "저렇게 생명을 좋아하니 뭐든 될 수 있겠네요."]},
	"knight": {"name": "나이트", "sheet": preload("res://assets/sprites/piece_knight.png"), "frames": PIECES},
	"knight_free": {"name": "나이트 - [ 자유의지 ]", "sheet": preload("res://assets/sprites/boss_knight_free.png"), "frames": PEOPLE, "base": "knight", "left": true,
		"lines": ["참 자유분방하고 활발한 아이죠?", "저렇게 뛰놀길 좋아하니 뭐든 될 수 있겠네요."]},
	"bishop": {"name": "비숍", "sheet": preload("res://assets/sprites/piece_bishop.png"), "frames": PIECES},
	"bishop_free": {"name": "비숍 - [ 자유의지 ]", "sheet": preload("res://assets/sprites/boss_bishop_free.png"), "frames": PEOPLE, "base": "bishop", "left": true,
		"lines": ["참 차분하고 성숙한 아이죠?", "저렇게 기도를 좋아하니 뭐든 될 수 있겠네요."]},
	"rook": {"name": "룩", "sheet": preload("res://assets/sprites/piece_rook.png"), "frames": PIECES},
	"rook_free": {"name": "룩 - [ 자유의지 ]", "sheet": preload("res://assets/sprites/boss_rook_free.png"), "frames": PEOPLE, "base": "rook", "left": true,
		"lines": ["참 과묵하고 성실한 아이죠?", "저렇게 운동을 좋아하니 뭐든 될 수 있겠네요."]},
	"yami": {"name": "야미", "sheet": preload("res://assets/sprites/boss_yami.png"), "frames": PEOPLE},
	"yami_index": {"name": "야미 - [ 검지의 검 ]", "sheet": preload("res://assets/sprites/boss_yami_index.png"), "frames": PEOPLE, "base": "yami",
		"lines": ["지령의 뜻대로 내가 났으니.", "나의 검 또한 지령대로 휘둘러져야겠지."]},
	"argia": {"name": "아르지아", "sheet": preload("res://assets/sprites/boss_argia.png"), "frames": PEOPLE},
	"argia_hell": {"name": "아르지아 - [ 지옥락 ]", "sheet": preload("res://assets/sprites/boss_argia_hell.png"), "frames": PEOPLE, "base": "argia", "left": true, # 기차의 앞머리가 왼쪽에 있는 그림
		"fx": {"whack": "hell_whack", "mud": "hell_mud", "train": "hell_ride"},
		"lines": ["그래, 모두 사라졌나...", "같이 떨어지자고, 지옥 깊은 곳의 나락으로."]},
	"eka": {"name": "에카", "sheet": preload("res://assets/sprites/boss_eka.png"), "frames": PEOPLE},
	"eka_rook": {"name": "에카 - [ 룩 ]", "sheet": preload("res://assets/sprites/boss_eka_rook.png"), "frames": PEOPLE, "base": "eka",
		"lines": ["... 제 이름이요? 룩은 룩이죠.", "... ... ... 아무것도 기억나지 않아.", "아무것도 생각하지 않아도 돼."]},
	"jogam": {"name": "조감", "sheet": preload("res://assets/sprites/boss_jogam.png"), "frames": PEOPLE},
	"jogam_vigil": {"name": "조감 - [ 백야상주 ]", "sheet": preload("res://assets/sprites/boss_jogam_vigil.png"), "frames": PEOPLE, "base": "jogam", "wisps": true,
		"lines": ["... 이 할애비가 늦어서 미안하다, 하린아.", "그러니, 내 손으로 네 장례는 치러줘야겠지?", "상주로서의 상복은 이걸로 하마."],
		"fx": {"clock": "vigil_clock", "ground": "vigil_ground", "harpoon": "vigil_harpoon", "barrage": "vigil_wing"}},
	"gayeomae": {"name": "가여매", "sheet": preload("res://assets/sprites/boss_gayeomae.png"), "frames": PEOPLE},
	"gayeomae_red": {"name": "가여매 - [ 혈화군주 ]", "sheet": preload("res://assets/sprites/boss_gayeomae_red.png"), "frames": PEOPLE, "base": "gayeomae",
		"lines": ["내게서 나의 가족을 앗아갈 뿐인 사대 세가를,", "단 한 명만을 남기고 모두 죽여라.", "그들 또한 나와 같아지도록.", "만난 이는 떠나갈 뿐, 떠나간 이는 이별할 뿐."]},
	"ieum": {"name": "이음", "sheet": preload("res://assets/sprites/boss_ieum.png"), "frames": PEOPLE},
	"ieum_end": {"name": "이음 - [ 끝 ]", "sheet": preload("res://assets/sprites/boss_ieum_end.png"), "frames": PEOPLE, "base": "ieum", "crown": 50, "face": Vector2(70, 44), "threads": true,
		"lines": ["....더 이상 의미가 없군", "끝내지, 모든 것을.", "*띡띡띡띡띡띡띡띡띡띡띡띡*", "*띡띡띡띡띡띡띡띡띡띡띡띡*", "*띡띡띡띡띡띡띡띡띡띡띡...*"]},
	"tanu": {"name": "타누", "sheet": preload("res://assets/sprites/boss_tanu.png"), "frames": PEOPLE},
	"tanu_savage": {"name": "타누 - [ 야만인 ]", "sheet": preload("res://assets/sprites/boss_tanu_savage.png"), "frames": PEOPLE, "base": "tanu",
		"lines": ["문명이요?", ".. 머리 아프게.", "그냥 다 부수면 되는 거죠?"]},
	"tanu_award": {"name": "타누 - [ 2026 TRPG 대상 ]", "sheet": preload("res://assets/sprites/boss_tanu_award.png"), "frames": PEOPLE, "base": "tanu",
		"fx": {"yap": "award_yap", "tanu_slam": "award_slam", "tanu_heart": "award_heart", "unpack1": "award_unpack1", "unpack2": "award_unpack2", "unpack3": "award_unpack3", "scent": "award_scent", "bullseye": "award_bullseye"},
		"lines": ["2026 HYPER YAME TRPG&장편 TRPG 서버", "올해의 TRPG 대상"]},
	"arganess": {"name": "아르가네스", "sheet": preload("res://assets/sprites/boss_arganess.png"), "frames": PEOPLE},
	"arganess_londinium": {"name": "아르가네스 - [ 런더니움 전쟁 영웅 ]", "sheet": preload("res://assets/sprites/boss_arganess_londinium.png"), "frames": PEOPLE, "base": "arganess",
		"fx": {"flame": "lon_flame", "inferno": "lon_inferno", "wheel": "lon_wheel", "deathfire": "lon_deathfire", "burst": "lon_burst"},
		"lines": ["... 그래, 그 더러운 것들이 기어코 이 몸이 거하는 곳에 감히 발디딤하였느냐.", "전쟁이라니, 이 무슨 거대한 추태인지.", "결코 귀족의 품위를 잃지 말라. 이는 즉 고귀함과 고결함이니.", "이 몸 또한, 귀족의 의무를 다하겠다."]},
	"ruhen": {"name": "뤼헨", "sheet": preload("res://assets/sprites/boss_ruhen.png"), "frames": PEOPLE},
	"ruhen_noble": {"name": "뤼헨 - [ 고귀한 방패 ]", "sheet": preload("res://assets/sprites/boss_ruhen_noble.png"), "frames": PEOPLE, "base": "ruhen",
		"fx": {"ram": "nob_ram", "harden_up": "nob_harden", "solid": "nob_solid"},
		"lines": ["아, 간만에 뵙습니다.", "\"그대, 겉보기가 꽤나 괜찮아졌구나. 헌데 요즘은 몸종이 몸종을 쓰느냐?\"", "\"차려 입은 게 어색하다냥!\"", "\"저런 게 문명이군요!!\"", "... 제가 사실 귀족이었다고 하면, 아무도 안 믿어주실 거죠?"]},
	"yukino": {"name": "유키노", "sheet": preload("res://assets/sprites/boss_yukino.png"), "frames": PEOPLE},
	"yukino_prof": {"name": "유키노 - [ 교수 ]", "sheet": preload("res://assets/sprites/boss_yukino_prof.png"), "frames": PEOPLE, "base": "yukino",
		"fx": {"soul": "prof_soul", "grip": "prof_grip", "eclipse": "prof_eclipse", "total_eclipse": "prof_total_eclipse", "domain": "prof_domain"},
		"lines": ["... 프레몬트 님, 졸업인가요? 진짜요?", "저 이제 논문 더 안 써도 돼요?", "\"논문은 교수가 돼서도 써야지.\""]},
	"taesun": {"name": "오태순", "sheet": preload("res://assets/sprites/boss_taesun.png"), "frames": PEOPLE},
	"taesun_dual": {"name": "오태순 - [ 이중인격 ]", "sheet": preload("res://assets/sprites/boss_taesun_dual.png"), "frames": PEOPLE, "base": "taesun",
		"lines": ["너와 나는 결국 하나인 걸 알잖아.", "받아들여, 진실한 너를.", "그래, 그렇게... 마주보는 거야."]},
	"trent": {"name": "트렌트", "sheet": preload("res://assets/sprites/boss_trent.png"), "frames": PEOPLE},
	"trent_seaborn": {"name": "트렌트 - [ 시테러 ]", "sheet": preload("res://assets/sprites/boss_trent_seaborn.png"), "frames": PEOPLE, "base": "trent", "crown": 50, "face": Vector2(88, 68),
		"lines": ["ê¹¨ì§„ ê¸€ìž ë§Œë“¤ê¸° ìšìƒ í•œ ê²€ìƒ‰ì"]}, ## 일부러 깨진 글자(은숙님이 준 그대로)
	"unru": {"name": "공운루", "sheet": preload("res://assets/sprites/boss_unru.png"), "frames": PEOPLE},
	"unru_truth": {"name": "공운루 - [ 진실의 연 ]", "sheet": preload("res://assets/sprites/boss_unru_truth.png"), "frames": PEOPLE, "base": "unru",
		"lines": ["역시 제게 제 자신을 이기는 길은.", "애초부터 불가능한 거였던 거죠.", "더는 사랑 받지 못할 테니.. 적어도 나는 나를...", "받아주어야겠지."]},
	"damyeon": {"name": "이담연", "sheet": preload("res://assets/sprites/boss_damyeon.png"), "frames": PEOPLE},
	"damyeon_wings": {"name": "이담연 - [ 눈을 가린 날개 ]", "sheet": preload("res://assets/sprites/boss_damyeon_wings.png"), "frames": PEOPLE, "base": "damyeon", "crown": 61, "face": Vector2(67, 58),
		"lines": ["저는, 이런 세상에서 홀로 선을 결정하고 행하기엔,", "너무도 미완결된 사람이었던 거겠죠.", "... 인간이 아닌, 하늘의 천사의 눈으로 본다면.", "선과 악을 그 분께서 짚어주시는 대로 본다면.", "... ... ... 선할 수 있을 테니."],
		"fx": {"ao": "contract_ao", "aka": "contract_aka", "branch": "wings_glory"}},
	"ruen": {"name": "뤼엔", "sheet": preload("res://assets/sprites/boss_ruen.png"), "frames": PEOPLE},
	"ruen_marionette": {"name": "뤼엔 - [ 라 마리오네트 데 헤르메스 ]", "sheet": preload("res://assets/sprites/boss_ruen_marionette.png"), "frames": PEOPLE, "base": "ruen",
		"lines": ["지령조차 나를 버리고 떠나가고, 딸은 날 갈라냈으니...", "나에겐 그 무엇도 남지 않은거지...", "...지키지 못한 자에게 무엇이 남을 거 같니.", "껍데기란다."]},
	"valentina": {"name": "발렌치나", "sheet": preload("res://assets/sprites/boss_valentina.png"), "frames": PEOPLE},
	"valentina_fumo": {"name": "발렌치나 - [ 일 푸모 파사토 ]", "sheet": preload("res://assets/sprites/boss_valentina_fumo.png"), "frames": PEOPLE, "base": "valentina", "wisps": true,
		"lines": ["하... 교본도 뒤지고, 티켓은 돌아올 생각도 없어보이고...", "씨발, 보냐텔리 가문의 발렌치나가, 이런 데서 죽을 거 같아!!!!!", "그래, 연기가 자욱하던 그 때, 그 때가 돌아온다면 다시 증명할 수 있다고..!"]},
	"matthias": {"name": "마티아스", "sheet": preload("res://assets/sprites/boss_matthias.png"), "frames": PEOPLE},
	"matthias_peterpan": {"name": "마티아스 - [ 피터팬 신드롬 ]", "sheet": preload("res://assets/sprites/boss_matthias_peterpan.png"), "frames": PEOPLE, "base": "matthias", "crown": 45,
		"fx": {"mat_throw": "pan_throw", "mat_sword": "pan_sword", "mat_dash": "pan_dash", "mat_fun": "pan_fun", "mat_unwrap2": "pan_unwrap2", "mat_unwrap3": "pan_unwrap3"},
		"lines": ["...이제 뭐가 됐든 상관 없어.", "이 전설의 검은 나의 것이니까.", "철의 군세 시리즈도, 이 검도, 모든게 내 꺼야...", "엄마, 이거 좀 보세요..!"]},
	"pilhyeon": {"name": "표필현", "sheet": preload("res://assets/sprites/boss_pilhyeon.png"), "frames": PEOPLE},
	"pilhyeon_dosal": {"name": "표필현 - [ 도살 ]", "sheet": preload("res://assets/sprites/boss_pilhyeon_dosal.png"), "frames": PEOPLE, "base": "pilhyeon",
		"lines": ["이해한다, 싸우지 말자... 이게 지금 그 태도인가?", "하 씨발... 진짜... 그냥, 다 싫다.", "너희고 뭐고, 그냥 다 죽이는게 편할 지도."]},
	"seolui": {"name": "유설의", "sheet": preload("res://assets/sprites/boss_seolui.png"), "frames": PEOPLE},
	"seolui_bride": {"name": "유설의 - [ 신부 ]", "sheet": preload("res://assets/sprites/boss_seolui_bride.png"), "frames": PEOPLE, "base": "seolui",
		"fx": {"yukhap": "rose_ring", "yukhap_stab": "rose_stab", "yukhap_cut": "rose_cut", "scabbard": "rose_swat", "sakjal": "rose_throw", "wolnyeo": "rose_dance", "plunge": "rose_plunge", "plum_burst": "rose_burst"},
		"lines": ["멸망한 세계일 지라도,", "마음만은 남아있기에.", "재회를 약속하고, 또 단심을 약속하고, 영원을 약속할 수 있어."]},
	"seonghyeon": {"name": "이성현", "sheet": preload("res://assets/sprites/boss_seonghyeon.png"), "frames": PEOPLE},
	"seonghyeon_groom": {"name": "이성현 - [ 신랑 ]", "sheet": preload("res://assets/sprites/boss_seonghyeon_groom.png"), "frames": PEOPLE, "base": "seonghyeon",
		"fx": {"seong_slam": "ring_slam"},
		"lines": ["멸망한 세계일 지라도,", "마음만은 남아있기에.", "재회를 약속하고, 또 단심을 약속하고, 영원을 약속할 수 있어."]},
	"jinyeong": {"name": "이진영", "sheet": preload("res://assets/sprites/boss_jinyeong.png"), "frames": PEOPLE},
	"jinyeong_baekcheong": {"name": "이진영 - [ 백청문주 ]", "sheet": preload("res://assets/sprites/boss_jinyeong_baekcheong.png"), "frames": PEOPLE, "base": "jinyeong", "wisps": true,
		"fx": {"jin_aura": "baek_aura", "jin_scar": "baek_scar", "jin_iai": "baek_iai", "jin_crescent": "baek_crescent", "jin_cut": "baek_cut", "jin_burst": "baek_burst", "jin_rift": "baek_rift", "jin_rift_burst": "baek_rift_burst", "jin_shrink": "baek_shrink", "jin_giant": "baek_giant", "jin_baek": "baek_sword", "jin_baek2": "baek_sword2", "jin_space_line": "baek_space_line", "jin_space": "baek_space"},
		"lines": ["작디 작은 곳에서 만나신 나의 스승.", "그 길을 제가 이을 테니,", "한 없이 작은 문파더라도, 가장 위대하도록."]},
	"yehyeon": {"name": "이예현", "sheet": preload("res://assets/sprites/boss_yehyeon.png"), "frames": PEOPLE},
	"yehyeon_judge": {"name": "이예현 - [ 광기의 심판자 ]", "sheet": preload("res://assets/sprites/boss_yehyeon_judge.png"), "frames": PEOPLE, "base": "yehyeon",
		"fx": {"yeh_sword": "jdg_sword", "yeh_stab": "jdg_stab", "yeh_flame": "jdg_flame", "yeh_blade": "jdg_blade", "yeh_pillar_w": "jdg_pillar_w", "yeh_judge": "jdg_judge", "yeh_advent": "jdg_advent", "yeh_spin2": "jdg_spin2"}},
	"taehyeon": {"name": "이태현", "sheet": preload("res://assets/sprites/boss_taehyeon.png"), "frames": PEOPLE},
	"taehyeon_hell": {"name": "이태현 - [ 영원불멸의 지옥도(진) ]", "sheet": preload("res://assets/sprites/boss_taehyeon_hell.png"), "frames": PEOPLE, "base": "taehyeon", "wisps": true, "song": "res://assets/music/last_survivor.ogg",
		"fx": {"blood_lance": "hell_lance", "blood_sweep": "hell_sweep", "blood_dash": "hell_dash", "blood_bite": "hell_bite", "blood_spill": "hell_spill", "blood_thorn": "hell_thorn", "blood_chain": "hell_chain", "blood_spear": "hell_spear", "blood_veil": "hell_veil", "blood_burst": "hell_burst", "blood_charge": "hell_charge", "allure": "hell_allure", "feather": "hell_feather"}},
	"rin": {"name": "시로가네 린", "sheet": preload("res://assets/sprites/boss_rin.png"), "frames": PEOPLE},
	"rin_mask": {"name": "시로가네 린(가면)", "sheet": preload("res://assets/sprites/boss_rin_mask.png"), "frames": PEOPLE, "star": "rin"},
	"rin_ironhead": {"name": "시로가네 린 - [ 아이언 헤드 ]", "sheet": preload("res://assets/sprites/boss_rin_ironhead.png"), "frames": PEOPLE, "base": "rin",
		"fx": {"iron_wire": "head_wire", "iron_spike": "head_spike", "iron_blast": "head_blast"},
		"lines": ["선생님? 그 누구보다도 합리적인 분이시지.", "나는... 그 분을 그 누구보다 동경해.", "그러니까, 선생님의 곁에 설 수 있는...", "누구보다 떳떳한 히어로가 되겠어."]},
	"rei": {"name": "키리사키 레이", "sheet": preload("res://assets/sprites/skin_rei.png"), "frames": PEOPLE},
	"rei_doctor": {"name": "키리사키 레이 - [ 의사 ]", "sheet": preload("res://assets/sprites/boss_rei_doctor.png"), "frames": PEOPLE, "base": "rei",
		"lines": ["내 개성은 사람을 위한 거니까.", "이 칼날도 사람을 살리는데에 써야지."]},
	"werna": {"name": "베르나 메이어", "sheet": preload("res://assets/sprites/boss_werna.png"), "frames": PEOPLE},
	"werna_sheep": {"name": "베르나 메이어 - [ 검은 양 ]", "sheet": preload("res://assets/sprites/boss_werna_sheep.png"), "frames": PEOPLE, "base": "werna",
		"fx": {"good_faith": "sheep_shot", "face_it": "sheep_blast", "bloom": "sheep_bloom", "warm_wool": "sheep_wool", "firm_bandage": "sheep_tracer", "stitch": "sheep_hit"},
		"lines": ["삼 초 내로, 고개를 숙이세요.", "하나, 둘, 셋.", "*탕ㅡ*", "먼저 쏘기 전에 쏴야, 다시 잃지 않는 거겠죠.", "살려드린다곤 안 했으니... 그럼 안녕히 가세요."]},
	"ceres": {"name": "세레스", "sheet": preload("res://assets/sprites/boss_ceres.png"), "frames": PEOPLE},
	"ceres_gunner": {"name": "세레스 - [ 서부 총잡이 ]", "sheet": preload("res://assets/sprites/boss_ceres_gunner.png"), "frames": PEOPLE, "base": "ceres",
		"fx": {"bang": "gun_bang", "bang_holy": "gun_bang_holy", "bang_hit": "gun_hit", "bang_hit_holy": "gun_hit_holy", "pop_bang": "gun_pop", "firework": "gun_firework", "sparkle_bomb": "gun_bomb"},
		"lines": ["와아~... 이런 게 결투인 걸까요?", "그러면 한 번, '정정당당'히...", "가보자고요!"]},
	"mable": {"name": "메이블", "sheet": preload("res://assets/sprites/boss_mable.png"), "frames": PEOPLE},
	"sila": {"name": "실라", "sheet": preload("res://assets/sprites/boss_sila.png"), "frames": PEOPLE},
	"sila_knot": {"name": "실라 - [ 푸른 생쪽매듭 ]", "sheet": preload("res://assets/sprites/boss_sila_knot.png"), "frames": PEOPLE, "base": "sila",
		"lines": ["보고 싶었어요, 여주인님!", "말씀하신 대로 얌전히 기다리고 있었어요!", "헤헤, 그럼 이제 칭찬해 주시나요?"]},
	"riche": {"name": "리케 옐바냐", "sheet": preload("res://assets/sprites/boss_riche.png"), "frames": PEOPLE},
	"riche_yellow": {"name": "리케 옐바냐 - [ 특색 노란 열쇠 ]", "sheet": preload("res://assets/sprites/boss_riche_yellow.png"), "frames": PEOPLE, "base": "riche", "wisps": true,
		"fx": {"kynee": "yellow_kynee"},
		"lines": ["요즘 어떤 특색이 유물만 들고 다니면 훔쳐간다던데.", "뭐? 졔바찌도 털었다고? 근데 어떻게 특색이야?", "... 물증이 없다던데. 사기를 잘 친대.", "", "\"유물이다아아아ㅡ!!\""]},
	"callisto": {"name": "칼리스토", "sheet": preload("res://assets/sprites/boss_callisto.png"), "frames": PEOPLE},
	"callisto_nohat": {"name": "칼리스토(모자 벗음)", "sheet": preload("res://assets/sprites/boss_callisto_nohat.png"), "frames": PEOPLE, "star": "callisto"},
	"callisto_arcas": {"name": "칼리스토 - [ 아르카스 ]", "sheet": preload("res://assets/sprites/boss_callisto_arcas.png"), "frames": PEOPLE, "base": "callisto", "crown": 71, "face": Vector2(99, 66),
		"lines": ["네. 인정할게요. 모두를 위한 예술 따위는 망상이였을 수도 있겠네요.", "그치만, 그건 이 세상의 모든 사람들에게 미감이 없기 때문이랍니다.", "...그쵸 요시히데? 당신이 재료가 된다면... 전 최고의 예술을 할 수 있어요"]},
	"cheonhye": {"name": "이천혜", "sheet": preload("res://assets/sprites/boss_cheonhye.png"), "frames": PEOPLE},
	"cheonhye_sea": {"name": "이천혜 - [ 해상전신 ]", "sheet": preload("res://assets/sprites/boss_cheonhye_sea.png"), "frames": PEOPLE, "base": "cheonhye",
		"lines": ["그녀는 바다 위에서 절대 패배하지 않는다.", "그리고", "그녀가 있는 곳이 곧 바다일 것이다.", "\"...장전\""]},
	"timje": {"name": "팀제", "sheet": preload("res://assets/sprites/boss_timje.png"), "frames": PEOPLE},
	"anastasia": {"name": "아냐스타샤 볼코바", "sheet": preload("res://assets/sprites/boss_anastasia.png"), "frames": PEOPLE},
	"anastasia_commander": {"name": "아냐스타샤 볼코바 - [ 전장 사령관 ]", "sheet": preload("res://assets/sprites/boss_anastasia_commander.png"), "frames": PEOPLE, "base": "anastasia",
		"fx": {"ana_glass": "acm_whip", "ana_cut_hit": "acm_hit"}},
	"timje_possess": {"name": "팀제 - [ 빙의 ]", "sheet": preload("res://assets/sprites/boss_timje_possess.png"), "frames": PEOPLE, "base": "timje",
		"fx": {"tj_cut": "pos_cut", "tj_cut2": "pos_cut2", "tj_cut3": "pos_cut3", "tj_magi": "pos_magi", "tj_charge": "pos_charge", "tj_gi": "pos_gi", "tj_lance": "pos_lance", "tj_flow": "pos_flow", "tj_shard": "pos_shard", "tj_echo": "pos_echo", "tj_aura": "pos_aura"},
		"lines": ["... 아.", "들려.", "목소리가, 들려..."]},
	"yongin": {"name": "용인::조감", "sheet": preload("res://assets/sprites/boss_yongin.png"), "frames": PEOPLE},
	"yongin_hero": {"name": "용인::조감 - [ 역전의 용사 ]", "sheet": preload("res://assets/sprites/boss_yongin_hero.png"), "frames": PEOPLE, "base": "yongin", "wisps": true,
		"fx": {"yj_sword": "yh_sword", "yj_iai": "yh_iai", "yj_hit": "yh_hit"}},
	"sisya": {"name": "시샤", "sheet": preload("res://assets/sprites/boss_sisya.png"), "frames": PEOPLE},
	"eloise": {"name": "엘로이즈 벨리에", "sheet": preload("res://assets/sprites/boss_eloise.png"), "frames": PEOPLE},
	"shinwoo": {"name": "한신우", "sheet": preload("res://assets/sprites/boss_shinwoo.png"), "frames": PEOPLE},
	"jagong": {"name": "자공", "sheet": preload("res://assets/sprites/boss_jagong.png"), "frames": PEOPLE},
	"jagong_casual": {"name": "자공 - [ 사복 ]", "sheet": preload("res://assets/sprites/boss_jagong_casual.png"), "frames": PEOPLE, "star": "jagong"},
	"jaro": {"name": "자로", "sheet": preload("res://assets/sprites/boss_jaro.png"), "frames": PEOPLE},
	"jaro_casual": {"name": "자로 - [ 사복 ]", "sheet": preload("res://assets/sprites/boss_jaro_casual.png"), "frames": PEOPLE, "star": "jaro"},
	"yoru": {"name": "시오미 요루", "sheet": preload("res://assets/sprites/boss_yoru.png"), "frames": PEOPLE},
	"yoru_araya": {"name": "시오미 요루 - [ 아라야 ]", "sheet": preload("res://assets/sprites/boss_yoru_araya.png"), "frames": PEOPLE, "base": "yoru"},
	"remiel": {"name": "레밀 레미엘", "sheet": preload("res://assets/sprites/boss_remiel.png"), "frames": PEOPLE},
	"remiel_erase": {"name": "레밀 레미엘 - [ 말살 ]", "sheet": preload("res://assets/sprites/boss_remiel_erase.png"), "frames": PEOPLE, "base": "remiel",
		"lines": ["어버이시여.", "이것은, 어버이를 위한 장례입니다.", "어버이를 죽게 만든 모든 것들에게,", "공평한 죽음을."]},
	"luna": {"name": "루나", "sheet": preload("res://assets/sprites/boss_luna.png"), "frames": PEOPLE},
	"sienaid": {"name": "시에나이드", "sheet": preload("res://assets/sprites/boss_sienaid.png"), "frames": PEOPLE},
	"do": {"name": "도", "sheet": preload("res://assets/sprites/boss_do.png"), "frames": PEOPLE, "star": "sienaid"},
	"sienaid_despair": {"name": "시에나이드 - [ 절망 ]", "sheet": preload("res://assets/sprites/boss_sienaid_despair.png"), "frames": PEOPLE, "base": "sienaid",
		"fx": {"do_slash": "dsp_flurry", "sie_light": "dsp_thrust", "do_wave": "dsp_wave", "do_appear": "dsp_appear", "sie_seal": "dsp_seal", "sie_guard": "dsp_guard", "sie_heal": "dsp_heal", "sie_field": "dsp_field", "sie_gungnir": "dsp_gungnir", "sie_breath": "dsp_breath", "sie_inferno": "dsp_sink", "sie_burn": "dsp_whirl"},
		"lines": ["... 이젠 알 것도 같습니다, 유키노.", "당신이 어찌 그리 절망하며, 울부짖었는지.", "... ... ... 자비로우신 여신조차도,", "당신을 구원하시기에는 무리였던 걸까요.", "그렇다면, 저는... 당신을 대신해 울겠습니다."]},
	"do_despair": {"name": "도 - [ 절망 ]", "sheet": preload("res://assets/sprites/boss_do_despair.png"), "frames": PEOPLE, "base": "do",
		"fx": {"do_slash": "dsp_cut", "sie_light": "dsp_thrust", "do_wave": "dsp_wave", "do_appear": "dsp_appear", "sie_seal": "dsp_seal", "sie_guard": "dsp_guard", "sie_heal": "dsp_heal", "sie_field": "dsp_field", "sie_gungnir": "dsp_gungnir", "sie_breath": "dsp_breath", "sie_inferno": "dsp_sink", "sie_burn": "dsp_whirl"}},
	"siren_yukino": {"name": "세이렌::유키노", "sheet": preload("res://assets/sprites/boss_siren_yukino.png"), "frames": PEOPLE},
	"siren_yukino_despair": {"name": "세이렌::유키노 - [ 절망 ]", "sheet": preload("res://assets/sprites/boss_siren_yukino_despair.png"), "frames": PEOPLE, "base": "siren_yukino",
		"lines": ["봐, 결국 너도 죽었잖아.", "빛나길 바란다느니, 망령됨을 끊어낸다느니.", "전부... 허황된 꿈이었을 뿐이야."]},
	"vector": {"name": "벡터", "sheet": preload("res://assets/sprites/boss_vector.png"), "frames": PEOPLE},
	"vector_teacher": {"name": "벡터 - [ 선생님 ]", "sheet": preload("res://assets/sprites/boss_vector_teacher.png"), "frames": PEOPLE, "base": "vector",
		"lines": ["사람은, 살아가는 것 만으로도...", "자신을 사랑하는 이에게 구원이니까요.", "보세요, 이 아이들처럼."]},
	"dabi": {"name": "다비", "sheet": preload("res://assets/sprites/boss_dabi.png"), "frames": PEOPLE},
	"dabi_student": {"name": "다비 - [ 학생 ]", "sheet": preload("res://assets/sprites/boss_dabi_student.png"), "frames": PEOPLE, "base": "dabi"},
}
const FACE := 36 ## 얼굴 그림의 한 변(도트)
const HEAD := 14 ## 머리의 폭(도트)

static var _faces := {}
static var _drawn := {}


## 업적으로 얻는 다른 모습이면 본래 스킨의 id, 아니면 그대로
## 얻거나 고를 수 없고, 다른 사람의 스킨 때문에 잠깐 입는 모습(Vigil)
const LENT := {
	"vigil_follower_guard": {"name": "사도(호위)", "sheet": preload("res://assets/sprites/boss_vigil_follower_guard.png"), "frames": PEOPLE, "wisps": true},
	"vigil_follower_scythe": {"name": "사도(낫)", "sheet": preload("res://assets/sprites/boss_vigil_follower_scythe.png"), "frames": PEOPLE, "wisps": true},
	"vigil_follower_spear": {"name": "사도(창)", "sheet": preload("res://assets/sprites/boss_vigil_follower_spear.png"), "frames": PEOPLE, "wisps": true},
	"vigil_follower_staff": {"name": "사도(봉)", "sheet": preload("res://assets/sprites/boss_vigil_follower_staff.png"), "frames": PEOPLE, "wisps": true},
}


static func find(id: String) -> Dictionary:
	return LIST.get(id, LENT.get(id, {}))


static func base(id: String) -> String:
	return LIST.get(id, {}).get("base", id)


## 테크로 얻는 스킨들
static func earned() -> Array:
	return LIST.keys().filter(func(id): return base(id) == id)


## 테크로 얻는 스킨들에, 같은 별로 함께 얻는 스킨(가면을 쓴 린 등)을 더한 것
static func with_twins(ids: Array) -> Array:
	var stars := ids.filter(func(id): return base(id) == id).map(func(id): return LIST.get(id, {}).get("star", id))
	return ids + earned().filter(func(id): return id not in ids and LIST[id].get("star", id) in stars)


## 그 별을 새겨서 갈래가 끝까지 열린 스킨들
static func finished_by(star: Dictionary, techs: TechTree) -> Array[String]:
	var list: Array[String] = []
	for id: String in earned():
		var branch := branch_of(LIST[id].get("star", id))
		if star.id in branch and branch.all(func(other): return techs.has(other)):
			list.append(id)
	return list


## 그 별과, 그 아래로만 이어진 별들. 다른 갈래도 함께 열어야 하는 별과 아직 열 수 없는 별은 뺀다.
static func branch_of(root: String) -> Array[String]:
	var branch: Array[String] = [root]
	var count := 0
	while count < branch.size(): # 더 이어지는 별이 없을 때까지
		count = branch.size()
		for tech in Techs.LIST:
			for star: Dictionary in tech.stars:
				if star.id not in branch and _continues(star, branch):
					branch.append(star.id)
	return branch


static func _continues(star: Dictionary, branch: Array[String]) -> bool:
	return star.has("cost") and not star.has("waits_for") and not star.has("extra") and not star.needs.is_empty() and star.needs.all(func(id): return id in branch)


## 서 있는 그림에서 머리 둘레만
static func face(id: String) -> AtlasTexture:
	if _faces.has(id):
		return _faces[id]
	var sheet: Texture2D = LIST[id].sheet
	var width: int = sheet.get_width() / LIST[id].frames
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(LIST[id].get("face", Vector2((width - FACE) / 2.0, _top(id))), Vector2(FACE, FACE))
	_faces[id] = atlas
	return atlas


## 서 있는 그림의 키(도트)
static func height(id: String) -> int:
	return find(id).sheet.get_height() - 3 - _top(id)


## 서 있는 그림에서 외곽선까지 그려진 자리(도트). 원점은 발밑
static func drawn(id: String) -> Rect2:
	if not _drawn.has(id):
		var image: Image = find(id).sheet.get_image()
		var wide: int = image.get_width() / find(id).frames
		var used := Rect2(image.get_region(Rect2i(0, 0, wide, image.get_height())).get_used_rect()).grow(1.0)
		used.position -= Vector2(wide / 2.0, image.get_height() - HeroSprite.SKIN_FOOT)
		if id == ArayaForms.ID: # 섞여 나오는 모습들까지 들어갈 자리
			for form: String in ArayaForms.POSES:
				var other: Image = ArayaForms.POSES[form].get_image()
				var one := Rect2(other.get_region(Rect2i(0, 0, wide, other.get_height())).get_used_rect()).grow(1.0)
				used = used.merge(Rect2(one.position - Vector2(wide / 2.0, other.get_height() - HeroSprite.SKIN_FOOT), one.size))
		_drawn[id] = used
	return _drawn[id]


## 머리끝의 높이. 옆으로 솟은 무기는 치지 않는다.
static func _top(id: String) -> int:
	if find(id).has("crown"):
		return find(id).crown
	var image: Image = find(id).sheet.get_image()
	var middle: int = image.get_width() / find(id).frames / 2
	var head := image.get_region(Rect2i(middle - HEAD / 2, 0, HEAD, image.get_height()))
	if find(id).has("wisps"): # 머리 위에 떠 있는 것은 머리가 아니다.
		for y in head.get_height():
			if range(HEAD).any(func(x): return head.get_pixel(x, y).a > 0.99):
				return y
	return head.get_used_rect().position.y
