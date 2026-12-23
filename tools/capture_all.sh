#!/bin/sh
# Usage: tools/capture_all.sh <output directory>
godot="${GODOT:-./Godot_v4.7.2-stable_win64_console.exe}"
capture() {
	mkdir -p "$1/$2"
	timeout 60 "$godot" --path . --resolution "$3" --script res://tools/capture_screens.gd -- "$1/$2" "$4" "$5" 2>&1 | grep -E "ERROR|WARNING"
}
capture "$1" german 1920x1080 de 1.0 &
capture "$1" large_text 1280x720 de 1.5 &
capture "$1" wide 2560x1080 en 1.0 &
wait
