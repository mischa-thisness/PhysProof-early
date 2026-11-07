"""Polish round (2026-11-07, third commit, on top of 44658866b).

Replaces the paper's unreproduced headline counts in the five served dashboard
strings with counts measured by evidence/count_window.sh over 008fad118..ef1273f89,
narrows the site-registry no-gap clause to the theorem, and in both papers-index
SKILL.md mirrors records the measured totals, cites the paper for the four-key
analogy and completes the list of records that claimed a Delta >= 1 gap.
Each replacement must match the stated number of times; the two SKILL.md
mirrors must be byte-identical before and after."""
import sys
from pathlib import Path

root = Path(sys.argv[1])

OLD_COUNTS = "+10,275 Lean lines, 282 pure-kernel declarations, 94 controls"
NEW_COUNTS = "+11,216 net Lean lines, 283 new pure-kernel-guarded declarations, 108 inline examples"

SERVED = [
    ("dashboard/src/html/papers.js", [(OLD_COUNTS, NEW_COUNTS, 1)]),
    ("dashboard/src/html/client-app.js", [(OLD_COUNTS, NEW_COUNTS, 1)]),
    ("dashboard/src/lib/reading-guide.js", [(OLD_COUNTS, NEW_COUNTS, 1)]),
    ("dashboard/src/argon/catalog-data.js", [(OLD_COUNTS, NEW_COUNTS, 2)]),
    ("dashboard/src/lib/site-registry.js", [
        (OLD_COUNTS, NEW_COUNTS, 1),
        ("so every regional entropy is zero (no spectral gap is assumed or proved);",
         "so every regional entropy is zero (the theorem neither assumes nor proves a spectral gap);", 1),
    ]),
]

SKILL = [
    (
        "plus `PhysProof/Targets/GridIsoperimetry.lean` Sections `47–52`. The module, line and guard counts do not "
        "reproduce: `git diff --name-status 008fad118 ef1273f89` adds `22` modules (`21` `GridThreeBoxCluster*` modules "
        "and `GridDiagonalGround.lean`) with `5,226` lines and `60` `assert_pure_kernel` guards, and over the same window "
        "`GridIsoperimetry.lean` grows from `16,808` to `22,798` lines and from `586` to `809` guards)",
        "plus `PhysProof/Targets/GridIsoperimetry.lean` Sections `47–52`. These totals do not reproduce. Over "
        "`008fad118..ef1273f89` (sessions 1054–1059), `git diff --name-status` adds `22` modules (`21` "
        "`GridThreeBoxCluster*` modules and `GridDiagonalGround.lean`) with `5,226` lines, `60` `assert_pure_kernel` "
        "guards and `90` top-level `example` blocks, and `GridIsoperimetry.lean` grows from `16,808` to `22,798` lines, "
        "from `586` to `809` guards and from `38` to `56` examples; in all `+11,216` net lines, `283` newly guarded "
        "declarations, each added in the window, and `108` examples, the counts the dashboard strings give)",
    ),
    (
        "The \"four keys\" of the title are an analogy for the four active sites $F=(1,2)$, $G=(1,1)$, $H=(0,1)$, "
        "$K=(0,0)$; there is no site `J`.",
        "The \"four keys\" of the title are the paper's own analogy (`index.html` Act I, \"The Four-Key Vault "
        "Analogy\": four locks, the master dials $F$ and $G$ and the two halves $(H, K)$ of a split key) for the four "
        "active sites $F=(1,2)$, $G=(1,1)$, $H=(0,1)$, $K=(0,0)$ that `paper.md` §1 introduces; there is no site `J`.",
    ),
    (
        "the journal, the heartbeat and the original dashboard tooltip, thesis and reading-guide contribution claimed a "
        "$\\Delta \\ge 1$ gap for computational-basis diagonal Hamiltonians, which is not proved;",
        "the journal, the heartbeat, the continuity record "
        "(`JOURNAL/continuity/session-1059-cluster-logical-z-operator-access-diagonal-ground-and-symmdiff-sdiff-cmi.json`), "
        "the original dashboard tooltip, thesis and reading-guide contribution, their Argon copy "
        "(`dashboard/src/argon/catalog-data.js`) and this index entry itself, before its 2026-11-07 correction, claimed a "
        "$\\Delta \\ge 1$ gap for computational-basis diagonal Hamiltonians, which is not proved;",
    ),
]


def apply(text, repls, label):
    for old, new, want in repls:
        n = text.count(old)
        assert n == want, f"{label}: expected {want} match(es), found {n}: {old[:70]!r}"
        text = text.replace(old, new)
    return text


for rel, repls in SERVED:
    p = root / rel
    p.write_text(apply(p.read_text(encoding="utf-8"), repls, rel), encoding="utf-8")

paths = [root / ".claude/skills/papers-index/SKILL.md", root / ".agents/skills/papers-index/SKILL.md"]
texts = [p.read_text(encoding="utf-8") for p in paths]
assert texts[0] == texts[1], "mirrors differ before the fix"
t = apply(texts[0], [(o, n, 1) for o, n in SKILL], "SKILL.md")
for p in paths:
    p.write_text(t, encoding="utf-8")
assert paths[0].read_bytes() == paths[1].read_bytes(), "mirrors differ after the fix"
print("applied", sum(len(r) for _, r in SERVED), "served-string replacement groups to", len(SERVED),
      "files and", len(SKILL), "replacements to", len(paths), "SKILL.md mirrors")
