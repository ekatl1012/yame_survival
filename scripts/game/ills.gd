class_name Ills
extends RefCounted
## 몹 하나에 걸린 상태 이상.

const TICK := 0.5 ## 출혈과 포자의 피해가 들어가는 간격(초)

var bleed := 0.0 ## 앞으로 더 입힐 피해
var spore := 0.0
var rupture := 0.0 ## 다음에 맞을 때 한꺼번에 들어갈 피해
var sink := 0.0 ## 아래는 모두 남은 시간(초)
var deep_sink := 0.0 ## 우렁각시의 침잠. 다른 침잠에 덮이지 않는다.
var new_moon := 0.0 ## 삭월
var heel := 0.0 ## 데뷔의 신발
var heel_slow := 0.0 ## 데뷔의 신발로 느려진 비율
var slime := 0.0
var mud := 0.0
var weak := 0.0
var hushed := 0.0 ## 성스러운 목소리
var heavy := 0.0 ## 질량부여
var foretold := 0.0 ## 과거시
var sin := 0 ## 죄
var charm := 0 ## 매혹
var scorch := 0 ## 소각 손상
var burst := 0.0 ## 소각 폭발이 끝날 때까지
var burn := 0.0 ## 화상: 앞으로 더 입힐 피해
var is_dark := false ## 흑화로 걸린 화상. 검은 불꽃이다.
var is_ember := false ## 불의 탄 마음으로 걸린 화상. 불씨의 색이 다르다.
var bind := 0 ## 그림자 속박
var crescendo := 0
var decrescendo := 0
var taunt := 0.0 ## 도발: 플레이어만 노린다.
var fear := 0 ## 공포
var fear_left := 0.0
var panic := 0.0 ## 겁에 질려 달아나는 시간
var night := 0.0 ## 밤은 늘 내 곁에 있다
var whistle := 0.0 ## 데스 휘슬
var mind := 0.0 ## 거짓된 악마의 속삭임에 갉아먹힌 정신. 시간이 지나도 줄지 않는다.
var yeh_sin := 0 ## 이예현의 죄를 묻는 검이 새긴 죄
var yeh_sin_left := 0.0
var scar := 0.0 ## 메이블의 흉터
var yo_trace := 0 ## 시오미 요루의 잔상. 시간이 지나도 줄지 않는다.
var tj_ghost := false ## 팀제의 잔상. 터질 때까지 남는다.
var tj_frail := 0.0 ## 잔상이 터져 주는 피해가 줄어든 시간
var sis_mark := 0.0 ## 시샤의 책사가 남긴 표식
var sis_gulp := 0.0 ## 시샤에게 삼켜져 있는 시간
var ana_frail := 0.0 ## 아냐스타샤의 일대일 결투로 급소가 드러나 더 아프게 맞는 시간
var jg_gauge := 0 ## 자공의 기량 분석
var jg_result := 0 ## 자공의 분석 결과
var jg_sign := 0.0 ## 천기성: 이 적에게 덜 다치는 시간
var jg_slow := 0.0 ## 가량선생: 공격 간격이 길어졌는지. JagongSkills가 채운다.
var jr_swift := 0 ## 자로의 주살 [신속]
var jr_break := 0 ## 자로의 주살 [파]
var jr_swift_wait := 0.0 ## 다시 걸 수 있을 때까지
var jr_break_wait := 0.0
var jr_slow := 0.0 ## 주살 [파]로 느려진 시간
var jr_own := false ## 쌓인 파열이 자로의 스킬로 쌓은 것인지
var yj_cold := 0.0 ## 용인::조감의 절대영도로 느려진 시간
var yj_cold_slow := 0.0
var afterimage := 0.0 ## 필연쇄의 잔영: 다음에 베일 때까지. 0이면 잔영이 없다. Game이 센다.
var unheal := 0.0 ## 공간참에 베여 덜 회복하는 시간
var despair := 0 ## 세이렌::유키노의 [절망]. 시간이 지나도 줄지 않는다.
var swan := false ## 흑조가 스쳤다. 주는 피해가 계속 줄어든다.
var song := 0.0 ## 잠의 노래로 느려진 시간
var ptsd := 0.0 ## 공격하다 스스로 맞을 수 있는 시간
var strait := 0.0 ## 절망의 해협으로 느려진 시간
var sea := 0.0 ## 대해의 군주의 바다 위에 있다.
var plum := 0 ## 매화
var plum_left := 0.0
var is_iced := false ## 빙검매화로 새긴 매화. 느려진다.
var tremor := 0 ## 진동
var tremor_left := 0.0
var crumble := 0 ## 레미엘의 파혈식이 남긴 붕괴
var crumble_left := 0.0
var collapse := 0.0 ## 자세가 무너져 더 아프게 맞는 시간
var poison := 0.0 ## 중독: 앞으로 더 입힐 피해
var rust := 0.0 ## 쇳가루
var powder := 0.0 ## 쇳가루(아이템)로 느려진 시간
var powder_slow := 0.0
var rib := 0.0 ## 칼리스토의 간이 늑골로 느려진 시간
var watched := 0.0 ## 관찰
var exposed := 0.0 ## 약점 식별
var blocked := 0.0 ## 기능 차단
var no_make := 0.0 ## 아래 넷은 개성 절단으로 잘린 것: 생성, 제어, 강화, 핵심
var no_control := 0.0
var no_boost := 0.0
var no_core := 0.0
var chaos := 0.0 ## 혼돈: 주는 피해가 줄어든다.
var locked := 0.0 ## 봉인: 새 공격을 시작하지 못한다.
var puppet := 0.0 ## 꼭두각시: 다른 적을 때린다.
var evil := 0 ## 카르마 - 악
var evil_wait := 0.0 ## 다음 악이 붙을 수 있을 때까지(초)
var radiance := 0 ## 광휘
var haste := 1.0 ## 침잠, 진창, 속박이 풀리는 빠르기의 배수
var hunted := 0 ## 사냥 표식. 붙어 있으면 1
var wet := 0.0 ## 젖음
var steam_wait := 0.0 ## 증기가 다시 터질 수 있을 때까지(초)
var is_steaming := false ## 젖은 채 불이 붙었다. Game이 증기를 터뜨린다.
var is_catching := false ## 번지는 불씨: 화상이 남은 채 쓰러지면 옮겨 간다.
var is_bluffed := false ## 허세: 이미 한 번 때렸다.
var caged := 0.0 ## 물의 감옥으로 보스가 느려진 시간
var touch_wait := 0.0 ## 만지지 마가 다시 발동하기까지

