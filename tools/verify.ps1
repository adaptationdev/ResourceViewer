# Resource Viewer verification, Windows edition. Run from the repo root before
# every pull request. Requires Blood 0.0.28, Clang with lld-link, and the MSVC
# linker libraries on PATH (a Visual Studio developer prompt has them).
#
#   .\tools\verify.ps1
#
# Cross-lowering proves types and symbols for the other two operating systems;
# it does not link or run them. There is no CI: whoever owns a change runs this
# script on their OS, and Linux/macOS coverage is whoever runs verify.sh there.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

function Step($name, $script) {
    Write-Host "== $name" -ForegroundColor Cyan
    & $script
    if ($LASTEXITCODE -ne 0 -and $null -ne $LASTEXITCODE) { throw "$name failed with exit code $LASTEXITCODE" }
}

Step 'blood check' { blood check }
Step 'blood test'  { blood test }
Step 'blood lint'  { blood lint }

New-Item -ItemType Directory -Force -Path out | Out-Null
Step 'build probe'    { blood build rv.probe.main -o out\probe.exe }
Step 'run probe once' { .\out\probe.exe --once }

Step 'cross-lower linux ir' { blood build rv.probe.main --emit ir --target linux-x64 -o out\ir-linux }
Step 'cross-lower macos ir' { blood build rv.probe.main --emit ir --target macos-arm64 -o out\ir-macos }

Write-Host 'verify: all steps passed' -ForegroundColor Green
