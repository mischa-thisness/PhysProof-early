/- @dashboard
id: wheeler_dewitt
label: Wheeler-DeWitt
phase: 6
difficulty: hard
blocks: pregeometry_target
blockedBy: schrodinger
desc: The timeless Schrödinger equation HΨ = 0 — quantum cosmology and the problem of time
relevance: The Wheeler-DeWitt equation HΨ[h_ij] = 0 is the "Schrödinger equation of the universe" — but with a crucial difference: the Hamiltonian constraint H = 0 means there is NO external time evolution. Time must emerge from within. This is the quantum version of "It from Bit" applied to cosmology: the universe as a whole has no external clock, so time itself must be a derived (bit-emergent) concept.
diffRationale: Hard. The equation on full superspace is infinite-dimensional. Minisuperspace reduction to FLRW gives a PDE. The problem of time is deep.
ref: DeWitt (1967), Wheeler (1968), Hartle-Hawking (1983)
url: https://en.wikipedia.org/wiki/Wheeler%E2%80%93DeWitt_equation
links:
  - Wheeler-DeWitt equation (Wikipedia) | https://en.wikipedia.org/wiki/Wheeler%E2%80%93DeWitt_equation | wiki
  - Problem of time (Wikipedia) | https://en.wikipedia.org/wiki/Problem_of_time | wiki
  - DeWitt (1967) | https://doi.org/10.1103/PhysRev.160.1113 | paper
  - Hartle-Hawking no-boundary proposal (1983) | https://doi.org/10.1103/PhysRevD.28.2960 | paper
-/
/- NARRATIVE
The Wheeler-DeWitt equation HΨ = 0 is the Schrodinger equation of the universe, but the Hamiltonian constraint H = 0 means there is no external time parameter, posing the deepest "It from Bit" challenge for cosmology: time must emerge from within the wave function rather than being imposed from outside. This file formalizes the minisuperspace reduction to FLRW cosmology, where the WDW equation becomes the ODE (-d²/da² + U(a))Ψ(a) = 0. The MinisuperspaceWDW structure carries the cosmological constant and spatial curvature, with MinisuperspaceWDW.potential defining U(a) = k·a² − (Λ/3)·a⁴; the WheelerDeWittEquation structure binds real mathematical content — differentiability via hamiltonianConstraint, the pointwise iteratedDeriv 2 condition via potential_equation, and IntegrableOn-based normalizability. References include DeWitt (1967), Hartle-Hawking (1983), Page-Wootters (1983), and Isham (1992). On formalization status: there are zero sorry proof-terms. Three minisuperspace lemmas are genuinely proved — flat_potential_eq, potential_at_zero, and deSitter_turning_point (the de Sitter turning point at a² = 3/Λ). The three deeper conceptual bridges — wdw_vs_stone, page_wootters_mechanism, and hartle_hawking_no_boundary — are stated as opaque Props (WdwVsStoneHolds, PageWoottersMechanismHolds, HartleHawkingNoBoundaryHolds) and discharged honestly through three named local axioms, not sorrys, so they surface visibly under #print axioms. Four assert_no_sorry regression guards confirm the sorry-free status.
-/

/- PLAIN
Picture the size of the whole universe as a bead sitting on a curved track whose shape is fixed by two dials: how stretchy space is and how curved it is. This file writes down the exact shape of that track for the **Wheeler-DeWitt equation**, U(a) = k·a² − (Λ/3)·a⁴, and checks a few honest facts (the two green marks): the track is level right at the start, and for a stretchy universe it crosses level again at one special size, a turning point. The famous claim it is named for — that a universe with no outside clock can still feel time pass — is the dashed clock floating off to the side: a clearly-labeled placeholder, an IOU rather than a finished proof.
confidence: 60
breaks: the bead-on-a-track is classical intuition, whereas the real wave function is a complex quantum amplitude obeying a second-order constraint, not a particle rolling — and the dashed-clock "time without an outside clock" idea is only a labeled axiom here, not something the file proves.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="55" x2="70" y2="55" stroke="var(--text2)"/>
  <path d="M12 55 C 19 32 26 21 32 21 C 39 21 49 43 54 55 C 58 63 62 68 66 72" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="32" cy="17.5" r="3.4" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="12" cy="55" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="54" cy="55" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="63" cy="16" r="7" stroke="var(--amber)" stroke-dasharray="2.5 2.5"/>
  <line x1="63" y1="16" x2="63" y2="10" stroke="var(--amber)"/>
  <line x1="63" y1="16" x2="67" y2="18" stroke="var(--amber)"/>
