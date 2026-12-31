#!/usr/bin/env bash
# Unpacks and runs the macOS package on a clean runner: version, probe, and a window.
#   usage: smoke.sh DIST_DIR PROBE OUT_DIR
set -euo pipefail
dist=$1 probe=$2 out=$3
mkdir -p "$out"
work=$(mktemp -d)
ditto -x -k "$dist"/*.zip "$work"
app="$work/Resource Viewer.app"
program="$app/Contents/MacOS/ResourceViewer"
codesign --verify --strict "$app"
chmod +x "$probe"

echo '== version'
"$program" --version
echo '== probe'
"$probe" --once | tee "$out/probe.txt"

echo '== window'
"$program" >"$out/app.out" 2>"$out/app.err" &
pid=$!
sleep 15
if ! kill -0 "$pid" 2>/dev/null; then
    wait "$pid" || echo "exited early with code $?"
    cat "$out/app.err"
    exit 1
fi
screencapture -x "$out/screen.png" || echo 'screen capture was not possible'
# A quit event is what the Dock and Cmd+Q send.
osascript -e 'with timeout of 10 seconds' -e 'tell application id "io.github.adaptationdev.resourceviewer" to quit' -e 'end timeout' || echo 'the quit event failed'
for _ in $(seq 20); do kill -0 "$pid" 2>/dev/null || break; sleep 0.5; done
if kill -0 "$pid" 2>/dev/null; then echo 'did not close within 10 s'; kill "$pid"; exit 1; fi
code=0
wait "$pid" || code=$?
echo "exit code $code"
echo '--- error output'; cat "$out/app.err"
[ "$code" = 0 ] && [ ! -s "$out/app.err" ]
