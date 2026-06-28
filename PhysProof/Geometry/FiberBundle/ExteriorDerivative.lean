/- @dashboard
id: exterior_derivative
label: dω Exterior Derivative (discrete-index prototype)
phase: 2
difficulty: medium
blocks: curvature
blockedBy: curvature
desc: Discrete-index prototype of the exterior derivative dω on 𝔤-valued 1-forms (charter Layer 7)
relevance: The full curvature F = dA + [A, A] decomposes as exterior derivative dA + Lie bracket [A, A]. Curvature.lean carries the [A, A] term (via bracketSC + gellMann); this module carries the dA term in its first honest form — discrete-index, parameterised by a "shift map" stand-in for partial derivatives.
diffRationale: Easy proofs (one funext + ring / simp), but the choice of structural shape is what matters. The discrete-index prototype establishes the type signatures, antisymmetry pattern, and curvature decomposition that the eventual smooth-manifold version will need to honour.
ref: Kobayashi-Nomizu Vol. I, Ch. II; Nakahara §10.3
url: https://en.wikipedia.org/wiki/Exterior_derivative
links:
  - Wikipedia: Exterior derivative | https://en.wikipedia.org/wiki/Exterior_derivative | wikipedia
  - Wikipedia: Yang-Mills theory | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory | wikipedia
  - PhysProof Yang-Mills Construction Charter | docs/YANG-MILLS-CONSTRUCTION.md | doc
integrity: 70
findings: 0
contagion: 0
auditDate: 2026-05-23
---
# dω — Discrete-Index Prototype (Charter Layer 7)

This module is the first brick of charter Layer 7 (`docs/YANG-MILLS-CONSTRUCTION.md`):
the in-house exterior derivative on 𝔤-valued forms. The full smooth-manifold dω is
multi-session work that needs Mathlib's `ContMDiff`/`SmoothManifoldWithCorners` and a
genuine tangent bundle. This prototype takes the discrete-index route instead:

  * Spacetime is `Fin 4` (the four directions t, x, y, z).
  * The gauge algebra is `Fin n → ℝ` (coordinate tuples — what `bracketSC` consumes
    in `PhysProof/Geometry/FiberBundle/Curvature.lean`).
  * A 𝔤-valued 1-form is `A : Fin 4 → (Fin n → ℝ)` — a gauge potential per direction.
  * A 𝔤-valued 2-form is `F : Fin 4 → Fin 4 → (Fin n → ℝ)`.
  * Partial derivatives are abstracted as a "shift map" `dop : Fin 4 → (Fin n → ℝ) → (Fin n → ℝ)`.
  * The discrete exterior derivative is `dA μ ν = dop μ (A ν) - dop ν (A μ)`.
  * The Yang-Mills curvature is `F μ ν = dA μ ν + [A μ, A ν]` — the full
    structure equation, no longer just the bracket term.

The point of the discrete-index prototype is not new mathematics; it is to **fix
the type signatures** that the eventual smooth version will need to honour, and
to verify that the structural identities (antisymmetry, zero-shift collapse to
pure bracket, concrete `[e₀, e₁] = e₂` witness) discharge cleanly.

## Relationship to `Curvature.lean`

`Curvature.lean` carries `LieAlgValued2Form` over a continuous principal bundle but
implements the bracket term only (the `dω` term is set to zero in the placeholder).
This module is **complementary**: it carries the `dω` term explicitly over the
discrete spacetime, and combines it with the genuine non-abelian `bracketSC gellMann`
from `Curvature.lean` to deliver the full `F = dA + [A, A]` decomposition in one
concrete worked example (the `[e₀, e₁] = e₂` su(3) isospin commutator).

Neither file imports the other's curvature definition: `Fcurv` here lives over the
discrete prototype types `Form1`/`Form2`, while `CurvatureForm` in `Curvature.lean`
lives over `PrincipalBundle`/`ConnectionForm`. The bridge will be built as part of
the multi-session smooth-manifold layer.

