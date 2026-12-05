# NoSplitScreen - uninstaller for It Takes Two
# Restores the vanilla scripts and the original script cache.
#
# Usage (PowerShell):
#   powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
#   powershell -ExecutionPolicy Bypass -File .\uninstall.ps1 -GamePath "D:\SteamLibrary\steamapps\common\ItTakesTwo"

param(
    [string]$GamePath = ""
)

$ErrorActionPreference = "Stop"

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
if (-not $GamePath) { throw "Could not find It Takes Two. Pass -GamePath manually." }

$ScriptRoot   = Join-Path $GamePath "Nuts\Script"
$PlayerFile   = Join-Path $ScriptRoot "Vino\Characters\PlayerCharacter.as"
$ModDir       = Join-Path $ScriptRoot "Mods\NoSplitScreen"
$CacheFile    = Join-Path $ScriptRoot "PrecompiledScript.Cache"
$CacheBackup  = Join-Path $ScriptRoot "PrecompiledScript.Cache.nosplitmod.bak"
$BackupDir    = Join-Path $GamePath "_NoSplitMod_Backup"
$BackupPlayer = Join-Path $BackupDir "PlayerCharacter.as.original"

if (Test-Path $BackupPlayer) {
    Copy-Item $BackupPlayer $PlayerFile -Force
    Write-Host "[1/4] PlayerCharacter.as restored from backup"
}
else {
    Write-Host "[1/4] No backup found - PlayerCharacter.as left as is"
}

if (Test-Path $ModDir) {
    Remove-Item $ModDir -Recurse -Force
    Write-Host "[2/4] Removed Mods\NoSplitScreen"
}

if (Test-Path $CacheFile) {
    Remove-Item $CacheFile -Force
    Write-Host "[3/4] Removed the mod-compiled script cache"
}

if (Test-Path $CacheBackup) {
    Rename-Item $CacheBackup $CacheFile
    Write-Host "[4/4] Restored the original PrecompiledScript.Cache"
}
else {
    Write-Host "[4/4] No original cache backup - the game recompiles from source on next launch"
}

Write-Host ""
Write-Host "Uninstalled. The game is back to vanilla scripts."
