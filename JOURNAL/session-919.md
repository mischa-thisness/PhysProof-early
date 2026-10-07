# Session 919 — 2026-10-06 (an axiom soundness sweep: nine axioms proved, two refutations repaired, RH named, nine degenerate statements labelled)

## Goal

Session 918 left two owner questions open, `s918-compact-simple-classification` and
`s918-node-trust-kernel-census`. The first rested on one finding: a project axiom that
is provable as stated, because `HasDynkinType` never mentions `G`. The worry it
raised was wider than one axiom. If one axiom can say less than its name, others can
too, and if one can say less, another can say *more* — something false. So this
session swept the declared project axioms: for each, a scout tried to prove it,
refute it, or show its statement degenerate, by kernel-checked probe; an independent
verifier then tried to break the scout's verdict. Ten groups, 86 verdicts.

The owner answered four decisions mid-session (`s919-gauge-division-continuity`,
`s919-free-scalar-sign`, `s919-degenerate-axioms-policy`,
`s919-small-statement-repairs`). Everything below that changes a statement was
approved in one of those four answers; everything else either preserves names and
statements or is a documentation change.

## What we proved / What we advanced

**Two axioms were false.** Both are kernel-checked, and both are now repaired.

1. `gaugeElement_inv_continuous_axiom` (s239) said every gauge transformation of
   every `PrincipalBundle` has a continuous inverse. `PrincipalBundle` never required
   the division map to be continuous. Over a point, with total space `Perm ℚ`
   topologised by cosets of the integer translations, the gauge transformation
   `p ↦ p σ⁻¹` (`σ x = 2x`) is continuous and its inverse `p ↦ p σ` is not
   (`5ae63f88b`). The repair, approved by the owner, adds the field
   `division_continuous : HasContinuousDivision G proj` (Husemoller's continuous
   translation function). The axiom's conclusion is now the pure-kernel theorem
   `GaugeTransformation.continuous_gaugeElement_inv_smul`, and the axiom is deleted.
   The counter-model still compiles, over a verbatim frozen copy of the s918 field
   set (`GaugeInvRefutation.PrincipalBundleWithoutDivision`). `principalBundleEquiv`
   shows the new structure is exactly the old field set plus the one field, and
   `division_hypothesis_is_necessary` shows the field cannot be dropped. The group
   instance on gauge transformations is axiom-free.
2. The free scalar field's axioms `vacuum_invariant`, `covariance`,
   `translations_generated`, `jointSpectralMeasure` and `spectralCondition` were
   *jointly* inconsistent. Each of three of them is refuted by the rest, so no one
   member is the culprit. The cause was one sign. `def massShellRestrictionFn`
   evaluated Mathlib's transform (kernel `e^{-2πi⟨x,ξ⟩}`) on the *forward* mass
   shell. Time translations then acted on one-particle states as `exp(-2πitω_p)`, so
   the Stone tie forced a negative energy that the spectral condition forbids. The
   definition now uses the inverse transform. No axiom text changed, but
   covariance's elaborated meaning did. The pre-s919 family is kept as a frozen,
   hypothesis-form record, `ScalarFieldSignDefect.lean`, and its
   `rfl` freeze checks were run against the pre-repair module. Replaying the
   refutation on the repaired file fails at exactly one step, the old phase law,
   which `massShellRestrictionFn_not_forwardPhase` now proves false.
   `repaired_oneParticle_energy_ge` gives `Re⟨P₀ψ,ψ⟩ ≥ 2πm‖f̃‖²`. That the repaired
   family is consistent is a paper-level model only, not kernel-checked.

**Nine axioms were provable as stated, and are now theorems with the same names and
statements** (closures `[propext, Classical.choice, Quot.sound]`):

- FockSpace's `bosonGramPerm_cons_laplace` (s235). It follows from a 20-line generic
  first-row Laplace expansion of the unsigned permanent, `permSum_cons_laplace`. The
  ledger had priced it at about 300 lines.
