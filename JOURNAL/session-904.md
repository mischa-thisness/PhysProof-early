# Session 904 — 2026-09-17 — the field is where the textbook put it

## Goal

The briefing ranked `adjointFieldMap_vec` first — a definition whose body was
`sorry`, the hole left on 2026-09-07 when the FALSE `adjointFieldMap_exists_axiom`
was deleted — and offered it as a fresh swing, while the narrative warned it
might sit inside prop-2026-09-09-002's blast radius. The triage took two reads:
one grep showed the blast radius was a single file (the free scalar field is a
`WightmanTheory`, not an OVD, and the only OVD constructor in the tree is the
structure's own `adjoint`), and one read of the proposal queue showed the repair
was already approved and simply unexecuted — `prop-2026-09-04-001` step (3),
*make Riesz representability a field of the structure*. So the session's shape
became: execute the authorized restatement rather than swing; take the free win
prop-002 named (retire the TRUE `map_smul` axiom to a theorem); decompose the two
restated bisection sorrys instead of attacking them whole; execute road-001's
long-pending predicate migration under the s826 standing authorization; and
answer heartbeat 655's question about the witness census by execution rather
than by reading. Five worktree/fleet units ran in parallel. A peer seat
(`physproof-7f`) started five minutes after this one on the same census; the
work was split by file, and it holds the three s903 proposals Mischa approved
this session (prop-001 D, prop-002 a, prop-003 A).

**Outcome:** 2 sorrys closed by construction (`adjointFieldMap_vec`,
`adjointFieldMap_vec_spec`), 1 axiom retired to a theorem
(`freeScalarField_fieldMap_map_smul_axiom`), 2 hard targets reduced sorry-free
to one canonical hypothesis with 24 pure-kernel bricks, 7 contaminated
Stone's-theorem sites given pure-kernel twins, 43 unwitnessed structures settled
by the compiler (41 inhabited, 2 undecided, 0 empty), 0 false statements found in
new work, 0 restructured targets; 5 stale wall records re-derived by execution, 3 corrected.

## What we proved

- `OperatorValuedDistribution.adjoint_vector_exists` (new structure field) and
  the closure of `adjointFieldMap_vec` / `adjointFieldMap_vec_spec` — Riesz
  representability of the adjoint functional $x \mapsto \langle \phi(f)x, y\rangle$
  on the common domain is now a field every OVD must carry; the adjoint field
  vector is `Classical.choose` of it and its characterising identity is
  `Classical.choose_spec`. The key insight is a change of quantification domain,
  not a proof: the deleted axiom asserted the representability for *every*
  inhabitant of the old eight-field set and one inhabitant refutes it, whereas
  stated as a field it is part of what an OVD *is*, so the counter-model is simply
  not one. The only in-tree constructor, `adjoint`, discharges the field with
  $z := \phi(f)y$ by a three-step calc through `adjointFieldMap_vec_spec` with the
  roles swapped and `inner_conj_symm`. All four declarations of the adjoint chain
  are `assert_pure_kernel`. 198 lines changed in the module; commit e502335c0.
- `OVDAdjointCounterexample.adjoint_vector_exists_not_derivable` and
  `adjointFieldMap_exists_hypothesis_yields_false` — the pre-s904 field set is
  frozen verbatim as `OVDWithoutAdjointExistence` (the s903 frozen-record
  pattern) and the $\ell^2(\mathbb{N},\mathbb{C})$ counter-model inhabits it: the
  field map $f \mapsto \delta_0(f)\,(b_m \mapsto m)\,b_0$ has a dense domain and
  satisfies every old field, and a representative $z$ would need
  $\langle b_m, z\rangle = m$ for all $m$, which is not square-summable. The first
  theorem is the conjunct-independence certificate (the field is not derivable
  from the other seven), the second the deleted axiom in hypothesis form
  deriving `False`. Both pure kernel. New file, 331 lines.
- `freeScalarField_fieldMap_map_smul_axiom` retired to a private theorem of the
  same statement and name — scalar-multiplication linearity of the Segal field on
  the *full* Fock space. The mechanism is the same `dite (Memℓp …)` guard inside
  `BoseFockSpace.creation` / `annihilation` that makes the sibling `map_add`
  axiom FALSE: for $c = 0$ both sides vanish by `creation_zero` /
  `annihilation_zero`; for $c \ne 0$ the guard is invariant under $c$
  (`Memℓp.const_smul` both ways via $c^{-1}$, lemma `memℓp_two_smul_iff`), so both
  branches agree and the smul passes through the subtype constructor. Helpers
  `creation_smul_full`, `annihilation_smul_full`, `segalFieldFn_smul`; closure
  kernel trio plus `bosonGramPerm_cons_laplace` through the inner-product
  instance, no `sorryAx`. ScalarField private axioms 16 → 15, the
  `freeScalarField_isWightman` closure 17 → 16 named axioms. 139 lines; commit
  7659e3c22.
- Road-001 U4c: `SpectralMeasure.RepresentsBorel` (the pure-kernel twin of
  `SpectralMeasure.Represents`), `pvmUnbFunctionalCalculus`, and seven `_borel`
  twins — `spectralGenerator_extends_borel`, `spectralGenerator_restriction_borel`,
  `stones_theorem_forward_borel`, their three `_unconditional` companions, and
  `functionalCalculus_polynomial_borel`. Every theorem in the tree that quantified
  over the contaminated predicate now has a twin stated over the Borel calculus,
  each `[propext, Classical.choice, Quot.sound]`, pinned with `assert_not_axiom`
  against `weighted_stepFun_L2_convergence` and `assert_not_axiom_matching`
  against the private `integralBounded_indicatorBdd_tendsto_axiom`, with an
  `assert_uses_axiom_matching` positive control on the originals so a rename
  cannot vacuate the pins. The mutation control was run: the identical pins FAIL
  on the originals. 317 lines; commit 4e993f46f.
- Bisect decomposition, 24 declarations, all pure kernel: the Gershgorin bracket
  `spectrum_mem_gershgorin_bracket` (via `Matrix.spectrum_toLin'`,
  `Module.End.hasEigenvalue_iff_mem_spectrum`, `eigenvalue_mem_ball`; the $\pm1$
  slack in `eigLowerBound` / `eigUpperBound` gives strictness), the real/complex
  spectrum bridge `RatHermitian.mem_spectrum_toComplexMatrix_iff`, the bisection
  invariant `bisectInterval_count_invariant` (count(lo) ≤ i < count(hi) preserved
  by every halving step with **no** hypothesis on `countEigsBelow`), the
  Archimedean limit `ComputableReal.toReal_eq_of_approx_near`, the sandwich and
  seeding lemmas, and the two reductions `bisectLimit_is_eigenvalue_of_sturm` and
  `bisectNth_converges_to_ith_of_sturm` to one canonical hypothesis
  `IsSturmCount A e := ∀ t : ℚ, countEigsBelow A t = #{j | e j < t}` at Mathlib's
  `IsHermitian.eigenvalues`. Zero new sorrys; the two target bodies are
  byte-identical to before. 586 lines; commit e4f2e0748.

## What we advanced but didn't complete

- `bisectLimit_is_eigenvalue` and `bisectNth_converges_to_ith` stay open, now
  each one line away from closing: what remains is brick (i),
  `sturm_count_of_unreducedTridiagonal : IsUnreducedTridiagonal H.entries → IsSturmCount H.entries H.isHermitian.eigenvalues`,
  ~500–800 LOC in-house with no Mathlib blocker — the three-term recurrence for
  `leadingMinorSeq` of a tridiagonal matrix by Laplace expansion of the leading
  submatrix (~120–180, the `Fin.castLE` block-determinant bookkeeping is the
  cost), no consecutive zeros with opposite-sign neighbours from the recurrence
  and $b_k \ne 0$ (~40), Cauchy interlacing of leading principal submatrices or
  Parlett's sign-pattern induction (~200–300; `CourantFischerMinMax.lean` has an
  interlacing pigeonhole to mine), and the count identity by induction on $k$
  under the strict-below convention plus the charpoly-roots link (~150–250).
