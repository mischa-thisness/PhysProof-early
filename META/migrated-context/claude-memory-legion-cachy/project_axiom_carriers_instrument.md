---
name: axiom_carriers_instrument
description: "s801 — #axiom_carriers / assert_axiom_carriers_confined / #axiom_carrier_census in PhysProof/Util/AxiomCarriers.lean; and the three false axioms its first runs found. Carrier COUNT is the triage signal."
metadata: 
  node_type: memory
  type: project
  originSessionId: 27aa1026-376d-4452-a406-193488cb2d80
  modified: 2026-08-12T01:50:57.172Z
---

**The instrument** (`PhysProof/Util/AxiomCarriers.lean`, s801, compiled first
try, modelled line-for-line on `AxiomCooccurrence.lean`):

- `#axiom_carriers A` — whole-environment `collectAxioms` sweep (~774k decls,
  seconds), reporting scanned / reportable project carriers / compiler-generated
  carriers counted apart. Run standalone via
  `lake env lean <file importing PhysProof + this module>`.
- `assert_axiom_carriers_confined A to d₁ … dₙ` — **two-sided** gate: a NEW
  carrier fails the build, and a LISTED name that stops carrying also fails.
  Lives in `PhysProof.lean` (only the root sees the whole environment).
- `#axiom_carrier_census` — every project axiom ranked by carrier count = the
  charter's retirement-priority order. **Written but never yet run over the
  whole ledger.**

**THE PRIVATE BLIND SPOT (s803) — the second time this instrument's filter was
the bug, and worse than the pallet problem.** `isGeneratedName` called
`n.isInternalDetail` on the RAW name, and `Name.isInternalDetail` answers `true`
for every `_private.…` name — which is what Lean mangles EVERY `private`
declaration into. So all **1078** private declarations in `PhysProof/` were
bucketed as compiler-generated: invisible to `#axiom_carriers`,
`#axiom_carriers_matching`, the census ranking, and — the serious one — to both
`assert_axiom_carriers_confined` gates, which therefore could not pin a private
carrier at all. A private declaration could start carrying a refuted axiom and
the two-sided gate would stay green. Same shape as the s801 finding that
motivated the gate: a containment mechanism that was a sentence.

Fix: `let u := privateToUserName n` before the internal-detail and component
tests (identity on genuinely internal names, so `_proof_1`/`.eq_1`/`.match_1`
are unaffected). Keep `env.getProjectionFnInfo?` on the raw `n`.

**Corrected numbers (re-measured s803, post-fix).** The error is CONCENTRATED
where carriers happen to be private, not uniform — so most recorded counts were
right and a few were badly wrong:

| axiom | recorded | corrected |
|---|---|---|
| `weighted_stepFun_L2_convergence` | 54 | **82** |
| `fermionDualMapExt` family | 33 | **74** |
| `spectralPVM_exists_axiom` | 1 | **6** |
| `constructive_yang_mills_existence_axiom` | 6 | 6 ✓ |
| `cubitt_perez_wolf_encoding_halting` | 3 | 3 ✓ |

Top-of-census ORDERING survived (82 > 74), so the retirement-priority
conclusion is unchanged; the magnitudes were not. A 6× understatement is
exactly the size that flips the triage rule below (repair-vs-propose).

Filter excludes `n.isInternalDetail`, `native_decide`, `congr_simp`, the
`generatedLeafNames` list (`rec`/`recOn`/`casesOn`/`mk`/`noConfusion`/`injEq`/
`sizeOf_spec`/…) and field projections (`env.getProjectionFnInfo?`) — but
REPORTS the excluded count, per [[guards_green_because_blind]].

**THE PALLET PROBLEM (s802) — the last two exclusions were missing at first, and
the census's FIRST RUN was wrong at #1 and #2.** An axiom used as a `structure`
field default collects a dozen-odd Lean-minted eliminator/projection names;
an axiom used only inside proofs collects none. So unfiltered counts are *not
comparable across axioms*, which is the one thing a census is for. Unfiltered,
`LCQFT.CausallyConvexM.placeholder` and `PreservesOrientationM.placeholder` read
59 each, above `weighted_stepFun_L2_convergence` at 54; filtered they are 30.
Pinned sets did NOT move (54 and 6 either way) — those axioms are not in a
structure's type — so the s801 headline survived.

