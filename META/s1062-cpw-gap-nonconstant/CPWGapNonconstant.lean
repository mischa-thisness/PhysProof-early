import PhysProof.Targets.SpectralGapUndecidability
import PhysProof.Targets.SpectralGapHierarchy
import PhysProof.Util.AssertPureKernel
import Batteries.Tactic.OpenPrivate

set_option autoImplicit false

/-!
# s1062: `hasSpectralGap` takes both values, and the CPW orientation flip keeps undecidability

META evidence. It informs the orientation question on the axiom
`PhysProof.cubitt_perez_wolf_encoding_halting`
(`PhysProof/Targets/SpectralGapUndecidability.lean`). That question was proposal
`prop-2026-08-09-001`, which auto-expired on 2026-09-09 without an answer. The s919 axiom
sweep (`META/s919-scope/axiom-sweep/DIGEST.md`) rates the axiom UNDETERMINED. This work was
queued under the open decision `s1061-loop-wave2`. No in-tree statement, axiom, sorry or count
changes. Root import: none.

The in-tree axiom states `(eval c 0).Dom ↔ ¬ (cubitt_perez_wolf_encoding c).hasSpectralGap`
(halting ↔ gapless). CPW's Theorem 1, as quoted in the file's own s803 note, says
halting ⇒ gapped. This file proves three things about that axiom without using it.

## What is proved (sorry-free; `#print axioms` ⊆ {propext, Classical.choice, Quot.sound})

1. **The zero interaction is gapless at every local dimension.** For every `d ≥ 2`,
   `zeroDesc d` is the description whose interaction data are all `(0, 0)`. Its
   interaction matrix is `0`, which is Hermitian (`zeroDesc_interaction_isHermitian`). So
   `finiteVolumeHamiltonian L = 0` and `finiteVolumeGap L = 0` for every `L`
   (`zeroDesc_finiteVolumeGap`), and `¬ hasSpectralGap` (`zeroDesc_not_hasSpectralGap`).
   For `L ≥ 1` the gap is 0 because the ground space is degenerate. It is not 0 because of
   the definition's `N < 2` or non-Hermitian fallback.
   (At `L = 0` the in-tree gap is the fallback 0 for every description, the penalty one
   included: `penaltyDesc_finiteVolumeGap_zero`. So the gapped claim needs `L ≥ 1`.)

2. **The penalty interaction `|1⟩⟨1| ⊗ I` is gapped.** `penaltyDesc` has `d = 2`. Its
   interaction is the Hermitian 4×4 matrix `diag(0, 0, 1, 1)` in the in-tree row-major
   two-site index `v₁ · 2 + v₂`, which is `|1⟩⟨1|` on the bond's first site
   (`penaltyDesc_interaction`, `penaltyDesc_interaction_isHermitian`). The proof goes through
   the in-tree definitions (`embedBondInteraction`, `latticeBonds`, `finiteVolumeHamiltonian`,
   `finiteVolumeGap`), not a re-model, for every `L`:
   * `penaltyDesc_finiteVolumeHamiltonian`: `H_L = diagonal (penaltyCount L)`, where
     `penaltyCount L s` is the number of torus bonds whose first site carries digit 1 in
     configuration `s`;
   * only `s = 0` has `penaltyCount = 0` (`penaltyCount_zero`). Every other configuration
     has `penaltyCount ≥ 1`, because each site is the first site of its own horizontal bond
     (`exists_bond_fst`, `one_le_penaltyCount`);
   * hence `1 ≤ finiteVolumeGap L` for **every** `L ≥ 1` (`penaltyDesc_finiteVolumeGap_ge_one`).
     This is the general case, not the stated fallback `L = 1, 2`. So `hasSpectralGap` holds
     with `Δ = 1`, `L₀ = 1` (`penaltyDesc_hasSpectralGap`).
   * The gap is computed exactly: `finiteVolumeGap 1 = 1` (`penaltyDesc_finiteVolumeGap_one`).
     For every `L ≥ 2`, `finiteVolumeGap L = 2` (`penaltyDesc_finiteVolumeGap_eq_two`): each
     site starts two distinct bonds (`two_bonds_fst`), and the single excitation at site 0 is
     penalised by at most two (`penaltyCount_one_le_two`). This kernel-checks the s919
     digest's hand value "gap = 2 for all L ≥ 2".
   * The s919 digest's diagonal formula is also proved: for every `L ≥ 2` exactly two bonds
     start at each site (`card_bonds_fst_eq_two`), so `penaltyCount L s = 2 · #{sites
     carrying 1 in s}` (`penaltyCount_eq_two_mul`) and `H_L = diagonal (2 · #{excited
     sites})` (`penaltyDesc_finiteVolumeHamiltonian_eq_two_mul`). It fails at `L = 1`, where
     the torus has a single bond (`penaltyCount_eq_two_mul_fails_at_one`).
   Together: `hasSpectralGap_takes_both_values`.

   The spectral step is a counting argument (`diagonal_unique_zero_gap`). For a Hermitian
   matrix equal to a real diagonal matrix, `eigenvalues₀` and the diagonal form the same
   multiset, because both are the roots of the characteristic polynomial. If two
   eigenvalues lay below `m ≥ 1`, the value 0 would occur twice in that multiset, but it
   occurs once on the diagonal. The lemma assumes no lower bound on `m`; the hypothesis that
   does work is the uniqueness of the zero (`counting_without_uniqueness_false`).

3. **The orientation flip keeps undecidability.**
   * `not_computablePred_of_halting_reduction`: for every predicate `P` on a `Primcodable`
     type, a computable `encode` with `(eval c 0).Dom ↔ P (encode c)` gives
     `¬ ComputablePred P`.
   * `spectral_gap_undecidable_published_orientation`: CPW's orientation
     (`Dom ↔ hasSpectralGap`) gives `¬ ComputablePred hasSpectralGap`, the same conclusion
     as the in-tree `spectral_gap_undecidable`.
     `spectral_gap_undecidable_tree_orientation` re-derives the in-tree orientation from the
     same generic lemma, using `ComputablePred.not`, so the two proofs differ by that one step.
   * `CPWPublishedOrientationProperty` is the flipped form of the in-tree
     `CubittPerezWolfEncodingProperty`. It yields the conclusions of
     `CubittPerezWolfEncodingProperty.spectral_gap_undecidable`,
     `CubittPerezWolfEncodingProperty.gap_detector_correct_but_not_universal` and the second
     conjunct of `hierarchy_meets_undecidability` unchanged. The conclusion types are checked
     equal to the in-tree ones by `example`s below.

   Plus a necessity statement: a halting correspondence in either orientation forces the gap
   predicate to take both values (`both_values_of_halting_correspondence`,
   `tree_orientation_forces_both_values`, `published_orientation_forces_both_values`). So a
   constant `encode`, which is the s919 model of the (data, computability) pair, satisfies
   neither orientation (`constant_encoding_not_halting_correspondence`).

## What is NOT proved

* Nothing about the truth or consistency of `cubitt_perez_wolf_encoding_halting`, in either
  orientation. It stays UNDETERMINED. Taking both values is a NECESSARY condition for the
  axiom's statement (item 3), and items 1–2 show it holds. It is not sufficient.
* The orientation result covers only the undecidability CONCLUSIONS. Every in-tree
  statement or hypothesis that mentions the halting correspondence changes orientation under
  a flip. By a grep of `PhysProof/` at base `d1e7780fc` (not a kernel census), these are, in
  `SpectralGapUndecidability.lean`:
  - statements whose own type states the correspondence: the axiom
    `cubitt_perez_wolf_encoding_halting` (:850); the definition
    `CubittPerezWolfEncodingProperty` (:924) and its axiom-derived witness
    `cubittPerezWolfEncodingProperty` (:962); `spectral_gap_halting_reduction` (:640,
    hypothesis and conclusion); `spectral_gap_halting_reduction_unconditional` (:1005);
    `CubittPerezWolfEncodingProperty.halting` (:1058), `.halting_at` (:1068),
    `.toExistential` (:1139); and the path-β projections `.halts_implies_gapless` (:1076),
    `.gapless_implies_halts` (:1085), `.gapped_implies_loops` (:1096);
  - `h_halting` hypotheses whose conclusion is orientation-free: `spectral_gap_undecidable`
    (:586) and `gap_detector_correct_but_not_universal` (:1157); and, through the property
    witness `h`, `CubittPerezWolfEncodingProperty.spectral_gap_undecidable` (:1112) and
    `.gap_detector_correct_but_not_universal` (:1124);
  and in `SpectralGapHierarchy.lean`, `hierarchy_meets_undecidability` (:386): its `h_halting`
  hypothesis and its first conjunct. The ten code lines of `SpectralGapUndecidability.lean`
  that spell out `Dom ↔ ¬ hasSpectralGap` (590, 644, 648, 852–853, 928, 1009, 1061, 1071, 1144,
  1161) match the s803 note's count of ten sites; the path-β projections and the
  property-witness consumers reach the correspondence through the definition. The other
  hits under `PhysProof/` are docstrings (`ThermodynamicLimit.lean`, `RiemannHypothesis.lean`)
  and the `MathLibDebt.lean` name list.
  This file proves the flipped property `CPWPublishedOrientationProperty`, mirrors of
  `.encode` and `.computable`, and flipped `.halting` and path-β projections with the
  in-tree binders. It does not restate `.halting_at`, `.toExistential` or
  `spectral_gap_halting_reduction`, which repackage the correspondence without using it, or
  `spectral_gap_halting_reduction_unconditional` and `cubittPerezWolfEncodingProperty`, which
  rest on the axiom. The axiom's flip has to replace it, not sit beside it: about the one
  constant `cubitt_perez_wolf_encoding`, the two orientations contradict each other
  (`no_encoding_satisfies_both_orientations`).
* Both toy models are classical: their Hamiltonians are diagonal and commuting, and the
  penalty model is frustration-free. `¬ hasSpectralGap` here is the negation of CPW
  Definition 1. It is not CPW Definition 2 ("gapless" with dense low spectrum): the zero
  model's spectrum is a single degenerate point. Nothing here touches the CPW construction.
-/

namespace PhysProof.S1062CPWGap

open PhysProof Matrix

/-! ## 1. Spectra of real diagonal Hermitian matrices -/

/-- For a Hermitian `A` equal to the real diagonal matrix `diagonal f`, Mathlib's sorted
eigenvalues `eigenvalues₀` and the diagonal `f` are the same multiset (both are the roots of
`A.charpoly`). -/
theorem eigenvalues₀_multiset_of_diagonal {N : ℕ} (f : Fin N → ℝ)
    {A : Matrix (Fin N) (Fin N) ℂ} (hA : A.IsHermitian)
    (hAf : A = Matrix.diagonal (fun s => (f s : ℂ))) :
    Multiset.map hA.eigenvalues₀ Finset.univ.val = Multiset.map f Finset.univ.val := by
  have h1 := hA.roots_charpoly_eq_eigenvalues₀
  have h2 : A.charpoly.roots = Multiset.map (fun s => (f s : ℂ)) Finset.univ.val := by
    rw [hAf, Matrix.charpoly_diagonal, Polynomial.roots_prod]
    · simp
    · simp [Finset.prod_ne_zero_iff, Polynomial.X_sub_C_ne_zero]
  rw [h2] at h1
  have h3 := congrArg (Multiset.map Complex.re) h1
  simp only [Multiset.map_map, Function.comp_def] at h3
  simpa using h3.symm

