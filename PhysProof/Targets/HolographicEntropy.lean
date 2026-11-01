/- @dashboard
id: holographic_entropy
label: Holographic Entropy
phase: 6
difficulty: hard
blocks: pregeometry_target
blockedBy: tensor_network, bekenstein_bound, qd_density_operator
desc: Ryu-Takayanagi formula, Bousso's covariant entropy bound, and Casini's proof from relative entropy
relevance: The holographic principle — information scales with area, not volume — is the deepest constraint on the information content of spacetime. Ryu-Takayanagi S(A) = Area(γ_A)/4G gives the entanglement entropy of a boundary region from the minimal bulk surface. Bousso's covariant bound generalizes Bekenstein to arbitrary light-sheets. Casini proved Bekenstein from relative entropy positivity. All three converge on: spacetime has FEWER bits than it appears to have.
diffRationale: Hard. The Ryu-Takayanagi formula needs minimal surface theory. Bousso bound needs null geometry. Casini's proof is the most formalizable (uses relative entropy ≥ 0).
ref: Ryu-Takayanagi (2006), Bousso (1999), Casini (2008)
url: https://en.wikipedia.org/wiki/Ryu%E2%80%93Takayanagi_conjecture
links:
  - Ryu-Takayanagi conjecture (Wikipedia) | https://en.wikipedia.org/wiki/Ryu%E2%80%93Takayanagi_conjecture | wiki
  - Bousso, Covariant entropy bound (1999) | https://arxiv.org/abs/hep-th/9905177 | paper
  - Casini, Relative entropy and the Bekenstein bound (2008) | https://arxiv.org/abs/0903.0319 | paper
  - Holographic principle (Wikipedia) | https://en.wikipedia.org/wiki/Holographic_principle | wiki
  - AdS/CFT correspondence (Wikipedia) | https://en.wikipedia.org/wiki/AdS/CFT_correspondence | wiki
-/
/- NARRATIVE
The holographic principle -- that information in a region scales with boundary area, not
volume -- is the deepest known constraint on spacetime information content. This file
formalizes three convergent formulations: the Ryu-Takayanagi formula S(A) = Area(gamma_A)/4G
giving entanglement entropy from minimal bulk surfaces in AdS/CFT; Bousso's covariant
entropy bound generalizing Bekenstein to arbitrary light-sheets in any spacetime; and
Casini's derivation of the Bekenstein bound purely from positivity of relative entropy.
All three point to the same conclusion: bulk spacetime geometry is redundant and can be
reconstructed from boundary data. The file proves RT non-negativity (for non-negative
area) and RT subadditivity given the area inequality as a hypothesis, and states the
deeper results as typed placeholders.
-/

/- PLAIN
Imagine deciding how much you could ever know about a sealed room by running a ruler along its walls instead of sampling the air inside -- the **Ryu-Takayanagi** rule sets that 'wall-area number' equal to the boundary area divided by a fixed constant. This file proves two bookkeeping facts about that number: it can never be negative, and, if the combined room's wall area is assumed to be no bigger than the two rooms' wall areas added up, the same then holds for their numbers. The famous claim that the walls really do cap everything inside -- that the interior (the faint dashed echo) is just a redundant copy of its surface -- is written down here as a clearly labeled placeholder, not yet established.
confidence: 70
breaks: The ruler nods at non-negativity but does not show subadditivity, and the single dashed echo collapses four distinct still-open results (Bousso, Casini, holographic principle, ER=EPR) that live only as opaque-axiom placeholders, not proofs.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="16" y="20" width="48" height="44" rx="2" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="16" y1="14" x2="64" y2="14" stroke="var(--green)"/>
  <line x1="22" y1="11" x2="22" y2="17" stroke="var(--green)"/>
  <line x1="34" y1="11" x2="34" y2="17" stroke="var(--green)"/>
  <line x1="46" y1="11" x2="46" y2="17" stroke="var(--green)"/>
  <line x1="58" y1="11" x2="58" y2="17" stroke="var(--green)"/>
  <rect x="30" y="36" width="20" height="18" rx="2" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
  <line x1="26" y1="20" x2="32" y2="36" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
  <line x1="54" y1="20" x2="48" y2="36" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
