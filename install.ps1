<#
  Claude Grid: right-click any folder and open a 2x2 grid of Claude Code sessions.

  Install:    irm https://raw.githubusercontent.com/T-Ev/claude-grid/main/install.ps1 | iex
  Uninstall:  & ([scriptblock]::Create((irm https://raw.githubusercontent.com/T-Ev/claude-grid/main/install.ps1))) -Uninstall

  Per-user install (HKCU). No admin rights, no background processes, nothing to update.
#>
[CmdletBinding()]
param(
    # What each pane runs. Example: -Command 'claude --continue'
    [string]$Command = 'claude',
    # Menu text. The '&' marks the keyboard accelerator.
    [string]$Label = 'Open Claude &Grid',
    # Open in a normal-sized window instead of maximized.
    [switch]$Windowed,
    [switch]$Uninstall
)

$Name    = 'ClaudeGrid'
$AppDir  = Join-Path $env:LOCALAPPDATA 'ClaudeGrid'
$Targets = 'Directory', 'Directory\Background', 'Drive'
$Ok   = [char]0x2713
$Dot  = [char]0x00B7

function Say([string]$Mark, [string]$Text, [ConsoleColor]$Color = 'Gray') {
    Write-Host "  $Mark " -ForegroundColor $Color -NoNewline
    Write-Host $Text
}

function ClearMenu {
    $classes = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Software\Classes', $true)
    foreach ($t in $Targets) { $classes.DeleteSubKeyTree("$t\shell\$Name", $false) }
    $classes.Close()
}

Write-Host ''

if ($Uninstall) {
    ClearMenu
    if (Test-Path $AppDir) { Remove-Item $AppDir -Recurse -Force -ErrorAction Stop }
    Say $Ok 'Claude Grid removed.' Green
    Write-Host ''
    return
}

# --- Preflight --------------------------------------------------------------
$wt = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\wt.exe'
if (-not (Test-Path $wt)) {
    $found = Get-Command wt.exe -ErrorAction SilentlyContinue
    if ($found) { $wt = $found.Source }
    else {
        Say ([char]0x00D7) 'Windows Terminal is required.' Red
        Write-Host '    winget install Microsoft.WindowsTerminal' -ForegroundColor DarkGray
        Write-Host ''
        return
    }
}

$exe = ($Command -split '\s+')[0]
if (-not (Get-Command $exe -ErrorAction SilentlyContinue)) {
    Say '!' "'$exe' was not found on PATH. Installing anyway." Yellow
    Write-Host '    Get Claude Code: https://docs.claude.com/claude-code' -ForegroundColor DarkGray
}

# --- Icon -------------------------------------------------------------------
New-Item -ItemType Directory -Force -Path $AppDir -ErrorAction Stop | Out-Null
$icon = Join-Path $AppDir 'claude-grid.ico'
[IO.File]::WriteAllBytes($icon, [Convert]::FromBase64String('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'))

# --- Launcher ---------------------------------------------------------------
# One wt.exe command line that opens the whole grid is not reliable when launched
# from Explorer. Windows Terminal runs its startup actions while the new window is
# still appearing, so:
#   - a pane that appears under the mouse cursor takes focus, and the next split
#     lands in the wrong pane (1+3 or 3+1 instead of 2x2);
#   - with a Terminal already running, --maximized combined with the splits and
#     four starting sessions hangs the whole Terminal process (WT 1.25).
# So a tiny script run by wscript.exe (a GUI host: no console window) opens the
# window with one pane, lets it settle, then adds each split with a separate wt
# call, steering focus with relative moves that only work once the layout exists.
#   1 | 2
#   --+--
#   4 | 3
# cmd /k leaves a shell in the folder when Claude exits.
function JsString([string]$s) { '"' + $s.Replace('\', '\\').Replace('"', '\"') + '"' }
$launcher = Join-Path $AppDir 'grid.js'
$js = @'
// Claude Grid launcher, written by install.ps1. Usage: wscript grid.js "<folder>."
var WT = __WT__, CMD = __CMD__, MAX = __MAX__;
var sh = new ActiveXObject("WScript.Shell");
var win = "claude-grid-" + new Date().getTime();
var pane = ' -d "' + WScript.Arguments(0) + '" cmd /k ' + CMD;
function wt(args, ms) { sh.Run('"' + WT + '" -w ' + win + ' ' + args, 1, false); WScript.Sleep(ms); }
wt((MAX ? "--maximized " : "") + "nt" + pane, 900);
wt("sp -V" + pane, 350);
wt("mf right ; sp -H" + pane, 350);
wt("mf left ; sp -H" + pane, 350);
wt("mf left ; mf up", 0);
'@
$js = $js.Replace('__WT__', (JsString $wt)).Replace('__CMD__', (JsString $Command)).Replace('__MAX__', $(if ($Windowed) { 'false' } else { 'true' }))
[IO.File]::WriteAllText($launcher, $js, [Text.Encoding]::Unicode)   # UTF-16 with BOM: what WSH reads for non-ASCII paths

# "%V." keeps drive roots working: "C:\" would otherwise end in an escaped quote.
$wscript = Join-Path $env:SystemRoot 'System32\wscript.exe'
$cmd = "`"$wscript`" `"$launcher`" `"%V.`""

# --- Register ---------------------------------------------------------------
ClearMenu
foreach ($t in $Targets) {
    $k = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey("Software\Classes\$t\shell\$Name")
    $k.SetValue('', $Label)
    $k.SetValue('Icon', $icon)
    $c = $k.CreateSubKey('command')
    $c.SetValue('', $cmd)
    $c.Close(); $k.Close()
}

Say $Ok 'Claude Grid installed.' Green
Write-Host "    Right-click any folder $Dot Open Claude Grid" -ForegroundColor DarkGray
if ([Environment]::OSVersion.Version.Build -ge 22000) {
    Write-Host '    Windows 11: under "Show more options" (Shift+F10)' -ForegroundColor DarkGray
}
Write-Host ''
