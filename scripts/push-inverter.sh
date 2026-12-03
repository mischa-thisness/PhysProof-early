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
#   HA_URL            — Home Assistant base URL, https (e.g., https://homeassistant.example:8123)
#   HA_TOKEN          — Long-lived access token from Home Assistant. Mint it
#                       for a dedicated non-admin user: this script only reads
#                       sensor states, and the token controls the whole house.
#
# The token goes to curl on stdin (`-H @-`), never on its command line, which
# other local users can read in /proc/*/cmdline (SEC-16, audit 2026-11). A
# plain http:// HA_URL still works but sends the token in clear over the LAN,
# so the script warns once at startup unless the host is loopback.
#
# Optional env vars:
#   HA_BATTERY_V      — Entity ID for battery voltage    (default: sensor.2000w_battery_voltage)
#   HA_LOAD_W         — Entity ID for load watts         (default: sensor.2000w_load_active_watts)
#   HA_OUTPUT_V       — Entity ID for AC output voltage  (default: sensor.2000w_output_voltage)
#   HA_TEMP_F         — Entity ID for inverter temp      (default: sensor.2000w_temperature)
#   HA_SOLAR_W        — Entity ID for solar power        (default: sensor.rover_current_solar_watts)
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Session 310: PID file + stale-daemon guard, mirroring emit-sysmetrics.py.
# Prevents accidental duplicate loops (spotted in the session-310 audit:
# daemon-registry listed PID 1405097 while ps showed 1517795 running — a
# stale registry entry that would have become a second daemon on re-launch).
PID_FILE="$PROJECT_DIR/.push-inverter.pid"
LOCK_FILE="$PROJECT_DIR/.push-inverter.lock"

pid_is_inverter() {
    python3 "$SCRIPT_DIR/_daemon_identity.py" --root "$PROJECT_DIR" \
        --pid "$1" --name inverter
}

kill_stale_daemon() {
    [ -f "$PID_FILE" ] || return 0
    local old_pid
    old_pid=$(cat "$PID_FILE" 2>/dev/null)
    [ -z "$old_pid" ] && { rm -f "$PID_FILE"; return 0; }
    # If the stored pid is this process, nothing to do.
    [ "$old_pid" = "$$" ] && return 0
    # Identity check before any signal: never kill an unverified PID.
    if ! pid_is_inverter "$old_pid"; then
        if kill -0 "$old_pid" 2>/dev/null; then
            echo "push-inverter: refusing to kill pid=$old_pid — cmdline is not push-inverter.sh (PID reuse?)" >&2
        fi
        rm -f "$PID_FILE"
        return 0
    fi
    # If pid still alive, SIGTERM and wait up to 7 s for graceful exit.
    if kill -0 "$old_pid" 2>/dev/null; then
        kill -TERM "$old_pid" 2>/dev/null || true
        for _ in $(seq 1 14); do
            kill -0 "$old_pid" 2>/dev/null || break
            sleep 0.5
        done
        # Recheck identity after waiting; PID files and process IDs can drift.
        if kill -0 "$old_pid" 2>/dev/null && pid_is_inverter "$old_pid"; then
            kill -KILL "$old_pid" 2>/dev/null || true
            echo "push-inverter: force-killed stale daemon pid=$old_pid" >&2
        fi
    fi
    rm -f "$PID_FILE"
}

write_pid() {
    echo "$$" > "$PID_FILE" 2>/dev/null || true
}

cleanup_pid() {
    # Only remove the PID file if it still refers to us.
    if [ -f "$PID_FILE" ]; then
        local stored
        stored=$(cat "$PID_FILE" 2>/dev/null)
        if [ "$stored" = "$$" ]; then
            rm -f "$PID_FILE" 2>/dev/null || true
        fi
    fi
}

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

case "$HA_URL" in
    https://*|http://localhost|http://localhost[:/]*|http://127.0.0.1|http://127.0.0.1[:/]*|http://\[::1\]*) ;;
    *) echo "push-inverter: warning: HA_URL is not https, so the Home Assistant token crosses the network in clear; use an https URL" >&2 ;;
esac

