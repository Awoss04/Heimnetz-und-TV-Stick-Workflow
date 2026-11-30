# 05 — Modul: Remote-Einsatz & Fernwartung (100+ km ohne Anfahrt)

> **Service-Kontext:** IT-Service (`walzvisionary.de`) — vollständige Heimnetz-, Router- und TV-Stick-Optimierung über große Distanz nach dem **Brückenkopf-Prinzip** über einen vorhandenen Windows-PC oder Mac im Heimnetz der Kund:innen.  
> **Prinzip:** 4-Phasen-Modell, Hands-Off-Ausführung, aktive Zustimmung der Kund:innen und rückstandsfreies Aufräumen nach Abschluss.

---

## Schritt 1 — DSGVO-konforme Fernwartungs-Session (RustDesk)

1. **Portabler Client ohne Installation:**
   - Die Kund:innen laden die portable **RustDesk**-Datei herunter (keine dauerhafte Systeminstallation erforderlich).
2. **Einmalpasswort & aktive Zustimmung:**
   - Die Kund:innen teilen temporäre ID und Einmalpasswort mit und bestätigen die eingehende Verbindungsanfrage aktiv am Bildschirm.
   - Nach Abschluss der Arbeiten wird RustDesk beendet und das Einmalpasswort ist ungültig.
   - *Regel:* ID, Einmalpasswort und Verbindungsdaten niemals in Dateien oder Logs speichern.

---

## Schritt 2 — Remote-Diagnose & Router-Zugriff aus der Ferne

### A. Netzwerk- & WLAN-Diagnose direkt vom Endgerät der Kund:innen
- **Auf einem Mac der Kund:innen:** `./scripts/wlan_diag.sh vorher` (bzw. `nachher`) direkt ausführen.
- **Auf einem Windows-PC der Kund:innen (PowerShell-Alternative zu `wlan_diag.sh`):**

```powershell
# 1. WLAN-Schnittstelle, Band, Kanal & Signalstärke (ohne SSID-Speicherung)
netsh wlan show interfaces | Select-String "Funktyp|Kanal|Signal|Empfangsrate|Übertragungsrate"

# 2. Gateway & DNS-Server auslesen
Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4DefaultGateway, DNSServer

# 3. Gateway-Latenz & Paketverlust (10 Pings)
$gw = (Get-NetRoute -DestinationPrefix "0.0.0.0/0" | Sort-Object RouteMetric | Select-Object -First 1).NextHop
Test-Connection -ComputerName $gw -Count 10 | Format-Table Address, ResponseTime

# 4. DNS-Auflösungszeit (System vs. Cloudflare 1.1.1.1 / Quad9 9.9.9.9)
Measure-Command { Resolve-DnsName example.com -QuickTimeout } | Select-Object TotalMilliseconds
Measure-Command { Resolve-DnsName example.com -Server 1.1.1.1 -QuickTimeout } | Select-Object TotalMilliseconds
Measure-Command { Resolve-DnsName example.com -Server 9.9.9.9 -QuickTimeout } | Select-Object TotalMilliseconds
```

### B. Browser-Zugriff auf den lokalen Router (Passwort- & 2FA-Schleuse)
1. Im Browser auf dem Rechner der Kund:innen die Router-Oberfläche öffnen (`http://fritz.box` oder `http://<ROUTER_IP>`).
2. **Passwort-Schleuse:** Die Kund:innen geben das Router-Passwort selbst ein (niemals diktieren oder speichern).
3. **FRITZ!Box 2FA (Bestätigungstaste):** Bei Änderungen an kritischen Einstellungen (z. B. DNS, DoT, Zugangsdaten) fordert FRITZ!OS ggf. eine Bestätigung per Tastendruck am Router oder per Telefoncode an — kurz Bescheid geben, damit die Kund:innen die Taste am Gerät drücken.
4. Alle Optimierungen aus `01_MODUL_WLAN_ROUTER.md` nach **Freigabe** selbstständig in der offenen Session umsetzen und verifizieren.

---

## Schritt 3 — Remote-ADB für den TV-Stick (mit restlosem Aufräumen)

Falls Modus `[B]` oder `[C]` gewählt wurde, dient der Rechner der Kund:innen temporär als ADB-Brückenkopf im lokalen WLAN:

### 1. Temporäre Google `platform-tools` bereitstellen
- **Windows:** Offizielle `platform-tools` (nur `adb.exe` + DLLs) temporär nach `C:\Temp\adb` entpacken.
- **macOS:** Offizielle `platform-tools` temporär nach `/tmp/adb` entpacken.

### 2. Verbindung & Optimierung gemäß `02_MODUL_ANDROID_TV_DEBLOAT.md`
```bash
# Im lokalen WLAN der Kund:innen verbinden (einmalige TV-Popup-Bestätigung beachten)
adb connect <DEVICE_IP>:5555
adb devices
```
- **Pflicht-Whitelist** per Quick-Select-Balken mit den Kund:innen abstimmen.
- Nach **Freigabe** dauerhaft debloaten (`pm uninstall -k --user 0 <paketname>`), UI-/CEC-Tuning anwenden und Vorher/Nachher-Werte für `03_KUNDEN_NACHWEIS_VORLAGE.md` erfassen.
- Das erzeugte lokale **Undo-Skript** (`undo_debloat_<DEVICE_ALIAS>.sh` bzw. `.bat`) den Kund:innen geordnet übergeben.

### 3. Abschluss-Härtung & restloses Löschen
```bash
# 1. USB-/Netzwerk-Debugging auf dem TV-Stick wieder schließen
adb shell settings put global adb_enabled 0
adb disconnect
adb kill-server
```
- **macOS:** `rm -rf /tmp/adb`
- **Windows (PowerShell):** `Remove-Item -Path "C:\Temp\adb" -Recurse -Force`
- Danach RustDesk-Session sauber beenden.