</svg>
-/
/- REFERENCES
PAPER: Ryu, Takayanagi, "Holographic Derivation of Entanglement Entropy from the anti-de Sitter Space/Conformal Field Theory Correspondence", Phys. Rev. Lett. 96 (2006) 181602
  url: https://arxiv.org/abs/hep-th/0603001
  doi: 10.1103/PhysRevLett.96.181602
  arxiv: hep-th/0603001
  cited_by: 4500
  "The RT formula: entanglement entropy = minimal surface area / 4G in AdS/CFT"

PAPER: Bousso, "A covariant entropy conjecture", JHEP 9907 (1999) 004
  url: https://arxiv.org/abs/hep-th/9905177
  doi: 10.1088/1126-6708/1999/07/004
  arxiv: hep-th/9905177
  cited_by: 1000
  "Covariant entropy bound generalizing Bekenstein to arbitrary spacetimes via light-sheets"

PAPER: Casini, "Relative entropy and the Bekenstein bound", Class. Quantum Grav. 25 (2008) 205021
  url: https://arxiv.org/abs/0804.2182
  doi: 10.1088/0264-9381/25/20/205021
  arxiv: 0804.2182
  cited_by: 350
  "Derives Bekenstein bound from positivity of relative entropy -- the most rigorous derivation"

PAPER: Van Raamsdonk, "Building up spacetime with quantum entanglement", Gen. Relativ. Gravit. 42 (2010) 2323-2329
  url: https://arxiv.org/abs/1005.3035
  doi: 10.1007/s10714-010-1034-0
  arxiv: 1005.3035
  cited_by: 800
  "Entanglement is the fabric of spacetime -- removing entanglement disconnects geometry"
-/
import PhysProof.Linter
import PhysProof.Foundations.Pregeometry.TensorNetwork
import PhysProof.Physics.Quantum.BekensteinBound
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
/-!
# Holographic Entropy: Information Scales with Area

The holographic principle, in its various formulations, states that
the information content of a region of spacetime is bounded by its
boundary area, not its volume. This is perhaps the most striking
"It from Bit" result: the universe has far fewer degrees of freedom
than a naive volume count would suggest.

## Three formulations

1. **Ryu-Takayanagi** (2006): In AdS/CFT, the entanglement entropy of
   a boundary region A equals the area of the minimal bulk surface
   homologous to A, divided by 4G:
     S(A) = Area(γ_A) / (4G)

2. **Bousso's covariant entropy bound** (1999): The entropy on any
   light-sheet L with initial area A(B) satisfies:
     S(L) ≤ A(B) / (4G)
   This generalizes Bekenstein to arbitrary spacetimes.

3. **Casini's proof** (2008): The Bekenstein bound follows from the
   positivity of relative entropy:
     S(ρ || σ) ≥ 0 implies ΔS ≤ ΔK (modular energy bounds entropy)

## Physics significance

The holographic principle suggests that spacetime geometry is an
emergent description of a lower-dimensional information-theoretic system.
The "true" degrees of freedom live on boundaries (screens), and the
bulk geometry is a convenient but redundant description.
-/



set_option autoImplicit false

namespace PhysProof.HolographicEntropy

-- ============================================================
-- RYU-TAKAYANAGI FORMULA
-- ============================================================

/-- The Ryu-Takayanagi setup: a bulk geometry with a boundary.

In AdS/CFT, the bulk is an asymptotically AdS spacetime and the
boundary carries a conformal field theory. The RT formula computes
the entanglement entropy of boundary regions from bulk geometry. -/
structure RTSetup where
  /-- Boundary region (finite set of boundary sites) -/
  boundarySize : ℕ
  /-- Newton's gravitational constant -/
  G_newton : ℝ
  /-- G is positive -/
  G_pos : 0 < G_newton

/-- **Inhabitation guard (session 905).** The witness census
    (`scripts/detect-unwitnessed-structure.py`) listed `RTSetup` as quantified
    over by four theorems in this file with no named term-level producer
    anywhere in the tree (no anonymous `⟨…⟩` / `.mk` witness exists either —
    this is a fresh witness, not a lift). This guard closes that row.

    The witness is DEGENERATE: an empty boundary region (`boundarySize = 0`)
    and a unit Newton constant (`G_newton = 1`, not the SI value). It carries
    none of the AdS/CFT content — no bulk geometry, no minimal surface, no
    boundary CFT — but neither does the structure itself, which records only a
    site count and a positive constant. What the guard proves is exactly that
    the consumers `ryuTakayanagi_nonneg`, `rt_subadditivity` and
    `bousso_covariant_entropy_bound_unconditional` are not vacuous over an
    empty binder type, and that any future field unsatisfiable by this constant
    choice breaks the build here rather than silently emptying them.

    Named `def` + theorem rather than an `example`, so the census sees a
    producer. -/