/-- Every `eigenvalues₀` entry of `A = diagonal f` is some diagonal value `f s`. -/
theorem eigenvalues₀_exists_eq_of_diagonal {N : ℕ} (f : Fin N → ℝ)
    {A : Matrix (Fin N) (Fin N) ℂ} (hA : A.IsHermitian)
    (hAf : A = Matrix.diagonal (fun s => (f s : ℂ))) (k : Fin (Fintype.card (Fin N))) :
    ∃ s, hA.eigenvalues₀ k = f s := by
  have hm : hA.eigenvalues₀ k ∈ Multiset.map hA.eigenvalues₀ Finset.univ.val :=
    Multiset.mem_map_of_mem _ (Finset.mem_univ_val k)
  rw [eigenvalues₀_multiset_of_diagonal f hA hAf] at hm
  obtain ⟨s, _, hs⟩ := Multiset.mem_map.mp hm
  exact ⟨s, hs.symm⟩

/-- For `A = diagonal f`, any predicate `p` holds for as many `eigenvalues₀` entries as
diagonal entries. -/
theorem card_filter_eigenvalues₀_of_diagonal {N : ℕ} (f : Fin N → ℝ)
    {A : Matrix (Fin N) (Fin N) ℂ} (hA : A.IsHermitian)
    (hAf : A = Matrix.diagonal (fun s => (f s : ℂ))) (p : ℝ → Prop) [DecidablePred p] :
    (Finset.univ.filter (fun k => p (hA.eigenvalues₀ k))).card =
      (Finset.univ.filter (fun s => p (f s))).card := by
  have h := congrArg (fun m => Multiset.card (Multiset.filter p m))
    (eigenvalues₀_multiset_of_diagonal f hA hAf)
  simp only [Multiset.filter_map, Multiset.card_map] at h
  exact h

/-- **Counting lemma.** Let `A` be Hermitian and equal to `diagonal g` with `g : Fin N → ℕ`
and `N ≥ 2`. Suppose `g s0 = 0` and `g s ≥ m` at every configuration `s ≠ s0`. Then the
smallest eigenvalue (`eigenvalues₀` at index `N - 1`) is `0`, and the second smallest (index
`N - 2`) is `≥ m`. No lower bound on `m` is assumed: at `m = 0` the second conjunct is just
nonnegativity of the spectrum. For `m ≥ 1` the hypothesis `hg1` makes `s0` the only zero of
`g`, and that uniqueness does work: `counting_without_uniqueness_false` refutes the
conclusion for `m = 1` without it. -/
theorem diagonal_unique_zero_gap {N : ℕ} (hN : 2 ≤ N) (g : Fin N → ℕ) (s0 : Fin N)
    (m : ℕ) (hg0 : g s0 = 0) (hg1 : ∀ s, s ≠ s0 → m ≤ g s)
    {A : Matrix (Fin N) (Fin N) ℂ} (hA : A.IsHermitian)
    (hAg : A = Matrix.diagonal (fun s => (g s : ℂ)))
    (i0 i1 : Fin (Fintype.card (Fin N))) (h0 : i0.val = N - 1) (h1 : i1.val = N - 2) :
    hA.eigenvalues₀ i0 = 0 ∧ (m : ℝ) ≤ hA.eigenvalues₀ i1 := by
  set f : Fin N → ℝ := fun s => (g s : ℝ) with hf
  have hAf : A = Matrix.diagonal (fun s => (f s : ℂ)) := by
    rw [hAg]; simp [hf]
  -- every eigenvalue is a value of `g`
  have hval : ∀ k, ∃ s, hA.eigenvalues₀ k = (g s : ℝ) :=
    fun k => eigenvalues₀_exists_eq_of_diagonal f hA hAf k
  have hnonneg : ∀ k, 0 ≤ hA.eigenvalues₀ k := by
    intro k; obtain ⟨s, hs⟩ := hval k; rw [hs]; exact Nat.cast_nonneg _
  have he0 := card_filter_eigenvalues₀_of_diagonal f hA hAf (fun x => x = 0)
  -- some eigenvalue is 0, because the diagonal entry at `s0` is 0
  obtain ⟨k0, hk0⟩ : ∃ k, hA.eigenvalues₀ k = 0 := by
    have hpos : 0 < (Finset.univ.filter (fun s => f s = 0)).card :=
      Finset.card_pos.mpr ⟨s0, by simp [hf, hg0]⟩
    rw [← he0] at hpos
    obtain ⟨k, hk⟩ := Finset.card_pos.mp hpos
    exact ⟨k, (Finset.mem_filter.mp hk).2⟩
  -- the last index carries the minimum, which is 0
  have hlast : hA.eigenvalues₀ i0 = 0 := by
    have hle : k0 ≤ i0 := by
      rw [Fin.le_def, h0]; have := k0.isLt; simp only [Fintype.card_fin] at this; omega
    have := hA.eigenvalues₀_antitone hle
    linarith [hnonneg i0]
  refine ⟨hlast, ?_⟩
  -- at `m = 0` the claim is nonnegativity
  rcases Nat.eq_zero_or_pos m with hm0 | hm
  · rw [hm0, Nat.cast_zero]; exact hnonneg i1
  -- for `m ≥ 1`, exactly one diagonal entry is 0
  have hf0 : (Finset.univ.filter (fun s => f s = 0)).card = 1 := by
    rw [Finset.card_eq_one]
    refine ⟨s0, ?_⟩
    ext s
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_singleton, hf,
      Nat.cast_eq_zero]
    constructor
    · intro hs; by_contra hne; have := hg1 s hne; omega
    · rintro rfl; exact hg0
  rw [hf0] at he0
  -- if the second smallest were `< m`, the value 0 would occur twice
  by_contra hlt
  have hlt : hA.eigenvalues₀ i1 < m := lt_of_not_ge hlt
  obtain ⟨s, hs⟩ := hval i1
  have hs0 : s = s0 := by
    by_contra hne
    have := hg1 s hne
    have : (m : ℝ) ≤ (g s : ℝ) := by exact_mod_cast this
    linarith
  have hi1 : hA.eigenvalues₀ i1 = 0 := by rw [hs, hs0, hg0]; simp
  have hne : i0 ≠ i1 := by
    intro h; rw [h] at h0; omega
  have hsub : ({i0, i1} : Finset _) ⊆ Finset.univ.filter (fun k => hA.eigenvalues₀ k = 0) := by
    intro k hk
    simp only [Finset.mem_insert, Finset.mem_singleton] at hk
    rcases hk with rfl | rfl
    · simpa using hlast
    · simpa using hi1
  have := Finset.card_le_card hsub
  rw [Finset.card_pair hne, he0] at this
  omega

/-- **Upper bound.** Under the hypotheses of `diagonal_unique_zero_gap` (minus the lower
bound), the second smallest eigenvalue is at most `g s1` for any `s1 ≠ s0`. -/
theorem diagonal_second_le {N : ℕ} (hN : 2 ≤ N) (g : Fin N → ℕ) (s0 s1 : Fin N)
    (hs01 : s0 ≠ s1) (hg0 : g s0 = 0)
    {A : Matrix (Fin N) (Fin N) ℂ} (hA : A.IsHermitian)
    (hAg : A = Matrix.diagonal (fun s => (g s : ℂ)))
    (i0 i1 : Fin (Fintype.card (Fin N))) (h0 : i0.val = N - 1) (h1 : i1.val = N - 2) :
    hA.eigenvalues₀ i1 ≤ (g s1 : ℝ) := by
  set f : Fin N → ℝ := fun s => (g s : ℝ) with hf
  have hAf : A = Matrix.diagonal (fun s => (f s : ℂ)) := by
    rw [hAg]; simp [hf]
  by_contra hgt
  have hgt : (g s1 : ℝ) < hA.eigenvalues₀ i1 := lt_of_not_ge hgt
  have hc := card_filter_eigenvalues₀_of_diagonal f hA hAf (fun x => x ≤ (g s1 : ℝ))
  -- at least two diagonal entries are `≤ g s1`
  have hge : 2 ≤ (Finset.univ.filter (fun s => f s ≤ (g s1 : ℝ))).card := by
    have hsub : ({s0, s1} : Finset _) ⊆ Finset.univ.filter (fun s => f s ≤ (g s1 : ℝ)) := by
      intro s hs
      simp only [Finset.mem_insert, Finset.mem_singleton] at hs
      rcases hs with rfl | rfl
      · simp [hf, hg0]
      · simp [hf]
    have := Finset.card_le_card hsub
    rwa [Finset.card_pair hs01] at this
  -- but at most one eigenvalue (index `N - 1`) is `≤ g s1`
  have hle : (Finset.univ.filter (fun k => hA.eigenvalues₀ k ≤ (g s1 : ℝ))).card ≤ 1 := by
    apply Finset.card_le_one.mpr
    intro a ha b hb
    simp only [Finset.mem_filter, Finset.mem_univ, true_and] at ha hb
    have key : ∀ k : Fin (Fintype.card (Fin N)),
        hA.eigenvalues₀ k ≤ (g s1 : ℝ) → k = i0 := by
      intro k hk
      by_contra hki
      have hk1 : k ≤ i1 := by
        rw [Fin.le_def, h1]
        have := k.isLt; simp only [Fintype.card_fin] at this
        have : k.val ≠ N - 1 := fun h => hki (Fin.ext (h.trans h0.symm))
        omega
      have := hA.eigenvalues₀_antitone hk1
      linarith
    rw [key a ha, key b hb]
  omega

/-! ## 2. Unfolding the in-tree `finiteVolumeGap` -/

/-- `finiteVolumeGap` at a Hermitian finite-volume Hamiltonian with Hilbert-space dimension
`N = d ^ (L * L) ≥ 2` is `eigenvalues₀ (N - 2) - eigenvalues₀ (N - 1)`. -/
theorem finiteVolumeGap_eq_of_hermitian (desc : LatticeHamiltonianDesc) (L : ℕ)
    (hN : 2 ≤ desc.localDim ^ (L * L))
    (hH : (desc.finiteVolumeHamiltonian L).IsHermitian) :
    desc.finiteVolumeGap L =
      hH.eigenvalues₀ ⟨desc.localDim ^ (L * L) - 2, by rw [Fintype.card_fin]; omega⟩ -
      hH.eigenvalues₀ ⟨desc.localDim ^ (L * L) - 1, by rw [Fintype.card_fin]; omega⟩ := by
  unfold LatticeHamiltonianDesc.finiteVolumeGap
  dsimp only
  split_ifs with h1
  · omega
  · rfl

