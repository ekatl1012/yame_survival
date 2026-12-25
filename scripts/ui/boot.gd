extends Control
## 첫 화면: 새 버전을 확인한 뒤 메뉴로 넘어간다.

const BLOCKED_TIME := 5.0 ## 업데이트하지 못한 까닭을 보여주는 시간(초)

var _is_blocked := false

func _ready() -> void:
	UiKit.cover(self)
	var v := UiKit.centered(self)
	v.add_child(UiKit.icon(preload("res://assets/ui/logo_pixel.png"), 3))
	var status := UiKit.title("업데이트 확인 중", 22, UiKit.MUTED)
	v.add_child(status)
	var updater := Updater.new()
	add_child(updater)
	updater.progress.connect(func(ratio): status.text = "새 버전 받는 중 %d%%" % clampi(int(ratio * 100), 0, 100))
	updater.blocked.connect(func(): _is_blocked = true)
	if await updater.run():
		get_tree().quit()
	else:
		if _is_blocked:
			status.text = "업데이트하지 못했습니다. 다른 게임 창을 모두 닫고 다시 켜 주세요."
			await get_tree().create_timer(BLOCKED_TIME).timeout
		get_tree().change_scene_to_file.call_deferred("res://scenes/menu.tscn")
