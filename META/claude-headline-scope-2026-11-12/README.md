# Headline scope ledger: evidence (2026-11-12)

Menu item 2 of the answer to "how do we use Axiom's Stacks to fortify our mathematics", and
option A2 of the Stacks review (`META/claude-project/stacks-axiommath-review-2026-11-07.md`):
a graded relation between each headline theorem and the source result it is named for.
Mischa's word for the round was "do what you think is best and commit push deploy live"
(2026-11-12T04:10Z, Stacks thread). This folder holds the evidence for
`PhysProof/Validation/HeadlineScopeLedger.lean`.

## What landed

| file | what it is |
|---|---|
| `PhysProof/Util/HeadlineScope.lean` | The `headline_scope` command. It pins a declaration's exact set of non-standard axioms against the kernel's closure, records a grade from a closed vocabulary of eight, and refuses `whole` on anything that rests on a project axiom or sorry. Also `#headline_scopes` and `assert_headline_scope_count`. |
| `PhysProof/Validation/HeadlineScopeLedger.lean` | 26 lines, one for each name under `headline_theorems` in `docs/pillar-criteria.json`; three negative controls under `#guard_msgs`; a count pin. No declarations, no axioms, no sorry. |
| `scripts/headline-scope-check.py` | Report-form checker for what Lean cannot read: coverage of the criteria list, and the proof-kind half of the `whole` gate. `--self-test` included. |

At integration (2026-11-12) the ledger moved from `PhysProof/Axioms/` to `PhysProof/Validation/`. It imports the headline modules, so under `Axioms` (layer 0) it would have added upward edges to `make architecture-layers`; `Validation` is that gate's exempt crosscut. Only the path changed.

Nothing here changes a statement, a proof, a count or a store. The grades are new published
labels on existing theorems.

## Result

