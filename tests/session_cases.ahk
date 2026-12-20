#Requires AutoHotkey v2.0
#SingleInstance Off
#Warn VarUnset, StdOut
#Warn Unreachable, StdOut
#Include ..\CasterLiveAutomation_ScheduleLib.ahk
#Include ..\CasterLiveAutomation_SessionLib.ahk
#Include ..\CasterLiveAutomation_ProcessLib.ahk

; The helper is an isolated child of this test, never a real Caster process.
if A_Args.Length && A_Args[1] = "--child" {
    Sleep(60000)
    ExitApp(0)
}
runtime := A_Temp "\cla-session-case-" DllCall("GetCurrentProcessId", "UInt") "-" A_TickCount ".ini"
child := 0, owned := "", exitCode := 0
try {
    FileAppend("[Session]`r`n", runtime, "UTF-16")
    first := Map("Id", "1", "Name", "Prior", "Enabled", "1", "Days", "", "Dates", "2026-12-18",
        "StartTime", "23:59", "EndTime", "02:00")
    first["Dates"] := "2026-12-18|2026-12-19"
    jobs := [first]
    SValidateAll(jobs)
    old := SOccurrence(first, "20261218000000"), newer := SOccurrence(first, "20261219000000")
    IniWrite(old["Token"], runtime, "Session", "LastAttemptToken")
    IniWrite("close_error", runtime, "Session", "Status")
    due := SSelectStart(jobs, "20261220000500", runtime, 900)
    Assert(due && due["Token"] = newer["Token"], "prior close_error cannot suppress next day's START across midnight")
    IniWrite("start_error", runtime, "Session", "Status")
    due := SSelectStart(jobs, "20261220000500", runtime, 900)
    Assert(due && due["Token"] = newer["Token"], "prior start_error cannot suppress distinct next START")
    Assert(!SSelectStart(jobs, "20261220002000", runtime, 900), "do not replay event outside catch-up")
    Assert(!SSelectStart(jobs, "20261220020000", runtime, 7200), "never start ended session")
    early := SSelectStart(jobs, "20261219230000", runtime, 900, true)
    Assert(early && early["Token"] = newer["Token"] && early["End"] = "20261220020000", "manual early start retains scheduled identity and end")
    Assert(!SSelectStart(jobs, "20261219230000", runtime, 900), "automatic start cannot run early")
    SRecordAttempt(runtime, newer["Token"])
    Assert(SAttempted(runtime, old["Token"]), "legacy attempt migrated before overwrite")
    Assert(!SSelectStart(jobs, "20261219235900", runtime, 900), "anticipated START not repeated at original start time")
    ; A third manual attempt must not erase the second one.
    SRecordAttempt(runtime, "3_202612211000")
    Assert(SAttempted(runtime, newer["Token"]), "durable attempt history prevents repeat after a later attempt")
    Assert(SCatchupSeconds(runtime) = 900, "default catch-up 15 min")
    IniWrite("120", runtime, "V3", "CatchupMinutes")
    Assert(SCatchupSeconds(runtime) = 7200, "configured catch-up")
    IniWrite("0", runtime, "V3", "CatchupMinutes")
    Assert(SCatchupSeconds(runtime) = 900, "invalid setting fails back to default")
    IniWrite("start|1_202612192359|20261219230100|20261220020000", runtime, "Manual", "Request")
    Assert(SManualPending(runtime, "20261219230030"), "fresh manual request pending")
    Assert(!SManualPending(runtime, "20261219230101"), "expired manual request not pending")

    ; Same executable with different creation stamp or path must not be trusted.
    self := DllCall("GetCurrentProcessId", "UInt")
    selfIdentity := PCapture(self, A_AhkPath)
    Assert(selfIdentity != "", "capture exact process path and creation time")
    h := POpenOwned(selfIdentity, A_AhkPath)
    Assert(h != 0, "open verified identity")
    DllCall("CloseHandle", "Ptr", h)
    Assert(!POpenOwned(selfIdentity, A_ScriptFullPath), "reject wrong executable path")
    Assert(!POpenOwned(self "|1", A_AhkPath), "reject reused PID / wrong creation stamp")
    Assert(!POpenOwned("", A_AhkPath), "reject untracked process")

    ; Exercise force-close only on the process explicitly launched by this test.
    Run('"' A_AhkPath '" /ErrorStdOut "' A_ScriptFullPath '" --child', , , &child)
    owned := PCapture(child, A_AhkPath)
    Assert(child != self && owned != "", "capture dedicated child process")
    h := POpenOwned(owned, A_AhkPath, true)
    Assert(h != 0, "termination handle for dedicated child")
    try {
        Assert(!PWait(h, 100), "live process is not mistaken for exited process")
        Assert(DllCall("TerminateProcess", "Ptr", h, "UInt", 0, "Int") != 0, "terminate only verified child")
        Assert(PWait(h, 5000), "wait for actual process termination")
    } finally {
        DllCall("CloseHandle", "Ptr", h)
    }
    child := 0
    Assert(!POpenOwned(owned, A_AhkPath), "closed process no longer usable")
    FileAppend("PASS: session and process identity regression cases`n", "*")
} catch Error as e {
    FileAppend("FAIL: " e.Message " line " e.Line "`n", "*")
    exitCode := 1
} finally {
    if child && owned != "" {
        cleanup := POpenOwned(owned, A_AhkPath, true)
        if cleanup {
            DllCall("TerminateProcess", "Ptr", cleanup, "UInt", 1, "Int")
            DllCall("CloseHandle", "Ptr", cleanup)
        }
    }
    if FileExist(runtime)
        FileDelete(runtime)
}
ExitApp(exitCode)
Assert(condition, msg) {
    if !condition
        throw Error(msg)
    FileAppend("PASS: " msg "`n", "*")
}
