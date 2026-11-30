# 05 — Modul: Remote-Einsatz & Fernwartung (100+ km ohne Anfahrt)

> **Service-Kontext:** IT-Service (`walzvisionary.de`) — vollständige Heimnetz-, Router- und TV-Stick-Optimierung über große Distanz nach dem **Brückenkopf-Prinzip** über einen vorhandenen Windows-PC oder Mac im Heimnetz der Kund:innen.  
> **Prinzip:** 4-Phasen-Modell, Hands-Off-Ausführung, aktive Zustimmung der Kund:innen und rückstandsfreies Aufräumen nach Abschluss.

---

## Schritt 1 — DSGVO-konforme Fernwartungs-Session (RustDesk) & Remote-STOPP-Gate

> **Automatische Remote-Weiche:** Sobald bei Frage 5 **`[B]` (Remote Windows)** oder **`[C]` (Remote macOS)** gewählt wird, führt der Agent **keinen** lokalen Netzwerk- oder ADB-Scan aus. Stattdessen gibt er sofort diesen fertigen Kopier-Block für die Kund:innen aus und wartet am **Remote-STOPP-Gate**.

### Kopier-Nachrichten-Block für Kund:innen (sofort ausgeben)
```text
Für die sichere Fernwartung nutzen wir RustDesk — Sie müssen nichts fest installieren:
1. Öffnen Sie bitte https://rustdesk.com/ und laden Sie die passende Version für Ihren Computer herunter.
2. Starten Sie die Datei direkt (ohne Installation).
3. Nennen Sie mir anschließend kurz Ihre angezeigte ID und das Einmalpasswort und bestätigen Sie gleich die Verbindungsanfrage am Bildschirm.
```

### Remote-STOPP-Gate
```text
[Verbindung steht] RustDesk-Session ist aktiv — Remote-Diagnose starten  |  [Abbrechen] Einsatz pausieren
```

1. **Portabler Client ohne Installation:**
   - Die Kund:innen laden die portable **RustDesk**-Datei herunter (keine dauerhafte Systeminstallation erforderlich).
   - **Hinweis für macOS (`[C]`):** Beim ersten Start unter *Systemeinstellungen → Datenschutz & Sicherheit* kurz **Bildschirmaufnahme** und **Bedienungshilfen** für RustDesk erlauben (spart am Telefon mehrere Minuten).
   - **Hinweis für FRITZ!Box-2FA vorab:** Kund:innen vorab informieren, dass bei Router-Änderungen (z. B. DNS/DoT) ggf. ein kurzer Druck auf die Bestätigungstaste an der FRITZ!Box nötig ist.
2. **Einmalpasswort & aktive Zustimmung:**
   - Die Kund:innen teilen temporäre ID und Einmalpasswort mit und bestätigen die eingehende Verbindungsanfrage aktiv am Bildschirm.
   - Nach Abschluss der Arbeiten wird RustDesk beendet und das Einmalpasswort ist ungültig.
   - *Regel:* ID, Einmalpasswort und Verbindungsdaten **niemals** in Dateien oder Logs speichern — nur flüchtig im laufenden Kontext verwenden.

---

## Schritt 2 — Remote-Diagnose & Router-Zugriff aus der Ferne

### A. Netzwerk- & WLAN-Diagnose direkt vom Endgerät der Kund:innen
- **Auf einem Mac der Kund:innen (`[C]`):** `./scripts/wlan_diag.sh vorher` (bzw. `nachher`) direkt ausführen.
- **Auf einem Windows-PC der Kund:innen (`[B]`):** Das fertige, anonymisierte Skript [`scripts/remote_diag.ps1`](scripts/remote_diag.ps1) im isolierten Temp-Ordner ausführen (misst WLAN-Interface, Gateway-Ping, DNS-Latenz und scannt das `/24`-Subnetz parallel in < 3 Sekunden auf Port `5555`):

```powershell
# Vorher-Messung inkl. automatischem Port-5555-Scan
.\scripts\remote_diag.ps1 -Phase vorher

# Nach Abschluss: temporären Sitzungsordner restlos löschen & verifizieren
.\scripts\remote_diag.ps1 -Cleanup
```

