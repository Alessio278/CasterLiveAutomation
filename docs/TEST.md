# V1.2 acceptance checklist - Windows

**Status:** PREPARED, NOT COMPLETED on Windows in this session. Never run these tests on a live broadcast.

## Source/static checks

- [ ] Python source/version/privacy tests pass on the exact commit.
- [ ] `tests/schedule_cases.ahk` runs in AutoHotkey v2 with success.
- [ ] `tests/first_run_schedule_cases.ahk` runs with success.
- [ ] Windows GUI renders correctly at 640x640, maximized, and at 125% DPI.
- [ ] Change UI language among IT, EN, ES, FR without disappearing labels. Advanced dialogs and logs must be recorded as translation limitations.

## Initial setup, schedules, actions

- [ ] Clean install: starts PAUSED with **zero** schedules and no unsafe implicit SEND.
- [ ] Missing/empty button coordinates can be saved, but clicking them is blocked.
- [ ] Defaults: OPEN -> LOGIN -> STOP x3 -> SEND and SEND -> NEXT -> CLOSE.
- [ ] Recurring days, extra dates, overnight intervals and overlap rejection work; no duplicate start for an extra date already covered by weekdays.
- [ ] In each UI language, check Every year, add 25/12, uncheck it and add 25/12/2027. Select Saturday, save, reopen, duplicate (disabled), remove one date, and verify both date types survive as intended.
- [ ] With all three rules selected for Saturday 25/12/2027, confirm one session token, one START and one CLOSE in a supervised test. Confirm a different enabled schedule with overlapping hours is rejected.
- [ ] Select 29/02 directly in annual mode while the current year is a common year.
- [ ] Saved schedules/coordinates survive an update; rollback from a backup is possible.

## Worker and real-window safety

- [ ] A successful START opens CasterLive DJ and clicks the intended controls.
- [ ] A CLOSE scheduled after START correctly toggles SEND, presses NEXT, and closes the window.
- [ ] Repeat with GUI hidden, then Caster minimized to taskbar/tray.
- [ ] Repeat after moving the Caster window on screen and on another monitor, without resizing.
- [ ] A Caster window with invalid 0x0 client geometry produces an error **without desktop clicks**.
- [ ] A resized window or wrong HWND fails closed rather than clicking in the wrong application.
- [ ] Session state is kept across Worker restart; a close/error never causes blind SEND retries.
- [ ] Startup shortcut is updated to the V1.2 source entry point or the compiled GUI EXE.
- [ ] Both GUI and Worker stop correctly; no duplicate old process exists.

### Diagnosing a CI timeout

The Windows runner allows 90 seconds per AHK test. Test entry points send load-time warnings to stdout and syntax errors to stderr. On timeout, the wrapper stops the child and prints captured output before reporting the test path. Check the last phase and any warning or failure above the timeout. The calendar suite checks both the name and timestamp for annual START and overnight CLOSE previews.

## GitHub updates

- [ ] Run `tests/update_cases.ahk` with AutoHotkey v2. It exercises newer/equal/older versions, nonstandard URLs, absent releases and HTTP errors offline.
- [ ] On Windows, check the installed version and manual result in each UI language. Follow the button to the correct repository or version.
- [ ] Start with automatic checks enabled, including tray startup. Verify the panel remains responsive offline. Disable automatic checks, restart, and verify only a manual check makes a request.
- [ ] With a newer stable release, verify one notification for its tag and that the GUI leaves the running Worker and active schedule alone.

## Session independence and early actions (1.2)

- [ ] Run `tests/session_cases.ahk` via the Windows runner: verify prior close_error, midnight recovery, expiry, attempt ledger, early START/end, exact process identity and termination of a dedicated test child only.
- [ ] On a non-broadcast test installation, reproduce a normal-close timeout (e.g. a Caster confirmation dialog); confirm no second SEND and logs identify residual windows. Create a later eligible schedule; confirm normal close retry, forced termination only if required, then one new START. No other process is terminated.
- [ ] Repeat with previous process manually closed: new START needs no forced termination. Repeat with an external/untracked Caster instance: safety blocks termination/clicks and logs why.
- [ ] Verify contiguous sessions and 23:59 -> 00:00 recovery; test default 15-minute window, changed setting and expiration after end.
- [ ] Anticipate START with Caster closed, confirm displayed event/end, original scheduled START does not repeat; early CLOSE only for verified session and original CLOSE does not repeat. Try both while already open/closed, paused, dirty, in-flight, canceled; no unintended action.
- [ ] Confirm latest GUI/Worker protocol and no replacement of the Worker during longer sequences. Check four languages/640x640 window.

## Distribution acceptance

- [ ] The Windows compiler actually produced the GUI and Worker EXEs.
- [ ] The EXE pair works on a clean Windows 10/11 system without a separate AutoHotkey installation.
- [ ] The ZIP contains third-party license notices and no private INI/log.
- [ ] The EXE checksum, tag, commit and VERSION agree.
- [ ] Record which real-world checks were completed for the released build; a stable label and passing CI are not equivalent to supervised CasterLive DJ acceptance.

**Evidence to record:** date, Windows version/DPI, AutoHotkey version, CasterLive DJ version, exact commit, logs with sensitive data redacted, and pass/fail per scenario.
