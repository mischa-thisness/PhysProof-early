/- @dashboard
id: hidden_symmetry
label: Hidden Symmetry (Gullstrand–Painlevé pullback)
phase: 10
difficulty: easy
blocks:
blockedBy: hawking_area_theorem
witness_level: intended
domain: cosmology_gravity
desc: The symmetry Liu & Tegmark's network "found in about an hour", verified exactly. Eight theorems on the (t, r) block of the Schwarzschild metric (G = c = 1, signature (−,+)): (i) the Gullstrand–Painlevé chart T = t + f(r), f' = √(2M/r)/(1 − 2M/r), pulls the Schwarzschild block back to the GP block — Jᵀ g J = g' is an exact matrix identity for every M > 0 and r > 2M; (ii) the T = const slice has radial entry 1, the Euclidean value; (iii) at r = 2M the GP block is the finite matrix !![0, 1; 1, 1]; (iv) the Schwarzschild rr-entry exceeds any bound B at some r > 2M; (v) the Jacobian is unimodular, det J = 1; (vi) det g_GP = −1 wherever 2M/r ≥ 0 and (vii) det g_Schw = −1 off the horizon, so the GP chart is a nondegenerate Lorentzian metric through and inside the horizon. Zero sorrys, zero axioms.
relevance: Tegmark's IPAM 2026 lecture (12:26–14:33) uses the Gullstrand–Painlevé rediscovery as the flagship example of a hidden symmetry that a symmetry-loss PDE finds automatically — "it took about an hour" for a result that historically took years. This module pins down what is being rediscovered — an exact coordinate identity, not an approximation — and its payoff: Schwarzschild's "you die at r = 2M" (13:28) is a property of the chart, not the geometry. What the network found is kernel-checkable; whether a network finds it is an empirical claim this module does not make.
diffRationale: Easy. 2×2 real matrices with explicit entries; the pullback closes by fin_cases + field_simp + one linear_combination on β² = 1 − A; horizon regularity is div_self + Real.sqrt_one; unboundedness is a concrete witness r = 2M + 2M/(max B 1 + 1); the determinants are det_fin_two_of. Zero sorrys, zero axioms.
ref: Liu & Tegmark, Phys. Rev. Lett. 128, 180201 (2022), App. D; Painlevé, C. R. Acad. Sci. 173, 677 (1921); Gullstrand, Ark. Mat. Astron. Fys. 16(8), 1 (1922); Schwarzschild, Sitzungsber. Preuss. Akad. Wiss. 189 (1916); Hamilton & Lisle, Am. J. Phys. 76, 519 (2008); Tegmark, IPAM 2026 lecture 12:26–14:33
url: https://physproof.thisness.us/extractable-fraction
links:
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Liu & Tegmark 2022, Machine-learning hidden symmetries | https://doi.org/10.1103/PhysRevLett.128.180201 | paper
  - Hamilton & Lisle 2008, The river model of black holes | https://doi.org/10.1119/1.2830526 | paper
  - Tegmark, IPAM 2026 lecture (YouTube nRrt7AczYV4) | https://www.youtube.com/watch?v=nRrt7AczYV4 | paper
-/

/- NARRATIVE
Liu and Tegmark (Phys. Rev. Lett. 128, 180201, 2022) train a neural diffeomorphism
z' = z + f_NN(z) to minimize a symmetry loss: the mean-square residual of a
generalized-symmetry condition L̂T = 0 — translation invariance L̂_j = ∂_j, or Lie
invariance under a generator K_j z·∇ — normalized by the field's own scale. Fed the
Schwarzschild metric in Cartesian form, the network finds the transformation to
Gullstrand–Painlevé coordinates, t' = t + 2M[2u + ln((u−1)/(u+1))] with u = √(r/2M),
under which (their Appendix D) "we obtain a spatial metric which, remarkably, is the
same as for Euclidean space". Tegmark's IPAM 2026 lecture (12:26–14:33) tells this as
the flagship story of a hidden symmetry — the years it took the field to see that the
Schwarzschild singularity at r = 2M belonged to the chart and not to the geometry,
against "it took about an hour" for the loss to find the chart that shows it.

