# Session 722 — 2026-07-13 (autonomous loop iteration 9: the rescoped campaign, complete)

## Goal

Loop iteration 9, continuing the validation pole of the alternation: work
the **RESCOPED** section of the pass-27/28 queue (the items whose original
claims needed named corrections) via a worktree agent under the
counterexample-or-close discipline; inline, close the last s712 tooling
carry-forward — the workflow verify-cache keying investigation.

**Outcome:** the rescoped campaign is **COMPLETE — 26/26** (24 landed,
2 verified already-landed), +1060/−118 across 22 files, independently
full-rebuilt on main (8639 jobs green), every new theorem and the
downstream A4 capstone re-verified at standard axioms. The cache-keying
investigation produced fleet protocol R1–R5
(`META/workflow-verify-cache-keying-2026-07-13.md`). The benchmark corpus
grew to **225 experiments** (+BCS aluminum).

## What we advanced

The validation-derivation campaign's RESCOPED section — the 19-item
queue of flagged cross-checks whose original claims needed named
corrections, plus 7 adjacent items — went from specified to **drained**
in one delegated session. The benchmark corpus is now internally
consistent at 225 experiments: every band that disagreed with its own
copies is harmonized, every promised falsifier exists as a stated
theorem, and the A4 capstone chain (`physproof_isAware` →
`pdg_codata_benchmark` → `Empirical.lean` consumers) re-verified after
its inputs moved. On the process side, the workflow verify-cache
investigation converted s711's 94-verifier loss into fleet protocol
R1–R5, making the 98-item tranche resumable.

## What we proved (highlights of 24 landings)

- **Bands made honest:** `beta_su2` derived-band pair; the Bousso
  dS-entropy quartet with a tightened `[122,123]` bracket;
  universe-entropy 125 → 122.31 at three sites (frozen-snapshot
  docstring — the refuted "downward-revision" claim NOT repeated); the
  graphene ν=10 band harmonized at all six occurrences; α⁻¹(2022) lower
  edge 137 → 137.03 with a **three-file consumer lockstep** including
  `Foundations/Awareness/Empirical.lean` — the A4 capstone's consumers
  moved in step and the capstone re-verified.
- **Locks and falsifiers:** ABCK γ proved outside the Meissner band
  (`pi_gt_3141592` route); Myrheim-Meyer dimension-window exclusions
  (`mmRatio_three = 1/16`, neighbor-integer-dimension exclusions with
  honest {3,5}-only scope); the Holevo **option-C falsifier now exists**
  (stated against the instance bound — the promise the file made and
  never kept); GW150914 mass-deficit-matches-radiated-energy coherence
  lock with 90%-CI naming; the mutant-α transposition delta locked to
  the live CODATA literal; `berry_pi`, `speed_of_gravity`,
  `beta0_sign` ×6, `scheme_gap`, `gut_norm`, Λ corner-bracket (honest
  rename + cross-column provenance), SgrA ring↔shadow calibration
  cited (`kerr_shadow_radius_coefficient`, renamed from
  `kerr_shadow_diameter_coefficient` with the in-file provenance note).
- **Completeness:** seven GW `TestablePrediction` instances (every
  pass:true node now kernel-witnessed); the all-seven Josephson phantom
  sweep; BCS aluminum (+1 experiment, corpus 225).
- **Two recon defects caught by recomputation:** the Planck-length
  item's `h` literal was **10× wrong** in the recon spec (corrected,
  recomputed, then landed); the GUT-norm item's suggested import was a
  direct cycle (landed in `FundamentalConstantsTest` instead).
- **Verified already-landed (honest refusals):** kerr-longchain
  docstring arithmetic and barbero-immirzi mislabel — both s711.

## Process work (RSI thread)

- **Workflow verify-cache keying** (s712 carry-forward, closed): the
  `resumeFromRunId` contract is **longest-unchanged-prefix**, not
  per-call memo — one early divergence (reordered items, a count in a
  prompt, an edit above the tail) re-runs every later call. That is
  precisely how s711 lost 94 wave-1 verifier results. Fleet protocol
  **R1–R5** written: freeze the queue in `args` (stably sorted,
  resume-identical); prompts pure functions of their item; append-only
  script evolution (`if args.wave >= 2` guards); verify the prefix is
  warm in `journal.jsonl` before spending; tranche ~40/window. Memory
  addendum added to the s704 fleet note. The 98-unpriced tranche now
  has both halves of resumability (completion-salvage + cache-keying).

