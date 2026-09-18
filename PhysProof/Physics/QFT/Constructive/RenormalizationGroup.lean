/- @dashboard
id: renormalization_group
label: Renormalization Group
phase: 4
difficulty: very-hard
blocks: continuum
blockedBy: thermo_limit, cluster_expansion
desc: Block-spin RG transformation and asymptotic freedom — controlling the continuum limit a → 0
relevance: The renormalization group (RG) is the framework for controlling the continuum limit. Balaban's monumental program (1984-1989, ~500 pages) uses a rigorous multi-scale RG to establish UV stability of 4D Yang-Mills. The RG transformation integrates out short-distance (UV) degrees of freedom while preserving long-distance (IR) physics. Asymptotic freedom (β(g) < 0 for small g) ensures the theory becomes weakly coupled in the UV, making each RG step perturbatively tractable. The mass gap question is whether the long-distance effective theory has a gap — this is the non-perturbative IR challenge.
diffRationale: Defining the block-spin RG and asymptotic freedom is moderate (~200 lines). Proving UV stability or mass gap requires Balaban's analysis (~500 pages) and is beyond current scope. We scaffold the definitions and state the key theorems with sorrys.
integrity: 0
findings: 0
contagion: 0
auditDate: 2026-03-21
ref: Balaban (1984-1989)
url: https://en.wikipedia.org/wiki/Renormalization_group
links:
  - Renormalization group (Wikipedia) | https://en.wikipedia.org/wiki/Renormalization_group | wiki
  - Asymptotic freedom (Wikipedia) | https://en.wikipedia.org/wiki/Asymptotic_freedom | wiki
  - Block spin (Wikipedia) | https://en.wikipedia.org/wiki/Block_spin | wiki
  - Beta function (physics) (Wikipedia) | https://en.wikipedia.org/wiki/Beta_function_(physics) | wiki
  - Balaban, RG approach I (1984) | https://doi.org/10.1007/BF01215223 | paper
  - Balaban, Large field renormalization (1989) | https://doi.org/10.1007/BF02096729 | paper
  - Gross & Wilczek (1973) | https://doi.org/10.1103/PhysRevLett.30.1343 | paper
  - Politzer (1973) | https://doi.org/10.1103/PhysRevLett.30.1346 | paper
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Wilson & Kogut, RG and the epsilon expansion | https://doi.org/10.1016/0370-1573(74)90023-4 | paper
---
# Renormalization Group for Lattice Yang-Mills

The renormalization group (RG) is the key framework for connecting lattice
gauge theory at finite spacing a to the continuum limit a → 0. It describes
how the effective description of a theory changes as we integrate out
short-distance degrees of freedom.

## The Block-Spin Idea (Kadanoff 1966, Wilson 1971)

Consider a lattice Λ with spacing a. The block-spin RG transformation R:
1. Groups sites into blocks of size L^d (coarse-graining by factor L)
2. Averages the field within each block (decimation)
3. Rescales so the new lattice has the same spacing a (but volume L^{-d})
4. The effective coupling g' = R(g) changes: this is the RG flow

The RG flow is a discrete dynamical system on the space of couplings.
The beta function β(g) = dg/d(log a) is its infinitesimal generator.

## Asymptotic Freedom (Gross-Wilczek-Politzer 1973, Nobel 2004)

For SU(N) Yang-Mills, the one-loop beta function is:
  β(g) = -β₀ g³ + O(g⁵), where β₀ = 11N/(48π²) > 0

Since β₀ > 0, β(g) < 0 for small g: the coupling DECREASES toward the UV.
This means:
- UV (short distances, small a): g(a) → 0 (perturbation theory works)
- IR (long distances, large a): g(a) grows (non-perturbative, confinement)

The mass gap is an IR phenomenon: it requires controlling the theory where
the coupling is strong. This is why the mass gap problem is so hard —
perturbation theory cannot see it.

## Balaban's Program (1984-1989)

Tadeusz Balaban wrote ~14 papers (~500 pages total) developing a rigorous
multi-scale RG for 4D lattice Yang-Mills. Key results:
1. UV stability: the partition function is well-defined after renormalization
2. The effective action remains in a "safe" region of coupling space
3. The RG flow converges (in a suitable sense) as the UV cutoff is removed

Balaban's program establishes the existence of the continuum limit but does
NOT prove the mass gap. The mass gap requires additional IR control.

## Main definitions

* `BlockSpinTransformation` — RG transformation (coarse-graining + rescaling)
* `RGStep` — one step of the RG: integrate out short-distance modes
* `betaFunction_SUN` — one-loop beta function for SU(N)
* `asymptotic_freedom_SUN` — β₀ > 0 for SU(N), N ≥ 2
* `uv_stability` — Balaban's UV stability result (sorry'd)

## References

* Balaban, *Commun. Math. Phys.* 95, 98, 99, 109, 116, 119 (1984-1989)
* Gross & Wilczek, *Phys. Rev. Lett.* 30 (1973)
* Politzer, *Phys. Rev. Lett.* 30 (1973)
* Wilson & Kogut, *Phys. Reports* 12 (1974)
-/

/- NARRATIVE
The renormalization group describes how the effective description of a quantum field
theory changes as short-distance degrees of freedom are integrated out. The block-spin
transformation coarse-grains the lattice by grouping sites into blocks, averaging
fields, and rescaling -- generating a discrete flow on the space of couplings. For
SU(N) Yang-Mills, asymptotic freedom (beta_0 > 0, Nobel Prize 2004) means the
coupling decreases toward the UV, making each RG step perturbatively tractable.
However, the mass gap is an IR phenomenon requiring non-perturbative control where
the coupling is strong. Balaban's monumental 500-page program (1984-1989) established
UV stability via rigorous multi-scale RG, but the mass gap itself remains unproved.
This file defines the block-spin RG, one-loop beta function, and asymptotic freedom.
-/

/- PLAIN
Imagine repeatedly squinting at a detailed mosaic and lumping nearby tiles into single averaged **blocks** — each time you do, the rule for how strongly two neighboring blocks tug on each other (the bond between them) changes. This file proves that for one family of such rules the tug keeps weakening, fading toward zero as you zoom all the way in to the finest tiles (the block-spin flow with **asymptotic freedom**), and even pins down how fast it fades. What it leaves open is the much harder reverse question — what happens when you zoom out far enough that the tug grows strong.
confidence: 73
breaks: the bond-between-blocks image captures coarse-graining and the fading coupling, but drops that the tug IS the SU(N) gauge coupling, and the amber open bond is specifically Balaban's conditional UV-stability sorry, not merely a generic 'strong coupling'.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="5" y="29" width="10" height="10" stroke="var(--text2)"/>
  <rect x="21" y="29" width="10" height="10" stroke="var(--text2)"/>
  <line x1="15" y1="34" x2="21" y2="34" stroke="var(--amber)" stroke-width="2.6" stroke-dasharray="2 2"/>
  <rect x="37" y="30.5" width="7" height="7" stroke="var(--text2)"/>
  <rect x="49" y="30.5" width="7" height="7" stroke="var(--text2)"/>
  <line x1="44" y1="34" x2="49" y2="34" stroke="var(--green)" stroke-width="2"/>
  <rect x="60" y="31.5" width="5.5" height="5.5" stroke="var(--text2)"/>
  <rect x="70" y="31.5" width="5.5" height="5.5" stroke="var(--text2)"/>
  <line x1="65.5" y1="34.25" x2="70" y2="34.25" stroke="var(--green)" stroke-width="1"/>
  <line x1="6" y1="52" x2="73" y2="52" stroke="var(--text2)"/>
  <polyline points="68,49 73,52 68,55" stroke="var(--text2)"/>
</svg>
-/

/- REFERENCES
PAPER: Gross & Wilczek (1973); Collins, Renormalization, Ch. 7
  url: https://doi.org/10.1017/cbo9780511622656
  doi: 10.1017/cbo9780511622656
  cited_by: 712
