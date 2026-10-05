#!/usr/bin/env python3
"""R1-verify: independent byte-level check of R1's heartbeats.merged.md.

Written from scratch by the R1 skeptic (does not import or reuse R1's apply.py / check code).
Read-only: reads git objects with `git show` and the R1 deliverable; writes nothing but stdout.

Method (bytes throughout, no regex-split of the kind R1 used, no hashing normalisation):
  * a block = a header LINE (bytes starting b"### Heartbeat") plus every following line up to the
    next header line or EOF;
  * A: merged vs THEIRS2 by line lists: first differing line i, then M[i+k:] == T[i:], M[:i] == T[:i];
  * B: each inserted block is transformed BACK (header number, drop the one provenance line, restore
       the date-line label) and compared for byte equality with the source block;
  * C: the part of OURS / CODEX that is not renumbered is compared for byte equality with THEIRS2's
       corresponding region (so every source body is accounted for without hashing).
"""
import subprocess
import sys

REPO = "/home/mischa/projects/PhysProof"
MERGED = sys.argv[1] if len(sys.argv) > 1 else \
    "/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R1/heartbeats.merged.md"
REFS = {"BASE": "93871365e", "OURS": "fa82c1040", "THEIRS2": "39e63df19", "CODEX": "d9a7e1e9b"}
EXPECT = [  # merged number, source, source number, session label in source date line, label in merged
    (685, "CODEX", 677, b"912", b"912"),
    (684, "CODEX", 676, b"912", b"912"),
    (683, "CODEX", 675, b"912", b"912"),
    (682, "CODEX", 674, b"912", b"912"),
    (681, "OURS", 673, b"913", b"917"),
    (680, "OURS", 672, b"913", b"917"),
]
fails = []


def ck(cond, label):
    print("  [%s] %s" % ("ok" if cond else "DEFECT", label))
    if not cond:
        fails.append(label)
    return cond


def show(ref, path="heartbeats.md"):
    return subprocess.run(["git", "-C", REPO, "show", "%s:%s" % (ref, path)], capture_output=True, check=True).stdout


def blocks(data):
    """-> (preamble_bytes, [(header_line, body_bytes)]) with exact reconstruction."""
    lines = data.splitlines(keepends=True)
    idx = [i for i, ln in enumerate(lines) if ln.startswith(b"### Heartbeat")]
    pre = b"".join(lines[: idx[0]])
    out = []
    for j, i in enumerate(idx):
        end = idx[j + 1] if j + 1 < len(idx) else len(lines)
        out.append((lines[i], b"".join(lines[i + 1: end])))
    assert pre + b"".join(h + b for h, b in out) == data
    return pre, out


def num(header_line):
    s = header_line.decode("utf-8").rstrip("\n")
    rest = s[len("### Heartbeat"):].strip()
    return rest


src = {k: show(v) for k, v in REFS.items()}
M = open(MERGED, "rb").read()
T = src["THEIRS2"]
print("merged file: %s (%d bytes)" % (MERGED, len(M)))

print("\n== A. merged vs THEIRS2, line lists ==")
ML, TL = M.splitlines(keepends=True), T.splitlines(keepends=True)
k = len(ML) - len(TL)
i = next((x for x in range(min(len(ML), len(TL))) if ML[x] != TL[x]), None)
print("  lines: merged %d, THEIRS2 %d, extra %d; first differing line index %s (1-based line %s)"
      % (len(ML), len(TL), k, i, None if i is None else i + 1))
