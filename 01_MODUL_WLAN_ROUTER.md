# 01 — Modul: Heimnetz & WLAN-Router-Optimierung

> **Einsatzbereich:** FRITZ!Box (OS 7.x / 8.x) sowie gängige Provider- und Mesh-Router (Telekom Speedport, Vodafone Station, TP-Link, Asus, UniFi).  
> **Prinzip:** Erst messen (`scripts/wlan_diag.sh`), dann im Browser prüfen, nach **Freigabe** gezielt umstellen, danach verifizieren.

---

## 1. Vorher-Diagnose (Phase 1)

```bash
# Ausführbar machen (einmalig)
chmod +x ./scripts/wlan_diag.sh

# Vorher-Messung starten (anonymisiert)
./scripts/wlan_diag.sh vorher
```

Im Router-Interface (nach Passwort-Schleuse) zusätzlich prüfen:
- **System / Ereignisse (WLAN):** Gab es Radar-Erkennungen (DFS-Wechsel) oder häufige An-/Abmeldungen?
- **WLAN / Funkkanal:** Welche Kanäle sind aktuell automatisch gewählt, und wie stark sind Nachbarnetze?
- **Internet / Zugangsdaten / DNS-Server:** Nutzt der Router noch den langsamen Provider-DNS ohne Verschlüsselung?
- **Internet / Filter / Priorisierung:** Steht fälschlich „Alle Geräte“ oder eine veraltete Regel in *Echtzeitanwendungen* / *Priorisierte Anwendungen*?
- **Internet / Kabel- bzw. DSL-/Glasfaser-Informationen:** Liegen Sync-Werte unter Tarif, oder gibt es unkorrigierbare Fehler (CRC / nicht korrigierbare Fehler)?

---

## 2. Technische Optimierungs-Checkliste (Phase 2 & 3)

### A. 2,4-GHz-Frequenzband (Reichweite & Smart-Home)
- [ ] **Störungsarmen Kanal wählen:** Ausschließlich **Kanal 1, 6 oder 11** verwenden (überlappungsfreie Kanäle). Niemals Zwischenkanäle wie 2, 3, 4, 8 oder 9 fest einstellen.
- [ ] **WLAN-Koexistenz aktivieren (20 MHz):** In dicht besiedelten Umgebungen **20 MHz Kanalbreite** erzwingen (bei FRITZ!Box: *„WLAN-Koexistenz aktiv (2,4-GHz-Frequenzband)“* anhaken). Verhindert gegenseitige Störungen mit Nachbar-WLANs und Bluetooth.
- [ ] **Sendeleistung:** Standardmäßig `100 %` belassen, bei dichtem Mesh ggf. feinjustieren.

### B. 5-GHz-Frequenzband (Durchsatz & Streaming/Homeoffice)
- [ ] **Festen non-DFS-Kanal (36–48) fixieren:** Kanal **36, 40, 44 oder 48** manuell festlegen (anhand des Umgebungsscans den am wenigsten belegten Kanal wählen).
  - *Warum?* Kanäle ab 52 (DFS) müssen bei Wetter-/Flugzeug-Radar sofort abgeschaltet oder gewechselt werden — das verursacht 1–10-minütige WLAN-Abbrüche oder Rückfall auf langsames 2,4 GHz.
- [ ] **Kanalbreite 80 MHz:** Auf den Kanälen 36–48 steht exakt ein sauberer 80-MHz-Block zur Verfügung (optimaler Durchsatz ohne Radar-Zwangspausen).
- [ ] **Band Steering / SSID-Strategie:**
  - *Standard:* Gemeinsame SSID mit aktivem Band Steering (802.11k/v) beibehalten, wenn Endgeräte sauber auf 5 GHz wechseln.
  - *Fallback bei zickigen Geräten (z. B. ältere TV-Sticks):* Separates 5-GHz-Suffix (z. B. `<SSID>_5G`) nur nach Rücksprache im Plan vorsehen.

### C. DNS & Verschlüsselung (Reaktionszeit & Datenschutz)
- [ ] **Schnelle, datenschutzfreundliche Resolver hinterlegen:**
  - Primär/Sekundär IPv4: **Cloudflare** (`1.1.1.1` / `1.0.0.1`) *oder* **Quad9** (`9.9.9.9` / `149.112.112.112` — mit Malware-Schutz).
  - IPv6 (falls aktiv): `2606:4700:4700::1111` / `2606:4700:4700::1001` bzw. `2620:fe::fe` / `2620:fe::9`.
