class_name RoleScreen
extends Control
## 모닥불의 배신자를 시작할 때 내 역할을 잠깐 보여 주는 화면. 스스로 닫힌다.

var _traitor: Traitor
var _left := Balance.TRAITOR_ROLE


func _init(traitor: Traitor) -> void:
	_traitor = traitor


func _ready() -> void:
	UiKit.cover(self, 0.92)
	var v := UiKit.centered(self, 20)
	var lines: Array[String]
	if _traitor.is_traitor:
		v.add_child(UiKit.title("당신은 배신자입니다", 48, UiKit.HP))
		if not _traitor.mates.is_empty():
			v.add_child(UiKit.title("다른 배신자: " + _traitor.mate_names(), 32, UiKit.EMBER))
		lines = ["불을 끄면 이깁니다", "장작이나 땔감을 넣으면 잠시 뒤 불이 줄고 모두의 시야가 좁아집니다", "들키면 투표로 쫓겨납니다"]
	else:
		v.add_child(UiKit.title("당신은 지킴이입니다", 48, UiKit.GOLD))
		lines = ["%d웨이브까지 불을 지키거나 배신자를 모두 찾아내면 이깁니다" % Balance.TRAITOR_WAVES, "배신자가 장작을 넣으면 불이 줄고 모두의 시야가 좁아집니다", "그때 불 곁에 누가 있었는지 기억해 두세요"]
	for line in lines:
		v.add_child(UiKit.title(line, 24))


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		queue_free()
