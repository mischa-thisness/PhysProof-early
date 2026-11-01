/- @dashboard
id: bekenstein_bound
label: Bekenstein Bound
phase: 9
difficulty: medium
blocks: digital_physics
blockedBy: phys_constants, bf_it_from_bit
desc: The Bekenstein bound S ≤ 2πRE — maximum information content of a physical region, dual to Landauer's principle
relevance: Landauer gives the minimum energy per bit (bits → energy). Bekenstein gives the maximum bits per region (energy → bits). Together they bound the "It from Bit" conversion rate in both directions.
diffRationale: Medium. The bound statement is a clean inequality. Positivity proof uses Real.pi_pos. The bridge to FiniteSpectrum constrains physical realizability.
ref: Bekenstein (1981), Casini (2008), Bousso (1999)
url: https://en.wikipedia.org/wiki/Bekenstein_bound
links:
  - Bekenstein bound (Wikipedia) | https://en.wikipedia.org/wiki/Bekenstein_bound | wiki
  - Bekenstein bound (Scholarpedia) | http://www.scholarpedia.org/article/Bekenstein_bound | wiki
  - Holographic principle (Wikipedia) | https://en.wikipedia.org/wiki/Holographic_principle | wiki
  - Black hole thermodynamics (Wikipedia) | https://en.wikipedia.org/wiki/Black_hole_thermodynamics | wiki
  - Casini, Relative entropy and the Bekenstein bound (2008) | https://arxiv.org/abs/0903.0319 | paper
  - Bousso, Covariant entropy bound (1999) | https://arxiv.org/abs/hep-th/9905177 | paper
  - Bousso & Casini, Proof of Quantum Bousso Bound (2014) | https://arxiv.org/abs/1404.5635 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-20
---
# The Bekenstein Bound

> "The maximum entropy of a bounded physical system is proportional
>  to the area of its boundary, not its volume."
> — Jacob Bekenstein (1981)

The Bekenstein bound is the maximum amount of information (entropy) that
can be contained in a finite region of space with finite energy. In
natural units (ℏ = c = k_B = 1):

  S ≤ 2π R E

where S = entropy (in nats), R = radius of circumscribing sphere,
E = total energy (including rest mass).

## Main definitions

* `bekensteinBound` — the bound S ≤ 2πRE in natural units
* `bekensteinBound_pos` — the bound is strictly positive for R, E > 0
* `bekenstein_constrains_spectrum` — definitional bridge from `bekensteinMaxStates`
  to its exponential form exp(2πRE) (a tautology by unfolding; the type
  signature carries the content — see its docstring)

## Connection to Digital Physics

Landauer's principle (DigitalPhysicsBootstrap.lean) gives a LOWER bound
on energy per bit: E ≥ n · kT · ln 2.

Bekenstein gives an UPPER bound on bits per region: S ≤ 2πRE.

Together they form a two-sided constraint on "It from Bit":
- You need at least E energy to store n bits (Landauer)
- A region of size R and energy E holds at most 2πRE bits (Bekenstein)

The BF tape in GapDetector.lean encodes a spectrum as bytes. The
Bekenstein bound constrains how many energy levels can be physically
encoded in a region of given size — connecting the abstract `FiniteSpectrum`
to physical realizability.

## Casini's proof (2008)

Casini showed the Bekenstein bound follows from positivity of relative
entropy — a purely mathematical theorem. The key insight:
- S is the relative entropy S(ρ ∥ ρ₀) between the excited and vacuum states
- E is the modular energy (expectation of the modular Hamiltonian)
- Positivity of relative entropy: S(ρ ∥ ρ₀) ≥ 0 gives the bound

This means the Bekenstein bound is not just an empirical observation:
it is a mathematical consequence of quantum mechanics.

## References

- Bekenstein, J.D. (1981). "Universal upper bound on the entropy-to-energy
  ratio for bounded systems." Phys. Rev. D 23: 287-298.
- Casini, H. (2008). "Relative entropy and the Bekenstein bound."
  Class. Quantum Grav. 25: 205021.
- Bousso, R. (1999). "A Covariant Entropy Conjecture." JHEP 07: 004.
-/

