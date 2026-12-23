#!/bin/sh
godot="${GODOT:-./Godot_v4.7.2-stable_win64_console.exe}"
for profile in watcher casual active expert; do
	timeout 60 "$godot" --headless --path . --script res://tools/simulate_balance.gd -- "$profile" 2>&1 | grep -E "^$profile|ERROR|Error" &
done
wait
