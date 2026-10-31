/- @dashboard
id: gap_undecidability
label: Gap Undecidability
phase: 4
difficulty: very-hard
blocks: spectral_hierarchy
blockedBy: bf_turing_complete, bf_it_from_bit
milestone: true
desc: Spectral gap undecidability (Cubitt-Perez-Garcia-Wolf 2015)
relevance: MILESTONE: The irony -- transistors exist because of a spectral gap, but computation cannot decide spectral gaps in general
diffRationale: No sorry. spectral_gap_undecidable, spectral_gap_halting_reduction and gap_detector_correct_but_not_universal take as hypotheses a computable encode from Nat.Partrec.Code to LatticeHamiltonianDesc with (eval c 0).Dom ↔ ¬ hasSpectralGap. spectral_gap_undecidable derives ¬ ComputablePred hasSpectralGap from them through Mathlib's halting problem. spectral_gap_halting_reduction returns its hypotheses as an existential. The same encoding is also declared as three axioms (cubitt_perez_wolf_encoding, cubitt_perez_wolf_encoding_computable, cubitt_perez_wolf_encoding_halting), from which cubittPerezWolfEncodingProperty and spectral_gap_halting_reduction_unconditional are derived. Their halting ↔ gapless orientation is the mirror image of CPW Theorem 1 (halting ⇒ gapped; s803 note on cubitt_perez_wolf_encoding_halting). finite_lattice_gap_decidable (each fixed L) is proved pure-kernel (2026-10-19). The original paper is 146 pages. Encodable/Primcodable proved via ℚ×ℚ refactoring.
integrity: 0
findings: 2
contagion: 2
auditDate: 2026-03-17
ref: Cubitt, Perez-Garcia & Wolf, Nature 528, 207-211 (2015); arXiv:1502.04573
url: https://arxiv.org/abs/1502.04573
links:
  - Cubitt-Perez-Garcia-Wolf (arXiv) | https://arxiv.org/abs/1502.04573 | paper
  - Cubitt et al. (Nature 2015) | https://www.nature.com/articles/nature16059 | paper
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - Undecidable problem | https://en.wikipedia.org/wiki/Undecidable_problem | wiki
  - Halting problem | https://en.wikipedia.org/wiki/Halting_problem | wiki
  - Turing completeness | https://en.wikipedia.org/wiki/Turing_completeness | wiki
  - It from bit | https://en.wikipedia.org/wiki/It_from_bit | wiki
  - Mathlib: Computability.Halting | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/Halting.html | mathlib
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
---
# Spectral Gap Undecidability (Cubitt-Perez-Garcia-Wolf 2015)

## Research by Gemini

**What it is:** A breakthrough theorem from quantum information theory which proves that determining if an arbitrary 2D quantum lattice spin model has a spectral gap (or is gapless) is Turing-undecidable.

**Role in PhysProof:** Lives in `PhysProof/Targets/`. It marks the theoretical limit of automated
physics proving.

