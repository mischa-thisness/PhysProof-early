#!/usr/bin/env python3
"""daemon-supervisor.py — unified status + lifecycle surface for the metric daemons (QW-1, session 469).

Background. PhysProof has two background daemons:
  * sysmetrics       — emit-sysmetrics.py (CPU/RAM/load/lean, 30s interval)
  * inverter         — push-inverter.sh   (battery/solar/inverter, 60s interval)

Before QW-1: each daemon owned its own `.NAME.pid` sentinel and the registry
file was only partially populated. The scattered PID files duplicated state
that already lived in `.daemon-registry.json`. Status was three different
`cat .*.pid` calls.

This supervisor is the unified CLI surface. It does NOT replace
start-daemons.sh (which already does first-time launch correctly with
orphan-killing). It DOES provide:

  * status [name|all]   — human-readable health table + JSON output
  * stop   [name|all]   — graceful SIGTERM, falls back to SIGKILL after 2s
  * restart [name]      — stop + re-invoke start hook
  * list                — show known daemons + their start hooks

Usage:
    python3 scripts/daemon-supervisor.py status
    python3 scripts/daemon-supervisor.py stop inverter
    python3 scripts/daemon-supervisor.py restart sysmetrics
    python3 scripts/daemon-supervisor.py status --json

Exit codes:
    0 — success / all healthy
    1 — at least one daemon is dead or stale
    2 — bad invocation (unknown command/daemon)
"""
from __future__ import annotations

import argparse
import fcntl
import json
import os
import signal
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple
from _daemon_identity import matches_daemon

SCRIPT_DIR = Path(__file__).resolve().parent
PROJECT_DIR = SCRIPT_DIR.parent
REGISTRY_PATH = PROJECT_DIR / ".daemon-registry.json"
REGISTRY_LOCK_PATH = PROJECT_DIR / ".daemon-registry.lock"

# Known daemons. `legacy_pid` is the deprecated .NAME.pid file (compat: we
# still check it when the registry entry is missing). `start_hook` is the
# command to spawn the daemon — keep aligned with scripts/start-daemons.sh.
DAEMONS: Dict[str, Dict[str, object]] = {
    "sysmetrics": {
        "legacy_pid": ".sysmetrics.pid",
        "interval": 30,
        "start_hook": ["bash", str(SCRIPT_DIR / "start-daemons.sh")],
        "process_pattern": "emit-sysmetrics.py",
        "interpreter": "python",
    },
    "inverter": {
        "legacy_pid": ".push-inverter.pid",
        "launcher_pid": ".inverter.pid",
        "interval": 60,
        "start_hook": ["bash", str(SCRIPT_DIR / "start-daemons.sh")],
        "process_pattern": "push-inverter.sh",
        "interpreter": "bash",
    },
}


# ── Registry I/O ───────────────────────────────────────────────────────────


def load_registry() -> dict:
    if not REGISTRY_PATH.exists():
        return {"daemons": {}}
    try:
        return json.loads(REGISTRY_PATH.read_text())
    except Exception:
        return {"daemons": {}}


def locked_registry_update(mutate: Callable[[dict], None]) -> None:
    """Read-modify-write the registry under .daemon-registry.lock.

    Four writers share the registry (emit-sysmetrics.py, push-inverter.sh,
    start-daemons.sh, this supervisor): the flock serializes the RMW and the
    mkstemp tmp is unique per writer — the old shared ".json.tmp" path let
    concurrent writers clobber each other's pending rename.
    """
    with open(REGISTRY_LOCK_PATH, "w") as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        reg = load_registry()
        mutate(reg)
        fd, tmp = tempfile.mkstemp(
            dir=str(PROJECT_DIR), prefix=".daemon-registry.", suffix=".tmp")
        try:
            with os.fdopen(fd, "w") as f:
                f.write(json.dumps(reg, indent=2))
            os.replace(tmp, REGISTRY_PATH)
            tmp = None
        finally:
            if tmp is not None:
                os.unlink(tmp)


# ── PID resolution + liveness ──────────────────────────────────────────────


def resolve_pid(name: str) -> Tuple[Optional[int], str]:
    """Return (pid, source). source ∈ {registry, legacy, none}."""
    reg = load_registry()
    pid = reg.get("daemons", {}).get(name, {}).get("pid")
    if pid:
        return int(pid), "registry"
    for legacy in (DAEMONS.get(name, {}).get("legacy_pid"), DAEMONS.get(name, {}).get("launcher_pid")):
        if not legacy:
            continue
        legacy_path = PROJECT_DIR / legacy
        if legacy_path.exists():
            try:
                return int(legacy_path.read_text().strip()), "legacy"
            except Exception:
                pass
    return None, "none"


