#!/usr/bin/env bash
# ==============================================================================
# wlan_diag.sh — Anonymisierte macOS WLAN- & Netzwerk-Diagnose (DSGVO-konform)
# Zweck:   Vorher/Nachher-Messung für Heimnetz- & Router-Optimierung
# Nutzung: ./scripts/wlan_diag.sh [vorher|nachher]
# Schutz:  Keine Ausgabe von SSIDs, BSSIDs/MAC-Adressen oder öffentlichen IPs.
# ==============================================================================

set -u

PHASE="${1:-vorher}"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"
PING_LOG=""
PING_PID=""

cleanup_tmp() {
  if [ -n "${PING_PID:-}" ]; then
    kill "$PING_PID" >/dev/null 2>&1 || true
    wait "$PING_PID" 2>/dev/null || true
    PING_PID=""
  fi
  if [ -n "${PING_LOG:-}" ] && [ -f "$PING_LOG" ]; then
    rm -f "$PING_LOG"
    PING_LOG=""
  fi
}

trap cleanup_tmp EXIT INT TERM

redact_output() {
  sed -E \
    -e 's/([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}/<MAC_REDACTED>/g' \
    -e 's/([0-9A-Fa-f]{2}-){5}[0-9A-Fa-f]{2}/<MAC_REDACTED>/g'
}

print_header() {
  echo "========================================================================"
  echo " WLAN- & Heimnetz-Diagnose | Phase: ${PHASE} | Zeit: ${TIMESTAMP}"
  echo "========================================================================"
}

check_gateway_and_dns() {
  echo ""
  echo "[1/5] Gateway & aktive DNS-Resolver"
  echo "------------------------------------------------------------------------"
  local gw iface
  gw="$(route -n get default 2>/dev/null | awk '/gateway:/{print $2; exit}')"
  iface="$(route -n get default 2>/dev/null | awk '/interface:/{print $2; exit}')"
  echo "Interface : ${iface:-unbekannt}"
  echo "Gateway   : ${gw:-unbekannt}"

  echo "DNS-Server (System):"
  scutil --dns 2>/dev/null | awk '/nameserver\[[0-9]+\]/{print "  - " $3}' | sort -u | head -n 6
}

check_wifi_link_and_scan() {
  echo ""
  echo "[2/5] WLAN-Link-Status & Umgebungs-Kanalscan (anonymisiert)"
  echo "------------------------------------------------------------------------"

  if ! command -v system_profiler >/dev/null 2>&1; then
    echo "system_profiler nicht verfügbar."
    return
  fi

  local sp_out
  sp_out="$(system_profiler SPAirPortDataType 2>/dev/null)"

  echo "Aktive Verbindung:"
  echo "$sp_out" | awk '
    /Current Network Information:/ { in_curr=1; next }
    /Other Local Wi-Fi Networks:/ { in_curr=0 }
    in_curr && /(PHY Mode|Channel|Country Code|Network Type|Security|Signal \/ Noise|Transmit Rate|MCS Index):/ {
      gsub(/^[[:space:]]+/, "  "); print
    }
  ' | redact_output

  echo ""
  echo "Nachbar-WLANs nach Kanal (SSIDs & MACs ausgeblendet):"
  echo "$sp_out" | awk '
    /Other Local Wi-Fi Networks:/ { in_other=1; next }
    in_other && /Channel:/ { ch=$0; gsub(/^[[:space:]]+/, "", ch) }
    in_other && /Signal \/ Noise:/ {
      sig=$0; gsub(/^[[:space:]]+/, "", sig)
      printf "  - %s | %s\n", ch, sig
      ch=""; sig=""
    }
  ' | sort | uniq -c | sort -nr | head -n 15
}

check_gateway_ping() {
  echo ""
  echo "[3/5] Gateway-Latenz & Paketverlust (10 Pings)"
  echo "------------------------------------------------------------------------"
  local gw
  gw="$(route -n get default 2>/dev/null | awk '/gateway:/{print $2; exit}')"
  if [ -z "${gw:-}" ]; then
    echo "Kein Standard-Gateway gefunden."
    return
  fi

  ping -c 10 -i 0.2 "$gw" 2>/dev/null | grep -E "packets transmitted|round-trip" || echo "Ping fehlgeschlagen."
}

check_dns_latency() {
  echo ""
  echo "[4/5] DNS-Auflösungszeit (dig)"
  echo "------------------------------------------------------------------------"
  if ! command -v dig >/dev/null 2>&1; then
    echo "dig nicht verfügbar."
    return
  fi

  local target="example.com"
  local qtime_sys qtime_cf qtime_q9

  qtime_sys="$(dig +stats +time=2 +tries=1 "$target" 2>/dev/null | awk '/Query time:/{print $4 " " $5; exit}')"
  qtime_cf="$(dig @1.1.1.1 +stats +time=2 +tries=1 "$target" 2>/dev/null | awk '/Query time:/{print $4 " " $5; exit}')"
  qtime_q9="$(dig @9.9.9.9 +stats +time=2 +tries=1 "$target" 2>/dev/null | awk '/Query time:/{print $4 " " $5; exit}')"

  echo "Aktiver System/Router-DNS : ${qtime_sys:-Timeout/Fehler}"
  echo "Referenz Cloudflare 1.1.1.1: ${qtime_cf:-Timeout/Fehler}"
  echo "Referenz Quad9 9.9.9.9     : ${qtime_q9:-Timeout/Fehler}"
}

check_throughput_and_load() {
  echo ""
  echo "[5/5] Durchsatz, Responsiveness (RPM) & Last-Latenz"
  echo "------------------------------------------------------------------------"
  local gw
  gw="$(route -n get default 2>/dev/null | awk '/gateway:/{print $2; exit}')"

  if command -v networkQuality >/dev/null 2>&1; then
    PING_LOG="$(mktemp /tmp/wlan_diag_load.XXXXXX)"

    if [ -n "${gw:-}" ]; then
      ping -i 0.5 "$gw" > "$PING_LOG" 2>/dev/null &
      PING_PID=$!
    fi

    echo "Starte Apple networkQuality -s (Downlink/Uplink + RPM unter Last)..."
    networkQuality -s 2>/dev/null || echo "networkQuality konnte nicht ausgeführt werden."

    if [ -n "$PING_PID" ]; then
      kill "$PING_PID" >/dev/null 2>&1 || true
      wait "$PING_PID" 2>/dev/null || true
      PING_PID=""
      echo ""
      echo "Gateway-Latenz während Last-Test:"
      awk -F'time=' '/time=/{
        split($2, a, " "); val=a[1]+0;
        sum+=val; count++;
        if (min=="" || val<min) min=val;
        if (max=="" || val>max) max=val;
      } END {
        if (count>0) printf "  - Samples: %d | Min: %.2f ms | Avg: %.2f ms | Max: %.2f ms\n", count, min, sum/count, max;
        else print "  - Keine Last-Ping-Samples erfasst.";
      }' "$PING_LOG"
    fi
    cleanup_tmp
  else
    echo "networkQuality ist auf dieser macOS-Version nicht verfügbar."
  fi
}

main() {
  print_header
  check_gateway_and_dns
  check_wifi_link_and_scan
  check_gateway_ping
  check_dns_latency
  check_throughput_and_load
  echo ""
  echo "========================================================================"
  echo " Diagnose (${PHASE}) abgeschlossen — Ausgabe ist anonymisiert."
  echo "========================================================================"
}

main
