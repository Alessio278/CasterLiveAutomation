# Migration to CasterLiveAutomation 1.2

## From 1.1 to 1.2

Pause and wait until CasterLive DJ is closed, exit both GUI and Worker, and back up the entire installation folder including all INIs. Never upgrade mid-session: 1.1 did not persist the process creation identity that 1.2 needs before automated actions on an existing process. Install all six matching source files or both matching 1.2 executables, verify the startup shortcut, then resume after checking the settings.

The calendar format is unchanged. The new `[Attempts]` runtime section preserves attempts across manual and automatic START; the prior LastAttemptToken is retained during the first new attempt. `V3.CatchupMinutes` defaults to 15 and is configurable. If rolling back, close Caster, pause and exit both processes, restore the complete pre-update backup; do not combine mismatched GUI/Worker or replay a session already attempted by 1.2.

The Worker does not kill processes launched before its ownership identity was captured. A one-time manual close is required if the 1.1 version left Caster running.


## From 1.0 to 1.1

Pause at the end of a session, exit the GUI and Worker, and back up the installation folder with its INI files. Install the matching 1.1 sources or both 1.1 binaries. If you use the compiled GUI, update the startup shortcut to the new executable.

Existing weekdays and one-off dates load directly. Adding an annual rule saves a month/day token in the same `Dates` field. For example, `2027-12-25|12-25` keeps the one-off and the annual rule. The 1.0 validator rejects yearless tokens. To roll back, stop both 1.1 processes, restore the 1.0 program and the calendar from your pre-upgrade backup, then verify the startup shortcut before resuming.

## Historical upgrade to 1.0

The public version moves from the previous `0.5` pre-release to `1.0` and follows a two-component versioning scheme.

## File names

- Previous source entry point: `CasterLiveAutomation_V5.ahk`.
- Current source entry point: **`CasterLiveAutomation.ahk`**.
- Shared Worker source: `CasterLiveAutomation_Worker.ahk`.
- Shared calendar library: `CasterLiveAutomation_ScheduleLib.ahk`.

The settings, schedule, runtime and log names remain `CasterLiveAutomation_*.ini` / `CasterLiveAutomation_Log.txt`, and continue to be excluded from Git. **Do not delete them** when updating.

## Safe sequence

1. Stop broadcasting and verify SEND manually. Exit all old GUI and Worker processes.
2. Back up the entire installation folder, especially `*.ini` and logs.
3. Extract the new source files together in a separate folder or update the existing folder without destroying user files.
4. Inspect `shell:startup` and `shell:common startup`: remove shortcuts that still point to old `CasterLiveDJ_V5.ahk` or other retired Caster scripts. Start `CasterLiveAutomation.ahk` once to recreate the Windows startup shortcut target. The new app also attempts to remove recognized obsolete startup links when it runs, but it cannot prevent errors triggered by those links **before** its first launch. If the error persists, inspect Task Scheduler for an old Caster task; remove only the outdated task after confirming its command.
5. Review schedules and sequences. The Worker compatibility protocol now reports `1.0`; old Worker instances cannot be reused.
6. Test a complete supervised cycle (including minimized CLOSE) before relying on a schedule.

**Rollback:** stop all V1.0 processes, restore the backed-up folder and settings, check the startup shortcut, and verify SEND before resuming broadcasts. Do not mix V5 and V1.0 Worker processes.

This migration preserves the existing on-disk V3-era INI keys for compatibility; renaming these sections is explicitly out of scope.
