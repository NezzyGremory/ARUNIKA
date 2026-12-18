#!/usr/bin/env bash
# Films shots from the game: ./trailer/record.sh [shot...]  (all of them when none is named)
cd "$(dirname "$0")/.."
G=${GODOT_BIN:-/c/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe}
shots=${*:-godot studio sawah gunung kabut desa desa_dekat kampus kota_hujan senja hutan hutan_dekat kastil raka_dekat murkala duel jurus judul}
# The movie writer takes its size from the project, so it is overridden only while filming.
[ -e override.cfg ] && { echo "override.cfg already exists"; exit 1; }
printf '[display]\nwindow/size/mode=0\nwindow/size/window_width_override=1920\nwindow/size/window_height_override=1080\n' > override.cfg
trap 'rm -f override.cfg' EXIT
for s in $shots; do
  timeout 400 "$G" --path . --resolution 1920x1080 --fixed-fps 60 --write-movie "trailer/footage/$s.avi" \
    --script res://trailer/capture.gd -- "$s" > "trailer/footage/$s.log" 2>&1
  echo "$s exit=$? $(grep -m1 START trailer/footage/$s.log) $(grep -c 'SCRIPT ERROR' trailer/footage/$s.log) errors"
done
