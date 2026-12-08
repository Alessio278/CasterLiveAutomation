#Requires AutoHotkey v2.0
#Warn VarUnset, StdOut
#Warn Unreachable, StdOut
#Include ..\CasterLiveAutomation_Updates.ahk

; The included GUI functions reference these globals; the pure parser never uses them.
gControls := Map(), gCfg := "", gUpdate := {}

; Exercise exactly the result parser used by the GUI. No network or GUI access.
try {
    base := ReleasePage()
    if base != "https://github.com/Alessio278/CasterLiveAutomation/releases"
        throw Error("Unexpected repository")
    for item in [
        [200, base "/tag/v1.10", "1.9", "Aggiornamento disponibile", "v1.10"],
        [200, base "/tag/v2.0", "1.99", "Aggiornamento disponibile", "v2.0"],
        [200, base "/tag/v1.1", "1.1", "La versione installata è aggiornata", "v1.1"],
        [200, base "/tag/v1.0", "1.1", "La versione installata è più recente", "v1.0"],
        [200, base "/", "1.1", "Release pubblica non trovata.", ""],
        [404, base "/latest", "1.1", "Release pubblica non trovata.", ""],
        [503, base "/latest", "1.1", "Verifica non riuscita. Riprova più tardi.", ""],
        [200, base "/tag/v2.0-rc1", "1.1", "Release non riconosciuta.", ""],
        [200, base "/tag/v2.0/extra", "1.1", "Release non riconosciuta.", ""],
        [200, "https://github.com/other/project/releases/tag/v2.0", "1.1", "Release non riconosciuta.", ""]
    ] {
        result := ReleaseResult(item[1], item[2], item[3])
        if result.message != item[4] || result.tag != item[5]
            throw Error("Unexpected release result for " item[1] " " item[2])
    }
    FileAppend("PASS update result cases`n", "*")
    ExitApp(0)
} catch Error as e {
    FileAppend("FAIL: " e.Message "`n", "**")
    ExitApp(1)
}

Tr(key) {
    return key
}
