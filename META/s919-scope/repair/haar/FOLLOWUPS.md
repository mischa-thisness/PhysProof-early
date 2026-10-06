# s919 repair KEY=haar — FOLLOWUPS for the orchestrator

Approved repair (owner, s919): `transferMatrix_contraction_axiom` is equivalent to
`Measure.haar univ = 1`, which is a claim about `Classical.choice`. The repair builds the
measures from `haarMeasure ⊤` and then proves the axiom.

Status: done in patch mode. The tree is untouched and nothing was committed.

* The patch is `META/s919-scope/repair/haar/haar.patch` (+204 / −51). It touches only
  `PhysProof/Targets/MassGapFromLattice.lean`. `git apply --check` from the repo root
  exited 0.
* `MassGapFromLattice.pristine.lean` is byte-identical to HEAD (`cmp`). Compiled: 0 errors,
  12 warnings (`pristine.out`).
* `MassGapFromLattice.new.lean` is the exact post-patch file content. Compiled: 0 errors,
  12 warnings, the same multiset as pristine once line numbers are stripped (`new.out`).
* `MassGapFromLattice.patched.lean` is `new` plus an appended `#print axioms` block, a
  constant-kind `#eval`, a verbatim-statement `example` and a `measure_univ = 1` `example`.
  Compiled: 0 errors, and the warnings again match pristine (`patched.out`).
* `MassGapFromLattice.before-axioms.lean` is pristine plus the same print block, giving the
  BEFORE closures (`before-axioms.out`).
* Compile command, from the repo root, for every file:
  `bash META/s919-scope/axiom-sweep/probe.sh -DautoImplicit=false -DrelaxedAutoImplicit=false -DmaxSynthPendingDepth=3 -DmaxHeartbeats=500000 -Dweak.linter.mathlibStandardSet=true <file>`.
  The `-D` flags reproduce `lakefile.toml [leanOptions]`, because `lake env lean` ignores
  them.
* The patch contains no `sorry`, `admit` or `native_decide`.

## What the patch does

1. **New `normalizedHaar G := haarMeasure (⊤ : PositiveCompacts G)`.** It comes with:
   * `normalizedHaar_univ : normalizedHaar G univ = 1`, via `haarMeasure_self`, pure kernel;
   * the instances `normalizedHaar_isProbability` and `normalizedHaar_isHaarMeasure`;
   * `spatialHaarMeasure_isProbability`, derived through `Measure.pi`.

   This follows the pattern of `WilsonConfiguration.suHaar`.
2. **Factor swap.** `spatialHaarMeasure` and both `Measure.pi` in `transferMatrixFun` now use
   `normalizedHaar G` instead of `MeasureTheory.Measure.haar`. The seven measure mentions
   inside the proof of `transferMatrix_memLp` were updated to match. Its statement text is
   unchanged.
3. **The axiom becomes a theorem.** `private axiom transferMatrix_contraction_axiom` is now
   `private theorem transferMatrix_contraction_axiom`, with the same name and statement text.
   The proof body is about 44 lines. It is the scout's `contraction_of_probability` with
   the instance plumbing removed. Two new public helpers support it:
   * `temporalPlaquetteAction_nonneg`, which holds including `n = 0`;
   * `transferKernel_norm_le_one`.
4. **Docstrings.** The ones that claimed total mass 1, or cited the axiom, were rewritten:
   * `spatialHaarMeasure`, `TimesliceHilbert` and `transferMatrixFun`;
   * the retired theorem (which records the s919 equivalence finding);
   * `transferMatrix_contraction`, which gained a docstring it did not have before;
   * `transferMatrix_bounded`, `transferMatrix_eigenvalue_le_one` and
     `transferMatrix_eigenvalues_bddAbove`;
   * the PLAIN block's `breaks:` line.
5. **New in-file guards in the footer.**
   * `assert_no_sorry normalizedHaar_univ`
   * `assert_pure_kernel` on `normalizedHaar_univ`, `temporalPlaquetteAction_nonneg`,
     `transferKernel_norm_le_one`, `transferMatrix_contraction_axiom` (private; it resolves
     in-file), `transferMatrix_contraction`, `transferMatrix_bounded`,
     `transferMatrix_eigenvalue_le_one` and `transferMatrix_eigenvalues_bddAbove`.

