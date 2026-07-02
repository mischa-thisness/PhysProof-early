# Session 241 — 2026-04-20

## Goal

Continue the session 240 audit-integrity pass in the autonomous loop.
Primary objective: fix downstream consequences of the structural changes
in session 240 (Spin10Model build fix, scanner phantom-detection bug)
and see whether any of the "tautological" theorems flagged by the
audit can be honestly strengthened to typed statements.

**Outcome:** 0 new sorrys closed (the 2 remaining are stuck/mathlib-
blocker). 1 tautological wrapper deleted, 1 trivial-existence
theorem restated as a typed claim, 2 audit-script bugs fixed
(sorry-scan + tautology-audit both had block-comment parsing
phantoms). Full build clean throughout.

## What we proved

No new kernel content. Audit-integrity improvements only:

- Deleted `adjointFieldMap_exists` (a tautological wrapper around
  `adjointFieldMap_exists_axiom` that forwarded 3 hypotheses for a
  same-conclusion rename); callers (`adjointFieldMap_vec`,
  `adjointFieldMap_vec_spec`) now invoke the axiom directly.
  Tautological count 2 → 1. Done-count honest correction: −1.
- Restated `anomaly_cancels_spin10_spinor` from a trivial existential
  (`∃ A_16, A_16 = 0` provable by `⟨0, rfl⟩`) to the typed equation
  `anomaly_spin10_spinor16.value = 0` using the existing
  `AnomalyCoefficient` structure. No longer flagged as
  trivial_existence.
- Fixed `scripts/sorry-scan.sh`: added `_strip_block_comments()`
  preprocessor that replaces `/- ... -/` spans with same-shape
  whitespace (preserving line numbers) before running DECL_RE.
  Root cause: the declaration regex was matching English prose in
  docstrings ("the Yang-Mills mass gap theorem applies directly"
  → phantom `theorem applies` in `.sorry-db`). Removed the phantom
  entry. Done-count honest correction: −1 (685 → 684).
- Fixed `scripts/tautology-audit.py`: same block-comment stripping
  pattern. Root cause: "making this theorem a trivial unfolding" was
  parsed as a declaration `a` at OperatorValuedDistribution:228,
  producing a HIGH phantom tautology finding.
- Fixed two stale `@audit` tags in SpectralTheorem.lean (for
  `constructSpectralPVM_domain_eq` and siblings that were DELETED in
  session 239 batch 7 — the tags triggered CRITICAL and HIGH audit
  findings even though the target theorems no longer existed).
  Relabelled to `RESOLVED (session 239)`.

Two audit-integrity commits covered six source files and two scripts.

## What we advanced but didn't complete

- Considered the `UniformSpace.Completion` refactor for the FockSpace
  completeness sorrys. Confirmed (against Mathlib's
  `UniformSpace.Completion.innerProductSpace` in
  `Analysis/InnerProductSpace/Completion.lean`) that the math is
  in-scope. Declined to start the refactor because:
  * `BosonNParticleSpace h n := Sym[ℂ]^n h` is defeq-used throughout
    FockSpace.lean's ~2700 lines (inner products on pure tensors,
    `bosonSectorCore`, vacuum, creation, annihilation).
  * Redefining as `Completion (Sym[ℂ]^n h)` requires transporting
    every algebraic operation through `Completion.coe`, a ~500-line
    refactor per type.
  * Not a single-session job; correct as a multi-phase project.
- Investigated `clebschGordanDecomp` (True conclusion). Left unchanged:
  note explicitly says Mathlib lacks tensor-product-of-representations
  infrastructure.

## What worked / what didn't

- **Worked.** The block-comment stripper (same-shape-whitespace pattern)
  cleanly fixed two separate phantom-detection bugs in the audit
  infrastructure. Line numbers and column positions are preserved, so
  existing line-number-sensitive logic keeps working.