# Entity IDs (override via env)
E_BATTERY="${HA_BATTERY_V:-sensor.2000w_battery_voltage}"
E_LOAD="${HA_LOAD_W:-sensor.2000w_load_active_watts}"
E_OUTPUT="${HA_OUTPUT_V:-sensor.2000w_output_voltage}"
E_TEMP="${HA_TEMP_F:-sensor.2000w_temperature}"
E_SOLAR="${HA_SOLAR_W:-sensor.rover_current_solar_watts}"
E_SOLAR_V="${HA_SOLAR_V:-sensor.rover_solar_charging_voltage}"
E_BAT_TEMP="${HA_BAT_TEMP:-sensor.rover_aux_battery_temperature}"
E_LIGHT="${HA_LIGHT:-sensor.light_clear_channel}"
E_LIGHT_NIR="${HA_LIGHT_NIR:-sensor.light_nir_channel}"
E_F1="${HA_F1:-sensor.light_f1_415nm_violet}"
E_F2="${HA_F2:-sensor.light_f2_445nm_indigo}"
E_F3="${HA_F3:-sensor.light_f3_480nm_blue}"
E_F4="${HA_F4:-sensor.light_f4_515nm_cyan}"
E_F5="${HA_F5:-sensor.light_f5_555nm_green}"
E_F6="${HA_F6:-sensor.light_f6_590nm_orange}"
E_F7="${HA_F7:-sensor.light_f7_630nm_red}"
E_F8="${HA_F8:-sensor.light_f8_680nm_deep_red}"
E_FORECAST_NOW="${HA_FORECAST_NOW:-sensor.energy_production_today_remaining}"
E_FORECAST_TODAY="${HA_FORECAST_TODAY:-sensor.energy_production_today}"
E_SOC="${HA_SOC:-sensor.rover_state_of_charge}"
E_TOTAL_ENERGY="${HA_TOTAL_ENERGY:-sensor.rover_total_energy_generated}"
E_BIRDS="${HA_BIRDS:-sensor.detections_today}"
E_SPECIES="${HA_SPECIES:-sensor.species_today}"
E_LAST_BIRD="${HA_LAST_BIRD:-sensor.last_detection}"
ENERGY_BASELINE=1489

ha_get() (
    # Subshell body `( )` + exec 201>&- : the command-substitution subshells
    # that call this function inherit the daemon's flock on fd 201; if the
    # parent is killed mid-poll, an orphaned child holding that fd pins
    # .push-inverter.lock and the restart's `flock -w 10` fails forever
    # (2026-08-06 audit, live incident). Closing the fd here means no curl /
    # python child can ever hold the lock. Closing a not-open fd is a no-op.
    exec 201>&- 2>/dev/null || true
    # --max-time/--connect-timeout: a sleeping/slow HA box must never wedge
    # the 60s loop — the audit found this exact curl blocking forever
    # (heartbeat 514s stale on a 60s interval).
    # The token goes on stdin (`-H @-`; printf is a builtin, so it never
    # appears in any argv): a -H argument is readable in /proc/*/cmdline.
    printf 'Authorization: Bearer %s\n' "$HA_TOKEN" | curl -sf --connect-timeout 3 --max-time 8 \
        -H @- \
        -H "Content-Type: application/json" \
        "$HA_URL/api/states/$1" 2>/dev/null | python3 -c "import sys,json; print(json.load(sys.stdin).get('state',''))" 2>/dev/null
)

