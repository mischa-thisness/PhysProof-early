import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit
import PhysProof.Physics.QFT.Axioms.OSTheoryCollapse
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1062 RQ-7: `_hrep` alone pins the finite-volume family

META evidence for the open decision `s919-degenerate-restatement-queue`, item RQ-7
(`s919-restate-thermo-limit-hdec`, `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`
§5; its proposal ancestor `prop-2026-08-10-001` expired on 2026-09-09). The finding depends
on the separate open decision `s920-ostheory-test-function-restatement`.

RQ-7 proposes to repair the two degenerate thermodynamic-limit axioms
`mathlib_debt_limit_cluster_decomposition` and `mathlib_debt_limit_temperedness`
(`ThermodynamicLimit.lean`) by moving the constant of `hdec` inside `∀ f` and weighting it
by a norm of `f`:
`|S_L n f − S_(L+1) n f| ≤ C · ‖f‖ₛ · exp(−m L)`. The s803/s919 collapse used `hdec`
(constant outside `∀ f`) together with `_hrep` (each `S_L`, `L ≥ 1`, is some `OSTheory`'s
`schwingerFn`, hence homogeneous). Since s920 a second, independent mechanism exists:
`OSTheoryCollapse.OSTheory_eq_trivial` says every `OSTheory` is `trivialOSTheory`. So each
`os_L` that `_hrep` supplies is `trivialOSTheory`, and `_hrep` ALONE forces
`S_L = trivialSchwingerFunction` for every `L ≥ 1`. No decay hypothesis of any form is used.

## What is proved (all sorry-free; `#print axioms` = propext, Classical.choice, Quot.sound)

* **Part A, the pin.** `family_eq_trivial_of_hrep`: under `familyReproducedByOSTheory d family`,
  `family.schwingerAtVolume L n f = trivialOSTheory.schwingerFn n f` for every `L ≥ 1`, `n`,
  `f`. `familyReproduced_iff`: `_hrep` holds exactly when `S_L = trivialSchwingerFunction`
  for every `L ≥ 1`.
* **Part B, `hdec` is free.** `hdec_of_hrep`: the in-tree `hdec` holds for EVERY real `m`
  and EVERY `C ≥ 0`. `hdecRQ7_of_hrep`: the candidate RQ-7 hypothesis `HdecRQ7` holds for
  every `m`, every `C ≥ 0` and every nonnegative weight `w` (a Schwartz seminorm, an `L¹`
  norm, or the Skolemised `C_n(f)` of "constant inside `∀ f`").
* **Part C, the limit.** `schwinger_limit_eq_trivial_of_hrep`: for every proof of the in-tree
  `hdec`, `schwinger_limit … n f = trivialOSTheory.schwingerFn n f`. The candidate limit
  `schwingerLimitRQ7` (the same `limUnder` body, definitionally equal to `schwinger_limit`,
  `schwingerLimitRQ7_eq_schwinger_limit`) satisfies the same equation.
* **Part D, the in-tree axiom types.** `ClusterConclusion` and `TemperednessConclusion` are
  the axioms' conclusions with `schwinger_limit` abstracted; `cluster_axiom_type_eq` and
  `temperedness_axiom_type_eq` check by `rfl` that they transcribe the live axioms.
  `cluster_decomposition_exact_type` and `temperedness_exact_type` prove the live axioms'
  exact types from `_hrep`; `hdec` enters only as the argument of `schwinger_limit`, and no
  property of it is used (s919 proved the same types from `hdec` and `_hrep` together:
  `META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean`).
* **Part E, the candidate RQ-7 axioms, labelled candidate.** `candidate_rq7_cluster_decomposition`
  and `candidate_rq7_temperedness`: the two axioms restated with `HdecRQ7` for an arbitrary
  weight `w`, proved as typed. Their `hdec` binder is used only in the statement (it is an
  argument of `schwingerLimitRQ7`), never in the proof.
* **Part F, the four consumers.** `constructInfiniteVolumeLimit_exact_type` and the three
  `thermodynamic_limit_*_unconditional_exact_type` prove the exact in-tree types without the
  two axioms; the proofs never read `hdecay`. `candidate_rq7_constructInfiniteVolumeLimit` is
  the same with `hdecay` in RQ-7 form. In the tree, the three `_unconditional` theorems are
  recorded `done` (proof kind `genuine`) in `.sorry-db` and rest on the two axioms through
  `constructInfiniteVolumeLimit`, which has no `.sorry-db` record. `nonempty_limitData_iff`:
  `Nonempty (InfiniteVolumeLimitData d family Δ₀)` holds exactly when `0 < Δ₀` and the
  family converges pointwise to `trivialSchwingerFunction`; so once `huniform` holds at some
  `Δ₀'`, limit data exist at every `Δ₀ > 0` (`nonempty_limitData_of_hrep`,
  `hrep_of_huniform`): the "gap survives the limit" conclusion does not track the input gap.
* **Part G, non-vacuity.** `floorFamily d c` (any value `c` at `L = 0`, trivial from `L = 1`)
  satisfies `_hrep`, the in-tree `hdec` and `HdecRQ7` with the `L¹` weight `l1Weight`, so
  every theorem above is about a nonempty class.
* **Part H, controls (kernel-proved negations).**
  - `cluster_type_without_hrep_false`, `candidate_cluster_without_hrep_false`: with `_hrep`
    dropped the cluster conclusion is FALSE (the constant family `S ≡ 2` meets `hdec` in both
    forms, for every nonnegative weight in the candidate case).
  - `temperedness_type_without_hrep_false`, `candidate_temperedness_without_hrep_false`: with
    `_hrep` dropped temperedness is FALSE (point evaluation, `f(y) = 1/y₀` on `y₀ > 0`).
  - `construct_type_without_huniform_false`, `candidate_construct_without_huniform_false`:
    with `huniform` dropped the conclusion of `constructInfiniteVolumeLimit` is FALSE.
  - `hdec_of_hrep_needs_nonneg_C`: `hdec_of_hrep` fails for `C = −1`.
  - `pin_needs_pos_volume`: the pin fails at `L = 0`.
* **Part I, RQ-7 does what it targets.** `linearFamily` (`S_L f = (1 + e^{−L}) f(p)`) is
  linear in `f`, not constant in `L`, meets `HdecRQ7` with the seminorm `|f(p)|`
  (`linearFamily_hdecRQ7`) and fails the in-tree `hdec` for every `m`, `C`
  (`linearFamily_not_hdec`). So the candidate removes the s803 homogeneity collapse; under
  the candidate hypotheses this family is excluded by `_hrep` alone
  (`linearFamily_not_hrep`), i.e. by the s920 collapse.

## What is NOT proved

* **Not that RQ-7 is wrong.** RQ-7 targets a real quantifier defect (s803). The finding is
  that it is **insufficient while s920 is open**: as long as `OSTheory` has one inhabitant,
  `_hrep` and `huniform` are met only by families that are trivial from `L = 1`, whatever
  form `hdec` takes, so restating `hdec` alone cannot give the axioms or their consumers
  content. After an `OSTheory` restatement that makes `OSTheory_eq_trivial` fail, Part A no
  longer applies and RQ-7 must be re-tested; this file says nothing about that situation.
* The candidate forms are this file's transcription of FOLLOWUPS §5, with the norm left as
  an arbitrary weight `w`. They are not in-tree statements. Nothing here changes, retires or
  relabels an in-tree declaration, axiom, sorry or count.
* `schwingerLimitRQ7` keeps the in-tree `limUnder` body. A restatement that also changed
  how the limit is defined is not covered.
* No physics is formalised here: the results concern the in-tree types as typed. The two
  axioms remain axioms in the tree; Part D only shows their types are provable.
-/

namespace PhysProof.S1062ThermoHrep

open PhysProof PhysProof.Constructive

/-! ## Part A. `_hrep` alone pins the family from `L = 1` on -/

