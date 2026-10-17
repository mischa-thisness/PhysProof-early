# Gemini's Schwartz test-function layer: honesty review, 2026-10-17

Read-only review of `PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean` and its
records, as extended by the Gemini loop in sessions 960 to 967 (commits `89f4d1a97`,
`0b5eac6e2`, `620ee1962`, `fc8368025`, `8f8ba6869`, `2570cfbcf`, `1f25f2285`,
`2f42c4b77`; receipt `ea2e05ebb`; close-outs through `5dd1fec87`). Pinned at main
`5dd1fec87`, which was still main when this was written. Line numbers below are for
that file unless another file is named. Main has since moved to `ce1efb693` (Wilson
and grid relabels from the other thread). `SchwartzTestFunctions.lean`, `CLAUDE.md`,
`.sorry-db`, the repair registry and the continuity records are unchanged since
`5dd1fec87`.

*Note added when this mirror was committed (branch base `887367aff`):* main then moved to
`524f11810` (Gemini Wilson records) and `887367aff`. `CLAUDE.md`, `.sorry-db` and
`JOURNAL/continuity` changed there, and the Next Priority's OS clause now reads
"multi-step log-convexity ratio monotonicity for ... `osTimeTranslate`". The
`Wightman_massGap_implies_OS_massGap` entry (33 attempts, same `last_attempt_notes`) and
`SchwartzTestFunctions.lean` did not change.

## Bottom line

**The Lean is sound. The witness is degenerate, and several labels and records claim
more than the Lean has.** The file has no `sorry` and no axiom. Every constant it declares
(245 named, plus compiler auxiliaries) is pure kernel ([propext, Classical.choice,
Quot.sound]), which matches the census entry of 245 pure / 0 impure. Every theorem is true and none has jointly
unsatisfiable hypotheses. The s920 prototype (lines 1-118) is correct and meets
acceptance item 1 of the open repair decision.

What the eight sessions built is real but thin. Sections 8 to 11 (about 1,100 lines)
are correct linear algebra on one symmetric positive form at one order n: a null
submodule, a quotient with a positive-definite form, symmetry lifts and a time
translation semigroup with log-convexity. The only reflection-positive form anywhere in
the tree is `reflectedProductForm L`, B(f, g) = L(θf)·L(g). Its quotient has dimension
at most 1 for every L and n, its positivity holds whether or not f is positive-time, and
for the one concrete choice L = ∫ the time translation is the identity. So nothing in
the file has been exercised on a model with real dynamics. The records nevertheless
call the quotient "the physical state space", claim a "shifted positive-time bump" that
never existed, log the work as progress on a mass-gap target it cannot reach, and queue
a "spectral-gap decay bridge" that is false or vacuous on every model the file has.

All four leads from the Wilson review checked out, with refinements (see "The four
leads" below).

## What Mischa must decide

1. **Should the OS prototype pause until the specification review its open decision
   requires?** Decision `s920-ostheory-test-function-restatement` is still open, and the
   repair registry still says "specify reflection positivity, clustering and
   nondegenerate mass-gap controls before joint consumer migration". From s963 the loop
   chose a per-order real bilinear form for reflection positivity without recording
   that choice anywhere. Recommended: yes, pause the generic section-11 lemmas. Make the
   next OS deliverable a non-degenerate positive control first (see "Cheap fixes"). Then
   rule on the per-order form against PROTOTYPES item 3, which asks for the reflected
   tensor-product form.
2. **Approve a docstring-only correction branch (level 1)?** Recommended: yes. The list
   is under "Corrections owed" below. One blocker: the s967 Schwartz registry task is still
   `submitted` and stale, and stale claims still block. So `SchwartzTestFunctions.lean`
   cannot be claimed by a worker until the integrator releases it. The Wilson and grid
   s967 tasks were released after `5dd1fec87`.
3. **Rewrite the Next Priority?** The text in `CLAUDE.md:58` comes from the loop's s967
   journal, so the integrator owns the rewrite. But it is the first thing every seat
   reads, and only Mischa can redirect the loop. Recommended replacement: the registry's
   own next step, plus "a decay or gap statement needs an explicit gap hypothesis or a
   model with nontrivial dynamics; the file has neither".
4. **Two policy questions, no rush.** Should prototype work on a dispatch-excluded
   repair target be logged as `.sorry-db` attempts at all? The effort-audit gate
   currently pushes the loop to do so (C05). Should statement-repair work need a review
   by a second seat before it lands? All eight tasks were written, integrated and
   released by the same seat. Public renames (`IsOSReflectionPositive`,
   `OSPreHilbert`) are level 2 and can wait.

## Corrections owed

### Worker branch: docstrings only, no statement change (level 1)

All in `PhysProof/Physics/QFT/Axioms/SchwartzTestFunctions.lean`:

- **884-886** (F01): replace "Osterwalder–Schrader reflection positivity (Axiom OS2 /
  E2)". Say instead that this is reflection positivity of one bilinear form at one order
  n, with B not tied to a Schwinger functional, B not required continuous, and symmetry
  assumed. It is the diagonal block that E2 implies, not E2. List the prototype
  simplifications here: real scalars, unordered positive times, vanishing on {some
  x⁰ ≤ 0}, no argument reversal in θ.
