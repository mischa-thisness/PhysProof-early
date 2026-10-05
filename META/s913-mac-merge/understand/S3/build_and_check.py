#!/usr/bin/env python3
"""S3: build heartbeats.top.merged.md + heartbeats.full.merged.md and prove
every OURS and THEIRS heartbeat body appears exactly once. Read-only on git."""
import hashlib, re, subprocess, sys
from pathlib import Path
WT = "/home/mischa/projects/.physproof-merge-s913"
U = Path(WT) / "META/s913-mac-merge/understand/S3"
HDR = re.compile(r"^###\s+Heartbeat\s+(?:\(sub-agent\s+([^)]+)\)\s+)?([0-9]+)\b(.*)$", re.M)
PROV = "> **Provenance (merged s913, "
MAP = {672: 674, 673: 675, 674: 676, 675: 677, 676: 678, 677: 679, 678: 680}
SUFFIX = {913: "913m", 914: "914m", 915: "915m"}   # 912 kept (Mac continuation of the shared s912)

def show(ref):
    return subprocess.run(["git", "-C", WT, "show", f"{ref}:heartbeats.md"],
                          check=True, capture_output=True).stdout.decode("utf-8")

def split(text):
    ms = list(HDR.finditer(text))
    pre = text[:ms[0].start()]
    blocks = []
    for i, m in enumerate(ms):
        end = ms[i + 1].start() if i + 1 < len(ms) else len(text)
        blocks.append((int(m.group(2)), m.group(0), text[m.end():end]))  # (n, header line, rest incl. leading \n)
    return pre, blocks

def norm(rest):
    """body hash input: drop the s913 provenance line; undo the m-suffix on the bold date line only."""
    lines = rest.split("\n")
    out = []
    for ln in lines:
        if ln.startswith(PROV):
            continue
        out.append(ln)
    for i, ln in enumerate(out):
        if ln.startswith("**") and re.search(r"\d{4}-\d{2}-\d{2}", ln):
            out[i] = re.sub(r"(· session 91[345])m( ·)", r"\1\2", ln)
            break
    # trailing newlines ignored: THEIRS deleted the single blank line at EOF (last entry, #1);
    # that one difference is reported separately below ("pre-BASE entries whose strict bytes differ").
    return "\n".join(out).rstrip("\n")

def h(rest, strict=False):
    return hashlib.sha256((rest if strict else norm(rest)).encode()).hexdigest()

base, ours, theirs = show("93871365e"), show("main"), show("sourcehut/main")
pre_b, bb = split(base); pre_o, bo = split(ours); pre_t, bt = split(theirs)
assert pre_b == pre_o == pre_t, "preamble differs"
nb = len(bb)
new_o = bo[:len(bo) - nb]; new_t = bt[:len(bt) - nb]
assert [b[0] for b in new_o] == [673, 672] and [b[0] for b in new_t] == [678, 677, 676, 675, 674, 673, 672]
assert bo[len(new_o)][0] == 671 and bt[len(new_t)][0] == 671

def prov(orig, sess):
    if sess == 912:
        lab = ("session label 912 is the Mac seat's own: its 2026-09-27 continuation of session 912, "
               "after the two lines diverged")
        tail = "The date above is when it was written — earlier than 672–673 on this line."
    else:
        lab = "session label suffixed `m` to match the merged journals"
        tail = "The date above is when it was written."
    return (f"{PROV}2026-10-04).** Written on the *Mac seat* line as heartbeat {orig} ({lab}). "
            "Both lines continued the count from 671 independently — this line wrote 672–673, the Mac line "
            "672–678; the Mac line's seven were renumbered 674–680 at the merge because every heartbeat "
            f"parser keys on a unique integer. {tail}")

merged_new = []
table = []
for n, hdr, rest in new_t:
    lines = rest.split("\n")          # lines[0]=="" (rest starts with \n)
    assert lines[0] == "" and lines[1].startswith("**"), (n, lines[:2])
    m = re.search(r"· session (\d+) ·", lines[1]); assert m, lines[1]
    sess = int(m.group(1))
    newdate = lines[1].replace(f"· session {sess} ·", f"· session {SUFFIX.get(sess, sess)} ·", 1)
    newrest = "\n".join([lines[0], newdate, prov(n, sess)] + lines[2:])
    newhdr = f"### Heartbeat {MAP[n]}"
    assert hdr == f"### Heartbeat {n}", hdr
    merged_new.append((MAP[n], newhdr, newrest))
    table.append((n, MAP[n], lines[1], newdate))
merged_new += new_o

top = pre_o + "".join(hd + r for _, hd, r in merged_new)
tail_o = "".join(hd + r for _, hd, r in bo[len(new_o):])
full = top + tail_o
(U / "heartbeats.top.merged.md").write_text(top, encoding="utf-8")
(U / "heartbeats.full.merged.md").write_text(full, encoding="utf-8")