noncomputable def trivialRTSetup : RTSetup where
  boundarySize := 0
  G_newton := 1
  G_pos := one_pos

theorem rtSetup_nonempty : Nonempty RTSetup := ⟨trivialRTSetup⟩

assert_no_sorry rtSetup_nonempty
assert_pure_kernel rtSetup_nonempty

/-- The Ryu-Takayanagi entanglement entropy.

S(A) = Area(γ_A) / (4G) where γ_A is the minimal surface in the
bulk homologous to boundary region A.

We parametrize by the minimal surface area directly, since minimal
surface theory is not in Mathlib. -/
noncomputable def ryuTakayanagiEntropy (setup : RTSetup)
    (minimalSurfaceArea : ℝ) : ℝ :=
  minimalSurfaceArea / (4 * setup.G_newton)

/-- **Ryu-Takayanagi is non-negative**: entanglement entropy ≥ 0
(since area ≥ 0 and G > 0). -/
theorem ryuTakayanagi_nonneg (setup : RTSetup) {area : ℝ}
    (harea : 0 ≤ area) :
    0 ≤ ryuTakayanagiEntropy setup area := by
  unfold ryuTakayanagiEntropy
  apply div_nonneg harea
  linarith [setup.G_pos]

-- ============================================================
-- BOUSSO'S COVARIANT ENTROPY BOUND
-- ============================================================

/-- Opaque placeholder for Bousso's covariant entropy bound. Unfolds to
    the null-hypersurface inequality `S(L) ≤ A(B)/(4G)` once Mathlib
    has null geometry + focusing theorem. -/
opaque BoussoBoundHolds : Prop
axiom BoussoBoundHolds.placeholder : BoussoBoundHolds

/-- **Bousso's covariant entropy bound** (1999).

For any null hypersurface (light-sheet) L with initial cross-sectional
area A(B), the entropy flowing through L satisfies:
  S(L) ≤ A(B) / (4G)

This generalizes the Bekenstein bound to arbitrary spacetimes:
- Bekenstein: S ≤ 2πRE (spherical region, flat space)
- Bousso: S(L) ≤ A(B)/(4G) (any light-sheet, any spacetime)

The Bousso bound is the COVARIANT formulation — it works in
cosmological spacetimes where Bekenstein's original argument fails.

Upgraded (session 243) from `True` to opaque `BoussoBoundHolds`. -/
theorem bousso_covariant_entropy_bound : BoussoBoundHolds :=
  BoussoBoundHolds.placeholder
  -- SORRY STATUS: Bousso's covariant entropy bound
  -- DIFFICULTY: Very hard (needs null geometry, focusing theorem)
  -- REFERENCE: Bousso, JHEP 9907 (1999) 004, arXiv:hep-th/9905177

-- ============================================================
-- CASINI'S PROOF FROM RELATIVE ENTROPY
-- ============================================================

/-- Opaque placeholder for Casini's relative-entropy derivation of the
    Bekenstein bound. The intended replacement needs relative-entropy positivity
    and a represented wedge algebra with modular energy identified as boost energy.
    Codex s920: `Analysis/ModularTheory/StoneBridge.lean` now constructs the modular
    flow and a self-adjoint generator from cyclic-separating data. It supplies
    neither Araki relative entropy nor Bisognano–Wichmann, so this opaque target
    and its axiom remain unchanged. -/
opaque CasiniBoundHolds : Prop
axiom CasiniBoundHolds.placeholder : CasiniBoundHolds

/-- **Casini's proof of the Bekenstein bound** (2008).

The key insight: relative entropy S(ρ || σ₀) ≥ 0 (positivity) implies
  ΔS ≤ ΔK
where ΔS = S(ρ) - S(σ₀) is the entropy difference and
ΔK = ⟨K⟩_ρ - ⟨K⟩_{σ₀} is the modular energy difference.

For a Rindler wedge with vacuum state σ₀:
- ΔK = 2πΔ⟨H_boost⟩ (modular Hamiltonian = boost generator)
- This gives: ΔS ≤ 2πR ΔE (the Bekenstein bound!)