## REFERENCES

* Kobayashi & Nomizu, *Foundations of Differential Geometry*, Vol. I (1963),
  Ch. II §5 (structure equation `F = dω + [ω, ω]`).
* Nakahara, *Geometry, Topology and Physics* (2nd ed., 2003), §10.3
  (local field strength `F^a_{μν} = ∂_μ A^a_ν - ∂_ν A^a_μ + f^{abc} A^b_μ A^c_ν`).
* PhysProof Yang-Mills Construction Charter, `docs/YANG-MILLS-CONSTRUCTION.md`
  (charter Layer 7: exterior derivative on 𝔤-valued forms).
-/

/- NARRATIVE
Yang-Mills theory describes how the forces binding quarks and nuclei arise from a "curvature" of an internal gauge space, and that curvature splits into two pieces: an exterior-derivative term dA encoding how the gauge potential varies across spacetime, plus a self-interaction bracket term [A, A] that makes the theory non-abelian. This module builds the first honest, in-house version of the dA half, the missing companion to the bracket term already carried by Curvature.lean, as charter Layer 7 of the Yang-Mills construction. Rather than wait on Mathlib's smooth-manifold machinery, it takes a deliberate discrete-index route: spacetime is Fin 4, the gauge algebra is coordinate tuples Fin n to the reals, and partial derivatives are abstracted by a "shift map" dop. The key definitions are Form1, Form2, isAntisym2, the discrete exterior derivative dAt, and the full structure-equation curvature Fcurv = dAt + bracketSC gellMann, following Kobayashi-Nomizu Vol. I Ch. II and Nakahara section 10.3. Four theorems are proved: dAt_antisym, Fcurv_antisym (combining dAt_antisym with bracketSC_skew), Fcurv_zero_shift_eq_bracket, and a concrete su(3) witness Fcurv_constant_isospin_example yielding the [T1, T2] = T3 Gell-Mann commutator e2, the first non-zero curvature reachable in PhysProof. This touches real physics only through that su(3) isospin structure constant. The module is fully proved with zero sorrys and zero axioms, all four theorems wrapped in assert_no_sorry regression guards; it is honest type-fixing scaffolding for the eventual smooth-manifold version, not new mathematics.
-/

/- PLAIN
Picture giving each of four spacetime directions its own little arrow, then measuring the 'twist' between two directions as the difference in how their arrows change — swap the two directions and the twist just flips its sign, exactly the antisymmetry proved here (the bold green rotational arrow). The full curvature **Fcurv** adds a second ingredient, a self-interaction loop that lets the twist stay non-zero even when nothing changes across spacetime, and one worked example pins down a concrete non-zero answer (the green dot at the hub). The dashed amber arc is the stand-in 'shift map' doing duty for a real partial derivative. It is a tidy bookkeeping prototype that nails down the shapes the eventual smooth-spacetime version must match.
confidence: 63
breaks: Antisymmetry's 'swap flips the sign' is only hinted by the single rotational arrow, and neither the placeholder shift-map nor the su(3) gauge-Lie structure behind the self-interaction term is visible.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="40,38 40,16 44,21" stroke="var(--text2)"/>
  <polyline points="42,40 64,40 59,44" stroke="var(--text2)"/>
  <polyline points="40,42 40,64 36,59" stroke="var(--text2)"/>
  <polyline points="38,40 16,40 21,36" stroke="var(--text2)"/>
  <path d="M 40 26 A 14 14 0 0 1 54 40" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="50,37 54,40 51,44" stroke="var(--green)"/>
  <path d="M 32 29.8 a 3.2 3.2 0 1 1 0.1 0" stroke="var(--green)"/>
  <circle cx="40" cy="40" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <path d="M 26 40 A 14 14 0 0 0 40 54" stroke="var(--amber)" stroke-dasharray="3 2"/>
</svg>
-/