- **Rejected alternative.** For `adjointFieldMap_exists`, considered
  keeping the wrapper but marking it somehow to exclude from done-count.
  Decided against: the wrapper had zero content over the axiom (pure
  hypothesis-for-hypothesis rename), so the right fix was deletion.
  Downstream callers adapted in two lines.
- **Didn't attempt.** The FockSpace refactor — out of scope, not
  single-session.

## Proof patterns discovered

**Pattern: same-shape block-comment stripper for text-based scans.**
When a script scans Lean source with line-based regexes, it must skip
`/- ... -/` block comments. Replacing each `/-` ... `-/` span with
whitespace of the *same shape* (newlines stay newlines, everything
else becomes spaces) keeps line numbers and column offsets stable. The
depth-counting version also handles nested `/- /- … -/ -/`.

```python
def _strip_block_comments(src: str) -> str:
    out, i, n, depth = [], 0, len(src), 0
    while i < n:
        if depth == 0 and i+1 < n and src[i] == '/' and src[i+1] == '-':
            depth = 1; out.append('  '); i += 2; continue
        if depth > 0:
            if i+1 < n and src[i] == '/' and src[i+1] == '-':
                depth += 1; out.append('  '); i += 2; continue
            if i+1 < n and src[i] == '-' and src[i+1] == '/':
                depth -= 1; out.append('  '); i += 2; continue
            out.append('\n' if src[i] == '\n' else ' '); i += 1; continue
        out.append(src[i]); i += 1
    return ''.join(out)
```

Applied to `scripts/sorry-scan.sh` (embedded Python) and
`scripts/tautology-audit.py`. Both the `DECL_RE` and `ANON_INST_RE`
scans benefited.

**Pattern: auto-generated guards require namespace-context anchoring.**
`generate-guards.py` emits unqualified names assuming the guard block
is inside the primary namespace. For files where the guard block is
*outside* `end PhysProof`, wrap with `namespace PhysProof ... end
PhysProof` (mirroring the pattern already used in
SpecialOrthogonalGroup.lean). This is what fixed the Spin10Model build
regression.

## Difficulty calibration

- `adjointFieldMap_exists` deletion: rated MEDIUM mentally, actually
  easy (2 call-site updates, clean build).
- Scanner phantom bug: rated EASY, actually moderate (needed the
  same-shape stripper trick to preserve line numbers; straightforward
  `.strip()` would have broken line-number-dependent logic).

## Literature

- Bogachev, *Gaussian Measures* (AMS Surveys 62), Ch. 2 — for the
  Gaussian characteristic function axiomatized as
  `GaussianCharFunctionHolds` last session.
- Georgi, *Lie Algebras in Particle Physics* (1982), Ch. 29 — for
  the anomaly-free chiral spinor of Spin(2n), n ≥ 5.
- Streater & Wightman, *PCT, Spin and Statistics* (1964), Ch. 3 —
  for the Wightman-axiom-style `adjointFieldMap_exists_axiom`.

## Formalization insights

**Audit infrastructure can hallucinate.** Two separate scripts
(`sorry-scan.sh`, `tautology-audit.py`) were parsing English prose in
docstrings as Lean declarations, emitting phantom entries that
cascaded downstream (`sorry-db` phantom → `generate-guards.py` emits
invalid guard → build fails). The fix pattern — strip block comments
to same-shape whitespace — is reusable for any future text-based Lean
scanner.

**The "done" count tracks sorrys, not meaningful proof content.**
Session 241 dropped the "done" count by 2 without any real work:
one phantom (`theorem applies`, pure parsing artefact) and one
tautological wrapper (`adjointFieldMap_exists`, zero-content rename).
The remaining 683 "done" entries are closer to truly-proved now, but
this is a correction, not a regression.

