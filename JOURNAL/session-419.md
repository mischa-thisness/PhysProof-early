# Session 419 — 2026-05-07

## Goal

Iter-23 of the SignedRiesz construction: close the **existence** side
of the headline `signed_riesz_representation` theorem and the
Cybenko-friendly corollary `signed_riesz_nonzero_measure`. Heartbeat
154 carried iters 7–22 of the SignedRiesz arc; the cone, the
posPart/negPart decomposition, the extension to `C(K, ℝ)`, and the
integral pairings are in. What remains is the final assembly into the
headline ∃! plus its non-zero-measure corollary.

## What we landed

Two new sorry-free theorems, one private helper, ~70 LOC total in
`PhysProof/Analysis/Measure/SignedRiesz.lean`. Three Mathlib imports
added.

1. **`integral_sub_measure_swap` (private helper, ~15 LOC)**:
   For finite measures `μ, ν` and integrable `f`,
   `∫ f d(μ - ν) - ∫ f d(ν - μ) = ∫ f dμ - ∫ f dν`.
   Proof — the measure identity `(μ - ν) + ν = μ + (ν - μ)`
   holds via `Measure.toSignedMeasure_eq_toSignedMeasure_iff` +
   `Measure.sub_toSignedMeasure_eq_toSignedMeasure_sub` + the
   `sub_eq_sub_iff_add_eq_add` rearrangement on signed measures;
   then `MeasureTheory.integral_add_measure` gives the integral
   identity by linearity, and `linarith` closes.

2. **`signed_riesz_representation_exists` (existence theorem, ~25 LOC)**:
   For `φ : C(K, ℝ) →L[ℝ] ℝ` and any `f : C(K, ℝ)`,
   `φ f = ∫ f d((signedRieszMeasure φ).toJordanDecomposition.posPart) - ∫ f d(... .negPart)`.
   Proof — decompose `φ f = bddPosPartExtCLM φ f - bddNegPartExtCLM φ f`
   via `phi_eq_bddPosPartExtCLM_sub_bddNegPartExtCLM` (s416 iter-19);
   convert each to integrals via `signedRieszPosMeasure_integral` and
   `signedRieszNegMeasure_integral` (s418 iter-22); identify the
   canonical Jordan parts as `(μ⁺ - μ⁻, μ⁻ - μ⁺)` (Mathlib's
   `Measure.toJordanDecomposition_toSignedMeasure_sub` +
   `jordanDecompositionOfToSignedMeasureSub_posPart`); close via the
   `integral_sub_measure_swap` helper.

3. **`signed_riesz_nonzero_measure` (proved sorry-free, ~7 LOC)**:
   The Cybenko-friendly corollary stated in the file as a "scaffolding
   stub, body is `simp` once representation lands." Closed by
   instantiating `μ = signedRieszMeasure φ`, using
   `signed_riesz_representation_exists` for the integral identity,
   and proving `μ ≠ 0` by contradiction (`μ = 0` forces every
   integral to zero, hence `φ f = 0` for all `f`, hence `φ = 0`,
   contradicting `hφ`). The collapse uses `simp` with
   `MeasureTheory.SignedMeasure.toJordanDecomposition_zero` (the
   non-`@[simp]` lemma needs to be supplied explicitly).

## What we did NOT prove

