"""Regression contracts for the recovery implementation. Not a real GUI test."""
from pathlib import Path
r=Path(__file__).resolve().parents[1]
def read(name): return (r/name).read_text(encoding="utf-8-sig")
w=read("CasterLiveAutomation_Worker.ahk")
g=read("CasterLiveAutomation.ahk")
s=read("CasterLiveAutomation_SessionLib.ahk")
p=read("CasterLiveAutomation_ProcessLib.ahk")
check=w.split("MCheck(*) {",1)[1].split("MManual(request, jobs, now) {",1)[0]
recover=w.split("MRecoverPrior(nextToken) {",1)[1].split("; --- Funzioni",1)[0]
close=w.split("WClose() {",1)[1]
execute=w.split("MExecuteStart(event, steps) {",1)[1].split("MExecuteClose(token) {",1)[0]
checks={
 "error states reach independent START selection": "event := SSelectStart" in check and 'state != "idle" && state != "complete" && !WProcessOpen()' in check,
 "re-evaluate actual calendar after recovery": 'due := SSelectStart' in check and check.index('MRecoverPrior(event["Token"])') < check.index('due := SSelectStart'),
 "no attempt consumed during recovery": "SRecordAttempt" not in recover and execute.index("SRecordAttempt") < execute.index('WExecuteFlow("start"'),
 "stale close never repeats SEND after an extended downtime":  'DateDiff(now, endStamp, "Seconds") <= 900' in check,
 "normal close waits for real process termination": "PWait(handle, 30000)" in close and "WinWaitClose" not in close,
 "forced recovery verifies identity and waits": "WTrackedHandle(true)" in recover and recover.index("WinClose(hwnd)") < recover.index("TerminateProcess") < recover.index("PWait(handle, 10000)"),
 "no SEND re-click or process-name kill in recovery": "WClick(" not in recover and "WExecuteFlow(" not in recover and "ProcessClose(" not in w,
 "same opened process handle validates creation and exact executable": all(x in p for x in ["QueryFullProcessImageNameW", "GetProcessTimes", "PIdentity(handle, expectedPath)", "WaitForSingleObject"]),
 "ledger prevents duplicate starts after later requests": 'IniWrite(A_Now, runtime, "Attempts", token)' in s and 'IniRead(runtime, "Attempts", token, "")' in s,
 "catch-up across midnight and no ended sessions": 'A_Index - 2' in s and 'event["End"] <= now' in s and 'late > catchupSeconds' in s,
 "manual requests only on Worker, checked again": 'IniWrite(flow "|" token' in g and 'MManual(request, jobs, now)' in w and 'Anticipa avvio: programma gia' in w,
 "GUI controls enable by state": 'ready && !opened' in g and 'ready && opened && state = "running"' in g,
 "manual queue expiry checked on both processes": "SManualPending" in g and "now > p[3]" in w,
 "heartbeat independent while worker is busy": "#SingleInstance Ignore" in w and "SetTimer(WHeartbeat, 10000)" in w,
 "regression cases included in CI runner": "tests/session_cases.ahk" in read("scripts/Run-WindowsCalendarTests.ps1"),
}
for name, ok in checks.items():
    print(("PASS" if ok else "FAIL")+": "+name)
assert all(checks.values()), "Session recovery static contracts failed"
