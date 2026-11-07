#!/usr/bin/env python3
"""Read-only provenance check for the PhysProof modules in the import closure.
Reports: sources modified against HEAD, oleans older than their source, and an olean SHA-256 list."""
import hashlib, os, subprocess, sys
R = "/home/mischa/projects/PhysProof"
D = sys.argv[1]
mods = [l.strip() for l in open(f"{D}/notes/integrator/phys-import-closure.txt") if l.strip()]
env = dict(os.environ, GIT_OPTIONAL_LOCKS="0")
head = subprocess.check_output(["git", "-C", R, "--no-optional-locks", "rev-parse", "HEAD"], env=env, text=True).strip()
paths = [m.replace(".", "/") + ".lean" for m in mods]
status = subprocess.check_output(["git", "-C", R, "--no-optional-locks", "status", "--porcelain", "--"] + paths, env=env, text=True)
stale, missing, rows = [], [], []
for m, p in zip(mods, paths):
    src = f"{R}/{p}"
    ol = f"{R}/.lake/build/lib/lean/{m.replace('.', '/')}.olean"
    if not (os.path.exists(src) and os.path.exists(ol)):
        missing.append(m)
        continue
    if os.path.getmtime(ol) < os.path.getmtime(src):
        stale.append(m)
    rows.append((hashlib.sha256(open(ol, "rb").read()).hexdigest(), m, int(os.path.getmtime(ol))))
newest = max(r[2] for r in rows)
with open(f"{D}/notes/integrator/phys-import-oleans.sha256", "w") as f:
    for h, m, _ in rows:
        f.write(f"{h}  {m}\n")
print(f"HEAD {head}")
print(f"modules {len(mods)} hashed {len(rows)}")
print(f"sources differing from HEAD in the closure: {status.strip() or 'none'}")
print(f"oleans older than source: {stale or 'none'}")
print(f"missing: {missing or 'none'}")
print("newest olean mtime (UTC):", subprocess.check_output(["date", "-u", "-d", f"@{newest}"], text=True).strip())
log = subprocess.check_output(["git", "-C", R, "--no-optional-locks", "log", "-1", "--format=%H %cI", "--"] + paths, env=env, text=True).strip()
print("last commit touching the closure's sources:", log)
