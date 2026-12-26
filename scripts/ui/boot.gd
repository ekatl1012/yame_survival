extends Control
## 첫 화면: 새 버전을 확인한 뒤 메뉴로 넘어간다. 메뉴에서 다시 확인하러 돌아오기도 한다.

const SETTLE_FRAMES := 4 ## 업데이트를 확인하기 전에 보낼 프레임 수
const TROUBLE_TIME := 3.0 ## 업데이트하지 못한 까닭을 보여주는 시간(초)


func _ready() -> void:
	UiKit.cover(self)
	var v := UiKit.centered(self)
	v.add_child(UiKit.icon(preload("res://assets/ui/logo_pixel.png"), 3))
	var status := UiKit.title("업데이트 확인 중", 22, UiKit.MUTED)
	v.add_child(status)
	var updater := Updater.new()
	add_child(updater)
	updater.progress.connect(func(ratio): status.text = "새 버전 받는 중 %d%%" % clampi(int(ratio * 100), 0, 100))
	updater.replacing.connect(func(): status.text = "새 버전으로 바꾸는 중")
	# 게임을 켜며 그림을 읽는 데 걸린 시간(10초가 넘기도 한다)이 다음 프레임에 한꺼번에 흘러, 접속해 보기도 전에 시간 초과가 된다.
	for i in SETTLE_FRAMES:
		await get_tree().process_frame
	if await updater.run(not Updater.trouble.is_empty()):
		get_tree().quit()
		return
	if Updater.is_replaced: # 파일은 새것이므로 옛 게임을 이어 가면 안 된다.
		status.text = "새 버전으로 바꿨습니다. 게임을 끄고 다시 켜 주세요."
		var close := UiKit.button("게임 끄기", get_tree().quit, 240)
		close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(close)
		return
	if not Updater.trouble.is_empty():
		status.text = Updater.trouble
		await get_tree().create_timer(TROUBLE_TIME).timeout
	get_tree().change_scene_to_file.call_deferred("res://scenes/menu.tscn")
