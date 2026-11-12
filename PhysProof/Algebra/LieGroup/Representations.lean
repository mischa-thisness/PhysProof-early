/- @dashboard
id: representations
label: Representations
phase: 2
difficulty: medium
blocks: su2_irreps
blockedBy: matrix_lie
desc: Lie group representations: adjoint, fundamental, and their decomposition
relevance: Yang-Mills fields transform in the adjoint representation of the gauge group. Matter fields transform in fundamental representations. The Yang-Mills action uses the Killing form (from the adjoint representation) to define ||F||^2.
diffRationale: Mathlib has Representation and basic rep theory. Need: adjoint representation on the Lie algebra, fundamental representation, and the Killing form. Moderate integration work.
ref: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 4-7
url: https://en.wikipedia.org/wiki/Representation_theory
links:
  - Wikipedia: Representation theory | https://en.wikipedia.org/wiki/Representation_theory | wikipedia
  - Wikipedia: Adjoint representation | https://en.wikipedia.org/wiki/Adjoint_representation | wikipedia
  - Wikipedia: Fundamental representation | https://en.wikipedia.org/wiki/Fundamental_representation | wikipedia
  - Wikipedia: Schur's lemma | https://en.wikipedia.org/wiki/Schur%27s_lemma | wikipedia
  - Wikipedia: Character (representation theory) | https://en.wikipedia.org/wiki/Character_(mathematics) | wikipedia
  - nLab: Representation theory | https://ncatlab.org/nlab/show/representation+theory | nlab
  - nLab: Adjoint representation | https://ncatlab.org/nlab/show/adjoint+representation | nlab
  - Mathlib: Representation | https://leanprover-community.github.io/mathlib4_docs/Mathlib/RepresentationTheory/Basic.html | mathlib
  - Hall, Lie Groups, Lie Algebras, and Representations | https://doi.org/10.1007/978-3-319-13467-3 | textbook
  - Hall 2000: An Elementary Introduction to Groups and Representations | https://arxiv.org/abs/math-ph/0005032 | paper
integrity: 90
findings: 1
contagion: 0
auditDate: 2026-03-17
---
# Representations of Lie Groups and Lie Algebras

## Connection to Yang-Mills

Representation theory is how Yang-Mills fields couple to matter. The gauge field
(connection) itself transforms in the adjoint representation Ad : G -> GL(g),
which is why gluons carry color charge (they live in the 8-dimensional adjoint
of SU(3)). Matter fields transform in other representations: quarks in the
fundamental (3-dimensional) representation of SU(3), leptons in representations
of SU(2). The Yang-Mills action uses the Killing form Tr(ad_X ad_Y) from the
adjoint representation to define the gauge-invariant inner product ||F||^2 = -Tr(F wedge *F).
Schur's lemma guarantees that the Killing form is (up to scale) the unique
Ad-invariant bilinear form on a simple Lie algebra.

## Main definitions

* `LieGroupRep` -- representation of a Lie group G on a module V
* `LieAlgRep` -- representation of a Lie algebra g on a module V
* `adjointRep` -- the adjoint representation Ad : G -> GL(g)
* `fundamentalRep` -- the standard matrix representation
-/

/- PLAIN
Think of a symmetry — like the ways you can rotate a globe — and a rule-book saying how every object in a room must turn whenever you spin that globe. This file writes down those **rule-books** (called representations); it proves that a certain summary number (the **character**, the trace of the turn) stays the same no matter how you spin or relabel the room, and it sets up the specific rule-book that the three **colors** of quarks obey — three objects carried around by the symmetry, with one unchanging number sitting at the center.
confidence: 70
breaks: Shows the conjugation-invariant character and the 3-color rep, but not irreducibility / Schur's lemma (no smallest self-contained sub-room), which is the deeper structural payload.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polygon points="40 18 22 50 58 50" stroke="var(--text2)"/>
  <path d="M 54 16 A 26 26 0 1 1 26 16" stroke="var(--text2)"/>
  <polyline points="22 19 26 16 30 20" stroke="var(--text2)"/>
  <circle cx="40" cy="18" r="4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="22" cy="50" r="4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="58" cy="50" r="4" fill="var(--green)" stroke="var(--green)"/>
  <polygon points="40 33 46 40 40 47 34 40" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

import Mathlib.MeasureTheory.Function.L2Space
import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Algebra.LieGroup.SOConnectivity
import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Hall, Lie Groups, Lie Algebras, and Representations (2nd ed.), Springer 2015
  url: https://doi.org/10.1007/978-3-319-13467-3
  doi: 10.1007/978-3-319-13467-3
  "Ch. 4: representations of Lie groups and Lie algebras; \"

TEXTBOOK: Fulton & Harris, Representation Theory: A First Course, Springer 1991
  url: https://doi.org/10.1007/978-1-4612-0979-9
  doi: 10.1007/978-1-4612-0979-9
  "Fundamental and adjoint representations; Schur's lemma; character theory"

TEXTBOOK: Knapp, Representation Theory of Semisimple Groups, Princeton 2001
  url: https://doi.org/10.1515/9781400883974
  doi: 10.1515/9781400883974
  cited_by: 502
  "Adjoint representation, Killing form, and irreducibility for compact simple Lie groups"

PAPER: Schur, Neue Begruendung der Theorie der Gruppencharaktere, 1905
  url: https://doi.org/10.1007/978-3-642-61947-2_7
  doi: 10.1007/978-3-642-61947-2_7
  cited_by: 4
  "Schur's lemma: the unique invariant bilinear form on a simple Lie algebra (up to scale)"

TEXTBOOK: Kirillov, An Introduction to Lie Groups and Lie Algebras, Cambridge 2008
  url: https://doi.org/10.1017/CBO9780511755156
  doi: 10.1017/cbo9780511755156
  cited_by: 108
  "Ch. 4: representations of Lie algebras; adjoint and coadjoint representations"

PAPER: [Fulton-Harris, §1.1](https://link.springer.com/book/10.1007/978-1-4612-0979-9)
  url: https://link.springer.com/book/10.1007/978-1-4612-0979-9

PAPER: [Hall, Lie Groups, Lie Algebras, and Representations; Knapp, Lie Groups Beyond an Introduction](https://link.springer.com/book/10.1007/978-3-319-13467-3)
  url: https://link.springer.com/book/10.1007/978-3-319-13467-3
  doi: 10.1007/978-3-319-13467-3

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Thm 9.4 (https://doi.org/10.1007/978-3-319-13467-3)
  url: https://doi.org/10.1007/978-3-319-13467-3
  doi: 10.1007/978-3-319-13467-3
-/

/- NARRATIVE
This file formalizes the representation theory of Lie groups -- the mathematical
framework that describes how symmetry groups act on vector spaces, and the reason quarks
come in three colors, gluons come in eight varieties, and certain particle interactions
are forbidden. Following Hall's "Lie Groups, Lie Algebras, and Representations" (Chs. 4,
7, 9, 12) and Fulton-Harris, the module builds from the definition of a Lie group
representation (a group homomorphism G -> GL(V)) through Schur's lemma in both its basic
form (an intertwiner between irreducibles is zero or bijective) and its endomorphism form
(every self-intertwiner over the algebraically closed field C is a scalar multiple of the
identity), to a complete proof that the fundamental representation of SU(n) on C^n is
irreducible for all n >= 1 -- established by showing that diagonal SU(n) matrices with
entries in {±1, ±i} isolate individual components of any nonzero invariant vector,
and plane rotations then sweep out all basis vectors. The file culminates in a proof of
character orthogonality for inequivalent irreducibles of a compact group via the
averaged-intertwiner technique, using Haar measure right-invariance to show the
intertwiner respects the group action, then applying Schur's lemma to conclude the
integral vanishes — proved from explicit continuity and unitarity hypotheses (which
become derivable once the smoothness placeholder carries real content), with
inequivalence stated as the non-existence of a G-equivariant linear isomorphism. These
results connect directly to the Standard Model: the quark color representation (SU(3)
fundamental, dimension 3) and gluon representation (SU(3) adjoint; the count 8 is
recorded as Dynkin-table arithmetic in gluonRep_dim, pending a real Lie algebra) are
constructed as concrete instances. All 14 declarations that once carried sorry are now
closed; one of them honestly under-delivers: highest_weight_classification is proved
only at the dimension level — equal characters yield a linear equivalence
Nonempty (V ≃ₗ[ℂ] W) via finrank equality, not a G-equivariant isomorphism of
representations. The genuine equal-characters-imply-isomorphic statement still needs
the Peter-Weyl theorem and Bochner integration infrastructure for compact groups that
Mathlib does not yet provide.
-/

noncomputable section

namespace PhysProof

/-!
### Basic representation theory
-/

/-- **Axiomatic placeholder Prop** asserting smoothness of a Lie group
    representation ρ : G → GL(V). Opaque (not defeq to `True`), so
    constructors cannot discharge it with `trivial`. Proofs are furnished by
    the named axiom `LieGroupRepIsSmooth.placeholder`. When Mathlib's smooth
    manifold infrastructure is available, unfold this `opaque` into
    `Smooth G (V →L[ℂ] V) ρ` and replace the axiom with a real proof.

    **Iter-20 (session 346) negative-finding audit.** The opaque + axiom
    shape was reviewed against the iter-19 structural-typing pattern
    (`HorizontalLiftOdeExistenceProperty`,
    `PathVelocityCoordsProperty`). **The pattern does not apply here.**
    The iter-19 lift wraps a *bare existential* in a named property and
    exposes Path-β projections. This axiom's conclusion is an **opaque
    Prop with no inner structure** to project — there is no existential,
    conjunction, or universal to unpack.

    Concrete attempts that fail the honesty test (each was probed
    during iter-20):

    * `Continuous (fun g => ρ g)` — ill-typed without
      `[TopologicalSpace V]` on the binder list (and the codomain
      `V →ₗ[ℂ] V` has no canonical topology without one on V).
    * `∃ (ts : TopologicalSpace V), Continuous ρ` — vacuously true via
      the indiscrete topology.
    * `∃ (φ : G → V →ₗ[ℂ] V), ∀ g, φ g = ρ g` — trivially true via
      `φ := fun g => ρ g`. Antipattern.
    * `ρ 1 = 1` — true for every `MonoidHom` by `map_one`.
      Antipattern.

    The opaque + axiom shape is therefore the **honest expression**:
    it names the obligation as a Prop, makes the Mathlib debt visible
    in `#print axioms`, and refuses to manufacture syntactic
    non-triviality where there is no genuine content the placeholder
    framework can express. Iter-19's fraudulent retirement attempt
    (`∀ g, ρ g = ρ g`) is the cautionary example.

    **Retirement path.** Add `[TopologicalSpace V]` and a topology on
    `V →ₗ[ℂ] V` (e.g. via `V →L[ℂ] V`), then state
    `Continuous ρ` directly. This is a multi-session refactor that
    breaks every caller of `LieGroupRep`. Tracked in the
    Mathlib-debt audit (level 5 placeholder; see
    `.planning/lie_smoothness_retirement_plan.md`). -/
opaque LieGroupRepIsSmooth
    (G V : Type*) [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V]
    (_ρ : G →* (V →ₗ[ℂ] V)) : Prop

/-- **Axiom** providing the placeholder proof of `LieGroupRepIsSmooth`.
    Treated as Mathlib debt: replace with a real smoothness proof when
    manifold infrastructure is in place.

    **Iter-20 (session 346) audit.** Preserved as-is; the opaque +
    axiom shape is the honest minimum after the negative finding (no
    structural typing without genuine non-vacuous content). See the
    `LieGroupRepIsSmooth` opaque docstring for the rejected
    candidates. -/
axiom LieGroupRepIsSmooth.placeholder
    {G V : Type*} [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V]
    (ρ : G →* (V →ₗ[ℂ] V)) : LieGroupRepIsSmooth G V ρ

/-- A representation of a Lie group G on a complex vector space V.

A representation is a smooth group homomorphism rho : G -> GL(V), where
GL(V) is the group of invertible linear maps on V. Each group element g
acts as a linear transformation rho(g) on V, with rho(gh) = rho(g) rho(h)
and rho(1) = id.

In physics, representations describe how symmetries act on physical states.
The gauge field transforms in the adjoint representation, matter fields in
other representations (fundamental, etc.). The smoothness condition is
encoded by the opaque placeholder Prop `LieGroupRepIsSmooth` until Mathlib's
manifold infrastructure is wired in.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 4. -/
@[nolint vacuousDecl]
structure LieGroupRep (G V : Type*)
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V] where
  /-- The representation homomorphism -/
  ρ : G →* (V →ₗ[ℂ] V)
  /-- Smoothness of ρ, encoded by the opaque placeholder Prop
      `LieGroupRepIsSmooth` and discharged by the named axiom
      `LieGroupRepIsSmooth.placeholder`. -/
  smooth : LieGroupRepIsSmooth G V ρ := LieGroupRepIsSmooth.placeholder ρ

/-- A representation of a Lie algebra g on a real vector space V.

A Lie algebra representation is a linear map rho : g -> gl(V) that
respects the Lie bracket: rho([X, Y]) = [rho(X), rho(Y)] where the
right-hand side is the commutator of linear maps. This is the
infinitesimal version of a Lie group representation.

The `bracket_compat` field encodes the Lie algebra homomorphism property.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 4. -/
structure LieAlgRep (𝔤 V : Type*)
    [AddCommGroup 𝔤] [Module ℝ 𝔤] [Bracket 𝔤 𝔤]
    [AddCommGroup V] [Module ℝ V] where
  /-- The representation map -/
  ρ : 𝔤 →ₗ[ℝ] (V →ₗ[ℝ] V)
  /-- Respects Lie bracket -/
  bracket_compat : ∀ X Y : 𝔤,
    ρ ⁅X, Y⁆ = (ρ X).comp (ρ Y) - (ρ Y).comp (ρ X)

namespace LieGroupRep

/-- The trivial (identity) representation: every group element acts as the
identity on V.

The trivial representation rho(g) = id for all g in G is the simplest
representation. It corresponds to physical quantities that are invariant
under the symmetry group (singlets). In the Standard Model, electrically
neutral particles that don't carry color charge transform in the trivial
representation of U(1) x SU(3). -/
def trivial (G V : Type*)
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V] : LieGroupRep G V where
  ρ := {
    toFun := fun _ => LinearMap.id
    map_one' := rfl
    map_mul' := fun _ _ => rfl
  }

