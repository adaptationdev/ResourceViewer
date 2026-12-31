#!/usr/bin/env bash
# Picks the files of a draft release, writes SHA256SUMS.txt for exactly those, and
# writes the release notes. Windows and Linux are mandatory. The macOS package goes
# in only when MACOS_RESULT, the result of its smoke test, is "success".
#   usage: MACOS_RESULT=... release-files.sh VERSION PACKAGE_DIR RELEASE_DIR NOTES_FILE
set -euo pipefail
version=$1 packages=$2 release=$3 notes=$4
here=$(cd "$(dirname "$0")" && pwd)
base=ResourceViewer-$version
files=("$base-windows-x64.zip" "$base-linux-x64.tar.gz" "$base-linux-x64.AppImage")
if [ "${MACOS_RESULT:?}" = success ]; then
    files+=("$base-macos-arm64.zip")
fi

mkdir -p "$release"
[ -z "$(ls -A "$release")" ] || { echo "$release is not empty" >&2; exit 1; }
for f in "${files[@]}"; do
    [ -f "$packages/$f" ] || { echo "missing package: $f" >&2; exit 1; }
    cp "$packages/$f" "$release/"
done
cp "$here/../THIRD_PARTY_NOTICES.md" "$release/"
(cd "$release" && sha256sum -- * > SHA256SUMS.tmp && mv SHA256SUMS.tmp SHA256SUMS.txt)

if [ "$MACOS_RESULT" = success ]; then
    cp "$here/release-notes.md" "$notes"
else
    grep -v -- '-macos-arm64\.zip' "$here/release-notes.md" > "$notes"
    printf '\n**This version has no macOS package because it could not be built and tested.**\n' >> "$notes"
fi