- The `fermionDualMapExt` quartet: the data, plus `_ιMulti`, `_add` and `_smul`. It
  is built through the conjugate module (`Module.compHom` with `starRingEnd ℂ` on a
  type synonym), which turns the needed conjugate-linear lift into an ordinary linear
  one. About 40 lines, against a ledgered ~700. With these five gone, FockSpace has no
  axiom, and 250 of the 262 library declarations that carried any of them become pure
  kernel. The other 12 still carry free-scalar axioms.
- `strongSubadditivity_axiom` (s204). The bridge `toMState` takes a density operator
  to Lean-QuantumInfo's `MState` through a tensor-product orthonormal basis. It comes
  with `vonNeumannEntropy_eq_Sᵥₙ` and three marginal lemmas, after which
  QuantumInfo's kernel-pure `Sᵥₙ_strong_subadditivity` applies. The same bridge gives
  genuine subadditivity and the Araki–Lieb one-way triangle as new theorems. The old
  `subadditivity_from_strongSubadditivity` was misnamed; its docstring now says what
  it proves, and the rename is left to the owner.
- `hermitian_eigenvalues₀_continuous` (s250). Weyl's perturbation inequality
  `|λₖ(B) − λₖ(A)| ≤ ‖B − A‖`, proved by the inertia (dimension-count) argument
  over ℝ.
- `multivariate_continuous_to_shallow_relu_uat_axiom` (s346). Stone–Weierstrass in
  the ridge-cosine subalgebra of `C(K, ℝ)`, plus the s249 scalar universal
  approximation theorem applied to each ridge cosine. The planned signed-Riesz +
  Cybenko route was not needed. With the Weyl retirement, the neural gap detector's
  capstone `neural_extends_bf_gap_detection_unconditional` is pure kernel.
- `relu_discriminatory_axiom` (s421). Steep ramp differences converge to half-space
  indicators by dominated convergence, so the two Jordan parts of the measure agree on
  every half-space. `Measure.ext_of_charFunDual` then makes them equal, and mutual
  singularity makes both zero.
- `transferMatrix_contraction_axiom` (s239), after an approved definition repair. Its
  statement was *equivalent* to `Measure.haar univ = 1`. Mathlib's `haar` is
  normalised at a compact chosen by `Classical.choice`, so that is a claim about
  choice, neither provable nor refutable. The timeslice measures now use
  `normalizedHaar G = haarMeasure ⊤`, and the contraction is a 45-line proof.

Two more axioms, `instT2SpaceG₂` and `instT2SpaceE₈`, were redundant: their sibling
`CompactSimpleLieGroup` axioms already carry a `t2` field. They are now instances
projecting that field. That is not a proof from the kernel: Hausdorffness still rests
on the opaque exceptional-group axioms, just no longer twice.

**Statements restated, all approved by the owner.**
`berry_keating_operator_existence_axiom` was proved, pure kernel, equivalent to
Mathlib's `RiemannHypothesis`. Its operator half has an axiom-free diagonal witness,
because `zerosAreEigenvalues` records each zero by its ordinate, which is real
whatever the real part is. Its critical-line half never mentions the operator. It is
now `riemann_hypothesis_axiom : RiemannHypothesis`, and the old name is a deprecated
theorem. `berryKeatingConjecture_unconditional` is pure kernel. The ledger entry moved
from level 2 ("known math") to frontier research (level 4); that placement is
provisional, pending decision `s919-rh-ledger-placement`.

`cameron_martin_withDensity_axiom` and its two theorems gained
`[SecondCountableTopology H]`. Unrestricted, the statement implies that no
real-valued-measurable cardinal exists (`cm_statement_forbids_rvm`, pure kernel in
hypothesis form). So ZFC cannot prove it if measurable cardinals are consistent, and
no proof could ever have retired it.

The Margolus–Levitin constant `piHbarHalfJouleSeconds` was `1.6566e-34` J·s. That is
above `h/4`, so the saturating two-level gate (ML 1998 §2.1) violated the axiom under
its documented reading. The constant is now exactly `h/4`, with kernel guards for both
the equality and the bound.