This module verifies the symmetry, exactly, on the block where it lives.

THE PULLBACK (`gp_pullback`). Write A = 1 − 2M/r and β = √(2M/r). The transformation
above has derivative f'(r) = β/A (differentiate: dt'/dr = u/(u² − 1) = β/A), so the
substitution t = T − f(r) has Jacobian J = !![1, −β/A; 0, 1], columns ∂/∂T and ∂/∂r
of (t, r). The theorem is the matrix identity Jᵀ · g_Schw · J = g_GP for every M > 0
and r > 2M, with g_Schw = !![−A, 0; 0, 1/A] and g_GP = !![−A, β; β, 1]. Three entries
close by field arithmetic; the one non-trivial entry, the rr-entry
−A·(β/A)² + 1/A = (1 − β²)/A, reduces to β² = 1 − A, which is the definition of β.

THE FLAT SLICE (`gp_slice_flat`). g_GP 1 1 = 1: the T = const slice carries dr² with
unit coefficient. Because r is unchanged by the transformation, the (θ, φ) block
r² dΩ² is the same in both charts, so the slice metric is dr² + r² dΩ² — Euclidean
space in spherical coordinates. This is the "hidden translational symmetry" the loss
discovers: the spatial sections of a Schwarzschild black hole are ordinary flat
space, and it is the flow — the off-diagonal β dT dr — that carries the gravity.

REGULARITY AT THE HORIZON (`gp_regular_at_horizon`, `gpTR_det`,
`schwarzschild_rr_unbounded_near_horizon`). At r = 2M the GP block is the finite
matrix !![0, 1; 1, 1], and `gpTR_det` gives det g_GP = −1 wherever 2M/r ≥ 0 — through
the horizon and inside it — so the chart stays a nondegenerate Lorentzian metric. The
Schwarzschild rr-entry 1/(1 − 2M/r), by contrast, exceeds any bound B at some r > 2M
(witness r = 2M + 2M/(max B 1 + 1)). Same geometry, two charts: one blows up, the
other does not. That is the entire content of "you die at r = 2M" (13:28) being a
coordinate artefact.

UNIMODULARITY (`gpJacobian_det`, `schwarzschildTR_det`). det J = 1, so the pullback
is a genuine change of coordinates and not a rescaling, consistent with
det g_Schw = det g_GP = −1 off the horizon.

Honest scope. (1) We verify that the symmetry EXISTS: the identity is exact and
kernel-checked. We prove nothing about whether a neural network, a symmetry loss, or
a training run finds it — that is an empirical claim about Liu and Tegmark's
experiment, which this module records and does not assess. (2) Only the (t, r) block
is formalized; the angular block is identical in both charts and is omitted rather
than proved identical. (3) "The slice is flat" is proved as the radial entry being 1;
the Euclidean reading of dr² + r² dΩ² is stated in prose, not formalized as a
curvature computation. (4) The chart is the ingoing one (t = T − f(r), f' > 0,
g_Tr = +β in signature (−,+)); Liu and Tegmark write the same metric in Cartesian
form with signature (+,−,−,−), g_tt = 1 − 2M/r, g_ti = −√(2M/r) x^i/r, g_ij = −δ_ij.
(5) The transformation is defined by its derivative; the closed form
2M[2u + ln((u−1)/(u+1))] is quoted from the paper and not differentiated in Lean.
-/