The statement is verbatim. `patched.lean` checks
`example : <the s239 axiom statement copied from pristine> := @transferMatrix_contraction_axiom`,
and the `#eval` over `env.constants` reports
`_private.….PhysProof.transferMatrix_contraction_axiom : theorem`.

## 1. Root pins to add to PhysProof.lean

Put these beside the s913/s918 retirement pins. The private theorem cannot be named by
ident from the root, so the ident pins go on the public wrapper. Its closure contains the
private theorem's closure.

```lean
-- ============================================================
-- Wilson transfer-matrix L² contraction: the s239 axiom is a theorem (s919)
-- ============================================================
-- `transferMatrix_contraction_axiom` (private, Targets/MassGapFromLattice.lean) was an
-- axiom from s239 to s919. The s919 axiom sweep proved its statement EQUIVALENT to
-- `Measure.haar (univ : Set G) = 1` (Mathlib's `haar` is normalized at a
-- Classical.choice-selected compact), so it was independent rather than provable.
-- Owner-approved repair: the timeslice measures are products of
-- `normalizedHaar G = haarMeasure ⊤` (total mass 1, kernel-checked), and the axiom is a
-- theorem with the same name and statement text. The string form matches the mangled
-- `_private.PhysProof.Targets.MassGapFromLattice.0.PhysProof.transferMatrix_contraction_axiom`
-- (negative and positive controls: META/s919-scope/repair/haar/controls/).
assert_axiom_retired "PhysProof.transferMatrix_contraction_axiom"
assert_no_sorry PhysProof.transferMatrix_contraction
assert_pure_kernel PhysProof.transferMatrix_contraction
assert_pure_kernel PhysProof.transferMatrix_bounded
assert_pure_kernel PhysProof.transferMatrix_eigenvalue_le_one
assert_pure_kernel PhysProof.normalizedHaar_univ
```

The pin was checked with controls:

* **Negative control:** `controls/RetiredPinNegControl.lean` imports the live HEAD module
  and runs the pin. It fails (rc=1) and names
  `_private.PhysProof.Targets.MassGapFromLattice.0.PhysProof.transferMatrix_contraction_axiom`.
* **Positive control:** `controls/RetiredPinPosControl.lean` is the patched file plus
  `import PhysProof.Util.AxiomCarriers` plus the pin. It passes (rc=0).

## 2. MathLibDebt.lean ledger edit

In `PhysProof/Axioms/MathLibDebt.lean`, **delete lines 756–771** (as of HEAD). That is the
string entry `    "transferMatrix_contraction_axiom",` and its 15 comment lines, ending
`      --     Layer 10 lattice gauge theory).`. Replace them with this comment block, in the
same style as the RETIRED s913 entry at :788:

```
    -- RETIRED s919: `transferMatrix_contraction_axiom` (session 239, ledgered s647) — the
    -- L² contraction ‖Tψ‖ ≤ ‖ψ‖ of the Wilson transfer matrix — is a THEOREM since s919,
    -- same name and same statement text (name-preserving retirement,
    -- docs/AXIOM-DISCHARGE-PROTOCOL.md), in PhysProof/Targets/MassGapFromLattice.lean.
    -- The s919 axiom sweep proved the statement EQUIVALENT to `Measure.haar univ = 1`
    -- over the measures the file then used (Mathlib's `Measure.haar` is
    -- `haarMeasure (Classical.arbitrary _)`): a claim about Classical.choice, neither
    -- provable nor refutable (META/s919-scope/axiom-sweep/lattice-transfer/). Owner-approved
    -- repair: the timeslice measures are products of `normalizedHaar G` = `haarMeasure ⊤`
    -- (total mass 1, kernel-checked), so `transferMatrix` / `TimesliceHilbert` now refer to
    -- the normalized measure. The proof (~45 lines) needed neither the planned
    -- IntegralOperatorContraction.lean Schur-test brick nor Cauchy-Schwarz: kernel ≤ 1
    -- (S ≥ 0 under trace ≤ n, including n = 0), pointwise ‖Tψ(U)‖ ≤ ‖ψ‖₁ ≤ ‖ψ‖₂ on the
    -- probability space, then the L∞ → L² bound. Pinned from the root by
    -- assert_axiom_retired + assert_pure_kernel (PhysProof.lean).
```

