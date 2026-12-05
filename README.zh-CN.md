# 双人成行 · 联机全屏（No Split Screen）

两台电脑联机玩《双人成行》时，**自己的屏幕只显示自己角色的全屏画面**，不再一人一半；随时可以切回原来的左右分屏。

![全屏效果](fullscreen.jpg)

> 纯脚本 Mod，不注入 DLL、不改内存，可完整卸载。

**English: [README.md](README.md)**

---

## 功能

- 联机时自己的视角铺满全屏，不再浪费半边屏幕。
- **随时切换**：快速双击“寻找另一位玩家”键（鼠标中键 / 手柄 `R3`、`RS`），在全屏和原生分屏之间来回切，屏幕上会提示 `ON` / `OFF`。
- **可选 F8 快捷键**：附带一个便携版 AutoHotkey 小工具，鼠标没有中键也能用键盘切。
- **不抢游戏的镜头**：小游戏、过场、共享镜头会照常自动接管，结束后自动回到全屏（用的是游戏自带视图系统的**最低优先级**）。
- **只在联机生效**：本地同屏双人不受影响。

## 前提

- Steam 版《双人成行》（app id `1426210`），Windows。
- 想让两边都全屏，两台电脑都要装；Mod 是各自本地生效的。

## 安装

1. 下载或克隆本仓库。
2. 在下载出来的文件夹里打开 PowerShell，运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

安装脚本会自动找 Steam 库；找不到时手动指定路径：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -GamePath "D:\SteamLibrary\steamapps\common\ItTakesTwo"
```

3. 正常从 Steam 启动游戏，进**在线模式**。

**安装脚本改了什么**

| 游戏目录下的路径 | 改动 |
| --- | --- |
| `Nuts\Script\Mods\NoSplitScreen\NoSplitScreenCapability.as` | 新增脚本 |
| `Nuts\Script\Vino\Characters\PlayerCharacter.as` | 加 1 行 `AddCapability(n"NoSplitScreenCapability");` |
| `Nuts\Script\PrecompiledScript.Cache` | 改名为 `.nosplitmod.bak`，强制游戏按源码重新编译 |

装完第一次启动会重新编译脚本，会比平时慢一点；之后恢复正常。

## 使用

| 操作 | 效果 |
| --- | --- |
| 快速双击“寻找另一位玩家”（中键 / `R3`-`RS`） | 全屏 ⇄ 分屏 切换 |
| 单击或长按 | 游戏原本的“看队友”镜头，不会误切 |

想用键盘：运行 `Start-Hotkey.bat`，它会把 **F8**（以及鼠标侧键）映射成“双击中键”。想开机自启就把 `Start-Hotkey.bat` 的快捷方式丢进 `shell:startup`。

## 卸载

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

会还原 `PlayerCharacter.as`、删掉 Mod 目录、把原始脚本缓存放回去。Steam 的“验证游戏文件完整性”也能清掉这个 Mod。

## 原理

游戏自带 AngelScript 玩法框架，视角尺寸由 view point 系统控制，支持带优先级的覆盖：

```angelscript
Player.ApplyViewSizeOverride(this, EHazeViewPointSize::Fullscreen,
                             EHazeViewPointBlendSpeed::Normal,
                             EHazeViewPointPriority::Low);
Player.ClearViewSizeOverride(this, EHazeViewPointBlendSpeed::Normal);
```

Mod 加了一个 `UHazeCapability`，只对“本机操控的角色”用**最低优先级**打这个覆盖，并且只在 `Network::IsNetworked()` 为真时生效。因为优先级最低，游戏自己想显示的东西（小游戏、过场、共享镜头）永远盖得过它，结束后自动恢复全屏。

切换检测用轮询：0.45 秒内两次短按才算双击，正常按住不放不会触发。零售版脚本层不向 AngelScript 开放键盘按键查询和 `PlayerController`，所以游戏内做不了真正的自定义按键，只能用外部小工具补一个 F8。

## 已知限制

- 改过脚本之后**不能**再用预编译缓存 `PrecompiledScript.Cache`，否则启动直接闪退；安装脚本因此把它改名备份。
- 只改变画面布局，不会给另一台电脑发任何数据；对方屏幕仍由对方自己渲染。
- 2026 年 12 月在 Steam 版实测通过。

## 致谢

- 创意来源与原版发布：**Walkerfelipe** —— *No Split Screen - Online Fullscreen*（Nexus Mods `ittakestwo/mods/22`）。本仓库是按公开行为描述独立复刻的实现，因为原文件被 Nexus 自动扫描隔离、无法下载。
- 欢迎提 Issue 反馈问题。

## 许可

MIT，见 [LICENSE](LICENSE)。与 Hazelight Studios / EA 无关。
