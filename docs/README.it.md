# CasterLiveAutomation - Italiano

![CasterLiveAutomation](../assets/branding/CasterLiveAutomation-logo.png)

**Versione 1.2**  
**Created by @Alessio278**

[English](../README.md) | [Español](README.es.md) | [Français](README.fr.md)

CasterLiveAutomation automatizza l'avvio e la chiusura di CasterLive DJ su Windows attraverso calendari senza sovrapposizioni e sequenze personalizzabili. È un progetto open source indipendente.

## Funzioni

- Più schedulazioni non sovrapposte con giorni ricorrenti, date extra e intervalli anche 23:00-02:00.
- Sequenze **APRI, CLIC, ATTESA e CHIUDI**. Di default: `APRI -> LOGIN -> STOP x3 -> SEND` e `SEND -> NEXT -> CHIUDI`.
- Pulsanti configurabili e clic controllati rispetto alla finestra, con blocco se la posizione non è affidabile.
- Interfaccia scura, quattro lingue, gestione in area di notifica, log e diagnosi.
- Primo avvio **IN PAUSA e senza schedulazioni**.

## Anticipi e recupero automatico

Con l'automazione attiva e la configurazione salvata, **Anticipa avvio** avvia la prossima sessione disponibile mantenendo l'orario di fine; è possibile solo a programma chiuso. **Anticipa chiusura** termina una sessione attiva verificata. Entrambi chiedono conferma e non ripetono gli eventi originali.

**Recupero** imposta la finestra degli avvii saltati (15 minuti predefiniti, da 1 a 120, mai oltre la fine). Un precedente errore non blocca il prossimo evento: se il processo non esiste più, lo stato viene riconciliato; altrimenti il Worker tenta la chiusura normale e, solo se necessario, termina il processo già identificato per percorso, PID e ora di creazione, senza ripetere SEND. Una terminazione forzata può perdere dati non salvati. Un processo aperto esternamente o non verificabile non viene terminato.

## Date extra annuali

Nell’editor della schedulazione seleziona **Ogni anno**, scegli giorno e mese e premi **Aggiungi**. Per una data singola lascia la casella deselezionata e scegli anche l’anno. Puoi usare soltanto le festività oppure combinarle con i giorni settimanali. Se selezioni tutti i sabati e aggiungi il 25 dicembre, quando Natale cade di sabato parte una sola sessione, con una sola chiusura. Il 29 febbraio vale solo negli anni bisestili. Per una festa mobile, come Pasqua, inserisci la data del singolo anno.

## Aggiornamenti

La scheda **Aggiornamenti** cerca l’ultima release all’avvio e ogni 24 ore, anche con il pannello ridotto nell’area di notifica. Puoi disattivare la ricerca automatica o premere **Cerca ora**. Una notifica segnala una nuova versione. Premi **Apri release su GitHub** per leggere le novità e scaricarla. L’installazione è manuale.

## Avvio

Installa AutoHotkey v2 e CasterLive DJ separatamente; metti i sei sorgenti `.ahk` nella stessa cartella e apri `CasterLiveAutomation.ahk`. Scegli l'eseguibile di Caster, crea un calendario, registra solo i tasti necessari e premi **Riprendi automazione**. Esegui prima un test completo in presenza di un operatore, con trasmissione disattivata.

La compilazione Windows è descritta in [WINDOWS_BUILD.md](WINDOWS_BUILD.md): **non è stato ancora prodotto un EXE verificato** in questa sessione. La pagina di sviluppo è [README in inglese](../README.md).

## Sicurezza e stato

L'utente Windows deve essere collegato e il desktop sbloccato. Se la finestra non può essere identificata in modo sicuro, il programma blocca i clic. Lo stato verde non prova che l'audio sia online. I controlli automatici non sostituiscono una prova sorvegliata con CasterLive DJ. Vedi [TEST.md](TEST.md).

Licenza del codice sorgente: MIT. Il runtime AutoHotkey possiede una propria licenza. Nessun file locale di impostazioni o log deve essere pubblicato. **Created by @Alessio278**.
