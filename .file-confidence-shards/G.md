### PhysProof/Algebra/LieGroup/CompactSimple.lean
**Confidence:** 84
**Summary:** Compact simple Lie group typeclass with Killing-Cartan classification axiom and SO(3)/SU(n) structure

- Honest-count: 24 genuine + 1 vacuous (placeholder Killing form on opaque LieAlgebraOf placeholder)
- Open sorrys: 0
- Axioms: compact_simple_classification (L3 Physics Standard, Knapp Ch. VI Killing-Cartan)
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (NSS, T2, compact, connected, non-abelian, simple — full bundle)
- Witness depth: full
- Documentation: pass

**Justification:** 1133 LOC defining CompactSimpleLieGroup typeclass with five axioms (topGroup/compact/connected/t2/non_abelian/simple/noSmallSubgroups) that require connected non-abelian topology. The classification theorem is a principled L3 axiom (Killing-Cartan, Knapp Ch. VI) explicitly framed as honest discharge rather than sorry'd theorem. center_finite (455) and center_totallyDisconnected (354) close substantial van-Dantzig + NSS arguments; SU(2) non-abelian via explicit Pauli matrix witness (759) and block-diagonal embedding suEmbedHom. lieDim_pos handles all 9 Dynkin types via `cases`. Note: file ends at line 1133 but DB references SOConnectivity lines (cross-namespace assert_no_sorry guards). Bröcker-tom Dieck + Hall + Adams + Knapp + Killing + Cartan all cited.

### PhysProof/Algebra/LieGroup/MatrixLieGroup.lean
**Confidence:** 84
**Summary:** SU(n)/U(n) matrix Lie groups with Killing form negative definite, simply_connected via debt axiom

- Honest-count: 22 genuine + 1 axiom-discharged (simply_connected via su_n_simply_connected_axiom)
- Open sorrys: 0
- Axioms: su_n_simply_connected_axiom (L2 Mathlib Debt, Bröcker-tom Dieck III.8.13)
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass
- Witness depth: full
- Documentation: pass

**Justification:** 1444 LOC anchoring SU(n) matrix Lie group structure: SpecialUnitaryGroup as subtype with U·U†=1∧det=1, killingForm_negative_definite proved via PosSemidef of X·X† and skew-Hermitian, expMap with surjective exponential argument (1088), connected (1190), simply_connected (1228) discharged via L2 mathlib-debt axiom su_n_simply_connected_axiom citing Bröcker-tom Dieck III.8.13 fibration LES + π₁(S^n)=0 + SU(2)≅S³ as named retirement plan (Mathlib gaps each ~200-1000 LOC). Pauli matrix generators T₁,T₂,T₃ defined as skew-Hermitian traceless via fin_cases (1240); commutators [Tᵢ,Tⱼ]=εᵢⱼₖTₖ proved by ring (1283/1289/1295). Hall + Brocker-tom Dieck + Horn-Johnson cited. Dashboard integrity 100/findings 0.

### PhysProof/Algebra/LieGroup/Representations.lean
**Confidence:** 78
**Summary:** Lie group representations with Schur's lemma; smoothness as opaque placeholder + L2 axiom; gluonRep_dim is rfl tautology

