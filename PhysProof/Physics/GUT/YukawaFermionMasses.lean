import Mathlib
import PhysProof.Physics.GUT.ElectroweakHiggs
import PhysProof.Validation.ParticlePhysics.TopQuarkTest
import PhysProof.Validation.ParticlePhysics.QuarkMassTest
import PhysProof.Validation.ParticleZooTest
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Yukawa Couplings, Charge-Conjugate Higgs Doublet, and Charged Fermion Mass Hierarchy

`ElectroweakHiggs.lean` formalizes the complex Higgs doublet $\Phi = (\phi^+, \phi^0)^T$,
its $SU(2)_L \times U(1)_Y$ invariant quartic potential, unitary-gauge vacuum
$\Phi_0(v) = (0, v/\sqrt{2})^T$, and the gauge-boson mass relations $m_W = \tfrac{1}{2} g v$ and
$m_Z = \tfrac{1}{2}\sqrt{g^2 + g'^2}\,v$.

This module completes the fermion sector of Keystone K2 by constructing the Standard Model
Yukawa couplings for both down-type/charged-lepton and up-type fermions, deriving the
spontaneous-symmetry-breaking mass formula $m_f = y_f v / \sqrt{2}$ and the proportional
Higgs–fermion trilinear coupling $g_{hff} = m_f / v$, and bridging the proved relations to
all nine empirical charged-fermion mass measurements in `TopQuarkTest.lean`,
`QuarkMassTest.lean`, and `ParticleZooTest.lean`:

1. **Charge-Conjugate Higgs Doublet $\widetilde{\Phi} = i\sigma_2 \Phi^*$:**
   - `chargeConjDoublet Φ = ![star (Φ 1), -star (Φ 0)]`, satisfying
     `chargeConjDoublet (chargeConjDoublet Φ) = -Φ`,
     `doubletNormSq (chargeConjDoublet Φ) = doubletNormSq Φ`, and
     `electroweakPotential μSq lam (chargeConjDoublet Φ) = electroweakPotential μSq lam Φ`.
   - Opposite hypercharge transformation law (`conjHiggsHypercharge = -1 / 2`):
     `chargeConjDoublet (hyperchargePhase θ higgsHypercharge Φ) =`
     `hyperchargePhase θ conjHiggsHypercharge (chargeConjDoublet Φ)`.
   - $SU(2)_L$ covariance under the symplectic/quaternionic reality condition
     $U_{00}^* = U_{11},\; U_{01}^* = -U_{10}$:
     `chargeConjDoublet (su2Action U Φ) = su2Action U (chargeConjDoublet Φ)`.
   - Unitary-gauge VEV alignment in the upper ($T^3 = +1/2$) component and electric
     charge neutrality $Q_{\widetilde{\Phi}}\widetilde{\Phi}_{\mathrm{VEV}} = 0$
     (`conjElectricChargeGen_annihilates_chargeConjVEV`).

2. **Gauge-Invariant Up-Type and Down-Type Yukawa Terms:**
   - `doubletInner`, `downYukawaTerm`, `upYukawaTerm`: $SU(2)_L \times U(1)_Y$ gauge-invariant
     bilinear-trilinear couplings for down-type quarks / charged leptons (via $\Phi$) and
     up-type quarks (via $\widetilde{\Phi}$).

3. **Fermion Mass Formula and Unitary-Gauge Goldstone Decoupling:**
   - `fermionMass y v = y * v / Real.sqrt 2`, `yukawaCoupling m v = m * Real.sqrt 2 / v`,
     and `higgsFermionCoupling y = y / Real.sqrt 2 = fermionMass y v / v`.
   - `downYukawaTerm_radialExcitation` and `upYukawaTerm_radialExcitation`: expanding around
     `radialExcitation v h` splits into the fermion mass term plus the physical Higgs-boson
     interaction, while `generalHiggsDoublet v 0 0 h = radialExcitation v h` eliminates all
     Goldstone-fermion couplings in unitary gauge.

4. **Certified Empirical Yukawa Hierarchy Across All Nine Charged Fermions:**
   - Connects directly to `top_mass_world`, `top_mass_cms`, `higgs_vev` (`TopQuarkTest.lean`),
     `bottom_quark_mass`, `charm_quark_mass`, `strange_quark_mass`, `down_quark_mass`,
     `up_quark_mass` (`QuarkMassTest.lean`), and `tau_lepton_mass`, `muon_mass_mev`,
     `electron_mass_mev` (`ParticleZooTest.lean`).
   - Proves the near-unity top Yukawa band $0.99 < y_t < 1$, intra-family generation
     hierarchies $y_u < y_c < y_t$, $y_d < y_s < y_b$, $y_e < y_\mu < y_\tau$, the complete
     nine-fermion global ordering $0 < y_e < y_u < y_d < y_s < y_\mu < y_c < y_\tau < y_b < y_t$,
     and the $> 10^{11}$ squared Yukawa dynamic range $y_t^2 / y_e^2 > 10^{11}$.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

noncomputable section

namespace PhysProof
namespace YukawaFermionMasses

open Complex Matrix
open PhysProof.ElectroweakHiggs

/-! ## Section 1: Charge-Conjugate Higgs Doublet $\widetilde{\Phi} = i\sigma_2 \Phi^*$ -/

/-- Fundamental $SU(2)_L$ matrix action on a 2-component doublet. -/
def su2Action (U : Matrix (Fin 2) (Fin 2) ℂ) (Φ : HiggsDoublet) : HiggsDoublet :=
  U.mulVec Φ

/-- $U(1)_Y$ hypercharge phase transformation $\Phi \mapsto e^{i Y \theta} \Phi$ on a
2-component doublet of hypercharge $Y$. -/
def hyperchargePhase (θ Y : ℝ) (Φ : HiggsDoublet) : HiggsDoublet :=
  fun i => Complex.exp (Complex.I * ((Y * θ : ℝ) : ℂ)) * Φ i

/-- Hypercharge of the Standard Model Higgs doublet $\Phi$: $Y = +1/2$. -/
def higgsHypercharge : ℝ := 1 / 2

/-- Hypercharge of the charge-conjugate Higgs doublet $\widetilde{\Phi}$: $Y = -1/2$. -/
def conjHiggsHypercharge : ℝ := -1 / 2

theorem conjHiggsHypercharge_eq_neg : conjHiggsHypercharge = -higgsHypercharge := by
  unfold conjHiggsHypercharge higgsHypercharge
  ring

/-- The charge-conjugate Higgs doublet $\widetilde{\Phi} = i\sigma_2 \Phi^* =
(\Phi_1^*, -\Phi_0^*)^T$, which carries hypercharge $Y = -1/2$ and couples to right-handed
up-type quarks. -/
def chargeConjDoublet (Φ : HiggsDoublet) : HiggsDoublet :=
  ![star (Φ 1), -star (Φ 0)]

@[simp]
theorem chargeConjDoublet_apply_zero (Φ : HiggsDoublet) :
    chargeConjDoublet Φ 0 = star (Φ 1) := rfl

@[simp]
theorem chargeConjDoublet_apply_one (Φ : HiggsDoublet) :
    chargeConjDoublet Φ 1 = -star (Φ 0) := rfl

/-- Applying charge conjugation twice negates the doublet because $(i\sigma_2)^2 = -I_2$. -/
theorem chargeConjDoublet_involutive (Φ : HiggsDoublet) :
    chargeConjDoublet (chargeConjDoublet Φ) = -Φ := by
  ext i
  fin_cases i <;> simp [chargeConjDoublet]

/-- Charge conjugation preserves the Hermitian norm squared $\Phi^\dagger \Phi$. -/
theorem doubletNormSq_chargeConjDoublet (Φ : HiggsDoublet) :
    doubletNormSq (chargeConjDoublet Φ) = doubletNormSq Φ := by
  simp only [doubletNormSq, chargeConjDoublet_apply_zero, chargeConjDoublet_apply_one,
    Complex.star_def, Complex.normSq_neg, Complex.normSq_conj]
  ring

/-- The conjugate Higgs doublet therefore has the exact same Mexican-hat potential energy
$V(\widetilde{\Phi}) = V(\Phi)$ as the original Higgs doublet. -/
theorem electroweakPotential_chargeConjDoublet (μSq lam : ℝ) (Φ : HiggsDoublet) :
    electroweakPotential μSq lam (chargeConjDoublet Φ) = electroweakPotential μSq lam Φ := by
  simp only [electroweakPotential, doubletNormSq_chargeConjDoublet]

/-- Under a $U(1)_Y$ hypercharge phase transformation of $\Phi$ with $Y = +1/2$, the
charge-conjugate doublet $\widetilde{\Phi}$ transforms with opposite hypercharge $Y = -1/2$. -/
theorem chargeConjDoublet_hyperchargePhase (θ : ℝ) (Φ : HiggsDoublet) :
    chargeConjDoublet (hyperchargePhase θ higgsHypercharge Φ) =
      hyperchargePhase θ conjHiggsHypercharge (chargeConjDoublet Φ) := by
  have hconj : star (Complex.exp (Complex.I * ((higgsHypercharge * θ : ℝ) : ℂ))) =
      Complex.exp (Complex.I * ((conjHiggsHypercharge * θ : ℝ) : ℂ)) := by
    rw [Complex.star_def, ← Complex.exp_conj]
    congr 1
    simp only [map_mul, Complex.conj_I, Complex.conj_ofReal, conjHiggsHypercharge_eq_neg]
    push_cast
    ring
  ext i
  fin_cases i
  · simp only [Fin.zero_eta, chargeConjDoublet_apply_zero, hyperchargePhase, star_mul', hconj]
  · simp only [Fin.mk_one, chargeConjDoublet_apply_one, hyperchargePhase, star_mul', hconj]
    ring

/-- A $2 \times 2$ complex matrix satisfies the $SU(2)$ symplectic reality condition
$i\sigma_2 U^* = U (i\sigma_2)$ when $U_{00}^* = U_{11}$ and $U_{01}^* = -U_{10}$. -/
def IsSU2Symplectic (U : Matrix (Fin 2) (Fin 2) ℂ) : Prop :=
  star (U 0 0) = U 1 1 ∧ star (U 0 1) = -U 1 0

/-- For every $U$ satisfying `IsSU2Symplectic U`, the charge-conjugate doublet transforms in
the exact same fundamental $SU(2)_L$ representation as $\Phi$:
$\widetilde{U\Phi} = U\widetilde{\Phi}$. -/
theorem chargeConjDoublet_su2Action {U : Matrix (Fin 2) (Fin 2) ℂ}
    (hU : IsSU2Symplectic U) (Φ : HiggsDoublet) :
    chargeConjDoublet (su2Action U Φ) = su2Action U (chargeConjDoublet Φ) := by
  rcases hU with ⟨h00, h01⟩
  have h11 : star (U 1 1) = U 0 0 := by
    rw [← h00, star_star]
  have h10 : star (U 1 0) = -U 0 1 := by
    have := congrArg star h01
    simp only [star_star, star_neg] at this
    exact neg_eq_iff_eq_neg.mp this.symm
  ext i
  fin_cases i
  · simp only [Fin.zero_eta, chargeConjDoublet_apply_zero, su2Action, mulVec, dotProduct,
      Fin.sum_univ_two, Fin.isValue, star_add, star_mul', chargeConjDoublet_apply_one, h10, h11]
    ring
  · simp only [Fin.mk_one, chargeConjDoublet_apply_one, su2Action, mulVec, dotProduct,
      Fin.sum_univ_two, Fin.isValue, star_add, star_mul', chargeConjDoublet_apply_zero, h00, h01]
    ring

/-- Evaluated at the unitary-gauge VEV $\Phi_0(v) = (0, v/\sqrt{2})^T$, the
charge-conjugate doublet aligns in the upper ($T^3 = +1/2$) component:
$\widetilde{\Phi}_0(v) = (v/\sqrt{2}, 0)^T$. -/
theorem chargeConjDoublet_unitaryGaugeVEV (v : ℝ) :
    chargeConjDoublet (unitaryGaugeVEV v) =
      ![((v / Real.sqrt 2 : ℝ) : ℂ), 0] := by
  ext i
  fin_cases i <;> simp [chargeConjDoublet, unitaryGaugeVEV]

/-- Gell-Mann–Nishijima electric charge generator $Q_{\widetilde{\Phi}} = T^3 - Y =
\operatorname{diag}(0, -1)$ on the $Y = -1/2$ charge-conjugate Higgs doublet. -/
def conjElectricChargeGen : Matrix (Fin 2) (Fin 2) ℂ :=
  weakGen3 - hyperchargeGen

/-- Electric charge neutrality of the charge-conjugate VEV: because the upper component has
$T^3 = +1/2$ and $\widetilde{\Phi}$ has hypercharge $Y = -1/2$, the electric charge operator
$Q_{\widetilde{\Phi}} = T^3 - Y$ annihilates $\widetilde{\Phi}_0(v)$. -/
theorem conjElectricChargeGen_annihilates_chargeConjVEV (v : ℝ) :
    conjElectricChargeGen.mulVec (chargeConjDoublet (unitaryGaugeVEV v)) = 0 := by
  ext i
  fin_cases i <;>
    simp [conjElectricChargeGen, weakGen3, hyperchargeGen,
      chargeConjDoublet, unitaryGaugeVEV, mulVec, dotProduct, Fin.sum_univ_two]

/-! ## Section 2: Gauge-Invariant Up-Type and Down-Type Yukawa Couplings -/

/-- Left-handed fermion $SU(2)_L$ doublet $Q_L = (u_L, d_L)^T$ or $L_L = (\nu_L, e_L)^T$. -/
abbrev FermionDoublet : Type := Fin 2 → ℂ

/-- Right-handed fermion $SU(2)_L$ singlet $u_R$, $d_R$, or $e_R$. -/
abbrev FermionSinglet : Type := ℂ

/-- Hermitian $SU(2)_L$-invariant doublet pairing $\overline{\Psi_L}\Phi =
\Psi_0^* \Phi_0 + \Psi_1^* \Phi_1$. -/
def doubletInner (Ψ Φ : Fin 2 → ℂ) : ℂ :=
  star (Ψ 0) * Φ 0 + star (Ψ 1) * Φ 1

/-- The doublet inner product $\overline{\Psi_L}\Phi$ is invariant under any unitary
$SU(2)_L$ transformation $U \in U(2)$. -/
theorem doubletInner_su2_invariant {U : Matrix (Fin 2) (Fin 2) ℂ}
    (hU : U ∈ Matrix.unitaryGroup (Fin 2) ℂ) (Ψ Φ : Fin 2 → ℂ) :
    doubletInner (su2Action U Ψ) (su2Action U Φ) = doubletInner Ψ Φ := by
  have hUstar : Uᴴ * U = 1 := mem_unitaryGroup_iff'.mp hU
  have h00 : star (U 0 0) * U 0 0 + star (U 1 0) * U 1 0 = 1 := by
    simpa [Matrix.mul_apply, Fin.sum_univ_two, conjTranspose_apply] using
      congrFun (congrFun hUstar 0) 0
  have h11 : star (U 0 1) * U 0 1 + star (U 1 1) * U 1 1 = 1 := by
    simpa [Matrix.mul_apply, Fin.sum_univ_two, conjTranspose_apply] using
      congrFun (congrFun hUstar 1) 1
  have h01 : star (U 0 0) * U 0 1 + star (U 1 0) * U 1 1 = 0 := by
    simpa [Matrix.mul_apply, Fin.sum_univ_two, conjTranspose_apply] using
      congrFun (congrFun hUstar 0) 1
  have h10 : star (U 0 1) * U 0 0 + star (U 1 1) * U 1 0 = 0 := by
    simpa [Matrix.mul_apply, Fin.sum_univ_two, conjTranspose_apply] using
      congrFun (congrFun hUstar 1) 0
  simp only [doubletInner, su2Action, mulVec, dotProduct, Fin.sum_univ_two, Fin.isValue,
    star_add, star_mul']
  calc
    (star (U 0 0) * star (Ψ 0) + star (U 0 1) * star (Ψ 1)) * (U 0 0 * Φ 0 + U 0 1 * Φ 1) +
        (star (U 1 0) * star (Ψ 0) + star (U 1 1) * star (Ψ 1)) * (U 1 0 * Φ 0 + U 1 1 * Φ 1)
      = star (Ψ 0) * Φ 0 * (star (U 0 0) * U 0 0 + star (U 1 0) * U 1 0) +
        star (Ψ 1) * Φ 1 * (star (U 0 1) * U 0 1 + star (U 1 1) * U 1 1) +
        star (Ψ 0) * Φ 1 * (star (U 0 0) * U 0 1 + star (U 1 0) * U 1 1) +
        star (Ψ 1) * Φ 0 * (star (U 0 1) * U 0 0 + star (U 1 1) * U 1 0) := by ring
    _ = star (Ψ 0) * Φ 0 * 1 + star (Ψ 1) * Φ 1 * 1 +
        star (Ψ 0) * Φ 1 * 0 + star (Ψ 1) * Φ 0 * 0 := by
      rw [h00, h11, h01, h10]
    _ = star (Ψ 0) * Φ 0 + star (Ψ 1) * Φ 1 := by ring

/-- Down-type quark (or charged-lepton) Yukawa interaction term
$\mathcal{L}_{Y, d} = y_d\, (\overline{Q_L} \Phi)\, d_R$. -/
def downYukawaTerm (yd : ℝ) (QL : FermionDoublet) (Φ : HiggsDoublet)
    (dR : FermionSinglet) : ℂ :=
  (yd : ℂ) * doubletInner QL Φ * dR

/-- Up-type quark Yukawa interaction term
$\mathcal{L}_{Y, u} = y_u\, (\overline{Q_L} \widetilde{\Phi})\, u_R$. -/
def upYukawaTerm (yu : ℝ) (QL : FermionDoublet) (Φ : HiggsDoublet)
    (uR : FermionSinglet) : ℂ :=
  (yu : ℂ) * doubletInner QL (chargeConjDoublet Φ) * uR

/-- $SU(2)_L$ gauge invariance of the down-type Yukawa term. -/
theorem downYukawaTerm_su2_invariant {U : Matrix (Fin 2) (Fin 2) ℂ}
    (hU : U ∈ Matrix.unitaryGroup (Fin 2) ℂ) (yd : ℝ)
    (QL : FermionDoublet) (Φ : HiggsDoublet) (dR : FermionSinglet) :
    downYukawaTerm yd (su2Action U QL) (su2Action U Φ) dR =
      downYukawaTerm yd QL Φ dR := by
  simp only [downYukawaTerm, doubletInner_su2_invariant hU]

/-- $SU(2)_L$ gauge invariance of the up-type Yukawa term for $U \in SU(2)$. -/
theorem upYukawaTerm_su2_invariant {U : Matrix (Fin 2) (Fin 2) ℂ}
    (hU : U ∈ Matrix.unitaryGroup (Fin 2) ℂ) (hSymp : IsSU2Symplectic U) (yu : ℝ)
    (QL : FermionDoublet) (Φ : HiggsDoublet) (uR : FermionSinglet) :
    upYukawaTerm yu (su2Action U QL) (su2Action U Φ) uR =
      upYukawaTerm yu QL Φ uR := by
  simp only [upYukawaTerm, chargeConjDoublet_su2Action hSymp,
    doubletInner_su2_invariant hU]

/-- $U(1)_Y$ hypercharge phase action on a right-handed fermion singlet. -/
def singletHyperchargePhase (θ Y : ℝ) (ψR : FermionSinglet) : FermionSinglet :=
  Complex.exp (Complex.I * ((Y * θ : ℝ) : ℂ)) * ψR

/-- $U(1)_Y$ hypercharge invariance of the down-type / charged-lepton Yukawa coupling
whenever $Y(Q_L) - Y(d_R) = Y(\Phi) = 1/2$ (both for quarks $1/6 - (-1/3) = 1/2$ and
leptons $-1/2 - (-1) = 1/2$). -/
theorem downYukawaTerm_hypercharge_invariant (θ YQ Yd : ℝ)
    (hY : YQ - Yd = higgsHypercharge) (yd : ℝ)
    (QL : FermionDoublet) (Φ : HiggsDoublet) (dR : FermionSinglet) :
    downYukawaTerm yd (hyperchargePhase θ YQ QL)
      (hyperchargePhase θ higgsHypercharge Φ)
      (singletHyperchargePhase θ Yd dR) =
      downYukawaTerm yd QL Φ dR := by
  have hphase :
      star (Complex.exp (Complex.I * ((YQ * θ : ℝ) : ℂ))) *
        Complex.exp (Complex.I * ((higgsHypercharge * θ : ℝ) : ℂ)) *
        Complex.exp (Complex.I * ((Yd * θ : ℝ) : ℂ)) = 1 := by
    rw [Complex.star_def, ← Complex.exp_conj, ← Complex.exp_add, ← Complex.exp_add]
    have hexp :
        starRingEnd ℂ (Complex.I * ((YQ * θ : ℝ) : ℂ)) +
          Complex.I * ((higgsHypercharge * θ : ℝ) : ℂ) +
          Complex.I * ((Yd * θ : ℝ) : ℂ) = 0 := by
      simp only [map_mul, Complex.conj_I, Complex.conj_ofReal, ← hY]
      push_cast
      ring
    rw [hexp, Complex.exp_zero]
  simp only [downYukawaTerm, doubletInner, hyperchargePhase, singletHyperchargePhase,
    star_mul']
  calc
    (yd : ℂ) * ((star (Complex.exp (Complex.I * ((YQ * θ : ℝ) : ℂ))) * star (QL 0)) *
        (Complex.exp (Complex.I * ((higgsHypercharge * θ : ℝ) : ℂ)) * Φ 0) +
        (star (Complex.exp (Complex.I * ((YQ * θ : ℝ) : ℂ))) * star (QL 1)) *
        (Complex.exp (Complex.I * ((higgsHypercharge * θ : ℝ) : ℂ)) * Φ 1)) *
        (Complex.exp (Complex.I * ((Yd * θ : ℝ) : ℂ)) * dR)
      = ((yd : ℂ) * (star (QL 0) * Φ 0 + star (QL 1) * Φ 1) * dR) *
        (star (Complex.exp (Complex.I * ((YQ * θ : ℝ) : ℂ))) *
          Complex.exp (Complex.I * ((higgsHypercharge * θ : ℝ) : ℂ)) *
          Complex.exp (Complex.I * ((Yd * θ : ℝ) : ℂ))) := by ring
    _ = ((yd : ℂ) * (star (QL 0) * Φ 0 + star (QL 1) * Φ 1) * dR) * 1 := by rw [hphase]
    _ = (yd : ℂ) * (star (QL 0) * Φ 0 + star (QL 1) * Φ 1) * dR := by ring

/-- $U(1)_Y$ hypercharge invariance of the up-type Yukawa coupling whenever
$Y(Q_L) - Y(u_R) = Y(\widetilde{\Phi}) = -1/2$ (satisfied by Standard Model quarks:
$1/6 - 2/3 = -1/2$). -/
theorem upYukawaTerm_hypercharge_invariant (θ YQ Yu : ℝ)
    (hY : YQ - Yu = conjHiggsHypercharge) (yu : ℝ)
    (QL : FermionDoublet) (Φ : HiggsDoublet) (uR : FermionSinglet) :
    upYukawaTerm yu (hyperchargePhase θ YQ QL)
      (hyperchargePhase θ higgsHypercharge Φ)
      (singletHyperchargePhase θ Yu uR) =
      upYukawaTerm yu QL Φ uR := by
  rw [upYukawaTerm, chargeConjDoublet_hyperchargePhase]
  have hphase :
      star (Complex.exp (Complex.I * ((YQ * θ : ℝ) : ℂ))) *
        Complex.exp (Complex.I * ((conjHiggsHypercharge * θ : ℝ) : ℂ)) *
        Complex.exp (Complex.I * ((Yu * θ : ℝ) : ℂ)) = 1 := by
    rw [Complex.star_def, ← Complex.exp_conj, ← Complex.exp_add, ← Complex.exp_add]
    have hexp :
        starRingEnd ℂ (Complex.I * ((YQ * θ : ℝ) : ℂ)) +
          Complex.I * ((conjHiggsHypercharge * θ : ℝ) : ℂ) +
          Complex.I * ((Yu * θ : ℝ) : ℂ) = 0 := by
      simp only [map_mul, Complex.conj_I, Complex.conj_ofReal, ← hY]
      push_cast
      ring
    rw [hexp, Complex.exp_zero]
  simp only [upYukawaTerm, doubletInner, hyperchargePhase, singletHyperchargePhase,
    star_mul']
  calc
    (yu : ℂ) * ((star (Complex.exp (Complex.I * ((YQ * θ : ℝ) : ℂ))) * star (QL 0)) *
        (Complex.exp (Complex.I * ((conjHiggsHypercharge * θ : ℝ) : ℂ)) *
          chargeConjDoublet Φ 0) +
        (star (Complex.exp (Complex.I * ((YQ * θ : ℝ) : ℂ))) * star (QL 1)) *
        (Complex.exp (Complex.I * ((conjHiggsHypercharge * θ : ℝ) : ℂ)) *
          chargeConjDoublet Φ 1)) *
        (Complex.exp (Complex.I * ((Yu * θ : ℝ) : ℂ)) * uR)
      = ((yu : ℂ) * (star (QL 0) * chargeConjDoublet Φ 0 +
          star (QL 1) * chargeConjDoublet Φ 1) * uR) *
        (star (Complex.exp (Complex.I * ((YQ * θ : ℝ) : ℂ))) *
          Complex.exp (Complex.I * ((conjHiggsHypercharge * θ : ℝ) : ℂ)) *
          Complex.exp (Complex.I * ((Yu * θ : ℝ) : ℂ))) := by ring
    _ = ((yu : ℂ) * (star (QL 0) * chargeConjDoublet Φ 0 +
          star (QL 1) * chargeConjDoublet Φ 1) * uR) * 1 := by rw [hphase]
    _ = (yu : ℂ) * (star (QL 0) * chargeConjDoublet Φ 0 +
          star (QL 1) * chargeConjDoublet Φ 1) * uR := by ring

/-! ## Section 3: Spontaneous Symmetry Breaking and Fermion Mass Generation -/

/-- Tree-level Dirac fermion mass generated by Yukawa coupling $y_f$ and Higgs VEV $v$:
$$m_f(y_f, v) = \frac{y_f\, v}{\sqrt{2}}.$$ -/
def fermionMass (y v : ℝ) : ℝ :=
  y * v / Real.sqrt 2

/-- Yukawa coupling extracted from a fermion mass $m_f$ and Higgs VEV $v$:
$$y_f(m_f, v) = \frac{\sqrt{2}\, m_f}{v}.$$ -/
def yukawaCoupling (m v : ℝ) : ℝ :=
  m * Real.sqrt 2 / v

/-- Physical Higgs–fermion trilinear coupling $g_{hff} = y_f / \sqrt{2}$. -/
def higgsFermionCoupling (y : ℝ) : ℝ :=
  y / Real.sqrt 2

theorem fermionMass_yukawaCoupling {v : ℝ} (hv : v ≠ 0) (m : ℝ) :
    fermionMass (yukawaCoupling m v) v = m := by
  have hsqrt : Real.sqrt 2 ≠ 0 := Real.sqrt_ne_zero'.mpr (by norm_num)
  unfold fermionMass yukawaCoupling
  field_simp [hv, hsqrt]

theorem yukawaCoupling_fermionMass {v : ℝ} (hv : v ≠ 0) (y : ℝ) :
    yukawaCoupling (fermionMass y v) v = y := by
  have hsqrt : Real.sqrt 2 ≠ 0 := Real.sqrt_ne_zero'.mpr (by norm_num)
  unfold fermionMass yukawaCoupling
  field_simp [hv, hsqrt]

theorem fermionMass_sq (y v : ℝ) :
    (fermionMass y v) ^ 2 = y ^ 2 * v ^ 2 / 2 := by
  unfold fermionMass
  rw [div_pow, mul_pow, Real.sq_sqrt (by norm_num)]

theorem yukawaCoupling_sq (m v : ℝ) :
    (yukawaCoupling m v) ^ 2 = 2 * m ^ 2 / v ^ 2 := by
  unfold yukawaCoupling
  rw [div_pow, mul_pow, Real.sq_sqrt (by norm_num)]
  ring

/-- Universal Standard Model mass-coupling proportionality: the physical Higgs–fermion
trilinear coupling equals $m_f / v$. -/
theorem higgsFermionCoupling_eq_mass_div_vev {v : ℝ} (hv : v ≠ 0) (y : ℝ) :
    higgsFermionCoupling y = fermionMass y v / v := by
  unfold higgsFermionCoupling fermionMass
  field_simp [hv]

/-- Strict monotonicity of the extracted Yukawa coupling with respect to fermion mass for
$v > 0$. -/
theorem yukawaCoupling_lt_yukawaCoupling {v m₁ m₂ : ℝ} (hv : 0 < v) (hm : m₁ < m₂) :
    yukawaCoupling m₁ v < yukawaCoupling m₂ v := by
  unfold yukawaCoupling
  have hsqrt : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  exact div_lt_div_of_pos_right (mul_lt_mul_of_pos_right hm hsqrt) hv

theorem yukawaCoupling_pos {v m : ℝ} (hv : 0 < v) (hm : 0 < m) :
    0 < yukawaCoupling m v := by
  unfold yukawaCoupling
  have hsqrt : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  exact div_pos (mul_pos hm hsqrt) hv

/-- Evaluating `downYukawaTerm` at `unitaryGaugeVEV v` selects strictly the lower
($T^3 = -1/2$) component $d_L = Q_L(1)$ with coefficient `fermionMass yd v`, while the
upper component $u_L = Q_L(0)$ decouples completely. -/
theorem downYukawaTerm_unitaryGaugeVEV (yd v : ℝ)
    (QL : FermionDoublet) (dR : FermionSinglet) :
    downYukawaTerm yd QL (unitaryGaugeVEV v) dR =
      ((fermionMass yd v : ℝ) : ℂ) * star (QL 1) * dR := by
  simp only [downYukawaTerm, doubletInner, unitaryGaugeVEV, fermionMass,
    Matrix.cons_val_zero, Matrix.cons_val_one, mul_zero, zero_add]
  push_cast
  ring

/-- Evaluating `upYukawaTerm` at `unitaryGaugeVEV v` selects strictly the upper
($T^3 = +1/2$) component $u_L = Q_L(0)$ with coefficient `fermionMass yu v`, while the
lower component $d_L = Q_L(1)$ decouples completely. -/
theorem upYukawaTerm_unitaryGaugeVEV (yu v : ℝ)
    (QL : FermionDoublet) (uR : FermionSinglet) :
    upYukawaTerm yu QL (unitaryGaugeVEV v) uR =
      ((fermionMass yu v : ℝ) : ℂ) * star (QL 0) * uR := by
  simp only [upYukawaTerm, doubletInner, chargeConjDoublet_unitaryGaugeVEV, fermionMass,
    Matrix.cons_val_zero, Matrix.cons_val_one, mul_zero, add_zero]
  push_cast
  ring

/-- Expanding `downYukawaTerm` around the unitary-gauge radial Higgs excitation
$\Phi_H(v, h) = (0, (v + h)/\sqrt{2})^T$ decomposes into the Dirac mass term `fermionMass yd v`
plus the physical Higgs–fermion interaction `higgsFermionCoupling yd * h`. -/
theorem downYukawaTerm_radialExcitation (yd v h : ℝ)
    (QL : FermionDoublet) (dR : FermionSinglet) :
    downYukawaTerm yd QL (radialExcitation v h) dR =
      ((fermionMass yd v : ℝ) : ℂ) * star (QL 1) * dR +
        ((higgsFermionCoupling yd * h : ℝ) : ℂ) * star (QL 1) * dR := by
  rw [radialExcitation, downYukawaTerm_unitaryGaugeVEV]
  unfold fermionMass higgsFermionCoupling
  push_cast
  ring

/-- Expanding `upYukawaTerm` around the unitary-gauge radial Higgs excitation
$\Phi_H(v, h) = (0, (v + h)/\sqrt{2})^T$ decomposes into the Dirac mass term `fermionMass yu v`
plus the physical Higgs–fermion interaction `higgsFermionCoupling yu * h`. -/
theorem upYukawaTerm_radialExcitation (yu v h : ℝ)
    (QL : FermionDoublet) (uR : FermionSinglet) :
    upYukawaTerm yu QL (radialExcitation v h) uR =
      ((fermionMass yu v : ℝ) : ℂ) * star (QL 0) * uR +
        ((higgsFermionCoupling yu * h : ℝ) : ℂ) * star (QL 0) * uR := by
  rw [radialExcitation, upYukawaTerm_unitaryGaugeVEV]
  unfold fermionMass higgsFermionCoupling
  push_cast
  ring

/-- General Higgs doublet parameterized by would-be Goldstone modes $(G^+, G^0)$ and radial
Higgs mode $h$: $\Phi(v, G^+, G^0, h) = (G^+, (v + h + i G^0)/\sqrt{2})^T$. -/
def generalHiggsDoublet (v : ℝ) (Gplus : ℂ) (G0 h : ℝ) : HiggsDoublet :=
  ![Gplus, (((v + h : ℝ) : ℂ) + Complex.I * (G0 : ℂ)) / ((Real.sqrt 2 : ℝ) : ℂ)]

/-- In unitary gauge ($G^+ = 0, G^0 = 0$), `generalHiggsDoublet` reduces to `radialExcitation`,
eliminating all Goldstone-fermion couplings in both the up-type and down-type Yukawa sectors. -/
theorem generalHiggsDoublet_unitary_gauge (v h : ℝ) :
    generalHiggsDoublet v 0 0 h = radialExcitation v h := by
  ext i
  fin_cases i <;>
    simp [generalHiggsDoublet, radialExcitation, unitaryGaugeVEV]

theorem goldstone_decoupled_in_unitary_yukawa (yu yd v h : ℝ)
    (QL : FermionDoublet) (uR dR : FermionSinglet) :
    downYukawaTerm yd QL (generalHiggsDoublet v 0 0 h) dR =
      downYukawaTerm yd QL (radialExcitation v h) dR ∧
    upYukawaTerm yu QL (generalHiggsDoublet v 0 0 h) uR =
      upYukawaTerm yu QL (radialExcitation v h) uR := by
  rw [generalHiggsDoublet_unitary_gauge]
  exact ⟨rfl, rfl⟩

/-! ## Section 4: Empirical Yukawa Hierarchy Across All Nine Charged Fermions -/

/-- Electroweak Higgs VEV in GeV from `TopQuarkTest.higgs_vev` ($246.22\,\mathrm{GeV}$). -/
def vEWGeV : ℝ := higgs_vev.value

/-- Empirical charged-fermion masses converted to GeV from `TopQuarkTest`, `QuarkMassTest`,
and `ParticleZooTest`. -/
def mTopWorldGeV : ℝ := top_mass_world.value
def mTopCMSGeV : ℝ := top_mass_cms.value
def mBottomGeV : ℝ := bottom_quark_mass.value
def mCharmGeV : ℝ := charm_quark_mass.value
def mStrangeGeV : ℝ := strange_quark_mass.value / 1000
def mDownGeV : ℝ := down_quark_mass.value / 1000
def mUpGeV : ℝ := up_quark_mass.value / 1000
def mTauGeV : ℝ := tau_lepton_mass.value / 1000
def mMuonGeV : ℝ := muon_mass_mev.value / 1000
def mElectronGeV : ℝ := electron_mass_mev.value / 1000

/-- Empirical Standard Model Yukawa couplings $y_f = \sqrt{2} m_f / v$ for all nine
charged fermions. -/
def yTopWorld : ℝ := yukawaCoupling mTopWorldGeV vEWGeV
def yTopCMS : ℝ := yukawaCoupling mTopCMSGeV vEWGeV
def yBottom : ℝ := yukawaCoupling mBottomGeV vEWGeV
def yCharm : ℝ := yukawaCoupling mCharmGeV vEWGeV
def yStrange : ℝ := yukawaCoupling mStrangeGeV vEWGeV
def yDown : ℝ := yukawaCoupling mDownGeV vEWGeV
def yUp : ℝ := yukawaCoupling mUpGeV vEWGeV
def yTau : ℝ := yukawaCoupling mTauGeV vEWGeV
def yMuon : ℝ := yukawaCoupling mMuonGeV vEWGeV
def yElectron : ℝ := yukawaCoupling mElectronGeV vEWGeV

/-- Exact recovery of every empirical charged-fermion mass from its Yukawa coupling and the
recorded electroweak VEV $v = 246.22\,\mathrm{GeV}$. -/
theorem empirical_fermion_mass_recovery :
    fermionMass yTopWorld vEWGeV = mTopWorldGeV ∧
    fermionMass yBottom vEWGeV = mBottomGeV ∧
    fermionMass yCharm vEWGeV = mCharmGeV ∧
    fermionMass yStrange vEWGeV = mStrangeGeV ∧
    fermionMass yDown vEWGeV = mDownGeV ∧
    fermionMass yUp vEWGeV = mUpGeV ∧
    fermionMass yTau vEWGeV = mTauGeV ∧
    fermionMass yMuon vEWGeV = mMuonGeV ∧
    fermionMass yElectron vEWGeV = mElectronGeV := by
  have hv : vEWGeV ≠ 0 := by norm_num [vEWGeV, higgs_vev]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    exact fermionMass_yukawaCoupling hv _

/-- Certified squared top-quark Yukawa band:
$0.981 < y_t^2 < 0.983$ for the PDG 2024 world average ($m_t = 172.57\,\mathrm{GeV}$,
$v = 246.22\,\mathrm{GeV}$). -/
theorem yTopWorld_sq_band :
    981 / 1000 < yTopWorld ^ 2 ∧ yTopWorld ^ 2 < 983 / 1000 := by
  rw [yTopWorld, yukawaCoupling_sq]
  norm_num [mTopWorldGeV, vEWGeV, top_mass_world, higgs_vev]

/-- Certified near-unity top-quark Yukawa coupling: $0.99 < y_t < 1$. -/
theorem yTopWorld_near_unity :
    99 / 100 < yTopWorld ∧ yTopWorld < 1 := by
  have hpos : 0 < yTopWorld :=
    yukawaCoupling_pos (by norm_num [vEWGeV, higgs_vev])
      (by norm_num [mTopWorldGeV, top_mass_world])
  have hsq := yTopWorld_sq_band
  constructor
  · nlinarith [hsq.1]
  · nlinarith [hsq.2]

/-- Agreement between the PDG 2024 world-average top Yukawa squared and the CMS 2024
top Yukawa squared to within $10^{-3}$. -/
theorem yTopWorld_cms_sq_agreement :
    |yTopWorld ^ 2 - yTopCMS ^ 2| < 1 / 1000 := by
  rw [yTopWorld, yTopCMS, yukawaCoupling_sq, yukawaCoupling_sq]
  norm_num [mTopWorldGeV, mTopCMSGeV, vEWGeV, top_mass_world, top_mass_cms, higgs_vev]

/-- Strict three-generation hierarchy of the up-type quark Yukawa couplings:
$0 < y_u < y_c < y_t$. -/
theorem up_quark_yukawa_hierarchy :
    0 < yUp ∧ yUp < yCharm ∧ yCharm < yTopWorld := by
  have hv : 0 < vEWGeV := by norm_num [vEWGeV, higgs_vev]
  refine ⟨yukawaCoupling_pos hv (by norm_num [mUpGeV, up_quark_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mUpGeV, mCharmGeV, up_quark_mass, charm_quark_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mCharmGeV, mTopWorldGeV, charm_quark_mass, top_mass_world])⟩

/-- Strict three-generation hierarchy of the down-type quark Yukawa couplings:
$0 < y_d < y_s < y_b$. -/
theorem down_quark_yukawa_hierarchy :
    0 < yDown ∧ yDown < yStrange ∧ yStrange < yBottom := by
  have hv : 0 < vEWGeV := by norm_num [vEWGeV, higgs_vev]
  refine ⟨yukawaCoupling_pos hv (by norm_num [mDownGeV, down_quark_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mDownGeV, mStrangeGeV, down_quark_mass, strange_quark_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mStrangeGeV, mBottomGeV, strange_quark_mass, bottom_quark_mass])⟩

/-- Strict three-generation hierarchy of the charged-lepton Yukawa couplings:
$0 < y_e < y_\mu < y_\tau$. -/
theorem charged_lepton_yukawa_hierarchy :
    0 < yElectron ∧ yElectron < yMuon ∧ yMuon < yTau := by
  have hv : 0 < vEWGeV := by norm_num [vEWGeV, higgs_vev]
  refine ⟨yukawaCoupling_pos hv (by norm_num [mElectronGeV, electron_mass_mev]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mElectronGeV, mMuonGeV, electron_mass_mev, muon_mass_mev]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mMuonGeV, mTauGeV, muon_mass_mev, tau_lepton_mass])⟩

/-- Complete global Yukawa hierarchy across all nine Standard Model charged fermions:
$$0 < y_e < y_u < y_d < y_s < y_\mu < y_c < y_\tau < y_b < y_t < 1.$$ -/
theorem global_charged_fermion_yukawa_ordering :
    0 < yElectron ∧
    yElectron < yUp ∧
    yUp < yDown ∧
    yDown < yStrange ∧
    yStrange < yMuon ∧
    yMuon < yCharm ∧
    yCharm < yTau ∧
    yTau < yBottom ∧
    yBottom < yTopWorld ∧
    yTopWorld < 1 := by
  have hv : 0 < vEWGeV := by norm_num [vEWGeV, higgs_vev]
  refine ⟨yukawaCoupling_pos hv (by norm_num [mElectronGeV, electron_mass_mev]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mElectronGeV, mUpGeV, electron_mass_mev, up_quark_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mUpGeV, mDownGeV, up_quark_mass, down_quark_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mDownGeV, mStrangeGeV, down_quark_mass, strange_quark_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mStrangeGeV, mMuonGeV, strange_quark_mass, muon_mass_mev]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mMuonGeV, mCharmGeV, muon_mass_mev, charm_quark_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mCharmGeV, mTauGeV, charm_quark_mass, tau_lepton_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mTauGeV, mBottomGeV, tau_lepton_mass, bottom_quark_mass]),
    yukawaCoupling_lt_yukawaCoupling hv
      (by norm_num [mBottomGeV, mTopWorldGeV, bottom_quark_mass, top_mass_world]),
    yTopWorld_near_unity.2⟩

/-- The Standard Model Yukawa puzzle in certified numbers: the squared ratio between the
top-quark and electron Yukawa couplings exceeds $10^{11}$. -/
theorem top_electron_yukawa_sq_ratio_gt_ten_pow_eleven :
    10 ^ 11 < yTopWorld ^ 2 / yElectron ^ 2 := by
  rw [yTopWorld, yElectron, yukawaCoupling_sq, yukawaCoupling_sq]
  norm_num [mTopWorldGeV, mElectronGeV, vEWGeV, top_mass_world, electron_mass_mev, higgs_vev]

#check @chargeConjDoublet
#check @doubletNormSq_chargeConjDoublet
#check @chargeConjDoublet_hyperchargePhase
#check @chargeConjDoublet_su2Action
#check @conjElectricChargeGen_annihilates_chargeConjVEV
#check @doubletInner_su2_invariant
#check @downYukawaTerm_su2_invariant
#check @upYukawaTerm_su2_invariant
#check @downYukawaTerm_hypercharge_invariant
#check @upYukawaTerm_hypercharge_invariant
#check @downYukawaTerm_radialExcitation
#check @upYukawaTerm_radialExcitation
#check @goldstone_decoupled_in_unitary_yukawa
#check @yTopWorld_near_unity
#check @global_charged_fermion_yukawa_ordering
#check @top_electron_yukawa_sq_ratio_gt_ten_pow_eleven

assert_no_sorry doubletNormSq_chargeConjDoublet
assert_no_sorry chargeConjDoublet_hyperchargePhase
assert_no_sorry chargeConjDoublet_su2Action
assert_no_sorry conjElectricChargeGen_annihilates_chargeConjVEV
assert_no_sorry doubletInner_su2_invariant
assert_no_sorry downYukawaTerm_su2_invariant
assert_no_sorry upYukawaTerm_su2_invariant
assert_no_sorry downYukawaTerm_hypercharge_invariant
assert_no_sorry upYukawaTerm_hypercharge_invariant
assert_no_sorry downYukawaTerm_radialExcitation
assert_no_sorry upYukawaTerm_radialExcitation
assert_no_sorry goldstone_decoupled_in_unitary_yukawa
assert_no_sorry empirical_fermion_mass_recovery
assert_no_sorry yTopWorld_near_unity
assert_no_sorry global_charged_fermion_yukawa_ordering
assert_no_sorry top_electron_yukawa_sq_ratio_gt_ten_pow_eleven

assert_pure_kernel doubletNormSq_chargeConjDoublet
assert_pure_kernel chargeConjDoublet_hyperchargePhase
assert_pure_kernel chargeConjDoublet_su2Action
assert_pure_kernel conjElectricChargeGen_annihilates_chargeConjVEV
assert_pure_kernel doubletInner_su2_invariant
assert_pure_kernel downYukawaTerm_su2_invariant
assert_pure_kernel upYukawaTerm_su2_invariant
assert_pure_kernel downYukawaTerm_hypercharge_invariant
assert_pure_kernel upYukawaTerm_hypercharge_invariant
assert_pure_kernel downYukawaTerm_radialExcitation
assert_pure_kernel upYukawaTerm_radialExcitation
assert_pure_kernel goldstone_decoupled_in_unitary_yukawa
assert_pure_kernel empirical_fermion_mass_recovery
assert_pure_kernel yTopWorld_near_unity
assert_pure_kernel global_charged_fermion_yukawa_ordering
assert_pure_kernel top_electron_yukawa_sq_ratio_gt_ten_pow_eleven

end YukawaFermionMasses
end PhysProof