- Road-001 U4 stays open on its own verify clause: the twins *add* clean names,
  they do not *remove* contaminated ones, so `make warrant-empty` still reads 49
  actionable carriers until U6 deletes the seven originals, `Represents` /
  `PVMRepresents` / `borelFunctionalCalculus` and the two axiom declarations
  (~1 session). Also named: a `SpectralMeasure`-level non-degeneracy model for
  `RepresentsBorel` needs self-adjointness of `pvmUnbOperator` (s902 open item
  (a), est. 1–2 sessions); and the six Stones proofs consume `hE` only through an
  UNUSED domain step, so hE-free forms are provable verbatim and strictly
  stronger — kept the binder to match the road's shape, to be dropped at U6.
- Option (a) for prop-2026-09-09-002 is planned, not executed here:
  `META/prop-2026-09-09-002-option-a-plan.md` (commit d0c8cb130) measures it
  member-level — no finite-particle submodule exists in `FockSpace.lean` (the
  predicate lives only as inline hypotheses on `ccr` and `creation_adjoint` and
  two private `Memℓp` lemmas), 11 top-domain sites in `ScalarField.lean`, the
  `poincareRep_domain` obligation becomes exactly one new true axiom, ~230 Lean
  LOC in 7 steps. The peer seat owns the execution (Mischa approved (a) this
  session); `ScalarField.lean` and `FockSpace.lean` were handed to it after
  7659e3c22.