# ---------------- CHECK ----------------
out = []
P = out.append
_, bm = split(full)
P(f"entries: BASE={len(bb)} OURS={len(bo)} THEIRS={len(bt)} MERGED={len(bm)}  expected MERGED = BASE+2+7 = {len(bb)+9}")
ok = len(bm) == len(bb) + 9
from collections import Counter
cm = Counter(h(r) for _, _, r in bm)
# 1. every OURS body exactly once (strict bytes incl. header)
cms = Counter(hd + "\x00" + h(r, True) for _, hd, r in bm)
miss_o = [n for n, hd, r in bo if cms[hd + "\x00" + h(r, True)] != 1]
# historical duplicate bodies? count multiplicity in OURS itself
co = Counter(hd + "\x00" + h(r, True) for _, hd, r in bo)
dup_o = [k.split("\x00")[0] for k, c in co.items() if c > 1]
P(f"OURS entries (header+body, strict bytes) appearing exactly once in MERGED: {len(bo)-len(miss_o)}/{len(bo)}; not-exactly-once: {miss_o[:10]}; identical (header+body) repeats inside OURS itself: {dup_o}")
ok &= not miss_o
# 2. every THEIRS body exactly once (normalised hash, header ignored)
ct = Counter(h(r) for _, _, r in bt)
bad_t = []
for n, hd, r in bt:
    k = h(r)
    if cm[k] != ct[k]:
        bad_t.append((n, cm[k], ct[k]))
P(f"THEIRS bodies (header ignored; provenance line dropped; m-suffix undone): multiplicity in MERGED == multiplicity in THEIRS for {len(bt)-len(bad_t)}/{len(bt)}; mismatches: {bad_t[:10]}")
ok &= not bad_t
dup_body_t = sum(1 for k, c in ct.items() if c > 1)
P(f"body hashes occurring >1 time inside THEIRS itself: {dup_body_t} (historical; multiplicity preserved)")
# THEIRS tail vs OURS tail
tt = bt[len(new_t):]; ot = bo[len(new_o):]
diff_tail = [(a[0]) for a, b in zip(tt, ot) if (a[1], a[2]) != (b[1], b[2])]
P(f"pre-BASE entries whose strict bytes differ THEIRS vs OURS: {diff_tail}")
for a, b in zip(tt, ot):
    if (a[1], a[2]) != (b[1], b[2]):
        P(f"   #{a[0]}: OURS rest ends {b[2][-12:]!r}  THEIRS rest ends {a[2][-12:]!r}; equal after rstrip-newlines: {a[2].rstrip(chr(10)) == b[2].rstrip(chr(10))}")
# 3. the 9 new ones each exactly once, explicit
P("")
P("new-entry table (merged#, source, source#, sha256 of normalised body[:16], count in MERGED):")
for n, hd, r in merged_new:
    src = "OURS" if n in (672, 673) else "THEIRS"
    srcn = n if src == "OURS" else {v: k for k, v in MAP.items()}[n]
    k = h(r)
    srcblocks = bo if src == "OURS" else bt
    sk = [h(rr) for nn, _, rr in srcblocks if nn == srcn]
    P(f"  {n}  {src} {srcn}  {k[:16]}  merged_count={cm[k]}  equals_source_hash={sk == [k]}")
    ok &= cm[k] == 1 and sk == [k]
# 4. strict: merged Mac body minus provenance line differs from source only in the date line
P("")
P("Mac date-line edits (the only non-header, non-provenance byte changes):")
for (n, mn, old, new) in table:
    src_rest = [r for nn, _, r in bt if nn == n][0]
    mrg_rest = [r for nn, _, r in bm if nn == mn][0]
    sl = src_rest.split("\n"); ml = [l for l in mrg_rest.split("\n") if not l.startswith(PROV)]
    d = [i for i, (a, b) in enumerate(zip(sl, ml)) if a != b]
    P(f"  {n}->{mn}: differing line indexes {d} (len {len(sl)} vs {len(ml)}); {'UNCHANGED' if old == new else old + '  =>  ' + new}")
    ok &= len(sl) == len(ml) and d in ([], [1])
nums = [n for n, _, _ in bm]
dups = {n: c for n, c in Counter(nums).items() if c > 1}
P("")
P(f"duplicate numbers in MERGED: {len(dups)} distinct {sorted(dups)}; in OURS: {sorted(n for n,c in Counter(b[0] for b in bo).items() if c>1)}")
P(f"first 12 numbers in MERGED: {nums[:12]}; max={max(nums)}")
P(f"sha256 top={hashlib.sha256(top.encode()).hexdigest()} lines={top.count(chr(10))}")
P(f"sha256 full={hashlib.sha256(full.encode()).hexdigest()} lines={full.count(chr(10))}")
P(f"full == OURS with 7 Mac entries inserted before '### Heartbeat 673': {full == pre_o + ''.join(hd+r for _,hd,r in merged_new[:7]) + ''.join(hd+r for _,hd,r in bo)}")
P("RESULT: " + ("PASS" if ok else "FAIL"))
(U / "check.out").write_text("\n".join(out) + "\n", encoding="utf-8")
print("\n".join(out))
sys.exit(0 if ok else 1)