Read from `check-report.json` (the checker's output on the ledger as committed):

- 26 ledger lines for 26 headline theorems; 3 negative controls.
- 16 lines have an empty axiom list. 10 rest on project axioms, 10 distinct axioms in all.
- Grades: `clauses` 5, `conditional_on` 1, `toy_model` 20. No line is graded `whole`,
  `more_general`, `special_case`, `statement_only` or `refutes`.
- Of the 16 kernel-pure lines, 11 are `toy_model` and 5 are `clauses`.

| pillar | headline | grade | detail | project axioms | `.sorry-db` kind | first pass |
|---|---|---|---|---|---|---|
| yang-mills | `yang_mills_existence_and_mass_gap` | `toy_model` | hyps qft,hnt,hgap,hcl restated; arbitrary action, no YM tie | 1 | specified | conditional_on |
| yang-mills | `yang_mills_existence_and_mass_gap_unconditional` | `toy_model` | = constructive_yang_mills_existence_axiom; arbitrary action | 2 | axiom_discharged | conditional_on |
| yang-mills | `yang_mills_3d_mass_gap_unconditional` | `toy_model` | 4D WightmanTheory from trivialOSTheory via axiom; not 3D YM | 2 | axiom_discharged | same |
| yang-mills | `yang_mills_continuum_limit_unconditional` | `toy_model` | equivalent to exists D, 0 < D; no YM object; _G unused | 0 | inhabitation_only | same |
| yang-mills | `OS_reconstruction_unconditional` | `toy_model` | free scalar field witness; _os unused, no Schwinger link | 1 | genuine | same |
| yang-mills | `stones_theorem_unconditional` | `clauses` | generator bijection; U(t)=e^{itA} formula not stated | 0 | genuine | whole |
| yang-mills | `transferMatrix_positive_unconditional` | `toy_model` | bare-function A with T=A∘A; no L2, adjoint or positivity | 1 | genuine | same |
| yang-mills | `cpt_theorem_unconditional` | `conditional_on` | wightman_reconstruction_antiunitary_axiom; no field law | 2 | axiom_discharged | same |
| gup | `anomaly_cancels_su5` | `toy_model` | sum of recorded integers -1 and 5-4; no representation | 0 | no row | same |
| gup | `gravitational_anomaly_cancels` | `toy_model` | bare rational numerals; no hypercharge def, no anomaly | 0 | no row | same |
| gup | `grand_unified_proof_su5_unconditional` | `toy_model` | mass gap stand-in via YM axiom; clause 4 = hypothesis f | 2 | genuine | same |
| gup | `grand_unified_proof_spin10_unconditional` | `toy_model` | mass gap stand-in via YM axiom; BH square of bare homs | 5 | genuine | same |
| gup | `mass_gap_universality_unconditional` | `toy_model` | any gapped Wightman QFT, G-independent index; YM axiom | 2 | genuine | same |
| gup | `grand_unified_bootstrap_unconditional` | `toy_model` | conj 4 floor witness; conj 1 YM-axiom stand-in; toy gap | 2 | genuine | same |
| bootstrap | `it_from_bit` | `toy_model` | List Nat stand-in spectrum; gap = 0 in, 1 out, some e >= 2 | 0 | genuine | same |
| bootstrap | `kernel_simulable_by_bf` | `toy_model` | free decision bit; List-of-tags kernel; constant BF witness | 0 | genuine | same |
| bootstrap | `gapDetectorUnary_correct` | `toy_model` | BF program meets Bool spec hasGap on List Nat; no operator | 0 | genuine | same |
| riemann | `berryKeatingConjecture` | `toy_model` | restates hypothesis bk; forward-inclusion-only structure | 0 | specified | same |
| riemann | `berryKeatingConjecture_unconditional` | `toy_model` | diagonal model; zeros in eigenvalues, no converse, no H=xp | 0 | genuine | same |
| awareness | `physproof_isAware` | `toy_model` | stub physproofSystem: Unit state, const [] maps, 0-vs-0 row | 0 | no row | same |
| awareness | `physproof_isAware_unconditional` | `toy_model` | stub physproofSystem; same Prop as physproof_isAware | 0 | genuine | same |
| quantum-cyclic-universe | `psi_periodic` | `clauses` | 2pi/omega is a period; least (fundamental) period unstated | 0 | no row | same |
| quantum-cyclic-universe | `no_period_of_irrational` | `clauses` | no exact vector return; recurrence, genericity unstated | 0 | no row | same |
| quantum-cyclic-universe | `SQB_periodic` | `clauses` | S_QB(t+T*)=S_QB(t) only; no excursion or minimum asserted | 0 | no row | same |
| quantum-cyclic-universe | `quantum_cyclic_universe_periodic_and_BB_safe` | `clauses` | psi, S_QB T*-periodic; 0<T*; BB-safety not stated | 0 | no row | same |
| quantum-cyclic-universe | `bb_window_nonempty` | `toy_model` | bare numerals 10^10 < e^(10^66); no period, rate or units | 0 | no row | same |

"First pass" shows the first reviewer's grade where the second reviewer lowered it.

Most of this is not news to the repository. The degenerate-statement register, the
`specified` and `inhabitation_only` proof kinds, the `statement-bug` tag, the stub witness
level of the AWARENESS capstone, the s919 axiom sweep and README line 81 already say the
same things one theorem at a time. The reviewers cite those records line by line in
`review-pass1.json`. What is new is one build-checked file that says it for all 26.

## How the grades were made

- **Two passes, 14 agents.** Seven groups (awareness, bootstrap, two Yang-Mills groups, GUP,
  Riemann, cyclic universe). In each, a reader graded the group's headlines, then an
  independent skeptic re-read the Lean and tried to refute each grade in either direction.
  The prompts are in `prompts/grade-and-verify-workflow.js.txt`.
- **Tie rule.** Where two grades were defensible, the one that claims less was kept.
- **Agreement.** Same grade on 23 of 26 lines; same grade and detail on 19. The second pass
  lowered three grades (both Yang-Mills targets from `conditional_on` to `toy_model`, Stone's
  theorem from `whole` to `clauses`) and raised none. It reworded the detail on four more.
- **No human review.** I read every verdict and its reasons before writing the ledger, and
  changed no grade and no detail. The source strings are mine, condensed from the first
  pass's `source_result` fields (`sources.json`).
- **Names.** Both passes derived each fully qualified name from the namespace commands; all
  26 match the names the kernel resolved in the footprint probe.

## What was verified, and how

No `.lake` exists in this worktree, and main's own build was mid-rebuild while this was
written. Both modules were therefore compiled with `lean` directly against the integrator
worktree's finished build of the base commit `fb89bb28c` (its root olean is newer than every
Lean source there, and no build was running in it), through a symlink mirror of that build
with the new `HeadlineScope.olean` added, passing the lakefile's options by hand.
**The wrapper build (`scripts/lake-build.sh`) has not been run on these files; that is the
integrator's step.**

