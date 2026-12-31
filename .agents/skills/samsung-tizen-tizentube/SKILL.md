---
name: samsung-tizen-tizentube
description: >-
  Erkennt Samsung Smart-TVs (Tizen OS, insb. 2024/2025 One UI / Tizen 9) im
  Heimnetz, aktiviert den Entwicklermodus hands-off per WebSocket-Tastenfolge
  (1-2-3-4-5), installiert TizenBrew + TizenTube (werbefreies YouTube ohne
  Streaming-Stick) über reisxd/TizenBrewInstaller, verifiziert die App per
  REST-API und startet sie direkt auf dem Bildschirm. Aktivieren, sobald ein
  Kunde keinen Android-TV-Stick besitzt und ein Samsung Tizen TV erkannt wird.
---

# Samsung Tizen TV — TizenBrew & TizenTube (ohne Streaming-Stick)

> **Wichtig:** Android-APKs wie `SmartTube` (`yuliskov/SmartTube`) laufen auf Samsung Tizen OS **nicht**. Das werbefreie Pendant ist **TizenTube** (`@foxreis/tizentube`) innerhalb von **TizenBrew** (`TizenBrewNextGeneration`).

## 1. Automatische Erkennung (Phase 1 — Read-Only)
1. Subnetz neben ADB-Port `5555` auch nach Samsung-Ports **`8001` / `8002`** scannen.
2. Geräteinformationen abrufen (keine MACs/SSIDs loggen):
   `curl -sS "http://<TV_IP>:8001/api/v2/"`
   Prüfen: `modelName`, `OS: "Tizen"`, `countryCode`, `Language`, `developerMode`, `developerIP`.
3. Eigene Host-Mac-IP ermitteln: `ipconfig getifaddr en0`.

## 2. Entwicklermodus öffnen (One UI / Tizen 9 / SolarCell-Remote)
1. **Voraussetzung:** Ein kostenloses **Samsung-Konto** muss am TV angemeldet sein (*Einstellungen → Allgemein & Datenschutz → Samsung-Konto*).
2. **Exakter Menüpfad:** `Home` → **Apps** → ganz nach unten zu **„App-Einstellungen“** (*nicht* die normalen TV-Einstellungen).
3. **Hands-Off `1-2-3-4-5` (falls keine `123`-Taste vorhanden):**
   Über TLS-WebSocket (`wss://<TV_IP>:8002/api/v2/channels/samsung.remote.control?name=<base64>`) verbinden, Nutzer drückt am TV 1× **„Zulassen“**, dann `KEY_1`, `KEY_2`, `KEY_3`, `KEY_4`, `KEY_5` (`Cmd: "Click"`, `TypeOfRemote: "SendRemoteKey"`) senden. Token nur flüchtig im isolierten Session-Ordner `/tmp/heimnetz_session_<TIMESTAMP>/` ablegen.
4. Im Popup **Developer Mode = EIN**, **Host PC IP = `<MAC_IP>`** → **OK**.
5. **Echter Kaltstart (Pflicht):** Netzstecker 15–20 s ziehen *oder* Power-Taste ~5 s halten bis zum Samsung-Logo (kurzer Druck ist nur Standby).

## 3. Port-Prüfung & Installation via `reisxd/TizenBrewInstaller`
1. **Vorab prüfen:** Port **`26101`** muss `OPEN` sein (`nc -zv <TV_IP> 26101`). Bei `ADB connection closed.` sofort prüfen, ob `developerIP` mit `<MAC_IP>` übereinstimmt bzw. ein echter Kaltstart erfolgt ist.
2. Aktuelles `TizenBrewInstaller-macos-arm64`-Release aus `reisxd/TizenBrewInstaller` nach `/tmp/heimnetz_session_<TIMESTAMP>/` laden, `chmod +x` + `xattr -dr com.apple.quarantine`, starten (`http://localhost:8091/ui/dist/index.html`).
3. Im Browser TV-IP `<TV_IP>` eintragen → **`Install TizenBrew`**.
4. **Passwort-Schleuse (Tizen 7/8/9):** Samsung-Account-Login im Vordergrund-Tab öffnen; Nutzer meldet sich selbst an (keine Zugangsdaten/Tokens speichern). Warten auf `Certificate creation was successful.` → `Device profile pushed to TV` → `Package installed`.
   *(Hinweis: Ein älteres rotes Banner `ADB connection closed.` bleibt in der UI manchmal statisch stehen.)*

## 4. Pflicht-Verifikation & Hands-Off Direktstart (niemals blind vertrauen!)
1. Installation direkt an der TV-API prüfen:
   `curl -sS "http://<TV_IP>:8001/api/v2/applications/xvvl3S1bvH.TizenBrewStandalone"`
   Erwartung: `"name":"TizenBrewNextGeneration"` (HTTP 200).
2. Direkt auf den Fernsehbildschirm starten:
   `curl -sS -X POST "http://<TV_IP>:8001/api/v2/applications/xvvl3S1bvH.TizenBrewStandalone"`
   Erwartung: `true`.
3. **Warum die App manchmal „fehlt“:** Auf Tizen 9 werden Sideload-Apps nicht automatisch auf der Startseite angeheftet. Sie liegt unter **Home → Apps → Heruntergeladene Apps** als **`TizenBrewNextGeneration`** (Bierkrug-Symbol; lange `OK` drücken → *„Zur Startseite hinzufügen“*). TizenTube startet *in* TizenBrew.

## 5. Abschluss-Härtung & Cleanup
1. Im Entwicklermodus (`Apps → App-Einstellungen → 12345`) **Host PC IP** auf **`127.0.0.1`** umstellen → **OK** → **1× neu starten** (*Developer Mode dabei **EIN** lassen*, sonst startet der lokale TizenBrew-Dienst nicht).
2. Installer-Prozess stoppen und Session-Ordner gezielt löschen (`rm <einzeldateien> && rmdir <ordner>`, kein `rm -rf`).
3. Hinweis im Kunden-Nachweis: Werbefreies YouTube + SponsorBlock ohne Stick; langfristig wartungsärmste Alternative bei späteren Firmware-Änderungen bleibt ein günstiger Android-TV-Stick mit SmartTube.
