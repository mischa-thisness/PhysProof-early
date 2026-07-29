#!/usr/bin/env python3
"""pexp-754-02 falsifier: find pairs of definitions whose docstrings describe
the SAME object. s754 found `scalarPVMMeasureB` and `diagMeasure` were both
"the spectral measure of a state", built independently, with no theorem saying
they agree — a latent blocker with no error surface.

Method: take each `def`'s docstring first sentence, normalise, and report pairs
with high content-word overlap. Declared limits: lexical only (a pair that
describes the same object in different words is invisible); `theorem`s excluded
(they state, they do not name objects).
"""
import re, pathlib, itertools, collections

ROOT = pathlib.Path("/home/mischa/projects/PhysProof/PhysProof")
STOP = set("""the a an of and or to in for on with by is are be as that this it its
from at into over under between each every any all not no we our one two
which when where such given via using same both than then so if only also
here there these those first second new old real does do can may might""".split())

defs = []
for path in sorted(ROOT.rglob("*.lean")):
    lines = path.read_text(encoding="utf-8", errors="replace").split("\n")
    for i, ln in enumerate(lines):
        m = re.match(r"\s*(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+)?"
                     r"(?:noncomputable\s+)?def\s+([A-Za-z_][\w'.]*)", ln)
        if not m:
            continue
        # walk backwards for a /-- ... -/ docstring
        doc, j = [], i - 1
        while j >= 0 and lines[j].strip() == "":
            j -= 1
        if j < 0 or "-/" not in lines[j]:
            continue
        while j >= 0:
            doc.insert(0, lines[j])
            if "/--" in lines[j]:
                break
            j -= 1
        blob = " ".join(doc)
        blob = re.sub(r"/--|-/", " ", blob)
        # v2 fix 1: KEEP code spans and digits — the distinguishing content of
        # sibling families (W_1 vs W_2, f(7) vs f(4), SU(2) vs SO(3)) lives
        # exactly there, and stripping it made every sibling pair look
        # identical. v1 reported 151 pairs, top-25 all siblings.
        blob = blob.replace("`", " ")
        blob = re.sub(r"\*+", " ", blob)
        sent = re.split(r"(?<=[.:])\s", blob.strip())[0]
        toks = {w for w in re.findall(r"[a-z0-9₀-₉]+", sent.lower())
                if w not in STOP and len(w) > 2}
        if len(toks) >= 4:
            defs.append((m.group(1), str(path.relative_to(ROOT.parent)), i + 1,
                         sent.strip()[:110], toks))

print(f"definitions with a usable docstring sentence: {len(defs)}")
pairs = []
for (n1, p1, l1, s1, t1), (n2, p2, l2, s2, t2) in itertools.combinations(defs, 2):
    if n1 == n2:
        continue
    # v2 fix 2: a "sibling variant" is not a second name for one object.
    # Strip trailing digits/subscripts and a leading namespace-ish word; if
    # the stems then match, or the names differ only in a systematic swap
    # (su/so, W1/W2), it is a family member, not a duplicate construction.
    import re as _re
    stem = lambda n: _re.sub(r"[_₀-₉0-9]+$", "", n.split(".")[-1])
    if stem(n1) == stem(n2):
        continue
    # v2 fix 3: same-file neighbours within 120 lines are a declared family.
    if p1 == p2 and abs(l1 - l2) <= 120:
        continue
    j = len(t1 & t2) / len(t1 | t2)
    if j >= 0.6:
        pairs.append((round(j, 2), n1, p1, l1, s1, n2, p2, l2, s2))
pairs.sort(reverse=True)
print(f"CANDIDATE TWO-NAME PAIRS (Jaccard >= 0.60): {len(pairs)}")
for j, n1, p1, l1, s1, n2, p2, l2, s2 in pairs[:25]:
    print(f"\n  [{j}] {n1}  ({p1}:{l1})")
    print(f"        {s1}")
    print(f"      {n2}  ({p2}:{l2})")
    print(f"        {s2}")
