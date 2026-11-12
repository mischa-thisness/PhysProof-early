import PhysProof.Targets.GridIsoperimetry.CircuitAndFamilies

/-!
# Grid Isoperimetry — Separate-Box & Dual-`everyLine` Multi-Family Hierarchies

Continuation of the circuit/multi-family arm (`Core` -> `CircuitAndFamilies` ->
`SeparateBoxUnions`), elaborating in parallel with the perturbation/absorption arm:
- Hypothesis-free left-family narrow-box 4-partition CMI via disjointness transfer.
- Separate-box (`R₁ × S₁`, `R₂ × S₂`) and dual-`everyLine` complement-intersection
  multi-family union entropy, mutual information, and 4-partition CMI hierarchies.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

variable {L : ℕ}

/-! ### Hypothesis-Free Left-Family Narrow-Box 4-Partition CMI and Separate-Box (`R₁ × S₁`, `R₂ × S₂`)
Multi-Family Mutual-Information & 4-Partition CMI Hierarchy (Session 1046)

We establish three structural sharpenings of the multi-family geometric area-law hierarchy:
1. **Automatic `properBox` transfer across disjoint 4-partition complementary-union CMI (4 theorems):**
   When `Disjoint (s.biUnion f) (t.biUnion g)` (or `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`)
   holds and `l₀ ∈ t` (or `m₀ ∈ u`) has `(g l₀)ᶜ ⊆ R × S` with proper strips `S, R`, every site of
   `s.biUnion f` is automatically outside `g l₀` and therefore inside `R × S`. Thus the explicit
   left-family coordinate-support hypotheses `hfS` and `hfR` are eliminated completely (`s.biUnion f`
   requires **zero** geometric or support hypotheses).
2. **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` mutual information and 4-partition CMI
   (8 theorems):**
   When `s.biUnion f` is supported in a proper box `R₁ × S₁` and `t.biUnion g` (or
   `t.biUnion g ∪ u.biUnion h`) is supported in an independent proper box `R₂ × S₂`, the one-sided
   mutual information `I_Ω(F : G) ≤ S_Ω(F) + S_Ω(G)` and 4-partition CMI `I_Ω(F : G | (F ∪ G)ᶜ)`
   satisfy the weighted per-family perimeter bound
   `((min |S₁| |R₁| * log q) * ∑ bdry f) + ((min |S₂| |R₂| * log q) * ∑ bdry g)`
   (and its joint `min (2 * D) (min |Sᵢ| |Rᵢ|)` circuit refinements) even when
   `R₁ ∪ R₂ = S₁ ∪ S₂ = univ` (e.g., opposite-corner singletons `{(0, 0)}` and `{(1, 1)}` at `L = 2`).
3. **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right mutual
   information and 4-partition CMI (12 theorems):**
   When `s.biUnion f` is in proper box `R₁ × S₁` and `t.biUnion g` (or `u.biUnion h`) has an
   `everyLine` anchor whose complement lies in `R₂ × S₂`, the positive pan pays `min |S₁| |R₁|`
   on `f` and `min |S₂| |R₂|` on `g`, while the negative pan `-I_Ω(F : G) ≤ S_Ω(F ∪ G)` uses
   `(F ∪ G)ᶜ ⊆ Gᶜ ⊆ (g l₀)ᶜ ⊆ R₂ × S₂` together with complementary entropy and boundary-union
   subadditivity to bound `S_Ω(F ∪ G)` with slope `min |S₂| |R₂| * log q`, yielding the two-sided
   bound with `max (min |S₁| |R₁|) (min |S₂| |R₂|)` on `f` and purely `min |S₂| |R₂|` on `g`. -/

/-- **Hypothesis-free left-family narrow-box 4-partition complementary-union conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`,
`properStrip` + `everyLine`):**
When `Disjoint (s.biUnion f) (t.biUnion g)` holds, `S` and `R` are proper strips, and at least one
anchor `l₀ ∈ t` has `g l₀` meeting every row and every column with `(g l₀)ᶜ ⊆ R × S`, disjointness
automatically forces `s.biUnion f ⊆ (t.biUnion g)ᶜ ⊆ (g l₀)ᶜ ⊆ R × S` (so **zero** geometric or
support hypotheses are needed on `s.biUnion f` or `g l` for `l ≠ l₀`), yielding
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S := by
    intro k hk i j hij
    apply hSg₀ i j
    intro hgl₀
    exact Finset.disjoint_left.mp hdisj
      (Finset.mem_biUnion.mpr ⟨k, hk, hij⟩)
      (Finset.mem_biUnion.mpr ⟨l₀, hl₀, hgl₀⟩)
  have hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R := by
    intro k hk i j hij
    apply hRg₀ i j
    intro hgl₀
    exact Finset.disjoint_left.mp hdisj
      (Finset.mem_biUnion.mpr ⟨k, hk, hij⟩)
      (Finset.mem_biUnion.mpr ⟨l₀, hl₀, hgl₀⟩)
  exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ hdisj S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Joint dynamical-and-geometric hypothesis-free left-family narrow-box 4-partition CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`, `properStrip` + `everyLine`):**
When `Disjoint (s.biUnion f) (t.biUnion g)` holds, `S` and `R` are proper strips, and `l₀ ∈ t` has
`g l₀` meeting every row and every column with `(g l₀)ᶜ ⊆ R × S` (with zero geometric hypotheses on
`s.biUnion f`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_strip_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
      _ hΩ hdisj S R hproperS hproperR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Hypothesis-free left- and middle-family narrow-box three-family 4-partition CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`,
`properStrip` + `everyLine`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` holds, `S` and `R` are proper strips, and
`m₀ ∈ u` has `h m₀` meeting every row and every column with `(h m₀)ᶜ ⊆ R × S`, **neither**
`s.biUnion f` **nor** `t.biUnion g` requires any geometric or coordinate-support hypothesis, and
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_min_colRow_log_bdry_of_strip_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S := by
    intro k hk i j hij
    apply hSh₀ i j
    intro hhm₀
    exact Finset.disjoint_left.mp hdisj
      (Finset.mem_biUnion.mpr ⟨k, hk, hij⟩)
      (Finset.mem_union_right _ (Finset.mem_biUnion.mpr ⟨m₀, hm₀, hhm₀⟩))
  have hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R := by
    intro k hk i j hij
    apply hRh₀ i j
    intro hhm₀
    exact Finset.disjoint_left.mp hdisj
      (Finset.mem_biUnion.mpr ⟨k, hk, hij⟩)
      (Finset.mem_union_right _ (Finset.mem_biUnion.mpr ⟨m₀, hm₀, hhm₀⟩))
  exact abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ hdisj S R hproperS hproperR hfS hfR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Joint dynamical-and-geometric hypothesis-free left- and middle-family narrow-box three-family
4-partition CMI bound:**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` holds, `S` and `R` are proper strips, and
`m₀ ∈ u` has `h m₀` meeting every row and every column with `(h m₀)ᶜ ⊆ R × S` (with zero geometric
hypotheses on `s.biUnion f` or `t.biUnion g`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_min_depth_strip_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
      gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_union_compl_le_min_colRow_log_bdry_of_strip_everyLine
      _ hΩ hdisj S R hproperS hproperR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` two-family mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g)`):**
