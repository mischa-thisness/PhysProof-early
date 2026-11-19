"""Collect the recorded atlas results of the session-1062 loop gate runs (read-only)."""
import json, os, re, sys, time
S = "/home/mischa/projects/PhysProof-scratch"
L = S + "/loop-2026-11-15"
scripts = {}
for f in sorted(os.listdir(L)):
    if re.fullmatch(r"gates\d*\.sh", f):
        txt = open(os.path.join(L, f)).read()
        d = re.search(r"^D=([^;\s]+)", txt, re.M).group(1)
        line = next(l for l in txt.splitlines() if "build-proof-atlas.py" in l)
        scripts[os.path.basename(d)] = {"script": f, "zopfliEnvSet": "PHYSPROOF_ATLAS_ZOPFLI_PYTHON=" in line,
                                         "cwd": re.search(r"^cd (\S+)", txt, re.M).group(1)}
rows = []
for d in ["gates-1115-pre", "gates-1115", "gates-1118-pre", "gates-1118-final", "gates-1119-land",
          "gates-1119-w3pre", "gates-1119-w3land"]:
    log = os.path.join(S, d, "atlas.log")
    txt = open(log).read()
    m = re.search(r"\(hash (\w+), (\d+) nodes, bin\.gz (\d+) B", txt)
    f = re.search(r"HARD FAIL: atlas bin\.gz is (\d+) bytes", txt)
    row = {"run": d, "logMtimeLocal": time.strftime("%Y-%m-%dT%H:%M", time.localtime(os.path.getmtime(log))),
           **scripts.get(d, {"script": None, "zopfliEnvSet": None})}
    if m:
        row.update(hash=m.group(1), nodes=int(m.group(2)), binGz=int(m.group(3)), budgetPass=True)
    elif f:
        row.update(hash=None, nodes=None, binGz=int(f.group(1)), budgetPass=False)
    row["zopfliLogLines"] = [l for l in txt.splitlines() if "Zopfli" in l]
    rows.append(row)
loop_wt = "/home/mischa/projects/PhysProof/.worktrees/claude-loop-2026-11-07"
out = {"source": "atlas.log of each gate directory under %s and the gates*.sh that wrote it" % S,
       "loopWorktreeDefaultZopfliPathExistsNow": os.path.exists(loop_wt + "/.venv/atlas-compression/bin/python"),
       "note": "the producer logs nothing when Zopfli succeeds or is absent, so a run's compressor is "
               "inferred from its script's environment and the host, except where a retained bin was "
               "recompressed (see compressor-*.json)",
       "runs": rows}
json.dump(out, sys.stdout, indent=1)
