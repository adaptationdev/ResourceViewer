# Measures the release build of Resource Viewer on Windows and prints JSON.
#
#   blood build rv.desktop.main --release -o out\desktop.exe
#   .\tools\perf\perf.ps1                        one page, about a minute
#   .\tools\perf\perf.ps1 -Page 6 -FastMs 500    another page, another interval
#   .\tools\perf\perf.ps1 -Minimized             the same with the window minimised
#   .\tools\perf\perf.ps1 -SoakMinutes 60 -Page 6 -Behind -Out out\soak.json
#
# Pages: 0 Overview, 1 CPU, 2 Memory, 3 Disk, 4 Network, 5 GPU, 6 Processes, 7 Sensors, 8 Settings.
#
# The app runs with its own temporary APPDATA, so the user's settings are neither read nor
# changed. The script sends no keyboard or mouse input and stops only the process it started.
# The output has numbers only: no names of processes, devices, users or computers.
#
# Exit code: 0 when every measured budget is met, 1 when one is not, 2 when nothing was measured.

param(
    [string]$Exe = 'out\desktop.exe',
    [ValidateRange(0, 8)][int]$Page = 0,
    [ValidateSet(500, 1000, 2000, 5000)][int]$FastMs = 1000,
    [ValidateSet(1, 5, 10)][int]$ChartMinutes = 1,
    [ValidateSet('dark', 'light')][string]$Theme = 'dark',
    [int]$Width = 800,
    [int]$Height = 560,
    # Seconds before the measurement and seconds measured.
    [ValidateRange(1, 3600)][int]$WarmUp = 10,
    [ValidateRange(5, 3600)][int]$Seconds = 30,
    # Extra starts that measure the time to the first value. 0 skips them.
    [ValidateRange(0, 20)][int]$Starts = 3,
    [switch]$Minimized,
    # Puts the window behind all others without activating it.
    [switch]$Behind,
    # Runs for this long instead and compares minute 10 with the end. At least 12.
    [ValidateRange(0, 1440)][int]$SoakMinutes = 0,
    [string]$Out = ''
)

$ErrorActionPreference = 'Stop'

# From docs/plan/architecture.md. Do not raise them to make a run pass.
$Budget = @{ CpuPercent = 2.0; MemoryMb = 250.0; ExitMs = 1000; FirstValueMs = 2000 }

Add-Type -Namespace RvPerf -Name Native -MemberDefinition @'
[DllImport("user32.dll")] public static extern uint GetGuiResources(IntPtr process, uint kind);
[DllImport("kernel32.dll")] public static extern bool QueryProcessCycleTime(IntPtr process, out ulong cycles);
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr window, int command);
[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr window);
[DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr window);
[DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr window, IntPtr after, int x, int y, int w, int h, uint flags);
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll")] static extern bool GetCursorPos(out POINT point);
[DllImport("user32.dll")] static extern IntPtr WindowFromPoint(POINT point);
[StructLayout(LayoutKind.Sequential)] struct POINT { public int X, Y; }
public static bool PointerOver(IntPtr window) { POINT p; return GetCursorPos(out p) && WindowFromPoint(p) == window; }
'@

$exePath = (Resolve-Path $Exe).Path
$utf8 = New-Object Text.UTF8Encoding $false

