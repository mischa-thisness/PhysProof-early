#!/usr/bin/env python3
"""S1 union builder. Reads three versions of each history-bearing store and writes
the union into  <unit>/union/<store>.  Touches NO tracked file.

  B = git show 93871365e:FILE      (merge base == OURS-HEAD for these stores)
  D = /home/mischa/projects/PhysProof/FILE   (main checkout working tree, s913 live)
  T = git show bcf4c0c76:FILE      (Mac line)

Mac sessions 913, 914, 915 are re-keyed "913m", "914m", "915m" (owner decision s905,
precedent 8b0a50c80: string keys "902m".. in the same stores).
Run:  python3 build_unions.py        (exit 0 = every count check passed)
"""
import json, os, subprocess, sys

R = "/home/mischa/projects/PhysProof"
U = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(U, "union")
BASE, THEIRS = "93871365e", "bcf4c0c76"
MAC = {913: "913m", 914: "914m", 915: "915m", "913": "913m", "914": "914m", "915": "915m"}
os.makedirs(OUT, exist_ok=True)
ok = True


def show(ref, f):
    return subprocess.run(["git", "-C", R, "show", f"{ref}:{f}"], capture_output=True, text=True, check=True).stdout


def dirty(f):
    return open(os.path.join(R, f), encoding="utf-8").read()


def check(name, got, want):
    global ok
    flag = "OK " if got == want else "FAIL"
    if got != want:
        ok = False
    print(f"  [{flag}] {name}: {got} (expected {want})")


def order(k):  # N < "Nm" < N+1  (same rule as push-dashboard.sh _sess_order)
    s = str(k); n = s.rstrip("m")
    return (int(n) if n.isdigit() else 0, s != n)


# ---- 1. .proof-kind-history.jsonl : key = session, upsert ------------------
f = ".proof-kind-history.jsonl"
print(f)
rows = lambda txt: [json.loads(l) for l in txt.splitlines() if l.strip()]
b, d, t = rows(show(BASE, f)), rows(dirty(f)), rows(show(THEIRS, f))
bk = {r["session"] for r in b}
u = {r["session"]: r for r in b}
for r in d:                       # local wins for local keys (912 re-dated, 913 new)
    u[r["session"]] = r
mac_new = [r for r in t if r["session"] not in bk]
for r in mac_new:
    r = dict(r); r["session"] = MAC[r["session"]]; u[r["session"]] = r
changed_base_T = [r["session"] for r in t if r["session"] in bk and r not in b]
check("Mac rows that modify a BASE row (must be none)", changed_base_T, [])
check("Mac new sessions", sorted(r["session"] for r in mac_new), [913, 914, 915])
out = [u[k] for k in sorted(u, key=order)]
with open(os.path.join(OUT, f), "w") as fh:
    for r in out:
        fh.write(json.dumps(r) + "\n")
check("rows", len(out), len(b) + (len(d) - len(b)) + 3)          # 332 + 1 + 3 = 336
check("rows absolute", len(out), 336)
check("every D row present", all(r in out for r in d), True)
check("no duplicate session key", len({str(r["session"]) for r in out}), len(out))

# ---- 2. .retrospective.json : key = session (rolling 100 in the writer) ----
f = ".retrospective.json"
print(f)
b, d, t = json.loads(show(BASE, f)), json.loads(dirty(f)), json.loads(show(THEIRS, f))
bk = {str(s["session"]) for s in b["sessions"]}
u = {str(s["session"]): s for s in b["sessions"]}
for s in d["sessions"]:
    u[str(s["session"])] = s
mac_new = [s for s in t["sessions"] if str(s["session"]) not in bk]
check("Mac new sessions", [s["session"] for s in mac_new], [913, 914, 915])
check("Mac/BASE common records identical", all(s in b["sessions"] for s in t["sessions"] if str(s["session"]) in bk), True)
for s in mac_new:
    s = dict(s); s["session"] = MAC[s["session"]]; u[s["session"]] = s
