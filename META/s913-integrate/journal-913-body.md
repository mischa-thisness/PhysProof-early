## What we proved

Every item below is sorry-free and pure kernel (`propext`, `Classical.choice`, `Quot.sound`),
pinned in its own file and again in `PhysProof.lean`, where an environment scan cannot pass
vacuously. The full build of each landing was green; the counts are in "Session audit".

### The unbounded Borel calculus (000be0c94, 2026-09-25)

`BorelGradeUnbounded.lean` §1–§9: `unbOperatorB E f`, the unbounded calculus for every Borel
PVM and every measurable symbol on the domain `{x | ∫ ‖f‖² dμ_x < ∞}`; self-adjointness for real
symbols; `spectral_theoremB_operator` (∃! E, RepresentsBW ∧ T = ∫ λ dE, nontrivial H);
`spectral_correspondenceB`. It is identified at landing with `pvmUnbOperator`, the clamp calculus
and `diagOpMax`.

### supp(E) ⊆ σ(T): `mathlib_debt_spectralMeasure_vanishes_off_spectrum` retired (460a785f1)

§10 is the support lemma. At a real resolvent point `r` there is a bound
`‖x‖ ≤ C‖(T − r)x‖` (`UnboundedOperator.norm_le_of_mem_resolventSet`, added to `Spectrum.lean`).
A vector in the band `E((r − δ, r + δ))H` satisfies `‖(T − r)x‖ ≤ δ‖x‖`. With `δ = 1/(2(C+1))`
the band projection is zero, and a countable subcover empties any spectrum-free interval
(`proj_Ioo_eq_zero_of_forall_mem_resolventSet`). The axiom became a theorem of the same name and
statement: transfer down to Borel grade, the support lemma, then return to all sets.
`bit_implies_it_unconditional` became pure kernel as a consequence.

The same commit landed the verified output of the four-days-old fleet:
- the identifications DIAG-01, LIFT-01, STEPB-01, CFC-01 (bounded continuous `g`), STONE-01
  (all-sets half) and TRUNC-01;
- the honesty controls H-02, H-04 and H-05;
- the refute-corrected prose.

**Provenance, learned at close.** The Mac-seat line had already retired this axiom on 2026-09-27
by another route: a sharp band estimate plus scalar-measure support, in
`BorelSpectralSupport.lean`. See "What worked / what didn't". Both proofs are kept in the merged
tree.

### Stone's theorem pure kernel: `stones_theorem_bijection_nontrivial_axiom` retired (b17079352)

`StonesTheorem.lean` now imports `BorelGradeUnbounded.lean`. There is no cycle, because that
module's closure does not reach StonesTheorem. Section `StonePortB` carries four units, built as
lock-free probes (`META/s913-stone-port/`):

- **The group.** `BorelPVM.stoneGroupB E`, `t ↦ ∫ e^{itλ} dE`.
  - The group law comes from `offDiagOpB_mul` and unitarity from `offDiagOpB_adjoint`.
  - Strong continuity comes from `‖U(t)x − U(s)x‖² = ∫ ‖e^{itλ} − e^{isλ}‖² dμ_x` and
    dominated convergence.
  - The working identity is `norm_offDiagOpB_sub_unbOpB_sq`:
    `‖T_g x − T_f x‖² = ∫ ‖g − f‖² dμ_x` on `D_f`.
- **The generator.** `generator_stoneGroupB : (stoneGroupB E).generator = unbOperatorB E idℂ`.
  - ⊇ is dominated convergence of the Stone quotient with dominator `4λ²`.
  - ⊆ applies Fatou along `t_n = 1/(n+1)`.
- **Uniqueness.** `StronglyContUnitaryGroup.eq_of_generator_eq`: for `w = U₁x − U₂x` on
  `D(A)`, `⟪w, w⟫' = i⟪w, Aw⟫ − i⟪Aw, w⟫ = 0` by symmetry of A. Then `w(0) = 0`, and density
  finishes. No functional calculus and no Hille–Yosida are needed. The s336 postmortem had
  called this "essentially Stone's theorem in disguise" and kept the axiom whole on that
  judgement.
- **The bijection.** `stonesEquivB : {A // A.IsSelfAdjoint} ≃ StronglyContUnitaryGroup H` maps
  `A` to the group of the lifted Borel PVM of `A`; the inverse is the generator.
  - `left_inv` is the generator identification.
  - `right_inv` is uniqueness.

The axiom is a theorem of the same name and statement. `stones_theorem_unconditional` and the
Path-β projections are pure kernel. `spectralUnitaryOp_eq_offDiagOpB` and
`spectralUnitaryGroup_eq_stoneUnitaryB` identify the all-sets group with the Borel one.
Mutation controls, each with its mutated statement refuted in the kernel:
- uniqueness without its hypothesis (the phase group `e^{it}` and the trivial group on ℂ differ);
- the generator identity at the symbol `iλ` (not self-adjoint);
- the bijection's generator clause with an arbitrary `B`.

Skeptic verdict: sound. The sign convention is `+a` at `dirac a`, and Φ separates δ₁ from δ₂.

### σ(T) ⊆ supp(E): the support hypothesis is a theorem (b17079352)

