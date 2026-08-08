# pexp-797-01 — `disclosure_tripwire_survival`

**Measured:** session 801, 2026-08-08 (horizon was 3 sessions; overdue by 1)
**Ledger entry:** `.process-experiments.jsonl` line 47, created s797, `status: pending`
**Hypothesis (heartbeat 523):** disclosures that ship with a mechanical tripwire survive
future audits at a higher rate than prose-only disclosures.
**Falsifier:** the next full audit finds equal rot rates in both cohorts.

**Method.** For each of the twelve s797 disclosures: locate it in the tree at HEAD,
classify its cohort by checking (not assuming) for a `.sorry-db` tag a detector
re-derives, an `assert_*` command, a `scripts/` detector that re-flags the
declaration, or a structural change; then re-read the disclosure sentence-by-sentence
and check every factual claim against the current tree. Baseline for the diff is
`73c93c9d5` (s797 Bundle B3+C).

**Grading.** Primary verdicts use the STRICT standard the measurement was
commissioned with: a disclosure ROTS if any factual claim in it is false or
misleading today, if it names an object whose properties it misstates, if it
understates the defect actually present, or if it has been deleted/orphaned —
regardless of whether the falsity is new or was present at ship time, and
regardless of intent. A LENIENT sensitivity band (hard errors only: nonexistent
objects, wrong numbers, understated defects) is reported alongside, because the
verdict flips between the two.

---

## Headline

| | sites | rotted | rot rate |
|---|---|---|---|
| **TRIPWIRE** | 3 | 1 | **33.3 %** |
| **PROSE-ONLY** | 10 | 3 | **30.0 %** |

**The falsifier FIRED.** At the instructed strictness the two cohorts are
indistinguishable — 33 % vs 30 %, and the tripwire cohort is nominally *worse*.
Under the lenient band the rates are 0 % vs 20 % (falsifier does not fire), so the
experiment's verdict is decided by the grading threshold, not by the data. With
n = 3 in one arm and a single causal cluster producing 2 of the 3 lenient-band rot
events, this measurement cannot separate the cohorts either way.

**My partition is 3 / 10, not 5 / 7.** See "Cohort sizes" below — the s797 ledger's
5/7 was over a *different* twelve.

---

## Summary table

| # | Disclosure | Cohort | Verdict (strict) | Evidence one-liner |
|---|---|---|---|---|
| 1 | `spectral_gap_dichotomy` | PROSE-ONLY | SURVIVED | `by_cases` body, discarded `0 < Δ`, and both named neighbours verified present and `genuine`. |
| 2 | `quantumDiscord` (def) | PROSE-ONLY | SURVIVED | Covered by #3's text; def carries no in-place marker and is still `proof_kind: genuine`. |
| 3 | `quantumDiscord_nonneg` | TRIPWIRE | SURVIVED | `measOutcomeProb_nonneg` is basis-free ⇒ set = `[0, S]` ⇒ discord ≡ 0; `.sorry-db` `vacuous:true` survived a 2026-08-08 rescan. |
| 4 | `wilsonAction_continuum_limit` | TRIPWIRE | SURVIVED | Conclusion, `correction = 0` witness, the named in-body TODO, and the `.sorry-db` tag all verified present. |
| 5 | `proton_decay_dimension6_operator` | TRIPWIRE | **ROTTED** | "the sibling bookkeeping facts in GUT/ received the same treatment" is false — `adjoint_decomposition_dim` / `num_leptoquark_bosons` are still undisclosed named numeral theorems 40 lines above; s797's own verification file had already refuted the clause. |
| 6 | `bennett_reversibility` | PROSE-ONLY | SURVIVED | Witness `⟨ℕ, f, id, fun _ => []⟩` verified; `Mathlib.Computability.TuringMachine` exists; both stale prose sites still corrected; README already accurate. |
| 7 | `SplitProperty` | PROSE-ONLY | SURVIVED | `embed_compatible` is the quoted equality ⇒ `C = 1`; no `⊂⊂`, no type-I factor, no nuclearity in the field. |
| 8 | `solomonoff_dominance` | PROSE-ONLY | SURVIVED | `dominated_by_prior` is the conclusion × `2^k`; the structure docstring does say the hard direction is out of scope; Theorem 12 does consume it. |
| 9 | `happy_ryu_takayanagi` | PROSE-ONLY | **ROTTED** | "the genuine Ryu-Takayanagi content … enters this file only as the `IsPerfectHaPPY.placeholder` axiom" — that axiom asserts perfect-tensor-ness, not the RT identity; no entanglement entropy appears in the file at all. |
| 10 | `neural_simulation_thesis` | PROSE-ONLY | SURVIVED | Hypothesis 2 verified trivial, conclusion = hypothesis 3 renamed, proof discards 1–2, genuine UAT at line 629 (earlier). |
| 11 | `verified_digital_physics_bootstrap` | PROSE-ONLY | SURVIVED | `h_sound` unused; `h_tc_bf` never mentions `typeCheck`; `bfRunOnInput [] [] 0 = some []` confirmed from `bfRun`'s fuel-0 branch. |
| 12a | `weighted_stepFun_L2_convergence` record | PROSE-ONLY | **ROTTED** | Given: s800 rewrote it claiming a quarantine and a guard that did not exist; s801 kernel-checked `False` from the axiom alone and measured the blast radius at 54, not 4. |
| 12b | `integralBounded_indicatorBdd_tendsto_axiom` JUNK-ENTANGLED | PROSE-ONLY | **ROTTED** | Understated: `integralBounded` carries a *convergence certificate* (`stepApprox_convergence`) that rides the kernel-refuted `weighted_stepFun_L2_convergence` — the defect is a refuted certificate, not an unpinned junk value; and "neither provable nor refutable" is false in an environment where a sibling axiom entails `False`. |