When `S₁, R₁` are proper strips supporting `s.biUnion f` and `S₂, R₂` are independent proper strips
supporting `t.biUnion g` (without requiring `S₁ ∪ S₂` or `R₁ ∪ R₂` to be proper), every unit vector
`Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ (s.biUnion f) (t.biUnion g)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ t g S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` two-family
mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g)`):**
Under the hypotheses of `mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ (s.biUnion f) (t.biUnion g)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs t g S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` two-family 4-partition complementary-union
conditional mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)`):**
When `Disjoint (s.biUnion f) (t.biUnion g)` holds, `S₁, R₁` are proper strips supporting `s.biUnion f`,
and `S₂, R₂` are independent proper strips supporting `t.biUnion g`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` two-family
4-partition CMI bound:**
Under the hypotheses of `condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_union_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox
    gs s f t g S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` three-family union mutual-information
bound (`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and both `t.biUnion g` and `u.biUnion h` are
supported in an independent proper box `R₂ × S₂`,
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ t g u h S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox`
three-family union mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
Under the hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
    gs t g u h S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` three-family 4-partition
complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` holds, `s.biUnion f` is in proper box
`R₁ × S₁`, and `t.biUnion g, u.biUnion h` are in proper box `R₂ × S₂`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox`
three-family 4-partition complementary-union CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right one-sided
two-family mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `t.biUnion g` has a percolating anchor
`l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂`,
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ (s.biUnion f) (t.biUnion g)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right one-sided two-family mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ (s.biUnion f) (t.biUnion g)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right two-sided
two-family mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g)|`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `t.biUnion g` has a percolating anchor
`l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂`, the negative pan `-I_Ω(F : G) ≤ S_Ω(F ∪ G)` uses
`(F ∪ G)ᶜ ⊆ Gᶜ ⊆ (g l₀)ᶜ ⊆ R₂ × S₂` together with complementary entropy and boundary-union
subadditivity to bound `S_Ω(F ∪ G)` with slope `min(|S₂|, |R₂|) * log q`, so `t.biUnion g` pays
purely `min(|S₂|, |R₂|) * log q` on both pans while `s.biUnion f` pays
`max (min(|S₁|, |R₁|)) (min(|S₂|, |R₂|)) * log q`:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hpos := mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg := (neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g)).trans
    (vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ s f t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀)
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ : (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ : (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right two-sided two-family mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
    gs s f t g S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg := (neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g)).trans
    (vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
      gs s f t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀)
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbf
  have hle₂ :
      (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right one-sided
two-family 4-partition complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right one-sided two-family 4-partition CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
    gs s f t g S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right two-sided
two-family 4-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right two-sided two-family 4-partition CMI bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
    gs s f t g S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right one-sided
three-family union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `u.biUnion h` has a percolating anchor
`m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on the middle family
`t.biUnion g`),
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ t g u h S₂ R₂ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right one-sided three-family union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine` (with zero
geometric hypotheses on `t.biUnion g`), any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs t g u h S₂ R₂ c D hD hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right two-sided
three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `u.biUnion h` has a percolating anchor
`m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on `t.biUnion g`),
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [← Finset.union_assoc] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g u h S₂ R₂ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ : (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ : (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right two-sided three-family union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine` (with zero
geometric hypotheses on `t.biUnion g`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [← Finset.union_assoc] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
    gs s f t g u h S₂ R₂ c D hD hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbf
  have hle₂ :
      (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right one-sided
three-family complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (forming the 3-partition
`{s.biUnion f, t.biUnion g ∪ u.biUnion h, (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ}`, where
`t.biUnion g` and `u.biUnion h` may overlap unless `Disjoint (t.biUnion g) (u.biUnion h)` is also
assumed) and the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine` (with **zero**
geometric hypotheses on the middle family `t.biUnion g`),
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right one-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right two-sided
three-family complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine` (with **zero**
geometric hypotheses on `t.biUnion g`),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right two-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left / `properBox`-right one-sided
two-family mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g` is
supported in proper box `R₂ × S₂`,
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [mutualInformation_comm, add_comm]
  exact mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ t g s f S₂ R₂ S₁ R₁ hproperS₂ hproperR₂ hgS₂ hgR₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left /
`properBox`-right one-sided two-family mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  rw [mutualInformation_comm, add_comm]
  exact mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
    gs t g s f S₂ R₂ S₁ R₁ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left / `properBox`-right two-sided
two-family mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g)|`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g` is
supported in proper box `R₂ × S₂`, the `everyLine` left family `s.biUnion f` controls the union
complement `(F ∪ G)ᶜ ⊆ (f k₀)ᶜ ⊆ R₁ × S₁` on the negative pan, so `s.biUnion f` pays purely
`min(|S₁|, |R₁|) * log q` on both pans while `t.biUnion g` pays
`max (min(|S₁|, |R₁|)) (min(|S₂|, |R₂|)) * log q`:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  rw [mutualInformation_comm, add_comm, max_comm]
  exact abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ t g s f S₂ R₂ S₁ R₁ hproperS₂ hproperR₂ hgS₂ hgR₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left /
`properBox`-right two-sided two-family mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [mutualInformation_comm, add_comm, max_comm]
  exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
    gs t g s f S₂ R₂ S₁ R₁ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left / `properBox`-right one-sided
two-family 3-partition complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g)` (forming the 3-partition
`{s.biUnion f, t.biUnion g, (s.biUnion f ∪ t.biUnion g)ᶜ}`) and the hypotheses of
`mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left /
`properBox`-right one-sided two-family 3-partition complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_everyLine_properBox
    gs s f t g S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left / `properBox`-right two-sided
two-family 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left /
`properBox`-right two-sided two-family 3-partition complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_everyLine_properBox
    gs s f t g S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left / `properBox`-right one-sided
three-family union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and both
`t.biUnion g` and `u.biUnion h` are supported in proper box `R₂ × S₂`,
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ t g u h S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left /
`properBox`-right one-sided three-family union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
    gs t g u h S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left / `properBox`-right two-sided
three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and both
`t.biUnion g` and `u.biUnion h` are supported in proper box `R₂ × S₂`, the negative pan uses
`(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ⊆ (f k₀)ᶜ ⊆ R₁ × S₁` so `s.biUnion f` pays purely
`min(|S₁|, |R₁|) * log q` on both pans while `t.biUnion g ∪ u.biUnion h` pays
`max (min(|S₁|, |R₁|)) (min(|S₂|, |R₂|)) * log q`:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (t.biUnion g ∪ u.biUnion h)] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ t g u h s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hbgh : 0 ≤ ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m) :=
    add_nonneg (Finset.sum_nonneg (fun l _ => boundary_nonneg (g l)))
      (Finset.sum_nonneg (fun m _ => boundary_nonneg (h m)))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbgh
  have hle₂ :
      (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbgh
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left /
`properBox`-right two-sided three-family union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (t.biUnion g ∪ u.biUnion h)] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
    gs t g u h s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hbgh : 0 ≤ ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m) :=
    add_nonneg (Finset.sum_nonneg (fun l _ => boundary_nonneg (g l)))
      (Finset.sum_nonneg (fun m _ => boundary_nonneg (h m)))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbgh
  have hle₂ :
      (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbgh
  rw [abs_le]
  constructor <;> linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left / `properBox`-right one-sided
three-family complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (forming the 3-partition
`{s.biUnion f, t.biUnion g ∪ u.biUnion h, (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ}`) and the
hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left /
`properBox`-right one-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left / `properBox`-right two-sided
three-family complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left /
`properBox`-right two-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-! ### Dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`) union entropy and
three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) union MI, 3-partition CMI, general CMI, and
tripartite-information hierarchy -/