function New-AppData([int]$page) {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('rv-perf-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Force (Join-Path $dir 'ResourceViewer')
    $settings = [ordered]@{
        version = 1; theme = $Theme; fast_ms = $FastMs; chart_minutes = $ChartMinutes
        page = $page; window_w = $Width; window_h = $Height
    }
    [IO.File]::WriteAllText((Join-Path $dir 'ResourceViewer\settings.json'), ($settings | ConvertTo-Json), $utf8)
    $dir
}

function Start-App([string]$appData) {
    $info = New-Object Diagnostics.ProcessStartInfo $exePath
    $info.UseShellExecute = $false
    $info.EnvironmentVariables['APPDATA'] = $appData
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $process = [Diagnostics.Process]::Start($info)
    while ($process.MainWindowHandle -eq [IntPtr]::Zero) {
        if ($process.HasExited) { throw "The app ended while it started, exit code $($process.ExitCode)." }
        if ($clock.ElapsedMilliseconds -gt 15000) { Stop-App $process | Out-Null; throw 'No window after 15 s.' }
        Start-Sleep -Milliseconds 10
        $process.Refresh()
    }
    [pscustomobject]@{ Process = $process; Clock = $clock; WindowMs = $clock.ElapsedMilliseconds }
}

# Asks the window to close, as its close button does. Returns the time and the exit code.
function Stop-App($process) {
    if ($process.HasExited) { return [ordered]@{ ms = $null; code = $process.ExitCode; forced = $false } }
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $null = $process.CloseMainWindow()
    if ($process.WaitForExit(10000)) { return [ordered]@{ ms = $clock.ElapsedMilliseconds; code = $process.ExitCode; forced = $false } }
    $process.Kill()
    [ordered]@{ ms = $null; code = $null; forced = $true }
}

# Waits while it watches the app. When the app ends before the script closes it, the error says
# whether its window was in use half a second before, which tells a closed window from a fault.
function Wait-App($process, [double]$seconds) {
    $clock = [Diagnostics.Stopwatch]::StartNew()
    while ($clock.Elapsed.TotalSeconds -lt $seconds) {
        $left = [int]($seconds * 1000 - $clock.ElapsedMilliseconds)
        if ($process.WaitForExit([math]::Max(1, [math]::Min(500, $left)))) {
            $life = [math]::Round(($process.ExitTime - $process.StartTime).TotalSeconds, 1)
            throw "The app ended after $life s, exit code $($process.ExitCode). Just before, its window was in front: $script:front; under the pointer: $script:pointed."
        }
        $script:front = [RvPerf.Native]::GetForegroundWindow() -eq $script:window
        $script:pointed = [RvPerf.Native]::PointerOver($script:window)
    }
}

function Read-Usage($process) {
    $process.Refresh()
    $cycles = [uint64]0
    $null = [RvPerf.Native]::QueryProcessCycleTime($process.Handle, [ref]$cycles)
    [pscustomobject][ordered]@{
        cycles = $cycles
        cpu_ms = $process.TotalProcessorTime.TotalMilliseconds
        working_set_mb = [math]::Round($process.WorkingSet64 / 1MB, 2)
        private_mb = [math]::Round($process.PrivateMemorySize64 / 1MB, 2)
        handles = $process.HandleCount
        gdi = [int][RvPerf.Native]::GetGuiResources($process.Handle, 0)
        user = [int][RvPerf.Native]::GetGuiResources($process.Handle, 1)
        threads = $process.Threads.Count
    }
}

function Median($values) {
    $sorted = @($values | Sort-Object)
    if ($sorted.Count -eq 0) { return $null }
    $sorted[[int][math]::Floor(($sorted.Count - 1) / 2)]
}

# The time until the Overview shows its first number, and its first CPU rate, which needs two
# samples. Read from the accessibility tree, in runs of their own because reading it costs the app CPU.
function Measure-Start {
    Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
    $buttons = New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ControlTypeProperty), ([Windows.Automation.ControlType]::Button)
    $dir = New-AppData 0
    $app = $null
    try {
        $app = Start-App $dir
        $root = [Windows.Automation.AutomationElement]::FromHandle($app.Process.MainWindowHandle)
        $first = $null; $rate = $null
        while ($app.Clock.ElapsedMilliseconds -lt 15000 -and $null -eq $rate) {
            foreach ($button in $root.FindAll('Descendants', $buttons)) {
                $name = $button.Current.Name
                if ($null -eq $first -and $name -match '^[A-Za-z ]+: \d') { $first = $app.Clock.ElapsedMilliseconds }
                if ($name -match '^CPU: \d') { $rate = $app.Clock.ElapsedMilliseconds; break }
            }
            Start-Sleep -Milliseconds 10
        }
        $exit = Stop-App $app.Process
        [pscustomobject]@{ window = $app.WindowMs; first = $first; rate = $rate; exit = $exit.ms }
    } finally {
        if ($app -and !$app.Process.HasExited) { $app.Process.Kill() }
        Remove-Item -Recurse -Force $dir -ErrorAction SilentlyContinue
    }
}

