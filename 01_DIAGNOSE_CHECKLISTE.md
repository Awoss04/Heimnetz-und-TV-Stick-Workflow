# 01 — Diagnose-Checkliste (Heimnetz & TV-Stick)

> Alle Befehle nutzen Platzhalter (`<ROUTER_IP>`, `<TV_STICK_IP>`). Keine echten Zugangsdaten oder Kunden-IPs fest eintragen.

---

## 1. Lokale Netzwerk- & WLAN-Diagnose (macOS)

```bash
# Aktuelles Gateway & DNS prüfen
route -n get default
scutil --dns | grep "nameserver\[" | head -n 6

# Latenz & Paketverlust zum Router und ins Internet
ping -c 10 <ROUTER_IP>
ping -c 10 1.1.1.1

# Aktive WLAN-Schnittstelle & Signalwerte (macOS)
system_profiler SPAirPortDataType | grep -E "PHY Mode|Channel|Signal|Transmit Rate"
```

---

## 2. TV-Stick-Diagnose via ADB (Android TV / Fire TV)

```bash
# Verbindung aufbauen (Port 5555)
adb connect <TV_STICK_IP>:5555
adb devices

# Freier Speicher & RAM auf dem Stick
adb shell df -h /data
adb shell free -m

# Aktuelle WLAN-Verbindung & Signalstärke
adb shell dumpsys wifi | grep -E "mWifiInfo|Link speed|RSSI|Frequency" | head -n 10

# Top-Speicherfresser (Apps/Caches)
adb shell pm list packages -3
```

---

## 3. Typische Optimierungshebel (erst nach Freigabe)

- **WLAN 5 GHz priorisieren:** TV-Stick möglichst auf 5 GHz (nicht-DFS-Kanäle 36–48) betreiben, um Störungen durch Nachbar-WLANs und Bluetooth zu vermeiden.
- **DNS optimieren:** Schnellen, datenschutzfreundlichen DNS-Resolver (z. B. Quad9 `9.9.9.9` oder Cloudflare `1.1.1.1`) am Router hinterlegen.
- **TV-Stick entlasten:** App-Caches leeren (`adb shell pm trim-caches 500M`), nicht benötigte Drittanbieter-Apps deinstallieren, Hintergrundprozess-Limit prüfen.