- [ ] **DNS over TLS (DoT) aktivieren:**
  - Hostnamen eintragen: `one.one.one.one` (Cloudflare) oder `dns.quad9.net` (Quad9).
  - **Zertifikatsprüfung erzwingen** (FRITZ!Box: *„Zertifikatsprüfung für verschlüsselte Namensauflösung im Internet erzwingen“* anhaken; Fallback auf unverschlüsseltes DNS nur wenn der Anschluss DoT blockiert).
  - *Hinweis:* Nach Übernahme im Router-Monitor prüfen, ob DoT als *aktiv / verschlüsselt* angezeigt wird.

### D. Priorisierung, Bufferbloat & Anschluss-Pegel
- [ ] **Fehlerhafte „Alle Geräte“-Regeln entfernen:** Falls in *Priorisierte Anwendungen* oder *Echtzeitanwendungen* pauschale Regeln für „Alle Geräte“ oder veraltete Workarounds stehen, diese löschen (sonst hebt sich Priorisierung gegenseitig auf).
- [ ] **Gezielte Geräte-Priorisierung setzen:**
  - *Echtzeitanwendungen / Priorisiert:* Arbeits-Laptop (Videocalls), ggf. Haupt-Streaming-Gerät (TV-Stick).
  - *Hintergrundanwendungen:* Cloud-Backup-NAS, Download-Clients oder Spielkonsolen-Updates (optional, falls Bandbreite knapp).
- [ ] **Bufferbloat & Upload-Stau prüfen:**
  - Im `wlan_diag.sh`-Lauf auf **Responsiveness (RPM)** und **Ping unter Last** achten. Bei hohem Upload-Bufferbloat Bandbreiten-Reservierung / QoS bzw. Traffic Shaping am Router prüfen (bei FRITZ!Box: Zugangsdaten → Verbindungseinstellungen → Up-/Downstream korrekt auf Tarifwert setzen).
- [ ] **DOCSIS- / DSL-Sync-Pegel prüfen:**
  - **DSL/VDSL:** Aktuelle Datenrate vs. Leitungskapazität, Störabstandsmarge (SNR ≥ 6 dB), CRC-Fehler (sollten im Minutenbereich nahe 0 liegen).
  - **Kabel (DOCSIS):** Downstream-Pegel (typisch ca. -4 bis +12 dBmV bzw. 56–72 dBµV), SNR (≥ 33 dB bei 256-QAM), Upstream-Pegel (typisch 40–50 dBmV / 100–110 dBµV) und *nicht korrigierbare Fehler* prüfen. Bei massiven Leitungsfehlern: Provider-Störungsticket empfehlen, statt Symptome am WLAN zu kaschieren.

### E. GPON-ONT & internationale Provider-Router (z. B. Huawei OptiXstar / Spanien)
- [ ] **Sichere Änderungsreihenfolge (kein Verbindungsabbruch):** Erst **DHCP** (Lease Time z. B. `24 Stunden`) → dann das **ungenutzte WLAN-Band** (meist `5 GHz`) → erst ganz zum Schluss das **aktive Band** (`2,4 GHz`).
- [ ] **Altlasten & Wi-Fi-6-Bremse entfernen:** `WPA/WPA2` mit `TKIP&AES` auf **`WPA2 PreSharedKey` + reines `AES`** umstellen; **WPS deaktivieren**; **Airtime Fairness aktivieren** (verhindert, dass schwache Clients TV/Laptop ausbremsen).
- [ ] **Band Steering prüfen:** Band Steering wirkt bei vielen ONTs nur bei **identischer SSID & identischem Passwort** für 2,4 GHz und 5 GHz (sonst wird es still ignoriert).
- [ ] **160 MHz auf 5 GHz vermeiden:** `Auto 20/40/80/160 MHz` erzwingt DFS-Radar-Kanäle (52–64) — für Stabilität auf **`Auto 20/40/80 MHz`** + festen non-DFS-Kanal (`36–48`) begrenzen.
- [ ] **GPON-Pegel & gesperrte ISP-DNS-Felder:** Optische Werte prüfen (ONT `O5`, TX ca. `0,5–5 dBm`, RX ca. `-27 bis -8 dBm`). Sind DNS/WAN/QoS im Provider-Konto (z. B. `Epuser`) firmwareseitig gesperrt, dies transparent im Nachweis vermerken statt Workarounds zu erzwingen.

---

## 3. Nachher-Verifikation (Phase 4)

```bash
# Nachher-Messung starten (nach ca. 60s Einpendelzeit)
./scripts/wlan_diag.sh nachher
```

Ergebnisse direkt mit dem `vorher`-Lauf vergleichen und in `03_KUNDEN_NACHWEIS_VORLAGE.md` übertragen.
