# Heimnetz- & TV-Stick-Workflow

Wiederverwendbarer, DSGVO-konformer Standard-Workflow zur strukturierten Diagnose, Optimierung und Vorher/Nachher-Verifikation von **Heimnetzwerken (WLAN & Router)** sowie **Android-TV- & Streaming-Sticks** — ausgelegt für **4-Phasen-Ausführung**, **Hands-Off-Automation** (Terminal, `adb`, Browser-Automation) und saubere Kunden-Dokumentation.

---

## Überblick & Struktur

| Datei | Beschreibung |
|---|---|
| [`00_LEITFADEN_ABLAUF.md`](00_LEITFADEN_ABLAUF.md) | **Master-Workflow** mit Auswahlbalken (`[A] WLAN`, `[B] TV-Stick`, `[C] Komplettpaket`), 4-Phasen-Modell, Hands-Off-Passwort-Schleuse und STOPP-Gates |
| [`01_MODUL_WLAN_ROUTER.md`](01_MODUL_WLAN_ROUTER.md) | **Router- & WLAN-Modul** (2,4 GHz Kanal 1/6/11 + 20-MHz-Koexistenz, 5 GHz non-DFS 36–48 mit 80 MHz, DoT mit Zertifikatsprüfung, Priorisierung, Bufferbloat & Sync-Pegel) |
| [`02_MODUL_ANDROID_TV_DEBLOAT.md`](02_MODUL_ANDROID_TV_DEBLOAT.md) | **Android-TV-/Mi-Stick-Modul** (ADB-Diagnose, Pflicht-Whitelist, reboot-festes Debloating via `pm uninstall -k --user 0`, lokales Undo-Skript, UI-/CEC-Tuning, USB-Debugging-Absicherung) |
| [`03_KUNDEN_NACHWEIS_VORLAGE.md`](03_KUNDEN_NACHWEIS_VORLAGE.md) | **Nachweisvorlage für Kund:innen („Schwarz auf Weiß“)** mit Vorher/Nachher-Tabellen für WLAN & TV-Stick inkl. verständlicher Erklärung |
| [`03_KUNDEN_NACHWEIS_VORLAGE.html`](03_KUNDEN_NACHWEIS_VORLAGE.html) | **Druckfertige Standalone-HTML-Vorlage** (ohne externe CDNs/Fonts) für direkten PDF-Export im Browser |
| [`04_AGENT_STARTER_PROMPTS.md`](04_AGENT_STARTER_PROMPTS.md) | **Einstiegspunkt für Kundenaufträge:** Kopierfertige Starter-Prompts (`[A]`, `[B]`, `[C]`) und 5-teilige Pflicht-Eingangsabfrage in Balkenansicht |
| [`05_MODUL_REMOTE_EINSATZ.md`](05_MODUL_REMOTE_EINSATZ.md) | **Remote-Einsatz (100+ km ohne Anfahrt):** DSGVO-Fernwartung via RustDesk, Windows-PowerShell-Diagnose, Remote-ADB & restloses Aufräumen |
| [`scripts/wlan_diag.sh`](scripts/wlan_diag.sh) | **Anonymisiertes macOS-Diagnoseskript** (`networkQuality -s`, Link-/Umgebungsscan, Gateway-Ping, DNS-Latenz via `dig`, Last-Test ohne Ausgabe von SSIDs/MACs) |
| [`scripts/remote_diag.ps1`](scripts/remote_diag.ps1) | **Anonymisiertes Windows-Diagnoseskript** (`netsh`, Gateway-Ping, DNS-Latenz, paralleler Port-5555-Scan in &lt; 3 s &amp; `-Cleanup`) |
| [`02_PRIVACY_UND_UEBERGABE.md`](02_PRIVACY_UND_UEBERGABE.md) | Verbindliche DSGVO- & Privacy-Checkliste vor Abschluss |

---

## Schnellstart

```bash
# 1. Diagnose-Skript ausführbar machen (einmalig)
chmod +x ./scripts/wlan_diag.sh

# 2. Vorher-Messung am macOS-Client starten (anonymisiert)
./scripts/wlan_diag.sh vorher

# 3. Optimierungen gemäß 00_LEITFADEN_ABLAUF.md nach Freigabe umsetzen

# 4. Nachher-Messung & Kunden-Nachweis ausfüllen
./scripts/wlan_diag.sh nachher
```

---

## Datenschutz & Hygiene

Dieses Repository enthält **ausschließlich** generische Vorlagen, Skripte und Platzhalter (`<ROUTER_IP>`, `<DEVICE_IP>`, `<MAC_REDACTED>`). Lokale Messberichte und generierte `undo_debloat_*.sh`-Skripte werden durch `.gitignore` automatisch ausgeschlossen.
