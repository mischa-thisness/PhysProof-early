/- @dashboard
id: red_blue_team
label: Red Team / Blue Team (weakest link and additive review)
phase: 10
difficulty: easy
blocks: tao_math2_compiled
blockedBy: proof_pipeline
witness_level: intended
domain: metamathematics
desc: Terence Tao's red-team/blue-team argument (Mastodon, 2025-07-25; summarized in Part III of his AI-views page) as set algebra. A blue team's vulnerabilities are the union of its members' vulnerabilities, so the system is secure iff every member is (the weakest link); a red team's findings are the union of its members' findings, so contributions add. In this representation the two teams use the same union (the weakest-link iff and additivity hold for both), and the residual (vulnerabilities not found) is monotone in the blue team and antitone in the red team. That is one formal reading of Tao's "mathematicians would call them 'dual'"; the theorem uses only the monotonicity of the two aggregators, not weakest-link or additivity, and a De Morgan reading (blue-team strength is a meet, red findings a join) is equally available and also proved. Adding a blue member leaves the residual unchanged iff the red team finds every flaw it adds beyond those already present. Tao's rule that "'blue team' AI use should only be permitted up to the capability of one's 'red team' to catch and correct any errors generated" is a sufficient condition for that iff: it implies the iff's right side and is stronger than it. It is also necessary for a builder whose flaws are new, but not in general (kernel-checked counter-model). The exact form of the rule is formalized, not his "almost all" form, and a found flaw counts as corrected. In the cost-free set model augmenting the red team never enlarges the residual, while replacing a reliable reviewer with an unreliable one can (kernel-checked witness). A triage model gives one exact reading of "excessive low-quality reports can dilute attention from critical issues" for random-order triage, with 'low-quality' read as false reports and 'critical issues' as true findings: extra false reports lower the expected true findings handled iff the new report total exceeds triage capacity. The parenthesis follows Tao's serious-versus-trivial example, so 'low-quality' may also mean trivial but true. The model has no severity; under the false-report reading extra true reports, trivial or not, never lower the expected true findings handled, and the same iff covers the severity reading only with t reread as the reports of critical issues and f as all other reports (kernel-checked witness at capacity 10 facing 5 true and 5 false reports: 15 trivial true reports raise the first reading's yield from 5 to 8 and lower the critical findings handled from 5 to 2). Tao's condition that unreliable output be effectively filtered or triaged by experienced members is not modelled; only its perfect, cost-free extreme is defined, and it sees no dilution by definition.
relevance: Tao's case for using unreliable tools on the red team rather than the blue team rests on an asymmetry between two teams he says mathematicians would call 'dual'. Writing it down gives one formal reading of that asymmetry (monotone versus antitone dependence of one residual set, beside a De Morgan meet/join reading), shows that his deployment rule is a sufficient condition for an iff (it implies the iff's right side), and turns two of his caveats into checked statements: replacement can hurt (counter-model replace_can_hurt; augmenting cannot in the cost-free model, by construction) and dilution (an iff for random-order triage, under the reading of low-quality as false; the same iff covers a severity reading once t is reread as the critical reports, and the two readings can disagree). His triability condition and his "almost all" tolerance are named as outside the model.
diffRationale: Indexed unions over Set ι; monotonicity by biUnion_subset_biUnion_left, and the order-reversal reading from monotonicity alone; De Morgan by Set.compl_iUnion; the residual-invariance iff by set extensionality, restated through Set.diff_subset_iff; necessity for fresh flaws from disjointness, and a Fin 2 counter-model to necessity in general; a concrete Fin 3 counter-model for replacement; the dilution iff by case analysis on min and division monotonicity; monotonicity in true reports by case analysis on min, with the empty desk separately; the two-readings witness by norm_num; the perfect filter's no-dilution by rfl (it holds by definition), and its comparison with random-order triage by case analysis on min, with the empty desk separately. Zero sorrys, zero axioms. Elementary by design.
ref: Tao, Mastodon thread on red and blue teams (2025-07-25, posts 1/3 and 3/3); Tao, AI-views living summary (Part III "Red team over blue team", updated 2026-10-09); Klowden & Tao, arXiv:2603.26524 §6.2 (cited through the summary, not read)
url: https://mathstodon.xyz/@tao/114915604830689046
links:
  - Math 2.0, Compiled (companion paper) | https://physproof.thisness.us/math-2-0 | paper
  - Tao, red team vs blue team (Mastodon, 2025-07-25) | https://mathstodon.xyz/@tao/114915604830689046 | paper
  - Terence Tao on AI (living summary) | https://teorth.github.io/tao-web/ai-views.html | paper
  - Tao, Math 2.0 (Caltech 2026 slides) | https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-11
-/

/- NARRATIVE
In a July 2025 thread Terence Tao borrowed the cybersecurity distinction
between the blue team, which builds a system, and the red team, which looks for
its vulnerabilities. "The output of a blue team is only as strong as its
weakest link", while "the contributions to a red team can often be additive";
"mathematicians would call them 'dual'". From this he drew a deployment rule
for unreliable contributors, AI included. In post 3/3: "'blue team' AI use
should only be permitted up to the capability of one's 'red team' to catch and
correct any errors generated". Post 1/3 states it with a tolerance: the blue
team "can still accommodate such contributors provided that the red team is
competent enough to catch almost all of the errors that the contributor to the
blue team might make".

