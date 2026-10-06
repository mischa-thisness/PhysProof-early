# mutate lens — findings (s913 landing b17079352)

## F00 [info] KERNEL-CHECKED — instrument check passes
mutate_00_instrument.lean (imports StonesTheorem): planted `(1:ℕ)=2 := by decide` → rc=1
"Tactic `decide` proved that the proposition 1 = 2 is false"; planted `sorry` → "warning:
declaration uses `sorry`" (note: backticks, not straight quotes — grep for `uses .sorry`).
Probe compiles in ~1.4 s against current oleans. #print axioms eq_of_generator_eq =
[propext, Classical.choice, Quot.sound].

## F01 [info] KERNEL-CHECKED — stones_theorem_bijection_nontrivial_axiom: 3/3 mutants killed, 3/3 kernel-refuted
mutate_01a_bijection_dies.lean: verbatim `_m` copy compiles, #print axioms = [propext, Classical.choice, Quot.sound].
Mutants with the ORIGINAL proof body all die INSIDE their own declaration (type mismatch at the
mutated conjunct; lines 27, 39, 53): M1a conjunct 2 → "Φ constant"; M1b conjunct 1 negated;
M1c conjunct 2 → "generator domain = ⊥".
mutate_01b_bijection_refute.lean (rc=0, no sorry, kernel three on all): ¬StonesProp_m1a ℂ (Φ injective +
phaseGroup/trivialGroup generators distinct), ¬StonesProp_m1b (any H, any group G), ¬StonesProp_m1c ℂ
(generator domain is dense; ⊥ is not). All three are FALSITY CONTROLS.

## F02 [low] KERNEL-CHECKED — conjunct 1 of StonesBijectionNontrivialProperty is a tautology of the subtype
`∀ G, (Φ.symm G).val.IsSelfAdjoint` holds for EVERY equiv Φ by `(Φ.symm G).property` (m1b_refuted_general
proves the negation false on every H from just one group G, with no reference to Stone). The landed
theorem's proof discharges it exactly so (`fun G => (stonesEquivB.symm G).property`). Pre-existing
(iter-12 statement, StonesTheorem.lean:2878), not introduced by s913; the content of the property is
conjunct 2 + the equiv. Docstring at :3683 calls it "reverse-direction self-adjointness ... is
stones_theorem_reverse (the subtype property of Φ.symm G)" — accurate, but a reader may take
conjunct 1 as carrying the reverse direction of Stone; it does not (stones_theorem_reverse is only
needed to BUILD Φ.symm, i.e. it lives in conjunct 0, the equiv).

## F03 [info] KERNEL-CHECKED — BorelPVM.generator_stoneGroupB: 3/3 symbol mutants killed, 3/3 kernel-refuted
mutate_02a_generator_dies.lean: verbatim `_m` copy compiles (kernel three). Mutants with the ORIGINAL
proof: M2a symbol idℂ → -idℂ, M2b idℂ → 2·idℂ, M2c group side → stoneGroupB (dirac (-1)); every one
errors INSIDE its own declaration ("Application type mismatch" at the domain-membership lemmas, lines
40/45/47, 58/63/65, 76/78).
mutate_02b_generator_refute.lean (rc=0, kernel three): the mutated statements are FALSE on every
nontrivial H, witnessed at E = dirac 1 — M2a forces -⟪x,x⟫ = ⟪x,x⟫, M2b forces 2⟪x,x⟫ = ⟪x,x⟫ (via
the helper symbol_eq_of_unbOperatorB_dirac_eq: equal Dirac calculi ⇒ symbols agree at the atom),
M2c contradicts idOp_ne_unbOperatorB_dirac_neg. All three are FALSITY CONTROLS. Note these
refutations USE the landed theorem (rewrite by generator_stoneGroupB) to move to the calculus side;
the falsity of the mutants is therefore established relative to the landed identification plus the
Dirac model — legitimate since generator_stoneGroupB is kernel-checked.