function Slope($points, [string]$name) {
    # Least squares, per hour.
    $n = $points.Count
    if ($n -lt 3) { return $null }
    $mx = ($points | Measure-Object minute -Average).Average
    $my = ($points | Measure-Object $name -Average).Average
    $top = 0.0; $bottom = 0.0
    foreach ($p in $points) { $top += ($p.minute - $mx) * ($p.$name - $my); $bottom += ($p.minute - $mx) * ($p.minute - $mx) }
    if ($bottom -eq 0) { return $null }
    [math]::Round(60 * $top / $bottom, 3)
}

function Measure-Soak($process) {
    $samples = New-Object Collections.ArrayList
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $before = Read-Usage $process
    $beforeAt = 0.0
    while ($clock.Elapsed.TotalMinutes -lt $SoakMinutes) {
        Wait-App $process ([math]::Min(30, [math]::Max(1, $SoakMinutes * 60 - $clock.Elapsed.TotalSeconds)))
        $now = Read-Usage $process
        $at = $clock.Elapsed.TotalMilliseconds
        $sample = [ordered]@{ minute = [math]::Round($at / 60000, 2); cpu_percent = [math]::Round(100 * ($now.cpu_ms - $before.cpu_ms) / ($at - $beforeAt), 2); mcycles_per_second = [math]::Round(($now.cycles - $before.cycles) / 1e3 / ($at - $beforeAt), 1) }
        foreach ($name in 'working_set_mb', 'private_mb', 'handles', 'gdi', 'user', 'threads') { $sample[$name] = $now.$name }
        $null = $samples.Add([pscustomobject]$sample)
        $before = $now; $beforeAt = $at
        # Written as it goes, so an interrupted soak still leaves its numbers.
        if ($Out) { [IO.File]::WriteAllText("$Out.partial", (ConvertTo-Json @($samples)), $utf8) }
    }
    $compare = [ordered]@{}
    foreach ($name in 'working_set_mb', 'private_mb', 'handles', 'gdi', 'user', 'threads', 'cpu_percent', 'mcycles_per_second') {
        $early = @($samples | Where-Object { $_.minute -ge 10 -and $_.minute -lt 12 } | ForEach-Object { $_.$name })
        $late = @($samples | Where-Object { $_.minute -ge $SoakMinutes - 2 } | ForEach-Object { $_.$name })
        $compare[$name] = [ordered]@{
            minute_10 = Median $early
            end = Median $late
            # Process histories fill in 20 minutes, so the trend starts there when it can.
            per_hour = Slope @($samples | Where-Object { $_.minute -ge $(if ($SoakMinutes -ge 30) { 20 } else { 10 }) }) $name
        }
    }
    [ordered]@{ minutes = $SoakMinutes; compare = $compare; samples = @($samples) }
}

if ($SoakMinutes -ne 0 -and $SoakMinutes -lt 12) { throw 'A soak needs at least 12 minutes: the histories are full after 10.' }

