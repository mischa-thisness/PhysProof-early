import PhysProof.Physics.QFT.FreeField.FockAntiunitary

/-!
# Sector and field covariance of the constructed Fock antiunitary

The actual conjugate-linear extension preserves each completed particle sector.
Bounded creation and annihilation operators on individual sectors then earn
intertwining on the genuine finite-particle domain. The mass-shell specialization
sends the real-test scalar field to its spacetime-reflected test.

No continuity of a full unbounded field is assumed, and no generic Wightman CPT
reconstruction is asserted. All preceding definitions and conventions are unchanged.
-/

noncomputable section
open scoped ComplexConjugate

namespace PhysProof.FockAntiunitary

open BoseFockSpace

variable (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

private theorem conjugateLinearMap_ext_pureFock {F : Type*} [NormedAddCommGroup F]
    [NormedSpace ℂ F] (A B : BoseFockSpace H →L⋆[ℂ] F)
    (hab : ∀ n v, A (pureFock H n v) = B (pureFock H n v)) : A = B := by
  have hd := FockIsometricIntertwiner.dense_pureSpan H Set.univ
    (by simpa only [Submodule.span_univ, Submodule.top_coe] using
      (dense_univ : Dense (Set.univ : Set H)))
  apply DFunLike.ext
  exact congrFun (Continuous.ext_on hd A.continuous B.continuous
    (LinearMap.eqOn_span' (f := A.toLinearMap) (g := B.toLinearMap)
      (by rintro x ⟨n, v, _, rfl⟩; exact hab n v)))

private theorem conjugateLinearMap_ext_pureTensor (n : ℕ) {F : Type*}
    [NormedAddCommGroup F] [NormedSpace ℂ F]
    (A B : BosonNParticleSpace H n →L⋆[ℂ] F)
    (hab : ∀ v, A (pureTensor H n v) = B (pureTensor H n v)) : A = B := by
  apply ContinuousLinearMap.ext
  intro y
  refine UniformSpace.Completion.induction_on y
    (isClosed_eq A.continuous B.continuous) (fun a => ?_)
  let C := A.comp (UniformSpace.Completion.toComplL :
    BosonNParticleSpaceAlg H n →L[ℂ] BosonNParticleSpace H n)
  let D := B.comp (UniformSpace.Completion.toComplL :
    BosonNParticleSpaceAlg H n →L[ℂ] BosonNParticleSpace H n)
  have htop : (Submodule.span ℂ (Set.range
      (fun v : Fin n → H => (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg H n))) :
      Submodule ℂ (BosonNParticleSpaceAlg H n)) = ⊤ :=
    SymmetricPower.span_tprod_eq_top ℂ (Fin n) H
  have he : C.toLinearMap = D.toLinearMap := LinearMap.ext_on_range htop hab
  exact DFunLike.congr_fun he a

/-- The actual bounded conjugate-linear map on a fixed completed particle sector. -/
def sector (Θ : AntiunitaryInvolution H) (n : ℕ) :
    BosonNParticleSpace H n →L⋆[ℂ] BosonNParticleSpace H n :=
  (lp.evalCLM ℂ (fun i => BosonNParticleSpace H i) 2 n).comp
    ((lift H Θ).comp
      (lp.singleContinuousLinearMap ℂ (fun i => BosonNParticleSpace H i) 2 n))

theorem sector_pureTensor (Θ : AntiunitaryInvolution H) (n : ℕ) (v : Fin n → H) :
    sector H Θ n (pureTensor H n v) = pureTensor H n (fun i => Θ.toFun (v i)) := by
  change (lift H Θ (pureFock H n v)).1 n = _
  rw [lift_pureFock, pureFock_apply]
  exact lp.single_apply_self 2 n _

/-- Every completed sector is preserved, beyond its algebraic pure tensors. -/
theorem lift_single (Θ : AntiunitaryInvolution H) (n : ℕ) (y : BosonNParticleSpace H n) :
    lift H Θ (lp.single 2 n y) = lp.single 2 n (sector H Θ n y) := by
  let J := lp.singleContinuousLinearMap ℂ (fun i => BosonNParticleSpace H i) 2 n
  have he : (lift H Θ).comp J = J.comp (sector H Θ n) := by
    apply conjugateLinearMap_ext_pureTensor
    intro v
    change lift H Θ (pureFock H n v) = lp.single 2 n (sector H Θ n (pureTensor H n v))
    rw [lift_pureFock, sector_pureTensor, pureFock_apply]
  exact DFunLike.congr_fun he y

/-- Component formula for all completed Fock vectors, including infinite sectors. -/
theorem lift_apply (Θ : AntiunitaryInvolution H) (x : BoseFockSpace H) (n : ℕ) :
    (lift H Θ x).1 n = sector H Θ n (x.1 n) := by
  let E := lp.evalCLM ℂ (fun i => BosonNParticleSpace H i) 2 n
  have he : E.comp (lift H Θ) = (sector H Θ n).comp E := by
    apply conjugateLinearMap_ext_pureFock
    intro m v
    change (lift H Θ (pureFock H m v)).1 n = sector H Θ n ((pureFock H m v).1 n)
    rw [lift_pureFock, pureFock_apply, pureFock_apply]
    by_cases hn : n = m
    · subst n
      rw [lp.single_apply_self, lp.single_apply_self, sector_pureTensor]
    · rw [lp.single_apply_ne 2 m _ hn, lp.single_apply_ne 2 m _ hn, map_zero]
  exact DFunLike.congr_fun he x

theorem lift_mem_finiteParticle (Θ : AntiunitaryInvolution H)
    {x : BoseFockSpace H} (hx : x ∈ finiteParticle H) : lift H Θ x ∈ finiteParticle H := by
  obtain ⟨N, hN⟩ := hx
  refine ⟨N, fun n hn => ?_⟩
  rw [lift_apply, hN n hn, map_zero]

/-- Involutivity makes preservation of the original domain an equivalence. -/
theorem lift_mem_finiteParticle_iff (Θ : AntiunitaryInvolution H) (x : BoseFockSpace H) :
    lift H Θ x ∈ finiteParticle H ↔ x ∈ finiteParticle H := by
  constructor
  · intro hx
    simpa only [lift_lift] using lift_mem_finiteParticle H Θ hx
  · exact lift_mem_finiteParticle H Θ

/-- Creation intertwines as a bounded operator on the whole completed sector. -/
theorem sector_creationH (Θ : AntiunitaryInvolution H) (f : H) (n : ℕ)
    (y : BosonNParticleSpace H n) :
    sector H Θ (n + 1) (creationH H f n y) =
      creationH H (Θ.toFun f) n (sector H Θ n y) := by
  have he : (sector H Θ (n + 1)).comp (creationH H f n) =
      (creationH H (Θ.toFun f) n).comp (sector H Θ n) := by
    apply conjugateLinearMap_ext_pureTensor
    intro v
    simp only [ContinuousLinearMap.comp_apply, creationH_pureTensor, sector_pureTensor]
    congr 1
    funext i
    exact Fin.cases rfl (fun _ => rfl) i
  exact DFunLike.congr_fun he y

/-- Conjugating the contraction coefficients earns annihilation intertwining. -/
theorem sector_annihilationH (Θ : AntiunitaryInvolution H) (f : H) (n : ℕ)
    (y : BosonNParticleSpace H (n + 1)) :
    sector H Θ n (annihilationH H f n y) =
      annihilationH H (Θ.toFun f) n (sector H Θ (n + 1) y) := by
  have he : (sector H Θ n).comp (annihilationH H f n) =
      (annihilationH H (Θ.toFun f) n).comp (sector H Θ (n + 1)) := by
    apply conjugateLinearMap_ext_pureTensor
    intro v
    simp only [ContinuousLinearMap.comp_apply, annihilationH_pureTensor,
      sector_pureTensor, map_sum, map_smulₛₗ, Θ.antiunitary, inner_conj_symm]
  exact DFunLike.congr_fun he y

/-- Creation covariance on the actual finite-particle domain. -/
theorem lift_creation (Θ : AntiunitaryInvolution H) (f : H)
    {x : BoseFockSpace H} (hx : x ∈ finiteParticle H) :
    lift H Θ (creation H f x) = creation H (Θ.toFun f) (lift H Θ x) := by
  apply Subtype.ext
  funext n
  rw [lift_apply]
  cases n with
  | zero => rw [creation_sector0, map_zero, creation_sector0]
  | succ n =>
    rw [DomainEscaper.creation_coe_succ f x hx,
      DomainEscaper.creation_coe_succ (Θ.toFun f) _ (lift_mem_finiteParticle H Θ hx),
      lift_apply, sector_creationH]

/-- Annihilation covariance on the actual finite-particle domain. -/
theorem lift_annihilation (Θ : AntiunitaryInvolution H) (f : H)
    {x : BoseFockSpace H} (hx : x ∈ finiteParticle H) :
    lift H Θ (annihilation H f x) = annihilation H (Θ.toFun f) (lift H Θ x) := by
  apply Subtype.ext
  funext n
  rw [lift_apply, DomainEscaper.annihilation_coe f x hx,
    DomainEscaper.annihilation_coe (Θ.toFun f) _ (lift_mem_finiteParticle H Θ hx),
    lift_apply, sector_annihilationH]

/-- Segal-field covariance is derived from the bounded sector identities. -/
theorem lift_segalField (Θ : AntiunitaryInvolution H) (f : H)
    {x : BoseFockSpace H} (hx : x ∈ finiteParticle H) :
    lift H Θ (segalField f x) = segalField (Θ.toFun f) (lift H Θ x) := by
  change lift H Θ (annihilation H f x + creation H f x) =
    annihilation H (Θ.toFun f) (lift H Θ x) + creation H (Θ.toFun f) (lift H Θ x)
  rw [map_add, lift_annihilation H Θ f hx, lift_creation H Θ f hx]

/-- The actual scalar domain is preserved in both directions. -/
theorem massShell_mem_scalarFPDomain_iff (m : ℝ) (hm : 0 < m) (x : ScalarFockSpace m hm) :
    (massShell m hm).toFun x ∈ scalarFPDomain m hm ↔ x ∈ scalarFPDomain m hm :=
  lift_mem_finiteParticle_iff _ _ x

/-- The constructed massive scalar antiunitary reflects the original real test. -/
theorem massShell_segalFieldFn (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    {x : ScalarFockSpace m hm} (hx : x ∈ scalarFPDomain m hm) :
    (massShell m hm).toFun (segalFieldFn m hm f x) =
      segalFieldFn m hm (PauliJordan.reflect f) ((massShell m hm).toFun x) := by
  change lift _ (MassShellConjugation.involution m hm)
    (segalField (massShellRestriction m hm f) x) =
      segalField (massShellRestriction m hm (PauliJordan.reflect f))
        (lift _ (MassShellConjugation.involution m hm) x)
  rw [lift_segalField _ _ _ hx, MassShellConjugation.involution_apply,
    MassShellConjugation.conjugate_restriction]

/-- The existing actual nonzero imaginary-vacuum control survives this specialization. -/
theorem massShell_imaginary_vacuum_control (m : ℝ) (hm : 0 < m) :
    Complex.I • vacuum (OneParticleSpace m hm) ≠ 0 ∧
      (massShell m hm).toFun (Complex.I • vacuum (OneParticleSpace m hm)) =
        -(Complex.I • vacuum (OneParticleSpace m hm)) ∧
      (massShell m hm).toFun (Complex.I • vacuum (OneParticleSpace m hm)) ≠
        Complex.I • vacuum (OneParticleSpace m hm) := imaginary_vacuum_control _ _

private theorem norm_pureFock_one (f : H) : ‖pureFock H 1 (fun _ => f)‖ = ‖f‖ := by
  rw [← segalWord_singleton, segalWord_cons, segalWord_nil, segalField_vacuum_norm]

/-- A compact nonzero mass-shell L² vector gives a genuine one-particle control:
its Fock vector is fixed, while its nonzero imaginary multiple is negated. -/
theorem compact_oneParticle_control (m : ℝ) (hm : 0 < m) :
    ∃ h : SchwartzMap PauliJordan.Momentum ℂ,
      HasCompactSupport (h : PauliJordan.Momentum → ℂ) ∧ h 0 = 1 ∧
      let u : OneParticleSpace m hm := (h.memLp 2 (massShellMeasure m hm)).toLp h
      let x := pureFock (OneParticleSpace m hm) 1 (fun _ => u)
      u ≠ 0 ∧ ‖x‖ = ‖u‖ ∧ x ≠ 0 ∧ x ∈ scalarFPDomain m hm ∧
        (massShell m hm).toFun x = x ∧
        Complex.I • x ≠ 0 ∧ Complex.I • x ∈ scalarFPDomain m hm ∧
        (massShell m hm).toFun (Complex.I • x) = -(Complex.I • x) ∧
        (massShell m hm).toFun (Complex.I • x) ≠ Complex.I • x := by
  obtain ⟨h, hc, h0, hu, hfix, _⟩ := MassShellConjugation.compact_imaginary_control m hm
  let u : OneParticleSpace m hm := (h.memLp 2 (massShellMeasure m hm)).toLp h
  let x := pureFock (OneParticleSpace m hm) 1 (fun _ => u)
  have hn : ‖x‖ = ‖u‖ := norm_pureFock_one _ u
  have hx : x ≠ 0 := by
    intro hz
    have hz' : ‖u‖ = 0 := by rw [← hn, hz, norm_zero]
    exact hu (norm_eq_zero.mp hz')
  have hmem : x ∈ scalarFPDomain m hm := pureFock_mem_finiteParticle _ _ _
  have hfixed : (massShell m hm).toFun x = x := by
    change (massShell m hm).toFun (pureFock _ 1 (fun _ => u)) = _
    rw [massShell_pureFock]
    have hfixu : MassShellConjugation.conjugate m hm u = u := hfix
    change pureFock _ 1 (fun _ => MassShellConjugation.conjugate m hm u) =
      pureFock _ 1 (fun _ => u)
    simp only [hfixu]
  have hI : Complex.I • x ≠ 0 := smul_ne_zero Complex.I_ne_zero hx
  have hneg : (massShell m hm).toFun (Complex.I • x) = -(Complex.I • x) := by
    change lift _ (MassShellConjugation.involution m hm) (Complex.I • x) = _
    have hfixed' : lift _ (MassShellConjugation.involution m hm) x = x := hfixed
    rw [map_smulₛₗ, hfixed']
    simp
  refine ⟨h, hc, h0, hu, hn, hx, hmem, hfixed, hI,
    (scalarFPDomain m hm).smul_mem _ hmem, hneg, ?_⟩
  intro heq
  have hz : (2 : ℂ) • (Complex.I • x) = 0 := by
    have hn' := hneg.symm.trans heq
    have hs := congrArg (fun w => w + Complex.I • x) hn'
    simpa [two_smul] using hs.symm
  exact hI ((smul_eq_zero.mp hz).resolve_left (by norm_num))

#check sector
#check lift_mem_finiteParticle_iff
#check massShell_segalFieldFn
#check compact_oneParticle_control

example (f : SchwartzSpace4) :
    (massShell 1 one_pos).toFun
      (segalFieldFn 1 one_pos f (vacuum (OneParticleSpace 1 one_pos))) =
    segalFieldFn 1 one_pos (PauliJordan.reflect f) (vacuum (OneParticleSpace 1 one_pos)) := by
  rw [massShell_segalFieldFn _ _ _ (vacuum_mem_finiteParticle _), massShell_vacuum]

assert_pure_kernel sector
assert_pure_kernel sector_pureTensor
assert_pure_kernel lift_single
assert_pure_kernel lift_apply
assert_pure_kernel lift_mem_finiteParticle_iff
assert_pure_kernel sector_creationH
assert_pure_kernel sector_annihilationH
assert_pure_kernel lift_creation
assert_pure_kernel lift_annihilation
assert_pure_kernel lift_segalField
assert_pure_kernel massShell_mem_scalarFPDomain_iff
assert_pure_kernel massShell_segalFieldFn
assert_pure_kernel massShell_imaginary_vacuum_control
assert_pure_kernel compact_oneParticle_control

#print axioms lift_segalField
#print axioms massShell_segalFieldFn
#print axioms compact_oneParticle_control

end PhysProof.FockAntiunitary