## F04 [info] KERNEL-CHECKED — StronglyContUnitaryGroup.eq_of_generator_eq: 4/4 hypothesis mutants killed, 4/4 kernel-refuted
mutate_03a_uniq_dies.lean: verbatim `_m` copy compiles (kernel three). Hypothesis mutants with the
ORIGINAL proof — M3a `G₁.U 0 = G₂.U 0`, M3b `G₁.U (2π) = G₂.U (2π)`, M3c `G₁.generator.domain =
G₂.generator.domain`, M3d `IsSelfAdjoint ∧ IsSelfAdjoint` (tautology) — all die INSIDE their own
declaration at the call to toClm_apply_eq_of_generator_eq (lines 22/30/38/46).
mutate_03b_uniq_refute.lean + mutate_03c_uniq_domain_refute.lean (rc=0, kernel three): each mutated
statement is FALSE on ℂ, witnessed by phaseGroup ≠ trivialGroup — U(0) agree (map_zero), U(2π) agree
(exp(2πi)=1), generator domains agree (both ⊤: a dense submodule of ℂ over ℂ is ⊤ —
generator_domain_eq_top_on_C), both generators self-adjoint (stones_theorem_reverse). All FALSITY
CONTROLS. The theorem is therefore sensitive to the full generator (graph) equality, not to any of
these weaker proxies.

## F05 [info] KERNEL-CHECKED — BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero: 3/3 band mutants killed, 3/3 kernel-refuted
mutate_04a_band_dies.lean: verbatim `_m` copy compiles (kernel three). Band mutants with the ORIGINAL
proof — M4a band → right half-band (l, l+ε); M4b band → displaced band (l+ε, l+2ε); M4c conclusion
point l → l+ε — all die INSIDE their own declaration at bandInv_left/right_inverse (lines 42/47,
66/71, 97/98/101).
mutate_04b_band_refute.lean (rc=0, kernel three): each mutated statement is FALSE on every nontrivial
H at a Dirac PVM: dirac 0 has zero projection on (0,1) and on (1,2) yet 0 ∈ σ(∫λ dδ₀); dirac 1 has
zero projection on (-1,1) yet 1 ∈ σ(∫λ dδ₁) (atom membership via the landed
mem_spectrum_unbOperatorB_idℂ_iff + id ≠ zero). All FALSITY CONTROLS.
REASONED (not kernel-checked): the singleton mutant "E({l}) = 0 ⇒ l ∈ ρ" is false (continuous
spectrum) but no continuous-spectrum BorelPVM instance is in the tree to refute it; the proof
would die (bandInv lemmas are stated on the open band). Skipped, recorded here.

## F06 [info] KERNEL-CHECKED — spectralMeasure_supportsSpectrum: 3/3 predicate mutants killed, 3/3 kernel-refuted on N_max
mutate_05a_support_dies.lean: verbatim `_m` copy (def + theorem) compiles (kernel three). Predicate
mutants with the ORIGINAL proof — M5a `≠ zero` → `= zero`, M5b `0 < ε` dropped, M5c spectrum →
resolventSet — die INSIDE their declarations (introN fails / `hl hres` not a function; lines 33, 48, 70).
mutate_05b_support_refute.lean (rc=0, kernel three) at the legacy instance
diagOpMaxSpectralMeasure (n ↦ n) for numberOperatorMax on ℓ²: M5a refuted (band (0,2) around the
eigenvalue 1 is nonzero — uses the landed theorem), M5b refuted INDEPENDENTLY of the landed theorem
(ε = 0 gives the empty band, proj ∅ = 0 by the PVM axiom), M5c refuted (1/2 is a real resolvent point
and the measure vanishes on (1/4,3/4) — uses the retired-axiom theorem
numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one, itself kernel three). All FALSITY CONTROLS.
Helper: mem_spectrum_of_mem_pointSpectrum (no such lemma in Spectrum.lean; eigenvalue ⇒ spectral point
because T − z is not injective) — a small gap in the tree, not a defect.