def pid_alive(pid: int) -> bool:
    if pid is None or pid <= 0:
        return False
    try:
        os.kill(pid, 0)
        return True
    except (OSError, ProcessLookupError):
        return False


def pid_matches_daemon(pid: int, name: str) -> bool:
    """Check the actual script argument against this checkout, not its name."""
    return matches_daemon(pid, name, PROJECT_DIR)


# ── Status reporting ───────────────────────────────────────────────────────


def daemon_status(name: str) -> dict:
    """Compose one status row. Status ∈ {alive, dead, stale, missing}."""
    cfg = DAEMONS.get(name)
    if not cfg:
        return {"name": name, "status": "unknown-daemon"}

    pid, source = resolve_pid(name)
    reg = load_registry()
    entry = reg.get("daemons", {}).get(name, {})
    heartbeat = entry.get("heartbeat")
    started = entry.get("started")
    interval = entry.get("interval", cfg.get("interval"))
    now = int(time.time())

    if pid is None:
        return {"name": name, "status": "missing", "pid": None, "source": source,
                "interval": interval, "uptime_s": None, "heartbeat_age_s": None}

    # Identity-checked: a recycled PID (post-reboot) must not read as alive.
    alive = pid_alive(pid) and pid_matches_daemon(pid, name)
    uptime = (now - int(started)) if started else None
    hb_age = (now - int(heartbeat)) if heartbeat else None

    # A daemon is "stale" if alive but heartbeat hasn't ticked in 3x interval.
    # 3x is the same threshold start-daemons.sh uses for restart decisions.
    stale = False
    if alive and interval and hb_age is not None and hb_age > 3 * int(interval):
        stale = True

    status = "alive" if alive and not stale else ("stale" if alive else "dead")

    return {
        "name": name,
        "status": status,
        "pid": pid,
        "source": source,
        "interval": interval,
        "uptime_s": uptime,
        "heartbeat_age_s": hb_age,
    }


def format_status_table(rows: List[dict]) -> str:
    """Human-readable table for `status` output."""

    def fmt_age(s: Optional[int]) -> str:
        if s is None:
            return "-"
        if s < 60:
            return f"{s}s"
        if s < 3600:
            return f"{s//60}m{s%60:02d}s"
        return f"{s//3600}h{(s%3600)//60:02d}m"

    glyphs = {"alive": "✓", "stale": "▲", "dead": "✗", "missing": "○", "unknown-daemon": "?"}

    lines = [
        "  Daemon         Status  PID         Source     Interval  Uptime     Heartbeat-age",
        "  " + "─" * 80,
    ]
    for r in rows:
        gl = glyphs.get(r["status"], "?")
        pid_str = str(r["pid"]) if r.get("pid") else "-"
        intr = (str(r.get("interval")) + "s") if r.get("interval") else "-"
        lines.append(
            f"  {r['name']:<14} {gl} {r['status']:<5} {pid_str:<11} "
            f"{r.get('source','-'):<10} {intr:<9} "
            f"{fmt_age(r.get('uptime_s')):<10} {fmt_age(r.get('heartbeat_age_s'))}"
        )
    return "\n".join(lines)


# ── Stop / restart ──────────────────────────────────────────────────────────