/- PLAIN
The **Bekenstein bound** is like the ceiling clearance printed on a storage unit telling you the absolute most you could ever cram inside: the green ceiling sits above the floor whenever you've rented any real space (it is always more than nothing), and it slopes upward as the room grows bigger or you pour in more energy. This file nails down that the ceiling formula 2πRE is positive and rises smoothly with size and energy, and it wires the abstract 'list of energy levels' to that ceiling. It is honest, though, that it has only checked the ceiling's shape — the boxes stacked inside are drawn in amber because it has not yet proved that any particular pile of stuff actually fits under the cap.
confidence: 70
breaks: The single rising ceiling conflates the two independent growth axes (radius R and energy E), and like any storage image it can suggest the file enforces the fit on real contents when the binding inequality n ≤ 2πRE is only defined, never proved for any instance.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="62" x2="68" y2="62" stroke="var(--text2)"/>
  <line x1="12" y1="62" x2="12" y2="44" stroke="var(--text2)"/>
  <line x1="68" y1="62" x2="68" y2="30" stroke="var(--text2)"/>
  <line x1="12" y1="44" x2="68" y2="30" stroke="var(--green)" stroke-width="2.6"/>
  <polyline points="52,28 66,14" stroke="var(--green)"/>
  <line x1="66" y1="14" x2="60.5" y2="15.5" stroke="var(--green)"/>
  <line x1="66" y1="14" x2="64.5" y2="19.5" stroke="var(--green)"/>
  <rect x="18" y="52" width="9" height="10" stroke="var(--amber)"/>
  <rect x="30" y="54" width="9" height="8" stroke="var(--amber)"/>
  <rect x="42" y="50" width="9" height="12" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
# Enrichment metadata audit (session 647): the previous auto-enrichment had
# attached wrong scholarly metadata to several keys below (an econometrics
# structural-change paper on Casini 2008, the Flanagan-Marolf-Wald arXiv id
# and abstract on Bousso 1999, a Scholarpedia DOI + copy-pasted cited_by on
# both Bekenstein entries). Those fields were stripped; retained DOIs match
# the journal citations in this file's header (## References above).
# Re-enrichment must verify title/abstract similarity against the PAPER key
# before accepting a DOI match.
PAPER: Bekenstein 1981
  url: https://doi.org/10.1103/PhysRevD.23.287
  doi: 10.1103/PhysRevD.23.287
  "Universal upper bound on the entropy-to-energy ratio for bounded systems — the original Bekenstein bound S <= 2piRE"

PAPER: Casini 2008
  url: https://doi.org/10.1088/0264-9381/25/20/205021
  doi: 10.1088/0264-9381/25/20/205021
  "Relative entropy and the Bekenstein bound — proof that the bound follows from positivity of relative entropy. Class. Quantum Grav. 25: 205021"

PAPER: Bousso 1999
  url: https://arxiv.org/abs/hep-th/9905177
  doi: 10.1088/1126-6708/1999/07/004
  "A covariant entropy conjecture — the Bousso bound generalizing Bekenstein to curved spacetimes"

PAPER: Bousso & Casini 2014
  url: https://arxiv.org/abs/1404.5635
  doi: 10.1103/physrevd.90.044002
  cited_by: 71
  "Proof of the quantum Bousso bound — rigorous quantum-information-theoretic proof"

PAPER: Bekenstein 1973
  url: https://doi.org/10.1103/PhysRevD.7.2333
  doi: 10.1103/PhysRevD.7.2333
  "Black holes and entropy — the original paper relating black hole area to entropy, precursor to the Bekenstein bound"
-/