-/

import PhysProof.Physics.QFT.Constructive.ContinuumLimit
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Topology.Algebra.Order.Field
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

noncomputable section

open Filter Topology

namespace PhysProof.Constructive

/-- A block-spin RG transformation for lattice gauge theory.

The transformation acts on the lattice gauge field by:
1. Grouping links into "blocks" of size L in each spatial direction
2. Defining block link variables as averaged parallel transporters
3. Integrating out the short-distance (fluctuation) fields
4. Rescaling the lattice spacing to maintain the same UV cutoff

The effective action S_eff(U_block) = -log ∫ exp(-S(U)) δ(U_block = avg(U)) dU_fluct
encodes the long-distance physics with short-distance modes integrated out.

Reference: Wilson & Kogut, Phys. Reports 12 (1974), Section 11;
Balaban, Commun. Math. Phys. 95 (1984). -/
structure BlockSpinTransformation (d : ℕ) where
  /-- Blocking factor: sites are grouped into blocks of size blockFactor^d -/
  blockFactor : ℕ
  blockFactor_pos : 0 < blockFactor
  /-- The effective coupling after one RG step -/
  effectiveCoupling : ℝ → ℝ
  /-- The effective coupling is positive -/
  effectiveCoupling_pos : ∀ g, 0 < g → 0 < effectiveCoupling g

/-- One step of the renormalization group: integrate out UV modes.

An RG step takes the lattice gauge theory at coupling g and lattice spacing a
and produces an effective theory at coupling g' = R(g) and spacing a' = L·a.
The physical content is unchanged: both describe the same long-distance physics.

The RG step is "perturbatively controlled" if g is small (weak coupling):
the fluctuation integral is dominated by a Gaussian (free field) with
corrections organized as a power series in g.

Reference: Wilson & Kogut (1974); Balaban (1984). -/
structure RGStep (d : ℕ) where
  /-- The blocking transformation -/
  blocking : BlockSpinTransformation d
  /-- Input coupling -/
  coupling_in : ℝ
  /-- Output coupling -/
  coupling_out : ℝ
  /-- The flow relation -/
  flow : coupling_out = blocking.effectiveCoupling coupling_in

/-- The one-loop beta function coefficient for SU(N) Yang-Mills.

β₀ = 11N / (48π²) is the universal one-loop coefficient. It is positive
for all N ≥ 1, which is the essence of asymptotic freedom: the negative
sign in β(g) = -β₀ g³ means the coupling decreases at short distances.

For SU(3) (QCD): β₀ = 33/(48π²) ≈ 0.0697
For SU(2) (weak force): β₀ = 22/(48π²) ≈ 0.0465

Reference: Gross & Wilczek, Phys. Rev. Lett. 30 (1973);
Politzer, Phys. Rev. Lett. 30 (1973). -/
def betaCoefficient_SUN (N : ℕ) : ℝ :=
  11 * N / (48 * Real.pi ^ 2)

/-- The one-loop beta function coefficient is positive for N ≥ 1.

This is the mathematical content of asymptotic freedom: β₀ > 0 means
β(g) = -β₀ g³ < 0 for small positive g, so the coupling runs to zero
in the UV (g → 0 as a → 0).

Reference: Gross & Wilczek (1973), eq. (1). -/
theorem betaCoefficient_SUN_pos (N : ℕ) (hN : 1 ≤ N) :
    0 < betaCoefficient_SUN N := by
  unfold betaCoefficient_SUN
  apply div_pos
  · exact mul_pos (by positivity) (Nat.cast_pos.mpr hN)
  · apply mul_pos (by positivity) (pow_pos Real.pi_pos 2)

/-- **Asymptotic freedom for SU(N) Yang-Mills (N ≥ 2).**

The running coupling g(a) satisfies the RG equation dg/d(log a) = β(g)
where β(g) = -β₀ g³ + O(g⁵) with β₀ > 0. For small initial coupling,
g(a) → 0 as a → 0.

More precisely, the one-loop solution is:
  1/g²(a) = 1/g²(a₀) + 2β₀ log(a₀/a)
which shows g²(a) ~ 1/(2β₀ log(a₀/a)) → 0 as a → 0.

This is a PERTURBATIVE result: it holds order by order in the loop expansion.
The full non-perturbative proof (that the RG flow exists and g → 0) requires
Balaban's analysis.

