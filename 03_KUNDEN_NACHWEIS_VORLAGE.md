# 03 — Nachweis für Kund:innen: Heimnetz- & WLAN-Optimierung (Vorher / Nachher)

> **DSGVO-Hinweis:** Keine echten Namen der Kund:innen, Adressen, Passwörter, MAC-Adressen, SSIDs oder öffentlichen IP-Adressen in diese Vorlage eintragen.

**Datum:** `YYYY-MM-DD`  
**Router-Modell:** `<ROUTER_MODELL>` (z. B. FRITZ!Box 6660 / 7590)  
**Umfang:** `[x] Heimnetz & WLAN`  `[ ] TV-Stick` *(bei Bedarf ankreuzen)*

---

## 1. Messwerte Schwarz auf Weiß (Vorher vs. Nachher)

| Messwert | Vorher | Nachher | Veränderung |
|---|---:|---:|---:|
| **Download-Durchsatz** (`networkQuality -s`) | `— Mbit/s` | `— Mbit/s` | `—` |
| **Upload-Durchsatz** (`networkQuality -s`) | `— Mbit/s` | `— Mbit/s` | `—` |
| **Responsiveness / Last-Stabilität (RPM)** | `— RPM` | `— RPM` | `—` |
| **Gateway-Ping (Ruhe / avg)** | `— ms` | `— ms` | `—` |
| **Gateway-Ping (unter Last / max)** | `— ms` | `— ms` | `—` |
| **Paketverlust zum Router** | `— %` | `— %` | `—` |
| **DNS-Antwortzeit (`dig`)** | `— ms` | `— ms` | `—` |
| **2,4-GHz-Kanal & Breite** | `Auto / — MHz` | `Kanal — / 20 MHz` | `—` |
| **5-GHz-Kanal & Breite** | `Auto (DFS?) / — MHz` | `Kanal 36–48 / 80 MHz` | `—` |
| **DNS-Verschlüsselung (DoT)** | `Inaktiv` | `Aktiv (Zertifikat geprüft)` | `Abgesichert` |

---

## 2. Durchgeführte Optimierungen (Kurzprotokoll)

- [ ] **2,4-GHz-Band bereinigt:** Störungsfreien Kanal (`1`, `6` oder `11`) mit `20 MHz` WLAN-Koexistenz gesetzt.
- [ ] **5-GHz-Band stabilisiert:** Festen non-DFS-Kanal (`36–48`) mit `80 MHz` fixiert — keine Radar-Zwangspausen mehr.
- [ ] **DNS & Privatsphäre gehärtet:** Schnellen Resolver (`1.1.1.1` / `9.9.9.9`) mit **DNS over TLS (DoT)** inkl. Zertifikatsprüfung aktiviert.
- [ ] **Priorisierung & Puffer optimiert:** Pauschalregeln („Alle Geräte“) entfernt, Arbeits-/Streaming-Geräte gezielt priorisiert, Leitungspegel geprüft.

---

## 3. Verständnishilfe: Was bedeuten die Werte für Ihren Alltag?

- **WLAN-Durchsatz (Download / Upload in Mbit/s):**  
  Zeigt, wie viele Daten gleichzeitig durch Ihr WLAN passen. Wichtig für 4K-Streaming, große Downloads und Cloud-Backups.
- **Latenz (Ping in ms) & Responsiveness (RPM — *Rounds Per Minute*):**  
  Misst, wie schnell das Netz reagiert, *während* jemand anderes lädt oder streamt. Hohe RPM-Werte (z. B. > 500–1.000) und ein niedriger Last-Ping bedeuten: Videocalls (Teams/Zoom), Online-Gaming und Webseiten bleiben flüssig, ohne zu ruckeln („kein Bufferbloat“).
- **Kanalstabilität (non-DFS 36–48 & 20-MHz-Koexistenz):**  
  Viele Router wählen automatisch sogenannte DFS-Kanäle (ab Kanal 52). Erkennt der Router dort ein Wetter- oder Flugradar, muss er das 5-GHz-WLAN kurz abschalten — Streams brechen ab. Auf den Kanälen **36–48** passiert das nicht; im 2,4-GHz-Band verhindert **20 MHz** Störungen mit Nachbarnetzen.
- **DoT-Verschlüsselung (DNS over TLS):**  
  Normalerweise fragt ein Router unverschlüsselt im Klartext nach Webadressen. Mit **DoT** werden diese Anfragen verschlüsselt und per Zertifikat gegen Manipulation geschützt — schneller und datenschutzfreundlicher.

---

## 4. Android-TV- & Streaming-Stick-Optimierung (Vorher / Nachher)

*(Ausfüllen bei Modus `[B]` oder `[C]`)*

**Geräte-Modell:** `<TV_STICK_MODELL>` (z. B. Xiaomi Mi TV Stick, Android `<VERSION>`)  
**Bestätigte Whitelist:** `<z. B. Prime Video, YouTube, Televizo, Play Store, File Manager>`

| Messwert / Einstellung | Vorher | Nachher | Veränderung |
|---|---:|---:|---:|
| **Freier Speicher (`/data`)** | `— MB` | `— MB` | `—` |
| **Freier Arbeitsspeicher (RAM)** | `— MB` | `— MB` | `—` |
| **Swap-Auslastung** | `— MB` | `— MB` | `—` |
| **Laufende Bloatware-Prozesse** | `—` | `0 (entfernt)` | `Entlastet` |
| **UI-Animationen (`window/transition/animator`)** | `1.0` | `0.0` | `Sofortige Reaktion` |
| **HDMI-CEC (`hdmi_control_enabled`)** | `—` | `1 (Aktiv)` | `Komfortsteuerung` |
| **USB-/Netzwerk-Debugging (nach Abschluss)** | `Aktiv` | `Deaktiviert (0)` | `Abgesichert` |

- **Wiederherstellung (Undo-Skript):** Alle entfernten vorinstallierten Apps wurden nicht unwiderruflich gelöscht, sondern über `pm uninstall -k --user 0` deaktiviert/entfernt; ein lokales Undo-Skript (`undo_debloat_<DEVICE_ALIAS>.sh`) liegt für eine etwaige Einzel-Wiederherstellung bereit.

---

## 5. Hinweise / Nächste Schritte (falls zutreffend)

- `<Keine offenen Punkte / oder z. B. Hinweis auf Leitungsfehler beim Provider / alten Smart-TV vom WLAN getrennt>`
