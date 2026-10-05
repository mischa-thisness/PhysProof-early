#!/usr/bin/env python3
"""R2 independent_check (READ-ONLY). Re-derives the union checks WITHOUT importing apply.py:
loads each input with `git show` / the main checkout file and the MERGED file from a dry-run
tree, and compares multisets of canonical records.
  python3 independent_check.py DRYRUN_OUT_DIR
"""
import json, subprocess, sys, os, collections
R = "/home/mischa/projects/PhysProof"
REFS = {"BASE": "93871365e", "OURS": "fa82c1040", "THEIRS2": "39e63df19", "CODEX": "d9a7e1e9b"}
tree = os.path.join(sys.argv[1], "tree")
c = lambda o: json.dumps(o, sort_keys=True)
def inputs(path, parse):
    d = {}
    for n, ref in REFS.items():
        p = subprocess.run(["git", "-C", R, "show", f"{ref}:{path}"], capture_output=True)
        d[n] = parse(p.stdout.decode()) if p.returncode == 0 else []
    d["MAIN"] = parse(open(os.path.join(R, path), encoding="utf-8").read())
    return d, parse(open(os.path.join(tree, path), encoding="utf-8").read())
jl = lambda t: [json.loads(l) for l in t.splitlines() if l.strip()]
fails = 0
def verdict(name, missing, dup, extra):
    global fails
    ok = not missing and not dup and not extra
    fails += (not ok)
    print(f"  {'OK  ' if ok else 'FAIL'} {name}: missing {len(missing)} duplicated {len(dup)} unexplained-extra {len(extra)}")
    for m in (missing + dup + extra)[:5]:
        print("      ", str(m)[:200])

# 1. proof-kind-history: undo the documented transforms on MERGED, then multiset-compare
ins, M = inputs(".proof-kind-history.jsonl", jl)
print(".proof-kind-history.jsonl", {k: len(v) for k, v in ins.items()}, "MERGED", len(M))
undone, variants = [], []
for r in M:
    r = dict(r)
    if "merge_rekey" in r:
        r["session"] = r.pop("merge_rekey")["was_session"]
    for v in r.pop("merge_variants", {}).get("variants", []):
        variants.append(c({**r, **v["fields"]}))
    undone.append(c(r))
have = collections.Counter(undone)
allin = set()
for n, rows in ins.items():
    keys = [str(x["session"]) for x in rows]
    assert len(keys) == len(set(keys)), n
    # a MAIN row for 913 that is NOT the Mac's 913 row maps to the re-keyed 917 row
    miss = [x for x in rows if have[c(x)] == 0 and c(x) not in variants]
    allin |= {c(x) for x in rows}
    verdict(f"every {n} row present (identical / re-key undone / listed variant)", miss, [], [])
verdict("MERGED session keys unique; every MERGED row (transforms undone) comes from an input",
        [], [k for k, n in collections.Counter(str(r["session"]) for r in M).items() if n > 1],
        [u for u in undone if u not in allin])
m913 = [r for r in M if r["session"] == 913][0]; t913 = [r for r in ins["THEIRS2"] if r["session"] == 913][0]
d913 = [r for r in ins["MAIN"] if r["session"] == 913][0]; m917 = [r for r in M if r["session"] == 917][0]
print("   Mac 913 row kept:", m913 == t913, "| local 913 row now keyed 917:", {**{k: v for k, v in m917.items() if k != 'merge_rekey'}, 'session': 913} == d913,
      "| both 913 facts present once:", have[c(t913)] == 1 and have[c(d913)] == 1)

# 2. retrospective, 3. proof-metrics: plain union, no transforms
for path, sel, key in ((".retrospective.json", lambda t: json.loads(t)["sessions"], "session"),
                       (".proof-metrics-db", lambda t: json.loads(t), "timestamp")):
    ins, M = inputs(path, sel)
    print(path, {k: len(v) for k, v in ins.items()}, "MERGED", len(M))
    have = collections.Counter(c(x) for x in M)
    union = set()
    for n, rows in ins.items():
        union |= {c(x) for x in rows}
        verdict(f"every {n} record present exactly once, unchanged", [x[key] for x in rows if have[c(x)] != 1], [], [])
    verdict("MERGED == set union of inputs (no duplicate key, no extra)", [],
            [k for k, n in collections.Counter(str(x[key]) for x in M).items() if n > 1], [x[key] for x in M if c(x) not in union])

# 4. process-experiments
ins, M = inputs(".process-experiments.jsonl", jl)
print(".process-experiments.jsonl", {k: len(v) for k, v in ins.items()}, "MERGED", len(M))
undone = {}
for r in M:
    r = dict(r)
    for f, wn in r.pop("merge_rekey", {}).get("fields", {}).items():
        assert r[f] == wn["now"]; r[f] = wn["was"]
    undone[r["id"]] = r
for n in ("OURS", "MAIN"):
    verdict(f"every {n} record present exactly once (re-key undone)", [x["id"] for x in ins[n] if undone.get(x["id"]) != x], [], [])
for n in ("BASE", "THEIRS2", "CODEX"):
    ch = [x["id"] for x in ins[n] if undone.get(x["id"]) != x]
    print(f"   {n}: ids all present: {all(x['id'] in undone for x in ins[n])}; records whose content the local seat later updated in place (OURS commit): {ch}")
verdict("MERGED ids unique, all from inputs", [], [k for k, n in collections.Counter(r["id"] for r in M).items() if n > 1],
        [i for i in undone if i not in {x["id"] for x in ins["MAIN"]}])
print("   913 left in created_session/measured_session:", [(r["id"], f) for r in M for f in ("created_session", "measured_session") if r.get(f) == 913])

# 5. sorry-db history
ins, M = inputs(".sorry-db", lambda t: json.loads(t)["sorrys"])
print(".sorry-db sorrys[]", {k: len(v) for k, v in ins.items()}, "MERGED", len(M))
k = lambda r: (r["file"], r["name"])
mb = {k(r): r for r in M}
for n, rows in ins.items():
    drop = {"line", "blocks"}
    bad = [k(r) for r in rows if k(r) not in mb or {a: b for a, b in r.items() if a not in drop} != {a: b for a, b in mb[k(r)].items() if a not in drop}]
    verdict(f"every {n} record present, identical outside the scan-derived fields line/blocks", bad, [], [])
print("RESULT:", "ALL OK" if fails == 0 else f"{fails} FAILED")
sys.exit(1 if fails else 0)
