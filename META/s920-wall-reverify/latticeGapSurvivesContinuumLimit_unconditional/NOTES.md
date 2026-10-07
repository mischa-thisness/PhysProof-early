# s920 wall re-verify: latticeGapSurvivesContinuumLimit_unconditional

Live decl: PhysProof/Physics/QFT/Constructive/LatticeLimit.lean:198 (namespace PhysProof).
Statement (read 2026-10-06): (_G : Type*) [Group _G] [TopologicalSpace _G] [CompactSpace _G] :
  ∃ gapBound : ℝ, 0 < gapBound ∧ ∃ latticeGap : ℝ → ℝ,
    (∀ a, 0 < a → gapBound ≤ latticeGap a) ∧ (∀ a, 0 < a → 0 < latticeGap a)
.sorry-db: status open, tags [honest-unconditional, statement-bug], 28 attempts, last s904 (R4 re-derive).
No Lean consumer (grep: only LatticeLimit.lean, the s855 audit module, docstrings).

## Finding 0 (reading, not yet compiled)
- The type mentions only ℝ, its order, and the phantom group binder. No OSTheory, no transfer matrix,
  no Wilson action. Expected: provable by constant witness (degenerate), exact form ↔ ∃ x : ℝ, 0 < x.
- s855 audit already proves `TargetConclusion ↔ ∃ x, 0 < x` (PhysProof.Constructive namespace), but
  for a *transcription* with the binder dropped; need to tie it to the live type (statement identity).
- In-file s856 NOTE says "rung 3 requires a DEFINED 4-D eigenvalue pair and none exists" — stale per
  s904 (.sorry-db last_attempt_notes + .refused-escapes.json both corrected; source NOTE not).
- STRATEGY.md:57-61 and road-003's `consumer` field say M1–M3 supply "exactly the defined objects"
  the honest restatement is blocked on. M1's wilsonGibbs takes (N, E, P, β) — no lattice spacing.
  To test: does a restatement over an M3-type lattice-units rate m(β) have content without a defined β(a)?

## Finding 1 (P1_live_statement.lean, exit 0) — PROVABLE AS STATED, DEGENERATE
- `live_provable : type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u}` by the
  refused constant witness ⟨1, one_pos, fun _ => 1, …⟩. Axioms: [propext, Classical.choice, Quot.sound].
- EXACT: `live_iff_exists_pos : (type_of% @…unconditional.{u}) ↔ ∃ x : ℝ, 0 < x` (binder included; forward
  instantiates G := PUnit), and `live_iff_true`. Both kernel trio.
- `audit_transcription_is_live`: the s855 audit's `TargetConclusion` is rfl-equal to the live conclusion,
  so the s855 iff is about the live statement (no transcription drift since s855).
- Meta: constants in the live TYPE = {Group, TopologicalSpace, CompactSpace, Exists, Real, And, LT.lt,
  Real.instLT, OfNat.ofNat, Zero.toOfNat0, Real.instZero, LE.le, Real.instLE}. No OSTheory / transfer /
  Wilson / Schwinger constant. => the s919 `S₂ ≡ 0` finding for gapped OSTheory CANNOT bear on the live
  statement (and the decl has no Lean consumer, so it cannot bear on it from below either).
- Referents: live decl closure [propext, sorryAx, Classical.choice, Quot.sound]; Targets
  transferMatrix_largest/secondEigenvalue, latticeMassGap, lattice_massGap_uniform_hbound_unsatisfiable,
  latticeGapSurvives_2D_SUN_export all kernel trio; transferMatrix_spectral_square_root_exists still an axiom.
- So the s856 in-file NOTE sentence "rung 3 requires a DEFINED 4-D eigenvalue pair and none exists" remains
  stale in SOURCE (s904 fixed only .sorry-db + .refused-escapes.json): a defined, kernel-trio pair exists.

