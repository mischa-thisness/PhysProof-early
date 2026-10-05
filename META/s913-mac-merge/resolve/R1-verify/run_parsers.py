#!/usr/bin/env python3
"""R1-verify: run THEIRS2's heartbeat parsers/lint on the merged file, in a fenced scratch tree.

Mine, not R1's. Scripts executed (all read in full by me first, at the THEIRS2 blobs):
  scripts/_heartbeat_re.py  scripts/plg_lib.py  scripts/extract-heartbeats.py
  scripts/extract-heartbeat-signals.py  scripts/heartbeat-lint.py  scripts/extract-heartbeat-digest.py
None of them imports subprocess/socket/urllib or calls git; writes are limited to ROOT/heartbeats.json and
ROOT/.heartbeat-signals.json where ROOT = the scratch tree.

usage: run_parsers.py SCRATCH_ROOT OUT_DIR
  SCRATCH_ROOT must be outside every git worktree (checked: no ancestor holds a .git entry).
"""
import json
import os
import subprocess
import sys
from pathlib import Path

REPO = "/home/mischa/projects/PhysProof"
R1 = Path("/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R1")
THEIRS2, OURS, CODEX = "39e63df19", "fa82c1040", "d9a7e1e9b"
SCRIPTS = ["scripts/_heartbeat_re.py", "scripts/plg_lib.py", "scripts/extract-heartbeats.py",
           "scripts/extract-heartbeat-signals.py", "scripts/heartbeat-lint.py",
           "scripts/extract-heartbeat-digest.py", "Claude.Nature.md"]

scratch_root = Path(sys.argv[1]).resolve()
out = Path(sys.argv[2]).resolve()
out.mkdir(parents=True, exist_ok=True)
for q in [scratch_root, *scratch_root.parents]:
    if (q / ".git").exists():
        sys.exit("REFUSE: %s is inside a git worktree (%s)" % (scratch_root, q))
fails, notes = [], []


def ck(cond, label):
    print("  [%s] %s" % ("ok" if cond else "DEFECT", label))
    if not cond:
        fails.append(label)
    return cond


def show(ref, path):
    return subprocess.run(["git", "-C", REPO, "show", "%s:%s" % (ref, path)], capture_output=True, check=True).stdout


def tree(name, hb_bytes):
    d = scratch_root / name
    if d.exists():
        sys.exit("REFUSE: %s exists (use a fresh scratch root)" % d)
    d.mkdir(parents=True)
    ar = subprocess.run(["git", "-C", REPO, "archive", THEIRS2, *SCRIPTS], capture_output=True, check=True)
    subprocess.run(["tar", "-x", "-C", str(d)], input=ar.stdout, check=True)
    (d / "heartbeats.md").write_bytes(hb_bytes)
    return d


def run(d, *argv):
    env = {k: v for k, v in os.environ.items() if not k.startswith("PHYSPROOF_")}
    env["GIT_CEILING_DIRECTORIES"] = str(scratch_root.parent)
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    p = subprocess.run([sys.executable, *argv], cwd=str(d), env=env, capture_output=True)
    return p.returncode, p.stdout.decode("utf-8", "replace"), p.stderr.decode("utf-8", "replace")


merged_bytes = (R1 / "heartbeats.merged.md").read_bytes()
T = {"merged": tree("merged", merged_bytes), "theirs2": tree("theirs2", show(THEIRS2, "heartbeats.md")),
     "ours": tree("ours", show(OURS, "heartbeats.md")), "codex": tree("codex", show(CODEX, "heartbeats.md"))}
print("scratch root: %s" % scratch_root)
before = {k: sorted(str(p.relative_to(d)) for p in d.rglob("*") if p.is_file()) for k, d in T.items()}

print("\n== P1. extract-heartbeats.py --json ==")
feed = {}
for k, d in T.items():
    rc, so, se = run(d, "scripts/extract-heartbeats.py", "--json")
    ck(rc == 0, "%s: exit %d %s" % (k, rc, se.strip()[-200:]))
    feed[k] = json.loads(so)
M, TH = feed["merged"], feed["theirs2"]
print("  merged: count %s latest_label %s latest %s" % (M["count"], M["latest_label"], json.dumps(M["latest"], ensure_ascii=False)))
print("  theirs2: count %s latest_label %s latest %s" % (TH["count"], TH["latest_label"], json.dumps(TH["latest"], ensure_ascii=False)))
ck(M["count"] == 684 and TH["count"] == 678, "counts 684 / 678")
ck(M["entries"][6:] == TH["entries"], "merged feed entries[6:] are JSON-identical to THEIRS2's 678 feed entries (every field)")
for e in M["entries"][:6]:
    print("  top entry: n=%s session=%r date=%s time=%s title=%r plg=%s svg=%dB body_md starts %r"
          % (e["n"], e["session"], e["date"], e["time"], e["title"], e.get("plg"), len(e["svg"]), e["body_md"][:44]))
