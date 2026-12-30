class_name RecordFile
## 기록 옮기기: 스킨, 업적, 시련 같은 기록을 파일 하나로 내보내고 불러온다. 불러오면 지금 기록과 합치고, 줄어드는 것은 없다.

const KIND := "yame_survival_record"
const VERSION := 1
const NAME := "yame_record.json"
const BEFORE := ".before_import" ## 불러오기 직전의 기록을 남겨 두는 이름
const SALT := "yame-record"
## 옮기지 않는 것: 이 컴퓨터에서 고른 설정
const LEFT_OUT: Array[String] = ["keys", "hides_hp", "song_volume", "sfx_volume", "auto_extract", "star_seen"]


## 파일에 적을 글
static func write_text() -> String:
	var record := SaveData._record().duplicate(true)
	record.uid = SaveData.my_uid()
	for key in LEFT_OUT:
		record.erase(key)
	var text := JSON.stringify(record)
	return JSON.stringify({"kind": KIND, "version": VERSION, "game": Updater.current_version(), "check": _check(text), "record": text}, "\t")


## 내보낸다. 못 했으면 까닭
static func export_to(path: String) -> String:
	return "" if SafeFile.write(path, write_text().to_utf8_buffer()) else "파일을 쓰지 못했습니다. 다른 폴더를 골라 주세요"


## 불러와 지금 기록과 합친다. 못 했으면 까닭
static func import_from(path: String) -> String:
	var file := SafeFile.read(path)
	if file.get("kind") != KIND or not file.get("record") is String:
		return "내보낸 기록 파일이 아닙니다"
	if int(file.get("version", 0)) > VERSION:
		return "더 새로운 버전에서 내보낸 파일입니다. 게임을 업데이트해 주세요"
	var record: Variant = JSON.parse_string(file.record) if file.get("check") == _check(file.record) else null
	if not record is Dictionary:
		return "파일이 손상되어 읽을 수 없습니다"
	return "" if SaveData.join_record(record) else "기록을 저장하지 못했습니다"


static func _check(text: String) -> String:
	return (SALT + text).sha256_text()
