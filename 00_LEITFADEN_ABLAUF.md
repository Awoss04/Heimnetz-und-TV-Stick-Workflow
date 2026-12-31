# 00 — Master-Workflow: Heimnetz- & TV-Stick-Optimierung

> **Verbindliche Grundlage:** Es gelten ausschließlich die globalen Regeln unter `~/.gemini/GEMINI.md` sowie die Workspace-Regeln in `../GEMINI.md` (**4-Phasen-Modell**, **STOPP-Pflicht**, **Hands-Off Execution** und **DSGVO-/Privacy-Hygiene**).  
> Gemäß Regel 8 existiert in diesem Workflow-Ordner bewusst **keine** eigene `GEMINI.md`.

---

## Einstieg: Starter-Prompts & Quick-Select-Auswahlbalken

Für den sofortigen Start eines Kundenauftrags siehe **[`04_AGENT_STARTER_PROMPTS.md`](04_AGENT_STARTER_PROMPTS.md)** (inkl. kopierfertiger Starter-Prompts und der 6 Pflicht-Eingangsfragen).

Zu Beginn eines Kundenauftrags wählt die anfragende Person bzw. der/die Techniker:in exakt einen Modus:

```text
[A] Nur Heimnetz & WLAN  |  [B] Nur Android TV / Streaming-Stick  |  [C] Komplettpaket (WLAN + TV-Stick)
```

- **Modus `[A]`:** Führt ausschließlich `01_MODUL_WLAN_ROUTER.md` + `scripts/wlan_diag.sh` + `03_KUNDEN_NACHWEIS_VORLAGE.md` aus.
- **Modus `[B]`:** Führt ausschließlich `02_MODUL_ANDROID_TV_DEBLOAT.md` + `03_KUNDEN_NACHWEIS_VORLAGE.md` aus.
- **Modus `[C]`:** Führt erst **Teil 1 (Heimnetz & WLAN)** sauber zu Ende (stabile Funk- und DNS-Basis) und anschließend **Teil 2 (`02_MODUL_ANDROID_TV_DEBLOAT.md`)** darauf aufbauend aus.
- **Werbefreies YouTube (SmartTube, bei Modus `[B]`/`[C]`):**  
  `[Ja] SmartTube mitinstallieren | [Nein] Ohne SmartTube fortfahren`  
  Nur bei **Ja** wird SmartTube (`armeabi-v7a` aus `yuliskov/SmartTube`) im isolierten Temp-Verzeichnis `/tmp/heimnetz_session_<TIMESTAMP>/` geladen und installiert; bei **Nein** wird nichts Zusätzliches installiert.
- **Automatische Remote-Weiche (bei Frage 5 = `[B]` Remote Windows oder `[C]` Remote macOS):**
  - **Kein lokaler Scan!** Weder `scripts/wlan_diag.sh` noch einen lokalen Subnetz-/ADB-Scan auf dem Rechner der Techniker:innen starten.
  - Sofort als ersten Schritt den fertigen **Kopier-Nachrichten-Block für Kund:innen** aus `05_MODUL_REMOTE_EINSATZ.md` ausgeben (inkl. `https://rustdesk.com/`, Hinweis „ohne Installation direkt starten“ und „ID + Einmalpasswort durchgeben“) und am **Remote-STOPP-Gate** anhalten, bis die Fernwartungs-Verbindung steht.

---

## Verbindlicher 4-Phasen-Ablauf (mit Hands-Off Execution)

### Phase 1 — Analyse & Diagnose (Read-Only)
0. **Isoliertes Session-Verzeichnis anlegen (außerhalb des Repos):**
   - Zu Beginn jeder Sitzung automatisch `/tmp/heimnetz_session_<TIMESTAMP>/` für temporäre Sitzungsdaten (Messlogs, Zwischenergebnisse, temporäre ADB-Tools oder Undo-Skripte) anlegen (`mkdir -p`).
   - **Passwort-Schutz:** Passwörter & Einmalpasswörter (z. B. RustDesk-Einmalpasswort, Router-Passwort) werden **niemals** in Dateien gespeichert, sondern nur flüchtig im laufenden Kontext genutzt bzw. per Passwort-Schleuse eingegeben.