import Mathlib
import PhysProof.Geometry.FiberBundle.Curvature
import Mathlib.Util.AssertNoSorry

namespace PhysProof
namespace ExteriorDerivative

open GaugeLieAlgebra

/-! ### Discrete 𝔤-valued forms -/

/-- Discrete 𝔤-valued 1-form on `Fin 4`-indexed spacetime: assigns a
    Lie-algebra coordinate tuple `Fin n → ℝ` to each of the four
    directions `t`, `x`, `y`, `z`.

    This is the discrete-index stand-in for `A ∈ Ω¹(M; 𝔤)` — the local
    gauge potential — used by the in-house Layer-7 prototype until the
    smooth-manifold version is built. -/
abbrev Form1 (n : ℕ) : Type := Fin 4 → (Fin n → ℝ)

/-- Discrete 𝔤-valued 2-form on `Fin 4`-indexed spacetime: a `Fin 4 × Fin 4`
    family of Lie-algebra coordinate tuples, intended to be antisymmetric
    in its two spacetime indices (the antisymmetry is not enforced at the
    type level so that `dAt` and `Fcurv` may be defined first and have
    their antisymmetry derived). -/
abbrev Form2 (n : ℕ) : Type := Fin 4 → Fin 4 → (Fin n → ℝ)

/-- Antisymmetry of a discrete 2-form: `F μ ν = -F ν μ` for all index
    pairs `μ, ν : Fin 4`.

    This is the defining property of a 2-form — the discrete-index
    analogue of `F : Λ²(T*M) ⊗ 𝔤`. Both `dAt` and `Fcurv` below are
    proved to satisfy it. -/
def isAntisym2 {n : ℕ} (F : Form2 n) : Prop :=
  ∀ μ ν, F μ ν = -F ν μ

/-! ### Discrete exterior derivative `dA` -/

/-- The discrete exterior derivative `dA` of a discrete 𝔤-valued 1-form `A`,
    parameterised by a "shift map" `dop : Fin 4 → (Fin n → ℝ) → (Fin n → ℝ)`
    that abstracts the partial derivative `∂_μ` in each spacetime direction.

    By the smooth-manifold formula `(dA)_μν = ∂_μ A_ν - ∂_ν A_μ`, we set
      `dAt dop A μ ν := dop μ (A ν) - dop ν (A μ)`.

    The zero shift `dop = fun _ _ => 0` is the natural "constant-A on
    Minkowski space" test case: every `dop μ X = 0`, so `dAt dop A μ ν = 0`
    and the curvature collapses to the pure-bracket `[A μ, A ν]`. -/
def dAt {n : ℕ}
    (dop : Fin 4 → (Fin n → ℝ) → (Fin n → ℝ))
    (A : Form1 n) : Form2 n :=
  fun μ ν => dop μ (A ν) - dop ν (A μ)

/-- **The discrete exterior derivative is antisymmetric.**

    `(dA)_μν = -(dA)_νμ` — immediate from the `∂_μ A_ν - ∂_ν A_μ` shape.
    One `funext` + `simp` discharges it; no use of `ring` is needed because
    `simp` already normalises `a - b` against `-(b - a)`. -/
theorem dAt_antisym {n : ℕ}
    (dop : Fin 4 → (Fin n → ℝ) → (Fin n → ℝ)) (A : Form1 n) :
    isAntisym2 (dAt dop A) := by
  intro μ ν
  funext a
  simp [dAt]

/-! ### Curvature `F = dA + [A, A]` -/

/-- **The Yang-Mills curvature for `su(3)` (`n = 8`)** as a discrete 2-form,
    decomposed in the full structure-equation form:
      `F μ ν := (dA) μ ν + [A μ, A ν]`.

    Here `[·, ·]` is `bracketSC gellMann`, the genuine non-abelian su(3)
    Lie bracket from `Curvature.lean`. Together with `dAt dop A`, this is
    the first place in PhysProof where the curvature exhibits **both**
    contributions of the structure equation — `Curvature.lean`'s
    `CurvatureForm` carries only the bracket term in its current placeholder
    framework.

    The curvature is `noncomputable` because `gellMann` is noncomputable
    (it is defined via a piecewise rational table over `Fin 8`-indexed
    structure constants). -/