push_once() {
    local battery_v load_w output_v temp_f solar_w solar_v bat_temp light_clear light_nir forecast_now forecast_today
    local f1 f2 f3 f4 f5 f6 f7 f8
    local soc total_energy birds species last_bird
    battery_v=$(ha_get "$E_BATTERY")
    load_w=$(ha_get "$E_LOAD")
    output_v=$(ha_get "$E_OUTPUT")
    temp_f=$(ha_get "$E_TEMP")
    solar_w=$(ha_get "$E_SOLAR")
    solar_v=$(ha_get "$E_SOLAR_V")
    bat_temp=$(ha_get "$E_BAT_TEMP")
    light_clear=$(ha_get "$E_LIGHT")
    light_nir=$(ha_get "$E_LIGHT_NIR")
    forecast_now=$(ha_get "$E_FORECAST_NOW")
    forecast_today=$(ha_get "$E_FORECAST_TODAY")
    f1=$(ha_get "$E_F1")
    f2=$(ha_get "$E_F2")
    f3=$(ha_get "$E_F3")
    f4=$(ha_get "$E_F4")
    f5=$(ha_get "$E_F5")
    f6=$(ha_get "$E_F6")
    f7=$(ha_get "$E_F7")
    f8=$(ha_get "$E_F8")
    soc=$(ha_get "$E_SOC")
    total_energy=$(ha_get "$E_TOTAL_ENERGY")
    birds=$(ha_get "$E_BIRDS")
    species=$(ha_get "$E_SPECIES")
    last_bird=$(ha_get "$E_LAST_BIRD")

    if [ -z "$battery_v" ] && [ -z "$load_w" ]; then
        echo "No data from Home Assistant"
        return 1
    fi

    # HA states are untrusted (and contain apostrophes — "Bewick's Wren");
    # pass every value via the environment so the -c source stays static.
    # Never interpolate them into Python source (audit 2026-06-10: a hostile
    # state string would execute before float() ran).
    local payload
    payload=$(V_battery_v="$battery_v" V_load_w="$load_w" V_output_v="$output_v" \
        V_temp_f="$temp_f" V_solar_w="$solar_w" V_solar_v="$solar_v" \
        V_bat_temp="$bat_temp" V_light_clear="$light_clear" V_light_nir="$light_nir" \
        V_forecast_now="$forecast_now" V_forecast_today="$forecast_today" \
        V_f1="$f1" V_f2="$f2" V_f3="$f3" V_f4="$f4" \
        V_f5="$f5" V_f6="$f6" V_f7="$f7" V_f8="$f8" \
        V_soc="$soc" V_total_energy="$total_energy" V_birds="$birds" V_species="$species" \
        LAST_BIRD="$last_bird" ENERGY_BASELINE="$ENERGY_BASELINE" python3 -c "
import json, os
keys = ['battery_v','load_w','output_v','temp_f','solar_w','solar_v','bat_temp',
        'light_clear','light_nir','forecast_now','forecast_today',
        'f1','f2','f3','f4','f5','f6','f7','f8',
        'soc','total_energy','birds','species']
d = {}
for k in keys:
    v = os.environ.get('V_' + k, '')
    try:
        d[k] = float(v) if v else None
    except ValueError:
        d[k] = None
if d.get('total_energy') is not None:
    baseline = float(os.environ.get('ENERGY_BASELINE', '0'))
    d['project_energy'] = round(d['total_energy'] - baseline, 1)
d['last_bird'] = os.environ.get('LAST_BIRD') or None
print(json.dumps(d))
")

    bash "$SCRIPT_DIR/emit.sh" inverter "" "$payload"
    echo "Inverter: ${battery_v}V ${load_w}W ${output_v}VAC ${temp_f}F Solar:${solar_w}W"
}

# ── Heartbeat update ──────────────────────────────────────────────
# Writes the current time + our PID into .daemon-registry.json so the
# freshness watchdog can tell a live daemon from a stale one. Called
# at the top of each loop iteration (best-effort, silent on failure).
update_heartbeat() {
    local registry="$PROJECT_DIR/.daemon-registry.json"
    [ -f "$registry" ] || return 0
    local my_pid="$$"
    # Four writers share the registry: serialize the read-modify-write under
    # .daemon-registry.lock and use a unique tmp (mkstemp) — the old shared
    # ".tmp" path let one daemon's write resurrect another's stale heartbeat.
    python3 - "$registry" "$my_pid" <<'PY' 2>/dev/null || true
import fcntl, json, os, sys, tempfile, time
path, pid = sys.argv[1], int(sys.argv[2])
lock = os.path.join(os.path.dirname(path) or ".", ".daemon-registry.lock")
tmp = None
try:
    with open(lock, "w") as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        with open(path) as f:
            r = json.load(f)
        r.setdefault("daemons", {}).setdefault("inverter", {})
        r["daemons"]["inverter"]["heartbeat"] = int(time.time())
        r["daemons"]["inverter"]["pid"] = pid
        fd, tmp = tempfile.mkstemp(
            dir=os.path.dirname(path) or ".", prefix=".daemon-registry.", suffix=".tmp")
        with os.fdopen(fd, "w") as f:
            json.dump(r, f, indent=2)
        os.replace(tmp, path)
        tmp = None
except Exception:
    pass
finally:
    if tmp is not None:
        try:
            os.unlink(tmp)
        except OSError:
            pass
PY
}

# Main
LOOP_INTERVAL="${2:-}"
if [ "${1:-}" = "--loop" ] && [ -n "$LOOP_INTERVAL" ]; then
    # Session 310: kill any prior daemon before claiming the PID slot.
    kill_stale_daemon
    # Singleton claim: exclusive flock on fd 201, held for the daemon's
    # lifetime (kernel releases it on exit). The atomic lock — not the PID
    # file — prevents two loops running side-by-side (session-248 bug);
    # -w 10 gives a just-killed predecessor time to release.
    exec 201>"$LOCK_FILE"
    if ! flock -w 10 201; then
        echo "push-inverter: another live loop holds $LOCK_FILE — exiting" >&2
        exit 1
    fi
    write_pid
    trap cleanup_pid EXIT INT TERM

    # NOTE: ps aux will show ha_get pipelines (`curl | python3`) as child
    # bash subshells carrying this script's argv. That is not a re-exec
    # cascade — it's how bash reports pipeline subshells. The PID file
    # above tracks the ONE true loop; stale entries are cleaned at start.

    echo "Pushing inverter data every ${LOOP_INTERVAL}s (Ctrl+C to stop, pid=$$)"
    while true; do
        update_heartbeat
        push_once || true
        sleep "$LOOP_INTERVAL"
    done
else
    push_once
fi