src_feed = {(680, "ours", 672), (681, "ours", 673), (682, "codex", 674), (683, "codex", 675), (684, "codex", 676), (685, "codex", 677)}
for new, s, old in sorted(src_feed, reverse=True):
    em = next(e for e in M["entries"] if e["n"] == new)
    cands = [e for e in feed[s]["entries"] if e["n"] == old]
    es = cands[0]
    diff = sorted(f for f in set(em) | set(es) if em.get(f) != es.get(f))
    exp = ["body_md", "label", "n"] + (["session"] if s == "ours" else [])
    ck(len(cands) == 1 and diff == sorted(exp), "feed %d vs %s %d: differing fields %s (expected %s)" % (new, s, old, diff, sorted(exp)))
    first, _, rest = em["body_md"].partition("\n")
    ck(first.startswith("> **Provenance (merged s917, 2026-10-05).** ") and rest.lstrip("\n") == es["body_md"],
       "feed %d: body_md == provenance line + blank + source body_md" % new)
    ck(em["session"] == ("917" if s == "ours" else "912"), "feed %d: session field %r" % (new, em["session"]))
by_sess = {}
for e in M["entries"][:20]:
    by_sess.setdefault(e["session"], []).append(e["n"])
print("  top-20 feed entries by session: %s" % by_sess)
by_sess_t = {}
for e in TH["entries"][:14]:
    by_sess_t.setdefault(e["session"], []).append(e["n"])
print("  THEIRS2 top-14 feed entries by session: %s" % by_sess_t)
# date order of the top of the feed (document order) - reported, not judged here
top = [(e["n"], e["date"], e["time"]) for e in M["entries"][:16]]
inv = [(a, b) for a, b in zip(top, top[1:]) if (a[1], a[2]) < (b[1], b[2])]
print("  feed order top 16 (n, date, time): %s" % top)
print("  adjacent pairs where the entry listed FIRST is OLDER than the one after it: %s" % inv)
topt = [(e["n"], e["date"], e["time"]) for e in TH["entries"][:60]]
invt = [(a, b) for a, b in zip(topt, topt[1:]) if (a[1], a[2]) < (b[1], b[2])]
print("  same measure on THEIRS2's top 60: %s" % invt)

print("\n== P2. heartbeat-lint.py ==")
for k, args in (("merged", ["--strict"]), ("theirs2", ["--strict"]), ("ours", ["--strict"]), ("codex", ["--strict"]),
                ("merged", ["--strict", "--recent", "6"]), ("merged", ["--strict", "--recent", "14"]),
                ("merged", ["--strict", "--recent", "26"]), ("theirs2", ["--strict", "--recent", "20"]),
                ("merged", ["--check"]), ("theirs2", ["--check"])):
    rc, so, se = run(T[k], "scripts/heartbeat-lint.py", *args)
    name = "lint-%s%s.out" % (k, "".join(args).replace("--", "-"))
    (out / name).write_text("$ heartbeat-lint.py %s (tree %s)\nexit %d\n--- stdout\n%s--- stderr\n%s" % (" ".join(args), k, rc, so, se), encoding="utf-8")
    keep = [x.strip() for x in so.splitlines() if any(t in x for t in ("BODYLESS", "bodyless", "PLG", "DUPLICATE", "duplicate n", "CROSS-PATH", "cross-path", "gaps", "heartbeat-lint:", "00:00", "koan"))]
    print("  %-8s %-22s exit %d | %s" % (k, " ".join(args), rc, " | ".join(keep)))
    notes.append((k, tuple(args), rc, so))
get = lambda k, a: next(n for n in notes if n[0] == k and n[1] == tuple(a))
m_strict, t_strict = get("merged", ["--strict"]), get("theirs2", ["--strict"])
import re
ids = lambda s: sorted(set(re.findall(r"#(\d+)", " ".join(x for x in s.splitlines() if "PLG MISSING" in x or "BODYLESS" in x))))
print("  strict findings: merged %s (exit %d) ; theirs2 %s (exit %d)" % (ids(m_strict[3]), m_strict[2], ids(t_strict[3]), t_strict[2]))
ck(set(ids(m_strict[3])) <= set(ids(t_strict[3])), "every strict finding on merged is already a strict finding on THEIRS2 (no new finding)")
ck(get("merged", ["--strict", "--recent", "6"])[2] == 0, "merged --strict --recent 6 exits 0 (the six new entries are structurally clean)")
ck("cross-path count: canonical=bash=684" in m_strict[3], "cross-path count canonical=bash=684")
dl = lambda s: [x.strip() for x in s.splitlines() if "DUPLICATE" in x or "duplicate n" in x]
ck(dl(m_strict[3]) == dl(t_strict[3]), "duplicate-n line identical to THEIRS2's: %s" % dl(m_strict[3]))
gl = lambda s: [x.strip() for x in s.splitlines() if "gaps" in x]
print("  gaps line merged: %s | theirs2: %s" % (gl(m_strict[3]), gl(t_strict[3])))
print("  NOTE strict exit: merged %d, theirs2 %d, ours %d, codex %d" % (m_strict[2], t_strict[2], get("ours", ["--strict"])[2], get("codex", ["--strict"])[2]))