ck(i is not None and k > 0, "merged is longer than THEIRS2 and differs somewhere")
ck(ML[:i] == TL[:i], "lines before the first difference are identical (%d lines)" % i)
ck(ML[i + k:] == TL[i:], "lines after the %d inserted lines are identical to THEIRS2's remainder (%d lines)" % (k, len(TL) - i))
ck(b"".join(ML[:i]) + b"".join(ML[i + k:]) == T, "merged minus the inserted lines == THEIRS2 blob, byte for byte")
ck(TL[i].startswith(b"### Heartbeat 679"), "insertion point is directly above THEIRS2's first header: %r" % TL[i])
INSERT = b"".join(ML[i: i + k])
INSERT_OFF = len(b"".join(ML[:i]))
ck(b"\r" not in M and M.decode("utf-8").encode("utf-8") == M, "merged is valid UTF-8, no CR")
ck(M.endswith(b"\n") and T[-60:] == M[-60:], "EOF bytes equal THEIRS2's: %r" % M[-30:])
print("  OURS EOF %r | BASE EOF %r | THEIRS2 EOF %r | CODEX EOF %r"
      % (src["OURS"][-16:], src["BASE"][-16:], T[-16:], src["CODEX"][-16:]))

print("\n== B. the inserted region, block by block, transformed back to the source ==")
pre_i, ib = blocks(INSERT)
ck(pre_i == b"", "inserted region starts with a header line (no stray bytes before it)")
ck(len(ib) == len(EXPECT), "inserted region holds exactly %d blocks (found %d)" % (len(EXPECT), len(ib)))
sb = {k_: blocks(v) for k_, v in src.items()}
src_by_num = {}
for k_ in ("OURS", "CODEX", "THEIRS2", "BASE"):
    d = {}
    for h, b in sb[k_][1]:
        d.setdefault(num(h), []).append((h, b))
    src_by_num[k_] = d
prov_lines = {}
for (h, b), (new, s, old, lab_old, lab_new) in zip(ib, EXPECT):
    print("  -- %d <- %s %d --" % (new, s, old))
    ck(h == b"### Heartbeat %d\n" % new, "header line is exactly %r (got %r)" % (b"### Heartbeat %d\n" % new, h))
    cands = src_by_num[s].get(str(old), [])
    ck(len(cands) == 1, "source %s has exactly one block numbered %d" % (s, old))
    sh, sbody = cands[0]
    ck(sh == b"### Heartbeat %d\n" % old, "source header line is exactly %r" % sh)
    bl = b.splitlines(keepends=True)
    sl = sbody.splitlines(keepends=True)
    ck(len(bl) == len(sl) + 1, "merged block has exactly one more line than the source (%d vs %d)" % (len(bl), len(sl)))
    # Layout measured in the sources: header line, bold date line (body line 0), blank (body line 1), text.
    # (My first draft of this check assumed a blank line between header and date line; that was MY error,
    #  corrected here - the instrument is now validated against the s905 precedent entry 665 in section F.)
    ck(sl[0].startswith(b"**") and sl[0].rstrip(b"\n").endswith(b"**") and sl[1] == b"\n",
       "source layout: body line 0 is the bold date line, body line 1 is blank: %r" % sl[0])
    pl = bl[1]
    prov_lines[new] = pl
    ck(pl.startswith(b"> **Provenance (merged s917, 2026-10-05).** ") and pl.endswith(b"\n") and pl.count(b"\n") == 1,
       "merged body line 1 (directly under the date line) starts '> **Provenance (merged s917, 2026-10-05).** ' (%d bytes)" % len(pl))
    ck(bl[2] == b"\n", "the provenance line is followed by a blank line")
    ck(bl[2:] == sl[1:], "every merged line after the provenance line == the source line (byte lists equal, %d lines)" % len(sl[1:]))
    if lab_old == lab_new:
        ck(bl[0] == sl[0], "date line byte-identical to the source: %r" % sl[0])
        ck(b"\xc2\xb7 session " + lab_old + b" \xc2\xb7" in sl[0], "source date line carries session label %s" % lab_old.decode())
    else:
        exp = sl[0].replace(b"\xc2\xb7 session " + lab_old + b" \xc2\xb7", b"\xc2\xb7 session " + lab_new + b" \xc2\xb7")
        ck(bl[0] == exp and exp != sl[0] and sl[0].count(b"session " + lab_old) == 1 and len(bl[0]) == len(sl[0]),
           "date line differs from the source ONLY in the label %s -> %s:\n        %r\n     -> %r"
           % (lab_old.decode(), lab_new.decode(), sl[0], bl[0]))
    # full reverse transform and byte equality
    back = [bl[0]] + bl[2:]
    if lab_old != lab_new:
        back[0] = back[0].replace(b"\xc2\xb7 session " + lab_new + b" \xc2\xb7", b"\xc2\xb7 session " + lab_old + b" \xc2\xb7")
    ck(b"".join(back) == sbody, "reverse-transformed merged block == source block bytes (%d bytes)" % len(sbody))
    ck(sh + b"".join(back) == b"### Heartbeat %d\n" % old + sbody, "header + body reverse-transform reproduces the source block")
    ck(sum(1 for x in bl if b"Provenance (merged s917" in x) == 1, "the provenance marker occurs exactly once in the block")

