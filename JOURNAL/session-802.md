# Session 802 — the instrument measured itself, twice

## Goal

Execute s801's own next-list, in its order: (1) kernel-verify the two
agent-reported leads instead of inheriting them, (2) run `#axiom_carrier_census`,
written the session before and never executed. **Outcome:** the first produced a
theorem narrower than the lead claimed and stronger than either of us expected;
the second produced a wrong answer at #1 and #2, which is what a new detector's
first run is for.

## What we proved

- **`no_eigenvalue_labelling_matches_countEigsBelow`**
  (`FiniteDimSpectral.lean`). At
  `A = !![-1, 0, -2; 0, -2, 0; -2, 0, 1]` — middle row and column decoupled, so
  its real spectrum is `{-2, -√5, +√5}` — the leading minors at `t = -1` are
  `(1, 0, 0, 4)`. Two consecutive zeros; `signChanges` steps over them and
  reports **1**. A thousandth lower, at `t = -1001/1000`, the signs are
  `(+, +, -, +)` and it reports **2**. A smaller threshold with a larger count,
  so `countEigsBelow` is not the number of eigenvalues `≤ t` for **any**
  assignment of eigenvalues — the proof uses only that `{i | e i ≤ t}` grows
  with `t`.
- **`countEigsBelow_not_monotone`**, **`countEigsBelow_sturm_neg_one`**,
  **`countEigsBelow_sturm_below`** — the exhibits underneath it.
- All four `assert_pure_kernel`: `propext`, `Classical.choice`, `Quot.sound`,
  nothing else, **no `native_decide`**. A compiler-trusted countermodel against
  a Sturm-sequence claim would be exactly the wrong instrument.

## What we landed

- **Both bisect axioms' stated reasons corrected in place.**
  `bisectLimit_is_eigenvalue_axiom` and `bisectNth_converges_to_ith_axiom` each
  said "this follows from `countEigsBelow_eq_spectrum_count`". That parent was
  repaired on 2026-08-06 to require `hminors` (no vanishing leading minor);
  neither corollary inherited it. The new theorem shows the lost hypothesis is
  not a technicality but the entire correctness argument, failing exactly at a
  threshold a bisection can reach.
- **The carrier filter, corrected — `generatedLeafNames` + a projection check.**
  `#axiom_carriers` was counting Lean-minted `casesOn` / `rec` / `mk` / `injEq`
  / field projections as carriers.
- **`#axiom_pair_census`'s heaviest-carriers list, corrected** — it carried
  `freeScalarField_isWightman.match_1_1` tied at 17 with the seven genuine
  free-scalar-field declarations. Its *headline* pair count was deliberately
  left alone, with the reason written in the file.
- **A stale `56`** in the carrier module's own header, from the raw probe that
  motivated it, corrected to the measured 54.
- `pexp-802-01` logged **and measured in the same session**.

## What worked

- **Attacking the mechanism instead of the target.** The leads named two axioms
  whose refutation needs `computableEigenvalues` evaluated to a limit — hard.
  Both rest on `countEigsBelow`, which is computable over `ℚ`, and the defect
  there is finite arithmetic. The theorem that came out is *stronger* than a
  refutation of either axiom: it is about every possible labelling.
- **Choosing monotonicity as the contradiction.** The audit's route needed the
  spectrum `{-2, -√5, +√5}` — real algebra, Mathlib's `isHermitian.eigenvalues`,
  a hard formalization. Monotonicity needs none of it: two rational thresholds
  and `Finset.card_le_card`. Same defect, and the proof does not mention an
  eigenvalue.
- **Pointing the new instrument at my own previous edit.** That is what found
  the pallet problem. The predicate I introduced in s801 to repair
  Margolus–Levitin reported 24 carriers for a change I had described as
  touching nothing; 16 were structure boilerplate; the real number is 8.
- **Checking the census's first output against source before reporting it.**
  "The heaviest debt in the repository is two placeholders nobody talks about"
  is a good sentence and it was false.
- **Running the falsifier in the session that stated the hypothesis.** It came
  back *partial*, which is more useful than either branch I had written down.

## What didn't

- **The heartbeat-530 hypothesis was too strong.** "Every whole-environment
  sweep has the pallet problem" — measured 2 of 3. `#axiom_pair_census`'s
  headline is provably clean, and `assert_axiom_cooccurrence_confined` is
  unfiltered but fail-closed, so inflation there breaks the build loudly rather
  than misleading quietly. Recorded flat rather than improved.
- **`decide` cannot close `countEigsBelow` goals.** `Rat` literals under
  `List.countP` with `![…]` indexing get stuck at the `Decidable` instance;
  `simp [List.countP_cons]` then `norm_num` closes them. Predictable in
  hindsight — the file's own s797 note says `Matrix.det` does not kernel-reduce
  — but I tried `decide` first anyway.