- **Uniqueness for `signed_riesz_representation`** — the
  remaining `∃!` sorry. Tried: routing through Mathlib's
  `Measure.ext_of_integral_eq_on_compactlySupported`. Errored:
  the lemma requires `Measure.Regular` on both measures, but for
  arbitrary `μ' : SignedMeasure K` the Jordan parts
  `μ'.toJordanDecomposition.posPart` are not auto-Regular under
  the file's `[CompactSpace K] [T2Space K] [BorelSpace K]`
  hypotheses. Mathlib does not have an instance
  `Regular (μ : Measure α) [IsFiniteMeasure μ] [CompactSpace α]
  [T2Space α] [BorelSpace α]`, and the standard signed Riesz theorem
  in fact restricts uniqueness to **regular** signed measures.
  Documented this honestly in the theorem's docstring + sorry
  comment. The headline `∃!` statement is preserved (no statement
  weakening, per CLAUDE.md "earn sorry-free status by proving the
  original claim, never by softening").

  Three named paths forward (recorded in the POSTMORTEM):
  1. Restrict to `RegularSignedMeasure` — a concept Mathlib does
     not yet have; would need ~150 LOC scaffolding to introduce.
  2. Strengthen `K` hypotheses to `[MetrizableSpace K]` or
     `[SecondCountableTopology K]`, then use Mathlib's auto-Regular
     instance for finite Borel measures on Polish-like spaces
     (~60 LOC). This is the cleanest path.
  3. Leave the headline `∃!` open and treat
     `signed_riesz_representation_exists` as the operational
     theorem (current state). The Cybenko retirement only needs
     existence (per the file's docstring), so this is honest
     practical state.

## Calibration

Predicted: existence + nonzero corollary in ~50–100 LOC. Actual:
~50 LOC for existence (inflated slightly by needing three new
imports and a helper lemma) + 7 LOC for nonzero. Right ballpark.

The biggest *cognitive* win was reading Mathlib's `JordanSub.lean`
carefully and finding `toJordanDecomposition_toSignedMeasure_sub`
— the file is from 2025 and packages exactly the bridge we needed.
Without it, the Jordan decomposition of `μ⁺.toSignedMeasure -
μ⁻.toSignedMeasure` would have required an explicit Hahn-set
construction (~150 LOC instead of two `rw`s). The iter-22 read of
`RealRMK.integral_rieszMeasure` and the iter-23 read of
`JordanSub.lean` together are why the SignedRiesz arc closed in
the loop rather than in a multi-day push.

The biggest *surprise* was the regularity obstacle on uniqueness.
The standard textbook signed Riesz theorem (Folland §7.3, Rudin §6)
is silent about regularity in the statement — the implicit
assumption is that `K` is a "nice" topological space (locally
compact Hausdorff, often metrizable or σ-compact) where finite
Borel measures are automatically regular. Mathlib's typeclass
machinery makes this implicit assumption visible: arbitrary compact
T2 + Borel does not give Regular automatically, and the textbook
∃! claim quietly relies on the regularity.

## Audit

- `lake build`: clean (8533 jobs, full project).
- 0 errors. 1 expected `sorry` warning at the documented uniqueness
  sorry. Pre-existing unused-section-vars linter warnings unchanged.
- Net done count: 783 → 785 (+2 genuine: existence + nonzero
  corollary; the helper is private and not tracked).
- Open count: 5 → 4 (1 attackable + 3 permanent paper-§8 admissions).
- Build time: ~2.6s incremental on SignedRiesz.lean.

## Literature

- **Mathlib references used (one new file):**
  - `Mathlib.MeasureTheory.VectorMeasure.Decomposition.JordanSub:117`
    `toJordanDecomposition_toSignedMeasure_sub`. The bridge:
    `(μ.toSignedMeasure - ν.toSignedMeasure).toJordanDecomposition =
    jordanDecompositionOfToSignedMeasureSub μ ν`. The latter has
    `posPart = μ - ν` and `negPart = ν - μ` by `rfl`.
  - `Mathlib.MeasureTheory.VectorMeasure.Decomposition.JordanSub:68`
    `sub_toSignedMeasure_eq_toSignedMeasure_sub`. The signed-measure
    identity `μ.toSignedMeasure - ν.toSignedMeasure =
    (μ - ν).toSignedMeasure - (ν - μ).toSignedMeasure`, the basis for
    the measure identity `(μ - ν) + ν = μ + (ν - μ)`.
  - `Mathlib.MeasureTheory.Integral.BoundedContinuousFunction:93`
    `BoundedContinuousFunction.integrable`. For finite `μ` and
    `f : X →ᵇ E`, `Integrable f μ`. Composed with
    `BoundedContinuousFunction.mkOfCompact f` for `f : C(K, ℝ)` on
    compact `K`.
  - `Mathlib.MeasureTheory.Measure.Sub:48` `Measure.sub_le`. Used
    for `Integrable.mono_measure` to lift integrability to
    difference measures.
  - `Mathlib.MeasureTheory.VectorMeasure.Decomposition.Jordan:416`
    `SignedMeasure.toJordanDecomposition_zero`. Key for the
    `nonzero_measure` zero-collapse simp call (not `@[simp]` so
    must be supplied explicitly).

- **Folland, *Real Analysis*, 2nd ed., §7.3.** Step 1 of the proof
  (positive-part construction) and step 4 (combination into a
  signed measure) discharged. Step 5 (uniqueness via separation)
  is the obstacle — Folland's "every signed Borel measure" is
  implicitly "every regular signed Borel measure" given the
  textbook's locally compact Hausdorff + metrizable framing.

## Open questions

- **Should we strengthen `K` to `[MetrizableSpace K]` so uniqueness
  becomes provable via Mathlib's automatic Regular instances?**
  This would close the headline `∃!` cleanly. The cost is requiring
  `K` metrizable downstream — but every concrete physics `K` we
  care about (compact subsets of ℝⁿ, manifolds, etc.) is
  metrizable, so this is barely a restriction. For Cybenko on
  ℝⁿ-domains, fine. For exotic compact T2 non-metric topologies,
  not — but those aren't in scope. **Recommendation: add the
  hypothesis next iteration; revisit the unique sorry then.**

- **Is there an honest way to extract a "Regular" signed measure
  out of `signedRieszMeasure φ` without modifying `K`?**
  `RealRMK.rieszMeasure` outputs Regular measures by construction.
  But `signedRieszPosMeasure φ - signedRieszNegMeasure φ` (Mathlib's
  Measure.sub) might not preserve regularity. Worth checking.

- **Does the project want the `∃!` form at all?**
  No downstream consumer needs uniqueness — the Cybenko retirement
  uses only existence. The headline `∃!` is a cosmetic alignment
  with the textbook statement, not a load-bearing piece of the
  retirement plan. We could keep the operational theorem as
  `signed_riesz_representation_exists` (existence-only, sorry-free)
  and leave `∃!` as a documented open goal. This is the current state.

## Audience

Linear functionals on continuous-function spaces are the bridge
from analysis (where `φ : C(K, ℝ) →L[ℝ] ℝ` is a "test against
some unknown distribution") to measure theory (where the test
result is the integral against a signed measure). For the
Cybenko universal approximation theorem, this matters because:
if a non-zero functional vanishes on the closure of ReLU
activations applied to all weight/bias choices, signed Riesz
turns the functional into a signed measure, and the
discriminatory property of ReLU rules the measure out. So the
representation theorem is the link from Hahn–Banach (which
produces the functional) to ReLU's discriminatory power (which
demolishes the corresponding measure). Iter-23 closed the
existence half of that link.

## Reference

- File: `PhysProof/Analysis/Measure/SignedRiesz.lean`
  (1132 → 1217 lines, +85).
- Test the existence side: `lake build PhysProof.Analysis.Measure.SignedRiesz`
  produces 1 expected sorry warning (uniqueness, line 1174).
- Cumulative SignedRiesz arc: iter-7 (s408) through iter-23 (s419),
  ~17 sessions, ~1100 LOC. Cone construction (iters 7–10) → posPart
  /negPart decomposition (iters 11–14) → extension to `C(K, ℝ)`
  via `bddPosPartExt` and the CLM/PLM packagings (iters 15–18) →
  φ = φ⁺ - φ⁻ functional decomposition (iter 19) → C_c bridge
  (iter 20) → measures via RealRMK (iter 21) → integral pairing
  (iter 22) → headline existence (iter 23, this session).
- Follow-up: see Open questions for paths to close the uniqueness
  sorry. Recommended next iteration: add `[MetrizableSpace K]`
  and route through `Measure.ext_of_integral_eq_on_compactlySupported`
  via `CompactlySupportedContinuousMap.continuousMapEquiv`.