1. **Automatisierte Basis-Messung (macOS):**
   - Skript `./scripts/wlan_diag.sh` im Modus `vorher` ausführen (misst Link-Status, Nachbar-Kanalbelegung, Gateway-Ping, DNS-Latenz via `dig`, Durchsatz & Responsiveness/RPM via `networkQuality -s` sowie Ping unter Last).
   - Alle Ausgaben werden automatisch anonymisiert (keine SSIDs, BSSIDs/MACs oder öffentlichen IPs im Klartext).
2. **Router-Weboberfläche (Hands-Off Passwort-Schleuse):**
   - Der Agent öffnet selbstständig die Router-Oberfläche (z. B. `http://fritz.box` oder `http://<ROUTER_IP>`) im Browser.
   - Ist ein Passwort erforderlich, pausiert der Agent kurz mit:  
     *„Login-Maske ist offen – bitte kurz Passwort eingeben und bestätigen.“*
   - Nach dem **„Weiter“** liest der Agent selbstständig aus: WLAN-Kanäle (2,4 GHz / 5 GHz), Kanalbreite, Radar-/DFS-Ereignisse, DNS-Konfiguration (inkl. DoT), Priorisierungsregeln sowie DOCSIS-/DSL-/Glasfaser-Sync-Pegel und Fehlerzähler.
   - **Ausnahme (explizit übergebene lokale Router-Zugangsdaten):** Übergibt die anfragende Person die lokalen Router-Daten ausdrücklich im Chat (z. B. Foto des Geräteaufklebers mit Aufforderung zum direkten Login), loggt sich der Agent direkt selbstständig ein — **ohne** Passwörter, WLAN-Schlüssel, SSIDs, MACs oder Seriennummern jemals zu speichern oder im Klartext zu loggen.
   - *Regel:* Niemals Passwörter, WLAN-Schlüssel oder Session-Tokens speichern oder loggen.

### Phase 2 — Plan & ⛔ STOPP-Gate
1. **Maßnahmenplan vorlegen:**
   - Vorher-Messwerte tabellarisch gegenüberstellen (Flaschenhälse markieren: z. B. DFS-Radar-Abbrüche, überfüllter 2,4-GHz-Kanal, langsamer Provider-DNS, fehlerhafte „Alle Geräte“-Priorisierung, Bufferbloat).
   - Konkrete Zielwerte & Änderungen aus `01_MODUL_WLAN_ROUTER.md` auflisten.
2. **Kompaktes STOP-Gate:**
   - Vor **jeder** schreibenden oder systemverändernden Aktion am Router ein kurzes 1-Wort-OK einholen:

```text
[Freigabe] Änderungen wie geplant am Router umsetzen  |  [Anpassen] Plan vorher ändern
```

### Phase 3 — Umsetzung (Hands-Off)
- Nach erteilter **Freigabe** setzt der Agent alle freigegebenen Einstellungen selbstständig per Browser-Automation am Router um (keine manuellen Klick-Anleitungen an Kund:innen oder Nutzer:innen delegieren).
- Nach Übernahme der WLAN-/DNS-/Priorisierungs-Einstellungen ca. 60 Sekunden warten, bis sich die Funkmodule stabilisiert haben und Clients neu verbunden sind.

### Phase 4 — Vorher/Nachher-Verifikation & DSGVO-Abschluss
1. **Nachher-Messung:**
   - Identischen Lauf `./scripts/wlan_diag.sh` im Modus `nachher` ausführen.
   - Router-Status im Browser gegenprüfen (gewählte Kanäle aktiv, DoT-Status grün/verbunden, Priorisierung sauber).