- **`attempt-log.py` has no home for this work.** It keys on open sorrys; a new
  theorem refuting a *stated reason* is not an attempt on any target, so the
  effort ledger has no record that the session's main result happened.

## Proof patterns discovered

- **When a lead names a hard target, look for the shared mechanism underneath
  it.** Two axioms, both allegedly false, both requiring a limit computation to
  refute. One shared computable function, and its defect is finite arithmetic.
  Refuting the mechanism was cheaper *and* gave a theorem about all labellings
  rather than about two declarations.
- **Prefer the invariant the object must satisfy over the value it must
  compute.** "This counts eigenvalues" invites you to compute eigenvalues.
  "A count of things `≤ t` is monotone in `t`" invites you to evaluate at two
  thresholds. The second is a theorem about the *type* of claim being made and
  needs none of the mathematics the first drags in.
- **The pallet problem: a whole-environment sweep must say what counts as a
  declaration.** Lean mints eliminators, constructors, `injEq`, `sizeOf_spec`
  and projections per structure. An axiom in a structure's *type* collects a
  dozen; an axiom used only in proofs collects none. Unfiltered counts are
  therefore not comparable **across** axioms — fine for a per-axiom pin, fatal
  for a ranking.
- **Fix the number that is wrong; leave the one that is right.** The pair
  census's heaviest list was inflated and its pair count was not, because an
  auxiliary contributes no pair its parent does not. Changing both would have
  broken the comparability of the published 244 (s789) / 248 (s802) lineage for
  no gain. The reason is written at the call site.

## Difficulty calibration

- `no_eigenvalue_labelling_matches_countEigsBelow`: rated HARD, actually EASY —
  I expected `Matrix.isHermitian.eigenvalues` and real algebra; the monotonicity
  framing removed all of it. Seven lines.
- `leadingMinorSeq_sturm_neg_one` / `_below`: rated EASY, actually EASY, and the
  s797 `leadingMinorSeq_diag01_eq` lemma was a line-for-line template —
  `det_fin_one` / `det_fin_two` / `det_fin_three`, one `interval_cases`.
- `countEigsBelow_sturm_below`: rated TRIVIAL, actually EASY — the only real
  friction of the session, and it was tactic idiom (`decide` stuck on `Rat`
  under `List.countP`), not mathematics.
- The carrier-filter repair: rated TRIVIAL, actually TRIVIAL to write and
  MEDIUM to *trust* — the fix is four lines, but establishing that the pinned
  sets did not move required re-measuring both and re-running the full build.

## Literature

