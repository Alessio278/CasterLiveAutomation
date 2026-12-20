; Session selection and durable attempt history shared by GUI and Worker.
SAttempted(runtime, token) {
    return token != "" && (IniRead(runtime, "Attempts", token, "") != ""
        || IniRead(runtime, "Session", "LastAttemptToken", "") = token)
}
SRecordAttempt(runtime, token) {
    older := IniRead(runtime, "Session", "LastAttemptToken", "")
    if older != "" && IniRead(runtime, "Attempts", older, "") = ""
        IniWrite("legacy", runtime, "Attempts", older)
    IniWrite(A_Now, runtime, "Attempts", token)
    IniWrite(token, runtime, "Session", "LastAttemptToken")
}
SCatchupSeconds(config) {
    raw := IniRead(config, "V3", "CatchupMinutes", "15")
    return RegExMatch(raw, "^\d+$") && raw >= 1 && raw <= 120 ? Integer(raw) * 60 : 900
}
SSelectStart(jobs, now, runtime, catchupSeconds, manual := false, futureOnly := false) {
    base := SubStr(now, 1, 8) "000000"
    best := 0
    ; Yesterday covers 23:59 -> 00:00 recovery and active overnight sessions.
    Loop (manual ? 402 : 2) {
        day := DateAdd(base, A_Index - 2, "Days")
        for event in SOccurrencesOnDay(jobs, day) {
            if event["End"] <= now || SAttempted(runtime, event["Token"])
                continue
            late := DateDiff(now, event["Start"], "Seconds")
            if futureOnly && late > 0
                continue
            if !manual && (late < 0 || late > catchupSeconds)
                continue
            if !best || event["Start"] < best["Start"]
                best := event
        }
        if best
            break
    }
    return best
}
SManualPending(config, now := "") {
    if now = ""
        now := A_Now
    request := StrSplit(IniRead(config, "Manual", "Request", ""), "|")
    return request.Length = 4 && RegExMatch(request[3], "^\d{14}$") && now <= request[3]
}
