; Process ownership is tied to exact executable, PID and creation FILETIME.
PIdentity(handle, expectedPath) {
    pathBuf := Buffer(65536, 0), chars := 32768
    if !DllCall("QueryFullProcessImageNameW", "Ptr", handle, "UInt", 0, "Ptr", pathBuf, "UInt*", &chars, "Int")
        return ""
    if StrLower(StrGet(pathBuf, chars, "UTF-16")) != StrLower(expectedPath)
        return ""
    times := Buffer(32, 0)
    if !DllCall("GetProcessTimes", "Ptr", handle, "Ptr", times.Ptr, "Ptr", times.Ptr+8, "Ptr", times.Ptr+16, "Ptr", times.Ptr+24, "Int")
        return ""
    return NumGet(times, 0, "Int64") ""
}
POpenOwned(owned, expectedPath, terminate := false) {
    parts := StrSplit(owned, "|")
    if parts.Length != 2 || !RegExMatch(parts[1], "^\d+$") || !RegExMatch(parts[2], "^\d+$")
        return 0
    handle := DllCall("OpenProcess", "UInt", 0x101000 | (terminate ? 1 : 0), "Int", 0, "UInt", Integer(parts[1]), "Ptr")
    if !handle
        return 0
    if PIdentity(handle, expectedPath) != parts[2] || DllCall("WaitForSingleObject", "Ptr", handle, "UInt", 0, "UInt") != 258 {
        DllCall("CloseHandle", "Ptr", handle)
        return 0
    }
    return handle
}
PCapture(pid, expectedPath) {
    handle := DllCall("OpenProcess", "UInt", 0x101000, "Int", 0, "UInt", pid, "Ptr")
    if !handle
        return ""
    try {
        stamp := PIdentity(handle, expectedPath)
        return stamp = "" ? "" : pid "|" stamp
    } finally {
        DllCall("CloseHandle", "Ptr", handle)
    }
}
; Wait in short sleeps so the independent Worker heartbeat stays alive.
PWait(handle, timeoutMs) {
    deadline := A_TickCount + timeoutMs
    loop {
        result := DllCall("WaitForSingleObject", "Ptr", handle, "UInt", 0, "UInt")
        if result = 0
            return true
        if result != 258 || A_TickCount >= deadline
            return false
        Sleep(100)
    }
}