var _bleed_left := 0.0
var _spore_left := 0.0
var _burn_left := 0.0
var _poison_left := 0.0
var _bind_wait := 0.0
var _tick := TICK
var _radiance_power := 0.0 ## 광휘 하나가 한 번에 주는 피해
var _radiance_wait := 0.0


## more초만큼 더 오래, 그만큼 더 많이 흘린다.
func add_bleed(amount: float, more := 0.0) -> void:
	bleed += amount * (1.0 + more / Balance.ILL_TIME)
	_bleed_left = maxf(Balance.ILL_TIME + more, _bleed_left if more <= 0.0 else 0.0)


func add_spore(amount: float) -> void:
	spore += amount
	_spore_left = Balance.ILL_TIME


func add_burn(amount: float, from_ember := false) -> void:
	is_ember = from_ember
	is_dark = false
	burn += amount
	if wet > 0.0 and amount > 0.0 and steam_wait <= 0.0:
		wet = 0.0
		steam_wait = Balance.STEAM_WAIT
		is_steaming = true
	_burn_left = Balance.ILL_TIME


func add_poison(amount: float) -> void:
	poison += amount
	_poison_left = Balance.ILL_TIME


func add_bind(amount: int) -> void:
	bind = amount
	_bind_wait = Balance.BIND_TICK


func add_radiance(count: int, power: float) -> void:
	if radiance <= 0:
		_radiance_wait = 1.0
	radiance = mini(radiance + count, Balance.RADIANCE_MAX)
	_radiance_power = power


## 광휘: 1초마다 피해를 주고 줄어든다. 이번에 들어갈 피해를 돌려준다.
func shine(delta: float) -> float:
	if radiance <= 0:
		return 0.0
	_radiance_wait -= delta
	if _radiance_wait > 0.0:
		return 0.0
	_radiance_wait += 1.0
	var damage := radiance * _radiance_power
	radiance = int(radiance * Balance.RADIANCE_KEEP)
	return damage