| check | result |
|---|---|
| `lean` on `PhysProof/Util/HeadlineScope.lean` (imports Lean core only) | exit 0, no output |
| `lean` on `PhysProof/Validation/HeadlineScopeLedger.lean` against the `fb89bb28c` build | exit 0; 0 errors; 11 long-line warnings, all on header metadata lines; no other warning |
| Footprint probe of all 26 headlines (`controls/footprint-probe.lean.txt`, output `footprint-probe.txt`) | 16 empty, 10 non-empty; identical to the 2026-11-07 axiom-closure census |
| Command controls (`controls/controls_a.lean.txt`, `controls_b.lean.txt`) | 4 positive lines accepted; 17 negative commands each rejected with the intended message; one more matched its expected message under `#guard_msgs` |
| Ledger mutants, 6 (`controls/ledger-mutation-results.txt`) | 6 of 6 fail to compile: axiom dropped, axiom added, regraded `whole`, control made to pass, line deleted, declaration renamed |
| `scripts/headline-scope-check.py --self-test` | 17 of 17 pass |
| Checker mutants, 7 | 7 of 7 caught. One exposed a real defect (a line with no grade raised a `TypeError`); fixed, with a fixture |
| `scripts/headline-scope-check.py` on the ledger | clean (`check-report.json`) |
| `scripts/check-module-header.py` on copies of both files | both CONFORMING |
| `detect-conditional-form.py`, `detect-axiom-discharge.py`, `detect-exfalso-vacuous.py`, `detect-unused-hypothesis.py`, `detect-vacuous.py`, `--root` on copies | 0 findings each; 0 axioms counted; `git status` unchanged |
| Source scan of both files | no line begins like an axiom declaration; the word `sorry` appears only inside comments |

Reproduce the checker results from a checkout:

```sh
python3 -I -B scripts/headline-scope-check.py --self-test
python3 -I -B scripts/headline-scope-check.py
```

## Two instruments, one theorem

Six headlines have the `.sorry-db` proof kind `genuine` and project axioms in the kernel
closure:

- `OS_reconstruction_unconditional`: 1 axiom(s)
- `transferMatrix_positive_unconditional`: 1 axiom(s)
- `grand_unified_proof_su5_unconditional`: 2 axiom(s)
- `grand_unified_proof_spin10_unconditional`: 5 axiom(s)
- `mass_gap_universality_unconditional`: 2 axiom(s)
- `grand_unified_bootstrap_unconditional`: 2 axiom(s)

This is a known difference, not a new defect. `classify-proof-kind.py` reads proof form and
never calls Lean; `docs/RIGOR-DETECTORS.md` (session 849) counted 98 `genuine` declarations
with a project axiom in the closure at its first run. The ledger puts both readings on one line.

## Side findings, not acted on

Reported by the reviewers. The first five I re-checked against the source myself.

1. **A citation points at the wrong paper.** `Targets/YangMillsMassGap.lean` says the
   three-dimensional mass gap "is known (Magnen-Rivasseau-Seneor 1993)" (lines 164, 743, 791)
   and cites DOI `10.1007/BF02097397` (line 148). Crossref resolves that DOI to "Construction
   of YM_4 with an infrared cutoff", Commun. Math. Phys. 155 (1993) 325-383, a four-dimensional
   construction with an infrared cutoff (my own lookup, 2026-11-12, after two reviewers
   reported it). I know of no proof of a mass gap for three-dimensional Yang-Mills theory.