* `mathlibDebtCount = mathlibDebtItems.length` drops by 1 automatically. No hard-coded count
  asserts it (grep).
* The header at :750–755 says "three axioms". That was already partly historical, because
  the s913 retirement under the same header kept the header. Left as is, following that
  precedent.
* Coordination: other s919 repair keys (`repair/margolus-levitin`, `landing/fock`) also
  patch `MathLibDebt.lean`. Their hunks are elsewhere in the file. This edit touches only
  :756–771.

## 3. .refuted-axioms.json

**No entry.** The axiom was not refuted. The s919 sweep classified it UNDETERMINED: its
statement is equivalent to a choice-dependent claim, so it is consistent but not provable
as the measures then stood. The registry's `axioms[]` and `retired[]` hold kernel-refuted
axioms only. This is a retirement by proof after an approved definition repair, recorded
by the root pins and the ledger comment.

## 4. Importers and other users of the measures (grep)

Two `.lean` files in the library import `PhysProof.Targets.MassGapFromLattice`:

* **`PhysProof.lean`** (:455) imports it and has no pins on this module's declarations.
* **`PhysProof/Targets/CapstoneVacuityAudit.lean`** (:65) uses only
  `assert_not_vacuous PhysProof.lattice_to_wightman_unconditional_strong`. The patch does
  not touch that declaration, and its closure is unchanged before and after (table below).
  No breakage.

Nothing outside MassGapFromLattice.lean uses `spatialHaarMeasure`, `TimesliceHilbert`,
`transferMatrixFun`, `transferMatrix*` or the eigenvalue definitions. There are only two
comment mentions, both still accurate:

* `PhysProof/Targets/YangMillsMassGap.lean:722` lists `transferMatrix_contraction` as a
  dependency of the substantive form. That is still true; the dependency is now a theorem.
* `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:148` says "see MassGapFromLattice
  for the analogous `TimesliceHilbert`". That file has its own separate `μ` parameter.

Two META probes will stop compiling once the patch lands. Neither is in the library build;
they are records of the pre-repair state:

* `META/s919-scope/axiom-sweep/lattice-transfer/ContractionNormalisation.lean`. Its
  `fun_eq` hard-codes `Measure.haar` inside `transferMatrixFun`'s unfolding, and
  `haar_univ_le_one_of_contraction` depends on it.
* The `-verify` copies that import the module, if any. `lattice-transfer-verify/` only
  re-checks the square-root probe, so it is unaffected.

### Meaning changes inside MassGapFromLattice.lean (approved scope)

These declarations now refer to the normalized measure. Their source text is unchanged
except for the factor swap:

* `spatialHaarMeasure` and `TimesliceHilbert`, with its three instances and `.toFun`;
* `transferMatrixFun`, `transferMatrix_memLp` and `transferMatrix`;
* `transferMatrix_eigenvalues`, `transferMatrix_largestEigenvalue`,
  `transferMatrix_secondEigenvalue` and `latticeMassGap`;
* the `operatorLogTransferMatrix` / `latticeHamiltonian` stubs (type only; the bodies are
  `0`);
* every spectral theorem that mentions them.

The following is a pen-and-paper argument and was not kernel-checked. Haar uniqueness gives
`Measure.haar = c • normalizedHaar G` with `c = Measure.haar univ ≥ 1`. Then:

* `T_old = c^(|links|+|sites|) • T_new` as functions;
* eigenvalue sets scale by the same positive constant;
* `sSup` commutes with positive scaling in ℝ, junk values included;
* so `latticeMassGap`, a ratio `λ₁/λ₀`, is unchanged by the repair. Only the absolute
  eigenvalues move.

If anyone needs the invariance kernel-checked, it is a candidate follow-up.

`lattice_massGap_uniform_hbound_unsatisfiable` does not depend on the measure, and it stays
pure kernel.

## 5. Stale prose outside the approved edit (not changed by this patch)

* `Papers/modules/PhysProof_Targets_MassGapFromLattice.html:201`: "This is the one place the
  development relies on an explicit Mathlib-debt axiom, `transferMatrix_contraction_axiom`
  … the Haar measure on a compact group is a probability measure … obstruction is
  threefold …". This is now false on every point. The module page needs regenerating or
  rewording.