The formal content is small. Give each member a set: a builder's
vulnerabilities, a reviewer's findings. A blue team's vulnerabilities are the
union over its members, so the system is secure iff every member is
(`blue_secure_iff`) and one weak member suffices to break it
(`mem_blueVuln_iff`). A red team's findings are the union over its members, so
findings add (`redFound_union`). In this representation the two teams use the
same operation: `blueVuln` and `redFound` are the same function, so the
weakest-link iff and additivity hold for both, and the model does not by itself
tell weakest link from additive. What differs is which side of the residual
each set sits on. One formal reading of Tao's "dual" is the resulting order
reversal: the residual (vulnerabilities the red team did not find) is monotone
in the blue team and antitone in the red team (`red_blue_dual`). That theorem
uses only the monotonicity of the two aggregators (`dual_of_monotone`).
Another reading is equally available in the same model, De Morgan: blue-team
strength, the complement of its vulnerabilities, is the meet of the members'
strengths, while red findings are a join (`blue_strength_eq_biInter`).

Residual-invariance is an iff. Adding a builder `x` leaves the residual
unchanged exactly when the red team finds every flaw `x` adds beyond those the
blue team already had (`blue_insert_residual_eq_iff'`, equivalently
`blue_insert_residual_eq_iff`). Tao's condition, that the red team catch all of
`x`'s errors, is a sufficient condition (`blue_insert_safe_of_covered`): it
implies the iff's right side and is stronger than it. It is also necessary
when `x`'s flaws are new (`blue_insert_residual_eq_iff_of_fresh`), but not in
general: a builder whose uncaught flaw duplicates one already
present changes nothing (`coverage_not_necessary`). What is formalized is the
exact form of 3/3. The set model has no measure on flaws, so it cannot express
"almost all"; it says only that under partial coverage the residual becomes the
old residual together with `x`'s unfound flaws (`residual_insert`). Whether a
small growth is acceptable is Tao's judgement, not the model's. Tao says "catch
and correct"; the model has only catch, and counts a found flaw as corrected.

In the cost-free set model, augmenting a red team never enlarges the residual
(`residual_antitone_red`). This holds by construction: a report, true or false,
costs nothing to process, and a reviewer whose findings are all false changes
nothing (`false_findings_absorbed`). Replacing a reliable reviewer by an
unreliable one can enlarge the residual (`replace_can_hurt`, a three-member
counter-model): the model shows the harm Tao's condition guards against, that
unreliable red-team contributions "only add value if they _augment_ the output
of more reliable members of that team, rather than _replace_ that output".
Tao's own parenthesis, "(But excessive low-quality reports can dilute attention
from critical issues.)", has one exact reading in a second model, with
'low-quality' read as false reports and 'critical issues' as true findings.
With a triage desk of capacity `K` that handles reports in uniformly random
order, adding false reports strictly lowers the expected true findings handled
iff the new report total exceeds `K` (`dilution_iff_triage_binding`), a
capacity cap of the same min form as `Net.saturation` in `Pipeline.lean`. So
once triage capacity binds, augmenting with false reports does hurt.

That reading is narrower than Tao's sentence. The parenthesis follows his
serious-versus-trivial example, a report with "both a serious vulnerability and
a more trivial one", so 'low-quality' may also mean trivial but true reports,
and "critical issues" is a severity notion. The model has no severity. Under the
false-report reading, extra true reports, trivial or not, never lower the
expected true findings handled (`triageYield_mono_true`), so a flood of trivial
true reports counts as yield, not dilution. The same iff covers the severity
reading only if `t` is reread as the reports of critical issues and `f` as all
other reports, true or false; random order then means no skill at telling
critical reports from the rest. The two readings can disagree: at capacity 10,
facing 5 true and 5 false reports, 15 trivial true reports raise the first
reading's yield from 5 to 8, while on the severity reading they lower the
critical findings handled from 5 to 2 (`trivial_reports_two_readings`).

On either reading, random order is triage with no skill at telling the reports
that matter from the rest: the dilution iff describes the case where Tao's
further condition, that unreliable output "can be effectively filtered or
triaged by more experienced red team members", fails. That condition is not
modelled beyond its extreme. A perfect, cost-free filter that always handles
true reports first is defined to handle `min K t` true findings
(`filteredYield`), so it sees no dilution by definition
(`filteredYield_no_dilution`), and random-order triage never does better
(`triageYield_le_filteredYield`). Partial filtering skill is not modelled.

Neither model carries severity; the triage model reaches a severity reading
only through the reread of `t` above. The set model also ignores the cost of
fixing and the false sense of security Tao mentions for a strong component
beside a weak one. These limits, and the ones above, are named in the module
docstring.
-/

