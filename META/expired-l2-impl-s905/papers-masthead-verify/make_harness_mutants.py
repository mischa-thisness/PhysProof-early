"""Scratch copies of the EDITED harness: one fixture (a deliberately wrong
first-prose selector) and mutants that each break one branch of the harness
change. The worktree harness is never touched."""
import os
WT = '/home/mischa/projects/PhysProof/.claude/worktrees/wf_89134ad6-d22-1'
SRC = os.path.join(WT, 'tests/dashboard-mobile-audit.js')
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'hmutants')
os.makedirs(OUT, exist_ok=True)
src = open(SRC).read()

def must(s, old, new, count=1):
    assert s.count(old) == count, (old[:60], s.count(old))
    return s.replace(old, new)

FIXTURE_OLD = "  '/awareness': '.abstract',\n"
FIXTURE_NEW = "  '/awareness': '.no-such-abstract',\n"
out = {}
# Fixture: the real harness logic, with /awareness pointed at a selector that
# matches nothing. Expected: proseFound false, proseTopPx null, aboveFold null,
# and a paper-fold finding naming the selector.
fixture = must(src, FIXTURE_OLD, FIXTURE_NEW)
out['F_missing_selector'] = fixture
# H1: a missing selector reads as 0 (and so as "above the fold").
h1 = must(fixture, "const proseTopPx = proseFound ? Math.round(prose.getBoundingClientRect().top + sy) : null;",
          "const proseTopPx = proseFound ? Math.round(prose.getBoundingClientRect().top + sy) : 0;")
h1 = must(h1, "aboveFold: proseFound ? proseTopPx < innerH : null,", "aboveFold: proseTopPx < innerH,")
out['H1_missing_reads_as_zero'] = h1
# H1b: the finding for a missing selector is dropped.
out['H1b_missing_finding_dropped'] = must(fixture,
    "      if (!f.proseFound) foldFindings.push(", "      if (false) foldFindings.push(")
# H2: no title-matter fallback (only a <header> counts as a title block).
out['H2_no_title_fallback'] = must(src, "    if (proseFound) {\n      const before =", "    if (false) {\n      const before =")
# H3: aboveFold measured against the viewport WIDTH.
out['H3_fold_vs_width'] = must(src, "aboveFold: proseFound ? proseTopPx < innerH : null,",
                               "aboveFold: proseFound ? proseTopPx < window.innerWidth : null,")
# H4: one paper route's CHROME declaration removed.
out['H4_declaration_removed'] = must(src, "  '/in-verse': 'none',\n", "")
# H5: the paper fold leaks into the gate verdict.
out['H5_fold_gated'] = must(src,
    "      if ((r.overflowPx || 0) > 1) failures.push(`${where}: horizontal overflow ${r.overflowPx}px`);",
    "      if (r.paperFold && r.paperFold.aboveFold === false) failures.push(`${where}: paper fold below the screen`);\n"
    "      if ((r.overflowPx || 0) > 1) failures.push(`${where}: horizontal overflow ${r.overflowPx}px`);")
for k, v in out.items():
    p = os.path.join(OUT, k + '.js')
    open(p, 'w').write(v)
    print(p)