- Two census rows are undecided for stated reasons, not budget: `NontrivialZetaZero`
  needs the existence of a nontrivial zero (Hardy 1914; Mathlib proves only
  closedness/discreteness of `riemannZetaZeros` and the trivial zeros with
  $\Re s < 0$) — a build-queue item, never a stub; `OrthogonalizingEvolution`
  demands `ArisesFromOrthogonalizingEvolution 1 1`, an uninterpreted axiom
  predicate with no producer or eliminator, uninhabitable at this layer BY DESIGN
  since s801 so that the Margolus–Levitin axiom over it is neither provable nor
  refutable; the honest artifact is a disclosure naming that decision.
- The R4 gate's five unverified wall records were re-derived by execution
  (`META/blocker-rederive-s904/`, 15 scratch probes). Two hold exactly:
  `Wightman_massGap_implies_OS_massGap` (the gameable existential still closes
  by `trivialOSTheory` from $0<\Delta$ alone; `osFromWightman` still does not
  exist; only Wick brick 1 is axiom-clean) and `uv_stability` (the package
  fields are still opaque placeholder Props; no module defines an RG map). Three
  were wrong in ways only execution shows. `haagKastler_is_lcqft_on_minkowski_unconditional`:
  the "Lorentzian-metric prerequisite" has been closed since s799 —
  `CausalOrderOn minkowskiGlobHyp` synthesizes and the sorry-free companion
  `haagKastler_is_lcqft_on_minkowski_causal` already proves isotony, locality
  and covariance over the canonical net — and the real wall is that `A.algebra`
  carries no multiplication (`HMul` synthesis fails), so the Haag–Kastler
  commuting-subalgebras conclusion is unstateable; the binder over an arbitrary
  `GlobHypSpacetime` also has no causal order. `self_verification_chain`: it is
  *not* poisoned by `verdictByte` (a total, zero-axiom def) — the `sorryAx` is
  its own body and the closure's `IsDefEq` is the Lean4Lean adapter axiom
  entering through `HasType` in a hypothesis type; "blocked on finite-VEnv" is
  superseded by s803's `no_injective_venv_byte_encoder`; the strong
  `typeCheck_rm_simulable` it needs does not exist. `latticeGapSurvivesContinuumLimit_unconditional`:
  a defined, axiom-clean 4-D eigenvalue pair *does* exist
  (`transferMatrix_largestEigenvalue` / `_secondEigenvalue`), but restating the
  target at rung 3 over it is kernel-refutable — the transfer matrix takes no
  lattice spacing, so `latticeMassGap = C/a` has no uniform floor — which also
  exposes the done, conditional-form `lattice_massGap_uniform` as a reduction
  lemma with an unsatisfiable premise. Its unsatisfiability theorem is being
  landed in-tree as this journal is written.

- **The live dashboard re-diverged, and this close-out did not deploy.** The
  s902 guardrail — `/api/atlas/manifest`'s `sources.gitHead` must resolve
  locally before any deploy — fails again: the live manifest was generated
  2026-09-12 from `7cb872ea8`, absent from every branch, worktree and reflog,
  and stamped `sessionNumber` 904. The live declaration index serves 437 files
  and seven are not on main (a P-versus-NP-compiled arc: `Complexity/{PolyTime,
  RandomSAT, PhysicalSearchBudget, BoundedVerificationAsymmetry}`,
  `Interpretability/FuelBoundedAgreeBF`, `Metatheory/PvsNPCompiled`,
  `Validation/SATHardnessTest`, 4,710 lines). A `make deploy` from main would
  delete them from the only place they are visible, so none was run; the seven
  are preserved verbatim under `META/orphaned-dashboard-tree-2026-09-18/` and
  `prop-2026-09-18-001` (level 3) carries the s902-style options. The other
  clone also ran as session 904, so the journal numbering collides; that is
  Mischa's to settle. The peer seat caught the stale premise in my own message
  ("gitHead resolves in-repo, deploy is safe") before I acted on it.

## What worked / what didn't

**Triage before swinging worked, and it was cheap.** The narrative's two
worries about the ranked #1 — "fresh swing" and "inside prop-002's blast radius"
— dissolved in one grep (only `adjoint` constructs an OVD; `freeScalarField` is
a `WightmanTheory`) and one read of `.proposals.json` (the repair was approved
and unexecuted). Twenty minutes of orientation turned an unattackable sorry into
an authorized structural landing.