/- PLAIN
Think of building a house versus inspecting it. The builders' mistakes pile up: a strong lock on the door does not help if one window is left open, so the house is only as safe as its worst spot. The inspectors' discoveries pile up too, but that is good news: in this simple picture every extra inspector can only find more problems, never fewer. Same piling-up, opposite sign; that is one way to read Tao's word "dual". It is why it is safer to give an unreliable helper an inspector's clipboard than a builder's hammer. A new builder does no harm when the inspectors would catch whatever that builder gets wrong, and if the builder's mistakes are new ones, that is the only way to do no harm. Two warnings come along: swapping a good inspector for a sloppy one can make things worse, and if the inspectors' desk has limited time and reads reports in random order, a flood of false alarms crowds out the real ones.
confidence: 85
breaks: the house picture treats every flaw as equally serious, every found flaw as fixed, and every inspection report as free to read until the desk is full; it cannot say "almost all" of a builder's mistakes, its desk has no skill at spotting false alarms, and real review has severities, partial fixes, and reviewers who influence one another, none of which the set model carries.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M10 40 L 26 26 L 42 40 L 42 62 L 10 62 Z" stroke="var(--blue)"/>
  <rect x="15" y="44" width="8" height="8" stroke="var(--blue)"/>
  <rect x="29" y="44" width="8" height="8" stroke="var(--red)" stroke-dasharray="2 2"/>
  <circle cx="58" cy="34" r="8" stroke="var(--red)"/>
  <path d="M64 40 L 72 48" stroke="var(--red)"/>
  <path d="M52 58 L 58 64 L 70 52" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Tao, Mastodon thread on red and blue teams (2025-07-25), posts 1/3 to 3/3
  url: https://mathstodon.xyz/@tao/114915604830689046
  "The source. 'The output of a blue team is only as strong as its weakest link'; 'the contributions to a red team can often be additive'; 'mathematicians would call them “dual”'; the blue team 'can still accommodate such contributors provided that the red team is competent enough to catch almost all of the errors that the contributor to the blue team might make' (1/3); '“blue team” AI use should only be permitted up to the capability of one's “red team” to catch and correct any errors generated' (3/3); 'excessive low-quality reports can dilute attention from critical issues'; unreliable red team contributions 'only add value if they _augment_ the output of more reliable members of that team, rather than _replace_ that output, and if their output can be effectively filtered or triaged by more experienced red team members'."

PAPER: Tao, "Terence Tao on AI in mathematics (and beyond)", living summary, last updated 2026-10-09
  url: https://teorth.github.io/tao-web/ai-views.html
  "Part III, 'Red team over blue team', citing the thread above and Klowden-Tao §6.2; its summary of the caveats, 'must augment, not replace, reliable members, and be triable', is the page's wording. The page says it was drafted by an AI assistant from Tao's public writing and reviewed by him, so only the thread is quoted here as Tao's words. The rule of thumb in Part II, 'only rely on AI where you are able to red-team its output' (the page's paraphrase), can be read as the sufficient condition `blue_insert_safe_of_covered` with one person as the whole red team."

PAPER: Klowden & Tao, "Mathematical Methods and Human Thought in the Age of AI", arXiv:2603.26524 (2026)
  url: https://arxiv.org/abs/2603.26524
  "§6.2, cited by the summary page for the red-team argument. Not read for this module; cited only through the summary."
-/

import Mathlib.Data.Set.Lattice
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Order.MinMax
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.ProofEconomy.RedBlueTeam

Tao's red-team/blue-team asymmetry (Mastodon, 2025-07-25) as set algebra.
Companion paper: *Math 2.0, Compiled* (`Papers/math-2-0/`, V1.0, `/math-2-0`).

## Main definitions

- `blueVuln vuln B` : the union of the blue members' vulnerabilities
- `redFound finds R` : the union of the red members' findings
- `residual vuln finds B R` : vulnerabilities the red team did not find
- `triageYield K t f` : expected true findings handled by a random-order
  triage of capacity `K` facing `t` true and `f` false reports
- `filteredYield K t f` : true findings handled by a perfect, cost-free filter
  (true reports first), `min K t`

## Main results

| Theorem | Reading |
|---|---|
| `blue_secure_iff`, `mem_blueVuln_iff` | only as strong as the weakest link |
| `redFound_union` | red-team contributions add |
| `red_blue_dual` | residual monotone in blue, antitone in red: one reading of "dual" |
| `dual_of_monotone` | that reading needs only monotone aggregators |
| `blue_strength_eq_biInter` | a De Morgan reading: blue strength is a meet, red findings a join |
| `blue_insert_residual_eq_iff'`, `blue_insert_residual_eq_iff` | a new builder is harmless iff the red team finds every flaw it adds beyond those already present |
| `blue_insert_safe_of_covered` | Tao's rule, exact form: red-team coverage suffices |
| `blue_insert_residual_eq_iff_of_fresh` | for a builder whose flaws are new, coverage is also necessary |
| `coverage_not_necessary` | in general it is not: a duplicated uncaught flaw changes nothing |
| `residual_insert` | under partial coverage the residual gains exactly the builder's unfound flaws |
| `residual_antitone_red`, `false_findings_absorbed` | augmenting never enlarges the residual (cost-free model, by construction) |
| `replace_can_hurt` | replacing a reliable reviewer can |
| `dilution_iff_triage_binding` | with random-order triage, false reports dilute iff the report total exceeds capacity (low-quality read as false; with `t` reread as the critical reports, the severity reading) |
| `triageYield_mono_true` | under the false-report reading, extra true reports, trivial or not, never lower the yield |
| `trivial_reports_two_readings` | the two readings disagree: 15 trivial true reports raise one yield (5 to 8) and lower the other (5 to 2) |
| `filteredYield_no_dilution` | a perfect, cost-free filter sees no dilution (by definition) |
| `triageYield_le_filteredYield` | random-order triage never handles more true findings than the perfect filter |

