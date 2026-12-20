# Known limitations - 1.2

- Windows 10/11, interactive user session only; the machine must be awake and unlocked for GUI clicks.
- Automatic recovery may forcibly terminate a previously owned Caster process when a new eligible session is due, with possible loss of unsaved data. An external/untracked instance, access denied, changed executable or launch through a different process cannot be forcibly recovered; close it manually. Upgrade with Caster closed.
- Does not verify whether audio is actually broadcasting. SEND is a toggle and must not be retried blindly.
- A wrong/changed CasterLive DJ UI, DPI setting, resized client area, overlay or permission mismatch can prevent safe clicks.
- Recovery of a minimized/tray-hidden Caster window has not been accepted in a full unattended Windows test for this V1.2.
- Windows startup is a shortcut for the signed-in user, **not a Windows service** and not guaranteed at power-off or while locked.
- A schedule has mandatory start **and** end times; optional end time and independent per-schedule applications/sequences are not implemented.
- The UI provides IT, EN, ES, FR but some advanced dialogs/log entries are still in Italian; full coverage is pending.
- Annual rules use a fixed day and month. Enter movable holidays separately for each year. The next-event preview covers 400 days, so a leap-day event can fall outside it.
- Uses a GUI plus separate Worker; a Windows compiled distribution has **two** executables, not one single process/file.
- Update checks require access to the public GitHub releases page. The GUI recognizes published `vX.Y` tags and opens the release in the browser on request. Downloads and installation are manual. CasterLive DJ API status is not checked.
- Static tests and calendar tests do not replace real CasterLive DJ interaction tests.
