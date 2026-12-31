# 02 — Modul: Android-TV- & Streaming-Stick-Optimierung (Debloating & Tuning)

> **Einsatzbereich:** Xiaomi Mi TV Stick (insb. Android TV 9/11), Chromecast mit Google TV, Nvidia Shield, Fire TV / Android-TV-Boxen.  
> **Prinzip:** Erst per `adb` messen, **Pflicht-Whitelist** per Auswahlbalken bestätigen, nach **Freigabe** dauerhaft debloaten (inkl. lokalem Undo-Skript), danach Vorher/Nachher verifizieren und USB-Debugging wieder schließen.

---

## Phase 1 — ADB-Auto-Discovery & Diagnose (Read-Only)

> **Keine IP-Frage an Kund:innen!** Solange der Techniker-Rechner im selben WLAN hängt, ermittelt der Agent das Subnetz und die Stick-IP **immer vollautomatisch selbst**.
> **Einmalige Hardware-Ausnahme (Hands-Off):** Falls am TV-Bildschirm beim ersten `adb connect` das Fenster *„USB-Debugging zulassen?“* erscheint, den Anwender kurz um einmalige Bestätigung per TV-Fernbedienung (*„Immer von diesem Computer zulassen“ → OK*) bitten.

### Schritt 1 — Automatischer Subnetz- & Port-5555-Scan
```bash
# 1. Lokales Subnetz automatisch über Standard-Gateway ermitteln (keine harte IP hinterlegen)
GW_IP=$(route -n get default 2>/dev/null | awk '/gateway:/{print $2}')
SUBNET_PREFIX=$(echo "$GW_IP" | awk -F. '{print $1"."$2"."$3}')

# 2. Subnetz parallel nach offenem ADB-Port 5555 scannen
for i in $(seq 1 254); do
  (nc -z -G 1 "${SUBNET_PREFIX}.${i}" 5555 2>/dev/null && echo "ADB_FOUND:${SUBNET_PREFIX}.${i}") &
done
wait

# 3. Ergänzend mDNS / ARP nach Android-TV-, Xiaomi-, FireTV- oder Chromecast-Geräten prüfen
dns-sd -B _androidtvremote2._tcp local. 2>/dev/null &
sleep 2; kill $! 2>/dev/null || true
```

### Schritt 2 — Fallback-Kette, falls kein offener Port `5555` gefunden wird
1. **3-Klick-Anleitung (falls USB-Debugging noch aus ist):**  
   **Nicht nach der IP fragen**, sondern kurz diese Anleitung für die TV-Fernbedienung ausgeben:
   - *Einstellungen → Geräteeinstellungen → Info* → **7× auf „Build“** drücken (Entwickleroptionen freischalten)
   - *Einstellungen → Geräteeinstellungen → Entwickleroptionen* → **USB-Debugging / Netzwerk-Debugging = Ein**
   - Sobald bestätigt: Schritt 1 (**Port-5555-Scan**) sofort erneut automatisch ausführen.
2. **Router-Geräteliste-Fallback:**  
   Liefern Port `5555` und mDNS nichts, die Stick-IP direkt aus der **Router-Geräteliste** (z. B. FRITZ!Box *Heimnetz → Netzwerk*) auslesen.
3. **5-Sekunden-USB-TCP-Trick (bei `Connection refused` trotz aktivem USB-Debugging):**  
   Weist ein Android-TV-Stick trotz aktiviertem *USB-Debugging* Port `5555` über WLAN noch ab (`Connection refused`), den Stick für **5 Sekunden** an einen freien USB-Port am PC/Mac stecken → `adb tcpip 5555` ausführen → wieder an den TV stecken (danach läuft alles kabellos per `adb connect <DEVICE_IP>:5555`).