/-- **Dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`) two-family indexed-union
entropy bound (`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g`
has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (with zero geometric hypotheses on
satellite sets `f k` for `k ≠ k₀` or `g l` for `l ≠ l₀`), the union complement satisfies
`(s.biUnion f ∪ t.biUnion g)ᶜ ⊆ (f k₀)ᶜ ∩ (g l₀)ᶜ`, sharpening the entropy slope to the minimum
of the two box widths:
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rcases le_total (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) with
    h12 | h21
  · rw [min_eq_left h12, Finset.union_comm (s.biUnion f) (t.biUnion g)]
    have h1 := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ t g s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    linarith
  · rw [min_eq_right h21]
    exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ s f t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Joint dynamical-and-geometric dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`)
two-family indexed-union entropy bound:**
Under the hypotheses of
`vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ))
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) with
    hD_le | hbox_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hbox_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
      _ hΩ s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
      hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`) three-family indexed-union
entropy bound (`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`):**
When `t.biUnion g` has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₁ × S₁` and `u.biUnion h`
has a percolating anchor `m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on
`s.biUnion f` or satellite sets `g l` for `l ≠ l₀` and `h m` for `m ≠ m₀`),
`(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ⊆ (g l₀)ᶜ ∩ (h m₀)ᶜ`, so
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₁g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₁)
    (hR₁g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rcases le_total (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) with
    h12 | h21
  · rw [min_eq_left h12]
    have hcomm : s.biUnion f ∪ t.biUnion g ∪ u.biUnion h =
        s.biUnion f ∪ u.biUnion h ∪ t.biUnion g := by
      rw [Finset.union_assoc, Finset.union_comm (t.biUnion g) (u.biUnion h), ← Finset.union_assoc]
    rw [hcomm]
    have h1 := vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ s f u h t g S₁ R₁ hl₀ hrowg₀ hcolg₀ hS₁g₀ hR₁g₀
    linarith
  · rw [min_eq_right h21]
    exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ s f t g u h S₂ R₂ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Joint dynamical-and-geometric dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`)
three-family indexed-union entropy bound:**
Under the hypotheses of
`vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂` (with zero geometric
hypotheses on `s.biUnion f`), any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₁g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₁)
    (hR₁g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ))
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) with
    hD_le | hbox_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hbox_le]
    exact vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
      _ hΩ s f t g u h S₁ R₁ S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₁g₀ hR₁g₀
      hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-right
one-sided three-family union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁`, `t.biUnion g` has a percolating anchor
`l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂`, and `u.biUnion h` has a percolating anchor `m₀ ∈ u` with
`(h m₀)ᶜ ⊆ R₃ × S₃`, the right-hand union `t.biUnion g ∪ u.biUnion h` pays the sharpened slope
`min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q`:
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right one-sided three-family union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
    gs t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-right
two-sided three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, the negative
pan uses `(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ⊆ (g l₀)ᶜ ∩ (h m₀)ᶜ`, so
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ))
          (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [← Finset.union_assoc] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ :
      (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right two-sided three-family union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|))) * log q) *
      ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [← Finset.union_assoc] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    gs s f t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbf
  have hle₂ :
      (min (2 * (D : ℝ))
          (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-right
one-sided three-family complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (forming the 3-partition
`{s.biUnion f, t.biUnion g ∪ u.biUnion h, (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ}`) and the
hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right one-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-right
two-sided three-family complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ))
          (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right two-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|))) * log q) *
      ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine` positive-pan three-family conditional
mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g`
has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on
the conditioning family `u.biUnion h`), `I_Ω(F : G | H) ≤ S_Ω(F ∪ H) + S_Ω(G ∪ H)` gives
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    ((min |S₁| |R₁| + min |S₂| |R₂|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hpos := conditionalMutualInformation_le_add_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (u.biUnion h),
    Finset.union_comm (t.biUnion g) (u.biUnion h)] at hpos
  have hFH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ u h s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ u h t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine`
positive-pan three-family conditional mutual-information bound:**
Under the hypotheses of `condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂`
(with zero geometric hypotheses on `u.biUnion h`), any `D`-bounded-use edge circuit state `Ω`
satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    ((min (2 * D) (min |S₁| |R₁|) + min (2 * D) (min |S₂| |R₂|)) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        ((min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
            min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := conditionalMutualInformation_le_add_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (u.biUnion h),
    Finset.union_comm (t.biUnion g) (u.biUnion h)] at hpos
  have hFH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs u h s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs u h t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) dual-`everyLine` / `properBox`-conditioner
negative-pan three-family conditional mutual-information bound
(`-I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁`, `t.biUnion g` has a
percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂`, and the conditioning family `u.biUnion h` is
supported in proper box `R₃ × S₃`, `-I_Ω(F : G | H) ≤ S_Ω(F ∪ G ∪ H) + S_Ω(H)` gives
`-conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  (min (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
      (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) +
    ((min (min |S₁| |R₁|) (min |S₂| |R₂|) + min |S₃| |R₃|) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    -conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) +
        ((min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hneg := neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hcomm : s.biUnion f ∪ t.biUnion g ∪ u.biUnion h =
      u.biUnion h ∪ s.biUnion f ∪ t.biUnion g := by
    rw [Finset.union_comm (s.biUnion f ∪ t.biUnion g) (u.biUnion h), Finset.union_assoc]
  rw [hcomm] at hneg
  have hFGH := vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ u h s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hH := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ u h S₃ R₃ hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) dual-`everyLine` /
`properBox`-conditioner negative-pan three-family conditional mutual-information bound:**
Under the hypotheses of
`neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`-conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  (min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
      (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) +
    ((min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) + min (2 * D) (min |S₃| |R₃|)) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem neg_condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    -conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) +
        ((min (2 * (D : ℝ))
              (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
            min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hneg := neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃
    _ hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hcomm : s.biUnion f ∪ t.biUnion g ∪ u.biUnion h =
      u.biUnion h ∪ s.biUnion f ∪ t.biUnion g := by
    rw [Finset.union_comm (s.biUnion f ∪ t.biUnion g) (u.biUnion h), Finset.union_assoc]
  rw [hcomm] at hneg
  have hFGH := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    gs u h s f t g S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hH := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs u h S₃ R₃ c D hD hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) dual-`everyLine` / `properBox`-conditioner
two-sided three-family conditional mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`):**
Under the hypotheses of
`neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox`, since
`min w₁ w₂ ≤ w₁` and `min w₁ w₂ ≤ w₂`, `s.biUnion f` pays purely `w₁ * log q` and `t.biUnion g`
pays purely `w₂ * log q`, while `u.biUnion h` pays `max (w₁ + w₂) (min w₁ w₂ + w₃) * log q`:
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (max (min |S₁| |R₁| + min |S₂| |R₂|)
      (min (min |S₁| |R₁|) (min |S₂| |R₂|) + min |S₃| |R₃|) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ))
            (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hpos := condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg := neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hbg : 0 ≤ ∑ l ∈ t, boundary (g l) :=
    Finset.sum_nonneg (fun l _ => boundary_nonneg (g l))
  have hbh : 0 ≤ ∑ m ∈ u, boundary (h m) :=
    Finset.sum_nonneg (fun m _ => boundary_nonneg (h m))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_f :
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_left _ _) hlog) hbf
  have hle_g :
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) ≤
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_right _ _) hlog) hbg
  have hle_h₁ :
      ((min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ))
            (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbh
  have hle_h₂ :
      ((min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
          min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ))
            (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbh
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) dual-`everyLine` /
`properBox`-conditioner two-sided three-family conditional mutual-information bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (max (min (2 * D) (min |S₁| |R₁|) + min (2 * D) (min |S₂| |R₂|))
      (min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) + min (2 * D) (min |S₃| |R₃|)) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion₃_edge_circuit_le_max_min_depth_everyLine₂_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (max (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)))
            (min (2 * (D : ℝ))
                (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hpos := condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg := neg_condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hbg : 0 ≤ ∑ l ∈ t, boundary (g l) :=
    Finset.sum_nonneg (fun l _ => boundary_nonneg (g l))
  have hbh : 0 ≤ ∑ m ∈ u, boundary (h m) :=
    Finset.sum_nonneg (fun m _ => boundary_nonneg (h m))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_f :
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (min_le_left _ _)) hlog) hbf
  have hle_g :
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ l ∈ t, boundary (g l) ≤
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (min_le_right _ _)) hlog) hbg
  have hle_h₁ :
      ((min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
          min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (max (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)))
            (min (2 * (D : ℝ))
                (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbh
  have hle_h₂ :
      ((min (2 * (D : ℝ))
            (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
          min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (max (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)))
            (min (2 * (D : ℝ))
                (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbh
  rw [abs_le]
  constructor <;> linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-middle-and-right
one-sided tripartite-information bound
(`I₃(s.biUnion f : t.biUnion g : u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` (`w₁ = min |S₁| |R₁|`), `t.biUnion g` has
a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (`w₂ = min |S₂| |R₂|`), and `u.biUnion h`
has a percolating anchor `m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₃ × S₃` (`w₃ = min |S₃| |R₃|`,
`w₂₃ = min w₂ w₃`), `I₃(F : G : H) ≤ S_Ω(F) + S_Ω(G) + S_Ω(H) + S_Ω(F ∪ G ∪ H)` gives
`tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  ((w₁ + w₂₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((w₂ + w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((w₃ + w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      ((min (S₁.card : ℝ) (R₁.card : ℝ) +
          min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        ((min (S₂.card : ℝ) (R₂.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (S₃.card : ℝ) (R₃.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hI3 := tripartiteInformation_le_add_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hH := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ u h S₃ R₃ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hFGH := vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-middle-and-right one-sided tripartite-information bound:**
Under the hypotheses of
`tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  ((min (2 * D) w₁ + min (2 * D) w₂₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((min (2 * D) w₂ + min (2 * D) w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((min (2 * D) w₃ + min (2 * D) w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      ((min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
          min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI3 := tripartiteInformation_le_add_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hH := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs u h S₃ R₃ c D hD hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hFGH := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    gs s f t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Non-negativity of mutual information for disjoint grid regions (`0 ≤ I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and disjoint regions `A, B : Finset (Vertex L)`
(`Disjoint A B`), `vonNeumannEntropy_union_le_add` (`S_Ω(A ∪ B) ≤ S_Ω(A) + S_Ω(B)`) implies
`0 ≤ mutualInformation Ω A B`. -/
theorem mutualInformation_nonneg_of_disjoint
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (hAB : Disjoint A B) :
    0 ≤ mutualInformation Ω A B := by
  have hsub := vonNeumannEntropy_union_le_add Ω hΩ A B hAB
  linarith [show mutualInformation Ω A B =
    vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B) from rfl]

/-- **Exact absolute-value identity for mutual information of disjoint grid regions
(`|I_Ω(A : B)| = I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and disjoint regions `A, B : Finset (Vertex L)`
(`Disjoint A B`), `|mutualInformation Ω A B| = mutualInformation Ω A B`. -/
theorem abs_mutualInformation_eq_of_disjoint
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (hAB : Disjoint A B) :
    |mutualInformation Ω A B| = mutualInformation Ω A B :=
  abs_of_nonneg (mutualInformation_nonneg_of_disjoint Ω hΩ A B hAB)

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) disjoint `properBox`-left /
dual-`everyLine`-right two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`, `abs_mutualInformation_eq_of_disjoint`
eliminates the `max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|))` negative-pan surcharge on
`s.biUnion f`:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [abs_mutualInformation_eq_of_disjoint Ω hΩ _ _ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
disjoint `properBox`-left / dual-`everyLine`-right two-sided union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_disjoint_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [abs_mutualInformation_eq_of_disjoint _ hΩ _ _ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right two-sided 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under the exact same hypotheses as
`abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂` (where
`Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` is already required for the 3-partition),
disjoint-region subadditivity drops the `max w₁ (min w₂ w₃)` surcharge on `s.biUnion f` to `w₁`:
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂
    Ω hΩ s f t g u h hdisj S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`properBox`-left / dual-`everyLine`-right two-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_disjoint_properBox_everyLine₂
    gs s f t g u h hdisj S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) disjoint dual-`properBox` union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
When `Disjoint (s.biUnion f) (t.biUnion g)`, `s.biUnion f` is supported in proper box `R₁ × S₁`,
and `t.biUnion g` is supported in proper box `R₂ × S₂` (including cases where the union of the two
families spans every row or every column, so no box proper in both coordinate supports contains that
union), `vonNeumannEntropy_union_le_add` gives
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hsub := vonNeumannEntropy_union_le_add Ω hΩ (s.biUnion f) (t.biUnion g) hdisj
  have hf := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hg := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ t g S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) disjoint dual-`properBox`
union entropy bound:**
Under the hypotheses of
`vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_disjoint_properBox₂
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    vonNeumannEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hsub := vonNeumannEntropy_union_le_add _ hΩ (s.biUnion f) (t.biUnion g) hdisj
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hg := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs t g S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / disjoint dual-`properBox`-right
one-sided union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁`, `t.biUnion g` is
supported in proper box `R₂ × S₂`, `u.biUnion h` is supported in proper box `R₃ × S₃`, and
`Disjoint (t.biUnion g) (u.biUnion h)` (including cases where the union of the two families spans
every row or every column, so no box proper in both coordinate supports contains that union), each
family pays solely its own box width:
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂
    Ω hΩ t g u h hdisj_gh S₂ R₂ S₃ R₃ hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
disjoint dual-`properBox`-right one-sided union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_disjoint_properBox₂
    gs t g u h hdisj_gh S₂ R₂ S₃ R₃ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / disjoint dual-`properBox`-right
two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂`
(where `s.biUnion f` and `t.biUnion g ∪ u.biUnion h` may overlap), combining the positive pan with
`-I_Ω(F : G ∪ H) ≤ S_Ω(F ∪ G ∪ H)` gives
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (max (min |S₁| |R₁|) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    Ω hΩ s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (t.biUnion g ∪ u.biUnion h)] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ t g u h s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hbg : 0 ≤ ∑ l ∈ t, boundary (g l) :=
    Finset.sum_nonneg (fun l _ => boundary_nonneg (g l))
  have hbh : 0 ≤ ∑ m ∈ u, boundary (h m) :=
    Finset.sum_nonneg (fun m _ => boundary_nonneg (h m))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_g₁ :
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbg
  have hle_g₂ :
      (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbg
  have hle_h₁ :
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbh
  have hle_h₂ :
      (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbh
  rw [abs_le]
  constructor <;> linarith

set_option linter.style.longLine false in
/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
disjoint dual-`properBox`-right two-sided union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₃| |R₃|)) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    gs s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (t.biUnion g ∪ u.biUnion h)] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
    gs t g u h s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hbg : 0 ≤ ∑ l ∈ t, boundary (g l) :=
    Finset.sum_nonneg (fun l _ => boundary_nonneg (g l))
  have hbh : 0 ≤ ∑ m ∈ u, boundary (h m) :=
    Finset.sum_nonneg (fun m _ => boundary_nonneg (h m))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_g₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbg
  have hle_g₂ :
      (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbg
  have hle_h₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbh
  have hle_h₂ :
      (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbh
  rw [abs_le]
  constructor <;> linarith

set_option linter.style.longLine false in
/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / disjoint dual-`properBox`-right
one-sided 3-partition complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and
`Disjoint (t.biUnion g) (u.biUnion h)`, each family pays solely its own box width:
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    Ω hΩ s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

set_option linter.style.longLine false in
/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
disjoint dual-`properBox`-right one-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    gs s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

set_option linter.style.longLine false in
/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / disjoint
dual-`properBox`-right two-sided 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and
`Disjoint (t.biUnion g) (u.biUnion h)`, `abs_mutualInformation_eq_of_disjoint` eliminates the
`max w₁ w₂` and `max w₁ w₃` negative-pan surcharges completely, so the two-sided bound pays
purely `w₁, w₂, w₃`:
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj,
    abs_mutualInformation_eq_of_disjoint Ω hΩ _ _ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    Ω hΩ s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

set_option linter.style.longLine false in
/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`everyLine`-left / disjoint dual-`properBox`-right two-sided 3-partition complementary-union CMI
bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_disjoint_properBox₂`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj,
    abs_mutualInformation_eq_of_disjoint _ hΩ _ _ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    gs s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine` (left-and-middle, unrestricted right)
one-sided union mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g`
has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on
`u.biUnion h`),
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ u h t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  rw [Finset.union_comm (u.biUnion h) (t.biUnion g)] at hgh
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine`
(left-and-middle, unrestricted right) one-sided union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs u h t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  rw [Finset.union_comm (u.biUnion h) (t.biUnion g)] at hgh
  linarith

/-- **Surcharge-free separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine` (left-and-middle,
unrestricted right) two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂`
(even for overlapping families `s.biUnion f, t.biUnion g, u.biUnion h` and with **zero** geometric
hypotheses on `u.biUnion h`), because the negative pan `-I_Ω(F : G ∪ H) ≤ S_Ω(F ∪ G ∪ H)` is bounded
by `min w₁ w₂ ≤ w₁, w₂` via `vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂`,
the two-sided bound carries **zero** `max` surcharge:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hcomm : s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h) =
      u.biUnion h ∪ s.biUnion f ∪ t.biUnion g := by
    rw [← Finset.union_assoc, Finset.union_comm (s.biUnion f ∪ t.biUnion g) (u.biUnion h),
      Finset.union_assoc]
  rw [hcomm] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ u h s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hbgh : 0 ≤ ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m) :=
    add_nonneg (Finset.sum_nonneg (fun l _ => boundary_nonneg (g l)))
      (Finset.sum_nonneg (fun m _ => boundary_nonneg (h m)))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_f :
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_left _ _) hlog) hbf
  have hle_gh :
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_right _ _) hlog) hbgh
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric surcharge-free separate-box (`R₁ × S₁`, `R₂ × S₂`)
dual-`everyLine` (left-and-middle, unrestricted right) two-sided union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_compl_log_bdry_of_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hcomm : s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h) =
      u.biUnion h ∪ s.biUnion f ∪ t.biUnion g := by
    rw [← Finset.union_assoc, Finset.union_comm (s.biUnion f ∪ t.biUnion g) (u.biUnion h),
      Finset.union_assoc]
  rw [hcomm] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    gs u h s f t g S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hbgh : 0 ≤ ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m) :=
    add_nonneg (Finset.sum_nonneg (fun l _ => boundary_nonneg (g l)))
      (Finset.sum_nonneg (fun m _ => boundary_nonneg (h m)))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_f :
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (min_le_left _ _)) hlog) hbf
  have hle_gh :
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (min_le_right _ _)) hlog) hbgh
  rw [abs_le]
  constructor <;> linarith

/-- **Separate-box (`R₂ × S₂`, `R₃ × S₃`) dual-`everyLine`-middle-and-right negative-pan
tripartite-information bound (`-I₃(s.biUnion f : t.biUnion g : u.biUnion h)`):**
When `t.biUnion g` has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (`w₂ = min |S₂| |R₂|`)
and `u.biUnion h` has a percolating anchor `m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₃ × S₃` (`w₃ = min |S₃| |R₃|`,
`w₂₃ = min w₂ w₃`), with **zero** geometric hypotheses on `s.biUnion f`,
`-I₃(F : G : H) ≤ S_Ω(F ∪ G) + S_Ω(F ∪ H) + S_Ω(G ∪ H)` gives
`-tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  ((w₂ + w₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((w₂ + w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((w₃ + w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₂ R₂ S₃ R₃ : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    -tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      ((min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        ((min (S₂.card : ℝ) (R₂.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (S₃.card : ℝ) (R₃.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hneg := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hFG := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hFH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f u h S₃ R₃ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₂ × S₂`, `R₃ × S₃`)
dual-`everyLine`-middle-and-right negative-pan tripartite-information bound:**
Under the hypotheses of
`neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`-tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  ((min (2 * D) w₂ + min (2 * D) w₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((min (2 * D) w₂ + min (2 * D) w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((min (2 * D) w₃ + min (2 * D) w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem neg_tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    -tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
          min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hneg := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union
    _ hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hFG := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hFH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f u h S₃ R₃ c D hD hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
    gs t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-middle-and-right
two-sided tripartite-information bound
(`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`):**
Under the hypotheses of `tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`,
both positive and negative pans assign the **exact same** coefficients `(w₂ + w₂₃) * log q` to
`t.biUnion g` and `(w₃ + w₂₃) * log q` to `u.biUnion h` (with zero `max` surcharge on `g` or `h`),
while `s.biUnion f` pays `max (w₁ + w₂₃) (w₂ + w₃) * log q`:
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (max (w₁ + w₂₃) (w₂ + w₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((w₂ + w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((w₃ + w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (max
          (min (S₁.card : ℝ) (R₁.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))
          (min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        ((min (S₂.card : ℝ) (R₂.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (S₃.card : ℝ) (R₃.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hneg := neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      ((min (S₁.card : ℝ) (R₁.card : ℝ) +
          min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (max
            (min (S₁.card : ℝ) (R₁.card : ℝ) +
              min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))
            (min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ :
      ((min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (max
            (min (S₁.card : ℝ) (R₁.card : ℝ) +
              min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))
            (min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-middle-and-right two-sided tripartite-information bound:**
Under the hypotheses of
`abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (max (min (2 * D) w₁ + min (2 * D) w₂₃) (min (2 * D) w₂ + min (2 * D) w₃) * log q) *
      ∑ k ∈ s, boundary (f k) +
    ((min (2 * D) w₂ + min (2 * D) w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((min (2 * D) w₃ + min (2 * D) w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_max_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (max
          (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))))
          (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hneg := neg_tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
    gs s f t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      ((min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
          min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (max
            (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ))
                (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))))
            (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ :
      ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
          min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (max
            (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ))
                (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))))
            (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Intersection-entropy lower bound on mutual information of arbitrary grid regions
(`S_Ω(A ∩ B) ≤ I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)`, entropy submodularity (`vonNeumannEntropy_submodular`) implies
`vonNeumannEntropy Ω (A ∩ B) ≤ mutualInformation Ω A B`. -/
theorem vonNeumannEntropy_inter_le_mutualInformation
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    vonNeumannEntropy Ω (A ∩ B) ≤ mutualInformation Ω A B := by
  have hsub := vonNeumannEntropy_submodular Ω hΩ A B
  linarith [show mutualInformation Ω A B =
    vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B) from rfl]

/-- **Unrestricted non-negativity of mutual information for arbitrary grid regions
(`0 ≤ I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)` (with **no** disjointness hypothesis),
`0 ≤ mutualInformation Ω A B`. -/
theorem mutualInformation_nonneg
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    0 ≤ mutualInformation Ω A B :=
  (vonNeumannEntropy_nonneg Ω hΩ (A ∩ B)).trans
    (vonNeumannEntropy_inter_le_mutualInformation Ω hΩ A B)

/-- **Exact absolute-value identity for mutual information of arbitrary grid regions
(`|I_Ω(A : B)| = I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)` (with **no** disjointness hypothesis),
`|mutualInformation Ω A B| = mutualInformation Ω A B`. -/
theorem abs_mutualInformation_eq
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    |mutualInformation Ω A B| = mutualInformation Ω A B :=
  abs_of_nonneg (mutualInformation_nonneg Ω hΩ A B)

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right two-sided union mutual-information bound for arbitrary overlapping families
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
By `abs_mutualInformation_eq`, both the `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`
hypothesis and the `max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|))` negative-pan
surcharge are eliminated simultaneously:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [abs_mutualInformation_eq Ω hΩ]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`properBox`-left / dual-`everyLine`-right two-sided union mutual-information bound for arbitrary
overlapping families:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [abs_mutualInformation_eq _ hΩ]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) arbitrary-overlap dual-`properBox` union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `t.biUnion g` is supported in proper box
`R₂ × S₂` (with **no** disjointness hypothesis, and including cases where the union of the two
families spans every row or every column, so no box proper in both coordinate supports contains that
union), `vonNeumannEntropy_union_le_add_general` gives
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hsub := vonNeumannEntropy_union_le_add_general Ω hΩ (s.biUnion f) (t.biUnion g)
  have hf := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hg := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ t g S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) arbitrary-overlap
dual-`properBox` union entropy bound:**
Under the hypotheses of
`vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    vonNeumannEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hsub := vonNeumannEntropy_union_le_add_general _ hΩ (s.biUnion f) (t.biUnion g)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hg := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs t g S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / arbitrary-overlap
dual-`properBox`-right one-sided union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁`, `t.biUnion g` is
supported in proper box `R₂ × S₂`, and `u.biUnion h` is supported in proper box `R₃ × S₃` (with
**no** disjointness hypothesis, and including cases where the union of the two right-hand families
spans every row or every column, so no box proper in both coordinate supports contains that union),
each family pays solely its own box width:
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
    Ω hΩ t g u h S₂ R₂ S₃ R₃ hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
arbitrary-overlap dual-`properBox`-right one-sided union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
    gs t g u h S₂ R₂ S₃ R₃ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
arbitrary-overlap dual-`properBox`-right two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂` (with **no**
disjointness hypothesis on any of the three families), `abs_mutualInformation_eq` eliminates the
`max (min |S₁| |R₁|) (min |S₂| |R₂|)` and `max (min |S₁| |R₁|) (min |S₃| |R₃|)` negative-pan
surcharges completely:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [abs_mutualInformation_eq Ω hΩ]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`everyLine`-left / arbitrary-overlap dual-`properBox`-right two-sided union mutual-information
bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [abs_mutualInformation_eq _ hΩ]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / arbitrary-overlap
dual-`properBox`-right one-sided 3-partition complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (with **no** disjointness requirement
between `t.biUnion g` and `u.biUnion h`), each family pays solely its own box width:
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
arbitrary-overlap dual-`properBox`-right one-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
arbitrary-overlap dual-`properBox`-right two-sided 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (with **no** disjointness requirement
between `t.biUnion g` and `u.biUnion h`), `abs_mutualInformation_eq` eliminates the `max w₁ w₂` and
`max w₁ w₃` negative-pan surcharges completely:
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`everyLine`-left / arbitrary-overlap dual-`properBox`-right two-sided 3-partition
complementary-union CMI bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine_properBox₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox` (`properBox₃`) one-sided
union mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁`, `t.biUnion g` is supported in proper box
`R₂ × S₂`, and `u.biUnion h` is supported in proper box `R₃ × S₃` (with **no** disjointness
hypothesis, and including cases where the union of any two or all three families spans every row or
every column, so no box proper in both coordinate supports contains that union), each family pays
solely its own box width:
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
    Ω hΩ t g u h S₂ R₂ S₃ R₃ hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox`
(`properBox₃`) one-sided union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
    gs t g u h S₂ R₂ S₃ R₃ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox` (`properBox₃`)
two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃`
(with **no** disjointness hypothesis), `abs_mutualInformation_eq` gives the exact same surcharge-free
bound for `|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)|`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [abs_mutualInformation_eq Ω hΩ]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
triple-`properBox` (`properBox₃`) two-sided union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox₃
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [abs_mutualInformation_eq _ hΩ]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox` (`properBox₃`) one-sided
3-partition complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (with **no** disjointness requirement
between `t.biUnion g` and `u.biUnion h`), each family pays solely its own box width:
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox`
(`properBox₃`) one-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox₃`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox` (`properBox₃`)
two-sided 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (with **no** disjointness requirement
between `t.biUnion g` and `u.biUnion h`), `abs_mutualInformation_eq` gives the exact same
surcharge-free bound for the two-sided magnitude. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
triple-`properBox` (`properBox₃`) two-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox₃`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox₃
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Overlap-safe left-difference upper bound on mutual information
(`I_Ω(A : B) ≤ S_Ω(A) + S_Ω(A \ B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)`, `abs_vonNeumannEntropy_conditional_le_sdiff` implies
`mutualInformation Ω A B ≤ vonNeumannEntropy Ω A + vonNeumannEntropy Ω (A \ B)`. -/
theorem mutualInformation_le_add_vonNeumannEntropy_sdiff_left
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    mutualInformation Ω A B ≤
      vonNeumannEntropy Ω A + vonNeumannEntropy Ω (A \ B) := by
  have hcond := abs_vonNeumannEntropy_conditional_le_sdiff Ω hΩ A B
  rw [abs_le] at hcond
  linarith [show mutualInformation Ω A B =
    vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B) from rfl,
    hcond.1]

/-- **Overlap-safe right-difference upper bound on mutual information
(`I_Ω(A : B) ≤ S_Ω(B) + S_Ω(B \ A)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)`,
`mutualInformation Ω A B ≤ vonNeumannEntropy Ω B + vonNeumannEntropy Ω (B \ A)`. -/
theorem mutualInformation_le_add_vonNeumannEntropy_sdiff_right
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    mutualInformation Ω A B ≤
      vonNeumannEntropy Ω B + vonNeumannEntropy Ω (B \ A) := by
  rw [mutualInformation_comm]
  exact mutualInformation_le_add_vonNeumannEntropy_sdiff_left Ω hΩ B A


/-! ## Tests and controls (Separate-Box & Dual-`everyLine` Hierarchy) -/

-- Hypothesis-free left-family narrow-box 4-partition CMI witness at `L = 2`:
-- Disjointness + `(g 0)ᶜ = {(0, 0)} ⊆ {0} × {0}` automatically supplies `hfS` and `hfR`.
example :
    |conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))))ᶜ| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        (∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
          ∑ _ ∈ ({0} : Finset (Fin 1)),
            boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))) :=
  abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
    bellGridState bellGridState_norm (by decide) ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (l₀ := 0) (by decide)
    (by decide) (by decide) (by decide) (by decide)

-- Separate-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {1}`) opposite-corner dual-`properBox`
-- 4-partition CMI witness at `L = 2`: `R₁ ∪ R₂ = S₁ ∪ S₂ = univ`, yet each family achieves its
-- own strict `min |Sᵢ| |Rᵢ| = 1 < 2` slope.
example :
    conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 1)} : Finset (Vertex 2)))))ᶜ ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
      (min (({1} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 1)} : Finset (Vertex 2)) :=
  condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox
    bellGridState bellGridState_norm (by decide)
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨0, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)

-- Separate-box (`R₁ × S₁ = {1} × {1}`, `R₂ × S₂ = {0} × {0}`) mixed `properBox`-left /
-- `everyLine`-right two-sided MI witness at `L = 2`: `f 0 = {(1, 1)} ⊆ {1} × {1}` and
-- `g 0 = {(0, 1), (1, 0), (1, 1)}` has `(g 0)ᶜ = {(0, 0)} ⊆ {0} × {0}`.
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))| ≤
      (max
          (min (({1} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
          (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 1)} : Finset (Vertex 2)) +
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)) :=
  abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({1} : Finset (Fin 2)) ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨0, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)
    (l₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)

-- Separate-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {1}`) symmetric `everyLine`-left /
-- `properBox`-right two-sided MI witness at `L = 2`: `f 0 = {(0, 1), (1, 0), (1, 1)}` has
-- `(f 0)ᶜ = {(0, 0)} ⊆ {0} × {0}` and `g 0 = {(1, 1)} ⊆ {1} × {1}`.
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 1)} : Finset (Vertex 2))))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))
          (min (({1} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 1)} : Finset (Vertex 2)) :=
  abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    (k₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    ⟨0, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)

-- Separate-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {1}`) `everyLine`-left /
-- `properBox`-right three-family complementary-union CMI witness at `L = 2`:
-- `f 0 = {(0, 1), (1, 0), (1, 1)}` (`(f 0)ᶜ = {(0, 0)} ⊆ {0} × {0}`) and `g 0 = h 0 = ∅ ⊆ {1} × {1}`.
example :
    |conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2)))))
        ((({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))) ∪
          ((({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2)))) ∪
            (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))))ᶜ| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))
          (min (({1} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        (∑ _ ∈ ({0} : Finset (Fin 1)), boundary (∅ : Finset (Vertex 2)) +
          ∑ _ ∈ ({0} : Finset (Fin 1)), boundary (∅ : Finset (Vertex 2))) :=
  abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox
    bellGridState bellGridState_norm (by decide)
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    (k₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    ⟨0, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide) (by decide) (by decide)

-- Three-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {0}`, `R₃ × S₃ = {0} × {1}`)
-- `properBox`-left / dual-`everyLine`-right two-sided union MI witness at `L = 2`:
-- `f 0 = {(0, 0)} ⊆ {0} × {0}`, `g 0 = {(0, 0), (0, 1), (1, 1)}` (`(g 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`),
-- and `h 0 = {(0, 0), (1, 0), (1, 1)}` (`(h 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`).
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)))))| ≤
      (max (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))
          (min
            (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
            (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
      (min
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
          (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        (∑ _ ∈ ({0} : Finset (Fin 1)),
            boundary ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)) +
          ∑ _ ∈ ({0} : Finset (Fin 1)),
            boundary ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2))) :=
  abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    (l₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    (m₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)

-- Three-box (`R₁ × S₁ = {1} × {0}`, `R₂ × S₂ = {0} × {1}`, `R₃ × S₃ = {0} × {0}`)
-- dual-`everyLine` / `properBox`-conditioner two-sided general CMI witness at `L = 2`:
-- `f 0 = {(0, 0), (0, 1), (1, 1)}` (`(f 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`),
-- `g 0 = {(0, 0), (1, 0), (1, 1)}` (`(g 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`),
-- and `h 0 = {(0, 0)} ⊆ {0} × {0}`.
example :
    |conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0)} : Finset (Vertex 2))))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)) +
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) +
            min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))
          (min
              (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
              (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) +
            min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) :=
  abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    (k₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    (l₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Three-box (`R₁ × S₁ = {1} × {0}`, `R₂ × S₂ = {1} × {0}`, `R₃ × S₃ = {0} × {1}`)
-- `everyLine`-left / disjoint dual-`properBox`-right two-sided union MI witness at `L = 2`:
-- `f 0 = {(0, 0), (0, 1), (1, 1)}` (`(f 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`),
-- `g 0 = {(1, 0)} ⊆ {1} × {0}`, and `h 0 = {(0, 1)} ⊆ {0} × {1}` (`Disjoint (g 0) (h 0)`),
-- where `g 0 ∪ h 0 = {(1, 0), (0, 1)}` spans all rows and columns (no single proper box contains it).
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 0)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2)))))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 0)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
          (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 1)} : Finset (Vertex 2)) :=
  abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(1, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 1)} : Finset (Vertex 2)))
    (by decide)
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    (k₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Three-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {0}`, `R₃ × S₃ = {0} × {1}`)
-- `properBox`-left / dual-`everyLine`-middle-and-right two-sided tripartite-information witness at `L = 2`:
-- `f 0 = {(0, 0)} ⊆ {0} × {0}`, `g 0 = {(0, 0), (0, 1), (1, 1)}` (`(g 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`),
-- and `h 0 = {(0, 0), (1, 0), (1, 1)}` (`(h 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`).
example :
    |tripartiteInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2))))| ≤
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) +
            min
              (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
              (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)))
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) +
            min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
      ((min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) +
          min
            (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
            (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)) +
      ((min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) +
          min
            (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
            (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)) :=
  abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    (l₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    (m₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)

-- Unrestricted overlap intersection-entropy bound (`S_Ω(A ∩ B) ≤ I_Ω(A : B)`) on `bellGridState`
-- at `L = 2` for overlapping two-vertex regions `A = {(0, 0), (0, 1)}` and `B = {(0, 1), (1, 1)}`
-- sharing vertex `(0, 1)`.
example :
    vonNeumannEntropy bellGridState
        (({(0, 0), (0, 1)} : Finset (Vertex 2)) ∩ ({(0, 1), (1, 1)} : Finset (Vertex 2))) ≤
      mutualInformation bellGridState
        ({(0, 0), (0, 1)} : Finset (Vertex 2))
        ({(0, 1), (1, 1)} : Finset (Vertex 2)) :=
  vonNeumannEntropy_inter_le_mutualInformation
    bellGridState bellGridState_norm
    ({(0, 0), (0, 1)} : Finset (Vertex 2))
    ({(0, 1), (1, 1)} : Finset (Vertex 2))

-- Unrestricted three-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {0}`, `R₃ × S₃ = {0} × {1}`)
-- triple-`properBox` (`properBox₃`) surcharge-free two-sided union mutual-information witness
-- at `L = 2` with ZERO disjointness hypotheses (`f 0 = {(0, 0)}`, `g 0 = {(1, 0)}`, `h 0 = {(0, 1)}`).
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 0)} : Finset (Vertex 2))) ∪
          ({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
      (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 0)} : Finset (Vertex 2)) +
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 1)} : Finset (Vertex 2)) :=
  abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(1, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)