/- PLAIN
Picture a black hole as a **river of space** flowing into a drain. On the map that Schwarzschild drew in 1916 the grid lines bunch up without limit at the drain's rim, and it looks as though anything crossing the rim is destroyed. Painlevé and Gullstrand drew a second map a few years later: on theirs the ground is an ordinary flat grid, and the only thing happening is that the water moves faster as it nears the drain, reaching the speed of light exactly at the rim. Nothing tears. This file proves, entry by entry, that the two maps describe the *same* river — one converts to the other by an exact rule with no stretching (the conversion has "volume factor" one) — that on the second map the rim is a perfectly ordinary place, and that on the first map the numbers there exceed any bound you care to name. The story in Tegmark's lecture is that a neural network found the second map in about an hour; this file checks that the second map is right, not that a network can find it.
confidence: 82
breaks: the river image (Hamilton & Lisle 2008) is a faithful reading of the Gullstrand–Painlevé chart, but the file only formalizes the time–radius block of the metric; "flat ground" is proved as one matrix entry equalling 1 plus the observation that the angular part is untouched, not as a curvature computation; and nothing here touches the neural network — the hour-long discovery is reported, not verified.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
  <g stroke="var(--text3)">
    <line x1="8" y1="20" x2="72" y2="20"/>
    <line x1="8" y1="40" x2="72" y2="40"/>
    <line x1="8" y1="60" x2="72" y2="60"/>
    <line x1="20" y1="8" x2="20" y2="72"/>
    <line x1="40" y1="8" x2="40" y2="72"/>
    <line x1="60" y1="8" x2="60" y2="72"/>
  </g>
  <g stroke="var(--green)" stroke-width="2">
    <path d="M8 12 C 22 14, 30 24, 35 33"/>
    <path d="M72 12 C 58 14, 50 24, 45 33"/>
    <path d="M8 68 C 22 66, 30 56, 35 47"/>
    <path d="M72 68 C 58 66, 50 56, 45 47"/>
  </g>
  <g stroke="var(--amber)" stroke-width="1.6">
    <path d="M12 40 L 31 40"/>
    <path d="M27 36 L 31 40 L 27 44"/>
    <path d="M68 40 L 49 40"/>
    <path d="M53 36 L 49 40 L 53 44"/>
  </g>
  <circle cx="40" cy="40" r="7" stroke="var(--red)" stroke-width="2"/>
  <circle cx="40" cy="40" r="2" fill="var(--red)" stroke="var(--red)"/>
  <text x="50" y="77" font-size="7" fill="var(--text2)" stroke="none">r = 2M</text>
</svg>
-/

/- REFERENCES
PAPER: Liu & Tegmark, "Machine-learning hidden symmetries", Phys. Rev. Lett. 128, 180201 (2022)
  url: https://arxiv.org/abs/2109.09721
  doi: 10.1103/PhysRevLett.128.180201
  "A neural diffeomorphism z' = z + f_NN(z) trained to minimize a symmetry loss — the normalized residual of a generalized-symmetry PDE L̂T = 0 — rediscovers the Gullstrand–Painlevé form of the Schwarzschild metric. Appendix D: under the transformation t' = t + 2M[2u + ln((u−1)/(u+1))], u = √(r/2M), 'we obtain a spatial metric which, remarkably, is the same as for Euclidean space'. This module verifies the identity the network found."

PAPER: Painlevé, "La mécanique classique et la théorie de la relativité", C. R. Acad. Sci. (Paris) 173, 677–680 (1921)
  "First appearance of the regular chart: T = t + f(r) with f' = √(2M/r)/(1 − 2M/r)."

PAPER: Gullstrand, "Allgemeine Lösung des statischen Einkörperproblems in der Einsteinschen Gravitationstheorie", Arkiv för Matematik, Astronomi och Fysik 16(8), 1–15 (1922)
  "Independent derivation of the same chart; hence Gullstrand–Painlevé."

PAPER: Schwarzschild, "Über das Gravitationsfeld eines Massenpunktes nach der Einsteinschen Theorie", Sitzungsber. Preuss. Akad. Wiss. (Berlin), 189–196 (1916)
  url: https://arxiv.org/abs/physics/9905030
  "The original static chart, whose rr-entry 1/(1 − 2M/r) is unbounded as r → 2M⁺ (`schwarzschild_rr_unbounded_near_horizon`). The English translation is at the arXiv URL."