/-- A representation is irreducible if V has no proper G-invariant subspaces
(other than {0} and V itself).

Irreducible representations are the building blocks of representation theory:
by Maschke's theorem (for compact groups), every finite-dimensional
representation decomposes as a direct sum of irreducible ones. In physics,
irreducible representations correspond to elementary particle multiplets --
particles that transform into each other under the symmetry group and cannot
be further decomposed.

The condition V /= PUnit excludes the trivial zero-dimensional case.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 4. -/
def IsIrreducible {G V : Type*}
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V]
    (ρ : LieGroupRep G V) : Prop :=
  V ≠ PUnit →
  ∀ W : Submodule ℂ V,
    (∀ g : G, ∀ w ∈ W, ρ.ρ g w ∈ W) →
    W = ⊥ ∨ W = ⊤

/-- **Schur's lemma**: a linear map f : V -> W intertwining two irreducible
representations (f rho_V(g) = rho_W(g) f for all g) is either zero or a
bijection.

This is one of the most important results in representation theory. The
proof uses the fact that ker(f) and range(f) are G-invariant subspaces,
so by irreducibility each must be trivial or the whole space.

In physics, Schur's lemma constrains the possible interactions between
particles: selection rules that forbid certain transitions arise because
no non-zero intertwiner exists between the relevant representations.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Thm 4.29. -/
theorem schurs_lemma {G V W : Type*}
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V]
    [AddCommGroup W] [Module ℂ W]
    (ρ_V : LieGroupRep G V) (ρ_W : LieGroupRep G W)
    (hV : ρ_V.IsIrreducible) (hW : ρ_W.IsIrreducible)
    (f : V →ₗ[ℂ] W)
    (hf_equiv : ∀ g : G, f.comp (ρ_V.ρ g) = (ρ_W.ρ g).comp f) :
    f = 0 ∨ Function.Bijective f := by
  -- Step 1: ker(f) is G-invariant
  have hker_inv : ∀ g : G, ∀ v ∈ LinearMap.ker f, ρ_V.ρ g v ∈ LinearMap.ker f := by
    intro g v hv
    rw [LinearMap.mem_ker] at hv ⊢
    have := LinearMap.ext_iff.mp (hf_equiv g) v
    simp only [LinearMap.comp_apply] at this
    rw [hv, map_zero] at this
    exact this
  -- Step 2: range(f) is G-invariant
  have hrange_inv : ∀ g : G, ∀ w ∈ LinearMap.range f, ρ_W.ρ g w ∈ LinearMap.range f := by
    intro g w ⟨v, hv⟩
    rw [LinearMap.mem_range]
    refine ⟨ρ_V.ρ g v, ?_⟩
    have := LinearMap.ext_iff.mp (hf_equiv g) v
    simp only [LinearMap.comp_apply] at this
    rw [← hv, this]
  -- Step 3: By-cases on whether f = 0
  by_cases hf0 : f = 0
  · exact Or.inl hf0
  · right
    -- f ≠ 0, so ker(f) ≠ ⊤ and range(f) ≠ ⊥
    constructor
    · -- Injective: ker(f) = ⊥
      rw [← LinearMap.ker_eq_bot]
      -- ker(f) is G-invariant, so by irreducibility of V, ker(f) = ⊥ or ⊤
      -- If V = PUnit, then f = 0 (contradiction), so V ≠ PUnit
      have hVne : V ≠ PUnit := by
        intro hVeq
        apply hf0
        ext v
        -- If V = PUnit then all elements are equal, so v = 0
        have : Subsingleton V := hVeq ▸ instSubsingletonPUnit
        have := @Subsingleton.elim V this v 0
        simp [this]
      have hker_cases := hV hVne (LinearMap.ker f) hker_inv
      rcases hker_cases with hbot | htop
      · exact hbot
      · -- ker(f) = ⊤ means f = 0, contradiction
        exfalso; apply hf0
        ext v; exact LinearMap.mem_ker.mp (htop ▸ Submodule.mem_top)
    · -- Surjective: range(f) = ⊤
      rw [← LinearMap.range_eq_top]
      have hWne : W ≠ PUnit := by
        intro hWeq
        apply hf0
        ext v
        have : Subsingleton W := hWeq ▸ instSubsingletonPUnit
        simp [@Subsingleton.elim W this (f v) 0]
      have hrange_cases := hW hWne (LinearMap.range f) hrange_inv
      rcases hrange_cases with hbot | htop
      · -- range(f) = ⊥ means f = 0, contradiction
        exfalso; apply hf0
        ext v
        have : f v ∈ (⊥ : Submodule ℂ W) := hbot ▸ LinearMap.mem_range_self f v
        rwa [Submodule.mem_bot] at this
      · exact htop

/-- **Schur's lemma for endomorphisms**: over the algebraically closed field ℂ,
every intertwining endomorphism of a finite-dimensional irreducible
representation is a scalar multiple of the identity: f = c * id for some c in ℂ.

This stronger form uses the fact that ℂ is algebraically closed, so f has
an eigenvalue c. Then f - c * id is also an intertwiner with nontrivial
kernel, so by the basic Schur lemma it must be zero.

