#!/bin/sh
# Resource Viewer verification, Linux and macOS edition. Run from the repo root
# before every pull request. Requires Blood 0.0.28 and Clang on PATH.
#
#   ./tools/verify.sh
#
# Cross-lowering proves types and symbols for the other two operating systems;
# it does not link or run them. CI runs the probe natively on all three OSes.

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

echo 'verify: all steps passed'