**Nine axioms are degenerate, and are kept and labelled.**
`compact_simple_classification`, `inclSU5_Spin10`, `inclPS_Spin10`,
`typeCheck_sound`, `transferMatrix_spectral_square_root_exists`,
`wightman_forward_tube_analyticity_axiom`, `OSHamiltonian_axiom` and the two
thermodynamic-limit axioms each have a trivial inhabitant: the trivial hom, `id`, a
constant function, the A₁ root system, or a checker stub that never accepts. Each
docstring now opens with a `DEGENERATE STATEMENT (s919)` banner. The new register
`PhysProof/Axioms/DegenerateStatements.lean` lists all nine, and the stratifier
gives them a flag but no new level. Seven restatement items (RQ-1 to RQ-7) are filed
for the owner.

**A defect in Lean's axiom cache**, reproduced twice. Lean v4.30.0-rc1's
`exportedAxiomsExt` memoizes a constant that is still being visited as `#[]`. When a
constructor is visited before its inductive, the inductive's exported closure loses
every axiom that enters only through the constructor. Which order happens depends on
the module's constant set. The integrated build reproduced it: putting the degenerate
register into `MathLibDebt.lean` added two declarations, and the Datum test's
positive pin failed. `ml_axiom_predicts_action_datum_in_Ici` had lost
`ArisesFromOrthogonalizingEvolution`. That pin is the only reason the build caught
it. `assert_pure_kernel`, `assert_not_axiom` and `#print axioms` read the same cache,
so they can pass when they should fail. Moving the register into its own module,
which has no inductives, cleared the failure. After the integrated build, the census of all 530 PhysProof inductives
(`META/s919-scope/postbuild/InductiveCacheCensus.out`) found 4 cached entries short,
each by the kernel three only, the same 4 as at HEAD. No project axiom is hidden
behind a short cache today. The permanent fix is an owner decision:
`s919-lean-axiom-cache-defect`.

## What worked / what didn't

Pairing every scout with an independent verifier worked better than any single pass
would have. The verifiers overturned nothing in the Lean. Every landing and repair
patch compiled, and the kernel confirmed every closure the scouts claimed. What they
did catch was prose. One patch said `fermionDualMapExt` was "never sorry'd"; it had
been, briefly, on 2026-04-16. The Cameron–Martin docstring said the identity fails
"on a non-separable H" when it fails on *some*. A Margolus–Levitin citation pointed
to §3 when the example is in §2.1. The Berry–Keating docstrings still credited
`spectrum_real` as the "formal backbone" of an argument that the s919 result shows
carries no content. In the prose-repair pass, the verifiers found the agents' own new
prose wrong in six more places. It gave the wrong origin session for the UAT axiom
(348; git says 346). It called the SSA axiom "principled" over a span in which it had
been false (until the s797 repair). It called `toMState` proved when it is a def. One
relative clause reversed the sentence's meaning. Agent-written prose needs the same
adversarial check as agent-written Lean, and it fails more often.

Three things did not go well.
- The Margolus–Levitin repair agent warned, in writing, that adding declarations to
  `MathLibDebt.lean` could trip the cache defect. I put the degenerate register there
  anyway, as the degenerate-relabel agent recommended, and relied on the build to
  tell me. It did, at the cost of one extra full build. Its own module was the right
  home from the start.
- All ten Fable 5.1 scouts died mid-run on usage credits (429). The workflow's null
  check retried each group on the session model, so no group was lost. The memory
  note `fable_credits_fallback` records this.
- I ran `scripts/generate-papers.py --help` to read its usage. The script does not
  parse `--help`, so it began regenerating all 467 papers. Its first two LLM calls
  failed, and I killed it. `.papers-db` is unchanged; its mtime is still 2026-10-05.

The detector run surfaced one expected false positive.
`multivariate_continuous_to_shallow_relu_uat_axiom` is now classed TAUTOLOGICAL
(2 → 3) because its body is a one-line application of
`ShallowRelu.approx_of_continuous`. That is the name-preserving wrapper shape, and
the real proof is the pure-kernel Stone–Weierstrass argument in that theorem. It is
not counted as done. It is left visible, not allowlisted.

## Difficulty calibration

The ledger's retirement prices, against what landed:

