#!/usr/bin/env python3
"""R2-verify: independent record-set check of R2's dry-run output.
Shares no code with R2's apply.py / independent_check.py. Read-only on both checkouts.
usage: verify_unions.py DRYRUN_DIR   (DRYRUN_DIR/tree/<path>, DRYRUN_DIR/snapshot-main.json)
"""
import sys, os, json, subprocess, hashlib, re, collections

MAIN = "/home/mischa/projects/PhysProof"
REFS = {"BASE": "93871365e", "OURS": "fa82c1040", "THEIRS2": "39e63df19", "CODEX": "d9a7e1e9b"}
DR = os.path.abspath(sys.argv[1])
ENV = dict(os.environ, GIT_OPTIONAL_LOCKS="0")
FAILS = []


def blob(ref, path):
    p = subprocess.run(["git", "-C", MAIN, "show", f"{REFS[ref]}:{path}"], capture_output=True, env=ENV)
    return p.stdout if p.returncode == 0 else None


def merged(path):
    return open(os.path.join(DR, "tree", path), "rb").read()


SNAP = json.load(open(os.path.join(DR, "snapshot-main.json")))


def mainfile(path):
    b = open(os.path.join(MAIN, path), "rb").read()
    s = SNAP["files"][path]
    if path == "JOURNAL/activity.log":
        b = b[: s["bytes_used"]]
    ok = hashlib.sha256(b).hexdigest() == s["sha256_used"]
    say(ok, f"{path}: main working file (my read) == what apply.py's dry run read (sha256)")
    return b


def say(ok, msg, detail=None):
    print(("  ok   " if ok else "  FAIL ") + msg + ("" if detail is None else f"  :: {detail}"))
    if not ok:
        FAILS.append(msg)


def head(s):
    print("\n" + "#" * 8 + " " + s)


def cj(o):
    return json.dumps(o, sort_keys=True, ensure_ascii=False, separators=(",", ":"))


# ---------------------------------------------------------------- activity.log
head("JOURNAL/activity.log")
p = "JOURNAL/activity.log"
B, O, T, C = (blob(r, p) for r in ("BASE", "OURS", "THEIRS2", "CODEX"))
D = mainfile(p)
M = merged(p)
say(O == B, "OURS == BASE")
say(T[: len(B)] == B, "THEIRS2[:len(BASE)] == BASE bytes")
say(D[: len(B)] == B, "MAIN[:len(BASE)] == BASE bytes")
say(T[: len(C)] == C, "CODEX is a byte prefix of THEIRS2", f"codex {len(C)} bytes, lines {C.count(10)}")
say(M[: len(T)] == T, "MERGED[:len(THEIRS2)] == THEIRS2 bytes (no Mac or BASE line altered or reordered)")
local = D[len(B):]
tail = M[len(T):]
say(len(local) == len(tail), "local block and merged tail have equal byte length", (len(local), len(tail)))
ll, tl = local.split(b"\n"), tail.split(b"\n")
say(len(ll) == len(tl) and ll[-1] == b"" and tl[-1] == b"", "same number of lines, both end with newline", (len(ll) - 1, len(tl) - 1))
diff_idx = [i for i, (a, b) in enumerate(zip(ll, tl)) if a != b]
print(f"  lines: BASE {B.count(10)} THEIRS2 {T.count(10)} CODEX {C.count(10)} MAIN(used) {D.count(10)} MERGED {M.count(10)}; local block {len(ll)-1}; differing lines {len(diff_idx)}")
nT = T.count(10)
# each differing line: byte positions that differ; context
ctx = collections.Counter()
badlines = []
rows = []
for i in diff_idx:
    a, b = ll[i], tl[i]
    if len(a) != len(b):
        badlines.append((i, "len"))
        continue
    pos = [k for k in range(len(a)) if a[k] != b[k]]
    for k in pos:
        if not (a[k - 2:k + 1] == b"913" and b[k - 2:k + 1] == b"917"):
            badlines.append((i, k))
        # context: 12 bytes before the number
        ctx[a[max(0, k - 12):k + 1].decode("utf-8", "replace")] += 1
    rows.append((nT + i + 1, B.count(10) + i + 1, len(pos), a.decode("utf-8", "replace"), b.decode("utf-8", "replace")))