- Parlett, B. N., *The Symmetric Eigenvalue Problem*, SIAM Classics in Applied
  Mathematics 20 (1998), Ch. 3,
  [doi:10.1137/1.9781611971163](https://doi.org/10.1137/1.9781611971163) — the
  source `countEigsBelow` cites for the Sturm-sequence count. Its statement is
  conditioned on the leading principal minors being nonzero; that condition is
  what the 2026-08-06 repair restored to the parent and what the two corollary
  axioms still lack.
- Sylvester, J. J., "A demonstration of the theorem that every homogeneous
  quadratic polynomial is reducible by real orthogonal substitutions to the form
  of a sum of positive and negative squares", *Phil. Mag.* **4** (1852) 138–142,
  [doi:10.1080/14786445208647087](https://doi.org/10.1080/14786445208647087) —
  the law of inertia the counting argument rests on. It is about *nondegenerate*
  forms; the double zero at `t = -1` is precisely the degenerate case.
- Golub, G. H. & Van Loan, C. F., *Matrix Computations*, 4th ed. (2013), §8.4
  — bisection with Sturm counts, and the standard caveat that the count is
  computed by a recurrence which must be guarded where a minor vanishes.

## Formalization insights

- **A refutation of a stated reason is not a refutation of the claim, and
  saying so is the whole job.** The two axioms may still be true; a bisection
  could reach an eigenvalue despite miscounting on the way. What is gone is any
  argument in this repository that it does. Both docstrings now say exactly
  that, in those words, because the temptation to let a strong correction imply
  a stronger result is the failure mode s801 spent a session on.
- **An instrument's blind spot is invisible from inside its normal use.** The
  carrier filter was correct for every axiom I had pointed it at, because none
  of them lived in a structure's type. It took aiming it at my own work — where
  I had an independent account of what the answer should be — to see it. That
  is an argument for measuring your own edits with your own tools, not because
  it audits the edit, but because it is the only place you reliably hold a
  second opinion.
- **Comparability is a property of a filter, not of a count.** A per-axiom pin
  survives an inflated filter as long as the inflation is stable; a ranking does
  not. The two guards were unaffected and the census was wrong at the top, from
  the same defect.

## In plain language

The project has a routine that counts how many of a matrix's characteristic
numbers fall below a chosen level. It works by watching a short sequence of
determinants change sign. This session found a matrix where the sequence passes
through zero *twice in a row*, and the routine steps straight over that and
undercounts.

The clean way to show it is wrong needed none of the mathematics you would
expect. Rather than work out what the true numbers are and compare, ask the
routine the same question at two nearby levels. Any honest counter of "how many
are below this line" has to answer at least as large a number as you raise the
line. This one answers **two** at the lower line and **one** at the higher.
Whatever it is counting, it is not that — and the argument never has to know a
single one of the actual numbers.

The second half of the session was the same lesson pointed at myself. The tool
built yesterday to ask "what is standing on this assumption?" was counting the
scaffolding the proof assistant erects around every data structure as though it
were work someone wrote. It reported twenty-four things standing on a change I
had just made, when the honest answer was eight. I only looked because I
happened to already know the answer.

Analogy confidence: 93/100
Breaks down where: "characteristic numbers" glosses eigenvalues, and "watching
determinants change sign" understates that the sequence is of *leading principal
minors* of a shifted matrix — the shift is what makes the count depend on the
level at all, and the metaphor hides it.

## How this connects to the mass gap

Sideways, through the honesty layer rather than the physics. `countEigsBelow`
sits in the computable-analysis tower, not on the Yang-Mills road; nothing here
moves the gap. What does connect is the instrument: the same sweep that mispriced
two placeholders this session is what measured the Clay axiom's blast radius at
six last session, and a ranking that had been wrong at the top would have pointed
the charter's retirement-priority order at the wrong debt. The census exists to
decide what to retire first on the road to the gap. Getting its ordering right is
upstream of every choice it is supposed to inform.

## What should happen next

1. **The seven remaining `GRADE-MISMATCH` verdicts** in
   `META/citation-audit-s801-{A,B}.md` — still unverified, still leads. Same
   protocol: probe file, `#print axioms`, then act.
2. **Whether the two bisect axioms are themselves false** — needs
   `computableEigenvalues` evaluated to its limit at
   `sturmCounterexampleMatrix`. Named in both docstrings; genuinely open.
3. **`pexp-801-01`'s sweep** (recheck ~s804): docstrings saying *only* /
   *provided* / *for admissible* beside a declaration with no matching
   hypothesis. Two of s801's three false axioms had that shape.
4. **For Mischa, unchanged and ahead of everything else:**
   `prop-2026-08-08-006` (the Clay axiom's quantification) and
   `prop-2026-08-08-005` (the 54-carrier migration + the honest-count taxonomy
   call), then `-003`, `-001`, `-002`, and the Cloudflare Workers token.

## Open questions

- The census's corrected top is `weighted_stepFun_L2_convergence` (54), then
  four private `FockSpace` axioms at 33 and one at 32. Nobody has looked at the
  `fermionDualMapExt` cluster; five axioms tied that high in one file is either a
  single decomposition or a single defect wearing five names.
- `#axiom_carriers` takes an `ident`, so it cannot address `private` axioms —
  which is most of the interesting ones, including both bisect axioms. The
  family already solved this once (`assert_not_axiom_matching`, the string
  form). The carrier sweep needs the same, and did not get it this session.

## Sorry status changes

- No sorry opened or closed. Four new sorry-free, pure-kernel theorems.
- `bisectLimit_is_eigenvalue_axiom`, `bisectNth_converges_to_ith_axiom`: stated
  reason REFUTED, truth status still open — recorded as leads in-file.
- Permanent admissions: 26, untouched.

## Session audit

- Full build green (8680 jobs) before each commit; three full builds this
  iteration, one per landed change-set.
- Every claim inherited from an agent was re-derived before use; the one that
  survived did so in a different and stronger form, and I said which parts did
  not survive.
- The pallet correction was verified not to move either pinned carrier set (54
  and 6 before and after) rather than assumed harmless.
- `pexp-802-01` logged and measured in-session; result *flat*, hypothesis too
  strong, recorded as such.

## Files modified

`PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean` (+~150: the
countermodel section, four theorems, six guards, two corrected axiom
docstrings, two imports),
`PhysProof/Util/AxiomCarriers.lean` (filter repair + the s802 correction note +
the stale-`56` fix),
`PhysProof/Util/AxiomCooccurrence.lean` (heaviest-list filter + the
why-not-the-pairs note),
`.process-experiments.jsonl` (1 logged + 1 measured),
`heartbeats.md` (530), journal + SVG at close-out.

## Activity log highlights

- `proved | no_eigenvalue_labelling_matches_countEigsBelow` — pure kernel, no
  `native_decide`.
- `discovery | axiom_carrier_census` — the first run measured the census.
- `pattern | whole_environment_sweep_pallet_problem` — falsifier run the same
  session, came back partial.
- Heartbeat 530 at mid-iteration.