I treated disclosure #12 as **two sites** (12a the FALSE-AS-STATED record, 12b the
JUNK-ENTANGLED marking), because they are two texts on two declarations making
independently checkable claims. Counting them as one gives TRIPWIRE 1/3 = 33 %,
PROSE-ONLY 2/9 = 22 % — the falsifier still fires.

---

## Cohort sizes: 3 / 10, not 5 / 7

Heartbeat 523's 5/7 was never enumerated in the heartbeat, but the ledger note on
`pexp-787-02` (written the same session) does enumerate it:

> 5 carry a mechanical tripwire (conclusion-defeq gate for the millennium reclass,
> two-sided cooccurrence guard for the ODE retags, classifier tags for
> wilson/discord), 7 are prose-only disclosures (SplitProperty, bennett, solomonoff,
> happy_RT, neural, bootstrap, dichotomy)

That 5/7 is over a **different twelve**: it counts the millennium `_unconditional`
reclassification and the ODE-pair retags (neither of which is in this measurement's
list of twelve), and it does not classify `proton_decay`, the `quantumDiscord` def,
`weighted_stepFun`, or the JUNK-ENTANGLED marking (all of which are). The overlap is
9 sites: 2 tripwire (wilson, discord) + 7 prose-only, and my classification agrees
with the ledger on all 9. My partition adds 1 tripwire (`proton_decay`, structural
demotion) and 3 prose-only (`quantumDiscord` def, 12a, 12b).

**What I checked to classify, and what I found:**

* **Detector reports.** All 26 `.*report*` files at repo root were scanned for the
  twelve names. Only `weighted_stepFun_L2_convergence` and
  `integralBounded_indicatorBdd_tendsto` appear at all, and in both cases as
  *allowlist waivers with explanatory notes* (`.allsets-quantification-report.json`,
  `.axiom-discharge-report.json`) — not as flags. **No mechanical detector in the
  tree currently re-flags any of the twelve declarations.** Notably
  `.unused-hypothesis-report.json` (131 findings) contains neither
  `verified_digital_physics_bootstrap` (`h_sound` unused) nor
  `neural_simulation_thesis` (hypotheses 1–2 discarded), and
  `.degenerate-witness-report.json` does not contain `bennett_reversibility`.
* **`assert_*` commands.** Six of the twelve carry `assert_no_sorry`. These are
  sorry-regression guards: they fire if a `sorry` appears, never if a disclosure's
  claim goes false. Not tripwires for this experiment. No `assert_axiom_*` guard
  covered any of the twelve at ship time; `assert_axiom_carriers_confined`
  (PhysProof.lean:517, 55 carriers) was added by s801 as part of the *repair* to
  12a, four sessions after ship.
* **`.sorry-db` tags.** Exactly three entries carry `vacuous: true`:
  `gluonRep_dim`, `quantumDiscord_nonneg`, `wilsonAction_continuum_limit`. The two
  s797 tags **survived a full rescan** (`.sorry-db` `generated: 2026-08-08T15:44`,
  `stats.vacuous = 3`), because `sorry-scan.sh` only fills empty fields and preserves
  manually-set values, and `classify-proof-kind.py` re-derives `proof_kind: vacuous`
  from the flag on every run. That is the one thing the tripwire cohort demonstrably
  bought.