print("\n== C. the non-renumbered remainder of OURS and CODEX vs THEIRS2 ==")
for s, keep_from in (("OURS", "671"), ("CODEX", "673")):
    data = src[s]
    off_s = data.index(b"\n### Heartbeat %s\n" % keep_from.encode()) + 1
    off_t = T.index(b"\n### Heartbeat %s\n" % keep_from.encode()) + 1
    same = data[off_s:] == T[off_t:]
    if same:
        ck(True, "%s from '### Heartbeat %s' to EOF (%d bytes) == THEIRS2's same region, byte for byte" % (s, keep_from, len(data) - off_s))
    else:
        a, b = data[off_s:], T[off_t:]
        p = next((x for x in range(min(len(a), len(b))) if a[x] != b[x]), min(len(a), len(b)))
        print("  [note] %s from '### Heartbeat %s' to EOF differs from THEIRS2's region: lengths %d vs %d, common prefix %d; "
              "tail of %s %r, tail of THEIRS2 %r" % (s, keep_from, len(a), len(b), p, s, a[p - 10:], b[p - 10:]))
        ck(a == b + b"\n", "%s's only difference is ONE extra final newline byte at EOF (not present on THEIRS2/merged)" % s)
    ck(data[: data.index(b"### Heartbeat")] == T[: T.index(b"### Heartbeat")], "%s preamble == THEIRS2 preamble" % s)
    # what is above keep_from in the source must be exactly the renumbered blocks
    above = [num(h) for h, _ in sb[s][1] if True][: [num(h) for h, _ in sb[s][1]].index(keep_from)]
    exp_above = [str(o) for (_, s2, o, _, _) in EXPECT if s2 == s]
    if s == "CODEX":
        print("  CODEX blocks above 673: %s" % above)
        ck(above == exp_above, "CODEX blocks above '### Heartbeat 673' are exactly %s" % exp_above)
    else:
        print("  OURS blocks above 671: %s" % above)
        ck(above == exp_above, "OURS blocks above '### Heartbeat 671' are exactly %s" % exp_above)
# CODEX 672/673 identical to THEIRS2 672/673 follows from the region equality above; also say it explicitly
for n in ("672", "673"):
    ck(src_by_num["CODEX"][n] == src_by_num["THEIRS2"][n], "CODEX block %s == THEIRS2 block %s (bytes)" % (n, n))
    print("       THEIRS2 %s date line: %r ; OURS %s date line: %r" % (
        n, src_by_num["THEIRS2"][n][0][1].splitlines()[0], n, src_by_num["OURS"][n][0][1].splitlines()[0]))

print("\n== D. numbers ==")
_, mb = blocks(M)
nums = [num(h) for h, _ in mb]
tn = [num(h) for h, _ in sb["THEIRS2"][1]]
print("  merged blocks %d; THEIRS2 %d; OURS %d; CODEX %d; BASE %d"
      % (len(mb), len(tn), len(sb["OURS"][1]), len(sb["CODEX"][1]), len(sb["BASE"][1])))
