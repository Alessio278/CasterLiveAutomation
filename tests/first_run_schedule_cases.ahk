#Requires AutoHotkey v2.0
#Warn VarUnset, StdOut
#Warn Unreachable, StdOut
#Include ..\CasterLiveAutomation_ScheduleLib.ahk

; Test senza aprire CasterLive DJ e senza toccare configurazioni reali.
folder := A_Temp "\CasterLiveAutomation_Test_" A_TickCount
path := folder "\CasterLiveAutomation_Schedules.ini"
try {
    DirCreate(folder)
    if !SEnsureEmptySchedules(path)
        throw Error("Un calendario nuovo deve essere creato")
    if !FileExist(path) || SReadAll(path).Length != 0
        throw Error("Calendario iniziale non vuoto")
    if SEnsureEmptySchedules(path)
        throw Error("Non deve ricreare un calendario esistente")
    sample := SDefaultSchedule()
    SWriteAll(path, [sample])
    if SEnsureEmptySchedules(path)
        throw Error("Un calendario salvato non va sovrascritto")
    jobs := SReadAll(path)
    if jobs.Length != 1 || jobs[1]["Name"] != sample["Name"]
        throw Error("La schedulazione esistente e' stata alterata")
    ; Read an unchanged 1.0 calendar, then round-trip mixed date types.
    IniWrite("2027-12-25", path, "Job_1", "Dates")
    jobs := SReadAll(path)
    SValidateAll(jobs)
    if jobs[1]["Dates"] != "2027-12-25"
        throw Error("Legacy date changed on read")
    jobs[1]["Dates"] .= "|12-25|02-29"
    SWriteAll(path, jobs)
    if SReadAll(path)[1]["Dates"] != "2027-12-25|12-25|02-29"
        throw Error("Mixed date rules lost after save")
    if SReadAll(path ".bak")[1]["Dates"] != "2027-12-25"
        throw Error("Previous calendar missing from backup")
    FileAppend("PASS first run schedule logic`n", "*")
} catch Error as e {
    FileAppend("FAIL: " e.Message " (line " e.Line ")`n", "**")
    ExitApp(1)
} finally {
    try FileDelete(path)
    try FileDelete(path ".bak")
    try DirDelete(folder)
}
ExitApp(0)
