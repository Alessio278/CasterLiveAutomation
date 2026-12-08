#Requires AutoHotkey v2.0
#Warn VarUnset, StdOut
#Warn Unreachable, StdOut
#Include ..\CasterLiveAutomation_ScheduleLib.ahk

; Test senza accesso a CasterLive DJ: eseguibile con AutoHotkey v2 su Windows.
try {
    FileAppend("Checking weekly rules and overnight conflicts`n", "*")
    friday := Map("Id", "1", "Name", "Venerdi notte", "Enabled", "1", "StartTime", "23:00",
        "EndTime", "02:00", "Days", "Friday", "Dates", "")
    saturday := Map("Id", "2", "Name", "Sabato notte", "Enabled", "1", "StartTime", "23:00",
        "EndTime", "02:00", "Days", "Saturday", "Dates", "")
    SValidateAll([friday, saturday])
    Assert(SOccurrence(friday, "20261106000000")["End"] = "20261107020000", "Friday overnight")
    Assert(SAllowed(friday, "20261106000000"), "Friday allowed")
    Assert(!SAllowed(friday, "20261107000000"), "Saturday not allowed")

    ; Conflitto vero: sabato 01:00 durante una sessione iniziata venerdi 23:00.
    overlap := Map("Id", "3", "Name", "Sabato mattina", "Enabled", "1", "StartTime", "01:00",
        "EndTime", "03:00", "Days", "Saturday", "Dates", "")
    AssertConflicts([friday, overlap], "overnight vs next-day morning")

    ; Intervalli che si toccano a 02:00 non si sovrappongono.
    overlap["StartTime"] := "02:00"
    overlap["EndTime"] := "04:00"
    SValidateAll([friday, overlap])

    ; Una schedulazione disabilitata non genera conflitti.
    overlap["StartTime"] := "01:00"
    overlap["Enabled"] := "0"
    SValidateAll([friday, overlap])

    ; Eccezione 31 dicembre che attraversa il capodanno.
    special := Map("Id", "4", "Name", "Capodanno", "Enabled", "1", "StartTime", "23:00",
        "EndTime", "02:00", "Days", "", "Dates", "2026-12-31")
    Assert(SOccurrence(special, "20261231000000")["End"] = "20270101020000", "New Year end")
    conflictSpecial := Map("Id", "5", "Name", "01 gennaio", "Enabled", "1", "StartTime", "01:00",
        "EndTime", "03:00", "Days", "", "Dates", "2027-01-01")
    AssertConflicts([special, conflictSpecial], "extra date cross-year")

    ; La stessa data presente anche tra i ricorrenti deve valere una sola volta.
    friday["Dates"] := "2026-11-06"
    SValidateAll([friday])
    ; Christmas 2027 is a Saturday. The Worker consumes this exact occurrence list.
    holiday := saturday.Clone()
    holiday["Dates"] := "12-25|2027-12-25"
    SValidateAll([holiday])
    other := friday.Clone()
    other["StartTime"] := "08:00"
    other["EndTime"] := "09:00"
    SValidateAll([holiday, other])
    events := SOccurrencesOnDay([holiday], "20271225000000")
    Assert(events.Length = 1 && events[1]["Token"] = "2_202712252300", "one start for three matching rules")
    Assert(events[1]["End"] = "20271226020000", "one overnight close")
    holiday["Days"] := ""
    Assert(SAllowed(holiday, "20281225000000"), "annual date repeats on Monday")
    Assert(!SAllowed(holiday, "20281224000000"), "annual date has no adjacent start")
    FileAppend("Checking annual START and overnight CLOSE previews`n", "*")
    Assert(SNextEvent([holiday], "20281224230000", 2) = "AVVIO · Sabato notte · 25/12/2028 23:00",
        "annual preview uses the occurrence name")
    Assert(SNextEvent([holiday], "20281226010000", 2) = "CHIUSURA · Sabato notte · 26/12/2028 02:00",
        "overnight preview uses yesterday's occurrence name")

    FileAppend("Checking annual conflicts and leap dates`n", "*")
    special["Dates"] := "12-31"
    conflictSpecial["Dates"] := "01-01"
    AssertConflicts([special, conflictSpecial], "annual cross-year overnight")
    conflictSpecial["StartTime"] := "02:00"
    SValidateAll([special, conflictSpecial])
    conflictSpecial["StartTime"] := "01:00"
    conflictSpecial["Dates"] := "2150-01-01"
    AssertConflicts([special, conflictSpecial], "annual vs distant one-off")
    conflictSpecial["Dates"] := "2150-01-02"
    SValidateAll([special, conflictSpecial])
    conflictSpecial["Dates"] := ""
    conflictSpecial["Days"] := "Friday"
    AssertConflicts([special, conflictSpecial], "annual overnight vs recurring weekday")
    special["Dates"] := "02-29"
    for weekday in SWeekdays() {
        conflictSpecial["Days"] := weekday
        AssertConflicts([special, conflictSpecial], "leap day overnight vs " weekday)
    }
    conflictSpecial["Days"] := ""
    conflictSpecial["Dates"] := "03-01"
    AssertConflicts([special, conflictSpecial], "leap day into March")
    special["Dates"] := "02-28"
    AssertConflicts([special, conflictSpecial], "common-year February into March")
    conflictSpecial["Dates"] := "2028-03-01"
    SValidateAll([special, conflictSpecial])
    special["Dates"] := "02-29"
    Assert(SAllowed(special, "20280229000000"), "leap day allowed")
    Assert(!SAllowed(special, "21000301000000") && !SAllowed(special, "21000228000000"), "no substitute in 2100")
    conflictSpecial["Enabled"] := "0"
    SValidateAll([special, conflictSpecial])
    for invalid in ["02-30", "04-31", "00-25", "13-01", "2-29", "25/12", "2027-02-29", "12-25|12-25"] {
        special["Dates"] := invalid
        rejected := false
        try SValidJob(special)
        catch Error as e
            rejected := InStr(e.Message, "Data ")
        Assert(rejected, "invalid or duplicate date accepted: " invalid)
    }
    FileAppend("PASS schedule logic`n", "*")
    ExitApp(0)
} catch Error as e {
    FileAppend("FAIL: " e.Message " (line " e.Line ")`n", "**")
    ExitApp(1)
}
Assert(value, message) {
    if !value
        throw Error(message)
}
AssertConflicts(jobs, label) {
    conflict := false
    try SValidateAll(jobs)
    catch Error as e
        conflict := InStr(e.Message, "Intervalli sovrapposti:")
    Assert(conflict, "Conflitto non rilevato: " label)
}