2. **Kunden-Nachweis als PDF erstellen (PFLICHT):**
   - Messwerte in `03_KUNDEN_NACHWEIS_VORLAGE.html` (bzw. `03_KUNDEN_NACHWEIS_VORLAGE.md`) übertragen („Schwarz auf Weiß“ inkl. Verständnishilfe, DSGVO-anonymisiert).
   - **Verbindlicher PDF-Export:** Daraus **immer** ein fertiges Kunden-PDF (`Kunden_Nachweis_<DATUM>.pdf`, per `.gitignore` geschützt) über Headless Chrome (`--headless --print-to-pdf --no-pdf-header-footer`) erzeugen, die temporäre HTML-Datei im Session-Ordner danach löschen und den PDF-Pfad verlinken.
   - **Visuelle PDF-Prüfung (Pflicht):** Jede Seite des erzeugten PDFs kurz prüfen (keine verwaisten Überschriften, keine überzählige Leer-/Folgeseite, keine unredigierten Geheimnisse).
3. **DSGVO- & Session-Hygiene (`06_PRIVACY_UND_UEBERGABE.md`):**
   - Im Router ausloggen, Browser-Session schließen.
   - Prüfen, dass im gesamten Workflow-Ordner **keine** echten MAC-Adressen, SSIDs, öffentlichen IPs, Seriennummern, Passwörter oder personenbezogenen Kundendaten verblieben sind.
4. **Automatisches Session-Cleanup & Verifikation (ohne manuelles Nacharbeiten):**
   - Temporäres Sitzungsverzeichnis `/tmp/heimnetz_session_<TIMESTAMP>/` vollautomatisch und gezielt löschen (Dateien einzeln per `rm` + Ordner per `rmdir`, damit kein pauschales `rm -rf` nötig ist).
   - Per Prüfung verifizieren, dass der Ordner nicht mehr existiert (`test ! -d "/tmp/heimnetz_session_<TIMESTAMP>"`) und `git status` im Repo sauber ist.
   - Die rückstandslose Löschung explizit im Abschlussbericht bestätigen.

---

## Modul- & Dateiübersicht

| Datei | Zweck |
|---|---|
| `00_LEITFADEN_ABLAUF.md` | Master-Workflow, Auswahlbalken `[A/B/C]`, 4-Phasen- & Hands-Off-Regeln |
| `01_MODUL_WLAN_ROUTER.md` | Technische Router-Checkliste (2,4 GHz, 5 GHz non-DFS, DoT, Priorisierung, Sync-Pegel) |
| `02_MODUL_ANDROID_TV_DEBLOAT.md` | Android-TV-/Mi-Stick-Modul (ADB-Diagnose, Pflicht-Whitelist, Debloating, Undo-Skript, UI/CEC) |
| `03_KUNDEN_NACHWEIS_VORLAGE.md` | Kundenfertige Vorher/Nachher-Auswertung mit Verständnishilfe (Markdown) |
| `03_KUNDEN_NACHWEIS_VORLAGE.html` | Druckfertige Standalone-HTML-Vorlage für direkten PDF-Export |
| `04_AGENT_STARTER_PROMPTS.md` | Kopierfertige Starter-Prompts & Pflicht-Eingangsabfrage für jeden Kundenauftrag |
| `05_MODUL_REMOTE_EINSATZ.md` | Remote-Einsatz & Fernwartung (RustDesk, Windows-PowerShell, Remote-ADB) |
| `06_PRIVACY_UND_UEBERGABE.md` | Verbindlicher DSGVO- & Privacy-Check vor Abschluss |
| `scripts/wlan_diag.sh` | Ausführbares, anonymisiertes macOS-Diagnoseskript (Vorher/Nachher) |
| `scripts/remote_diag.ps1` | Ausführbares, anonymisiertes Windows-Diagnoseskript (Vorher/Nachher & `-Cleanup`) |
