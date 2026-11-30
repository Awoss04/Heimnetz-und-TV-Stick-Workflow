# 02 — Privacy-Check & Übergabe an Kund:innen

## Pflicht-Privacy-Check vor Abschluss

Vor dem Speichern eines Berichts oder dem Commit in ein Repository folgende Punkte prüfen:

- [ ] **Keine Passwörter / Keys:** Keine Router-Passwörter, WLAN-PSK/WPA2-Schlüssel, VPN-Tokens oder API-Keys in Dateien oder Logs.
- [ ] **Keine Netzwerk-Identifikatoren:** Öffentliche IP-Adressen, DynDNS-Namen, echte MAC-Adressen und Geräteseriennummern anonymisieren (`<ROUTER_IP>`, `<MAC_REDACTED>`).
- [ ] **Keine personenbezogenen Daten:** Keine vollständigen Namen der Kund:innen, Adressen oder E-Mail-Konten im Workflow-Ordner speichern (DSGVO).
- [ ] **Browser-Session sauber:** Nach Abschluss in der Router-Weboberfläche ausloggen; keine Zugangsdaten im Browser-Profil des Kunden-Workflows hinterlassen.

---

## Vorlage: Vorher-/Nachher-Übergabeprotokoll

| Messwert | Vorher | Nachher | Verbesserung |
|---|---:|---:|---:|
| Ping zum Router (avg) | `— ms` | `— ms` | `—` |
| Ping Internet `1.1.1.1` (avg) | `— ms` | `— ms` | `—` |
| WLAN-Band / Kanal (TV-Stick) | `—` | `—` | `—` |
| Link-Speed TV-Stick | `— Mbit/s` | `— Mbit/s` | `—` |
| Freier Speicher TV-Stick | `— MB` | `— MB` | `—` |