| Axiom | Priced | Landed |
|---|---|---|
| `bosonGramPerm_cons_laplace` | ~300 lines | about 20 |
| `fermionDualMapExt` quartet | ~700 | about 40 |
| SSA bridge | about 500 (the papers page) | about 120 |
| Weyl | ~200 (Courant–Fischer brick) | in-file; the inertia route is the one that landed |
| shallow-ReLU UAT | two bricks (signed Riesz + Cybenko) | needed neither |
| transfer contraction | Schur-test brick + ~120 | 45 |
| `relu_discriminatory_axiom` | ~150 | about 220 |
| gauge inverse | 200–350 | about 330 net |

Six of eight were priced too high, one too low, and one was right.
`pexp-904-02` records 6. The note on that record says the change under test, a
10-session re-derivation cadence, was never enacted
(`blocker-reverify-trigger.py` still defaults to 20). So the value measures how
pessimistic prices decay, and does not test the remedy. The pattern behind the
pessimism is the one heartbeat 687 named: a price written for one route is read
later as the price of the theorem.

## Literature / Evidence

- N. Margolus, L. B. Levitin, "The maximum speed of dynamical evolution",
  *Physica D* 120 (1998) 188–195, [arXiv:quant-ph/9710043](https://arxiv.org/abs/quant-ph/9710043).
  The verifier read the arXiv text: the saturating two-level example is §2.1.
- G. Cybenko, "Approximation by superpositions of a sigmoidal function",
  *Math. Control Signals Systems* 2 (1989) 303–314 (bibliographic record checked by
  web search).
- E. H. Lieb, M. B. Ruskai, "Proof of the strong subadditivity of
  quantum-mechanical entropy", *J. Math. Phys.* 14 (1973) 1938–1941 (checked by web
  search). The kernel proof used is Lean-QuantumInfo's `Sᵥₙ_strong_subadditivity`.
- M. V. Berry, J. P. Keating, "The Riemann zeros and eigenvalue asymptotics",
  *SIAM Review* 41(2) (1999) 236–266 (checked by web search).
- D. Husemoller, *Fibre Bundles*. The repair cites Ch. 4 §2 for the continuous
  translation function of a principal bundle. I did not re-check the section number
  at source.
- Solovay (1971) on real-valued-measurable cardinals and the Marczewski–Sikorski
  separable-support theorem are cited by the Cameron–Martin repair and its verifier.
  I did not consult either at source.
- Evidence:
  - `META/s919-scope/axiom-sweep/DIGEST.md` (86 verdicts, 10 groups, scouts and
    verifiers);
  - `META/s919-scope/landing/` (five retirement patches and their checks);
  - `META/s919-scope/repair/` (seven repairs, each with a check directory);
  - `META/s919-scope/postbuild/` (census and closures);
  - `META/s919-scope/prose/`, `prose2/` (prose repairs and their verifiers);
  - `META/s919-scope/gauge-refute/` (the first refutation and the option (C) probe).

## In plain language

Imagine auditing every lock in a large building. Most open only for their own key, as
they should. Ten turned out to be ordinary doors, which we have now relabelled as
doors. Nine have no tumblers at all: any key turns them. They are still on the
inventory, now with a sticker that says so, until someone fits real mechanisms. Two
opened for *every* key, and that is the dangerous kind. In both cases the fault was
not in the lock itself but in the frame it was mounted in: a missing strike plate in
one, and a frame hung upside down in the other. A door marked "service" turned out to
be the vault: the Riemann Hypothesis, under another name. Halfway through, we found
that the inspectors' logbook sometimes forgets that a lock exists. Only an inspector
who checks that a lock *is* there would notice; an inspector checking that no lock is
there never would.

Analogy confidence: 62/100

Breaks down where: a lock either exists or it does not. A "forgotten lock" here is
an axiom still in the proof term and missing only from a cache. "Opens for any key"
stands for an axiom from which `False` is derivable, which is a property of the whole
system of axioms, not of one lock. And relabelling a door changes nothing about the
building, while relabelling an axiom changes how much the library's theorems are
worth.