print("  first 16 header numbers in file order: %s" % nums[:16])
ck(nums[:14] == [str(x) for x in range(685, 671, -1)], "top 14 are 685..672, strictly descending by 1")
ck(nums[6:] == tn, "below the six new entries the header sequence is THEIRS2's, unchanged")
nonint = [x for x in nums if not x.isdigit()]
print("  header texts that are not a bare integer: %d (first few %s)" % (len(nonint), nonint[:5]))
from collections import Counter
c = Counter(nums)
dups = {x: n for x, n in c.items() if n > 1}
ct = Counter(tn)
dups_t = {x: n for x, n in ct.items() if n > 1}
print("  duplicate header texts in merged: %s ; in THEIRS2: %s" % (dups, dups_t))
ck(dups == dups_t, "the merge introduces no duplicate header (duplicates are THEIRS2's own, unchanged)")
ck(all(c[str(x)] == 1 for x in range(672, 686)), "672..685 each occur exactly once")
ints = [int(x) for x in nums if x.isdigit()]
first_break = next((x for x in range(len(ints) - 1) if ints[x] <= ints[x + 1]), None)
ints_t = [int(x) for x in tn if x.isdigit()]
first_break_t = next((x for x in range(len(ints_t) - 1) if ints_t[x] <= ints_t[x + 1]), None)
print("  strictly descending from the top for %s entries in merged (down to #%s); in THEIRS2 for %s entries (down to #%s)"
      % (first_break + 1, ints[first_break], first_break_t + 1, ints_t[first_break_t]))
ck(first_break == first_break_t + 6, "the first non-descending position is THEIRS2's own, shifted by 6")
ck(M.count(b"\n### Heartbeat") == len(mb), "no header line hidden mid-line: count of '\\n### Heartbeat' == block count")
other_hdr = [ln for ln in ML if ln.lstrip().startswith(b"#") and b"Heartbeat" in ln[:40] and not ln.startswith(b"### Heartbeat")]
print("  heading-like lines mentioning Heartbeat that are not '### Heartbeat...': %d %s" % (len(other_hdr), other_hdr[:4]))

print("\n== E. the six provenance lines, verbatim ==")
for n_ in sorted(prov_lines, reverse=True):
    print("  [%d] (%d chars) %s" % (n_, len(prov_lines[n_].decode("utf-8")) - 1, prov_lines[n_].decode("utf-8").rstrip("\n")))
ck(M.count(b"Provenance (merged s917") == 6, "marker 'Provenance (merged s917' occurs exactly 6 times in merged (got %d)" % M.count(b"Provenance (merged s917"))
ck(T.count(b"Provenance (merged s917") == 0, "marker does not occur in THEIRS2")

print("\n== F. instrument validation: the s905 precedent (THEIRS2 entry 665) has the same layout ==")
b665 = src_by_num["THEIRS2"]["665"][0][1].splitlines(keepends=True)
print("  665 body line 0: %r" % b665[0])
print("  665 body line 1: %r" % b665[1][:60])
print("  665 body line 2: %r" % b665[2])
ck(b665[0].startswith(b"**2026-09-17") and b665[1].startswith(b"> **Provenance (merged s905, 2026-09-18).** ") and b665[2] == b"\n",
   "precedent 665: date line, provenance line, blank - the layout the six new entries follow")
# negative control: a one-byte mutation of the merged file must be caught by section A
mut = bytearray(M); pos = M.index(b"### Heartbeat 672\n") + 200; mut[pos] ^= 1
ck(bytes(mut[:INSERT_OFF]) + bytes(mut[INSERT_OFF + len(INSERT):]) != T, "negative control: a 1-bit flip inside THEIRS2's 672 breaks the byte equality (the check can fail)")

print("\nRESULT: %s (%d defect line(s))" % ("NO DEFECT FOUND BY THIS SCRIPT" if not fails else "DEFECTS", len(fails)))
for f in fails:
    print("   - " + f)
sys.exit(1 if fails else 0)
