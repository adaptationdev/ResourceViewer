#!/bin/sh
# Resource Viewer verification, Linux and macOS edition. Run from the repo root
# before every pull request. Requires Blood 0.0.28 and Clang on PATH.
#
#   ./tools/verify.sh
#
# Cross-lowering proves types and symbols for the other two operating systems;
# it does not link or run them. There is no CI: whoever owns a change runs this
# script on their OS, and coverage of the other OSes is whoever runs it there.

set -eu
cd "$(dirname "$0")/.."

echo '== blood check'
blood check

echo '== blood test'
blood test

echo '== blood lint'
blood lint

mkdir -p out

echo '== build probe'
blood build rv.probe.main -o out/probe

echo '== run probe once'
./out/probe --once

echo '== cross-lower windows ir'
blood build rv.probe.main --emit ir --target windows-x64 -o out/ir-windows

# The other Unix target: CI builds the probe natively on each OS, so this
# catches only type and symbol mistakes, like the IR emit above.
echo '== cross-lower macos ir (or the other way around on a mac)'
if [ "$(uname -s)" = "Darwin" ]; then
    blood build rv.probe.main --emit ir --target linux-x64 -o out/ir-linux
else
    blood build rv.probe.main --emit ir --target macos-arm64 -o out/ir-macos
fi

echo 'verify: all steps passed'
