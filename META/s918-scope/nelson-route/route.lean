import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import PhysProof.Analysis.UnboundedOperator.Closure
import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.Analysis.SpecialFunctions.Exponential

/-! # s918 scope — nelson-route decomposition

Retirement route for `PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom`
by the deficiency (basic-criterion) argument, working with the closure `T̄ = closure T`:

* `T` symmetric ⇒ closable; `T̄` closed and symmetric; every `T`-analytic vector is
  `T̄`-analytic (same orbit), so `T̄` has dense analytic vectors.
* (Nelson core) for closed symmetric `S` with dense analytic vectors and `z = ±i`, a vector
  `u ⊥ Ran(S - z)` satisfies `⟪u, S y⟫ = z ⟪u, y⟫` on `D(S)`, hence `⟪u, Sⁿ x⟫ = zⁿ ⟪u, x⟫`
  along every orbit, hence `⟪u, e^{isS} x⟫ = e^{z i s} ⟪u, x⟫`. The unitary step
  `x ↦ e^{isS} x` (|s| < r/4) keeps the vector `S`-analytic with the SAME radius
  (isometry on each uniformly-shifted orbit) and preserves the norm, so it iterates:
  `|e^{z i s}|ᵏ |⟪u,x⟫| ≤ ‖u‖‖x‖` for all `k`, with `|e^{z i s}| > 1` for the right sign
  of `s`. Hence `⟪u, x⟫ = 0` on a dense set, so `u = 0`.
* closed + symmetric + trivial deficiency kernel ⇒ `Ran(S - z) = H` (closed range);
  symmetric + `Ran(S ∓ i) = H` ⇒ self-adjoint (the algebra of `stones_theorem_reverse`).
* `closure T` self-adjoint ⇒ `T` essentially self-adjoint (`Closure.lean`, proved).

Every lemma below is stated with its intended type; bodies marked `sorry` are the build
items. `nelson_from_route` at the bottom has NO sorry of its own. -/

noncomputable section

open PhysProof PhysProof.UnboundedOperator

namespace PhysProof.UnboundedOperator.NelsonRoute

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ## Group A — closure layer -/

/-- R1. Graph membership unpacked. -/
lemma mem_graph_iff' {S : UnboundedOperator H} {a b : H} :
    (a, b) ∈ (S.graph : Set (H × H)) ↔ ∃ h : a ∈ S.domain, S.toFun ⟨a, h⟩ = b := by
  sorry

/-- R2. A symmetric operator is closable. (The proof of `IsSelfAdjoint.isClosable`,
    Adjoint.lean:460, uses only symmetry; copy it.) -/
