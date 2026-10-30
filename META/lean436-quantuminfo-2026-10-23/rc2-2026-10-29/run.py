#!/usr/bin/env python3
"""Record package input identities around an explicitly requested wrapper/check command."""
import datetime, hashlib, json, os, pathlib, subprocess, sys, time
OUT = pathlib.Path(__file__).resolve().parent
ROOT = OUT.parents[2]
PKG = ROOT / ".lake/packages/quantumInfo"
name, *command = sys.argv[1:]
assert name and command
receipt = OUT / (name + ".json")
log = OUT / (name + ".log")
assert not receipt.exists() and not log.exists()
def git(*args):
    return subprocess.check_output(["git", "-C", str(PKG), *args], text=True).strip()
def snapshot():
    files = git("ls-files", "-z").split("\0")
    return {f: hashlib.sha256((PKG/f).read_bytes()).hexdigest() for f in files
        if f and (f.endswith(".lean") or f in ["lean-toolchain", "lake-manifest.json"])}
env = os.environ.copy()
for k in ["PHYSPROOF_SESSION_ID", "LAKE_NO_LOCK", "LAKE_BUILD_LOG"]: env.pop(k, None)
env.update(LEAN_NUM_THREADS="2", LAKE_NO_EMIT="1", LAKE_QUIET="1",
    MATHLIB_NO_CACHE_ON_UPDATE="1", PHYSPROOF_AGENT="Codex QuantumInfo RC2 migration worker",
    PHYSPROOF_INVESTIGATION_ID="lean436-rc2-quantuminfo-2026-10-29")
# The wrapper tees to its own log; preserve that output separately from parent capture.
env["LAKE_BUILD_LOG"] = str(OUT / (name + "-wrapper.log"))
before, head = snapshot(), git("rev-parse", "HEAD")
started = datetime.datetime.now(datetime.timezone.utc).isoformat()
t0=time.monotonic()
with log.open("wb") as f:
    p=subprocess.run(command,cwd=PKG,env=env,stdout=f,stderr=subprocess.STDOUT)
after = snapshot()
d={"recorded_at":started,"command":command,"cwd":str(PKG),"exit_code":p.returncode,
   "elapsed_seconds":round(time.monotonic()-t0,3),"head_before":head,"head_after":git("rev-parse","HEAD"),
   "inputs_unchanged":before==after,"source_sha256_before":before,"source_sha256_after":after,
   "log_sha256":hashlib.sha256(log.read_bytes()).hexdigest(),"lean_num_threads":2,
   "lake_no_emit":True,"evidence_grade":"ordinary local compilation or dependency operation; not external-kernel certification"}
receipt.write_text(json.dumps(d,indent=2)+"\n")
print(json.dumps({k:v for k,v in d.items() if not k.startswith("source_sha256")}))
print(log.read_text(errors="replace")[-7000:])
sys.exit(p.returncode)
