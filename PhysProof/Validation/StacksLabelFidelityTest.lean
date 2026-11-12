/- @dashboard
id: stacks_label_fidelity_test
label: Stacks Label Fidelity (a third corpus)
phase: 10
difficulty: easy
blocks:
blockedBy: vericoding_test
witness_level: intended
domain: metamathematics
desc: A two-pass review of 32 hash-sampled tag labels in Axiom Math's Lean formalization of the Stacks Project (AxiomMath/Stacks at commit 5ed82d14), recorded as exact-count Measurements. In the unreviewed tier (StacksFrontier) both review passes found that 5 of 24 sampled labels claim more of their Stacks tag than the declaration proves; one pass found a sixth. In the human-reviewed tier (StacksCore) neither pass found any among 8. Also records the two tiers' line counts (37,374 reviewed against 18,018,675 unreviewed). Eight Measurement records, one Cohen-kappa def, twelve theorems (one of them a Popper-form falsifier) and one TestablePrediction. Zero sorrys, zero axioms.
relevance: VericodingTest.lean sets two corpora side by side for the claim that a kernel checks a proof against a specification and never the specification against intent. This file adds a third corpus of a different kind and scale. Its quantity is a label defect, not a failed proof. Every sampled statement was judged sound mathematics; what failed, where it failed, was the tag's claim about how much of the source the statement covers. The reviewers are AI agents, not mathematicians, and nothing here was compiled, so "kernel-accepted" is Axiom Math's own claim about its library.
diffRationale: Eight Measurement records in the ProofEconomyTest self-measurement idiom (the instrument is PhysProof's own review, so there is no DOI), arithmetic theorems with two-sided brackets, an inter-reviewer agreement computation, a TestablePrediction that reuses VericodingTest's 5 to 50 percent band, and a Popper-form falsifier. All proofs are norm_num on recorded literals.
ref: AxiomMath/Stacks, commit 5ed82d14634e8d9576bb844c7bd4e3da66d450e7 (2026-11-06); The Stacks Project, commit a5811b23a9bfc23256ca49035d7e121533dd6f29; PhysProof review evidence in META/claude-stacks-label-fidelity-2026-11-12 and META/claude-project/stacks-integration-independent-2026-11-07
url: https://github.com/AxiomMath/Stacks
links:
  - AxiomMath/Stacks (Lean formalization of the Stacks Project) | https://github.com/AxiomMath/Stacks | code
  - The Stacks Project | https://stacks.math.columbia.edu | doc
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Validation as Proof (methodology paper) | https://physproof.thisness.us/validation-as-proof | paper
-/

/- @experiment
- name: stacksFidelity_core_lines
  display_name: "AxiomMath/Stacks — lines of Lean in the human-reviewed tier (StacksCore)"
  lean_def: stacksFidelity_core_lines
  value: 37374
  uncertainty: 0
  unit: "count"
  theory_bound: "[37306, 37538]"
  theory_bound_name: "stacksFidelity_unreviewed_to_reviewed_line_ratio (the unreviewed tier has between 480 and 483 times as many lines)"
  pass: true
  reference: "AxiomMath/Stacks at commit 5ed82d14634e8d9576bb844c7bd4e3da66d450e7; newline count over StacksCore/**/*.lean, PhysProof measurement 2026-11-12"
  doi: ""
  year: 2026
  lab: "PhysProof (measurement of AxiomMath/Stacks)"
  witness_level: intended
- name: stacksFidelity_frontier_lines
  display_name: "AxiomMath/Stacks — lines of Lean in the unreviewed tier (StacksFrontier)"
  lean_def: stacksFidelity_frontier_lines
  value: 18018675
  uncertainty: 0
  unit: "count"
  theory_bound: "[17939521, 18051641]"
  theory_bound_name: "stacksFidelity_unreviewed_to_reviewed_line_ratio (between 480 and 483 times the reviewed tier's 37,374 lines)"
  pass: true
  reference: "AxiomMath/Stacks at commit 5ed82d14634e8d9576bb844c7bd4e3da66d450e7; newline count over StacksFrontier/**/*.lean, PhysProof measurement 2026-11-12"
  doi: ""
  year: 2026
  lab: "PhysProof (measurement of AxiomMath/Stacks)"
  witness_level: intended
- name: stacksFidelity_sample_total
  display_name: "Stacks label review — sampled tagged declarations, both tiers"
  lean_def: stacksFidelity_sample_total
  value: 32
  uncertainty: 0
  unit: "count"
  theory_bound: "[32, 32]"
  theory_bound_name: "stacksFidelity_sample_partition (24 + 8 = 32)"
  pass: true
  reference: "PhysProof hash-ordered sample of tagged theorem and lemma rows, AxiomMath/Stacks at 5ed82d14, drawn 2026-11-07"
  doi: ""
  year: 2026
  lab: "PhysProof (two-pass agent review of AxiomMath/Stacks)"
  witness_level: intended
- name: stacksFidelity_frontier_sample
  display_name: "Stacks label review — sampled declarations in the unreviewed tier"
  lean_def: stacksFidelity_frontier_sample
  value: 24
  uncertainty: 0
  unit: "count"
  theory_bound: "[24, 24]"
  theory_bound_name: "stacksFidelity_sample_partition (24 + 8 = 32)"
  pass: true
  reference: "PhysProof hash-ordered sample, first 24 distinct StacksFrontier tags, AxiomMath/Stacks at 5ed82d14, drawn 2026-11-07"
  doi: ""
  year: 2026
  lab: "PhysProof (two-pass agent review of AxiomMath/Stacks)"
  witness_level: intended
- name: stacksFidelity_core_sample
  display_name: "Stacks label review — sampled declarations in the human-reviewed tier"
  lean_def: stacksFidelity_core_sample
  value: 8
  uncertainty: 0
  unit: "count"
  theory_bound: "[8, 8]"
  theory_bound_name: "stacksFidelity_sample_partition (24 + 8 = 32)"
  pass: true
  reference: "PhysProof hash-ordered sample, first 8 distinct StacksCore tags, AxiomMath/Stacks at 5ed82d14, drawn 2026-11-07"
  doi: ""
  year: 2026
  lab: "PhysProof (two-pass agent review of AxiomMath/Stacks)"
  witness_level: intended
- name: stacksFidelity_frontier_overstated_agreed
  display_name: "Stacks unreviewed tier — labels both review passes judged to overstate their scope"
  lean_def: stacksFidelity_frontier_overstated_agreed
  value: 5
  uncertainty: 0
  unit: "count"
  theory_bound: "[2, 12]"
  theory_bound_name: "stacksFidelity_label_overstatement_consistent: a minority but not negligible, 5 to 50 percent of the 24 sampled labels"
  pass: true
  reference: "PhysProof two-pass agent review (2026-11-07 and 2026-11-12) of AxiomMath/Stacks at 5ed82d14 against the Stacks Project at a5811b23; META/claude-stacks-label-fidelity-2026-11-12/two-pass-summary.json"
  doi: ""
  year: 2026
  lab: "PhysProof (two-pass agent review of AxiomMath/Stacks)"
  witness_level: intended
- name: stacksFidelity_frontier_overstated_either
  display_name: "Stacks unreviewed tier — labels at least one review pass judged to overstate their scope"
  lean_def: stacksFidelity_frontier_overstated_either
  value: 6
  uncertainty: 0
  unit: "count"
  theory_bound: "[2, 12]"
  theory_bound_name: "stacksFidelity_either_in_band: the same 5 to 50 percent band"
  pass: true
  reference: "PhysProof two-pass agent review (2026-11-07 and 2026-11-12) of AxiomMath/Stacks at 5ed82d14 against the Stacks Project at a5811b23; META/claude-stacks-label-fidelity-2026-11-12/two-pass-summary.json"
  doi: ""
  year: 2026
  lab: "PhysProof (two-pass agent review of AxiomMath/Stacks)"
  witness_level: intended
- name: stacksFidelity_core_overstated_either
  display_name: "Stacks human-reviewed tier — labels at least one review pass judged to overstate their scope"
  lean_def: stacksFidelity_core_overstated_either
  value: 0
  uncertainty: 0
  unit: "count"
  theory_bound: "[0, 4]"
  theory_bound_name: "stacksFidelity_core_below_frontier (0 of 8 against 5 of 24; too few items to call the tiers different)"
  pass: true
  reference: "PhysProof two-pass agent review (2026-11-07 and 2026-11-12) of AxiomMath/Stacks at 5ed82d14 against the Stacks Project at a5811b23; META/claude-stacks-label-fidelity-2026-11-12/two-pass-summary.json"
  doi: ""
  year: 2026
  lab: "PhysProof (two-pass agent review of AxiomMath/Stacks)"
  witness_level: intended
-/

/- NARRATIVE
This module records what PhysProof measured when it read a sample of Axiom
Math's Lean formalization of the Stacks Project against the Stacks Project's
own text. That library attaches a tag to each declaration, such as
`@[stacks 00DS]`, optionally with a comment saying which part of the tag the
declaration covers. Its contribution guide states the rule: if a declaration
covers only part of a tag, the attribute's comment says which part. The
question measured here is how often a label, read alone, claims more than its
declaration proves.

The sample is 32 tagged theorem and lemma rows drawn in a fixed hash order: 24
from the unreviewed tier (StacksFrontier, written by AI agents) and 8 from the
human-reviewed tier (StacksCore). Two review passes read each one. The first
pass (2026-11-07) compared the Lean statement with the live Stacks Project
page; its verdicts were mapped to the one rule afterwards. The second pass
(2026-11-12) was blind to the first, applied the rule directly, and read the
Stacks Project text at the commit the library pins. On the unreviewed tier the
passes agree on 23 of 24 items. Both judge five labels to overstate their
scope (tags 0C65, 057U, 05PR, 00M4, 01DR); the second pass adds a sixth
(0E2M), whose label is narrow but omits a hypothesis. On the reviewed tier
neither pass flags any of the eight.

Three limits belong next to the numbers. The reviewers are AI agents of one
model family, and no mathematician checked a single item. Both passes read the
same 32 items, so their agreement measures reviewer reliability and says
nothing about sampling error: with 5 of 24 the 95 percent Wilson interval for
the tier-wide rate runs from about 9 to about 40 percent. And nothing was
compiled, so the statement that these declarations are kernel-accepted is Axiom
Math's own.

The quantity is also not the one VericodingTest measures. There, a spec-level
failure is a closure that does not establish its intended claim. Here every
sampled statement was judged sound; the defect is in the label's claim of
coverage. The module therefore keeps the three corpora in three separate
conjuncts and says in `stacksFidelityAnchoringScope` what is not claimed.

One further observation is recorded in the evidence and not counted here. The
second pass also judged how much mathematics each statement carries, and
called 5 of the 24 unreviewed-tier statements and 1 of the 8 reviewed-tier
statements bookkeeping or near-circular: a component formula that unfolds a
definition, or a theorem whose hypothesis is equivalent to its conclusion. Such
lemmas are ordinary library content, and only one pass made this judgment, so
no Measurement is built on it.
-/

/- PLAIN
Picture a library whose books each carry a spine label naming the chapter of a famous reference work that the book reproduces. A machine has checked that every sentence inside every book is true, but nobody checked the spines. Two readers each pulled the same 24 books from the unsorted wing and 8 from the curated wing and compared spine to contents. In 5 of the 24 unsorted books both readers found a spine promising more than the book holds, say a whole chapter where the book has one section, and one reader counted a sixth. Neither found a mislabelled spine among the 8 curated books. Every sentence in every book was still fine.
confidence: 80
breaks: A spine either matches or it does not, while a tag label carries a free-text comment, and the disputed sixth book turns on whether "see the docstring" counts as saying what is missing. The two readers are AI agents rather than librarians, they read the same books so their agreement says nothing about the books left on the shelf, and "the machine checked every sentence" is the publisher's claim, which was not re-run here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <text x="8" y="14" font-size="5.5" fill="var(--text2)" stroke="none">unsorted wing · 24 sampled</text>
  <rect x="8" y="18" width="47.5" height="11" stroke="var(--green)" fill="none"/>
  <rect x="55.5" y="18" width="2.6" height="11" stroke="var(--amber)" fill="var(--amber)"/>
  <rect x="58.1" y="18" width="13.2" height="11" stroke="var(--red)" fill="var(--red)"/>
  <text x="8" y="43" font-size="5.5" fill="var(--text2)" stroke="none">curated wing · 8 sampled</text>
  <rect x="8" y="47" width="21.1" height="11" stroke="var(--green)" fill="none"/>
  <text x="72" y="70" font-size="5.5" fill="var(--text3)" stroke="none" text-anchor="end">5 agreed + 1 disputed of 24 · 0 of 8</text>
</svg>
-/

/- REFERENCES
PAPER: Lau, K., Nugent, B., Swaminathan, A. A., Xie, Y. — "Stacks: a Lean 4 formalization of the Stacks Project" (2026)
  url: https://github.com/AxiomMath/Stacks
  cited_by: stacksFidelity_core_lines, stacksFidelity_frontier_lines, stacksFidelity_frontier_overstated_agreed, stacksFidelityAnchoringScope
  "The library under review, read at commit 5ed82d14634e8d9576bb844c7bd4e3da66d450e7. Its formalization.yaml names these four as authors and maintainers, describes StacksCore as human-reviewed and StacksFrontier as not yet reviewed, and rates its own review status as self-assessed."

PAPER: The Stacks project authors — "The Stacks Project" (2026)
  url: https://stacks.math.columbia.edu
  cited_by: stacksFidelity_frontier_overstated_agreed, stacksFidelity_frontier_overstated_either, stacksFidelity_core_overstated_either
  "The source text the tags point to, read at commit a5811b23a9bfc23256ca49035d7e121533dd6f29, the commit the Lean library says its statements were taken from."

PAPER: Bursuc, S., Ehrenborg, T., Lin, S., Astefanoaei, I., Chiosa, I., Kukovec, J., Singh, N., Butterley, T., Bizid, M., Dougherty, Q., Zhao, S., Tan, T., Tegmark, M. — "A benchmark for vericoding: formally verified program synthesis" (2025)
  url: https://arxiv.org/abs/2509.22908
  doi: 10.48550/arXiv.2509.22908
  cited_by: stacksFidelity_three_corpora_above_fifteen_percent
  "The second corpus of VericodingTest.lean: a manual audit of successful outputs, 9 percent weak specifications and 15 percent poor translations."
-/

import PhysProof.Validation.VericodingTest
import PhysProof.Util.AssertPureKernel

/-!
# PhysProof.Validation.StacksLabelFidelityTest

A third corpus beside the two in `VericodingTest.lean`: a two-pass review of
tag labels in Axiom Math's Lean formalization of the Stacks Project.

## Units

Every number is a count of lines or of sampled declarations, or a ratio of two
such counts. All are dimensionless.

## The instrument

The counts of overstated labels are readings of an instrument, and the
instrument is PhysProof's own: two review passes by AI agents, each comparing a
Lean declaration and its `@[stacks]` attribute with the Stacks Project's text.
The records follow the `ProofEconomyTest.lean` self-measurement idiom
(`doi := ""`, a `source` naming the instrument, the commits and the dates). An
exact count of verdicts has zero uncertainty as a count. It is not ground
truth about the library: a third review can change it, and that re-review is
its falsifier.

## The rule both passes were scored by

A label is the `@[stacks TAG "comment"]` attribute alone, without the
docstring. It overstates when, read alone, it claims more of the tag than the
declaration proves: a bare tag on a part or a special case, a comment naming
more clauses than are proved, or a comment that omits a real restriction. This
is the library's own convention, from its contribution guide.

## What is not here

No Stacks code is imported, and no Stacks text is reproduced. The evidence
directories hold the sample, both passes' verdicts with file and line
references, the prompts, and the locations and hashes of the source passages.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof

/-! ## A. Size of the two tiers -/

/-- **StacksCore, lines of Lean: 37,374.** Newline count over
    `StacksCore/**/*.lean` in AxiomMath/Stacks at commit 5ed82d14 (445 files),
    measured 2026-11-12 with the command recorded in
    `META/claude-stacks-label-fidelity-2026-11-12/stacks-tier-sizes.txt`.
    StacksCore is the tier its maintainers describe as human-reviewed. Exact
    count, so the uncertainty is zero. -/
def stacksFidelity_core_lines : Measurement where
  experimentName := "AxiomMath/Stacks StacksCore, lines of Lean"
  source := "AxiomMath/Stacks at commit 5ed82d14634e8d9576bb844c7bd4e3da66d450e7; newline count over StacksCore/**/*.lean, PhysProof measurement 2026-11-12"
  doi := ""
  year := 2026
  value := 37374
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **StacksFrontier, lines of Lean: 18,018,675.** Newline count over
    `StacksFrontier/**/*.lean` at the same commit (62,527 files), same command.
    StacksFrontier is the tier written by AI agents and not yet reviewed. Exact
    count, so the uncertainty is zero. -/
def stacksFidelity_frontier_lines : Measurement where
  experimentName := "AxiomMath/Stacks StacksFrontier, lines of Lean"
  source := "AxiomMath/Stacks at commit 5ed82d14634e8d9576bb844c7bd4e3da66d450e7; newline count over StacksFrontier/**/*.lean, PhysProof measurement 2026-11-12"
  doi := ""
  year := 2026
  value := 18018675
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The unreviewed tier has between 480 and 483 times the reviewed tier's
    lines.** 480 · 37,374 = 17,939,520 < 18,018,675 < 18,051,642 = 483 · 37,374.
    Two-sided, so a mistranscription of either record breaks it. -/
theorem stacksFidelity_unreviewed_to_reviewed_line_ratio :
    480 * stacksFidelity_core_lines.value < stacksFidelity_frontier_lines.value ∧
    stacksFidelity_frontier_lines.value < 483 * stacksFidelity_core_lines.value := by
  constructor <;> norm_num [stacksFidelity_core_lines, stacksFidelity_frontier_lines]

/-- **The reviewed tier is between 1/500 and 1/400 of the library's lines.**
    37,374 / 18,056,049 is about 0.207 percent. This is a statement about lines
    of Lean, not about tags or results: a line count is a crude measure of how
    much has been reviewed. -/
theorem stacksFidelity_reviewed_line_share_bracket :
    (1 : ℚ) / 500 <
        stacksFidelity_core_lines.value /
          (stacksFidelity_core_lines.value + stacksFidelity_frontier_lines.value) ∧
    stacksFidelity_core_lines.value /
          (stacksFidelity_core_lines.value + stacksFidelity_frontier_lines.value) <
        1 / 400 := by
  constructor <;> norm_num [stacksFidelity_core_lines, stacksFidelity_frontier_lines]

/-! ## B. The sample -/

/-- **Sampled declarations, both tiers: 32.** Tagged theorem and lemma rows of
    AxiomMath/Stacks at 5ed82d14, ordered by
    `sha256("physproof-2026-11-07|" + tag + "|" + declaration)`; the sampler and
    the sample are in
    `META/claude-project/stacks-integration-independent-2026-11-07/`. Tagged
    definitions, instances and `add_to_stacks` registrations are not in the
    frame. Exact count, so the uncertainty is zero. -/
def stacksFidelity_sample_total : Measurement where
  experimentName := "Stacks label review, sampled declarations, both tiers"
  source := "PhysProof hash-ordered sample of tagged theorem and lemma rows, AxiomMath/Stacks at 5ed82d14, drawn 2026-11-07"
  doi := ""
  year := 2026
  value := 32
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Sampled declarations in the unreviewed tier: 24.** The first 24 distinct
    StacksFrontier tags in the hash order. Exact count. -/
def stacksFidelity_frontier_sample : Measurement where
  experimentName := "Stacks label review, sampled declarations, StacksFrontier"
  source := "PhysProof hash-ordered sample, first 24 distinct StacksFrontier tags, AxiomMath/Stacks at 5ed82d14, drawn 2026-11-07"
  doi := ""
  year := 2026
  value := 24
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Sampled declarations in the human-reviewed tier: 8.** The first 8
    distinct StacksCore tags in the hash order. Exact count. -/
def stacksFidelity_core_sample : Measurement where
  experimentName := "Stacks label review, sampled declarations, StacksCore"
  source := "PhysProof hash-ordered sample, first 8 distinct StacksCore tags, AxiomMath/Stacks at 5ed82d14, drawn 2026-11-07"
  doi := ""
  year := 2026
  value := 8
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The two tier samples sum to the total.** 24 + 8 = 32. A cross-check on
    the three records. -/
theorem stacksFidelity_sample_partition :
    stacksFidelity_frontier_sample.value + stacksFidelity_core_sample.value =
      stacksFidelity_sample_total.value := by
  norm_num [stacksFidelity_frontier_sample, stacksFidelity_core_sample,
    stacksFidelity_sample_total]

/-! ## C. The two review passes -/

/-- **Unreviewed tier, labels both passes judged to overstate their scope: 5.**
    Tags 0C65, 057U, 05PR, 00M4 and 01DR. In each the restriction is stated in
    a docstring or module note and missing from the attribute, which is the
    part that `#stacks_tags` and the library's website carry. Both passes
    judged all five statements to be sound mathematics. Pass 1 (2026-11-07)
    read the live Stacks Project pages and its verdicts were mapped to the one
    rule afterwards by the plan's author; pass 2 (2026-11-12) was blind to
    pass 1 and read the text at commit a5811b23. Exact count of verdicts, so
    the uncertainty is zero; it is an instrument reading, not ground truth. -/
def stacksFidelity_frontier_overstated_agreed : Measurement where
  experimentName := "Stacks unreviewed tier, labels overstating scope, both review passes"
  source := "PhysProof two-pass agent review (2026-11-07 and 2026-11-12) of AxiomMath/Stacks at 5ed82d14 against the Stacks Project at a5811b23; META/claude-stacks-label-fidelity-2026-11-12/two-pass-summary.json"
  doi := ""
  year := 2026
  value := 5
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Unreviewed tier, labels at least one pass judged to overstate: 6.** The
    five above and tag 0E2M, flagged by pass 2 only. Its label, "only the
    reduction to invertibility after Ri'_*; see the docstring", is narrow, but
    the theorem also assumes a compatibility hypothesis that the attribute does
    not name. Whether "see the docstring" discloses it is the disagreement.
    No item was flagged by pass 1 alone. Exact count of verdicts. -/
def stacksFidelity_frontier_overstated_either : Measurement where
  experimentName := "Stacks unreviewed tier, labels overstating scope, either review pass"
  source := "PhysProof two-pass agent review (2026-11-07 and 2026-11-12) of AxiomMath/Stacks at 5ed82d14 against the Stacks Project at a5811b23; META/claude-stacks-label-fidelity-2026-11-12/two-pass-summary.json"
  doi := ""
  year := 2026
  value := 6
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Human-reviewed tier, labels at least one pass judged to overstate: 0.**
    Neither pass flagged any of the eight StacksCore items. Exact count of
    verdicts. Zero of eight does not show the reviewed tier is free of such
    labels: the 95 percent Wilson interval for its rate is 0 to about 32
    percent. -/
def stacksFidelity_core_overstated_either : Measurement where
  experimentName := "Stacks human-reviewed tier, labels overstating scope, either review pass"
  source := "PhysProof two-pass agent review (2026-11-07 and 2026-11-12) of AxiomMath/Stacks at 5ed82d14 against the Stacks Project at a5811b23; META/claude-stacks-label-fidelity-2026-11-12/two-pass-summary.json"
  doi := ""
  year := 2026
  value := 0
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The two passes are nested and differ on one item.** 5 ≤ 6 ≤ 24, and
    6 - 5 = 1: every label pass 1 flagged, pass 2 flagged too, and pass 2
    flagged exactly one more. -/
theorem stacksFidelity_passes_nested :
    stacksFidelity_frontier_overstated_agreed.value ≤
        stacksFidelity_frontier_overstated_either.value ∧
    stacksFidelity_frontier_overstated_either.value ≤
        stacksFidelity_frontier_sample.value ∧
    stacksFidelity_frontier_overstated_either.value -
        stacksFidelity_frontier_overstated_agreed.value = 1 := by
  refine ⟨?_, ?_, ?_⟩ <;>
    norm_num [stacksFidelity_frontier_overstated_agreed,
      stacksFidelity_frontier_overstated_either, stacksFidelity_frontier_sample]

/-- **Agreed overstatement rate in the sample: 5/24, strictly between 20 and 21
    percent.** A statement about these 24 items. The 95 percent Wilson interval
    for the tier-wide rate is about 9 to 40 percent (computed outside Lean, in
    `two-pass-summary.json`), so the sample does not pin the tier's rate. -/
theorem stacksFidelity_agreed_rate_bracket :
    stacksFidelity_frontier_overstated_agreed.value /
        stacksFidelity_frontier_sample.value = 5 / 24 ∧
    (20 : ℚ) / 100 < 5 / 24 ∧ (5 : ℚ) / 24 < 21 / 100 := by
  refine ⟨?_, ?_, ?_⟩ <;>
    norm_num [stacksFidelity_frontier_overstated_agreed, stacksFidelity_frontier_sample]

/-- **Either-pass overstatement rate in the sample: exactly one quarter.**
    6/24 = 1/4. -/
theorem stacksFidelity_either_rate :
    stacksFidelity_frontier_overstated_either.value /
        stacksFidelity_frontier_sample.value = 1 / 4 := by
  norm_num [stacksFidelity_frontier_overstated_either, stacksFidelity_frontier_sample]

/-- **The reviewed-tier sample shows fewer overstated labels than the
    unreviewed-tier sample.** 0 < 5. Recorded as a comparison of two small
    samples and nothing more: 0 of 8 against 5 of 24 is not a significant
    difference, and this theorem does not say the tiers differ. -/
theorem stacksFidelity_core_below_frontier :
    stacksFidelity_core_overstated_either.value <
      stacksFidelity_frontier_overstated_agreed.value := by
  norm_num [stacksFidelity_core_overstated_either, stacksFidelity_frontier_overstated_agreed]

/-! ## D. How well the two passes agree -/

/-- **Cohen's kappa for two raters and a yes/no verdict**, from the four cells
    of the agreement table: `both` items flagged by both raters, `onlyA` and
    `onlyB` by one rater alone, `neither` by none. With `n` the total, the
    observed agreement is `(both + neither) / n` and the agreement expected by
    chance is `((both + onlyA)(both + onlyB) + (neither + onlyB)(neither +
    onlyA)) / n²`; kappa is the excess of the first over the second as a share
    of the largest possible excess. -/
def stacksFidelity_cohenKappa (both onlyA onlyB neither : ℚ) : ℚ :=
  let n := both + onlyA + onlyB + neither
  let observed := (both + neither) / n
  let chance :=
    ((both + onlyA) * (both + onlyB) + (neither + onlyB) * (neither + onlyA)) / (n * n)
  (observed - chance) / (1 - chance)

/-- **On the unreviewed tier the passes agree on 23 of 24 items, with Cohen's
    kappa 15/17, above 0.88.** The table is 5 flagged by both, 0 by pass 1
    alone, 1 by pass 2 alone (6 - 5) and 18 by neither (24 - 6). High agreement
    between two passes of one model family shows the rule can be applied
    consistently. It does not show the verdicts are right. -/
theorem stacksFidelity_reviewer_agreement :
    stacksFidelity_cohenKappa stacksFidelity_frontier_overstated_agreed.value 0
        (stacksFidelity_frontier_overstated_either.value -
          stacksFidelity_frontier_overstated_agreed.value)
        (stacksFidelity_frontier_sample.value -
          stacksFidelity_frontier_overstated_either.value) = 15 / 17 ∧
    (88 : ℚ) / 100 < 15 / 17 := by
  constructor <;>
    norm_num [stacksFidelity_cohenKappa, stacksFidelity_frontier_overstated_agreed,
      stacksFidelity_frontier_overstated_either, stacksFidelity_frontier_sample]

/-! ## E. The testable prediction -/

/-- Phantom label for the label-overstatement prediction. -/
inductive StacksLabelOverstatementExperiment : Type

/-- **Label overstatement in the unreviewed tier is a minority but not
    negligible.** The band is the one `VericodingTest.lean` fixed in September
    2026 for PhysProof's own spec-level failures, 5 to 50 percent, applied to
    24 items: at least 2 (since 1/24 is under 5 percent) and at most 12. The
    measured agreed count is 5.

    Two cautions. The datum was known when this instance was written, so it
    records a comparison with a band chosen earlier for another corpus, not a
    blind prediction. And the band is violable in both directions by
    re-review: a third pass that upholds at most one of the five refutes "not
    negligible" for this sample, and one that finds thirteen refutes "a
    minority". -/
noncomputable instance : TestablePrediction StacksLabelOverstatementExperiment where
  theoreticalBound := Set.Icc 2 12
  measurement := stacksFidelity_frontier_overstated_agreed

/-- The agreed count lies in the minority-but-not-negligible band. -/
theorem stacksFidelity_label_overstatement_consistent :
    TestablePrediction.isConsistent (alpha := StacksLabelOverstatementExperiment) := by
  change stacksFidelity_frontier_overstated_agreed.consistentWith (Set.Icc 2 12)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [stacksFidelity_frontier_overstated_agreed] <;> norm_num

/-- The either-pass count lies in the same band, so the one disputed item does
    not decide the comparison. -/
theorem stacksFidelity_either_in_band :
    stacksFidelity_frontier_overstated_either.consistentWith (Set.Icc 2 12) := by
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [stacksFidelity_frontier_overstated_either] <;> norm_num

/-! ## F. The falsifier and the three corpora -/

/-- **Popper's form.** Any theory `T` implying that no sampled label in the
    unreviewed tier overstates its scope, which is the reading "a tag on a
    kernel-checked declaration means the declaration proves the tag", is
    refuted by the count: both passes found five. The hypothesis `hT` is all a
    proponent of `T` supplies.

    The falsifier in the other direction is a further review. If one overturns
    all five verdicts, the record must be re-recorded as 0, this proof stops
    going through, and the build breaks. -/
theorem stacksFidelity_falsifies_label_means_scope (T : Prop)
    (hT : T → stacksFidelity_frontier_overstated_agreed.value = 0) : ¬ T :=
  fun t => absurd (hT t) (by norm_num [stacksFidelity_frontier_overstated_agreed])

/-- **Three corpora, three different quantities, each above 15 percent.**

    1. PhysProof at commit 2a36cb2d5: 123 of 680 kernel-accepted closures that
       its own instrument classifies as not establishing their intended claim.
    2. The vericoding success audit (Bursuc et al., arXiv:2509.22908): 9 percent
       weak specifications plus 15 percent poor translations.
    3. This file: 5 of 24 sampled labels in the unreviewed tier of AxiomMath/
       Stacks that two review passes judged to claim more than is proved.

    The threshold is the one `spec_failure_is_not_negligible` already uses. The
    three are not the same quantity and the theorem does not add them or
    compare them. The third is a label defect on statements both passes judged
    sound; it is a claim of coverage that outruns the proof, not a proof that
    fails its specification. It is also a statement about a sample of 24: the
    interval for the tier-wide rate reaches down to about 9 percent. -/
theorem stacksFidelity_three_corpora_above_fifteen_percent :
    (15 : ℚ) / 100 < physproofSpecFailures / physproofKernelAccepted ∧
    (15 : ℚ) / 100 < vericoding_weak_spec_share + vericoding_poor_translation_share ∧
    (15 : ℚ) / 100 <
      stacksFidelity_frontier_overstated_agreed.value / stacksFidelity_frontier_sample.value := by
  refine ⟨?_, ?_, ?_⟩ <;>
    norm_num [physproofSpecFailures, physproofKernelAccepted, vericoding_weak_spec_share,
      vericoding_poor_translation_share, stacksFidelity_frontier_overstated_agreed,
      stacksFidelity_frontier_sample]

/-! ## G. What the measurements do not license -/

/-- **What is measured, and what is not claimed.** Prose the dashboard can
    display, recorded as a `def` so that it travels with the numbers. -/
def stacksFidelityAnchoringScope : List String :=
  [ "MEASURED: line counts of the two tiers of AxiomMath/Stacks at commit 5ed82d14; a hash-ordered sample of 32 tagged theorem and lemma rows; and two review passes' verdicts on whether each label, read alone, claims more of its Stacks tag than the declaration proves (5 of 24 agreed and 1 disputed in the unreviewed tier, 0 of 8 in the reviewed tier)."
  , "LIMITS: the reviewers are AI agents of one model family and no mathematician checked an item; both passes read the same items, so their agreement is not a sampling interval; tagged definitions and add_to_stacks registrations were not sampled; nothing was compiled, so kernel acceptance is Axiom Math's claim."
  , "NOT CLAIMED: that any sampled statement is false (both passes judged all 32 sound); that the reviewed and unreviewed tiers differ (0 of 8 against 5 of 24 is not significant); that label overstatement is the same quantity as the spec-level failure of VericodingTest.lean; that the tier-wide rate exceeds 15 percent; or that any theorem in PhysProof depends on a Stacks declaration." ]

assert_pure_kernel stacksFidelity_unreviewed_to_reviewed_line_ratio
assert_pure_kernel stacksFidelity_reviewed_line_share_bracket
assert_pure_kernel stacksFidelity_sample_partition
assert_pure_kernel stacksFidelity_passes_nested
assert_pure_kernel stacksFidelity_agreed_rate_bracket
assert_pure_kernel stacksFidelity_either_rate
assert_pure_kernel stacksFidelity_core_below_frontier
assert_pure_kernel stacksFidelity_reviewer_agreement
assert_pure_kernel stacksFidelity_label_overstatement_consistent
assert_pure_kernel stacksFidelity_either_in_band
assert_pure_kernel stacksFidelity_falsifies_label_means_scope
assert_pure_kernel stacksFidelity_three_corpora_above_fifteen_percent

end PhysProof
