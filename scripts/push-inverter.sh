#!/bin/bash
# push-inverter.sh — Push Renogy 2000W inverter data from Home Assistant to PhysProof dashboard
#
# Reads battery voltage, load, output voltage, and temperature from Home Assistant
# via its REST API, then pushes to the dashboard as an "inverter" gauge event.
#
# Usage:
#   bash scripts/push-inverter.sh              # one-shot push
#   bash scripts/push-inverter.sh --loop 30    # push every 30 seconds
#
# Required env vars (in .env):
#   HA_URL            — Home Assistant base URL (e.g., http://homeassistant.local:8123)
#   HA_TOKEN          — Long-lived access token from Home Assistant
#
# Optional env vars:
#   HA_BATTERY_V      — Entity ID for battery voltage    (default: sensor.renogy_battery_voltage)
#   HA_LOAD_W         — Entity ID for load watts         (default: sensor.renogy_load_power)
#   HA_OUTPUT_V       — Entity ID for AC output voltage  (default: sensor.renogy_ac_output_voltage)
#   HA_TEMP_F         — Entity ID for inverter temp      (default: sensor.renogy_inverter_temperature)
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Load env
if [ -f "$PROJECT_DIR/.env" ]; then
    HA_URL="${HA_URL:-$(grep '^HA_URL=' "$PROJECT_DIR/.env" 2>/dev/null | cut -d= -f2-)}"
    HA_TOKEN="${HA_TOKEN:-$(grep '^HA_TOKEN=' "$PROJECT_DIR/.env" 2>/dev/null | cut -d= -f2-)}"
fi

HA_URL="${HA_URL:-}"
HA_TOKEN="${HA_TOKEN:-}"

if [ -z "$HA_URL" ] || [ -z "$HA_TOKEN" ]; then
    echo "Missing HA_URL or HA_TOKEN in .env"
    exit 1
fi

# Entity IDs (override via env)
E_BATTERY="${HA_BATTERY_V:-sensor.renogy_battery_voltage}"
E_LOAD="${HA_LOAD_W:-sensor.renogy_load_power}"
E_OUTPUT="${HA_OUTPUT_V:-sensor.renogy_ac_output_voltage}"
E_TEMP="${HA_TEMP_F:-sensor.renogy_inverter_temperature}"

ha_get() {
    curl -sf -H "Authorization: Bearer $HA_TOKEN" \
        -H "Content-Type: application/json" \
        "$HA_URL/api/states/$1" 2>/dev/null | python3 -c "import sys,json; print(json.load(sys.stdin).get('state',''))" 2>/dev/null
}

push_once() {
    local battery_v load_w output_v temp_f
    battery_v=$(ha_get "$E_BATTERY")
    load_w=$(ha_get "$E_LOAD")
    output_v=$(ha_get "$E_OUTPUT")
    temp_f=$(ha_get "$E_TEMP")

    if [ -z "$battery_v" ] && [ -z "$load_w" ]; then
        echo "No data from Home Assistant"
        return 1
    fi

    local payload
    payload=$(python3 -c "
import json
d = {}
for k,v in [('battery_v','$battery_v'),('load_w','$load_w'),('output_v','$output_v'),('temp_f','$temp_f')]:
    try:
        d[k] = float(v) if v else None
    except ValueError:
        d[k] = None
print(json.dumps(d))
")

    bash "$SCRIPT_DIR/emit.sh" inverter "" "$payload"
    echo "Inverter: ${battery_v}V ${load_w}W ${output_v}VAC ${temp_f}F"
}

# Main
LOOP_INTERVAL="${2:-}"
if [ "${1:-}" = "--loop" ] && [ -n "$LOOP_INTERVAL" ]; then
    echo "Pushing inverter data every ${LOOP_INTERVAL}s (Ctrl+C to stop)"
    while true; do
        push_once || true
        sleep "$LOOP_INTERVAL"
    done
else
    push_once
fi