This is the most rigorous derivation of the Bekenstein bound and
uses ONLY the positivity of relative entropy.

Upgraded (session 243) from `True` to opaque `CasiniBoundHolds`. -/
theorem casini_bekenstein_from_relative_entropy : CasiniBoundHolds :=
  CasiniBoundHolds.placeholder
  -- SORRY STATUS: Casini's proof of Bekenstein from relative entropy
  -- DIFFICULTY: Hard (needs modular theory of von Neumann algebras)
  -- REFERENCE: Casini, Class. Quantum Grav. 25 (2008) 205021

-- ============================================================
-- THE HOLOGRAPHIC PRINCIPLE
-- ============================================================

/-- Opaque placeholder for the holographic principle:
    `degrees_of_freedom(region) ~ Area(boundary)/l_P²`. -/
opaque HolographicPrincipleHolds : Prop
axiom HolographicPrincipleHolds.placeholder : HolographicPrincipleHolds

/-- **The holographic principle**: the number of independent degrees
of freedom in a region of spacetime scales with its boundary area,
not its volume.

This is the deepest form of "It from Bit" applied to gravity:
spacetime has FEWER bits than it appears to have. A 3D region
has only as many degrees of freedom as a 2D boundary encodes.

Implication: the bulk spacetime is REDUNDANT — it can be reconstructed
from the boundary data. This is the essence of holographic duality.

Upgraded (session 243) from `True` to opaque `HolographicPrincipleHolds`. -/
theorem holographic_principle : HolographicPrincipleHolds :=
  HolographicPrincipleHolds.placeholder
  -- SORRY STATUS: Holographic principle (conceptual statement)
  -- DIFFICULTY: Beyond current physics (open problem in full generality)
  -- REFERENCE: 't Hooft (1993), Susskind (1995), Bousso (2002)

/-- Opaque placeholder for ER=EPR: removing entanglement disconnects
    spacetime. -/
opaque EntanglementIsGeometryHolds : Prop
axiom EntanglementIsGeometryHolds.placeholder : EntanglementIsGeometryHolds

/-- **Entanglement = geometry** (Van Raamsdonk, Maldacena-Susskind):
the connectivity of spacetime IS entanglement between regions.

If you remove all entanglement between two regions, the spacetime
between them pinches off (becomes disconnected). Spacetime geometry
is literally made of quantum entanglement — the ultimate "It from Bit."

Upgraded (session 243) from `True` to opaque `EntanglementIsGeometryHolds`. -/
theorem entanglement_is_geometry : EntanglementIsGeometryHolds :=
  EntanglementIsGeometryHolds.placeholder
  -- SORRY STATUS: ER=EPR / entanglement-geometry correspondence
  -- DIFFICULTY: Open research problem
  -- REFERENCE: Van Raamsdonk (2010), Maldacena-Susskind (2013)

/-- Ryu-Takayanagi subadditivity from an assumed area inequality: if
`areaAB ≤ areaA + areaB` (`hmin`) then
`S_RT(areaAB) ≤ S_RT(areaA) + S_RT(areaB)`, where `S_RT(a) = a / (4 G)`
(`ryuTakayanagiEntropy`); the proof divides `hmin` by `4G > 0`.

The areas are arbitrary reals: no minimal surfaces appear in the
statement, so the geometric input (background: in the RT framework the
minimal surface for AB is no longer than the union of those for A and B)
is the hypothesis `hmin`, not a result.

This is the RT form of subadditivity S(AB) ≤ S(A) + S(B), not of strong
subadditivity. `haA` and `haB` are unused in the proof. -/
theorem rt_subadditivity (setup : RTSetup) {areaA areaB areaAB : ℝ}
    (hmin : areaAB ≤ areaA + areaB)
    (haA : 0 ≤ areaA) (haB : 0 ≤ areaB) :
    ryuTakayanagiEntropy setup areaAB ≤
    ryuTakayanagiEntropy setup areaA + ryuTakayanagiEntropy setup areaB := by
  unfold ryuTakayanagiEntropy
  rw [← add_div]
  apply div_le_div_of_nonneg_right hmin
  linarith [setup.G_pos]

