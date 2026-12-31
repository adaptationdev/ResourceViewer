#!/usr/bin/env bash
# Installs Blood 0.0.28 on a CI runner from its official release, with the upstream
# installer of the same tag. Every download is checked against a SHA-256 written here.
#   usage: install-blood.sh linux|macos|windows
set -euo pipefail
os=$1
version=0.0.28
commit=c3b7430d145ebedb7248e0b92a86780d14c8c211 # tag v0.0.28
release=https://github.com/anomalyco/blood/releases/download/v$version
raw=https://raw.githubusercontent.com/anomalyco/blood/$commit/tools/install

case $os in
    linux) asset=blood-$version-linux-x86_64.tar.gz sum=6722f48ec0407017595c0539682077132385607710f1657e3766884a6483365b ;;
    macos) asset=blood-$version-macos-arm64.tar.gz sum=67037f4b13d6e8eacfd9f320dac2a02f9f6fe393263bed06d02ba281db2d9ee1 ;;
    windows) asset=blood-$version-windows-x86_64.zip sum=096ab95093b94792736121437f43f5eed7a240d14030196c126db79dd1f6aa0b ;;
    *) echo "unknown system: $os" >&2; exit 2 ;;
esac

check() { # file sha256
    if command -v sha256sum >/dev/null; then actual=$(sha256sum "$1"); else actual=$(shasum -a 256 "$1"); fi
    actual=${actual%% *}
    [ "$actual" = "$2" ] || { echo "SHA-256 mismatch for $1: got $actual, expected $2" >&2; exit 1; }
}

work=$(mktemp -d)
cd "$work"
curl -sSfL --retry 3 -o "$asset" "$release/$asset"
check "$asset" "$sum"
echo "$sum  $asset" > SHA256SUMS.txt

if [ "$os" = windows ]; then
    curl -sSfL --retry 3 -o install.ps1 "$raw/install.ps1"
    check install.ps1 f61a2ef0cac6a53b01fede3aec66e14a67085d99371b6b1c7f7e8d3a12a784af
    root=$(cygpath -w "$work/blood")
    pwsh -NoProfile -File install.ps1 -ArchivePath "$asset" -ChecksumsPath SHA256SUMS.txt -InstallRoot "$root" -NoPathUpdate
    cygpath -w "$work/blood/bin" >> "$GITHUB_PATH"
else
    curl -sSfL --retry 3 -o install.sh "$raw/install.sh"
    check install.sh 29e42b571c5a519500dd65a94a285d20ade25f9a953f78c935f139309b526251
    sh install.sh --version "$version" --archive "$asset" --checksums SHA256SUMS.txt --root "$work/blood"
    echo "$work/blood/bin" >> "$GITHUB_PATH"
fi