$result = [ordered]@{
    page = $Page; fast_ms = $FastMs; chart_minutes = $ChartMinutes; theme = $Theme; width = $Width; height = $Height
    minimized = [bool]$Minimized; behind = [bool]$Behind
}
$misses = @()
$dir = $null
$app = $null
$failed = $false
$front = $false
$pointed = $false
try {
    if ($Starts -gt 0 -and $SoakMinutes -eq 0) {
        $runs = @(1..$Starts | ForEach-Object { Measure-Start })
        $result.start = [ordered]@{
            runs = $Starts
            window_ms = Median $runs.window
            first_value_ms = Median $runs.first
            first_cpu_rate_ms = Median $runs.rate
            slowest_first_value_ms = ($runs.first | Measure-Object -Maximum).Maximum
        }
        if ($runs.first -contains $null -or $result.start.slowest_first_value_ms -gt $Budget.FirstValueMs) { $misses += 'first_value' }
    }

    $dir = New-AppData $Page
    $app = Start-App $dir
    $process = $app.Process
    $window = $process.MainWindowHandle
    if ($Behind) { $null = [RvPerf.Native]::SetWindowPos($window, [IntPtr]1, 0, 0, 0, 0, 0x13) }
    # 7: minimise without activating another window.
    if ($Minimized) { $null = [RvPerf.Native]::ShowWindow($window, 7) }
    $result.dpi = [int][RvPerf.Native]::GetDpiForWindow($window)
    $result.logical_cores = [Environment]::ProcessorCount
    $result.process_count = @(Get-Process).Count
    Wait-App $process $WarmUp

    if ($SoakMinutes -gt 0) {
        $result.soak = Measure-Soak $process
        $cpu = ($result.soak.samples | Measure-Object cpu_percent -Average).Average
        $peak = ($result.soak.samples | Measure-Object working_set_mb -Maximum).Maximum
    } else {
        $a = Read-Usage $process
        $clock = [Diagnostics.Stopwatch]::StartNew()
        Wait-App $process $Seconds
        $b = Read-Usage $process
        $cpu = 100 * ($b.cpu_ms - $a.cpu_ms) / $clock.Elapsed.TotalMilliseconds
        # Windows samples CPU time at clock ticks, so two runs of the same build can differ by a
        # third. Cycles are exact: compare builds with them. The budget is about CPU time.
        $result.mcycles_per_second = [math]::Round(($b.cycles - $a.cycles) / 1e6 / $clock.Elapsed.TotalSeconds, 1)
        $peak = $b.working_set_mb
        $result.seconds = [math]::Round($clock.Elapsed.TotalSeconds, 1)
        $result.before = $a | Select-Object * -ExcludeProperty cpu_ms, cycles
        $result.after = $b | Select-Object * -ExcludeProperty cpu_ms, cycles
    }
    if ($Minimized -and -not [RvPerf.Native]::IsIconic($window)) { throw 'The window did not stay minimised.' }
    $result.cpu_percent_of_one_core = [math]::Round($cpu, 2)
    $result.working_set_mb = $peak
    $result.exit = Stop-App $process
    if ($cpu -ge $Budget.CpuPercent) { $misses += 'cpu' }
    if ($peak -ge $Budget.MemoryMb) { $misses += 'memory' }
    if ($null -eq $result.exit.ms -or $result.exit.ms -ge $Budget.ExitMs) { $misses += 'exit' }
    if ($result.exit.code -ne 0) { $misses += 'exit_code' }
} catch {
    $failed = $true
    $result.error = $_.Exception.Message
} finally {
    if ($app -and !$app.Process.HasExited) { $app.Process.Kill() }
    if ($dir) { Remove-Item -Recurse -Force $dir -ErrorAction SilentlyContinue }
}
$result.budgets_missed = @($misses)
$json = $result | ConvertTo-Json -Depth 6
if ($Out) {
    [IO.File]::WriteAllText($Out, $json, $utf8)
    # After a failure the samples so far are the only record of a long run.
    if (!$failed) { Remove-Item "$Out.partial" -ErrorAction SilentlyContinue }
}
$json
if ($failed) { exit 2 }
if ($misses.Count -gt 0) { exit 1 }
exit 0