print("\n== P3. extract-heartbeat-signals.py vs R1's heartbeat-signals.merged.json ==")
rc, so, se = run(T["merged"], "scripts/extract-heartbeat-signals.py")
ck(rc == 0, "generator exit %d %s" % (rc, se.strip()[-200:]))
(out / "signals-brief.merged.out").write_text(so, encoding="utf-8")
gen_bytes = (T["merged"] / ".heartbeat-signals.json").read_bytes()
(out / "heartbeat-signals.regenerated-by-verifier.json").write_bytes(gen_bytes)
r1_bytes = (R1 / "heartbeat-signals.merged.json").read_bytes()
g, r = json.loads(gen_bytes), json.loads(r1_bytes)
print("  generated_at: mine %s ; R1's %s" % (g.get("generated_at"), r.get("generated_at")))
g2, r2 = dict(g), dict(r)
g2.pop("generated_at"); r2.pop("generated_at")
ck(g2 == r2, "JSON equality ignoring generated_at")
ck(list(g.keys()) == list(r.keys()), "top-level key order identical: %s" % list(r.keys()))
gl_, rl_ = gen_bytes.split(b"\n"), r1_bytes.split(b"\n")
dlines = [i for i, (a, b) in enumerate(zip(gl_, rl_)) if a != b]
ck(len(gl_) == len(rl_) and all(b'"generated_at"' in rl_[i] for i in dlines) and len(dlines) <= 1,
   "byte comparison line by line: %d lines each; differing lines: %s (only the generated_at line may differ)" % (len(rl_), [(i + 1, rl_[i][:60]) for i in dlines]))
print("  totals: total_heartbeats %s most_recent_number %s total_words %s" % (r["total_heartbeats"], r["most_recent_number"], r["total_words"]))
# compare with the worktree's stage-3 (THEIRS2) committed file: rows other than the six
th = json.loads(show(THEIRS2, ".heartbeat-signals.json"))
old = [h for h in r["heartbeats"] if h["number"] < 680]
delta = merged_bytes.count(b"\n") - show(THEIRS2, "heartbeats.md").count(b"\n")
ck(old == [dict(h, line_start=h["line_start"] + delta) for h in th["heartbeats"]],
   "R1's file: the 678 THEIRS2 rows equal THEIRS2's COMMITTED rows except line_start + %d" % delta)
for h in r["heartbeats"][:6]:
    print("  row %s: date %s session %s title %r words %s affect %s patterns %s files %s sections %s line_start %s"
          % (h["number"], h["date"], h["session"], h["title"], h["word_count"], h["affect"], h["patterns"], h["files_cited"], h["sections"], h["line_start"]))
ours_s, codex_s = json.loads(show(OURS, ".heartbeat-signals.json")), json.loads(show(CODEX, ".heartbeat-signals.json"))
for new, s, old_n in ((685, codex_s, 677), (684, codex_s, 676), (683, codex_s, 675), (682, codex_s, 674), (681, ours_s, 673), (680, ours_s, 672)):
    hm = next(h for h in r["heartbeats"] if h["number"] == new)
    hs = next(h for h in s["heartbeats"] if h["number"] == old_n)
    diff = sorted(f for f in hm if hm[f] != hs.get(f))
    print("  row %d vs committed source row %d: differing fields %s ; sections %s -> %s ; words %s -> %s"
          % (new, old_n, diff, hs["sections"], hm["sections"], hs["word_count"], hm["word_count"]))
    ck(set(diff) <= {"number", "session", "word_count", "line_start", "sections"},
       "row %d: only number/session/word_count/line_start/sections may differ from the source's committed row" % new)
print("  recent_20_aggregate merged: %s" % json.dumps(r["recent_20_aggregate"], ensure_ascii=False))
print("  recent_20_aggregate THEIRS2: %s" % json.dumps(th["recent_20_aggregate"], ensure_ascii=False))

print("\n== P4. extract-heartbeat-digest.py --last 8 on merged ==")
rc, so, se = run(T["merged"], "scripts/extract-heartbeat-digest.py", "--last", "8")
(out / "digest.merged.out").write_text(so, encoding="utf-8")
heads = [x for x in so.splitlines() if x.startswith("### Heartbeat")]
print("  exit %d; headings: %s" % (rc, heads))
ck(rc == 0 and len(heads) == 8, "digest renders 8 entries")

print("\n== P5. files written inside the scratch trees ==")
for k, d in T.items():
    after = sorted(str(p.relative_to(d)) for p in d.rglob("*") if p.is_file())
    new = sorted(set(after) - set(before[k]))
    print("  %s: new files %s" % (k, new))
    ck(set(new) <= {".heartbeat-signals.json", "heartbeats.json"}, "%s: scripts wrote only their documented outputs" % k)

print("\nRESULT: %s (%d defect line(s))" % ("NO DEFECT FOUND BY THIS SCRIPT" if not fails else "DEFECTS", len(fails)))
for f in fails:
    print("   - " + f)
sys.exit(1 if fails else 0)
