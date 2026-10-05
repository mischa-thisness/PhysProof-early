# Gate dry-run: m7_short_gap_detector

Target path: `PhysProof/Foundations/ItFromBit/ShortGapDetector.lean` (2026-10-05).

No gate in INTEGRITY_CHECKS changes exit status because of this module. One advisory finding class names it.

## C1-C6. construction-tautology-gate, undisclosed, severity low (the gate trips only at `high`)

Summary line: `303 (85 undisclosed [0 high] / 218 disclosed; 72% disclosed)` becomes
`309 (91 undisclosed [0 high] / 218 disclosed; 71% disclosed)`. All six new undisclosed items are inline-test `example`s in this file:

| line | statement | stipulation symbol |
|------|-----------|--------------------|
| 758 | `tapesUpToTwo.length = 7 ∧ tapesOfThree.length = 8` | `tapesOfThree` |
| 763 | `encodeUnary [5, 0, 5] = [2, 1, 1, 1, 1, 2]` | `encodeUnary` (same dir) |
| 764 | `hasGap [5, 0, 5] = true` | `hasGap` (same dir) |
| 767 | `hasGap [] = false ∧ hasGap [0] = false ∧ hasGap [0, 1, 2] = false` | `hasGap` (same dir) |
| 823 | `gapFromPrefix2 [2, 1] = true` | `gapFromPrefix2` |
| 828 | `tinyGapDetector.length = 4 ∧ gapDetectorUnaryAST.length = 29` | `tinyGapDetector` |

Detector message (each): "the whole claim is carried by a locally-defined computation, so the statement is opaque to a reader:
state the checked property in the theorem itself, or add ONE sentence saying what `<symbol>` checks and that the
kernel/compiler evaluated it. Do NOT delete the theorem and do NOT weaken it to `sorry`." Note: "an `example` states no
named claim (CLAUDE.md principle 6 inline test)".

How disclosure is read (`detect-construction-tautology.py`, `local_disclosure`): the declaration's own docstring and the
comment, blank and attribute lines directly above it count. The walk stops at the first line of code.
A matching term is one of `DISCLOSURE_TERMS`: "definitional", "by definition", "by construction", "read back", "reads back", "is the literal", and others.
Examples 764 and 767 sit directly under another example, so nothing above them is read.

Fix (optional; the detector rates these low): give each of the six examples a one-line docstring or `--` line that names it as a definitional check. For example:
- 758: `/-- Bookkeeping read back by \`decide\`: the two proof-scaffolding tables have 7 and 8 entries. -/`
- 763/764/767: put a `-- Definitional checks, evaluated by \`decide\`:` line directly above each one. A shared docstring on 763 does not cover 764 or 767.
- 823: extend the existing docstring with "A definitional check, evaluated by `decide`."
- 828: extend the existing docstring with "Definitional: the lengths are read back by `decide`."

Probe result. I applied exactly these six edits to a scratch copy (`raw/probe_disclosure_SGD.diff`).
The detector then reads `309 (85 undisclosed [0 high] / 224 disclosed; 72% disclosed)`, which is the baseline undisclosed count.
The copy compiled with exit 0 and zero errors and zero warnings.

Do not put the disclosure term in the `/-! ## Inline tests ... -/` section header. A term at module scope discloses every later declaration in the file.
That would include the non-definitional `example` at line 833 (the width-2 remark, proved by `rintro`). It would also cover anything added below the header later.

## Informational (no action)

- kernel-trust-gate: module tier `compiler-trusted-transitive` (via `ItFromBit` and `FuelBoundedAgreeBF`). This is an import-closure over-approximation.
  All 29 theorems carry `assert_pure_kernel`. The proofs use `decide` and `decide +kernel`, and no `native_decide`.
- construction-tautology stats list four interface lemmas from this file as `excluded_interface_lemma`. These are excluded, not findings.
- PLG / narrative: the PLAIN block parses (confidence 82, svg, breaks). `narrative-audit --gate` finds no overclaim.
- module-header: CONFORMING.
- dashboard-yaml-lint: valid. `blockedBy: bf_it_from_bit, bf_gap_correctness, fuel_bounded_agree_bf` all resolve. The id `short_gap_detector` is unique.
- architecture-layers: green. Importing `Foundations/Interpretability/FuelBoundedAgreeBF` adds no unregistered upward edge (16 registered edges in both trees).
- Per-module `#lint in PhysProof.ItFromBit.ShortGapDetector`: "Found 0 errors in 35 declarations ... with 19 linters".
- Standalone compile: exit 0, zero errors, zero warnings.
