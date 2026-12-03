#!/usr/bin/env python3
"""emit-sysmetrics.py — Collect system metrics and push to the PhysProof dashboard.

Runs in a loop, collecting CPU, memory, load, and Lean-specific metrics,
then POSTing them to the dashboard's /api/event endpoint.

Usage:
    python3 scripts/emit-sysmetrics.py          # default 5s interval
    python3 scripts/emit-sysmetrics.py --interval 3
    python3 scripts/emit-sysmetrics.py --once    # single sample, then exit
"""

import fcntl
import json
import os
import signal
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from _daemon_identity import matches_daemon

# Ensure psutil is available
try:
    import psutil
except ImportError:
    print("psutil not installed. Run: pip install psutil", file=sys.stderr)
    sys.exit(1)

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_DIR = os.path.dirname(SCRIPT_DIR)
EMIT_SH = os.path.join(SCRIPT_DIR, "emit.sh")
PID_FILE = os.path.join(PROJECT_DIR, ".sysmetrics.pid")
REGISTRY_FILE = os.path.join(PROJECT_DIR, ".daemon-registry.json")
REGISTRY_LOCK = os.path.join(PROJECT_DIR, ".daemon-registry.lock")
SINGLETON_LOCK = os.path.join(PROJECT_DIR, ".sysmetrics.lock")

# Held open for the daemon's lifetime — the kernel releases the flock on exit,
# so the lock doubles as liveness. Module-level so the fd is never GC'd.
_singleton_fh = None


def update_heartbeat():
    """Update the sysmetrics heartbeat in the daemon registry.

    Called at the top of each loop iteration so the freshness watchdog
    reflects actual daemon health — not the frozen spawn timestamp.
    Best-effort: fails silently if registry is missing or malformed.

    The registry has four writers (this, push-inverter.sh, start-daemons.sh,
    daemon-supervisor.py): the read-modify-write is serialized under
    .daemon-registry.lock and the tmp file is unique per writer (mkstemp).
    """
    tmp = None
    try:
        if not os.path.exists(REGISTRY_FILE):
            return
        with open(REGISTRY_LOCK, "w") as lk:
            fcntl.flock(lk, fcntl.LOCK_EX)
            with open(REGISTRY_FILE) as f:
                r = json.load(f)
            daemons = r.setdefault("daemons", {})
            entry = daemons.setdefault("sysmetrics", {})
            entry["heartbeat"] = int(time.time())
            entry["pid"] = os.getpid()
            fd, tmp = tempfile.mkstemp(
                dir=PROJECT_DIR, prefix=".daemon-registry.", suffix=".tmp")
            with os.fdopen(fd, "w") as f:
                json.dump(r, f, indent=2)
            os.replace(tmp, REGISTRY_FILE)
            tmp = None
    except Exception:
        pass
    finally:
        if tmp is not None:
            try:
                os.unlink(tmp)
            except OSError:
                pass

# Disk I/O rate tracking (need previous sample to compute delta)
_prev_disk = None
_prev_disk_time = None

# Graceful shutdown
_running = True
def _handle_signal(sig, frame):
    global _running
    _running = False
signal.signal(signal.SIGINT, _handle_signal)
signal.signal(signal.SIGTERM, _handle_signal)


def write_pid():
    """Write current PID to file for lifecycle management."""
    try:
        with open(PID_FILE, "w") as f:
            f.write(str(os.getpid()))
    except OSError:
        pass


def cleanup_pid():
    """Remove PID file on exit."""
    try:
        if os.path.exists(PID_FILE):
            with open(PID_FILE) as f:
                stored = int(f.read().strip())
            if stored == os.getpid():
                os.unlink(PID_FILE)
    except (OSError, ValueError):
        pass


def pid_is_our_daemon(pid):
    """Verify the actual script path belongs to this checkout before signalling."""
    return matches_daemon(pid, "sysmetrics", Path(PROJECT_DIR))