## Modelling choices, named

- Flaws are unweighted (no severity) and cost nothing to fix. A found flaw
  counts as corrected (the residual subtracts findings), so Tao's "catch and
  correct" is modelled as catch only, and fixing introduces no new flaws.
- A finding is a set membership (no partial credit). There is no measure on
  flaws, so Tao's "almost all" (post 1/3) cannot be expressed; the exact form
  (post 3/3, "any errors") is the one formalized.
- `blueVuln` and `redFound` are the same function. The model represents both
  the weakest-link rule and the additive rule as unions, so it does not by
  itself tell them apart; what differs is which side of the residual each set
  sits on.
- Reports cost nothing to process in the set model: a false finding (one
  outside `blueVuln`) is absorbed for free. This is why augmenting the red
  team never enlarges the residual there.
- A strong component beside a weak one contributes only the weak one's
  vulnerabilities. The model does not carry the false sense of security that,
  Tao says, makes such a system "in fact worse".
- Triage handles reports in uniformly random order, which is no skill at
  telling true reports from false, so its expected yield is
  `min K (t + f) · t / (t + f)`. It has no severity either. Its `t` and `f`
  read Tao's "critical issues" as true findings and his "low-quality reports"
  as false ones; since the parenthesis follows his serious-versus-trivial
  example, 'low-quality' may also mean trivial but true, and that severity
  reading is reached only by rereading `t` as the reports of critical issues and
  `f` as all other reports (`trivial_reports_two_readings` shows the readings
  can disagree). Tao's condition that unreliable output be
  "effectively filtered or triaged by more experienced red team members" is not
  modelled. Only its extreme is: a perfect, cost-free filter (true reports
  always handled first) is defined to handle `min K t` true findings whatever
  `f` is (`filteredYield`), so it sees no dilution by definition
  (`filteredYield_no_dilution`), and random-order triage never handles more
  (`triageYield_le_filteredYield`). Partial filtering skill is not modelled.
-/

namespace PhysProof.ProofEconomy

open Set

variable {ι F : Type*}

/-! ## The two teams -/

/-- The blue team's vulnerabilities: everything any builder in `B` got wrong. -/
def blueVuln (vuln : ι → Set F) (B : Set ι) : Set F := ⋃ i ∈ B, vuln i

/-- The red team's findings: everything any reviewer in `R` found. -/
def redFound (finds : ι → Set F) (R : Set ι) : Set F := ⋃ i ∈ R, finds i

/-- The residual: vulnerabilities of the blue team that the red team missed.
    A flaw the red team finds counts as corrected. -/
def residual (vuln finds : ι → Set F) (B R : Set ι) : Set F :=
  blueVuln vuln B \ redFound finds R

/-- **Only as strong as its weakest link.** A flaw is in the system iff some
    single builder introduced it. -/
theorem mem_blueVuln_iff {vuln : ι → Set F} {B : Set ι} {x : F} :
    x ∈ blueVuln vuln B ↔ ∃ i ∈ B, x ∈ vuln i := by
  simp [blueVuln]

/-- **Secure iff every member is secure.** The same statement holds for
    `redFound` (it is the same function): a red team finds nothing iff every
    member finds nothing. -/
theorem blue_secure_iff {vuln : ι → Set F} {B : Set ι} :
    blueVuln vuln B = ∅ ↔ ∀ i ∈ B, vuln i = ∅ := by
  simp [blueVuln]