say(not badlines, "every differing byte is the last digit of a '913' -> '917'", badlines[:5])
print("  contexts of the rewritten tokens (12 bytes before + token):")
for k, v in sorted(ctx.items(), key=lambda kv: -kv[1]):
    print(f"    {v:3d}  {k!r}")
with open(os.path.join(os.path.dirname(DR), "my-activity-rewrites.tsv"), "w") as fh:
    for r in rows:
        fh.write("\t".join(str(x) for x in r) + "\n")
# event types of rewritten lines
ty = collections.Counter(re.match(rb"^\[\d\d:\d\d:\d\d\] (\S+)", ll[i]).group(1).decode() for i in diff_idx)
print("  rewritten lines by event type:", dict(ty))
print("  rewritten merged line ranges:", (nT + diff_idx[0] + 1, nT + diff_idx[-1] + 1) if diff_idx else None)
# leaked lines
inc = "/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/understand2/X1a/incident/main-activity-log-lines.txt"
inc_lines = [l for l in open(inc, "rb").read().split(b"\n") if l]
print(f"  incident copy: {len(inc_lines)} lines; first: {inc_lines[0][:80]!r}")
ml = M.split(b"\n")
dl = D.split(b"\n")
okk = True
leak_merged = []
for l in inc_lines:
    m = re.match(rb"^(\d+):(.*)$", l)
    n, txt = int(m.group(1)), m.group(2)
    if dl[n - 1] != txt:
        okk = False
        print("    incident line number mismatch in MAIN:", n)
    mi = n - 1 - B.count(10) + nT  # 0-based index in merged
    if ml[mi] != txt:
        okk = False
        print("    MERGED differs at", mi + 1)
    leak_merged.append(mi + 1)
say(okk, "all incident-copy lines (by their MAIN line numbers) are byte-identical in MAIN and in MERGED at the shifted position")
print("  leaked lines: MAIN", [int(re.match(rb'^(\d+):', l).group(1)) for l in inc_lines][0], "..", [int(re.match(rb'^(\d+):', l).group(1)) for l in inc_lines][-1], " MERGED", leak_merged)
say(leak_merged == SNAP.get("leak_lines_merged"), "my merged line numbers of the leaked lines == apply.py's", SNAP.get("leak_lines_merged"))
say(not (set(x - nT - 1 for x in leak_merged) & set(diff_idx)), "no leaked line is among the rewritten lines")
# count of test-observation lines in the whole MAIN local block (is 21 the complete set?)
tst = [i for i, l in enumerate(ll) if b"This is an actual test observation" in l]
print(f"  local-block lines containing 'This is an actual test observation': {len(tst)}; 'dashboard unreachable': {sum(1 for l in ll if b'emit_queued | note | dashboard unreachable' in l)}")
# residual 913 lines in the merged tail
res = [(nT + i + 1, l.decode('utf-8', 'replace')) for i, l in enumerate(tl) if b"913" in l]
with open(os.path.join(os.path.dirname(DR), "my-activity-residual-913.txt"), "w") as fh:
    for n, l in res:
        fh.write(f"{n}\t{l}\n")
print(f"  merged-tail lines still containing '913': {len(res)} (my-activity-residual-913.txt)")
# does the Mac block contain 917 anywhere / local block 914..917 markers?
macblk = T[len(B):].split(b"\n")
print("  Mac block lines matching session[_ ]917:", sum(1 for l in macblk if re.search(rb"(?i)session[_\s]+917", l)))
for n in (914, 915, 916, 917, 918):
    c = sum(1 for l in ll if re.search(rb"(?i)session[_\s]+%d" % n, l))
    print(f"  local block (MAIN, before rewrite) lines matching session[_\\s]+{n}: {c}")

# ---------------------------------------------------------------- jsonl stores
def rows_of(b):
    return [l for l in b.split(b"\n") if l.strip()]