### Schritt 3 — ADB-Verbindung & System-Diagnose (Read-Only)
```bash
# 1. Verbindung zum gefundenen Streaming-Stick aufbauen
adb connect <DEVICE_IP>:5555
adb devices

# 2. Modell, Android-Version & RAM/Swap auslesen
adb shell getprop ro.product.model
adb shell getprop ro.build.version.release
adb shell free -m

# 3. Freier interner Speicher (/data)
adb shell df -h /data

# 4. WLAN-Band, RSSI & Link-Rate (anonymisiert)
adb shell dumpsys wifi | grep -E "Link speed|RSSI|Frequency|mWifiInfo" | head -n 10

# 5. Laufende Hintergrundprozesse & vollständige Paketliste
adb shell ps -A -o NAME,RSS | sort -k2 -nr | head -n 25
adb shell pm list packages
adb shell pm list packages -3
```

### Kurze Smart-TV-Umfeldprüfung (falls Stick an älterem TV hängt)
- Läuft der Fernseher selbst noch auf einem veralteten / End-of-Life Smart-TV-System (z. B. altes Tizen, webOS, Android TV < 9)?
  - **Empfehlung:** Alten TV komplett vom WLAN/LAN trennen (Angriffsfläche & Hintergrund-Telemetrie eliminieren) und **ausschließlich** den optimierten Streaming-Stick per HDMI-CEC als Zuspieler nutzen.

---

## Phase 2 — Vollständige Bestandsaufnahme, Kunden-Auswahl & ⛔ STOPP-Gate

> **Goldene Regel (kein eigenmächtiges Handeln):** Erst vollständige Bestandsaufnahme vorlegen, dann anhand unserer Empfehlungen **gemeinsam** entscheiden, was gelöscht und was installiert wird — erst danach handeln!

### 1. Vollständige App-Bestandsaufnahme vorlegen
Nach dem ADB-Scan (Phase 1) erstellt der Agent zuerst eine **komplette, verständliche Übersicht** aller auf dem Stick gefundenen Drittanbieter-, Partner- und Bloatware-Apps (inkl. geschätztem RAM-/Speicherbedarf) mit klarer Empfehlung:
- **Empfehlung `Behalten`:** Zentrale System-/Steuerungs-Apps, genutzte Streaming-/IPTV-Apps sowie Hilfs-Apps wie *File Manager* (falls von IPTV-Apps für lokale Dateien benötigt) oder *Google Play Store*.
- **Empfehlung `Entfernen`:** Hersteller-Telemetrie/Analytics (z. B. `com.miui.tv.analytics`, `tv.alphonso.*`), Werbe-/Empfehlungsdienste (`com.google.android.tvrecommendations`) und ungenutzte vorinstallierte Partner-Apps.

### 2. Zweistufige Kunden-Abfrage (Quick-Select-Balken)
Vor **jeder** Installation oder Deinstallation werden diese zwei Punkte **zwingend** abgefragt:
1. **Was soll gelöscht werden?**  
   Kunde/Techniker wählt anhand der Bestandsaufnahme explizit aus, welche empfohlenen Bloatware-/Partner-Apps entfernt werden dürfen (alle anderen bleiben unangetastet).
2. **Was soll neu installiert werden?**  
   ```text
   Welche Apps sollen zusätzlich installiert werden? (Mehrfachauswahl / Ergänzung)
   [ ] SmartTube (werbefreies YouTube)   [ ] File Manager +   [ ] OttPlayer / IPTV-Player   [ ] Keine weiteren Apps
   ```

### 3. System-Schutzliste (Niemals entfernen)
- System-UI, `com.android.tv.settings`, `com.google.android.tvlauncher` (außer explizit alternativer Launcher gewünscht), Audio/Codec-Dienste, Input-/Remote-Services, `com.google.android.gms`.

### 4. Kompaktes STOP-Gate
Nach Vorlage der konkreten Lösch- und Installationsliste (inkl. Vorher-Werten) das 1-Wort-OK einholen:

```text
[Freigabe] Ausgewählte Apps entfernen (mit Undo-Skript), Wunsch-Apps installieren & UI-/CEC-Tuning ausführen  |  [Anpassen] Liste vorher ändern
```

---

## Phase 3 — Dauerhaftes Debloating, Undo-Skript & Tuning (Hands-Off)

