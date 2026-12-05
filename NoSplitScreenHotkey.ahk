#Requires AutoHotkey v2.0
#SingleInstance Force

; F8（以及鼠标侧键）-> 快速双击鼠标中键
; 用于《双人成行》NoSplitScreen：按一下 = 全屏/分屏切换

*F8::DoubleMiddleClick()
XButton1::DoubleMiddleClick()
XButton2::DoubleMiddleClick()

DoubleMiddleClick() {
    Send "{MButton down}"
    Sleep 60
    Send "{MButton up}"
    Sleep 60
    Send "{MButton down}"
    Sleep 60
    Send "{MButton up}"
    FileAppend FormatTime(, "HH:mm:ss") "  toggle triggered`n", A_ScriptDir "\toggle.log"
}

TrayTip "NoSplitScreen", "按 F8（或鼠标侧键）即可切换全屏/分屏。", 3