head(".proof-kind-history.jsonl")
p = ".proof-kind-history.jsonl"
B, O, T, C = (blob(r, p) for r in ("BASE", "OURS", "THEIRS2", "CODEX"))
D = mainfile(p)
M = merged(p)
Ml = rows_of(M)
Mj = [json.loads(l) for l in Ml]
say(len({str(r['session']) for r in Mj}) == len(Mj), "MERGED keys unique", len(Mj))
mline = {str(json.loads(l)["session"]): l for l in Ml}
for nm, X in (("BASE", B), ("OURS", O), ("THEIRS2", T), ("CODEX", C), ("MAIN", D)):
    xl = rows_of(X)
    same = other = 0
    notes = []
    for l in xl:
        r = json.loads(l)
        k = str(r["session"])
        if mline.get(k) == l:
            same += 1
        else:
            other += 1
            notes.append((k, r.get("date")))
    print(f"  {nm}: {len(xl)} rows; byte-identical line under the same key in MERGED: {same}; not: {notes}")
tk = {str(json.loads(l)["session"]) for l in rows_of(T)}
dk = {str(json.loads(l)["session"]) for l in rows_of(D)}
bk = {str(json.loads(l)["session"]) for l in rows_of(B)}
ck = {str(json.loads(l)["session"]) for l in rows_of(C)}
mk = set(mline)
print("  keys only in MERGED vs all inputs:", sorted(mk - tk - dk - bk - ck), " input keys missing in MERGED:", sorted((tk | dk | bk | ck) - mk))
print("  THEIRS2-only keys vs BASE:", sorted(tk - bk), " MAIN-only keys vs BASE:", sorted(dk - bk), "CODEX-only vs BASE:", sorted(ck - bk))
# the local 913 row of MAIN vs MERGED 917 row
d913 = [json.loads(l) for l in rows_of(D) if json.loads(l)["session"] == 913][0]
t913 = [json.loads(l) for l in rows_of(T) if json.loads(l)["session"] == 913][0]
m917 = json.loads(mline["917"])
m913 = json.loads(mline["913"])
say(cj(m913) == cj(t913), "MERGED row 913 == THEIRS2 (Mac) row 913")
x = dict(m917)
rk = x.pop("merge_rekey", None)
x["session"] = 913
say(cj(x) == cj(d913), "MERGED row 917 minus merge_rekey, session set back to 913 == MAIN's local row 913")
print("  merge_rekey:", json.dumps(rk))
print("  MAIN local 913 row date:", d913.get("date"), "| THEIRS2 913 date:", t913.get("date"), "| THEIRS2 916 date:", json.loads(mline["916"]).get("date"))
m912 = json.loads(mline["912"])
print("  MERGED 912 row extra field:", json.dumps(m912.get("merge_variants")))
for nm, X in (("BASE", B), ("THEIRS2", T), ("CODEX", C), ("MAIN", D)):
    r = [json.loads(l) for l in rows_of(X) if json.loads(l)["session"] == 912][0]
    y = {k: v for k, v in m912.items() if k != "merge_variants"}
    dd = {k: (r.get(k), y.get(k)) for k in set(r) | set(y) if r.get(k) != y.get(k)}
    print(f"    912 row {nm} vs MERGED(without merge_variants): differing fields {dd}")
print("  MERGED order of last 8 keys:", [json.loads(l)["session"] for l in Ml[-8:]], "dates:", [json.loads(l).get("date", "")[:10] for l in Ml[-8:]])
print("  field sets of rows: THEIRS2 916:", sorted(json.loads(mline['916']).keys()))
print("                      MERGED 917:", sorted(m917.keys()))

head(".process-experiments.jsonl")
p = ".process-experiments.jsonl"
B, O, T, C = (blob(r, p) for r in ("BASE", "OURS", "THEIRS2", "CODEX"))
D = mainfile(p)
M = merged(p)
say(T == B and C == B, "THEIRS2 == BASE == CODEX bytes")
say(D == O, "MAIN == OURS bytes")
Dl, Ml = rows_of(D), rows_of(M)
say(len(Dl) == len(Ml), "same row count", (len(Dl), len(Ml)))
chg = []
for a, b in zip(Dl, Ml):
    if a != b:
        ra, rb = json.loads(a), json.loads(b)
        dd = {k: (ra.get(k), rb.get(k)) for k in list(dict.fromkeys(list(ra) + list(rb))) if ra.get(k) != rb.get(k)}
        chg.append((ra["id"], rb["id"], dd))
print(f"  rows differing MAIN vs MERGED: {len(chg)}")
for c in chg:
    print("    ", c[0], "->", c[1], json.dumps(c[2], ensure_ascii=False)[:900])