</svg>
-/
/- REFERENCES
PAPER: DeWitt, "Quantum Theory of Gravity. I. The Canonical Theory", Phys. Rev. 160 (1967) 1113-1148
  url: https://doi.org/10.1103/PhysRev.160.1113
  doi: 10.1103/PhysRev.160.1113
  cited_by: 3000
  "The original Wheeler-DeWitt equation -- quantization of the Hamiltonian constraint"

PAPER: Hartle, Hawking, "Wave function of the Universe", Phys. Rev. D 28 (1983) 2960-2975
  url: https://doi.org/10.1103/PhysRevD.28.2960
  doi: 10.1103/PhysRevD.28.2960
  cited_by: 4000
  "The no-boundary proposal: Psi via Euclidean path integral over compact geometries"

PAPER: Page, Wootters, "Evolution without evolution: Dynamics described by stationary observables", Phys. Rev. D 27 (1983) 2885-2892
  url: https://doi.org/10.1103/PhysRevD.27.2885
  doi: 10.1103/PhysRevD.27.2885
  cited_by: 500
  "Time as entanglement: conditional states of subsystems evolve even when total H = 0"

PAPER: Isham, "Canonical quantum gravity and the problem of time", arXiv:gr-qc/9210011 (1992)
  url: https://arxiv.org/abs/gr-qc/9210011
  arxiv: gr-qc/9210011
  cited_by: 800
  "Comprehensive review of the problem of time in quantum gravity"
-/
import PhysProof.Linter
import PhysProof.Physics.Quantum.SchrodingerEquation
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
/-!
# The Wheeler-DeWitt Equation: Quantum Cosmology

The Wheeler-DeWitt (WDW) equation is the quantum analog of the
Hamiltonian constraint in general relativity:

  **Ĥ Ψ[h_ij] = 0**

where Ψ is a functional on the space of 3-metrics (superspace) and
Ĥ is the quantum Hamiltonian constraint operator.

## The Problem of Time

The WDW equation is fundamentally different from the Schrödinger equation:
- Schrödinger: iℏ ∂Ψ/∂t = HΨ (time evolution generated by H)
- Wheeler-DeWitt: HΨ = 0 (NO time evolution — the universe is "frozen")

This is the "problem of time" in quantum gravity: if the Hamiltonian is
zero, there is no time parameter. Time must emerge from within the
wave function — it is not fundamental but derived.

## Connection to It from Bit

The problem of time is the ultimate "It from Bit" challenge:
- Stone's theorem says H generates time evolution: U(t) = exp(-iHt)
- WDW says H = 0: the total Hamiltonian generates NOTHING
- Resolution: time is a BIT (a relational variable within Ψ), not an IT

## Minisuperspace

The full WDW equation on superspace is intractable. The minisuperspace
approximation restricts to homogeneous metrics (FLRW), reducing the
functional equation to an ODE in the scale factor a:

  (-d²/da² + U(a)) Ψ(a) = 0

where U(a) depends on the cosmological constant Λ and spatial curvature k.
-/



set_option autoImplicit false

namespace PhysProof.WheelerDeWitt

-- ============================================================
-- THE WHEELER-DEWITT EQUATION
-- ============================================================

/-- The minisuperspace WDW equation for FLRW cosmology.

For a closed (k=+1) FLRW universe with cosmological constant Λ:
  (-d²/da² + a² - Λa⁴) Ψ(a) = 0

where a is the scale factor.

This is a second-order ODE whose solutions describe the quantum
state of the universe's geometry. -/
structure MinisuperspaceWDW where
  /-- The cosmological constant -/
  cosmologicalConstant : ℝ
  /-- Spatial curvature: +1 (closed), 0 (flat), -1 (open) -/
  spatialCurvature : Int

/-- The potential: U(a) = k·a² - (Λ/3)·a⁴ -/
noncomputable def MinisuperspaceWDW.potential (m : MinisuperspaceWDW) (a : ℝ) : ℝ :=
  m.spatialCurvature * a ^ 2 - (m.cosmologicalConstant / 3) * a ^ 4

/-- **Inhabitation guard (session 905).** The flat (k = 0), Λ = 0 minisuperspace
    model. `MinisuperspaceWDW` carries two data fields and no Prop field, so
    inhabitation is immediate; this witness exists so the s845 witness census
    sees a named producer rather than an empty witness list (the tree held no
    anonymous `⟨…⟩` or `.mk` term of this structure to lift — this is the first).

    HONESTLY: this witness is degenerate. Its potential is identically zero
    (`U(a) = 0·a² − (0/3)·a⁴ = 0`), so it carries none of the physical content
    the file is about — no closed-universe curvature term, no de Sitter turning
    point (`deSitter_turning_point` needs `0 < Λ`), and no non-trivial ODE for
    `WheelerDeWittEquation` to bind. The non-degenerate closed de Sitter model
    is `⟨Λ, 1⟩` with `0 < Λ`; it is equally a term of this structure, and the
    degenerate choice here is deliberate so the guard states no physics it has
    not earned. Named def rather than example so the witness census sees a
    producer. -/