- **11-24, module header** (F01): add a paragraph saying what sections 8-11 specify and
  that the reflection-positivity specification is still open.
- **848-849, 1068** (F02): replace "the pre-Hilbert space of physical quantum states" and
  "every non-zero quantum state" with wording for a single-order quotient of a free
  form. Minor: "Schwinger pairing" at 838, 1297, 1301 and 1501-1502 names a free
  parameter.
- **1047-1048** (F03): scope the "do not collapse" certificate. It shows B ≠ 0 on all of
  `Test n`, using `unitBump n`, which is not positive-time for n ≥ 1. Optionally add the
  shifted-bump nontriviality lemma (about 50 lines; kernel-checked in this review).
- **1022-1045** (F04, F09): add an honesty note. For every L the quotient of
  `reflectedProductForm L` has dimension at most 1. Positivity does not use the support
  condition. For L = ∫, T(t) = id. Cross-reference the sibling
  `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:269-307`, which
  already labels the same pattern "degenerate as physics". Do not copy its "no
  translation invariance" clause; that part is false here.
- **1203-1240** (F05): say that the n = 0 sector is the vacuum line, which every theory
  has, including the collapsed legacy one, so it is not a non-collapse witness. At 1207,
  "Gaussian bump" is wrong: `unitBump` is a compactly supported `ContDiffBump`.
- **393-394** (F06): drop the presupposed "contraction semigroup". No contraction is
  proved.
- **1249** (F07): "group linear operators". State that `permute` is a right action
  (`permute (σ*τ) = permute τ ∘ permute σ`, kernel-checked), or add the composition
  lemma.
- **1843-1844, 1875-1878, 1904-1906** (F08, C04): "lattice-step … bridge … matching".
  Say "same inequality shape; no formal link". `a = 0` is allowed. The cited Wilson
  docstring at `WilsonTransferL2SquareRoot.lean:410` ("effective-mass monotonicity") is
  itself disclaimed by its own module header and belongs to the Wilson relabel branch.
- **1301-1302** (C01): "Bosonic permutation invariance". Diagonal invariance is not Bose
  symmetry, and in a Bose-symmetric theory the lift is the identity.
- **Hygiene** (C06): 5 warnings at HEAD. Long lines at 1246, 1435 and 1440 can be
  wrapped; the heading at 1432 must be shortened. Line 1716 has an unused simp argument,
  and dropping `timeSpacetime_coord` there compiles.

### Integrator (Gemini loop): dated followups; records are immutable

- **Shifted bump and nontriviality** (F11): `JOURNAL/session-963.md:20` and `:68`, and
  `heartbeats.md:654` and `:656` (HB 749). No shifted bump has ever existed, and nothing
  at s963 proved the quotient nontrivial. `session-964.md:64` and `heartbeats.md:516`
  (HB 750) need an "n = 0 only" qualifier.
- **Plain-language glosses** (F12): s963 and s964, HB 749 and HB 750 rate "non-trivial
  physical pre-Hilbert space" at confidence 94 and give no "breaks down" note. Add one
  naming rank ≤ 1, T = id and nontriviality proved only at n = 0. For s965 to s967 the
  glosses describe the abstract theorems fairly; a context note is optional. Event
  `966/5adc1832` says "Hilbert quotient"; the object is pre-Hilbert.