**Execution answered a question reading had carried for four sessions.** The
witness census had been "gate it or retire it in writing" since s896. Forty-three
probe compilations plus forty-one adversarial re-runs settled it: 41 inhabited
(20 physical), 2 undecided, 0 empty. Heartbeat 655's fear — more
`FiniteVolumeSchwingerFamily`-class vacuities — did not recur once. The
detector's own disclosure ("no named producer, never proved-uninhabited") was
exactly right, and a gate on the raw census would have raised 41 false alarms.

**The road's pricing was wrong in the reassuring direction.** U4 was described as
"re-proving the six sites". Member-level measurement found every one of them
consumes `hE` only through `hE.1` producing an unused term: the contamination
never entered a single proof, it rode in on the binder's type alone (the s901
mechanism). The twins are 30-line copies, and hE-free forms are free.

**What didn't work: my own instrument discipline, twice.** I dispatched four
worktree units and a 43-row fleet before running `ListAgents`; the peer seat had
started the same census five minutes after me (memory
`listagents_before_editing`, now with an s904 recurrence note). And my first
census workflow carried three rows instead of forty-three because I truncated
the argument list while typing it — the workflow's first log line said so and I
did not read it. No damage either time; both are the month's lesson
(the instrument speaks first) applied to myself. A third, smaller and
permanent: five `discovery` events in the first half hour shipped without a
plain-language gloss, before the first `SCHEMA_WARN` had fired; the activity
log is append-only, so the session's PLG gate reads 11 of 16 and stays there
(memory `emit_needs_plg_always`, s904 recurrence: the gap is always the first
emits of a session, so the session_start emit is the rehearsal).

**Rejected alternatives.** A `dite`-guarded definition of `adjointFieldMap_vec`
(choose the representative when it exists, else 0) would have made the def
sorry-free while leaving the spec false as stated — moving the hole, not
closing it; rejected in favour of the field. Landing the bisect reductions by
making the targets *depend* on a sorry'd Sturm lemma would have hidden contagion
behind a clean-looking body; rejected in favour of hypothesis-form reductions
that leave the targets' sorrys honest. Doing the five `decide`-closable
`native_decide` retirements myself was rejected because prop-003 (A) rebuilds
the same native-decide-heavy shards; the peer batches them with the decision.

## Proof patterns discovered

- Frozen-record structure for a deleted axiom's quantification domain: when an
  axiom quantified over a structure is refuted and the repair adds a field, copy
  the old field set verbatim as its own structure (`OVDWithoutAdjointExistence`),
  inhabit it with the counter-model, and prove `∃ φ f y, ∀ z, ¬ spec` — the
  certificate that the new field is not derivable from the others (the s739
  conjunct-independence question, answered by a theorem) survives the refactor
  and the axiom's deletion. Key lemma: the ℓ² unboundedness `key` (coefficients
  $m$ are not square-summable), reused from the audit probe.
- Hypothesis-form reduction as the landing unit for a big brick: state the
  missing ~600-LOC result as a `def IsSturmCount … : Prop`, prove
  `target_of_sturm (h : IsSturmCount …)` sorry-free and `assert_pure_kernel`,
  and leave the target's own `sorry` untouched. The bricks bank; the honest hole
  stays visible; the eventual closure is one line. Pin the hypothesis from both
  sides (provably false at the countermodel, satisfiable at `pathTridiag3`).
- Predicate-swap migration with mutation-controlled pins: `assert_not_axiom` on
  the twin plus `assert_uses_axiom_matching` on the original, so the pin proves
  the contamination is gone AND that the string it names still resolves — a
  rename breaks the build instead of vacuating the guard.
- `dite` homogeneity versus additivity: a nonzero scalar never moves a component
  family across a `Memℓp` guard (`Memℓp.const_smul` both ways via $c^{-1}$), so
  smul-linearity survives on the full space while additivity fails — the exact
  line between the sibling axioms, one true and one refuted.
- The bisection invariant needs no monotonicity; only its seeding at the
  Gershgorin endpoints does, and that is exactly where the Sturm hypothesis
  enters. Separating the two is what makes the reductions strictly stronger
  than the tridiagonal-hypothesis form.

## Difficulty calibration

- `adjointFieldMap_vec`: rated unknown, actually STRUCTURAL — not a proof at all
  but an approved restatement; the single-file blast radius made it a one-hour
  landing.
- `adjointFieldMap_vec_spec`: rated trivial, actually FALSE-as-stated for every
  possible definition (a statement finding with a kernel certificate), then
  `choose_spec` after the field — a "trivial" theorem whose difficulty was
  entirely in the structure it quantified over.