- Honest-count: 12 genuine + 1 vacuous (gluonRep_dim is `rfl` on definitional equality)
- Open sorrys: 0 (highest_weight_classification skip-listed in assert_no_sorry as still sorry'd very-hard target)
- Axioms: LieGroupRepIsSmooth.placeholder (L2 Mathlib Debt, opaque Prop until [TopologicalSpace V] refactor)
- Statement integrity: pass with finding (gluonRep_dim flagged tautological)
- Contagion: clean
- Physical realism: pass
- Witness depth: declared-only at LieGroupRepIsSmooth (opaque); full at Schur's lemma
- Documentation: pass

**Justification:** 1599 LOC. Schurs_lemma (294) is a real proof: ker/range G-invariance + irreducibility case-split + ext-via-zero. schurs_lemma_endo (373) uses Module.End.exists_eigenvalue over algebraically-closed ℂ. The smoothness condition LieGroupRepIsSmooth is opaque + L2 mathlib-debt axiom; iter-20 docstring (s346) explicitly audits this against four rejected fraudulent shapes (∃ ts, Continuous; ∃ φ, ∀ g, φ g = ρ g; ρ 1 = 1) and concludes the opaque+axiom shape is the honest minimum until [TopologicalSpace V] refactor. gluonRep_dim is flagged tautological (proof body `rfl` on definitional equality DynkinType.dim (.A 2) = 8, tags: tautological/definitional-rfl/tracked-tautology). highest_weight_classification (1201) marked very-hard, lives in skip-list (per assert_no_sorry comment). Hall + Knapp + Fulton-Harris + Schur all cited.

### PhysProof/Algebra/LieGroup/SOConnectivity.lean
**Confidence:** 73
**Summary:** SO(n) connectivity via Cayley + SO(3) simplicity + four mathlib-blocker axioms (sun_center_finite, sun_simple, son_simple, psu_simple) + opaque exceptionals G2/E8

- Honest-count: 20 genuine + 4 axiom-discharged (sun_center_finite, sun_simple, son_simple, psu_simple)
- Open sorrys: 0
- Axioms: 10 L3 Physics Standard (G₂, E₈ as Type + topology + group + T2 + CompactSimpleLieGroup); plus L2 mathlib-debt axioms son_simple_axiom, su_n_simply_connected_axiom-like discharges
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (Cayley transform argument, NSS, free transitive action all genuine)
- Witness depth: full at SU(n)/SO(n) compact simple; declared-only at exceptionals G2/E8
- Documentation: pass

**Justification:** 3320 LOC, the most ambitious file in the shard. so_connected proved by Cayley-transform DenseRange.preconnectedSpace argument (skew_dotProduct_self_zero, skew_add_smul_injective). so3_no_proper_normal_subgroup is an honest 1600+ LOC eigenvalue + Givens rotation + conjugacy class argument (so3_pi_rotations_conjugate, so3_iterate_to_pi_rotation, so3_no_proper_normal_subgroup). instCompactSimpleLieGroupSU (3092) wires SU(n) simple via su2_simple (n=2) + sun_simple (n≥3); the latter is one of four named L2 mathlib-blocker axioms each with full retirement plan citing Hall Cor. 3.47 / Knapp Thm IV.8 and naming the Mathlib gap (so(n) as LieSubalgebra, exp surjectivity, closed-normal ↔ Lie-ideal). Exceptional groups G₂/E₈ are L3 axioms — opaque types + instance axioms — explicitly framed as Killing-Cartan postulates with named Mathlib.Algebra.Lie.SerreConstruction retirement path. Honesty is exemplary: every discharge is tagged, named, and documented. Score reflects significant L3-axiom load on the exceptionals.

### PhysProof/Algebra/LieGroup/SU2Irreps.lean
**Confidence:** 80
**Summary:** SU(2) spin-j irreps with twice-spin encoding; Clebsch-Gordan dimension proved combinatorially; equivariant iso via L2 axiom

- Honest-count: 10 genuine + 1 axiom-discharged (clebschGordanDecomp_unconditional via clebschGordan_equivariant_iso_inhabited_axiom)
- Open sorrys: 0
- Axioms: clebschGordan_equivariant_iso_inhabited_axiom (L2 Mathlib Debt, Wigner D-matrices + CG coefficient unitaries + Schur orthogonality)
- Statement integrity: pass (s394 reformulation closed an architectural sorry into a named axiom)
- Contagion: clean
- Physical realism: pass
- Witness depth: full at dim-counting; declared-only at full equivariant iso
- Documentation: pass

**Justification:** 400 LOC. Twice-spin Nat encoding sidesteps half-integer arithmetic. clebschGordanDecomp (245) gives a real combinatorial proof of the dimension identity Σ_k spinDim k = (j₁+1)(j₂+1) via Finset.sum_image + Nat.sub_add_cancel + le_total case split; this is the genuine content. The full type-level equivariant isomorphism is captured in opaque ClebschGordanEquivariantIso + L2 axiom clebschGordan_equivariant_iso_inhabited_axiom (added s394) replacing a previous sorry on Nonempty(opaque). Retirement plan: Wigner D-matrices + CG coefficient unitaries + Schur orthogonality, ~500-1000 LOC if implemented in PhysProof. clebschGordanDecomp_unconditional discharged against the named axiom — honest reformulation per s394 verifier finding. Hall Thm 4.18 + Rovelli-Smolin cited.

### PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean
**Confidence:** 86
**Summary:** SO(n) with full SU(2)→SO(3) double cover + Bakry-Émery curvature for SU(N) Haar measure

- Honest-count: 28 genuine
- Open sorrys: 0
- Axioms: 0 in shard's stratification
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass
- Witness depth: full
- Documentation: pass

**Justification:** 2227 LOC. SpecialOrthogonalGroup defined as subtype with A·Aᵀ=1∧det A=1, Group instance fully proved. SU2_double_covers_SO3 (3404 in concatenation; 1820+ in this file) via adjointMatrix orthogonal + det=1 + ker_subset_pair {±I} + surj_of_trace_pos + SU2_to_SO3_surjective — all genuine 100s-of-LOC arguments using eigenvalue and trace analysis. Bakry-Émery curvature ρ=N/4 for SU(N), specialized to SU(2)=1/2 and SU(3)=3/4 (QCD), with log-Sobolev constant theorem chain. Zero axioms in shard's axiom-stratification — file is structurally clean. Hall Ch. 1-3 + Bakry-Émery + Ledoux + Eriksson §14.1 cited. Dashboard integrity 100/findings 0.

### PhysProof/Geometry/FiberBundle/AssociatedBundle.lean
**Confidence:** 78
**Summary:** Associated bundle P×_G F construction with sections-equiv-equivariant-maps fully proved; quotient enforced structurally

- Honest-count: 9 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (correct gauge theory of matter fields; quark/electron/gluon examples concrete)
- Witness depth: declared-only at AssocTotalSpace (P×F not actual quotient), FrameBundle (matrix not GL(n))
- Documentation: pass

**Justification:** 453 LOC. AssocTotalSpace defined as P × F (not quotient — the equivalence (p,v)~(g•p,ρ(g⁻¹)v) is enforced structurally via EquivariantMap and AssocSection, honestly documented as choice). functions_equiv_equivariant_maps and sections_equiv_equivariant_maps are fully proved using fiber_is_torsor + g_of construction. AdjointBundle = AssocTotalSpace PB (LieAlgebraOf G) (adjointAction G) named instance. CovariantDerivativeAssoc and FrameBundle are declared-shape placeholders pending differential-geometric infrastructure (rich docstrings explicitly say so — frames as matrix Fin n → Fin n → ℝ rather than restricted to GL(n,ℝ)). Kobayashi-Nomizu §I.5 + Bleecker + Nakahara Ch. 10 cited.

### PhysProof/Geometry/FiberBundle/Connection.lean
**Confidence:** 64
**Summary:** Ehresmann connections with horizontal-vertical split fully proved, but connection works in TangentData placeholder + 3 L2 mathlib-debt axioms

- Honest-count: 27 genuine + 3 axiom-discharged (horizontalLift_exists/unique, parallelTransport via ODE)
- Open sorrys: 0
- Axioms: LieAlgValued1FormIsSmooth.placeholder (L2), horizontalLift_ode_existence (L2), horizontalLift_ode_uniqueness (L2)
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass with placeholder caveat (TangentData = coords-only, no actual smooth manifold)
- Witness depth: declared-only at TangentData level (no actual smooth manifold structure)
- Documentation: pass

**Justification:** 1683 LOC. The connection formalism is built on a TangentData placeholder framework (coords-only tangent vectors, no actual smooth manifolds). ConnectionForm structure with reproduces_fundamental + equivariance, horizontal_vertical_split (278) proved by linearity + reproduction-axiom argument, horizontalLift (365) defined by naive lift + vertical projection. Parallel transport via L2-axiom-chained horizontalLift_ode_existence/uniqueness (Picard-Lindelöf retirement plan). pathVelocity_coords_property (s398) retired by inline witness — net axiom delta documented in iter-18 retirement note. holonomyGroup_one_mem (1625) is a real proof using freeness of action. Score reflects: real proofs + Kobayashi-Nomizu citations + named retirement plans, but the underlying tangent-vector framework is placeholder-level so the actual smooth-manifold content stays declared rather than fully witnessed.

### PhysProof/Geometry/FiberBundle/Curvature.lean
**Confidence:** 58
**Summary:** Curvature 2-form + Bianchi + Bogomolny bound; all theorems honest but discharged via placeholder framework where bracket/derivative/secondChern are zero

- Honest-count: 16 genuine + 1 axiom-discharged (placeholder smoothness)
- Open sorrys: 0
- Axioms: LieAlgValued2FormIsSmooth.placeholder (L2 Mathlib Debt)
- Statement integrity: pass with finding (theorems truly hold but content collapses under placeholder framework)
- Contagion: clean
- Physical realism: finding (placeholder framework loses physical content; secondChernNumber = 0, action = 0 for all connections)
- Witness depth: declared-only at all topological/dynamical content
- Documentation: pass

**Justification:** 895 LOC. CurvatureForm built from F(u,v) = [ω(u),ω(v)] without dω term (TODO documented inline). LieAlgebraOf.bracket placeholder always returns zero, so CurvatureForm.is_horizontal, .equivariant, localFieldStrength_eq_dA_plus_AwedgeA are all true but their content collapses (the 'choose dA = zero' inhabits the existential trivially). bianchi_identity_bundle reduces to 'covariantExteriorDerivative := zero'. secondChernNumber := 0 ('flat connection on trivial bundle has c₂ = 0'); yangMills_topological_bound becomes 0 ≤ 0. Each theorem carries an honest in-source comment naming the placeholder reason, and full Mathlib retirement paths to differential-form / Chern-Weil infrastructure. The honesty is intact — the witness depth is the issue. Kobayashi-Nomizu II.5 + Atiyah-Hitchin-Singer 1978 + Donaldson-Kronheimer + Milnor-Stasheff cited.

### PhysProof/Geometry/FiberBundle/GaugeQuotient.lean
**Confidence:** 80
**Summary:** Gauge quotient space A/G as Lean Quotient type built from gaugeSetoid (no theorems, just type-level construction)

- Honest-count: 2 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (correct Lean idiom: Quotient enforces gauge-invariance at type level)
- Witness depth: full at Quotient construction level (downstream lifting work explicitly deferred)
- Documentation: pass

**Justification:** 107 LOC, intentionally minimal. Two declarations: gaugeSetoid (Setoid wrapping GaugeEquivalent + gaugeEquivalent_equiv from GaugeTransformation.lean) and GaugeQuotientSpace = Quotient gaugeSetoid. Type-system enforces that any function GaugeQuotientSpace → X is gauge-invariant by universal property of Quotient. File explicitly defers downstream work (lifting Yang-Mills action, A/G as smooth manifold) to future modules; doc names singularities at reducible connections + Donaldson-Kronheimer Ch. 4 reference. The construction is honest, the scope is honest, and zero axioms. Donaldson-Kronheimer + Atiyah-Singer + Freed-Uhlenbeck cited.

### PhysProof/Geometry/FiberBundle/GaugeTransformation.lean
**Confidence:** 70
**Summary:** Gauge transformations as bundle automorphisms covering id_M; Gribov no-global-gauge via L2 axiom

- Honest-count: 11 genuine + 1 axiom-discharged (gribov_no_global_gauge)
- Open sorrys: 0
- Axioms: gribov_no_global_gauge_axiom (L2 Mathlib Debt — research-level, requires Sobolev W^{k,p} + infinite-dim bundles)
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (correct non-abelian-only hypothesis, Coulomb gauge for U(1) preserved)
- Witness depth: full at action level; declared-only at Gribov topological obstruction
- Documentation: pass

**Justification:** 676 LOC. GaugeTransformation.inv' constructed via fiber-torsor argument; ext' uniqueness; gaugeActionOnConnection — the gauge transformation acts on connections via the conjugation formula. yangMills_gauge_invariant_bundle states the YM action is gauge-invariant (skip-listed in assert_no_sorry as transitive). gaugeEquivalent_equiv is a Setoid. gribov_no_global_gauge (660) discharged via L2 mathlib-blocker axiom citing Singer 1978 + Mitter-Viallet 1981 + Donaldson-Kronheimer §4.2.5; the retirement requires Sobolev W^{k,p} + infinite-dim bundle infrastructure that is genuinely not in Mathlib — research-level. The non-abelian hypothesis is correctly stated.

### PhysProof/Geometry/FiberBundle/PrincipalBundle.lean
**Confidence:** 88
**Summary:** Principal G-bundle structure with full proofs of fiber_is_torsor, transition_cocycle, global_section_iff_trivial, gauge transformation by G-valued conjugation function

- Honest-count: 11 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (P, M, G with MulAction free + transitive on fibers — textbook-correct)
- Witness depth: full
- Documentation: pass

**Justification:** 470 LOC. Honest, complete formalization of principal G-bundles using Mathlib's MulAction G P + free + transitive on fibers + local triviality. fiber_is_torsor via existence_unique-from-action_free+action_transitive. global_section_iff_trivial (300) is fully proved both directions: forward constructs the trivialization homeomorphism via gcoord(p) := unique-g-with-g•σ(π(p))=p, with psi_isOpenMap shown via orbit_isOpenMap hypothesis; backward extracts a section from a trivialization. determined_by_function (433) proves every gauge transformation is g(p)•p with conjugation equivariance φ(g•p) = g·φ(p)·g⁻¹. Zero axioms, zero shortcuts. Kobayashi-Nomizu Ch. I-II + Nakahara Ch. 9 + Husemoller cited. Dashboard integrity 100/findings 0.

### PhysProof/Geometry/Riemannian/HodgeStar.lean
**Confidence:** 85
**Summary:** Hodge star on ExteriorAlgebra via shuffleSign basis construction; involution **=(-1)^{k(n-k)}id and 4d/2-form specialization fully proved

- Honest-count: 12 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (correct sign formula; 4d-2-form self-duality central to instantons stated)
- Witness depth: full
- Documentation: pass

**Justification:** 411 LOC. Hodge star constructed as a real Mathlib-anchored linear map on ExteriorAlgebra ℝ V via Mathlib's stdOrthonormalBasis + reindex by finCongr hdim + Basis.constr extending the shuffleSign-and-complementary-subset rule. shuffleSign_mul_shuffleSign_compl combinatorial identity proved via finset_sum_ge_triangle + sum_val_partition + triangle_decomp using a Gauss-sum decomposition of n(n-1)/2. hodgeStar_hodgeStar_basis (288) handles the double-application by linearity + compl_compl + cast. hodgeStar_squared_2forms_4d (344) the 4d-2-form self-duality identity central to instantons. codifferential = ⋆d⋆ defined honestly with explicit grade-dependent sign caveat documented. Nakahara §7.9 + Warner Ch. 6 + Jost §4.1 cited. Zero axioms. Dashboard integrity 100/findings 0.

### PhysProof/Mathlib/HilbertTensorProduct.lean
**Confidence:** 84
**Summary:** Wraps UniformSpace.Completion as HilbertSymmetricPower / HilbertExteriorPower; CompleteSpace + InnerProductSpace via inferInstance

- Honest-count: 8 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a (pure Mathlib infrastructure)
- Witness depth: full at type-wrapper level
- Documentation: pass (with honest "infrastructure module, not closing any sorrys" framing)

**Justification:** 228 LOC. Pure Mathlib re-export module: HilbertSymmetricPower S := UniformSpace.Completion S, HilbertExteriorPower E := UniformSpace.Completion E, with all CompleteSpace / NormedAddCommGroup / InnerProductSpace instances obtained via inferInstance from Mathlib's UniformSpace.Completion infrastructure. Module is honestly framed as INFRASTRUCTURE — the docstring explicitly states it does NOT close the FockSpace.lean:1418/2113 sorrys (since 328-329 closed in any case via the in-house completion route) but provides the type-level wrappers to make the architectural story explicit. Reed-Simon Vol. II Ch. X.7 + Bratteli-Robinson + Folland cited. Zero axioms, zero sorrys.

### PhysProof/Mathlib/IteratedTensor.lean
**Confidence:** 82
**Summary:** n-fold iterated tensor power via Nat.rec over bundled TensorWithIPS carrier; antiExtLift = elemMap ∘ toTensorPower factorization fully proved

- Honest-count: 30 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a
- Witness depth: full
- Documentation: pass

**Justification:** 1411 LOC. Plugs Mathlib gap (PiTensorProduct lacks IPS instance) by recursive Nat.rec construction over a bundled TensorWithIPS carrier (type + NACG + IPS). IterTensor 𝕜 h (n+1) := h ⊗[𝕜] IterTensor 𝕜 h n via TensorProduct, propagating instances simultaneously to sidestep typeclass-recursion issue. tensorToExt_comp_toTensorPower establishes (n!) • id factorization on exterior power; toTensorPower_injective derived from this via factorial nonzero in ℂ. antiExtLift_eq_elemMap_comp_toTensorPower (1392) the s333 retirement of the antisymmetric-lift Mathlib-debt axiom — proved by exteriorPower.linearMap_ext + induction. Reed-Simon Vol. II Ch. X.7 + Folland §7.3 + Mathlib InnerProductSpace.TensorProduct cited. Zero axioms, zero sorrys. Dashboard integrity 100/findings 0.

### PhysProof/Mathlib/PermanentPosSemidef.lean
**Confidence:** 84
**Summary:** Marcus-Minc 1965 / Bapat Thm 2.6.4: 0 ≤ permanent A for PSD A over RCLike (Mathlib has det version, not permanent)

- Honest-count: 5 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a (pure mathematics; bosonic Fock space connection is the use-site)
- Witness depth: full
- Documentation: pass

**Justification:** 278 LOC. Real Mathlib gap (det PSD is in Mathlib via Schur lemma; permanent PSD is the bosonic analogue not yet in Mathlib). Sorry-free as of s219. Proof strategy follows Bapat's path C: Cholesky factorization (already in Mathlib via C*-algebra route) → Z(φ) := Σ_σ ∏_i B(φ i)(σ i), then card(Perm n)·per A = Σ_φ star(Z φ)·Z φ via inner_sum_eq_permanent + card_perm_smul_permanent_eq_double_sum + doubleSum_conjTranspose_mul_self_eq_sum_norm_sq, divide by n!>0. RCLike ComplexOrder partial-order handling via RCLike.le_iff_re_im. Marcus-Minc 1965 + Bapat Thm 2.6.4 + Minc 1978 cited. Zero axioms. Dashboard integrity 100/findings 0.

### PhysProof/Mathlib/SchurHadamard.lean
**Confidence:** 84
**Summary:** Verbatim backport of Mathlib PR #37297 (TJHeeringa) — Schur product theorem for Hadamard product; deletable on Mathlib upgrade

- Honest-count: 8 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a
- Witness depth: full
- Documentation: pass (with literal upstream PR retirement reference)

**Justification:** 187 LOC. Pure verbatim backport of Mathlib PR #37297 by TJHeeringa (Schur product theorem for Hadamard product) — PhysProof pinned to v4.30.0-rc1 which predates the merge. Provides Matrix.IsHermitian.hadamard, dotProduct_hadamard_mulVec_eq_kronecker (and star variant), Matrix.PosSemidef.hadamard, Matrix.PosDef.hadamard. Vectorization route: M = Σ uᵢuᵢ* as PSD, (A∘B) = diag(vec a)ᵀ(A⊗B)diag(vec a) sandwich. File doc explicitly states deletable on Mathlib upgrade — clearest possible retirement plan (one-line PR reference). Schur 1911 + Horn-Johnson Ch. 5 cited. Zero axioms. Dashboard integrity 100/findings 0.

### PhysProof/Mathlib/SymMapDescent.lean
**Confidence:** 82
**Summary:** Retires s233 Mathlib-debt symMap_descent_injective axiom to a theorem via piTensorOfIter linear left-inverse + averaging

- Honest-count: 12 genuine
- Open sorrys: 0
- Axioms: 0 (axiom retired)
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a
- Witness depth: full
- Documentation: pass (retires named axiom — model honesty pattern)

**Justification:** 391 LOC. Session 333 retirement of the s233 symMap_descent_injective Mathlib-debt axiom: replaces 1 axiom with 1 theorem + ~6 supporting lemmas. Strategy: (1) prepend v as a linear ⨂ⁿh →ₗ ⨂ⁿ⁺¹h via MultilinearMap.curryLeft, (2) piTensorOfIter recursive linear left-inverse to elemMap defined via TensorProduct.lift base⟨ULift c, c.down•tprod Fin.elim0⟩ + step, (3) piTensorOfIter (elemMap a) = a via PiTensorProduct.lift.unique. Then symMap a = elemMap (avg a), elemMap injective ⟹ avg a = 0 ⟹ mk'(avg a) = (n!)•mk' a = 0 ⟹ mk' a = 0 since n! ≠ 0 in ℂ. Both addCon.mk' form and SymmetricPower.mk form provided. Reed-Simon Vol. II + Bourbaki Algebra I + Mathlib TensorPower.Symmetric cited. Zero axioms (axiom retired).

### PhysProof/Mathlib/ULiftInnerProduct.lean
**Confidence:** 86
**Summary:** Trivial Mathlib-gap fill: InnerProductSpace (ULift E) instance via ⟨x.down, y.down⟩

- Honest-count: 4 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a
- Witness depth: full
- Documentation: pass

**Justification:** 106 LOC. Smallest module in shard. Mathlib v4.30 has ULift.module + ULift.normedSpace + ULift.seminormedAddCommGroup but curiously omits InnerProductSpace (ULift E). Provides ULift.instInner (trivial: ⟨x.down, y.down⟩) and ULift.instInnerProductSpace (norm_sq, conj_inner_symm, add_left, smul_left all delegated to E's instance via .down). Scoped to PhysProof namespace to avoid shadowing future upstream merge. SanityCheck section verifies inferInstance works at mixed universes. Reed-Simon Vol. I + Mathlib InnerProductSpace.Basic cited. Zero axioms, zero sorrys. The kind of micro-bridge that has the highest possible honesty-to-LOC ratio.