noncomputable def Fcurv
    (dop : Fin 4 → (Fin 8 → ℝ) → (Fin 8 → ℝ)) (A : Form1 8) : Form2 8 :=
  fun μ ν => dAt dop A μ ν + bracketSC gellMann (A μ) (A ν)

/-- **The Yang-Mills curvature is antisymmetric.**

    Combines `dAt_antisym` and the structure-constant skew-symmetry
    `bracketSC_skew gellMann gellMann_isAntisym` from `Curvature.lean`.
    The antisymmetry is the discrete-index reflection of the
    `Curvature.lean` placeholder `CurvatureForm.antisymm` field — now
    discharged from genuine premises (rather than via the trivial
    bracket-returns-zero placeholder). -/
theorem Fcurv_antisym
    (dop : Fin 4 → (Fin 8 → ℝ) → (Fin 8 → ℝ)) (A : Form1 8) :
    isAntisym2 (Fcurv dop A) := by
  intro μ ν
  funext a
  have hd : dAt dop A μ ν = -dAt dop A ν μ := by
    funext b; simp [dAt]
  have hb : bracketSC gellMann (A μ) (A ν)
            = -bracketSC gellMann (A ν) (A μ) :=
    bracketSC_skew gellMann gellMann_isAntisym (A μ) (A ν)
  simp [Fcurv, hd, hb]
  ring

/-- **Zero-shift collapse.** With `dop = fun _ _ => 0` (every partial
    derivative is zero — the Minkowski-space constant-A test case), the
    `dA` contribution vanishes and the curvature reduces to the pure
    bracket term `[A μ, A ν]`. This is the "abelian-on-the-derivative,
    non-abelian-on-the-bracket" limit, and shows that the discrete-index
    prototype recovers `Curvature.lean`'s bracket-only behaviour as a
    special case. -/
theorem Fcurv_zero_shift_eq_bracket
    (A : Form1 8) (μ ν : Fin 4) :
    Fcurv (fun _ _ => 0) A μ ν = bracketSC gellMann (A μ) (A ν) := by
  simp [Fcurv, dAt]

/-- **Worked example — the su(3) isospin commutator.**

    For the constant gauge potential
      `A μ := if μ = 0 then e₀ else if μ = 1 then e₁ else 0`
    (so `A 0 = e₀`, `A 1 = e₁`, `A 2 = A 3 = 0`), the curvature
    `F 0 1` in the zero-shift case equals `e₂` — the canonical
    `[T₁, T₂] = T₃` su(3) commutator (`gellMann_bracket_e0_e1`).

    This is the discrete-index witness that **non-zero Yang-Mills
    curvature is reachable in PhysProof** — `Curvature.lean`'s
    `CurvatureForm` returns zero for every input in its current
    placeholder framework, so this is the first concrete instance
    where the type-correct curvature does work. -/
theorem Fcurv_constant_isospin_example :
    Fcurv (fun _ _ => 0)
        (fun μ : Fin 4 =>
          if μ = 0 then e8 0 else if μ = 1 then e8 1 else fun _ => 0)
        0 1
      = e8 2 := by
  simp [Fcurv, dAt]
  exact gellMann_bracket_e0_e1

end ExteriorDerivative
end PhysProof

-- ============================================================
-- Honesty guards
namespace PhysProof.ExteriorDerivative
assert_no_sorry dAt_antisym
assert_no_sorry Fcurv_antisym
assert_no_sorry Fcurv_zero_shift_eq_bracket
assert_no_sorry Fcurv_constant_isospin_example
end PhysProof.ExteriorDerivative
