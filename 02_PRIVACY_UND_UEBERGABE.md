# 02 — Privacy-Check & Übergabe an Kund:innen

## Pflicht-Privacy-Check vor Abschluss

Vor dem Speichern eines Berichts oder dem Commit in ein Repository folgende Punkte prüfen:

- [ ] **Keine Passwörter / Keys:** Keine Router-Passwörter, WLAN-PSK/WPA2-Schlüssel, RustDesk-Einmalpasswörter, VPN-Tokens oder API-Keys in Dateien oder Logs — ausschließlich flüchtig im laufenden Kontext / per Passwort-Schleuse nutzen.
- [ ] **Keine Netzwerk-Identifikatoren:** Öffentliche IP-Adressen, DynDNS-Namen, echte MAC-Adressen und Geräteseriennummern anonymisieren (`<ROUTER_IP>`, `<MAC_REDACTED>`).
- [ ] **Keine personenbezogenen Daten:** Keine vollständigen Namen der Kund:innen, Adressen oder E-Mail-Konten im Workflow-Ordner speichern (DSGVO).
- [ ] **Browser-Session sauber:** Nach Abschluss in der Router-Weboberfläche ausloggen; keine Zugangsdaten im Browser-Profil des Kunden-Workflows hinterlassen.
- [ ] **Isoliertes Temp-Verzeichnis & Auto-Cleanup:** Alle temporären Sitzungsdaten (Messlogs, Zwischenergebnisse, temporäre ADB-Tools, Undo-Skripte) ausschließlich unter `/tmp/heimnetz_session_<TIMESTAMP>/` ablegen, am Ende von Phase 4 automatisch mit `rm -rf` löschen, Nicht-Existenz (`test ! -d`) + sauberen `git status` verifizieren und im Abschlussbericht bestätigen.

---

## Vorlage: Vorher-/Nachher-Übergabeprotokoll

| Messwert | Vorher | Nachher | Verbesserung |
|---|---:|---:|---:|
| Ping zum Router (avg) | `— ms` | `— ms` | `—` |
| Ping Internet `1.1.1.1` (avg) | `— ms` | `— ms` | `—` |
| WLAN-Band / Kanal (TV-Stick) | `—` | `—` | `—` |
| Link-Speed TV-Stick | `— Mbit/s` | `— Mbit/s` | `—` |
| Freier Speicher TV-Stick | `— MB` | `— MB` | `—` |