## What should happen next

Owner decisions opened this session, all with records in `JOURNAL/continuity/`:
- `s919-free-scalar-gap-normalisation`: add a sharp `hasMassGap (2πm)`, add a
  sharpness clause, rescale the shell, or leave it as is.
- `s919-published-paper-revisions`: the Riemann paper (Berry–Keating was RH), the
  Yang-Mills axiom tables, the signed-Riesz short, the objectivity-geometry routing
  sentence, the GUP capstone conjunct.
- `s919-lean-axiom-cache-defect`: an uncached, SCC-correct walk inside the gates; a
  census gate; or an upstream report.
- `s919-ssa-subadditivity-misnomer`: rename `subadditivity_from_strongSubadditivity`.
- `s919-degenerate-restatement-queue`: approve and prioritise RQ-1 to RQ-7.
- `s919-rh-ledger-placement`: confirm the rename and the level-4 placement.

Other follow-ups:
- About 17 generated module pages (`Papers/modules/*.html`) still describe retired or
  restated axioms. The worst is the RiemannHypothesis page, which presents RH as
  operator existence. They regenerate through `generate-papers.py --file` and
  `export-papers-html.py` at the next supersession. Use an Opus model override:
  Fable credits were exhausted on 2026-10-06. Check KaTeX rendering after.
- `spectralPVM_exists_axiom`: the sweep argues it ZFC-false (Gitik–Shelah) but did
  not kernel-check that. It is still the last Layer-1 item.
- The sweep's other UNDETERMINED and EXTRA findings are in the digest and were not
  acted on:
  - `IsDefEq.closedN'` with Lean4Lean's T-CONST derives False over an unrestricted
    `VEnv`.
  - Every gapped `OSTheory` has `S₂ ≡ 0`.
  - `ConnectionForm` is a subsingleton.
  - `cubitt_perez_wolf_encoding_halting`'s orientation is inverted.

### Previous predictions

Session 918 asked the owner about `s918-compact-simple-classification`. The sweep
found that axiom is not alone, and the owner's s919 answer for the class (keep,
relabel honestly, queue the restatements) covers it. `s918-node-trust-kernel-census`
is still open. The relu landing shows the gap concretely: `cybenko_lemma1`'s node
trust lists axioms that no declaration in the module uses.

## Session audit

