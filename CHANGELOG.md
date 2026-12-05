# Changelog

## v1.0 — 2026-12-02

First public release.

- `NoSplitScreenCapability` for online co-op: applies `EHazeViewPointSize::Fullscreen` at `EHazeViewPointPriority::Low` for the locally controlled player only.
- Toggle by double-tapping *Find Other Player* (middle mouse / `R3`-`RS`), detected by polling two short taps within 0.45 s so a normal press/hold still does the vanilla camera.
- On-screen `ON` / `OFF` hint on toggle.
- `install.ps1` / `uninstall.ps1` with Steam library auto-detection, `PlayerCharacter.as` backup and `PrecompiledScript.Cache` rename.
- Optional `tools\Start-Hotkey.bat`: portable AutoHotkey v2 script mapping **F8** and mouse side buttons to a double middle-click, for mice without a middle button.