#check abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_strip_everyLine
#check abs_condMutualInfo_biUnion_union_compl_le_min_colRow_log_bdry_of_strip_everyLine
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_min_depth_strip_everyLine
#check mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox
#check mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox
#check condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox
#check condMutualInfo_biUnion_compl_union_edge_circuit_le_add_min_depth_properBox
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox
#check mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
#check mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
#check abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
#check condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
#check condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_properBox_everyLine
#check abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_properBox_everyLine
#check abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_properBox_everyLine
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
#check abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine
#check abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine
#check abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine
#check mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox
#check mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_everyLine_properBox
#check abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_everyLine_properBox
#check condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
#check condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_everyLine_properBox
#check abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_everyLine_properBox
#check abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_everyLine_properBox
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
#check abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox
#check abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_properBox
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox
#check abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_everyLine_properBox
#check vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
#check vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
#check vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine₂
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine₂
#check condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
#check condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
#check neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox
#check neg_condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂_properBox
#check abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox
#check abs_condMutualInfo_biUnion₃_edge_circuit_le_max_min_depth_everyLine₂_properBox
#check tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
#check tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check mutualInformation_nonneg_of_disjoint
#check abs_mutualInformation_eq_of_disjoint
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_disjoint_properBox_everyLine₂
#check abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox_everyLine₂
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_disjoint_properBox₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
#check abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_disjoint_properBox₂
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
#check abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine₂
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_compl_log_bdry_of_everyLine₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine₂
#check neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
#check neg_tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
#check abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_max_min_depth_properBox_everyLine₂
#check vonNeumannEntropy_inter_le_mutualInformation
#check mutualInformation_nonneg
#check abs_mutualInformation_eq
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine_properBox₂
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
#check abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_properBox₂
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox₃
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox₃
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
#check abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox₃
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
#check mutualInformation_le_add_vonNeumannEntropy_sdiff_left
#check mutualInformation_le_add_vonNeumannEntropy_sdiff_right

assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_strip_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_min_colRow_log_bdry_of_strip_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_min_depth_strip_everyLine
assert_pure_kernel mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel condMutualInfo_biUnion_compl_union_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
assert_pure_kernel condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_everyLine_properBox
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_everyLine_properBox
assert_pure_kernel condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_everyLine_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_everyLine_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_everyLine_properBox
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
assert_pure_kernel abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_properBox
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_everyLine_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
assert_pure_kernel abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine₂
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine₂
assert_pure_kernel condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
assert_pure_kernel condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
assert_pure_kernel neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox
assert_pure_kernel neg_condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂_properBox
assert_pure_kernel abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox
assert_pure_kernel abs_condMutualInfo_biUnion₃_edge_circuit_le_max_min_depth_everyLine₂_properBox
assert_pure_kernel tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_properBox_everyLine₂
assert_pure_kernel mutualInformation_nonneg_of_disjoint
assert_pure_kernel abs_mutualInformation_eq_of_disjoint
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_disjoint_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine₂
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_compl_log_bdry_of_everyLine₂
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine₂
assert_pure_kernel neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
assert_pure_kernel neg_tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
assert_pure_kernel abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_max_min_depth_properBox_everyLine₂
assert_pure_kernel vonNeumannEntropy_inter_le_mutualInformation
assert_pure_kernel mutualInformation_nonneg
assert_pure_kernel abs_mutualInformation_eq
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox_everyLine₂
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox₃
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox₃
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
assert_pure_kernel mutualInformation_le_add_vonNeumannEntropy_sdiff_left
assert_pure_kernel mutualInformation_le_add_vonNeumannEntropy_sdiff_right
end PhysProof.GridAreaLaw