### 1. Lokales Undo-Skript vorab anlegen (ohne Kundendaten, per `.gitignore` geschützt)
> **Warum `pm uninstall -k --user 0` statt `pm disable-user`?**  
> Auf vielen Android-9-TV-Sticks (z. B. Mi TV Stick) werden per `pm disable-user` deaktivierte Hersteller-Apps beim nächsten Neustart automatisch wieder reaktiviert. `pm uninstall -k --user 0 <paketname>` entfernt das Paket sauber für den aktiven Nutzer (`user 0`) und bleibt reboot-fest — lässt sich aber jederzeit per `cmd package install-existing` wiederherstellen.  
> **Speicherort-Regel:** Das Undo-Skript wird lokal für Kund:innen unter `./scripts/undo_debloat_<DEVICE_ALIAS>.sh` (bzw. im Remote-Einsatz zunächst im Session-Ordner und vor dem Cleanup lokal an Kund:innen übergeben) gesichert und durch `.gitignore` automatisch vom Git-Tracking ausgeschlossen.

```bash
# Lokales Undo-Skript initialisieren (keine IPs/MACs/Namen speichern)
UNDO_SCRIPT="./scripts/undo_debloat_<DEVICE_ALIAS>.sh"
cat <<'EOF' > "$UNDO_SCRIPT"
#!/usr/bin/env bash
# Automatisches Undo-Skript für Android-TV-Debloating
# Nutzung: ./undo_debloat_<DEVICE_ALIAS>.sh <DEVICE_IP>
set -u
DEVICE_IP="${1:?Bitte <DEVICE_IP> als Argument übergeben}"
adb connect "${DEVICE_IP}:5555"
EOF
chmod +x "$UNDO_SCRIPT"
```

Für jedes freigegebene Bloatware-Paket `<paketname>`:
```bash
# Paket dauerhaft für user 0 entfernen
adb shell pm uninstall -k --user 0 <paketname>

# Wiederherstellungsbefehl direkt ins Undo-Skript schreiben
echo "adb shell cmd package install-existing <paketname>" >> "$UNDO_SCRIPT"
# (Falls UI/Settings-Pakete nur deaktiviert wurden: adb shell pm enable <paketname>)
```

### 2. Speicher-, UI- & HDMI-CEC-Tuning
```bash
# Alte Caches & Installer-Reste bereinigen
adb shell pm trim-caches 512M
# Optional: manuell abgelegte APK-Installer in /sdcard/Download prüfen & nach Freigabe löschen
adb shell ls -lh /sdcard/Download

# Animationsskalen auf 0.0 setzen (sofort spürbar schnellere Menü-Reaktion)
adb shell settings put global window_animation_scale 0.0
adb shell settings put global transition_animation_scale 0.0
adb shell settings put global animator_duration_scale 0.0

# HDMI-CEC aktivieren (Steuerung & Einschalten über TV/AVR-Fernbedienung)
adb shell settings put global hdmi_control_enabled 1
```

### 3. Optionale App-Installation (nur bei „Ja“): Werbefreies YouTube (SmartTube)
Wurde in der Eingangsabfrage **`[Ja] SmartTube mitinstallieren`** gewählt (bei **`[Nein]`** diesen Schritt komplett überspringen):

```bash
# 1. Isoliertes Temp-Verzeichnis außerhalb des Repos anlegen
SESSION_DIR="/tmp/heimnetz_session_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$SESSION_DIR"

# 2. CPU-Architektur des Sticks automatisch erkennen (armeabi-v7a vs. arm64-v8a)
DEVICE_ABI=$(adb shell getprop ro.product.cpu.abi | tr -d '\r')
case "$DEVICE_ABI" in
  arm64-v8a) TARGET_ABI="arm64-v8a" ;;
  *)         TARGET_ABI="armeabi-v7a" ;;
esac

# 3. Offizielles SmartTube-Release passend zur Stick-Architektur aus yuliskov/SmartTube laden & installieren
APK_URL=$(curl -sL "https://api.github.com/repos/yuliskov/SmartTube/releases/latest" \
  | python3 -c "import sys,json; abi='${TARGET_ABI}'; d=json.load(sys.stdin); print(next(a['browser_download_url'] for a in d['assets'] if a['name'].endswith(f'{abi}.apk')))")
curl -fSL -o "${SESSION_DIR}/SmartTube_${TARGET_ABI}.apk" "$APK_URL"
adb install -r "${SESSION_DIR}/SmartTube_${TARGET_ABI}.apk"

# 4. Kurztest auf dem TV-Bildschirm
adb shell monkey -p org.smarttube.stable 1

# 5. Originale YouTube-App sauber entfernen & im Undo-Skript hinterlegen
adb shell pm uninstall -k --user 0 com.google.android.youtube.tv
echo "adb shell cmd package install-existing com.google.android.youtube.tv" >> "$UNDO_SCRIPT"
```

