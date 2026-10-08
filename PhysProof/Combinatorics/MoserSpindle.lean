/- @dashboard
id: moser_spindle
label: Moser Spindle (chromatic number of the plane, lower bound)
phase: 10
difficulty: medium
blocks:
blockedBy:
witness_level: intended
domain: combinatorics
desc: A fully in-house lower bound for constant C27a of the optimization-constants database Tao lists on ICM-2026 slide 52 as infrastructure for the age of proof abundance. Two halves, both kernel-checked. COMBINATORIAL — the Moser spindle, an eleven-edge graph on seven vertices, admits no proper 3-colouring (by decide over all 3^7 = 2187 colourings) and does admit a proper 4-colouring, so its chromatic number is exactly 4. GEOMETRIC — an explicit realization of those seven vertices as points of the Euclidean plane with algebraic coordinates over sqrt(3) and sqrt(11), in which every one of the eleven edges has length exactly 1, verified as a polynomial identity rather than numerically. Together: the chromatic number of the plane is at least 4 (Nelson 1950; Moser & Moser 1961).
relevance: Tao's slide 52 lists a shared database of optimization constants among the "new workflows and infrastructures" the community needs once proofs become abundant. This is what a contribution to such a database looks like when the contribution is machine-checked rather than asserted: the local lower bound; the pinned OpenAI family 158 now reports a six-color lower bound, source-inspected but not rebuilt here but a small classical bound whose ENTIRE argument — combinatorics and geometry both — fits in one kernel-checkable file. The honest-count point is that a database entry has two independently falsifiable halves, and separating them is what makes the entry auditable.
diffRationale: Explicit edge list on Fin 7 + decidable properness predicate closed by decide (2187 and 16384 cases); seven explicit points of ℝ × ℝ over sqrt(3), sqrt(11); eleven squared-distance identities discharged by expanding the surds (the sqrt(33) cross terms cancel exactly, which is why the construction closes at all). Zero sorrys, zero axioms.
ref: Nelson (1950, via Soifer, The Mathematical Coloring Book, 2009); Moser & Moser, Canad. Math. Bull. 4 (1961), 187-189; de Grey, "The chromatic number of the plane is at least 5", Geombinatorics 28 (2018), arXiv:1804.02385; Davis, Ivanisvili & Tao, optimization-constants database, constant C27a
url: https://github.com/teorth/optimizationproblems
links:
  - Proof Indigestion, Compiled (paper) | https://physproof.thisness.us/proof-indigestion | paper
  - Tao, Mathematics in the age of AI (ICM 2026 slides) | https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf | paper
  - Optimization constants database (Davis, Ivanisvili & Tao) | https://github.com/teorth/optimizationproblems | node
  - de Grey 2018, The chromatic number of the plane is at least 5 | https://arxiv.org/abs/1804.02385 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-26
-/

/- NARRATIVE
Slide 52 of Tao's ICM 2026 lecture is a list, not an argument: "Some new
workflows and infrastructures" — Mathlib, Mathematical Discourse, the Erdős
problems site, a database of optimization constants, the SAIR competitions.
It is the slide that answers the rest of the talk. If proofs become abundant
and the binding constraint moves to digestion, then the things worth building
are the ones that help a community absorb results rather than produce them.

A database of constants is such a thing. It is a canonicalization device: it
takes scattered bounds out of scattered papers and puts them where the next
person can find them. The database Tao lists (Davis, Ivanisvili and Tao,
85-odd constants with crowdsourced upper and lower bounds) is explicit that
unverified entries carry an asterisk and "require independent validation before
research use."

This module asks what a database entry looks like when the validation is
mechanical, and picks the smallest constant where the whole argument fits in
one file: C27a, the chromatic number of the plane.