lemma isClosable_of_isSymmetric {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    T.IsClosable := by
  sorry

/-- R3. The closure of a symmetric operator is symmetric (closed-set / limit argument on
    `closure_graph`). -/
lemma closure_isSymmetric {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    (UnboundedOperator.closure T).IsSymmetric := by
  sorry

/-! ## Group B — orbit transport and uniform shifts -/

/-- R4a. An extension's domain contains every orbit point of the extended operator. -/
lemma ofExtension_mem {T S : UnboundedOperator H} (hST : S.IsExtensionOf T) {x : H}
    (o : AnalyticOrbit T x) (n : ℕ) : o.seq n ∈ S.domain := by
  sorry

/-- R4b. ... and acts on it as `T` does. -/
lemma ofExtension_step {T S : UnboundedOperator H} (hST : S.IsExtensionOf T) {x : H}
    (o : AnalyticOrbit T x) (n : ℕ) :
    S.toFun ⟨o.seq n, ofExtension_mem hST o n⟩ = o.seq (n + 1) := by
  sorry

/-- R4. Orbits transport to extensions with the same sequence and radius (data is genuine;
    only the two Prop fields defer to R4a/R4b). -/
def ofExtension {T S : UnboundedOperator H} (hST : S.IsExtensionOf T) {x : H}
    (o : AnalyticOrbit T x) : AnalyticOrbit S x where
  seq := o.seq
  seq_zero := o.seq_zero
  seq_in_domain := ofExtension_mem hST o
  seq_step := ofExtension_step hST o
  radius := o.radius
  radius_pos := o.radius_pos
  series_summable := o.series_summable

/-- R5. Dense analytic vectors pass to extensions (no sorry: from R4). -/
lemma hasDenseAnalyticVectors_of_extension {T S : UnboundedOperator H}
    (hST : S.IsExtensionOf T) (hd : HasDenseAnalyticVectors T) : HasDenseAnalyticVectors S :=
  hd.mono (fun _ hx => ⟨ofExtension hST hx.some⟩)

/-- R6. Uniform-radius k-fold shift summability: every tail orbit `n ↦ seq (n+k)` converges
    at radius `r/2` (bound `‖seq m‖ ≤ S·m!/rᵐ`, `(n+k)!/n! = k!·C(n+k,k)`,
    `summable_choose_mul_geometric_of_norm_lt_one k (‖1/2‖ < 1)`). The in-house `shift`
    only gives `r/2ᵏ` after `k` steps, which is useless for iteration. -/
lemma summable_nshift {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    Summable (fun n : ℕ => ‖o.seq (n + k)‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ)) := by
  sorry

/-- R6'. The uniform k-fold shift as an orbit of `o.seq k` with radius `o.radius / 2`. -/
def nshift {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    AnalyticOrbit T (o.seq k) where
  seq n := o.seq (n + k)
  seq_zero := by simp
  seq_in_domain n := o.seq_in_domain (n + k)
  seq_step n := by
    rw [o.seq_step (n + k)]; congr 1; omega
  radius := o.radius / 2
  radius_pos := half_pos o.radius_pos
  series_summable := summable_nshift o k

/-- R7. The unitary step: for closed symmetric `S` and `|s| < r/4`, the evolved vector
    `e^{isS}x = o.expOrbit (i s)` is again `S`-analytic with the SAME radius.
    Construction: `seq' n := (nshift o n).expOrbit (i s)`; domain + step from
    `expOrbit_mem_graph_shift` (needs `S` closed) and a `tsum_congr` reindexing;
    `‖seq' n‖ = ‖o.seq n‖` by `norm_expOrbit_unitary` (needs `S` symmetric), so the
    radius-`r` summability is literally `o.series_summable`. -/
lemma unitaryStep {S : UnboundedOperator H} (hc : S.IsClosed) (hsym : S.IsSymmetric) {x : H}
    (o : AnalyticOrbit S x) (s : ℝ) (hs : |s| < o.radius / 4) :
    ∃ o' : AnalyticOrbit S (o.expOrbit (Complex.I * (s : ℂ))), o'.radius = o.radius := by
  sorry

/-! ## Group C — the eigen-functional along orbits -/

/-- R8. An approximate eigen-functional `u` (`⟪u, S y⟫ = c ⟪u, y⟫` on `D(S)`) sees the orbit
    as a geometric sequence. -/
lemma inner_seq_of_eigen {S : UnboundedOperator H} {u : H} {c : ℂ}
    (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (o : AnalyticOrbit S x) (n : ℕ) :
    inner ℂ u (o.seq n) = c ^ n * inner ℂ u x := by
  sorry

/-- R9. ... hence the evolved vector as an exponential: `⟪u, e^{tS}x⟫ = e^{ct} ⟪u, x⟫`
    inside the radius (`inner_x_tsum` + `summable_complex_smul` + the exp series). -/
lemma inner_expOrbit_of_eigen {S : UnboundedOperator H} {u : H} {c : ℂ}
    (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (o : AnalyticOrbit S x) (t : ℂ) (ht : ‖t‖ < o.radius) :
    inner ℂ u (o.expOrbit t) = Complex.exp (c * t) * inner ℂ u x := by
  sorry

/-- R10. Iterating the unitary step `k` times: same radius, same norm, and the eigen-functional
    multiplied by `e^{c i s}` each time (induction from R7, R9, `norm_expOrbit_unitary`). -/
lemma iterate_unitaryStep {S : UnboundedOperator H} (hc : S.IsClosed) (hsym : S.IsSymmetric)
    {u : H} {c : ℂ} (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (o : AnalyticOrbit S x) (s : ℝ) (hs : |s| < o.radius / 4) (k : ℕ) :
    ∃ (φ : H) (o' : AnalyticOrbit S φ), o'.radius = o.radius ∧ ‖φ‖ = ‖x‖ ∧
      inner ℂ u φ = Complex.exp (c * (Complex.I * (s : ℂ))) ^ k * inner ℂ u x := by
  sorry

/-- R11. Growth contradiction: an eigen-functional with non-real eigenvalue annihilates every
    analytic vector (choose `s = ∓ r/8` so `Re(c i s) = -c.im·s > 0`, then
    `|e^{cis}|ᵏ |⟪u,x⟫| ≤ ‖u‖‖x‖` for all `k`; `pow_unbounded_of_one_lt`). -/
lemma inner_eq_zero_of_eigen {S : UnboundedOperator H} (hc : S.IsClosed) (hsym : S.IsSymmetric)
    {u : H} {c : ℂ} (hcim : c.im ≠ 0)
    (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (hx : AnalyticVector S x) : inner ℂ u x = 0 := by
  sorry

/-- R12. Nelson core: trivial deficiency kernel at any non-real `z`
    (`u ⊥ Ran(S - z)` ⇒ `⟪u, S y⟫ = z ⟪u, y⟫` by conjugation; R11 on a dense set;
    `Dense.eq_zero_of_inner_left`). -/
lemma ker_trivial_of_dense_analytic {S : UnboundedOperator H} (hc : S.IsClosed)
    (hsym : S.IsSymmetric) (hd : HasDenseAnalyticVectors S) {z : ℂ} (hz : z.im ≠ 0) :
    ∀ y : H, (∀ x : S.domain, inner ℂ (S.shiftByScalar z x) y = 0) → y = 0 := by
  sorry

/-! ## Group D — the basic criterion -/

/-- R13. Closed symmetric `S`, non-real `z`, trivial kernel of `(S - z)*`:
    `Ran(S - z) = H` (Step 1-4 of `spectrum_real`, Spectrum.lean:593, which use only
    closedness + `norm_shiftByScalar_le`). -/
lemma surjective_shiftByScalar_of_closed_symmetric {S : UnboundedOperator H}
    (hc : S.IsClosed) (hsym : S.IsSymmetric) {z : ℂ} (hz : z.im ≠ 0)
    (hker : ∀ y : H, (∀ x : S.domain, inner ℂ (S.shiftByScalar z x) y = 0) → y = 0) :
    Function.Surjective (S.shiftByScalar z) := by
  sorry

/-- R14. Symmetric + `Ran(S - i) = Ran(S + i) = H` ⇒ self-adjoint (the algebraic core of
    `stones_theorem_reverse`, StonesTheorem.lean:2709, generalised from the generator). -/
lemma isSelfAdjoint_of_isSymmetric_of_surjective {S : UnboundedOperator H}
    (hsym : S.IsSymmetric)
    (hI : Function.Surjective (S.shiftByScalar Complex.I))
    (hnI : Function.Surjective (S.shiftByScalar (-Complex.I))) : S.IsSelfAdjoint := by
  sorry

/-! ## Assembly — no sorry of its own -/

/-- **Nelson's theorem from the route.** Exact statement of
    `nelson_analytic_vector_ess_self_adjoint_axiom`. -/
theorem nelson_from_route (T : UnboundedOperator H) (hsym : T.IsSymmetric)
    (hdense : HasDenseAnalyticVectors T) : T.IsEssSelfAdjoint := by
  have hcl : T.IsClosable := isClosable_of_isSymmetric hsym
  have hSc : (UnboundedOperator.closure T).IsClosed := closure_isClosed hcl
  have hSsym : (UnboundedOperator.closure T).IsSymmetric := closure_isSymmetric hsym
  have hSd : HasDenseAnalyticVectors (UnboundedOperator.closure T) :=
    hasDenseAnalyticVectors_of_extension (closure_isExtension hcl) hdense
  have hIim : (Complex.I).im ≠ 0 := by simp
  have hnIim : (-Complex.I).im ≠ 0 := by simp
  refine isEssSelfAdjoint_of_closure_isSelfAdjoint hcl ?_
  exact isSelfAdjoint_of_isSymmetric_of_surjective hSsym
    (surjective_shiftByScalar_of_closed_symmetric hSc hSsym hIim
      (ker_trivial_of_dense_analytic hSc hSsym hSd hIim))
    (surjective_shiftByScalar_of_closed_symmetric hSc hSsym hnIim
      (ker_trivial_of_dense_analytic hSc hSsym hSd hnIim))

/-- The route's conclusion type is literally the axiom's. -/
example : @nelson_from_route = @nelson_analytic_vector_ess_self_adjoint_axiom := rfl

#print axioms nelson_from_route

end PhysProof.UnboundedOperator.NelsonRoute