### B. Browser-Zugriff auf den lokalen Router (Passwort- & 2FA-Schleuse)
1. Im Browser auf dem Rechner der Kund:innen die Router-Oberfläche öffnen (`http://fritz.box` oder `http://<ROUTER_IP>`).
2. **Passwort-Schleuse:** Die Kund:innen geben das Router-Passwort selbst ein (niemals diktieren oder speichern).
3. **FRITZ!Box 2FA (Bestätigungstaste):** Bei Änderungen an kritischen Einstellungen (z. B. DNS, DoT, Zugangsdaten) fordert FRITZ!OS ggf. eine Bestätigung per Tastendruck am Router oder per Telefoncode an — kurz Bescheid geben, damit die Kund:innen die Taste am Gerät drücken.
4. Alle Optimierungen aus `01_MODUL_WLAN_ROUTER.md` nach **Freigabe** selbstständig in der offenen Session umsetzen und verifizieren.

---

## Schritt 3 — Remote-ADB für den TV-Stick (mit restlosem Aufräumen)

Falls Modus `[B]` oder `[C]` gewählt wurde, dient der Rechner der Kund:innen temporär als ADB-Brückenkopf im lokalen WLAN:

### 1. Temporäre Google `platform-tools` im isolierten Session-Ordner bereitstellen
- **Windows:** Offizielle `platform-tools` (nur `adb.exe` + DLLs) temporär in `$env:TEMP\heimnetz_session_<TIMESTAMP>\adb` entpacken.
- **macOS:** Offizielle `platform-tools` temporär in `/tmp/heimnetz_session_<TIMESTAMP>/adb` entpacken.

### 2. Verbindung & Optimierung gemäß `02_MODUL_ANDROID_TV_DEBLOAT.md`
```bash
# Im lokalen WLAN der Kund:innen verbinden (einmalige TV-Popup-Bestätigung beachten)
adb connect <DEVICE_IP>:5555
adb devices
```
- **Fallback (falls Port-5555-Scan nichts findet):** Stick-IP direkt aus der **Router-Geräteliste** (z. B. FRITZ!Box *Heimnetz → Netzwerk*) auslesen.
- **5-Sekunden-USB-TCP-Trick (bei `Connection refused`):** Stick für 5 Sekunden an einen freien USB-Port des Kunden-PCs/Macs stecken → `adb tcpip 5555` ausführen → wieder an den TV stecken (danach kabellos weiter).
- **Pflicht-Whitelist** per Quick-Select-Balken mit den Kund:innen abstimmen.
- Nach **Freigabe** dauerhaft debloaten (`pm uninstall -k --user 0 <paketname>`), UI-/CEC-Tuning anwenden und Vorher/Nachher-Werte für `03_KUNDEN_NACHWEIS_VORLAGE.md` erfassen.
- Das erzeugte lokale **Undo-Skript** (`undo_debloat_<DEVICE_ALIAS>.sh` bzw. `.bat`) zunächst im Session-Ordner ablegen und den Kund:innen vor dem Cleanup geordnet übergeben (bzw. bei Bedarf lokal bei den Kund:innen sichern).

### 3. Abschluss-Härtung & restloses Auto-Cleanup
```bash
# 1. USB-/Netzwerk-Debugging auf dem TV-Stick wieder schließen
adb shell settings put global adb_enabled 0
adb disconnect
adb kill-server
```
- **macOS (Techniker- & Kunden-Mac):** `rm -rf "/tmp/heimnetz_session_<TIMESTAMP>"` und Verifikation `test ! -d "/tmp/heimnetz_session_<TIMESTAMP>"`
- **Windows (PowerShell):** `.\scripts\remote_diag.ps1 -Cleanup` (bzw. `Remove-Item -Path "$env:TEMP\heimnetz_session_<TIMESTAMP>" -Recurse -Force` + Verifikation `Test-Path "$env:TEMP\heimnetz_session_<TIMESTAMP>"` = `False`)
- Danach RustDesk-Session sauber beenden und rückstandsloses Löschen im Abschlussbericht bestätigen.