def kill_stale_daemon():
    """Kill any existing sysmetrics daemon via PID file.

    Never kills an unverified PID: identity is checked against
    /proc/<pid>/cmdline first (see pid_is_our_daemon).
    """
    if not os.path.exists(PID_FILE):
        return
    try:
        with open(PID_FILE) as f:
            old_pid = int(f.read().strip())
        if old_pid == os.getpid():
            return
        if not pid_is_our_daemon(old_pid):
            # Dead PID or PID reuse — either way the file is stale; if the
            # PID is alive it belongs to someone else, so refuse to signal it.
            try:
                os.kill(old_pid, 0)
                print(f"emit-sysmetrics: refusing to kill pid={old_pid} — "
                      "cmdline is not emit-sysmetrics.py (PID reuse?)",
                      file=sys.stderr)
            except OSError:
                pass
            os.unlink(PID_FILE)
            return
        os.kill(old_pid, signal.SIGTERM)
        # Wait up to 7s for graceful shutdown (0.5s cpu_percent + 5s curl + margin)
        for _ in range(14):
            try:
                os.kill(old_pid, 0)
                time.sleep(0.5)
            except OSError:
                break
        # Force kill if still alive
        try:
            os.kill(old_pid, 0)
            if pid_is_our_daemon(old_pid):
                os.kill(old_pid, signal.SIGKILL)
                print(f"emit-sysmetrics: force-killed stale daemon pid={old_pid}", file=sys.stderr)
        except OSError:
            pass
    except (OSError, ValueError):
        pass
    # Remove stale PID file regardless
    try:
        os.unlink(PID_FILE)
    except OSError:
        pass


_prev_swap = None
_prev_swap_time = None


def pressure_snapshot():
    """Linux PSI: percentage stalled over the last 10 seconds; absent stays null."""
    result = {}
    for resource in ("cpu", "memory", "io"):
        result[resource] = {"some": None, "full": None}
        try:
            with open("/proc/pressure/" + resource) as stream:
                for line in stream:
                    kind, *fields = line.split()
                    if kind in result[resource]:
                        result[resource][kind] = float(dict(f.split("=") for f in fields)["avg10"])
        except (OSError, ValueError, KeyError):
            pass
    return result


def agent_heartbeats():
    """Only explicit, expiring reports; process heuristics cannot claim agent liveness."""
    import glob
    import datetime
    reports = []
    for path in glob.glob(os.path.join(PROJECT_DIR, ".agent-status", "*.json")):
        try:
            with open(path) as stream:
                r = json.load(stream)
            age = time.time() - datetime.datetime.fromisoformat(r["reported_at"]).timestamp()
            if 0 <= age <= min(300, int(r.get("ttl_seconds", 120))):
                reports.append({key: r[key] for key in ("agent", "phase", "reported_at", "ttl_seconds")})
        except (OSError, ValueError, KeyError, TypeError):
            pass
    return reports[:12]


def build_status():
    """Read an explicit runner report; never borrow jobs from an older process."""
    import datetime
    import re
    status = {"build_completed": None, "build_total": None, "verified_build_revision": None}
    try:
        with open(os.path.join(PROJECT_DIR, ".verified-build-status.json")) as stream:
            verified = json.load(stream)
        status["verified_build_revision"] = verified.get("revision")
        status["verified_build_at"] = verified.get("finished_at")
    except (OSError, ValueError):
        pass
    try:
        with open(os.path.join(PROJECT_DIR, ".build-status.json")) as stream:
            report = json.load(stream)
        if report.get("state") != "running" or not psutil.pid_exists(report["pid"]):
            return status
        start = datetime.datetime.fromisoformat(report["started_at"]).timestamp()
        # Reused PIDs cannot revive an old report; a report written without a
        # known start time (build-status.py found no psutil or /proc) is not trusted.
        if report.get("process_started_at") is None:
            return status
        if abs(psutil.Process(report["pid"]).create_time() - report["process_started_at"]) > 0.1:
            return status
        with open(report["log"], "rb") as stream:
            stream.seek(0, 2)
            stream.seek(max(0, stream.tell() - 65536))
            tail = stream.read().decode("utf-8", errors="replace")
        matches = re.findall(r"\[(\d+)/(\d+)\]", tail)
        if matches:
            completed, total = max((int(a), int(b)) for a, b in matches)
            status.update(build_completed=completed, build_total=total)
    except (OSError, ValueError, KeyError, psutil.Error):
        pass
    return status