res = dict(d)
res["sessions"] = [u[k] for k in sorted(u, key=order)]
json.dump(res, open(os.path.join(OUT, f), "w"), indent=2)
check("records", len(res["sessions"]), 104)                      # B 100 + local 912 + Mac 3
check("local 912 present", any(s["session"] == 912 for s in res["sessions"]), True)

# ---- 3. .proof-metrics-db : key = timestamp (rolling 100 in the writer) ----
f = ".proof-metrics-db"
print(f)
b, d, t = json.loads(show(BASE, f)), json.loads(dirty(f)), json.loads(show(THEIRS, f))
u = {}
for src in (b, t, d):
    for r in src:
        if r["timestamp"] in u and u[r["timestamp"]] != r:
            ok = False; print("  [FAIL] timestamp collision with different payload", r["timestamp"])
        u[r["timestamp"]] = r
res = [u[k] for k in sorted(u)]
json.dump(res, open(os.path.join(OUT, f), "w"), indent=2)
check("records", len(res), 106)                                  # B 100 + D 2 + T 4

# ---- 4. .journal-quality.json : key = session string ----------------------
f = ".journal-quality.json"
print(f)
b, d, t = json.loads(show(BASE, f)), json.loads(dirty(f)), json.loads(show(THEIRS, f))
check("main checkout == BASE", d == b, True)
new = [k for k in t["entries"] if k not in b["entries"]]
check("Mac new entries", new, ["913", "914", "915"])
check("Mac/BASE common entries identical", all(t["entries"][k] == b["entries"][k] for k in b["entries"]), True)
res = dict(b); res["entries"] = dict(b["entries"])
for k in new:
    res["entries"][MAC[k]] = t["entries"][k]
res["entries"] = {k: res["entries"][k] for k in sorted(res["entries"], key=order)}
res["count"] = len(res["entries"]); res["mean"] = t["mean"]; res["at_ceiling"] = t["at_ceiling"]; res["generated"] = t["generated"]
json.dump(res, open(os.path.join(OUT, f), "w"), indent=1, ensure_ascii=False)
check("entries", len(res["entries"]), 816)

# ---- 5. stores where the union is exactly one side (verified, not built) ---
print(".proposals.json")
b, d, t = json.loads(show(BASE, ".proposals.json")), json.loads(dirty(".proposals.json")), json.loads(show(THEIRS, ".proposals.json"))
check("main checkout == BASE", d == b, True)
check("ids identical", [p["id"] for p in b["proposals"]] == [p["id"] for p in t["proposals"]], True)
check("changed ids", [p["id"] for p, q in zip(b["proposals"], t["proposals"]) if p != q],
      ["prop-2026-08-30-001", "prop-2026-08-31-001", "prop-2026-09-01-001"])
print(".sorry-db")
b, d, t = json.loads(show(BASE, ".sorry-db")), json.loads(dirty(".sorry-db")), json.loads(show(THEIRS, ".sorry-db"))
key = lambda r: (r.get("file"), r.get("name"))
strip = lambda r: {k: v for k, v in r.items() if k not in ("line", "blocks")}
check("sorry records B/D/T", (len(b["sorrys"]), len(d["sorrys"]), len(t["sorrys"])), (864, 864, 864))
check("records identical modulo line/blocks (D)", {key(r): strip(r) for r in b["sorrys"]} == {key(r): strip(r) for r in d["sorrys"]}, True)
check("records identical modulo line/blocks (T)", {key(r): strip(r) for r in b["sorrys"]} == {key(r): strip(r) for r in t["sorrys"]}, True)
check("stats identical B==D==T", b["stats"] == d["stats"] == t["stats"], True)
print(".emission-compliance.json")
b, d, t = [json.loads(x)["sessions"] for x in (show(BASE, ".emission-compliance.json"), dirty(".emission-compliance.json"), show(THEIRS, ".emission-compliance.json"))]
check("records identical B==D==T", b == d == t, True)

print("ALL CHECKS PASSED" if ok else "SOME CHECK FAILED")
sys.exit(0 if ok else 1)
