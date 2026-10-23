/- @dashboard
id: empirical_discharge
label: Empirical Discharge -- the positive direction, honestly
phase: 10
difficulty: medium
blocks:
blockedBy: testable_prediction, falsifiability
desc: The missing dual of Measurement.falsifies. The validation scaffold's only inference rule is modus tollens (experiment -> refutation); nothing lets a datum DISCHARGE a claim. This module supplies the sound positive direction and, more importantly, the criterion that separates it from conditional-form smuggling.
relevance: Measurement.value and .uncertainty are RATIONAL, so interval containment against a concrete theoretical window is a DECIDABLE arithmetic fact. When decide/norm_num closes it, the resulting theorem is unconditional, hypothesis-free and axiom-free: the citation carries the empirical warrant and the kernel carries the inference. 208 theorems in the repo already do exactly this; none of them was typed as a discharge or stated a criterion.
diffRationale: One decidable rational band predicate with an exact iff-bridge to the existing real-valued consistentWith, an enclosure lemma for irrational theory edges, and a certificate structure whose four anti-degeneracy fields are the actual content. No new axioms; pure-kernel guarded.
ref: docs/AXIOM-LEDGER.md section 4; docs/VALIDATION-AS-PROOF.md; Popper (1959)
url: https://physproof.thisness.us/validation-as-proof
links:
  - Validation as Proof (methodology paper) | /validation-as-proof | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