def collect_metrics():
    """Collect a single snapshot of system + lean metrics."""
    import datetime

    # RAPL energy sample — read before and after cpu_percent's 0.5s sleep
    rapl_path = "/sys/class/powercap/intel-rapl:0/energy_uj"
    rapl_uj_0 = None
    rapl_start = time.monotonic()
    try:
        with open(rapl_path) as f:
            rapl_uj_0 = int(f.read().strip())
    except (OSError, ValueError):
        pass

    # CPU — per-core percentages (interval=0.5 for a quick sample)
    cpu_per = psutil.cpu_percent(interval=0.5, percpu=True)
    cpu_avg = round(sum(cpu_per) / len(cpu_per), 1) if cpu_per else 0

    # RAPL energy sample 2 — compute watts from delta
    pkg_watts = None
    if rapl_uj_0 is not None:
        try:
            with open(rapl_path) as f:
                rapl_uj_1 = int(f.read().strip())
            delta_uj = rapl_uj_1 - rapl_uj_0
            if delta_uj < 0:  # counter wrapped
                with open("/sys/class/powercap/intel-rapl:0/max_energy_range_uj") as stream:
                    delta_uj += int(stream.read().strip())
            elapsed = time.monotonic() - rapl_start
            pkg_watts = round(delta_uj / elapsed / 1000000, 1) if elapsed > 0 and delta_uj >= 0 else None
        except (OSError, ValueError):
            pass

    # CPU temperature — package temp from coretemp (Fahrenheit)
    cpu_temp = None
    try:
        temps = psutil.sensors_temperatures()
        if "coretemp" in temps:
            for t in temps["coretemp"]:
                if "Package" in (t.label or ""):
                    cpu_temp = round(t.current * 9 / 5 + 32, 0)
                    break
    except Exception:
        pass

    # Memory
    mem = psutil.virtual_memory()
    swap = psutil.swap_memory()
    # Capacity belongs to the filesystem holding the project, separately from
    # the host-wide I/O counters below. Missing measurements remain unknown.
    drive = None
    try:
        drive = psutil.disk_usage(PROJECT_DIR)
    except (OSError, psutil.Error):
        pass
    global _prev_swap, _prev_swap_time
    swap_now = time.monotonic()
    swap_in = swap_out = None
    if _prev_swap is not None and swap_now > _prev_swap_time:
        elapsed = swap_now - _prev_swap_time
        if swap.sin >= _prev_swap.sin and swap.sout >= _prev_swap.sout:
            swap_in = round((swap.sin - _prev_swap.sin) / elapsed / 1048576, 4)
            swap_out = round((swap.sout - _prev_swap.sout) / elapsed / 1048576, 4)
    _prev_swap, _prev_swap_time = swap, swap_now

    # Disk I/O rates (MB/s from delta between samples)
    global _prev_disk, _prev_disk_time
    disk_read_mbs = None
    disk_write_mbs = None
    try:
        dc = psutil.disk_io_counters()
        now_t = time.time()
        if _prev_disk is not None and _prev_disk_time is not None:
            dt = now_t - _prev_disk_time
            if dt > 0:
                disk_read_mbs = round((dc.read_bytes - _prev_disk.read_bytes) / dt / 1048576, 1)
                disk_write_mbs = round((dc.write_bytes - _prev_disk.write_bytes) / dt / 1048576, 1)
                if disk_read_mbs < 0: disk_read_mbs = 0
                if disk_write_mbs < 0: disk_write_mbs = 0
        _prev_disk = dc
        _prev_disk_time = now_t
    except Exception:
        pass

    # Load average
    load = list(psutil.getloadavg())

    # Lean/lake process info + Claude agent detection
    lean_procs = []
    lake_procs = []
    lake_running = False
    total_lean_rss = 0
    claude_agent_count = 0
    total_claude_rss = 0
    active_worktree_agents = set()  # track distinct worktree agent IDs

    import re
    worktree_re = re.compile(r'\.claude/worktrees/(agent-[a-f0-9]+)/')

    for p in psutil.process_iter(["pid", "name", "cmdline", "memory_info", "cpu_percent", "create_time"]):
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
                    "elapsed_s": round(time.time() - info["create_time"], 1) if info.get("create_time") else None,
                })

            # Count Claude Code agent instances (terminal sessions)
            if name == "claude" or (name.startswith("claude") and "launch" not in name):
                if any("--dangerously-skip-permissions" in a for a in cmdline):
                    mi = info.get("memory_info")
                    rss = mi.rss if mi else 0
                    claude_agent_count += 1
                    total_claude_rss += rss

            # Detect active worktree agents by finding processes with
            # .claude/worktrees/agent-<id>/ in their cmdline (lean, lake, zsh)
            wt_match = worktree_re.search(cmd_str)
            if wt_match:
                active_worktree_agents.add(wt_match.group(1))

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
                elapsed_s = 0
                try:
                    ct = info.get("create_time", 0)
                    if ct: elapsed_s = round(time.time() - ct, 1)
                except Exception:
                    pass
                lean_procs.append({
                    "pid": info["pid"],
                    "rss_mb": round(rss / 1048576, 1),
                    "cpu": info.get("cpu_percent", 0),
                    "module": module,
                    "elapsed_s": elapsed_s,
                })
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            continue

    # Count active worktree agents using two signals:
    # 1. Processes with worktree paths in cmdline (catches lean/lake/zsh builds)
    # 2. Worktree .lake/build dir modified recently (build artifacts = active agent)
    # 3. Worktree created recently (directory birthtime or .git mtime within 30 min)
    # Find the main project's .claude/worktrees (not a worktree's own copy).
    # git --git-common-dir returns the main repo's .git even from worktrees,
    # but may be relative to cwd — resolve relative to SCRIPT_DIR.
    main_project = _get_main_project()
    worktrees_dir = os.path.join(main_project, ".claude", "worktrees")
    if os.path.isdir(worktrees_dir):
        now = time.time()
        for d in os.listdir(worktrees_dir):
            if d.startswith("agent-") and d not in active_worktree_agents:
                wt_path = os.path.join(worktrees_dir, d)
                # Check .lake/build — updated during every lake build
                lake_build = os.path.join(wt_path, ".lake", "build")
                git_file = os.path.join(wt_path, ".git")
                for cp in [lake_build, git_file, wt_path]:
                    try:
                        if os.path.exists(cp) and now - os.path.getmtime(cp) < 1800:
                            active_worktree_agents.add(d)
                            break
                    except OSError:
                        pass

    worktree_agent_count = len(active_worktree_agents)
    claude_agent_count += worktree_agent_count

    # Uptime and static system info
    import platform
    boot = psutil.boot_time()
    uptime_secs = int(datetime.datetime.now().timestamp() - boot)

    return {
        "sampled_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "pressure": pressure_snapshot(),
        "swap_in_mibs": swap_in,
        "swap_out_mibs": swap_out,
        "agent_heartbeats": agent_heartbeats(),
        "build_elapsed_s": max((p.get("elapsed_s") or 0 for p in lake_procs), default=None),
        **build_status(),
        "cpu_avg": cpu_avg,
        "cpu_per": [round(c, 1) for c in cpu_per],
        "cpu_count": len(cpu_per),
        "mem_pct": round(mem.percent, 1),
        "mem_used_gb": round(mem.used / 1073741824, 1),
        "mem_total_gb": round(mem.total / 1073741824, 1),
        "mem_avail_gb": round(mem.available / 1073741824, 1),
        "load": [round(l, 2) for l in load],
        "swap_pct": round(swap.percent, 1),
        "swap_used_gb": round(swap.used / 1073741824, 1),
        "swap_total_gb": round(swap.total / 1073741824, 1),
        "disk_read_mbs": disk_read_mbs,
        "disk_write_mbs": disk_write_mbs,
        "disk_used_gb": round(drive.used / 1073741824, 2) if drive else None,
        "disk_free_gb": round(drive.free / 1073741824, 2) if drive else None,
        "disk_total_gb": round(drive.total / 1073741824, 2) if drive else None,
        "disk_pct": round(drive.percent, 1) if drive else None,
        "lean_count": len(lean_procs),
        "lean_rss_gb": round(total_lean_rss / 1073741824, 2),
        "lean_procs": lean_procs[:8],  # cap to avoid oversized payloads
        "lake_building": lake_running,
        "lake_count": len(lake_procs),
        "lake_procs": lake_procs[:8],
        "claude_agents": claude_agent_count,
        "worktree_agents": worktree_agent_count,
        "claude_rss_gb": round(total_claude_rss / 1073741824, 2),
        "pkg_watts": pkg_watts,
        "cpu_temp": cpu_temp,
        "uptime": uptime_secs,
        "os": _OS_NAME,
        "kernel": _KERNEL_REL,
        "ts": datetime.datetime.now().isoformat(),
    }


