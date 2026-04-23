# Next-Loop Instructions — Generated 2026-04-19 (post-session 237)

**ARCHIVED — session 237 (2026-04-19).** This was the static target list
used for the autonomous loop between sessions 238–260. As of session 273
the live carry-forward flows through the journal tail + briefing
priority ranking + `.priority-ranking.json`, not through a static file.
The current mechanism is documented in `docs/NEXT-LOOP-INSTRUCTIONS.md`.

Kept here for historical context on how the loop looked before the v2
briefing composer (session 267) automated per-iteration priority
generation.

---

**Authority:** Audit of all 20 open sorrys, priority ranking, triage
report, axiom stratification, and session 236-237 journals. Supersedes
ad-hoc target selection in `session-loop-protocol`.

**Stop conditions:** budget >=85% used, `make loop-end` invoked, or all
P1 targets retired.

---

## P0 — Single highest-ROI target

### 1. `tendsto_product_tfc`

- **Location:** `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2887`
- **Status:** 98% sketch (41/42 steps proved), 1 gap step. Priority
  score 28 (top). Last attempt session 80 — has sat for ~150 sessions.
- **Difficulty:** hard (not very-hard). Triage: SUSPICIOUS.
- **Downstream:** finishing this + the other 3 sorrys in this file
  retires `spectral_thm` as a contagion source, clearing poison from
  **17 downstream nodes** (`wightman`, `mass_gap_def`, `ym_mass_gap`,
  `riemann_hypothesis`, `schrodinger`, `cpt_theorem`, `haag_kastler`,
  `stones_thm`, `hilbert_schmidt`, `ovd`, `jacobson_derivation`,
  `perron_frobenius`, `mass_gap_impossible`, `lcqft`, `wheeler_dewitt`,
  `epstein_glaser`, `spectral_thm` itself).
- **Instructions:**
  1. Read lines 2886-3098 in full to locate the single gap step among
     41 proved steps. `extract-sketches.py` flagged this as `implicit:
     true` with `gap_steps: 1`.
  2. Run `python3 scripts/attempt-log.py tendsto_product_tfc --show`
     to see session 80's ~400-line successful approach and why the
     final step was left open.
  3. Target the gap with either `integralBounded_comp` composition or
     the `prodInd f g n` convergence already constructed above.
  4. After proving, **immediately** run:
     - `lake build PhysProof.Analysis.UnboundedOperator.SpectralTheorem`
     - `python3 scripts/generate-guards.py`
     - `make contagion`
  5. Emit celebration SVG with viewBox `0 0 900 70` (see CLAUDE.md SVG
     moments).

---

## P1 — Spectral-theorem cluster (retires the contagion root)

Work these **in the same session as P0** while the file is hot. All
four are in the same module; proving them collectively unblocks 17
downstream nodes.

### 2. `constructSpectralPVM_domain_eq` — line 691
### 3. `constructSpectralPVM_inner_eq` — line 738
### 4. `constructSpectralPVM_domain_scalarMeasure` — line 844

- **Difficulty (DB):** very-hard, 0 attempts each.
- **Verify before proving (CLAUDE.md Statement Verification Protocol):**
  - Vacuity check: do the PVM construction hypotheses instantiate at
    all for a non-trivial example? Check `spectralPVM_exists`
    (PVMBridge.lean:343) — if that's vacuous, these three inherit.
  - Circularity check: does `constructSpectralPVM` build the PVM
    whose domain/inner/scalarMeasure you're proving equal to the
    originals? If yes, these are definitional-equality obligations,
    not theorems.
- **Expected approach:** PVM spectral construction via integration
  of the indicator family. Look for `integralBounded_comp`,
  `stepApprox_convergence`, and the `SpectralMeasure.mk.injEq` pattern
  used for `spectralMeasure_unique` (CLAUDE.md Proof Patterns §3).
- **If any turns out LIKELY_FALSE or circular:** tag
  `@audit false-statement`, document, axiomatize via
  `Axioms/MathLibDebt.lean` pattern, move on.

---

## P2 — Statement fixes (NOT proofs)

These are pending signature/statement changes identified in session 236.
Do them before attempting a proof; they're cheap and unblock real work.

### 5. `RatHermitian.computableEigenvalues_agree`
- **File:** `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:643`
- **Problem:** Asserts pointwise equality against Classical-choice
  permuted Mathlib eigenvalues — malformed.
- **Fix:** Restate against `eigenvalues₀ ∘ revPerm` (helper exists
  in-file).
- **After restate:** discharge via session 236's Sylvester axiom
  (`countEigsBelow_eq_spectrum_count`). ~40 lines.

### 6. `RatHermitian.gapDetector_agrees`
- **File:** `FiniteDimSpectral.lean:764`
- **Triage: LIKELY_FALSE.**
- **Instructions:**
  1. Verify the statement before touching code. Attempt a counterexample
     with `decide` / small matrix.
  2. If false: tag `@audit false-statement`, restate correctly or
     axiomatize the intended weaker claim, document in-file.
  3. Do **not** spend proof effort until statement is verified.

