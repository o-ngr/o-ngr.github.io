
#Requires AutoHotkey v2.0
#SingleInstance Force

global MouseMode := false
global ToggleHeld := false

; モード切替の監視
SetTimer(CheckToggle, 10)

; 左 + 右 + 上 の同時押しを検出
CheckToggle() {
    global MouseMode, ToggleHeld

    chord := GetKeyState("Left", "P")
          && GetKeyState("Right", "P")
          && GetKeyState("Up", "P")

    if (chord && !ToggleHeld) {
        ToggleHeld := true
        MouseMode := !MouseMode

        SetTimer(MoveMouse, MouseMode ? 10 : 0)

        ToolTip(MouseMode ? "MOUSE MODE: ON" : "MOUSE MODE: OFF")
        SetTimer(() => ToolTip(), -1000)
    }

    if (!chord)
        ToggleHeld := false
}

; マウス移動処理
MoveMouse() {
    global MouseMode

    if (!MouseMode)
        return

    ; モード切替中は移動しない
    if (GetKeyState("Left", "P")
        && GetKeyState("Right", "P")
        && GetKeyState("Up", "P"))
        return

    x := GetKeyState("Right", "P") - GetKeyState("Left", "P")
    y := GetKeyState("Down", "P") - GetKeyState("Up", "P")

    if (x = 0 && y = 0)
        return

    ; Shiftで低速移動
    speed := GetKeyState("Shift", "P") ? 4 : 12

    ; 斜め移動の速度補正
    if (x != 0 && y != 0) {
        x *= 0.7071
        y *= 0.7071
    }

    MouseMove(Round(x * speed), Round(y * speed), 0, "R")
}

; マウスモード中は十字キーを通常入力させない
#HotIf MouseMode

*Up::return
*Down::return
*Left::return
*Right::return

; クリック操作
Enter::Click()
Backspace::Click("Right")

#HotIf
