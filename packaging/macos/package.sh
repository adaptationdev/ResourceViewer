#!/usr/bin/env bash
# Builds "Resource Viewer.app" in a .zip in out/dist. Run from the repository root on an Apple silicon Mac.
#   usage: package.sh VERSION APP_VERSION
set -euo pipefail
version=$1 app_version=$2
mkdir -p out/dist out/test
app="out/Resource Viewer.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"

export BLOOD_CPU=apple-m1 MACOSX_DEPLOYMENT_TARGET=15.0
blood build rv.desktop.main --release -o "$app/Contents/MacOS/ResourceViewer"
blood build rv.probe.main --release -o out/test/probe

sed "s/@VERSION@/$app_version/g" packaging/macos/Info.plist > "$app/Contents/Info.plist"
plutil -lint "$app/Contents/Info.plist"
cp apps/desktop/assets/icon.icns "$app/Contents/Resources/icon.icns"
cp LICENSE THIRD_PARTY_NOTICES.md "$app/Contents/Resources/"
cp -R packaging/licenses "$app/Contents/Resources/licenses"
# Ad-hoc signature: no identity and no cost. It only makes the bundle consistent; Gatekeeper still warns.
codesign --force --sign - "$app"
codesign --verify --strict --verbose=2 "$app"
ditto -c -k --keepParent "$app" "out/dist/ResourceViewer-$version-macos-arm64.zip"