PAPER: Hamilton & Lisle, "The river model of black holes", Am. J. Phys. 76, 519–532 (2008)
  url: https://arxiv.org/abs/gr-qc/0411060
  doi: 10.1119/1.2830526
  "The physical reading of the flat slice: space is Euclidean and flows inward at √(2M/r), reaching c at the horizon. Source of the PLAIN analogy."

PAPER: Tegmark, "Neural network interpretability: symmetry, geometry and formal verification", IPAM lecture, recorded 2026-09-01 (YouTube nRrt7AczYV4)
  url: https://www.youtube.com/watch?v=nRrt7AczYV4
  "12:26–14:33: the Gullstrand–Painlevé rediscovery as the flagship hidden symmetry — 'it took 17 years … we didn't have to wait 34 years, it took about an hour'. 13:28: Schwarzschild's 'you die at r = 2M'."
-/

import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Interpretability.HiddenSymmetry

The Gullstrand–Painlevé pullback of the Schwarzschild `(t, r)` block, as an
exact matrix identity. Companion paper: *The Extractable Fraction, Compiled*
(`Papers/extractable-fraction/`), on Tegmark's IPAM 2026 lecture.

Conventions: `G = c = 1`, signature `(−, +)`, the `(t, r)` block only (the
angular block `r² dΩ²` is identical in both charts and omitted).

## Main definitions

- `schwarzschildTR M r` : `!![-(1 - 2M/r), 0; 0, 1/(1 - 2M/r)]`
- `gpTR M r`            : `!![-(1 - 2M/r), √(2M/r); √(2M/r), 1]`
- `gpJacobian M r`      : `!![1, -(√(2M/r) / (1 - 2M/r)); 0, 1]`, the Jacobian of `t = T − f(r)`

## Main results

| Theorem | Reading |
|---|---|
| `gp_pullback` | `Jᵀ · g_Schw · J = g_GP` for `M > 0`, `r > 2M` — the hidden symmetry exists, exactly |
| `gp_slice_flat` | the `T = const` slice has radial entry `1`: Euclidean |
| `gp_regular_at_horizon` | at `r = 2M` the GP block is the finite matrix `!![0, 1; 1, 1]` |
| `gpTR_det` | `det g_GP = −1` wherever `2M/r ≥ 0`: nondegenerate through the horizon |
| `schwarzschild_rr_unbounded_near_horizon` | the Schwarzschild `rr`-entry exceeds any bound just outside `r = 2M` |
| `gpJacobian_det` | `det J = 1`: a genuine coordinate change, not a rescaling |
| `schwarzschildTR_det` | `det g_Schw = −1` off the horizon, matching `gpTR_det` |

## What is not claimed

Nothing about whether a neural network finds the transformation. Liu and
Tegmark's result is that a symmetry-loss PDE does, in about an hour; that is
an empirical statement about a training run. This module verifies the object
found, not the finding.
-/

namespace PhysProof.Interpretability

open Matrix

/-! ## The two charts -/

/-- **Schwarzschild `(t, r)` block** (Schwarzschild 1916), `G = c = 1`,
    signature `(−, +)`:
    `ds² = −(1 − 2M/r) dt² + (1 − 2M/r)⁻¹ dr²` (plus the angular part
    `r² dΩ²`, omitted). The `rr`-entry `1/(1 − 2M/r)` is unbounded as
    `r → 2M⁺` (`schwarzschild_rr_unbounded_near_horizon`) — the chart, not
    the geometry, breaks at the horizon. -/
