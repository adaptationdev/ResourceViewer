# Builds the Windows .zip in out\dist. Run from the repository root with the MSVC build environment set.
param([Parameter(Mandatory)][string]$Version)
$ErrorActionPreference = 'Stop'
$name = "ResourceViewer-$Version-windows-x64"
New-Item -ItemType Directory -Force out\dist, out\test, "out\$name" | Out-Null

$env:BLOOD_CPU = 'x86-64-v2'
blood build rv.desktop.main --release -o "out\$name\ResourceViewer.exe"
if ($LASTEXITCODE -ne 0) { throw 'building the app failed' }
blood build rv.probe.main --release -o out\test\probe.exe
if ($LASTEXITCODE -ne 0) { throw 'building the probe failed' }

# No AVX: older processors must run it.
foreach ($exe in "out\$name\ResourceViewer.exe", 'out\test\probe.exe') {
    $ymm = @(dumpbin /nologo /disasm $exe | Select-String -SimpleMatch 'ymm').Count
    if ($LASTEXITCODE -ne 0) { throw 'dumpbin failed' }
    "${exe}: $ymm instructions use AVX registers"
    if ($ymm -ne 0) { throw "$exe needs AVX" }
}

# The only library of the program that a clean Windows lacks.
$crt = Get-Item "$env:VCToolsRedistDir\x64\Microsoft.VC*.CRT\vcruntime140.dll" | Select-Object -First 1
if (-not $crt) { throw 'vcruntime140.dll was not found in the Visual C++ redistributable folder' }
Copy-Item $crt "out\$name"
Copy-Item LICENSE, THIRD_PARTY_NOTICES.md "out\$name"
Copy-Item packaging\licenses "out\$name\licenses" -Recurse
Compress-Archive -Path "out\$name" -DestinationPath "out\dist\$name.zip" -Force