def stop_daemon(name: str, signal_grace_s: float = 2.0) -> Tuple[bool, str]:
    """SIGTERM → wait → SIGKILL. Returns (ok, message)."""
    pid, source = resolve_pid(name)
    if pid is None:
        return False, f"{name}: no PID found ({source})"
    if not pid_alive(pid):
        # Clean up registry + legacy sentinel so subsequent status is clean.
        _clear_sentinels(name)
        return True, f"{name}: already dead (cleaned registry)"
    if not pid_matches_daemon(pid, name):
        # Live PID that is not our daemon (PID reuse): the record is provably
        # stale — clear it, but never signal the unrelated process.
        _clear_sentinels(name)
        return True, (f"{name}: PID {pid} is alive but is not a {name} daemon "
                      "(PID reuse?) — cleared stale record, nothing killed")
    try:
        os.kill(pid, signal.SIGTERM)
    except (OSError, ProcessLookupError) as e:
        return False, f"{name}: SIGTERM failed ({e})"

    # Wait up to signal_grace_s for graceful exit.
    deadline = time.time() + signal_grace_s
    while time.time() < deadline and pid_alive(pid):
        time.sleep(0.1)
    if pid_alive(pid) and pid_matches_daemon(pid, name):
        try:
            os.kill(pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        except OSError as exc:
            return False, f"{name}: SIGKILL failed ({exc}); retained daemon records"
        time.sleep(0.2)

    if pid_alive(pid) and pid_matches_daemon(pid, name):
        return False, f"{name}: PID {pid} still running; retained daemon records"

    _clear_sentinels(name)
    return True, f"{name}: stopped (PID {pid})"


def _clear_sentinels(name: str) -> None:
    """Remove the daemon's entry from registry + delete its legacy .pid file."""
    locked_registry_update(lambda reg: reg.get("daemons", {}).pop(name, None))
    for legacy in (DAEMONS.get(name, {}).get("legacy_pid"), DAEMONS.get(name, {}).get("launcher_pid")):
        if not legacy:
            continue
        legacy_path = PROJECT_DIR / legacy
        if legacy_path.exists():
            try:
                legacy_path.unlink()
            except Exception:
                pass


def restart_daemon(name: str) -> Tuple[bool, str]:
    """Stop the daemon and re-invoke its start hook."""
    cfg = DAEMONS.get(name)
    if not cfg:
        return False, f"{name}: unknown daemon"
    hook = cfg.get("start_hook")
    if not hook:
        return False, f"{name}: no direct start hook (likely spawned as a child)"
    if resolve_pid(name)[0] is not None:
        stop_ok, stop_msg = stop_daemon(name)
        if not stop_ok:
            return False, f"restart failed at stop: {stop_msg}"
    try:
        # The inverter launcher verifies survival after its 10-second lock wait.
        # Waiting one second raced that verification and reported a false failure.
        launched = subprocess.run(hook, cwd=str(PROJECT_DIR), capture_output=True,
                                  text=True, timeout=45, start_new_session=True)
    except Exception as e:
        return False, f"restart failed at spawn: {e}"
    if launched.returncode:
        return False, f"restart hook failed (exit {launched.returncode}): {launched.stderr.strip()}"
    new_status = daemon_status(name)
    return new_status["status"] == "alive", f"{name}: {new_status['status']} after restart"


# ── CLI ────────────────────────────────────────────────────────────────────


def cmd_status(args) -> int:
    targets = list(DAEMONS.keys()) if args.target in (None, "all") else [args.target]
    rows = [daemon_status(name) for name in targets]
    if args.json:
        print(json.dumps({"daemons": rows, "generated": int(time.time())}, indent=2))
    else:
        print(format_status_table(rows))
    # Exit 1 if any daemon is unhealthy.
    any_bad = any(r["status"] in ("dead", "stale", "missing") for r in rows)
    return 1 if any_bad else 0


def cmd_stop(args) -> int:
    targets = list(DAEMONS.keys()) if args.target in (None, "all") else [args.target]
    overall_ok = True
    for name in targets:
        ok, msg = stop_daemon(name)
        print(("  ✓ " if ok else "  ✗ ") + msg)
        if not ok:
            overall_ok = False
    return 0 if overall_ok else 1


def cmd_restart(args) -> int:
    if args.target in (None, "all"):
        # `restart all` is risky — would tear down sysmetrics + inverter at
        # once. Require an explicit target.
        print("restart requires an explicit daemon name (refusing 'all').", file=sys.stderr)
        return 2
    ok, msg = restart_daemon(args.target)
    print(("  ✓ " if ok else "  ✗ ") + msg)
    return 0 if ok else 1


def cmd_list(_args) -> int:
    print("  Known daemons:")
    for name, cfg in DAEMONS.items():
        hook = cfg.get("start_hook")
        hook_s = " ".join(hook) if hook else "(child process — restart via parent)"
        intr = cfg.get("interval")
        intr_s = f"{intr}s" if intr else "event-driven"
        print(f"    {name:<14} interval={intr_s}")
        print(f"      legacy: {cfg.get('legacy_pid')}")
        print(f"      start:  {hook_s}")
    return 0


def main(argv: List[str]) -> int:
    parser = argparse.ArgumentParser(
        description="Unified daemon supervisor for sysmetrics / inverter",
    )
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_status = sub.add_parser("status", help="show daemon health")
    p_status.add_argument("target", nargs="?", default="all", choices=["all", *DAEMONS])
    p_status.add_argument("--json", action="store_true")
    p_status.set_defaults(func=cmd_status)

    p_stop = sub.add_parser("stop", help="stop a daemon (or all)")
    p_stop.add_argument("target", nargs="?", default="all", choices=["all", *DAEMONS])
    p_stop.set_defaults(func=cmd_stop)

    p_restart = sub.add_parser("restart", help="stop then re-spawn one daemon")
    p_restart.add_argument("target")
    p_restart.set_defaults(func=cmd_restart)

    p_list = sub.add_parser("list", help="show known daemons + their config")
    p_list.set_defaults(func=cmd_list)

    args = parser.parse_args(argv)
    if not hasattr(args, "func"):
        parser.print_help()
        return 2
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