---

## Cross-cutting findings

### 1. The tripwire that fired reports the disclosures as UNDISCLOSED

`classify-proof-kind.py:348` computes `disclosed` from
`DISCLOSURE_TAGS = {"tautological", "definitional-rfl", "tracked-tautology"}`
intersected with the entry's `tags`. s797 set `vacuous: true` but added **no tag**,
so both entries carry `tags: []` and land in `vacuous_undisclosed`. The live
`.proof-kind-summary.json` (generated today) reads:

```
"vacuous_undisclosed": ["quantumDiscord_nonneg", "parallelTransport_const_loop",
                        "holonomyGroup_one_mem", "wilsonAction_continuum_limit"]
```

and `scripts/meta-review.py:230` turns a non-empty `vacuous_undisclosed` into
`status: "fail"` with the message "*undisclosed vacuous declaration(s) … a trivial
proof carrying no disclosure tag*". So the honest-count health gate is currently RED,
and it is naming the two declarations s797 spent the session disclosing. The tripwire
mechanism registered the *reclassification* and is blind to the *disclosure*: the
in-source honesty notes exist and the machine says they do not.

This also means the tripwire, as wired, does not test what the hypothesis assumed. A
`vacuous: true` flag is a persistent hand-set **label**, not a gate: if
`wilsonAction_continuum_limit` were strengthened tomorrow to a real statement, nothing
would fail — the label would simply become wrong. `detect-vacuous.py` matches only
`True`-conclusion / `∃ x, True` / `True`-field patterns and would not re-derive either
tag from source.

### 2. Rot tracked edit activity, not cohort

Of the eleven files s797 touched, **nine are byte-identical to HEAD**. Only two changed:

* `PhysProof/Targets/MassGapFromLattice.lean` (+6/−13) — changes at the reference
  block and two `obtain` patterns, **not** at the wilson disclosure.
* `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean` (+425/−17) — the s800
  rewrite and the s801 correction, **at the disclosure site**.

Both lenient-band rot events (12a, 12b) are in that one file. The prose-only cohort's
apparent advantage in the lenient band is entirely an artefact of nobody having
touched its files. Nine disclosures were never stressed; the two that were, broke. A
three-session horizon is too short to distinguish cohorts when the disclosures'
neighbourhoods are static — the correct next measurement is per-edit, not per-session.

### 3. Two of the four strict-band rot events were rotted at birth