/-- A Hermitian finite-volume Hamiltonian equal to `diagonal g` with `g s0 = 0` and all
other entries `≥ m` has `finiteVolumeGap L ≥ m` (no lower bound on `m` is assumed; see
`diagonal_unique_zero_gap`). -/
theorem finiteVolumeGap_ge_of_diagonal (desc : LatticeHamiltonianDesc) (L : ℕ)
    (hN : 2 ≤ desc.localDim ^ (L * L)) (g : Fin (desc.localDim ^ (L * L)) → ℕ)
    (s0 : Fin (desc.localDim ^ (L * L))) (m : ℕ)
    (hg0 : g s0 = 0) (hg1 : ∀ s, s ≠ s0 → m ≤ g s)
    (hH : (desc.finiteVolumeHamiltonian L).IsHermitian)
    (hAg : desc.finiteVolumeHamiltonian L = Matrix.diagonal (fun s => (g s : ℂ))) :
    (m : ℝ) ≤ desc.finiteVolumeGap L := by
  rw [finiteVolumeGap_eq_of_hermitian desc L hN hH]
  obtain ⟨h0, h1⟩ := diagonal_unique_zero_gap hN g s0 m hg0 hg1 hH hAg
    ⟨desc.localDim ^ (L * L) - 1, by rw [Fintype.card_fin]; omega⟩
    ⟨desc.localDim ^ (L * L) - 2, by rw [Fintype.card_fin]; omega⟩ rfl rfl
  linarith

/-! ## 3. Zero interaction: gapless at every `L` -/

/-- Local dimension `d`, interaction data identically `(0, 0)`. -/
def zeroDesc (d : ℕ) (hd : 2 ≤ d) : LatticeHamiltonianDesc where
  localDim := d
  localDim_ge := hd
  interactionData := List.replicate ((d * d) * (d * d)) (0, 0)
  interactionData_length := List.length_replicate

theorem zeroDesc_interaction (d : ℕ) (hd : 2 ≤ d) : (zeroDesc d hd).interaction = 0 := by
  ext i j
  simp [LatticeHamiltonianDesc.interaction, zeroDesc, List.getD_eq_getElem?_getD,
    List.getElem?_replicate]
  split_ifs <;> apply Complex.ext <;> simp

/-- The zero interaction is Hermitian, so the gapless verdict below does not come from the
non-Hermitian fallback of `finiteVolumeGap`. -/
theorem zeroDesc_interaction_isHermitian (d : ℕ) (hd : 2 ≤ d) :
    (zeroDesc d hd).interaction.IsHermitian := by
  rw [zeroDesc_interaction]; exact Matrix.isHermitian_zero

theorem embedBondInteraction_zero_matrix (d L : ℕ) (a b : Fin (L * L)) :
    embedBondInteraction d L a b 0 = 0 := by
  unfold embedBondInteraction
  split_ifs
  · rfl
  · ext s t; simp

theorem zeroDesc_finiteVolumeHamiltonian (d : ℕ) (hd : 2 ≤ d) (L : ℕ) :
    (zeroDesc d hd).finiteVolumeHamiltonian L = 0 := by
  unfold LatticeHamiltonianDesc.finiteVolumeHamiltonian
  rw [zeroDesc_interaction]
  simp [embedBondInteraction_zero_matrix]