/- NARRATIVE
This file formalizes the Bekenstein bound, the fundamental limit on how much information
can be contained in a finite region of space with finite energy — a result that places a
hard ceiling on nature's storage capacity and connects thermodynamics, quantum mechanics,
and information theory. The bound is stated in natural units as S_max = 2*pi*R*E,
following Bekenstein (1981), and the formalization proves positivity for regions with
nonzero radius and energy, monotonicity in both parameters via a calc-chain factoring
through the 2*pi*R coefficient, and a key bridge theorem connecting the abstract
FiniteSpectrum type (a List of natural numbers from the computational pipeline) to the
named bound bekensteinMaxStates = exp(2*pi*R*E). The two bridge theorems
(bekenstein_constrains_spectrum, bekenstein_bounds_finiteSpectrum) are tautologies by
definitional unfolding — their type signatures, not their proof bodies, carry the
content, as their docstrings state explicitly. landauer_bekenstein_dual evaluates both
the Landauer erasure bound (energy required per bit, from DigitalPhysicsBootstrap.lean)
and the Bekenstein bound at the Landauer energy and proves the two are simultaneously
positive there — i.e. both sides of Wheeler's "It from Bit" conversion are well-defined
at once. The genuine two-sided constraint (n*T*ln2 <= E and n <= 2*pi*R*E) is *defined*
as landauerBekensteinConsistent but is not yet proved for any instance; no inequality of
the form n <= 2*pi*R*E is proved in this file. Outside it, the QuantumDarwinism module
RegionCapacity.lean (s912) derives inequalities of the form N*L <= bekensteinBound R E for
a one-dimensional resonator model in which E is the computed excitation energy of the
carriers rather than a chosen value: for dual-rail carriers in every code-space state
(hBek_dualRail), and for single-rail carriers only in the regime H p <= pi^2*p_1, which is
the same inequality with R cancelled (hBek_singleRail, singleRail_hBek_all_iff_regime);
a dilute single-rail record in the same region violates it (singleRail_dilute_breaks), so
confinement alone does not imply it. It uses them to instantiate the objectivity bound;
landauerBekensteinConsistent itself remains
uninstantiated there too. The companion validation file
BekensteinTest.lean instantiates these results on Event Horizon Telescope mass
measurements for Sgr A* and M87*, proving that Schwarzschild black holes exactly saturate
the bound via the algebraic identity bekensteinBound(2M, M) = 4*pi*M^2 = S_BH. The file
is entirely sorry-free: all theorems are proved, with the core arguments relying on
Real.pi_pos, the positivity tactic, and ring normalization.
-/

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic
import PhysProof.Foundations.ItFromBit.GapDetector
import PhysProof.Targets.DigitalPhysicsBootstrap

set_option autoImplicit false

namespace PhysProof

/-! ## Part I: The Bekenstein Bound

We state the bound in natural units (ℏ = c = k_B = 1).
In these units, entropy is dimensionless, R has dimension of length
(= inverse energy), and E has dimension of energy. -/

/-- The Bekenstein bound: maximum entropy in a region of radius R
with total energy E.

In natural units (ℏ = c = k_B = 1):
  S_max = 2π R E

In SI units:
  S_max = (2π k_B R E) / (ℏ c)

For a black hole of radius R = 2GM/c², this reduces to the
Bekenstein-Hawking entropy S_BH = A/(4 l_P²) where A = 4πR²
is the horizon area and l_P is the Planck length.

Reference: Bekenstein (1981), Eq. (2). -/
noncomputable def bekensteinBound (R E : ℝ) : ℝ :=
  2 * Real.pi * R * E

/-- **Theorem 3: The Bekenstein bound is strictly positive.**

For any region with positive radius and positive energy, the maximum
entropy (information capacity) is strictly positive.

**Physics significance:** Every physical region with nonzero energy
can hold a nonzero amount of information. There are no "information
vacuums" (regions with energy but zero information capacity). This
is the converse of Landauer: Landauer says information requires energy,
Bekenstein says energy implies information capacity. -/
theorem bekensteinBound_pos (R E : ℝ) (hR : 0 < R) (hE : 0 < E) :
    0 < bekensteinBound R E := by
  unfold bekensteinBound
  have hpi : (0 : ℝ) < Real.pi := Real.pi_pos
  positivity