## F07 [info] KERNEL-CHECKED — BoundedTransformLift.boundedTransformClm_eq_offDiagOpB: 2/2 symbol mutants killed, 2/2 kernel-refuted
mutate_06a_btl_dies.lean: verbatim `_m` copy compiles; #print axioms of the LANDED theorem (re-printed in
06b) = [propext, Classical.choice, Quot.sound]. Symbol mutants with the ORIGINAL proof — M6a ψ → -ψ,
M6b ψ(t) → ψ(2t) — die INSIDE their declarations at the final `exact` (lines 56, 74).
mutate_06b_btl_refute.lean (rc=0, kernel three): at T = idOp on any nontrivial H the lifted Borel PVM
is dirac 1 (spectral_uniqueBW + representsBW_lift + representsBW_dirac_one_idOp —
spectralBorelPVMUnbounded_idOp_eq_dirac_one, a small identification the tree does not state), and
comparing ⟪x, B x⟫ through the landed theorem and the mutant forces ψ(1)⟪x,x⟫ = -ψ(1)⟪x,x⟫ (M6a) or
ψ(1)⟪x,x⟫ = ψ(2)⟪x,x⟫ (M6b), with ψ(1) = 1/√2 > 0 and ψ(2) = 2/√5 ≠ ψ(1). Both FALSITY CONTROLS.

## F08 [info] KERNEL-CHECKED — spectralUnitaryGroup_eq_stoneUnitaryB: t ↦ -t (and t ↦ 2t) killed; t ↦ -t kernel-refuted on N_max
mutate_07a_tneg_dies.lean: verbatim `_m` copy compiles (kernel three). M7a (t ↦ -t) and M7b (t ↦ 2t) with
the ORIGINAL proof die INSIDE their declarations, at the `show` line (lines 21, 30);
mutate_07c_tneg_dies_adapted.lean adapts the `show` to the mutant and the death moves to the real
step: the rewrite chain leaves `offDiagOpB (expFun t) = offDiagOpB (expFun (-t))` unsolved.
mutate_07b_tneg_refute.lean (rc=0, kernel three): ¬ ∀ t, spectralUnitaryGroup Nsm t = stoneUnitaryB
Nsm.pvm.toBorelPVM (-t) at the legacy spectral measure of the number operator. Route: mutant +
landed ⇒ U(t) = U(-t) ⇒ (group law) U ≡ 1 ⇒ (tendsto_stoneGroupB_diffQuot + uniqueness of limits)
∫λ dE_B vanishes on its domain ⇒ (eq_unbOperatorB_of_spectralMeasure) N_max e₁ = 0, but N_max e₁ = e₁ ≠ 0.
FALSITY CONTROL. (t ↦ 2t: REASONED false by the same route — U(t) = U(2t) ⇒ U ≡ 1; not run.)

## F09 [info] KERNEL-CHECKED — axiom sweep: every landed headline and companion is kernel three
mutate_08_axioms_sweep.lean (rc=0): stones_theorem_bijection_nontrivial_axiom, stones_theorem_unconditional,
stonesEquivB, BorelPVM.generator_stoneGroupB, StronglyContUnitaryGroup.eq_of_generator_eq /
generator_injective / exists_distinct_pair, BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero,
BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff, spectralMeasure_supportsSpectrum,
spectralMeasureB_supportsSpectrumB, BoundedTransformLift.boundedTransformClm_eq_offDiagOpB /
boundedTransform_toClm_eq_offDiagOpB, spectralUnitaryOp_eq_offDiagOpB, spectralUnitaryGroup_eq_stoneUnitaryB,
spectrum_avoids_gap(B)_unconditional, it_from_bit_bridge(B)_unconditional, bit_implies_it_of_uniform_gap,
spectralMeasureB_vanishes_off_spectrum, numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one — ALL
`[propext, Classical.choice, Quot.sound]`; no sorryAx, no project axiom.

## F10 [info] — summary of the mutation campaign
7 headlines, 18 mutants (M1a-c, M2a-c, M3a-d, M4a-c, M5a-c, M6a-b, M7a-b): 18/18 killed inside their own
declaration with the ORIGINAL proof body (no mutant survived, no proof passed vacuously); 17/17 attempted
refutations kernel-checked (M7b not run; REASONED). Every kill is a falsity control, none is merely a
route-sensitivity kill. Instrument check (F00) passed first. No tracked file was touched; all probes live
under META/s913-stone-verify/mutate/.