/-- **Red-team contributions add.** The same statement holds for `blueVuln`. -/
theorem redFound_union (finds : ι → Set F) (R R' : Set ι) :
    redFound finds (R ∪ R') = redFound finds R ∪ redFound finds R' :=
  Set.biUnion_union R R' finds

/-- Adding builders can only add vulnerabilities. -/
theorem blueVuln_mono (vuln : ι → Set F) : Monotone (blueVuln vuln) :=
  fun _ _ h => Set.biUnion_subset_biUnion_left h

/-- Adding reviewers can only add findings. -/
theorem redFound_mono (finds : ι → Set F) : Monotone (redFound finds) :=
  fun _ _ h => Set.biUnion_subset_biUnion_left h

/-- Adding one builder adds exactly that builder's vulnerabilities. -/
theorem blueVuln_insert (vuln : ι → Set F) (B : Set ι) (x : ι) :
    blueVuln vuln (insert x B) = vuln x ∪ blueVuln vuln B := by
  simp [blueVuln]

/-! ## Two readings of "dual" -/

/-- **Order reversal from monotonicity alone.** For any two monotone
    aggregators, the set difference "built minus found" is monotone in what is
    built and antitone in what is found. Nothing about weakest-link or
    additivity is used. -/
theorem dual_of_monotone {α β : Type*} [Preorder α] [Preorder β]
    {b : α → Set F} {r : β → Set F} (hb : Monotone b) (hr : Monotone r)
    (B : α) (R : β) :
    Monotone (fun B' => b B' \ r R) ∧ Antitone (fun R' => b B \ r R') :=
  ⟨fun _ _ h => Set.diff_subset_diff_left (hb h),
   fun _ _ h => Set.diff_subset_diff_right (hr h)⟩

/-- **One formal reading of Tao's "dual": order reversal.** The residual grows
    with the blue team and shrinks with the red team. The proof uses only that
    `blueVuln` and `redFound` are monotone (`dual_of_monotone`), not
    weakest-link or additivity. Another reading, De Morgan, is
    `blue_strength_eq_biInter`. -/
theorem red_blue_dual (vuln finds : ι → Set F) (B R : Set ι) :
    Monotone (fun B' => residual vuln finds B' R) ∧
    Antitone (fun R' => residual vuln finds B R') :=
  dual_of_monotone (blueVuln_mono vuln) (redFound_mono finds) B R

/-- **A De Morgan reading of "dual".** Blue-team strength, the complement of
    its vulnerabilities, is the meet (intersection) of the members' strengths,
    while red-team findings are a join (`redFound_union`). -/
theorem blue_strength_eq_biInter (vuln : ι → Set F) (B : Set ι) :
    (blueVuln vuln B)ᶜ = ⋂ i ∈ B, (vuln i)ᶜ := by
  simp [blueVuln, Set.compl_iUnion]

/-! ## Augmenting the red team in the cost-free set model -/

/-- **In the cost-free set model, augmenting the red team never enlarges the
    residual.** This holds by construction: a report, true or false, costs
    nothing to process (`false_findings_absorbed`). When reports compete for
    limited triage, augmenting with false reports can lower the true findings
    handled (`dilution_iff_triage_binding`), one reading of Tao's dilution
    caveat, with low-quality read as false; `trivial_reports_two_readings`
    shows the severity reading can disagree with it. -/
theorem residual_antitone_red {vuln finds : ι → Set F} {B R R' : Set ι} (h : R ⊆ R') :
    residual vuln finds B R' ⊆ residual vuln finds B R :=
  (red_blue_dual vuln finds B R).2 h

/-- **False findings are absorbed for free.** A reviewer `j` whose findings are
    all false (none is a vulnerability of the blue team) leaves the residual
    exactly as it was. This is the cost-free assumption of the set model. -/
theorem false_findings_absorbed {vuln finds : ι → Set F} {B R : Set ι} {j : ι}
    (hfalse : Disjoint (finds j) (blueVuln vuln B)) :
    residual vuln finds B (insert j R) = residual vuln finds B R := by
  ext y
  simp only [residual, redFound, mem_diff, mem_iUnion, mem_insert_iff, exists_prop]
  constructor
  · rintro ⟨hy, hn⟩
    exact ⟨hy, fun ⟨i, hi, hyi⟩ => hn ⟨i, Or.inr hi, hyi⟩⟩
  · rintro ⟨hy, hn⟩
    refine ⟨hy, ?_⟩
    rintro ⟨i, hi | hi, hyi⟩
    · subst hi
      exact hfalse.ne_of_mem hyi hy rfl
    · exact hn ⟨i, hi, hyi⟩

/-! ## When a new builder is harmless: Tao's deployment rule -/

/-- **A new builder is harmless iff already covered.** Adding builder `x`
    leaves the residual unchanged exactly when everything `x` gets wrong is
    either found by the red team or already wrong in the blue team. The second
    disjunct is not part of Tao's rule; see `blue_insert_residual_eq_iff'` for
    the same iff stated in terms of the flaws `x` adds. -/
theorem blue_insert_residual_eq_iff {vuln finds : ι → Set F} {B R : Set ι} {x : ι} :
    residual vuln finds (insert x B) R = residual vuln finds B R ↔
      vuln x ⊆ blueVuln vuln B ∪ redFound finds R := by
  unfold residual
  rw [blueVuln_insert]
  constructor
  · intro h y hy
    by_cases hyF : y ∈ redFound finds R
    · exact Or.inr hyF
    · have hmem : y ∈ (vuln x ∪ blueVuln vuln B) \ redFound finds R := ⟨Or.inl hy, hyF⟩
      rw [h] at hmem
      exact Or.inl hmem.1
  · intro h
    ext y
    simp only [Set.mem_diff, Set.mem_union]
    constructor
    · rintro ⟨hy | hy, hyF⟩
      · rcases h hy with h' | h'
        · exact ⟨h', hyF⟩
        · exact absurd h' hyF
      · exact ⟨hy, hyF⟩
    · rintro ⟨hy, hyF⟩
      exact ⟨Or.inr hy, hyF⟩

/-- **A new builder is harmless iff the red team catches every flaw it adds.**
    Adding builder `x` leaves the residual unchanged exactly when the red team
    finds every vulnerability of `x` beyond those the blue team already had.
    This is Tao's rule restricted to the errors `x` newly introduces. -/
theorem blue_insert_residual_eq_iff' {vuln finds : ι → Set F} {B R : Set ι} {x : ι} :
    residual vuln finds (insert x B) R = residual vuln finds B R ↔
      vuln x \ blueVuln vuln B ⊆ redFound finds R :=
  blue_insert_residual_eq_iff.trans Set.diff_subset_iff.symm

/-- **Red-team coverage suffices: the sufficient half of Tao's rule, in its
    exact form.** Post 3/3: "'blue team' AI use should only be permitted up to
    the capability of one's 'red team' to catch and correct any errors
    generated". Post 1/3 states the sufficient direction with a tolerance: the
    blue team "can still accommodate such contributors provided that the red
    team is competent enough to catch almost all of the errors that the
    contributor to the blue team might make". A builder whose every
    vulnerability the red team finds adds nothing to the residual. The model
    requires all errors, not almost all, and counts a found flaw as corrected.
    The condition is not necessary in general (`coverage_not_necessary`); it is
    necessary for a builder whose flaws are new
    (`blue_insert_residual_eq_iff_of_fresh`). -/
theorem blue_insert_safe_of_covered {vuln finds : ι → Set F} {B R : Set ι} {x : ι}
    (h : vuln x ⊆ redFound finds R) :
    residual vuln finds (insert x B) R = residual vuln finds B R :=
  blue_insert_residual_eq_iff.2 (h.trans Set.subset_union_right)

/-- **For a builder whose flaws are new, coverage is also necessary.** If none
    of `x`'s vulnerabilities is already a vulnerability of the blue team, then
    adding `x` leaves the residual unchanged iff the red team finds every one of
    them: the "only" in Tao's rule, for fresh errors. -/
theorem blue_insert_residual_eq_iff_of_fresh {vuln finds : ι → Set F} {B R : Set ι} {x : ι}
    (hfresh : Disjoint (vuln x) (blueVuln vuln B)) :
    residual vuln finds (insert x B) R = residual vuln finds B R ↔
      vuln x ⊆ redFound finds R := by
  rw [blue_insert_residual_eq_iff]
  constructor
  · intro h y hy
    rcases h hy with h' | h'
    · exact absurd h' (Set.disjoint_left.1 hfresh hy)
    · exact h'
  · intro h
    exact h.trans Set.subset_union_right

/-- **Coverage is not necessary in general.** Two builders with the same single
    flaw and an empty red team: adding the second builder leaves the residual
    unchanged, yet the red team catches none of its errors. A builder whose
    uncaught flaw duplicates one already present changes nothing in the set
    model. -/
theorem coverage_not_necessary :
    ¬ ∀ (vuln finds : Fin 2 → Set Unit) (B R : Set (Fin 2)) (x : Fin 2),
        residual vuln finds (insert x B) R = residual vuln finds B R →
        vuln x ⊆ redFound finds R := by
  intro h
  have hcov := h (fun _ => Set.univ) (fun _ => ∅) {0} ∅ 1
    (by ext u; simp [residual, blueVuln, redFound])
  have hu : (() : Unit) ∈ (Set.univ : Set Unit) := trivial
  simpa [redFound] using hcov hu

/-- **Partial coverage: what the residual gains.** Adding builder `x` turns the
    residual into the old residual together with `x`'s unfound flaws. The new
    members are exactly those of `x`'s flaws that are neither found nor already
    present. The set model has no measure on flaws, so it cannot say whether
    "almost all" coverage is good enough; this is what partial coverage costs. -/
theorem residual_insert {vuln finds : ι → Set F} {B R : Set ι} {x : ι} :
    residual vuln finds (insert x B) R =
      residual vuln finds B R ∪ (vuln x \ redFound finds R) := by
  unfold residual
  rw [blueVuln_insert, Set.union_diff_distrib, Set.union_comm]

/-! ## Augment, not replace — a counter-model

Three members: `0` a builder with one flaw, `1` a reliable reviewer who finds
it, `2` an unreliable reviewer who finds nothing. -/

/-- The builder's vulnerabilities in the counter-model. -/
def cmVuln : Fin 3 → Set Unit := fun i => if i = 0 then Set.univ else ∅

/-- The reviewers' findings in the counter-model. -/
def cmFinds : Fin 3 → Set Unit := fun i => if i = 1 then Set.univ else ∅

/-- **Replacing a reliable reviewer can hurt; augmenting cannot (in the
    cost-free set model).** With the reliable reviewer the residual is empty;
    with the unreliable one in his place the flaw survives; with both, it is
    empty again. -/
theorem replace_can_hurt :
    residual cmVuln cmFinds {0} {1} = ∅ ∧
    residual cmVuln cmFinds {0} {2} = Set.univ ∧
    residual cmVuln cmFinds {0} ({1} ∪ {2}) = ∅ := by
  refine ⟨?_, ?_, ?_⟩ <;>
    ext u <;> simp [residual, blueVuln, redFound, cmVuln, cmFinds]

/-! ## Dilution: when false reports crowd out true ones -/

/-- Expected true findings handled by a triage desk of capacity `K` that
    handles reports in uniformly random order, facing `t` true and `f` false
    reports. Random order means the desk has no skill at telling true reports
    from false. -/
noncomputable def triageYield (K t f : ℝ) : ℝ := min K (t + f) * (t / (t + f))

/-- With ample capacity, every true finding is handled. -/
theorem triageYield_ample {K t f : ℝ} (hpos : 0 < t + f) (h : t + f ≤ K) :
    triageYield K t f = t := by
  unfold triageYield
  rw [min_eq_right h]
  field_simp

/-- **Dilution happens exactly when triage binds.** Adding `f' > 0` false
    reports strictly lowers the expected true findings handled iff the new
    report total `t + (f + f')` exceeds the desk's capacity. While the new
    total stays at or below capacity the flood is harmless; once it exceeds
    capacity it displaces real findings. The desk triages in random order, with
    no filtering skill, so this is the case where Tao's condition that
    unreliable output be effectively filtered or triaged fails. This reads
    Tao's "low-quality reports" as false and his "critical issues" as true
    findings. The same statement covers a severity reading only with `t`
    reread as the reports of critical issues and `f` as all other reports,
    true or false; the two readings can disagree
    (`triageYield_mono_true`, `trivial_reports_two_readings`). -/
theorem dilution_iff_triage_binding {K t f f' : ℝ} (hK : 0 < K) (ht : 0 < t) (hf : 0 ≤ f)
    (hf' : 0 < f') :
    triageYield K t (f + f') < triageYield K t f ↔ K < t + (f + f') := by
  have hS : 0 < t + f := add_pos_of_pos_of_nonneg ht hf
  have hS' : 0 < t + (f + f') := by linarith
  constructor
  · intro h
    by_contra hle
    have hle' : t + (f + f') ≤ K := not_lt.1 hle
    rw [triageYield_ample hS' hle', triageYield_ample hS (by linarith)] at h
    exact lt_irrefl _ h
  · intro hlt
    unfold triageYield
    rw [min_eq_left hlt.le]
    rcases le_or_gt K (t + f) with hKS | hKS
    · rw [min_eq_left hKS]
      have hKt : 0 < K * t := mul_pos hK ht
      rw [mul_div_assoc', mul_div_assoc']
      exact div_lt_div_of_pos_left hKt hS (by linarith)
    · have hcancel : (t + f) * (t / (t + f)) = t := by field_simp
      rw [min_eq_right hKS.le, hcancel, mul_div_assoc', div_lt_iff₀ hS']
      nlinarith

/-- True findings handled by a perfect, cost-free filter: true reports are
    always handled first, so a desk of capacity `K` facing `t` true reports
    handles `min K t` of them, whatever the number `f` of false reports. This is
    the extreme of Tao's condition that unreliable output be "effectively
    filtered or triaged"; it is a definition, not a model of real triage skill,
    and partial skill is not modelled. -/
noncomputable def filteredYield (K t _f : ℝ) : ℝ := min K t

/-- **A perfect filter sees no dilution.** Extra false reports leave the true
    findings handled by a perfect, cost-free filter unchanged. This holds by
    definition of `filteredYield`: it is the statement that such a filter
    ignores false reports, not a derivation of it. -/
theorem filteredYield_no_dilution (K t f f' : ℝ) :
    filteredYield K t (f + f') = filteredYield K t f :=
  rfl

/-- **Random-order triage never beats the perfect filter.** For non-negative
    capacity and report counts, the expected true findings handled by
    random-order triage are at most those handled by a perfect filter. No
    report need be present: with none, both sides are `0`. -/
theorem triageYield_le_filteredYield {K t f : ℝ} (hK : 0 ≤ K) (ht : 0 ≤ t) (hf : 0 ≤ f) :
    triageYield K t f ≤ filteredYield K t f := by
  rcases (add_nonneg ht hf).lt_or_eq with hpos | h0
  · unfold triageYield filteredYield
    rcases le_total K (t + f) with h | h
    · rw [min_eq_left h]
      refine le_min ?_ ?_
      · exact mul_le_of_le_one_right hK ((div_le_one hpos).2 (by linarith))
      · rw [mul_div_assoc', div_le_iff₀ hpos]
        nlinarith
    · have hcancel : (t + f) * (t / (t + f)) = t := by field_simp
      rw [min_eq_right h, hcancel]
      exact le_min (by linarith) le_rfl
  · have ht0 : t = 0 := by linarith
    have hf0 : f = 0 := by linarith
    subst ht0; subst hf0
    simp [triageYield, filteredYield, hK]

/-! ## Which reports are "low-quality": two readings of the dilution caveat -/

/-- **Under the false-report reading, extra true reports never hurt.** For
    non-negative capacity and counts, adding `a ≥ 0` true reports never lowers
    the expected true findings handled by random-order triage. So if Tao's
    "low-quality reports" include trivial but true ones, the reading of
    `dilution_iff_triage_binding` with `t` as all true findings counts a flood
    of them as yield, not dilution; dilution of attention from critical issues
    then needs the severity reading (`trivial_reports_two_readings`). -/
theorem triageYield_mono_true {K t f a : ℝ} (hK : 0 ≤ K) (ht : 0 ≤ t) (hf : 0 ≤ f)
    (ha : 0 ≤ a) :
    triageYield K t f ≤ triageYield K (t + a) f := by
  have hR : 0 ≤ triageYield K (t + a) f := by
    unfold triageYield
    exact mul_nonneg (le_min hK (by linarith)) (div_nonneg (by linarith) (by linarith))
  rcases (add_nonneg ht hf).lt_or_eq with hS | h0
  · have hS' : 0 < t + a + f := by linarith
    unfold triageYield
    rcases le_total K (t + f) with h | h
    · rw [min_eq_left h, min_eq_left (by linarith : K ≤ t + a + f), mul_div_assoc',
        mul_div_assoc', div_le_div_iff₀ hS hS']
      nlinarith [mul_nonneg hK (mul_nonneg ha hf)]
    · have hcancel : (t + f) * (t / (t + f)) = t := by field_simp
      rw [min_eq_right h, hcancel]
      rcases le_total K (t + a + f) with h' | h'
      · rw [min_eq_left h', mul_div_assoc', le_div_iff₀ hS']
        nlinarith [mul_nonneg ht ha, mul_nonneg ht hf]
      · have hcancel' : (t + a + f) * ((t + a) / (t + a + f)) = t + a := by field_simp
        rw [min_eq_right h', hcancel']
        linarith
  · have ht0 : t = 0 := by linarith
    have hf0 : f = 0 := by linarith
    subst ht0; subst hf0
    have hL : triageYield K 0 0 = 0 := by simp [triageYield]
    rw [hL]
    exact hR

/-- **The two readings of the dilution caveat can disagree.** A desk of
    capacity 10 faces 5 critical true reports and 5 false ones, and 15 trivial
    but true reports arrive. Read with `t` as all true findings (low-quality as
    false), the expected true findings handled rise from 5 to 8. Read with `t`
    as the critical reports and `f` as all other reports (the severity reading),
    the expected critical findings handled fall from 5 to 2. -/
theorem trivial_reports_two_readings :
    triageYield 10 5 5 = 5 ∧ triageYield 10 (5 + 15) 5 = 8 ∧
      triageYield 10 5 (5 + 15) = 2 := by
  refine ⟨?_, ?_, ?_⟩ <;> norm_num [triageYield]

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (red_blue_dual)
#check (blue_insert_residual_eq_iff')
#check (dilution_iff_triage_binding)

/-- The two aggregators are the same function: the model encodes the
    weakest-link rule and the additive rule by the same union. -/
example : (blueVuln : (ι → Set F) → Set ι → Set F) = redFound := rfl

/-- "Almost all" coverage: a builder with 100 flaws, a red team that catches
    all but one. The residual is the one uncaught flaw, so the residual is not
    unchanged. -/
example :
    residual (fun i : Fin 2 => if i = 0 then (Set.univ : Set (Fin 100)) else ∅)
      (fun i : Fin 2 => if i = 1 then {k : Fin 100 | k ≠ 0} else ∅) (insert 0 ∅) {1} = {0} := by
  ext k
  simp [residual, blueVuln, redFound]

/-- Concrete: a desk handling 10 reports, facing 5 true and 5 false, handles
    5 true findings; add 15 false reports and it handles 2. -/
example : triageYield 10 5 5 = 5 ∧ triageYield 10 5 20 = 2 := by
  constructor <;> norm_num [triageYield]

/-- Boundary: a new report total exactly at capacity (5 + 2 + 3 = 10)
    displaces nothing. -/
example : triageYield 10 5 (2 + 3) = triageYield 10 5 2 := by
  norm_num [triageYield]

end PhysProof.ProofEconomy

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.ProofEconomy
assert_no_sorry mem_blueVuln_iff
assert_no_sorry blue_secure_iff
assert_no_sorry redFound_union
assert_no_sorry blueVuln_mono
assert_no_sorry redFound_mono
assert_no_sorry blueVuln_insert
assert_no_sorry dual_of_monotone
assert_no_sorry red_blue_dual
assert_no_sorry blue_strength_eq_biInter
assert_no_sorry residual_antitone_red
assert_no_sorry false_findings_absorbed
assert_no_sorry blue_insert_residual_eq_iff
assert_no_sorry blue_insert_residual_eq_iff'
assert_no_sorry blue_insert_safe_of_covered
assert_no_sorry blue_insert_residual_eq_iff_of_fresh
assert_no_sorry coverage_not_necessary
assert_no_sorry residual_insert
assert_no_sorry replace_can_hurt
assert_no_sorry triageYield_ample
assert_no_sorry dilution_iff_triage_binding
assert_no_sorry filteredYield_no_dilution
assert_no_sorry triageYield_le_filteredYield
assert_no_sorry triageYield_mono_true
assert_no_sorry trivial_reports_two_readings
assert_pure_kernel mem_blueVuln_iff
assert_pure_kernel blue_secure_iff
assert_pure_kernel redFound_union
assert_pure_kernel blueVuln_mono
assert_pure_kernel redFound_mono
assert_pure_kernel blueVuln_insert
assert_pure_kernel dual_of_monotone
assert_pure_kernel red_blue_dual
assert_pure_kernel blue_strength_eq_biInter
assert_pure_kernel residual_antitone_red
assert_pure_kernel false_findings_absorbed
assert_pure_kernel blue_insert_residual_eq_iff
assert_pure_kernel blue_insert_residual_eq_iff'
assert_pure_kernel blue_insert_safe_of_covered
assert_pure_kernel blue_insert_residual_eq_iff_of_fresh
assert_pure_kernel coverage_not_necessary
assert_pure_kernel residual_insert
assert_pure_kernel replace_can_hurt
assert_pure_kernel triageYield_ample
assert_pure_kernel dilution_iff_triage_binding
assert_pure_kernel filteredYield_no_dilution
assert_pure_kernel triageYield_le_filteredYield
assert_pure_kernel triageYield_mono_true
assert_pure_kernel trivial_reports_two_readings
end PhysProof.ProofEconomy
-- ============================================================