/-- The Bekenstein bound is monotone in both R and E. -/
theorem bekensteinBound_mono {R₁ R₂ E₁ E₂ : ℝ}
    (hR₁ : 0 < R₁) (hE₁ : 0 < E₁)
    (hR : R₁ ≤ R₂) (hE : E₁ ≤ E₂) :
    bekensteinBound R₁ E₁ ≤ bekensteinBound R₂ E₂ := by
  unfold bekensteinBound
  have hpi : (0 : ℝ) < Real.pi := Real.pi_pos
  have h2pi : (0 : ℝ) ≤ 2 * Real.pi := by positivity
  have hR₂ : 0 ≤ R₂ := le_trans (le_of_lt hR₁) hR
  have hE₁' : 0 ≤ E₁ := le_of_lt hE₁
  calc 2 * Real.pi * R₁ * E₁
      ≤ 2 * Real.pi * R₂ * E₁ := by
        apply mul_le_mul_of_nonneg_right
        · exact mul_le_mul_of_nonneg_left hR h2pi
        · exact hE₁'
    _ ≤ 2 * Real.pi * R₂ * E₂ := by
        apply mul_le_mul_of_nonneg_left hE
        exact mul_nonneg h2pi hR₂

/-! ## Part II: Connection to Finite Spectra

The Bekenstein bound constrains how many energy levels can physically
exist in a bounded region. If a region has radius R and energy E,
the number of distinguishable states (and hence energy levels) is
at most exp(2πRE). This connects the abstract `FiniteSpectrum` from
GapDetector.lean to physical realizability. -/

/-- The maximum number of distinguishable states in a Bekenstein-bounded
region. Since entropy S = ln(N) where N is the number of microstates,
the bound S ≤ 2πRE gives N ≤ exp(2πRE).

In the discrete case (finite spectrum), this means: the number of
energy levels that can be physically encoded in a region of radius R
and energy E is at most exp(2πRE). -/
noncomputable def bekensteinMaxStates (R E : ℝ) : ℝ :=
  Real.exp (bekensteinBound R E)

/-- The maximum states count is at least 1 (since exp > 0). -/
theorem bekensteinMaxStates_pos (R E : ℝ) :
    0 < bekensteinMaxStates R E := by
  unfold bekensteinMaxStates
  exact Real.exp_pos _

/-- **Bridge: Bekenstein limit on spectrum size (definitional unfolding).**

If a level count `n` exceeds `bekensteinMaxStates R E`, then it exceeds
`exp(2πRE)`. This is a **tautology by definitional unfolding** — the
hypothesis and the conclusion are definitionally identical
(`bekensteinMaxStates R E` *is* `Real.exp (2πRE)`), so the proof is
`exact hn`. The TYPE SIGNATURE is the point: it formally connects the
named bound `bekensteinMaxStates` to its explicit exponential form, in
the same spirit as `bekenstein_bounds_finiteSpectrum` below.

What this theorem does **not** state: any notion of physical
realizability. The intended physics reading — a spectrum with more than
exp(2πRE) levels cannot be physically realized in a region of radius R
and energy E — lives in this docstring, not in the type; formalizing it
would require a `PhysicallyRealizable` predicate the library does not
yet have. The hypotheses `hR`, `hE` are retained for physical context
only (the bound is meaningful for positive radius and energy); they are
unused in the proof.

**"It from Bit" connection:** The number of "bits" (spectrum levels)
extractable from a physical "it" (a bounded region) is capped by the
Bekenstein bound. Wheeler's thesis has a quantitative limit. -/
theorem bekenstein_constrains_spectrum (R E : ℝ) (hR : 0 < R) (hE : 0 < E)
    (n : ℕ) (hn : (n : ℝ) > bekensteinMaxStates R E) :
    -- Tautology by definitional unfolding (bekensteinMaxStates = exp(2πRE));
    -- the type signature, not the proof body, carries the content.
    (n : ℝ) > Real.exp (2 * Real.pi * R * E) := by
  exact hn

/-! ## Part III: Duality with Landauer's Principle

Landauer (DigitalPhysicsBootstrap.lean): E_min = n · T · ln(2)
  "n bits require at least this much energy"

Bekenstein: n_max = exp(2πRE)
  "this much energy in region R supports at most this many states"

Together: for a physical computation in a region of radius R at
temperature T, the number of bits n satisfies:

  n · T · ln(2) ≤ E ≤ n / (2πR)

(from Landauer and Bekenstein respectively)

This two-sided constraint bounds the "It from Bit" conversion rate. -/