noncomputable def schwarzschildTR (M r : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![-(1 - 2 * M / r), 0; 0, 1/(1 - 2 * M / r)]

/-- **Gullstrand–Painlevé `(T, r)` block** (Painlevé 1921, Gullstrand 1922),
    `G = c = 1`, signature `(−, +)`:
    `ds² = −(1 − 2M/r) dT² + 2√(2M/r) dT dr + dr²`. Every entry is finite
    for all `r > 0` (`gp_regular_at_horizon` at `r = 2M`); the `rr`-entry
    is `1` (`gp_slice_flat`), so the `T = const` slices carry the Euclidean
    metric `dr² + r² dΩ²`. This is the chart Liu & Tegmark's symmetry loss
    rediscovers (PRL 128, 180201, App. D; Tegmark IPAM 2026, 12:26–14:33). -/
noncomputable def gpTR (M r : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![-(1 - 2 * M / r), Real.sqrt (2 * M / r); Real.sqrt (2 * M / r), 1]

/-- **Jacobian of the Gullstrand–Painlevé substitution** `t = T − f(r)`,
    `f'(r) = √(2M/r) / (1 − 2M/r)` — the derivative of Liu & Tegmark's
    `t' = t + 2M[2u + ln((u−1)/(u+1))]`, `u = √(r/2M)`. Columns are
    `∂/∂T` and `∂/∂r` of `(t, r)`: `∂t/∂T = 1`, `∂t/∂r = −f'`, `∂r/∂T = 0`,
    `∂r/∂r = 1`. Unimodular (`gpJacobian_det`). -/
noncomputable def gpJacobian (M r : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![1, -(Real.sqrt (2 * M / r) / (1 - 2 * M / r)); 0, 1]

/-! ## The pullback identity -/

/-- **The hidden symmetry exists, exactly.** For `M > 0` and `r > 2M`, the
    Gullstrand–Painlevé substitution pulls the Schwarzschild block back to
    the GP block: `Jᵀ · g_Schw · J = g_GP`. With `A = 1 − 2M/r` and
    `β = √(2M/r)`, three of the four entries are field arithmetic; the
    `rr`-entry `−A (β/A)² + 1/A = (1 − β²)/A` reduces to `β² = 1 − A`,
    which is the definition of `β`.

    This is the identity Liu & Tegmark's network found (PRL 128, 180201,
    App. D) and Tegmark's lecture reports took "about an hour" (12:26–14:33).
    The theorem verifies the identity; it says nothing about the search. -/
theorem gp_pullback (M r : ℝ) (hM : 0 < M) (hr : 2 * M < r) :
    (gpJacobian M r)ᵀ * schwarzschildTR M r * gpJacobian M r = gpTR M r := by
  have hr0 : 0 < r := by linarith
  have hA : 0 < 1 - 2 * M / r := by
    rw [sub_pos, div_lt_one hr0]; exact hr
  have hβ : Real.sqrt (2 * M / r) ^ 2 = 2 * M / r := Real.sq_sqrt (by positivity)
  unfold gpJacobian schwarzschildTR gpTR
  set A := 1 - 2 * M / r with hAdef
  set β := Real.sqrt (2 * M / r) with hβdef
  have hA0 : A ≠ 0 := hA.ne'
  have hβA : β ^ 2 = 1 - A := by rw [hβ, hAdef]; ring
  clear_value A β
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two] <;>
    field_simp
  -- `simp` closes (0,0), `field_simp` closes both off-diagonal entries (`A * (β / A) = β`);
  -- only the (1,1) entry survives, as `⊢ 1 - β ^ 2 = A`, which is `hβA` rearranged.
  linear_combination (-1 : ℝ) * hβA

/-! ## What the identity buys -/

/-- **The `T = const` slice is flat.** The `rr`-entry of the GP block is `1`,
    the Euclidean value. Since `r` is unchanged by the transformation, the
    angular block `r² dΩ²` is the same in both charts, and the slice metric
    is `dr² + r² dΩ²`: flat space in spherical coordinates. This is the
    "hidden translational symmetry" of Liu & Tegmark's title — the spatial
    sections of a Schwarzschild black hole are ordinary Euclidean space, and
    the gravity is carried by the flow term `√(2M/r) dT dr` (the river model,
    Hamilton & Lisle 2008). The Euclidean reading of the angular part is
    stated here, not formalized.

    Disclosure: this equation holds **by definition** of `gpTR` — the theorem
    reads the `(1,1)` component off the matrix written down above, so on its
    own it is a tautology of construction. What makes the reading meaningful
    is `gp_pullback`, which shows that this matrix, entry for entry, is what
    the coordinate change produces from `schwarzschildTR`; the flatness is a
    fact about the pullback, recorded here as a named entry. -/
theorem gp_slice_flat (M r : ℝ) : gpTR M r 1 1 = 1 := by simp [gpTR]

/-- **Regular at the horizon.** At `r = 2M` (for `M > 0`), `2M/r = 1` and
    `√1 = 1`, so the GP block is the finite matrix `!![0, 1; 1, 1]`.
    Schwarzschild's "you die at `r = 2M`" (Tegmark 13:28) is a coordinate
    artefact: the same geometry in GP coordinates has finite entries there,
    and by `gpTR_det` is still nondegenerate. -/
theorem gp_regular_at_horizon (M : ℝ) (hM : 0 < M) : gpTR M (2 * M) = !![0, 1; 1, 1] := by
  have h : 2 * M / (2 * M) = 1 := div_self (by positivity)
  unfold gpTR
  rw [h]
  simp

/-- The `rr`-entry of the Schwarzschild block, read off the matrix. Holds by
    definition (a definitional unfolding, closed by `rfl`); it exists so that
    `schwarzschild_rr_unbounded_near_horizon` can name the entry it bounds. -/
theorem schwarzschild_rr_entry (M r : ℝ) :
    schwarzschildTR M r 1 1 = 1/(1 - 2 * M / r) := rfl

/-- **The Schwarzschild chart breaks at the horizon.** For every `M > 0` and
    every bound `B`, there is a radius `r > 2M` at which the Schwarzschild
    `rr`-entry `1/(1 − 2M/r)` exceeds `B`. Witness: `r = 2M + δ` with
    `δ = 2M/(max B 1 + 1)`, for which `1 − 2M/r = δ/r` and the entry is
    `r/δ = 1 + 2M/δ = max B 1 + 2 > B`.

    Read against `gp_regular_at_horizon`: the same geometry, in a chart
    related to this one by the unimodular change `gp_pullback`, has every
    entry finite at `r = 2M`. The divergence is a statement about the
    coordinates. -/
theorem schwarzschild_rr_unbounded_near_horizon (M : ℝ) (hM : 0 < M) (B : ℝ) :
    ∃ r, 2 * M < r ∧ B < schwarzschildTR M r 1 1 := by
  have hK0 : 0 < max B 1 + 1 := by have := le_max_right B 1; linarith
  have hδ0 : 0 < 2 * M / (max B 1 + 1) := by positivity
  refine ⟨2 * M + 2 * M / (max B 1 + 1), by linarith, ?_⟩
  have hr0 : 0 < 2 * M + 2 * M / (max B 1 + 1) := by positivity
  rw [schwarzschild_rr_entry]
  have hA : 1 - 2 * M / (2 * M + 2 * M / (max B 1 + 1))
      = (2 * M / (max B 1 + 1))/(2 * M + 2 * M / (max B 1 + 1)) := by
    have := hr0.ne'
    have := hK0.ne'
    field_simp
    ring
  rw [hA, one_div_div, lt_div_iff₀ hδ0]
  have hBK : B < max B 1 + 1 := by have := le_max_left B 1; linarith
  have h1 : B * (2 * M / (max B 1 + 1)) < (max B 1 + 1) * (2 * M / (max B 1 + 1)) :=
    mul_lt_mul_of_pos_right hBK hδ0
  have h2 : (max B 1 + 1) * (2 * M / (max B 1 + 1)) = 2 * M := by
    have := hK0.ne'
    field_simp
  linarith

/-- **The change of coordinates is unimodular.** `det J = 1 · 1 − (−f') · 0 = 1`,
    so `gp_pullback` is a genuine coordinate change — it preserves the volume
    element — and not a rescaling of the metric. Consequently
    `det g_GP = det(Jᵀ g_Schw J) = det g_Schw` off the horizon, which
    `gpTR_det` and `schwarzschildTR_det` confirm entry-wise. -/
theorem gpJacobian_det (M r : ℝ) : (gpJacobian M r).det = 1 := by
  rw [gpJacobian, Matrix.det_fin_two_of]; ring

/-- **The GP block is nondegenerate Lorentzian everywhere `2M/r ≥ 0`**,
    including at and inside the horizon: `det g_GP = −(1 − 2M/r) − (√(2M/r))²
    = −1`. This is what makes `gp_regular_at_horizon` more than "finite
    entries": the chart is a metric there. -/
theorem gpTR_det (M r : ℝ) (h : 0 ≤ 2 * M / r) : (gpTR M r).det = -1 := by
  rw [gpTR, Matrix.det_fin_two_of]
  have hβ : Real.sqrt (2 * M / r) * Real.sqrt (2 * M / r) = 2 * M / r := Real.mul_self_sqrt h
  rw [hβ]; ring

/-- **The Schwarzschild block has the same determinant off the horizon**,
    `det g_Schw = −(1 − 2M/r) · 1/(1 − 2M/r) = −1` whenever `1 − 2M/r ≠ 0`;
    together with `gpJacobian_det` this is the determinant shadow of
    `gp_pullback`. -/
theorem schwarzschildTR_det (M r : ℝ) (h : 1 - 2 * M / r ≠ 0) :
    (schwarzschildTR M r).det = -1 := by
  rw [schwarzschildTR, Matrix.det_fin_two_of, mul_zero, sub_zero, neg_mul, one_div,
    mul_inv_cancel₀ h]

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (gp_pullback)
#check (gp_slice_flat)
#check (gp_regular_at_horizon)
#check (schwarzschild_rr_unbounded_near_horizon)
#check (gpJacobian_det)

/-- Concrete instance: `M = 1`, horizon at `r = 2` — the GP block is finite there. -/
example : gpTR 1 2 = !![0, 1; 1, 1] := by simpa using gp_regular_at_horizon 1 (by norm_num)

/-- Concrete instance: `M = 1`, `r = 4` — the Schwarzschild `rr`-entry is
    `1/(1 − 1/2) = 2`. -/
example : schwarzschildTR 1 4 1 1 = 2 := by norm_num [schwarzschildTR]

/-- Concrete instance: `M = 1` — some radius outside `r = 2` has Schwarzschild
    `rr`-entry above `1000`. -/
example : ∃ r, 2 * (1:ℝ) < r ∧ 1000 < schwarzschildTR 1 r 1 1 :=
  schwarzschild_rr_unbounded_near_horizon 1 (by norm_num) 1000

/-- Concrete instance: the pullback identity at `M = 1`, `r = 3`. -/
example : (gpJacobian 1 3)ᵀ * schwarzschildTR 1 3 * gpJacobian 1 3 = gpTR 1 3 :=
  gp_pullback 1 3 (by norm_num) (by norm_num)

/-- Concrete instance: the GP determinant at the horizon itself. -/
example : (gpTR 1 2).det = -1 := gpTR_det 1 2 (by norm_num)

end PhysProof.Interpretability

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Interpretability
assert_no_sorry gp_pullback
assert_no_sorry gp_slice_flat
assert_no_sorry gp_regular_at_horizon
assert_no_sorry schwarzschild_rr_unbounded_near_horizon
assert_no_sorry gpJacobian_det
assert_no_sorry gpTR_det
assert_no_sorry schwarzschildTR_det
assert_pure_kernel gp_pullback
assert_pure_kernel gp_slice_flat
assert_pure_kernel gp_regular_at_horizon
assert_pure_kernel schwarzschild_rr_unbounded_near_horizon
assert_pure_kernel gpJacobian_det
assert_pure_kernel gpTR_det
assert_pure_kernel schwarzschildTR_det
end PhysProof.Interpretability
-- ============================================================