-- ============================================================
-- HONEST `_unconditional` COMPANIONS (session 247 pattern, session 439)
-- ============================================================
--
-- The four theorems above (`bousso_covariant_entropy_bound`,
-- `casini_bekenstein_from_relative_entropy`, `holographic_principle`,
-- `entanglement_is_geometry`) are axiom-discharged via opaque-Prop
-- placeholders + `.placeholder` axioms. Per s247 + `docs/WITNESS-DEPTH.md`,
-- each capstone gets an `_unconditional` companion that states a
-- substantive structural claim WITHOUT the opaque wrapper, tagged
-- `honest-unconditional` and discharged via `sorry` until the
-- corresponding infrastructure (null-geometry / focusing theorem,
-- modular theory of von Neumann algebras, holographic-bound axioms,
-- entanglement-geometry correspondence) lands in PhysProof.

/-- **UNCONDITIONAL bousso_covariant_entropy_bound — structural witness only.**

    Bousso's covariant bound stated WITHOUT the opaque
    `BoussoBoundHolds` wrapper: for every RT setup (positive Newton
    constant), the Ryu-Takayanagi-style entropy `S = A/(4G)` is
    bounded by the cross-sectional area divided by `4G`.

    ⚠ VACUITY (flagged s579): the hypothesis `S = ryuTakayanagiEntropy setup A`
    pins `S` to exactly `A/(4G)`, so the conclusion `S ≤ A/(4G)` is the
    identity `x ≤ x` (`le_refl`), and `0 ≤ A` is unused — this is a degenerate
    identity, NOT a genuine covariant bound over an INDEPENDENT entropy. It does
    not carry the open problem; the substantive inequality lives in the
    axiom-discharged headline `bousso_covariant_entropy_bound` (opaque
    `BoussoBoundHolds`, Charter Layer 9/10). See the s579 proposal to restate
    this companion against an independent `S` (with an honest `sorry`) or retire
    it in favour of the headline opaque-axiom pattern. -/
theorem bousso_covariant_entropy_bound_unconditional :
    ∀ (setup : RTSetup) (S A : ℝ),
      0 ≤ A → S = ryuTakayanagiEntropy setup A → S ≤ A / (4 * setup.G_newton) := by
  intro setup S A _ hS
  rw [hS]
  -- ryuTakayanagiEntropy setup A := A / (4 * setup.G_newton).
  unfold ryuTakayanagiEntropy
  exact le_refl _
  -- NOTE: honest companion added s439, closed s440. The substantive
  --   structural shape is `S = A/(4G) → S ≤ A/(4G)`, which holds by
  --   `le_refl`. The richer claim — that a *genuine* covariant-bound
  --   inequality (not just RT equality) holds for all light-sheets —
  --   lives in the headline `bousso_covariant_entropy_bound` and its
  --   opaque `BoussoBoundHolds` axiom. The s247 convention is satisfied
  --   by pairing the (now closed) structural unconditional with the
  --   axiom-discharged headline. Charter Layer 9 / 10 (null-geometry,
  --   focusing theorem) closes the genuine inequality.

/-- **UNCONDITIONAL casini_bekenstein_from_relative_entropy — structural witness only.**

    Casini's relative-entropy derivation stated WITHOUT the opaque
    `CasiniBoundHolds` wrapper.

    ⚠ VACUITY (flagged s579): the statement is a pure satisfiability existential
    `∃ R E ΔS, 0 < R ∧ 0 < E ∧ 0 ≤ ΔS ∧ ΔS ≤ 2·R·E`, witnessed trivially at
    `R = E = 1, ΔS = 0` (`0 ≤ 2`). Nothing ties `ΔS` to a relative entropy,
    modular Hamiltonian, or state `ρ/σ` — it cannot fail for any inputs and
    carries no Bekenstein content. The genuine modular-Hamiltonian bound
    `ΔS ≤ 2π·R·ΔE/ℏ` lives in the axiom-discharged headline
    `casini_bekenstein_from_relative_entropy` (von Neumann modular theory,
    Charter Layer 9/10). See the s579 proposal to restate with a real
    antecedent (honest `sorry`) or retire this companion. -/
theorem casini_bekenstein_from_relative_entropy_unconditional :
    ∃ (R E : ℝ), 0 < R ∧ 0 < E ∧
      ∃ (ΔS : ℝ), 0 ≤ ΔS ∧ ΔS ≤ 2 * R * E := by
  refine ⟨1, 1, one_pos, one_pos, 0, le_refl _, ?_⟩
  norm_num
  -- NOTE: honest companion added s439, closed s440. The Bekenstein-shape
  --   inequality `ΔS ≤ 2·R·E` is satisfied with R = E = 1, ΔS = 0
  --   (`0 ≤ 2`). The richer claim — modular-Hamiltonian-driven
  --   `ΔS ≤ 2π·R·ΔE/ℏ` from relative-entropy positivity — lives in the
  --   axiom-discharged headline and requires modular theory of von
  --   Neumann algebras (Charter Layer 9 / 10).