- **Google-Geräte-Login für eigenen Kanal:** Kund:innen können ihr eigenes YouTube-Konto in SmartTube bequem per **Geräte-Code-Anmeldung** (`youtube.com/activate` auf dem Smartphone) verknüpfen — ohne Passworteingabe auf dem TV-Stick.
- **Browser-Fallback (nur bei ausdrücklichem Browser-Wunsch):** Ausschließlich einen nativen Android-TV-Browser wie **TV Bro** (`truefedex/tv-bro`, `armeabi-v7a`, D-Pad-Steuerung & Leanback-Icon) verwenden — **keine** Smartphone-Browser (wie Brave/Chrome Mobile), da diese auf dem TV-Stick im Hochformat ohne D-Pad-Steuerung nicht bedienbar sind.

### 4. Abschluss-Härtung & Auto-Cleanup (USB-Debugging deaktivieren)
Nach Abschluss der Verifikation (Phase 4) das temporäre Sitzungsverzeichnis restlos löschen und `USB-Debugging` bzw. Netzwerk-ADB auf dem Stick wieder ausschalten, damit Port `5555` im Heimnetz geschlossen ist:
```bash
# Temporäres Sitzungsverzeichnis restlos löschen & Nicht-Existenz prüfen
rm -rf "$SESSION_DIR"
test ! -d "$SESSION_DIR" && echo "TMP_CLEANUP_OK"

# ADB über Netzwerk / Entwickleroptionen sauber schließen
adb shell settings put global adb_enabled 0
adb disconnect
```

---

## Phase 4 — Vorher/Nachher-Verifikation & Vor-Ort-Kaltstart-Abnahme

Vor dem Deaktivieren von `adb_enabled 0` dieselben Kennzahlen wie in Phase 1 erfassen:

```bash
adb shell df -h /data
adb shell free -m
adb shell ps -A -o NAME,RSS | sort -k2 -nr | head -n 20
adb shell settings get global window_animation_scale
adb shell settings get global hdmi_control_enabled
```

### Verbindliche Vor-Ort-Abnahme vor Abfahrt (PFLICHT, insb. bei Kunden ohne PC)
Bevor der Termin beendet und ADB geschlossen wird, gemeinsam am TV-Bildschirm prüfen:
- [ ] **Kaltstart-Test (1× komplett TV Aus → wieder An):** Falls der Stick am TV-USB hängt, 1× komplett stromlos schalten, wieder einschalten und ca. 45 Sekunden warten.
- [ ] **Uhrzeit & SSL:** Systemuhr steht automatisch auf dem aktuellen Jahr (`ntp_server` auf reine IPv4-IP wie `216.239.35.0` + `auto_time = 1` + `captive_portal_mode = 0`, falls Stick stromlos wird).
- [ ] **Wunsch-Apps & Playlists dauerhaft gespeichert:** IPTV-App (inkl. gespeicherter Playlist & laufendem Sender mit Bild/Ton), SmartTube und ggf. File Manager starten auch **nach dem Kaltstart** ohne Datenverlust.

Ergebnisse in `03_KUNDEN_NACHWEIS_VORLAGE.md` (bzw. `03_KUNDEN_NACHWEIS_VORLAGE.html`) eintragen (inkl. Hinweis auf das lokale Undo-Skript) und abschließend den Privacy-Check (`06_PRIVACY_UND_UEBERGABE.md`) durchführen.