_MAIN_PROJECT = None
_DASH_CREDS = None
import platform as _platform
try:
    _OS_NAME = _platform.freedesktop_os_release().get("NAME", "Linux")
except Exception:
    _OS_NAME = "Linux"
_KERNEL_REL = _platform.release()


def _get_main_project():
    global _MAIN_PROJECT
    if _MAIN_PROJECT is None:
        try:
            git_common = subprocess.check_output(
                ["git", "rev-parse", "--git-common-dir"],
                cwd=SCRIPT_DIR, text=True, stderr=subprocess.DEVNULL
            ).strip()
            if not os.path.isabs(git_common):
                git_common = os.path.normpath(os.path.join(SCRIPT_DIR, git_common))
            _MAIN_PROJECT = os.path.dirname(git_common)
        except Exception:
            _MAIN_PROJECT = os.path.realpath(os.path.join(SCRIPT_DIR, ".."))
    return _MAIN_PROJECT


def _get_dash_creds():
    global _DASH_CREDS
    if _DASH_CREDS is None:
        env_path = os.path.join(os.path.dirname(SCRIPT_DIR), ".env")
        dash_url = os.environ.get("PHYSPROOF_DASH_URL", "")
        sync_key = os.environ.get("PHYSPROOF_SYNC_KEY", "")
        if not dash_url and os.path.exists(env_path):
            with open(env_path) as fh:
                for line in fh:
                    line = line.strip()
                    if line.startswith("PHYSPROOF_DASH_URL="):
                        dash_url = line.split("=", 1)[1]
                    elif line.startswith("PHYSPROOF_SYNC_KEY="):
                        sync_key = line.split("=", 1)[1]
        _DASH_CREDS = (dash_url, sync_key)
    return _DASH_CREDS