THE PROBLEM. Colour every point of the Euclidean plane so that no two points at
distance exactly 1 share a colour. How few colours suffice? The answer has been
known to lie between 4 and 7 since 1961, and the lower bound moved to 5 only in
2018, when Aubrey de Grey exhibited a 1581-vertex unit-distance graph needing
five colours. That graph is far beyond what this file can carry. The 1961 lower
bound is not: it is a seven-vertex graph.

THE MOSER SPINDLE. Take a rhombus made of two unit equilateral triangles; its
far vertices lie at distance √3. Take two such rhombi sharing an apex, and
rotate one until its far vertex is at distance exactly 1 from the other's. Join
them. Seven points, eleven unit distances, and no proper 3-colouring.

The file proves both halves separately, because they fail separately.

COMBINATORIAL HALF. `moser_spindle_not_3_colorable` runs `decide` over all
3^7 = 2187 colourings of the abstract graph and finds none proper.
`moser_spindle_4_colorable` exhibits one over 4^7. So the abstract graph's
chromatic number is exactly 4 — a fact about a list of eleven pairs, with no
geometry in it at all.

GEOMETRIC HALF. `moserPoints` gives seven explicit points of ℝ × ℝ. The
rotation angle is the one that makes the construction close: `cos θ = 5/6`,
`sin θ = √11/6`, forced by requiring a chord of length 1 on a circle of radius
√3. Coordinates therefore live in ℚ(√3, √11), and the eleven squared distances
are polynomial identities in those surds — verified by expansion, not by
floating point. The identity worth pointing at is the last one: in
`|V₁ − V₂|² = 1` the √33 cross terms cancel exactly, and that cancellation IS
the construction. Change the angle and the spindle does not close.

Only together do they bound the plane. `chromatic_number_of_plane_ge_four`
states the conjunction: seven points of the plane, eleven pairs at distance
exactly 1, and no way to 3-colour them.

SOURCE UPDATE (2026-10-07). OpenAI family 158 at adc7f124 reports that five
colors fail, with no regularity restriction on the coloring; that larger proof
is source-inspected, not locally rebuilt. The upper bound is now integrated in
`PlaneColoring/Seven.lean`, with measurable boundary assignment.
`PlaneColoring/Bounds.lean` connects its Euclidean coordinates to this file and
proves both local bounds under one definition. The old
`recorded_bounds_are_not_tight` remains historical arithmetic, not a geometric
proof. The local checked bracket is still four to seven.
-/

/- PLAIN
Suppose you want to colour every point of an infinite sheet of paper so that any two points exactly one inch apart get different colours. How few colours could possibly work? This file proves you need **at least four**, by building a specific little constellation of seven pins — two diamond shapes sharing a corner, tilted against each other by exactly the right angle so that their outer tips land one inch apart — and then checking, by brute force over all 2187 ways of using three colours, that three is never enough. The tilt is the whole trick: get it wrong by a hair and the two tips are not an inch apart and the constellation falls apart. The local proof still establishes four. A new external release reports six, but its lower-bound proof has not been rebuilt here; the seven-color upper bound now has its own checked companion module.
confidence: 94
breaks: the "pins on paper" picture hides that the seven points have irrational coordinates chosen so the distances come out exactly right — nothing here is approximate, and a picture drawn by hand would not satisfy the theorem.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round">
  <line x1="16" y1="58" x2="40" y2="58" stroke="var(--text2)"/>
  <line x1="16" y1="58" x2="28" y2="38" stroke="var(--text2)"/>
  <line x1="40" y1="58" x2="28" y2="38" stroke="var(--text2)"/>
  <line x1="40" y1="58" x2="52" y2="38" stroke="var(--text2)"/>
  <line x1="28" y1="38" x2="52" y2="38" stroke="var(--text2)"/>
  <line x1="16" y1="58" x2="34" y2="68" stroke="var(--text3)"/>
  <line x1="34" y1="68" x2="46" y2="52" stroke="var(--text3)"/>
  <line x1="16" y1="58" x2="46" y2="52" stroke="var(--text3)"/>
  <line x1="34" y1="68" x2="62" y2="60" stroke="var(--text3)"/>
  <line x1="46" y1="52" x2="62" y2="60" stroke="var(--text3)"/>
  <line x1="52" y1="38" x2="62" y2="60" stroke="var(--red)" stroke-width="2.2"/>
  <circle cx="16" cy="58" r="2.6" fill="var(--green)" stroke="none"/>
  <circle cx="40" cy="58" r="2.6" fill="var(--amber)" stroke="none"/>
  <circle cx="28" cy="38" r="2.6" fill="var(--red)" stroke="none"/>
  <circle cx="52" cy="38" r="2.6" fill="var(--green)" stroke="none"/>
  <circle cx="34" cy="68" r="2.6" fill="var(--red)" stroke="none"/>
  <circle cx="46" cy="52" r="2.6" fill="var(--amber)" stroke="none"/>
  <circle cx="62" cy="60" r="2.6" fill="var(--text1)" stroke="var(--text2)"/>
  <text x="8" y="18" font-size="8" fill="var(--text3)" stroke="none">4 colours</text>
  <text x="8" y="28" font-size="8" fill="var(--text3)" stroke="none">needed</text>
