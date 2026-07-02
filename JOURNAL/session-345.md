# Session 345 — 2026-04-28

## Goal

Mischa override of LAND regime, third consecutive session. Directive:
*"make session && attack 5 remaining proof targets surveyed earlier,
unlimited budget, as parallel as possible."*

The five surveyed targets, drawn from session 344's carry-forward and
CLAUDE.md's "Other candidates surveyed but deferred":
1. `hermitian_largest_eigenvalue_continuous` — predicted EASY ~120 LOC
   (twin of s344's smallest-eigenvalue continuity).
2. Refactor `spectralGapMatrix_continuous` — predicted TRIVIAL ~20 LOC
   (consume s344's proof for the `k = n-1` slice).
3. `multivariate_UAT_relu_mlp_certified` — Cybenko 1989 / Leshno-Lin-
   Pinkus 1993 universal approximation theorem; principled Mathlib-debt
   axiom; multi-session.
4. `jost_cpt_theorem` — Clay-class Jost / Streater-Wightman CPT theorem;
   5,000-15,000 LOC estimate; multi-session.
5. `TruncationEigenvalueUpperBoundHolds.placeholder` — flagged as
   "vacuously closeable" per CLAUDE.md; needs opaque-target restatement.

**Outcome:** 5 / 5 streams returned with substantive landings. All
worktree-isolated, all pure Opus, all clean build (8528/8528) on
integration. Net: 2 axioms retired (UAT promoted to theorem; Truncation
opaque/axiom pair retired); 1 monolithic axiom decomposed into 4 named
sub-axioms; 1 new sorry-free continuity twin theorem; 1 new split-form
gap-continuity theorem; 1 honest `_unconditional` companion.

## What we proved (per stream)

**Stream A — `hermitian_largest_eigenvalue_continuous`** (commit
`683e6131`, +211 LOC in `NeuralGapDetection.lean`). Pure-kernel
deps. Composes three iSup-mirror sub-lemmas (Lemma C':
`iSup_sphere_eq_iSup_nonzero_rayleigh` via Mathlib's
`iSup_rayleigh_eq_iSup_rayleigh_sphere`; Lemma B':
`continuous_iSup_sphere_of_jointly_continuous` via
`IsCompact.continuous_sSup`; Lemma A':
`hermitian_eigenvalues₀_first_eq_iSup_rayleigh` via
`hasEigenvalue_iSup_of_finiteDimensional` + index-pinning by
`eigenvalues₀_antitone (Nat.zero_le _)`). Reuses s344's
`continuous_uncurry_unnormalized_rayleigh` auxiliary unchanged. The
`k = ⟨0⟩` slice of `hermitian_eigenvalues₀_continuous` is now
redundantly proved internally — symmetric with s344's
`k = ⟨n-1⟩` slice.

**Stream B — `spectralGapMatrix_continuous_split`** (commit `427763da`,
+50 LOC in `Targets/NeuralVerification.lean`). New theorem taking the
`k = n-2` and `k = n-1` slices as separate hypotheses (vs the original
`∀ k`-bundled form). Pure-kernel proof body. The original
`spectralGapMatrix_continuous` is preserved unchanged for backward
compatibility with the two NeuralGapDetection.lean call sites; future
migration is a separate atomic commit.

**Stream C — `multivariate_UAT_relu_mlp_certified` PROMOTED to
theorem** (commit `9c440e91`, +497/-49 LOC in `NeuralApproximation.lean`
+ 150-line plan doc). The original Mathlib-debt axiom is now a derived
theorem composing two ingredients via the triangle inequality:
- **Stone-Weierstrass density of the coordinate subalgebra** — proved
  as the genuine theorem `coordSubalgebra_dense_on_compact` via
  Mathlib's `exists_mem_subalgebra_near_continuous_of_isCompact_of_separatesPoints`,
  with `coordSubalgebra_separatesPoints_of_pos` as the supporting
  separation-of-points lemma.
- **Polynomial→ReLU uniform approximation** — abstracted as the new
  smaller residual axiom `coordPolynomialFunction_uniform_relu_approximable`,
  with a 6-phase constructive retirement plan
  (`.planning/multivariate_uat_retirement_plan.md`, ~1100 LOC budget)
  via Yarotsky-style triangular-wave squaring + Telgarsky depth-vs-
  width separation.

The composition uses `ε/4 + ε/4 ≤ ε` to combine the two approximations.
3 partial-retirement theorems (k=0, K=∅, zero-function cases) are
also provided as honest sub-cases.

**Stream D — `jost_cpt_theorem` decomposed into 4 sub-axioms** (commit
`6f0b879b`, +656/-93 LOC in `CPTTheorem.lean` + 244-line plan doc).
The monolithic axiom is now a derived theorem chaining four named
sub-axioms, one per ingredient of Jost's proof:
- `wightman_forward_tube_analyticity_axiom` — W3 spectral condition →
  forward-tube T_n analyticity.
- `bargmann_hall_wightman_extension_axiom` — extended-tube T'_n
  containing Jost points (BHW theorem, Streater-Wightman §2-17).
- `jost_point_total_reflection_axiom` — total spacetime reflection
  in connected component of complex Lorentz group at Jost points.
- `wightman_reconstruction_antiunitary_axiom` — GNS-style
  reconstruction lifts Wightman-function CPT identity to antiunitary Θ.

Net axiom change for this stream: monolithic 1 → 4 sub-axioms (+3),
but each sub-axiom now has a specific named Mathlib referent for
targeted future work. Tier 2 structural retirement.

**Stream E — `TruncationEigenvalueUpperBoundHolds.placeholder`
RETIRED** (commit `bdbaf518`, +123/-40 LOC in `FiniteDimSpectral.lean`
+ MathLibDebt update). The session-244 form was structurally vacuous:
`opaque ... : Prop` + `axiom .placeholder` carried no mathematical
content. Replaced with:
- A concrete `def TruncationEigenvalueUpperBoundHolds` capturing the
  *trivial direction* of Courant-Fischer (sub-V Rayleigh quotients
  ≥ global iInf).
- A genuine proof of `truncation_eigenvalue_upper_bound` (5 lines via
  `ciInf_le` + `rayleighQuotient_bddBelow`), pure-kernel deps.
- An honest `_unconditional` companion targeting the *hard direction*
  (k-th eigenvalue = inf-sup over (k+1)-dim subspaces) with named-
  referent `sorry`.

The `axiom TruncationEigenvalueUpperBoundHolds.placeholder` is gone;
the `mathlibDebtItems` entry is removed.

## Integration metadata

Sequential cherry-pick from worktree branches into main. Build
verified after each pick:
- `683e6131` — Stream A → 8528/8528 clean.
- `427763da` — Stream B → 8528/8528 clean.
- `9c440e91` — Stream C → 8528/8528 clean.
- `6f0b879b` — Stream D → 8528/8528 clean.
- `bdbaf518` — Stream E → 8528/8528 clean.
- `554c7111` — MathLibDebt inventory update for C+D → 8528/8528 clean.

No conflicts — the 5 streams modified disjoint files (A:
NeuralGapDetection, B: NeuralVerification, C: NeuralApproximation +
plan doc, D: CPTTheorem + plan doc, E: FiniteDimSpectral + MathLibDebt).

## What worked

**Decompose first, dispatch atomically (s344 pattern, second instance).**
Five distinct surveyed targets dispatched as one parallel batch, each
worktree-isolated, each with its own per-target effort budget. Five
substantive returns inside ~30-35 min wall-clock parallel time. The
s344 lesson generalizes: dispatch atomic targets, not composite goals.

**Per-target prompt enrichment.** Each agent received: target name,
file:line, strategy hints, scope discipline (which other files to
avoid, since other streams were running in parallel), CLAUDE.md
contract pointers (especially Effort Protocol + Honest-Count framework
+ `bash scripts/lake-build.sh` mandate). Agents reported back with
named Mathlib referents for what they used and what was missing.

**Tier-aware reporting.** For the multi-session targets (C, D), the
prompt explicitly named the acceptable outcome tiers (1 = full
retirement, 2 = sub-axiom decomposition, 3 = structural plan, 4 =
named-referent post-mortem, 5 = negative finding). Both C and D
returned tier-2 results — partial retirements with honest framing —
which is the right outcome for those classes of work. Without the
tiering, a single-tier prompt risks either fake progress (if tier-1
is the only acceptable outcome) or under-investment (if tier-5 is
acceptable from the start).

**Worktree symlinking workaround.** All 5 worktrees had bare `.lake/packages`
directories (fresh-clone state). Agents A and E independently
discovered the same workaround: symlink `.lake/packages/*` from the
canonical repo to the worktree. This is a known parallel-session
pattern (cf. CLAUDE.md "Agents editing Lean MUST use isolation:'worktree'");
the workaround should be documented in `docs/PARALLEL-SESSIONS.md`
since two agents converged on it.

## What didn't (but landed honestly anyway)

**Stream C did not fully retire the UAT axiom.** The Stone-Weierstrass
side proved cleanly, but the polynomial→ReLU side requires Yarotsky-
style triangular-wave squaring + multiplication-via-squaring identity
+ affine-exact case (~1100 LOC plan). The honest move was to abstract
the residual into a smaller, mathematically weaker axiom
(`coordPolynomialFunction_uniform_relu_approximable`) that is
constructively retirable, and ship the partial retirement. The plan
doc names every step of the future retirement.

**Stream D did not retire any axiom.** A monolithic 1 → 4 sub-axioms
decomposition is +3 axioms net. The benefit is structural visibility
(four named ingredients with specific Mathlib referents) rather than
numerical reduction. This was the predicted tier-2 outcome — the
prompt explicitly named tier-1 retirement as "implausible" given the
5,000-15,000 LOC estimate. The decomposition makes the four
ingredients independently attackable in future sessions; the monolithic
axiom did not.

**Stream B did not migrate the two existing call sites.** The new
`spectralGapMatrix_continuous_split` is added alongside the original
`spectralGapMatrix_continuous`; downstream consumers still use the
old API. The migration would discharge `h_eig_n_minus_1` via s344's
`hermitian_smallest_eigenvalue_continuous` (and now Stream A's
`hermitian_largest_eigenvalue_continuous` for the n=2 special case
where n-2 = 0), reducing the live `hermitian_eigenvalues₀_continuous`
axiom dependency to the n-2 mid-index slice only. This is the obvious
follow-up commit; left out of scope to keep Stream B atomic.

## Proof patterns discovered or confirmed

**Pattern 1 (s344, confirmed).** "Decompose first, dispatch atomically."
Generalized further: when given N independent surveyed targets,
dispatch N parallel agents in one batch with per-target prompts, not
N sequential agents. Wall-clock parallelism is the dominant factor
once the per-agent context-load tax is paid.

**Pattern 2 (NEW).** "Tier the acceptable outcomes for hard targets."
For Clay-class or 5000-LOC-class targets, name 5 acceptable outcomes
in the prompt (full retirement / sub-axiom split / structural plan /
named post-mortem / negative finding). This calibrates effort upward
on tractable targets and downward on intractable ones — the agent
can pick the highest tier it can honestly achieve. Without tiering,
the agent either fakes tier-1 or under-invests at tier-5.

**Pattern 3 (NEW, from Stream C).** "Promote axiom to theorem by
abstracting a smaller residual." When an axiom encodes a textbook
result that decomposes into two ingredients (one provable, one not),
the honest move is to prove the provable ingredient as a theorem,
abstract the unprovable ingredient into a smaller residual axiom,
and compose them via triangle inequality / direct chain. The original
axiom is now a *theorem*; the residual axiom is mathematically weaker
than the original (hence "smaller"); the composition is genuine.
This is structurally distinct from sub-axiom decomposition (Stream D's
pattern) — here the original axiom retires; in Stream D's pattern,
the original axiom retires but the count grows.

**Pattern 4 (NEW, from Stream E).** "Vacuous opaque-as-Prop antipattern."
The form `opaque P : Prop` + `axiom P.placeholder` is *structurally*
vacuous: the opaque carries no spec, the axiom asserts an empty Prop,
and downstream theorems via `:= P.placeholder _` close vacuously. The
fix is to replace the opaque with a concrete `def P : Prop := ...`
that captures real mathematical content, then either prove or honestly
sorry the downstream theorem. CLAUDE.md should add this antipattern
to the Honest-Count framework section. (The s244 introduction of this
pattern as an "upgrade" from `True` was well-intentioned but produced
a different vacuous shape, not non-vacuous content. Genuine progress
requires real Lean-level statements, not Prop-level placeholders.)

## Difficulty calibration

- Stream A: predicted EASY (~120 LOC), actual 211 LOC — slight
  under-prediction. The iSup direction added ~10 LOC vs iInf because
  the `≤` bound (rather than `≥`) hosts the eigenvector-witness
  construction, requiring minor reorganization. Otherwise faithful
  mirror.
- Stream B: predicted TRIVIAL (~20 LOC), actual 50 LOC including
  docstring — on target for body (9 lines). Docstring was the bulk.
- Stream C: predicted multi-session (1500-3000 LOC), actual 312 LOC
  for the partial retirement + 150-line plan doc. The Stone-Weierstrass
  half landed faster than expected because Mathlib already had
  `exists_mem_subalgebra_near_continuous_of_isCompact_of_separatesPoints`
  as a packaged Berge-style theorem. The polynomial→ReLU half remains
  the budgeted ~1100 LOC.
- Stream D: predicted multi-session (5000-15000 LOC), actual 656 LOC
  for the structural decomposition + 244-line plan doc. No retirement
  attempted — the prompt named tier-1 as implausible. Tier 2 landing
  is the right outcome.
- Stream E: predicted needs-restatement-first, actual 123 LOC including
  the new def, the genuine proof, and the honest `_unconditional`
  companion. Restatement was the easy half; the proof of the trivial
  direction took 5 lines.

## Literature

- **Cybenko 1989** (`doi:10.1007/BF02551274`) — original UAT for
  sigmoidal activations.
- **Leshno-Lin-Pinkus-Schocken 1993** — extension to non-polynomial
  continuous activations including ReLU.
- **Yarotsky 2017** (`doi:10.1016/j.neunet.2017.07.002`) — explicit
  ReLU approximation rates for polynomials, the constructive
  triangular-wave squaring used in the planned retirement.
- **Telgarsky 2016** — depth-vs-width separation, ReLU squaring
  construction.
- **Jost 1957** (`Helv. Phys. Acta 30:409-416`) — original CPT
  theorem.
- **Streater & Wightman**, *PCT, Spin and Statistics, and All That*,
  §3-3 (forward tube), §3-4 (Wightman reconstruction), §4-2 (Jost
  points), Thm 2-17 (BHW), Thm 4-3/4-4 (CPT).
- **Bogolubov-Logunov-Oksak-Todorov**, *General Principles of QFT*,
  Ch. 10 (Jost CPT proof).
- **Reed & Simon** Vol. IV §XIII.1 (Courant-Fischer min-max for
  self-adjoint operators).
- **Horn-Johnson**, *Matrix Analysis* §4.2 (eigenvalue continuity),
  §4.3 (Weyl's inequality).

## In plain language
This session sent five independent workers into five separate rooms of the same house, each careful not to touch another's wall, then walked the whole place afterward to confirm nothing came loose (a clean rebuild). Two of them showed that as you slowly tune a stringed instrument, its highest and lowest resonant notes, and the gap between them, drift smoothly instead of jumping (the eigenvalues of a matrix vary continuously as its entries change). A third re-derived most of a sweeping 'these networks can imitate any shape' claim that had merely been assumed, leaving one clearly-labeled gap to fill later, while a fourth cracked one enormous physics theorem into four named sub-pieces so each can be attacked on its own. The last ripped out a hollow placeholder part that only looked like a result and bolted in a small but genuine one.
Analogy confidence: 66/100

## How this connects to the mass gap

Streams A + B continue session 344's neural-gap-detection pillar.
With both `eigenvalues₀ ⟨0⟩` (largest) and `eigenvalues₀ ⟨n-1⟩`
(smallest) now provably continuous, the `n = 2` special case of
`spectralGapMatrix_continuous` is fully unconditional (the gap there
is `eigenvalues₀ ⟨0⟩ - eigenvalues₀ ⟨1⟩ = largest - smallest`, both
provided by Streams A and s344 respectively). General `n ≥ 3`
still requires the mid-index Mathlib-debt axiom for the `k = n - 2`
slice; this remains genuinely Mathlib-blocked on Courant-Fischer
min-max with subspace constraints.

Stream C narrows the UAT Mathlib-debt surface to a polynomial→ReLU
approximation step, which is explicitly constructive (Yarotsky 2017)
and within PhysProof's reach over the next ~5-10 sessions per the
plan.

Stream D's decomposition makes the CPT axiom independently attackable
along its four ingredients. Forward-tube analyticity (ingredient A)
and BHW (ingredient B) are within reach of Mathlib's distribution
theory once `TemperedDistribution` (April 2025) gains multi-variable
holomorphy. Wightman reconstruction (ingredient D) is the hardest;
GNS for non-C* positive functionals on Schwartz tensor algebra is
not in Mathlib v4.30 and is not on its near-term roadmap.

Stream E retires a vacuous antipattern that was contributing nothing
to the proof of any capstone. Its real value is the antipattern
itself being identified — future opaque-as-Prop "upgrades" should
be flagged at PR time.

## What should happen next

1. **Migrate the two NeuralGapDetection.lean call sites** to use
   `spectralGapMatrix_continuous_split` from Stream B, discharging
   `h_eig_n_minus_1` via Stream A's `hermitian_largest_eigenvalue_continuous`
   (for the largest case in `n = 2`) and s344's smallest-eigenvalue
   continuity (for the n-1 case generally). This shrinks the live
   `hermitian_eigenvalues₀_continuous` dependency to the mid-index
   slice only. Estimated TRIVIAL ~30 LOC.
2. **Begin Phase 1 of the Stream C plan**: prove
   `relu_squaring_of_yarotsky` — the explicit triangular-wave
   construction approximating x² to error 2^(-2k)·M² on [-M,M].
   Estimated MEDIUM ~150-300 LOC.
3. **Begin Stream D ingredient C** (Jost-point reflection): the
   only ingredient with a finite-dimensional component (connected-
   component decomposition of SO(4, ℂ)). Estimated MEDIUM-HARD;
   may require local definitional work for the complexified Lorentz
   group.
4. **Add the s344+s345 sub-lemma family** (`continuous_uncurry_unnormalized_rayleigh`,
   `continuous_iInf_sphere_of_jointly_continuous`,
   `continuous_iSup_sphere_of_jointly_continuous`,
   `iInf_sphere_eq_iInf_nonzero_rayleigh`,
   `iSup_sphere_eq_iSup_nonzero_rayleigh`) to a Mathlib PR. They are
   general results not specific to PhysProof.
5. **Document the vacuous opaque-as-Prop antipattern in CLAUDE.md**
   under the Honest-Count framework section. Add a detector script
   `scripts/detect-opaque-prop.py` that flags `opaque P : Prop` +
   `axiom P.placeholder : P` patterns at session boundaries.

### Predictions for next session

- Migration of NeuralGapDetection call sites to consume Stream B's
  split form: TRIVIAL — ~30 LOC.
- `relu_squaring_of_yarotsky`: MEDIUM — ~200 LOC (explicit construction
  + uniform error bound).
- Adding opaque-Prop detector: TRIVIAL — ~80 LOC of Python.

## Open questions

1. **Is `Continuous.matrix_mulVec` actually in Mathlib at the form
   used here?** Streams A and s344 both rely on it; if Mathlib renames
   or deprecates it, the proof should be ready with the explicit
   `continuous_matrix` + `continuous_pi` decomposition.
2. **Does Mathlib have a packaged `iSup_rayleigh_eq_iSup_rayleigh_sphere`
   or only the iInf direction?** Stream A confirmed the iSup direction
   exists; would be useful to add a cross-reference to the s344 lemma
   list.
3. **What's the right shape for the four Stream D sub-axioms in
   `mathlibDebtItems`?** The naming convention here uses
   `_axiom` suffix to mark ingredient-axioms. Consistent with other
   sub-axiom decompositions? (`borchers_wightman_hk_*` does NOT use
   the suffix; `creationComponent_bounded_axiom` does. Worth a naming
   audit at session boundary.)

---

## Sorry status changes
Scanner: 4 open, 4 sorry tokens, 773 done, 1 vacuous.
- +1 open: `truncation_eigenvalue_upper_bound_unconditional` (Stream E
  honest companion, hard direction of Courant-Fischer min-max).

## Axiom count change
124 → 126 axioms (+2 net):
- Stream C: -1 (`multivariate_UAT_relu_mlp_certified` retired) +1
  (`coordPolynomialFunction_uniform_relu_approximable` introduced) = 0.
- Stream D: -1 (`jost_cpt_theorem` retired) +4 (sub-axioms) = +3.
- Stream E: -1 (`TruncationEigenvalueUpperBoundHolds.placeholder`
  retired) = -1.

L2 Mathlib Debt: 33 → 35 (+2). Trust-weighted average: 1.89 → 1.91
(slight regression, expected from the +3 ingredient axioms in Stream D).

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean` (+211, Stream A)
- `PhysProof/Targets/NeuralVerification.lean` (+50, Stream B)
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean` (+497/-49, Stream C)
- `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` (+656/-93, Stream D)
- `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean` (+123/-40, Stream E)
- `PhysProof/Axioms/MathLibDebt.lean` (Stream E remove + integration update)
- `.planning/multivariate_uat_retirement_plan.md` (+150, Stream C)
- `.planning/jost_cpt_retirement_plan.md` (+244, Stream D)

Total: 6 .lean files modified, 2 plan docs created.

## Activity log highlights
- [15:47] Session 345 ready (LAND regime; 0 attackable, 3 permanent paper-§8).
- [15:47] strategy **5-stream-parallel-dispatch**: Mischa override of LAND.
- [16:12-16:28] All 5 streams returned with substantive landings.
- [16:35] Sequential cherry-pick + build verification: 6/6 atomic merges all 8528/8528 clean.
- [16:35] MathLibDebt inventory update for Streams C+D landed.
- [16:35] make honesty: 689 genuine (+1), 64 axiom-discharged (-1), 1 vacuous, 3 stuck. All 5 detectors pass.
- [16:35] make stratification: 124 → 126 axioms (+2 net), L2 33 → 35.
- [16:35] milestone **5-stream-parallel-dispatch**: All 5 agents returned with substantive work.
- [16:35] proved **hermitian_largest_eigenvalue_continuous**, **spectralGapMatrix_continuous_split**, **multivariate_UAT_relu_mlp_certified**, **jost_cpt_theorem**, **truncation_eigenvalue_upper_bound** (5 separate proved events).
