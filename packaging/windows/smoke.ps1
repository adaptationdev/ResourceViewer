# Unpacks and runs the Windows package on a clean runner: headers and resources of
# the exe, version, probe, and a window.
param([Parameter(Mandatory)][string]$Dist, [Parameter(Mandatory)][string]$Probe, [Parameter(Mandatory)][string]$Out)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $Out | Out-Null
$out = (Resolve-Path $Out).Path
$work = Join-Path $env:RUNNER_TEMP 'unpacked'
Expand-Archive -Path (Get-Item "$Dist\*.zip") -DestinationPath $work
$exe = (Get-Item "$work\*\ResourceViewer.exe").FullName

'== exe'
$bytes = [IO.File]::ReadAllBytes($exe)
$pe = [BitConverter]::ToInt32($bytes, 0x3c)
$subsystem = [BitConverter]::ToUInt16($bytes, $pe + 24 + 68)
"subsystem $subsystem (2 is a window program, 3 a console program)"
if ($subsystem -ne 2) { throw 'the exe would open a console window' }
Add-Type -Namespace Rv -Name Res -MemberDefinition @'
[DllImport("kernel32", CharSet = CharSet.Unicode, SetLastError = true)] public static extern IntPtr LoadLibraryEx(string file, IntPtr reserved, uint flags);
[DllImport("kernel32", CharSet = CharSet.Unicode, SetLastError = true)] public static extern IntPtr FindResource(IntPtr module, IntPtr name, IntPtr type);
'@
$module = [Rv.Res]::LoadLibraryEx($exe, [IntPtr]::Zero, 2) # as a data file
if ($module -eq [IntPtr]::Zero) { throw 'the exe could not be read' }
$icon = [Rv.Res]::FindResource($module, [IntPtr]1, [IntPtr]14) # RT_GROUP_ICON 1
if ($icon -eq [IntPtr]::Zero) { throw 'the exe has no icon' }
'icon group 1 is there'
$info = (Get-Item $exe).VersionInfo
"product '$($info.ProductName)', description '$($info.FileDescription)', version $($info.ProductVersion)"
if ($info.ProductName -ne 'Resource Viewer' -or -not $info.ProductVersion) { throw 'the version data is missing' }

$env:APPDATA = Join-Path $env:RUNNER_TEMP 'appdata'
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null

'== version'
$p = Start-Process $exe --version -PassThru -Wait -RedirectStandardOutput "$out\version.txt" -RedirectStandardError "$out\version.err"
Get-Content "$out\version.txt", "$out\version.err"
if ($p.ExitCode -ne 0 -or (Get-Content "$out\version.txt" -Raw) -notmatch '^rv\.desktop ') { throw "--version failed with exit code $($p.ExitCode)" }

'== probe'
& $Probe --once | Tee-Object "$out\probe.txt"
if ($LASTEXITCODE -ne 0) { throw "the probe failed with exit code $LASTEXITCODE" }

'== window'
$p = Start-Process $exe -PassThru -RedirectStandardOutput "$out\app.out" -RedirectStandardError "$out\app.err"
$null = $p.Handle # keeps the exit code readable
Start-Sleep -Seconds 15
if ($p.HasExited) { Get-Content "$out\app.err"; throw "the app exited early with code $($p.ExitCode)" }
$p.Refresh()
"window title: '$($p.MainWindowTitle)'"
try {
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    $screen = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $bitmap = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
    [System.Drawing.Graphics]::FromImage($bitmap).CopyFromScreen($screen.Location, [System.Drawing.Point]::Empty, $screen.Size)
    $bitmap.Save("$out\screen.png")
} catch { "screen capture was not possible: $_" }
if (-not $p.CloseMainWindow()) { $p.Kill(); throw 'there was no window to close' }
if (-not $p.WaitForExit(10000)) { $p.Kill(); throw 'the app did not close within 10 s' }
"exit code $($p.ExitCode)"
$errors = Get-Content "$out\app.err" -Raw
if ($errors) { $errors }
if ($p.ExitCode -ne 0 -or $errors) { throw 'the app did not end cleanly' }