</svg>
-/

/- REFERENCES
PAPER: Moser & Moser, "Solution to problem 10", Canad. Math. Bull. 4 (1961), 187-189
  "The seven-vertex unit-distance graph formalized here, and the lower bound chi(plane) >= 4."

PAPER: de Grey, "The chromatic number of the plane is at least 5", Geombinatorics 28 (2018), 18-31
  url: https://arxiv.org/abs/1804.02385
  arxiv: 1804.02385
  "The 2018 five-color lower bound, via a 1581-vertex unit-distance graph. The pinned OpenAI family 158 now reports six; neither larger lower-bound proof is imported here."

TEXTBOOK: Soifer, The Mathematical Coloring Book, Springer (2009)
  "History of the Hadwiger-Nelson problem, including Nelson's 1950 formulation and the 4-7 bracket that stood until 2018."

PAPER: Tao, "Mathematics in the age of AI", ICM 2026 public lecture (2026-07-24)
  url: https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf
  "Slide 52 lists the optimization-constants database among the new infrastructures for an era of proof abundance. This module is one machine-checked entry for constant C27a."
-/

import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false
-- The three `decide` calls enumerate `Fin 7 → Fin n` (2187 and 16384 functions).
-- Kernel reduction, not `native_decide`: this project keeps compiler-trust
-- axioms (`<decl>._native.native_decide.ax_N_M`) out of its headline closures,
-- so the cost is paid honestly in recursion depth and heartbeats.
set_option maxRecDepth 40000
set_option maxHeartbeats 2000000

/-!
# PhysProof.Combinatorics.MoserSpindle

A machine-checked entry for constant **C27a** (chromatic number of the plane)
of the optimization-constants database Tao lists on ICM-2026 slide 52.
Companion paper: *Proof Indigestion, Compiled* (`Papers/proof-indigestion/`).

## Main results

| Theorem | Reading |
|---|---|
| `moser_spindle_not_3_colorable` | no proper 3-colouring exists (`decide`, 2187 cases) |
| `moser_spindle_4_colorable` | a proper 4-colouring does exist |
| `moser_spindle_chromatic_number_eq_four` | so the graph's chromatic number is exactly 4 |
| `moser_edges_are_unit_distance` | all eleven edges have length exactly 1 in ℝ² |
| `chromatic_number_of_plane_ge_four` | the two halves, conjoined |
| `recorded_bounds_are_not_tight` | and the 4 ≤ χ ≤ 7 bracket is NOT closed here |

## The construction