§12 of `BorelGradeUnbounded.lean` proves `mem_resolventSet_of_proj_Ioo_eq_zero`: a band of
projection zero puts its centre in the resolvent set. The inverse is `R = ∫ g dE`, with
`g = (t − l)⁻¹` off the band and 0 on it.
- It rests on the measure transform `μ_{T_g y} = ‖g‖²·μ_y`.
- It also rests on two product rules, `T_g(T_f x) = T_{gf} x` and `T_f(T_g y) = T_{fg} y`. They
  need no dominated convergence: `f_n = 1_{A_n}·f`, so `T_{g f_n} = T_{gf}∘E(A_n)`.
- With §10 this gives `mem_spectrum_unbOperatorB_idℂ_iff`: σ(∫λ dE) ∩ ℝ = supp E.

In `ItFromBitBridge.lean`, `spectralMeasure_supportsSpectrum` and
`spectralMeasureB_supportsSpectrumB` make the predicates theorems of every spectral measure. The
predicate was split out in s85 "so that the bridge theorems below can be fully proved once this
single spectral-theoretic fact is established". Companions with `hE_support` discharged; the
originals keep their signatures:
- `spectrum_avoids_gap(B)_unconditional`;
- `it_from_bit_bridge(B)_unconditional`;
- `bit_implies_it_of_uniform_gap`, pure kernel;
- `yang_mills_it_from_bit_of_hasMassGap`. Its only hypothesis is the mass gap; it inherits the
  setup axiom `compact_simple_classification` exactly as `yang_mills_it_from_bit` does.

Also: the Borel-grade twin of the vanishing theorem, and a positive instance on the number
operator. Both halves are non-vacuous on N_max: a nonzero band at the eigenvalue 1 and a zero
band at 1/2 ∉ σ.

### The resolvent and the bounded transform (§11b)

- `BoundedTransformLift.resolvent_eq_offDiagOpB_of_representsBW`: `T.resolvent z = ∫ (t − z)⁻¹ dE`
  as an operator equality for every representing PVM and non-real z. Both sides are left inverses
  of `T − z`, which is onto.
- `boundedTransformClm_eq_offDiagOpB`: the bounded transform is `∫ t/√(1+t²) dE_T`, via
  `B = cfc(clip)(B)`, §11, and the push-forward along φ. The two residual pairs of the s913 sweep
  are closed.

## What we advanced but didn't complete

- **`timeEvolution` is not identified with the Stone group.** The physics layer's `e^{-iHt}` for
  bounded observables (`HilbertSpaceQM.lean`) is a live spelling of the same group. It is not
  tied to `stoneOpB`. The route has four steps (stone-verify identify lens F-I1-c):
  - Mathlib's `CFC.exp_eq_normedSpace_exp`, then `cfc_comp_smul` (unsolved within the probe
    budget);
  - a complex-symbol version of §11;
  - an `Observable` → `BoundedSelfAdjoint` bridge;
  - a tie between the RMK PVM of a bounded operator and the unbounded lift.
- **`gramSqrt` and `diagResolvent`** are not identified with `offDiagOpB` (the other three members
  of the resolvent family were, in the follow-up pass).
- **CorrelationDecay's `hcalc`**: s913 makes its consequent interchangeable with spectral
  emptiness. It does not discharge the antecedent: that a form gap on Ω⊥ forces spectral emptiness
  needs the eigenvector-at-0 lemma `E({0})Ω = Ω`, which is not in the tree.
- **Nelson** (`nelson_analytic_vector_ess_self_adjoint_axiom`) is now the Layer-1 build item after
  Stone. `spectralPVM_exists_axiom` concludes an all-sets existential and stays out of reach at any
  grade.

## What worked / what didn't

- **Lock-free probe fleets built a retirement in about half an hour of wall clock.** The Stone
  port ran as four units:
  - group and uniqueness in parallel, then the generator, then the bijection, then a skeptic;
  - every agent compiled against the built oleans with `lake env lean`, and none took the build
    lock;
  - each unit ended with a planted mutant whose mutated statement the agent refuted in the kernel.

  I integrated in place, not in a new leaf. The skeptic and the F-P1-04 refuter both argued the
  leaf would have to move `stones_theorem_unconditional` down with it, because the axiom's only
  consumer sits in the same file.
- **Staging the integrated files in META and compiling them lock-free** before swapping them in
  let the skeptics keep reading the live source.
- **The verification fleets found three defects I introduced this session.** None of them failed
  loudly:
  - `[Nontrivial H]` in a ledger comment cut the stratification parser. Forty-two debt axioms fell
    to level 4/5, and the Yang-Mills audit read BLOCKED (33).
  - A reworded gate message put a continuation line starting with `axiom has …` inside a string
    literal. The modesty detector, which does not mask strings, counted a phantom live axiom.
  - A docstring gloss called the contrapositive of a predicate its "converse".

  All three read clean on totals, on a green build, or on a sentence that sounded right.
- **Didn't: a heartbeat stated a fact from memory and it was wrong.** Draft 673 put the support
  predicate at session 258. `git log -S` put it at session 85 (2026-03-21), and the counts
  changed with it. I checked before publishing, but only because the number felt too round.
- **Didn't: the two lines of the repository proved the same theorem twice.** The Mac seat worked
  from the s912 close-out on 2026-09-27. It built the same unbounded calculus from the same
  PLAN.md and retired the same support axiom by a different route, two days before this line did.
  Its commits were on sourcehut the whole time; nothing on this machine looked there until close.
  The check exists, `git fetch sourcehut && git rev-list main...sourcehut/main` in the session
  protocol, but the resume path did not run it. The merge kept both proofs and records the Mac
  line's priority.