bids = {json.loads(l)["id"]: json.loads(l) for l in rows_of(B)}
mids = {json.loads(l)["id"]: json.loads(l) for l in Ml}
say(set(bids) <= set(mids), "every BASE/THEIRS2 id present in MERGED")
bch = [i for i in bids if cj(bids[i]) != cj({k: v for k, v in mids[i].items() if k != "merge_rekey"})]
print("  BASE records whose MERGED value differs from BASE (apart from merge_rekey):", bch)
for i in bch:
    dd = {k: (bids[i].get(k), mids[i].get(k)) for k in set(bids[i]) | set(mids[i]) if bids[i].get(k) != mids[i].get(k) and k != 'merge_rekey'}
    print("    ", i, json.dumps(dd, ensure_ascii=False)[:1500])
# any 913 / heartbeat 672..679 values left anywhere as field values
left = []
for i, r in mids.items():
    for k, v in r.items():
        if k in ("merge_rekey",):
            continue
        if v in (913, "913", 672, 673, 674, 675, 676, 677):
            left.append((i, k, v))
print("  top-level fields in MERGED still == 913 or a heartbeat number 672..677:", left)
print("  all distinct top-level keys in MERGED:", sorted({k for r in mids.values() for k in r}))
print("  created_session histogram tail:", sorted(collections.Counter(str(r.get('created_session')) for r in mids.values()).items())[-6:])
print("  heartbeat values >= 660:", sorted((i, r.get("heartbeat")) for i, r in mids.items() if isinstance(r.get("heartbeat"), int) and r["heartbeat"] >= 660))

# ---------------------------------------------------------------- json stores
head(".retrospective.json")
p = ".retrospective.json"
B, O, T, C = (json.loads(blob(r, p)) for r in ("BASE", "OURS", "THEIRS2", "CODEX"))
D = json.loads(mainfile(p))
M = json.loads(merged(p))
print("  top-level keys: BASE", sorted(B), "| MAIN", sorted(D), "| THEIRS2", sorted(T), "| MERGED", sorted(M))
for k in sorted(set(B) | set(D) | set(T) | set(M)):
    if k == "sessions":
        continue
    print(f"    {k}: BASE==MAIN {B.get(k)==D.get(k)}  BASE==THEIRS2 {B.get(k)==T.get(k)}  MERGED==THEIRS2 {M.get(k)==T.get(k)}  MERGED==MAIN {M.get(k)==D.get(k)}",
          "" if B.get(k) == D.get(k) == T.get(k) else f"  values B/D/T/M: {json.dumps(B.get(k))[:120]} / {json.dumps(D.get(k))[:120]} / {json.dumps(T.get(k))[:120]} / {json.dumps(M.get(k))[:120]}")
mc = collections.Counter(cj(s) for s in M["sessions"])
allin = collections.Counter()
for nm, X in (("BASE", B), ("OURS", O), ("THEIRS2", T), ("CODEX", C), ("MAIN", D)):
    miss = [s["session"] for s in X["sessions"] if mc[cj(s)] != 1]
    say(not miss, f"every {nm} sessions[] record is in MERGED exactly once (canonical JSON)", miss)
    for s in X["sessions"]:
        allin[cj(s)] += 1
extra = [json.loads(k)["session"] for k in mc if k not in allin]
say(not extra, "MERGED has no record absent from every input", extra)
keys = [s["session"] for s in M["sessions"]]
print("  MERGED sessions:", len(keys), "first", keys[:3], "last", keys[-8:])
print("  MAIN-only (vs BASE) keys:", [s["session"] for s in D["sessions"] if cj(s) not in {cj(x) for x in B["sessions"]}],
      " THEIRS2-only (vs BASE):", [s["session"] for s in T["sessions"] if cj(s) not in {cj(x) for x in B["sessions"]}])
# same key different content across inputs
bykey = collections.defaultdict(set)
for nm, X in (("BASE", B), ("THEIRS2", T), ("CODEX", C), ("MAIN", D)):
    for s in X["sessions"]:
        bykey[str(s["session"])].add(cj(s))