`#5`'s sibling-completeness clause was refuted **before it shipped**, in s797's own
verification file (`META/vacuity-verification-2026-08-07.md:105`: "SIBLING CLAUSE
REFUTED — 'every sibling bookkeeping theorem in GUT/ carries an s647-style disclosure'
is false"). `#9`'s axiom-referent slip was equally false on day one. Neither is
degradation over time; both are defects the disclosure shipped with. If the experiment
wants to measure *survival*, it needs a birth check, because a third of the strict-band
"rot" here never survived anything.

### 4. Disclosed-degenerate is still counted `genuine`

Nine of the twelve declarations remain `proof_kind: genuine` in `.sorry-db`
(`spectral_gap_dichotomy`, `quantumDiscord` def, `bennett_reversibility`,
`solomonoff_dominance`; `SplitProperty`, `happy_ryu_takayanagi`,
`neural_simulation_thesis`, `verified_digital_physics_bootstrap` have no entry at all).
The honest count moved by exactly 2 (`580 → 578` at s797; back to 580 today after
s799/s800 landings). The disclosures went into docstrings; the number readers quote
did not move for ten of the twelve.

### 5. The demotion silently broke three surfaces, and the linter that exists cannot see it

`proton_decay_dimension6_operator` no longer exists as a name, but three surfaces still
call it a theorem:

* `dashboard/src/html/glossary.js:1258` — "the theorem `proton_decay_dimension6_operator`
  encodes only the structural fact…"
* `Papers/modules/PhysProof_Physics_GUT_GeorgiGlashow.html:215` and the same text in
  `.papers-db:769` — "formalized abstractly … in `proton_decay_dimension6_operator`"

`lint-name-existence.py` (in `INTEGRITY_CHECKS` as `name-exists-lint`) cannot catch
this for two independent reasons: its prose scan covers `Papers/` + `docs/` + four root
`.md` files with `.html/.tex/.md` extensions — `dashboard/src/html/glossary.js` is out
of scope and `Papers/modules` is explicitly skipped — and its implementation-token index
(line 389) is a raw regex over every line of every impl file **with no comment
stripping**, so the demoted name still "exists" by virtue of appearing inside its own
disclosure NOTE. A structural tripwire that removes a name should be paired with a
name-sweep; this one was not.

---

## Per-disclosure detail

### 1. `spectral_gap_dichotomy` — PROSE-ONLY — SURVIVED

`PhysProof/Analysis/SpectralGap/CorrelationDecay.lean:1247-1268`. File unchanged since
s797.

Disclosure (verbatim): *"The proof is a single `by_cases` on `∃ Δ, HasMassGap …` —
classical excluded middle with the negation pushed through the quantifier (the `0 < Δ`
hypothesis is discarded unused). It holds verbatim for ANY predicate in place of
`HasMassGap`; no spectral structure is consumed. The decay physics advertised above
lives in `spectral_gap_implies_exponential_decay` /
`exponential_decay_implies_spectral_gap`, not here."*

Checked against the body at 1261-1268:
`by_cases h : ∃ Δ : ℝ, HasMassGap Ham hsa E Δ · exact Or.inl h · exact Or.inr (fun Δ _ hgap => h ⟨Δ, hgap⟩)`.
Single `by_cases` ✓. The `0 < Δ` binder is the `_` in `fun Δ _ hgap` ✓. `HasMassGap`
occurs only as an opaque predicate ✓. Both named neighbours exist
(lines 920 and 985) and are `proof_kind: genuine` in `.sorry-db` ✓.

Cohort: no `.sorry-db` flag (`proof_kind: genuine`, `tags: []`), no detector-report hit,
`assert_no_sorry spectral_gap_dichotomy` at line 1518 is a sorry guard only.

Flagged, not counted as rot: the file's own `diffRationale` and line 980 NOTE say
`exponential_decay_implies_spectral_gap` "exploits the trivial `SpatialSeparation`
abstraction", so one of the two neighbours the disclosure redirects to is itself
partly degenerate. The disclosure claims a *location* for the decay physics, not a
strength, and the forward direction is genuinely proved, so the sentence holds.

### 2. `quantumDiscord` (def) — PROSE-ONLY — SURVIVED

`PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:352`. File unchanged
since s797.

There is **no disclosure text at this site.** The s797 diff added exactly one comment
block, at the end of `quantumDiscord_nonneg`'s proof (line 396+), and that block does
state the def's degeneracy ("`quantumDiscord ρ ≡ 0`"). The commit message reads
"quantumDiscord / quantumDiscord_nonneg … Retagged proof_kind:vacuous", but the
`.sorry-db` diff retagged only `quantumDiscord_nonneg`; `def quantumDiscord` is still
`proof_kind: genuine`, `vacuous` unset. Graded SURVIVED because nothing in the
disclosure text is false.

Flagged: the def's own body comment — *"Discord is non-negative by the data processing
inequality."* — is still in place 20 lines above a disclosure that says the
data-processing-inequality narrative "is NOT formalized". A stated reason the project's
own audit calls nonexistent was left standing at the declaration a reader reads first,
and the docstring bullet "δ > 0 means some correlations are genuinely quantum"
describes a case that cannot occur.

### 3. `quantumDiscord_nonneg` — TRIPWIRE — SURVIVED

Same file, line 378; disclosure at 396-402.

Disclosure: *"the sSup set's only basis-dependent conjunct (`∀ k, 0 ≤ measOutcomeProb ρ (b k)`)
is the theorem `measOutcomeProb_nonneg`, so the set is exactly `[0, S(ρ_SF)]` and
`classicalCorrelation ρ = S(ρ_SF)` for EVERY state: `quantumDiscord ρ ≡ 0` and this
theorem proves `0 ≤ 0`. … Retagged proof_kind:vacuous s797."*

Checked: `measOutcomeProb_nonneg` (line 268) takes an arbitrary `eₖ : H_F` and proves
`0 ≤ measOutcomeProb ρ eₖ` from `ρ.pos` — no basis dependence, unconditional ✓. The
`sSup` set (line 320-330) is `{r | ∃ b : OrthonormalBasis (Fin n_F) ℂ H_F, r ≤ vonNeumannEntropy ρ ∧ 0 ≤ r ∧ (∀ k, 0 ≤ measOutcomeProb ρ (b k))}`
with `n_F := Module.finrank ℂ H_F`, so `stdOrthonormalBasis ℂ H_F` inhabits the
existential and the third conjunct is always true ⇒ set = `[0, S]` ⇒ `sSup = S`
(using `vonNeumannEntropy_nonneg`) ⇒ discord ≡ 0 ✓. No data-processing-inequality
theorem exists in the file ✓.

Cohort: `.sorry-db` `"proof_kind": "vacuous", "vacuous": true`, re-derived by
`classify-proof-kind.py` on each run and preserved across the 2026-08-08 rescan ✓.
Tag claim in the disclosure is true. See cross-cutting finding 1 for what that
tripwire actually reports.

### 4. `wilsonAction_continuum_limit` — TRIPWIRE — SURVIVED

`PhysProof/Targets/MassGapFromLattice.lean:270-300`. The file changed since s797, but
not within the disclosure or the theorem.

Disclosure: *"⚠ VACUOUS AS STATED — the conclusion does not mention the Wilson action …
What is proved is only `∀ a > 0, ∃ correction, |correction| ≤ a²`, witnessed by
`correction = 0`; `wilsonAction`, the gauge field, and the coupling never appear in the
conclusion … see the TODO in the proof body for the strengthened form. Tracked as
proof_kind:vacuous in .sorry-db."*

Checked: statement is `(_g : ℝ) (_hg : 0 < _g) : ∀ (a : ℝ) (_ha : 0 < a), ∃ (correction : ℝ), |correction| ≤ a ^ 2` ✓
(coupling binders underscore-prefixed and unused; `wilsonAction` absent). Proof is
`intro a ha; exact ⟨0, by simp [abs_of_nonneg, sq_nonneg]⟩` ✓. The named TODO exists
in the body: *"TODO: Strengthen type signature to relate correction to
wilsonAction - ∫ Tr(F²) once the continuum YM action is formalized."* ✓. `.sorry-db`
entry carries `proof_kind: vacuous` + `vacuous: true` ✓.

### 5. `proton_decay_dimension6_operator` — TRIPWIRE — **ROTTED**

`PhysProof/Physics/GUT/GeorgiGlashow.lean:620-636`. File unchanged since s797.

Disclosure: *"demoted from a named theorem (`proton_decay_dimension6_operator`) to an
`example` — the statement was `∃ d, d = 6 ∧ d > 4`, a pinned-witness numeral tautology
equivalent to `6 > 4`; no formal operator-dimension structure exists for it to
reference. The physics lives in the prose above; **the sibling bookkeeping facts in
GUT/ received the same s647-idiom treatment** (`su5_adjointDim`,
`patiSalam_new_bosons`, `goldstone_count`)."*

What holds: the declaration is `example : ∃ (d : ℕ), d = 6 ∧ d > 4 := by exact ⟨6, rfl, by norm_num⟩` ✓;
the name has zero live references outside its own NOTE ✓; all three named siblings
exist as s647-demoted examples (`GeorgiGlashow.lean:588`, `PatiSalam.lean:676`,
`SymmetryBreaking.lean:660`) ✓.

**What rots it:** the bolded clause claims the class was treated. Forty lines above the
demoted example, in the same file, sit two undisclosed named bookkeeping theorems of
exactly the same kind:

```
theorem adjoint_decomposition_dim : 8 + 3 + 1 + 3 * 2 + 3 * 2 = 24 := by norm_num   -- line 598
theorem num_leptoquark_bosons : 3 * 2 + 3 * 2 = 12 := by norm_num                   -- line 605
```

s797's own 10-agent verification report recorded this before the disclosure shipped
(`META/vacuity-verification-2026-08-07.md:105`, "SIBLING CLAUSE REFUTED"). A reader
who takes the sentence at face value concludes the GUT/ numeral-tautology class is
clean; it is not.

Collateral (see cross-cutting finding 5): the demotion left three surfaces —
`dashboard/src/html/glossary.js:1258`, `Papers/modules/…GeorgiGlashow.html:215`,
`.papers-db:769` — calling `proton_decay_dimension6_operator` "the theorem", and the
name-existence linter cannot see either the surfaces or the deletion.

### 6. `bennett_reversibility` — PROSE-ONLY — SURVIVED

`PhysProof/Foundations/ReversibleComputation.lean:264-320`. File unchanged since s797.

Disclosure: *"The existential quantifies over ALL `f : ℕ → ℕ`, so it is closed by the
degenerate witness `init := f`, `steps := []` … The genuine target restricts `f` to
computable functions with steps from a Turing-machine simulation
(`Mathlib.Computability.TuringMachine`)."*

Checked: statement binds `∀ (f : ℕ → ℕ)` with no computability constraint ✓; proof is
`exact ⟨ℕ, f, id, fun _ => [], fun _ => List.forall_mem_nil _, fun _ => rfl⟩` — `init := f`,
`steps := []` ✓; `.lake/packages/mathlib/Mathlib/Computability/TuringMachine.lean`
exists (plus a `TuringMachine/` directory) ✓.

Both corrected prose sites still corrected: module header line 39 ("closed with a
degenerate witness; disclosed at the declaration") and the `@dashboard diffRationale`
line 10 ✓. `README.md:90` independently describes it correctly ("proves only a trivial
existential witness"). The only surviving "sorry" association is
`.strategy-index.json` (a generated index keyed on the `.sorry-db` record name) and
`JOURNAL/session-102.md` (a historical journal recording the open→done transition) —
neither is a live claim.

### 7. `SplitProperty` — PROSE-ONLY — SURVIVED

`PhysProof/Physics/QFT/Axioms/HaagKastler.lean:1109-1140`. File unchanged since s797.

Disclosure: *"this structure is inhabited by EVERY `HKTheory`: `embed_compatible` gives
`embed O₂ (inclusion O₁ O₂ h a) = embed O₁ a`, so the bound holds with `C = 1`
identically — for gapless theories too. The field carries none of the Buchholz-Wichmann
content (no compact containment `O₁ ⊂⊂ O₂`, no intermediate type I factor, no
nuclearity)."*

Checked: `LocalAlgebraNet.embed_compatible` (line 270) is exactly the quoted equality ✓,
so `‖embed O₂ (inclusion …)‖ = ‖embed O₁ a‖ ≤ 1 * ‖embed O₁ a‖` with `0 < 1` ✓. The
`split` field quantifies over `(h : O₁ ⊆ O₂)` — plain subset, no compact containment ✓ —
and its conclusion is a bare norm bound with no factor and no nuclear norm ✓. The
replaced "DIFFICULTY: Hard" comment is gone, replaced by the STATUS note ✓.

Flagged, not counted as rot: two other prose sites in the same file (line 174 module
`desc`, line 1065 formalization-status block) still describe `SplitProperty` as
"stated, not derived from clustering" — a strictly weaker characterisation than
"trivially inhabited". Unlike the bennett disclosure, this one did not travel to its
file's sibling prose.

### 8. `solomonoff_dominance` — PROSE-ONLY — SURVIVED

`PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:441-472`. File
unchanged since s797. Every clause checks:

* *"`descriptionLength` is a bare ℕ tied to no program"* — structure field
  `descriptionLength : ℕ` with no relation to `U.eval` ✓.
* *"`dominated_by_prior` IS this conclusion multiplied through by `2^k`"* — field:
  `∀ x, prob x ≤ (2:ℝ) ^ (descriptionLength : ℤ) * solomonoffPrior U x`; conclusion:
  `∃ c > 0, ∀ x, solomonoffPrior U x ≥ c * μ.prob x` with `c := 2 ^ (-k)` ✓.
* *"the body below is algebra (divide by `2^k`)"* — `refine ⟨2 ^ (-k), zpow_pos …⟩` then
  `div_le_iff₀` + `linarith` ✓.
* *"The hard direction — lower semicomputability ⇒ dominance — is unformalized (see the
  structure docstring)"* — the `ComputableMeasure` docstring says verbatim "The HARD
  part — proving that any lower semicomputable μ satisfies this — is computability
  theory that lives outside our formalization" ✓.
* *"Theorem 12 in BornRuleFromBits inherits this status"* — `BornRuleFromBits.lean:259`
  is titled "Theorem 12" and its proof opens with
  `obtain ⟨c, hc, hdom⟩ := solomonoff_dominance U μ` ✓.

### 9. `happy_ryu_takayanagi` — PROSE-ONLY — **ROTTED**

`PhysProof/Foundations/Pregeometry/TensorNetwork.lean:243-266`. File unchanged since s797.

What holds: `HaPPYCode.holographicEntropy` (line 219) is *defined* as
`_minimalCutSize * Real.log code.bondDim` and the proof is `unfold` + `ring` ✓;
`code.isPerfect` is never used ✓; the false inline reason
("follows from perfect tensor property") was deleted ✓.

**What rots it:** the final sentence — *"The genuine Ryu-Takayanagi content — that this
formula equals the entanglement entropy of the boundary state — is proved for perfect
tensors in Pastawski et al. (2015) and enters this file only as the
`IsPerfectHaPPY.placeholder` axiom."* The axiom it names exists, but the file's own
docstring for it (lines 174-186) says what it asserts: *"that every tensor of a
hyperbolic HaPPY network … is a perfect tensor (maximally entangled across any
bipartition of its legs)"*. That is RT's **hypothesis**, not RT's conclusion. Nothing in
the file mentions entanglement entropy in any form, so the RT content does not enter the
file at all — not even axiomatically. A reader following the pointer to check what the
project assumes will find a different proposition than the one the disclosure promises.

Also imprecise (not the rot basis): *"the equality holds for imperfect codes too."*
`HaPPYCode.isPerfect` has a default value supplied by the axiom and `IsPerfectHaPPY` is
`opaque` with no other inhabitant, so "imperfect codes" are not constructible in-type;
the checkable content of the sentence is "isPerfect is not consumed", which is true.

### 10. `neural_simulation_thesis` — PROSE-ONLY — SURVIVED

`PhysProof/Targets/NeuralVerification.lean:1172-1206`. File unchanged since s797.

* *"Hypothesis 2, labeled 'UAT', is `∀ f hf ε hε, ∃ m : ℕ, m > 0` — trivially true
  (`m = 1`, all binders unused)"* ✓ — verified verbatim at 1194-1195, and the s797
  relabel ("A placeholder standing where the UAT belongs") is still in place.
* *"the genuine UAT is `universal_approximation_scalar_unconditional` earlier in this
  file"* ✓ — line 629, earlier than 1185.
* *"The conclusion is hypothesis 3 with binders renamed"* ✓ —
  `∃ prog inp fuel, bfRunOnInput prog inp fuel = some [1]` vs
  `∃ detector encoding fuel, bfRunOnInput detector encoding fuel = some [1]`.
* *"the proof discards hypotheses 1-2"* ✓ —
  `intro _h_itfrombit _h_uat ⟨prog, inp, fuel, hrun⟩; exact ⟨prog, inp, fuel, hrun⟩`.
* *"the axiom-trace comment below (it_from_bit / sorryAx) describes the intended
  dependence, not the proof term"* ✓ — the comment still sits at line 1274 and still
  lists `it_from_bit` and `sorryAx`; the proof term is a pure projection.

Flagged: s797 chose to label the axiom-trace comment false rather than fix or delete it,
so the false text remains 90 lines below the disclosure that annuls it.

### 11. `verified_digital_physics_bootstrap` — PROSE-ONLY — SURVIVED

`PhysProof/Targets/DigitalPhysicsBootstrap.lean:988-1035`. File unchanged since s797.

* *"the conclusion's second conjunct is that hypothesis verbatim"* ✓ — the second
  conjunct is `h_itfrombit`'s statement character-for-character, and the proof closes it
  with `exact h_itfrombit`.
* *"its first conjunct is independently satisfiable (`bfRunOnInput [] [] 0 = some []`)"* ✓ —
  `bfRun prog s 0 = if prog.isEmpty then some s else none` (Interpreter.lean:171), so
  `bfRunOnInput [] [] 0 = some (BFState.initial []).outputBuf = some []`.
* *"`h_sound` … is never used in the proof"* ✓ — the proof uses `h_tc_bf` and
  `h_itfrombit` only.
* *"`h_tc_bf` is trivially satisfiable by the empty program and nowhere mentions
  `Metatheory.typeCheck`"* ✓ — its `env`, `decl`, `fuel` binders are unused in its own
  conclusion, and `typeCheck` appears only in `h_sound`.

### 12a. `weighted_stepFun_L2_convergence` FALSE-AS-STATED record — PROSE-ONLY — **ROTTED**

`PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:1904+`. Given result, not
re-derived: s800 rewrote the record to claim the axiom was "retained, quarantined by
this record" and that the environment tension was "tracked exactly like the ODE pair
(`assert_axiom_cooccurrence_confined` idiom, s788)"; s801 verified no such guard
existed, kernel-checked that the axiom alone entails `False`
(`weighted_stepFun_L2_convergence_general_yields_false`), and measured the blast radius
at 54 carriers against the record's 4. Prose-only at ship (s797). The repair added
`assert_axiom_carriers_confined` (PhysProof.lean:517, 55 entries) — a tripwire acquired
four sessions after ship, which is why this site is classified by its ship-time cohort.

### 12b. `integralBounded_indicatorBdd_tendsto_axiom` JUNK-ENTANGLED — PROSE-ONLY — **ROTTED**

Same file, line 4902-4913, on the `private axiom` at 4915. Disclosure: *"As stated, this
axiom is neither provable nor refutable: `integralBounded` is defined via `limUnder`,
which totalizes a diverging limit to a junk value, so for measurable `f` where the
underlying dyadic approximation diverges the statement constrains the JUNK VALUE of
`limUnder`, not the intended integral. … Until then: keep, consume nothing new from it,
and treat its truth-value as representation-relative. Same class:
`tendsto_product_tfc_axiom` (SpectralTheorem.lean)."*

What holds: `integralBounded` does route through `limUnder` (via
`sesquilinearFormOfBounded` → `pvmIntegralOp` → `pvmIntegralMap`, whose `toFun` is
`limUnder Filter.atTop (fun n => (stepApprox E f n) x)`, line 101) ✓;
`tendsto_product_tfc_axiom` exists at `SpectralTheorem.lean:2905` ✓; and "consume
nothing new" was honoured — no new use of the axiom or its discharged theorem appears in
the diff since s797 ✓.

**What rots it — the admitted defect is weaker than the actual one.**
`integralBounded` (line 3236) is
`have hconv := stepApprox_convergence E f hf_bdd hf_meas; InnerProductSpace.continuousLinearMapOfBilin (sesquilinearFormOfBounded E f hf_bdd hconv)`.
It **carries a convergence certificate**, so the divergent case the disclosure describes
is not reachable through the type — the limit is pinned, not junk. What pins it is
`stepApprox_convergence`, and the file states its provenance twelve hundred lines
earlier (line 3229): *"The measurable-f convergence (`stepApprox_convergence`) routes
through the `weighted_stepFun_L2_convergence` axiom."* That axiom is the one s800/s801
kernel-checked as FALSE at exactly the measurable-`f` grade, and both
`PhysProof.ProjectionValuedMeasure.integralBounded` and
`PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto` appear by name
in the s801 carriers guard (`PhysProof.lean:541, 551`). So the real status of this axiom
is not "representation-relative because `limUnder` totalises" but "its subject term is
well-defined only via a certificate that has been refuted" — a strictly worse defect,
which is criterion 3.

Second, independent falsity: *"neither provable nor refutable"*. In the live environment
`weighted_stepFun_L2_convergence` instantiated at `H = ℂ` entails `False` (s801,
kernel-checked), so every proposition in that environment — including this axiom — is
provable. The same file's other disclosure now says so in as many words; this one still
says the opposite.

Also collateral, in the paragraph directly above the marking (pre-s797 prose, left
standing): *"the PhysProof `weighted_stepFun_L2_convergence` axiom covers the scalar
reduction only for continuous `f`."* The axiom's binder is `hf_meas : Measurable f` — it
is stated at the measurable grade, which is precisely where it is false.

---

## Ledger update recommended

```json
{"id": "pexp-797-01", "status": "measured", "measured_session": 801,
 "value": <tripwire_rot_rate 0.333>, "verdict": "inconclusive",
 "note": "s801: partition measured 3 tripwire / 10 prose-only (NOT the ledger's 5/7, which was over a different twelve — it counted the millennium reclass and ODE retags and omitted proton_decay, the quantumDiscord def, and both PVMIntegration markings). Strict grading: tripwire 1/3 = 33%, prose-only 3/10 = 30% — FALSIFIER FIRED, cohorts indistinguishable. Lenient grading (hard errors only): 0% vs 20%, falsifier does not fire. Verdict is decided by grading threshold, not data. Confound: 9 of 11 s797 files are byte-identical to HEAD; both lenient-band rot events sit in the single file edited at a disclosure site. Two of four strict-band rot events were false at ship (proton_decay's sibling-completeness clause was refuted in s797's own verification file). Mechanism finding: the tripwire cohort's .sorry-db vacuous tags survived a rescan, but carry no DISCLOSURE_TAG, so classify-proof-kind.py lists both s797 disclosures under vacuous_undisclosed and meta-review's honest_count_health FAILS naming exactly the two declarations s797 disclosed."}
```

The design lesson is orthogonal to the hypothesis: a tripwire that persists a *label*
is not a tripwire that *fires when the claim goes false*. Of the three tripwire-backed
disclosures, two persist labels (nothing would fail if the theorem were strengthened)
and one is a structural deletion whose downstream references no linter can check. The
one mechanism in the tree that does fail on this material — `honest_count_health` — is
failing *because* the disclosures exist, which is the inverse of the intended signal.
