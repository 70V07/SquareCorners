#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent(true)
ListLines(false)

global DWMWA_WINDOW_CORNER_PREFERENCE := 33
global DWMWCP_DONOTROUND := 1
global SWP_FLAGS := 0x0017
global WINEVENT_OUTOFCONTEXT := 0
global EVENT_SYSTEM_FOREGROUND := 0x0003
global EVENT_OBJECT_SHOW := 0x8002

global ExcludedClasses := Map(
    "#32770", true,
    "Shell_TrayWnd", true,
    "Progman", true,
    "WorkerW", true,
    "Windows.UI.Core.CoreWindow", true
)

global ExcludedProcesses := Map()
ExcludedProcesses.CaseSense := false
ExcludedProcesses["GoogleDriveFS.exe"] := true

ApplyStyle(hwnd) {
    if !hwnd || !DllCall("user32\IsWindowVisible", "Ptr", hwnd, "Int")
        return

    try {
        className := WinGetClass(hwnd)
    } catch {
        return
    }
    if ExcludedClasses.Has(className)
        return

    try {
        procName := WinGetProcessName(hwnd)
    } catch {
        return
    }
    if ExcludedProcesses.Has(procName)
        return

    DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "Int", DWMWA_WINDOW_CORNER_PREFERENCE, "Int*", DWMWCP_DONOTROUND, "Int", 4)
    DllCall("user32\SetWindowPos", "Ptr", hwnd, "Ptr", 0, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", SWP_FLAGS)
}

WinEventProc(hWinEventHook, eventType, hwnd, idObject, idChild, dwEventThread, dwmsEventTime) {
    if ((idObject & 0xFFFFFFFF) = 0 && (idChild & 0xFFFFFFFF) = 0 && hwnd)
        ApplyStyle(hwnd)
}

global gCb := CallbackCreate(WinEventProc, "F", 7)
global gHookForeground := DllCall("user32\SetWinEventHook", "UInt", EVENT_SYSTEM_FOREGROUND, "UInt", EVENT_SYSTEM_FOREGROUND, "Ptr", 0, "Ptr", gCb, "UInt", 0, "UInt", 0, "UInt", WINEVENT_OUTOFCONTEXT, "Ptr")
global gHookShow := DllCall("user32\SetWinEventHook", "UInt", EVENT_OBJECT_SHOW, "UInt", EVENT_OBJECT_SHOW, "Ptr", 0, "Ptr", gCb, "UInt", 0, "UInt", 0, "UInt", WINEVENT_OUTOFCONTEXT, "Ptr")

OnExit(Cleanup)
Cleanup(*) {
    if gHookForeground
        DllCall("user32\UnhookWinEvent", "Ptr", gHookForeground)
    if gHookShow
        DllCall("user32\UnhookWinEvent", "Ptr", gHookShow)
    if gCb
        CallbackFree(gCb)
}
