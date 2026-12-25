class_name Parcel
## 다인전에서 보낼 수 있게 값을 바꾼다. 몹과 사람은 번호로, 그림은 경로로 적고, 보낼 수 없는 것은 비운다.

const MARK := "@" ## 이 열쇠가 있는 사전은 값이 아니라 번호나 경로를 적은 것


static func pack(value: Variant) -> Variant:
	match typeof(value):
		TYPE_OBJECT:
			return _pack_object(value)
		TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID:
			return null
		TYPE_ARRAY:
			return value if _is_plain(value) else value.map(pack)
		TYPE_DICTIONARY:
			var packed := {}
			for key: Variant in value:
				packed[pack(key)] = pack(value[key])
			return packed
	return value


static func _is_plain(list: Array) -> bool:
	return list.is_typed() and list.get_typed_builtin() not in [TYPE_OBJECT, TYPE_CALLABLE, TYPE_DICTIONARY, TYPE_ARRAY]


static func _pack_object(thing: Variant) -> Variant:
	if not is_instance_valid(thing):
		return null
	if thing is Player:
		return {MARK: "person", "id": thing.id if thing is RemotePlayer else Party.now.me()}
	if thing is Enemy and thing.net_id != 0:
		return {MARK: "enemy", "id": thing.net_id}
	if thing is DangerShape:
		return {MARK: "shape", "data": thing.pack()}
	if thing is Resource and thing.resource_path != "":
		return {MARK: "file", "path": thing.resource_path}
	return null


static func unpack(value: Variant, coop: Coop) -> Variant:
	if value is Array:
		return value if _is_plain(value) else value.map(func(one): return unpack(one, coop))
	if not value is Dictionary:
		return value
	match value.get(MARK, ""):
		"person": return coop.person(value.id)
		"enemy": return coop.enemy_of(value.id)
		"shape": return DangerShape.unpack(value.data)
		"file": return load(value.path) if str(value.path).begins_with("res://assets/") else null
	var opened := {}
	for key: Variant in value:
		opened[unpack(key, coop)] = unpack(value[key], coop)
	return opened


# --- 스크립트에 적은 변수들 ---

## 그 물건에서 보낼 변수의 이름. 노드나 부를 것(Callable)을 담는 변수는 뺀다.
static func names_of(thing: Object, skipped: Array[String]) -> Array[String]:
	var names: Array[String] = []
	for property in thing.get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.name not in skipped and _can_send(thing.get(property.name), property):
			names.append(property.name)
	return names


static func _can_send(value: Variant, property: Dictionary) -> bool:
	if property.type == TYPE_OBJECT:
		return value is Player or property.class_name in [&"Texture2D", &"Fighter"]
	if value is Array and value.is_typed():
		return value.get_typed_builtin() != TYPE_CALLABLE and (value.get_typed_builtin() != TYPE_OBJECT or value.get_typed_class_name() == &"Texture2D")
	return property.type not in [TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID]


static func fill(thing: Object, name: String, value: Variant) -> void:
	var now: Variant = thing.get(name)
	if now is Player and value == null: # 그 사람이 이미 나갔다.
		return
	if now is Array and value is Array:
		now.assign(value)
	elif now is Dictionary and value is Dictionary:
		now.clear()
		now.merge(value)
	else:
		thing.set(name, value)
