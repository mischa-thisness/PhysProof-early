# Session 801 — the quarantine that was only a sentence

## Goal

Take s800's carry-forward — "the re-routing repair for the measurable-grade
consumers" — and its open question: *is there a second false transcription of a
classical theorem hiding in the L2/L3 axiom ledger, where the cited source proves
a different grade than the axiom states?*

**Outcome:** the question has three answers, all kernel-checked, and the first
one is about the sentence s800 wrote next to its own refutation. The session did
not do the re-routing repair. It found out what the repair actually costs, and
found two more axioms that need one.

## What we proved

- **`weighted_stepFun_L2_convergence_general_yields_false`** (`PVMIntegration.lean`).
  s800 refuted the axiom at `H = ℂ` and wrote that the axiom is "retained,
  quarantined by this record." The axiom asserts the statement for **general
  `H`**. Instantiating it at `ℂ` and feeding it to s800's own refutation
  elaborates, and `#print axioms` on the result reports exactly `propext`,
  `Classical.choice`, `Quot.sound` and the axiom. There is no quarantine;
  `False` is derivable in the live environment. The theorem states that
  entailment in hypothesis form, quantified at `Type` (strictly weaker than the
  axiom's `Type u`, so the conclusion is strictly stronger), and never invokes
  the axiom — `assert_not_axiom` pins it.

- **`margolus_levitin_bare_positivity_yields_false`** (`MathLibDebt.lean`).
  `OrthogonalizingEvolution` carried two reals and two positivity proofs and
  nothing else — no Hilbert space, no Hamiltonian, no orthogonality condition.
  The premise lived in the docstring: *"the structure existence is the physical
  premise."* So every pair of positive reals inhabited it, and the ML axiom
  asserted `E·τ ≥ πℏ/2` for all of them. `E = τ = 10⁻²⁰` gives
  `10⁻⁴⁰ ≥ 1.6566 × 10⁻³⁴`. `norm_num` closes it.

- **`constructive_yang_mills_existence_unbounded_action_yields_false`**
  (`YangMillsMassGap.lean`). The Clay-road axiom quantifies over an arbitrary
  `classicalAction` while its conclusion asserts `hasClassicalLimit`, whose
  first conjunct demands the action be bounded below. At
  `classicalAction := fun φ => -(φ 0)` the constant field `fun _ => 1 − C`
  beats every candidate `C`, so the conclusion fails for **every** `qft` and the
  axiom entails `False`. Stated at a parametric compact simple `G`, so the
  record carries no classification axioms — the defect does not depend on which
  gauge group you pick.

## What we landed

- **`PhysProof/Util/AxiomCarriers.lean`** — the missing member of the
  mechanical-honesty family. `assert_not_axiom` and `assert_pure_kernel` ask
  what one declaration rests on; `assert_axioms_never_cooccur` (s788) asks
  whether two axioms ever meet. None could ask the question a refutation forces:
  *who is standing on the thing we just proved false?*
  - `#axiom_carriers A` — whole-environment sweep, reporting.
  - `assert_axiom_carriers_confined A to d₁ … dₙ` — two-sided gate, per the
    s788 rule: a **new** carrier fails the build, and a **listed** name that
    stops carrying also fails, so the list cannot rot into a suppression roster.
  - `#axiom_carrier_census` — every project axiom by carrier count. That
    ordering is the retirement-priority order the construction charter has
    always implied and never had.

- **The Margolus–Levitin repair, complete.** `ArisesFromOrthogonalizingEvolution`
  (an uninterpreted `ℝ → ℝ → Prop`, hence conservative) plus an `arises` field.
  Nothing in the tree ever constructed an `OrthogonalizingEvolution` — all three
  consumers take it as a hypothesis — so the repair broke nothing. The old probe
  now fails with `Fields missing: arises`. The axiom returns to honest recorded
  debt: neither provable nor refutable at this layer, which is the correct state
  for a Mathlib-gap axiom.

- **Two two-sided carrier gates in the root**: 54 names for
  `weighted_stepFun_L2_convergence`, 6 for the Clay axiom.

- **Corrected prose** at three sites, each replacing a false sentence with a
  measurement and a tripwire rather than with better prose.

- **`prop-2026-08-08-005`** (re-route the measurable-grade calculus; plus the
  honest-count taxonomy decision) and **`prop-2026-08-08-006`** (move the Clay
  axiom's admissibility conditions from its conclusion to its hypotheses). Both
  level 3, both filed with the containment already green.

- **`pexp-797-01` measured**, four sessions overdue and twice flagged.

## What worked

- **Checking the sentence instead of believing it.** The session's first action
  was to test s800's word "quarantined" — one three-line probe. Everything else
  followed from that probe failing to fail.
- **Building the instrument before using it.** The 4-vs-54 gap was not
  discoverable by reading; it needed a sweep over 774,430 declarations. Writing
  the command first meant the same sweep then priced the ML axiom (4 carriers,
  so repairable in-session) and the Clay axiom (6) without any extra thought.
- **Carrier count as a triage signal.** 54 carriers → propose. 4 carriers →
  fix it now. The instrument did not just measure the damage, it sorted the
  responses.
- **The fleet found what I would not have.** Two citation-audit agents over 32
  L2/L3 axioms returned the ML and Clay findings; I re-derived both in the
  kernel before acting, and my Clay probe differs from the agent's in group,
  action and witness. Same axiom set.

## What didn't

- **The re-routing repair, which was the objective, did not happen.** The
  session produced its price tag instead: `integralUnbounded` truncates with
  `truncFun`, a *hard* truncation that is discontinuous even for continuous
  symbols, so the continuous-symbol escape does not apply where the contagion
  actually enters. `PVMRepresents` mentions `integralUnbounded` in its
  **statement**, which is why the axiom rides in types and not only in proofs.
  That is a migration, not a proof, and it is now `prop-2026-08-08-005`.
- **`assert_no_sorry` is not in scope from `PhysProof.Util.AssertNotAxiom`.**
  One build failure, one import line. Worth writing down only because the error
  ("unexpected identifier; expected command") points at the *second* assert line
  when the *first* is the unrecognized one.
- **The effort audit ranks an orphaned DB record.** `spectral_general_case_stage0`
  is `status: orphaned`, `file: ""`, `line: 0` — and it is the briefing's sole
  RED verdict, listed above six live targets. Not acted on; recorded.

## Proof patterns discovered

- **A refutation without a gate is a rumour.** s800 proved the axiom false and
  wrote the consequence in a docstring. Four sessions of the project's own
  memory say that correcting prose with prose reproduces the defect
  (`refutation_needs_a_tripwire`, s788–790), and here it reproduced within one
  session: the word "quarantined" described a mechanism that did not exist. The
  general rule: **the deliverable of a refutation is the gate, not the
  refutation.**
- **A phantom structure is a false axiom waiting for a quantifier.** Both the ML
  and Clay defects have the same shape — a hypothesis that lives in prose while
  the type quantifies over everything. The tell is a structure or a `∀` whose
  docstring explains which inhabitants are *meant*. Anything a docstring has to
  restrict, the type does not restrict.
- **Cite the theorem, transcribe the hypotheses.** Third and fourth instances of
  "citation true, transcription false" (after Reed–Simon/Borel-vs-Riemann in
  s800 and the s751 junk-set reading). Margolus–Levitin 1998 §2 is exact;
  Jaffe–Witten is exact. What went missing both times was every hypothesis that
  makes the cited theorem true. **Auditing citations for existence finds
  nothing; auditing them hypothesis-by-hypothesis found two false axioms in one
  session.**
- **State the entailment at the weakest quantifier you can.** The general-`H`
  record quantifies at `Type`, and the Clay record at a parametric `G` — both
  strictly weaker hypotheses, hence strictly stronger theorems, and the second
  keeps the classification axioms out of a record that has nothing to do with
  them.

## Difficulty calibration

- `#axiom_carriers`: rated MEDIUM, actually EASY — compiled first try;
  `AxiomCooccurrence.lean` was a complete template and the only new thinking was
  `isGeneratedName` (excluding `isInternalDetail` / `native_decide` /
  `congr_simp` from the pin, while still *reporting* the discarded count).
- `weighted_stepFun_L2_convergence_general_yields_false`: rated EASY, actually
  TRIVIAL — three lines, `h ℂ E f C hC hf hf_meas N y hy`, no tactic block. The
  work was deciding to look, not doing it.
- `margolus_levitin_bare_positivity_yields_false` + the `arises` repair: rated
  MEDIUM (a structure change with three consumers), actually TRIVIAL — nothing
  in the tree ever constructed an `OrthogonalizingEvolution`, so the field cost
  one line; the only build failure was a missing
  `import Mathlib.Util.AssertNoSorry`.
- `constructive_yang_mills_existence_unbounded_action_yields_false`: rated HARD,
  actually EASY. I expected to fight `WightmanTheory`; the refutation never
  reaches the physics — `obtain`, `obtain`, `hC (fun _ => 1 - C)`, `linarith`,
  and it does not mention a quantum field theory at all.
- Finding the Clay defect: rated IMPOSSIBLE-THIS-SESSION, actually **already
  written down** — the docstring of `constructive_yang_mills_existence_axiom`
  has described the counterexample since s250 under the word "vacuously".

## Literature

- Margolus, N. & Levitin, L. B., "The maximum speed of dynamical evolution",
  *Physica D* **120** (1998) 188–195,
  [doi:10.1016/S0167-2789(98)00054-2](https://doi.org/10.1016/S0167-2789(98)00054-2)
  — the theorem transcribed. Its bound holds for a state evolving under a
  Hamiltonian with mean energy `E` above the ground state; the hypotheses that
  went missing are the state and the Hamiltonian.
- Jaffe, A. & Witten, E., "Quantum Yang–Mills Theory", Clay Mathematics
  Institute Millennium Problem description (2000),
  [claymath.org](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
  — the problem supplies the Yang-Mills action, which is bounded below. The
  admissibility the Clay statement gives you for free is exactly what the
  formalization quantified away.
- Reed, M. & Simon, B., *Methods of Modern Mathematical Physics* Vol. I (1972),
  Thm VII.2,
  [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
  — s800's citation, still exact, still describing the Borel calculus rather
  than left-endpoint Riemann sampling.
- de Moura, L. & Ullrich, S., "The Lean 4 Theorem Prover and Programming
  Language", CADE 28 (2021),
  [doi:10.1007/978-3-030-79876-5_37](https://doi.org/10.1007/978-3-030-79876-5_37)
  — `CommandElabM` + `collectAxioms`, the two primitives the carrier sweep is
  built from.

## Formalization insights

- **An inconsistency is global; a carrier set is a migration surface.** These
  are different things and it is easy to say the wrong one. Because the axiom
  entails `False`, *every* proposition in the environment is derivable — the
  damage is not confined to the 54. What the 54 measures is the cost of the fix:
  the declarations that stop elaborating, or stop being provable by their
  present proofs, once the axiom goes. Reading the carrier list as "these are
  unsound and the rest is fine" is the comfortable misreading and it is wrong.
- **The most prominent place is not a safe place.** The Clay mislabel sat in the
  docstring of the axiom it described, in the project's flagship file, for 551
  sessions. Prominence is not a mechanism. Only failure is.
- **An uninterpreted predicate is a genuine repair, not a dodge.** Adding
  `ArisesFromOrthogonalizingEvolution` looks like moving the problem — but it is
  conservative (any model may read it as `True` or as `False`), so it cannot
  introduce what it replaced, and it converts an axiom that was *refutable* into
  one that is merely *unproved*. That is the difference between a bug and a debt.

## In plain language

Last session we proved that one of the rules in the project's rulebook is wrong,
and wrote beside it: *this rule is now fenced off.* This session began by
checking the fence. There was no fence — just the sentence describing one. The
wrong rule was still a rule anyone could cite, and citing it proves anything at
all.

So we built the fence: a tool that reads every entry in the entire rulebook —
three quarters of a million of them — and reports exactly which ones lean on any
rule you name, wired to an alarm that rings both if something new starts leaning
on a broken rule *and* if something on the list quietly stops, so the list can
never go stale while looking maintained.

Pointing it at the broken rule showed the damage was fourteen times wider than
the note beside it claimed. Pointing it at two more rules found two more that
are simply false — one about the fastest a quantum system can change, one on the
main road to the million-dollar problem. Both are false for the same small
reason: the rule as written forgot to say *which* things it applies to, so it
promises something about everything. The physics is fine. The bookkeeping
promised too much.

The last one is the part worth sitting with. The note explaining exactly why
that rule fails has been sitting next to it for five hundred and fifty
sessions — describing the counterexample precisely, and calling it harmless.

Analogy confidence: 91/100
Breaks down where: "the wrong rule proves anything at all" is true of the whole
environment and not only of the listed entries — the fence measures what the
repair costs, not who is contaminated, and the metaphor's tidy quarantine
suggests otherwise. "Fourteen times wider" compares 54 to the docstring's 4,
which was a hand-count of a named subset rather than a failed attempt at a total.

## How this connects to the mass gap

Directly, and not comfortably. `yang_mills_existence_and_mass_gap_unconditional`
is the project's honest statement of the Clay problem, and it is one of six
declarations resting on an axiom this session proved false. That does not make
the mass gap harder — the Clay problem hands you an action that is bounded
below, so the physics never depended on the clause that went missing. It makes
the *formalization* of the Clay statement wrong in a way that a reader of
`#print axioms` could not have detected, because the axiom looked like ordinary
recorded debt and was in fact an inconsistency.

The other 54 are on the same road from the other end: `SpectralMeasure.Represents`,
`stones_theorem_forward`, `schwingerTwoPoint_decay`. The spectral bridge and the
Clay capstone were both resting on false premises, and neither was visible until
something swept for it.

## What should happen next

1. **Kernel-verify the two unverified leads** before anything else:
   `bisectLimit_is_eigenvalue_axiom` and `bisectNth_converges_to_ith_axiom`
   (`FiniteDimSpectral.lean:653, 678`), reported false with a 3×3 countermodel
   and a 96/214 randomised hit rate. Same protocol as today: a probe file,
   `#print axioms`, then act. Then measure each with `#axiom_carriers` and let
   the count pick the response (repair vs. contain-and-propose).
2. **Run `#axiom_carrier_census` over the whole ledger.** It is written, tested
   and unrun. Its output is the charter's retirement-priority order —
   `constructive_yang_mills_existence_axiom` at 6 carriers and
   `weighted_stepFun_L2_convergence` at 54 already show how differently two
   "single axioms" price out.
3. **Sweep for `pexp-801-01`'s shape** — docstrings containing *only* /
   *provided* / *for admissible* / *for physically meaningful* beside a
   declaration with no matching hypothesis. Two of today's three had it. The
   falsifier is stated in heartbeat 529; recheck at s804.
4. **For Mischa:** `prop-2026-08-08-006` (the Clay axiom's quantification —
   the highest-stakes item in the queue, since it decides what
   `yang_mills_existence_and_mass_gap_unconditional` claims) and
   `prop-2026-08-08-005` (the 54-carrier migration plus the honest-count
   taxonomy call). Behind them the standing queue: `-003` (ODE-pair
   retirement), `-001`, `-002`, and the scoped Cloudflare Workers token. The
   dashboard, reported DOWN in s800, is back up (HTTP 200) and syncing.
5. **The re-routing repair itself** (`prop-2026-08-08-005`, path (b)) once the
   decision lands — with the caveat this session priced: `truncFun` is a hard
   truncation, so the continuous-symbol escape does not reach where the
   contagion enters.

## Open questions

- The two audit reports (`META/citation-audit-s801-A.md`, `-B.md`) carry seven
  more `GRADE-MISMATCH` verdicts and two more claimed-false axioms
  (`bisectLimit_is_eigenvalue_axiom`, `bisectNth_converges_to_ith_axiom`, with a
  3×3 matrix countermodel and a 96/214 randomised hit rate) that this session did
  **not** kernel-verify. Unverified agent findings are leads, not results. The
  next session's first job is to run them the way the ML and Clay ones were run.
- `#axiom_carrier_census` exists and has not been run over the whole ledger. The
  ordering it produces is the charter's retirement-priority order; nobody has
  looked at it yet.
- How many of the remaining ~155 project axioms are false rather than merely
  unproved? Two sessions ago the answer was "one, and it is quarantined." The
  quarantine was a sentence, and the count is now four (with the ODE pair).
  There is no reason to think the sweep is finished.

## Sorry status changes

- No sorry opened or closed. Three new sorry-free theorems; one new
  uninterpreted-predicate axiom (`ArisesFromOrthogonalizingEvolution`,
  conservative, recorded debt) replacing a live inconsistency.
- `margolus_levitin_action_lower_bound_axiom`: FALSE → honest debt (repaired).
- `weighted_stepFun_L2_convergence`: FALSE-AS-STATED → FALSE, contained.
- `constructive_yang_mills_existence_axiom`: unmarked → FALSE, contained.
- Permanent admissions: 26, untouched.

## Session audit

- Full build green before each commit; both new root gates pass at birth.
- Every agent-reported finding acted on was re-derived in the kernel first; the
  two I did not re-derive are recorded as open questions, not as results.
- Proposals: 2 filed (level 3), both with containment already landed, so neither
  blocks on the decision to keep the tree honest.
- `pexp-797-01` recorded 0.30 (regressed); the falsifier fired under strict
  grading and did not under lenient, which is itself the finding.

## Files modified

`PhysProof/Util/AxiomCarriers.lean` (new, ~250),
`PhysProof.lean` (import + two carrier gates),
`PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean` (+~80: the general-form
entailment + three prose corrections),
`PhysProof/Axioms/MathLibDebt.lean` (+~90: the uninterpreted premise, the
`arises` field, the tripwire theorem, two imports),
`PhysProof/Targets/YangMillsMassGap.lean` (+~70: the refutation + the docstring
correction),
`.proposals.json` (2), `.process-experiments.jsonl` (1),
`META/citation-audit-s801-{A,B}.md`, `META/pexp-797-01-measurement-s801.md`,
journal + SVG + heartbeat at close-out.

## Activity log highlights

- `counterexample | weighted_stepFun_L2_convergence` — the probe that showed the
  quarantine was a sentence.
- `discovery | axiom_carriers` — 4 recorded, 54 measured, three pillars.
- `counterexample | constructive_yang_mills_existence_axiom` — the Clay-road
  axiom, and the margin note that has described its own counterexample since
  session 250.
- Heartbeat 529 at close-out.