- `bisectLimit_is_eigenvalue` / `bisectNth_converges_to_ith`: rated hard, still
  hard — but the decomposition split off ~586 lines of MEDIUM work (Gershgorin,
  invariant, limit) leaving one HARD brick; the s903 estimate "~600–900 LOC for
  the Sturm count" stands at ~500–800 after the split.
- `freeScalarField_fieldMap_map_smul_axiom`: the proposal priced it at ~40 lines,
  actual 139 (three helper lemmas; two keyed-`rw` iterations failed across the
  `ScalarFockSpace`/`BoseFockSpace` SMul instance paths and `exact` at default
  transparency fixed both).
- Road-001 U4c: priced as "re-proving" seven sites, actually binder swaps of 30
  lines each because the hypothesis was never consumed.

## Literature

**Riesz representation (the new OVD field).** Riesz, *Sur une espèce de géométrie
analytique des systèmes de fonctions sommables*, C. R. Acad. Sci. Paris 144
(1907), 1409–1411, and the 1907 *Sur les opérations fonctionnelles linéaires*;
the Hilbert-space form is Fréchet–Riesz (Reed & Simon, *Methods of Modern
Mathematical Physics* I, Thm II.4). Our statement is the textbook one restricted
to a dense domain: representability of $x \mapsto \langle\phi(f)x,y\rangle$ on
$D$ is boundedness there, and Lean makes the point textbooks elide — the
condition is a per-object hypothesis, not a theorem about all objects
(https://link.springer.com/article/10.1007/s00283-026-10563-w).

**Wightman axioms, adjoint and hermiticity.** Streater & Wightman, *PCT, Spin and
Statistics, and All That* (Princeton University Press, 2000 ed.), Ch. 3: the
boundedness/adjoint behaviour on the common invariant domain is part of the
axioms; the constructive alternative (Glimm & Jaffe, *Quantum Physics*, Ch. 6–8)
proves it from Fock-space estimates $\|\phi(f)\psi\| \le C_f\|(N+1)^{1/2}\psi\|$
(https://www.jstor.org/stable/j.ctt1cx3vcq).

**Segal field and the `Memℓp` guard.** Reed & Simon II, *Fourier Analysis,
Self-Adjointness* (Academic Press, 1975), §X.7: $\phi(f) = a(f) + a^\dagger(f)$
on the finite-particle domain. The Lean definition totalises the unbounded
operators with a `dite` on square-summability; s904's theorem is that this
totalisation is homogeneous, and s903's refutation that it is not additive
(https://www.tandfonline.com/doi/abs/10.1080/00411457608230829).

**Gershgorin bracket.** S. A. Gerschgorin, *Über die Abgrenzung der Eigenwerte
einer Matrix*, Izv. Akad. Nauk SSSR, Otd. Fiz.-Mat. Nauk 7 (1931), 749–754.
Mathlib's `Matrix.eigenvalue_mem_ball` is the disc form; our lemma composes it
with the spectrum–eigenvalue bridge and a rational-to-real cast
(https://mathworld.wolfram.com/GershgorinCircleTheorem.html).

**Sturm-sequence bisection.** Givens' 1954 method; Wilkinson, *Calculation of the
eigenvalues of a symmetric tridiagonal matrix by the method of bisection*,
Numer. Math. 4 (1962), 362–367; Parlett, *The Symmetric Eigenvalue Problem*
(SIAM 1998), §7.4/§8.4; Golub & Van Loan, *Matrix Computations*, Thm 8.4.1.
Formalization forced the convention textbooks leave implicit: `countEigsBelow`'s
`signChanges` registers no change on the tail pair $(p_{n-1}, 0)$, so the count
is of eigenvalues *strictly* below $t$, which is why `IsSturmCount` is stated with
`<` (https://link.springer.com/article/10.1007/BF01396441).

**Hardy 1914 (the undecided zeta row).** G. H. Hardy, *Sur les zéros de la
fonction ζ(s) de Riemann*, C. R. Acad. Sci. Paris 158 (1914), 1012–1014 —
infinitely many zeros on the critical line, which is what a producer of
`NontrivialZetaZero` would have to port
(https://link.springer.com/article/10.1007/BF02421310).

## Formalization insights

**(a) What Lean forced precision on.**

- *Axiom over a structure versus field of the structure.* The sentence
  "every OVD's adjoint functional is representable" is false; the sentence
  "an OVD has a representable adjoint functional" is a definition. English does
  not distinguish them; the type of the quantifier does. The frozen structure
  makes the difference a theorem (`adjoint_vector_exists_not_derivable`).
- *Contamination through binder types.* Seven theorems carried two refuted axioms
  in their closures without any proof ever using them: `hE.1` produced an unused
  term. `collectAxioms` is syntactic and a `def : Prop` used as a binder injects
  its own closure. No proof-level repair reaches that; only a predicate swap does.
- *Strict versus non-strict in the Sturm count.* Whether the count is of
  eigenvalues $< t$ or $\le t$ is a convention every textbook states in prose;
  here it is forced by one branch of `signChanges` on the pair $(p_{n-1}, 0)$,
  checked at the 1×1 case (minors $(1, a-t)$, count 1 iff $a < t$).
- *Which hypothesis each step uses.* Bisection is usually presented as "Sturm
  count + halving converges". The formal split shows the halving invariant uses
  nothing about the count and monotonicity is spent exactly once, at the
  Gershgorin seeding — so the s903 countermodel (count 2 at $t=-1$, count 1 at
  $t=-2$) breaks the algorithm without breaking the invariant.
- *Homogeneity of a `dite`.* `Memℓp.const_smul` in both directions is the whole
  content of a "Mathlib-debt axiom" that stood for 665 sessions.

**(b) What was surprising.** The census. A detector that had listed
`FiniteVolumeSchwingerFamily` as its #1 finding for 57 sessions — correctly, it
was empty — then listed 43 more rows, and every one that could be decided is
inhabited. The alarm rate of "no named producer" as a proxy for vacuity is,
measured, 1 in 44. That is not an argument against the census; it is the
argument for executing its queue instead of gating on it, and for treating the
detector's own disclosure as the specification. On the Wheeler side: two rows
are undecidable *by design*, one because the mathematics needs Hardy's theorem
and one because s801 deliberately left an axiom predicate uninterpreted so that
the Margolus–Levitin bound over it could be neither provable nor refutable — a
structure whose emptiness is a decision, not a fact.

## In plain language

A club used to promise that every member could be reached by phone, and one
member had no phone, so the promise was false. Rather than keep repeating it,
the club put "has a phone" on the application form. The promise is now true
because it is checked at the door — and the phoneless applicant is simply not a
member. That is what happened to the adjoint of a quantum field this session:
the condition moved from a claim about everybody to a line on the form.

The other half of the session was walking a corridor of forty-three doors that
had no visitor log. The auditor had feared they were bricked up. Turning each
handle found forty-one open, two locked with a reason written on the door, and
none bricked.

Analogy confidence: 86/100
Breaks down where: the club analogy drops that "has a phone" is boundedness of a
linear functional and that uniqueness is free from density; the corridor analogy
drops that a "degenerate" open door (a Unit witness) proves only that the room is
not walled off, not that it is furnished.

## How this connects to the mass gap

Three of the five landings sit on charter layers the Yang–Mills road runs
through. The OVD adjoint chain is Layer 2 (operator-valued distributions are
the type quantum fields live in; a Wightman field needs its adjoint on the
common domain, and until today that adjoint rested first on a false axiom and
then on a hole). Road-001 is the Layer-1 spectral spine: Stone's-theorem
generator/extension results are the bridge from a self-adjoint Hamiltonian to
time evolution, and their `_borel` twins are the first versions whose types
carry no refuted axiom. The `map_smul` retirement shrinks the free scalar
field's axiom closure from 17 to 16 named axioms — the toy the OS/Wightman road
is validated against. The bisection decomposition belongs to the other anchor:
computable eigenvalues of rational Hermitian matrices are the It-from-Bit side
of a finite spectral gap, and `IsSturmCount` is now the one sentence between a
Brainfuck-checkable bisection and a kernel-checked eigenvalue.

None of this is a step toward the Clay proof. All of it is the discipline the
charter demands: types that carry no falsehood, holes that stay visible, and
counts that mean what they say.

## What should happen next

1. **Brick (i), the Sturm count** — `sturm_count_of_unreducedTridiagonal`,
   ~500–800 LOC, no Mathlib blocker; closes both bisection sorrys in one line
   each. Start from the three-term minor recurrence via Laplace on leading
   submatrices; `CourantFischerMinMax.lean` has the interlacing pigeonhole.
2. **Road-001 U6** after U3b/U5: delete the seven originals, `Represents`,
   `PVMRepresents`, `borelFunctionalCalculus` and the two axiom declarations;
   land the hE-free twins at the same time. Then `make warrant-empty` moves.
3. **Self-adjointness of `pvmUnbOperator`** (s902 item (a)) — the missing
   `SpectralMeasure`-level model for `RepresentsBorel`, 1–2 sessions.
4. **The peer seat's landings**: prop-003 (A) in ItFromBit, prop-001 (D) on the
   Clay axiom's hypotheses, prop-002 (a) in ScalarField/FockSpace per the plan
   document, and the 36 census witnesses. Landed on main before this close-out:
   S8 (63b2c9181 — the refuted `map_add` axiom deleted with its durable
   refutation, `BoseFockSpace.finiteParticle` +546 lines, one new true axiom
   `freeScalarField_poincareRep_domain_axiom`, the three closures at 16 named
   axioms with no `sorryAx`), S7 (fc5d50447 — the Clay axiom and its
   `_unconditional` take `eulerLagrangeOp` and `IsEulerLagrangeOpOf` as binders,
   `schwingerDysonCondition` homogeneous, the Schwartz-preservation clause
   load-bearing against $S(\phi) = (\int\phi)^2$, the s799 junk-operator hole
   closed at the hypothesis), and census batch 1 (328dcb2f4 — 13 witnesses in 10
   files, +602 lines, purely additive; `HorizontalLiftPicard` was REJECTED by the
   peer's verifier for a real defect, `basePath := id` with `baseVel := fun t => t`,
   and repaired to $\gamma(t) = t^2/2$ for batch 2). Still in flight at close-out:
   S4 (prop-003 A, its worktree build was in the `wideTapeCheck` theorems when the
   account's session limit stopped both seats overnight) and the remaining ~24
   census units; both continue under the peer seat as the next session's work.
5. **Wire the census as a gate only on proved emptiness** (an `IsEmpty` proof or
   a contradictory-field finding), never on "no named producer": today's numbers
   say the raw signal is 41/43 false alarms. Re-run
   `detect-unwitnessed-structure.py` after the peer's witnesses land; the
   expected finding count is 2 plus new structures.
6. **`NontrivialZetaZero`**: port Hardy 1914 or a certified numeric zero
   (build-queue, Riemann pillar); until then its seven ∀-theorems are true and
   formally unwitnessed, and the file should say so.

Previous prediction calibration: s903 predicted the three proposals would be
"Mischa's, not mine" — they were answered this session, all three, in the peer
seat. New predictions: brick (i) is two sessions; U6 is one; the census
witnesses land this session or next.

## Open questions

- If a detector's queue converts 41-for-43 to "inhabited" under execution, what
  is the honest gate — proved emptiness only, or a floor on witness *quality*
  (physical over degenerate)? A Unit-algebra LCQFT theory is a witness the
  compiler accepts and the Physical Realism Principle rejects.
- Seven theorems carried a refuted axiom in their type and never used it. How
  many other "warrant-empty" carriers are contaminated only through a binder
  nobody consumes — and is `unused-hyp` crossed with `warrant-empty` the cheap
  detector for that class?
- Three of five wall records were wrong after 20–105 sessions, each in the
  direction of overstating what is missing (a prerequisite already landed, a
  poisoning that never existed, a construction that exists). Does a blocker
  record decay toward pessimism the way a "done" count decays toward optimism —
  and if so, is the R4 gate's re-derivation worth running every ten sessions
  rather than flagging every twenty?

## Sorry status changes

- `def adjointFieldMap_vec`: open → **done** (genuine; `Classical.choose` of the
  new field)
- `theorem adjointFieldMap_vec_spec`: open → **done** (genuine;
  `Classical.choose_spec`)
- `theorem bisectLimit_is_eigenvalue`: open (unchanged), now reduced sorry-free
  to `IsSturmCount` via `bisectLimit_is_eigenvalue_of_sturm`
- `theorem bisectNth_converges_to_ith`: open (unchanged), reduced via
  `bisectNth_converges_to_ith_of_sturm`
- New sorry-free, all pure kernel: `adjoint_vector_exists_not_derivable`,
  `adjointFieldMap_exists_hypothesis_yields_false`, `freeScalarField_fieldMap_map_smul_axiom`
  (now a theorem; closure adds `bosonGramPerm_cons_laplace`), `creation_smul_full`,
  `annihilation_smul_full`, `segalFieldFn_smul`, `SpectralMeasure.RepresentsBorel`,
  `representsBorel_iff`, `pvmUnbFunctionalCalculus`, the seven `_borel` twins,
  the 24 bisect declarations.
- Close-out scan on merged main (S4 + S7 + S8 + census batch 1 + lattice):
  10 open, 10 sorry tokens, 674 done (present proofs; 819 historical), 3
  vacuous, 440 dashboard nodes, 2 newly resolved today (`adjointFieldMap_vec`,
  `adjointFieldMap_vec_spec`); `lattice_massGap_uniform` stays `done` but is now
  documented as a vacuous reduction lemma with a kernel-unsatisfiable premise.

## Session audit

Every landing was built green in its worktree before merge: OVD unit full build
8741 jobs / 0 errors (WightmanAxioms 8296); road-001 unit full build 8740 / 0
(SpectralTheorem 2897, StonesTheorem 2938); ScalarField 8306 / 0 and its first
genuine importer Reconstruction 8311 / 0; FiniteDimSpectral 3339 / 0 twice.
Merged main verification build (e4f2e0748, separate worktree, own lock): 8741 jobs, 0 errors, all linters passed.
Honesty detectors: the OVD guard block adds 4 × `assert_no_sorry` +
4 × `assert_pure_kernel`; the counterexample file 2 + 2; StonesTheorem 6 + 6 +
6 `assert_not_axiom` + 6 `assert_not_axiom_matching` + 1 positive control;
FiniteDimSpectral 24 new declarations each guarded; no `native_decide`, no new
axiom, no vacuous close. Dashboard YAML lint 430/430. Two seats on one tree:
every commit pathspec-scoped, `git diff --cached` checked before each, no
amend/rebase.

## Files modified

- `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean` (+111/−87)
- `PhysProof/Analysis/Distribution/OVDAdjointCounterexample.lean` (new, +331)
- `PhysProof.lean` (+1 import)
- `PhysProof/Physics/QFT/FreeField/ScalarField.lean` (+139/−4)
- `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` (+74, +docstring)
- `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` (+243)
- `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean` (+553/−2)
- `PhysProof/Targets/MassGapFromLattice.lean` (+89/−9: the `hbound`
  unsatisfiability theorem, two docstrings)
- `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean` (one stale line
  citation in a docstring)
- `META/prop-2026-09-09-002-option-a-plan.md` (new), `META/witness-census-s904/`
  (REPORT.md, verdicts.jsonl, 42 probes), `META/blocker-rederive-s904/`
  (REPORT.md, results.json, 15 probes), `META/orphaned-dashboard-tree-2026-09-18/`
  (the seven live-only modules + README), `.roads.json`, `docs/AXIOM-LEDGER.md`,
  `.refused-escapes.json` (two notes refreshed), `.proposals.json`
  (`prop-2026-09-18-001`), `Papers/modules/PhysProof_Analysis_Distribution_OperatorValuedDistribution.html`
  + `.papers-db`, `heartbeats.md` (#656, #657), `.process-experiments.jsonl`
  (five overdue manual metrics recorded; `pexp-904-01`, `pexp-904-02` logged),
  `JOURNAL/session-904.svg` + `.mobile.svg`.
- Landed by the peer seat on the same main: S8 63b2c9181 (13 files, +1222/−78:
  `FockSpace.lean` +551, `ScalarField.lean` +205/−…, `MathLibDebt.lean`,
  `AxiomCooccurrence.lean`, `YangMillsMassGap.lean`, `.refuted-axioms.json`, the
  durable S8 refutation under `META/batch1-soundness-2026-09-08/findings/`, two
  module pages + `.papers-db`, the Yang–Mills paper index and `06-capstones.tex`);
  S7 fc5d50447 (`WightmanAxioms.lean`, `YangMillsMassGap.lean`,
  `GrandUnification.lean`); S4 560e36c71 (`ItFromBit/{Interpreter,
  GapCorrectnessStructureNative, GapCorrectnessStructureScanChecks, ItFromBit}.lean`,
  `DigitalPhysicsBootstrap.lean`, `GeorgiGlashow.lean`, `MoserSpindle.lean`,
  `docs/RIGOR-DETECTORS.md`, `dashboard/src/html/{glossary,client-app}.js`);
  census batch 1 328dcb2f4 (10 files, +602: `BellTheorem`, `LCQFT`,
  `ClusterExpansion`, `BoltzmannEntropy`, `CrystalLattice`, `ReggeCalculus`,
  `GaussianMeasure`, `ReflectionPositivity`, `Semigroup`, `Envariance`); and the
  detector repair 05393b6a8 (`scripts/detect-unwitnessed-structure.py` + fixture:
  for `structure … : Prop`, theorem producers count as witnesses — the
  `IsCausalSymmetry` row had sat in the findings for 59 sessions as a blind spot
  of the instrument, not a gap in the tree; the fleet's first instinct, a `def`
  wrapping a proof to satisfy the regex, was refused in favour of repairing the
  instrument).

## Activity log highlights

The events that carry the session: the `strategy` naming the play; the
`discovery` that the ranked #1 was an authorized restatement with a one-file
blast radius; the `milestone` for the retired `map_smul` axiom; the two `proved`
events with the ℓ²-escape gloss; the road-001 `milestone` ("seven rooms condemned
because the hallway was"); the bisect `discovery` (the invariant needs no
monotonicity); the census `insight` (41 open, 2 locked with reasons, none
bricked up); the `counterexample` for `lattice_massGap_uniform` (a thermostat
that reports temperature divided by room size); and the `insight` on wall
records decaying toward pessimism (the "ward closed" sign nobody takes down).
