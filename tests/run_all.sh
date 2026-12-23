#!/bin/sh
godot="${GODOT:-./Godot_v4.7.2-stable_win64_console.exe}"
logs=$(mktemp -d)
for path in tests/unit/test_*.gd; do
	file=$(basename "$path")
	timeout 60 "$godot" --headless --fixed-fps 60 --path . --script res://tests/run_tests.gd -- "$file" >"$logs/$file.log" 2>&1 || echo "$file" >>"$logs/failed" &
done
wait
cat "$logs"/*.log | grep -vE "^Godot Engine|^$"
status=0
if [ -f "$logs/failed" ]; then
	echo "FAILED FILES:"; cat "$logs/failed"; status=1
fi
rm -r "$logs"
exit $status
