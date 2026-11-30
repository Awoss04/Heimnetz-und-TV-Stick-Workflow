# 07 — Benutzerhandbuch für die praktische Anwendung

> **Zweck:** Kompakter Leitfaden für den schnellen Einsatz im Alltag (vor Ort und remote) — ohne erst alle Technik-Module (`00`–`06`) durchlesen zu müssen.

---

## 1. Vorbereitung in 60 Sekunden (MacBook Air M1)

1. **Einmalig benötigte Tools prüfen/installieren:**
   - **ADB (`android-platform-tools`)** für TV-Stick-Diagnose & Debloating:
     ```bash
     brew install --cask android-platform-tools
     adb version
     ```
   - **RustDesk** (nur für Remote-Einsätze nötig): Auf deinem MacBook Air M1 installieren (`https://rustdesk.com/` oder `brew install --cask rustdesk`). Auf dem Rechner der Kund:innen wird später **nichts** fest installiert, sondern nur der portable Client gestartet.
2. **Workspace in der Antigravity IDE öffnen:**
   - Ordner `Heimnetz-und-TV-Stick-Workflow/` in der Antigravity IDE öffnen.
   - Neuen Chat starten, einen der **3 Prompts** unten kopieren und absenden.
   - Der Agent stellt danach automatisch die **6 kurzen Eingangsfragen** per Auswahlbalken (`[A]`, `[B]`, `[C]`, …), führt dich durch die **Passwort-Schleuse** (Router-Login selbst tippen) bzw. das **STOPP-Gate** und erstellt am Ende den fertigen Vorher/Nachher-Nachweis (`03_KUNDEN_NACHWEIS_VORLAGE.md` / `.html`).

---

## 2. Kopierfertige Anwendungs-Prompts

### Szenario A: Vor Ort (WLAN & TV-Stick)

*Einsatz direkt im selben WLAN vor Ort (Router-Optimierung + TV-Stick-Tuning inkl. automatischer Stick-IP-Suche).*

```text
Starte einen neuen Kunden-Einsatz im Heimnetz-und-TV-Stick-Workflow (Modus [C]: Komplettpaket WLAN + TV-Stick).
Lies zuerst 00_LEITFADEN_ABLAUF.md, 01_MODUL_WLAN_ROUTER.md und 02_MODUL_ANDROID_TV_DEBLOAT.md.
Halte dich strikt an unseren 4-Phasen-Workflow, Hands-Off Execution (Browser-Passwort-Schleuse beim Router, einmalige TV-Popup-Bestätigung bei ADB), Pflicht-Whitelist vor dem Debloating, kompakte Quick-Select-Balkenansicht und DSGVO-Hygiene.
Beginne direkt mit den 6 Pflicht-Eingangsfragen aus 04_AGENT_STARTER_PROMPTS.md und arbeite danach erst Teil 1 (WLAN & Router) und anschließend Teil 2 (TV-Stick inkl. automatischer Stick-IP-Erkennung per Port-5555-Scan) bis zum fertigen Vorher/Nachher-Nachweis (03_KUNDEN_NACHWEIS_VORLAGE.md) durch.
```

---

### Szenario B: Remote / Fernwartung (Windows & macOS)

*Einsatz aus der Ferne über einen Windows-PC oder Mac im Heimnetz der Kund:innen (Brückenkopf-Prinzip via RustDesk).*

```text
Starte einen neuen Remote-Einsatz im Heimnetz-und-TV-Stick-Workflow gemäß 00_LEITFADEN_ABLAUF.md und 05_MODUL_REMOTE_EINSATZ.md.
Halte dich strikt an unseren 4-Phasen-Workflow, Hands-Off Execution (Passwort-Schleuse, kein manuelles Klicken delegieren), kompakte Quick-Select-Balkenansicht und DSGVO-Hygiene.
Beginne mit den 6 Pflicht-Eingangsfragen aus 04_AGENT_STARTER_PROMPTS.md. Sobald bei Frage 5 Remote ([B] Windows oder [C] macOS) gewählt wird, führe keinen lokalen Scan aus, sondern gib sofort den fertigen RustDesk-Kopierblock aus 05_MODUL_REMOTE_EINSATZ.md aus und warte am Remote-STOPP-Gate, bis die Fernwartungs-Verbindung steht.
```

---

### Szenario C: Nur TV-Stick & SmartTube

*Fokus rein auf Android TV / Mi TV Stick / Fire TV: Speicher freimachen, Bloatware reboot-fest entfernen, Animationen beschleunigen und optional werbefreies YouTube (`SmartTube`) installieren.*

```text
Starte einen neuen Kunden-Einsatz im Heimnetz-und-TV-Stick-Workflow (Modus [B]: Nur Android TV / Streaming-Stick).
Lies zuerst 00_LEITFADEN_ABLAUF.md und 02_MODUL_ANDROID_TV_DEBLOAT.md.
Halte dich strikt an unseren 4-Phasen-Workflow, Hands-Off Execution (nur einmalige TV-Popup-Bestätigung bei Bedarf), die Pflicht-Whitelist per Auswahlbalken vor jedem Löschen, dauerhaftes Debloating via pm uninstall -k --user 0 inkl. lokalem Undo-Skript und DSGVO-Hygiene.
Beginne direkt mit den 6 Pflicht-Eingangsfragen aus 04_AGENT_STARTER_PROMPTS.md (inkl. Frage 6 für SmartTube) und ermittle anschließend die Stick-IP vollautomatisch per Subnetz-/Port-5555-Scan (niemals zuerst nach der IP fragen).
```

---

## 3. Notfall- & Undo-Hilfe

### A. Entfernte App wiederherstellen (lokales Undo-Skript)

Jedes Debloating erstellt automatisch ein lokales Wiederherstellungs-Skript unter `./scripts/undo_debloat_<DEVICE_ALIAS>.sh` (durch `.gitignore` vom Git-Tracking ausgeschlossen). Falls eine App doch wieder benötigt wird:

```bash
# Im selben WLAN wie der TV-Stick (USB-/Netzwerk-Debugging kurz aktivieren):
chmod +x ./scripts/undo_debloat_<DEVICE_ALIAS>.sh
./scripts/undo_debloat_<DEVICE_ALIAS>.sh <DEVICE_IP>
```

*Alternativ einzelne App direkt per ADB zurückholen:*
```bash
adb connect <DEVICE_IP>:5555
adb shell cmd package install-existing <paketname>
```

---

### B. 5-Sekunden-USB-TCP-Trick (bei `Connection refused`)

Falls der TV-Stick trotz aktiviertem *USB-Debugging* im WLAN beim `adb connect <DEVICE_IP>:5555` mit `Connection refused` abweist:

1. TV-Stick für **5 Sekunden** direkt an einen freien USB-Port deines MacBooks (oder des Kunden-Rechners) stecken.
2. Im Terminal Port `5555` für WLAN freischalten:
   ```bash
   adb tcpip 5555
   ```
3. TV-Stick wieder an den Fernseher stecken — ab sofort funktioniert `adb connect <DEVICE_IP>:5555` kabellos.
4. Am Einsatz-Ende schließt der Agent das Debugging automatisch wieder (`adb shell settings put global adb_enabled 0`).