**How it surfaced, and the lesson:** not by auditing the tool, but by pointing
it at *my own previous session's repair* and getting a number (24) that
contradicted my own account of that edit (real answer: 8). Aimed anywhere else
that day the defect would have shipped. Generalized as `pexp-802-01`: audited
three whole-environment sweeps, 2 of 3 inflated — `#axiom_pair_census`'s
*heaviest-carriers* list also carried a `.match_1_1` auxiliary (fixed), but its
headline pair count is provably clean (an auxiliary contributes no pair its
parent does not), so 244/248 stay comparable and were deliberately left alone;
`assert_axiom_cooccurrence_confined` is unfiltered but FAIL-CLOSED, so inflation
would break the build rather than mislead. **Fix the number that is wrong; leave
the one that is right.** Cf. [[new_detector_first_run]].

**Carrier count is the triage signal, and it worked immediately:** 54 → file a
proposal; 6 → contain and propose; 4 → repair in place this session.

**Three false axioms found in s801, all kernel-checked by me (not taken from
the agents on trust):**

| axiom | carriers | state |
|---|---|---|
| `weighted_stepFun_L2_convergence` | 54 | FALSE, contained, `prop-2026-08-08-005` |
| `constructive_yang_mills_existence_axiom` | 6 | FALSE, contained, `prop-2026-08-08-006` |
| `margolus_levitin_action_lower_bound_axiom` | 4 | **REPAIRED in place** |

Plus the known s788 ODE pair. So the environment has had ≥2 independent live
inconsistencies, and the count went 1 → 4 in one session.

**The repair idiom that worked (ML).** `OrthogonalizingEvolution` carried two
positive reals and nothing else; the premise lived in its docstring. Fix: an
uninterpreted `axiom ArisesFromOrthogonalizingEvolution : ℝ → ℝ → Prop` plus an
`arises` field. Conservative (any model reads it as `True` or `False`), so it
cannot re-introduce what it replaced, and it converts a *refutable* axiom into a
merely *unproved* one — bug → debt. Nothing in the tree constructed the
structure, so it broke nothing. Check `grep` for constructions first; if there
are none, this is a one-line repair.

**The shape to grep for** (logged as `pexp-801-01`, recheck ~s804): a docstring
that has to say *only* / *provided* / *for admissible* / *for physically
meaningful* next to a declaration with no corresponding hypothesis. **Anything a
docstring has to restrict, the type does not restrict.** Two of the three were
exactly this; the Clay one had *written down its own counterexample* since s250
under the word "vacuously". Cf. [[stated_reasons_are_the_target]],
[[docstring_is_a_proposition]], [[refutation_needs_a_tripwire]].

**Precision that matters when writing this up.** Because a false axiom entails
`False`, *every* proposition in the environment is derivable — the damage is
global. The carrier set is the **migration surface** (what stops elaborating
when the axiom goes), not a contamination boundary. "These carriers are unsound
and the rest is fine" is the comfortable misreading.

**The bisect leads, resolved s802 — narrower than claimed, and stronger.**
Rather than chase the two axioms (which needs `computableEigenvalues` at its
limit), attack the mechanism both rest on. At
`A = !![-1,0,-2; 0,-2,0; -2,0,1]` the leading minors at `t = -1` are `(1,0,0,4)`
and `signChanges` steps over the double zero, reporting **1**; at
`t = -1001/1000` it reports **2**. A *smaller* threshold with a *larger* count,
so `countEigsBelow` is not a count of eigenvalues `≤ t` for ANY labelling —
monotonicity alone, no spectral theory
(`no_eigenvalue_labelling_matches_countEigsBelow`, pure kernel, no
`native_decide`). This kills both axioms' STATED REASON ("follows from
`countEigsBelow_eq_spectrum_count`", whose 2026-08-06 repair added `hminors`
that neither corollary carries). It does NOT show the axioms false — said so in
both docstrings rather than letting the correction imply more than it proves.

Still open in `META/citation-audit-s801-{A,B}.md`: seven GRADE-MISMATCH
verdicts, unverified. Kernel-verify before acting.