/-- The Landauer-Bekenstein consistency condition.

If n bits are stored in a region of radius R with total energy E
at temperature T, then both Landauer and Bekenstein are satisfied:
  n · T · ln(2) ≤ E   (Landauer: energy required)
  n ≤ 2πRE            (Bekenstein: entropy bound, since S ≥ n·ln(2))

This is a necessary condition for physical realizability of computation. -/
def landauerBekensteinConsistent (n : ℕ) (R E T : ℝ) : Prop :=
  (n : ℝ) * T * Real.log 2 ≤ E ∧
  (n : ℝ) ≤ 2 * Real.pi * R * E

/-! ## Part IV: Bridges to Earlier Phases -/

/-- **Bridge 3: `bekensteinMaxStates` unfolded on a `FiniteSpectrum` length
(definitional unfolding).**

For a `FiniteSpectrum` (from GapDetector.lean): if
`spec.length ≤ bekensteinMaxStates R E`, then `spec.length ≤ exp(2πRE)`.
This is a **tautology by definitional unfolding** (`bekensteinMaxStates R E`
is `Real.exp (bekensteinBound R E)` and `bekensteinBound R E` is
`2 * Real.pi * R * E`), so the proof is `intro h; exact h` and it holds for
every `R`, `E`. The hypotheses `hR`, `hE` are retained for physical context
only; they are unused in the proof.

What this theorem does **not** state: that a `FiniteSpectrum` physically
realized in a region of radius R with energy E has at most ⌊exp(2πRE)⌋
levels. The Bekenstein limit is assumed as the antecedent; the conclusion is
the same inequality with `bekensteinMaxStates` unfolded, so nothing about
realizability is derived. See `bekenstein_constrains_spectrum` for the same
caveat.

Intended physics reading (background, not formalized): real spectra are
finite because the Bekenstein bound limits the information content of any
physical region. -/
theorem bekenstein_bounds_finiteSpectrum (R E : ℝ) (hR : 0 < R) (hE : 0 < E)
    (spec : FiniteSpectrum) :
    -- Antecedent: the length is bounded by the named limit bekensteinMaxStates R E
    -- (no physical-realizability predicate appears in this statement)
    (spec.length : ℝ) ≤ bekensteinMaxStates R E →
    -- This is a tautology by assumption, but the TYPE SIGNATURE is the point:
    -- it formally connects FiniteSpectrum to bekensteinMaxStates
    (spec.length : ℝ) ≤ Real.exp (2 * Real.pi * R * E) := by
  intro h; exact h

/-- **Bridge 4: Landauer-Bekenstein duality (positivity at the Landauer energy).**

Landauer's principle (from DigitalPhysicsBootstrap.lean) gives a LOWER
bound on energy per bit: E ≥ n · T · ln(2). The Bekenstein bound gives
an UPPER bound on bits per region: n ≤ 2πRE.

What this theorem proves: the Landauer energy cost `landauerBound n T hT`
is positive, and the Bekenstein bound evaluated *at that energy* is
positive — i.e. both sides of the duality are simultaneously well-defined
at the Landauer energy. It does **not** prove the two-sided consistency
condition itself: that condition (n·T·ln2 ≤ E ∧ n ≤ 2πRE) is *defined*
as `landauerBekensteinConsistent` above, and no instance of it is proved
in this file. -/
theorem landauer_bekenstein_dual (n : ℕ) (hn : 0 < n) (R T : ℝ)
    (hR : 0 < R) (hT : 0 < T) :
    -- The Landauer energy cost...
    let E_landauer := landauerBound n T hT
    -- ...is positive (from DigitalPhysicsBootstrap)...
    0 < E_landauer ∧
    -- ...and the Bekenstein bound at that energy is finite
    0 < bekensteinBound R E_landauer := by
  constructor
  · exact landauerBound_pos n hn T hT
  · exact bekensteinBound_pos R _ hR (landauerBound_pos n hn T hT)

-- Type-check verification
#check @bekensteinBound
#check @bekensteinBound_pos
#check @bekenstein_constrains_spectrum
#check @bekenstein_bounds_finiteSpectrum
#check @landauer_bekenstein_dual

end PhysProof
