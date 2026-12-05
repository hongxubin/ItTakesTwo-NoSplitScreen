**Download (ready to run):** https://github.com/hongxubin/ItTakesTwo-NoSplitScreen/releases/latest - the zip already contains AutoHotkey and every script, so you only need to extract it and run `install.ps1`.

# No Split Screen — Online Fullscreen for *It Takes Two*

Play *It Takes Two* online on two separate PCs, but **see only your own character in fullscreen** instead of the usual half-screen split. Toggle back to the normal split screen at any time.

![Fullscreen vs split screen](fullscreen.jpg)

> Fan-made, script-only mod. No DLL injection, no memory patching, fully reversible.

**中文说明：[README.zh-CN.md](README.zh-CN.md)**

---

## Features

- **Your view fills the whole screen** during online co-op — no more wasted half of the monitor.
- **Toggle whenever you want**: double-tap the *Find Other Player* button (middle mouse / `R3`-`RS`) to switch **fullscreen ⇄ normal split screen**. A short on-screen hint shows `ON` / `OFF`.
- **Optional F8 hotkey** on PC (a tiny AutoHotkey helper is included) for people whose mouse has no middle button.
- **Respects the game**: minigames, cutscenes and shared cameras still take over automatically, and fullscreen comes back afterwards. This is done through the game's own view-point override system at the *lowest* priority.
- **Online only by design**: it does nothing in local couch co-op, so local split screen stays untouched.

## Requirements

- Steam version of *It Takes Two* (app id `1426210`), Windows.
- Both players should install the mod if both want a fullscreen view — it is applied locally on each PC.

## Install

1. Download / clone this repo.
2. Open PowerShell in the folder you downloaded and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

The installer auto-detects the Steam library. If it can't, pass the path explicitly:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -GamePath "D:\SteamLibrary\steamapps\common\ItTakesTwo"
```

3. Start the game normally from Steam and join an **online** session.

**What the installer changes**

| Path (under the game folder) | Change |
| --- | --- |
| `Nuts\Script\Mods\NoSplitScreen\NoSplitScreenCapability.as` | new file |
| `Nuts\Script\Vino\Characters\PlayerCharacter.as` | +1 line: `AddCapability(n"NoSplitScreenCapability");` |
| `Nuts\Script\PrecompiledScript.Cache` | renamed to `.nosplitmod.bak` so the game recompiles the scripts from source |

The first launch after installing recompiles the scripts, so it takes a bit longer than usual. Later launches are normal.

## Use

| Action | Result |
| --- | --- |
| Double-tap *Find Other Player* (middle mouse / `R3`-`RS`) | toggle fullscreen ⇄ split screen |
| Single tap or hold *Find Other Player* | the normal "look at my partner" camera — no toggle |

Optional keyboard key:

```text
Start-Hotkey.bat
```

It runs a portable AutoHotkey script that maps **F8** (and mouse side buttons) to a double middle-click. Put a shortcut to `Start-Hotkey.bat` into `shell:startup` if you want it always on.

## Uninstall

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

It restores `PlayerCharacter.as`, deletes the mod folder and puts the original script cache back. Steam "Verify integrity of game files" also removes the mod.

## How it works

`It Takes Two` ships with an AngelScript gameplay framework. Player views are sized by a *view point* system that supports priority overrides:

```angelscript
Player.ApplyViewSizeOverride(this, EHazeViewPointSize::Fullscreen,
                             EHazeViewPointBlendSpeed::Normal,
                             EHazeViewPointPriority::Low);
Player.ClearViewSizeOverride(this, EHazeViewPointBlendSpeed::Normal);
```

The mod adds a small `UHazeCapability` that applies that override with the **lowest** priority for the locally controlled player, and only while `Network::IsNetworked()` is true. Because the priority is the lowest, everything the game itself wants to show (minigames, cutscenes, shared cameras) wins automatically, and fullscreen is restored once they end.

The toggle is detected by polling the *Find Other Player* action: two short taps within 0.45 s toggle the state; a normal press/hold does not. (Retail builds don't expose keyboard key polling or a `PlayerController` to AngelScript, so a real custom key binding isn't possible inside the game — hence the external hotkey helper.)

## Notes / known limitations

- The game's `PrecompiledScript.Cache` **cannot** be reused once scripts are modified — keeping a precompiled cache next to a modified script makes the game crash on launch. That's why the installer renames it.
- Some anti-cheat-free but unusual setups (e.g. mod managers that restore the cache) can undo the rename.
- Only the screen layout is changed. Nothing is sent to the other player; the other PC still renders its own view.
- Tested on the Steam version, December 2026.

## Credits

- Idea and original Nexus release: **Walkerfelipe** — *No Split Screen - Online Fullscreen* (Nexus Mods, `ittakestwo/mods/22`). This repository is an independent reimplementation written from the publicly described behaviour, because the original file is quarantined by Nexus' automated scanner and cannot be downloaded.
- Thanks to everyone who reports bugs — please open an issue.

## License

MIT — see [LICENSE](LICENSE). Not affiliated with Hazelight Studios or EA. *It Takes Two* is a trademark of its respective owners.