Every inference rule the validation scaffold exports is negative. Measurement.falsifies,
Measurement.falsifies' and TestablePrediction.falsify are all literally `mt hTheory
hViolation`: given that a theory predicts consistency and that the datum is inconsistent,
conclude the theory is false. There is no dual. Nothing in Validation/ takes a measurement
and returns a proof of anything except a negation. That is Popper, and it is correct as far
as it goes -- experiment cannot DERIVE a theorem, and the naive positive version is worse
than useless: postulating "the measured value is X" ADDS an axiom rather than removing one,
and is exactly the conditional-form pattern the project's own detector flags as
specification-not-proof.

But there is a sound positive direction, and it turns on a fact about the types.
Measurement.value and Measurement.uncertainty are RATIONAL, because every instrument has
finite precision. So the containment of a rational literal interval inside a concrete
theoretical window is a DECIDABLE arithmetic fact, and when `decide` or `norm_num` closes
it the resulting theorem is unconditional, hypothesis-free, and adds no axiom. The citation
carries the empirical warrant; the kernel carries the inference. The repository already
does this in at least 208 places -- physproof_A4_empirical over nine PDG/CODATA measurements,
gw150914_final_area_exceeds_initial_sum over three cited black-hole masses -- without the
pattern ever being named, typed, or given a criterion.

The criterion is the point of this module, and one design decision carries it. `claim` is
indexed by the observable's RATIONAL VALUE, not a bare Prop. With a bare Prop the derivation
field would be provably equivalent to the claim itself (a nonempty window plus a
value-independent conclusion collapses) and the certificate would be pure decoration. Indexed,
the theory side must produce the claim for EVERY value in the window, which is real content
that the data cannot supply. Three further fields exclude the remaining degeneracies:
refutable rules out claim = True, notTheWindow rules out claim = the window itself, and
discriminating rules out a window so wide that any datum would clear it. What is deliberately
NOT claimed: a discharge is not a derivation of physics from data, the window still comes
from theory, and a certificate is only as good as the derivation field inside it.
-/

/- PLAIN
A lab notebook can prove a bridge is unsafe -- one measurement outside tolerance settles it.
It cannot prove a bridge is safe; that takes the engineering. But there is a real middle
case, and it is the useful one: the engineer works out in advance that ANY beam between
4.0 and 4.5 cm carries the load, and the notebook records a beam of 4.21 +- 0.02 cm from a
calibrated instrument with a serial number. Now "this bridge carries the load" needs no
further assumption -- the arithmetic 4.19 to 4.23 sitting inside 4.0 to 4.5 is something
you check by hand, and the engineering did the rest. The trick is that the engineer had to
commit to the whole range BEFORE seeing the measurement, and had to name a beam width that
would have failed. An engineer who says "any beam whatsoever carries the load" has told you
nothing, and this module refuses to accept that certificate.
confidence: 87
breaks: the bridge analogy makes the theory side sound like a safety margin chosen for
comfort, whereas the derivation field is a proof obligation over every rational in the
window; and "check by hand" understates that the kernel does it, which is precisely what
makes the result carry no axiom.
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# Empirical Discharge

The dual of `Measurement.falsifies`, with the honesty criterion that makes it
not-fraud. See `docs/AXIOM-LEDGER.md` §4.
-/

namespace PhysProof

/-! ## Layer 1 — the decidable rational band -/

/-- The datum's `k`-sigma interval sits inside the rational window `[lo, hi]`.

    Everything here is `ℚ`, so this is `Decidable` — `by decide` and `by norm_num`
    both close it. `k` is explicit so that 1σ is not silently hard-wired. -/
def Measurement.withinBandQ (m : Measurement) (k lo hi : ℚ) : Prop :=
  lo ≤ m.value - k * m.uncertainty ∧ m.value + k * m.uncertainty ≤ hi

instance (m : Measurement) (k lo hi : ℚ) : Decidable (m.withinBandQ k lo hi) := by
  unfold Measurement.withinBandQ; infer_instance

/-- **Exact bridge to the existing real-valued predicate.** An `iff`, not a
    one-way lemma, so the ℚ layer is a reformulation of `consistentWith` and
    never a weakening of it. -/
theorem Measurement.withinBandQ_one_iff (m : Measurement) (lo hi : ℚ) :
    m.withinBandQ 1 lo hi ↔ m.consistentWith (Set.Icc (lo : ℝ) (hi : ℝ)) := by
  rw [Measurement.consistentWith_Icc_iff, Measurement.withinBandQ]
  constructor
  · rintro ⟨h1, h2⟩
    constructor
    · have : ((lo : ℚ) : ℝ) ≤ ((m.value - 1 * m.uncertainty : ℚ) : ℝ) := by exact_mod_cast h1
      push_cast at this; linarith
    · have : ((m.value + 1 * m.uncertainty : ℚ) : ℝ) ≤ ((hi : ℚ) : ℝ) := by exact_mod_cast h2
      push_cast at this; linarith
  · rintro ⟨h1, h2⟩
    constructor
    · have : ((lo : ℚ) : ℝ) ≤ ((m.value - 1 * m.uncertainty : ℚ) : ℝ) := by push_cast; linarith
      exact_mod_cast this
    · have : ((m.value + 1 * m.uncertainty : ℚ) : ℝ) ≤ ((hi : ℚ) : ℝ) := by push_cast; linarith
      exact_mod_cast this

/-- **Irrational theory edges.** Live claims bound by `2√2`, `ln 2`, `1/√2`, `π/2`
    cannot have rational endpoints. Route them through a rational *enclosure* that
    must itself be PROVED (`hL`, `hH`), never asserted. -/
theorem Measurement.consistentWith_of_withinBandQ_enclosure
    (m : Measurement) (lo hi : ℚ) {L H : ℝ}
    (hL : L ≤ (lo : ℝ)) (hH : (hi : ℝ) ≤ H)
    (h : m.withinBandQ 1 lo hi) : m.consistentWith (Set.Icc L H) :=
  Measurement.consistentWith_mono
    ((m.withinBandQ_one_iff lo hi).mp h) (Set.Icc_subset_Icc hL hH)

/-! ## Layer 2 — the certificate -/

/-- **An empirical discharge certificate for `claim`.**

    `claim` is indexed by the observable's rational value. That is the load-bearing
    design decision: with a bare `Prop`, `derivation` would be provably equivalent
    to `claim` itself and the whole certificate would be decoration.

    The theory side (`lo`, `hi`, `derivation`, `refutable`, `notTheWindow`) is
    stated with `datum` OUT of scope, so the window cannot be drawn around the
    answer. The data side is decidable over `ℚ` and `String`. -/
structure EmpiricalDischarge (claim : ℚ → Prop) where
  /-- Lower edge of the theory-side window, fixed before any datum is consulted. -/
  lo : ℚ
  /-- Upper edge of the theory-side window, fixed before any datum is consulted. -/
  hi : ℚ
  /-- The real content: the claim holds for EVERY rational in the window. -/
  derivation : ∀ q : ℚ, lo ≤ q → q ≤ hi → claim q
  /-- Excludes `claim = True`. -/
  refutable : ∃ q : ℚ, ¬ claim q
  /-- Excludes `claim = the window itself` — a tautology dressed as a prediction. -/
  notTheWindow : ∃ q : ℚ, (q < lo ∨ hi < q) ∧ claim q
  /-- The published datum. -/
  datum : Measurement
  /-- It is cited. -/
  cited : datum.doi ≠ ""
  /-- It has resolving power. -/
  resolved : 0 < datum.uncertainty
  /-- Its 1σ interval lies in the window — decidable, closed by `decide`/`norm_num`. -/
  evidence : datum.withinBandQ 1 lo hi
  /-- The window is not arbitrarily wide relative to the error bar. -/
  slackFactor : ℚ
  discriminating : hi - lo ≤ slackFactor * (2 * datum.uncertainty)

namespace EmpiricalDischarge

variable {claim : ℚ → Prop} (c : EmpiricalDischarge claim)

/-- **The discharge.** The claim holds at the measured value — unconditionally.
    No hypothesis, no axiom: the derivation supplied the mathematics and the
    kernel checked the arithmetic. The citation is what carries the empirical
    warrant, and it is metadata, not a premise. -/
theorem discharge : claim c.datum.value := by
  obtain ⟨h1, h2⟩ := c.evidence
  have hu : (0 : ℚ) ≤ c.datum.uncertainty := c.datum.uncertainty_nonneg
  exact c.derivation c.datum.value (by linarith) (by linarith)

/-- The certificate's claim is genuinely refutable — it is not `True` in disguise. -/
theorem not_vacuous (c : EmpiricalDischarge claim) : ∃ q : ℚ, ¬ claim q := c.refutable

/-- **The falsifier companion, mandatory by construction.** A measurement whose
    interval escapes the window refutes any theory that predicted consistency
    with it. This is `Measurement.falsifies`, i.e. modus tollens, re-exposed so
    that every discharge ships beside the thing that could undo it. -/
theorem falsifier {T : Prop}
    (hTheory : T → c.datum.consistentWith (Set.Icc (c.lo : ℝ) (c.hi : ℝ)))
    (hViolation : ¬ c.datum.consistentWith (Set.Icc (c.lo : ℝ) (c.hi : ℝ))) : ¬ T :=
  Measurement.falsifies hTheory hViolation

end EmpiricalDischarge

/-! ## Type checks and a worked instance -/

#check @Measurement.withinBandQ
#check @Measurement.withinBandQ_one_iff
#check @Measurement.consistentWith_of_withinBandQ_enclosure
#check @EmpiricalDischarge.discharge
#check @EmpiricalDischarge.falsifier

/-- A datum standing in for the shape of a real one: value 2.42 ± 0.20. -/
def demoMeasurement : Measurement where
  experimentName := "EmpiricalDischarge worked-instance fixture (not a datum)"
  source := "PhysProof docs/AXIOM-LEDGER.md §4"
  doi := "10.0000/physproof.empirical-discharge.demo"
  year := 2026
  value := 242 / 100
  uncertainty := 20 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The evidence field really is closed by rational arithmetic alone. -/
example : demoMeasurement.withinBandQ 1 2 3 := by
  unfold Measurement.withinBandQ demoMeasurement; norm_num

/-- A full certificate. `claim q := 2 ≤ q` — refutable (`q = 0` fails), not the
    window (`q = 10` satisfies it and lies outside `[2,3]`), and discharged at the
    measured value with no hypothesis. -/
def demoCertificate : EmpiricalDischarge (fun q : ℚ => 2 ≤ q) where
  lo := 2
  hi := 3
  derivation := fun _ hlo _ => hlo
  refutable := ⟨0, by norm_num⟩
  notTheWindow := ⟨10, Or.inr (by norm_num), by norm_num⟩
  datum := demoMeasurement
  cited := by unfold demoMeasurement; simp
  resolved := by unfold demoMeasurement; norm_num
  evidence := by unfold Measurement.withinBandQ demoMeasurement; norm_num
  slackFactor := 3
  discriminating := by unfold demoMeasurement; norm_num

/-- The payoff, stated so it can be read off: an unconditional, hypothesis-free
    fact about a cited measurement. -/
example : (2 : ℚ) ≤ demoMeasurement.value := demoCertificate.discharge

/-! ### Derived empirical discharge and k-sigma enclosure links -/

/-- **EmpiricalDischarge certificate matches derived interval consistency and endpoint claims.**
    Every `c : EmpiricalDischarge claim` simultaneously certifies real-interval
    consistency `c.datum.consistentWith (Set.Icc (c.lo : ℝ) (c.hi : ℝ))`,
    discharges `claim` at the central value and both 1σ endpoints
    `c.datum.value ± c.datum.uncertainty`, and enforces the positive-slack
    window width bound `2 * c.datum.uncertainty ≤ c.hi - c.lo`. -/
theorem empirical_discharge_window_consistency_matches_derived
    {claim : ℚ → Prop} (c : EmpiricalDischarge claim) :
    c.datum.consistentWith (Set.Icc (c.lo : ℝ) (c.hi : ℝ)) ∧
    claim c.datum.value ∧
    claim (c.datum.value - c.datum.uncertainty) ∧
    claim (c.datum.value + c.datum.uncertainty) ∧
    2 * c.datum.uncertainty ≤ c.hi - c.lo := by
  have hband := c.evidence
  have hcons : c.datum.consistentWith (Set.Icc (c.lo : ℝ) (c.hi : ℝ)) :=
    (c.datum.withinBandQ_one_iff c.lo c.hi).mp hband
  unfold Measurement.withinBandQ at hband
  have hunc : (0 : ℚ) ≤ c.datum.uncertainty := c.datum.uncertainty_nonneg
  refine ⟨hcons, c.discharge,
    c.derivation _ (by linarith [hband.1]) (by linarith [hband.2]),
    c.derivation _ (by linarith [hband.1]) (by linarith [hband.2]),
    by linarith [hband.1, hband.2]⟩

/-- **k-sigma rational enclosure monotonicity matches derived 1-sigma consistency.**
    If a measurement `m` lies within a rational window `[lo, hi]` at confidence
    multiplier `k₂` where `1 ≤ k₁ ≤ k₂`, it also lies within `[lo, hi]` at
    multiplier `k₁` and satisfies `m.consistentWith (Set.Icc (lo : ℝ) (hi : ℝ))`. -/
theorem empirical_discharge_k_sigma_monotonicity_matches_derived
    (m : Measurement) {k₁ k₂ lo hi : ℚ}
    (hk₁ : 1 ≤ k₁) (hk₁₂ : k₁ ≤ k₂) (hband : m.withinBandQ k₂ lo hi) :
    m.withinBandQ k₁ lo hi ∧ m.consistentWith (Set.Icc (lo : ℝ) (hi : ℝ)) := by
  have hsub : m.withinBandQ k₁ lo hi := by
    unfold Measurement.withinBandQ at hband ⊢
    have hle : k₁ * m.uncertainty ≤ k₂ * m.uncertainty :=
      mul_le_mul_of_nonneg_right hk₁₂ m.uncertainty_nonneg
    exact ⟨by linarith [hband.1], by linarith [hband.2]⟩
  have hsub1 : m.withinBandQ 1 lo hi := by
    unfold Measurement.withinBandQ at hsub ⊢
    have hle1 : 1 * m.uncertainty ≤ k₁ * m.uncertainty :=
      mul_le_mul_of_nonneg_right hk₁ m.uncertainty_nonneg
    exact ⟨by linarith [hsub.1], by linarith [hsub.2]⟩
  exact ⟨hsub, (m.withinBandQ_one_iff lo hi).mp hsub1⟩

/-- **Demo certificate matches derived rational endpoints and slack ratio.**
    Connects the derived 1σ interval `[111/50, 131/50]` and slack ratio
    `(hi - lo) / (2 * uncertainty) = 5/2` of `demoCertificate` to its
    real-interval consistency and unconditional claim discharge `(2 : ℚ) ≤ demoMeasurement.value`. -/
theorem empirical_discharge_demo_certificate_matches_derived :
    demoMeasurement.value - demoMeasurement.uncertainty = 111 / 50 ∧
    demoMeasurement.value + demoMeasurement.uncertainty = 131 / 50 ∧
    (demoCertificate.hi - demoCertificate.lo) / (2 * demoMeasurement.uncertainty) = 5 / 2 ∧
    demoMeasurement.consistentWith (Set.Icc (2 : ℝ) 3) ∧
    (2 : ℚ) ≤ demoMeasurement.value :=
  ⟨by unfold demoMeasurement; norm_num,
   by unfold demoMeasurement; norm_num,
   by unfold demoCertificate demoMeasurement; norm_num,
   (demoMeasurement.withinBandQ_one_iff 2 3).mp demoCertificate.evidence,
   demoCertificate.discharge⟩

/-- **Rational window widening and real enclosure composition match derived k-sigma bounds.**
    Whenever `m.withinBandQ k lo hi` holds with `1 ≤ k` and a rational outer window
    satisfies `lo' ≤ lo` and `hi ≤ hi'`, `m` also satisfies `m.withinBandQ k lo' hi'`,
    `m.withinBandQ 1 lo' hi'`, and `m.consistentWith (Set.Icc L H)` for any real
    enclosure `L ≤ (lo' : ℝ)` and `(hi' : ℝ) ≤ H`. -/
theorem empirical_discharge_enclosure_monotonicity_matches_derived
    (m : Measurement) {k lo hi lo' hi' : ℚ} {L H : ℝ}
    (hk : 1 ≤ k) (hlo : lo' ≤ lo) (hhi : hi ≤ hi')
    (hL : L ≤ (lo' : ℝ)) (hH : (hi' : ℝ) ≤ H)
    (hband : m.withinBandQ k lo hi) :
    m.withinBandQ k lo' hi' ∧
    m.withinBandQ 1 lo' hi' ∧
    m.consistentWith (Set.Icc L H) := by
  have hk' : m.withinBandQ k lo' hi' := by
    unfold Measurement.withinBandQ at hband ⊢
    exact ⟨by linarith [hband.1], by linarith [hband.2]⟩
  have h1' : m.withinBandQ 1 lo' hi' :=
    (empirical_discharge_k_sigma_monotonicity_matches_derived m le_rfl hk hk').1
  exact ⟨hk', h1', Measurement.consistentWith_of_withinBandQ_enclosure m lo' hi' hL hH h1'⟩

/-- **Demo certificate critical k-sigma threshold and discriminating slack margin match derived values.**
    Verifies that `demoMeasurement` remains inside `[2, 3]` up to the exact critical
    multiplier `k = 21/10` (`2.1σ`, where `value - k * uncertainty = 2`), fails at `k = 3`,
    and satisfies the `demoCertificate` discriminating slack bound with exact margin `1/5`. -/
theorem empirical_discharge_demo_critical_sigma_matches_derived :
    demoMeasurement.value - (21 / 10) * demoMeasurement.uncertainty = 2 ∧
    demoMeasurement.withinBandQ (21 / 10) 2 3 ∧
    ¬ demoMeasurement.withinBandQ 3 2 3 ∧
    demoCertificate.slackFactor * (2 * demoMeasurement.uncertainty) -
      (demoCertificate.hi - demoCertificate.lo) = 1 / 5 := by
  refine ⟨by unfold demoMeasurement; norm_num,
          by unfold Measurement.withinBandQ demoMeasurement; norm_num,
          by unfold Measurement.withinBandQ demoMeasurement; norm_num,
          by unfold demoCertificate demoMeasurement; norm_num⟩

/-- **Certificate slack-factor lower bound and demo 2-sigma enclosure match derived endpoints.**
    Proves that every `c : EmpiricalDischarge claim` satisfies `0 < c.hi - c.lo` and
    `1 ≤ c.slackFactor` (since its resolved 1σ interval sits inside `[c.lo, c.hi]`),
    and that `demoMeasurement` has 2σ endpoints `101/50` (`2.02`) and `141/50` (`2.82`)
    with `demoMeasurement.withinBandQ 2 2 3`. -/
theorem empirical_discharge_slack_lower_bound_and_2sigma_demo_matches_derived :
    (∀ {claim : ℚ → Prop} (c : EmpiricalDischarge claim),
      0 < c.hi - c.lo ∧ 1 ≤ c.slackFactor) ∧
    demoMeasurement.value - 2 * demoMeasurement.uncertainty = 101 / 50 ∧
    demoMeasurement.value + 2 * demoMeasurement.uncertainty = 141 / 50 ∧
    demoMeasurement.withinBandQ 2 2 3 := by
  refine ⟨?_,
          by unfold demoMeasurement; norm_num,
          by unfold demoMeasurement; norm_num,
          by unfold Measurement.withinBandQ demoMeasurement; norm_num⟩
  intro claim c
  have hband := c.evidence
  unfold Measurement.withinBandQ at hband
  have hpos : 0 < 2 * c.datum.uncertainty := by linarith [c.resolved]
  have hle : 1 * (2 * c.datum.uncertainty) ≤ c.slackFactor * (2 * c.datum.uncertainty) := by
    linarith [hband.1, hband.2, c.discriminating]
  exact ⟨by linarith [hband.1, hband.2, c.resolved], le_of_mul_le_mul_right hle hpos⟩

/-- **Convex 1-sigma claim interpolation, upper critical sigma, and anti-degeneracy witnesses match derived bounds.**
    For every `c : EmpiricalDischarge claim` and `t ∈ [0, 1]`, the convex combination
    `(1 - t) * (c.datum.value - c.datum.uncertainty) + t * (c.datum.value + c.datum.uncertainty)`
    satisfies `claim`; for `demoCertificate`, the upper critical multiplier `k = 29/10`
    hits the upper edge `3` (`value + (29/10) * uncertainty = 3`) while escaping the
    lower edge (`¬ demoMeasurement.withinBandQ (29/10) 2 3`), alongside
    `demoCertificate.not_vacuous` and `demoCertificate.notTheWindow`. -/
theorem empirical_discharge_convex_claim_and_antidegeneracy_matches_derived :
    (∀ {claim : ℚ → Prop} (c : EmpiricalDischarge claim) (t : ℚ),
      0 ≤ t → t ≤ 1 →
      claim ((1 - t) * (c.datum.value - c.datum.uncertainty) +
             t * (c.datum.value + c.datum.uncertainty))) ∧
    demoMeasurement.value + (29 / 10) * demoMeasurement.uncertainty = 3 ∧
    ¬ demoMeasurement.withinBandQ (29 / 10) 2 3 ∧
    (∃ q : ℚ, ¬ (2 ≤ q)) ∧
    (∃ q : ℚ, (q < demoCertificate.lo ∨ demoCertificate.hi < q) ∧ 2 ≤ q) := by
  refine ⟨?_,
          by unfold demoMeasurement; norm_num,
          by unfold Measurement.withinBandQ demoMeasurement; norm_num,
          demoCertificate.not_vacuous,
          demoCertificate.notTheWindow⟩
  intro claim c t ht0 ht1
  have hband := c.evidence
  unfold Measurement.withinBandQ at hband
  have hu : (0 : ℚ) ≤ c.datum.uncertainty := c.datum.uncertainty_nonneg
  have hlo_t : 0 ≤ t * (2 * c.datum.uncertainty) := mul_nonneg ht0 (by linarith)
  have hhi_t : 0 ≤ (1 - t) * (2 * c.datum.uncertainty) := mul_nonneg (by linarith) (by linarith)
  have hid1 : (1 - t) * (c.datum.value - c.datum.uncertainty) +
      t * (c.datum.value + c.datum.uncertainty) =
      (c.datum.value - c.datum.uncertainty) + t * (2 * c.datum.uncertainty) := by ring
  have hid2 : (1 - t) * (c.datum.value - c.datum.uncertainty) +
      t * (c.datum.value + c.datum.uncertainty) =
      (c.datum.value + c.datum.uncertainty) - (1 - t) * (2 * c.datum.uncertainty) := by ring
  exact c.derivation _ (by linarith [hband.1, hlo_t, hid1]) (by linarith [hband.2, hhi_t, hid2])

/-- **Symmetric 1-sigma band margins and demo certificate lower/upper slacks match derived bounds.**
    Proves that `m.withinBandQ k lo hi` is equivalent to nonnegativity of both endpoint
    margins `(m.value - lo) - k * m.uncertainty` and `(hi - m.value) - k * m.uncertainty`,
    that every `c : EmpiricalDischarge claim` has central distances `c.datum.uncertainty ≤ c.datum.value - c.lo`
    and `c.datum.uncertainty ≤ c.hi - c.datum.value`, and that `demoCertificate` has exact 1σ
    lower slack `11/50`, upper slack `19/50`, and combined slack `3/5`. -/
theorem empirical_discharge_symmetric_margin_and_demo_slacks_matches_derived :
    (∀ (m : Measurement) (k lo hi : ℚ),
      m.withinBandQ k lo hi ↔
        0 ≤ (m.value - lo) - k * m.uncertainty ∧
        0 ≤ (hi - m.value) - k * m.uncertainty) ∧
    (∀ {claim : ℚ → Prop} (c : EmpiricalDischarge claim),
      c.datum.uncertainty ≤ c.datum.value - c.lo ∧
      c.datum.uncertainty ≤ c.hi - c.datum.value) ∧
    (demoMeasurement.value - demoCertificate.lo) - demoMeasurement.uncertainty = 11 / 50 ∧
    (demoCertificate.hi - demoMeasurement.value) - demoMeasurement.uncertainty = 19 / 50 ∧
    (demoCertificate.hi - demoCertificate.lo) - 2 * demoMeasurement.uncertainty = 3 / 5 := by
  refine ⟨?_, ?_,
          by unfold demoCertificate demoMeasurement; norm_num,
          by unfold demoCertificate demoMeasurement; norm_num,
          by unfold demoCertificate demoMeasurement; norm_num⟩
  · intro m k lo hi
    unfold Measurement.withinBandQ
    constructor <;> rintro ⟨h1, h2⟩ <;> exact ⟨by linarith, by linarith⟩
  · intro claim c
    have h := c.evidence
    unfold Measurement.withinBandQ at h
    exact ⟨by linarith [h.1], by linarith [h.2]⟩

/-- **Window midpoint claim satisfaction and falsifier exterior exclusion match derived structure.**
    Proves that for every `c : EmpiricalDischarge claim`, the window midpoint `(c.lo + c.hi) / 2`
    lies strictly inside `(c.lo, c.hi)` and satisfies `claim ((c.lo + c.hi) / 2)`, that any
    falsifier `q` with `¬ claim q` lies strictly outside `[c.lo, c.hi]`, and that for
    `demoCertificate` the midpoint `5/2` lies inside the 1σ interval of `demoMeasurement`. -/
theorem empirical_discharge_midpoint_claim_and_falsifier_window_exclusion_matches_derived :
    (∀ {claim : ℚ → Prop} (c : EmpiricalDischarge claim),
      c.lo < (c.lo + c.hi) / 2 ∧
      (c.lo + c.hi) / 2 < c.hi ∧
      claim ((c.lo + c.hi) / 2)) ∧
    (∀ {claim : ℚ → Prop} (c : EmpiricalDischarge claim) (q : ℚ),
      ¬ claim q → q < c.lo ∨ c.hi < q) ∧
    (demoCertificate.lo + demoCertificate.hi) / 2 = 5 / 2 ∧
    demoMeasurement.value - demoMeasurement.uncertainty ≤ 5 / 2 ∧
    5 / 2 ≤ demoMeasurement.value + demoMeasurement.uncertainty := by
  refine ⟨?_, ?_,
          by unfold demoCertificate; norm_num,
          by unfold demoMeasurement; norm_num,
          by unfold demoMeasurement; norm_num⟩
  · intro claim c
    have hband := c.evidence
    unfold Measurement.withinBandQ at hband
    have hpos := c.resolved
    refine ⟨by linarith [hband.1, hband.2, hpos],
            by linarith [hband.1, hband.2, hpos],
            c.derivation _ (by linarith [hband.1, hband.2, hpos])
              (by linarith [hband.1, hband.2, hpos])⟩
  · intro claim c q hnq
    by_contra h
    rcases not_or.mp h with ⟨h1, h2⟩
    exact hnq (c.derivation q (le_of_not_gt h1) (le_of_not_gt h2))

/-- **Quartile interior points `(3 lo + hi)/4` and `(lo + 3 hi)/4`, minimum `2σ` window span, and `k = 2.1` vs `2.2` threshold on `demoCertificate` match derived discharge laws.**
    Proves that for any `EmpiricalDischarge claim`, the quartile interior points
    `(3 * c.lo + c.hi) / 4` and `(c.lo + 3 * c.hi) / 4` lie strictly inside `(c.lo, c.hi)`
    and satisfy `claim`, that `2 * c.datum.uncertainty ≤ c.hi - c.lo`, and that on
    `demoMeasurement` (`2.42 ± 0.20`) inside `[2, 3]` the `2.1σ` band fits (`[2.00, 2.84] ⊆ [2, 3]`)
    whereas the `2.2σ` band overflows (`2.42 - 0.44 = 1.98 < 2`). -/
theorem empirical_discharge_s998_three_fourth_convex_claim_and_window_span_matches_derived :
    (∀ (claim : ℚ → Prop) (c : EmpiricalDischarge claim),
      c.lo < (3 * c.lo + c.hi) / 4 ∧
      (c.lo + 3 * c.hi) / 4 < c.hi ∧
      claim ((3 * c.lo + c.hi) / 4) ∧
      claim ((c.lo + 3 * c.hi) / 4)) ∧
    (∀ (claim : ℚ → Prop) (c : EmpiricalDischarge claim),
      2 * c.datum.uncertainty ≤ c.hi - c.lo) ∧
    demoMeasurement.withinBandQ (21 / 10) demoCertificate.lo demoCertificate.hi ∧
    ¬ demoMeasurement.withinBandQ (22 / 10) demoCertificate.lo demoCertificate.hi ∧
    (2 : ℚ) ≤ demoMeasurement.value := by
  refine ⟨?_, ?_,
          by unfold demoMeasurement demoCertificate Measurement.withinBandQ; norm_num,
          by unfold demoMeasurement demoCertificate Measurement.withinBandQ; norm_num,
          demoCertificate.discharge⟩
  · intro claim c
    have hband := c.evidence
    unfold Measurement.withinBandQ at hband
    have hpos := c.resolved
    refine ⟨by linarith [hband.1, hband.2, hpos],
            by linarith [hband.1, hband.2, hpos],
            c.derivation _ (by linarith [hband.1, hband.2, hpos])
              (by linarith [hband.1, hband.2, hpos]),
            c.derivation _ (by linarith [hband.1, hband.2, hpos])
              (by linarith [hband.1, hband.2, hpos])⟩
  · intro claim c
    have hband := c.evidence
    unfold Measurement.withinBandQ at hband
    linarith [hband.1, hband.2]

/-- **Outward window-dilation invariance of `withinBandQ`, slack-excess upper bound, and `demoCertificate` excess width (`3/5`) match derived bounds.**
    Proves that `m.withinBandQ k lo hi` is preserved under outward window dilation
    `[lo - δ₁, hi + δ₂]` for `0 ≤ δ₁, δ₂`, that `(c.hi - c.lo) - 2 * c.datum.uncertainty ≤
    (c.slackFactor - 1) * (2 * c.datum.uncertainty)`, and that on `demoCertificate` the excess window
    width over `2σ` is `3 / 5` (`0.60`) while `(slackFactor - 1) * (2 * σ) = 4 / 5` (`0.80`). -/
theorem empirical_discharge_s998_band_shift_invariance_and_demo_slack_margin_matches_derived :
    (∀ (m : Measurement) (k lo hi δ₁ δ₂ : ℚ),
      0 ≤ δ₁ → 0 ≤ δ₂ → m.withinBandQ k lo hi →
      m.withinBandQ k (lo - δ₁) (hi + δ₂)) ∧
    (∀ (claim : ℚ → Prop) (c : EmpiricalDischarge claim),
      (c.hi - c.lo) - 2 * c.datum.uncertainty ≤
        (c.slackFactor - 1) * (2 * c.datum.uncertainty)) ∧
    (demoCertificate.hi - demoCertificate.lo) - 2 * demoMeasurement.uncertainty = 3 / 5 ∧
    (demoCertificate.slackFactor - 1) * (2 * demoMeasurement.uncertainty) = 4 / 5 ∧
    (2 : ℚ) ≤ demoMeasurement.value := by
  refine ⟨?_, ?_,
          by unfold demoCertificate demoMeasurement; norm_num,
          by unfold demoCertificate demoMeasurement; norm_num,
          demoCertificate.discharge⟩
  · intro m k lo hi δ₁ δ₂ hδ₁ hδ₂ h
    unfold Measurement.withinBandQ at h ⊢
    exact ⟨by linarith [h.1], by linarith [h.2]⟩
  · intro claim c
    have hdisc := c.discriminating
    linarith

/-- **Eighth-step (`1/8` and `7/8`) 1σ-interval convex claims and `demoCertificate` corner-to-edge ratios (`111 / 100` and `131 / 150`) match derived bounds.**
    Proves that for any `EmpiricalDischarge claim`, the interior points `v - (3 / 4) * σ` and
    `v + (3 / 4) * σ` lie in `[c.lo, c.hi]` and satisfy `claim` via `c.derivation`, and evaluates
    `(demoMeasurement.value - demoMeasurement.uncertainty) / demoCertificate.lo = 111 / 100` and
    `(demoMeasurement.value + demoMeasurement.uncertainty) / demoCertificate.hi = 131 / 150` alongside
    `demoCertificate.discharge`. -/
theorem empirical_discharge_s1002_quarter_eighth_convex_claims_and_demo_corner_ratios_matches_derived :
    (∀ (claim : ℚ → Prop) (c : EmpiricalDischarge claim),
      c.lo ≤ c.datum.value - (3 / 4) * c.datum.uncertainty ∧
      c.datum.value + (3 / 4) * c.datum.uncertainty ≤ c.hi ∧
      claim (c.datum.value - (3 / 4) * c.datum.uncertainty) ∧
      claim (c.datum.value + (3 / 4) * c.datum.uncertainty)) ∧
    (demoMeasurement.value - demoMeasurement.uncertainty) / demoCertificate.lo = 111 / 100 ∧
    (demoMeasurement.value + demoMeasurement.uncertainty) / demoCertificate.hi = 131 / 150 ∧
    (2 : ℚ) ≤ demoMeasurement.value := by
  refine ⟨?_,
          by unfold demoCertificate demoMeasurement; norm_num,
          by unfold demoCertificate demoMeasurement; norm_num,
          demoCertificate.discharge⟩
  intro claim c
  have hband := c.evidence
  unfold Measurement.withinBandQ at hband
  have hpos := c.resolved
  refine ⟨by linarith [hband.1, hband.2, hpos],
          by linarith [hband.1, hband.2, hpos],
          c.derivation _ (by linarith [hband.1, hband.2, hpos])
            (by linarith [hband.1, hband.2, hpos]),
          c.derivation _ (by linarith [hband.1, hband.2, hpos])
            (by linarith [hband.1, hband.2, hpos])⟩

/-- **Convex-average band closure of `withinBandQ`, two-sided center-to-edge lower bound (`≥ 2σ`), and `demoCertificate` midpoint offset (`2 / 25 = (2/5) σ`) match derived bounds.**
    Proves that `m.withinBandQ k lo₁ hi₁` and `m.withinBandQ k lo₂ hi₂` imply
    `m.withinBandQ k ((lo₁ + lo₂) / 2) ((hi₁ + hi₂) / 2)`, that `(c.hi - c.datum.value) + (c.datum.value - c.lo) ≥ 2 * c.datum.uncertainty`
    for any `EmpiricalDischarge`, and that `(demoCertificate.lo + demoCertificate.hi) / 2 - demoMeasurement.value = 2 / 25 = (2 / 5) * demoMeasurement.uncertainty`. -/
theorem empirical_discharge_s1002_band_intersection_and_demo_midpoint_offset_matches_derived :
    (∀ (m : Measurement) (k lo₁ hi₁ lo₂ hi₂ : ℚ),
      m.withinBandQ k lo₁ hi₁ → m.withinBandQ k lo₂ hi₂ →
      m.withinBandQ k ((lo₁ + lo₂) / 2) ((hi₁ + hi₂) / 2)) ∧
    (∀ (claim : ℚ → Prop) (c : EmpiricalDischarge claim),
      2 * c.datum.uncertainty ≤ (c.hi - c.datum.value) + (c.datum.value - c.lo)) ∧
    (demoCertificate.lo + demoCertificate.hi) / 2 - demoMeasurement.value = 2 / 25 ∧
    (demoCertificate.lo + demoCertificate.hi) / 2 - demoMeasurement.value =
      (2 / 5) * demoMeasurement.uncertainty ∧
    (2 : ℚ) ≤ demoMeasurement.value := by
  refine ⟨?_, ?_,
          by unfold demoCertificate demoMeasurement; norm_num,
          by unfold demoCertificate demoMeasurement; norm_num,
          demoCertificate.discharge⟩
  · intro m k lo₁ hi₁ lo₂ hi₂ h₁ h₂
    unfold Measurement.withinBandQ at h₁ h₂ ⊢
    exact ⟨by linarith [h₁.1, h₂.1], by linarith [h₁.2, h₂.2]⟩
  · intro claim c
    have hband := c.evidence
    unfold Measurement.withinBandQ at hband
    linarith [hband.1, hband.2]

/-- **Symmetric `±(7/8)σ` interior claim transfer and `demoMeasurement` 1σ corner product (`14541 / 2500`) match derived discharge rules.**
    Proves that for any `EmpiricalDischarge claim`, the interior points `v - (7 / 8) * σ` and
    `v + (7 / 8) * σ` lie in `[c.lo, c.hi]` and satisfy `claim` via `c.derivation`, and evaluates
    `(demoMeasurement.value - demoMeasurement.uncertainty) * (demoMeasurement.value + demoMeasurement.uncertainty) = 14541 / 2500`
    and `demoMeasurement.value ^ 2 - demoMeasurement.uncertainty ^ 2 = 14541 / 2500` alongside
    `demoCertificate.discharge`. -/
theorem empirical_discharge_s1006_seventh_eighths_convex_claims_and_demo_corner_products_matches_derived :
    (∀ (claim : ℚ → Prop) (c : EmpiricalDischarge claim),
      c.lo ≤ c.datum.value - (7 / 8) * c.datum.uncertainty ∧
      c.datum.value + (7 / 8) * c.datum.uncertainty ≤ c.hi ∧
      claim (c.datum.value - (7 / 8) * c.datum.uncertainty) ∧
      claim (c.datum.value + (7 / 8) * c.datum.uncertainty)) ∧
    (demoMeasurement.value - demoMeasurement.uncertainty) *
      (demoMeasurement.value + demoMeasurement.uncertainty) = 14541 / 2500 ∧
    demoMeasurement.value ^ 2 - demoMeasurement.uncertainty ^ 2 = 14541 / 2500 ∧
    (2 : ℚ) ≤ demoMeasurement.value := by
  refine ⟨?_,
          by unfold demoMeasurement; norm_num,
          by unfold demoMeasurement; norm_num,
          demoCertificate.discharge⟩
  intro claim c
  have hband := c.evidence
  unfold Measurement.withinBandQ at hband
  have hpos := c.resolved
  refine ⟨by linarith [hband.1, hband.2, hpos],
          by linarith [hband.1, hband.2, hpos],
          c.derivation _ (by linarith [hband.1, hband.2, hpos])
            (by linarith [hband.1, hband.2, hpos]),
          c.derivation _ (by linarith [hband.1, hband.2, hpos])
            (by linarith [hband.1, hband.2, hpos])⟩

/-- **Quarter–three-quarter convex band closure of `withinBandQ`, one-sided center-to-edge lower bounds (`≥ σ`), and `demoCertificate` `2σ` interior slacks (`1 / 50` and `9 / 50`) match derived bounds.**
    Proves that `m.withinBandQ k lo₁ hi₁` and `m.withinBandQ k lo₂ hi₂` imply
    `m.withinBandQ k ((1 / 4) * lo₁ + (3 / 4) * lo₂) ((1 / 4) * hi₁ + (3 / 4) * hi₂)`, that
    `c.datum.uncertainty ≤ c.datum.value - c.lo` and `c.datum.uncertainty ≤ c.hi - c.datum.value`
    for any `EmpiricalDischarge`, and that the `2σ` interior slacks of `demoMeasurement` inside
    `[demoCertificate.lo, demoCertificate.hi]` equal `1 / 50` and `9 / 50` (summing to `1 / 5`). -/
theorem empirical_discharge_s1006_weighted_band_closure_and_demo_2sigma_slacks_matches_derived :
    (∀ (m : Measurement) (k lo₁ hi₁ lo₂ hi₂ : ℚ),
      m.withinBandQ k lo₁ hi₁ → m.withinBandQ k lo₂ hi₂ →
      m.withinBandQ k ((1 / 4) * lo₁ + (3 / 4) * lo₂) ((1 / 4) * hi₁ + (3 / 4) * hi₂)) ∧
    (∀ (claim : ℚ → Prop) (c : EmpiricalDischarge claim),
      c.datum.uncertainty ≤ c.datum.value - c.lo ∧
      c.datum.uncertainty ≤ c.hi - c.datum.value) ∧
    (demoMeasurement.value - 2 * demoMeasurement.uncertainty) - demoCertificate.lo = 1 / 50 ∧
    demoCertificate.hi - (demoMeasurement.value + 2 * demoMeasurement.uncertainty) = 9 / 50 ∧
    ((demoMeasurement.value - 2 * demoMeasurement.uncertainty) - demoCertificate.lo) +
      (demoCertificate.hi - (demoMeasurement.value + 2 * demoMeasurement.uncertainty)) = 1 / 5 ∧
    (2 : ℚ) ≤ demoMeasurement.value := by
  refine ⟨?_, ?_,
          by unfold demoCertificate demoMeasurement; norm_num,
          by unfold demoCertificate demoMeasurement; norm_num,
          by unfold demoCertificate demoMeasurement; norm_num,
          demoCertificate.discharge⟩
  · intro m k lo₁ hi₁ lo₂ hi₂ h₁ h₂
    unfold Measurement.withinBandQ at h₁ h₂ ⊢
    exact ⟨by linarith [h₁.1, h₂.1], by linarith [h₁.2, h₂.2]⟩
  · intro claim c
    have hband := c.evidence
    unfold Measurement.withinBandQ at hband
    exact ⟨by linarith [hband.1], by linarith [hband.2]⟩

/-- **Fifteen-sixteenths / one-sixteenth interior 1σ points satisfy `claim` and `demoMeasurement` `2σ` corner ratio (`141 / 101`) and product (`14241 / 2500`) match derived bounds.**
    Proves that `(15 / 16) * v + (1 / 16) * (v ± σ)` lie inside `[c.lo, c.hi]` and satisfy `claim`
    for every `c : EmpiricalDischarge claim`, and evaluates the `2σ` corner ratio (`141 / 101`)
    and product (`14241 / 2500`) of `demoMeasurement` alongside `demoCertificate.discharge`. -/
theorem ed_s1010_sixteenth_claim_matches_derived :
    (∀ (claim : ℚ → Prop) (c : EmpiricalDischarge claim),
      c.lo ≤ (15 / 16) * c.datum.value +
        (1 / 16) * (c.datum.value - c.datum.uncertainty) ∧
      (15 / 16) * c.datum.value +
        (1 / 16) * (c.datum.value + c.datum.uncertainty) ≤ c.hi ∧
      claim ((15 / 16) * c.datum.value +
        (1 / 16) * (c.datum.value - c.datum.uncertainty)) ∧
      claim ((15 / 16) * c.datum.value +
        (1 / 16) * (c.datum.value + c.datum.uncertainty))) ∧
    (demoMeasurement.value + 2 * demoMeasurement.uncertainty) /
      (demoMeasurement.value - 2 * demoMeasurement.uncertainty) = 141 / 101 ∧
    (demoMeasurement.value - 2 * demoMeasurement.uncertainty) *
      (demoMeasurement.value + 2 * demoMeasurement.uncertainty) = 14241 / 2500 ∧
    (2 : ℚ) ≤ demoMeasurement.value := by
  refine ⟨?_,
          by unfold demoMeasurement; norm_num,
          by unfold demoMeasurement; norm_num,
          demoCertificate.discharge⟩
  intro claim c
  have hband := c.evidence
  unfold Measurement.withinBandQ at hband
  have hpos := c.resolved
  refine ⟨by linarith [hband.1, hband.2, hpos],
          by linarith [hband.1, hband.2, hpos],
          c.derivation _ (by linarith [hband.1, hband.2, hpos])
            (by linarith [hband.1, hband.2, hpos]),
          c.derivation _ (by linarith [hband.1, hband.2, hpos])
            (by linarith [hband.1, hband.2, hpos])⟩

/-- **Outward band-dilation monotonicity of `withinBandQ`, two-sided `2σ` window span lower bound, and `demoCertificate` `2σ` slack ratio (`9`) and product (`9 / 2500`) match derived bounds.**
    Proves that `0 ≤ δ₁ → 0 ≤ δ₂ → m.withinBandQ k lo hi → m.withinBandQ k (lo - δ₁) (hi + δ₂)`,
    that `2 * c.datum.uncertainty ≤ (c.datum.value - c.lo) + (c.hi - c.datum.value)`, and pins
    the ratio (`9`) and product (`9 / 2500`) of the upper and lower `2σ` interior slacks of
    `demoMeasurement` inside `[demoCertificate.lo, demoCertificate.hi]`. -/
theorem ed_s1010_band_dilation_matches_derived :
    (∀ (m : Measurement) (k lo hi δ₁ δ₂ : ℚ),
      0 ≤ δ₁ → 0 ≤ δ₂ → m.withinBandQ k lo hi →
      m.withinBandQ k (lo - δ₁) (hi + δ₂)) ∧
    (∀ (claim : ℚ → Prop) (c : EmpiricalDischarge claim),
      2 * c.datum.uncertainty ≤ (c.datum.value - c.lo) + (c.hi - c.datum.value)) ∧
    (demoCertificate.hi - (demoMeasurement.value + 2 * demoMeasurement.uncertainty)) /
      ((demoMeasurement.value - 2 * demoMeasurement.uncertainty) - demoCertificate.lo) = 9 ∧
    ((demoMeasurement.value - 2 * demoMeasurement.uncertainty) - demoCertificate.lo) *
      (demoCertificate.hi - (demoMeasurement.value + 2 * demoMeasurement.uncertainty)) =
      9 / 2500 ∧
    (2 : ℚ) ≤ demoMeasurement.value := by
  refine ⟨?_, ?_,
          by unfold demoCertificate demoMeasurement; norm_num,
          by unfold demoCertificate demoMeasurement; norm_num,
          demoCertificate.discharge⟩
  · intro m k lo hi δ₁ δ₂ hδ₁ hδ₂ h
    unfold Measurement.withinBandQ at h ⊢
    exact ⟨by linarith [h.1], by linarith [h.2]⟩
  · intro claim c
    have hband := c.evidence
    unfold Measurement.withinBandQ at hband
    linarith [hband.1, hband.2]

#check @empirical_discharge_window_consistency_matches_derived
#check @empirical_discharge_k_sigma_monotonicity_matches_derived
#check @empirical_discharge_demo_certificate_matches_derived
#check @empirical_discharge_enclosure_monotonicity_matches_derived
#check @empirical_discharge_demo_critical_sigma_matches_derived
#check @empirical_discharge_slack_lower_bound_and_2sigma_demo_matches_derived
#check @empirical_discharge_convex_claim_and_antidegeneracy_matches_derived
#check @empirical_discharge_symmetric_margin_and_demo_slacks_matches_derived
#check @empirical_discharge_midpoint_claim_and_falsifier_window_exclusion_matches_derived
#check @empirical_discharge_s998_three_fourth_convex_claim_and_window_span_matches_derived
#check @empirical_discharge_s998_band_shift_invariance_and_demo_slack_margin_matches_derived
#check @empirical_discharge_s1002_quarter_eighth_convex_claims_and_demo_corner_ratios_matches_derived
#check @empirical_discharge_s1002_band_intersection_and_demo_midpoint_offset_matches_derived
#check @empirical_discharge_s1006_seventh_eighths_convex_claims_and_demo_corner_products_matches_derived
#check @empirical_discharge_s1006_weighted_band_closure_and_demo_2sigma_slacks_matches_derived
#check @ed_s1010_sixteenth_claim_matches_derived
#check @ed_s1010_band_dilation_matches_derived

end PhysProof

-- ============================================================
-- Nothing in this module rests on anything but classical logic: no project
-- axiom, no sorry, no compiler-trusted step. For a module whose entire subject
-- is what a proof is allowed to assume, that had better be build-enforced.
namespace PhysProof
assert_no_sorry Measurement.withinBandQ_one_iff
assert_no_sorry Measurement.consistentWith_of_withinBandQ_enclosure
assert_no_sorry EmpiricalDischarge.discharge
assert_no_sorry empirical_discharge_window_consistency_matches_derived
assert_no_sorry empirical_discharge_k_sigma_monotonicity_matches_derived
assert_no_sorry empirical_discharge_demo_certificate_matches_derived
assert_no_sorry empirical_discharge_enclosure_monotonicity_matches_derived
assert_no_sorry empirical_discharge_demo_critical_sigma_matches_derived
assert_no_sorry empirical_discharge_slack_lower_bound_and_2sigma_demo_matches_derived
assert_no_sorry empirical_discharge_convex_claim_and_antidegeneracy_matches_derived
assert_no_sorry empirical_discharge_symmetric_margin_and_demo_slacks_matches_derived
assert_no_sorry empirical_discharge_midpoint_claim_and_falsifier_window_exclusion_matches_derived
assert_no_sorry empirical_discharge_s998_three_fourth_convex_claim_and_window_span_matches_derived
assert_no_sorry empirical_discharge_s998_band_shift_invariance_and_demo_slack_margin_matches_derived
assert_no_sorry empirical_discharge_s1002_quarter_eighth_convex_claims_and_demo_corner_ratios_matches_derived
assert_no_sorry empirical_discharge_s1002_band_intersection_and_demo_midpoint_offset_matches_derived
assert_no_sorry empirical_discharge_s1006_seventh_eighths_convex_claims_and_demo_corner_products_matches_derived
assert_no_sorry empirical_discharge_s1006_weighted_band_closure_and_demo_2sigma_slacks_matches_derived
assert_no_sorry ed_s1010_sixteenth_claim_matches_derived
assert_no_sorry ed_s1010_band_dilation_matches_derived
assert_pure_kernel Measurement.withinBandQ_one_iff
assert_pure_kernel Measurement.consistentWith_of_withinBandQ_enclosure
assert_pure_kernel EmpiricalDischarge.discharge
assert_pure_kernel EmpiricalDischarge.falsifier
assert_pure_kernel empirical_discharge_window_consistency_matches_derived
assert_pure_kernel empirical_discharge_k_sigma_monotonicity_matches_derived
assert_pure_kernel empirical_discharge_demo_certificate_matches_derived
assert_pure_kernel empirical_discharge_enclosure_monotonicity_matches_derived
assert_pure_kernel empirical_discharge_demo_critical_sigma_matches_derived
assert_pure_kernel empirical_discharge_slack_lower_bound_and_2sigma_demo_matches_derived
assert_pure_kernel empirical_discharge_convex_claim_and_antidegeneracy_matches_derived
assert_pure_kernel empirical_discharge_symmetric_margin_and_demo_slacks_matches_derived
assert_pure_kernel empirical_discharge_midpoint_claim_and_falsifier_window_exclusion_matches_derived
assert_pure_kernel empirical_discharge_s998_three_fourth_convex_claim_and_window_span_matches_derived
assert_pure_kernel empirical_discharge_s998_band_shift_invariance_and_demo_slack_margin_matches_derived
assert_pure_kernel empirical_discharge_s1002_quarter_eighth_convex_claims_and_demo_corner_ratios_matches_derived
assert_pure_kernel empirical_discharge_s1002_band_intersection_and_demo_midpoint_offset_matches_derived
assert_pure_kernel empirical_discharge_s1006_seventh_eighths_convex_claims_and_demo_corner_products_matches_derived
assert_pure_kernel empirical_discharge_s1006_weighted_band_closure_and_demo_2sigma_slacks_matches_derived
assert_pure_kernel ed_s1010_sixteenth_claim_matches_derived
assert_pure_kernel ed_s1010_band_dilation_matches_derived
end PhysProof
-- ============================================================