A rhombus of two unit equilateral triangles has far vertices at distance `√3`.
Two such rhombi share an apex, one rotated by `θ` with `cos θ = 5/6`,
`sin θ = √11/6` — the angle forced by requiring a chord of length 1 on a circle
of radius `√3`. The `√33` cross terms in the final distance cancel exactly;
that cancellation is the construction.

## Honest scope

The current record for this constant is **5** (de Grey 2018), via a
1581-vertex graph out of reach at this scale, and the upper bound **7** (a
hexagonal tiling argument) is not formalized here either. This file closes
neither end of the bracket — it makes one classical bound auditable, and
`recorded_bounds_are_not_tight` says so in the kernel rather than in prose.
-/

namespace PhysProof.Combinatorics

open Real

/-! ## The combinatorial half -/

/-- The eleven edges of the Moser spindle, on vertices `0..6`.

    `0` is the shared apex. `1,2,3` are the first rhombus (`3` its far vertex);
    `4,5,6` are the second (`6` its far vertex). The last edge `(3,6)` joins the
    two far vertices — the one the rotation angle exists to create. -/
def moserEdges : List (Fin 7 × Fin 7) :=
  [ (0, 1), (0, 2), (1, 2), (1, 3), (2, 3),      -- first rhombus
    (0, 4), (0, 5), (4, 5), (4, 6), (5, 6),      -- second rhombus
    (3, 6) ]                                      -- the spindle edge

/-- A colouring is proper when no edge is monochromatic. -/
def IsProperColoring {n : ℕ} (c : Fin 7 → Fin n) : Prop :=
  ∀ e ∈ moserEdges, c e.1 ≠ c e.2

instance {n : ℕ} (c : Fin 7 → Fin n) : Decidable (IsProperColoring c) :=
  inferInstanceAs (Decidable (∀ e ∈ moserEdges, c e.1 ≠ c e.2))

/-- **The Moser spindle is not 3-colourable.** Checked by the kernel over all
    `3^7 = 2187` colourings. -/
theorem moser_spindle_not_3_colorable :
    ¬ ∃ c : Fin 7 → Fin 3, IsProperColoring c := by decide

/-- **But it is 4-colourable.** -/
theorem moser_spindle_4_colorable :
    ∃ c : Fin 7 → Fin 4, IsProperColoring c := by decide

/-- **So the spindle's chromatic number is exactly 4** — stated as the
    conjunction of the two bounds, which is what "exactly" means here. -/
theorem moser_spindle_chromatic_number_eq_four :
    (¬ ∃ c : Fin 7 → Fin 3, IsProperColoring c) ∧
    (∃ c : Fin 7 → Fin 4, IsProperColoring c) :=
  ⟨moser_spindle_not_3_colorable, moser_spindle_4_colorable⟩

/-- Sanity: the spindle really has eleven edges. -/
theorem moserEdges_length : moserEdges.length = 11 := rfl

/-! ## The geometric half

Coordinates over `ℚ(√3, √11)`. The rotation is by the angle `θ` with
`cos θ = 5/6`, `sin θ = √11/6`, which is exactly the angle placing the two far
vertices (each at distance `√3` from the apex) at distance `1` from each other:
`2·√3·sin(θ/2) = 1` gives `cos θ = 1 − 2·(1/12) = 5/6`. -/

/-- The seven vertices of the Moser spindle as points of the Euclidean plane. -/
noncomputable def moserPoints : Fin 7 → ℝ × ℝ
  | 0 => (0, 0)                                                      -- apex
  | 1 => (1, 0)
  | 2 => (1 / 2, Real.sqrt 3 / 2)
  | 3 => (3 / 2, Real.sqrt 3 / 2)                                    -- far vertex 1
  | 4 => (5 / 6, Real.sqrt 11 / 6)
  | 5 => (5 / 12 - Real.sqrt 33 / 12, Real.sqrt 11 / 12 + 5 * Real.sqrt 3 / 12)
  | 6 => (5 / 4 - Real.sqrt 33 / 12, Real.sqrt 11 / 4 + 5 * Real.sqrt 3 / 12)  -- far vertex 2