Commits, in order:
- `5ae63f88b` (gauge axiom kernel-refuted);
- `f3b6e4ff3` (dashboard `/live` frames, the owner's mid-session question);
- `aef777dde` (explainer strip and the option (C) probe);
- `e844da3bc` (the sweep landing: retirements, repairs, restatements, labels, pins,
  ledger, registry, evidence);
- `279f6d45f` (prose repairs on the glossary, docs, ledgers and GUT headers;
  heartbeat 688).

- **Verification of every patch.** Each of the five landing patches and seven
  repairs was produced in patch mode and then checked by a separate agent. The
  checkers re-applied the patch to HEAD copies, recompiled pristine and patched
  copies under the lakefile options, re-ran the closures, and checked statement
  identity (`#check` text, type hash, or code projection). All twelve compiled and
  matched their approval. The four checks that came back not-ok were prose only, and
  their findings were fixed before landing.
- **Integrated build.** The full `bash scripts/lake-build.sh` ran four times. The first
  run failed at one job: the Datum test's presence pin, caused by the Lean cache defect
  and fixed by moving the register. Then green three times (8770 jobs): after the
  move, after the pin upgrades, and after the last prose edits. The root `#lint` found
  0 errors in 13,978 declarations. All new root pins hold:
  - `assert_axiom_retired` for the twelve retired names, the deleted gauge axiom and
    the renamed Berry–Keating name;
  - `assert_pure_kernel` on the retired theorems and their former carriers.
- **Closures measured post-build** (`META/s919-scope/postbuild/Closures.out`):
  - FermiFockSpace.car, BoseFockSpace.ccr,
    `neural_extends_bf_gap_detection_unconditional`, `vonNeumannEntropy_subadditivity`,
    `berryKeatingConjecture_unconditional`, `instGroupGaugeTransformation` and the
    free-scalar record theorems use the kernel three only.
  - `freeScalarField` and its consumers (`OS_reconstruction_unconditional`,
    `free_scalar_has_mass_gap`) carry exactly the 15 free-scalar axioms.
  - The ScalarField and record-module guards were upgraded to `assert_pure_kernel`
    on that evidence.
- **Instruments regenerated** (`make axiom-carriers`, `make stratification`): 133
  axioms, against 146 at session start. L2 54 → 45, L3 22 → 19, L4 69 → 68, L5 1 →
  1. Each move is accounted for:
  - L2: eight retired or deleted debt axioms, plus RH leaving for L4;
  - L3: SSA and the two T2 instances;
  - L4: the fermion data and `_ιMulti` axioms leave, RH arrives.
  - The degenerate flag reads 9, with nothing unmatched.
- **Honesty detectors.**
  - conditional-form: 24, unchanged (21 done-counted, 0 undisclosed).
  - tautological: 2 → 3; the new entry is the UAT wrapper, a false positive explained
    above and not counted as done.
  - axiom-discharge: findings 64 → 62 over 149 → 136 axioms in that tool's own count.
  - exfalso: 1 finding, 0 high-severity, unchanged.
  - warrant-empty: headline contamination 0, registry consistent.
- **Dashboard.** `validate-dashboard-js` passed and glossary coverage is clean. The
  glossary goes live only through `make deploy`.
- **Not verified here.** Kernel replay (`envcheck`) was not run. About 17 generated
  module pages and the published papers were not regenerated or edited (see next
  steps). The heartbeat sync was acknowledged; its public readback is checked at
  close-out.
- **Close-out gates.** The first `make end` stopped at the effort audit. (a) A
  `proved` event on FockSpace matched the sorry-db target `opaque BoseFockSpace`. I
  logged it as a real attempt (success): BoseFockSpace's CCR and adjoint lemmas lost
  `bosonGramPerm_cons_laplace`. (b) The never-give-up gate asks for a genuine attempt
  on one of its two "attackable" red targets. Both are the s840 marker pair
  (`horizontalLift_unique`, `horizontalLift_exists_unconditional`), which the s901
  postmortem classed architecture-blocked, with a reclassification proposal pending.
  This session's sweep confirmed why. Every connection form applies as the velocity's
  coordinates (`connectionForm_apply_eq`), so horizontality is exactly "the
  `Classical.choose` velocity is zero" (`horizontality_iff_velocity_zero`, in-tree).
  The statement stays undetermined (s896), and a further swing would be a gesture,
  not an attempt. I closed with `EFFORT_AUDIT_SKIP=1`. The gate cannot see this
  session's proof work, ten axiom retirements, because axioms are not sorry-db
  targets. The same run flagged a "new" `@[nolint sorryInDef]` at
  `MassGapFromLattice.lean:815`. It is the pre-existing one from line 760, moved by
  the Haar patch, so this is a line-number false positive. Open sorrys are
  unchanged: 7, plus 1 orphaned record.
- **Process metrics.**
  - `pexp-904-02` recorded 6, with the caveat that the remedy was never enacted.
  - `pexp-904m-01` recorded 0, for one session only.

## Sorry status changes

None. No sorry was added or closed. Thirteen axioms left the tree, and one was
renamed and restated:
- ten retired by proof;
- two redundant T2 instances now project a field;
- one refuted axiom deleted;
- `berry_keating_operator_existence_axiom` → `riemann_hypothesis_axiom`.

New pure-kernel theorems include `permSum_cons_laplace`, `WeylPerturbation.weyl`,
`ShallowRelu.approx_of_continuous`, `vonNeumannEntropy_subadditivity`,
`vonNeumannEntropy_triangle_ineq_one_way`, `normalizedHaar_univ`,
`GaugeTransformation.continuous_gaugeElement_inv_smul`,
`division_hypothesis_is_necessary` and the free-scalar record. The classifier
re-derives proof kinds at close-out. `strongSubadditivity` should move from
axiom-discharged to genuine, and so should the former carriers of the retired axioms.
