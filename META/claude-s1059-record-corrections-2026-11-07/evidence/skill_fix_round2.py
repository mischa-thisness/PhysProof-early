"""Fix round 2 (2026-11-07): correct the provenance of the 'Record errors' note,
the count wording and the no-gap boundary in both papers-index SKILL.md mirrors.
Each replacement must match exactly once; the two mirrors must stay byte-identical."""
import sys
from pathlib import Path

root = Path(sys.argv[1])
paths = [root / ".claude/skills/papers-index/SKILL.md", root / ".agents/skills/papers-index/SKILL.md"]
REPL = [
    (
        "(`+10,275` Lean lines, `282` pure-kernel declarations, `94` inline controls across `20` new "
        "`PhysProof/Targets/GridThreeBoxCluster*.lean` modules and `PhysProof/Physics/Quantum/GridDiagonalGround.lean`, "
        "plus `PhysProof/Targets/GridIsoperimetry.lean` Sections `47–52`; these are the paper's counts and have not "
        "been reproduced by one command over a stated commit window)",
        "(by the paper's counts, `+10,275` Lean lines, `282` pure-kernel declarations and `94` inline controls across "
        "`20` new modules, `PhysProof/Targets/GridThreeBoxCluster*.lean` and `PhysProof/Physics/Quantum/GridDiagonalGround.lean`, "
        "plus `PhysProof/Targets/GridIsoperimetry.lean` Sections `47–52`. The module, line and guard counts do not "
        "reproduce: `git diff --name-status 008fad118 ef1273f89` adds `22` modules (`21` `GridThreeBoxCluster*` modules "
        "and `GridDiagonalGround.lean`) with `5,226` lines and `60` `assert_pure_kernel` guards, and over the same window "
        "`GridIsoperimetry.lean` grows from `16,808` to `22,798` lines and from `586` to `809` guards)",
    ),
    (
        "**No spectral-gap bound for diagonal Hamiltonians is proved:**",
        "**No general spectral-gap bound for computational-basis diagonal Hamiltonians is proved:**",
    ),
    (
        "of the one constructed family `productHamiltonian c`, used in its first control;",
        "of the one constructed family `productHamiltonian c` (itself diagonal: `productHamiltonian_diagonal`), "
        "used in its first control;",
    ),
    (
        "**Record errors, do not repeat:** the session-1059 journal and heartbeat and the original dashboard tooltips "
        "credited this module with `hasAreaLaw_basisState`, `gridHamiltonian_diagonal_basis_uniqueGround_and_gap` and a "
        "universal $\\Delta \\ge 1$ bound, and listed four minimal keys (`FGH`, `FGK`, `FHJ`, `FJK`); none of these exists.",
        "**Record errors, do not repeat:** the session-1059 journal and heartbeat credited this module with "
        "`hasAreaLaw_basisState` and `gridHamiltonian_diagonal_basis_uniqueGround_and_gap`, neither of which exists; "
        "the journal, the heartbeat and the original dashboard tooltip, thesis and reading-guide contribution claimed a "
        "$\\Delta \\ge 1$ gap for computational-basis diagonal Hamiltonians, which is not proved; the original dashboard "
        "strings said \"four minimal 3-qubit keys\", the heartbeat called `FGH`, `FGK` \"the four 3-tile keys\" "
        "(`heartbeats.md:101`), and this index entry listed them as `FGH`, `FGK`, `FHJ`, `FJK`. "
        "Only `FGH` and `FGK` are minimal, and there is no site `J`.",
    ),
]
texts = [p.read_text(encoding="utf-8") for p in paths]
assert texts[0] == texts[1], "mirrors differ before the fix"
t = texts[0]
for old, new in REPL:
    n = t.count(old)
    assert n == 1, f"expected 1 match, found {n}: {old[:60]!r}"
    t = t.replace(old, new)
for p in paths:
    p.write_text(t, encoding="utf-8")
print("applied", len(REPL), "replacements to", len(paths), "files")