def emit(metrics):
    """Push metrics to dashboard API via curl with DNS resolve workaround."""
    dash_url, sync_key = _get_dash_creds()
    if not dash_url or not sync_key:
        return
    event = {
        "type": "sysmetrics",
        "target": "",
        "message": json.dumps(metrics, separators=(",", ":")),
        "timestamp": metrics.get("ts", ""),
        "channel": "metrics",
        "depth": 3,
    }
    data = json.dumps(event)
    try:
        # Pass sync key via stdin (-H @-) to avoid leaking in ps aux.
        # Data goes via -d arg (metrics are not sensitive, only the key is).
        subprocess.run(
            ["curl", "-s",
                "-X", "POST", f"{dash_url}/api/event",
                "-H", "Content-Type: application/json",
                "-H", "@-",
                "-d", data,
                "--max-time", "5",
            ],
            input=f"X-Sync-Key: {sync_key}\n",
            timeout=8,
            capture_output=True,
            text=True,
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

    stats_interval = 60  # run emit.sh --stats every 60s
    thinking_interval = 900  # run auto-emit-thinking every 15min
    stats_script = os.path.join(SCRIPT_DIR, "emit.sh")
    inverter_script = os.path.join(SCRIPT_DIR, "push-inverter.sh")
    thinking_script = os.path.join(SCRIPT_DIR, "auto-emit-thinking.py")

    # Singleton claim: kill the (identity-verified) predecessor, then take an
    # exclusive flock held for our lifetime. The atomic lock — not the PID
    # file — is what prevents two daemons running side-by-side (the old
    # check-then-write race produced the session-248 duplicate daemons).
    kill_stale_daemon()
    global _singleton_fh
    _singleton_fh = open(SINGLETON_LOCK, "w")
    deadline = time.time() + 10  # predecessor's flock releases when it dies
    while True:
        try:
            fcntl.flock(_singleton_fh, fcntl.LOCK_EX | fcntl.LOCK_NB)
            break
        except OSError:
            if time.time() > deadline:
                print("emit-sysmetrics: another live daemon holds "
                      f"{SINGLETON_LOCK} — exiting", file=sys.stderr)
                sys.exit(1)
            time.sleep(0.5)
    _singleton_fh.write(str(os.getpid()))
    _singleton_fh.flush()

    # PID file kept for status surfaces (supervisor/session-lib read it)
    write_pid()
    import atexit
    atexit.register(cleanup_pid)

    print(f"emit-sysmetrics: pid={os.getpid()}, collecting every {interval}s, stats every {stats_interval}s (Ctrl+C to stop)", file=sys.stderr)

    elapsed_since_stats = stats_interval  # emit immediately on first loop
    elapsed_since_thinking = 0  # don't run thinking on startup — wait 15min
    actual_sleep = interval  # adaptive: updated each iteration

    while _running:
        # Heartbeat first — keeps freshness watchdog honest about daemon health
        update_heartbeat()
        try:
            metrics = collect_metrics()
            emit(metrics)
            if once:
                print(json.dumps(metrics, indent=2))
                break
        except Exception as e:
            print(f"collection error: {e}", file=sys.stderr)

        # Periodically run emit.sh --stats + inverter push
        elapsed_since_stats += actual_sleep
        if elapsed_since_stats >= stats_interval and not once:
            elapsed_since_stats = 0
            try:
                subprocess.run(
                    [stats_script, "--stats"],
                    timeout=15,
                    capture_output=True,
                    text=True,
                )
            except Exception as e:
                print(f"emit-stats error: {e}", file=sys.stderr)
            # Inverter one-shot push REMOVED (session 248): the inverter daemon
            # already runs push-inverter.sh --loop 60 independently. Double-invoking
            # caused duplicate `inverter` events on the dashboard and racing processes
            # (see pgrep findings during session 248 audit).

            # Watchdog: flush emit queue if backlog > 50
            queue_file = os.path.join(PROJECT_DIR, ".emit-queue")
            if os.path.isfile(queue_file):
                try:
                    with open(queue_file) as qf:
                        queue_depth = sum(1 for _ in qf)
                    if queue_depth > 50:
                        print(f"watchdog: emit queue has {queue_depth} entries, flushing", file=sys.stderr)
                        subprocess.run(
                            [stats_script, "--flush"],
                            timeout=30,
                            capture_output=True,
                            text=True,
                        )
                except Exception as e:
                    print(f"watchdog-flush error: {e}", file=sys.stderr)

        # Periodically run auto-emit-thinking (mid-session, not just at end)
        elapsed_since_thinking += actual_sleep
        if elapsed_since_thinking >= thinking_interval and not once:
            elapsed_since_thinking = 0
            try:
                subprocess.run(
                    [sys.executable, thinking_script],
                    timeout=30,
                    capture_output=True,
                    text=True,
                )
            except Exception as e:
                print(f"auto-emit-thinking error: {e}", file=sys.stderr)

        if not once:
            # Adaptive interval: 5s during builds, 30s when idle
            building = False
            try:
                building = metrics.get("lean_count", 0) > 0 or metrics.get("lake_count", 0) > 0
            except Exception:
                pass
            actual_sleep = interval if building else min(30, max(interval, 30))
            # Sleep in small increments for responsive shutdown
            for _ in range(actual_sleep * 10):
                if not _running:
                    break
                time.sleep(0.1)

    print("emit-sysmetrics: stopped", file=sys.stderr)


if __name__ == "__main__":
    main()
