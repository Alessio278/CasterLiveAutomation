; GUI only. GitHub's /latest redirect names the published release. A HEAD
; request reads its endpoint without fetching the page or a release asset.
ReleasePage() {
    return "https://github.com/Alessio278/CasterLiveAutomation/releases"
}

ReleaseResult(status, finalUrl, installed) {
    base := ReleasePage()
    if status = 404 || (status = 200 && RTrim(finalUrl, "/") = base)
        return {message: "Release pubblica non trovata.", tag: ""}
    if status != 200
        return {message: "Verifica non riuscita. Riprova più tardi.", tag: ""}
    prefix := base "/tag/"
    tag := SubStr(finalUrl, StrLen(prefix) + 1)
    if SubStr(finalUrl, 1, StrLen(prefix)) != prefix || !RegExMatch(tag, "^v[0-9]+\.[0-9]+\z")
        return {message: "Release non riconosciuta.", tag: ""}
    comparison := VerCompare(SubStr(tag, 2), installed)
    message := comparison > 0 ? "Aggiornamento disponibile" : comparison < 0
        ? "La versione installata è più recente" : "La versione installata è aggiornata"
    return {message: message, tag: tag}
}

StartAutomaticUpdateCheck(*) {
    global gControls
    if gControls["updateAuto"].Value
        CheckRelease()
}

SetAutomaticUpdates(ctrl, *) {
    global gCfg, gUpdate
    try IniWrite(ctrl.Value, gCfg, "Updates", "Automatic")
    catch Error {
        ctrl.Value := !ctrl.Value
        MsgBox(Tr("Impossibile salvare la preferenza."), "CasterLiveAutomation")
        return
    }
    if ctrl.Value
        StartAutomaticUpdateCheck()
    else if IsObject(gUpdate.request) && !gUpdate.manual {
        try gUpdate.request.abort()
        FinishUpdateCheck("Verifica annullata.")
    }
}

CheckRelease(manual := false) {
    global gUpdate
    if IsObject(gUpdate.request)
        return
    gUpdate.manual := manual
    gUpdate.tag := ""
    gUpdate.message := "Ricerca in corso..."
    try {
        req := ComObject("Msxml2.ServerXMLHTTP.6.0")
        gUpdate.request := req
        gUpdate.started := DllCall("GetTickCount64", "UInt64")
        req.setTimeouts(3000, 4000, 4000, 5000)
        req.open("HEAD", ReleasePage() "/latest", true)
        req.setOption(2, 0) ; Require a valid HTTPS certificate.
        req.setRequestHeader("User-Agent", "CasterLiveAutomation")
        req.send()
        SetTimer(PollRelease, 250)
        RenderUpdateStatus()
    } catch Error {
        FinishUpdateCheck("Verifica non riuscita. Riprova più tardi.")
    }
}

PollRelease() {
    global gUpdate, gControls
    req := gUpdate.request
    if !IsObject(req)
        return
    try {
        if req.readyState != 4 {
            if DllCall("GetTickCount64", "UInt64") - gUpdate.started < 20000
                return
            try req.abort()
            FinishUpdateCheck("Verifica non riuscita. Riprova più tardi.")
            return
        }
        result := ReleaseResult(req.status, req.getOption(-1), gControls["version"].Text)
        FinishUpdateCheck(result.message, result.tag)
    } catch Error {
        FinishUpdateCheck("Verifica non riuscita. Riprova più tardi.")
    }
}

FinishUpdateCheck(message, tag := "") {
    global gUpdate, gCfg
    SetTimer(PollRelease, 0)
    gUpdate.request := 0
    gUpdate.message := message
    gUpdate.tag := tag
    gUpdate.checked := A_Now
    RenderUpdateStatus()
    if message = "Aggiornamento disponibile" && !gUpdate.manual {
        if tag != IniRead(gCfg, "Updates", "NotifiedTag", "") {
            try {
                TrayTip(Tr(message) " - " tag, "CasterLiveAutomation")
                IniWrite(tag, gCfg, "Updates", "NotifiedTag")
            }
        }
    }
}

RenderUpdateStatus() {
    global gUpdate, gControls
    gControls["updateInstalled"].Text := Tr("Versione installata") "  " gControls["version"].Text
    gControls["updateResult"].Text := Tr(gUpdate.message) (gUpdate.tag != "" ? " - " gUpdate.tag : "")
    gControls["updateChecked"].Text := gUpdate.checked = "" ? "" : Tr("Ultima verifica") "  " FormatTime(gUpdate.checked, "dd/MM/yyyy HH:mm")
    gControls["updateCheck"].Enabled := !IsObject(gUpdate.request)
}

OpenReleasePage(*) {
    global gUpdate
    url := ReleasePage()
    if gUpdate.tag != ""
        url .= "/tag/" gUpdate.tag
    try Run(url)
    catch Error
        MsgBox(Tr("Impossibile aprire il browser."), "CasterLiveAutomation")
}