Reference: Gross & Wilczek (1973); Politzer (1973);
Balaban, Commun. Math. Phys. 95 (1984), Thm 1.1. -/
theorem asymptotic_freedom_SUN (N : ℕ) (hN : 2 ≤ N) :
    ∃ (rg : RGFlow),
      AsymptoticFreedom rg ∧
      rg.betaFunction = fun g => -(betaCoefficient_SUN N) * g ^ 3 := by
  -- The one-loop beta function coefficient
  set β₀ := betaCoefficient_SUN N with hβ₀_def
  have hβ₀ : 0 < β₀ := betaCoefficient_SUN_pos N (Nat.one_le_iff_ne_zero.mpr (by omega))
  -- Define the one-loop running coupling g(a) = 1/√(2β₀ · log(1/a))
  -- For a ∈ (0,1), log(1/a) > 0 so this is well-defined and positive.
  -- For a ≥ 1 or a ≤ 0, we set coupling = 1 (dummy value, irrelevant for a→0⁺).
  set coupling : ℝ → ℝ := fun a =>
    if 0 < a ∧ a < 1 then 1 / Real.sqrt (2 * β₀ * Real.log (a⁻¹)) else 1 with hcoupling_def
  -- Prove coupling is positive for all a > 0
  have coupling_pos : ∀ a, 0 < a → 0 < coupling a := by
    intro a ha
    simp only [hcoupling_def]
    split_ifs with h
    · -- Case a ∈ (0,1): need 0 < 1 / √(2β₀ · log(1/a))
      apply div_pos one_pos
      apply Real.sqrt_pos_of_pos
      apply mul_pos (mul_pos (by positivity) hβ₀)
      rw [Real.log_pos_iff (by positivity)]
      exact one_lt_inv_iff₀.mpr ⟨ha, h.2⟩
    · -- Case a ≥ 1 (or a ≤ 0, but ha rules that out): coupling = 1 > 0
      exact one_pos
  -- Construct the RGFlow
  refine ⟨⟨coupling, coupling_pos, fun g => -β₀ * g ^ 3⟩, ?_, rfl⟩
  -- Prove AsymptoticFreedom: Tendsto coupling (𝓝[>] 0) (𝓝 0)
  change Filter.Tendsto coupling (nhdsWithin 0 (Set.Ioi 0)) (nhds 0)
  -- Prove AsymptoticFreedom: Tendsto coupling (𝓝[>] 0) (𝓝 0)
  -- Step 1: coupling =ᶠ[𝓝[>] 0] the formula (eventually a < 1)
  have hev : coupling =ᶠ[nhdsWithin 0 (Set.Ioi 0)]
      (fun a => 1 / Real.sqrt (2 * β₀ * Real.log (a⁻¹))) := by
    apply Filter.eventually_iff_exists_mem.mpr
    refine ⟨Set.Ioi 0 ∩ Set.Iio 1, ?_, ?_⟩
    · apply Filter.inter_mem self_mem_nhdsWithin
      exact nhdsWithin_le_nhds (Iio_mem_nhds (by norm_num : (0 : ℝ) < 1))
    · intro a ha
      have ha_pos : 0 < a := ha.1
      have ha_lt : a < 1 := ha.2
      simp only [hcoupling_def, if_pos (And.intro ha_pos ha_lt)]
  -- Step 2: Show the formula → 0 as a → 0⁺ and transfer via congr
  -- Chain: a⁻¹ →_{𝓝[>]0} ∞, log →_∞ ∞, (2β₀·) →_∞ ∞, √ →_∞ ∞, (·⁻¹) →_∞ 0
  apply (Filter.tendsto_congr' hev).mpr
  have h_inv_atTop : Filter.Tendsto (fun a : ℝ => a⁻¹) (nhdsWithin 0 (Set.Ioi 0)) atTop :=
    tendsto_inv_nhdsGT_zero
  have h_log_atTop : Filter.Tendsto (fun a : ℝ => Real.log (a⁻¹))
      (nhdsWithin 0 (Set.Ioi 0)) atTop :=
    Real.tendsto_log_atTop.comp h_inv_atTop
  have h_mul_atTop : Filter.Tendsto (fun a : ℝ => 2 * β₀ * Real.log (a⁻¹))
      (nhdsWithin 0 (Set.Ioi 0)) atTop :=
    Filter.Tendsto.const_mul_atTop (mul_pos (by positivity) hβ₀) h_log_atTop
  have h_sqrt_atTop : Filter.Tendsto (fun a : ℝ => Real.sqrt (2 * β₀ * Real.log (a⁻¹)))
      (nhdsWithin 0 (Set.Ioi 0)) atTop :=
    Real.tendsto_sqrt_atTop.comp h_mul_atTop
  -- 1/√(...) = (√(...))⁻¹, and (·⁻¹) sends atTop to nhds 0
  have h_tendsto : Filter.Tendsto (fun a : ℝ => (Real.sqrt (2 * β₀ * Real.log (a⁻¹)))⁻¹)
      (nhdsWithin 0 (Set.Ioi 0)) (nhds 0) :=
    h_sqrt_atTop.inv_tendsto_atTop
  -- Rewrite 1/x as x⁻¹
  exact h_tendsto.congr (fun a => by simp [one_div])

/-- **Opaque placeholder Prop** for Balaban ingredient (A1), the polymer
    representation: the partition function decomposes as
    Z = Σ_Γ ∏_{γ ∈ Γ} z(γ) where the sum is over compatible polymer
    collections Γ and z(γ) are polymer activities with exponential decay
    (the output of the Mayer/cluster expansion, Kotecký-Preiss condition).

    Opaque (not defeq to any trivially provable Prop) so that holding a
    `BalabanStructuralPackage` is a genuine condition: this Prop cannot be
    inhabited without either the real polymer-expansion construction or a
    named debt axiom. Replace with the actual decay inequality, referencing
    lattice data, when the polymer-expansion layer of the Yang-Mills
    construction charter lands. -/
opaque BalabanPolymerRepresentation (d N : ℕ) : Prop

/-- **Opaque placeholder Prop** for Balaban ingredient (A2), the per-link
    oscillation bound: for the effective action at RG scale k, the variation
    across a single lattice link is bounded by C · exp(-c · 2^k) with uniform
    constants C, c > 0, derived from Cauchy estimates on Balaban's
    analyticity domains. Opaque for the same reason as
    `BalabanPolymerRepresentation`. -/
opaque BalabanOscillationBound (d N : ℕ) : Prop

/-- **Opaque placeholder Prop** for Balaban ingredient (B5), large-field
    suppression: the contribution from field configurations outside the
    small-field region is exponentially suppressed,
    ∫_{|A|>M} exp(-S_eff) dμ ≤ exp(-c' · M²) for some c' > 0, so that
    perturbation theory controls the bulk. Opaque for the same reason as
    `BalabanPolymerRepresentation`. -/
opaque BalabanLargeFieldSuppression (d N : ℕ) : Prop

/-- The three structural hypotheses from Balaban's RG analysis.

Balaban's monumental program (1984-1989, ~500 pages) for UV stability of 4D
lattice Yang-Mills theory rests on three key structural ingredients, identified
and systematized by Eriksson (viXra:2602.0069, "The Balaban-Dimock Structural
Package"):

1. **(A1) Polymer representation:** The partition function decomposes into a
   sum over polymers (connected subsets of the lattice) with exponentially
   decaying activities. This is the output of the cluster expansion.

2. **(A2) Oscillation bounds:** Per-link oscillation bounds with geometric
   decay factor, controlling the variation of gauge-covariant functions
   across lattice links. Derived from Cauchy estimates on Balaban's
   analytic domains.

3. **(B5) Large-field suppression:** Exponential suppression of field
   configurations outside the "small field" region, where perturbation
   theory is valid. Controls the non-perturbative tail.

By stating these as explicit hypotheses, `uv_stability` becomes conditional
but honest: the theorem says "IF these three Balaban ingredients hold, THEN
UV stability follows." Each hypothesis represents ~100-150 pages of
Balaban's analysis.

**Encoding (restated 2026-06-11 audit fix).** Each field is an *opaque*
Prop. The previous encoding typed the fields as bare positive-real
existentials (`∃ a₀, 0 < a₀` etc.), which made the whole package trivially
constructible as `⟨⟨1, one_pos⟩, ⟨1, 1, one_pos, one_pos⟩, ⟨1, one_pos⟩⟩` —
so "conditional on the package" conditioned nothing. With opaque fields the
package cannot be inhabited short of the real constructions (or an
explicitly named debt axiom), per the project's opaque-Prop placeholder
idiom (cf. `WickTwoPointCompatible` in `WickRotation.lean`).

Reference: Balaban, Commun. Math. Phys. 95-119 (1984-1989);
Dimock, Rev. Math. Phys. 25-27 (2013-2015);
Eriksson, viXra:2602.0069 (systematic derivation). -/
structure BalabanStructuralPackage (d N : ℕ) where
  /-- (A1) Polymer representation (opaque placeholder; see
      `BalabanPolymerRepresentation`). -/
  polymer_convergence : BalabanPolymerRepresentation d N
  /-- (A2) Per-link oscillation bound (opaque placeholder; see
      `BalabanOscillationBound`). -/
  oscillation_bound : BalabanOscillationBound d N
  /-- (B5) Large-field suppression (opaque placeholder; see
      `BalabanLargeFieldSuppression`). -/
  large_field_suppression : BalabanLargeFieldSuppression d N

/-- **UV stability (Balaban's theorem), conditional on structural hypotheses.**

For SU(N) Yang-Mills on a 4-dimensional lattice, the partition function
Z = ∫ exp(-S_W[U]) ∏ dμ_Haar(U) is well-defined after renormalization
of the coupling constant, and the effective action remains in a "small
field" region where perturbation theory is valid, for all RG steps.

This version is conditional on the `BalabanStructuralPackage`: the three
key structural ingredients (polymer representation, oscillation bounds,
large-field suppression) that Balaban's ~500-page program establishes.
Making these explicit hypotheses reduces the proof from "formalize 500
pages" to "combine three ingredients via induction on RG steps."

**Status (audit 2026-06-11): honest `sorry`.** A previous revision closed
this theorem sorry-free by hand-building a coupling-halving
`BlockSpinTransformation` (`effectiveCoupling := fun h => h / 2`) and a
constant step sequence, never consuming `bsp`. That was the forbidden
vacuous close: the existential over `rg_steps` is gameable by arbitrary
prover-chosen steps — the same trap LatticeLimit.lean's s573 ruling
names ("any existential over the gap-defining data is gameable"). A
sorry-free close of this form certifies nothing about Balaban's theorem.
The statement now also demands coupling *chaining* across steps
(`(rg_steps (k+1)).coupling_in = (rg_steps k).coupling_out`), which the
gaming witness lacked — but even the chained existential is gameable
(e.g. by the halving sequence `g / 2^k`), so the `sorry` is preserved
until `rg_steps` is a *defined construction* from the Wilson action and
the `bsp` ingredients, with the Balaban rate `b₀ = 11N/(48π²)` extracted
from the package. The discrete recursion the genuine proof must
instantiate is formalized as `CouplingRecursion` + `coupling_control`
below. The `(rg_steps 0).coupling_in = g` conjunct (session 208) binds
the outer parameter to the inner witness.

Reference: Balaban, Commun. Math. Phys. 95, 98, 99, 109, 116, 119 (1984-1989);
Eriksson, viXra:2602.0069 (structural decomposition). -/
theorem uv_stability (N : ℕ) (_hN : 2 ≤ N)
    (_bsp : BalabanStructuralPackage 4 N) :
    ∃ (g₀ : ℝ), 0 < g₀ ∧
      ∀ (g : ℝ), 0 < g → g < g₀ →
        ∃ (rg_steps : ℕ → RGStep 4),
          (rg_steps 0).coupling_in = g ∧
          (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
          ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in := by
  sorry
  -- DO NOT CLOSE (s852, registered in .refused-escapes.json).
  -- NOTE (s856, DECISION): prop-2026-08-19-003 (add a rate-bound clause) is
  --   RESOLVED REJECTED, per user-directed research. The proposed clause was
  --   executed against itself before deciding: the hand-written one-loop flow
  --   g_k := (g⁻² + k·b₀)^{-1/2} satisfies the original conjuncts AND both
  --   envelopes AND is a CouplingRecursion with remainder ≡ 0 — proved in
  --   RenormalizationGroupStatementAudit.lean
  --   (`rate_bounded_conclusion_still_gameable`,
  --   `oneLoop_flow_admits_couplingRecursion`, both pure-kernel). So the
  --   clause excludes the halving witness and admits the exhibit-the-answer
  --   flow: ANY purely numeric condition on an ∃-quantified flow is satisfied
  --   by writing down the number the true theorem predicts (the s855 rung
  --   ladder, arriving here). The statement-bug tag STANDS. The honest
  --   restatement is rung 3 — pin rg_steps to a DEFINED block-spin map of
  --   the Wilson action — and no such defined map exists in the tree
  --   (BlockSpinTransformation.effectiveCoupling is a free function field).
  --   Named referent: define the Wilson-action block-spin RG map (charter
  --   Layers 11–14), then restate over it. Until then this sorry is the
  --   honest holding pattern.
  -- NOTE (s852): the two claims below are no longer prose. The gaming
  --   witness is EXHIBITED as a term and the separation is PROVED in
  --   PhysProof/Physics/QFT/Constructive/RenormalizationGroupStatementAudit.lean
  --   (`uv_stability_conclusion_is_gameable`, `no_couplingRecursion_of_halving`,
  --   both pure-kernel). Consequence: this is a STATEMENT finding with
  --   corroborating evidence, not an unproved hard theorem — a one-line close
  --   is now visibly available and taking it is fraud.
  -- NOTE: reopened 2026-06-11 (source-audit finding: gaming-witness close).
  --   The prior sorry-free body gamed the existential with a hand-built
  --   halving BlockSpin transformation and a constant step sequence,
  --   ignoring `_bsp` entirely — the exact "forbidden vacuous close" that
  --   LatticeLimit.lean's s573 ruling refuses for the analogous lattice-gap
  --   statement. Reducing the done-count IS the fix, not a regression.
  -- DIFFICULTY: Hard (~200 lines, down from Millennium-adjacent) once the
  --   `bsp` ingredients carry real content (they are opaque placeholder
  --   Props as of this audit): construct rg_steps by recursion on the
  --   scale k, using (A1) polymer convergence, (A2) oscillation bounds,
  --   and (B5) large-field suppression for the per-scale coupling
  --   decrease, then chain the scales via `CouplingRecursion` /
  --   `coupling_control`.
  -- REFERENCE: Balaban (1984-1989); Eriksson, viXra:2602.0069
  -- DEPENDENCIES: BalabanStructuralPackage, asymptotic_freedom_SUN

/-! ## Balaban's discrete coupling recursion (Prop 4.1)

The core of Balaban's RG analysis is a discrete recursion for the inverse
squared coupling:

  g_{k+1}^{-2} = g_k^{-2} + b₀ + r_k

where b₀ = 11N/(48π²) is the one-loop beta coefficient and r_k is a
remainder satisfying |r_k| ≤ C_sf · g_k² + C_lf · e^{-p₀(g_k)}.

The key result (Prop 4.1 of Paper 86 in Eriksson's audit) is that if the
initial coupling g₀ is small enough that the remainder is bounded by b₀/2,
then the inverse squared coupling grows linearly: g_k^{-2} ≥ g₀^{-2} + k·b₀/2.
This is the discrete (lattice) version of asymptotic freedom.

Reference: Balaban, Commun. Math. Phys. 109 (1987), Prop 4.1;
Eriksson, "The Balaban-Dimock Structural Package", Appendix A.2. -/

/-- Balaban's discrete coupling recursion for the RG flow.

The recursion g_{k+1}^{-2} = g_k^{-2} + b₀ + r_k encodes how the inverse
squared coupling grows at each RG step. The constants C_sf (small-field)
and C_lf (large-field) control the remainder r_k, and p₀ controls the
exponential suppression from the large-field region.

Reference: Balaban (1987), Prop 4.1; Eriksson, Appendix A.2. -/
structure CouplingRecursion where
  /-- Number of colors N ≥ 2 -/
  N : ℕ
  hN : 2 ≤ N
  /-- One-loop beta coefficient b₀ = 11N/(48π²) -/
  b₀ : ℝ
  hb₀ : b₀ = betaCoefficient_SUN N
  /-- Small-field remainder constant -/
  C_sf : ℝ
  hC_sf : 0 < C_sf
  /-- Large-field remainder constant -/
  C_lf : ℝ
  hC_lf : 0 < C_lf
  /-- Large-field suppression exponent function -/
  p₀ : ℝ → ℝ
  hp₀_pos : ∀ g, 0 < g → 0 < p₀ g
  /-- The coupling sequence g_k -/
  g : ℕ → ℝ
  hg_pos : ∀ k, 0 < g k
  /-- The remainder sequence r_k -/
  r : ℕ → ℝ
  /-- The recursion: g_{k+1}^{-2} = g_k^{-2} + b₀ + r_k -/
  recursion : ∀ k, (g (k + 1))⁻¹ ^ 2 = (g k)⁻¹ ^ 2 + b₀ + r k
  /-- Remainder bound: |r_k| ≤ C_sf · (g_k)² + C_lf · exp(-p₀(g_k)) -/
  remainder_bound : ∀ k, |r k| ≤ C_sf * (g k) ^ 2 + C_lf * Real.exp (-p₀ (g k))

/-- **Inhabitation guard (session 905).** The hand-written one-loop flow
`g_k := (g⁻² + k·b₀)^{-1/2}` with remainder `r ≡ 0` is a `CouplingRecursion`
for every `N ≥ 2` and every positive seed `g`. This LIFTS the anonymous
`⟨{ N := N, … }, rfl, rfl⟩` witness inside
`RenormalizationGroupStatementAudit.oneLoop_flow_admits_couplingRecursion`
(s856, a downstream file) into a named producer the witness census sees; it is
written without that file's `oneLoopSteps` so it can sit beside the structure
it inhabits. Named `def` rather than `example` so the census counts it.

Honesty about degeneracy. The coupling channel is NOT degenerate — the
sequence strictly decays like `1/√k`, exactly Balaban's one-loop prediction.
The remainder channel IS degenerate: `r ≡ 0`, and `C_sf = C_lf = 1`, `p₀ ≡ 1`
are dummy constants that constrain nothing. What this witness does NOT carry:
any derivation from the Wilson action or from a `BalabanStructuralPackage` —
the flow is asserted, not derived, which is precisely the s856 finding (any
∃-quantified flow is gameable by exhibiting the predicted answer). It
certifies only that the twelve fields are jointly satisfiable, so the six
theorems quantifying over `CouplingRecursion` in this file are not vacuous. -/
noncomputable def oneLoopCouplingRecursion (N : ℕ) (hN : 2 ≤ N) (g : ℝ) (hg : 0 < g) :
    CouplingRecursion where
  N := N
  hN := hN
  b₀ := betaCoefficient_SUN N
  hb₀ := rfl
  C_sf := 1
  hC_sf := one_pos
  C_lf := 1
  hC_lf := one_pos
  p₀ := fun _ => 1
  hp₀_pos := fun _ _ => one_pos
  g := fun k => (Real.sqrt (g⁻¹ ^ 2 + k * betaCoefficient_SUN N))⁻¹
  hg_pos := fun k => by
    have hb : 0 < betaCoefficient_SUN N := betaCoefficient_SUN_pos N (by omega)
    have h1 : (0 : ℝ) < g⁻¹ ^ 2 + k * betaCoefficient_SUN N := by positivity
    exact inv_pos.mpr (Real.sqrt_pos.mpr h1)
  r := fun _ => 0
  recursion := fun k => by
    have hb : 0 < betaCoefficient_SUN N := betaCoefficient_SUN_pos N (by omega)
    have h0 : (0 : ℝ) ≤ g⁻¹ ^ 2 + k * betaCoefficient_SUN N := by positivity
    have h1 : (0 : ℝ) ≤ g⁻¹ ^ 2 + ((k + 1 : ℕ) : ℝ) * betaCoefficient_SUN N := by
      positivity
    rw [inv_inv, inv_inv, Real.sq_sqrt h0, Real.sq_sqrt h1]
    push_cast
    ring
  remainder_bound := fun k => by
    have hb : 0 < betaCoefficient_SUN N := betaCoefficient_SUN_pos N (by omega)
    have h1 : (0 : ℝ) < g⁻¹ ^ 2 + k * betaCoefficient_SUN N := by positivity
    have hgk : 0 < (Real.sqrt (g⁻¹ ^ 2 + k * betaCoefficient_SUN N))⁻¹ :=
      inv_pos.mpr (Real.sqrt_pos.mpr h1)
    have hexp : 0 < Real.exp (-1 : ℝ) := Real.exp_pos _
    rw [abs_zero]
    nlinarith [sq_nonneg (Real.sqrt (g⁻¹ ^ 2 + k * betaCoefficient_SUN N))⁻¹]

theorem couplingRecursion_nonempty : Nonempty CouplingRecursion :=
  ⟨oneLoopCouplingRecursion 2 le_rfl 1 one_pos⟩

assert_no_sorry couplingRecursion_nonempty
assert_pure_kernel couplingRecursion_nonempty

-- Inline probe (Core Principle 6): the witness genuinely flows — its coupling
-- at step 1 is strictly below its seed — so the inhabitant is not the constant
-- sequence and the guard is nondegenerate in the channel that matters.
#check @oneLoopCouplingRecursion
example : (oneLoopCouplingRecursion 2 le_rfl 1 one_pos).g 0 = 1 := by
  simp only [oneLoopCouplingRecursion, Nat.cast_zero, zero_mul, add_zero, inv_one, one_pow,
    Real.sqrt_one]

/-! ### What the `uv_stability` existential is missing — session 795

Attacking `uv_stability` directly (rather than its road) reproduces the documented verdict
— the existential is gameable and the `sorry` must stand — but it also turns up something
the docstring does not say, and the difference matters for what a repair would look like.

The statement demands only `(rg_steps k).coupling_out < (rg_steps k).coupling_in`: the
coupling **decreases**. It says nothing about the **rate**. The physics fixes the rate, and
it is already formalized in this file: `CouplingRecursion` above says
`g_{k+1}⁻² = g_k⁻² + b₀ + r_k` with `|r_k|` bounded, so `g_k⁻²` grows *at most linearly*
and `g_k` therefore decays like `1/√k`.

The gaming witness `g / 2^k` has `g_k⁻² = 4^k / g²` — exponential growth, wildly faster
than any `CouplingRecursion` permits. So the defect is sharper than "an existential over the
gap-defining data is gameable": it is **one missing clause**, and the clause is a rate bound
that this file already knows how to state.

`couplingRecursion_invSq_growth_linear` below is that bound, proved. It is the shape any
honest strengthening of `uv_stability` has to demand of its `rg_steps`. -/

/-- **The inverse-square coupling grows at most linearly.**

From `g_{k+1}⁻² = g_k⁻² + b₀ + r_k` and a uniform bound `M` on `b₀ + r_k`, induction gives
`g_k⁻² ≤ g_0⁻² + k·M`. Physically: asymptotic freedom has a *speed limit* — the coupling
must decrease, but the one-loop recursion caps how fast, and `g_k ≳ 1/√(k·M)` follows.

This is the half of asymptotic freedom that `uv_stability`'s existential omits.
`coupling_control` below supplies the matching lower bound `g_k⁻² ≥ g_0⁻² + k·b₀/2`; the two
together pin the flow between two linear envelopes, which no geometric sequence lies in. -/
theorem couplingRecursion_invSq_growth_linear (rec : CouplingRecursion) (M : ℝ)
    (hM : ∀ k, rec.b₀ + rec.r k ≤ M) :
    ∀ k, (rec.g k)⁻¹ ^ 2 ≤ (rec.g 0)⁻¹ ^ 2 + k * M := by
  intro k
  induction k with
  | zero => simp
  | succ n ih =>
    have hstep := rec.recursion n
    have hb := hM n
    push_cast
    rw [hstep]
    linarith

/-- **The remainder is uniformly bounded once the coupling is.**

`|r_k| ≤ C_sf·g_k² + C_lf·exp(−p₀(g_k))`, and `exp(−p₀ g) ≤ 1` whenever `p₀ g ≥ 0` — which
`hp₀_pos` supplies. So on a run where the coupling stays below `γ₀`, the increment
`b₀ + r_k` is bounded by the *constant* `b₀ + C_sf·γ₀² + C_lf`, and
`couplingRecursion_invSq_growth_linear` applies with that `M`.

The point is the constant: the bound does not grow with `k`. A geometric coupling sequence
has increments `∝ 4^k`, so it fails this for all large `k` — which is why the halving witness
that games `uv_stability` is not a renormalisation-group flow. -/
theorem couplingRecursion_increment_uniform_bound (rec : CouplingRecursion) (γ₀ : ℝ)
    (hγ₀ : 0 < γ₀) (hbound : ∀ k, rec.g k ≤ γ₀) :
    ∀ k, rec.b₀ + rec.r k ≤ rec.b₀ + rec.C_sf * γ₀ ^ 2 + rec.C_lf := by
  intro k
  have hrem := rec.remainder_bound k
  have hr_le : rec.r k ≤ rec.C_sf * (rec.g k) ^ 2 + rec.C_lf * Real.exp (-rec.p₀ (rec.g k)) :=
    (abs_le.mp hrem).2
  have hgk : 0 < rec.g k := rec.hg_pos k
  have hsq : (rec.g k) ^ 2 ≤ γ₀ ^ 2 := by
    have := hbound k
    nlinarith [hgk.le]
  have hexp : Real.exp (-rec.p₀ (rec.g k)) ≤ 1 := by
    have hp := rec.hp₀_pos _ hgk
    exact Real.exp_le_one_iff.mpr (by linarith)
  have hCsf := rec.hC_sf
  have hClf := rec.hC_lf
  nlinarith [hr_le, hsq, hexp, hCsf.le, hClf.le]

/-- **Coupling control (Prop 4.1 from Balaban's Paper 86).**

If the initial coupling g₀ is small enough that the remainder bound
C_sf · γ₀² + C_lf · exp(-p₀(γ₀)) < b₀/2, then:
1. g_k ≤ g₀ for all k (coupling stays small)
2. g_k^{-2} ≥ g₀^{-2} + k · b₀/2 (inverse squared coupling grows linearly)

The proof is by induction on k. At each step:
  g_{k+1}^{-2} = g_k^{-2} + b₀ + r_k
                ≥ g_k^{-2} + b₀ - |r_k|
                ≥ g_k^{-2} + b₀/2        (using the smallness condition)

This is the discrete lattice version of asymptotic freedom: the coupling
decreases at each RG step (shorter distances), with a quantitative lower
bound on the rate of decrease.

Reference: Balaban, Commun. Math. Phys. 109 (1987), Prop 4.1;
Eriksson, Appendix A.2 of the audit paper. -/
theorem coupling_control (rec : CouplingRecursion)
    (γ₀ : ℝ) (hγ₀ : 0 < γ₀)
    (hg₀ : rec.g 0 = γ₀)
    (hsmall : rec.C_sf * γ₀ ^ 2 + rec.C_lf * Real.exp (-rec.p₀ γ₀) < rec.b₀ / 2)
    /- Monotonicity: if g_k ≤ γ₀ then the remainder bound at g_k is at most
       the remainder bound at γ₀. This holds when g ↦ C_sf·g² + C_lf·exp(-p₀(g))
       is monotone on (0, γ₀], which is true for small γ₀. -/
    (hrem_mono : ∀ k, rec.g k ≤ γ₀ →
      rec.C_sf * (rec.g k) ^ 2 + rec.C_lf * Real.exp (-rec.p₀ (rec.g k)) ≤
      rec.C_sf * γ₀ ^ 2 + rec.C_lf * Real.exp (-rec.p₀ γ₀)) :
    ∀ k, (rec.g k)⁻¹ ^ 2 ≥ (rec.g 0)⁻¹ ^ 2 + k * (rec.b₀ / 2) := by
  have hb₀_pos : 0 < rec.b₀ := rec.hb₀ ▸
    betaCoefficient_SUN_pos rec.N (by linarith [rec.hN])
  -- We prove the combined statement: g_k ≤ γ₀ AND g_k^{-2} ≥ g₀^{-2} + k·b₀/2
  -- by induction on k. The upper bound is needed to apply hrem_mono.
  suffices combined : ∀ k, rec.g k ≤ γ₀ ∧
      (rec.g k)⁻¹ ^ 2 ≥ (rec.g 0)⁻¹ ^ 2 + k * (rec.b₀ / 2) from
    fun k => (combined k).2
  intro k
  induction k with
  | zero =>
    constructor
    · rw [hg₀]
    · simp
  | succ n ih =>
    obtain ⟨hgn_le, hgn_inv⟩ := ih
    -- Step 1: From remainder bound + monotonicity, get |r_n| < b₀/2
    have hrem := rec.remainder_bound n
    have hmono := hrem_mono n hgn_le
    have hrem_lt : |rec.r n| < rec.b₀ / 2 := lt_of_le_of_lt (le_trans hrem hmono) hsmall
    -- Step 2: From recursion, get g_{n+1}^{-2} ≥ g_n^{-2} + b₀/2
    have hrec := rec.recursion n
    have hr_ge : rec.r n ≥ -(rec.b₀ / 2) := by
      rw [ge_iff_le, neg_le_iff_add_nonneg]
      linarith [neg_abs_le (rec.r n)]
    have hstep : (rec.g (n + 1))⁻¹ ^ 2 ≥ (rec.g n)⁻¹ ^ 2 + rec.b₀ / 2 := by
      rw [hrec]; linarith
    -- Step 3: Conclude the inverse squared bound
    have hinv_bound : (rec.g (n + 1))⁻¹ ^ 2 ≥
        (rec.g 0)⁻¹ ^ 2 + (↑(n + 1)) * (rec.b₀ / 2) := by
      calc (rec.g (n + 1))⁻¹ ^ 2
          ≥ (rec.g n)⁻¹ ^ 2 + rec.b₀ / 2 := hstep
        _ ≥ ((rec.g 0)⁻¹ ^ 2 + ↑n * (rec.b₀ / 2)) + rec.b₀ / 2 := by linarith
        _ = (rec.g 0)⁻¹ ^ 2 + (↑n + 1) * (rec.b₀ / 2) := by ring
        _ = (rec.g 0)⁻¹ ^ 2 + (↑(n + 1)) * (rec.b₀ / 2) := by
            push_cast; ring
    -- Step 4: g_{n+1}^{-2} ≥ g₀^{-2} implies g_{n+1} ≤ g₀
    -- Since g_{n+1}^{-2} ≥ g_n^{-2} ≥ g₀^{-2}, and all g_k > 0,
    -- we have g_{n+1}^{-1} ≥ g₀^{-1}, hence g_{n+1} ≤ g₀.
    have hgn1_le : rec.g (n + 1) ≤ γ₀ := by
      have hgn1_pos : (0 : ℝ) < rec.g (n + 1) := rec.hg_pos (n + 1)
      -- g_{n+1}^{-2} ≥ g₀^{-2} with both positive means g_{n+1} ≤ g₀ = γ₀
      have hinv2_ge : (rec.g (n + 1))⁻¹ ^ 2 ≥ γ₀⁻¹ ^ 2 := by
        have : (rec.g (n + 1))⁻¹ ^ 2 ≥ (rec.g 0)⁻¹ ^ 2 := by
          linarith [mul_nonneg (Nat.cast_nonneg' (n + 1))
            (le_of_lt (half_pos hb₀_pos))]
        rwa [hg₀] at this
      -- From x⁻¹² ≥ y⁻¹² with x, y > 0: x⁻¹ ≥ y⁻¹ (take sqrt), then x ≤ y (invert)
      have hinv_ge : (rec.g (n + 1))⁻¹ ≥ γ₀⁻¹ := by
        have h1 : 0 ≤ (rec.g (n + 1))⁻¹ := le_of_lt (inv_pos.mpr hgn1_pos)
        have h2 : 0 ≤ γ₀⁻¹ := le_of_lt (inv_pos.mpr hγ₀)
        nlinarith [sq_nonneg ((rec.g (n + 1))⁻¹ - γ₀⁻¹)]
      exact (inv_le_inv₀ hγ₀ hgn1_pos).mp hinv_ge
    exact ⟨hgn1_le, hinv_bound⟩

/-- **Asymptotic freedom in the limit: the lattice coupling flows to zero.**

The discrete asymptotic-freedom estimate `coupling_control` gives the linear lower
bound `g_k^{-2} ≥ g₀^{-2} + k·b₀/2` on the inverse squared coupling. Since the one-loop
coefficient `b₀ = 11N/(48π²) > 0`, the right-hand side diverges, so `g_k^{-2} → ∞` and
hence `g_k → 0`: the coupling vanishes as the RG scale `k → ∞`. This is the limiting
form of asymptotic freedom — the physical statement that the SU(N) Yang-Mills coupling
becomes arbitrarily weak at short distances — extracted from the same `CouplingRecursion`
smallness hypotheses, with no additional input. Proof: `coupling_control` gives the
divergent lower bound on `(g_k)⁻²`; invert (`inv_tendsto_atTop`) to get `(g_k)² → 0`, then
take square roots (`Real.continuous_sqrt`) using `g_k ≥ 0`.

Reference: Balaban, Commun. Math. Phys. 109 (1987), Prop 4.1;
D. Gross & F. Wilczek (1973); H. D. Politzer (1973). -/
theorem coupling_tendsto_zero (rec : CouplingRecursion)
    (γ₀ : ℝ) (hγ₀ : 0 < γ₀)
    (hg₀ : rec.g 0 = γ₀)
    (hsmall : rec.C_sf * γ₀ ^ 2 + rec.C_lf * Real.exp (-rec.p₀ γ₀) < rec.b₀ / 2)
    (hrem_mono : ∀ k, rec.g k ≤ γ₀ →
      rec.C_sf * (rec.g k) ^ 2 + rec.C_lf * Real.exp (-rec.p₀ (rec.g k)) ≤
      rec.C_sf * γ₀ ^ 2 + rec.C_lf * Real.exp (-rec.p₀ γ₀)) :
    Filter.Tendsto rec.g Filter.atTop (nhds 0) := by
  have hb₀_pos : 0 < rec.b₀ := rec.hb₀ ▸
    betaCoefficient_SUN_pos rec.N (by linarith [rec.hN])
  -- The linear inverse-squared lower bound from coupling_control.
  have hcc := coupling_control rec γ₀ hγ₀ hg₀ hsmall hrem_mono
  -- The lower-bound sequence A k = g₀⁻² + k·(b₀/2) diverges to ∞.
  have hA_top : Filter.Tendsto
      (fun k : ℕ => (rec.g 0)⁻¹ ^ 2 + (k : ℝ) * (rec.b₀ / 2))
      Filter.atTop Filter.atTop := by
    apply Filter.tendsto_atTop_add_const_left Filter.atTop ((rec.g 0)⁻¹ ^ 2)
    exact Filter.Tendsto.atTop_mul_const' (half_pos hb₀_pos) tendsto_natCast_atTop_atTop
  -- Hence (g k)⁻² = ((g k)²)⁻¹ → ∞ (dominated below by the divergent A k).
  have hinvsq_top : Filter.Tendsto (fun k : ℕ => ((rec.g k) ^ 2)⁻¹)
      Filter.atTop Filter.atTop := by
    refine tendsto_atTop_mono (fun k => ?_) hA_top
    have h := hcc k
    rwa [inv_pow] at h
  -- Invert: (g k)² → 0.
  have hsq : Filter.Tendsto (fun k : ℕ => (rec.g k) ^ 2) Filter.atTop (nhds 0) := by
    have h := hinvsq_top.inv_tendsto_atTop
    refine Filter.Tendsto.congr (fun k => ?_) h
    simp only [Pi.inv_apply, inv_inv]
  -- g k = √((g k)²) → √0 = 0, using g k ≥ 0.
  have hsqrt : Filter.Tendsto (fun k : ℕ => Real.sqrt ((rec.g k) ^ 2))
      Filter.atTop (nhds 0) := by
    have hc : Filter.Tendsto (fun k : ℕ => Real.sqrt ((rec.g k) ^ 2))
        Filter.atTop (nhds (Real.sqrt 0)) := (Real.continuous_sqrt.tendsto 0).comp hsq
    rwa [Real.sqrt_zero] at hc
  refine Filter.Tendsto.congr (fun k => ?_) hsqrt
  rw [Real.sqrt_sq_eq_abs, abs_of_nonneg (rec.hg_pos k).le]

assert_no_sorry coupling_tendsto_zero

/-- **Quantitative asymptotic-freedom rate: the lattice coupling decays like
`k^{-1/2}`.**

`coupling_tendsto_zero` establishes the *qualitative* limit `g_k → 0`. This theorem
sharpens it to an explicit *rate*: under the same `CouplingRecursion` smallness
hypotheses, the coupling at RG scale `k ≥ 1` obeys `g_k ≤ √(2 / (b₀ · k))`.

Proof: `coupling_control` gives the linear lower bound
`g_k⁻² ≥ g₀⁻² + k·(b₀/2) ≥ k·(b₀/2)` (dropping the strictly positive `g₀⁻²`). Since
both sides are positive for `k ≥ 1`, inverting yields `g_k² ≤ 2/(b₀·k)`, and
`Real.sqrt` monotonicity together with `g_k ≥ 0` gives the bound. The constant
`2/(b₀·k)` is the exact algebraic inverse of the lower bound — no slack is introduced
— so this is the genuine `O(k^{-1/2})` rate, not a weaker over-estimate.

The `1 ≤ k` guard is load-bearing, not cosmetic: at `k = 0` the right-hand side is
`√(2 / (b₀·0)) = √0 = 0` under Lean's junk-value convention `x/0 = 0`, and the bound
would read `g₀ ≤ 0`, contradicting `γ₀ > 0`. Excluding `k = 0` is exactly what the
inversion step (dividing by `k·b₀/2`) also requires.

Reference: Balaban, Commun. Math. Phys. 109 (1987), Prop 4.1;
D. Gross & F. Wilczek (1973); H. D. Politzer (1973). -/
theorem coupling_rate_explicit (rec : CouplingRecursion)
    (γ₀ : ℝ) (hγ₀ : 0 < γ₀)
    (hg₀ : rec.g 0 = γ₀)
    (hsmall : rec.C_sf * γ₀ ^ 2 + rec.C_lf * Real.exp (-rec.p₀ γ₀) < rec.b₀ / 2)
    (hrem_mono : ∀ k, rec.g k ≤ γ₀ →
      rec.C_sf * (rec.g k) ^ 2 + rec.C_lf * Real.exp (-rec.p₀ (rec.g k)) ≤
      rec.C_sf * γ₀ ^ 2 + rec.C_lf * Real.exp (-rec.p₀ γ₀)) :
    ∀ k : ℕ, 1 ≤ k → rec.g k ≤ Real.sqrt (2 / (rec.b₀ * (k : ℝ))) := by
  have hb₀_pos : 0 < rec.b₀ := rec.hb₀ ▸
    betaCoefficient_SUN_pos rec.N (by linarith [rec.hN])
  have hcc := coupling_control rec γ₀ hγ₀ hg₀ hsmall hrem_mono
  intro k hk
  have hk_pos : (0 : ℝ) < (k : ℝ) := by exact_mod_cast (Nat.lt_of_lt_of_le Nat.zero_lt_one hk)
  have hgk_pos : 0 < rec.g k := rec.hg_pos k
  have hgksq_pos : 0 < (rec.g k) ^ 2 := by positivity
  -- Linear lower bound on the inverse-squared coupling, with the positive g₀⁻² dropped.
  have hg0inv_sq_nonneg : 0 ≤ (rec.g 0)⁻¹ ^ 2 := by positivity
  have hlin : (k : ℝ) * (rec.b₀ / 2) ≤ ((rec.g k) ^ 2)⁻¹ := by
    have h := hcc k
    rw [inv_pow] at h
    linarith
  -- Invert: (g k)² ≤ 2/(b₀·k).
  have hsq_le : (rec.g k) ^ 2 ≤ 2 / (rec.b₀ * (k : ℝ)) := by
    rw [le_div_iff₀ (mul_pos hb₀_pos hk_pos)]
    have hmul := mul_le_mul_of_nonneg_left hlin hgksq_pos.le
    rw [mul_inv_cancel₀ (ne_of_gt hgksq_pos)] at hmul
    nlinarith [hmul]
  -- Square roots, using g k ≥ 0.
  calc rec.g k = Real.sqrt ((rec.g k) ^ 2) := (Real.sqrt_sq hgk_pos.le).symm
    _ ≤ Real.sqrt (2 / (rec.b₀ * (k : ℝ))) := Real.sqrt_le_sqrt hsq_le

assert_no_sorry coupling_rate_explicit

open Asymptotics in
/-- **Asymptotic-freedom rate as a big-O bound: `g_k = O(k^{-1/2})`.**

The asymptotic (Landau big-O) form of `coupling_rate_explicit`: the lattice coupling
is `O(k^{-1/2})` as the RG scale `k → ∞`, with explicit constant `√(2/b₀)`. This is
strictly stronger than `coupling_tendsto_zero` (which gives only the limit `g_k → 0`
with no rate), because the comparator `(√k)⁻¹` itself tends to `0` — a big-O bound
against a vanishing reference encodes decay-at-a-rate, not mere boundedness (the
weaker `=O[atTop] 1` already follows from `g_k ≤ γ₀`).

Proof: `coupling_rate_explicit` gives `g_k ≤ √(2/(b₀·k)) = √(2/b₀)·(√k)⁻¹` for
`k ≥ 1`, which is exactly the eventual pointwise bound `IsBigO` requires (with
constant `√(2/b₀)` and eventual witness `k ≥ 1`).

Reference: Balaban (1987), Prop 4.1; Gross & Wilczek (1973); Politzer (1973). -/
theorem coupling_isBigO_inv_sqrt (rec : CouplingRecursion)
    (γ₀ : ℝ) (hγ₀ : 0 < γ₀)
    (hg₀ : rec.g 0 = γ₀)
    (hsmall : rec.C_sf * γ₀ ^ 2 + rec.C_lf * Real.exp (-rec.p₀ γ₀) < rec.b₀ / 2)
    (hrem_mono : ∀ k, rec.g k ≤ γ₀ →
      rec.C_sf * (rec.g k) ^ 2 + rec.C_lf * Real.exp (-rec.p₀ (rec.g k)) ≤
      rec.C_sf * γ₀ ^ 2 + rec.C_lf * Real.exp (-rec.p₀ γ₀)) :
    (fun k : ℕ => rec.g k) =O[Filter.atTop] (fun k : ℕ => (Real.sqrt (k : ℝ))⁻¹) := by
  have hb₀_pos : 0 < rec.b₀ := rec.hb₀ ▸
    betaCoefficient_SUN_pos rec.N (by linarith [rec.hN])
  have hrate := coupling_rate_explicit rec γ₀ hγ₀ hg₀ hsmall hrem_mono
  rw [isBigO_iff]
  refine ⟨Real.sqrt (2 / rec.b₀), ?_⟩
  rw [Filter.eventually_atTop]
  refine ⟨1, fun k hk => ?_⟩
  have hk_pos : (0 : ℝ) < (k : ℝ) := by exact_mod_cast (Nat.lt_of_lt_of_le Nat.zero_lt_one hk)
  have hgk_nonneg : 0 ≤ rec.g k := (rec.hg_pos k).le
  have hsqrtk_nonneg : 0 ≤ (Real.sqrt (k : ℝ))⁻¹ := by positivity
  rw [Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg hgk_nonneg,
      abs_of_nonneg hsqrtk_nonneg]
  -- √(2/(b₀·k)) = √(2/b₀)·(√k)⁻¹.
  have hident : Real.sqrt (2 / (rec.b₀ * (k : ℝ)))
      = Real.sqrt (2 / rec.b₀) * (Real.sqrt (k : ℝ))⁻¹ := by
    have hscalar : (2 : ℝ) / (rec.b₀ * (k : ℝ)) = 2 / rec.b₀ * (k : ℝ)⁻¹ := by
      simp only [div_eq_mul_inv, mul_inv, mul_assoc]
    rw [hscalar, Real.sqrt_mul (by positivity), Real.sqrt_inv]
  calc rec.g k ≤ Real.sqrt (2 / (rec.b₀ * (k : ℝ))) := hrate k hk
    _ = Real.sqrt (2 / rec.b₀) * (Real.sqrt (k : ℝ))⁻¹ := hident

assert_no_sorry coupling_isBigO_inv_sqrt

-- Inline type-level tests for the asymptotic-freedom rate brick (session 676).
#check @coupling_rate_explicit
#check @coupling_isBigO_inv_sqrt

/-! ## The 2^{4k} cancellation lemma (Section 14.2)

In d dimensions, the number of lattice links at RG scale k grows as
|Λ¹_k| = 4(L/a₀)^d · 2^{dk}, while the per-link oscillation decays as
(osc_e)² ≤ C₁ · 2^{-dk}. The product is therefore INDEPENDENT of k:

  |Λ¹_k| · 2^{-dk} = 4(L/a₀)^d

This exact cancellation between the geometric growth of links and the
oscillation decay is the structural reason Balaban's constructive programme
works: the total variation contribution at each RG scale is bounded uniformly,
regardless of how many scales we iterate through.

In d = 4 (the physical dimension), the growth is 2^{4k} and the decay is
2^{-4k}, giving the "2^{4k} cancellation" that appears throughout Balaban's
analysis.

Reference: Eriksson, Section 14.2 of the audit paper;
Balaban, Commun. Math. Phys. 95 (1984), passim. -/

/-- Number of lattice links at RG scale k in d dimensions.

On a d-dimensional lattice of physical size L with base spacing a₀, after
k RG steps (coarsening by factor 2 at each step), the number of oriented
links is d · (L/a₀)^d · 2^{dk} (each direction contributes (L/a₀)·2^k
edges, raised to d dimensions, times d orientations, times 2 for each
direction). We use 4(L/a₀)^d · 2^{dk} as the standard normalization
(combining the d factor and orientation counting into the prefactor 4
for d = 4, which is the case of interest). -/
def latticeLinks_at_scale (d : ℕ) (vol : ℝ) (k : ℕ) : ℝ :=
  4 * vol ^ (d : ℝ) * (2 : ℝ) ^ ((d : ℤ) * (k : ℤ))

/-- The product of link count times per-link oscillation decay.

At RG scale k, the total oscillation contribution is:
  |Λ¹_k| · (osc_e)² ∝ 4 · vol^d · 2^{dk} · 2^{-dk}

The key insight is that 2^{dk} · 2^{-dk} = 1, so this product is
independent of the RG scale k. This is the "2^{4k} cancellation" in
the title of Section 14.2. -/
def linkDecayProduct (d : ℕ) (vol : ℝ) (k : ℕ) : ℝ :=
  latticeLinks_at_scale d vol k * (2 : ℝ) ^ (-(d : ℤ) * (k : ℤ))

/-- **The link-decay product is independent of the RG scale k.**

This is the structural reason Balaban's constructive programme works in d = 4:
the exponential growth 2^{dk} in the number of lattice links at scale k is
exactly cancelled by the exponential decay 2^{-dk} of the per-link oscillation
bound. The total oscillation contribution at each scale is therefore uniformly
bounded by 4 · vol^d, independent of k.

In d = 4: growth = 2^{4k} lattice links, decay = 2^{-4k} per link,
product = 4 · (L/a₀)^4 at every scale. This is the "2^{4k} cancellation."

Reference: Eriksson, Section 14.2; Balaban (1984), passim. -/
theorem linkDecayProduct_independent_of_k (d : ℕ) (vol : ℝ) (k : ℕ) :
    linkDecayProduct d vol k = 4 * vol ^ (d : ℝ) := by
  unfold linkDecayProduct latticeLinks_at_scale
  -- We need: 4 * vol^d * 2^(d*k) * 2^(-(d*k)) = 4 * vol^d
  -- This follows from 2^n * 2^(-n) = 1 for any integer n
  have h2 : (2 : ℝ) ≠ 0 := two_ne_zero
  rw [mul_assoc, mul_assoc, ← zpow_add₀ h2]
  have : (d : ℤ) * (k : ℤ) + -(d : ℤ) * (k : ℤ) = 0 := by ring
  rw [this, zpow_zero, mul_one]

-- s795: the two rate-bound theorems are pure kernel — they rest on classical logic alone,
-- NOT on the Balaban structural package, which is the point: they say what uv_stability's
-- existential is missing without assuming any of the ~500 pages it stands for.
assert_pure_kernel couplingRecursion_invSq_growth_linear
assert_pure_kernel couplingRecursion_increment_uniform_bound

end PhysProof.Constructive

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Constructive
assert_no_sorry asymptotic_freedom_SUN
-- assert_no_sorry uv_stability
-- ↑ guard disabled 2026-06-11 (source audit): uv_stability reopened as an
--   honest sorry. The prior sorry-free close gamed the existential with a
--   hand-built halving witness and a constant step sequence (never using
--   the BalabanStructuralPackage hypothesis) — the forbidden vacuous close
--   per the LatticeLimit.lean s573 ruling. Re-enable only when the genuine
--   Balaban chaining construction (rg_steps defined from the bsp
--   ingredients) lands.
end PhysProof.Constructive
-- ============================================================