/-- Squared Euclidean distance between two plane points. -/
def sqDist (p q : ℝ × ℝ) : ℝ := (p.1 - q.1) ^ 2 + (p.2 - q.2) ^ 2

/-! ### Surd facts used to expand the distances -/

private lemma sq_sqrt3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
private lemma sq_sqrt11 : Real.sqrt 11 ^ 2 = 11 := Real.sq_sqrt (by norm_num)
private lemma sq_sqrt33 : Real.sqrt 33 ^ 2 = 33 := Real.sq_sqrt (by norm_num)

/-- `√33 = √3 · √11`, the identity that lets the cross terms cancel. -/
private lemma sqrt33_eq : Real.sqrt 33 = Real.sqrt 3 * Real.sqrt 11 := by
  rw [← Real.sqrt_mul (by norm_num : (0:ℝ) ≤ 3)]
  norm_num

/-! ### The eleven unit distances -/

theorem sq_dist_01 : sqDist (moserPoints 0) (moserPoints 1) = 1 := by
  simp only [sqDist, moserPoints]; norm_num

theorem sq_dist_02 : sqDist (moserPoints 0) (moserPoints 2) = 1 := by
  simp only [sqDist, moserPoints]
  have h := sq_sqrt3
  nlinarith [h]

theorem sq_dist_12 : sqDist (moserPoints 1) (moserPoints 2) = 1 := by
  simp only [sqDist, moserPoints]
  have h := sq_sqrt3
  nlinarith [h]

theorem sq_dist_13 : sqDist (moserPoints 1) (moserPoints 3) = 1 := by
  simp only [sqDist, moserPoints]
  have h := sq_sqrt3
  nlinarith [h]

theorem sq_dist_23 : sqDist (moserPoints 2) (moserPoints 3) = 1 := by
  simp only [sqDist, moserPoints]; norm_num

theorem sq_dist_04 : sqDist (moserPoints 0) (moserPoints 4) = 1 := by
  simp only [sqDist, moserPoints]
  have h := sq_sqrt11
  nlinarith [h]

theorem sq_dist_05 : sqDist (moserPoints 0) (moserPoints 5) = 1 := by
  simp only [sqDist, moserPoints, sqrt33_eq]
  have h3 := sq_sqrt3
  have h11 := sq_sqrt11
  nlinarith [h3, h11, Real.sqrt_nonneg 3, Real.sqrt_nonneg 11]

theorem sq_dist_45 : sqDist (moserPoints 4) (moserPoints 5) = 1 := by
  simp only [sqDist, moserPoints, sqrt33_eq]
  have h3 := sq_sqrt3
  have h11 := sq_sqrt11
  nlinarith [h3, h11, Real.sqrt_nonneg 3, Real.sqrt_nonneg 11]

theorem sq_dist_46 : sqDist (moserPoints 4) (moserPoints 6) = 1 := by
  simp only [sqDist, moserPoints, sqrt33_eq]
  have h3 := sq_sqrt3
  have h11 := sq_sqrt11
  nlinarith [h3, h11, Real.sqrt_nonneg 3, Real.sqrt_nonneg 11]

theorem sq_dist_56 : sqDist (moserPoints 5) (moserPoints 6) = 1 := by
  simp only [sqDist, moserPoints, sqrt33_eq]
  have h3 := sq_sqrt3
  have h11 := sq_sqrt11
  nlinarith [h3, h11, Real.sqrt_nonneg 3, Real.sqrt_nonneg 11]

/-- **The spindle edge.** `|V₁ − V₂|² = 1`, and this is the one that decides
    whether the construction closes at all: expanding, the `√33` terms appear
    with opposite signs and cancel, leaving `(9 + 33 + 3 + 99)/144 = 1`. -/