## What worked / what didn't

- **Worked: delegation at scale, 3 for 3.** 26 items, 25 commits,
  per-item verify-before-build (2 subsumptions found), per-item
  arithmetic recomputation (caught the 10× recon error — the
  discipline's third catch in three delegated sessions).
- **Worked: the fixed gate fired correctly, twice.** The bound-widening
  checker (s721 keying fix) flagged the graphene band change in the
  worktree AND at my landing commit — a genuine intentional
  harmonization both times, bypassed with the justification written
  into both commit messages. A gate that fires only on real changes is
  the whole point of the s721 fix; witnessing it discriminate under
  fire closes that loop.
- **Didn't (agent, then did): `tail` masked a `lake build` failure** —
  one red commit, caught and fixed immediately, `set -o pipefail`
  thereafter. Logged as the session's trap; worth folding into the
  delegation prompt template.

## Proof patterns discovered

- **`consumer-lockstep`**: when a Measurement literal moves, grep for
  every consumer FIRST and move them in the same commit (the α-2022
  three-file lockstep, including a capstone dependency) — the
  alternative is a kernel theorem contradicting a neighbor's docstring.
- **`harmonize-to-the-kernel-copy`**: when N copies of a band disagree,
  harmonize prose/YAML to the copy the kernel theorems prove membership
  in — keeps proved statements as anchors at the cost of the loosest
  copy winning (disclose the direction).

## Difficulty calibration

- s721 prediction: "the 19 rescoped land ≥12 in one dedicated session;
  ≥2 will have gone stale." Actual: **24 landed, 2 already-landed** —
  both clauses held, the volume clause with 2× headroom. Session
  predictions 8-for-8.
- `alpha_inverse_2022`: rated hard, actually easy — the grep-first
  consumer-lockstep pattern moved `Foundations/Awareness/Empirical.lean`
  in the same commit and `physproof_isAware`'s A4 leg re-verified
  without a fight; the capstone dependency was the feared part.
- `planck_length_measurement`: rated easy, actually hard — the recon
  spec's `h` literal was 10× small, caught only because the agent
  recomputed the claim from CODATA inputs before proving it; the
  hardest item of the batch despite the "docstring-level" rating.
- `holevo_option_c_falsifier`: rated medium, actually easy — stating
  the falsifier against the existing instance bound was weaker than
  feared because the `TestablePrediction` scaffold already carried the
  right shape; landed first attempt.
- `kerr_shadow_radius_coefficient`: rated easy, actually easy — a
  mechanical rename + lockstep; but it later tripped the close-out's
  sig-drift gate as 2 `declaration_removed` findings, the input to this
  session's last RSI fix.

## Literature

- PDG 2022 (Prog. Theor. Exp. Phys. 2022, 083C01) vs PDG 2024 — the
  banked GUTTest label defect (side finding, queued for the author
  fleet).
- Abbott et al., ApJL 848, L13 (2017) — the GW/EM speed bound whose
  asymmetric form the file-wide 5×10⁻¹⁶ prose mischaracterizes (second
  banked side finding).
- CODATA 2022 (Rev. Mod. Phys. 97, 025002 (2025)) — the α⁻¹ and h
  literals the lockstep and the 10×-error catch pinned.

## Formalization insights

The campaign's recon layer is itself a fallible instrument: two of
twenty-six specs carried real defects (a 10× constant, a cyclic
import), and both were caught by the same cheap habit — recompute the
claim from its own inputs before proving it. The discipline that
protects against dishonest proofs also protects against honest specs
gone wrong; verification is direction-agnostic.

## In plain language

The repair backlog is cleared. Twenty-six flagged cross-checks — bands
that disagreed with their own copies, promised tripwires that never
existed, constants cited from the wrong year, a renamed theorem whose
old name survived in twenty-three places — are all fixed, proved, or
honestly marked as already done. Two of the repair orders themselves
contained errors (one number ten times too small, one instruction that
would have wired a circular dependency), and the repair crew caught
both by redoing the arithmetic before picking up tools. The measuring
corpus now counts 225 experiments, every one with a kernel-checked
consistency certificate.

Analogy confidence: 85/100
Breaks down where: "repair backlog" undersells that several items ADD
new mathematics (falsifiers, exclusion windows) rather than fix errors;
and "cross-checks" are theorems, not runnable tests.

## How this connects to the mass gap

The validation corpus is the empirical anchor the YM chain must
eventually meet — every band made self-consistent and every falsifier
made real tightens the standard that a future mass-gap phenomenology
node will be held to. The fleet-protocol work is directly load-bearing:
the 98-unpriced verify tranche (the campaign's next big spend) is now
resumable in both senses, which is what makes a 40-verifier fleet
affordable across rate-limit windows.

## What should happen next

1. **The 98-unpriced verify tranche** under protocol R1–R5 (a dedicated
   fleet session; log the wave-1 cache-hit-rate pexp its README
   promises).
2. **The two banked side findings** (GUTTest PDG label; GW 5×10⁻¹⁶
   prose) — small, specified, author-fleet-shaped.
3. **The spectral arc's general case** — the alternation's other pole.
4. **Prediction (calibration hook):** the two side findings land in
   ≤half a session whenever picked up; the 98-item tranche prices ≥60
   of 98 in its first windowed run IF R1–R5 are followed.

## Sorry status changes

- None (validation locks are additive; two recon defects prevented,
  not created). Scanner: 7 open, 682 done.

## Session audit

Independent full rebuild on main: 8639 jobs green. Axioms: batch-checked
in the worktree + A4 capstone re-verified on main (standard three). The
bound gate's one flag inspected to root (six-site harmonization,
R_K/10 = 2581.280745 inside both copies) before the documented bypass.
Benchmark regenerated: 225 experiments.

## Files modified

22 files (+1060/−118): 19 `Validation/*` modules,
`Foundations/Awareness/Empirical.lean` (lockstep), 2 `Papers/modules/`
HTML companions, `data/experiment-benchmark.json`. Plus
`META/workflow-verify-cache-keying-2026-07-13.md` (new) and the memory
addendum.

## Activity log highlights

- `insight RSI` — prefix-not-memo (the toll-road contract)
- the 25 worktree commits, landed as one reviewed batch
- `insight RSI` — the teardown's own catch (below)
- `session_end 722` — emitted manually once, provenance in the event

## Post-close addendum: the teardown audited itself

The first `make loop-end` **failed closed** on a truth-critical
integrity finding — and root-causing it produced the session's last RSI
fix. The sig-drift gate in `end-session.sh` grepped the
`signature-registry.py --summary` prose case-insensitively for
`critical|true_injection|trivial_injection`; but the summary prints
"(0 critical, 0 high)" counts whenever ANY drift exists, so the two
**medium** `declaration_removed` findings from the campaign's honest
`kerr_shadow_diameter_coefficient` → `kerr_shadow_radius_coefficient`
rename blocked Phase D. First firing of a latent bug: earlier cycles
only ADDED declarations, so their close-outs saw empty findings lists.
The gate (both `end-session.sh` and `superend-session.sh`) now counts
critical-severity / injection-pattern findings in the persisted
`.signature-drift.json` (fail-closed −1 if unreadable), verified
three-way: benign s722 findings → 0, planted `true_injection` +
`trivial_injection` → 2, unreadable → −1. Logged as `pexp-722-01`
(recheck s725).

Two traps recorded for the file: (1) `--summary` is a **read that
writes** — it refreshes the snapshot and rewrites the drift report, so
diagnose from `.signature-drift.json` (or the git index, which saved
this session) BEFORE re-running the tool; (2) Phase E conflates the
vacuous-cycle skip with commit FAILURE, so a vacuous close-out
silently drops its `session_end` — banked as a follow-up, s722's event
emitted manually once with provenance in the event text.