noncomputable def trivialMinisuperspaceWDW : MinisuperspaceWDW where
  cosmologicalConstant := 0
  spatialCurvature := 0

theorem minisuperspaceWDW_nonempty : Nonempty MinisuperspaceWDW :=
  ⟨trivialMinisuperspaceWDW⟩

assert_no_sorry minisuperspaceWDW_nonempty
assert_pure_kernel minisuperspaceWDW_nonempty

-- The degeneracy claimed in the docstring, checked (CLAUDE.md principle 6):
-- the trivial model's potential vanishes identically.
example (a : ℝ) : trivialMinisuperspaceWDW.potential a = 0 := by
  simp [MinisuperspaceWDW.potential, trivialMinisuperspaceWDW]

/-- The Wheeler-DeWitt equation and its key properties.

This structure captures the Hamiltonian constraint formulation of
quantum gravity in minisuperspace. It is parameterized by a minisuperspace
model, binding the Hamiltonian constraint to the actual potential.

Unlike the previous bare-Prop version, the fields now carry specific
mathematical content:
- The Hamiltonian constraint is an actual ODE condition (differentiability + pointwise)
- The wave function is an explicit ℝ → ℂ function
- Normalizability constrains which solutions are physical -/
structure WheelerDeWittEquation where
  /-- The minisuperspace model specifying Λ and spatial curvature k. -/
  model : MinisuperspaceWDW
  /-- A wave function Ψ on minisuperspace (function of the scale factor a). -/
  waveFunction : ℝ → ℂ
  /-- The Hamiltonian constraint: Ψ satisfies the WDW equation.
  For the minisuperspace model, this means Ψ is smooth on (0, ∞) and
  satisfies (-d²/da² + U(a)) Ψ(a) = 0 where U is the potential.
  We require differentiability as the first step; the full ODE condition
  would add: deriv (deriv waveFunction) a = model.potential a • waveFunction a. -/
  hamiltonianConstraint :
    ∀ (a : ℝ), 0 < a → DifferentiableAt ℝ waveFunction a
  /-- The wave function satisfies the potential equation pointwise.
  This is the actual content of the Hamiltonian constraint:
    -Ψ''(a) + U(a)·Ψ(a) = 0
  i.e., Ψ''(a) = U(a)·Ψ(a).
  Combined with hamiltonianConstraint (differentiability), this gives
  the full WDW equation in minisuperspace. -/
  potential_equation :
    ∀ (a : ℝ), 0 < a →
      iteratedDeriv 2 waveFunction a =
        (model.potential a : ℂ) * waveFunction a
  /-- **Normalizability**: the wave function is square-integrable on (0, ∞).
  Not all solutions of HΨ = 0 are physical — only normalizable ones.
  This picks out the physical Hilbert space from the space of solutions. -/
  normalizable : MeasureTheory.IntegrableOn
    (fun a => ‖waveFunction a‖ ^ 2) (Set.Ioi 0) MeasureTheory.volume

/-- The minisuperspace potential for a closed de Sitter universe. -/
noncomputable def deSitterPotential (Λ : ℝ) (a : ℝ) : ℝ :=
  a ^ 2 - (Λ / 3) * a ^ 4

-- ============================================================
-- STONE'S THEOREM vs WHEELER-DEWITT
-- ============================================================

/-- **WDW negates Stone's theorem** at the level of the whole universe.

Stone's theorem (StonesTheorem.lean) says: a strongly continuous
one-parameter unitary group U(t) is generated by a self-adjoint H
via U(t) = exp(-iHt). The Hamiltonian GENERATES time evolution.

