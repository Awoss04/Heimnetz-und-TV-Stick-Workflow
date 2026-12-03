# 06 — Privacy-Check & Übergabe an Kund:innen

## Pflicht-Privacy-Check vor Abschluss

Vor dem Speichern eines Berichts oder dem Commit in ein Repository folgende Punkte prüfen:

- [ ] **Keine Passwörter / Keys:** Keine Router-Passwörter, WLAN-PSK/WPA2-Schlüssel, RustDesk-Einmalpasswörter, VPN-Tokens oder API-Keys in Dateien oder Logs — ausschließlich flüchtig im laufenden Kontext / per Passwort-Schleuse nutzen.
- [ ] **Keine Netzwerk-Identifikatoren:** Öffentliche IP-Adressen, DynDNS-Namen, echte MAC-Adressen und Geräteseriennummern anonymisieren (`<ROUTER_IP>`, `<MAC_REDACTED>`).
- [ ] **Keine personenbezogenen Daten:** Keine vollständigen Namen der Kund:innen, Adressen oder E-Mail-Konten im Workflow-Ordner speichern (DSGVO).
- [ ] **Browser-Session sauber:** Nach Abschluss in der Router-Weboberfläche ausloggen; keine Zugangsdaten im Browser-Profil des Kunden-Workflows hinterlassen.
- [ ] **Isoliertes Temp-Verzeichnis & Auto-Cleanup:** Alle temporären Sitzungsdaten (Messlogs, Zwischenergebnisse, temporäre ADB-Tools) ausschließlich unter `/tmp/heimnetz_session_<TIMESTAMP>/` (bzw. `$env:TEMP\heimnetz_session_<TIMESTAMP>` unter Windows) ablegen, am Ende von Phase 4 automatisch mit `rm -rf` / `Remove-Item` löschen, Nicht-Existenz (`test ! -d` / `Test-Path`) + sauberen `git status` verifizieren und im Abschlussbericht bestätigen.

---

## Übergabe an Kund:innen („Schwarz auf Weiß“ — PDF ist Pflicht)

Für die strukturierte Vorher-/Nachher-Auswertung inklusive verständlicher Alltagserklärungen stehen zwei synchronisierte Vorlagen bereit:

- **Markdown-Vorlage:** [`03_KUNDEN_NACHWEIS_VORLAGE.md`](03_KUNDEN_NACHWEIS_VORLAGE.md)
- **Druckfertige Standalone-HTML-Vorlage (Basis für den Pflicht-PDF-Export):** [`03_KUNDEN_NACHWEIS_VORLAGE.html`](03_KUNDEN_NACHWEIS_VORLAGE.html)
- **Pflicht-PDF:** Bei **jedem** Abschluss zwingend ein anonymisiertes `Kunden_Nachweis_<DATUM>.pdf` (per Headless Chrome `--print-to-pdf` aus der HTML-Vorlage) erzeugen und übergeben (`*nachweis*.pdf` / `*Nachweis*.pdf` sind in `.gitignore` ausgeschlossen).
