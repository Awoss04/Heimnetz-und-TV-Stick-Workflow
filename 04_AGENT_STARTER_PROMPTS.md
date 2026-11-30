# 04 — Agent Starter-Prompts & Pflicht-Eingangsabfrage

> **Zweck:** Sofortiger Copy-Paste-Einstieg für jeden Kunden-Einsatz. Aktiviert automatisch das **4-Phasen-Modell**, die **Hands-Off-Regel** (Passwort-Schleuse im Browser, kein manuelles Klicken delegieren), **DSGVO-Hygiene** und die **Quick-Select-Balkenansicht**.

---

## 1. Pflicht-Eingangs-Fragestellung (Phase 1 Quick-Select-Balken)

Bei jedem neuen Kunden-Einsatz stellt der Agent **zuerst** diese 6 kompakten Fragen in Balkenansicht, um die Hardware-Umgebung und App-Wünsche ohne Raten zu erfassen:

**Frage 1 — Einsatz-Umfang:**
```text
[A] Nur Heimnetz & WLAN  |  [B] Nur Android TV / Streaming-Stick  |  [C] Komplettpaket (WLAN + TV-Stick)
```

**Frage 2 — Router-Hardware:**
```text
[A] FRITZ!Box (Cable/DSL/Fiber)  |  [B] Telekom Speedport  |  [C] Vodafone Station / Kabelrouter  |  [D] Anderer Router / Mesh-System
```

**Frage 3 — TV- & Streaming-Hardware:**
```text
[A] Xiaomi Mi TV Stick / Mi Box  |  [B] Amazon Fire TV Stick  |  [C] Google Chromecast / Android TV Box  |  [D] Älterer Smart-TV (z. B. Samsung/LG) ohne aktive Apps  |  [E] Kein TV-Gerät im Scope
```

**Frage 4 — Hauptsymptom bei den Kund:innen:**
```text
[A] Langsames WLAN / Abbrüche  |  [B] TV-Stick hängt / zu wenig Speicher  |  [C] Schlechte Reichweite / Störungen  |  [D] Komplett-Check & Optimierung
```

**Frage 5 — Einsatzart & Betriebssystem:**
```text
[A] Vor Ort (macOS Techniker-Mac)  |  [B] Remote-Fernwartung über Windows-PC der Kund:innen  |  [C] Remote-Fernwartung über Mac der Kund:innen
```

**Frage 6 — Werbefreies YouTube (SmartTube, bei TV-/Streaming-Stick im Scope):**
```text
[Ja] SmartTube mitinstallieren  |  [Nein] Ohne SmartTube fortfahren
```

> **Regeln für SmartTube, Remote-Weiche & Session-Cleanup:**  
> - **SmartTube-Regel:** Nur bei **`[Ja]`** wird das aktuelle offizielle `SmartTube`-Release (`armeabi-v7a` aus `yuliskov/SmartTube`) im isolierten Temp-Verzeichnis `/tmp/heimnetz_session_<TIMESTAMP>/` geladen und per `adb install -r` installiert; nach erfolgreicher SmartTube-Installation wird automatisch auch die originale YouTube-App (`com.google.android.youtube.tv`) per `pm uninstall -k --user 0` entfernt und im lokalen Undo-Skript für eine eventuelle Wiederherstellung hinterlegt. Bei **`[Nein]`** wird nichts Zusätzliches installiert.  
> - **Remote-Weiche:** Bei **`[B]`** oder **`[C]`** **nicht** lokal scannen, sondern sofort den **Kopier-Nachrichten-Block für Kund:innen** aus `05_MODUL_REMOTE_EINSATZ.md` ausgeben und am **Remote-STOPP-Gate** anhalten.  
> - **Session-Cleanup:** Temporäre Sitzungsdaten immer unter `/tmp/heimnetz_session_<TIMESTAMP>/` anlegen, Passwörter/Einmalpasswörter **niemals** speichern und den Temp-Ordner am Ende von Phase 4 vollautomatisch löschen + verifizieren.

---

## 2. Kopierfertige Starter-Prompts (Copy & Paste)

### Starter-Prompt `[A]` — Nur Heimnetz & WLAN
```text
Starte einen neuen Kunden-Einsatz im Heimnetz-und-TV-Stick-Workflow (Modus [A]: Nur Heimnetz & WLAN).
Lies zuerst 00_LEITFADEN_ABLAUF.md und 01_MODUL_WLAN_ROUTER.md.
Halte dich strikt an unseren 4-Phasen-Workflow, Hands-Off Execution (Router-Passwort-Schleuse im Browser, keine Klick-Anleitungen delegieren), kompakte Quick-Select-Balkenansicht und DSGVO-Hygiene (keine echten IPs/MACs/SSIDs/Kundendaten speichern).
Beginne direkt mit den 6 Pflicht-Eingangsfragen aus 04_AGENT_STARTER_PROMPTS.md und führe nach meiner Antwort Phase 1 (scripts/wlan_diag.sh vorher bzw. 05_MODUL_REMOTE_EINSATZ.md + Browser-Diagnose) aus.
```

### Starter-Prompt `[B]` — Nur Android TV / Streaming-Stick
```text
Starte einen neuen Kunden-Einsatz im Heimnetz-und-TV-Stick-Workflow (Modus [B]: Nur Android TV / Streaming-Stick).
Lies zuerst 00_LEITFADEN_ABLAUF.md und 02_MODUL_ANDROID_TV_DEBLOAT.md.
Halte dich strikt an unseren 4-Phasen-Workflow, Hands-Off Execution (nur einmalige TV-Popup-Bestätigung bei Bedarf), die Pflicht-Whitelist per Auswahlbalken vor jedem Löschen, dauerhaftes Debloating via pm uninstall -k --user 0 inkl. lokalem Undo-Skript und DSGVO-Hygiene.
Beginne direkt mit den 6 Pflicht-Eingangsfragen aus 04_AGENT_STARTER_PROMPTS.md und ermittle anschließend die Stick-IP vollautomatisch per Subnetz-/Port-5555-Scan (niemals zuerst nach der IP fragen; bei Fernwartung gemäß 05_MODUL_REMOTE_EINSATZ.md).
```

### Starter-Prompt `[C]` — Komplettpaket (WLAN + TV-Stick)
```text
Starte einen neuen Kunden-Einsatz im Heimnetz-und-TV-Stick-Workflow (Modus [C]: Komplettpaket WLAN + TV-Stick).
Lies zuerst 00_LEITFADEN_ABLAUF.md, 01_MODUL_WLAN_ROUTER.md und 02_MODUL_ANDROID_TV_DEBLOAT.md.
Halte dich strikt an unseren 4-Phasen-Workflow, Hands-Off Execution (Browser-Passwort-Schleuse beim Router, einmalige TV-Popup-Bestätigung bei ADB), Pflicht-Whitelist vor dem Debloating, kompakte Quick-Select-Balkenansicht und DSGVO-Hygiene.
Beginne direkt mit den 6 Pflicht-Eingangsfragen aus 04_AGENT_STARTER_PROMPTS.md und arbeite danach erst Teil 1 (WLAN & Router) und anschließend Teil 2 (TV-Stick inkl. automatischer Stick-IP-Erkennung per Port-5555-Scan) bis zum fertigen Vorher/Nachher-Nachweis (03_KUNDEN_NACHWEIS_VORLAGE.md) durch.
```