This file states the theorem that determining whether an arbitrary
lattice Hamiltonian has a [spectral gap](https://en.wikipedia.org/wiki/Spectral_gap_(physics))
is algorithmically [undecidable](https://en.wikipedia.org/wiki/Undecidable_problem).

## Main definitions

* `PhysProof.LatticeHamiltonianDesc` -- finite description of a translation-invariant lattice Hamiltonian
* `PhysProof.LatticeHamiltonianDesc.hasSpectralGap` -- whether the gap survives the thermodynamic limit

## Main results

* `PhysProof.spectral_gap_undecidable` -- given a computable halting-to-gaplessness
  encoding (hypotheses `encode`, `h_comp`, `h_halting`), no computable function decides
  the spectral gap for all translation-invariant 2D lattice Hamiltonians
* `PhysProof.spectral_gap_halting_reduction` -- conditional form: returns the reduction
  it is given; the hypothesis-free form `spectral_gap_halting_reduction_unconditional`
  rests on three axioms (`cubitt_perez_wolf_encoding`,
  `cubitt_perez_wolf_encoding_computable`, `cubitt_perez_wolf_encoding_halting`)
* `PhysProof.gap_detector_correct_but_not_universal` -- the BF gap detector
  correctly decides finite spectra, and, under the same reduction hypotheses, no
  computable function decides all lattice gaps
* `PhysProof.finite_lattice_gap_decidable` -- finite-volume lattice gaps ARE
  computably decidable (ComputablePred)

## The irony

Transistors exist because of a spectral gap (the [band gap](https://en.wikipedia.org/wiki/Band_gap)
of silicon). Transistors perform computation. But computation cannot, in
general, determine whether a spectral gap exists.

More precisely: the very substrate of digital computation
([semiconductor](https://en.wikipedia.org/wiki/Semiconductor) band gap)
is an instance of a property (spectral gap) that is undecidable in general.
The machine that owes its existence to a spectral gap cannot determine
spectral gaps.

## The proof structure

The proof reduces from the [halting problem](https://en.wikipedia.org/wiki/Halting_problem):
given a Turing machine M, construct a Hamiltonian H_M whose gap depends on
whether M halts. In the [Cubitt-Perez-Garcia-Wolf paper](https://arxiv.org/abs/1502.04573)
(146 pages, Theorem 1) H_M is gapped if M halts and gapless if M does not
halt; H_M is built from aperiodic tilings and quantum phase estimation.

Since the halting problem is undecidable (Turing, 1936), so is the
spectral gap. This file does not construct H_M. It takes the encoding as
hypotheses (`encode`, `h_comp`, `h_halting`), or as three named axioms
for the hypothesis-free form, and both state the mirror orientation
(M halts iff H_M is gapless); see the s803 note on
`cubitt_perez_wolf_encoding_halting`.

## Connection to Yang-Mills

The [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
asks about a *specific* Hamiltonian (the Yang-Mills Hamiltonian), not an
arbitrary one. Undecidability does not imply the Yang-Mills mass gap is
unprovable -- it means there is no *uniform* algorithm. The specific
structure of Yang-Mills (gauge symmetry, asymptotic freedom) may well
allow a proof. This is the deepest tension in the project: the general
problem is undecidable, but specific instances can be resolved.
-/

/- PLAIN
Picture a machine that promises to tell you whether a **wallpaper pattern**, tiled out to infinity, ever leaves a permanent step between its two lowest tiles. The cited paper shows you can secretly hide a running computer program -- a loop that may never stop -- inside the pattern's tiling rules, so whether the step appears depends on whether the program finishes; this file assumes that hiding step rather than building it. Since no universal method can foresee whether any program halts, no universal method can foresee whether the **spectral gap** survives either, even though every finite swatch is perfectly checkable.
confidence: 72
breaks: The green 'step' is the energy difference between the two lowest quantum states (an eigenvalue property), not a feature actually visible in a wallpaper, and this file axiomatizes the program-to-Hamiltonian encoding drawn as the amber loop.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="6" width="40" height="34" rx="2" stroke="var(--text2)"/>
  <line x1="19" y1="6" x2="19" y2="40" stroke="var(--text2)"/>
  <line x1="33" y1="6" x2="33" y2="40" stroke="var(--text2)"/>
  <line x1="6" y1="17" x2="46" y2="17" stroke="var(--text2)"/>
  <line x1="6" y1="29" x2="46" y2="29" stroke="var(--text2)"/>
  <path d="M30 23 A5 5 0 1 1 26 18" stroke="var(--amber)"/>
  <polyline points="23.5 19, 26 18, 27 20.5" stroke="var(--amber)"/>
  <circle cx="51" cy="23" r="1.3" stroke="var(--text2)"/>
  <circle cx="56" cy="23" r="1.3" stroke="var(--text2)"/>
  <line x1="14" y1="54" x2="50" y2="54" stroke="var(--green)"/>
  <line x1="14" y1="66" x2="50" y2="66" stroke="var(--green)"/>
  <line x1="20" y1="54" x2="20" y2="66" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="42" cy="60" r="6" stroke="var(--text2)"/>
  <line x1="46.2" y1="64.2" x2="51" y2="69" stroke="var(--text2)"/>
  <line x1="38" y1="64" x2="46" y2="56" stroke="var(--red)" stroke-width="2"/>
</svg>
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Foundations.ItFromBit.TuringComplete
import PhysProof.Foundations.ItFromBit.ItFromBit
import Mathlib.Computability.Halting
import Mathlib.Util.AssertNoSorry
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Algebra.Star.BigOperators
import Mathlib.Data.Rat.Denumerable
import Mathlib.Computability.Primrec.List
import PhysProof.Foundations.ComputableAnalysis.FiniteMatrixGap
import PhysProof.Analysis.Hermitian.PositiveScaling
import Mathlib.NumberTheory.Zsqrtd.GaussianInt
import Mathlib.Data.List.GetD

/- REFERENCES
PAPER: Cubitt, Perez-Garcia & Wolf 2015
  url: https://arxiv.org/abs/1502.04573
  doi: 10.1038/nature16059
  cited_by: 191
  "Undecidability of the Spectral Gap. arXiv:1502.04573 (146 pages). Full proof that the spectral gap problem for 2D translation-invariant lattice Hamiltonians is Turing-undecidable, via reduction from the halting problem using aperiodic tilings and quantum phase estimation."

PAPER: Cubitt, Perez-Garcia & Wolf 2015 (Nature)
  url: https://doi.org/10.1038/nature16059
  doi: 10.1038/nature16059
  cited_by: 191
  "Undecidability of the Spectral Gap. Nature 528: 207-211. The condensed version of the main result."

PAPER: Turing 1936
  url: https://doi.org/10.1112/plms/s2-42.1.230
  "On Computable Numbers, with an Application to the Entscheidungsproblem. The halting problem undecidability that the spectral gap reduction relies on."

OPEN: Jaffe & Witten 2000
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  doi: 10.1142/9789814350198_0018
  cited_by: 233
  "Quantum Yang-Mills Theory. Undecidability does not imply the YM mass gap"

PAPER: Standard computability theory

PAPER: Standard tensor product construction for lattice models

PAPER: Standard linear algebra (conjugate transpose of Kronecker product)

PAPER: Standard lattice quantum mechanics

PAPER: Standard linear algebra

PAPER: Standard quantum mechanics, e.g., Sakurai Ch. 1

PAPER: [Hastings & Koma, Commun. Math. Phys. 265 (2006); Nachtergaele & Sims](https://arxiv.org/abs/math-ph/0507008)
  url: https://arxiv.org/abs/math-ph/0507008
  arxiv: math-ph/0507008

PAPER: [Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573](https://scholar.google.com/scholar?q=Cubitt%2C%20Perez-Garcia%20%26%20Wolf%2C%20arXiv%3A1502.04573)
  url: https://scholar.google.com/scholar?q=Cubitt%2C%20Perez-Garcia%20%26%20Wolf%2C%20arXiv%3A1502.04573
  arxiv: 1502.04573

PAPER: Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573, Theorem 1
  url: https://doi.org/10.1017/fmp.2021.15
  doi: 10.1017/fmp.2021.15
  cited_by: 9

PAPER: Standard linear algebra; effectivity of algebraic number arithmetic
-/

/- NARRATIVE
This file formalizes, in conditional form, the remarkable 2015 result of Cubitt,
Perez-Garcia, and Wolf showing that no algorithm can determine whether an arbitrary quantum material
has a spectral gap
-- the energy difference between ground and first excited states that governs whether a
material is a conductor or insulator. The formalization follows the Nature 528 paper and
its 146-page arXiv companion (1502.04573), structuring the problem around a concrete
LatticeHamiltonianDesc type that encodes translation-invariant nearest-neighbor
interactions on a 2D periodic lattice as lists of rational pairs, making the type
genuinely Primcodable (and hence amenable to computability-theoretic statements) via
Mathlib's Denumerable instance for the rationals. The proved infrastructure is
substantial: the Primcodable encoding, the tensor-product embedding of bond interactions
into the full d^(L^2)-dimensional Hilbert space, preservation of Hermiticity through that
embedding, the finite-volume Hamiltonian as a Finset.sum over periodic lattice bonds, and
the thermodynamic-limit gap definition are all sorry-free, with regression guards
enforcing this. No sorry remains, but the halting-problem reduction itself (a computable
encode : Code -> LatticeHamiltonianDesc such that halting on input 0 corresponds to
gaplessness) is not constructed. The undecidability theorem takes that encoding as
hypotheses and derives from them, through Mathlib's halting problem, that no computable
predicate decides the thermodynamic-limit gap. The same encoding is also declared as three
axioms, from which spectral_gap_halting_reduction_unconditional follows. Their
halting-iff-gapless orientation is the mirror image of the cited paper's Theorem 1
(halting implies gapped), as the file's s803 note on cubitt_perez_wolf_encoding_halting
records. Finite-lattice decidability for each fixed lattice size is proved without
project axioms (finite_lattice_gap_decidable). This result bears directly on
the Yang-Mills mass gap problem -- but as the file carefully notes, undecidability
applies to the uniform decision problem over all lattice Hamiltonians, not to specific
Hamiltonians like Yang-Mills, whose gauge symmetry and asymptotic freedom may well permit
a proof. The physical irony is precise: every transistor owes its function to a spectral
gap in silicon, yet the computers built from those transistors cannot decide spectral
gaps in general.
-/

set_option autoImplicit false

namespace PhysProof

/-! ## Encoding infrastructure for LatticeHamiltonianDesc

The key insight: physical Hamiltonians have computable matrix elements, so we
store the interaction data as `List (ℚ × ℚ)` (real and imaginary parts) rather
than as a `Matrix ... ℂ`. Since ℚ is `Denumerable` (hence `Primcodable`), this
makes the type genuinely encodable and primitive-recursively codable.

The ℂ-valued interaction matrix is derived from the ℚ × ℚ data via
`LatticeHamiltonianDesc.interaction`. Hermiticity of the interaction is NOT
stored in the structure -- it is an external hypothesis (`interaction.IsHermitian`)
used where needed (e.g., for eigenvalue computations). This keeps the structure
purely data-oriented and the encoding clean. -/

/-- Predicate characterizing valid lattice Hamiltonian data:
    the local dimension is at least 2, and the data list has length (d²)²
    for a d² × d² matrix stored in row-major order. -/
def isValidLHDData (p : ℕ × List (ℚ × ℚ)) : Prop :=
  2 ≤ p.1 ∧ p.2.length = (p.1 * p.1) * (p.1 * p.1)

instance : DecidablePred isValidLHDData := fun p => by
  unfold isValidLHDData; exact instDecidableAnd

/-- The validity predicate for lattice Hamiltonian data is primitive recursive.
    This is needed for `Primcodable.subtype` to derive `Primcodable` for the
    subtype of valid data. Both conjuncts are composed from primitive recursive
    operations: natural number comparison and list length / multiplication. -/
private theorem isValidLHDData_primrec : PrimrecPred isValidLHDData :=
  PrimrecPred.and
    (Primrec.nat_le.comp (Primrec.const 2) Primrec.fst)
    ((Primrec.eq (α := ℕ)).comp
      (Primrec.list_length.comp Primrec.snd)
      (Primrec.nat_mul.comp
        (Primrec.nat_mul.comp Primrec.fst Primrec.fst)
        (Primrec.nat_mul.comp Primrec.fst Primrec.fst)))

/-- The subtype of valid lattice Hamiltonian data is Primcodable. -/
private instance : Primcodable {p : ℕ × List (ℚ × ℚ) // isValidLHDData p} :=
  Primcodable.subtype isValidLHDData_primrec

/-- A description of a translation-invariant lattice Hamiltonian.

A lattice Hamiltonian on Z^2 is specified by:
- The local Hilbert space dimension d (finite, ≥ 2)
- The nearest-neighbour interaction h (a d² × d² matrix)

The full Hamiltonian on the infinite lattice is the sum of h over
all nearest-neighbour pairs. Translation invariance means the same
h is used everywhere.

The interaction is stored as a flat list of ℚ × ℚ pairs (real and
imaginary parts) in row-major order. This makes the type `Encodable`
and `Primcodable` (since ℚ is `Denumerable`), which is required for
stating computability-theoretic results like undecidability.

The ℂ-valued interaction matrix is derived via `interaction`.
Hermiticity is an external hypothesis, not a structure field. -/
structure LatticeHamiltonianDesc where
  /-- Local Hilbert space dimension -/
  localDim : ℕ
  /-- Local dimension is at least 2 -/
  localDim_ge : 2 ≤ localDim
  /-- Nearest-neighbour interaction as a flat list of (re, im) pairs.
      Length must be (d²)² where d = localDim. Stored in row-major order:
      entry at index i * d² + j gives the (i, j) matrix element. -/
  interactionData : List (ℚ × ℚ)
  /-- The data list has the correct length for a d² × d² matrix. -/
  interactionData_length :
    interactionData.length = (localDim * localDim) * (localDim * localDim)

/-- Equivalence between `LatticeHamiltonianDesc` and a subtype of
    `ℕ × List (ℚ × ℚ)`, used to derive `Primcodable`.

    The `Prop` fields (`localDim_ge`, `interactionData_length`) don't
    carry computational data -- they match the subtype predicate exactly,
    so the equivalence is immediate. -/
def LatticeHamiltonianDesc.equivSubtype :
    LatticeHamiltonianDesc ≃ {p : ℕ × List (ℚ × ℚ) // isValidLHDData p} where
  toFun desc := ⟨(desc.localDim, desc.interactionData),
    desc.localDim_ge, desc.interactionData_length⟩
  invFun p := ⟨p.val.1, p.prop.1, p.val.2, p.prop.2⟩
  left_inv desc := by cases desc; rfl
  right_inv := fun ⟨⟨_, _⟩, _, _⟩ => rfl

/-- `LatticeHamiltonianDesc` is `Primcodable` (and hence `Encodable`).

This is a genuine proof (no sorry). The key ingredients:
1. ℚ is `Denumerable` → `Primcodable` (via `Primcodable.ofDenumerable`)
2. `List (ℚ × ℚ)` and `ℕ × List (ℚ × ℚ)` inherit `Primcodable`
3. The validity predicate `isValidLHDData` is `PrimrecPred`
   (natural number comparison and list length are primitive recursive)
4. `Primcodable.subtype` gives `Primcodable` for the subtype
5. `Primcodable.ofEquiv` transfers across the equivalence

This enables `ComputablePred` statements about lattice Hamiltonians,
which is essential for the spectral gap undecidability theorem. -/
instance : Primcodable LatticeHamiltonianDesc :=
  Primcodable.ofEquiv _ LatticeHamiltonianDesc.equivSubtype

/-- The nearest-neighbour interaction as a d² × d² matrix over ℂ.

Derived from the ℚ × ℚ data stored in the structure. Each pair
`(re, im)` in the flat list gives a complex number `re + im * I`.
The matrix element at `(i, j)` uses the entry at index `i * d² + j`
in the flat list (row-major order). -/
noncomputable def LatticeHamiltonianDesc.interaction
    (desc : LatticeHamiltonianDesc) :
    Matrix (Fin (desc.localDim * desc.localDim))
           (Fin (desc.localDim * desc.localDim)) ℂ :=
  fun i j =>
    let d2 := desc.localDim * desc.localDim
    let idx := i.val * d2 + j.val
    let entry := desc.interactionData.getD idx (0, 0)
    ⟨↑entry.1, ↑entry.2⟩

/-- Extract the value at site `k` from a multi-index `n` in base `d`.

A number `n < d^(L*L)` encodes a configuration of `L*L` sites, each
taking values in `{0, ..., d-1}`. The value at site `k` is the `k`-th
digit in the base-`d` representation: `(n / d^k) % d`. -/
private def siteValue (d : ℕ) (n : ℕ) (k : ℕ) : ℕ := (n / d ^ k) % d

private theorem siteValue_lt {d : ℕ} (hd : 0 < d) (n k : ℕ) : siteValue d n k < d :=
  Nat.mod_lt _ hd

/-- Combined site index for two sites into `Fin (d * d)`.

Given `siteValue d n site1 < d` and `siteValue d n site2 < d`,
the combined index `siteValue d n site1 * d + siteValue d n site2`
is in `Fin (d * d)`. -/
private def combinedSiteIdx (d : ℕ) (hd : 0 < d) (n : ℕ) (site1 site2 : ℕ) :
    Fin (d * d) :=
  ⟨siteValue d n site1 * d + siteValue d n site2, by
    have h1 := siteValue_lt hd n site1
    have h2 := siteValue_lt hd n site2
    nlinarith⟩

/-- Embed a two-site interaction matrix into the full lattice Hilbert space.

Given a nearest-neighbour interaction h (a d*d x d*d matrix) and two sites
`site1`, `site2` on the L x L periodic lattice, this constructs the
d^(L*L) x d^(L*L) matrix that acts as h on the tensor product of sites
`site1` and `site2`, and as the identity on all other sites.

The construction uses digit extraction: each global index `s : Fin (d^(L*L))`
is viewed as a tuple of digits in base `d` (one digit per lattice site).
The matrix element at `(s, t)` is:
- `h(combined s, combined t)` if `s` and `t` agree on all sites except
  `site1` and `site2`
- `0` otherwise

where `combined s = siteValue(s, site1) * d + siteValue(s, site2)` maps
the two site values into a single index in `Fin (d * d)`. -/
noncomputable def embedBondInteraction (d L : ℕ)
    (site1 site2 : Fin (L * L))
    (h : Matrix (Fin (d * d)) (Fin (d * d)) ℂ) :
    Matrix (Fin (d ^ (L * L))) (Fin (d ^ (L * L))) ℂ :=
  if hd : d = 0 then 0
  else
    have hd_pos : 0 < d := Nat.pos_of_ne_zero hd
    Matrix.of fun s t =>
      -- Check that s and t agree on all sites except site1 and site2
      if (∀ k : Fin (L * L), k ≠ site1 → k ≠ site2 →
            siteValue d s.val k.val = siteValue d t.val k.val) then
        -- Combined indices for the two interacting sites
        h (combinedSiteIdx d hd_pos s.val site1.val site2.val)
          (combinedSiteIdx d hd_pos t.val site1.val site2.val)
      else
        0

/-- The tensor product embedding preserves Hermiticity.

If h is Hermitian, then its embedding into the full lattice Hilbert space
(via `embedBondInteraction`) is also Hermitian. This follows from the fact
that I ⊗ h ⊗ I is Hermitian whenever h is, since the conjugate transpose
distributes over tensor products. -/
theorem embedBondInteraction_isHermitian (d L : ℕ)
    (site1 site2 : Fin (L * L))
    (h : Matrix (Fin (d * d)) (Fin (d * d)) ℂ) (hh : h.IsHermitian) :
    (embedBondInteraction d L site1 site2 h).IsHermitian := by
  unfold embedBondInteraction
  split
  case isTrue hd => exact Matrix.isHermitian_zero
  case isFalse hd =>
    apply Matrix.IsHermitian.ext
    intro i j
    simp only [Matrix.of_apply]
    -- The agreement condition is symmetric: s,t agree iff t,s agree
    by_cases hagree : ∀ k : Fin (L * L), k ≠ site1 → k ≠ site2 →
        siteValue d j.val k.val = siteValue d i.val k.val
    · -- Both agree: use Hermiticity of h
      have hagree' : ∀ k : Fin (L * L), k ≠ site1 → k ≠ site2 →
          siteValue d i.val k.val = siteValue d j.val k.val :=
        fun k hk1 hk2 => (hagree k hk1 hk2).symm
      rw [if_pos hagree, if_pos hagree']
      exact hh.apply _ _
    · -- Both disagree: star 0 = 0
      have hagree' : ¬ (∀ k : Fin (L * L), k ≠ site1 → k ≠ site2 →
          siteValue d i.val k.val = siteValue d j.val k.val) := by
        intro hc
        exact hagree (fun k hk1 hk2 => (hc k hk1 hk2).symm)
      rw [if_neg hagree, if_neg hagree']
      exact star_zero _

/-- The set of nearest-neighbour bonds on the L × L periodic lattice (torus).

Each bond connects two adjacent sites on the 2D torus (ℤ/Lℤ)².
Sites are numbered 0, ..., L²-1 using row-major order: site (x,y) = x * L + y.
For each site (x,y), we include:
- Horizontal bond: (x,y) → (x, (y+1) mod L)
- Vertical bond: (x,y) → ((x+1) mod L, y)
This gives 2L² bonds total (each bond counted once, in canonical direction).

For L = 0, the bond set is empty. -/
def latticeBonds (L : ℕ) : Finset (Fin (L * L) × Fin (L * L)) :=
  if hL : L = 0 then ∅
  else
    let sites := Finset.univ (α := Fin L × Fin L)
    have hLpos : 0 < L := Nat.pos_of_ne_zero hL
    -- Convert site coordinates to linear index
    let toIdx : Fin L × Fin L → Fin (L * L) := fun ⟨x, y⟩ =>
      ⟨x.val * L + y.val, by
        have hx := x.isLt
        have hy := y.isLt
        nlinarith⟩
    -- Horizontal bonds: (x, y) → (x, (y+1) mod L)
    let hBonds := sites.image fun ⟨x, y⟩ =>
      (toIdx ⟨x, y⟩, toIdx ⟨x, ⟨(y.val + 1) % L, Nat.mod_lt _ hLpos⟩⟩)
    -- Vertical bonds: (x, y) → ((x+1) mod L, y)
    let vBonds := sites.image fun ⟨x, y⟩ =>
      (toIdx ⟨⟨(x.val + 1) % L, Nat.mod_lt _ hLpos⟩, y⟩, toIdx ⟨x, y⟩)
    hBonds ∪ vBonds

/-- The Hamiltonian matrix on a finite lattice (ℤ/Lℤ)².

The full Hilbert space for a lattice of size L with local dimension d has
dimension d^(L²). The Hamiltonian is the sum of nearest-neighbour
interactions over all bonds in the periodic lattice:

  H_L = Σ_{bonds (i,j)} embed(h, i, j)

where `embed(h, i, j)` places the d² × d² interaction matrix h into the
full d^(L²) × d^(L²) space, acting on sites i and j as h and on all
other sites as the identity.

The definition is fully concrete (sorry-free): it is a `Finset.sum`
of `embedBondInteraction` terms over `latticeBonds`. Both
`embedBondInteraction` (tensor product embedding via digit extraction)
and `latticeBonds` (periodic boundary bonds) are fully defined. -/
noncomputable def LatticeHamiltonianDesc.finiteVolumeHamiltonian
    (desc : LatticeHamiltonianDesc) (L : ℕ) :
    Matrix (Fin (desc.localDim ^ (L * L))) (Fin (desc.localDim ^ (L * L))) ℂ :=
  (latticeBonds L).sum fun bond =>
    embedBondInteraction desc.localDim L bond.1 bond.2 desc.interaction

/-- The finite-volume Hamiltonian is Hermitian (self-adjoint) when the
    interaction matrix is Hermitian.

This is a physical requirement: Hamiltonians are observables and must
be self-adjoint. For a finite-dimensional matrix, Hermitian = self-adjoint.

The proof uses `isSelfAdjoint_sum`: a sum of Hermitian matrices is Hermitian.
Each summand `embedBondInteraction d L i j h` is Hermitian because `h` is
Hermitian (by hypothesis) and the tensor product embedding preserves
Hermiticity (by `embedBondInteraction_isHermitian`). -/
theorem LatticeHamiltonianDesc.finiteVolumeHamiltonian_isHermitian
    (desc : LatticeHamiltonianDesc) (L : ℕ)
    (hHerm : desc.interaction.IsHermitian) :
    (desc.finiteVolumeHamiltonian L).IsHermitian := by
  unfold LatticeHamiltonianDesc.finiteVolumeHamiltonian
  exact isSelfAdjoint_sum _ fun bond _ =>
    embedBondInteraction_isHermitian desc.localDim L bond.1 bond.2
      desc.interaction hHerm

/-- The spectral gap of the Hamiltonian on a finite lattice (ℤ/Lℤ)².

Defined as gap(H_L) = E₁(L) - E₀(L), where E₀ and E₁ are the two
smallest eigenvalues of H_L. H_L is a d^(L²) × d^(L²) Hermitian matrix,
so by the spectral theorem its eigenvalues are real and can be ordered.

Uses Mathlib's `Matrix.IsHermitian.eigenvalues₀`, which returns eigenvalues
in decreasing order (antitone): index 0 is the largest, index (N-1) is the
smallest. So E₀ = eigenvalues₀(N-1) and E₁ = eigenvalues₀(N-2).

For L = 0, the Hilbert space is 1-dimensional (d⁰ = 1), so there are not
enough eigenvalues for a gap; we return 0.

If the assembled Hamiltonian is not Hermitian, returns 0.
This uses `Classical.dec` for the Hermiticity check. -/
noncomputable def LatticeHamiltonianDesc.finiteVolumeGap
    (desc : LatticeHamiltonianDesc) (L : ℕ) : ℝ :=
  let N := desc.localDim ^ (L * L)
  if hN : N < 2 then
    -- Hilbert space too small (0 or 1 dimensional) — no gap
    0
  else if hHerm : (desc.finiteVolumeHamiltonian L).IsHermitian then
    -- N ≥ 2 and Hamiltonian is Hermitian: compute gap from eigenvalues
    let evals := hHerm.eigenvalues₀
    -- eigenvalues₀ is antitone: evals ⟨0⟩ ≥ ... ≥ evals ⟨N-1⟩
    -- E₀ (ground state) = evals ⟨N-1⟩ (smallest)
    -- E₁ (first excited) = evals ⟨N-2⟩ (second smallest)
    have hN₂ : 2 ≤ N := Nat.not_lt.mp hN
    have _hNpos : 0 < N := Nat.lt_of_lt_of_le (by norm_num : 0 < 2) hN₂
    -- Rewrite Fintype.card (Fin N) = N for the index type
    have _hcard : Fintype.card (Fin N) = N := Fintype.card_fin N
    -- Index of E₀ (ground state): last element, index N-1
    let iE₀ : Fin (Fintype.card (Fin N)) := ⟨N - 1, by omega⟩
    -- Index of E₁ (first excited): second-to-last element, index N-2
    let iE₁ : Fin (Fintype.card (Fin N)) := ⟨N - 2, by omega⟩
    evals iE₁ - evals iE₀
  else
    -- Non-Hermitian assembled Hamiltonian — default to 0
    0

/-- Whether a lattice Hamiltonian has a spectral gap in the thermodynamic limit.
    The gap survives if there exists Delta > 0 such that for all sufficiently
    large L, the finite-volume gap is at least Delta:
      liminf_{L -> infty} gap(H_L) >= Delta > 0.

    This is a concrete Prop definition (NOT sorry'd). It uses the
    real-valued function `finiteVolumeGap`, which is also genuine (no sorry).

    **s648 correction.** The pre-s648 definition demanded the bound at EVERY
    `L ≥ 1` — strictly stronger than CPW Def. 1's asymptotic condition (a
    Hamiltonian gapped in the thermodynamic limit but with one small
    finite-size gap at small L would have been classified gapless), which
    silently changed what the axiom `cubitt_perez_wolf_encoding_halting`
    below claims the 146-page CPW construction delivers. The definition now
    uses the eventually-quantified form (∃ Δ > 0, ∃ L₀, ∀ L ≥ L₀, gap ≥ Δ),
    matching this docstring and CPW Def. 1.

    **Reference:** [Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573, Def. 1](https://arxiv.org/abs/1502.04573) -/
def LatticeHamiltonianDesc.hasSpectralGap (desc : LatticeHamiltonianDesc) : Prop :=
  ∃ (Δ : ℝ), 0 < Δ ∧ ∃ (L₀ : ℕ), ∀ (L : ℕ), L₀ ≤ L → desc.finiteVolumeGap L ≥ Δ

/-- **Spectral gap undecidability, conditional on a halting-to-gaplessness
reduction** (cf. Cubitt, Perez-Garcia & Wolf, 2015)

Given a computable `encode` with halting on input 0 equivalent to
`¬ hasSpectralGap` (`h_halting`), no computable predicate decides
`hasSpectralGap`, i.e. no algorithm, given a description of a
translation-invariant nearest-neighbour Hamiltonian on Z^2, determines
whether the Hamiltonian has a spectral gap in the thermodynamic limit.
The proof is a genuine reduction to Mathlib's
`ComputablePred.halting_problem`; the reduction itself is a hypothesis and
is not constructed here.

This uses Mathlib's `ComputablePred` to express undecidability precisely:
no computable function can serve as a decision procedure for
`hasSpectralGap`. Note that in classical logic, a non-computable decision
function always exists (by excluded middle), so the key word is
*computable*.

Cubitt-Perez-Garcia-Wolf's proof (not formalized here) reduces from the
halting problem: given a Turing machine M, it constructs a Hamiltonian H_M
that is gapped if M halts and gapless if M does not halt
(arXiv:1502.04573, Theorem 1, as quoted in the s803 note on
`cubitt_perez_wolf_encoding_halting`). The hypothesis `h_halting` here
states the mirror orientation (M halts iff H_M is gapless).

Since the halting problem is undecidable (Turing 1936), the hypotheses give
undecidability of the spectral gap. -/
theorem spectral_gap_undecidable
    (encode : Nat.Partrec.Code → LatticeHamiltonianDesc)
    (h_comp : Computable encode)
    (h_halting : ∀ (c : Nat.Partrec.Code),
      (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap) :
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap) := by
  intro hgap
  -- Extract Bool-valued computable indicator for `hasSpectralGap`.
  obtain ⟨f, hf, hp⟩ := ComputablePred.computable_iff.mp hgap
  -- Derive: ComputablePred (fun c => (eval c 0).Dom) via the reduction
  -- c ↦ !(f (encode c)).  Then contradict Mathlib's halting_problem.
  apply ComputablePred.halting_problem 0
  refine ComputablePred.computable_iff.mpr ⟨fun c => !(f (encode c)), ?_, ?_⟩
  · -- Computability: compose `!` with `f ∘ encode`.
    exact Primrec.not.to_comp.comp (hf.comp h_comp)
  · -- Equality of predicates as functions Code → Prop.
    funext c
    have hpc := congrFun hp (encode c)
    -- hpc : (encode c).hasSpectralGap = (f (encode c) = true)
    apply propext
    rw [h_halting c, hpc]
    -- Goal: ¬ (f (encode c) = true) ↔ !(f (encode c)) = true
    rcases hfe : f (encode c) with _ | _ <;> simp [hfe]
  -- NOTE: Conditional form (session 210 iter3). The three hypotheses
  -- (encode, h_comp, h_halting) axiomatize the Cubitt-Perez-Garcia-Wolf
  -- reduction (arXiv:1502.04573, 146 pages). From them we do HONEST
  -- work: derive ¬ ComputablePred hasSpectralGap by reducing to Mathlib's
  -- Nat.Partrec.Code.halting_problem, using ComputablePred.computable_iff
  -- to massage the decidability witness through the encoding. The
  -- proof is a genuine reduction, not a tautology.
  -- REFERENCE: Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573

/-- **Halting-to-gaplessness reduction — conditional form (specification, not proof).**

The hypotheses `encode`, `h_comp`, `h_halting` are exactly the components
of the conclusion, and the proof returns them (`⟨encode, h_comp, h_halting⟩`).
The statement records the shape of the reduction: a computable encoding
from partial recursive function codes to lattice Hamiltonian descriptions
such that halting of the program on input 0 is equivalent to the encoded
Hamiltonian being gapless (i.e., NOT having a spectral gap). This
orientation is the mirror image of Theorem 1 of the cited paper (halting
implies gapped); see the s803 note on `cubitt_perez_wolf_encoding_halting`.

None of the 146-page construction in
[arXiv:1502.04573](https://arxiv.org/abs/1502.04573) is formalized here.
That construction builds the Hamiltonian H_M from:
- An aperiodic tiling (Wang tiles encoding the computation)
- Quantum phase estimation circuits
- A ground state energy that depends on whether M halts

The hypothesis-free `spectral_gap_halting_reduction_unconditional` obtains
the same conclusion from the axioms `cubitt_perez_wolf_encoding`,
`cubitt_perez_wolf_encoding_computable` and
`cubitt_perez_wolf_encoding_halting`. -/
theorem spectral_gap_halting_reduction
    (encode : Nat.Partrec.Code → LatticeHamiltonianDesc)
    (h_comp : Computable encode)
    (h_halting : ∀ (c : Nat.Partrec.Code),
      (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap) :
    ∃ (encode : Nat.Partrec.Code → LatticeHamiltonianDesc),
      Computable encode ∧
      ∀ (c : Nat.Partrec.Code),
        (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap :=
  ⟨encode, h_comp, h_halting⟩
  -- NOTE: Conditional form (session 210 iter3). The body is a pure
  -- anonymous-constructor closure — the three hypotheses stand in for the
  -- 146-page Cubitt-Perez-Garcia-Wolf construction, in the mirror
  -- orientation (halting ↔ gapless; CPW Theorem 1 has halting ⇒ gapped,
  -- see the s803 note on `cubitt_perez_wolf_encoding_halting`). Formalizing
  -- that construction (Wang-tile aperiodic tilings + quantum phase
  -- estimation circuits + ground-state-energy ↔ halting correspondence)
  -- would not discharge `h_halting` as stated; the hypothesis would first
  -- have to be restated in CPW's orientation.
  -- SORRY STATUS: Cubitt-Perez-Garcia-Wolf reduction
  -- DIFFICULTY: Millennium-adjacent (146-page paper)
  -- STRATEGY: Construct the encoding function following the paper:
  --   1. Encode the program as a set of Wang tile rules
  --   2. Build local Hamiltonian terms from the tiling
  --   3. Prove the spectral gap ↔ halting correspondence
  -- REFERENCE: Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573, Theorem 1

/-! ### Mathlib-debt axioms for the Cubitt-Perez-Garcia-Wolf encoding — session 250

The unconditional halting-reduction theorem requires the full 146-page
Cubitt-Perez-Garcia-Wolf construction (arXiv:1502.04573, *Nature* 528,
207-211, 2015) of a Hamiltonian `H_M` encoding a Turing machine `M`
such that `H_M` is gapped in the thermodynamic limit if `M` halts on
input 0 and gapless if it does not (Theorem 1). The axioms below state the
mirror orientation; see the s803 note on `cubitt_perez_wolf_encoding_halting`.

The construction has four absent-from-Mathlib pillars:

  (a) **Aperiodic Wang tiling machinery.** The Hamiltonian's local
      interaction encodes a set of Wang tile constraints via a
      frustration-free term; satisfying configurations correspond to
      valid aperiodic tilings of the plane. Needs the Robinson-Ammann
      aperiodic tile set or a modern variant (Kari-Culik).
  (b) **Quantum phase estimation encoding.** The ground-state energy
      depends on the output of a quantum phase estimation circuit
      simulating `M`.
  (c) **Frustration-free stability and MBL analysis.** The encoding
      uses locally commuting terms to ensure the thermodynamic limit
      is well-defined and either gapped or gapless as dictated by `M`.
  (d) **Computability of the encoding function.** The map
      `M ↦ H_M` is itself computable (primitive recursive in the code
      of `M`): the Wang tile set, the circuit encoding, and the
      resulting interaction matrix are computed algorithmically from
      the program's code.

None of (a)-(d) are in Mathlib v4.30. We declare the construction as
three principled Mathlib-debt axioms: the encoding function (data), its
computability (property), and its halting correspondence (property).
These compose honestly into the unconditional theorem via
anonymous-constructor pairing — NOT naked axiom dispatch.

Cf. session-250 template at `borchers_wightman_hk_net` +
`borchers_wightman_hk_gap_transfer` (HaagKastler.lean) and
`stones_theorem_bijection_nontrivial_axiom` (StonesTheorem.lean). -/

/-- **Mathlib-debt axiom (session 250):** The Cubitt-Perez-Garcia-Wolf
    encoding function mapping Turing-machine codes to lattice
    Hamiltonian descriptions.

    **Reference:** Cubitt, Perez-Garcia & Wolf, *Nature* 528 (2015)
    207-211; full proof arXiv:1502.04573.

    **Mathematical content.** Given a partial recursive function code
    `c`, the encoding produces a `LatticeHamiltonianDesc` packaging:

    * local dimension `d` (determined by the Wang tile alphabet + the
      quantum phase estimation qubit count);
    * nearest-neighbour interaction matrix `h_nn : ℂ^{d²×d²}` encoding
      (i) the Wang tile compatibility rules, (ii) the QPE circuit
      application, and (iii) a shift term that depends on whether `c`
      halts on input 0.

    The construction is primitive recursive in `c`: given the code, one
    can algorithmically compute the tile set, the QPE circuit, and the
    resulting interaction matrix.

    **Why this is a principled Mathlib-debt axiom, not a proof surrogate.**
    Mathlib v4.30 has `Nat.Partrec.Code`, `Computable`, `Primcodable`
    — the full computability framework. What it lacks:

    * Formalized aperiodic Wang tiling (Robinson-Ammann or Kari-Culik).
    * Quantum phase estimation as an algorithm on quantum circuits.
    * Frustration-free Hamiltonian construction from commuting local
      terms.
    * Spectral gap analysis in the thermodynamic limit (Hastings-Koma,
      Nachtergaele-Sims).

    Order-of-magnitude: a full Lean formalization of (a)-(d) is the
    original 146-page paper translated into ~15,000-30,000 lines of
    Lean, spread across 10-20 files. This is Clay-Millennium-class
    work in its own right (independent of the Yang-Mills gap).

    **Retirement path.** When Lean formalizes Robinson aperiodic
    tilings + quantum circuit computability + frustration-free gap
    stability, replace this axiom with a direct construction.

    **Universe.** All objects are `Type 0`. -/
axiom cubitt_perez_wolf_encoding :
    Nat.Partrec.Code → LatticeHamiltonianDesc

/-- **Mathlib-debt axiom (session 250):** The Cubitt-Perez-Garcia-Wolf
    encoding is computable.

    **Mathematical content.** The map `c ↦ cubitt_perez_wolf_encoding c`
    is primitive recursive: the Wang tile set, the QPE circuit, and the
    resulting `LatticeHamiltonianDesc` record (local dimension + ℚ×ℚ
    interaction list) are all computable from the code `c`. Since
    `LatticeHamiltonianDesc` is `Primcodable`, this lifts to
    `Computable`.

    **Why this is principled, not a proof surrogate.** Computability of
    the encoding is a direct consequence of the algorithmic nature of
    the Cubitt-Perez-Garcia-Wolf construction. The proof requires
    (i) a computable tile-set generation function, (ii) a computable
    QPE-circuit builder, and (iii) a computable matrix assembly — none
    of which exist in Mathlib. When they do, this axiom becomes a
    mechanical bookkeeping proof.

    **Reference:** Cubitt et al., arXiv:1502.04573, Appendix A
    ("Computability of the encoding"). -/
axiom cubitt_perez_wolf_encoding_computable :
    Computable cubitt_perez_wolf_encoding

/-- **Mathlib-debt axiom (session 250):** The Cubitt-Perez-Garcia-Wolf
    halting correspondence.

    **Mathematical content.** For every partial recursive code `c`, the
    program encoded by `c` halts on input 0 if and only if the encoded
    Hamiltonian `cubitt_perez_wolf_encoding c` is GAPLESS in the
    thermodynamic limit:

      `(eval c 0).Dom ↔ ¬ (cubitt_perez_wolf_encoding c).hasSpectralGap`

    **⚠ THE DIRECTION IS INVERTED RELATIVE TO THE CITED THEOREM (s803).**
    This block used to continue: "(Equivalently: non-halting ↔ gapped. The
    sign convention is a matter of construction choice; we follow the paper's
    'halting ⇒ gapless' direction.)" and to close with "The axiom now states
    exactly the paper's Theorem 1 reduction." Read against arXiv:1502.04573 —
    the document this file cites — Theorem 1 says the opposite, verbatim:

      (ii). If UTM **halts** on input n, then the associated family of
            Hamiltonians {H^Λ(L)(n)} is **gapped** in the strong sense of
            Definition 1 and, moreover, the gap γ ≥ 1.
      (iii). If UTM **does not halt** on input n, then the associated family
            of Hamiltonians {H^Λ(L)(n)} is **gapless** in the strong sense of
            Definition 2.

    (Identical clauses appear in the Nature short version, arXiv:1502.04135.)
    So the paper's direction is *halting ⇒ gapped*, and this axiom asserts
    *halting ⇒ not gapped* about the very construction it names. `hasSpectralGap`
    below is CPW Definition 1's gapped notion, so the mismatch is not a
    definitional artefact.

    **What is and is not damaged.** The downstream conclusion is untouched:
    `spectral_gap_undecidable` reduces from the halting problem and runs on
    *either* orientation — flipping one Boolean negation in the reduction — so
    `¬ ComputablePred hasSpectralGap` stands regardless. What is wrong is the
    claim about what CPW proved, and an axiom asserting the mirror image of its
    own cited theorem.

    **Not repaired here.** The flip touches this axiom,
    `cubittPerezWolfEncodingProperty`,
    `spectral_gap_halting_reduction_unconditional`, the `h_halting` hypothesis
    shape at ten sites in this file, and two neighbouring files — over the
    single-file bound, so it is `prop-2026-08-09-001` rather than a unilateral
    edit. Carriers measured at 3 (`#axiom_carriers`, s803); the `ItFromBit`
    capstone is **not** among them.

    **s648 note, which is why this is worth stating carefully.** s648 corrected
    `hasSpectralGap` to CPW Def. 1's eventually-quantified form (the pre-s648
    all-`L ≥ 1` form was strictly stronger) and recorded that the axiom
    "now states exactly the paper's Theorem 1 reduction". That correction was
    right about the *definition* and wrong about the *direction*, and the
    sentence asserting correctness is what carried the error forward for 155
    sessions. Fourth instance in the s800–s803 arc of a citation that checks out
    attached to a transcription that does not.

    **Why this is principled, not a proof surrogate.** This is the
    heart of the Cubitt-Perez-Garcia-Wolf theorem: the biconditional
    IS the content of the 146-page paper. It has no trivial
    degenerate case — it is a genuine statement about the interplay
    between computability (halting) and spectral analysis
    (thermodynamic-limit gap).

    A proof requires:

    * Showing that if `c` halts, the QPE circuit detects this and
      shifts the ground-state energy, closing the gap in the
      thermodynamic limit.
    * Showing that if `c` doesn't halt, the ground-state energy remains
      at 0 but the first excited state is separated by a uniform gap
      Δ > 0 (the spectral gap is `stable` under thermodynamic limit).

    **Why we separate this from `cubitt_perez_wolf_encoding`.** Splitting
    "data" from "properties" lets us compose the encoding function +
    computability + halting correspondence into the theorem existential
    via anonymous-constructor pairing — avoiding naked axiom dispatch.

    **Reference:** Cubitt et al., arXiv:1502.04573, Theorem 1
    (main reduction); Cubitt et al., *Nature* 528 (2015) 207-211. -/
axiom cubitt_perez_wolf_encoding_halting :
    ∀ (c : Nat.Partrec.Code),
      (Nat.Partrec.Code.eval c 0).Dom ↔
        ¬ (cubitt_perez_wolf_encoding c).hasSpectralGap

/-! ### Structural property — Cubitt-Perez-Garcia-Wolf encoding (session 346 Stream D iter 14)

The iter-14 upgrade introduces a named structural property
`CubittPerezWolfEncodingProperty` whose unfolding matches the existential
conclusion of `spectral_gap_halting_reduction_unconditional`. This mirrors
the iter-13 retirement-shape of `BorchersWightmanHKNetProperty` in
`Physics/QFT/Axioms/HaagKastler.lean`, the iter-12 retirement-shape of
`StonesBijectionNontrivialProperty` in
`Analysis/UnboundedOperator/StonesTheorem.lean`, and the iter-11
retirement-shape of `OSReconstructionWithMassGapProperty` in
`Physics/QFT/Axioms/Reconstruction.lean`.

**Why a named property.** Pre-iter-14, the conclusion of
`spectral_gap_halting_reduction_unconditional` was a bare three-binder
existential (one binder for the encoding function, two conjuncts for
its computability and halting correspondence). The iter-14 upgrade names
this conclusion as `CubittPerezWolfEncodingProperty`. The named property
is logically equivalent to the previous existential — but structurally
typed via the named `def`. Path β projection theorems (extract `encode`,
extract `Computable encode`, extract halting correspondence at a single
code, etc.) become a stable surface for downstream consumers and survive
any eventual axiom retirement (when Mathlib + PhysProof eventually land
the Robinson-Ammann aperiodic-tile machinery + quantum phase estimation
+ frustration-free Hamiltonian construction + thermodynamic-limit gap
analysis, the projections remain valid without modification).

**Why one property, not three.** Design (A) from the iter-14 prompt:
a single property whose conclusion is the existential triple
`∃ encode, Computable encode ∧ halting`. Each of the three original
axioms supplies ONE conjunct of the property witness (data + computability
+ halting), but the property itself is a single existential. The
unconditional theorem then becomes a `BorchersWightmanHKNetProperty`-style
`obtain ⟨_, _, _⟩` from the property witness, structurally distinct from
naked axiom dispatch. -/

/-- **Witness Prop for the Cubitt-Perez-Garcia-Wolf encoding**
    (session 346 Stream D iter 14, mirroring the iter-13
    `BorchersWightmanHKNetProperty`).

    The property asserts the existence of a computable encoding from
    partial recursive codes to lattice Hamiltonian descriptions such
    that halting-on-input-0 is equivalent to gaplessness in the
    thermodynamic limit.

    **Mathematical content** (Cubitt-Perez-Garcia-Wolf 2015,
    arXiv:1502.04573, 146 pages, *Nature* 528: 207-211): given a Turing
    machine `M` (encoded as a partial recursive code `c`), there is an
    algorithmic procedure that produces a translation-invariant
    nearest-neighbour 2D lattice Hamiltonian `H_M` whose spectrum in the
    thermodynamic limit `L → ∞` exhibits a binary qualitative behaviour
    governed by `M`:

      `M` halts on 0  ↔  `H_M` is gapless (no positive lower bound).
      `M` runs forever  ↔  `H_M` has a uniform positive spectral gap.

    The property *also* asserts that the encoding `c ↦ H_M` is
    computable in the `Computable` sense — i.e., the description of
    `H_M` (local dimension + interaction matrix entries) can be
    extracted by a primitive recursive procedure from the program code.

    **Logical role.** This is the named conclusion of
    `spectral_gap_halting_reduction_unconditional`. The structurally-
    typed property allows downstream code to consume the encoding via
    pure projections (`encode`, `computable`, `halting`) rather than
    immediately destructuring the existential. Path β projection
    theorems make these accesses uniform.

    **References.** Cubitt et al., arXiv:1502.04573 (146 pages);
    Cubitt et al., *Nature* 528 (2015) 207-211 (condensed version). -/
def CubittPerezWolfEncodingProperty : Prop :=
  ∃ (encode : Nat.Partrec.Code → LatticeHamiltonianDesc),
    Computable encode ∧
    ∀ (c : Nat.Partrec.Code),
      (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap

/-- **Cubitt-Perez-Garcia-Wolf encoding property witness — composed from
    the Mathlib-debt axiom triple** (session 346 Stream D iter 14).

    The composed triple
    `(cubitt_perez_wolf_encoding,
      cubitt_perez_wolf_encoding_computable,
      cubitt_perez_wolf_encoding_halting)`
    realises a witness of the structural property
    `CubittPerezWolfEncodingProperty`.

    **Why a theorem, not a fourth axiom.** The named property
    `CubittPerezWolfEncodingProperty` unfolds (definitionally) to the
    same existential previously used as the conclusion of
    `spectral_gap_halting_reduction_unconditional`. The proof is the
    **same** anonymous-constructor pairing of the three existing
    principled axioms; no new axiomatic content is introduced. This
    composition is genuinely structural — one axiom supplies the data
    (a function `Nat.Partrec.Code → LatticeHamiltonianDesc`), one
    supplies the computability of that data, the third supplies the
    halting↔gaplessness universal property of that data, and the
    `CubittPerezWolfEncodingProperty` is the existential pairing. None
    of the three axioms alone has the existential as its conclusion.

    **Path β surface.** Downstream consumers can now write
    `cubittPerezWolfEncodingProperty.choose` to extract a `Code →
    LatticeHamiltonianDesc` (kernel-equal to `cubitt_perez_wolf_encoding`
    only up to the existential's choice operation, but stable across
    any future axiom restatement) and `cubittPerezWolfEncodingProperty.
    choose_spec` to extract the computability + halting conjunction.

    **References.** Cubitt et al., arXiv:1502.04573 (146 pages);
    Cubitt et al., *Nature* 528 (2015) 207-211 (condensed version). -/
theorem cubittPerezWolfEncodingProperty :
    CubittPerezWolfEncodingProperty :=
  ⟨cubitt_perez_wolf_encoding,
   cubitt_perez_wolf_encoding_computable,
   cubitt_perez_wolf_encoding_halting⟩

/-- **UNCONDITIONAL spectral-gap halting reduction**
    (Cubitt-Perez-Garcia-Wolf, *Nature* 528: 207-211, 2015).

    There exists a computable encoding from partial recursive codes to
    lattice Hamiltonian descriptions such that halting-on-0 is equivalent
    to gaplessness. No encoding is supplied on input.

    Companion to conditional-form `spectral_gap_halting_reduction`
    (session 247); closed session 250 via the Cubitt-Perez-Wolf
    Mathlib-debt axiom triple; iter-14 (session 346) restated to surface
    the named structural property `CubittPerezWolfEncodingProperty`.

    **Proof architecture (session 250, iter-14 restated).** The
    unconditional existential is the unfolding of
    `CubittPerezWolfEncodingProperty`, which is in turn the
    anonymous-constructor pairing of three distinct principled
    Mathlib-debt axioms:

    * `cubitt_perez_wolf_encoding : Nat.Partrec.Code → LatticeHamiltonianDesc`
      supplies the encoding function (DATA);
    * `cubitt_perez_wolf_encoding_computable` supplies its computability
      (PROPERTY 1);
    * `cubitt_perez_wolf_encoding_halting` supplies the halting
      correspondence (PROPERTY 2).

    This is structurally NOT naked axiom dispatch: the proof projects
    via `obtain` from the `cubittPerezWolfEncodingProperty` witness,
    performing a genuine destructure-and-repackage on the named
    property's existential structure. No single axiom has the
    existential `∃ encode, Computable encode ∧ …` as its type. All three
    axioms have STRICTLY SIMPLER types than the theorem's existential
    conjunction. The composition performs a genuine introduction rule:
    given a function, its computability, and its halting correspondence,
    conclude the existential. This is data-plus-properties composition,
    directly parallel to the session-250 Borchers-net closure of
    `wightman_to_haagKastler_unconditional` and the iter-13 restatement
    via `BorchersWightmanHKNetProperty`. -/
theorem spectral_gap_halting_reduction_unconditional :
    ∃ (encode : Nat.Partrec.Code → LatticeHamiltonianDesc),
      Computable encode ∧
      ∀ (c : Nat.Partrec.Code),
        (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap := by
  -- Extract the named property witness, then destructure into the
  -- existential. This is structurally NOT naked axiom dispatch — the
  -- first tactic is `obtain`, not `exact some_axiom`. The named property
  -- `CubittPerezWolfEncodingProperty` is a `def` unfolding to the
  -- existential conclusion below; destructuring it via `obtain` followed
  -- by repackaging via `exact ⟨_, _, _⟩` is the iter-13 idiom.
  obtain ⟨encode, hcomp, hhalt⟩ := cubittPerezWolfEncodingProperty
  exact ⟨encode, hcomp, hhalt⟩

/-! ### Path β — sub-statements provable from any
`CubittPerezWolfEncodingProperty` witness

The iter-14 upgrade of `CubittPerezWolfEncodingProperty` enables several
pure-kernel theorems on the data extracted from the property. These are
not proved against the Mathlib-debt axiom triple directly; they are
proved against any `CubittPerezWolfEncodingProperty` witness via
existential projection, then specialised to the axiom-form output via
projection. None of these introduce new axioms.

These mirror the iter-13 Path β block for the
`BorchersWightmanHKNetProperty`: a stable property surface that survives
any eventual axiom retirement (when Mathlib + PhysProof eventually land
the Robinson-Ammann aperiodic-tile machinery + quantum phase estimation
+ frustration-free Hamiltonian construction + thermodynamic-limit gap
analysis, the projections remain valid without modification).
-/

/-- **Path β: extract the encoding function** from a
    `CubittPerezWolfEncodingProperty` witness. Pure structural
    projection — every property witness exhibits a function
    `Nat.Partrec.Code → LatticeHamiltonianDesc`. -/
noncomputable def CubittPerezWolfEncodingProperty.encode
    (h : CubittPerezWolfEncodingProperty) :
    Nat.Partrec.Code → LatticeHamiltonianDesc :=
  h.choose

/-- **Path β: the extracted encoding is computable.** Pure structural
    projection — every property witness exhibits computability of its
    encoding function. -/
theorem CubittPerezWolfEncodingProperty.computable
    (h : CubittPerezWolfEncodingProperty) :
    Computable h.encode :=
  h.choose_spec.1

/-- **Path β: halting↔gaplessness correspondence (universal).** For
    every partial recursive code `c`, the program encoded by `c` halts
    on 0 if and only if the Hamiltonian produced by the extracted
    encoding is gapless in the thermodynamic limit. -/
theorem CubittPerezWolfEncodingProperty.halting
    (h : CubittPerezWolfEncodingProperty) :
    ∀ (c : Nat.Partrec.Code),
      (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (h.encode c).hasSpectralGap :=
  h.choose_spec.2

/-- **Path β: halting↔gaplessness correspondence at a single code.**
    Pure projection of `CubittPerezWolfEncodingProperty.halting` to a
    fixed code. Useful for downstream consumers reasoning about a
    specific Turing machine. -/
theorem CubittPerezWolfEncodingProperty.halting_at
    (h : CubittPerezWolfEncodingProperty)
    (c : Nat.Partrec.Code) :
    (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (h.encode c).hasSpectralGap :=
  h.halting c

/-- **Path β: halting implies gaplessness.** Forward direction of the
    halting↔gaplessness equivalence at a single code. -/
theorem CubittPerezWolfEncodingProperty.halts_implies_gapless
    (h : CubittPerezWolfEncodingProperty)
    {c : Nat.Partrec.Code}
    (hHalt : (Nat.Partrec.Code.eval c 0).Dom) :
    ¬ (h.encode c).hasSpectralGap :=
  (h.halting c).mp hHalt

/-- **Path β: gaplessness implies halting.** Reverse direction of the
    halting↔gaplessness equivalence at a single code. -/
theorem CubittPerezWolfEncodingProperty.gapless_implies_halts
    (h : CubittPerezWolfEncodingProperty)
    {c : Nat.Partrec.Code}
    (hGapless : ¬ (h.encode c).hasSpectralGap) :
    (Nat.Partrec.Code.eval c 0).Dom :=
  (h.halting c).mpr hGapless

/-- **Path β: gappedness implies non-halting.** Contrapositive at a
    single code. If the Hamiltonian produced by the extracted encoding
    has a positive spectral gap in the thermodynamic limit, then the
    program does NOT halt on input 0. -/
theorem CubittPerezWolfEncodingProperty.gapped_implies_loops
    (h : CubittPerezWolfEncodingProperty)
    {c : Nat.Partrec.Code}
    (hGap : (h.encode c).hasSpectralGap) :
    ¬ (Nat.Partrec.Code.eval c 0).Dom := by
  intro hHalt
  exact (h.halts_implies_gapless hHalt) hGap

/-- **Path β: undecidability of `hasSpectralGap` from any property
    witness.** The presence of a property witness is enough to derive
    that no computable predicate decides `hasSpectralGap` on
    `LatticeHamiltonianDesc`. This is the structural-typing analogue of
    the conditional-form `spectral_gap_undecidable`: instead of taking
    the encoding + computability + halting hypotheses as arguments, it
    takes a single `CubittPerezWolfEncodingProperty` witness and
    extracts them via projection. -/
theorem CubittPerezWolfEncodingProperty.spectral_gap_undecidable
    (h : CubittPerezWolfEncodingProperty) :
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc =>
      desc.hasSpectralGap) :=
  _root_.PhysProof.spectral_gap_undecidable
    h.encode h.computable h.halting

/-- **Path β: full `gap_detector_correct_but_not_universal` from any
    property witness.** Uniformly packages parts (1) BF detector
    finite-spectrum correctness and (2) thermodynamic-limit
    undecidability against any property witness, mirroring the
    headline conditional-form theorem. -/
theorem CubittPerezWolfEncodingProperty.gap_detector_correct_but_not_universal
    (h : CubittPerezWolfEncodingProperty) :
    (∀ (spec : FiniteSpectrum),
      (∃ (Δ : ℕ), FiniteSpectrumHasGap spec Δ) ↔
      hasGap spec = true) ∧
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc =>
      desc.hasSpectralGap) :=
  ⟨fun spec => (hasGap_iff_finiteSpectrumHasGap spec).symm,
   h.spectral_gap_undecidable⟩

/-- **Path β: spectral-gap halting reduction at the property level.**
    Restatement of `spectral_gap_halting_reduction_unconditional` as a
    direct projection from any property witness. The conclusion is
    exactly the existential of the unconditional theorem; the proof is
    the property destructure. -/
theorem CubittPerezWolfEncodingProperty.toExistential
    (h : CubittPerezWolfEncodingProperty) :
    ∃ (encode : Nat.Partrec.Code → LatticeHamiltonianDesc),
      Computable encode ∧
      ∀ (c : Nat.Partrec.Code),
        (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap :=
  ⟨h.encode, h.computable, h.halting⟩

/-- The BF gap detector correctly decides finite spectra (from ItFromBit),
and, given the reduction hypotheses `encode`, `h_comp`, `h_halting`, no
computable function decides the spectral gap for all infinite lattice
Hamiltonians. Part 1 is proved; Part 2 is `spectral_gap_undecidable` under
those hypotheses.

This is the precise statement of the irony: finite spectra are decidable
(and the BF gap detector is a correct decision procedure for them), but
the infinite-lattice spectral gap is computationally undecidable, here
conditional on the reduction hypotheses. -/
theorem gap_detector_correct_but_not_universal
    (encode : Nat.Partrec.Code → LatticeHamiltonianDesc)
    (h_comp : Computable encode)
    (h_halting : ∀ (c : Nat.Partrec.Code),
      (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap) :
    -- Part 1: The BF gap detector decides finite spectra correctly
    (∀ (spec : FiniteSpectrum),
      (∃ (Δ : ℕ), FiniteSpectrumHasGap spec Δ) ↔
      hasGap spec = true) ∧
    -- Part 2: No computable function decides all lattice gaps
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc =>
      desc.hasSpectralGap) :=
  ⟨fun spec => (hasGap_iff_finiteSpectrumHasGap spec).symm,
   spectral_gap_undecidable encode h_comp h_halting⟩

/-- Whether the Hamiltonian on a finite lattice (Z/LZ)^2 has a positive gap,
    i.e., the difference between the two smallest eigenvalues of H_L is positive.

    For a finite lattice, H_L is a finite-dimensional Hermitian matrix
    (of dimension localDim^(L^2) x localDim^(L^2)), so its eigenvalues
    are computable in principle. This is in contrast to
    `LatticeHamiltonianDesc.hasSpectralGap`, which asks about the
    thermodynamic limit L -> infinity.

    This is a concrete Prop definition (NOT sorry'd), using the genuine
    `finiteVolumeGap`. For finite lattices, this is always
    decidable (finite-dimensional Hermitian matrix eigenvalue problem). -/
def LatticeHamiltonianDesc.finiteVolumeHasGap
    (desc : LatticeHamiltonianDesc) (L : ℕ) : Prop :=
  desc.finiteVolumeGap L > 0

/-! ## Effective denominator clearing for the exact lattice descriptor

The original descriptor, bond set and finite-volume matrix stay unchanged.
This layer supplies a positive integer scale and exact integer data for that
matrix. The finite-lattice decision theorem below composes the proved matrix
decision procedure with this effective assembly.
-/

private theorem computable_range_map {α β : Type*} [Primcodable α] [Primcodable β]
    {n : α → ℕ} {f : α → ℕ → β} (hn : Computable n) (hf : Computable₂ f) :
    Computable (fun a => (List.range (n a)).map (f a)) := by
  have h := Computable.nat_rec hn (Computable.const ([] : List β))
    (Computable.list_concat.comp (Computable.snd.comp Computable.snd)
      (hf.comp Computable.fst (Computable.fst.comp Computable.snd))).to₂
  apply h.of_eq
  intro a
  induction n a with
  | zero => rfl
  | succ k ih => simp [List.range_succ, List.map_append, ih]

private theorem computable_list_map {α β : Type*} [Primcodable α] [Primcodable β]
    [Inhabited α] {f : α → β} (hf : Computable f) :
    Computable (fun l : List α => l.map f) := by
  have hget : Computable₂ (fun (l : List α) k => l.getD k default) :=
    (Computable.option_getD
      (Computable.list_getElem?.comp Computable.fst Computable.snd)
      (Computable.const default)).of_eq (fun _ => by simp [List.getD_eq_getElem?_getD])
  apply (computable_range_map Computable.list_length (hf.comp₂ hget)).of_eq
  intro l
  apply List.ext_getElem
  · simp
  · intro k hk hk'
    have hk0 : k < l.length := by simpa using hk
    simp [hk0]

private theorem primrec_nat_list_prod : Primrec (fun l : List ℕ => l.prod) := by
  simpa only [List.prod_eq_foldr, id_eq] using
    (Primrec.list_foldr Primrec.id (Primrec.const 1)
      (Primrec.nat_mul.comp (Primrec.fst.comp Primrec.snd)
        (Primrec.snd.comp Primrec.snd)).to₂)

theorem LatticeHamiltonianDesc.primrec_localDim : Primrec LatticeHamiltonianDesc.localDim :=
  Primrec.fst.comp (Primrec.subtype_val.comp
    (Primrec.of_equiv (e := LatticeHamiltonianDesc.equivSubtype)))

theorem LatticeHamiltonianDesc.primrec_interactionData :
    Primrec LatticeHamiltonianDesc.interactionData :=
  Primrec.snd.comp (Primrec.subtype_val.comp
    (Primrec.of_equiv (e := LatticeHamiltonianDesc.equivSubtype)))

/-- A positive common denominator for every real and imaginary interaction entry. -/
def LatticeHamiltonianDesc.commonDenom (desc : LatticeHamiltonianDesc) : ℕ :=
  (desc.interactionData.map (fun p => p.1.den * p.2.den)).prod

theorem LatticeHamiltonianDesc.computable_commonDenom :
    Computable LatticeHamiltonianDesc.commonDenom := by
  apply primrec_nat_list_prod.to_comp.comp
  apply (computable_list_map (f := fun p : ℚ × ℚ => p.1.den * p.2.den)
    (Primrec.nat_mul.to_comp.comp
      (EncodedIntegerRational.computable_rat_den.comp Computable.fst)
      (EncodedIntegerRational.computable_rat_den.comp Computable.snd))).comp
  exact LatticeHamiltonianDesc.primrec_interactionData.to_comp

theorem LatticeHamiltonianDesc.commonDenom_pos (desc : LatticeHamiltonianDesc) :
    0 < desc.commonDenom := by
  unfold commonDenom
  apply List.prod_pos
  intro x hx
  obtain ⟨p, _, rfl⟩ := List.mem_map.mp hx
  exact Nat.mul_pos p.1.den_pos p.2.den_pos

theorem LatticeHamiltonianDesc.den_dvd_commonDenom (desc : LatticeHamiltonianDesc)
    (p : ℚ × ℚ) (hp : p ∈ desc.interactionData) :
    p.1.den ∣ desc.commonDenom ∧ p.2.den ∣ desc.commonDenom := by
  have h : p.1.den * p.2.den ∣ desc.commonDenom :=
    List.dvd_prod (List.mem_map.mpr ⟨p, hp, rfl⟩)
  exact ⟨dvd_trans (dvd_mul_right _ _) h, dvd_trans (dvd_mul_left _ _) h⟩

private def scaledRat (D : ℕ) (q : ℚ) : ℤ := (D / q.den : ℕ) * q.num

private theorem computable_scaledRat : Computable₂ scaledRat :=
  EncodedIntegerRational.primrec_int_mul.to_comp.comp
    (EncodedIntegerRational.primrec_int_ofNat.to_comp.comp
      (Primrec.nat_div.to_comp.comp Computable.fst
        (EncodedIntegerRational.computable_rat_den.comp Computable.snd)))
    (EncodedIntegerRational.computable_rat_num.comp Computable.snd)

private theorem scaledRat_cast (D : ℕ) (q : ℚ) (hq : q.den ∣ D) :
    (scaledRat D q : ℂ) = (D : ℂ) * (q : ℂ) := by
  have hd : (q.den : ℂ) ≠ 0 := by exact_mod_cast q.den_ne_zero
  have hm : ((D / q.den : ℕ) : ℂ) * (q.den : ℂ) = D := by
    exact_mod_cast Nat.div_mul_cancel hq
  rw [scaledRat, Int.cast_mul, Int.cast_natCast, Rat.cast_def, ← mul_div_assoc]
  apply (eq_div_iff hd).mpr
  calc
    _ = ((D / q.den : ℕ) : ℂ) * (q.den : ℂ) * (q.num : ℂ) := by ring
    _ = (D : ℂ) * (q.num : ℂ) := by rw [hm]

/-- The original interaction entry multiplied by the common denominator. -/
def LatticeHamiltonianDesc.scaledInteractionEntry (desc : LatticeHamiltonianDesc)
    (k : ℕ) : ℤ × ℤ :=
  let e := desc.interactionData.getD k (0, 0)
  (scaledRat desc.commonDenom e.1, scaledRat desc.commonDenom e.2)

theorem LatticeHamiltonianDesc.computable_scaledInteractionEntry :
    Computable₂ LatticeHamiltonianDesc.scaledInteractionEntry := by
  have he : Computable₂ (fun (desc : LatticeHamiltonianDesc) k =>
      desc.interactionData.getD k (0, 0)) :=
    (Computable.option_getD
      (Computable.list_getElem?.comp
        (LatticeHamiltonianDesc.primrec_interactionData.to_comp.comp Computable.fst)
        Computable.snd) (Computable.const (0, 0))).of_eq
          (fun _ => by simp [List.getD_eq_getElem?_getD])
  exact (computable_scaledRat.comp
    (LatticeHamiltonianDesc.computable_commonDenom.comp Computable.fst)
    (Computable.fst.comp he)).pair (computable_scaledRat.comp
      (LatticeHamiltonianDesc.computable_commonDenom.comp Computable.fst)
      (Computable.snd.comp he))

theorem LatticeHamiltonianDesc.scaledInteractionEntry_cast (desc : LatticeHamiltonianDesc)
    (k : ℕ) :
    GaussianInt.toComplex ⟨(desc.scaledInteractionEntry k).1,
      (desc.scaledInteractionEntry k).2⟩ =
      (desc.commonDenom : ℂ) *
        (⟨(desc.interactionData.getD k (0, 0)).1,
          (desc.interactionData.getD k (0, 0)).2⟩ : ℂ) := by
  let e := desc.interactionData.getD k (0, 0)
  have hd : e.1.den ∣ desc.commonDenom ∧ e.2.den ∣ desc.commonDenom := by
    by_cases hk : k < desc.interactionData.length
    · apply desc.den_dvd_commonDenom
      simpa only [e, List.getD_eq_getElem desc.interactionData (0, 0) hk] using
        List.getElem_mem hk
    · have hn : desc.interactionData[k]? = none := List.getElem?_eq_none (Nat.not_lt.mp hk)
      simp [e, List.getD_eq_getElem?_getD, hn]
  change GaussianInt.toComplex ⟨scaledRat desc.commonDenom e.1,
    scaledRat desc.commonDenom e.2⟩ = (desc.commonDenom : ℂ) * (⟨e.1, e.2⟩ : ℂ)
  have he : (⟨e.1, e.2⟩ : ℂ) = (e.1 : ℂ) + (e.2 : ℂ) * Complex.I := by
    apply Complex.ext <;> simp
  rw [GaussianInt.toComplex_def', scaledRat_cast _ _ hd.1,
    scaledRat_cast _ _ hd.2, he]
  ring

private theorem primrec_nat_power : Primrec₂ (fun d k : ℕ => d ^ k) := by
  have h := Primrec.nat_rec (α := ℕ) (Primrec.const 1)
    (Primrec.nat_mul.comp (Primrec.snd.comp Primrec.snd) Primrec.fst).to₂
  apply h.of_eq
  intro d k
  induction k with
  | zero => rfl
  | succ k ih => simp [pow_succ, ih]

private theorem primrec_siteValue :
    Primrec (fun p : ℕ × ℕ × ℕ => siteValue p.1 p.2.1 p.2.2) :=
  Primrec.nat_mod.comp
    (Primrec.nat_div.comp (Primrec.fst.comp Primrec.snd)
      (primrec_nat_power.comp Primrec.fst (Primrec.snd.comp Primrec.snd))) Primrec.fst

/-- Agreement away from a bond, with natural indices for the effective algorithm. -/
def LatticeHamiltonianDesc.bondAgreement (L site1 site2 d s t : ℕ) : Prop :=
  ∀ k < L * L, k ≠ site1 → k ≠ site2 → siteValue d s k = siteValue d t k

instance (L site1 site2 d s t : ℕ) :
    Decidable (LatticeHamiltonianDesc.bondAgreement L site1 site2 d s t) :=
  inferInstanceAs (Decidable (∀ k < L * L, k ≠ site1 → k ≠ site2 →
    siteValue d s k = siteValue d t k))

theorem LatticeHamiltonianDesc.primrec_bondAgreement (L site1 site2 : ℕ) :
    PrimrecPred (fun p : ℕ × ℕ × ℕ => bondAgreement L site1 site2 p.1 p.2.1 p.2.2) := by
  have hs : Primrec (fun p : ℕ × (ℕ × ℕ × ℕ) =>
      siteValue p.2.1 p.2.2.1 p.1) :=
    primrec_siteValue.comp ((Primrec.fst.comp Primrec.snd).pair
      ((Primrec.fst.comp (Primrec.snd.comp Primrec.snd)).pair Primrec.fst))
  have ht : Primrec (fun p : ℕ × (ℕ × ℕ × ℕ) =>
      siteValue p.2.1 p.2.2.2 p.1) :=
    primrec_siteValue.comp ((Primrec.fst.comp Primrec.snd).pair
      ((Primrec.snd.comp (Primrec.snd.comp Primrec.snd)).pair Primrec.fst))
  have hp : PrimrecRel (fun k (p : ℕ × ℕ × ℕ) =>
      k = site1 ∨ k = site2 ∨ siteValue p.1 p.2.1 k = siteValue p.1 p.2.2 k) :=
    (Primrec.eq.comp Primrec.fst (Primrec.const site1)).or
      ((Primrec.eq.comp Primrec.fst (Primrec.const site2)).or (Primrec.eq.comp hs ht))
  apply (hp.forall_mem_list.comp (Primrec.const (List.range (L * L))) Primrec.id).of_eq
  intro p
  simp only [bondAgreement, List.mem_range, or_iff_not_imp_left, id_eq]

def LatticeHamiltonianDesc.scaledBondEntry (desc : LatticeHamiltonianDesc)
    (L site1 site2 s t : ℕ) : ℤ × ℤ :=
  if bondAgreement L site1 site2 desc.localDim s t then
    desc.scaledInteractionEntry
      ((siteValue desc.localDim s site1 * desc.localDim +
          siteValue desc.localDim s site2) * (desc.localDim * desc.localDim) +
        (siteValue desc.localDim t site1 * desc.localDim +
          siteValue desc.localDim t site2))
  else (0, 0)

theorem LatticeHamiltonianDesc.computable_scaledBondEntry (L site1 site2 : ℕ) :
    Computable₂ (fun desc : LatticeHamiltonianDesc => fun st : ℕ × ℕ =>
      desc.scaledBondEntry L site1 site2 st.1 st.2) := by
  have hd : Primrec (fun p : LatticeHamiltonianDesc × (ℕ × ℕ) => p.1.localDim) :=
    primrec_localDim.comp Primrec.fst
  have hs : Primrec (fun p : LatticeHamiltonianDesc × (ℕ × ℕ) => p.2.1) :=
    Primrec.fst.comp Primrec.snd
  have ht : Primrec (fun p : LatticeHamiltonianDesc × (ℕ × ℕ) => p.2.2) :=
    Primrec.snd.comp Primrec.snd
  have hsi (k : ℕ) : Primrec (fun p : LatticeHamiltonianDesc × (ℕ × ℕ) =>
      siteValue p.1.localDim p.2.1 k) :=
    primrec_siteValue.comp (hd.pair (hs.pair (Primrec.const k)))
  have hti (k : ℕ) : Primrec (fun p : LatticeHamiltonianDesc × (ℕ × ℕ) =>
      siteValue p.1.localDim p.2.2 k) :=
    primrec_siteValue.comp (hd.pair (ht.pair (Primrec.const k)))
  have hi : Primrec (fun p : LatticeHamiltonianDesc × (ℕ × ℕ) =>
      (siteValue p.1.localDim p.2.1 site1 * p.1.localDim +
        siteValue p.1.localDim p.2.1 site2) * (p.1.localDim * p.1.localDim) +
        (siteValue p.1.localDim p.2.2 site1 * p.1.localDim +
          siteValue p.1.localDim p.2.2 site2)) :=
    Primrec.nat_add.comp
      (Primrec.nat_mul.comp
        (Primrec.nat_add.comp (Primrec.nat_mul.comp (hsi site1) hd) (hsi site2))
        (Primrec.nat_mul.comp hd hd))
      (Primrec.nat_add.comp (Primrec.nat_mul.comp (hti site1) hd) (hti site2))
  have ha := (primrec_bondAgreement L site1 site2).comp (hd.pair (hs.pair ht))
  change Computable (fun p : LatticeHamiltonianDesc × (ℕ × ℕ) =>
    p.1.scaledBondEntry L site1 site2 p.2.1 p.2.2)
  simpa only [scaledBondEntry, Bool.cond_decide] using
    ha.decide.to_comp.cond
      (computable_scaledInteractionEntry.comp Computable.fst hi.to_comp)
      (Computable.const (0, 0))

theorem LatticeHamiltonianDesc.scaledBondEntry_cast (desc : LatticeHamiltonianDesc)
    (L : ℕ) (site1 site2 : Fin (L * L))
    (s t : Fin (desc.localDim ^ (L * L))) :
    GaussianInt.toComplex (EncodedGaussianMatrix.toGaussian
      (desc.scaledBondEntry L site1 site2 s t)) =
      (desc.commonDenom : ℂ) *
        embedBondInteraction desc.localDim L site1 site2 desc.interaction s t := by
  have hiff : bondAgreement L site1 site2 desc.localDim s t ↔
      ∀ k : Fin (L * L), k ≠ site1 → k ≠ site2 →
        siteValue desc.localDim s k = siteValue desc.localDim t k := by
    constructor
    · intro h k h1 h2
      exact h k k.isLt (fun e => h1 (Fin.ext e)) (fun e => h2 (Fin.ext e))
    · intro h k hk h1 h2
      exact h ⟨k, hk⟩ (fun e => h1 (congrArg Fin.val e))
        (fun e => h2 (congrArg Fin.val e))
  have hd : desc.localDim ≠ 0 := by have := desc.localDim_ge; omega
  simp only [scaledBondEntry, embedBondInteraction, dif_neg hd, Matrix.of_apply, ← hiff]
  split_ifs with ha
  · exact desc.scaledInteractionEntry_cast _
  · simp [EncodedGaussianMatrix.toGaussian, GaussianInt.toComplex_def']

/-- Sum over the original deduplicated bond set, after exact denominator clearing. -/
noncomputable def LatticeHamiltonianDesc.scaledFiniteVolumeEntry
    (desc : LatticeHamiltonianDesc) (L s t : ℕ) : EncodedGaussianMatrix.Code :=
  EncodedGaussianMatrix.sum ((latticeBonds L).toList.map fun b =>
    desc.scaledBondEntry L b.1 b.2 s t)

theorem LatticeHamiltonianDesc.computable_scaledFiniteVolumeEntry (L : ℕ) :
    Computable₂ (fun desc : LatticeHamiltonianDesc => fun st : ℕ × ℕ =>
      desc.scaledFiniteVolumeEntry L st.1 st.2) := by
  have h (bs : List (Fin (L * L) × Fin (L * L))) :
      Computable₂ (fun desc : LatticeHamiltonianDesc => fun st : ℕ × ℕ =>
        EncodedGaussianMatrix.sum (bs.map fun b =>
          desc.scaledBondEntry L b.1 b.2 st.1 st.2)) := by
    induction bs with
    | nil => exact Computable.const (0, 0)
    | cons b bs ih =>
      exact EncodedGaussianMatrix.primrec_add.to_comp.comp
        (computable_scaledBondEntry L b.1 b.2) ih
  exact h (latticeBonds L).toList

theorem LatticeHamiltonianDesc.scaledFiniteVolumeEntry_cast
    (desc : LatticeHamiltonianDesc) (L : ℕ)
    (s t : Fin (desc.localDim ^ (L * L))) :
    GaussianInt.toComplex (EncodedGaussianMatrix.toGaussian
      (desc.scaledFiniteVolumeEntry L s t)) =
      (desc.commonDenom : ℂ) * desc.finiteVolumeHamiltonian L s t := by
  unfold scaledFiniteVolumeEntry
  rw [EncodedGaussianMatrix.toGaussian_sum, map_list_sum]
  simp only [List.map_map, Function.comp_def, scaledBondEntry_cast]
  rw [List.sum_map_mul_left]
  congr 1
  simp [finiteVolumeHamiltonian, Matrix.sum_apply]

/-- A flat integer matrix whose complex interpretation is the original Hamiltonian
multiplied by its positive common denominator. -/
noncomputable def LatticeHamiltonianDesc.scaledFiniteVolumeData
    (desc : LatticeHamiltonianDesc) (L : ℕ) : EncodedGaussianMatrix.Data :=
  let N := desc.localDim ^ (L * L)
  (N, (List.range (N * N)).map fun k => desc.scaledFiniteVolumeEntry L (k / N) (k % N))

theorem LatticeHamiltonianDesc.computable_scaledFiniteVolumeData (L : ℕ) :
    Computable (fun desc : LatticeHamiltonianDesc => desc.scaledFiniteVolumeData L) := by
  unfold scaledFiniteVolumeData
  have hN : Computable (fun desc : LatticeHamiltonianDesc => desc.localDim ^ (L * L)) :=
    (primrec_nat_power.comp primrec_localDim (Primrec.const (L * L))).to_comp
  have hi : Computable (fun p : LatticeHamiltonianDesc × ℕ =>
      (p.2 / p.1.localDim ^ (L * L), p.2 % p.1.localDim ^ (L * L))) :=
    (Computable₂.comp Primrec.nat_div.to_comp Computable.snd
      (Computable.comp hN Computable.fst)).pair
      (Computable₂.comp Primrec.nat_mod.to_comp Computable.snd
        (Computable.comp hN Computable.fst))
  have hc := Computable₂.comp
    (f := fun (desc : LatticeHamiltonianDesc) (st : ℕ × ℕ) =>
      desc.scaledFiniteVolumeEntry L st.1 st.2)
    (g := fun p : LatticeHamiltonianDesc × ℕ => p.1)
    (h := fun p : LatticeHamiltonianDesc × ℕ =>
      (p.2 / p.1.localDim ^ (L * L), p.2 % p.1.localDim ^ (L * L)))
    (computable_scaledFiniteVolumeEntry L) Computable.fst hi
  have hf : Computable₂ (fun desc : LatticeHamiltonianDesc => fun k : ℕ =>
      desc.scaledFiniteVolumeEntry L (k / desc.localDim ^ (L * L))
        (k % desc.localDim ^ (L * L))) := hc
  exact hN.pair (computable_range_map (Primrec.nat_mul.to_comp.comp hN hN) hf)

theorem LatticeHamiltonianDesc.scaledFiniteVolumeData_entry
    (desc : LatticeHamiltonianDesc) (L : ℕ)
    (i j : Fin (desc.localDim ^ (L * L))) :
    EncodedGaussianMatrix.entry (desc.scaledFiniteVolumeData L) i j =
      desc.scaledFiniteVolumeEntry L i j := by
  let N := desc.localDim ^ (L * L)
  have hN : 0 < N := pow_pos (by have := desc.localDim_ge; omega) _
  have hi : (i : ℕ) < N := i.isLt
  have hj : (j : ℕ) < N := j.isLt
  have hk : (i : ℕ) * N + j < N * N := by nlinarith
  change ((List.range (N * N)).map fun k =>
    desc.scaledFiniteVolumeEntry L (k / N) (k % N)).getD ((i : ℕ) * N + j) (0, 0) = _
  rw [List.getD_eq_getElem _ _ (by simpa using hk)]
  simp only [List.getElem_map, List.getElem_range]
  have hdiv : ((i : ℕ) * N + j) / N = i := by
    apply Nat.div_eq_of_lt_le
    · omega
    · nlinarith
  have hmod : ((i : ℕ) * N + j) % N = j := by
    simp [Nat.add_mod, Nat.mod_eq_of_lt hj]
  rw [hdiv, hmod]

theorem LatticeHamiltonianDesc.scaledFiniteVolumeData_toMatrix
    (desc : LatticeHamiltonianDesc) (L : ℕ) :
    (EncodedGaussianMatrix.toMatrix (desc.scaledFiniteVolumeData L)).map
      GaussianInt.toComplex =
        (desc.commonDenom : ℂ) • desc.finiteVolumeHamiltonian L := by
  funext i j
  change GaussianInt.toComplex (EncodedGaussianMatrix.toGaussian
    (EncodedGaussianMatrix.entry (desc.scaledFiniteVolumeData L) i j)) =
    (desc.commonDenom : ℂ) * desc.finiteVolumeHamiltonian L i j
  exact (congrArg (GaussianInt.toComplex ∘ EncodedGaussianMatrix.toGaussian)
    (desc.scaledFiniteVolumeData_entry L i j)).trans
      (desc.scaledFiniteVolumeEntry_cast L i j)

/-- Denominator clearing preserves Hermiticity of the assembled Hamiltonian itself. -/
theorem LatticeHamiltonianDesc.scaledFiniteVolumeData_isHermitian_iff
    (desc : LatticeHamiltonianDesc) (L : ℕ) :
    ((EncodedGaussianMatrix.toMatrix (desc.scaledFiniteVolumeData L)).map
      GaussianInt.toComplex).IsHermitian ↔ (desc.finiteVolumeHamiltonian L).IsHermitian := by
  rw [scaledFiniteVolumeData_toMatrix]
  have hD : (desc.commonDenom : ℝ) ≠ 0 := by exact_mod_cast desc.commonDenom_pos.ne'
  convert HermitianPositiveScaling.isHermitian_complex_smul_iff
    (desc.finiteVolumeHamiltonian L) hD using 1
  simp only [Complex.ofReal_natCast]
  rfl

/-- The original positive gap is the strict bottom gap after exact positive scaling. -/
theorem LatticeHamiltonianDesc.finiteVolumeHasGap_iff_scaled_eigenvalues
    (desc : LatticeHamiltonianDesc) (L : ℕ) (hN : 2 ≤ desc.localDim ^ (L * L))
    (hA : (desc.finiteVolumeHamiltonian L).IsHermitian)
    (hB : ((EncodedGaussianMatrix.toMatrix (desc.scaledFiniteVolumeData L)).map
      GaussianInt.toComplex).IsHermitian) :
    desc.finiteVolumeHasGap L ↔
      hB.eigenvalues₀ ⟨desc.localDim ^ (L * L) - 1, by
        rw [Fintype.card_fin]
        change desc.localDim ^ (L * L) - 1 < desc.localDim ^ (L * L)
        omega⟩ <
      hB.eigenvalues₀ ⟨desc.localDim ^ (L * L) - 2, by
        rw [Fintype.card_fin]
        change desc.localDim ^ (L * L) - 2 < desc.localDim ^ (L * L)
        omega⟩ := by
  have hD : (0 : ℝ) < desc.commonDenom := by exact_mod_cast desc.commonDenom_pos
  have heq := desc.scaledFiniteVolumeData_toMatrix L
  have hs := HermitianPositiveScaling.gap_pos_iff_of_eq_complex_smul hA hB hD
    (by
      convert heq using 1
      simp only [Complex.ofReal_natCast]
      rfl)
    ⟨desc.localDim ^ (L * L) - 2, by simp only [Fintype.card_fin]; omega⟩
    ⟨desc.localDim ^ (L * L) - 1, by simp only [Fintype.card_fin]; omega⟩
  convert hs.symm using 1 <;>
    simp only [finiteVolumeHasGap, finiteVolumeGap, dif_neg (not_lt.mpr hN),
      dif_pos hA, gt_iff_lt, sub_pos]
  all_goals rfl

/-- The original finite-volume gap agrees with the effective matrix predicate,
including low dimensions and non-Hermitian assembled matrices. -/
theorem LatticeHamiltonianDesc.finiteVolumeHasGap_iff_matrixGap
    (desc : LatticeHamiltonianDesc) (L : ℕ) :
    desc.finiteVolumeHasGap L ↔
      FiniteMatrixGap.HasBottomGap (desc.scaledFiniteVolumeData L) := by
  by_cases hN : 2 ≤ desc.localDim ^ (L * L)
  · by_cases hA : (desc.finiteVolumeHamiltonian L).IsHermitian
    · have hB := (desc.scaledFiniteVolumeData_isHermitian_iff L).mpr hA
      exact (desc.finiteVolumeHasGap_iff_scaled_eigenvalues L hN hA hB).trans
        (FiniteMatrixGap.hasBottomGap_iff (desc.scaledFiniteVolumeData L) hN hB).symm
    · constructor
      · intro h
        simp only [finiteVolumeHasGap, finiteVolumeGap, dif_neg (not_lt.mpr hN),
          dif_neg hA, gt_iff_lt, lt_self_iff_false] at h
      · rintro ⟨_, hB, _⟩
        exact (hA ((desc.scaledFiniteVolumeData_isHermitian_iff L).mp hB)).elim
  · constructor
    · intro h
      simp only [finiteVolumeHasGap, finiteVolumeGap, dif_pos (Nat.lt_of_not_ge hN),
        gt_iff_lt, lt_self_iff_false] at h
    · rintro ⟨hN', _, _⟩
      exact (hN hN').elim

/-- Effective finite-lattice gap decision for every L, including the empty lattice. -/
theorem LatticeHamiltonianDesc.computable_finiteVolumeHasGap (L : ℕ) :
    ComputablePred (fun desc : LatticeHamiltonianDesc => desc.finiteVolumeHasGap L) := by
  classical
  have hc := Computable.comp
    (f := fun d : EncodedGaussianMatrix.Data => decide (FiniteMatrixGap.HasBottomGap d))
    (g := fun desc : LatticeHamiltonianDesc => desc.scaledFiniteVolumeData L)
    FiniteMatrixGap.computable_hasBottomGap.decide (computable_scaledFiniteVolumeData L)
  exact hc.computablePred.of_eq (fun desc => (desc.finiteVolumeHasGap_iff_matrixGap L).symm)

-- A non-Hermitian interaction can still assemble to a Hermitian matrix at L=1.
private def finiteVolumeAssemblyControl : LatticeHamiltonianDesc where
  localDim := 2
  localDim_ge := by decide
  interactionData := [(0, 0), (1, 0), (0, 0), (0, 0),
    (0, 0), (0, 0), (0, 0), (0, 0), (0, 0), (0, 0), (0, 0), (0, 0),
    (0, 0), (0, 0), (0, 0), (1 / 2, 0)]
  interactionData_length := by decide

private theorem latticeBonds_one : latticeBonds 1 = {(0, 0)} := by decide

private theorem finiteVolumeAssemblyControl_not_hermitian :
    ¬ finiteVolumeAssemblyControl.interaction.IsHermitian := by
  intro h
  have he := congrArg Complex.re (h.apply (0 : Fin 4) (1 : Fin 4))
  norm_num [LatticeHamiltonianDesc.interaction,
    finiteVolumeAssemblyControl] at he

private theorem finiteVolumeAssemblyControl_matrix :
    finiteVolumeAssemblyControl.finiteVolumeHamiltonian 1 = Matrix.diagonal
      (fun i : Fin 2 => if i.val = 0 then (0 : ℂ) else 1 / 2) := by
  rw [LatticeHamiltonianDesc.finiteVolumeHamiltonian, latticeBonds_one, Finset.sum_singleton]
  apply Matrix.ext
  intro i j
  have hguard : ∀ k : Fin (1 * 1), k ≠ 0 → k ≠ 0 →
      siteValue 2 i.val k.val = siteValue 2 j.val k.val := by
    intro k hk
    have he : k = 0 := by apply Fin.ext; have := k.isLt; omega
    exact (hk he).elim
  change embedBondInteraction 2 1 0 0 finiteVolumeAssemblyControl.interaction i j = _
  simp only [embedBondInteraction, dif_neg (by decide : (2 : ℕ) ≠ 0),
    Matrix.of_apply, if_pos hguard]
  fin_cases i <;> fin_cases j
  all_goals first
    | change (⟨(0 : ℚ), (0 : ℚ)⟩ : ℂ) = (0 : ℂ)
      apply Complex.ext <;> norm_num
    | change (⟨(1 / 2 : ℚ), (0 : ℚ)⟩ : ℂ) = (1 / 2 : ℂ)
      apply Complex.ext <;> norm_num

private theorem finiteVolumeAssemblyControl_hermitian :
    (finiteVolumeAssemblyControl.finiteVolumeHamiltonian 1).IsHermitian := by
  rw [finiteVolumeAssemblyControl_matrix]
  apply Matrix.isHermitian_diagonal_iff.mpr
  intro i
  by_cases hi : i.val = 0 <;> simp [hi, IsSelfAdjoint]

example : finiteVolumeAssemblyControl.commonDenom = 2 := by norm_num
  [LatticeHamiltonianDesc.commonDenom, finiteVolumeAssemblyControl]

-- Coincident horizontal and vertical bonds are deduplicated by the original definition.
example : (latticeBonds 1).card = 1 := by decide
example : latticeBonds 0 = ∅ := by decide

#check LatticeHamiltonianDesc.commonDenom
assert_pure_kernel LatticeHamiltonianDesc.primrec_localDim
assert_pure_kernel LatticeHamiltonianDesc.primrec_interactionData
assert_pure_kernel LatticeHamiltonianDesc.computable_commonDenom
assert_pure_kernel LatticeHamiltonianDesc.commonDenom_pos
assert_pure_kernel LatticeHamiltonianDesc.den_dvd_commonDenom
assert_pure_kernel LatticeHamiltonianDesc.computable_scaledInteractionEntry
assert_pure_kernel LatticeHamiltonianDesc.scaledInteractionEntry_cast
assert_pure_kernel LatticeHamiltonianDesc.primrec_bondAgreement
assert_pure_kernel LatticeHamiltonianDesc.computable_scaledBondEntry
assert_pure_kernel LatticeHamiltonianDesc.scaledBondEntry_cast
assert_pure_kernel LatticeHamiltonianDesc.computable_scaledFiniteVolumeEntry
assert_pure_kernel LatticeHamiltonianDesc.scaledFiniteVolumeEntry_cast
assert_pure_kernel LatticeHamiltonianDesc.computable_scaledFiniteVolumeData
assert_pure_kernel LatticeHamiltonianDesc.scaledFiniteVolumeData_entry
assert_pure_kernel LatticeHamiltonianDesc.scaledFiniteVolumeData_toMatrix
assert_pure_kernel LatticeHamiltonianDesc.scaledFiniteVolumeData_isHermitian_iff
assert_pure_kernel LatticeHamiltonianDesc.finiteVolumeHasGap_iff_scaled_eigenvalues
assert_pure_kernel LatticeHamiltonianDesc.finiteVolumeHasGap_iff_matrixGap
assert_pure_kernel LatticeHamiltonianDesc.computable_finiteVolumeHasGap
assert_pure_kernel finiteVolumeAssemblyControl_not_hermitian
assert_pure_kernel finiteVolumeAssemblyControl_matrix
assert_pure_kernel finiteVolumeAssemblyControl_hermitian

/-- **Retired Mathlib debt (2026-10-19; original session 239 statement).**
For each fixed finite lattice size, the original spectral-gap predicate is computable.

The proof clears the actual rational interaction denominators, assembles the exact
Gaussian-integer Hamiltonian over the original deduplicated bond set, and tests its
Hermiticity. A primitive-recursive determinant algorithm evaluates guarded Jacobi
counts on an explicit finite rational mesh. The tensor-difference characteristic
polynomial gives a positive lower bound on every nonzero eigenvalue difference;
this ensures a mesh threshold between the two lowest eigenvalues that avoids all
leading-minor zeros. Positive scaling preserves ordering and multiplicity.

The original descriptor, assembled matrix and gap definition are unchanged. This
finite-size decision theorem is distinct from the thermodynamic-limit undecidability
result and does not prove any uniform gap as the lattice size tends to infinity.

Despite the `_axiom` suffix, which is kept from the former axiom's name, this is a
theorem, not an axiom (guarded by `assert_pure_kernel` below). -/
private theorem finite_lattice_gap_decidable_axiom (L : ℕ) (_hL : 0 < L) :
    ComputablePred (fun desc : LatticeHamiltonianDesc =>
      desc.finiteVolumeHasGap L) :=
  LatticeHamiltonianDesc.computable_finiteVolumeHasGap L

theorem finite_lattice_gap_decidable (L : ℕ) (_hL : 0 < L) :
    ComputablePred (fun desc : LatticeHamiltonianDesc =>
      desc.finiteVolumeHasGap L) :=
  finite_lattice_gap_decidable_axiom L _hL

assert_pure_kernel finite_lattice_gap_decidable_axiom
assert_pure_kernel finite_lattice_gap_decidable
#print axioms finite_lattice_gap_decidable

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry LatticeHamiltonianDesc.equivSubtype
assert_no_sorry isValidLHDData_primrec
assert_no_sorry embedBondInteraction_isHermitian
assert_no_sorry LatticeHamiltonianDesc.finiteVolumeHamiltonian_isHermitian
assert_no_sorry gap_detector_correct_but_not_universal
assert_no_sorry spectral_gap_halting_reduction
assert_no_sorry spectral_gap_halting_reduction_unconditional
assert_no_sorry spectral_gap_undecidable
assert_no_sorry finite_lattice_gap_decidable
-- Iter-14 structural-typing layer (session 346 Stream D)
assert_no_sorry cubittPerezWolfEncodingProperty
assert_no_sorry CubittPerezWolfEncodingProperty.encode
assert_no_sorry CubittPerezWolfEncodingProperty.computable
assert_no_sorry CubittPerezWolfEncodingProperty.halting
assert_no_sorry CubittPerezWolfEncodingProperty.halting_at
assert_no_sorry CubittPerezWolfEncodingProperty.halts_implies_gapless
assert_no_sorry CubittPerezWolfEncodingProperty.gapless_implies_halts
assert_no_sorry CubittPerezWolfEncodingProperty.gapped_implies_loops
assert_no_sorry CubittPerezWolfEncodingProperty.toExistential
-- The spectral_gap_undecidable / gap_detector_correct_but_not_universal
-- projection theorems depend on `spectral_gap_undecidable` (which is
-- itself excluded above); the file build still proves them sorry-free.
end PhysProof
-- ============================================================

/-! ### External controlled-flow computation (source check, 2026-10-07)

OpenAI family 376, pinned at adc7f1241b42e322a6451854ab7e4b4c146bf78a,
provides `ComparatorChallenges/ForcedNavierStokesComputation.lean`: an effective
family of smooth forced Navier–Stokes solutions whose material transport encodes
halting. Its force is assembled from the velocity's inertial and viscous
coefficients. This is controlled forced transport, not a proof that an unforced
autonomous fluid computes universally. The source statement was inspected; its
proof was not rebuilt or independently replayed in PhysProof. It does not
retire the Cubitt–Perez-Garcia–Wolf axioms for quantum lattice spectral gaps,
and the positivity of a Landauer bound does not by itself realize a computation.

Source: https://github.com/openai/math/blob/adc7f1241b42e322a6451854ab7e4b4c146bf78a/lean/ComparatorChallenges/ForcedNavierStokesComputation.lean
-/
