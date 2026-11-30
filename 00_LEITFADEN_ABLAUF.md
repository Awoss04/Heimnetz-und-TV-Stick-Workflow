# 00 — Master-Workflow: Heimnetz- & TV-Stick-Optimierung

> **Verbindliche Grundlage:** Es gelten ausschließlich die globalen Regeln unter `~/.gemini/GEMINI.md` sowie die Workspace-Regeln in `../GEMINI.md` (**4-Phasen-Modell**, **STOPP-Pflicht**, **Hands-Off Execution** und **DSGVO-/Privacy-Hygiene**).  
> Gemäß Regel 8 existiert in diesem Workflow-Ordner bewusst **keine** eigene `GEMINI.md`.

---

## Einstieg: Starter-Prompts & Quick-Select-Auswahlbalken

Für den sofortigen Start eines Kundenauftrags siehe **[`04_AGENT_STARTER_PROMPTS.md`](04_AGENT_STARTER_PROMPTS.md)** (inkl. kopierfertiger Starter-Prompts und der 4 Pflicht-Eingangsfragen).

Zu Beginn eines Kundenauftrags wählt die anfragende Person bzw. der/die Techniker:in exakt einen Modus:

```text
[A] Nur Heimnetz & WLAN  |  [B] Nur Android TV / Streaming-Stick  |  [C] Komplettpaket (WLAN + TV-Stick)
```

- **Modus `[A]`:** Führt ausschließlich `01_MODUL_WLAN_ROUTER.md` + `scripts/wlan_diag.sh` + `03_KUNDEN_NACHWEIS_VORLAGE.md` aus.
- **Modus `[B]`:** Führt ausschließlich `02_MODUL_ANDROID_TV_DEBLOAT.md` + `03_KUNDEN_NACHWEIS_VORLAGE.md` aus.
- **Modus `[C]`:** Führt erst **Teil 1 (Heimnetz & WLAN)** sauber zu Ende (stabile Funk- und DNS-Basis) und anschließend **Teil 2 (`02_MODUL_ANDROID_TV_DEBLOAT.md`)** darauf aufbauend aus.
- **Bei Fernwartung (100+ km ohne Anfahrt):** Ergänzend `05_MODUL_REMOTE_EINSATZ.md` (RustDesk-Brückenkopf, Windows-/macOS-Diagnose, Remote-ADB & Aufräumen) anwenden.

---

## Verbindlicher 4-Phasen-Ablauf (mit Hands-Off Execution)

### Phase 1 — Analyse & Diagnose (Read-Only)
1. **Automatisierte Basis-Messung (macOS):**
   - Skript `./scripts/wlan_diag.sh` im Modus `vorher` ausführen (misst Link-Status, Nachbar-Kanalbelegung, Gateway-Ping, DNS-Latenz via `dig`, Durchsatz & Responsiveness/RPM via `networkQuality -s` sowie Ping unter Last).
   - Alle Ausgaben werden automatisch anonymisiert (keine SSIDs, BSSIDs/MACs oder öffentlichen IPs im Klartext).
2. **Router-Weboberfläche (Hands-Off Passwort-Schleuse):**
   - Der Agent öffnet selbstständig die Router-Oberfläche (z. B. `http://fritz.box` oder `http://<ROUTER_IP>`) im Browser.
   - Ist ein Passwort erforderlich, pausiert der Agent kurz mit:  
     *„Login-Maske ist offen – bitte kurz Passwort eingeben und bestätigen.“*
   - Nach dem **„Weiter“** liest der Agent selbstständig aus: WLAN-Kanäle (2,4 GHz / 5 GHz), Kanalbreite, Radar-/DFS-Ereignisse, DNS-Konfiguration (inkl. DoT), Priorisierungsregeln sowie DOCSIS-/DSL-/Glasfaser-Sync-Pegel und Fehlerzähler.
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
2. **Kunden-Nachweis erstellen:**
   - Messwerte in `03_KUNDEN_NACHWEIS_VORLAGE.md` übertragen („Schwarz auf Weiß“ inkl. Verständnishilfe).
3. **DSGVO- & Session-Hygiene (`02_PRIVACY_UND_UEBERGABE.md`):**
   - Im Router ausloggen, Browser-Session schließen.
   - Prüfen, dass im gesamten Workflow-Ordner **keine** echten MAC-Adressen, SSIDs, öffentlichen IPs, Seriennummern, Passwörter oder personenbezogenen Kundendaten verblieben sind.

---

## Modul- & Dateiübersicht

| Datei | Zweck |
|---|---|
| `00_LEITFADEN_ABLAUF.md` | Master-Workflow, Auswahlbalken `[A/B/C]`, 4-Phasen- & Hands-Off-Regeln |
| `01_MODUL_WLAN_ROUTER.md` | Technische Router-Checkliste (2,4 GHz, 5 GHz non-DFS, DoT, Priorisierung, Sync-Pegel) |
| `02_MODUL_ANDROID_TV_DEBLOAT.md` | Android-TV-/Mi-Stick-Modul (ADB-Diagnose, Pflicht-Whitelist, Debloating, Undo-Skript, UI/CEC) |
| `scripts/wlan_diag.sh` | Ausführbares, anonymisiertes macOS-Diagnoseskript (Vorher/Nachher) |
| `02_PRIVACY_UND_UEBERGABE.md` | Verbindlicher DSGVO- & Privacy-Check vor Abschluss |
| `03_KUNDEN_NACHWEIS_VORLAGE.md` | Kundenfertige Vorher/Nachher-Auswertung mit Verständnishilfe |
| `04_AGENT_STARTER_PROMPTS.md` | Kopierfertige Starter-Prompts & Pflicht-Eingangsabfrage für jeden Kundenauftrag |
| `05_MODUL_REMOTE_EINSATZ.md` | Remote-Einsatz & Fernwartung über 100+ km (RustDesk, Windows-PowerShell, Remote-ADB) |
