#!/usr/bin/env bash
# Builds the Linux .tar.gz and AppImage in out/dist. Run from the repository root after build-deps.sh.
#   usage: package.sh VERSION
set -euo pipefail
version=$1
name=ResourceViewer-$version-linux-x64
mkdir -p out/dist out/test
rm -rf "out/$name" out/AppDir

BLOOD_CPU=x86-64-v2 blood build rv.desktop.main --release -o out/resource-viewer
BLOOD_CPU=x86-64-v2 blood build rv.probe.main --release -o out/test/probe

# The window needs the shipped library, and no AVX: older processors must run it.
readelf -d out/resource-viewer | grep -E 'NEEDED|PATH'
readelf -d out/resource-viewer | grep -q 'libwgpu_native.so'
for f in out/resource-viewer out/test/probe; do
    ymm=$(objdump -d "$f" | grep -c '%ymm' || true)
    echo "$f: $ymm instructions use AVX registers"
    [ "$ymm" = 0 ]
done

root=out/$name
install -Dm755 out/resource-viewer "$root/bin/resource-viewer"
install -Dm755 /usr/local/lib/libwgpu_native.so "$root/lib/libwgpu_native.so"
install -m755 packaging/linux/resource-viewer.sh "$root/resource-viewer"
install -m644 packaging/linux/resource-viewer.desktop "$root/"
install -m644 apps/desktop/assets/icon-512.png "$root/resource-viewer.png"
cp LICENSE THIRD_PARTY_NOTICES.md "$root/"
cp -r packaging/licenses "$root/licenses"
tar -C out -czf "out/dist/$name.tar.gz" "$name"

work=$(mktemp -d)
curl -sSfL --retry 3 -o "$work/appimagetool" \
    https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage
curl -sSfL --retry 3 -o "$work/runtime" \
    https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64
sha256sum -c - <<SUMS
ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0  $work/appimagetool
2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d  $work/runtime
SUMS
chmod +x "$work/appimagetool"
cp -r "$root" out/AppDir
ln -s resource-viewer out/AppDir/AppRun
ARCH=x86_64 "$work/appimagetool" --appimage-extract-and-run --no-appstream \
    --runtime-file "$work/runtime" out/AppDir "out/dist/$name.AppImage"