## 시간을 보내고, 이번에 들어갈 피해를 돌려준다.
func step(delta: float) -> float:
	sink = maxf(sink - delta * haste, 0.0)
	deep_sink = maxf(deep_sink - delta * haste, 0.0)
	new_moon = maxf(new_moon - delta, 0.0)
	heel = maxf(heel - delta * haste, 0.0)
	slime = maxf(slime - delta, 0.0)
	mud = maxf(mud - delta * haste, 0.0)
	weak = maxf(weak - delta, 0.0)
	hushed = maxf(hushed - delta, 0.0)
	heavy = maxf(heavy - delta * haste, 0.0)
	foretold = maxf(foretold - delta, 0.0)
	wet = maxf(wet - delta, 0.0)
	steam_wait = maxf(steam_wait - delta, 0.0)
	caged = maxf(caged - delta * haste, 0.0)
	touch_wait = maxf(touch_wait - delta, 0.0)
	taunt = maxf(taunt - delta, 0.0)
	panic = maxf(panic - delta, 0.0)
	night = maxf(night - delta, 0.0)
	rust = maxf(rust - delta * haste, 0.0)
	powder = maxf(powder - delta * haste, 0.0)
	rib = maxf(rib - delta * haste, 0.0)
	whistle = maxf(whistle - delta, 0.0)
	watched = maxf(watched - delta, 0.0)
	exposed = maxf(exposed - delta, 0.0)
	blocked = maxf(blocked - delta, 0.0)
	no_make = maxf(no_make - delta, 0.0)
	no_control = maxf(no_control - delta, 0.0)
	no_boost = maxf(no_boost - delta, 0.0)
	no_core = maxf(no_core - delta, 0.0)
	chaos = maxf(chaos - delta, 0.0)
	locked = maxf(locked - delta, 0.0)
	puppet = maxf(puppet - delta, 0.0)
	evil_wait = maxf(evil_wait - delta, 0.0)
	collapse = maxf(collapse - delta, 0.0)
	scar = maxf(scar - delta, 0.0)
	tj_frail = maxf(tj_frail - delta, 0.0)
	ana_frail = maxf(ana_frail - delta, 0.0)
	jg_sign = maxf(jg_sign - delta, 0.0)
	jr_swift_wait = maxf(jr_swift_wait - delta, 0.0)
	jr_break_wait = maxf(jr_break_wait - delta, 0.0)
	jr_slow = maxf(jr_slow - delta * haste, 0.0)
	sis_mark = maxf(sis_mark - delta, 0.0)
	sis_gulp = maxf(sis_gulp - delta, 0.0)
	song = maxf(song - delta * haste, 0.0)
	yj_cold = maxf(yj_cold - delta * haste, 0.0)
	ptsd = maxf(ptsd - delta, 0.0)
	strait = maxf(strait - delta * haste, 0.0)
	sea = maxf(sea - delta, 0.0)
	unheal = maxf(unheal - delta, 0.0)
	crumble_left -= delta
	if crumble_left <= 0.0:
		crumble = 0
	plum_left -= delta
	if plum_left <= 0.0:
		plum = 0
	yeh_sin_left -= delta
	if yeh_sin_left <= 0.0:
		yeh_sin = 0
	tremor_left -= delta
	if tremor_left <= 0.0:
		tremor = 0
	fear_left -= delta
	if fear_left <= 0.0:
		fear = 0
	if burst > 0.0:
		burst = maxf(burst - delta, 0.0)
		if burst <= 0.0:
			scorch = 0
	if bind > 0:
		_bind_wait -= delta * haste
		if _bind_wait <= 0.0:
			_bind_wait += Balance.BIND_TICK
			bind -= 1
	if bleed <= 0.0 and spore <= 0.0 and burn <= 0.0 and poison <= 0.0:
		_tick = TICK
		return 0.0
	_tick -= delta
	if _tick > 0.0:
		return 0.0
	_tick += TICK
	var from_bleed := _share(bleed, _bleed_left)
	var from_spore := _share(spore, _spore_left)
	var from_burn := _share(burn, _burn_left)
	bleed -= from_bleed
	burn -= from_burn
	if burn <= 0.0:
		is_catching = false
	var from_poison := _share(poison, _poison_left)
	poison -= from_poison
	_poison_left -= TICK
	_burn_left -= TICK
	spore -= from_spore
	_bleed_left -= TICK
	_spore_left -= TICK
	return from_bleed + from_spore + from_burn + from_poison


## 개성 절단으로 잘린 것들
func cuts() -> Array[String]:
	var list: Array[String] = []
	for kind in Rei.CUTS:
		if get("no_" + kind) > 0.0:
			list.append(kind)
	return list


## 남은 시간 동안 고르게 나눈 이번 몫
func _share(amount: float, left: float) -> float:
	return amount / maxf(left / TICK, 1.0)