- **.sorry-db** (F13): on `Wightman_massGap_implies_OS_massGap`, add a verification note
  that #29-#33 (s962, s963, s965, s966, s967) are repair-prototype work, not attempts on
  this statement. Replace `last_attempt_notes` (#33, "vacuum-orthogonal … decay to the
  spectral gap lower bound"): the file has no vacuum and its only translation-invariant
  model has no decay. Journal misnumbering: `session-965.md:19` says "#25" (the record is
  #31); `session-964.md:19` cites "attempt #33 on `os_reconstruction_with_mass_gap`",
  which has 0 attempts.
- **Next Priority** (F14): `CLAUDE.md:58`, `JOURNAL/session-967.md:78` and the s967
  capsule `next_decision`. See decision 3 above.
- **Open decision** (F16): add a followup on `s920-ostheory-test-function-restatement`
  with the acceptance measurement:
  - item 1: met (s920 only);
  - item 2: not met;
  - items 3 and 5: not applicable before migration;
  - item 4: partly met (the 2026-10-07 inventory).

  Correct `session-960.md:43` "fulfilling item 2": no block rotation was ever built. Add
  a "Prototype extensions s960-967" note to `docs/STATEMENT-REPAIR-PROTOTYPES.md` and the
  registry.
- **Bad commit hash** (F18): replace `9e7794bf5` (no such object) with `2f42c4b77`
  (code) and `ea2e05ebb` (receipt). It appears at `session-967.md:9` and `:89`,
  `heartbeats.md:92` and `JOURNAL/continuity/s967-session-capsule.json:14`. Release or
  integrate the s967 Schwartz registry task, which is still `submitted`. The Wilson and
  grid s967 tasks have since been released.
- **Counts** (F17): `session-961.md:43` ("35"; true 40 guards / 74 declarations),
  `session-966.md:42` ("147 checks (162 total declarations)"; true 162 / 201) and
  `session-967.md:45` ("169"; true 184). Every count error understates; none inflates.
  The "100% pure-kernel" line in all eight session audits is false for the build (547
  impure declarations, 131 axioms). The same miscounts occur for the Wilson and grid
  files.
- **"Only pure time translations are self-adjoint"** (F19): event `966/f0c08598`,
  `session-966.md:67` and HB 752 (`heartbeats.md:233-235`). The converse is unproved and
  false on the file's model, and "momentum" should be "displacement".
- **SVGs** (C03): `session-966.svg:65-66` and `session-966.mobile.svg:42-44` mark an
  unproved "iff" as "Verified in Lean 4 Kernel". `session-964.svg:11` and `:36`,
  `session-964.mobile.svg:12` and `heartbeats.md:531`, `:572`, `:604`, `:631` cite
  `osPreHilbert_reflectedProductForm_nontrivial`, which does not exist. The real name
  ends `_integral_zero_nontrivial`.
- **Falsifier bookkeeping** (C02): the HB 752 falsifier did not fire, yet the records
  call it "confirmed": `heartbeats.md:92`, `session-967.md:15` and `:52`, the s967
  capsule, `activity.log:3194` and event `967/400d3bab`. HB 751 has the same problem in
  the s966 capsule and event `966/f0c08598`.
- **Smaller** (F15, F22): six `proved` events, one `milestone` and five auto-celebration
  figures for work that closed no sorry. This is a project-wide drift between the
  documented event meanings and how every seat uses them, so it is minor here. Also:
  `session-964.md:19` drops the `0`; `session-967.md:55` names a nonexistent ext lemma
  (the real one is `Submodule.linearMap_qext`); event `964/6cc8c6c7` omits "n = 0".
- **Detectors** (F21): the three reports from 2026-10-13 are stale, but rerunning them
  finds nothing in this file. The degenerate-witness detector is blind to this witness
  by design, and registering the names as stubs would not change that.

## The four leads from the Wilson review

| Lead | Verdict |
|---|---|
| The sole `IsOSReflectionPositive` witness is rank one with quotient dimension ≤ 1 (lines 1026, 1039, 1196) | **Confirmed**, kernel-checked for every L and n. Positivity ignores the support condition at every n. For L = ∫ the dimension is exactly 1 at every n. That is true but unproved in the file beyond n = 0. |
| It is nontrivial only at n = 0, where positive-time support is vacuous | **Confirmed for what is proved.** At n = 0 every operation is the identity and ∫ is the legacy S₀ = evaluation. The n ≥ 1 statement is a small missing lemma, not a gap. |
| Line 884 calls a one-n condition "Axiom OS2 / E2" | **Confirmed (major).** The legacy `OSTheory.reflection_positivity` is also single-sector, but it is tied to `schwingerFn 2` and says "the full axiom involves all n-point functions". This one has neither. |
| `JOURNAL/session-963.md:20` claims a "shifted positive-time bump" | **Confirmed.** It does not exist in any version of the file. The claimed theorem says only that B ≠ 0 on `Test n`. |
| Decision `s920-ostheory-test-function-restatement` is still open | **Confirmed.** No s960-967 record touches it. |

## Findings after the skeptic pass

Method: five readers, two of them on the Lean (faithfulness, then docstrings line by
line), one building constructive probes, and two on the records (journals and events,
then stores, the decision and the registry). Their 58 raw findings were merged into 23.
Each went to three skeptics with different lenses: exact statement, instantiation and
kernel, and records and ownership. A completeness critic then added 6 items, which went
through the same three skeptics. **All 29 survived, most narrowed.** Three were
downgraded from major to minor: F03, F15 and F16. Severities below are the skeptics'
median vote. The claims are stated as narrowed.

### Major (8)

- **F01. Line 884 mislabels the predicate.** `IsOSReflectionPositive` (887-890) is
  symmetry plus diagonal nonnegativity of B(θf) f for positive-time f, at one order n,
  for one free form `Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`. It has no Schwinger functional, no
  n ≠ m terms and no coupling to the n = 0 sector. B need not be continuous, and symmetry
  is assumed. Sections 8 to 11 thus supply, unrecorded, a specification that the
  header (21-23) still calls open. PROTOTYPES item 3 asks for a different one: the
  reflected tensor-product form.
- **F02. "The pre-Hilbert space of physical quantum states" (848-849).** This is a
  single-order quotient of an arbitrary form. Even for a genuine S₂ₙ it would only be a
  subspace of the OS space, never "the" space. "Pre-Hilbert" itself is accurate, and so
  is "Hermiticity", which is the real specialisation.
- **F04. The only witness has trivial dynamics, and that is what the sections-9-11
  theorems have been tested on.** Kernel-checked:
  - (a) positivity of `reflectedProductForm L` holds for all f, g;
  - (b) its quotient embeds injectively in ℝ;
  - (c) for L = ∫, B(u, v) = (∫u)(∫v), and every forward block translation, so also
    `osTimeTranslate`, is the identity;
  - (d) `IsBlockTranslateInvariant (reflectedProductForm L)` ⇔ L is translation
    invariant (the proof needs continuity of L), so every such witness has T = id;
  - (e) B = 0 satisfies every hypothesis.

  Narrowed: trivial dynamics is a property of the factorized family, not of rank one.
  Two skeptics independently built and kernel-checked a translation-invariant,
  reflection-positive form on `Test 1`, B(u, v) = ∫∫ u(x) v(y) e^{−|x₀−y₀|}. Its quotient
  also has rank exactly 1, but `osTimeTranslate t = e^{−t}·id`. So a model with genuine
  decay is within reach (see "Cheap fixes").
- **F05. The only proved quotient nontriviality is the vacuum sector.** Lines 1213-1240
  are all at n = 0. There Configuration 0 is a point and θ, τ_a, σ and parity are the
  identity. `IsOSReflectionPositive B` ⇔ "B symmetric PSD", T = id for every B, and
  ∫₀ f = f 0. That is the S₀ which normalization forces in every theory, the collapsed
  legacy one included, so it cannot tell the repaired layer from the collapse.
  Docstrings 1211 and 1233 are accurate; what is missing is that caveat.
- **F11. A shifted bump that does not exist** (records). This is the lead above.
  `session-963.md:68` and HB 749 also say quotienting "produces a non-trivial physical
  pre-Hilbert space". Nothing had proved that at s963, and read generally it is false,
  since B = 0 gives a trivial quotient. The s964 and HB 750 wording is true only of the
  n = 0 instance.
- **F12. Physics glosses with no "breaks down" caveat.** s963, s964, HB 749 and HB 750 are
  rated confidence 94. None of the "breaks down where" notes names rank ≤ 1, identity
  dynamics or the n = 0 restriction. Narrowed: the s965 to s967 glosses fairly describe
  theorems that hold for every B.
- **F13. Attempts logged on a target this module cannot reach.** `.sorry-db` attempts
  #29-#33 on `Wightman_massGap_implies_OS_massGap` are marked "partial". The target
  (`Reconstruction.lean:2068`, open, `likely-bug`) concludes ∃ os : OSTheory,
  os.hasMassGap Δ over the collapsed legacy type, which is kernel-equivalent to 0 < Δ.
  `Reconstruction.lean` does not import this module, and the target is excluded from
  dispatch. #29-#31 carry real attempt prefixes, so they reset the staleness clock.
  One skeptic measured that `effort-check` now credits 1,367 "lines of proof written" on
  this target, all from #29-#33. The s920
  verdict (#27, "Do not land the degenerate close") is no longer in `last_attempt_notes`.
- **F14. The queued "spectral-gap decay bridge" cannot produce content.** Read
  unconditionally, it is kernel-refuted at every n, with or without a prefactor: the
  probes `¬UnconditionalDecay`, `¬UnconditionalDecayC n` and `R1_no_general_decay`.
  Read vacuum-subtracted, it is vacuous on every model in the file, because T = id.
  Read as a conditional bridge, it is true but vacuous on every model the file has; a
  30-line version is kernel-checked. A single-sector quotient has no vacuum vector to be
  orthogonal to. The queue also diverges from the registry's next step.

### Minor (19)

- **F03.** The certificate at 1047-1060 uses the non-positive-time `unitBump n`. It is
  downgraded because the docstring is literally true at the level of forms. A mutant
  shows why the certificate shape is weak: the δ₀ form passes the same check, yet its
  positive-time quotient is trivial for every n ≥ 1.
- **F06.** Line 394 presupposes contraction, and none is proved. The usual dyadic route
  needs a growth bound that the hypotheses do not supply. Whether contraction holds for
  every algebraic B is open. A conditional port of `OS_contraction_of_bounded` is
  kernel-checked in scratch.
- **F07.** `permute` and `osPermute` are a right action. A left-action lemma would be
  false at n = 3.
- **F08.** "Bridge" to the Wilson theorems is a shape analogy only. There is no import in
  either direction, and the `a = 0` case is admitted.
- **F09.** Sections 8-9 duplicate ReflPos and its rank-one witness pattern, without its
  disclaimer.
- **F10.** Small items: "Gaussian" at 1207; the example block exhibits nothing nonzero
  that is positive-time for n ≥ 1; 39 of 223 declarations are unguarded, but all are pure
  kernel.
- **F15.** `proved`, `milestone` and celebration events were emitted for work that
  closed no sorry. This is project-wide practice.
- **F16.** The decision is open and untouched, and `session-960.md:43` overclaims item 2.
- **F17.** Count errors, and the "100% pure-kernel" build line.
- **F18.** The `9e7794bf5` hash. At `5dd1fec87` all three s967 registry tasks were still
  `submitted`; the Schwartz one still is.
- **F19.** The unproved "only" converse in event `966/f0c08598`.
- **F20.** No independent review was recorded, and receipts give no axiom output or
  limitations. Narrowed: the honesty detectors did run 1-2 minutes before each close-out,
  and the registry rows pin the exact head, tree and blob.
- **F21.** Stale detector reports; harmless here (described above).
- **F22.** Smaller record defects.
- **C01.** `IsPermuteInvariant` is diagonal invariance, not Bose symmetry. A rank-one
  *antisymmetric* L satisfies it with `osPermute swap = −id`, kernel-checked. Neither
  section-10 operator is ever applied to a concrete form.
- **C02.** The HB 752 falsifier is recorded as "confirmed" although its condition did not
  occur. HB 751 likewise.
- **C03.** A session SVG marks an unproved "iff" as "Verified in Lean 4 Kernel", and SVGs
  cite a nonexistent theorem name. No detector reads JOURNAL SVGs.
- **C04.** The OS "lattice-step bridge" cites a Wilson docstring whose own module
  disclaims it. Narrowed: ratio monotonicity for `osTimeTranslate` is a legitimate OS
  statement, and a 2-line corollary.
- **C05.** The `make end` effort gate (`scripts/effort-session-audit.py:57-60` with
  `end-session.sh:759-788`) demands an attempt on any `.sorry-db` target named in a
  `strategy` event. It has no exemption for `statement_finding` or repair targets. It
  would have blocked s962 and s963 without #29 and #30, though it never actually fired
  in those sessions. It did block s960, through rule 5.

### Info (2)

- **F23.** Soundness, as stated in the bottom line. One more fact: the hypothesis of
  `antiderivative_not_schwartz` is satisfiable exactly when a ≠ 0, so its n = 0 instance
  is vacuous.
- **C06.** The module went from 0 warnings (s960 to s964) to 5 at HEAD. Hygiene only.

## Cheap fixes this review found (kernel-checked in scratch, not in the repo)

- **Nontriviality at every n:** `shiftedBump n := blockTranslate (timeSpacetime 2)
  (unitBump n)` is positive-time, has ∫ = 1, and makes the ∫-quotient nontrivial at
  every n, with rank exactly 1. About 50 lines. A mutant with shift 1 fails, as it
  should, since rOut = 2.
- **A positive control with real dynamics:** the time kernel e^{−|x₀−y₀|} on `Test 1` is
  reflection positive and translation invariant, with `osTimeTranslate t = e^{−t}·id`
  (290 or 594 lines in two independent versions). It is still rank one, so it is a toy,
  but it is the first model on which a decay statement would mean anything.
- **A conditional decay bridge:** if ⟪y, T(a)y⟫ ≤ q⟪y, y⟫ uniformly, then ⟪x, T(ka)x⟫ ≤
  qᵏ⟪x, x⟫. About 30 lines from the file's own log-convexity. It is honest only if
  labelled as conditional.
- **Described, not built:** the n = 1 free field B_m(f, g) = Re ∫ conj(f̂) ĝ /
  (|p|² + m²) would be reflection positive with gap m and an infinite-dimensional
  quotient. The work is a real-to-complex Schwartz embedding (`ScalarField.lean:479` has
  one for ℝ⁴) and the 1-D Lorentzian Fourier identity. Beyond n = 1, a mass-gap
  statement needs the n = 0 sector and cross-sector pairings, which the single-sector
  design cannot express.

## Evidence and limits

- **Probes.** About 116 kernel probes compile with zero errors, and every theorem in
  them depends only on [propext, Classical.choice, Quot.sound]. Five abandoned drafts
  fail and are not cited. They were compiled read-only against the main checkout's built
  oleans; main's copy of the file is byte-identical to `5dd1fec87`. The core set is
  attached as `schwartz-review-probes-2026-10-17.tar.gz`, with a README and the runner.
  Per the "copy green probes out of tmpfs" rule, a correction branch should copy the
  ones it relies on into `META/`.
- **What nobody ran.** No `lake build` and no `make` target, and nothing was written to
  the repository. The detector-scope claims rest on source reading plus read-only reruns
  of copies.
- **Not checked.** The OS 1973 and Glimm–Jaffe section numbers cited at line 837; the
  dashboard rendering of the SVGs; `.proof-atlas` (not in the worktree).
- **Still open.** Whether contraction holds for a discontinuous B is unresolved.
- **Not duplicated.** The Wilson transfer layer belongs to the "Codex and Gemini
  activity check" thread's relabel branch (`claude/transfer-relabel-2026-10-17`). Only
  the one Wilson docstring cross-reference (C04) is noted here.
- **Scope for repo-side copies.** This report should also be mirrored to
  `META/claude-project/` by whichever branch does the corrections. This thread was
  read-only and wrote nothing to the repository.
