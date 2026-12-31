#!/usr/bin/env bash
# Unpacks and runs the Linux packages on a clean runner: version, probe, and a window
# on a virtual X display with the software Vulkan driver.
#   usage: smoke.sh DIST_DIR PROBE OUT_DIR
set -euo pipefail
dist=$(realpath "$1") probe=$(realpath "$2")
mkdir -p "$3"
out=$(realpath "$3")

sudo apt-get update -q
sudo apt-get install -yq --no-install-recommends \
    libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 libharfbuzz0b libfontconfig1 libfreetype6 \
    libdbus-1-3 libvulkan1 mesa-vulkan-drivers fonts-dejavu-core \
    xvfb xauth openbox wmctrl imagemagick

work=$(mktemp -d)
tar -C "$work" -xzf "$dist"/*.tar.gz
app=$(echo "$work"/*/resource-viewer)
image=$(echo "$dist"/*.AppImage)
chmod +x "$image" "$probe"

echo '== version'
"$app" --version
"$image" --version
echo '== probe'
"$probe" --once | tee "$out/probe.txt"

export XDG_CONFIG_HOME="$work/config"
unset WAYLAND_DISPLAY
cat > "$work/window.sh" <<'WINDOW'
set -u
program=$1 log=$2
openbox >/dev/null 2>&1 &
sleep 2
"$program" >"$log.out" 2>"$log.err" &
pid=$!
sleep 15
if ! kill -0 "$pid" 2>/dev/null; then
    wait "$pid"; echo "exited early with code $?"; cat "$log.err"; exit 1
fi
wmctrl -l
import -window root "$log.png"
wmctrl -c 'Resource Viewer'
for _ in $(seq 20); do kill -0 "$pid" 2>/dev/null || break; sleep 0.5; done
if kill -0 "$pid" 2>/dev/null; then echo 'did not close within 10 s'; kill "$pid"; exit 1; fi
wait "$pid"
code=$?
echo "exit code $code"
echo '--- error output'; cat "$log.err"
[ "$code" = 0 ] && [ ! -s "$log.err" ]
WINDOW

result=0
for pair in "tar:$app" "appimage:$image"; do
    echo "== window (${pair%%:*})"
    xvfb-run -a -s '-screen 0 1280x800x24' bash "$work/window.sh" "${pair#*:}" "$out/${pair%%:*}" || result=1
done
exit $result
