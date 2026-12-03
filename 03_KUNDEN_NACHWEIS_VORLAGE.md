# 03 — Nachweis für Kund:innen: Heimnetz- & TV-Stick-Optimierung (Vorher / Nachher)

> **DSGVO-Hinweis:** Keine echten Namen der Kund:innen, Adressen, Passwörter, MAC-Adressen, SSIDs oder öffentlichen IP-Adressen in diese Vorlage eintragen.

**Datum:** `YYYY-MM-DD`  
**Router-Modell:** `<ROUTER_MODELL>` (z. B. FRITZ!Box / Telekom Speedport)  
**TV-Stick / Gerät:** `<TV_STICK_MODELL>` *(bei Bedarf ausfüllen)*  
**Umfang:** `[x] Heimnetz & WLAN`  `[ ] TV-Stick` *(bei Bedarf ankreuzen)*

---

## Kurzfassung: Was hat sich für Sie spürbar verbessert?

- **Stabileres WLAN ohne plötzliche Abbrüche:** Durch feste, störungsfreie Funkkanäle fallen Streams und Videocalls nicht mehr plötzlich aus.
- **Kein Ruckeln mehr bei gleichzeitiger Nutzung:** Selbst wenn jemand große Dateien hochlädt oder ein Backup läuft, bleibt Ihr Netz reaktionsschnell.
- **Flüssiger TV-Stick mit mehr Speicher:** Unnötige Hintergrund-Apps und Bremsen wurden entfernt — Menüs reagieren sofort, und der Stick nutzt jetzt das schnelle 5-GHz-WLAN.

---

## 1. Heimnetz & WLAN — Vorher vs. Nachher (einfach erklärt)

| Was wurde gemessen? | Vorher | Nachher | Was bedeutet das für Sie im Alltag? |
|---|---:|---:|---|
| **Download-Tempo** *(Wie schnell laden Filme, Updates & Webseiten?)* | `— Mbit/s` | `— Mbit/s` | `z. B. Schnelleres Laden von 4K-Streams und Downloads` |
| **Upload-Tempo** *(Wie schnell senden Sie Fotos, Backups & Video-Bild?)* | `— Mbit/s` | `— Mbit/s` | `z. B. Tariflimit voll erreicht — Videocalls & Cloud-Uploads laufen flüssig` |
| **Reaktionsgeschwindigkeit unter Last** *(RPM — bleibt das Netz flüssig, wenn viel los ist?)* | `— RPM` | `— RPM` | `z. B. Höhere Reaktionsfähigkeit: Webseiten & Calls haken nicht, wenn andere laden` |
| **Antwortzeit zum Router unter Last** *(Verzögerung / „Denkpause“ in Millisekunden)* | `— ms` | `— ms` | `z. B. Niedrigere Verzögerung — deutlich weniger Stocken bei Video-Telefonie` |
| **Paketverlust zum Router** *(Gehen Daten unterwegs verloren?)* | `— %` | `— %` | `0 % = Jedes Datenpaket kommt sauber an` |
| **Webadress-Auflösung (DNS)** *(Wie schnell findet der Router Internetseiten?)* | `— ms` | `— ms` | `Schneller & datenschutzfreundlicher Seitenaufbau` |
| **2,4-GHz-Funkkanal** *(Reichweite & Smart-Home)* | `Auto / — MHz` | `Kanal — / 20 MHz` | `Sauberer Kanal ohne Störungen durch Nachbar-WLANs` |
| **5-GHz-Funkkanal** *(Schnelles WLAN für Laptop & TV)* | `Auto (DFS?) / — MHz` | `Kanal 36–48 / 80 MHz` | `Keine automatischen Radar-Zwangspausen (Abbrüche) mehr` |
| **DNS-Verschlüsselung (DoT)** | `—` | `—` | `Schützt Webadress-Anfragen vor Mitlesen (sofern vom Router unterstützt)` |

---

## 2. Was wurde am Router konkret gemacht?

- [ ] **Nachbar-Störungen im 2,4-GHz-WLAN beseitigt:** Festen, freien Kanal (`1`, `6` oder `11`) mit schmaler `20 MHz`-Einstellung gewählt.
- [ ] **5-GHz-WLAN gegen Abbrüche abgesichert:** Festen Kanal (`36–48`) ohne Radar-Erkennung gewählt — keine plötzlichen Zwangspausen mehr.
- [ ] **Schnelleren Adressdienst (DNS) eingerichtet:** Auf `1.1.1.1` (Cloudflare) bzw. `9.9.9.9` (Quad9) umgestellt (inkl. DoT, sofern unterstützt).
- [ ] **Wichtige Geräte bevorzugt (Priorisierung):** Arbeits-Laptop und TV-Gerät werden bei vollem Netz bevorzugt behandelt.

---

## 3. TV-Stick-Optimierung — Vorher vs. Nachher (einfach erklärt)

*(Ausfüllen bei Modus `[B]` oder `[C]`)*

**Bestätigte Wunsch-Apps (bleiben erhalten):** `<z. B. Prime Video, IPTV-Apps, Play Store>`

| Was wurde optimiert? | Vorher | Nachher | Was bedeutet das für Sie beim Fernsehen? |
|---|---:|---:|---|
| **Freier Speicherplatz auf dem Stick** | `— MB` | `— MB` | `Mehr freier Platz verhindert Abstürze, Ruckler und „Speicher voll“-Meldungen` |
| **Freier Arbeitsspeicher (RAM)** | `— MB` | `— MB` | `Weniger Hintergrund-Ballast = Apps starten schneller` |
| **Ungenutzte / vorinstallierte Apps** | `—` | `Sauber entfernt` | `Kein heimlicher Speicher- und Leistungsverbrauch im Hintergrund` |
| **Menü-Geschwindigkeit (Animationen)** | `Standard (langsam)` | `Sofort (0.0)` | `Die Oberfläche reagiert sofort auf jeden Tastendruck der Fernbedienung` |
| **Fernbedienungs-Komfort (HDMI-CEC)** | `—` | `Aktiv (1)` | `Fernseher & Stick lassen sich bequem mit einer Fernbedienung steuern` |
| **Sicherheits-Schnittstelle (ADB)** | `Für Wartung offen` | `Wieder geschlossen` | `Nach Abschluss wieder sicher abgesperrt — kein Zugriff aus dem Heimnetz möglich` |

- **Sicherheit & Rückgängig-Funktion:** Alle entfernten Apps können bei Bedarf jederzeit über das lokal gespeicherte Wiederherstellungs-Skript (`scripts/undo_debloat_<DEVICE_ALIAS>.sh`) zurückgeholt werden.

---

## 4. Hinweise / Nächste Schritte

- `<Keine offenen Punkte / oder konkrete Empfehlung>`
