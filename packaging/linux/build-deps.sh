#!/usr/bin/env bash
# Build requirements of the `ui` library on a clean Ubuntu 24.04: Clang 19, the
# development headers and wgpu-native v29 in /usr/local.
set -euo pipefail
sudo apt-get update -q
sudo apt-get install -yq --no-install-recommends \
    clang-19 lld-19 pkg-config unzip \
    libwayland-dev libxkbcommon-dev libxcb1-dev libxcb-randr0-dev \
    libharfbuzz-dev libfontconfig-dev libfreetype-dev libdbus-1-dev
echo /usr/lib/llvm-19/bin >> "$GITHUB_PATH"

work=$(mktemp -d)
cd "$work"
curl -sSfL --retry 3 -o wgpu.zip \
    https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
echo "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a  wgpu.zip" | sha256sum -c -
unzip -q wgpu.zip -d wgpu
sudo install -d /usr/local/include/webgpu
sudo install -m 644 wgpu/include/webgpu/*.h /usr/local/include/webgpu/
# Only the shared library: the package ships it next to the app.
sudo install -m 755 wgpu/lib/libwgpu_native.so /usr/local/lib/
sudo ldconfig