/-- **The pin.** If every `S_L` with `L ≥ 1` is some `OSTheory`'s `schwingerFn`
(`familyReproducedByOSTheory`), then it is `trivialOSTheory`'s, because every `OSTheory` is
`trivialOSTheory` (`OSTheoryCollapse.OSTheory_eq_trivial`, s920). No decay hypothesis is
used. The restriction `0 < L` is necessary (`pin_needs_pos_volume`). -/
theorem family_eq_trivial_of_hrep (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (hrep : familyReproducedByOSTheory d family) (L : ℕ) (hL : 0 < L) (n : ℕ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    family.schwingerAtVolume L n f = trivialOSTheory.schwingerFn n f := by
  obtain ⟨os, heq⟩ := hrep L hL
  rw [← heq, OSTheoryCollapse.OSTheory_eq_trivial os]

/-- The pin, stated against `trivialSchwingerFunction` (`S₀ f = f 0`, `S_n ≡ 0` for
`n ≥ 1`). -/
theorem family_eq_trivialSchwinger_of_hrep (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (hrep : familyReproducedByOSTheory d family) (L : ℕ) (hL : 0 < L) (n : ℕ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    family.schwingerAtVolume L n f = trivialSchwingerFunction n f :=
  family_eq_trivial_of_hrep d family hrep L hL n f

/-- **`_hrep` characterised.** A family is reproduced by OS theories at every `L ≥ 1`
exactly when it equals `trivialSchwingerFunction` at every `L ≥ 1`. The value at `L = 0`
is unconstrained. -/
theorem familyReproduced_iff (d : ℕ) (family : FiniteVolumeSchwingerFamily d) :
    familyReproducedByOSTheory d family ↔
      ∀ L : ℕ, 0 < L → family.schwingerAtVolume L = trivialSchwingerFunction := by
  constructor
  · intro hrep L hL
    funext n f
    exact family_eq_trivialSchwinger_of_hrep d family hrep L hL n f
  · intro h L hL
    exact ⟨trivialOSTheory, fun n f => by rw [h L hL]; rfl⟩

/-! ## Part B. The decay hypothesis, in-tree and candidate, is free under `_hrep` -/

/-- **`hdec` is free.** Under `_hrep` the in-tree decay hypothesis holds for every real `m`
(of either sign) and every `C ≥ 0`: the consecutive difference is `0`. The sign condition
on `C` is necessary (`hdec_of_hrep_needs_nonneg_C`). -/
theorem hdec_of_hrep (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (hrep : familyReproducedByOSTheory d family) (m C : ℝ) (hC : 0 ≤ C) :
    ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
        C * Real.exp (-m * ↑L) := by
  intro L n f hL
  rw [family_eq_trivial_of_hrep d family hrep L hL n f,
    family_eq_trivial_of_hrep d family hrep (L + 1) (by omega) n f, sub_self, abs_zero]
  exact mul_nonneg hC (Real.exp_pos _).le

/-- **CANDIDATE (not in-tree): the RQ-7 decay hypothesis.** FOLLOWUPS §5 writes
`∀ L n f, 0 < L → |S_L n f − S_(L+1) n f| ≤ C · ‖f‖ₛ · exp(−m L)` with `‖f‖ₛ` "a Schwartz
seminorm or an L¹ norm". The weight `w n f` is left arbitrary, so this one predicate covers
every choice of norm, and also the plain "constant inside `∀ f`" form (take `C = 1` and
`w n f = C_n(f)`). -/
def HdecRQ7 {d : ℕ} (family : FiniteVolumeSchwingerFamily d) (m C : ℝ)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ) : Prop :=
  ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
    |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
      C * w n f * Real.exp (-m * ↑L)

/-- **The candidate RQ-7 hypothesis is free too.** Under `_hrep`, `HdecRQ7 family m C w`
holds for every real `m`, every `C ≥ 0` and every nonnegative weight `w`. -/
theorem hdecRQ7_of_hrep (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (hrep : familyReproducedByOSTheory d family) (m C : ℝ) (hC : 0 ≤ C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ)
    (hw : ∀ n f, 0 ≤ w n f) : HdecRQ7 family m C w := by
  intro L n f hL
  rw [family_eq_trivial_of_hrep d family hrep L hL n f,
    family_eq_trivial_of_hrep d family hrep (L + 1) (by omega) n f, sub_self, abs_zero]
  exact mul_nonneg (mul_nonneg hC (hw n f)) (Real.exp_pos _).le

/-! ## Part C. The pointwise limit is the trivial Schwinger function -/

/-- Under `_hrep` the finite-volume sequence is eventually (from `L = 1`) constant at
`trivialOSTheory.schwingerFn n f`, so it converges there. -/
theorem tendsto_trivial_of_hrep (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (hrep : familyReproducedByOSTheory d family) (n : ℕ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    Filter.Tendsto (fun L => family.schwingerAtVolume L n f) Filter.atTop
      (nhds (trivialOSTheory.schwingerFn n f)) := by
  refine tendsto_const_nhds.congr' ?_
  filter_upwards [Filter.eventually_ge_atTop 1] with L hL
  exact (family_eq_trivial_of_hrep d family hrep L hL n f).symm

/-- `limUnder` of the finite-volume sequence is the trivial value. -/
theorem limUnder_eq_trivial_of_hrep (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (hrep : familyReproducedByOSTheory d family) (n : ℕ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    Filter.limUnder Filter.atTop (fun L => family.schwingerAtVolume L n f) =
      trivialOSTheory.schwingerFn n f :=
  (tendsto_trivial_of_hrep d family hrep n f).limUnder_eq

/-- **The in-tree limit is trivial, for every proof of `hdec`.** `schwinger_limit` ignores
its `hdec` argument in its body (`limUnder`), and `_hrep` pins the sequence. -/
theorem schwinger_limit_eq_trivial_of_hrep (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
        C * Real.exp (-m * ↑L))
    (hrep : familyReproducedByOSTheory d family) :
    schwinger_limit d family m C hm hC hdec = fun n f => trivialOSTheory.schwingerFn n f := by
  funext n f
  exact limUnder_eq_trivial_of_hrep d family hrep n f

/-- **CANDIDATE (not in-tree): `schwinger_limit` with the RQ-7 decay hypothesis.** The body
is the in-tree body; only the type of the `hdec` argument changes. -/
noncomputable def schwingerLimitRQ7 (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (_hm : 0 < m) (_hC : 0 < C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ)
    (_hdec : HdecRQ7 family m C w)
    (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) : ℝ :=
  Filter.limUnder Filter.atTop (fun L => family.schwingerAtVolume L n f)

/-- The candidate limit is the in-tree limit, definitionally, whenever both decay
hypotheses are available. -/
theorem schwingerLimitRQ7_eq_schwinger_limit (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ)
    (hdecRQ7 : HdecRQ7 family m C w)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
        C * Real.exp (-m * ↑L)) :
    schwingerLimitRQ7 d family m C hm hC w hdecRQ7 = schwinger_limit d family m C hm hC hdec :=
  rfl

/-- The candidate limit is trivial under `_hrep`, for every weight and every proof of
`HdecRQ7`. -/
theorem schwingerLimitRQ7_eq_trivial_of_hrep (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ)
    (hdec : HdecRQ7 family m C w)
    (hrep : familyReproducedByOSTheory d family) :
    schwingerLimitRQ7 d family m C hm hC w hdec =
      fun n f => trivialOSTheory.schwingerFn n f := by
  funext n f
  exact limUnder_eq_trivial_of_hrep d family hrep n f

/-! ## Part D. The two in-tree axioms: conclusions transcribed, exact types proved -/

/-- The conclusion of `mathlib_debt_limit_cluster_decomposition`, verbatim, with
`schwinger_limit d family m C hm hC hdec` abstracted to `S`
(`cluster_axiom_type_eq` checks the transcription by `rfl`). -/
def ClusterConclusion (S : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ) : Prop :=
  ∀ (n k : ℕ) (hk : k < n)
    (f : EuclideanSpace ℝ (Fin (4 * k)) → ℝ)
    (g : EuclideanSpace ℝ (Fin (4 * (n - k))) → ℝ)
    (h : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
    (∀ x, h x = f ((WithLp.equiv 2 (Fin (4 * k) → ℝ)).symm
        (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨i, by omega⟩)) *
      g ((WithLp.equiv 2 (Fin (4 * (n - k)) → ℝ)).symm
        (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨4 * k + i, by omega⟩))) →
    ∀ (ε : ℝ), 0 < ε →
      ∃ (R : ℝ), 0 < R ∧
        ∀ (a : Fin 3 → ℝ), ∑ i, a i ^ 2 > R ^ 2 →
          |S n (translateLastBlock n k (le_of_lt hk) a h) - S k f * S (n - k) g| < ε

/-- The conclusion of `mathlib_debt_limit_temperedness`, verbatim, with `schwinger_limit`
abstracted to `S` (`temperedness_axiom_type_eq` checks the transcription by `rfl`). -/
def TemperednessConclusion (S : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ) : Prop :=
  ∀ (g f : EuclideanSpace ℝ (Fin 4) → ℝ),
    (∀ x, f x ≠ 0 → x ∈ positiveHalfSpace) →
    ∃ M : ℝ, ∀ (s : ℝ), 0 ≤ s →
      |S 2 (fun p =>
        let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
        let x : EuclideanSpace ℝ (Fin 4) :=
          (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
        let y : EuclideanSpace ℝ (Fin 4) :=
          (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
        let y' : EuclideanSpace ℝ (Fin 4) :=
          (WithLp.equiv 2 (Fin 4 → ℝ)).symm
            (fun k => if k = (0 : Fin 4) then
              WithLp.equiv 2 (Fin 4 → ℝ) y k - s
            else WithLp.equiv 2 (Fin 4 → ℝ) y k)
        g x * f y')| ≤ M

/-- `ClusterConclusion` transcribes the live axiom: its type is, by `rfl`,
`∀ d family m C hm hC hdec, _hrep → ClusterConclusion (schwinger_limit …)`. -/
theorem cluster_axiom_type_eq :
    type_of% @mathlib_debt_limit_cluster_decomposition =
      ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
        (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
          |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
            C * Real.exp (-m * ↑L)),
        familyReproducedByOSTheory d family →
        ClusterConclusion (schwinger_limit d family m C hm hC hdec) :=
  rfl

/-- `TemperednessConclusion` transcribes the live axiom (by `rfl`). -/
theorem temperedness_axiom_type_eq :
    type_of% @mathlib_debt_limit_temperedness =
      ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
        (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
          |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
            C * Real.exp (-m * ↑L)),
        familyReproducedByOSTheory d family →
        TemperednessConclusion (schwinger_limit d family m C hm hC hdec) :=
  rfl

/-- The trivial theory's Schwinger functions satisfy the cluster conclusion (its own
`cluster_decomposition` field). -/
theorem trivial_clusterConclusion :
    ClusterConclusion (fun n f => trivialOSTheory.schwingerFn n f) :=
  trivialOSTheory.cluster_decomposition

/-- The trivial theory's Schwinger functions satisfy the temperedness conclusion (its own
`temperedness` field). -/
theorem trivial_temperednessConclusion :
    TemperednessConclusion (fun n f => trivialOSTheory.schwingerFn n f) :=
  trivialOSTheory.temperedness

/-- **The exact type of `mathlib_debt_limit_cluster_decomposition`, proved from `_hrep`.**
`hdec` enters only as the argument of `schwinger_limit` in the statement; no property of it
is used. (s919 proved the same type from `hdec` and `_hrep` together; this proof shows the
content of `hdec` is not needed.) -/
theorem cluster_decomposition_exact_type :
    type_of% @mathlib_debt_limit_cluster_decomposition := by
  intro d family m C hm hC hdec hrep
  show ClusterConclusion (schwinger_limit d family m C hm hC hdec)
  rw [schwinger_limit_eq_trivial_of_hrep d family m C hm hC hdec hrep]
  exact trivial_clusterConclusion

/-- **The exact type of `mathlib_debt_limit_temperedness`, proved from `_hrep`.** As for
the cluster axiom, no property of `hdec` is used. -/
theorem temperedness_exact_type :
    type_of% @mathlib_debt_limit_temperedness := by
  intro d family m C hm hC hdec hrep
  show TemperednessConclusion (schwinger_limit d family m C hm hC hdec)
  rw [schwinger_limit_eq_trivial_of_hrep d family m C hm hC hdec hrep]
  exact trivial_temperednessConclusion

/-! ## Part E. The candidate RQ-7 forms of both axioms, proved as typed -/

/-- **CANDIDATE RQ-7 form of `mathlib_debt_limit_cluster_decomposition`, proved.**
The axiom with `hdec` replaced by `HdecRQ7 family m C w` (constant inside `∀ f`, weighted
by an arbitrary `w`) and `schwinger_limit` by `schwingerLimitRQ7`. The proof never reads
`hdec`: `_hrep` pins the family (Part A). So this restatement alone is insufficient while
`OSTheory` has one inhabitant (s920); `candidate_cluster_without_hrep_false` shows `_hrep`
is what carries it. -/
theorem candidate_rq7_cluster_decomposition
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ)
    (hdec : HdecRQ7 family m C w)
    (hrep : familyReproducedByOSTheory d family) :
    ClusterConclusion (schwingerLimitRQ7 d family m C hm hC w hdec) := by
  rw [schwingerLimitRQ7_eq_trivial_of_hrep d family m C hm hC w hdec hrep]
  exact trivial_clusterConclusion

/-- **CANDIDATE RQ-7 form of `mathlib_debt_limit_temperedness`, proved.** Same restatement
and same mechanism as `candidate_rq7_cluster_decomposition`. -/
theorem candidate_rq7_temperedness
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ)
    (hdec : HdecRQ7 family m C w)
    (hrep : familyReproducedByOSTheory d family) :
    TemperednessConclusion (schwingerLimitRQ7 d family m C hm hC w hdec) := by
  rw [schwingerLimitRQ7_eq_trivial_of_hrep d family m C hm hC w hdec hrep]
  exact trivial_temperednessConclusion

/-! ## Part F. The four consumers: exact types without the two axioms -/

/-- Every `InfiniteVolumeLimitData` has the trivial limit theory. -/
theorem limitTheory_eq_trivial {d : ℕ} {family : FiniteVolumeSchwingerFamily d} {Δ₀ : ℝ}
    (D : InfiniteVolumeLimitData d family Δ₀) : D.limitTheory = trivialOSTheory :=
  OSTheoryCollapse.OSTheory_eq_trivial D.limitTheory

/-- **What `Nonempty (InfiniteVolumeLimitData d family Δ₀)` says, exactly.** It holds iff
`0 < Δ₀` and the family converges pointwise to `trivialSchwingerFunction`. The mass-gap
clause contributes only `0 < Δ₀`. -/
theorem nonempty_limitData_iff (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (Δ₀ : ℝ) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) ↔
      0 < Δ₀ ∧ ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        Filter.Tendsto (fun L => family.schwingerAtVolume L n f) Filter.atTop
          (nhds (trivialSchwingerFunction n f)) := by
  constructor
  · rintro ⟨D⟩
    refine ⟨D.limit_hasMassGap.1, fun n f => ?_⟩
    have h := D.schwinger_converges n f
    rw [limitTheory_eq_trivial D] at h
    exact h
  · rintro ⟨hΔ, hconv⟩
    exact ⟨{ limitTheory := trivialOSTheory
             schwinger_converges := hconv
             limit_hasMassGap := trivialOSTheory_hasMassGap hΔ }⟩

/-- **Under `_hrep`, limit data exist at every `Δ₀ > 0`.** No decay hypothesis and no
finite-volume gap is read; `Δ₀` is arbitrary. -/
theorem nonempty_limitData_of_hrep (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (hrep : familyReproducedByOSTheory d family) (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) :=
  (nonempty_limitData_iff d family Δ₀).2 ⟨hΔ₀, tendsto_trivial_of_hrep d family hrep⟩

/-- `huniform` (the uniform-`Cinf` hypothesis of the four consumers) implies `_hrep`, by
dropping the mass-gap conjunct (as `constructInfiniteVolumeLimit` itself does). -/
theorem hrep_of_huniform (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (Δ₀ : ℝ)
    (huniform : ∃ (Cinf : ℝ), 0 < Cinf ∧ ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    familyReproducedByOSTheory d family := by
  obtain ⟨_, _, hgap⟩ := huniform
  intro L hL
  obtain ⟨os, _, h⟩ := hgap L hL
  exact ⟨os, h⟩

/-- **The exact type of `constructInfiniteVolumeLimit`, proved without
`mathlib_debt_limit_cluster_decomposition` and `mathlib_debt_limit_temperedness`.**
The proof never reads `hdecay`. -/
theorem constructInfiniteVolumeLimit_exact_type :
    type_of% @constructInfiniteVolumeLimit := by
  intro d family Δ₀ hΔ₀ _hdecay huniform
  exact nonempty_limitData_of_hrep d family (hrep_of_huniform d family Δ₀ huniform) Δ₀ hΔ₀

/-- **The exact type of `thermodynamic_limit_exists_unconditional`, without the two
axioms.** The proof never reads `hdecay` or `_hd`. -/
theorem thermodynamic_limit_exists_unconditional_exact_type :
    type_of% @thermodynamic_limit_exists_unconditional := by
  intro d _hd family _hdecay Δ₀ hΔ₀ huniform
  exact nonempty_limitData_of_hrep d family (hrep_of_huniform d family Δ₀ huniform) Δ₀ hΔ₀

/-- **The exact type of `thermodynamic_limit_preserves_OS_unconditional`, without the two
axioms.** The proof never reads `hdecay` or `_hd`. -/
theorem thermodynamic_limit_preserves_OS_unconditional_exact_type :
    type_of% @thermodynamic_limit_preserves_OS_unconditional := by
  intro d _hd family Δ₀ hΔ₀ _hdecay hOS
  exact nonempty_limitData_of_hrep d family (hrep_of_huniform d family Δ₀ hOS) Δ₀ hΔ₀

/-- **The exact type of `thermodynamic_limit_preserves_gap_unconditional`, without the two
axioms.** The proof never reads `hdecay` or `_hd`. -/
theorem thermodynamic_limit_preserves_gap_unconditional_exact_type :
    type_of% @thermodynamic_limit_preserves_gap_unconditional := by
  intro d _hd Δ₀ hΔ₀ family _hdecay huniform
  exact nonempty_limitData_of_hrep d family (hrep_of_huniform d family Δ₀ huniform) Δ₀ hΔ₀

/-- **CANDIDATE RQ-7 form of `constructInfiniteVolumeLimit`, proved.** `hdecay` in RQ-7
form for a fixed weight `w`; the conclusion type `InfiniteVolumeLimitData` does not mention
`hdec`, so it is unchanged. `_hdecay` is never read (the point of the item). -/
theorem candidate_rq7_constructInfiniteVolumeLimit
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ)
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀)
    (_hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧ HdecRQ7 family m C w)
    (huniform : ∃ (Cinf : ℝ), 0 < Cinf ∧ ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) :=
  nonempty_limitData_of_hrep d family (hrep_of_huniform d family Δ₀ huniform) Δ₀ hΔ₀

/-! ## Part G. Non-vacuity: the hypotheses are jointly satisfiable -/

/-- The `L¹` weight `f ↦ ∫ |f|` (Bochner integral, `0` on non-integrable `f`), one of the
two norms FOLLOWUPS §5 names. -/
noncomputable def l1Weight (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) : ℝ :=
  ∫ x, |f x|

theorem l1Weight_nonneg (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    0 ≤ l1Weight n f :=
  MeasureTheory.integral_nonneg (fun _ => abs_nonneg _)

/-- A family that is the constant functional `c` at `L = 0` and trivial from `L = 1` on.
For every `c` it satisfies `_hrep` (`floorFamily_hrep`); for `c ≠ trivial value` it shows
the pin cannot extend to `L = 0` (`pin_needs_pos_volume`). -/
noncomputable def floorFamily (d : ℕ) (c : ℝ) : FiniteVolumeSchwingerFamily d where
  schwingerAtVolume := fun L n f => if L = 0 then c else trivialSchwingerFunction n f

theorem floorFamily_hrep (d : ℕ) (c : ℝ) : familyReproducedByOSTheory d (floorFamily d c) := by
  intro L hL
  refine ⟨trivialOSTheory, fun n f => ?_⟩
  show trivialSchwingerFunction n f = if L = 0 then c else trivialSchwingerFunction n f
  split_ifs with h
  · omega
  · rfl

/-- **Non-vacuity.** For every `d` and every `c`, `floorFamily d c` meets `_hrep`, the
in-tree `hdec` at `m = C = 1` and `HdecRQ7` at `m = C = 1` with the `L¹` weight together, so
the hypotheses of the Part-D and Part-E theorems are jointly satisfiable. -/
theorem floorFamily_hypotheses (d : ℕ) (c : ℝ) :
    familyReproducedByOSTheory d (floorFamily d c) ∧
      (∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |(floorFamily d c).schwingerAtVolume L n f -
            (floorFamily d c).schwingerAtVolume (L + 1) n f| ≤ 1 * Real.exp (-1 * ↑L)) ∧
      HdecRQ7 (floorFamily d c) 1 1 l1Weight :=
  ⟨floorFamily_hrep d c, hdec_of_hrep d _ (floorFamily_hrep d c) 1 1 zero_le_one,
    hdecRQ7_of_hrep d _ (floorFamily_hrep d c) 1 1 zero_le_one l1Weight l1Weight_nonneg⟩

/-- Instantiation on a concrete case: the candidate RQ-7 cluster conclusion for
`floorFamily 4 2`, the `L¹` weight, `m = C = 1`. -/
example : ClusterConclusion (schwingerLimitRQ7 4 (floorFamily 4 2) 1 1 one_pos one_pos
    l1Weight (floorFamily_hypotheses 4 2).2.2) :=
  candidate_rq7_cluster_decomposition 4 (floorFamily 4 2) 1 1 one_pos one_pos l1Weight
    (floorFamily_hypotheses 4 2).2.2 (floorFamily_hrep 4 2)

/-- Instantiation: the in-tree temperedness conclusion for the same family, from the
exact-type theorem (not from the axiom). -/
example : TemperednessConclusion (schwinger_limit 4 (floorFamily 4 2) 1 1 one_pos one_pos
    (floorFamily_hypotheses 4 2).2.1) :=
  temperedness_exact_type 4 (floorFamily 4 2) 1 1 one_pos one_pos
    (floorFamily_hypotheses 4 2).2.1 (floorFamily_hrep 4 2)

/-- Instantiation: limit data for `floorFamily 4 2` at `Δ₀ = 1000`, though nothing in the
input mentions any gap. -/
example : Nonempty (InfiniteVolumeLimitData 4 (floorFamily 4 2) 1000) :=
  nonempty_limitData_of_hrep 4 _ (floorFamily_hrep 4 2) 1000 (by norm_num)

/-! ## Part H. Controls: drop the load-bearing hypothesis and the conclusion is false -/

/-- The constant functional `2`, at every volume and every `n`. -/
noncomputable def constTwoFamily (d : ℕ) : FiniteVolumeSchwingerFamily d where
  schwingerAtVolume := fun _ _ _ => 2

/-- `constTwoFamily` is not reproduced by OS theories: `S₀(1) = 2`, while every `OSTheory`
has `S₀(1) = 1` (`schwinger_zero`). -/
theorem constTwoFamily_not_hrep (d : ℕ) : ¬ familyReproducedByOSTheory d (constTwoFamily d) := by
  intro h
  obtain ⟨os, heq⟩ := h 1 one_pos
  have h1 := heq 0 (fun _ => 1)
  rw [os.schwinger_zero] at h1
  norm_num [constTwoFamily] at h1

/-- `constTwoFamily` meets the in-tree `hdec` for every `m` and `C ≥ 0`. -/
theorem constTwoFamily_hdec (d : ℕ) (m C : ℝ) (hC : 0 ≤ C) :
    ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |(constTwoFamily d).schwingerAtVolume L n f -
          (constTwoFamily d).schwingerAtVolume (L + 1) n f| ≤ C * Real.exp (-m * ↑L) := by
  intro L n f _
  show |(2 : ℝ) - 2| ≤ C * Real.exp (-m * ↑L)
  rw [sub_self, abs_zero]
  exact mul_nonneg hC (Real.exp_pos _).le

/-- `constTwoFamily` meets `HdecRQ7` for every `m`, `C ≥ 0` and nonnegative weight. -/
theorem constTwoFamily_hdecRQ7 (d : ℕ) (m C : ℝ) (hC : 0 ≤ C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ) (hw : ∀ n f, 0 ≤ w n f) :
    HdecRQ7 (constTwoFamily d) m C w := by
  intro L n f _
  show |(2 : ℝ) - 2| ≤ C * w n f * Real.exp (-m * ↑L)
  rw [sub_self, abs_zero]
  exact mul_nonneg (mul_nonneg hC (hw n f)) (Real.exp_pos _).le

theorem schwinger_limit_constTwo (d : ℕ) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |(constTwoFamily d).schwingerAtVolume L n f -
          (constTwoFamily d).schwingerAtVolume (L + 1) n f| ≤ C * Real.exp (-m * ↑L)) :
    schwinger_limit d (constTwoFamily d) m C hm hC hdec =
      fun n (_ : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) => (2 : ℝ) := by
  funext n f
  exact (tendsto_const_nhds (x := (2 : ℝ))).limUnder_eq

theorem schwingerLimitRQ7_constTwo (d : ℕ) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ)
    (hdec : HdecRQ7 (constTwoFamily d) m C w) :
    schwingerLimitRQ7 d (constTwoFamily d) m C hm hC w hdec =
      fun n (_ : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) => (2 : ℝ) := by
  funext n f
  exact (tendsto_const_nhds (x := (2 : ℝ))).limUnder_eq

/-- The constant functional `2` violates the cluster conclusion: at `n = 1`, `k = 0`,
`|2 − 2·2| = 2` is not `< 1` at any separation. -/
theorem not_clusterConclusion_constTwo :
    ¬ ClusterConclusion (fun n (_ : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) => (2 : ℝ)) := by
  intro h
  obtain ⟨R, hR, hbound⟩ := h 1 0 one_pos (fun _ => 0) (fun _ => 0) (fun _ => 0)
    (fun _ => by simp) 1 one_pos
  have hsum : ∑ _i : Fin 3, (R + 1) ^ 2 > R ^ 2 := by
    rw [Fin.sum_univ_three]; nlinarith
  have := hbound (fun _ => R + 1) hsum
  norm_num at this

/-- **CONTROL: drop `_hrep` and the cluster axiom's type is FALSE.** The statement below is
`mathlib_debt_limit_cluster_decomposition` with the `_hrep` binder removed; its negation
is proved with `constTwoFamily 4`, `m = C = 1`. -/
theorem cluster_type_without_hrep_false :
    ¬ ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
        (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
          |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
            C * Real.exp (-m * ↑L)),
        ClusterConclusion (schwinger_limit d family m C hm hC hdec) := by
  intro h
  have h4 := h 4 (constTwoFamily 4) 1 1 one_pos one_pos (constTwoFamily_hdec 4 1 1 zero_le_one)
  rw [schwinger_limit_constTwo] at h4
  exact not_clusterConclusion_constTwo h4

/-- **CONTROL: drop `_hrep` and the candidate RQ-7 cluster form is FALSE, for EVERY
nonnegative weight `w`.** So under RQ-7 too, `_hrep` is the load-bearing hypothesis. -/
theorem candidate_cluster_without_hrep_false
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ) (hw : ∀ n f, 0 ≤ w n f) :
    ¬ ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
        (hdec : HdecRQ7 family m C w),
        ClusterConclusion (schwingerLimitRQ7 d family m C hm hC w hdec) := by
  intro h
  have h4 := h 4 (constTwoFamily 4) 1 1 one_pos one_pos
    (constTwoFamily_hdecRQ7 4 1 1 zero_le_one w hw)
  rw [schwingerLimitRQ7_constTwo] at h4
  exact not_clusterConclusion_constTwo h4

/-- The point of `ℝ^{4n}` whose coordinate `4` is `1` and all others `0`. For `n = 2` it
is the pair `(x, y) = (0, e₀)`, `e₀` the unit Euclidean-time vector. -/
noncomputable def evalPt (n : ℕ) : EuclideanSpace ℝ (Fin (4 * n)) :=
  (WithLp.equiv 2 (Fin (4 * n) → ℝ)).symm (fun i => if (i : ℕ) = 4 then 1 else 0)

/-- Point evaluation at `evalPt n`, at every volume. Linear in `f`, not an OS theory. -/
noncomputable def evalFamily (d : ℕ) : FiniteVolumeSchwingerFamily d where
  schwingerAtVolume := fun _ n f => f (evalPt n)

/-- `evalFamily` is not reproduced by OS theories: `S₂(1) = 1`, while every `OSTheory` has
`S₂ ≡ 0` (`OSTheoryCollapse.OSTheory_schwinger_eq_zero`). -/
theorem evalFamily_not_hrep (d : ℕ) : ¬ familyReproducedByOSTheory d (evalFamily d) := by
  intro h
  have h1 := family_eq_trivialSchwinger_of_hrep d _ h 1 one_pos 2 (fun _ => 1)
  rw [trivialSchwingerFunction_pos (by norm_num)] at h1
  norm_num [evalFamily] at h1

theorem evalFamily_hdec (d : ℕ) (m C : ℝ) (hC : 0 ≤ C) :
    ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |(evalFamily d).schwingerAtVolume L n f -
          (evalFamily d).schwingerAtVolume (L + 1) n f| ≤ C * Real.exp (-m * ↑L) := by
  intro L n f _
  show |f (evalPt n) - f (evalPt n)| ≤ C * Real.exp (-m * ↑L)
  rw [sub_self, abs_zero]
  exact mul_nonneg hC (Real.exp_pos _).le

theorem evalFamily_hdecRQ7 (d : ℕ) (m C : ℝ) (hC : 0 ≤ C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ) (hw : ∀ n f, 0 ≤ w n f) :
    HdecRQ7 (evalFamily d) m C w := by
  intro L n f _
  show |f (evalPt n) - f (evalPt n)| ≤ C * w n f * Real.exp (-m * ↑L)
  rw [sub_self, abs_zero]
  exact mul_nonneg (mul_nonneg hC (hw n f)) (Real.exp_pos _).le

theorem schwinger_limit_eval (d : ℕ) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |(evalFamily d).schwingerAtVolume L n f -
          (evalFamily d).schwingerAtVolume (L + 1) n f| ≤ C * Real.exp (-m * ↑L)) :
    schwinger_limit d (evalFamily d) m C hm hC hdec = fun n f => f (evalPt n) := by
  funext n f
  exact (tendsto_const_nhds (x := f (evalPt n))).limUnder_eq

theorem schwingerLimitRQ7_eval (d : ℕ) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ)
    (hdec : HdecRQ7 (evalFamily d) m C w) :
    schwingerLimitRQ7 d (evalFamily d) m C hm hC w hdec = fun n f => f (evalPt n) := by
  funext n f
  exact (tendsto_const_nhds (x := f (evalPt n))).limUnder_eq

/-- `f(y) = 1/y₀` on the open positive-time half-space, `0` elsewhere. Unbounded near the
time-zero plane. -/
noncomputable def recipTime (y : EuclideanSpace ℝ (Fin 4)) : ℝ :=
  if 0 < y 0 then (y 0)⁻¹ else 0

theorem recipTime_supp : ∀ x, recipTime x ≠ 0 → x ∈ positiveHalfSpace := by
  intro x hx
  unfold recipTime at hx
  split_ifs at hx with h
  · exact h
  · exact absurd rfl hx

/-- Point evaluation violates the temperedness conclusion: with `g ≡ 1` and
`f = recipTime`, the translated value is `1/(1 − s)` for `0 ≤ s < 1`, unbounded. -/
theorem not_temperednessConclusion_eval :
    ¬ TemperednessConclusion (fun n f => f (evalPt n)) := by
  intro h
  obtain ⟨M, hM⟩ := h (fun _ => 1) recipTime recipTime_supp
  have hpos : (0 : ℝ) < |M| + 1 := by positivity
  have hle : (|M| + 1)⁻¹ ≤ 1 := inv_le_one_of_one_le₀ (by linarith [abs_nonneg M])
  have hs : (0 : ℝ) ≤ 1 - (|M| + 1)⁻¹ := by linarith
  have hval := hM (1 - (|M| + 1)⁻¹) hs
  have hinv : (0 : ℝ) < (|M| + 1)⁻¹ := inv_pos.mpr hpos
  simp [evalPt, recipTime, hinv] at hval
  rw [abs_of_pos hpos] at hval
  linarith [le_abs_self M]

/-- **CONTROL: drop `_hrep` and the temperedness axiom's type is FALSE.** -/
theorem temperedness_type_without_hrep_false :
    ¬ ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
        (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
          |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
            C * Real.exp (-m * ↑L)),
        TemperednessConclusion (schwinger_limit d family m C hm hC hdec) := by
  intro h
  have h4 := h 4 (evalFamily 4) 1 1 one_pos one_pos (evalFamily_hdec 4 1 1 zero_le_one)
  rw [schwinger_limit_eval] at h4
  exact not_temperednessConclusion_eval h4

/-- **CONTROL: drop `_hrep` and the candidate RQ-7 temperedness form is FALSE, for EVERY
nonnegative weight `w`.** -/
theorem candidate_temperedness_without_hrep_false
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ) (hw : ∀ n f, 0 ≤ w n f) :
    ¬ ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
        (hdec : HdecRQ7 family m C w),
        TemperednessConclusion (schwingerLimitRQ7 d family m C hm hC w hdec) := by
  intro h
  have h4 := h 4 (evalFamily 4) 1 1 one_pos one_pos
    (evalFamily_hdecRQ7 4 1 1 zero_le_one w hw)
  rw [schwingerLimitRQ7_eval] at h4
  exact not_temperednessConclusion_eval h4

/-- `constTwoFamily` has no limit data at any `Δ₀`: any limit theory has `S₀(1) = 1`,
while the family is constantly `2`. -/
theorem not_nonempty_limitData_constTwo (d : ℕ) (Δ₀ : ℝ) :
    ¬ Nonempty (InfiniteVolumeLimitData d (constTwoFamily d) Δ₀) := by
  rintro ⟨D⟩
  have h := D.schwinger_converges 0 (fun _ => 1)
  rw [D.limitTheory.schwinger_zero] at h
  have h2 : (2 : ℝ) = 1 :=
    tendsto_nhds_unique (tendsto_const_nhds (x := (2 : ℝ))) h
  norm_num at h2

/-- **CONTROL: drop `huniform` and the type of `constructInfiniteVolumeLimit` is FALSE.**
`constTwoFamily 4` meets `hdecay` with `m = C = 1`, and `Δ₀ = 1`. -/
theorem construct_type_without_huniform_false :
    ¬ ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (Δ₀ : ℝ) (_hΔ₀ : 0 < Δ₀)
        (_hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
          ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
            |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
              C * Real.exp (-m * ↑L)),
        Nonempty (InfiniteVolumeLimitData d family Δ₀) := by
  intro h
  exact not_nonempty_limitData_constTwo 4 1 (h 4 (constTwoFamily 4) 1 one_pos
    ⟨1, 1, one_pos, one_pos, constTwoFamily_hdec 4 1 1 zero_le_one⟩)

/-- **CONTROL: drop `huniform` and the candidate RQ-7 `constructInfiniteVolumeLimit` is
FALSE, for every nonnegative weight `w`.** -/
theorem candidate_construct_without_huniform_false
    (w : (n : ℕ) → (EuclideanSpace ℝ (Fin (4 * n)) → ℝ) → ℝ) (hw : ∀ n f, 0 ≤ w n f) :
    ¬ ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (Δ₀ : ℝ) (_hΔ₀ : 0 < Δ₀)
        (_hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧ HdecRQ7 family m C w),
        Nonempty (InfiniteVolumeLimitData d family Δ₀) := by
  intro h
  exact not_nonempty_limitData_constTwo 4 1 (h 4 (constTwoFamily 4) 1 one_pos
    ⟨1, 1, one_pos, one_pos, constTwoFamily_hdecRQ7 4 1 1 zero_le_one w hw⟩)

/-- **CONTROL: `hdec_of_hrep` needs `C ≥ 0`.** At `C = −1` the bound `0 ≤ −exp(−m L)` fails
for the trivial family, which satisfies `_hrep`. -/
theorem hdec_of_hrep_needs_nonneg_C :
    ¬ ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d),
        familyReproducedByOSTheory d family → ∀ (m C : ℝ),
        ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
          |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
            C * Real.exp (-m * ↑L) := by
  intro h
  have h1 := h 4 (floorFamily 4 0) (floorFamily_hrep 4 0) 1 (-1) 1 0 (fun _ => 0) one_pos
  rw [family_eq_trivial_of_hrep 4 _ (floorFamily_hrep 4 0) 1 one_pos,
    family_eq_trivial_of_hrep 4 _ (floorFamily_hrep 4 0) 2 (by norm_num), sub_self,
    abs_zero] at h1
  have := Real.exp_pos (-1 * ((1 : ℕ) : ℝ))
  linarith

/-- **CONTROL: the pin needs `L ≥ 1`.** `floorFamily 4 2` satisfies `_hrep`, yet at `L = 0`
its `S₀(1)` is `2`, not the trivial `1`. -/
theorem pin_needs_pos_volume :
    ¬ ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d),
        familyReproducedByOSTheory d family →
        ∀ (L n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          family.schwingerAtVolume L n f = trivialOSTheory.schwingerFn n f := by
  intro h
  have h0 := h 4 (floorFamily 4 2) (floorFamily_hrep 4 2) 0 0 (fun _ => 1)
  rw [OSTheory.schwinger_zero] at h0
  norm_num [floorFamily] at h0

/-! ## Part I. RQ-7 does remove the s803 mechanism; the s920 pin is what remains

The s803 collapse needs the constant OUTSIDE `∀ f`. With an absolutely homogeneous weight,
`HdecRQ7` no longer forces a linear family to be constant: `linearFamily` below is linear in
`f`, depends on `L`, meets `HdecRQ7` with the seminorm `evalSeminorm`, and fails the in-tree
`hdec` for every `m` and `C`. It is not reproduced by OS theories (`linearFamily_not_hrep`),
because every `OSTheory` has `S₂ ≡ 0`. So the candidate restatement repairs the quantifier
defect it targets, and the family is still pinned by `_hrep` through the s920 collapse. -/

/-- `S_L n f = (1 + e^{−L}) · f(evalPt n)`: linear in `f`, strictly decreasing in `L` on
`f ≡ 1`, converging to point evaluation. -/
noncomputable def linearFamily (d : ℕ) : FiniteVolumeSchwingerFamily d where
  schwingerAtVolume := fun L n f => (1 + Real.exp (-(L : ℝ))) * f (evalPt n)

/-- The weight `f ↦ |f(evalPt n)|`, a seminorm on functions (`evalSeminorm_smul`,
`evalSeminorm_add_le`). -/
noncomputable def evalSeminorm (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) : ℝ :=
  |f (evalPt n)|

theorem evalSeminorm_nonneg (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    0 ≤ evalSeminorm n f := abs_nonneg _

theorem evalSeminorm_smul (n : ℕ) (t : ℝ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    evalSeminorm n (t • f) = |t| * evalSeminorm n f := by
  simp [evalSeminorm, abs_mul]

theorem evalSeminorm_add_le (n : ℕ) (f g : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    evalSeminorm n (f + g) ≤ evalSeminorm n f + evalSeminorm n g := by
  simp only [evalSeminorm, Pi.add_apply]
  exact abs_add_le _ _

/-- `linearFamily` is linear in the test function at every volume (the premise of the s803
mechanism). -/
theorem linearFamily_linear (d L n : ℕ) (a b : ℝ) (f g : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    (linearFamily d).schwingerAtVolume L n (a • f + b • g) =
      a * (linearFamily d).schwingerAtVolume L n f +
        b * (linearFamily d).schwingerAtVolume L n g := by
  simp only [linearFamily, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  ring

theorem linearFamily_diff (d L n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    (linearFamily d).schwingerAtVolume L n f - (linearFamily d).schwingerAtVolume (L + 1) n f =
      (Real.exp (-(L : ℝ)) - Real.exp (-((L + 1 : ℕ) : ℝ))) * f (evalPt n) := by
  simp only [linearFamily]
  ring

theorem exp_gap_nonneg (L : ℕ) :
    0 ≤ Real.exp (-(L : ℝ)) - Real.exp (-((L + 1 : ℕ) : ℝ)) := by
  have : Real.exp (-((L + 1 : ℕ) : ℝ)) ≤ Real.exp (-(L : ℝ)) :=
    Real.exp_le_exp.mpr (by push_cast; linarith)
  linarith

/-- **`linearFamily` meets the candidate RQ-7 hypothesis** with `m = C = 1` and the seminorm
`evalSeminorm`. -/
theorem linearFamily_hdecRQ7 (d : ℕ) : HdecRQ7 (linearFamily d) 1 1 evalSeminorm := by
  intro L n f _
  rw [linearFamily_diff, abs_mul, abs_of_nonneg (exp_gap_nonneg L)]
  have h1 : Real.exp (-(L : ℝ)) - Real.exp (-((L + 1 : ℕ) : ℝ)) ≤
      Real.exp (-1 * (L : ℝ)) := by
    have := Real.exp_pos (-((L + 1 : ℕ) : ℝ))
    rw [show (-1 * (L : ℝ)) = -(L : ℝ) by ring]
    linarith
  calc (Real.exp (-(L : ℝ)) - Real.exp (-((L + 1 : ℕ) : ℝ))) * |f (evalPt n)|
      ≤ Real.exp (-1 * (L : ℝ)) * |f (evalPt n)| :=
        mul_le_mul_of_nonneg_right h1 (abs_nonneg _)
    _ = 1 * evalSeminorm n f * Real.exp (-1 * ↑L) := by
        simp only [evalSeminorm]; ring

/-- `linearFamily` is not constant in `L`: `S_1 0 1 = 1 + e⁻¹ ≠ 1 + e⁻² = S_2 0 1`. -/
theorem linearFamily_not_const (d : ℕ) :
    (linearFamily d).schwingerAtVolume 1 0 (fun _ => 1) ≠
      (linearFamily d).schwingerAtVolume 2 0 (fun _ => 1) := by
  simp only [linearFamily, mul_one]
  intro h
  have h2 : Real.exp (-((1 : ℕ) : ℝ)) = Real.exp (-((2 : ℕ) : ℝ)) := by linarith
  have := Real.exp_injective h2
  norm_num at this

/-- **The s803 mechanism on `linearFamily`.** The in-tree `hdec` (constant outside `∀ f`)
fails for every `m` and `C`: scaling the constant test function by a large `t` breaks the
`L = 1` bound. -/
theorem linearFamily_not_hdec (d : ℕ) :
    ¬ ∃ (m C : ℝ), ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
      |(linearFamily d).schwingerAtVolume L n f -
          (linearFamily d).schwingerAtVolume (L + 1) n f| ≤ C * Real.exp (-m * ↑L) := by
  rintro ⟨m, C, h⟩
  set g : ℝ := Real.exp (-((1 : ℕ) : ℝ)) - Real.exp (-((1 + 1 : ℕ) : ℝ)) with hg
  have hgpos : 0 < g := by
    have : Real.exp (-((1 + 1 : ℕ) : ℝ)) < Real.exp (-((1 : ℕ) : ℝ)) :=
      Real.exp_lt_exp.mpr (by push_cast; linarith)
    linarith
  set B := C * Real.exp (-m * ((1 : ℕ) : ℝ)) with hB
  have hcall := h 1 0 (fun _ => (|B| + 1) / g) one_pos
  rw [linearFamily_diff] at hcall
  rw [← hg] at hcall
  have hval : g * ((|B| + 1) / g) = |B| + 1 := by field_simp
  rw [hval, abs_of_pos (by positivity)] at hcall
  linarith [le_abs_self B]

/-- **`linearFamily` is not reproduced by OS theories**: `S_1 2 1 = 1 + e⁻¹ ≠ 0`, while the
pin forces `S_1 2 ≡ 0`. -/
theorem linearFamily_not_hrep (d : ℕ) : ¬ familyReproducedByOSTheory d (linearFamily d) := by
  intro h
  have h1 := family_eq_trivialSchwinger_of_hrep d _ h 1 one_pos 2 (fun _ => 1)
  rw [trivialSchwingerFunction_pos (by norm_num)] at h1
  simp only [linearFamily, mul_one] at h1
  have := Real.exp_pos (-((1 : ℕ) : ℝ))
  linarith

end PhysProof.S1062ThermoHrep

/-! ## Kernel checks -/

#check @PhysProof.S1062ThermoHrep.family_eq_trivial_of_hrep
#check @PhysProof.S1062ThermoHrep.hdec_of_hrep
#check @PhysProof.S1062ThermoHrep.candidate_rq7_cluster_decomposition
#check @PhysProof.S1062ThermoHrep.candidate_rq7_temperedness
#check @PhysProof.S1062ThermoHrep.constructInfiniteVolumeLimit_exact_type
#check @PhysProof.S1062ThermoHrep.nonempty_limitData_iff

#print axioms PhysProof.S1062ThermoHrep.family_eq_trivial_of_hrep
#print axioms PhysProof.S1062ThermoHrep.family_eq_trivialSchwinger_of_hrep
#print axioms PhysProof.S1062ThermoHrep.familyReproduced_iff
#print axioms PhysProof.S1062ThermoHrep.hdec_of_hrep
#print axioms PhysProof.S1062ThermoHrep.HdecRQ7
#print axioms PhysProof.S1062ThermoHrep.hdecRQ7_of_hrep
#print axioms PhysProof.S1062ThermoHrep.tendsto_trivial_of_hrep
#print axioms PhysProof.S1062ThermoHrep.limUnder_eq_trivial_of_hrep
#print axioms PhysProof.S1062ThermoHrep.schwinger_limit_eq_trivial_of_hrep
#print axioms PhysProof.S1062ThermoHrep.schwingerLimitRQ7
#print axioms PhysProof.S1062ThermoHrep.schwingerLimitRQ7_eq_schwinger_limit
#print axioms PhysProof.S1062ThermoHrep.schwingerLimitRQ7_eq_trivial_of_hrep
#print axioms PhysProof.S1062ThermoHrep.ClusterConclusion
#print axioms PhysProof.S1062ThermoHrep.TemperednessConclusion
#print axioms PhysProof.S1062ThermoHrep.cluster_axiom_type_eq
#print axioms PhysProof.S1062ThermoHrep.temperedness_axiom_type_eq
#print axioms PhysProof.S1062ThermoHrep.trivial_clusterConclusion
#print axioms PhysProof.S1062ThermoHrep.trivial_temperednessConclusion
#print axioms PhysProof.S1062ThermoHrep.cluster_decomposition_exact_type
#print axioms PhysProof.S1062ThermoHrep.temperedness_exact_type
#print axioms PhysProof.S1062ThermoHrep.candidate_rq7_cluster_decomposition
#print axioms PhysProof.S1062ThermoHrep.candidate_rq7_temperedness
#print axioms PhysProof.S1062ThermoHrep.limitTheory_eq_trivial
#print axioms PhysProof.S1062ThermoHrep.nonempty_limitData_iff
#print axioms PhysProof.S1062ThermoHrep.nonempty_limitData_of_hrep
#print axioms PhysProof.S1062ThermoHrep.hrep_of_huniform
#print axioms PhysProof.S1062ThermoHrep.constructInfiniteVolumeLimit_exact_type
#print axioms PhysProof.S1062ThermoHrep.thermodynamic_limit_exists_unconditional_exact_type
#print axioms PhysProof.S1062ThermoHrep.thermodynamic_limit_preserves_OS_unconditional_exact_type
#print axioms PhysProof.S1062ThermoHrep.thermodynamic_limit_preserves_gap_unconditional_exact_type
#print axioms PhysProof.S1062ThermoHrep.candidate_rq7_constructInfiniteVolumeLimit
#print axioms PhysProof.S1062ThermoHrep.l1Weight
#print axioms PhysProof.S1062ThermoHrep.l1Weight_nonneg
#print axioms PhysProof.S1062ThermoHrep.floorFamily
#print axioms PhysProof.S1062ThermoHrep.floorFamily_hrep
#print axioms PhysProof.S1062ThermoHrep.floorFamily_hypotheses
#print axioms PhysProof.S1062ThermoHrep.constTwoFamily
#print axioms PhysProof.S1062ThermoHrep.constTwoFamily_not_hrep
#print axioms PhysProof.S1062ThermoHrep.constTwoFamily_hdec
#print axioms PhysProof.S1062ThermoHrep.constTwoFamily_hdecRQ7
#print axioms PhysProof.S1062ThermoHrep.schwinger_limit_constTwo
#print axioms PhysProof.S1062ThermoHrep.schwingerLimitRQ7_constTwo
#print axioms PhysProof.S1062ThermoHrep.not_clusterConclusion_constTwo
#print axioms PhysProof.S1062ThermoHrep.cluster_type_without_hrep_false
#print axioms PhysProof.S1062ThermoHrep.candidate_cluster_without_hrep_false
#print axioms PhysProof.S1062ThermoHrep.evalPt
#print axioms PhysProof.S1062ThermoHrep.evalFamily
#print axioms PhysProof.S1062ThermoHrep.evalFamily_not_hrep
#print axioms PhysProof.S1062ThermoHrep.evalFamily_hdec
#print axioms PhysProof.S1062ThermoHrep.evalFamily_hdecRQ7
#print axioms PhysProof.S1062ThermoHrep.schwinger_limit_eval
#print axioms PhysProof.S1062ThermoHrep.schwingerLimitRQ7_eval
#print axioms PhysProof.S1062ThermoHrep.recipTime
#print axioms PhysProof.S1062ThermoHrep.recipTime_supp
#print axioms PhysProof.S1062ThermoHrep.not_temperednessConclusion_eval
#print axioms PhysProof.S1062ThermoHrep.temperedness_type_without_hrep_false
#print axioms PhysProof.S1062ThermoHrep.candidate_temperedness_without_hrep_false
#print axioms PhysProof.S1062ThermoHrep.not_nonempty_limitData_constTwo
#print axioms PhysProof.S1062ThermoHrep.construct_type_without_huniform_false
#print axioms PhysProof.S1062ThermoHrep.candidate_construct_without_huniform_false
#print axioms PhysProof.S1062ThermoHrep.hdec_of_hrep_needs_nonneg_C
#print axioms PhysProof.S1062ThermoHrep.pin_needs_pos_volume

#print axioms PhysProof.S1062ThermoHrep.linearFamily
#print axioms PhysProof.S1062ThermoHrep.evalSeminorm
#print axioms PhysProof.S1062ThermoHrep.evalSeminorm_nonneg
#print axioms PhysProof.S1062ThermoHrep.evalSeminorm_smul
#print axioms PhysProof.S1062ThermoHrep.evalSeminorm_add_le
#print axioms PhysProof.S1062ThermoHrep.linearFamily_linear
#print axioms PhysProof.S1062ThermoHrep.linearFamily_diff
#print axioms PhysProof.S1062ThermoHrep.exp_gap_nonneg
#print axioms PhysProof.S1062ThermoHrep.linearFamily_hdecRQ7
#print axioms PhysProof.S1062ThermoHrep.linearFamily_not_const
#print axioms PhysProof.S1062ThermoHrep.linearFamily_not_hdec
#print axioms PhysProof.S1062ThermoHrep.linearFamily_not_hrep
-- Baseline for contrast: the in-tree consumer rests on the two project axioms.
#print axioms PhysProof.Constructive.constructInfiniteVolumeLimit

assert_pure_kernel PhysProof.S1062ThermoHrep.family_eq_trivial_of_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.family_eq_trivialSchwinger_of_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.familyReproduced_iff
assert_pure_kernel PhysProof.S1062ThermoHrep.hdec_of_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.HdecRQ7
assert_pure_kernel PhysProof.S1062ThermoHrep.hdecRQ7_of_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.tendsto_trivial_of_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.limUnder_eq_trivial_of_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.schwinger_limit_eq_trivial_of_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.schwingerLimitRQ7
assert_pure_kernel PhysProof.S1062ThermoHrep.schwingerLimitRQ7_eq_schwinger_limit
assert_pure_kernel PhysProof.S1062ThermoHrep.schwingerLimitRQ7_eq_trivial_of_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.ClusterConclusion
assert_pure_kernel PhysProof.S1062ThermoHrep.TemperednessConclusion
assert_pure_kernel PhysProof.S1062ThermoHrep.cluster_axiom_type_eq
assert_pure_kernel PhysProof.S1062ThermoHrep.temperedness_axiom_type_eq
assert_pure_kernel PhysProof.S1062ThermoHrep.trivial_clusterConclusion
assert_pure_kernel PhysProof.S1062ThermoHrep.trivial_temperednessConclusion
assert_pure_kernel PhysProof.S1062ThermoHrep.cluster_decomposition_exact_type
assert_pure_kernel PhysProof.S1062ThermoHrep.temperedness_exact_type
assert_pure_kernel PhysProof.S1062ThermoHrep.candidate_rq7_cluster_decomposition
assert_pure_kernel PhysProof.S1062ThermoHrep.candidate_rq7_temperedness
assert_pure_kernel PhysProof.S1062ThermoHrep.limitTheory_eq_trivial
assert_pure_kernel PhysProof.S1062ThermoHrep.nonempty_limitData_iff
assert_pure_kernel PhysProof.S1062ThermoHrep.nonempty_limitData_of_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.hrep_of_huniform
assert_pure_kernel PhysProof.S1062ThermoHrep.constructInfiniteVolumeLimit_exact_type
assert_pure_kernel PhysProof.S1062ThermoHrep.thermodynamic_limit_exists_unconditional_exact_type
assert_pure_kernel PhysProof.S1062ThermoHrep.thermodynamic_limit_preserves_OS_unconditional_exact_type
assert_pure_kernel PhysProof.S1062ThermoHrep.thermodynamic_limit_preserves_gap_unconditional_exact_type
assert_pure_kernel PhysProof.S1062ThermoHrep.candidate_rq7_constructInfiniteVolumeLimit
assert_pure_kernel PhysProof.S1062ThermoHrep.l1Weight
assert_pure_kernel PhysProof.S1062ThermoHrep.l1Weight_nonneg
assert_pure_kernel PhysProof.S1062ThermoHrep.floorFamily
assert_pure_kernel PhysProof.S1062ThermoHrep.floorFamily_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.floorFamily_hypotheses
assert_pure_kernel PhysProof.S1062ThermoHrep.constTwoFamily
assert_pure_kernel PhysProof.S1062ThermoHrep.constTwoFamily_not_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.constTwoFamily_hdec
assert_pure_kernel PhysProof.S1062ThermoHrep.constTwoFamily_hdecRQ7
assert_pure_kernel PhysProof.S1062ThermoHrep.schwinger_limit_constTwo
assert_pure_kernel PhysProof.S1062ThermoHrep.schwingerLimitRQ7_constTwo
assert_pure_kernel PhysProof.S1062ThermoHrep.not_clusterConclusion_constTwo
assert_pure_kernel PhysProof.S1062ThermoHrep.cluster_type_without_hrep_false
assert_pure_kernel PhysProof.S1062ThermoHrep.candidate_cluster_without_hrep_false
assert_pure_kernel PhysProof.S1062ThermoHrep.evalPt
assert_pure_kernel PhysProof.S1062ThermoHrep.evalFamily
assert_pure_kernel PhysProof.S1062ThermoHrep.evalFamily_not_hrep
assert_pure_kernel PhysProof.S1062ThermoHrep.evalFamily_hdec
assert_pure_kernel PhysProof.S1062ThermoHrep.evalFamily_hdecRQ7
assert_pure_kernel PhysProof.S1062ThermoHrep.schwinger_limit_eval
assert_pure_kernel PhysProof.S1062ThermoHrep.schwingerLimitRQ7_eval
assert_pure_kernel PhysProof.S1062ThermoHrep.recipTime
assert_pure_kernel PhysProof.S1062ThermoHrep.recipTime_supp
assert_pure_kernel PhysProof.S1062ThermoHrep.not_temperednessConclusion_eval
assert_pure_kernel PhysProof.S1062ThermoHrep.temperedness_type_without_hrep_false
assert_pure_kernel PhysProof.S1062ThermoHrep.candidate_temperedness_without_hrep_false
assert_pure_kernel PhysProof.S1062ThermoHrep.not_nonempty_limitData_constTwo
assert_pure_kernel PhysProof.S1062ThermoHrep.construct_type_without_huniform_false
assert_pure_kernel PhysProof.S1062ThermoHrep.candidate_construct_without_huniform_false
assert_pure_kernel PhysProof.S1062ThermoHrep.hdec_of_hrep_needs_nonneg_C
assert_pure_kernel PhysProof.S1062ThermoHrep.pin_needs_pos_volume
assert_pure_kernel PhysProof.S1062ThermoHrep.linearFamily
assert_pure_kernel PhysProof.S1062ThermoHrep.evalSeminorm
assert_pure_kernel PhysProof.S1062ThermoHrep.evalSeminorm_nonneg
assert_pure_kernel PhysProof.S1062ThermoHrep.evalSeminorm_smul
assert_pure_kernel PhysProof.S1062ThermoHrep.evalSeminorm_add_le
assert_pure_kernel PhysProof.S1062ThermoHrep.linearFamily_linear
assert_pure_kernel PhysProof.S1062ThermoHrep.linearFamily_diff
assert_pure_kernel PhysProof.S1062ThermoHrep.exp_gap_nonneg
assert_pure_kernel PhysProof.S1062ThermoHrep.linearFamily_hdecRQ7
assert_pure_kernel PhysProof.S1062ThermoHrep.linearFamily_not_const
assert_pure_kernel PhysProof.S1062ThermoHrep.linearFamily_not_hdec
assert_pure_kernel PhysProof.S1062ThermoHrep.linearFamily_not_hrep