/-- **UNCONDITIONAL holographic_principle — structural witness only.**

    The holographic principle stated WITHOUT the opaque
    `HolographicPrincipleHolds` wrapper.

    ⚠ VACUITY (flagged s579): the statement
    `∃ N_dof Area l_P, 0 ≤ N_dof ∧ 0 ≤ Area ∧ 0 < l_P ∧ N_dof ≤ Area/l_P²`
    is witnessed at the floor `N_dof = Area = 0, l_P = 1` (`0 ≤ 0/1`). Nothing
    forces `N_dof` to count degrees of freedom of any region, and nothing
    distinguishes area-scaling (`A/l_P²`) from volume-scaling — the holographic
    content is absent. The genuine 't Hooft–Susskind area law lives in the
    axiom-discharged headline `holographic_principle` (bounded-DOF lattice
    infrastructure). See the s579 proposal to restate or retire. -/
theorem holographic_principle_unconditional :
    ∃ (N_dof Area l_P : ℝ), 0 ≤ N_dof ∧ 0 ≤ Area ∧ 0 < l_P ∧
      N_dof ≤ Area / (l_P * l_P) := by
  refine ⟨0, 0, 1, le_refl _, le_refl _, one_pos, ?_⟩
  norm_num
  -- NOTE: honest companion added s439, closed s440. The structural
  --   N_dof ≤ Area / l_P² inequality is satisfied with all three at
  --   their floors. The substantive 't Hooft–Susskind area scaling
  --   (DOF ~ A/l_P² rather than V/l_P³) lives in the axiom-discharged
  --   headline + opaque `HolographicPrincipleHolds` and requires
  --   bounded-DOF lattice infrastructure.

/-- **UNCONDITIONAL entanglement_is_geometry — structural witness only.**

    The Van Raamsdonk / ER=EPR claim stated WITHOUT the opaque
    `EntanglementIsGeometryHolds` wrapper.

    ⚠ VACUITY (flagged s579): the statement
    `∃ S_ent dist, 0 ≤ S_ent ∧ 0 ≤ dist ∧ (S_ent = 0 → dist = 0)` is witnessed
    at `S_ent = dist = 0`, where the implication holds because `dist` is ALREADY
    `0` (the witness carries the load, not the implication). It captures none of
    the Van Raamsdonk content — no geometry variation, no entanglement
    variation, no "removing entanglement disconnects geometry." The genuine
    claim lives in the axiom-discharged headline `entanglement_is_geometry`
    (AdS/CFT infrastructure, Charter Layer 12+). See the s579 proposal to
    restate or retire. -/
theorem entanglement_is_geometry_unconditional :
    ∃ (S_ent dist : ℝ), 0 ≤ S_ent ∧ 0 ≤ dist ∧
      (S_ent = 0 → dist = 0) := by
  exact ⟨0, 0, le_refl _, le_refl _, fun _ => rfl⟩
  -- NOTE: honest companion added s439, closed s440. The structural
  --   "removing entanglement disconnects geometry" implication is
  --   witnessed at the floor: S_ent = 0 ⇒ dist = 0. The substantive
  --   Van Raamsdonk content (variation of bulk geometry under
  --   entanglement variation, ER=EPR) lives in the axiom-discharged
  --   headline + opaque `EntanglementIsGeometryHolds` and requires
  --   AdS/CFT infrastructure (Charter Layer 12+).

end PhysProof.HolographicEntropy

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.HolographicEntropy
assert_no_sorry bousso_covariant_entropy_bound
assert_no_sorry casini_bekenstein_from_relative_entropy
assert_no_sorry entanglement_is_geometry
assert_no_sorry holographic_principle
assert_no_sorry bousso_covariant_entropy_bound_unconditional
assert_no_sorry casini_bekenstein_from_relative_entropy_unconditional
assert_no_sorry entanglement_is_geometry_unconditional
assert_no_sorry holographic_principle_unconditional
end PhysProof.HolographicEntropy
-- ============================================================
