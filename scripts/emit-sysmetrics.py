#!/usr/bin/env python3
"""emit-sysmetrics.py — Collect system metrics and push to the PhysProof dashboard.

Runs in a loop, collecting CPU, memory, load, and Lean-specific metrics,
then POSTing them to the dashboard's /api/event endpoint.

Usage:
    python3 scripts/emit-sysmetrics.py          # default 5s interval
    python3 scripts/emit-sysmetrics.py --interval 3
    python3 scripts/emit-sysmetrics.py --once    # single sample, then exit
"""

import json
import os
import signal
import subprocess
import sys
import time

# Ensure psutil is available
try:
    import psutil
except ImportError:
    print("psutil not installed. Run: pip install psutil", file=sys.stderr)
    sys.exit(1)

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
EMIT_SH = os.path.join(SCRIPT_DIR, "emit.sh")

# Graceful shutdown
_running = True
def _handle_signal(sig, frame):
    global _running
    _running = False
signal.signal(signal.SIGINT, _handle_signal)
signal.signal(signal.SIGTERM, _handle_signal)


def collect_metrics():
    """Collect a single snapshot of system + lean metrics."""
    import datetime

    # CPU — per-core percentages (interval=0.5 for a quick sample)
    cpu_per = psutil.cpu_percent(interval=0.5, percpu=True)
    cpu_avg = round(sum(cpu_per) / len(cpu_per), 1) if cpu_per else 0

    # Memory
    mem = psutil.virtual_memory()
    swap = psutil.swap_memory()

    # Load average
    load = list(psutil.getloadavg())

    # Lean/lake process info + Claude agent detection
    lean_procs = []
    lake_procs = []
    lake_running = False
    total_lean_rss = 0
    claude_agent_count = 0
    total_claude_rss = 0

    project_dir = os.path.dirname(SCRIPT_DIR)  # PhysProof repo root

    for p in psutil.process_iter(["pid", "name", "cmdline", "memory_info", "cpu_percent", "cwd"]):
        try:
            info = p.info
            name = info.get("name", "") or ""
            cmdline = info.get("cmdline") or []
            cmd_str = " ".join(cmdline)

            # Detect lake build (any lake process with "build" in args)
            if name == "lake" and "build" in cmd_str:
                lake_running = True
                # Extract the build target module
                module = ""
                for arg in reversed(cmdline):
                    if arg.startswith("PhysProof"):
                        module = arg
                        break
                lake_procs.append({
                    "pid": info["pid"],
                    "module": module,
                })

            # Count Claude Code agents working in this project
            if name == "claude" or (name.startswith("claude") and "launch" not in name):
                cwd = ""
                try:
                    cwd = p.cwd() or ""
                except (psutil.AccessDenied, psutil.NoSuchProcess):
                    pass
                if cwd.startswith(project_dir):
                    mi = info.get("memory_info")
                    rss = mi.rss if mi else 0
                    claude_agent_count += 1
                    total_claude_rss += rss

            # Collect lean compiler processes
            if name == "lean" or (name.startswith("lean") and "--run" not in cmd_str):
                mi = info.get("memory_info")
                rss = mi.rss if mi else 0
                total_lean_rss += rss
                # Extract module name from cmdline (last .lean file path)
                module = ""
                for arg in reversed(cmdline):
                    if arg.endswith(".lean"):
                        module = arg.replace("/", ".").replace(".lean", "")
                        # Trim leading path components
                        if "PhysProof." in module:
                            module = module[module.index("PhysProof."):]
                        break
                lean_procs.append({
                    "pid": info["pid"],
                    "rss_mb": round(rss / 1048576, 1),
                    "cpu": info.get("cpu_percent", 0),
                    "module": module,
                })
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            continue

    # Uptime and static system info
    import platform
    boot = psutil.boot_time()
    uptime_secs = int(datetime.datetime.now().timestamp() - boot)

    return {
        "cpu_avg": cpu_avg,
        "cpu_per": [round(c, 1) for c in cpu_per],
        "cpu_count": len(cpu_per),
        "mem_pct": round(mem.percent, 1),
        "mem_used_gb": round(mem.used / 1073741824, 1),
        "mem_total_gb": round(mem.total / 1073741824, 1),
        "mem_avail_gb": round(mem.available / 1073741824, 1),
        "load": [round(l, 2) for l in load],
        "swap_pct": round(swap.percent, 1),
        "lean_count": len(lean_procs),
        "lean_rss_gb": round(total_lean_rss / 1073741824, 2),
        "lean_procs": lean_procs[:8],  # cap to avoid oversized payloads
        "lake_building": lake_running,
        "lake_count": len(lake_procs),
        "lake_procs": lake_procs[:8],
        "claude_agents": claude_agent_count,
        "claude_rss_gb": round(total_claude_rss / 1073741824, 2),
        "uptime": uptime_secs,
        "os": platform.freedesktop_os_release().get("NAME", "Linux"),
        "kernel": platform.release(),
        "ts": datetime.datetime.now().isoformat(),
    }


def emit(metrics):
    """Push metrics via emit.sh."""
    payload = json.dumps(metrics, separators=(",", ":"))
    try:
        subprocess.run(
            [EMIT_SH, "sysmetrics", "", payload],
            timeout=5,
            capture_output=True,
        )
    except Exception as e:
        print(f"emit failed: {e}", file=sys.stderr)


def main():
    args = sys.argv[1:]
    interval = 5
    once = "--once" in args
    if "--interval" in args:
        idx = args.index("--interval")
        if idx + 1 < len(args):
            interval = max(2, int(args[idx + 1]))

    print(f"emit-sysmetrics: collecting every {interval}s (Ctrl+C to stop)", file=sys.stderr)

    while _running:
        try:
            metrics = collect_metrics()
            emit(metrics)
            if once:
                print(json.dumps(metrics, indent=2))
                break
        except Exception as e:
            print(f"collection error: {e}", file=sys.stderr)

        if not once:
            # Sleep in small increments for responsive shutdown
            for _ in range(interval * 10):
                if not _running:
                    break
                time.sleep(0.1)

    print("emit-sysmetrics: stopped", file=sys.stderr)


if __name__ == "__main__":
    main()
