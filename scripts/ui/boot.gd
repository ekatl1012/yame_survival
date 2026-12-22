extends Control
## 첫 화면: 새 버전을 확인한 뒤 메뉴로 넘어간다.

func _ready() -> void:
	UiKit.cover(self)
	var v := UiKit.centered(self)
	v.add_child(UiKit.icon(preload("res://assets/ui/logo_light.svg"), 220))
	var status := UiKit.title("업데이트 확인 중", 22, UiKit.MUTED)
	v.add_child(status)
	var updater := Updater.new()
	add_child(updater)
	updater.progress.connect(func(ratio): status.text = "새 버전 받는 중 %d%%" % clampi(int(ratio * 100), 0, 100))
	if await updater.run():
		get_tree().quit()
	else:
		get_tree().change_scene_to_file.call_deferred("res://scenes/menu.tscn")