* `Papers/modules/PhysProof_Targets_MassGapFromLattice.html:205`: "The bound r ≤ 1 is fully
  formal". Before the patch this rested on the axiom. It is now true, and pure kernel.
* `docs/MATHLIB-BLOCKERS-REPORT.md:460` and `:623` list `transferMatrix_contraction` as a
  hard Mathlib blocker and propose "Prove … directly via Cauchy-Schwarz". This is a
  historical snapshot (reference-only); it could get a one-line "retired s919" banner.
* `docs/DASHBOARD-GUIDE.md:184` uses "Stuck on transferMatrix_contraction" as an
  illustrative example. Harmless, but it now names a closed item.
* `META/s919-scope/axiom-sweep/DIGEST.md:111–119` classifies the axiom UNDETERMINED, and
  `lattice-transfer/NOTES.md` §(2) agrees. That is the correct history; consider adding a
  note that it was retired by repair.
* These are inside `MassGapFromLattice.lean` but outside the approved edit. They were stale
  before this patch and left untouched:
  * header `diffRationale:` at :10 ("8 sorry locations …");
  * NARRATIVE at :188–195 ("7 remain sorry'd … blocked on equipping TimesliceHilbert with
    InnerProductSpace");
  * footer comment at :1746 ("sorry only in L2 membership proof").

  Line numbers are pristine.
* Dot-files will regenerate on the next census or `make end` and still name the axiom:
  `.axiom-closure-census.json`, `.genuine-closure-report.json`,
  `.axiom-dependency-matrix.json`, `.axiom-stratification.json`, `.trust-factors*.json`,
  `.sorry-db`, `.signature-registry`, `.papers-db` and `.lei-audit.json`. New declarations
  to register: `normalizedHaar`, `normalizedHaar_univ`, `normalizedHaar_isProbability`,
  `normalizedHaar_isHaarMeasure`, `spatialHaarMeasure_isProbability`,
  `temporalPlaquetteAction_nonneg` and `transferKernel_norm_le_one`.

## 6. Measured `#print axioms` closures

Both columns were measured in this session with the same probe command and options:

* BEFORE: `before-axioms.out` (pristine plus prints);
* AFTER: `patched.out`.

K3 = `[propext, Classical.choice, Quot.sound]`.

| declaration | BEFORE | AFTER |
|---|---|---|
| `transferMatrix_contraction_axiom` (private) | K3 + `transferMatrix_contraction_axiom` (is an axiom) | K3 (is a theorem) |
| `transferMatrix_contraction` | K3 + `transferMatrix_contraction_axiom` | K3 |
| `transferMatrix_bounded` | K3 + `transferMatrix_contraction_axiom` | K3 |
| `transferMatrix_eigenvalue_le_one` | K3 + `transferMatrix_contraction_axiom` | K3 |
| `transferMatrix_eigenvalues_bddAbove` | K3 + `transferMatrix_contraction_axiom` | K3 |
| `transferMatrix_largestEigenvalue_pos` | K3 + `transferMatrix_contraction_axiom` | K3 |
| `transferMatrix_secondEigenvalue_pos` | K3 + `transferMatrix_contraction_axiom` | K3 |
| `lattice_massGap_pos` | K3 + `transferMatrix_contraction_axiom` | K3 |
| `transferMatrix_memLp` / `transferMatrix` / `transferMatrixFun` | K3 | K3 |
| `spatialHaarMeasure` / `TimesliceHilbert` | K3 | K3 |
| `lattice_massGap_uniform_hbound_unsatisfiable` | K3 | K3 |
| `lattice_to_wightman_unconditional_strong` | K3 + `compact_simple_classification` + `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | unchanged |
| `normalizedHaar_univ` (new) | — | K3 |
| `temporalPlaquetteAction_nonneg` (new) | — | K3 |
| `transferKernel_norm_le_one` (new) | — | K3 |

The axiom carried 8 declarations before the patch. Afterwards all 8 are pure kernel and
the axiom no longer exists.

Honest-count note: `transferMatrix_largestEigenvalue_pos`, `_secondEigenvalue_pos` and
`lattice_massGap_pos` are still conditional-form, because they take Perron-Frobenius
hypotheses. Being pure kernel does not change their bucket.