2. **A stale audit comment.** `Targets/YangMillsMassGap.lean:966` records `sorryAx` among the
   axioms of `yang_mills_existence_and_mass_gap`. The kernel closure has no `sorryAx`.
3. **A doc describes a different statement.** `docs/WITNESS-DEPTH.md:83-84` says
   `physproof_isAware_unconditional` states `∃ system, IsAware ε system`. The Lean statement
   is `IsAware physproofSystem 0.03`, the same proposition as `physproof_isAware`. The two
   Pillar 5 headlines are one proposition proved twice.
4. **Stronger siblings exist for both anomaly headlines.** `anomaly_cancels_su5'` and
   `gravitational_anomaly_cancels'` are stated over the recorded coefficients and the
   hypercharge table. The headline list names the unprimed versions; the second is a bare
   numeral identity that references no definition.
5. **"Main definitions" overstates one headline.** `Physics/GUT/AnomalyCancellation.lean:71`
   describes `gravitational_anomaly_cancels` as "Tr(Y) = 0 for SM hypercharges".
6. `grand_unified_proof_su5_unconditional` takes the stabilizer isomorphism `f` as a
   hypothesis and returns it as clause 4. The reviewers report an in-tree theorem of the
   same type (`stabilizer_is_standard_model`) that the capstone does not use. Not re-checked.
7. `.sorry-db` descriptions of the three-dimensional and continuum-limit Yang-Mills headlines
   still read as the named results. Not re-checked.
8. `kernel_simulable_by_bf`: the docstring heading says "at any fuel level bounded below by"
   the step count, while the statement is existential in fuel. Not re-checked.

## Decisions for Mischa

1. **Split `toy_model`?** It now covers a substantive result about a stand-in (`it_from_bit`)
   and a statement true for trivial reasons (`yang_mills_continuum_limit_unconditional`).
   The first pass recorded that the vocabulary had no exact fit on 16 of 26 lines. A ninth
   grade, for example `degenerate`, would separate them. It is a change to a published
   vocabulary and needs a second review pass.
2. **`gapDetectorUnary_correct`: `toy_model` or `whole`?** As "this program computes this
   Boolean function" it is complete and kernel-pure, and both reviewers said so. The tie
   rule kept the lower grade because the module presents it as a spectral-gap detector.
3. **Point the headline list at the stronger siblings** (side finding 4)? That edits
   `docs/pillar-criteria.json`, which is the pillar's public definition.
4. **Gate on the checker?** It is report-form. Wiring it into `make integrity` would make a
   headline added without a ledger line fail the audit.

## For the integrator

- Add both modules to the root `PhysProof.lean`. The ledger must come after every module it
  imports; it is a leaf.
- Run the wrapper build. `headline_scope` compares against the kernel closure in that build,
  so a footprint that moved since `fb89bb28c` will fail there with the actual list printed.
- The two `@dashboard` headers add two nodes (`headline_scope_command`,
  `headline_scope_ledger`) and no sorry row.
- `PhysProof/Util/PhysTagAttribute.lean` is not imported or touched; Gemini's held branch
  has it in scope.

## Files

- `final-grades.json`: the 26 lines with both passes' grades and details, the kernel axiom
  list and the proof kind.
- `review-pass1.json`, `review-pass2.json`: the full reader and skeptic reports, with file
  and line evidence. Local paths are replaced by `<repo>` and `<scratch>`.
- `sources.json`: the source string written on each line.
- `footprint-probe.txt`, `footprint-vs-proofkind.json`: the kernel footprints at `fb89bb28c`
  and their join with `.sorry-db`.
- `check-report.json`: the checker's report on the committed ledger.
- `controls/`: command controls, the footprint probe source, and the mutant results.
- `prompts/`: the grading and verification prompts.