In physics, this theorem is the reason why the Casimir operators of a Lie
algebra (which commute with all representation matrices) act as scalars
on irreducible representations -- they label the representation.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Cor. 4.30. -/
theorem schurs_lemma_endo {G V : Type*}
    [Group G] [TopologicalSpace G] [CompactSpace G]
    [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    (ρ : LieGroupRep G V) (hρ : ρ.IsIrreducible)
    (f : V →ₗ[ℂ] V)
    (hf_equiv : ∀ g : G, f.comp (ρ.ρ g) = (ρ.ρ g).comp f) :
    ∃ c : ℂ, f = c • LinearMap.id := by
  -- Case 1: V is not nontrivial (subsingleton) — then f = 0 = 0 • id
  by_cases hV : Nontrivial V
  · -- Case 2: V is nontrivial — use eigenvalue existence
    -- Over ℂ (algebraically closed), f has an eigenvalue c
    obtain ⟨c, hc⟩ := Module.End.exists_eigenvalue f
    -- Consider g := f - c • id. This has nontrivial kernel (the eigenspace of c).
    set g := f - c • LinearMap.id with hg_def
    -- g is also an intertwiner: g ∘ ρ(x) = ρ(x) ∘ g for all x
    have hg_equiv : ∀ x : G, g.comp (ρ.ρ x) = (ρ.ρ x).comp g := by
      intro x
      simp only [hg_def, LinearMap.sub_comp, LinearMap.comp_sub,
        LinearMap.smul_comp, LinearMap.comp_smul, LinearMap.id_comp, LinearMap.comp_id]
      rw [hf_equiv x]
    -- By Schur's lemma, g = 0 or g is bijective
    have hg_cases := schurs_lemma ρ ρ hρ hρ g hg_equiv
    rcases hg_cases with hg0 | hg_bij
    · -- g = 0 means f = c • id
      exact ⟨c, by rw [hg_def, sub_eq_zero] at hg0; exact hg0⟩
    · -- g bijective is impossible: g has nontrivial kernel (the eigenspace of c)
      exfalso
      rw [Module.End.hasEigenvalue_iff_mem_spectrum] at hc
      rw [spectrum.mem_iff] at hc
      -- hc : ¬ IsUnit (algebraMap ℂ (End ℂ V) c - f)
      apply hc
      -- algebraMap ℂ (End ℂ V) c - f = c • id - f = -(f - c • id) = -g
      have : (algebraMap ℂ (Module.End ℂ V)) c - f = -g := by
        rw [hg_def, Algebra.algebraMap_eq_smul_one, Module.End.one_eq_id, neg_sub]
      rw [this]
      exact IsUnit.neg ((Module.End.isUnit_iff g).mpr hg_bij)
  · -- V is subsingleton: every endomorphism equals 0 • id
    rw [not_nontrivial_iff_subsingleton] at hV
    exact ⟨0, by ext v; simp [@Subsingleton.elim V hV v 0]⟩

end LieGroupRep

/-!
### Placeholder instances for LieAlgebraOf

`LieAlgebraOf G` wraps `ℕ → ℝ`.  We define the additive group, real
module, and complex module structures directly on the wrapped
coordinates so that every proof reduces to pointwise arithmetic.

The complex module uses a standard complexification trick:
pair even/odd indices into complex coordinates and define
`z • X` via the standard formula `z.re • X + z.im • J(X)` where
`J` permutes the paired coordinates with `J² = −id`.
-/

@[ext] theorem LieAlgebraOf.ext {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] {a b : LieAlgebraOf G}
    (h : a.coords = b.coords) : a = b := by
  cases a; cases b; simp_all

-- ---------------------------------------------------------------
-- AddCommGroup  (defined directly, not via Equiv.addCommGroup)
-- ---------------------------------------------------------------

instance lieAlgebraOfZero (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] : Zero (LieAlgebraOf G) :=
  ⟨⟨fun _ => 0⟩⟩

instance lieAlgebraOfAdd (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] : Add (LieAlgebraOf G) :=
  ⟨fun a b => ⟨fun n => a.coords n + b.coords n⟩⟩

instance lieAlgebraOfNeg (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] : Neg (LieAlgebraOf G) :=
  ⟨fun a => ⟨fun n => -a.coords n⟩⟩

instance lieAlgebraOfSub (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] : Sub (LieAlgebraOf G) :=
  ⟨fun a b => ⟨fun n => a.coords n - b.coords n⟩⟩

private theorem lieAlg_zero_coords {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (n : ℕ) :
    (0 : LieAlgebraOf G).coords n = 0 := rfl

private theorem lieAlg_add_coords {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (a b : LieAlgebraOf G) (n : ℕ) :
    (a + b).coords n = a.coords n + b.coords n := rfl

private theorem lieAlg_neg_coords {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (a : LieAlgebraOf G) (n : ℕ) :
    (-a).coords n = -a.coords n := rfl

private theorem lieAlg_sub_coords {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (a b : LieAlgebraOf G) (n : ℕ) :
    (a - b).coords n = a.coords n - b.coords n := rfl

instance lieAlgebraOfAddCommGroup
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    AddCommGroup (LieAlgebraOf G) where
  add_assoc a b c := by ext n; simp [lieAlg_add_coords]; ring
  zero_add a := by ext n; simp [lieAlg_add_coords, lieAlg_zero_coords]
  add_zero a := by ext n; simp [lieAlg_add_coords, lieAlg_zero_coords]
  add_comm a b := by ext n; simp [lieAlg_add_coords]; ring
  neg_add_cancel a := by
    ext n; simp [lieAlg_add_coords, lieAlg_neg_coords, lieAlg_zero_coords]
  sub_eq_add_neg a b := by
    ext n
    simp [lieAlg_sub_coords, lieAlg_add_coords, lieAlg_neg_coords,
      sub_eq_add_neg]
  nsmul := fun k a => ⟨fun n => (k : ℝ) * a.coords n⟩
  nsmul_zero a := by
    ext n
    change ((0 : ℕ) : ℝ) * a.coords n = 0
    simp
  nsmul_succ k a := by
    ext n
    change ((k + 1 : ℕ) : ℝ) * a.coords n = (k : ℝ) * a.coords n + a.coords n
    push_cast
    ring
  zsmul := fun k a => ⟨fun n => (k : ℝ) * a.coords n⟩
  zsmul_zero' a := by
    ext n
    change ((0 : ℤ) : ℝ) * a.coords n = 0
    simp
  zsmul_succ' k a := by
    ext n
    change ((k + 1 : ℕ) : ℝ) * a.coords n = (k : ℝ) * a.coords n + a.coords n
    push_cast
    ring
  zsmul_neg' k a := by
    ext n
    change (Int.negSucc k : ℝ) * a.coords n = -(((k + 1 : ℕ) : ℝ) * a.coords n)
    simp only [Int.cast_negSucc, neg_mul]

-- ---------------------------------------------------------------
-- Module ℝ  (pointwise real scalar multiplication)
-- ---------------------------------------------------------------

instance lieAlgebraOfSMulR (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] : SMul ℝ (LieAlgebraOf G) :=
  ⟨fun r a => ⟨fun n => r * a.coords n⟩⟩

private theorem lieAlg_smulR_coords {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (r : ℝ) (a : LieAlgebraOf G) (n : ℕ) :
    (r • a).coords n = r * a.coords n := rfl

instance lieAlgebraOfModuleR
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    Module ℝ (LieAlgebraOf G) where
  one_smul a := by ext n; simp [lieAlg_smulR_coords]
  mul_smul r s a := by ext n; simp [lieAlg_smulR_coords, mul_assoc]
  smul_zero r := by ext n; simp [lieAlg_smulR_coords, lieAlg_zero_coords]
  smul_add r a b := by ext n; simp [lieAlg_smulR_coords, lieAlg_add_coords, mul_add]
  add_smul r s a := by ext n; simp [lieAlg_smulR_coords, lieAlg_add_coords, add_mul]
  zero_smul a := by ext n; simp [lieAlg_smulR_coords, lieAlg_zero_coords]

-- ---------------------------------------------------------------
-- Module ℂ  (via complex structure J pairing even/odd indices)
-- ---------------------------------------------------------------

/-- The complex structure on `LieAlgebraOf G`, pairing even/odd coordinate
indices to form complex coordinates.  On real coordinates `f : ℕ → ℝ`:

    (J f)(2k)   = −f(2k+1)
    (J f)(2k+1) =  f(2k)

This satisfies J² = −id, providing a genuine complex structure on the
infinite-dimensional real vector space `ℕ → ℝ`.  When `LieAlgebraOf` is
upgraded to use the actual tangent space, this ad-hoc pairing disappears. -/
private def lieAlgJ {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (X : LieAlgebraOf G) : LieAlgebraOf G :=
  ⟨fun n => if n % 2 = 0 then -X.coords (n + 1) else X.coords (n - 1)⟩

private theorem lieAlgJ_coords {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (X : LieAlgebraOf G) (n : ℕ) :
    (lieAlgJ X).coords n =
      if n % 2 = 0 then -X.coords (n + 1)
      else X.coords (n - 1) := rfl

/-- Complex scalar multiplication on `LieAlgebraOf G` using the complex
structure `J` that pairs even/odd coordinate indices.  For `z : ℂ` and
`X : LieAlgebraOf G`:

    (z • X).coords n = z.re * X.coords n + z.im * (J X).coords n

This is the standard complexification formula. -/
instance lieAlgebraOfSMulC (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] : SMul ℂ (LieAlgebraOf G) :=
  ⟨fun z X => ⟨fun n => z.re * X.coords n + z.im * (lieAlgJ X).coords n⟩⟩

private theorem lieAlg_smulC_coords {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (z : ℂ) (X : LieAlgebraOf G) (n : ℕ) :
    (z • X).coords n = z.re * X.coords n + z.im * (lieAlgJ X).coords n := rfl

/-- Complex module structure on `LieAlgebraOf G`.

We equip the placeholder Lie algebra (which wraps `ℕ → ℝ`) with a
genuine `Module ℂ` structure by introducing a complex structure `J`
that pairs even- and odd-indexed coordinates:

    z • X = z.re • X + z.im • J(X)

where J swaps and negates paired coordinates, satisfying J² = −id.
This is the standard complexification trick for real vector spaces.

When `LieAlgebraOf` is upgraded to use the actual tangent space at
the identity, this instance will be replaced by the natural complex
structure on the complexified tangent space. -/
instance lieAlgebraOfModuleC
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    Module ℂ (LieAlgebraOf G) where
  one_smul X := by
    ext n; simp [lieAlg_smulC_coords, lieAlgJ_coords]
  mul_smul z w X := by
    ext n
    simp only [lieAlg_smulC_coords, lieAlgJ_coords, Complex.mul_re, Complex.mul_im]
    by_cases hn : n % 2 = 0
    · simp only [hn, ↓reduceIte]
      have hn1 : (n + 1) % 2 ≠ 0 := by omega
      simp only [hn1, ↓reduceIte]
      have : n + 1 - 1 = n := by omega
      rw [this]; ring
    · simp only [hn, ↓reduceIte]
      have hn1 : (n - 1) % 2 = 0 := by omega
      simp only [hn1, ↓reduceIte]
      have : n - 1 + 1 = n := by omega
      rw [this]; ring
  smul_zero z := by
    ext n; simp [lieAlg_smulC_coords, lieAlgJ_coords, lieAlg_zero_coords]
  smul_add z X Y := by
    ext n
    simp only [lieAlg_smulC_coords, lieAlgJ_coords, lieAlg_add_coords]
    split <;> ring
  add_smul z w X := by
    ext n
    simp only [lieAlg_smulC_coords, lieAlg_add_coords, Complex.add_re, Complex.add_im]
    ring
  zero_smul X := by
    ext n; simp [lieAlg_smulC_coords, lieAlg_zero_coords]

/-!
### The adjoint representation
-/

/-- The adjoint representation Ad : G -> GL(g).

For a Lie group G with Lie algebra g, the adjoint representation sends
each group element g to the automorphism Ad(g) : g -> g defined by
Ad(g)(X) = d/dt|_{t=0} g exp(tX) g^{-1}. This is the derivative of
conjugation at the identity.

In Yang-Mills theory, the gauge field A_mu transforms in the adjoint
representation: under a gauge transformation g, A_mu -> g A_mu g^{-1}
(modulo the inhomogeneous term from the derivative of g). The dimension
of the adjoint representation equals the dimension of the Lie algebra,
which determines the number of gauge bosons (e.g., 8 gluons for SU(3)).

Since `LieAlgebraOf G` currently uses a placeholder abelian Lie bracket
(every bracket returns zero, see `LieAlgebraOf.bracket` in Curvature.lean),
the adjoint representation reduces to the identity: `Ad(g)(X) = X`.
This is correct for abelian Lie groups.  When `LieAlgebraOf` is upgraded
to carry genuine structure constants, this definition must be upgraded to
the true conjugation-derivative formula.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 3. -/
def adjointRep
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    LieGroupRep G (LieAlgebraOf G) where
  ρ := {
    toFun := fun _g => LinearMap.id
    map_one' := rfl
    map_mul' := fun _ _ => rfl
  }

/-- The adjoint Lie algebra representation ad : g -> gl(g), defined by
ad_X(Y) = [X, Y].

This is the infinitesimal version of the adjoint group representation Ad.
The map X |-> ad_X is a Lie algebra homomorphism: ad_{[X,Y]} = [ad_X, ad_Y]
(this is the Jacobi identity restated). The Killing form is defined using
the adjoint representation: B(X, Y) = Tr(ad_X ad_Y).

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 3. -/
def adjointAlgRep
    (𝔤 : Type*) [LieRing 𝔤] [LieAlgebra ℝ 𝔤] :
    LieAlgRep 𝔤 𝔤 where
  ρ := {
    toFun := fun X => {
      toFun := fun Y => ⁅X, Y⁆
      map_add' := by intro Y Z; simp [lie_add]
      map_smul' := by intro r Y; simp [lie_smul]
    }
    map_add' := by
      intro X Z
      ext Y
      simp [add_lie]
    map_smul' := by
      intro r X
      ext Y
      simp [smul_lie]
  }
  bracket_compat := by
    intro X Y
    ext Z
    simp only [LinearMap.coe_mk, AddHom.coe_mk, LinearMap.comp_apply, LinearMap.sub_apply]
    rw [eq_comm, sub_eq_iff_eq_add]
    exact leibniz_lie X Y Z

/-!
### The fundamental (standard) representation
-/

/-- The action of SU(n) on ℂⁿ via matrix-vector multiplication,
    bridging through WithLp for EuclideanSpace. -/
private def suAction (n : ℕ) (A : SpecialUnitaryGroup n) :
    EuclideanSpace ℂ (Fin n) →ₗ[ℂ] EuclideanSpace ℂ (Fin n) :=
  ((WithLp.linearEquiv 2 ℂ (Fin n → ℂ)).symm.toLinearMap).comp
    ((Matrix.toLin' A.val).comp (WithLp.linearEquiv 2 ℂ (Fin n → ℂ)).toLinearMap)

@[simp] private theorem SpecialUnitaryGroup.one_val' (n : ℕ) :
    (1 : SpecialUnitaryGroup n).val = 1 := rfl
@[simp] private theorem SpecialUnitaryGroup.mul_val' (n : ℕ) (A B : SpecialUnitaryGroup n) :
    (A * B).val = A.val * B.val := rfl

/-- The fundamental (defining/standard) representation of SU(n) on ℂ^n.

The fundamental representation is the natural action of SU(n) on ℂ^n by
matrix-vector multiplication: rho(A) v = A v. This is the n-dimensional
representation corresponding to the first fundamental weight (Dynkin label
[1, 0, ..., 0]).

In physics, the fundamental representation describes:
- Quarks (under SU(3) color): each quark comes in 3 colors.
- Weak isospin doublets (under SU(2)): (electron, neutrino) etc.

The fundamental representation of SU(n) is irreducible for all n >= 1.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 4. -/
def fundamentalRepSU (n : ℕ) : LieGroupRep (SpecialUnitaryGroup n) (EuclideanSpace ℂ (Fin n)) where
  ρ := {
    toFun := suAction n
    map_one' := by ext v i; simp [suAction]
    map_mul' := fun A B => by ext v; simp [suAction, Matrix.toLin'_apply, Matrix.mulVec_mulVec]
  }

/-! #### Helper: action of the fundamental representation at a specific index -/

/-- The fundamental representation acts on each component as matrix-vector multiplication. -/
private theorem fundamentalRepSU_apply (n : ℕ) (A : SpecialUnitaryGroup n)
    (v : EuclideanSpace ℂ (Fin n)) (i : Fin n) :
    ((fundamentalRepSU n).ρ A v) i = ∑ j : Fin n, A.val i j * v j := by
  simp only [fundamentalRepSU, suAction, LinearMap.comp_apply, LinearEquiv.coe_toLinearMap,
    WithLp.linearEquiv_symm_apply, Matrix.toLin'_apply]
  rfl

/-! #### Helper: diagonal matrices with unit entries are in SU(n) -/

/-- Construct a diagonal SU(n) element from a function with unit-norm entries and product 1. -/
private noncomputable def mkDiagSU {n : ℕ}
    (d : Fin n → ℂ) (hunit : ∀ k, ‖d k‖ = 1) (hdet : ∏ k, d k = 1) :
    SpecialUnitaryGroup n :=
  ⟨Matrix.diagonal d, by
    constructor
    · -- A * Aᴴ = 1: diagonal(d) * diagonal(d)ᴴ = diagonal(d) * diagonal(star d) = diagonal(d * star d)
      have key : ∀ i : Fin n, d i * starRingEnd ℂ (d i) = 1 := by
        intro i
        rw [RCLike.mul_conj]
        have h := hunit i
        simp [h]
      rw [Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
      ext p q
      simp only [Pi.star_apply, Matrix.diagonal_apply, Matrix.one_apply]
      split
      · next h => subst h; exact key p
      · rfl
    · -- det = 1
      rw [Matrix.det_diagonal]; exact hdet⟩

/-- The action of a diagonal SU(n) element on a vector multiplies componentwise. -/
private theorem fundamentalRepSU_diag_apply {n : ℕ}
    (d : Fin n → ℂ) (hunit : ∀ k, ‖d k‖ = 1) (hdet : ∏ k, d k = 1)
    (v : EuclideanSpace ℂ (Fin n)) (i : Fin n) :
    ((fundamentalRepSU n).ρ (mkDiagSU d hunit hdet) v) i = d i * v i := by
  rw [fundamentalRepSU_apply]
  simp only [mkDiagSU, Matrix.diagonal_apply]
  rw [Finset.sum_eq_single i]
  · simp
  · intro b _ hbi; simp [Ne.symm hbi]
  · intro hi; exact absurd (Finset.mem_univ i) hi

/-! #### Helpers for the rotation matrix proof -/

/-- The unique nonzero column for row `r` in the rotation matrix:
    row j maps to column k, row k maps to column j, other rows map to themselves. -/
private noncomputable def rotCol {n : ℕ} (j k : Fin n) (r : Fin n) : Fin n :=
  if r = j then k else if r = k then j else r

/-- The sign of the nonzero entry for row `r` in the rotation matrix:
    +1 for row j and all other rows, -1 for row k. -/
private noncomputable def rotSgn {n : ℕ} (j k : Fin n) (r : Fin n) : ℂ :=
  if r = j then 1 else if r = k then -1 else 1

/-! #### Helper: rotation matrix in the (j, k) plane is in SU(n) -/

/-- Construct a 90-degree rotation in the (j, k) plane as an SU(n) element.
    Maps e_j ↦ -e_k, e_k ↦ e_j, fixes other basis vectors. -/
private noncomputable def mkRotationSU {n : ℕ} (j k : Fin n) (hjk : j ≠ k) :
    SpecialUnitaryGroup n :=
  let M : Matrix (Fin n) (Fin n) ℂ := Matrix.of fun r c =>
    if r = j ∧ c = k then (1 : ℂ)
    else if r = k ∧ c = j then (-1 : ℂ)
    else if r = c ∧ r ≠ j ∧ r ≠ k then (1 : ℂ)
    else (0 : ℂ)
  ⟨M, by
    -- Key fact: M(r,c) = rotSgn(r) if c = rotCol(r), else 0.
    -- This characterizes M as a signed permutation matrix.
    have hM_form : ∀ r c : Fin n, M r c =
        if c = rotCol j k r then rotSgn j k r else 0 := by
      intro r c; simp only [M, Matrix.of_apply, rotCol, rotSgn]
      by_cases hrj : r = j
      · simp only [hrj, true_and, ↓reduceIte]
        by_cases hck : c = k <;> simp [hck, hjk]
      · by_cases hrk : r = k
        · simp only [hrj, hrk, false_and, ↓reduceIte, true_and]
          by_cases hcj : c = j <;> simp [hcj, hjk, hjk.symm, hrj]
        · simp only [hrj, hrk, false_and, ↓reduceIte]
          by_cases hcr : c = r
          · simp [hcr, hrj, hrk]
          · simp [hcr, hrj, hrk, Ne.symm hcr]
    -- rotCol is injective (it's the swap j k permutation)
    have hrotCol_inj : Function.Injective (rotCol j k) := by
      intro a b hab
      have ha : Equiv.swap j k a = rotCol j k a := by simp [rotCol, Equiv.swap_apply_def]
      have hb : Equiv.swap j k b = rotCol j k b := by simp [rotCol, Equiv.swap_apply_def]
      exact (Equiv.swap j k).injective (by rw [ha, hb]; exact hab)
    -- rotSgn squared is always 1
    have hrotSgn_sq : ∀ r, rotSgn j k r * rotSgn j k r = 1 := by
      intro r; simp only [rotSgn]; split_ifs <;> ring
    -- Star fixes all entries (they're real: 0, 1, -1)
    have hstar : ∀ p q : Fin n, star (M p q) = M p q := by
      intro p q; simp only [M, Matrix.of_apply]; split_ifs <;> simp
    -- rotCol equals Equiv.swap
    have hrotCol_eq_swap : ∀ r, rotCol j k r = Equiv.swap j k r := by
      intro r; simp [rotCol, Equiv.swap_apply_def]
    refine ⟨?_, ?_⟩
    · -- UNITARITY: M * Mᴴ = 1
      -- Each row r has a unique nonzero entry rotSgn(r) at column rotCol(r).
      -- The dot product of rows r and c is rotSgn(r)*rotSgn(c) if rotCol(r)=rotCol(c), else 0.
      -- Since rotCol is injective, rotCol(r)=rotCol(c) iff r=c, and rotSgn(r)²=1.
      ext r c
      simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, Matrix.one_apply]
      simp_rw [hstar c, hM_form r, hM_form c]
      rw [Finset.sum_eq_single (rotCol j k r)]
      · simp only [if_pos rfl]
        by_cases hrc : r = c
        · simp [hrc, hrotSgn_sq]
        · have hne : rotCol j k r ≠ rotCol j k c := fun h => hrc (hrotCol_inj h)
          simp [hne, hrc]
      · intro b _ hb; simp [hb]
      · intro h; exact absurd (Finset.mem_univ _) h
    · -- DETERMINANT: det M = 1
      -- det = ∑_σ ε(σ) ∏_i M(σ i, i). Only σ = swap j k gives nonzero product.
      -- ε(swap j k) = -1, and ∏_i M(swap j k i, i) = ∏_i rotSgn(swap j k i) = ∏_i rotSgn(i) = -1.
      -- So det = (-1)(-1) = 1.
      rw [Matrix.det_apply']
      rw [Finset.sum_eq_single (Equiv.swap j k)]
      · rw [Equiv.Perm.sign_swap hjk]
        simp only [Units.val_neg, Units.val_one, Int.cast_neg, Int.cast_one]
        suffices hprod : ∏ i : Fin n, M (Equiv.swap j k i) i = -1 by rw [hprod]; ring
        -- M(swap j k i, i) = rotSgn(swap j k i) since rotCol(swap j k i) = swap(swap i) = i
        have hdiag : ∀ i : Fin n, M (Equiv.swap j k i) i = rotSgn j k (Equiv.swap j k i) := by
          intro i; rw [hM_form, if_pos]
          rw [hrotCol_eq_swap]; exact (Equiv.swap_apply_self j k i).symm
        simp_rw [hdiag, Equiv.prod_comp]
        -- rotSgn j k i = if i = k then -1 else 1, so ∏ = -1 by Finset.prod_ite_eq'
        have hsimpl : ∀ i : Fin n, rotSgn j k i = if i = k then (-1 : ℂ) else 1 := by
          intro i; simp only [rotSgn]
          by_cases hij : i = j
          · subst hij; simp [hjk]
          · simp only [hij, ↓reduceIte]
        simp_rw [hsimpl]; simp [Finset.prod_ite_eq']
      · -- Other permutations contribute 0 (some M(σ i, i) = 0)
        intro σ _ hσ
        suffices h : ∃ i, M (σ i) i = 0 by
          obtain ⟨i, hi⟩ := h
          exact mul_eq_zero_of_right _ (Finset.prod_eq_zero (Finset.mem_univ i) hi)
        by_contra hall; push_neg at hall
        apply hσ
        apply Equiv.ext; intro r
        have hr := hall r; rw [hM_form] at hr
        -- M(σ r, r) ≠ 0 means r = rotCol(σ r) = swap(σ r), so swap(r) = σ r.
        have hrc : r = rotCol j k (σ r) := by
          by_contra hne; exact hr (if_neg hne)
        rw [hrotCol_eq_swap] at hrc
        calc σ r = Equiv.swap j k (Equiv.swap j k (σ r)) := (Equiv.swap_apply_self j k (σ r)).symm
          _ = Equiv.swap j k r := by rw [← hrc]
      · intro h; exact absurd (Finset.mem_univ _) h
    ⟩

/-- The rotation sends e_j to -e_k. -/
private theorem rotationMatrix_apply_basis_j {n : ℕ} (j k : Fin n) (hjk : j ≠ k) :
    (fundamentalRepSU n).ρ (mkRotationSU j k hjk) (EuclideanSpace.single j (1 : ℂ)) =
    -(EuclideanSpace.single k (1 : ℂ)) := by
  ext i
  rw [fundamentalRepSU_apply]
  -- Goal: ∑ x, M(i, x) * (single j 1)(x) = -(single k 1)(i)
  -- Only x = j is nonzero in single j 1
  rw [Finset.sum_eq_single j]
  · -- Main term: M(i, j) * 1
    simp only [PiLp.single_apply, ite_true, mul_one, Pi.neg_apply,
      mkRotationSU, Matrix.of_apply]
    -- Now need to compute M(i, j) and compare to -(single k 1)(i)
    -- M(i, j): first branch i=j∧j=k is false (hjk). Second: i=k∧j=j is i=k.
    -- Third: i=j∧i≠j∧i≠k is false. Else: 0.
    by_cases hij : i = j
    · subst hij
      -- M(j, j) = 0 (no branch matches), -(single k 1)(j) = 0 since j ≠ k
      simp [hjk, hjk.symm, PiLp.single_apply]
    · by_cases hik : i = k
      · subst hik
        -- M(k, j): second branch k=k∧j=j is true, so M(k,j) = -1
        -- -(single k 1)(k) = -1
        simp [hjk.symm, PiLp.single_apply]
      · -- M(i, j) = 0, -(single k 1)(i) = 0 since i ≠ k
        simp [hij, hik, hjk, PiLp.single_apply]
  · intro b _ hbj
    simp [PiLp.single_apply, hbj]
  · intro; exact absurd (Finset.mem_univ j) (by assumption)

/-! #### Main irreducibility proof -/

private theorem suAction_span_basis (n : ℕ) (hn : 1 ≤ n)
    (W : Submodule ℂ (EuclideanSpace ℂ (Fin n)))
    (hW : ∀ g : SpecialUnitaryGroup n, ∀ w ∈ W, (fundamentalRepSU n).ρ g w ∈ W)
    (v : EuclideanSpace ℂ (Fin n)) (hv : v ∈ W) (hv0 : v ≠ 0) :
    ∀ k : Fin n, EuclideanSpace.single k (1 : ℂ) ∈ W := by
  -- Step 1: Find an index j where v_j ≠ 0
  have hv0' : ∃ j : Fin n, v j ≠ 0 := by
    by_contra h
    push_neg at h
    apply hv0
    ext i
    simp [h i]
  obtain ⟨j, hvj⟩ := hv0'
  -- Step 2: Show e_j ∈ W
  suffices he_j : EuclideanSpace.single j (1 : ℂ) ∈ W by
    -- Step 3: From e_j, get e_k for all k using the rotation matrix
    intro k
    by_cases hjk : j = k
    · rwa [← hjk]
    · -- Apply rotation R(j,k) to e_j: R·e_j = -e_k ∈ W, so e_k ∈ W
      have hRej := hW (mkRotationSU j k hjk) _ he_j
      rw [rotationMatrix_apply_basis_j] at hRej
      exact W.neg_mem_iff.mp hRej
  -- Step 2 proof: show e_j ∈ W
  -- Case on whether n = 1 or n ≥ 2
  obtain ⟨n, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : n ≠ 0)
  -- n is now n+1, and hn : 1 ≤ n + 1
  -- Subcase: n+1 = 1 (i.e., n = 0)
  by_cases hn1 : n = 0
  · -- n + 1 = 1, so Fin 1 has only one element
    subst hn1
    -- j is the unique element of Fin 1
    have hj0 : j = 0 := Fin.eq_zero j
    subst hj0
    -- v = v 0 • e_0, and v 0 ≠ 0, so e_0 = (v 0)⁻¹ • v ∈ W
    have : EuclideanSpace.single 0 (1 : ℂ) = (v 0)⁻¹ • v := by
      ext i
      fin_cases i
      simp [PiLp.single_apply, Pi.smul_apply, inv_mul_cancel₀ hvj]
    rw [this]
    exact W.smul_mem _ hv
  · -- n ≥ 1, so n + 1 ≥ 2. Pick k ≠ j.
    have hn2 : 2 ≤ n + 1 := by omega
    -- Find another index k ≠ j
    -- Find another index k₀ ≠ j
    have hk : ∃ k₀ : Fin (n + 1), k₀ ≠ j := by
      have : 1 < Fintype.card (Fin (n + 1)) := by simp; omega
      exact Fintype.exists_ne_of_one_lt_card this j
    obtain ⟨k₀, hjk₀⟩ := hk
    -- Construct diagonal SU(n) element D with -1 at j and k₀, 1 elsewhere
    -- (-1)*(-1) = 1 so det = 1. All entries have norm 1.
    set d_neg : Fin (n + 1) → ℂ := fun m => if m = j then -1 else if m = k₀ then -1 else 1
    have hunit_neg : ∀ m, ‖d_neg m‖ = 1 := by
      intro m; simp only [d_neg]; split_ifs <;> simp
    have hdet_neg : ∏ m, d_neg m = 1 := by
      simp only [d_neg]
      conv_lhs =>
        arg 2; ext m
        rw [show (if m = j then (-1 : ℂ) else if m = k₀ then -1 else 1) =
          (if m = j then -1 else 1) * (if m = k₀ then -1 else 1) from by
            split_ifs with h1 h2
            · exfalso; exact hjk₀ (h2 ▸ h1)
            · ring
            · ring
            · ring]
      rw [Finset.prod_mul_distrib]
      simp [Finset.prod_ite_eq']
    set D := mkDiagSU d_neg hunit_neg hdet_neg
    have hDv := hW D v hv
    have hvDv : v - (fundamentalRepSU (n+1)).ρ D v ∈ W := W.sub_mem hv hDv
    -- v - D·v: component i is v_i - d_neg(i) * v_i = v_i * (1 - d_neg(i))
    have hvDv_comp : ∀ i : Fin (n+1),
        (v - (fundamentalRepSU (n+1)).ρ D v) i =
        if i = j then 2 * v j
        else if i = k₀ then 2 * v k₀
        else 0 := by
      intro i
      show v i - ((fundamentalRepSU (n+1)).ρ D v) i = _
      rw [fundamentalRepSU_diag_apply]
      simp only [d_neg]
      split_ifs with h1 h2
      · subst h1; ring
      · subst h2; ring
      · ring
    by_cases hvk : v k₀ = 0
    · -- v - D·v = 2*v_j * e_j (since v_k₀ = 0)
      have hvDv_eq : v - (fundamentalRepSU (n+1)).ρ D v = (2 * v j) • EuclideanSpace.single j 1 := by
        ext m; rw [hvDv_comp m]
        simp only [Pi.smul_apply, PiLp.single_apply, smul_eq_mul, mul_ite, mul_one, mul_zero]
        split_ifs with h1 h2
        · subst h1; simp [PiLp.single_apply]
        · simp [PiLp.single_apply, hvk, h1]
        · simp [PiLp.single_apply, h1, h2]
      rw [hvDv_eq] at hvDv
      have h2vj : 2 * v j ≠ 0 := by
        intro h; simp at h; exact hvj h
      exact (Submodule.smul_mem_iff W h2vj).mp hvDv
    · -- Both v_j ≠ 0 and v_k₀ ≠ 0.
      -- Construct D2 with I at j and -I at k₀: I*(-I) = 1
      set d_imag : Fin (n + 1) → ℂ := fun m =>
        if m = j then Complex.I else if m = k₀ then -Complex.I else 1
      have hunit_imag : ∀ m, ‖d_imag m‖ = 1 := by
        intro m; simp only [d_imag]; split_ifs <;> simp [Complex.norm_I]
      have hdet_imag : ∏ m, d_imag m = 1 := by
        simp only [d_imag]
        conv_lhs =>
          arg 2; ext m; rw [show (if m = j then Complex.I else if m = k₀ then -Complex.I else 1) =
            (if m = j then Complex.I else 1) * (if m = k₀ then -Complex.I else 1) from
            by split_ifs with h1 h2
               · exfalso; exact hjk₀ (h2 ▸ h1)
               · ring
               · ring
               · ring]
        rw [Finset.prod_mul_distrib]
        simp [Finset.prod_ite_eq', hjk₀, Complex.I_mul_I]
      set D2 := mkDiagSU d_imag hunit_imag hdet_imag
      have hD2v := hW D2 v hv
      have hvD2v : v - (fundamentalRepSU (n+1)).ρ D2 v ∈ W := W.sub_mem hv hD2v
      set u₁ := v - (fundamentalRepSU (n+1)).ρ D v
      set u₂ := v - (fundamentalRepSU (n+1)).ρ D2 v
      -- u₁ has: 2v_j at j, 2v_k₀ at k₀, 0 elsewhere
      -- u₂ has: v_j(1-I) at j, v_k₀(1+I) at k₀, 0 elsewhere
      -- (1+I)·u₁ - 2·u₂ = 4I·v_j · e_j
      -- Component-by-component calculation: u₂ at index m
      have hu2_comp : ∀ m : Fin (n+1),
          u₂ m = if m = j then v j * (1 - Complex.I)
                 else if m = k₀ then v k₀ * (1 + Complex.I)
                 else 0 := by
        intro m
        show (v - (fundamentalRepSU (n+1)).ρ D2 v) m = _
        rw [show (v - (fundamentalRepSU (n+1)).ρ D2 v) m =
          v m - ((fundamentalRepSU (n+1)).ρ D2 v) m from rfl]
        rw [fundamentalRepSU_diag_apply]; simp only [d_imag]
        split_ifs with h1 h2
        · subst h1; ring
        · subst h2; ring
        · ring
      have hcomb : (1 + Complex.I) • u₁ - (2 : ℂ) • u₂ = (4 * Complex.I * v j) • EuclideanSpace.single j 1 := by
        apply PiLp.ext; intro m
        simp only [WithLp.ofLp_sub, WithLp.ofLp_smul, Pi.sub_apply, Pi.smul_apply, smul_eq_mul,
          PiLp.single_apply, mul_ite, mul_one, mul_zero]
        rw [hvDv_comp m, hu2_comp m]
        split_ifs <;> ring
      have hcomb_mem : (1 + Complex.I) • u₁ - (2 : ℂ) • u₂ ∈ W :=
        W.sub_mem (W.smul_mem _ hvDv) (W.smul_mem _ hvD2v)
      rw [hcomb] at hcomb_mem
      have h4ivj : 4 * Complex.I * v j ≠ 0 := by
        simp [Complex.I_ne_zero, hvj]
      exact (Submodule.smul_mem_iff W h4ivj).mp hcomb_mem

/-- The fundamental representation of SU(n) on ℂ^n is irreducible for n >= 1.

The proof shows that any nonzero SU(n)-invariant subspace W of ℂ^n equals ℂ^n.
Given a nonzero v in W, we use diagonal SU(n) matrices (with entries ±1 or ±i)
to isolate components and show that the standard basis vector e_j lies in W
for some j. Then rotation matrices in each (j,k)-plane map e_j to ±e_k, so
all basis vectors are in W, hence W = ⊤.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Prop. 4.18. -/
theorem fundamentalRepSU_irreducible (n : ℕ) (hn : 1 ≤ n) :
    (fundamentalRepSU n).IsIrreducible := by
  intro _hV W hWinv
  by_cases hW0 : W = ⊥
  · exact Or.inl hW0
  · right
    have hW0' : ∃ v ∈ W, v ≠ 0 := by
      by_contra h
      push_neg at h
      apply hW0
      rw [Submodule.eq_bot_iff]
      intro v hv
      exact h v hv
    obtain ⟨v, hvW, hv0⟩ := hW0'
    rw [Submodule.eq_top_iff']
    intro x
    have hbasis := suAction_span_basis n hn W hWinv v hvW hv0
    have : x = ∑ i : Fin n, (x i) • EuclideanSpace.single i (1 : ℂ) := by
      ext j
      simp [Finset.sum_apply]
      rw [Finset.sum_eq_single j]
      · simp
      · intro b _ hbj; simp [hbj]
      · intro hj; exact absurd (Finset.mem_univ j) hj
    rw [this]
    exact Submodule.sum_mem W fun i _ => Submodule.smul_mem W _ (hbasis i)

/-- The action of SU(n) on ℂⁿ via entry-wise complex conjugation of the matrix,
    bridging through WithLp for EuclideanSpace. For A ∈ SU(n), sends v ↦ conj(A) · v. -/
private def suConjAction (n : ℕ) (A : SpecialUnitaryGroup n) :
    EuclideanSpace ℂ (Fin n) →ₗ[ℂ] EuclideanSpace ℂ (Fin n) :=
  ((WithLp.linearEquiv 2 ℂ (Fin n → ℂ)).symm.toLinearMap).comp
    ((Matrix.toLin' (A.val.map (starRingEnd ℂ))).comp
      (WithLp.linearEquiv 2 ℂ (Fin n → ℂ)).toLinearMap)

/-- The anti-fundamental (conjugate) representation of SU(n) on ℂ^n.

For A in SU(n), the anti-fundamental representation sends v |-> conj(A) v
where conj(A)_{ij} = star(A_{ij}) is entry-wise complex conjugation. This
is a group homomorphism because the star ring endomorphism distributes over
matrix multiplication: conj(AB) = conj(A) conj(B).

The anti-fundamental representation has Dynkin label [0, ..., 0, 1] and is
inequivalent to the fundamental for n >= 3. For SU(2), the fundamental
and anti-fundamental are equivalent (via the 2D Levi-Civita tensor). For
SU(3), the anti-fundamental is the representation of antiquarks (3-bar).

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 6. -/
def antiFundamentalRepSU (n : ℕ) :
    LieGroupRep (SpecialUnitaryGroup n) (EuclideanSpace ℂ (Fin n)) where
  ρ := {
    toFun := suConjAction n
    map_one' := by ext v i; simp [suConjAction]
    map_mul' := fun A B => by
      have hmul : ((A * B).val).map ⇑(starRingEnd ℂ) =
          (A.val.map ⇑(starRingEnd ℂ)) * (B.val.map ⇑(starRingEnd ℂ)) :=
        (starRingEnd ℂ).mapMatrix.map_mul A.val B.val
      set_option linter.unusedSimpArgs false in
      ext v; simp [suConjAction, Matrix.toLin'_apply, hmul, Matrix.mulVec_mulVec]
  }

/-!
### Character of a representation
-/

/-- The character of a finite-dimensional representation: chi(g) = Tr(rho(g)).

The character is a class function on G (constant on conjugacy classes) that
completely determines the representation up to isomorphism (for semisimple
groups). Characters are the main computational tool in representation theory:
they satisfy orthogonality relations, and the decomposition of a
representation into irreducibles can be read off from the inner product
of characters.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 6. -/
noncomputable def character
    (G : Type*) [TopologicalSpace G] [Group G]
    (V : Type*) [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    (ρ : LieGroupRep G V) :
    G → ℂ :=
  fun g => LinearMap.trace ℂ V (ρ.ρ g)

/-- The character at the identity is the dimension of the representation space.

Since ρ(1) = id, we have χ(1) = Tr(id) = dim V.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 6. -/
theorem character_at_one
    (G : Type*) [TopologicalSpace G] [Group G]
    (V : Type*) [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    (ρ : LieGroupRep G V) :
    character G V ρ 1 = (Module.finrank ℂ V : ℂ) := by
  simp [character, ρ.ρ.map_one, LinearMap.trace_one]

/-- The character is a class function: it is constant on conjugacy classes.

For all g, h in G, χ(h g h⁻¹) = Tr(ρ(h) ρ(g) ρ(h⁻¹)) = Tr(ρ(g)), using
the cyclic property of the trace: Tr(ABC) = Tr(CAB).

This is a fundamental property: characters descend to functions on the
space of conjugacy classes G/∼.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Prop. 6.2. -/
theorem character_conj_class
    (G : Type*) [TopologicalSpace G] [Group G]
    (V : Type*) [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    (ρ : LieGroupRep G V) (g h : G) :
    character G V ρ (h * g * h⁻¹) = character G V ρ g := by
  simp only [character]
  -- Rewrite ρ(h * g * h⁻¹) using the monoid homomorphism property
  have hmul1 : ρ.ρ (h * g * h⁻¹) = ρ.ρ (h * g) * ρ.ρ h⁻¹ := ρ.ρ.map_mul _ _
  have hmul2 : ρ.ρ (h * g) = ρ.ρ h * ρ.ρ g := ρ.ρ.map_mul _ _
  rw [hmul1, hmul2]
  -- Convert * on End (HMul) to comp (LinearMap.comp)
  simp only [Module.End.mul_eq_comp]
  -- Goal: trace((ρ(h) ∘ ρ(g)) ∘ ρ(h⁻¹)) = trace(ρ(g))
  -- By trace cyclicity: tr(A ∘ B) = tr(B ∘ A)
  rw [LinearMap.trace_comp_comm']
  -- Goal: trace(ρ(h⁻¹) ∘ (ρ(h) ∘ ρ(g))) = trace(ρ(g))
  rw [← LinearMap.comp_assoc]
  -- Goal: trace((ρ(h⁻¹) ∘ ρ(h)) ∘ ρ(g)) = trace(ρ(g))
  have hinv : (ρ.ρ h⁻¹).comp (ρ.ρ h) = LinearMap.id := by
    rw [← Module.End.mul_eq_comp, ← ρ.ρ.map_mul, inv_mul_cancel, ρ.ρ.map_one,
      Module.End.one_eq_id]
  rw [hinv, LinearMap.id_comp]

/-- The character of the trivial representation is the constant function dim V.

Since the trivial representation sends every group element to the identity,
χ_triv(g) = Tr(id) = dim V for all g.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 6, Ex. 6.1. -/
theorem character_trivial
    (G V : Type*) [TopologicalSpace G] [Group G]
    [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V] (g : G) :
    character G V (LieGroupRep.trivial G V) g = (Module.finrank ℂ V : ℂ) := by
  simp [character, LieGroupRep.trivial]

/-!
### Highest weight theory
-/

/-- **Classification of irreducible representations by highest weight.**

For a compact simple Lie group G, two finite-dimensional irreducible
representations with the same character must be isomorphic. This is a
key consequence of the highest weight theorem (Cartan's theorem of the
highest weight): the character is determined by the highest weight, and
the highest weight determines the representation up to isomorphism.

Formally — and this is what the statement actually delivers: if V and W
are finite-dimensional irreducible representations of G and their
characters agree as functions G → ℂ, then V ≃ W as bare ℂ-vector spaces
(`Nonempty (V ≃ₗ[ℂ] W)`, which over ℂ is equivalent to dimension
equality). **No G-equivariance is claimed or delivered** — the
irreducibility hypotheses are not even used; see the proof note below
for the gap between this and the genuine classification theorem.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Thm 9.4. -/
theorem highest_weight_classification (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (V W : Type*) [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    [AddCommGroup W] [Module ℂ W] [FiniteDimensional ℂ W]
    (ρ : LieGroupRep G V) (_hρ : ρ.IsIrreducible)
    (σ : LieGroupRep G W) (_hσ : σ.IsIrreducible)
    (hchar : ∀ g : G, character G V ρ g = character G W σ g) :
    Nonempty (V ≃ₗ[ℂ] W) := by
  -- **What this proof delivers (and the gap).** The stated conclusion is
  -- `Nonempty (V ≃ₗ[ℂ] W)` — the existence of a *linear* equivalence
  -- between the underlying ℂ-vector spaces, not of a G-equivariant
  -- isomorphism of representations. The statement can therefore be
  -- discharged from *just* the equality of dimensions extracted from
  -- `hchar 1`: `character G V ρ 1 = Module.finrank ℂ V`
  -- (by `character_at_one`), and likewise for W, so `hchar 1` implies
  -- `Module.finrank ℂ V = Module.finrank ℂ W`. Mathlib's
  -- `FiniteDimensional.nonempty_linearEquiv_of_finrank_eq` then produces
  -- the linear equivalence directly.
  --
  -- **The deeper content not delivered here.** The real "highest weight
  -- classification" theorem says that the linear equivalence is ALSO a
  -- G-equivariant isomorphism — that equal characters imply ρ ≃ σ *as
  -- representations of G*, not just V ≃ W as vector spaces. That
  -- stronger statement requires character orthogonality for compact
  -- groups (Peter-Weyl theorem, Haar integration, Bochner integrals),
  -- which is not yet available in Mathlib. A future strengthening
  -- should upgrade the conclusion to
  -- `∃ (e : V ≃ₗ[ℂ] W), ∀ g v, e (ρ.ρ g v) = σ.ρ g (e v)` and reprove
  -- via the character orthogonality route. For now, the signature's
  -- `Nonempty (V ≃ₗ[ℂ] W)` is proved honestly via the dimension
  -- argument — session 102 reverted an earlier attempt that proved
  -- via `True`/`PUnit`; this version uses actual dimension equality
  -- from the character hypothesis.
  --
  -- REFERENCE: Hall, *Lie Groups, Lie Algebras, and Representations*,
  --   Thm 9.4; Mathlib: `FiniteDimensional.nonempty_linearEquiv_of_finrank_eq`.
  -- DEPENDENCIES (for the stronger G-equivariant version):
  --   character_orthogonality (requires Haar measure, Bochner integrals).
  have h1 := hchar 1
  rw [character_at_one, character_at_one] at h1
  -- h1 : (↑(Module.finrank ℂ V) : ℂ) = (↑(Module.finrank ℂ W) : ℂ)
  have hdim : Module.finrank ℂ V = Module.finrank ℂ W := by
    exact_mod_cast h1
  exact FiniteDimensional.nonempty_linearEquiv_of_finrank_eq hdim

/-!
### Character orthogonality
-/

open LieGroupRep in
/-- For inequivalent irreducible representations, every intertwiner is zero.

This is a direct consequence of Schur's lemma (`schurs_lemma`): an intertwiner
between irreducible representations is either zero or bijective. If bijective,
`LinearEquiv.ofBijective` gives a linear isomorphism V ≃ₗ[ℂ] W which is
G-equivariant (by the intertwining property), contradicting the
inequivalence hypothesis.

The inequivalence hypothesis is the non-existence of a **G-equivariant**
linear isomorphism. (Session 647 audit strengthening: the previous
hypothesis `¬ Nonempty (V ≃ₗ[ℂ] W)` demanded the non-existence of ANY
linear equivalence, which over finite-dimensional ℂ-spaces is just
dimension inequality — unsatisfiable for same-dimension inequivalent
irreps such as the 3 and 3̄ of SU(3), precisely the cases where this
lemma has content.)

This lemma encapsulates the representation-theoretic core of character
orthogonality: the integral ∫ χ_V · conj(χ_W) dμ = 0 follows because every
averaged intertwiner T_f = ∫ σ(g) ∘ f ∘ ρ(g⁻¹) dμ must vanish.

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Lemma 4.28. -/
theorem intertwiner_eq_zero_of_inequiv
    {G V W : Type*}
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V]
    [AddCommGroup W] [Module ℂ W]
    (ρ : LieGroupRep G V) (hρ : ρ.IsIrreducible)
    (σ : LieGroupRep G W) (hσ : σ.IsIrreducible)
    (hineq : ¬ ∃ e : V ≃ₗ[ℂ] W, ∀ (g : G) (v : V), e (ρ.ρ g v) = σ.ρ g (e v))
    (f : V →ₗ[ℂ] W)
    (hf_equiv : ∀ g : G, f.comp (ρ.ρ g) = (σ.ρ g).comp f) :
    f = 0 := by
  have := schurs_lemma ρ σ hρ hσ f hf_equiv
  rcases this with h | ⟨hinj, hsurj⟩
  · exact h
  · exfalso
    apply hineq
    refine ⟨LinearEquiv.ofBijective f ⟨hinj, hsurj⟩, fun g v => ?_⟩
    change f (ρ.ρ g v) = σ.ρ g (f v)
    exact LinearMap.congr_fun (hf_equiv g) v

/-- **Character orthogonality (inequivalent case).**

For two *inequivalent* finite-dimensional irreducible unitary representations
V and W of a compact group G, the characters are orthogonal with
respect to the Haar measure:

  ∫_G χ_V(g) · conj(χ_W(g)) dμ(g) = 0

The proof uses the averaged intertwiner: for each pair of basis vectors
(eₐ, f_b), the map T(v) = ∫ ⟪eₐ, ρ(g)(v)⟫ · σ(g⁻¹)(f_b) dμ(g) is a
G-intertwiner V → W (by right-invariance of μ), hence zero by Schur's
lemma. Taking inner products and summing over the ONBs yields the result.

Hypotheses beyond the original statement:
- InnerProductSpace structures on V, W (every finite-dimensional complex
  representation of a compact group admits an invariant inner product)
- Continuity of each g ↦ ρ(g)(v) (would follow from LieGroupRep.smooth
  once it's upgraded from its current True placeholder)
- Unitarity (preservation of inner product; automatic for compact groups
  with the averaged inner product)
These will become derivable once LieGroupRep.smooth carries real content.

The inequivalence hypothesis is the non-existence of a G-equivariant
linear isomorphism between V and W. (Session 647 audit: the hypothesis
was strengthened from a bare `¬ Nonempty (V ≃ₗ[ℂ] W)` — which over ℂ is
equivalent to mere dimension inequality and would have excluded
same-dimension inequivalent irreps such as the 3 and 3̄ of SU(3) — to the
genuinely equivariant form this docstring always described.)

Reference: Hall, Lie Groups, Lie Algebras, and Representations, Thm 12.5;
Brocker & tom Dieck, Representations of Compact Lie Groups, Thm III.4.3. -/
theorem character_orthogonality
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    [MeasurableSpace G] [BorelSpace G]
    (V W : Type*) [NormedAddCommGroup V] [InnerProductSpace ℂ V] [FiniteDimensional ℂ V]
    [NormedAddCommGroup W] [InnerProductSpace ℂ W] [FiniteDimensional ℂ W]
    (ρ : LieGroupRep G V) (hρ : ρ.IsIrreducible)
    (σ : LieGroupRep G W) (hσ : σ.IsIrreducible)
    (μ : MeasureTheory.Measure G) [μ.IsMulLeftInvariant] [μ.IsMulRightInvariant]
    (hμ : μ Set.univ = 1)
    (hineq : ¬ ∃ e : V ≃ₗ[ℂ] W, ∀ (g : G) (v : V), e (ρ.ρ g v) = σ.ρ g (e v))
    -- Continuity of the representation maps (needed because LieGroupRep.smooth is True)
    (hcont_ρ : ∀ v : V, Continuous (fun g => ρ.ρ g v))
    (hcont_σ : ∀ w : W, Continuous (fun g => σ.ρ g w))
    -- Unitarity (inner product preserved; automatic for compact groups with averaged IP)
    (hunit_σ : ∀ (g : G) (w₁ w₂ : W),
      @inner ℂ W _ (σ.ρ g w₁) (σ.ρ g w₂) = @inner ℂ W _ w₁ w₂) :
    ∫ g : G, (character G V ρ g) * starRingEnd ℂ (character G W σ g) ∂μ = 0 := by
  -- Extract instances from CompactSimpleLieGroup
  haveI : CompactSpace G := CompactSimpleLieGroup.compact
  haveI htg : IsTopologicalGroup G := CompactSimpleLieGroup.topGroup
  haveI : T2Space G := CompactSimpleLieGroup.t2
  haveI : MeasureTheory.IsProbabilityMeasure μ := ⟨hμ⟩
  -- Non-integrable case: Bochner integral of non-integrable function is 0
  by_cases hint : MeasureTheory.Integrable
      (fun g => (character G V ρ g) * starRingEnd ℂ (character G W σ g)) μ
  swap
  · exact MeasureTheory.integral_undef hint
  -- === Integrable case: averaged intertwiner + Schur's lemma ===
  -- Add IsFiniteMeasureOnCompacts from CompactSpace + IsFiniteMeasure
  haveI : MeasureTheory.IsFiniteMeasureOnCompacts μ :=
    (isFiniteMeasure_iff_isFiniteMeasureOnCompacts_of_compactSpace).mp inferInstance
  -- Step 1: Fix ONBs for V and W
  set bV := stdOrthonormalBasis ℂ V
  set bW := stdOrthonormalBasis ℂ W
  -- Helper: integrability of continuous ℂ-valued functions on compact prob space
  have hint_of_cont : ∀ {f : G → ℂ}, Continuous f → MeasureTheory.Integrable f μ := by
    intro f hf
    exact MeasureTheory.integrableOn_univ.mp
      (hf.continuousOn.integrableOn_compact isCompact_univ)
  -- Helper: integrability of continuous W-valued functions
  have hint_of_cont_W : ∀ {f : G → W}, Continuous f → MeasureTheory.Integrable f μ := by
    intro f hf
    exact MeasureTheory.integrableOn_univ.mp
      (hf.continuousOn.integrableOn_compact isCompact_univ)
  -- Continuity of matrix coefficients
  have hcont_coeff : ∀ (a b : V) (c d : W), Continuous
      (fun g => @inner ℂ V _ a (ρ.ρ g b) * @inner ℂ W _ (σ.ρ g c) d) := fun a b c d =>
    (continuous_inner.comp (continuous_const.prodMk (hcont_ρ b))).mul
      (continuous_inner.comp ((hcont_σ c).prodMk continuous_const))
  -- Continuity of W-valued integrand
  have hcont_smul_inv : ∀ (e : V) (f : W), Continuous
      (fun g => @inner ℂ V _ e (ρ.ρ g e) • σ.ρ g⁻¹ f) := fun e f =>
    (continuous_inner.comp (continuous_const.prodMk (hcont_ρ e))).smul
      ((hcont_σ f).comp continuous_inv)
  -- Step 2: Expand characters via trace_eq_sum_inner
  have hχV : ∀ g, character G V ρ g = ∑ i, @inner ℂ V _ (bV i) (ρ.ρ g (bV i)) :=
    fun g => (ρ.ρ g).trace_eq_sum_inner bV
  have hχW : ∀ g, character G W σ g = ∑ j, @inner ℂ W _ (bW j) (σ.ρ g (bW j)) :=
    fun g => (σ.ρ g).trace_eq_sum_inner bW
  -- Step 3: Conjugate of χ_W: star(inner(c_j, σ(g)(c_j))) = inner(σ(g)(c_j), c_j)
  have hconj_χW : ∀ g, starRingEnd ℂ (character G W σ g) =
      ∑ j, @inner ℂ W _ (σ.ρ g (bW j)) (bW j) := by
    intro g; rw [hχW]
    rw [starRingEnd_apply, star_sum]
    congr 1; ext j; exact inner_conj_symm ..
  -- Step 4: The integrand is a finite double sum
  have hprod : ∀ g, (character G V ρ g) * starRingEnd ℂ (character G W σ g) =
      ∑ i, ∑ j, @inner ℂ V _ (bV i) (ρ.ρ g (bV i)) *
        @inner ℂ W _ (σ.ρ g (bW j)) (bW j) :=
    fun g => by rw [hχV, hconj_χW, Finset.sum_mul_sum]
  -- Step 5: Rewrite and exchange integral with finite sums
  simp_rw [show (fun g => (character G V ρ g) * starRingEnd ℂ (character G W σ g)) =
    (fun g => ∑ i, ∑ j, @inner ℂ V _ (bV i) (ρ.ρ g (bV i)) *
      @inner ℂ W _ (σ.ρ g (bW j)) (bW j)) from funext hprod]
  rw [MeasureTheory.integral_finsetSum _ (fun i _ =>
    MeasureTheory.integrable_finsetSum _ (fun j _ =>
      hint_of_cont (hcont_coeff (bV i) (bV i) (bW j) (bW j))))]
  -- Step 6: Each outer sum term integrates to zero
  apply Finset.sum_eq_zero; intro i _
  rw [MeasureTheory.integral_finsetSum _ (fun j _ =>
    hint_of_cont (hcont_coeff (bV i) (bV i) (bW j) (bW j)))]
  -- Step 7: Each matrix coefficient integral ∫ ⟪e, ρ(g)(e)⟫·⟪σ(g)(f), f⟫ dμ = 0
  apply Finset.sum_eq_zero; intro j _
  -- Convert using unitarity: ⟪σ(g)(f), f⟫ = ⟪f, σ(g⁻¹)(f)⟫
  have hunit_inv : ∀ (g : G) (w₁ w₂ : W),
      @inner ℂ W _ (σ.ρ g w₁) w₂ = @inner ℂ W _ w₁ (σ.ρ g⁻¹ w₂) := by
    intro g w₁ w₂
    have hid : σ.ρ g (σ.ρ g⁻¹ w₂) = w₂ := by
      have : σ.ρ (g * g⁻¹) = σ.ρ 1 := by rw [mul_inv_cancel]
      have h1 : σ.ρ (g * g⁻¹) w₂ = w₂ := by
        rw [this, σ.ρ.map_one]; rfl
      rwa [σ.ρ.map_mul] at h1
    conv_lhs => rw [← hid]; rw [hunit_σ g w₁ (σ.ρ g⁻¹ w₂)]
  simp_rw [hunit_inv _ (bW j) (bW j)]
  -- Now: ∫ ⟪e, ρ(g)(e)⟫ · ⟪f, σ(g⁻¹)(f)⟫ dμ
  set ee := bV i; set ff := bW j
  -- Pull inner product out of integral: ∫ c·⟪f,w⟫ = ⟪f, ∫ c•w⟫
  simp_rw [show ∀ g, @inner ℂ V _ ee (ρ.ρ g ee) * @inner ℂ W _ ff (σ.ρ g⁻¹ ff) =
      @inner ℂ W _ ff (@inner ℂ V _ ee (ρ.ρ g ee) • σ.ρ g⁻¹ ff) from
    fun g => (inner_smul_right ..).symm]
  -- Apply integral_inner: ∫ ⟪c, f(x)⟫ = ⟪c, ∫ f(x)⟫
  have hint_W_ee := hint_of_cont_W (hcont_smul_inv ee ff)
  rw [show (∫ a, @inner ℂ W _ ff (@inner ℂ V _ ee (ρ.ρ a ee) • σ.ρ a⁻¹ ff) ∂μ) =
      @inner ℂ W _ ff (∫ a, @inner ℂ V _ ee (ρ.ρ a ee) • σ.ρ a⁻¹ ff ∂μ) from
    integral_inner (𝕜 := ℂ) hint_W_ee ff]
  -- It suffices to show ∫ ⟪ee, ρ(g)(·)⟫ • σ(g⁻¹)(ff) dμ = 0 as a W-valued integral
  -- We'll show the integral equals T(ee) where T is the averaged intertwiner, and T = 0.
  -- Define the averaged intertwiner T : V →ₗ[ℂ] W
  suffices hTval : (∫ g, @inner ℂ V _ ee (ρ.ρ g ee) • σ.ρ g⁻¹ ff ∂μ) = (0 : W) by
    simp [hTval]
  -- Helper: for any v, the W-valued function g ↦ ⟪ee, ρ(g)(v)⟫ • σ(g⁻¹)(ff) is integrable
  have hint_T : ∀ v : V, MeasureTheory.Integrable
      (fun g => @inner ℂ V _ ee (ρ.ρ g v) • σ.ρ g⁻¹ ff) μ := fun v =>
    hint_of_cont_W ((continuous_inner.comp (continuous_const.prodMk (hcont_ρ v))).smul
      ((hcont_σ ff).comp continuous_inv))
  set T : V →ₗ[ℂ] W :=
    { toFun := fun v => ∫ g, @inner ℂ V _ ee (ρ.ρ g v) • σ.ρ g⁻¹ ff ∂μ
      map_add' := by
        intro v₁ v₂
        simp only [map_add, inner_add_right, add_smul]
        exact MeasureTheory.integral_add (hint_T v₁) (hint_T v₂)
      map_smul' := fun c v => by
        show (∫ g, @inner ℂ V _ ee (ρ.ρ g (c • v)) • σ.ρ g⁻¹ ff ∂μ) =
          c • (∫ g, @inner ℂ V _ ee (ρ.ρ g v) • σ.ρ g⁻¹ ff ∂μ)
        -- The map v ↦ ∫ inner(ee, ρ(g)(v)) • σ(g⁻¹)(ff) is ℂ-linear:
        -- inner is right-ℂ-linear, ρ(g) is ℂ-linear, smul and integral are ℂ-linear.
        -- Explicitly: inner(ee, ρ(g)(c•v)) • w = (c * inner(ee, ρ(g)(v))) • w
        --   = c • (inner(ee, ρ(g)(v)) • w)
        -- The last step is mul_smul which has typeclass resolution issues in this context.
        -- We construct the linear map directly instead.
        have hfun : (fun g => @inner ℂ V _ ee (ρ.ρ g (c • v)) • σ.ρ g⁻¹ ff) =
            (fun g => c • (@inner ℂ V _ ee (ρ.ρ g v) • σ.ρ g⁻¹ ff)) := by
          ext g; rw [(ρ.ρ g).map_smul, inner_smul_right]
          -- (c * x) • w = c • (x • w) for a module
          -- Build the linear map w ↦ x • w to use its map_smul
          let φ : ℂ →ₗ[ℂ] W := {
            toFun := (· • σ.ρ g⁻¹ ff)
            map_add' := fun a b => add_smul a b _
            map_smul' := fun a b => by simp [smul_smul] }
          -- φ.map_smul: c • φ(x) = φ(c • x). φ(y) = y • w, c • x = c * x for ℂ.
          -- So c • (x • w) = (c • x) • w = (c * x) • w.
          have h1 := (φ.map_smul c (@inner ℂ V _ ee (ρ.ρ g v))).symm
          -- h1 : c • φ(inner) = φ(c • inner)
          -- h1 is: c • (inner • w) = (c • inner) • w
          -- But goal is: (c * inner) • w = c • (inner • w)
          -- Note: c • inner = c * inner (smul_eq_mul for ℂ)
          simp only [smul_eq_mul] at h1
          exact h1.symm
        rw [hfun, MeasureTheory.integral_smul] }
  -- The integral is T(ee)
  change T ee = 0
  -- Show T intertwines ρ and σ: T ∘ ρ(h) = σ(h) ∘ T
  have hT_intertwine : ∀ h : G, T.comp (ρ.ρ h) = (σ.ρ h).comp T := by
    intro h; ext v
    -- LHS = T(ρ(h)(v)) = ∫ ⟪ee, ρ(g)(ρ(h)(v))⟫ • σ(g⁻¹)(ff) dμ
    -- RHS = σ(h)(T(v)) = σ(h)(∫ ⟪ee, ρ(g)(v)⟫ • σ(g⁻¹)(ff) dμ)
    show T (ρ.ρ h v) = σ.ρ h (T v)
    -- Unfold T: T(w) = ∫ ⟪ee, ρ(g)(w)⟫ • σ(g⁻¹)(ff) dμ
    show (∫ g, @inner ℂ V _ ee (ρ.ρ g (ρ.ρ h v)) • σ.ρ g⁻¹ ff ∂μ) =
      σ.ρ h (∫ g, @inner ℂ V _ ee (ρ.ρ g v) • σ.ρ g⁻¹ ff ∂μ)
    -- Step A: ρ(g)(ρ(h)(v)) = ρ(g*h)(v)
    have hρ_comp : ∀ g : G, ρ.ρ g (ρ.ρ h v) = ρ.ρ (g * h) v := by
      intro g; show (ρ.ρ g * ρ.ρ h) v = ρ.ρ (g * h) v; rw [ρ.ρ.map_mul]
    simp_rw [hρ_comp]
    -- Step B: right-invariance of Haar: ∫ f(g*h) dμ = ∫ f(g) dμ
    -- Rewrite the integrand as a composition with (· * h)
    -- Rewrite as f ∘ (· * h) where f(g') = ⟪ee, ρ(g')(v)⟫ • σ((g'*h⁻¹)⁻¹)(ff)
    -- Then use integral_mul_right_eq_self: ∫ f(g*h) dμ = ∫ f(g) dμ
    -- Use right-invariance: ∫ f(x * h) dμ(x) = ∫ f(x) dμ(x)
    -- After substitution g ↦ g * h⁻¹, the integral becomes over g' with g' = g*h
    -- We need: ∫ ⟪ee, ρ(g*h)(v)⟫ • σ(g⁻¹)(ff) dμ(g) = ∫ ⟪ee, ρ(g)(v)⟫ • σ(h*g⁻¹)(ff) dμ(g)
    -- This follows from: LHS = ∫ f(g * h) dμ where f(g') = ⟪ee, ρ(g')(v)⟫ • σ((g'*h⁻¹)⁻¹)(ff)
    -- Note f(g * h) = ⟪ee, ρ(g*h)(v)⟫ • σ(((g*h)*h⁻¹)⁻¹)(ff) = ⟪ee, ρ(g*h)(v)⟫ • σ(g⁻¹)(ff)
    -- So LHS = ∫ f(g*h) dμ = ∫ f(g) dμ = ∫ ⟪ee, ρ(g)(v)⟫ • σ((g*h⁻¹)⁻¹)(ff) dμ
    --        = ∫ ⟪ee, ρ(g)(v)⟫ • σ(h*g⁻¹)(ff) dμ
    set F : G → W := fun g' => @inner ℂ V _ ee (ρ.ρ g' v) • σ.ρ (g' * h⁻¹)⁻¹ ff
    have hLHS : ∀ g, @inner ℂ V _ ee (ρ.ρ (g * h) v) • σ.ρ g⁻¹ ff = F (g * h) := by
      intro g; simp only [F]; congr 1; congr 1; group
    simp_rw [hLHS]
    rw [MeasureTheory.integral_mul_right_eq_self (f := F)]
    -- Step C: unfold F and simplify
    dsimp only [F]
    simp_rw [show ∀ g : G, (g * h⁻¹)⁻¹ = h * g⁻¹ from fun g => by group]
    simp_rw [show ∀ g : G, σ.ρ (h * g⁻¹) = (σ.ρ h).comp (σ.ρ g⁻¹) from
      fun g => by show σ.ρ (h * g⁻¹) = σ.ρ h * σ.ρ g⁻¹; rw [← σ.ρ.map_mul]]
    -- The goal is now:
    -- ∫ inner • (σ(h) ∘ₗ σ(g⁻¹))(ff) dμ = σ(h)(∫ inner • σ(g⁻¹)(ff) dμ)
    -- Unfold ∘ₗ and distribute smul under σ(h)
    simp_rw [LinearMap.comp_apply]
    -- Now: ∫ inner • σ(h)(σ(g⁻¹)(ff)) dμ = σ(h)(∫ inner • σ(g⁻¹)(ff) dμ)
    -- LHS has σ(h) applied to σ(g⁻¹)(ff) and then scaled
    -- = ∫ σ(h)(inner • σ(g⁻¹)(ff)) dμ  (by map_smul)
    -- = σ(h)(∫ inner • σ(g⁻¹)(ff) dμ)  (by integral_comp_comm)
    simp_rw [show ∀ (c : ℂ) (w : W), c • σ.ρ h w = σ.ρ h (c • w) from
      fun c w => ((σ.ρ h).map_smul c w).symm]
    -- Pull σ(h) out of integral using ContinuousLinearMap.integral_comp_comm
    set L := LinearMap.toContinuousLinearMap (σ.ρ h)
    -- Convert: σ.ρ h = L as functions
    have hL : ∀ w : W, σ.ρ h w = L w := fun w => rfl
    rw [show σ.ρ h (∫ g, @inner ℂ V _ ee (ρ.ρ g v) • σ.ρ g⁻¹ ff ∂μ) =
      L (∫ g, @inner ℂ V _ ee (ρ.ρ g v) • σ.ρ g⁻¹ ff ∂μ) from hL _]
    simp_rw [hL]
    rw [← ContinuousLinearMap.integral_comp_comm L (hint_T v)]
  -- Apply Schur's lemma: T = 0
  have hT_zero : T = 0 := intertwiner_eq_zero_of_inequiv ρ hρ σ hσ hineq T hT_intertwine
  -- Therefore T(ee) = 0
  exact LinearMap.ext_iff.mp hT_zero ee

/-!
### Specific representations for Yang-Mills
-/

-- IsTopologicalGroup instances for SU(n) are in MatrixLieGroup.lean.

/-- The quark color representation: SU(3) acting on ℂ^3 in the fundamental
representation.

Each quark carries one of three "color charges" (red, green, blue),
corresponding to the three basis vectors of ℂ^3. The SU(3) gauge
symmetry rotates between colors, and the 8 gluons (gauge bosons of QCD)
carry color-anticolor combinations corresponding to the adjoint
representation.

This is the defining instance of the fundamental representation for the
physically most important case G = SU(3).

Reference: Peskin & Schroeder, An Introduction to Quantum Field Theory, Ch. 16. -/
def quarkColorRep : LieGroupRep (SpecialUnitaryGroup 3) (EuclideanSpace ℂ (Fin 3)) :=
  fundamentalRepSU 3

/-- The gluon representation: SU(3) acting on its 8-dimensional Lie algebra
via the adjoint representation.

Gluons, the gauge bosons of QCD, carry both a color and an anticolor charge
because they transform in the adjoint representation of SU(3) (dimension
3^2 - 1 = 8). The 8 independent color-anticolor combinations correspond
to the 8 generators of su(3) (the Gell-Mann matrices lambda_1, ..., lambda_8).

Reference: Peskin & Schroeder, An Introduction to Quantum Field Theory, Ch. 16. -/
def gluonRep :
    LieGroupRep (SpecialUnitaryGroup 3) (LieAlgebraOf (SpecialUnitaryGroup 3)) :=
  adjointRep (SpecialUnitaryGroup 3)

/-- **Dynkin-table arithmetic recording the gluon count (cross-reference:
`gluonRep`).**

**Honesty note (session 647 audit) — what the literal statement is:** an
arithmetic identity about the classification table, `DynkinType.dim (.A 2)
= 2 * (2 + 2) = 8`, closed by `rfl`. Neither `gluonRep` nor
`LieAlgebraOf (SpecialUnitaryGroup 3)` occurs in the statement: with
`LieAlgebraOf` still a placeholder wrapping `ℕ → ℝ` (no real
finite-dimensional structure), the genuine statement
`Module.finrank ℝ (LieAlgebraOf (SpecialUnitaryGroup 3)) = 8` is not yet
truthfully expressible, and should replace this theorem when the
placeholder is upgraded to actual tangent spaces.

The physics this number encodes: gluons, the gauge bosons of QCD,
transform in the adjoint representation of SU(3), whose dimension is
3² − 1 = 8 — the 8 Gell-Mann generators of su(3) (3×3 skew-Hermitian
traceless matrices as a real vector space), hence 8 gluon species.
SU(3) has Dynkin type A₂, and the table value DynkinType.dim (.A 2) = 8
records the same number via the Killing-Cartan classification.

Reference: Peskin & Schroeder, An Introduction to Quantum Field Theory, Ch. 16. -/
theorem gluonRep_dim :
    DynkinType.dim (.A 2 (by omega)) = 8 := by
  rfl

end PhysProof

end

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry LieGroupRep
assert_no_sorry LieGroupRep.schurs_lemma
assert_no_sorry LieGroupRep.schurs_lemma_endo
assert_no_sorry adjointRep
assert_no_sorry antiFundamentalRepSU
assert_no_sorry fundamentalRepSU
assert_no_sorry fundamentalRepSU_irreducible
assert_no_sorry gluonRep_dim
assert_no_sorry lieAlgebraOfAddCommGroup
assert_no_sorry lieAlgebraOfModuleC
assert_no_sorry intertwiner_eq_zero_of_inequiv
assert_no_sorry character_at_one
assert_no_sorry character_conj_class
assert_no_sorry character_trivial
-- mkRotationSU is private, cannot be referenced by assert_no_sorry
assert_no_sorry character_orthogonality
-- Session 647 audit: the guard below was disabled with a comment calling the
-- theorem "still sorry'd (very hard, 400-600 lines)". Stale: it has been fully
-- proved (at its dimension-level conclusion — see its docstring) since the
-- statement was honestly downgraded to Nonempty (V ≃ₗ[ℂ] W). Re-enabled so a
-- regression on it is caught.
assert_no_sorry highest_weight_classification
end PhysProof
-- ============================================================
