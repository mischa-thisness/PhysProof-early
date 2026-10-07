# SKEPTIC 1 — attempt to refute the verdict on latticeGapSurvivesContinuumLimit_unconditional

Verdict under test: PROVABLE_AS_STATED_DEGENERATE; live Prop ↔ ∃ x : ℝ, 0 < x (↔ True).
Method: re-read statement/defs myself; copy P0–P4 into skeptic1/ and recompile with probe.sh; write an
independent probe S1 that does NOT use `type_of%` (hand-written statement, checked against the live constant
by `rfl`/ascription, universe params and binder list printed by meta), plus extra controls.

## Reading (no compile)
- Live decl (LatticeLimit.lean:198): `(_G : Type*) [Group _G] [TopologicalSpace _G] [CompactSpace _G] :
  ∃ gapBound, 0 < gapBound ∧ ∃ latticeGap : ℝ → ℝ, (∀ a, 0 < a → gapBound ≤ latticeGap a) ∧ (∀ a, 0 < a → 0 < latticeGap a)`.
  Source unchanged since e0b1cfd0 (2026-08-19); olean 2026-10-06 17:40 is newer than source; the only
  source-newer-than-olean file in the tree is Analysis/UnboundedOperator/BorelGradeCalculus.lean (not in these imports).
- grep: every non-META mention of the name outside LatticeLimit.lean is in a docstring/comment
  (PlaquetteExpectation:14, WilsonGibbsMeasure:14, ContinuumLimit:369/408, TransferMatrix:1157, the s855 audit).
- `.sorry-db`: open, tags [honest-unconditional, statement-bug], 28 attempts. `lattice_massGap_uniform`: status done,
  proof_kind **genuine**, while its own docstring says "honest-count bucket remains conditional-form" and the body is
  ⟨Δ₀, hΔ₀, hbound⟩; `.conditional-form-report.json` has 0 mentions of it. Side finding confirmed by reading.
- Minor imprecision in verdict: "`.refused-escapes.json` entry (line 225)" — 225 is the entry's `source_comment_line`;
  the entry is at json line ~11.

## Recompiles in skeptic1/ (probe.sh, outputs in skeptic1/*.out)
- P1_live_statement: exit 0. live_provable, audit_transcription_is_live, live_conclusion_iff, live_iff_exists_pos,
  live_iff_true: kernel trio. Live decl: [propext, sorryAx, Classical.choice, Quot.sound]. Meta constant list identical
  to the verdict's. Referent axiom lines identical to the verdict's (transferMatrix_spectral_square_root_exists still an axiom).
  Nit (no effect): P1's `live_conclusion_iff` docstring says it is "checked against the live theorem's type by
  application"; it is not — it is a re-export of the audit iff and never mentions the live constant. The tie to the
  live type is carried by `live_iff_exists_pos` (type_of%), which is sufficient.
- P2_restatement_ladder: exit 0, all 11 kernel trio; `wilsonGibbs : {N} {E} [Fintype E] → Finset (Fin 4 → E × Bool) → ℝ → Measure`
  (no spacing argument) confirmed; 2-D scan output identical.
- P3_targets_pair_near_continuum: exit 0, kernel trio.
- P4_gap_fixed_coupling_trap: exit 0, kernel trio.
- P0 (copy of META/s919-scope/axiom-sweep/qft-axioms/OSInputDecorative.lean): exit 0, 4 theorems kernel trio.

## Independent probe S1_independent_identity.lean (exit 0, all claimed theorems kernel trio)
- `Hand` = the statement written out by hand (no type_of%). `hand_provable : Hand.{u}` with a NON-constant gap
  function `1 + a^2` — degeneracy does not hinge on the single refused constant witness.
- `live_closed : type_of% @…unconditional.{u} := hand_provable.{u}` (kernel defeq between hand and live types) and
  `live_closed_written` (expected type spelled out with `_G`); meta: live levelParams [u_1]; after renaming u_1 ↦ u,
  `liveTy == written.type` = true (alpha-equivalent), `Meta.isDefEq` = true; `Expr.equal` = false only because
  binder names/annotations differ (`inst` vs anonymous). So the verdict's `type_of%` route is not hiding a
  universe or instance mismatch.