print("  keys with >1 distinct content across inputs:", [k for k, v in bykey.items() if len(v) > 1])
print("  any MERGED record with session 913 and its date fields:", [(s.get("session"), {k: v for k, v in s.items() if 'date' in k or 'time' in k}) for s in M["sessions"] if s["session"] in (912, 913, 916)])

head(".proof-metrics-db")
p = ".proof-metrics-db"
B, O, T, C = (json.loads(blob(r, p)) for r in ("BASE", "OURS", "THEIRS2", "CODEX"))
D = json.loads(mainfile(p))
M = json.loads(merged(p))
print("  type:", type(M).__name__, "len", len(M), "keys of a record:", sorted(M[-1]))
mc = collections.Counter(cj(s) for s in M)
allin = set()
for nm, X in (("BASE", B), ("OURS", O), ("THEIRS2", T), ("CODEX", C), ("MAIN", D)):
    miss = [s["timestamp"] for s in X if mc[cj(s)] != 1]
    say(not miss, f"every {nm} record is in MERGED exactly once", miss)
    allin |= {cj(s) for s in X}
say(set(mc) <= allin, "MERGED has no record absent from every input")
bt = {cj(s) for s in B}
for nm, X in (("THEIRS2", T), ("CODEX", C), ("MAIN", D)):
    print(f"  {nm} records not in BASE:", [s["timestamp"] for s in X if cj(s) not in bt])
ts = [s["timestamp"] for s in M]
say(ts == sorted(ts) and len(set(ts)) == len(ts), "MERGED timestamps strictly ascending")
print("  timestamp formats (distinct lengths / tz suffixes):", collections.Counter((len(t), t[19:]) for t in ts))
print("  last 9 timestamps:", ts[-9:])
print("  does any record carry a session field?", sorted({k for s in M for k in s if 'sess' in k.lower()}))

head(".sorry-db")
p = ".sorry-db"
B, O, T, C = (json.loads(blob(r, p)) for r in ("BASE", "OURS", "THEIRS2", "CODEX"))
D = json.loads(mainfile(p))
M = json.loads(merged(p))
print("  top-level keys:", {nm: sorted(X) for nm, X in (("BASE", B), ("MAIN", D), ("THEIRS2", T), ("CODEX", C), ("MERGED", M))})
key = lambda r: (r.get("file"), r.get("name"))
by = {nm: {key(r): r for r in X["sorrys"]} for nm, X in (("BASE", B), ("OURS", O), ("MAIN", D), ("THEIRS2", T), ("CODEX", C), ("MERGED", M))}
for nm in by:
    print(f"  {nm}: {len(by[nm])} unique keys of {len({'BASE':B,'OURS':O,'MAIN':D,'THEIRS2':T,'CODEX':C,'MERGED':M}[nm]['sorrys'])} records")
say(set(by["MERGED"]) == set(by["BASE"]) | set(by["MAIN"]) | set(by["THEIRS2"]), "MERGED key set == BASE ∪ MAIN ∪ THEIRS2")
print("  CODEX keys not in MERGED:", sorted(set(by["CODEX"]) - set(by["MERGED"]))[:10], " MERGED keys not in CODEX:", sorted(set(by["MERGED"]) - set(by["CODEX"]))[:10])
# per-field: every non-BASE value of MAIN / THEIRS2 / CODEX present in MERGED?
lost = collections.defaultdict(list)
for nm in ("MAIN", "THEIRS2", "CODEX"):
    for k, r in by[nm].items():
        b = by["BASE"].get(k, {})
        m = by["MERGED"].get(k)
        if m is None:
            lost[nm].append((k, "<record>"))
            continue
        for f in set(r) | set(b):
            if r.get(f, "<absent>") != b.get(f, "<absent>") and m.get(f, "<absent>") != r.get(f, "<absent>"):
                lost[nm].append((k[1], f, json.dumps(b.get(f, "<absent>"))[:80], json.dumps(r.get(f, "<absent>"))[:80], json.dumps(m.get(f, "<absent>"))[:80]))
for nm in ("MAIN", "THEIRS2", "CODEX"):
    fc = collections.Counter(x[1] for x in lost[nm])
    print(f"  {nm}: (record, field) changes vs BASE NOT present in MERGED: {len(lost[nm])}  by field {dict(fc)}")
    for x in lost[nm][:12]:
        print("      ", x)
