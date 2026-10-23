"""Wait for the observed canonical deploy, then invoke the normal release gates."""
from pathlib import Path
import datetime
import json
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent
PID = 203354
START = "52361283"


def original_alive():
    try:
        # Field 22, accounting for the parenthesized comm field.
        fields = Path(f"/proc/{PID}/stat").read_text().rsplit(")", 1)[1].split()
        return fields[19] == START
    except FileNotFoundError:
        return False


started = datetime.datetime.now(datetime.timezone.utc).isoformat()
print("Waiting for observed canonical deployment to exit", flush=True)
deadline = time.monotonic() + 3600
while original_alive():
    if time.monotonic() > deadline:
        raise SystemExit("Canonical deployment still active; no upload attempted")
    time.sleep(5)

# Read only direct script arguments, never environment or parent bridge arguments.
other = []
for proc in Path("/proc").iterdir():
    if not proc.name.isdigit():
        continue
    try:
        args = (proc / "cmdline").read_bytes().split(b"\0")
        if len(args) > 1 and Path(args[0].decode()).name in ("bash", "sh") and \
                Path(args[1].decode()).name == "deploy-dashboard.sh":
            other.append(int(proc.name))
    except (FileNotFoundError, PermissionError, ProcessLookupError):
        continue
if other:
    raise SystemExit(f"Another deployment is active: {other}; no upload attempted")

(OUT / "publication-serialization03.json").write_text(json.dumps({
    "wait_started": started,
    "observed_exit_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
    "canonical_pid": PID,
    "canonical_start_ticks": START,
    "signals_sent": False,
    "other_deployments_observed": other,
    "canonical_success_inferred": False,
}, indent=2) + "\n")
print("Observed canonical deployment exit; starting normal release gates", flush=True)
raise SystemExit(subprocess.call([
    sys.executable, str(OUT / "deploy-reviewed.py"), "--run", "03", "--port", "8820"
], cwd=ROOT))