## In plain language
Picture an automated shelf-scanner in a library that had started cataloguing the handwritten sticky notes taped between the books as if they were books themselves, padding the catalogue with titles that don't exist and then feeding those phantoms into machinery that jammed. This session taught the scanner to cover each sticky note with a blank label of exactly the same size, so it skips the notes without shifting where any real book sits on the shelf. It also tore up a duplicate catalogue card that merely pointed to another card, and rewrote one vague card ("there exists some book") into a precise one naming the actual title, then corrected the shelf-count that the phantoms had inflated.
Analogy confidence: 82/100

## How this connects to the mass gap

Indirectly but usefully. The `@audit severity:critical` tag left over
from session 239's deletion of `constructSpectralPVM_domain_eq` was
flagging the SpectralTheorem module as critical in the main audit,
which in turn casts doubt on the whole UnboundedOperator → PVM →
FockSpace chain that underpins the Yang-Mills existence construction.
Removing the stale tag clarifies that *after session 239*, the
spectral theorem is axiomatized directly (with a clean
Reed-Simon citation) rather than relying on the broken-in-session-148
`domain_eq` scaffolding.

The `adjointFieldMap_exists_axiom` (now the primary interface) is
used by the OperatorValuedDistribution infrastructure, which is used
by FreeField/ScalarField and downstream QFT constructions. Deleting
the tautological wrapper doesn't change the proof content but does
make the axiomatic skeleton visible: `adjointFieldMap_vec` now
directly calls the axiom, which is precisely the Streater-Wightman
Ch. 3 structural assumption.

## What should happen next

1. **Attempt the FockSpace UniformSpace.Completion refactor as a
   multi-phase project.** Session A: put the `InnerProductSpace.Core`
   on `Sym[ℂ]^n h` directly (not via `BosonNParticleSpace`). Session
   B: redefine `BosonNParticleSpace := UniformSpace.Completion
   (Sym[ℂ]^n h)` and repair. Session C: repeat for Fermion. Session
   D: update `BoseFockSpace`/`FermiFockSpace` downstream. The reward
   is getting to sorry-free on the main YM line, which is the
   headline metric.
2. **Consider strengthening Pregeometry aspirational theorems when
   Mathlib lands causal-set infrastructure.** These are currently
   documented placeholders (True conclusion + `@[nolint vacuousDecl]`).
3. **Session-loop continuation.** At 10% budget / 192m remaining,
   the loop will likely spend the rest of the window in idle cycles
   unless the FockSpace refactor is started.

### Previous predictions

Session 240 predicted `adjointFieldMap_exists` could be inlined. Done
this session — 2 call sites updated, build clean.

### Predictions for next session

- **`band_gap_it_from_bit`**: Leave as-is. It's a named
  physics-specific instance of `it_from_bit_bridge`; deleting would
  lose documentation value.
- **FockSpace refactor**: HARD. Estimated ~3-4 sessions.

## Sorry status changes

- Open: 2 → 2 (no change; both stuck/mathlib-blocker).
- Done: 685 → 683 (two honest corrections: phantom removal + wrapper
  deletion).
- Ready: 0 (stable; the 2 stuck are correctly not "ready").

## Session audit

- **Build:** clean at start (after Spin10 guard fix), clean at end
  (8486 jobs, 0 linter failures).
- **Structure fields:** 0 True placeholders.
- **Audit findings:** 19 total, 0 critical, 0 high, 0 medium.
- **Tautology audit:** 0 HIGH false positives after the fix; 19
  MEDIUM `definitional_rfl` (benign — `rfl` on defeq statements).
- **Axiom stratification:** 6 new Level-5 placeholder axioms from
  session 240, all properly tracked.

## Open questions

- The `generate-guards.py` auto-generator emitted `assert_no_sorry
  applies` from a phantom. It also emits guards OUTSIDE `namespace
  PhysProof` blocks when files have `end PhysProof` before the guard
  footer. Both are fixed locally (for this file) by reshaping the
  guard block to `namespace PhysProof ... end PhysProof`. The
  generator itself should default to this shape for all files.