## Finding 2 (P0 recompile of META/s919-scope/axiom-sweep/qft-axioms/OSInputDecorative.lean at HEAD, exit 0)
- s919's `os_hasMassGap_schwinger_two_eq_zero` (gapped OSTheory ⇒ S₂ ≡ 0) still compiles at today's HEAD,
  kernel trio. Combined with Finding 1's meta check: it does NOT touch the live statement (no OS constant in
  its type, no consumer). It DOES constrain restatements: any restatement routed through
  `OSTheory.hasMassGap` (the docstring's "the limiting Wightman theory has a mass gap") would force the
  continuum two-point function to vanish — degenerate. So the honest restatement must stay lattice-side
  (or wait for an OSTheory repair). [argued from the compiled s919 lemma; the restatement itself not built]

## Finding 3 (P2_restatement_ladder.lean, exit 0, all 11 theorems kernel trio)
(A) The 2-D "defined pair" used as the s855 ladder's POSITIVE rung-3 arm is a closed-form formula, not an
    operator's spectrum: `transferEv1 g N a = exp(-(g²)·N·a/2)` is rfl; `massGap_2D_SUN := g²N/2` is a def.
    At the very instance `statement_ladder_summary` uses, (g,N) = (1,2):
    `ratio_2D_eq_s573 : transferEv1 1 2 a / transferEv0 1 a = exp(-(2a)) / exp(-a)` for EVERY a, hence
    `gap_2D_eq_s573 : LatticeMassGap (transferEv0 1 a) (transferEv1 1 2 a) a = LatticeMassGap (exp(-a)) (exp(-(2a))) a`.
    i.e. the "defined pair holds" arm is the s573 rung-2 gaming witness under a def name. Meta scan of the env:
    the only decls whose type mentions transferEigenvalue2D/transferEv0/transferEv1 are positivity/order/
    gap-formula lemmas + the audit + this probe — no eigen-relation to any operator. So "rung 3 = the pair is
    DEFINED" is not the content criterion; the criterion is "the pair is PROVED to be the spectrum of the
    gauge theory's operator" (the Targets pair has that shape, via sSup over a real eigenvalue set).
(B) Coupling fixed (what M1's `wilsonGibbs P β` gives: (N,E,P,β), no spacing — #check confirms):
    `fixed_all_spacings_false (C) : ¬ ∃ c>0, ∀ a>0, c ≤ C/a` (every value C — generalises s904 probe 6 from
    the Targets latticeMassGap to ANY spacing-free lattice-units rate, so it applies to M3's rate too);
    `fixed_bounded_spacings_iff : (∃ c>0, ∀ a∈(0,a₀], c ≤ C/a) ↔ 0 < C` — the near-continuum form collapses to
    positivity of ONE lattice number at ONE β (finite-lattice gap), no continuum content.
(C) Coupling existential: `existential_coupling_iff (m) : (∃ β:ℝ→ℝ, ∃ c>0, ∀ a>0, c ≤ m(β a)/a) ↔ ¬BddAbove (range m)`.
    Non-vacuity both arms: gamed by `m = -log` (strong-coupling shape, unbounded as β→0⁺:
    `existential_coupling_gamed`), fails for bounded m (`existential_coupling_bounded_fails`). Note the gaming β
    drives β(a) toward STRONG coupling, the opposite of asymptotic freedom.
(D) Coupling map AND rate both defined: `HonestShape m β a₀ := ∃ c>0, ∀ a∈(0,a₀), c ≤ m(β a)/a` separates inputs:
    `honest_shape_holds` (m = exp(-·), β = log(1/·): m(β a)/a ≡ 1) and `honest_shape_fails`
    (m = exp(-2·), same β: m(β a)/a = a). With both defined the statement is exactly the asymptotic-scaling
    claim m(β(a)) ≥ c·a — that is the open mathematics.
=> M1–M3 supply m (lattice units) but NOT β(a). STRATEGY.md:57-61 / road-003 `consumer` / WilsonGibbsMeasure.lean:14
   ("quantify over exactly these defined objects") overclaim: with M1–M3 alone every wiring of the spacing is
   false (B), degenerate (B'), or gameable (C). The β(a) map (renormalisation condition / RG, charter Layer 14)
   is a further named prerequisite — which is what the s904 .sorry-db note already says.

## Finding 4 (P3_targets_pair_near_continuum.lean, exit 0, kernel trio)
- `targets_near_continuum_iff`: over the EXISTING defined 4-D pair (Targets `latticeMassGap`), the
  near-continuum patch `∃ c>0, ∀ a∈(0,a₀], c ≤ latticeMassGap β a …` ↔ `0 < -log(λ₁/λ₀)` at the one fixed β.
  The spacing binder is inert; it is a finite-lattice gap-at-one-coupling statement (whose truth also
  depends on whether the sSup values are junk — needs the spectral identification). So neither the
  all-spacings form (s904: false) nor the near-continuum form (here: one-number positivity) over the
  existing pair is the intended theorem.

## Finding 5 (P4_gap_fixed_coupling_trap.lean, exit 0, kernel trio)
- `gap_renormalised_trap`: if β(a) is DEFINED by "lattice gap at β(a) = M·a", the honest shape holds by
  construction for any M > 0 (non-vacuity witness included). The β(a) prescription in any restatement must be
  independent of the gap (perturbative 2-loop scaling, or a different observable e.g. string tension).

## UNCHECKED (argued only)
- Finite volume: at fixed lattice size L the physical box L·a → 0 as a → 0, so a fixed-L restatement of the
  honest shape could hold through finite-size effects (gap ~ 1/(L·a)) rather than a mass gap. The honest
  statement needs the thermodynamic limit (or uniformity in L) before a → 0. Not kernel-checked.
- That M2/M3, when built, will produce an unbounded-at-strong-coupling rate (so Finding 3(C)'s gaming applies
  to them concretely) — physically standard (m(β) ≈ -log(β/2N²)·… at small β), not checked.

## Side finding (registration, adjacent decl)
- `lattice_massGap_uniform` (Targets/MassGapFromLattice.lean:1520) is registered `.sorry-db` status done,
  proof_kind **genuine**, while its hypothesis `hbound` is kernel-unsatisfiable at every parameter
  (in-tree `lattice_massGap_uniform_hbound_unsatisfiable`, kernel trio — P1) and its body is ⟨Δ₀, hΔ₀, hbound⟩
  (conditional form). It belongs in the vacuous / specified bucket, not genuine. (s904 flagged it; registry
  not updated.)
- Twin-class inconsistency: `yang_mills_continuum_limit_unconditional` (ContinuumLimit.lean, same rung-1
  class, `continuumMassGap_iff_pos`) is CLOSED by the constant witness and counted `inhabitation_only`;
  this wall's identical-class statement is held OPEN by refusal. Same defect class, two treatments.

## Verdict + registration audit
VERDICT: PROVABLE_AS_STATED_DEGENERATE. Live statement ↔ ∃ x : ℝ, 0 < x (↔ True), kernel-checked with the
binder included. The only proof is the refused constant witness; landing it would add a degenerate proof
(its rung-1 twin yang_mills_continuum_limit_unconditional sits in `inhabitation_only` for exactly this).
Registration accuracy:
- ACCURATE: `statement-bug` tag; .refused-escapes.json entry (constant-lambda, reverified s904, line 225);
  STRATEGY.md "kernel-registered statement bug" (the s855 audit iff is rfl-tied to the live type — P1).
- INACCURATE / STALE:
  (a) treated as an open FATIGUED proof wall — there is no proof to find; it is a statement finding;
  (b) source NOTE (s856) "rung 3 requires a DEFINED 4-D eigenvalue pair and none exists" — stale since s904;
  (c) docstring "the weakest honest form" — it is ↔ True;
  (d) docstring/TransferMatrix.lean: 4-D "needs transferMatrix_spectral_square_root_exists" — the defined Targets
      pair is axiom-free; what is missing is β(a), spectral identification, infinite volume;
  (e) STRATEGY.md:57-61, road-003 `consumer`, WilsonGibbsMeasure.lean:14, PlaquetteExpectation.lean:14 — "M1–M3
      supply exactly the defined objects": they supply the lattice-units rate m(β) but not the β(a) map; without
      it every wiring is false/degenerate/gameable (P2 B/B'/C, P3);
  (f) s855 audit `definedPair_can_hold` / statement_ladder_summary and the 2-D export docstring ("s573 gaming
      unavailable"): the 2-D pair is a closed-form def, and at (1,2) its ratio IS the s573 witness (P2 A).
- s919 S₂ ≡ 0: no effect on the live statement (P1 meta + no consumer); rules out routing a restatement through
  OSTheory.hasMassGap (P0 recompiled).