- `hand_iff_exists_pos : Hand.{u} ↔ ∃ x : ℝ, 0 < x`, forward direction instantiated at
  ULift (Multiplicative (ZMod 2)) with the discrete topology (a non-trivial group; non-triviality example compiled),
  not only PUnit. `live_iff_true'` kernel trio.
- Consumer scan (every constant in S1's import closure whose type or value mentions the live decl): [] .
  Library grep: all other mentions are docstrings/comments. Verdict's "nothing in Lean uses the theorem": CONFIRMED.

## Probe S2_2D_pair_is_exp_family.lean (exit 0, all 4 kernel trio): is "(1,2) = s573 witness" an artefact of the instance?
- No. `pair_is_exp_family`: at EVERY (g,N), (transferEv0 g, transferEv1 g N) = (fun _ => 1, fun a => exp(-((g²N/2)·a))),
  a member of the hand-chosen exponential family that s573 used to game the existential.
- `exp_family_pinned`: PinnedGap holds for EVERY positive-rate family member; control `exp_family_zero_fails`
  (rate 0 fails, so the lemma has content in m).
- `definedPair_from_family`: the s855 audit's `definedPair_can_hold` re-derived from the generic family lemma, no 2-D
  physics used. Library grep: transferEigenvalue2D/transferEv0/transferEv1 occur only in TransferMatrix.lean, the s855
  audit and LatticeLimit.lean; YangMills2D.lean's "transfer matrix eigenvalues" are also closed-form defs. No
  operator link found anywhere (grep, so the verdict's UNCHECKED #5 is now grep-backed, still not kernel-backed).
  => the verdict's P2(A) "DEGENERATE positive rung-3 arm" is SUPPORTED, and holds more generally than the verdict claims.

## Points where the verdict says more than its probes show (none touch the core verdict)
1. "WRONG: docstring + TransferMatrix.lean say 4-D needs transferMatrix_spectral_square_root_exists." Compiled evidence
   (P1) shows only that the Targets pair is DEFINED axiom-free (sSup of a real eigenvalue set of a genuine L² integral
   operator, `transferMatrix` at MassGapFromLattice.lean:816). Whether those sSup values are the actual top two eigenvalues
   (not the junk 0) is UNCHECKED (the verdict's own #4), and that identification is the spectral-theory content the axiom
   or Mercer stands for. So "imprecise" is the supported label: DEFINING the pair does not need the axiom; IDENTIFYING it
   plausibly does. The LatticeLimit docstring sentence is about closing the open 4-D case, not about defining the pair.
2. "`.refused-escapes.json` entry (line 225)": 225 is the entry's `source_comment_line`; the entry sits at json line ~11.
3. P1's `live_conclusion_iff` docstring overstates what it checks (see above). No effect: `live_iff_exists_pos` carries the tie.

## Registration side claims re-checked by reading
- `lattice_massGap_uniform`: .sorry-db status done, proof_kind genuine, tags []; absent from every exclusion list in
  .proof-kind-summary.json and from .conditional-form-report.json; its own docstring says the bucket "remains conditional-form";
  premise unsatisfiable by the in-tree `lattice_massGap_uniform_hbound_unsatisfiable` (kernel trio, P1). CONFIRMED mis-bucketed.
- Twin `yang_mills_continuum_limit_unconditional` sits in .proof-kind-summary.json `inhabitation_only_detail`. CONFIRMED.
- Source s856 NOTE "none exists" still present; .refused-escapes.json s904 note says a defined axiom-clean 4-D pair exists. CONFIRMED stale.
- STRATEGY.md M3 paragraph, WilsonGibbsMeasure.lean:14, PlaquetteExpectation.lean:14 wording: CONFIRMED as quoted.

## SKEPTIC 1 conclusion
NOT REFUTED. The core verdict (PROVABLE_AS_STATED_DEGENERATE; live Prop ↔ ∃ x : ℝ, 0 < x ↔ True, binder included) is
reproduced by recompiling P1 and, independently, by S1 without relying on type_of% alone (hand-written statement;
kernel defeq; alpha-equivalent Expr after level renaming; non-constant witness; forward direction at a non-trivial
group). P0, P2, P3 and P4 recompile at HEAD with the axiom lists the verdict reports. The non-vacuity arms (P2 C/D,
P4 example, S2 control) are present. Only the three wording points above need softening. No tracked file was edited.
