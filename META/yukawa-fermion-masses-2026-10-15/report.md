# Keystone K2 — Yukawa Couplings, Charge-Conjugate Higgs Doublet, and Charged Fermion Mass Hierarchy (`YukawaFermionMasses.lean`)

- **Investigation ID:** `yukawa-fermion-masses-2026-10-15`
- **Branch:** `gemini/yukawa-fermion-masses`
- **Owned Paths:** `PhysProof/Physics/GUT/YukawaFermionMasses.lean`, `META/yukawa-fermion-masses-2026-10-15`

## Summary of Results

1. **Charge-Conjugate Higgs Doublet ($\widetilde{\Phi} = i\sigma_2 \Phi^*$):**
   - `chargeConjDoublet`: defines $\widetilde{\Phi} = (\Phi_1^*, -\Phi_0^*)^T$ on `HiggsDoublet`.
   - `chargeConjDoublet_involutive`, `doubletNormSq_chargeConjDoublet`, `electroweakPotential_chargeConjDoublet`: proves $\widetilde{\widetilde{\Phi}} = -\Phi$, norm-squared preservation $\widetilde{\Phi}^\dagger\widetilde{\Phi} = \Phi^\dagger\Phi$, and potential invariance $V(\widetilde{\Phi}) = V(\Phi)$.
   - `chargeConjDoublet_hyperchargePhase`, `chargeConjDoublet_su2Action`: proves $U(1)_Y$ transformation with opposite hypercharge $Y = -1/2$ (`conjHiggsHypercharge`) and fundamental $SU(2)_L$ covariance under `IsSU2Symplectic`.
   - `chargeConjDoublet_unitaryGaugeVEV`, `conjElectricChargeGen_annihilates_chargeConjVEV`: proves VEV alignment in the upper ($T^3 = +1/2$) component and electric charge neutrality $Q_{\widetilde{\Phi}}\widetilde{\Phi}_0(v) = 0$.

2. **Gauge-Invariant Up-Type and Down-Type Yukawa Couplings:**
   - `doubletInner_su2_invariant`, `downYukawaTerm_su2_invariant`, `upYukawaTerm_su2_invariant`: proves $SU(2)_L$ gauge invariance of both $\overline{Q_L}\Phi d_R$ and $\overline{Q_L}\widetilde{\Phi} u_R$.
   - `downYukawaTerm_hypercharge_invariant`, `upYukawaTerm_hypercharge_invariant`: proves $U(1)_Y$ hypercharge invariance when $Y(Q_L) - Y(d_R) = 1/2$ and $Y(Q_L) - Y(u_R) = -1/2$.

3. **Fermion Mass Generation and Unitary-Gauge Goldstone Decoupling:**
   - `fermionMass`, `yukawaCoupling`, `higgsFermionCoupling`, `higgsFermionCoupling_eq_mass_div_vev`: proves $m_f = y_f v / \sqrt{2}$, $y_f = \sqrt{2} m_f / v$, and $g_{hff} = m_f / v$.
   - `downYukawaTerm_radialExcitation`, `upYukawaTerm_radialExcitation`, `goldstone_decoupled_in_unitary_yukawa`: expands around `radialExcitation v h` into Dirac mass terms plus physical Higgs-fermion trilinear interactions with zero Goldstone couplings in unitary gauge.

4. **Certified Empirical Bridge to All Nine Charged Fermions:**
   - Connects directly to `top_mass_world`, `top_mass_cms`, `higgs_vev` (`TopQuarkTest.lean`), `bottom_quark_mass`, `charm_quark_mass`, `strange_quark_mass`, `down_quark_mass`, `up_quark_mass` (`QuarkMassTest.lean`), and `tau_lepton_mass`, `muon_mass_mev`, `electron_mass_mev` (`ParticleZooTest.lean`).
   - Proves `empirical_fermion_mass_recovery`, `yTopWorld_sq_band` ($0.981 < y_t^2 < 0.983$), `yTopWorld_near_unity` ($0.99 < y_t < 1$), `yTopWorld_cms_sq_agreement`, `up_quark_yukawa_hierarchy`, `down_quark_yukawa_hierarchy`, `charged_lepton_yukawa_hierarchy`, `global_charged_fermion_yukawa_ordering` ($0 < y_e < y_u < y_d < y_s < y_\mu < y_c < y_\tau < y_b < y_t < 1$), and `top_electron_yukawa_sq_ratio_gt_ten_pow_eleven` ($10^{11} < y_t^2 / y_e^2$).
