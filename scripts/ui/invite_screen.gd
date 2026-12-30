class_name InviteScreen
extends PartyScreen
## 하는 중인 협력전에 친구를 부른다. 방장만 연다. 이어진 친구는 웨이브가 끝나면 들어온다.


func _ready() -> void:
	UiKit.cover(self, 0.85)
	var v := UiKit.centered(self, 10)
	_box.custom_minimum_size.x = WIDE
	v.add_child(_box)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.custom_minimum_size.y = 30
	v.add_child(_note)
	Party.now.changed.connect(_on_changed)
	Party.now.missed.connect(_on_missed)
	_show()


func _exit_tree() -> void:
	pass


func _on_changed() -> void:
	if is_inside_tree() and is_instance_valid(Party.now):
		_show()


func _show() -> void:
	var party := Party.now
	var old := _box.find_child("Answer", true, false) as LineEdit
	var typed := old.text if old else ""
	var is_typing := old != null and old.has_focus()
	_clear("친구 부르기")
	_text("웨이브가 끝나면 들어옵니다. 다인전은 멈추지 않으니 창을 연 동안에도 맞을 수 있습니다", UiKit.CREAM)
	var close := UiKit.button("닫기", queue_free, 240)
	if party.size() + party.queued().size() < Party.MOST:
		var field := _invite(typed)
		if is_typing:
			field.grab_focus()
			field.caret_column = typed.length()
	else:
		_text("자리가 모두 찼습니다 (최대 %d명)" % Party.MOST, UiKit.EMBER)
	if not party.queued().is_empty():
		_text("웨이브가 끝나기를 기다리는 친구: %s" % ", ".join(party.queued_names()), UiKit.GOLD)
	_row([close])
	if not is_typing:
		close.grab_focus()
	_say_state()


func _say_state() -> void:
	_pending = Party.now.waiting() > 0
	if _pending:
		_say_pending()
	else:
		_say("")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()