### 7. `transferMatrix_contraction`
- **File:** `PhysProof/Targets/MassGapFromLattice.lean:1026`
- **Triage: LIKELY_TRUE.** Priority 20.
- **Fix first (per session 236 pivot):** signature needs
  `htrace_bound : ∀ g, trace g ≤ n` hypothesis before the proof is
  honest. Without it the theorem is structurally malformed.
- **Then prove:** ~120-line Cauchy-Schwarz on Haar probability
  measure. Risk: `Measure.haar.IsProbabilityMeasure` instance
  availability on compact groups.

---

## P3 — Fock refactor decision (do not proof-grind)

### 8. `BosonNParticleSpace.instCompleteSpace` — FockSpace.lean:1416
### 9. `FermionNParticleSpace.instCompleteSpace` — FockSpace.lean:2098

- **Status:** Documented in MATHLIB-BLOCKERS-REPORT as *mathematically
  false as stated* for infinite-dim `h` (algebraic `Sym^n` is not
  complete).
- **Decision required, not proof attempt.** Pick one:
  - **(a)** Add `[FiniteDimensional h]` restriction (~10 lines, weakens
    generality — breaks some downstream generality).
  - **(b)** `UniformSpace.Completion` refactor (~500 lines, correct,
    long session).
- **Instructions:** If the session is <2 hours of budget remaining,
  pick (a) and move on. If starting fresh, evaluate (b). Either way,
  do this *after* P0/P1/P2.

---

## P4 — Mathlib-blockers (triage, don't solve)

### 10. `creation_adjoint` — FockSpace.lean:3185
### 11. `ccr` — FockSpace.lean:3358
### 12. `car` — FockSpace.lean:3920

- **Tagged `mathlib-blocker`.** Do **not** attempt direct proof.
- **Instructions:** Apply the `Axioms/MathLibDebt.lean` pattern per
  CLAUDE.md "project_mathlib_debt_axioms" memory. Each needs:
  1. Principled axiom declaration with docstring citing the textbook
     source (CCR: Reed-Simon Vol II §X.7; CAR: Bratteli-Robinson Vol 2
     §5.2).
  2. Mathlib-gap description (what upstream PR would close the debt).
  3. Theorem body becomes one-line axiom invocation.

---

## P5 — Remaining long-tail

Address only if P0-P4 are fully retired.

- `cameron_martin_withDensity` — GaussianMeasure.lean:383 (very-hard,
  LIKELY_TRUE, blocks 8 nodes via `gaussian`). Real proof when ready.
- `spectralPVM_exists` — PVMBridge.lean:343 (very-hard, score -4).
- `integralBounded_indicatorBdd_tendsto` — PVMIntegration.lean:3124
  (hard, SUSPICIOUS).
- `GaugeTransformation.inv'` — Geometry/FiberBundle:176 (hard). Note:
  **this is a `def` with `sorry` in its body — contagion red flag**.
  Either prove, axiomatize, or convert to `opaque`.
- `gribov_no_global_gauge` — same file:588 (very-hard, deep topology).
- `baez_huerta_commutative` — Spin10Model.lean:244 (very-hard, blocks
  `grand_unification`).
- `freeScalarField` — ScalarField.lean:751 (hard, triage **POISONED**).
  Investigate what it depends on transitively before touching.
- `finite_lattice_gap_decidable` — SpectralGapUndecidability.lean:682
  (hard, 2 failed attempts — see session 98 notes: needs Sturm
  sequences not in Mathlib).

---

## Loop discipline

- **Never** weaken a type to `True` or replace a sorry with `trivial`
  on a vacuous statement (CLAUDE.md #1 rule).
- **Never** proof-grind a statement without running the 4-step
  verification protocol (vacuity, circularity, type constraints,
  counterexample search).
- **After every proved sorry:**
  - Run `python3 scripts/generate-guards.py`
  - Run `make contagion` to update `.contagion-db` / `.kernel-sorry-db`
  - Emit celebration SVG
- **Before `make loop-end` / cycling:** write a real journal with all
  three acts (don't let an auto-generated stub publish — CLAUDE.md
  memory `feedback_journal_before_cycle`).
- **Agents editing Lean files MUST use `isolation: "worktree"`** —
  build stampede risk (memory `feedback_agent_worktree_isolation`).
- **Opus only for sub-agents**, never Sonnet (memory
  `feedback_always_opus`).

---

## Session success criteria

- **Minimum win:** P0 (`tendsto_product_tfc`) proved and committed.
  This alone justifies the session.
- **Strong win:** P0 + at least one of P1 (any of the three
  `constructSpectralPVM_*`).
- **Stretch:** P0 + P1 full cluster (all 4 SpectralTheorem sorrys).
  Would reduce open count 20 → 16 and clear the largest contagion
  source in the codebase.
- **Pivot wins:** If P0 turns out to be blocked by a statement bug
  not yet noticed, pivot to P2 (statement fixes — cheap, unlocks
  real work later) before grinding.

## Post-session

1. Journal in real prose (3 acts + reference), not stub.
2. Run `make end` (it handles session_end emit — never emit manually).
3. If smoke test passes, commit + push + `make deploy` (memory
   `feedback_auto_deploy_on_smoke`).
4. Update `.sorry-db` via lifecycle scripts — don't hand-edit.