# top-level non-sorrys sections
for sec in sorted(set(M) - {"sorrys"}):
    print(f"  section {sec}: MERGED==THEIRS2 {M.get(sec)==T.get(sec)}  MAIN==BASE {D.get(sec)==B.get(sec)}  MAIN==THEIRS2 {D.get(sec)==T.get(sec)}  CODEX==BASE {C.get(sec)==B.get(sec)}")
dn = {n["id"]: n for n in D["nodes"]}
tn = {n["id"]: n for n in T["nodes"]}
bn = {n["id"]: n for n in B["nodes"]}
cn = {n["id"]: n for n in C["nodes"]}
print("  nodes: BASE", len(bn), "MAIN", len(dn), "THEIRS2", len(tn), "CODEX", len(cn))
print("  node ids only in MAIN:", sorted(set(dn) - set(tn)), " only in THEIRS2:", sorted(set(tn) - set(dn)), " only in CODEX vs THEIRS2:", sorted(set(cn) - set(tn)))
ndiff = [i for i in dn if i in tn and dn[i] != tn[i]]
print("  node ids present on both MAIN and THEIRS2 with different content:", len(ndiff))
for i in ndiff[:40]:
    fields = [f for f in set(dn[i]) | set(tn[i]) if dn[i].get(f) != tn[i].get(f)]
    print("     ", i, fields, "MAIN==BASE" if dn[i] == bn.get(i) else "MAIN!=BASE", "THEIRS2==BASE" if tn[i] == bn.get(i) else "THEIRS2!=BASE")
print("  stats: BASE", B["stats"], "\n         MAIN", D["stats"], "\n         THEIRS2", T["stats"], "\n         CODEX", C["stats"])
# session-valued history fields equal to 913 on any side
for nm in ("MAIN", "THEIRS2", "CODEX", "MERGED"):
    hits = [(k[1], f, r[f]) for k, r in by[nm].items() for f in r if 'session' in f and r[f] in (913, "913", 914, 915, 916, 917)]
    print(f"  {nm}: session-valued fields in 913..917: {hits[:6]} (n={len(hits)})")
    ah = [(k[1], a) for k, r in by[nm].items() for a in (r.get("attempt_history") or []) if isinstance(a, dict) and a.get("session") in (913, 914, 915, 916, 917, "913")]
    print(f"  {nm}: attempt_history entries with session in 913..917: {len(ah)} {ah[:3]}")

# ---------------------------------------------------------------- union == THEIRS2 stores
head("stores taken as THEIRS2's blob (union == THEIRS2 claim)")
for p in (".journal-quality.json", ".emission-compliance.json", ".proposals.json", ".mathlib-contributions.json",
          ".architecture-layers-baseline.json", "data/progress-evidence.json", "JOURNAL/TEMPLATE.md"):
    Bb, Ob, Tb, Cb = (blob(r, p) for r in ("BASE", "OURS", "THEIRS2", "CODEX"))
    Db = open(os.path.join(MAIN, p), "rb").read() if os.path.isfile(os.path.join(MAIN, p)) else None
    Mb = merged(p)
    say(Mb == Tb, f"{p}: dry-run tree == THEIRS2 blob")
    print(f"    OURS==BASE {Ob==Bb}  MAIN==BASE {Db==Bb}  MAIN==OURS {Db==Ob}  CODEX==BASE {Cb==Bb}  CODEX==THEIRS2 {Cb==Tb}  THEIRS2==BASE {Tb==Bb}")
    if Db != Bb and Db is not None and Bb is not None and p.endswith(".json"):
        dj, bj, tj = json.loads(Db), json.loads(Bb), json.loads(Tb)
        for k in sorted(set(dj) | set(bj) | set(tj)):
            if dj.get(k) != bj.get(k):
                print(f"      MAIN differs from BASE at top-level key {k!r}: BASE {json.dumps(bj.get(k))[:100]} MAIN {json.dumps(dj.get(k))[:100]} THEIRS2 {json.dumps(tj.get(k))[:100]}")
    if Cb is not None and Bb is not None and Cb != Bb and Cb != Tb:
        print("      NOTE CODEX differs from both BASE and THEIRS2")

print("\nFAILS:", len(FAILS))
for f in FAILS:
    print("  -", f)
