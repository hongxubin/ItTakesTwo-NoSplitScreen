# NoSplitScreen - installer for It Takes Two
# Installs the AngelScript capability that keeps YOUR view fullscreen in online co-op.
#
# Usage (PowerShell):
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
#   powershell -ExecutionPolicy Bypass -File .\install.ps1 -GamePath "D:\SteamLibrary\steamapps\common\ItTakesTwo"

param(
    [string]$GamePath = ""
)

$ErrorActionPreference = "Stop"
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path

# ---------- locate the game ----------
function Find-GamePath {
    $candidates = @()

    $steam = (Get-ItemProperty "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam" -ErrorAction SilentlyContinue).InstallPath
    if (-not $steam) { $steam = (Get-ItemProperty "HKCU:\SOFTWARE\Valve\Steam" -ErrorAction SilentlyContinue).SteamPath }
    if (-not $steam) { $steam = "C:\Program Files (x86)\Steam" }

    $candidates += (Join-Path $steam "steamapps\common\ItTakesTwo")

    $vdf = Join-Path $steam "steamapps\libraryfolders.vdf"
    if (Test-Path $vdf) {
        foreach ($line in Get-Content $vdf) {
            if ($line -match '"path"\s+"(.+?)"') {
                $lib = $Matches[1] -replace '\\\\', '\'
                $candidates += (Join-Path $lib "steamapps\common\ItTakesTwo")
            }
        }
    }

    foreach ($path in @("C:\SteamLibrary\steamapps\common\ItTakesTwo",
                        "D:\SteamLibrary\steamapps\common\ItTakesTwo",
                        "E:\SteamLibrary\steamapps\common\ItTakesTwo",
                        "F:\SteamLibrary\steamapps\common\ItTakesTwo")) {
        $candidates += $path
    }

    foreach ($c in $candidates) {
        if (Test-Path (Join-Path $c "Nuts\Binaries\Win64\ItTakesTwo.exe")) { return $c }
    }
    return ""
}

if (-not $GamePath) { $GamePath = Find-GamePath }
if (-not $GamePath) {
    throw "Could not find It Takes Two. Pass the folder manually with -GamePath, e.g. -GamePath ""D:\SteamLibrary\steamapps\common\ItTakesTwo"""
}

Write-Host "Game folder: $GamePath"

$ScriptRoot   = Join-Path $GamePath "Nuts\Script"
$PlayerFile   = Join-Path $ScriptRoot "Vino\Characters\PlayerCharacter.as"
$ModDir       = Join-Path $ScriptRoot "Mods\NoSplitScreen"
$ModFile      = Join-Path $ModDir "NoSplitScreenCapability.as"
$CacheFile    = Join-Path $ScriptRoot "PrecompiledScript.Cache"
$CacheBackup  = Join-Path $ScriptRoot "PrecompiledScript.Cache.nosplitmod.bak"
$BackupDir    = Join-Path $GamePath "_NoSplitMod_Backup"
$BackupPlayer = Join-Path $BackupDir "PlayerCharacter.as.original"

$SourceScript = Join-Path $Here "NoSplitScreenCapability.as"
if (!(Test-Path $SourceScript)) { $SourceScript = Join-Path $Here "..\src\NoSplitScreenCapability.as" }

if (!(Test-Path $PlayerFile))      { throw "PlayerCharacter.as not found. Is this really the It Takes Two folder? ($GamePath)" }
if (!(Test-Path $SourceScript))    { throw "src\NoSplitScreenCapability.as not found next to this installer." }

# ---------- 1. capability script ----------
New-Item -ItemType Directory -Force -Path $ModDir   | Out-Null
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
Copy-Item $SourceScript $ModFile -Force
Write-Host "[1/3] Installed capability script: $ModFile"

# ---------- 2. register the capability ----------
if (!(Test-Path $BackupPlayer)) {
    Copy-Item $PlayerFile $BackupPlayer -Force
    Write-Host "[2/3] Backed up PlayerCharacter.as -> _NoSplitMod_Backup"
}

$text = [IO.File]::ReadAllText($PlayerFile)

if ($text.Contains("NoSplitScreenCapability")) {
    Write-Host "[2/3] PlayerCharacter.as already patched - skipped"
}
else {
    $marker = 'AddCapability(n"FindOtherPlayerCapability");'
    $idx = $text.IndexOf($marker)
    if ($idx -lt 0) { throw "Patch marker not found in PlayerCharacter.as. Nothing was changed." }

    $insertAt = $idx + $marker.Length
    $patch = "`r`n`r`n`t`t// Online fullscreen (NoSplitScreen mod)`r`n`t`tAddCapability(n`"NoSplitScreenCapability`");"
    $text = $text.Insert($insertAt, $patch)

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [IO.File]::WriteAllText($PlayerFile, $text, $utf8NoBom)
    Write-Host "[2/3] Patched PlayerCharacter.as (one AddCapability line)"
}

# ---------- 3. force a source recompile ----------
if (Test-Path $CacheFile) {
    if (Test-Path $CacheBackup) { Remove-Item $CacheBackup -Force }
    Rename-Item $CacheFile $CacheBackup
    Write-Host "[3/3] Renamed PrecompiledScript.Cache -> game recompiles scripts from source"
}
else {
    Write-Host "[3/3] PrecompiledScript.Cache already renamed / absent - nothing to do"
}

Write-Host ""
Write-Host "Done. Launch the game normally from Steam and join an ONLINE session (two separate PCs)."
Write-Host "First launch recompiles the scripts from source, so it takes a bit longer than usual."
Write-Host "In game: double-tap 'Find Other Player' (middle mouse / R3-RS) to toggle fullscreen <-> split screen."
Write-Host "Optional: run Start-Hotkey.bat to get an F8 hotkey for the same toggle."
Write-Host "Uninstall: run uninstall.ps1"