/-- The zero interaction has `finiteVolumeGap L = 0` for every `L` and every `d ≥ 2`. -/
theorem zeroDesc_finiteVolumeGap (d : ℕ) (hd : 2 ≤ d) (L : ℕ) :
    (zeroDesc d hd).finiteVolumeGap L = 0 := by
  by_cases hN : 2 ≤ (zeroDesc d hd).localDim ^ (L * L)
  · have hH : ((zeroDesc d hd).finiteVolumeHamiltonian L).IsHermitian := by
      rw [zeroDesc_finiteVolumeHamiltonian]; exact Matrix.isHermitian_zero
    rw [finiteVolumeGap_eq_of_hermitian _ L hN hH]
    have hA0 : (zeroDesc d hd).finiteVolumeHamiltonian L =
        Matrix.diagonal (fun s => (((fun _ => (0 : ℝ)) s : ℝ) : ℂ)) := by
      rw [zeroDesc_finiteVolumeHamiltonian]; simp
    obtain ⟨s, hs⟩ := eigenvalues₀_exists_eq_of_diagonal _ hH hA0
      ⟨(zeroDesc d hd).localDim ^ (L * L) - 2, by rw [Fintype.card_fin]; omega⟩
    obtain ⟨s', hs'⟩ := eigenvalues₀_exists_eq_of_diagonal _ hH hA0
      ⟨(zeroDesc d hd).localDim ^ (L * L) - 1, by rw [Fintype.card_fin]; omega⟩
    rw [hs, hs', sub_self]
  · unfold LatticeHamiltonianDesc.finiteVolumeGap
    dsimp only
    rw [dite_eq_left (by omega)]

/-- **Target 1.** The zero interaction has no spectral gap in the in-tree sense, at every
local dimension `d ≥ 2`. -/
theorem zeroDesc_not_hasSpectralGap (d : ℕ) (hd : 2 ≤ d) :
    ¬ (zeroDesc d hd).hasSpectralGap := by
  rintro ⟨Δ, hΔ, L₀, h⟩
  have := h L₀ le_rfl
  rw [zeroDesc_finiteVolumeGap] at this
  linarith

/-! ## 4. The penalty interaction `|1⟩⟨1| ⊗ I`: gapped at every `L ≥ 1` -/

open private siteValue combinedSiteIdx from PhysProof.Targets.SpectralGapUndecidability

/-- The private in-tree digit extractor is `(n / d ^ k) % d` (definitional check). -/
theorem siteValue_eq (d n k : ℕ) : siteValue d n k = n / d ^ k % d := rfl

/-- Base-`d` digits determine a number below `d ^ n`. -/
theorem eq_of_digits_eq (d : ℕ) (hd : 0 < d) : ∀ (n s t : ℕ), s < d ^ n → t < d ^ n →
    (∀ k < n, s / d ^ k % d = t / d ^ k % d) → s = t := by
  intro n
  induction n with
  | zero => intro s t hs ht _; simp at hs ht; omega
  | succ n ih =>
    intro s t hs ht h
    have h0 := h 0 (Nat.succ_pos n)
    simp only [pow_zero, Nat.div_one] at h0
    have hq : s / d = t / d := by
      apply ih
      · rw [Nat.div_lt_iff_lt_mul hd]; rw [pow_succ] at hs; exact hs
      · rw [Nat.div_lt_iff_lt_mul hd]; rw [pow_succ] at ht; exact ht
      · intro k hk
        have := h (k + 1) (by omega)
        rwa [pow_succ', ← Nat.div_div_eq_div_mul, ← Nat.div_div_eq_div_mul] at this
    rw [← Nat.div_add_mod s d, ← Nat.div_add_mod t d, hq, h0]

/-- Local dimension 2, interaction `|1⟩⟨1| ⊗ I`. In the in-tree row-major layout
(entry `(i, j)` at index `4 i + j`), the entries `(2, 2)` (index 10) and `(3, 3)` (index 15)
are 1 and all others are 0. Two-site index `i = v₁ · 2 + v₂`, so `i ∈ {2, 3}` iff `v₁ = 1`. -/
def penaltyDesc : LatticeHamiltonianDesc where
  localDim := 2
  localDim_ge := le_refl 2
  interactionData := [(0, 0), (0, 0), (0, 0), (0, 0),
    (0, 0), (0, 0), (0, 0), (0, 0),
    (0, 0), (0, 0), (1, 0), (0, 0),
    (0, 0), (0, 0), (0, 0), (1, 0)]
  interactionData_length := by decide

theorem penaltyDesc_interaction (i j : Fin (2 * 2)) :
    penaltyDesc.interaction i j = if i = j ∧ 2 ≤ i.val then 1 else 0 := by
  fin_cases i <;> fin_cases j <;>
    simp [LatticeHamiltonianDesc.interaction, penaltyDesc] <;> apply Complex.ext <;> simp

theorem penaltyDesc_interaction_isHermitian : penaltyDesc.interaction.IsHermitian := by
  apply Matrix.IsHermitian.ext
  intro i j
  have h1 : penaltyDesc.interaction j i = if j = i ∧ 2 ≤ j.val then 1 else 0 :=
    penaltyDesc_interaction j i
  have h2 : penaltyDesc.interaction i j = if i = j ∧ 2 ≤ i.val then 1 else 0 :=
    penaltyDesc_interaction i j
  rw [h1, h2]
  by_cases hij : i = j
  · subst hij; split_ifs <;> simp
  · rw [ite_eq_right (fun h => hij h.1.symm), ite_eq_right (fun h => hij h.1)]; simp

/-- One bond `(a, b)` of the penalty interaction, embedded by the in-tree
`embedBondInteraction`, is the diagonal matrix with entry 1 exactly when site `a` carries
digit 1. -/
theorem penalty_embed (L : ℕ) (a b : Fin (L * L)) :
    embedBondInteraction 2 L a b penaltyDesc.interaction =
      Matrix.diagonal (fun s : Fin (2 ^ (L * L)) =>
        if s.val / 2 ^ a.val % 2 = 1 then (1 : ℂ) else 0) := by
  ext s t
  unfold embedBondInteraction
  simp only [OfNat.ofNat_ne_zero, ↓reduceDIte, Matrix.of_apply, Matrix.diagonal_apply]
  rw [penaltyDesc_interaction]
  have hsa : s.val / 2 ^ a.val % 2 < 2 := Nat.mod_lt _ (by norm_num)
  have hsb : s.val / 2 ^ b.val % 2 < 2 := Nat.mod_lt _ (by norm_num)
  have hta : t.val / 2 ^ a.val % 2 < 2 := Nat.mod_lt _ (by norm_num)
  have htb : t.val / 2 ^ b.val % 2 < 2 := Nat.mod_lt _ (by norm_num)
  have hcs : (combinedSiteIdx 2 (by norm_num) s.val a.val b.val).val =
      s.val / 2 ^ a.val % 2 * 2 + s.val / 2 ^ b.val % 2 := rfl
  have hct : (combinedSiteIdx 2 (by norm_num) t.val a.val b.val).val =
      t.val / 2 ^ a.val % 2 * 2 + t.val / 2 ^ b.val % 2 := rfl
  by_cases hst : s = t
  · subst hst
    rw [ite_eq_left (fun _ _ _ => rfl), ite_eq_left rfl]
    simp only [true_and]
    rw [hcs]
    by_cases h1 : s.val / 2 ^ a.val % 2 = 1
    · rw [ite_eq_left (by omega), ite_eq_left h1]
    · rw [ite_eq_right (by omega), ite_eq_right h1]
  · rw [ite_eq_right hst]
    split_ifs with hag hcomb
    · exfalso
      apply hst
      have heq := congrArg Fin.val hcomb.1
      rw [hcs, hct] at heq
      have ha : s.val / 2 ^ a.val % 2 = t.val / 2 ^ a.val % 2 := by omega
      have hb : s.val / 2 ^ b.val % 2 = t.val / 2 ^ b.val % 2 := by omega
      apply Fin.ext
      apply eq_of_digits_eq 2 (by norm_num) (L * L) s.val t.val s.isLt t.isLt
      intro k hk
      by_cases hka : (⟨k, hk⟩ : Fin (L * L)) = a
      · subst hka; exact ha
      by_cases hkb : (⟨k, hk⟩ : Fin (L * L)) = b
      · subst hkb; exact hb
      exact hag ⟨k, hk⟩ hka hkb
    · rfl
    · rfl

/-- Every site of the `L × L` torus is the first site of some bond in the in-tree
`latticeBonds L`, namely its horizontal bond. -/
theorem exists_bond_fst (L : ℕ) (k : Fin (L * L)) : ∃ b ∈ latticeBonds L, b.1 = k := by
  have hL : L ≠ 0 := by rintro rfl; exact absurd k.isLt (by simp)
  have hLpos : 0 < L := Nat.pos_of_ne_zero hL
  have hx : k.val / L < L := by rw [Nat.div_lt_iff_lt_mul hLpos]; exact k.isLt
  have hy : k.val % L < L := Nat.mod_lt _ hLpos
  unfold latticeBonds
  rw [dite_eq_right hL]
  dsimp only
  refine ⟨_, Finset.mem_union_left _ (Finset.mem_image_of_mem _
    (Finset.mem_univ ((⟨k.val / L, hx⟩, ⟨k.val % L, hy⟩) : Fin L × Fin L))), ?_⟩
  apply Fin.ext
  simp [Nat.div_add_mod']

/-- Number of bonds of the `L × L` torus whose first site carries digit 1 in the
configuration `s` (base-2 digits, one per site). -/
def penaltyCount (L s : ℕ) : ℕ :=
  ((latticeBonds L).filter (fun b => s / 2 ^ b.1.val % 2 = 1)).card

/-- The in-tree finite-volume Hamiltonian of `penaltyDesc` is `diagonal (penaltyCount L)`. -/
theorem penaltyDesc_finiteVolumeHamiltonian (L : ℕ) :
    penaltyDesc.finiteVolumeHamiltonian L =
      Matrix.diagonal (fun s : Fin (2 ^ (L * L)) => (penaltyCount L s.val : ℂ)) := by
  show ((latticeBonds L).sum fun bond =>
      embedBondInteraction 2 L bond.1 bond.2 penaltyDesc.interaction) = _
  rw [Finset.sum_congr rfl (fun b _ => penalty_embed L b.1 b.2)]
  ext s t
  rw [Matrix.sum_apply]
  simp only [Matrix.diagonal_apply]
  split_ifs with hst
  · subst hst
    rw [Finset.sum_boole]
    simp [penaltyCount]
  · simp

theorem penaltyDesc_hermitian (L : ℕ) : (penaltyDesc.finiteVolumeHamiltonian L).IsHermitian := by
  rw [penaltyDesc_finiteVolumeHamiltonian]
  apply Matrix.isHermitian_diagonal_iff.mpr
  intro i
  simp [IsSelfAdjoint]

theorem penaltyCount_zero (L : ℕ) : penaltyCount L 0 = 0 := by
  simp [penaltyCount]

/-- A nonzero configuration below `2 ^ (L * L)` has some site carrying digit 1. -/
theorem exists_site_digit_one (L s : ℕ) (hs : s < 2 ^ (L * L)) (hs0 : s ≠ 0) :
    ∃ k : Fin (L * L), s / 2 ^ k.val % 2 = 1 := by
  by_contra h
  simp only [not_exists] at h
  apply hs0
  apply eq_of_digits_eq 2 (by norm_num) (L * L) s 0 hs (Nat.two_pow_pos _)
  intro j hj
  have h1 : ¬ (s / 2 ^ j % 2 = 1) := h ⟨j, hj⟩
  have h2 : s / 2 ^ j % 2 < 2 := Nat.mod_lt _ (by norm_num)
  simp only [Nat.zero_div, Nat.zero_mod]
  omega

/-- Every configuration other than the all-0 one is penalised by at least one bond. -/
theorem one_le_penaltyCount (L s : ℕ) (hs : s < 2 ^ (L * L)) (hs0 : s ≠ 0) :
    1 ≤ penaltyCount L s := by
  obtain ⟨k, hk⟩ := exists_site_digit_one L s hs hs0
  obtain ⟨b, hb, hb1⟩ := exists_bond_fst L k
  unfold penaltyCount
  apply Finset.card_pos.mpr
  exact ⟨b, Finset.mem_filter.mpr ⟨hb, by rw [hb1]; exact hk⟩⟩

theorem two_le_penaltyDesc_dim (L : ℕ) (hL : 1 ≤ L) : 2 ≤ penaltyDesc.localDim ^ (L * L) := by
  show 2 ≤ 2 ^ (L * L)
  have : 1 ≤ L * L := Nat.one_le_iff_ne_zero.mpr (by positivity)
  calc 2 = 2 ^ 1 := by norm_num
    _ ≤ 2 ^ (L * L) := Nat.pow_le_pow_right (by norm_num) this

/-- **Target 2 (finite volume).** For every `L ≥ 1`, the in-tree `finiteVolumeGap` of the
penalty interaction is at least 1. -/
theorem penaltyDesc_finiteVolumeGap_ge_one (L : ℕ) (hL : 1 ≤ L) :
    1 ≤ penaltyDesc.finiteVolumeGap L := by
  have h := finiteVolumeGap_ge_of_diagonal penaltyDesc L (two_le_penaltyDesc_dim L hL)
    (fun s => penaltyCount L s.val) ⟨0, by have := two_le_penaltyDesc_dim L hL; omega⟩ 1
    (penaltyCount_zero L)
    (fun s hs => one_le_penaltyCount L s.val s.isLt (fun h => hs (Fin.ext h)))
    (penaltyDesc_hermitian L) (penaltyDesc_finiteVolumeHamiltonian L)
  simpa using h

/-- **Target 2.** The penalty interaction has a spectral gap in the in-tree sense
(`Δ = 1`, `L₀ = 1`). -/
theorem penaltyDesc_hasSpectralGap : penaltyDesc.hasSpectralGap :=
  ⟨1, one_pos, 1, fun L hL => penaltyDesc_finiteVolumeGap_ge_one L hL⟩

theorem latticeBonds_one_eq : latticeBonds 1 = {(0, 0)} := by decide

/-- The lower bound 1 is attained: at `L = 1` the gap is exactly 1. -/
theorem penaltyDesc_finiteVolumeGap_one : penaltyDesc.finiteVolumeGap 1 = 1 := by
  have hN := two_le_penaltyDesc_dim 1 le_rfl
  have hH := penaltyDesc_hermitian 1
  apply le_antisymm _ (penaltyDesc_finiteVolumeGap_ge_one 1 le_rfl)
  rw [finiteVolumeGap_eq_of_hermitian penaltyDesc 1 hN hH]
  have hup := diagonal_second_le hN (fun s => penaltyCount 1 s.val) ⟨0, by omega⟩ ⟨1, by omega⟩
    (by simp [Fin.ext_iff]) (penaltyCount_zero 1) hH (penaltyDesc_finiteVolumeHamiltonian 1)
    ⟨penaltyDesc.localDim ^ (1 * 1) - 1, by rw [Fintype.card_fin]; omega⟩
    ⟨penaltyDesc.localDim ^ (1 * 1) - 2, by rw [Fintype.card_fin]; omega⟩ rfl rfl
  have hlow := diagonal_unique_zero_gap hN (fun s => penaltyCount 1 s.val) ⟨0, by omega⟩ 1
    (penaltyCount_zero 1)
    (fun s hs => one_le_penaltyCount 1 s.val s.isLt (fun h => hs (Fin.ext h))) hH
    (penaltyDesc_finiteVolumeHamiltonian 1)
    ⟨penaltyDesc.localDim ^ (1 * 1) - 1, by rw [Fintype.card_fin]; omega⟩
    ⟨penaltyDesc.localDim ^ (1 * 1) - 2, by rw [Fintype.card_fin]; omega⟩ rfl rfl
  have hc : penaltyCount 1 1 = 1 := by
    simp [penaltyCount, latticeBonds_one_eq]
  simp only [hc, Nat.cast_one] at hup
  linarith [hlow.1]

/-! ### Exact value for `L ≥ 2` -/

theorem pred_succ_mod (L kx : ℕ) (hL : 0 < L) (hx : kx < L) :
    ((kx + L - 1) % L + 1) % L = kx := by
  rcases Nat.eq_zero_or_pos kx with h0 | hpos
  · subst h0
    rw [Nat.mod_eq_of_lt (by omega : 0 + L - 1 < L)]
    rw [show 0 + L - 1 + 1 = L by omega, Nat.mod_self]
  · rw [show kx + L - 1 = (kx - 1) + L by omega, Nat.add_mod_right,
      Nat.mod_eq_of_lt (by omega : kx - 1 < L), show kx - 1 + 1 = kx by omega,
      Nat.mod_eq_of_lt hx]

/-- For `L ≥ 2`, every site is the first site of two DISTINCT bonds of the in-tree torus
(its horizontal bond and one vertical bond). -/
theorem two_bonds_fst (L : ℕ) (hL : 2 ≤ L) (k : Fin (L * L)) :
    ∃ b ∈ latticeBonds L, ∃ b' ∈ latticeBonds L, b ≠ b' ∧ b.1 = k ∧ b'.1 = k := by
  have hL0 : L ≠ 0 := by omega
  have hLpos : 0 < L := by omega
  have hx : k.val / L < L := by rw [Nat.div_lt_iff_lt_mul hLpos]; exact k.isLt
  have hy : k.val % L < L := Nat.mod_lt _ hLpos
  have hx' : (k.val / L + L - 1) % L < L := Nat.mod_lt _ hLpos
  unfold latticeBonds
  rw [dite_eq_right hL0]
  dsimp only
  refine ⟨_, Finset.mem_union_left _ (Finset.mem_image_of_mem _
    (Finset.mem_univ ((⟨k.val / L, hx⟩, ⟨k.val % L, hy⟩) : Fin L × Fin L))),
    _, Finset.mem_union_right _ (Finset.mem_image_of_mem _
    (Finset.mem_univ ((⟨(k.val / L + L - 1) % L, hx'⟩, ⟨k.val % L, hy⟩) : Fin L × Fin L))),
    ?_, ?_, ?_⟩
  · intro h
    have h2 := congrArg (fun b => b.2.val) h
    simp at h2
    have hm := congrArg (· % L) h2
    simp only [Nat.mul_add_mod', Nat.mod_mod] at hm
    rw [Nat.add_mod, Nat.mod_eq_of_lt (show 1 < L by omega)] at hm
    by_cases hlt : k.val % L + 1 < L
    · rw [Nat.mod_eq_of_lt hlt] at hm; omega
    · rw [show k.val % L + 1 = L by omega, Nat.mod_self] at hm; omega
  · apply Fin.ext; simp [Nat.div_add_mod']
  · apply Fin.ext
    simp only
    rw [pred_succ_mod L _ hLpos hx, Nat.div_add_mod']

/-- For `L ≥ 2`, every configuration other than the all-0 one is penalised by at least two
bonds. -/
theorem two_le_penaltyCount (L s : ℕ) (hL : 2 ≤ L) (hs : s < 2 ^ (L * L)) (hs0 : s ≠ 0) :
    2 ≤ penaltyCount L s := by
  obtain ⟨k, hk⟩ := exists_site_digit_one L s hs hs0
  obtain ⟨b, hb, b', hb', hne, h1, h1'⟩ := two_bonds_fst L hL k
  have hsub : ({b, b'} : Finset _) ⊆
      (latticeBonds L).filter (fun b => s / 2 ^ b.1.val % 2 = 1) := by
    intro x hx
    simp only [Finset.mem_insert, Finset.mem_singleton] at hx
    rcases hx with rfl | rfl
    · exact Finset.mem_filter.mpr ⟨hb, by rw [h1]; exact hk⟩
    · exact Finset.mem_filter.mpr ⟨hb', by rw [h1']; exact hk⟩
  have := Finset.card_le_card hsub
  rwa [Finset.card_pair hne] at this

theorem one_div_two_pow_mod_two (j : ℕ) : 1 / 2 ^ j % 2 = 1 ↔ j = 0 := by
  constructor
  · intro h
    by_contra hj
    have h2 : 2 ≤ 2 ^ j := by
      calc 2 = 2 ^ 1 := by norm_num
        _ ≤ 2 ^ j := Nat.pow_le_pow_right (by norm_num) (Nat.one_le_iff_ne_zero.mpr hj)
    rw [Nat.div_eq_of_lt (by omega)] at h
    simp at h
  · rintro rfl; simp

theorem card_filter_image_le_one {L : ℕ} (f : Fin L × Fin L → Fin (L * L) × Fin (L * L))
    (hf : ∀ x y, (f x).1.val = 0 → (f y).1.val = 0 → x = y) :
    ((Finset.univ.image f).filter (fun b => 1 / 2 ^ b.1.val % 2 = 1)).card ≤ 1 := by
  apply Finset.card_le_one.mpr
  intro a ha b hb
  simp only [Finset.mem_filter, Finset.mem_image, Finset.mem_univ, true_and] at ha hb
  obtain ⟨⟨x, rfl⟩, hpa⟩ := ha
  obtain ⟨⟨y, rfl⟩, hpb⟩ := hb
  rw [one_div_two_pow_mod_two] at hpa hpb
  rw [hf x y hpa hpb]

/-- The configuration with a single 1 at site 0 is penalised by at most two bonds: one
horizontal and one vertical bond start at site 0. -/
theorem penaltyCount_one_le_two (L : ℕ) : penaltyCount L 1 ≤ 2 := by
  unfold penaltyCount latticeBonds
  by_cases hL : L = 0
  · subst hL; simp
  have hLpos : 0 < L := Nat.pos_of_ne_zero hL
  rw [dite_eq_right hL]
  dsimp only
  rw [Finset.filter_union]
  refine (Finset.card_union_le _ _).trans ?_
  refine (Nat.add_le_add (card_filter_image_le_one _ ?_) (card_filter_image_le_one _ ?_)).trans
    (le_refl 2)
  · rintro ⟨x1, y1⟩ ⟨x2, y2⟩ h1 h2
    simp only at h1 h2
    obtain ⟨hx1, hy1⟩ := Nat.eq_zero_of_add_eq_zero h1
    obtain ⟨hx2, hy2⟩ := Nat.eq_zero_of_add_eq_zero h2
    have hx1' : x1.val = 0 := (Nat.mul_eq_zero.mp hx1).resolve_right hL
    have hx2' : x2.val = 0 := (Nat.mul_eq_zero.mp hx2).resolve_right hL
    exact Prod.ext (Fin.ext (hx1'.trans hx2'.symm)) (Fin.ext (hy1.trans hy2.symm))
  · rintro ⟨x1, y1⟩ ⟨x2, y2⟩ h1 h2
    simp only at h1 h2
    obtain ⟨hx1, hy1⟩ := Nat.eq_zero_of_add_eq_zero h1
    obtain ⟨hx2, hy2⟩ := Nat.eq_zero_of_add_eq_zero h2
    have hx1' : (x1.val + 1) % L = 0 := (Nat.mul_eq_zero.mp hx1).resolve_right hL
    have hx2' : (x2.val + 1) % L = 0 := (Nat.mul_eq_zero.mp hx2).resolve_right hL
    have e1 : x1.val + 1 = L := by
      by_contra hne
      rw [Nat.mod_eq_of_lt (by have := x1.isLt; omega)] at hx1'; omega
    have e2 : x2.val + 1 = L := by
      by_contra hne
      rw [Nat.mod_eq_of_lt (by have := x2.isLt; omega)] at hx2'; omega
    exact Prod.ext (Fin.ext (show x1.val = x2.val by omega)) (Fin.ext (hy1.trans hy2.symm))

/-- For `L ≥ 2` the in-tree gap of the penalty interaction is exactly 2. -/
theorem penaltyDesc_finiteVolumeGap_eq_two (L : ℕ) (hL : 2 ≤ L) :
    penaltyDesc.finiteVolumeGap L = 2 := by
  have hL1 : 1 ≤ L := by omega
  have hN := two_le_penaltyDesc_dim L hL1
  have hH := penaltyDesc_hermitian L
  apply le_antisymm
  · rw [finiteVolumeGap_eq_of_hermitian penaltyDesc L hN hH]
    have hup := diagonal_second_le hN (fun s => penaltyCount L s.val) ⟨0, by omega⟩
      ⟨1, by omega⟩ (by simp [Fin.ext_iff]) (penaltyCount_zero L) hH
      (penaltyDesc_finiteVolumeHamiltonian L)
      ⟨penaltyDesc.localDim ^ (L * L) - 1, by rw [Fintype.card_fin]; omega⟩
      ⟨penaltyDesc.localDim ^ (L * L) - 2, by rw [Fintype.card_fin]; omega⟩ rfl rfl
    have hlow := diagonal_unique_zero_gap hN (fun s => penaltyCount L s.val) ⟨0, by omega⟩ 1
      (penaltyCount_zero L)
      (fun s hs => one_le_penaltyCount L s.val s.isLt (fun h => hs (Fin.ext h))) hH
      (penaltyDesc_finiteVolumeHamiltonian L)
      ⟨penaltyDesc.localDim ^ (L * L) - 1, by rw [Fintype.card_fin]; omega⟩
      ⟨penaltyDesc.localDim ^ (L * L) - 2, by rw [Fintype.card_fin]; omega⟩ rfl rfl
    have hc : (penaltyCount L 1 : ℝ) ≤ 2 := by exact_mod_cast penaltyCount_one_le_two L
    simp only at hup
    linarith [hlow.1]
  · have h := finiteVolumeGap_ge_of_diagonal penaltyDesc L hN (fun s => penaltyCount L s.val)
      ⟨0, by omega⟩ 2 (penaltyCount_zero L)
      (fun s hs => two_le_penaltyCount L s.val hL s.isLt (fun h => hs (Fin.ext h)))
      hH (penaltyDesc_finiteVolumeHamiltonian L)
    simpa using h

/-! ### The s919 diagonal formula for `L ≥ 2`

Each site of the torus is the first site of exactly two bonds when `L ≥ 2`, so the penalty
Hamiltonian charges 2 per excited site. -/

/-- Row-major site indices are injective: `x₁ L + y₁ = x₂ L + y₂` with `y₁, y₂ < L` forces
`x₁ = x₂` and `y₁ = y₂`. -/
theorem idx_inj {L x1 y1 x2 y2 : ℕ} (hy1 : y1 < L) (hy2 : y2 < L)
    (h : x1 * L + y1 = x2 * L + y2) : x1 = x2 ∧ y1 = y2 := by
  have hLpos : 0 < L := by omega
  have hy : y1 = y2 := by
    have := congrArg (· % L) h
    simp only [Nat.mul_add_mod', Nat.mod_eq_of_lt hy1, Nat.mod_eq_of_lt hy2] at this
    exact this
  subst hy
  exact ⟨Nat.eq_of_mul_eq_mul_right hLpos (by omega), rfl⟩

/-- The cyclic shift `x ↦ (x + 1) mod L` is injective on `{0, …, L - 1}`. -/
theorem succ_mod_inj {L x1 x2 : ℕ} (h1 : x1 < L) (h2 : x2 < L)
    (h : (x1 + 1) % L = (x2 + 1) % L) : x1 = x2 := by
  have e : ∀ x, x < L → (x + 1) % L = if x + 1 = L then 0 else x + 1 := by
    intro x hx
    split_ifs with hxl
    · rw [hxl, Nat.mod_self]
    · exact Nat.mod_eq_of_lt (by omega)
  rw [e x1 h1, e x2 h2] at h
  split_ifs at h <;> omega

/-- If the first coordinate of `f` is injective, at most one element of `image f` has a
given first coordinate. -/
theorem card_filter_image_fst_eq_le_one {L : ℕ}
    (f : Fin L × Fin L → Fin (L * L) × Fin (L * L))
    (hf : ∀ x y, (f x).1 = (f y).1 → x = y) (k : Fin (L * L)) :
    ((Finset.univ.image f).filter (fun b => b.1 = k)).card ≤ 1 := by
  apply Finset.card_le_one.mpr
  intro a ha b hb
  simp only [Finset.mem_filter, Finset.mem_image, Finset.mem_univ, true_and] at ha hb
  obtain ⟨⟨x, rfl⟩, hpa⟩ := ha
  obtain ⟨⟨y, rfl⟩, hpb⟩ := hb
  rw [hf x y (hpa.trans hpb.symm)]

/-- At most two bonds of the in-tree torus start at any site: one horizontal, one vertical. -/
theorem card_bonds_fst_le_two (L : ℕ) (k : Fin (L * L)) :
    ((latticeBonds L).filter (fun b => b.1 = k)).card ≤ 2 := by
  have hL : L ≠ 0 := by rintro rfl; exact absurd k.isLt (by simp)
  unfold latticeBonds
  rw [dite_eq_right hL]
  dsimp only
  rw [Finset.filter_union]
  refine (Finset.card_union_le _ _).trans ?_
  refine Nat.add_le_add (card_filter_image_fst_eq_le_one _ ?_ k)
    (card_filter_image_fst_eq_le_one _ ?_ k)
  · rintro ⟨x1, y1⟩ ⟨x2, y2⟩ h
    have h' := congrArg Fin.val h
    simp only at h'
    obtain ⟨hx, hy⟩ := idx_inj y1.isLt y2.isLt h'
    exact Prod.ext (Fin.ext hx) (Fin.ext hy)
  · rintro ⟨x1, y1⟩ ⟨x2, y2⟩ h
    have h' := congrArg Fin.val h
    simp only at h'
    obtain ⟨hx, hy⟩ := idx_inj y1.isLt y2.isLt h'
    exact Prod.ext (Fin.ext (succ_mod_inj x1.isLt x2.isLt hx)) (Fin.ext hy)

/-- For `L ≥ 2`, exactly two bonds of the in-tree torus start at each site. -/
theorem card_bonds_fst_eq_two (L : ℕ) (hL : 2 ≤ L) (k : Fin (L * L)) :
    ((latticeBonds L).filter (fun b => b.1 = k)).card = 2 := by
  apply le_antisymm (card_bonds_fst_le_two L k)
  obtain ⟨b, hb, b', hb', hne, h1, h1'⟩ := two_bonds_fst L hL k
  have hsub : ({b, b'} : Finset _) ⊆ (latticeBonds L).filter (fun b => b.1 = k) := by
    intro x hx
    simp only [Finset.mem_insert, Finset.mem_singleton] at hx
    rcases hx with rfl | rfl
    · exact Finset.mem_filter.mpr ⟨hb, h1⟩
    · exact Finset.mem_filter.mpr ⟨hb', h1'⟩
  have := Finset.card_le_card hsub
  rwa [Finset.card_pair hne] at this

/-- **The s919 formula, for `L ≥ 2`.** The penalty count of a configuration `s` is twice the
number of sites carrying digit 1 in `s`. -/
theorem penaltyCount_eq_two_mul (L s : ℕ) (hL : 2 ≤ L) :
    penaltyCount L s =
      2 * (Finset.univ.filter (fun k : Fin (L * L) => s / 2 ^ k.val % 2 = 1)).card := by
  unfold penaltyCount
  rw [Finset.card_eq_sum_card_fiberwise (f := Prod.fst)
    (t := Finset.univ.filter (fun k : Fin (L * L) => s / 2 ^ k.val % 2 = 1))]
  · rw [Finset.sum_congr rfl (g := fun _ => 2)]
    · simp [mul_comm]
    · intro k hk
      have hk' := (Finset.mem_filter.mp hk).2
      rw [Finset.filter_filter]
      rw [Finset.filter_congr (q := fun b => b.1 = k)]
      · exact card_bonds_fst_eq_two L hL k
      · intro b _
        constructor
        · exact fun h => h.2
        · intro h; exact ⟨by rw [h]; exact hk', h⟩
  · intro x hx
    simp only [Finset.coe_filter, Finset.mem_univ, true_and, Set.mem_ofPred_eq] at hx ⊢
    exact hx.2

/-- **The s919 formula as a matrix identity.** For `L ≥ 2`, the in-tree finite-volume
Hamiltonian of `penaltyDesc` is `H_L = diagonal (2 · #{sites carrying 1})`. -/
theorem penaltyDesc_finiteVolumeHamiltonian_eq_two_mul (L : ℕ) (hL : 2 ≤ L) :
    penaltyDesc.finiteVolumeHamiltonian L =
      Matrix.diagonal (fun s : Fin (2 ^ (L * L)) =>
        ((2 * (Finset.univ.filter
          (fun k : Fin (L * L) => s.val / 2 ^ k.val % 2 = 1)).card : ℕ) : ℂ)) := by
  rw [penaltyDesc_finiteVolumeHamiltonian]
  congr 1
  funext s
  rw [penaltyCount_eq_two_mul L s.val hL]

/-- The hypothesis `2 ≤ L` of `penaltyCount_eq_two_mul` does work: at `L = 1` the torus has
the single bond `(0, 0)`, so the one excited configuration costs 1, not 2. -/
theorem penaltyCount_eq_two_mul_fails_at_one :
    ¬ (penaltyCount 1 1 =
      2 * (Finset.univ.filter (fun k : Fin (1 * 1) => 1 / 2 ^ k.val % 2 = 1)).card) := by
  have hc : penaltyCount 1 1 = 1 := by simp [penaltyCount, latticeBonds_one_eq]
  rw [hc]
  decide

/-- **Targets 1 + 2.** The in-tree gap predicate takes both values. -/
theorem hasSpectralGap_takes_both_values :
    (∃ D : LatticeHamiltonianDesc, D.hasSpectralGap) ∧
      (∃ D : LatticeHamiltonianDesc, ¬ D.hasSpectralGap) :=
  ⟨⟨penaltyDesc, penaltyDesc_hasSpectralGap⟩,
   ⟨zeroDesc 2 le_rfl, zeroDesc_not_hasSpectralGap 2 le_rfl⟩⟩

/-! ## 5. A halting correspondence forces both values (necessity, not sufficiency) -/

/-- `Code.zero` halts on input 0. -/
theorem exists_halting_code : ∃ c : Nat.Partrec.Code, (Nat.Partrec.Code.eval c 0).Dom :=
  ⟨Nat.Partrec.Code.zero, by simp only [Nat.Partrec.Code.eval]; exact trivial⟩

/-- Some code does not halt on input 0; otherwise halting on 0 would be the computable
predicate `fun _ => True`, contradicting `ComputablePred.halting_problem`. -/
theorem exists_nonhalting_code :
    ∃ c : Nat.Partrec.Code, ¬ (Nat.Partrec.Code.eval c 0).Dom := by
  by_contra h
  simp only [not_exists, not_not] at h
  apply ComputablePred.halting_problem 0
  refine ComputablePred.computable_iff.mpr ⟨fun _ => true, Computable.const true, ?_⟩
  funext c
  simp [h c]

/-- For ANY predicate `P` and ANY `encode` (computable or not), a halting correspondence
`(eval c 0).Dom ↔ P (encode c)` forces `P` to take both values. -/
theorem both_values_of_halting_correspondence (P : LatticeHamiltonianDesc → Prop)
    (encode : Nat.Partrec.Code → LatticeHamiltonianDesc)
    (h : ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ P (encode c)) :
    (∃ D, P D) ∧ (∃ D, ¬ P D) := by
  obtain ⟨c1, hc1⟩ := exists_halting_code
  obtain ⟨c2, hc2⟩ := exists_nonhalting_code
  exact ⟨⟨encode c1, (h c1).mp hc1⟩, ⟨encode c2, fun hP => hc2 ((h c2).mpr hP)⟩⟩

/-- The in-tree orientation (halting ↔ gapless), as a hypothesis, forces `hasSpectralGap`
to take both values. This is the statement shape of `cubitt_perez_wolf_encoding_halting`.
The axiom itself is NOT used. -/
theorem tree_orientation_forces_both_values
    (encode : Nat.Partrec.Code → LatticeHamiltonianDesc)
    (h : ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap) :
    (∃ D : LatticeHamiltonianDesc, D.hasSpectralGap) ∧
      (∃ D : LatticeHamiltonianDesc, ¬ D.hasSpectralGap) := by
  obtain ⟨⟨D1, h1⟩, ⟨D2, h2⟩⟩ :=
    both_values_of_halting_correspondence (fun D => ¬ D.hasSpectralGap) encode h
  exact ⟨⟨D2, not_not.mp h2⟩, ⟨D1, h1⟩⟩

/-- CPW's published orientation (halting ↔ gapped), as a hypothesis, also forces both
values. -/
theorem published_orientation_forces_both_values
    (encode : Nat.Partrec.Code → LatticeHamiltonianDesc)
    (h : ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ (encode c).hasSpectralGap) :
    (∃ D : LatticeHamiltonianDesc, D.hasSpectralGap) ∧
      (∃ D : LatticeHamiltonianDesc, ¬ D.hasSpectralGap) :=
  both_values_of_halting_correspondence (fun D => D.hasSpectralGap) encode h

/-- A constant encoding, which is the s919 model of the (data, computability) axiom pair,
satisfies the halting correspondence in NEITHER orientation, whatever the constant `D`. -/
theorem constant_encoding_not_halting_correspondence (D : LatticeHamiltonianDesc) :
    (¬ ∀ c : Nat.Partrec.Code,
        (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ ((fun _ => D) c).hasSpectralGap) ∧
    (¬ ∀ c : Nat.Partrec.Code,
        (Nat.Partrec.Code.eval c 0).Dom ↔ ((fun _ => D) c).hasSpectralGap) := by
  obtain ⟨c1, hc1⟩ := exists_halting_code
  obtain ⟨c2, hc2⟩ := exists_nonhalting_code
  refine ⟨fun h => ?_, fun h => ?_⟩
  · exact hc2 ((h c2).mpr ((h c1).mp hc1))
  · exact hc2 ((h c2).mpr ((h c1).mp hc1))

/-! ## 6. The orientation flip is neutral for the undecidability conclusions -/

/-- Generic many-one reduction from halting: for any predicate `P` on a `Primcodable` type,
a computable `encode` with `(eval c 0).Dom ↔ P (encode c)` makes `P` non-computable. -/
theorem not_computablePred_of_halting_reduction {α : Type*} [Primcodable α] (P : α → Prop)
    (encode : Nat.Partrec.Code → α) (h_comp : Computable encode)
    (h : ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ P (encode c)) :
    ¬ ComputablePred P := by
  intro hP
  obtain ⟨f, hf, hp⟩ := ComputablePred.computable_iff.mp hP
  apply ComputablePred.halting_problem 0
  refine ComputablePred.computable_iff.mpr ⟨fun c => f (encode c), hf.comp h_comp, ?_⟩
  funext c
  apply propext
  rw [h c, congrFun hp (encode c)]

/-- **Target 3.** CPW's published orientation (halting ↔ gapped) gives the same
undecidability conclusion as the in-tree `spectral_gap_undecidable`. -/
theorem spectral_gap_undecidable_published_orientation
    (encode : Nat.Partrec.Code → LatticeHamiltonianDesc) (h_comp : Computable encode)
    (h_halting : ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ (encode c).hasSpectralGap) :
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap) :=
  not_computablePred_of_halting_reduction _ encode h_comp h_halting

/-- The in-tree orientation, re-derived from the same generic lemma through
`ComputablePred.not`. The two orientations differ by this single complement step. -/
theorem spectral_gap_undecidable_tree_orientation
    (encode : Nat.Partrec.Code → LatticeHamiltonianDesc) (h_comp : Computable encode)
    (h_halting : ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap) :
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap) := fun hP =>
  not_computablePred_of_halting_reduction (fun desc => ¬ desc.hasSpectralGap) encode h_comp
    h_halting hP.not

/-- Same statement as the in-tree `spectral_gap_undecidable`: the elaborated types are equal by
`rfl`. -/
example : type_of% @spectral_gap_undecidable_tree_orientation =
    type_of% @PhysProof.spectral_gap_undecidable := rfl

/-- The flipped named property: CPW Theorem 1's orientation, in the shape of the in-tree
`CubittPerezWolfEncodingProperty`. A definition only; nothing here asserts it. -/
def CPWPublishedOrientationProperty : Prop :=
  ∃ (encode : Nat.Partrec.Code → LatticeHamiltonianDesc),
    Computable encode ∧
    ∀ (c : Nat.Partrec.Code),
      (Nat.Partrec.Code.eval c 0).Dom ↔ (encode c).hasSpectralGap

/-- The flipped property yields `¬ ComputablePred hasSpectralGap`, the conclusion of the
in-tree `CubittPerezWolfEncodingProperty.spectral_gap_undecidable`. -/
theorem CPWPublishedOrientationProperty.spectral_gap_undecidable
    (h : CPWPublishedOrientationProperty) :
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap) := by
  obtain ⟨encode, hc, hh⟩ := h
  exact spectral_gap_undecidable_published_orientation encode hc hh

/-- The flipped property yields the conclusion of the in-tree
`CubittPerezWolfEncodingProperty.gap_detector_correct_but_not_universal`. -/
theorem CPWPublishedOrientationProperty.gap_detector_correct_but_not_universal
    (h : CPWPublishedOrientationProperty) :
    (∀ (spec : FiniteSpectrum),
      (∃ (Δ : ℕ), FiniteSpectrumHasGap spec Δ) ↔ hasGap spec = true) ∧
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap) :=
  ⟨fun spec => (hasGap_iff_finiteSpectrumHasGap spec).symm, h.spectral_gap_undecidable⟩

/-- Either orientation's property gives the same undecidability conclusion. -/
theorem undecidable_of_either_orientation
    (h : CubittPerezWolfEncodingProperty ∨ CPWPublishedOrientationProperty) :
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap) := by
  rcases h with h | h
  · exact h.spectral_gap_undecidable
  · exact h.spectral_gap_undecidable

/-- The conclusion types match the in-tree consumers exactly. The in-tree property enters
only as a variable `h'`, so the axiom-derived witness `cubittPerezWolfEncodingProperty` is not
used. -/
example (h' : CubittPerezWolfEncodingProperty) (h : CPWPublishedOrientationProperty) :
    type_of% (CubittPerezWolfEncodingProperty.spectral_gap_undecidable h') :=
  h.spectral_gap_undecidable

example (h' : CubittPerezWolfEncodingProperty) (h : CPWPublishedOrientationProperty) :
    type_of% (CubittPerezWolfEncodingProperty.gap_detector_correct_but_not_universal h') :=
  h.gap_detector_correct_but_not_universal

/-- The second conjunct of the in-tree `hierarchy_meets_undecidability`
(`SpectralGapHierarchy.lean`) has the same type, so the flipped property supplies it too.
Its first conjunct is orientation-specific. -/
example (e : Nat.Partrec.Code → LatticeHamiltonianDesc) (hc : Computable e)
    (hh : ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (e c).hasSpectralGap)
    (h : CPWPublishedOrientationProperty) :
    type_of% (hierarchy_meets_undecidability e hc hh).2 :=
  h.spectral_gap_undecidable

/-! Orientation-specific projections: these are what a flip changes. Each mirrors the in-tree
`CubittPerezWolfEncodingProperty` projection of the same role, with the same binders, against
the flipped property. -/

/-- The encoding extracted from a witness of the flipped property. Mirror of the in-tree
`CubittPerezWolfEncodingProperty.encode`. -/
noncomputable def CPWPublishedOrientationProperty.encode (h : CPWPublishedOrientationProperty) :
    Nat.Partrec.Code → LatticeHamiltonianDesc :=
  h.choose

/-- Mirror of the in-tree `CubittPerezWolfEncodingProperty.computable`. -/
theorem CPWPublishedOrientationProperty.computable (h : CPWPublishedOrientationProperty) :
    Computable h.encode :=
  h.choose_spec.1

/-- Flipped counterpart of the in-tree `CubittPerezWolfEncodingProperty.halting`
(here halting ↔ gapped). -/
theorem CPWPublishedOrientationProperty.halting (h : CPWPublishedOrientationProperty) :
    ∀ (c : Nat.Partrec.Code),
      (Nat.Partrec.Code.eval c 0).Dom ↔ (h.encode c).hasSpectralGap :=
  h.choose_spec.2

/-- Flipped counterpart of `CubittPerezWolfEncodingProperty.halts_implies_gapless`
(here halts ⇒ gapped), with the same binders. -/
theorem CPWPublishedOrientationProperty.halts_implies_gapped
    (h : CPWPublishedOrientationProperty) {c : Nat.Partrec.Code}
    (hHalt : (Nat.Partrec.Code.eval c 0).Dom) :
    (h.encode c).hasSpectralGap :=
  (h.halting c).mp hHalt

/-- Flipped counterpart of `CubittPerezWolfEncodingProperty.gapless_implies_halts`
(here gapped ⇒ halts). -/
theorem CPWPublishedOrientationProperty.gapped_implies_halts
    (h : CPWPublishedOrientationProperty) {c : Nat.Partrec.Code}
    (hGap : (h.encode c).hasSpectralGap) :
    (Nat.Partrec.Code.eval c 0).Dom :=
  (h.halting c).mpr hGap

/-- Flipped counterpart of `CubittPerezWolfEncodingProperty.gapped_implies_loops`
(here gapless ⇒ loops). -/
theorem CPWPublishedOrientationProperty.gapless_implies_loops
    (h : CPWPublishedOrientationProperty) {c : Nat.Partrec.Code}
    (hGapless : ¬ (h.encode c).hasSpectralGap) :
    ¬ (Nat.Partrec.Code.eval c 0).Dom :=
  fun hHalt => hGapless (h.halts_implies_gapped hHalt)

/-- The existential packaging used by an earlier version of this file follows in one line,
so replacing it with the per-code mirrors above loses nothing. -/
example (h : CPWPublishedOrientationProperty) :
    ∃ encode : Nat.Partrec.Code → LatticeHamiltonianDesc, Computable encode ∧
      ∀ c, (Nat.Partrec.Code.eval c 0).Dom → (encode c).hasSpectralGap :=
  ⟨h.encode, h.computable, fun _ => h.halts_implies_gapped⟩

/-- The two orientations contradict each other about one and the same encoding: at a
halting code (one exists, `exists_halting_code`) the encoded description would be both
gapless and gapped. The in-tree axiom is about the specific constant
`cubitt_perez_wolf_encoding`, so its flipped form could not be added beside it; a flip
replaces it. This says nothing about the two existential properties
`CubittPerezWolfEncodingProperty` and `CPWPublishedOrientationProperty` holding with
different encodings. -/
theorem no_encoding_satisfies_both_orientations
    (encode : Nat.Partrec.Code → LatticeHamiltonianDesc) :
    ¬ ((∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap) ∧
       (∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ (encode c).hasSpectralGap)) := by
  rintro ⟨hT, hP⟩
  obtain ⟨c, hc⟩ := exists_halting_code
  exact (hT c).mp hc ((hP c).mp hc)

/-! ## 7. Concrete instances and refuted naive variants -/

example : (zeroDesc 5 (by norm_num)).finiteVolumeGap 3 = 0 := zeroDesc_finiteVolumeGap 5 _ 3
example : 1 ≤ penaltyDesc.finiteVolumeGap 7 := penaltyDesc_finiteVolumeGap_ge_one 7 (by norm_num)
example : ¬ (zeroDesc 3 (by norm_num)).hasSpectralGap := zeroDesc_not_hasSpectralGap 3 _
/-- On the 3 × 3 torus, the configuration with sites 0 and 1 excited (`s = 3`) costs 4. -/
example : penaltyCount 3 3 = 4 := by
  rw [penaltyCount_eq_two_mul 3 3 (by norm_num)]
  decide

/-- Naive variant "every Hermitian interaction is gapped" is false (zero interaction). -/
theorem not_all_hermitian_gapped :
    ¬ ∀ D : LatticeHamiltonianDesc, D.interaction.IsHermitian → D.hasSpectralGap :=
  fun h => zeroDesc_not_hasSpectralGap 2 le_rfl
    (h _ (zeroDesc_interaction_isHermitian 2 le_rfl))

/-- Naive variant "every Hermitian interaction is gapless" is false (penalty interaction). -/
theorem not_all_hermitian_gapless :
    ¬ ∀ D : LatticeHamiltonianDesc, D.interaction.IsHermitian → ¬ D.hasSpectralGap :=
  fun h => h _ penaltyDesc_interaction_isHermitian penaltyDesc_hasSpectralGap

/-- The bound `1 ≤ gap` cannot be raised to `2 ≤ gap` at `L = 1`. -/
theorem penaltyDesc_gap_one_not_ge_two : ¬ (2 ≤ penaltyDesc.finiteVolumeGap 1) := by
  rw [penaltyDesc_finiteVolumeGap_one]; norm_num

/-- The zero interaction does not satisfy the penalty model's bound. -/
theorem zeroDesc_gap_not_ge_one (L : ℕ) : ¬ (1 ≤ (zeroDesc 2 le_rfl).finiteVolumeGap L) := by
  rw [zeroDesc_finiteVolumeGap]; norm_num

/-- The hypothesis `1 ≤ L` of `penaltyDesc_finiteVolumeGap_ge_one` does work: at `L = 0`
the Hilbert space is one-dimensional and the in-tree gap is the fallback value 0. -/
theorem penaltyDesc_finiteVolumeGap_zero : penaltyDesc.finiteVolumeGap 0 = 0 := by
  unfold LatticeHamiltonianDesc.finiteVolumeGap
  dsimp only
  rw [dite_eq_left (by decide)]

/-- The uniqueness hypothesis of the counting lemma does work. Without it the conclusion
fails: for `N = 2`, `g ≡ 0` and `A = 0`, both eigenvalues are 0, so the second smallest is
not `≥ 1`. -/
theorem counting_without_uniqueness_false :
    ¬ ∀ (g : Fin 2 → ℕ) (A : Matrix (Fin 2) (Fin 2) ℂ) (hA : A.IsHermitian),
        g 0 = 0 → A = Matrix.diagonal (fun s => (g s : ℂ)) →
        ∀ i1 : Fin (Fintype.card (Fin 2)), i1.val = 0 → 1 ≤ hA.eigenvalues₀ i1 := by
  intro h
  have hA0 : (0 : Matrix (Fin 2) (Fin 2) ℂ) =
      Matrix.diagonal (fun s => (((fun _ => (0 : ℝ)) s : ℝ) : ℂ)) := by simp
  have key := h (fun _ => 0) 0 Matrix.isHermitian_zero rfl (by simp)
    ⟨0, by simp⟩ rfl
  obtain ⟨s, hs⟩ := eigenvalues₀_exists_eq_of_diagonal _ Matrix.isHermitian_zero hA0
    ⟨0, by simp⟩
  rw [hs] at key
  norm_num at key

#check @hasSpectralGap_takes_both_values
#check @spectral_gap_undecidable_published_orientation
#check @tree_orientation_forces_both_values

end PhysProof.S1062CPWGap

/-! ## Kernel guards -/

namespace PhysProof.S1062CPWGap

assert_pure_kernel eigenvalues₀_multiset_of_diagonal
assert_pure_kernel eigenvalues₀_exists_eq_of_diagonal
assert_pure_kernel card_filter_eigenvalues₀_of_diagonal
assert_pure_kernel diagonal_unique_zero_gap
assert_pure_kernel diagonal_second_le
assert_pure_kernel finiteVolumeGap_eq_of_hermitian
assert_pure_kernel finiteVolumeGap_ge_of_diagonal
assert_pure_kernel zeroDesc
assert_pure_kernel zeroDesc_interaction
assert_pure_kernel zeroDesc_interaction_isHermitian
assert_pure_kernel embedBondInteraction_zero_matrix
assert_pure_kernel zeroDesc_finiteVolumeHamiltonian
assert_pure_kernel zeroDesc_finiteVolumeGap
assert_pure_kernel zeroDesc_not_hasSpectralGap
assert_pure_kernel siteValue_eq
assert_pure_kernel eq_of_digits_eq
assert_pure_kernel penaltyDesc
assert_pure_kernel penaltyDesc_interaction
assert_pure_kernel penaltyDesc_interaction_isHermitian
assert_pure_kernel penalty_embed
assert_pure_kernel exists_bond_fst
assert_pure_kernel penaltyCount
assert_pure_kernel penaltyDesc_finiteVolumeHamiltonian
assert_pure_kernel penaltyDesc_hermitian
assert_pure_kernel penaltyCount_zero
assert_pure_kernel exists_site_digit_one
assert_pure_kernel one_le_penaltyCount
assert_pure_kernel two_le_penaltyDesc_dim
assert_pure_kernel penaltyDesc_finiteVolumeGap_ge_one
assert_pure_kernel penaltyDesc_hasSpectralGap
assert_pure_kernel latticeBonds_one_eq
assert_pure_kernel penaltyDesc_finiteVolumeGap_one
assert_pure_kernel pred_succ_mod
assert_pure_kernel two_bonds_fst
assert_pure_kernel two_le_penaltyCount
assert_pure_kernel one_div_two_pow_mod_two
assert_pure_kernel card_filter_image_le_one
assert_pure_kernel penaltyCount_one_le_two
assert_pure_kernel penaltyDesc_finiteVolumeGap_eq_two
assert_pure_kernel hasSpectralGap_takes_both_values
assert_pure_kernel exists_halting_code
assert_pure_kernel exists_nonhalting_code
assert_pure_kernel both_values_of_halting_correspondence
assert_pure_kernel tree_orientation_forces_both_values
assert_pure_kernel published_orientation_forces_both_values
assert_pure_kernel constant_encoding_not_halting_correspondence
assert_pure_kernel not_computablePred_of_halting_reduction
assert_pure_kernel spectral_gap_undecidable_published_orientation
assert_pure_kernel spectral_gap_undecidable_tree_orientation
assert_pure_kernel CPWPublishedOrientationProperty
assert_pure_kernel CPWPublishedOrientationProperty.spectral_gap_undecidable
assert_pure_kernel CPWPublishedOrientationProperty.gap_detector_correct_but_not_universal
assert_pure_kernel undecidable_of_either_orientation
assert_pure_kernel CPWPublishedOrientationProperty.encode
assert_pure_kernel CPWPublishedOrientationProperty.computable
assert_pure_kernel CPWPublishedOrientationProperty.halting
assert_pure_kernel CPWPublishedOrientationProperty.halts_implies_gapped
assert_pure_kernel CPWPublishedOrientationProperty.gapped_implies_halts
assert_pure_kernel CPWPublishedOrientationProperty.gapless_implies_loops
assert_pure_kernel no_encoding_satisfies_both_orientations
assert_pure_kernel idx_inj
assert_pure_kernel succ_mod_inj
assert_pure_kernel card_filter_image_fst_eq_le_one
assert_pure_kernel card_bonds_fst_le_two
assert_pure_kernel card_bonds_fst_eq_two
assert_pure_kernel penaltyCount_eq_two_mul
assert_pure_kernel penaltyDesc_finiteVolumeHamiltonian_eq_two_mul
assert_pure_kernel penaltyCount_eq_two_mul_fails_at_one
assert_pure_kernel not_all_hermitian_gapped
assert_pure_kernel not_all_hermitian_gapless
assert_pure_kernel penaltyDesc_gap_one_not_ge_two
assert_pure_kernel zeroDesc_gap_not_ge_one
assert_pure_kernel penaltyDesc_finiteVolumeGap_zero
assert_pure_kernel counting_without_uniqueness_false

end PhysProof.S1062CPWGap

#print axioms PhysProof.S1062CPWGap.eigenvalues₀_multiset_of_diagonal
#print axioms PhysProof.S1062CPWGap.eigenvalues₀_exists_eq_of_diagonal
#print axioms PhysProof.S1062CPWGap.card_filter_eigenvalues₀_of_diagonal
#print axioms PhysProof.S1062CPWGap.diagonal_unique_zero_gap
#print axioms PhysProof.S1062CPWGap.diagonal_second_le
#print axioms PhysProof.S1062CPWGap.finiteVolumeGap_eq_of_hermitian
#print axioms PhysProof.S1062CPWGap.finiteVolumeGap_ge_of_diagonal
#print axioms PhysProof.S1062CPWGap.zeroDesc
#print axioms PhysProof.S1062CPWGap.zeroDesc_interaction
#print axioms PhysProof.S1062CPWGap.zeroDesc_interaction_isHermitian
#print axioms PhysProof.S1062CPWGap.embedBondInteraction_zero_matrix
#print axioms PhysProof.S1062CPWGap.zeroDesc_finiteVolumeHamiltonian
#print axioms PhysProof.S1062CPWGap.zeroDesc_finiteVolumeGap
#print axioms PhysProof.S1062CPWGap.zeroDesc_not_hasSpectralGap
#print axioms PhysProof.S1062CPWGap.siteValue_eq
#print axioms PhysProof.S1062CPWGap.eq_of_digits_eq
#print axioms PhysProof.S1062CPWGap.penaltyDesc
#print axioms PhysProof.S1062CPWGap.penaltyDesc_interaction
#print axioms PhysProof.S1062CPWGap.penaltyDesc_interaction_isHermitian
#print axioms PhysProof.S1062CPWGap.penalty_embed
#print axioms PhysProof.S1062CPWGap.exists_bond_fst
#print axioms PhysProof.S1062CPWGap.penaltyCount
#print axioms PhysProof.S1062CPWGap.penaltyDesc_finiteVolumeHamiltonian
#print axioms PhysProof.S1062CPWGap.penaltyDesc_hermitian
#print axioms PhysProof.S1062CPWGap.penaltyCount_zero
#print axioms PhysProof.S1062CPWGap.exists_site_digit_one
#print axioms PhysProof.S1062CPWGap.one_le_penaltyCount
#print axioms PhysProof.S1062CPWGap.two_le_penaltyDesc_dim
#print axioms PhysProof.S1062CPWGap.penaltyDesc_finiteVolumeGap_ge_one
#print axioms PhysProof.S1062CPWGap.penaltyDesc_hasSpectralGap
#print axioms PhysProof.S1062CPWGap.latticeBonds_one_eq
#print axioms PhysProof.S1062CPWGap.penaltyDesc_finiteVolumeGap_one
#print axioms PhysProof.S1062CPWGap.pred_succ_mod
#print axioms PhysProof.S1062CPWGap.two_bonds_fst
#print axioms PhysProof.S1062CPWGap.two_le_penaltyCount
#print axioms PhysProof.S1062CPWGap.one_div_two_pow_mod_two
#print axioms PhysProof.S1062CPWGap.card_filter_image_le_one
#print axioms PhysProof.S1062CPWGap.penaltyCount_one_le_two
#print axioms PhysProof.S1062CPWGap.penaltyDesc_finiteVolumeGap_eq_two
#print axioms PhysProof.S1062CPWGap.hasSpectralGap_takes_both_values
#print axioms PhysProof.S1062CPWGap.exists_halting_code
#print axioms PhysProof.S1062CPWGap.exists_nonhalting_code
#print axioms PhysProof.S1062CPWGap.both_values_of_halting_correspondence
#print axioms PhysProof.S1062CPWGap.tree_orientation_forces_both_values
#print axioms PhysProof.S1062CPWGap.published_orientation_forces_both_values
#print axioms PhysProof.S1062CPWGap.constant_encoding_not_halting_correspondence
#print axioms PhysProof.S1062CPWGap.not_computablePred_of_halting_reduction
#print axioms PhysProof.S1062CPWGap.spectral_gap_undecidable_published_orientation
#print axioms PhysProof.S1062CPWGap.spectral_gap_undecidable_tree_orientation
#print axioms PhysProof.S1062CPWGap.CPWPublishedOrientationProperty
#print axioms PhysProof.S1062CPWGap.CPWPublishedOrientationProperty.spectral_gap_undecidable
#print axioms PhysProof.S1062CPWGap.CPWPublishedOrientationProperty.gap_detector_correct_but_not_universal
#print axioms PhysProof.S1062CPWGap.undecidable_of_either_orientation
#print axioms PhysProof.S1062CPWGap.CPWPublishedOrientationProperty.encode
#print axioms PhysProof.S1062CPWGap.CPWPublishedOrientationProperty.computable
#print axioms PhysProof.S1062CPWGap.CPWPublishedOrientationProperty.halting
#print axioms PhysProof.S1062CPWGap.CPWPublishedOrientationProperty.halts_implies_gapped
#print axioms PhysProof.S1062CPWGap.CPWPublishedOrientationProperty.gapped_implies_halts
#print axioms PhysProof.S1062CPWGap.CPWPublishedOrientationProperty.gapless_implies_loops
#print axioms PhysProof.S1062CPWGap.no_encoding_satisfies_both_orientations
#print axioms PhysProof.S1062CPWGap.idx_inj
#print axioms PhysProof.S1062CPWGap.succ_mod_inj
#print axioms PhysProof.S1062CPWGap.card_filter_image_fst_eq_le_one
#print axioms PhysProof.S1062CPWGap.card_bonds_fst_le_two
#print axioms PhysProof.S1062CPWGap.card_bonds_fst_eq_two
#print axioms PhysProof.S1062CPWGap.penaltyCount_eq_two_mul
#print axioms PhysProof.S1062CPWGap.penaltyDesc_finiteVolumeHamiltonian_eq_two_mul
#print axioms PhysProof.S1062CPWGap.penaltyCount_eq_two_mul_fails_at_one
#print axioms PhysProof.S1062CPWGap.not_all_hermitian_gapped
#print axioms PhysProof.S1062CPWGap.not_all_hermitian_gapless
#print axioms PhysProof.S1062CPWGap.penaltyDesc_gap_one_not_ge_two
#print axioms PhysProof.S1062CPWGap.zeroDesc_gap_not_ge_one
#print axioms PhysProof.S1062CPWGap.penaltyDesc_finiteVolumeGap_zero
#print axioms PhysProof.S1062CPWGap.counting_without_uniqueness_false