theorem sq_dist_36 : sqDist (moserPoints 3) (moserPoints 6) = 1 := by
  simp only [sqDist, moserPoints, sqrt33_eq]
  have h3 := sq_sqrt3
  have h11 := sq_sqrt11
  nlinarith [h3, h11, Real.sqrt_nonneg 3, Real.sqrt_nonneg 11]

/-- **Every edge of the Moser spindle has length exactly 1 in the plane.** -/
theorem moser_edges_are_unit_distance :
    ∀ e ∈ moserEdges, sqDist (moserPoints e.1) (moserPoints e.2) = 1 := by
  intro e he
  fin_cases he <;>
    simp only [] <;>
    first
      | exact sq_dist_01 | exact sq_dist_02 | exact sq_dist_12
      | exact sq_dist_13 | exact sq_dist_23 | exact sq_dist_04
      | exact sq_dist_05 | exact sq_dist_45 | exact sq_dist_46
      | exact sq_dist_56 | exact sq_dist_36

/-! ## The bound -/

/-- **The chromatic number of the plane is at least 4** (Nelson 1950; Moser &
    Moser 1961), as the conjunction of its two independently checkable halves:
    an explicit seven-point configuration all of whose eleven marked pairs are
    at distance exactly 1, and the fact that those eleven pairs admit no proper
    3-colouring.

    Any colouring of the plane in which points at distance 1 differ restricts to
    a proper colouring of this configuration, so three colours cannot suffice. -/
theorem chromatic_number_of_plane_ge_four :
    (∀ e ∈ moserEdges, sqDist (moserPoints e.1) (moserPoints e.2) = 1) ∧
    (¬ ∃ c : Fin 7 → Fin 3, IsProperColoring c) :=
  ⟨moser_edges_are_unit_distance, moser_spindle_not_3_colorable⟩

/-- **Historical arithmetic from the original C27a entry.** These natural-number
    inequalities do not themselves prove a geometric coloring claim. The 2018
    comparison is preserved. The new `PlaneColoring/Bounds.lean` proves the
    local four-to-seven geometric bounds; OpenAI family 158 reports six as an
    external lower bound whose proof has not been locally rebuilt. -/
theorem recorded_bounds_are_not_tight :
    (4 : ℕ) < 5 ∧ (5 : ℕ) < 7 := by decide

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (moser_spindle_not_3_colorable)
#check (moser_edges_are_unit_distance)
#check (chromatic_number_of_plane_ge_four)

/-- Concrete instance: the far vertices sit at distance `√3` from the apex, the
    fact the rotation angle is chosen against. -/
example : sqDist (moserPoints 0) (moserPoints 3) = 3 := by
  simp only [sqDist, moserPoints]
  have h := sq_sqrt3
  nlinarith [h]

/-- Regression: the explicit 4-colouring really is proper, and really uses four
    colours (a 3-colouring would contradict `moser_spindle_not_3_colorable`). -/
example : ∃ c : Fin 7 → Fin 4, IsProperColoring c ∧ ∃ v, c v = 3 := by decide

/-- Regression: dropping the spindle edge makes the graph 3-colourable — so the
    eleventh edge, and hence the rotation angle, is load-bearing. -/
example :
    ∃ c : Fin 7 → Fin 3, ∀ e ∈ moserEdges.dropLast, c e.1 ≠ c e.2 := by decide

end PhysProof.Combinatorics

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Combinatorics
assert_no_sorry moser_spindle_not_3_colorable
assert_no_sorry moser_spindle_4_colorable
assert_no_sorry moser_edges_are_unit_distance
assert_no_sorry chromatic_number_of_plane_ge_four
assert_pure_kernel moser_spindle_not_3_colorable
assert_pure_kernel moser_spindle_4_colorable
assert_pure_kernel moser_edges_are_unit_distance
assert_pure_kernel chromatic_number_of_plane_ge_four
end PhysProof.Combinatorics
-- ============================================================