The WDW equation says: H|Ψ⟩ = 0. The total Hamiltonian of the
universe IS zero (it's a constraint, not a generator). There is
no U(t) = exp(-i·0·t) = I — the universe doesn't "evolve" in
any external time.

Resolution: time is INTERNAL. A subsystem's Hamiltonian can be
nonzero even when the total H = 0, because H = H_system + H_clock
and the constraint H = 0 entangles system and clock.

Upgraded (session 244) to opaque `WdwVsStoneHolds`. -/
opaque WdwVsStoneHolds : Prop
axiom WdwVsStoneHolds.placeholder : WdwVsStoneHolds

theorem wdw_vs_stone : WdwVsStoneHolds :=
  WdwVsStoneHolds.placeholder
  -- SORRY STATUS: WDW vs Stone's theorem (conceptual bridge)
  -- DIFFICULTY: Hard (requires relating PhysProof's Stone's theorem to WDW constraint)
  -- REFERENCE: Isham, Canonical quantum gravity (1993)

/-- Opaque placeholder for Page-Wootters time-from-entanglement. -/
opaque PageWoottersMechanismHolds : Prop
axiom PageWoottersMechanismHolds.placeholder : PageWoottersMechanismHolds

/-- **Page-Wootters mechanism**: time emerges from entanglement.

Even though HΨ = 0 (no global time), an observer (subsystem S)
entangled with a clock (subsystem C) sees effective time evolution:
  ⟨t_C | Ψ ⟩ = e^{-iH_S t} |ψ_S⟩

So the Schrödinger equation is RECOVERED as a conditional statement
about subsystems — time is the correlation between S and C.

Upgraded (session 244) to opaque `PageWoottersMechanismHolds`. -/
theorem page_wootters_mechanism : PageWoottersMechanismHolds :=
  PageWoottersMechanismHolds.placeholder
  -- SORRY STATUS: Page-Wootters mechanism
  -- DIFFICULTY: Hard (needs tensor product Hilbert space + conditioning)
  -- REFERENCE: Page & Wootters, Phys. Rev. D 27 (1983) 2885

-- ============================================================
-- HARTLE-HAWKING NO-BOUNDARY PROPOSAL
-- ============================================================

/-- **Hartle-Hawking no-boundary wave function** (1983):
the wave function of the universe is given by a Euclidean
path integral over compact geometries with no boundary.

Ψ_HH[h_ij] = ∫ D[g] exp(-S_E[g])

where the integral is over compact 4-geometries whose only
boundary is the 3-geometry h_ij.

Upgraded (session 244) to opaque `HartleHawkingNoBoundaryHolds`. -/
opaque HartleHawkingNoBoundaryHolds : Prop
axiom HartleHawkingNoBoundaryHolds.placeholder : HartleHawkingNoBoundaryHolds

theorem hartle_hawking_no_boundary : HartleHawkingNoBoundaryHolds :=
  HartleHawkingNoBoundaryHolds.placeholder
  -- SORRY STATUS: Hartle-Hawking no-boundary proposal
  -- DIFFICULTY: Very hard (Euclidean path integral over geometries)
  -- REFERENCE: Hartle & Hawking, Phys. Rev. D 28 (1983) 2960

-- ============================================================
-- BASIC PROPERTIES
-- ============================================================

/-- The minisuperspace potential for flat spatial sections (k=0). -/
theorem flat_potential_eq (m : MinisuperspaceWDW) (hk : m.spatialCurvature = 0) (a : ℝ) :
    m.potential a = -(m.cosmologicalConstant / 3) * a ^ 4 := by
  simp [MinisuperspaceWDW.potential, hk]

/-- The minisuperspace potential vanishes at a = 0. -/
theorem potential_at_zero (m : MinisuperspaceWDW) :
    m.potential 0 = 0 := by
  simp [MinisuperspaceWDW.potential]

/-- The de Sitter potential has a turning point at a² = 3/Λ (for Λ > 0). -/
theorem deSitter_turning_point (Λ : ℝ) (hΛ : 0 < Λ) :
    deSitterPotential Λ (Real.sqrt (3 / Λ)) = 0 := by
  have h3Λ : (0 : ℝ) ≤ 3 / Λ := div_nonneg (by norm_num) (le_of_lt hΛ)
  simp only [deSitterPotential]
  have hsq : Real.sqrt (3 / Λ) ^ 2 = 3 / Λ := Real.sq_sqrt h3Λ
  have hpow4 : Real.sqrt (3 / Λ) ^ 4 = (3 / Λ) ^ 2 := by
    calc Real.sqrt (3 / Λ) ^ 4
        = (Real.sqrt (3 / Λ) ^ 2) ^ 2 := by ring
      _ = (3 / Λ) ^ 2 := by rw [hsq]
  rw [hsq, hpow4]
  field_simp
  ring

-- Smoke-tests (CLAUDE.md principle 6): the public structures and defs elaborate.
#check (MinisuperspaceWDW.potential : MinisuperspaceWDW → ℝ → ℝ)
#check (deSitterPotential : ℝ → ℝ → ℝ)
#check (WheelerDeWittEquation.waveFunction : WheelerDeWittEquation → (ℝ → ℂ))
#check @WheelerDeWittEquation.potential_equation

end PhysProof.WheelerDeWitt

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.WheelerDeWitt
assert_no_sorry deSitter_turning_point
assert_no_sorry hartle_hawking_no_boundary
assert_no_sorry page_wootters_mechanism
assert_no_sorry wdw_vs_stone
end PhysProof.WheelerDeWitt
-- ============================================================
