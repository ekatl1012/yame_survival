#!/usr/bin/env bash
# 게임을 내보내기 전에 돌린다. 따로 받을 노래를 build/songs에 모으고, 그 목록을 songs.json에 적는다(scripts/core/songs.gd가 읽는다).
# 올릴 이름에 내용의 해시가 들어 있어, 노래가 바뀌면 이름도 바뀐다.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf build/songs && mkdir -p build/songs
touch build/songs/.gdignore # 고도가 이 폴더의 노래를 게임에 넣지 않게
list=""
for path in assets/music/*.ogg; do
	name="$(basename "$path")"
	[[ "$name" =~ ^[a-z0-9_]+\.ogg$ ]] || { echo "노래 이름은 영어 소문자, 숫자, _만: $name"; exit 1; }
	sha="$(sha256sum "$path" | cut -d' ' -f1)"
	file="${name%.ogg}.${sha:0:12}.ogg"
	cp "$path" "build/songs/$file"
	list+="${list:+,
}\"$name\":{\"file\":\"$file\",\"size\":$(wc -c < "$path" | tr -d ' '),\"sha256\":\"$sha\"}"
done
printf '{%s}\n' "$list" > songs.json
echo "따로 받을 노래 $(ls build/songs | wc -l)곡"
