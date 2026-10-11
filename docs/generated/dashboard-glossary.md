# Dashboard glossary

Generated from `dashboard/src/data/glossary-entries.json`. Source reviews and broader editorial inspection have separate scopes; review notes identify the evidence available for each entry.

## sorry-db {#sorry-db}

<p class="entry-definition">The sorry database is a ledger of tracked proof obligations and their history. A closed record stays in the ledger with its classification and evidence. Its closure total does not count every theorem in the library.</p>
<!--P:sorry-db--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="14" y="10" width="52" height="60" rx="3" stroke="var(--fg-dim)"/><circle cx="24" cy="22" r="2.4" fill="var(--ok)" stroke="none"/><line x1="32" y1="22" x2="56" y2="22"/><circle cx="24" cy="34" r="2.4" fill="var(--warn)" stroke="none"/><line x1="32" y1="34" x2="56" y2="34"/><circle cx="24" cy="46" r="2.4" fill="var(--bad)" stroke="none"/><line x1="32" y1="46" x2="50" y2="46"/><circle cx="24" cy="58" r="2.4" fill="currentColor" stroke="none"/><line x1="32" y1="58" x2="56" y2="58"/></svg></div><p class="plain-text">Think of a repair ledger: completed jobs keep their receipts beside the original request. The analogy does not certify the specification or capture every theorem. Fidelity: 97/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> For example, closing one tracked obligation updates its record; adding an untracked helper theorem does not add a closure.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/23f55276473459cb8f6e254bb9e7b3355ff48bdf/item/scripts/classify-proof-kind.py" rel="noopener" target="_blank">Authoritative source: scripts/classify-proof-kind.py</a></p><p>Related: <a href="#sorry-db">obligation ledger</a> · <a href="#honest-count">honest count</a> · <a href="#proof-kind">proof kinds</a> · <a href="#effort-protocol">effort protocol</a>.</p>

Source reviewed 2026-10-08 at revision 23f552764734

## honest-count framework {#honest-count}

<p class="entry-definition">The honest-count framework checks what a recorded closure establishes. It distinguishes genuine, specified, axiom-discharged, vacuous, warrant-empty, inhabitation-only and sorry-transitive. The headline includes genuine, specified and axiom-discharged entries; excluded categories remain visible.</p>
<!--P:honest-count--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="12" y="30" width="30" height="26" rx="2" stroke="var(--fg-dim)"/><path d="M12 30 L27 20 L42 30" stroke="var(--fg-dim)"/><line x1="27" y1="20" x2="27" y2="56" stroke="var(--rule)"/><circle cx="52" cy="34" r="11" stroke="var(--heading)"/><line x1="60" y1="42" x2="70" y2="52" stroke="var(--heading)"/><path d="M48 34 L51 37 L57 30" stroke="var(--ok)"/></svg></div><p class="plain-text">An auditor opens the boxes before counting a shipment. The checks classify recorded proof forms; they cannot guarantee every mathematical specification is correct. Fidelity: 94/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> A theorem that assumes its own conclusion is classified as specified, even when Lean accepts its proof term.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/23f55276473459cb8f6e254bb9e7b3355ff48bdf/item/scripts/classify-proof-kind.py" rel="noopener" target="_blank">Authoritative source: scripts/classify-proof-kind.py</a></p><p>Related: <a href="#sorry-db">obligation ledger</a> · <a href="#honest-count">honest count</a> · <a href="#proof-kind">proof kinds</a> · <a href="#effort-protocol">effort protocol</a>.</p>

Source reviewed 2026-10-08 at revision 23f552764734

## proof indigestion {#proof-indigestion}

<p class="entry-definition">Proof indigestion is the project’s name for a verification queue growing faster than available checking capacity. In a queue model, excess arrival rate can make the outstanding workload increase.</p>
<p class="entry-scope">The mathematical result is conditional on the model and rates. It is not a measurement or forecast of real proof-production throughput.</p>

<p>Source: <code>PhysProof/Validation/ProofEconomyTest.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## renewable cycle (open problems) {#renewable-cycle}

<p class="entry-definition">A renewable cycle of mathematical problems replenishes a pool of open problems as work produces further questions. PhysProof models this by solving a fraction $s$ of a pool $P_t$ each step and adding $r$ follow-ups per problem solved: $P_{t+1}=[1-s(1-r)]P_t$. For fixed $r$, an undiscounted infinite-horizon harvest sums to $P_0/(1-r)$ when $0&lt;s(1-r)&lt;2$, independently of the admissible speed $s$.</p>
<p class="entry-scope">This is a model developed for <a href="/math-2-0">Math 2.0, Compiled</a>, not a measured law of research. For $P_0&gt;0$, nonnegative harvests no larger than the pool, and a nonnegative pool at every step, require $0\leq s\leq1$ and $s(1-r)\leq1$; convergence alone permits alternating negative pools. A negative $r$ represents net loss of further problems, not a literal negative count of new questions. The speed cancellation assumes fixed renewal per solution and no other inflow. Discounting future harvests or adding renewal from attempts changes the comparison. The model does not measure whether AI changes speed, renewal, the initial stock or the value of the problems.</p>
<!--P:renewable-cycle--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Solving a problem can suggest more questions, so the supply need not behave like a fixed checklist. The formula tracks one stipulated replenishment rule. It does not establish how real mathematical ideas are generated or valued.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Foundations/ProofEconomy/Renewal.lean</code>; <code>PhysProof/Foundations/Metatheory/TaoMath2.lean</code>. Declarations: <code>renewalRatio</code>, <code>pool_succ</code>, <code>harvest_hasSum</code>, <code>lifetime_yield_independent_of_speed</code>, <code>physical_iff</code>, <code>capability_drops_out</code>.</p>


Source reviewed 2026-10-11 at revision 87d6d9e4a339 · Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, or independent confirmation of every imported dependency.

## red team and blue team {#red-team-blue-team}

<p class="entry-definition">A blue team constructs a system or proposal; a red team tries to find its flaws. In PhysProof’s set model, the blue team contributes a union of vulnerabilities and the red team a union of findings. The residual is the vulnerabilities minus the findings. Adding a builder leaves that residual unchanged exactly when the red team already finds every vulnerability newly introduced by that builder.</p>
<p class="entry-scope">The set model summarized here has no review costs, interaction effects or attention limits, and treats a found flaw as corrected. Covering all of the new builder’s flaws is sufficient; only flaws absent from the existing blue team are necessary to cover for an unchanged residual. Adding reviewers can only shrink the residual in this model, but replacing reviewers can enlarge it. These set identities do not establish that any real reviewer is reliable or that every finding is actionable.</p>
<!--P:red-team-blue-team--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The builder’s list of possible mistakes is compared with the reviewers’ list of detectable mistakes. Adding a reviewer extends the second list only in this simplified model; real review also consumes time and requires deciding whether a reported problem is valid.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Foundations/ProofEconomy/RedBlueTeam.lean</code>. Declarations: <code>blueVuln</code>, <code>redFound</code>, <code>residual</code>, <code>blue_insert_residual_eq_iff'</code>, <code>blue_insert_safe_of_covered</code>, <code>blue_insert_residual_eq_iff_of_fresh</code>, <code>residual_antitone_red</code>, <code>replace_can_hurt</code>.</p>


Source reviewed 2026-10-11 at revision 87d6d9e4a339 · Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, or independent confirmation of every imported dependency.

## language of thought {#language-of-thought}

<p class="entry-definition">The language-of-thought hypothesis proposes that thought uses structured internal representations. PhysProof’s companion paper separates this cognitive hypothesis from formal properties of representations and reported language experiments.</p>
<p class="entry-scope">A faithful relabeling theorem preserves a represented computation under its hypotheses. It does not explain neural recruitment by constructed languages or establish a ranking of empirical theories.</p>

<p>Source: <code>PhysProof/Foundations/Metatheory/LanguageOfThought.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Common Model of Cognition {#common-model-of-cognition}

<p class="entry-definition">The Common Model of Cognition proposes shared architectural features across several cognitive architectures, such as working memory, declarative memory and procedural control.</p>
<p class="entry-scope">It is a research proposal, not proof that the field agrees on one mind architecture. A formal connectivity or hub theorem about a model does not establish the empirical organization or control of a brain.</p>

<p>Source: <code>PhysProof/Foundations/Cognition/CommonModel.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## fan effect {#fan-effect}

<p class="entry-definition">The fan effect is an experimentally studied increase in retrieval time as more learned facts share a retrieval cue. Models explain it using assumptions about activation and retrieval.</p>
<p class="entry-scope">PhysProof’s geometric or finite model concerns its stated variables. It does not derive laboratory reaction times merely from graph shape, and no universal claim that alternative predictions have never been tested is made.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## extractable fraction {#extractable-fraction}

<p class="entry-definition">The extractable fraction is a corpus-specific ratio of closures classified as substantively adequate to a stated denominator of checked or claimed results. Its value depends on the review rules, corpus revision and denominator.</p>
<p class="entry-scope">The pinned PhysProof audit and external vericoding audit use different categories and denominators. Their reported defect rates are descriptive comparisons, not independent confirmation of one numerical law.</p>

<p>Source: <code>PhysProof/Validation/VericodingTest.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## vericoding {#vericoding}

<p class="entry-definition">Vericoding combines machine-generated programs or proofs with formal checking against a specification. A checker establishes the encoded specification, while human and empirical review must still assess whether that specification expresses the intended task.</p>
<p class="entry-scope">The companion paper compares pinned benchmark reports and PhysProof’s historical audit. Weak specifications, poor translations and PhysProof proof-kind findings must not be treated as identical categories.</p>

<p>Source: <code>PhysProof/Validation/VericodingTest.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## proof kind {#proof-kind}

<p class="entry-definition">A proof kind is an audit classification of a tracked completed entry: genuine, specified, axiom-discharged, vacuous, warrant-empty, inhabitation-only and sorry-transitive.</p>
<!--P:proof-kind--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="40" cy="14" r="5" stroke="var(--fg-dim)"/><path d="M40 19 L40 30 M40 30 L20 44 M40 30 L33 44 M40 30 L47 44 M40 30 L60 44" stroke="var(--rule)"/><rect x="13" y="46" width="14" height="22" rx="2" stroke="var(--ok)"/><rect x="30" y="46" width="14" height="22" rx="2" stroke="var(--fg-dim)"/><rect x="47" y="46" width="14" height="22" rx="2" stroke="var(--fg-dim)"/><circle cx="20" cy="57" r="3" fill="var(--ok)" stroke="none"/></svg></div><p class="plain-text">A sorter labels receipts by what they establish. Unlike a coin sorter, this audit uses several checks and cannot settle every semantic issue. Fidelity: 93/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> A valid reduction that takes the desired conclusion as a premise is specified; a substantive proof can be genuine. Warrant-empty, inhabitation-only and sorry-transitive records are excluded from the headline.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/23f55276473459cb8f6e254bb9e7b3355ff48bdf/item/scripts/classify-proof-kind.py" rel="noopener" target="_blank">Authoritative source: scripts/classify-proof-kind.py</a></p><p>Related: <a href="#sorry-db">obligation ledger</a> · <a href="#honest-count">honest count</a> · <a href="#proof-kind">proof kinds</a> · <a href="#effort-protocol">effort protocol</a>.</p>

Source reviewed 2026-10-08 at revision 23f552764734

## sorry-transitive {#sorry-transitive}

<p class="entry-definition">A declaration is sorry-transitive when its proof dependencies reach Lean’s admitted <code>sorryAx</code>, even if its own source contains no <code>sorry</code> token.</p>
<p class="entry-scope">A <code>collectAxioms</code> result describes a particular loaded environment and build. Source grep, a dashboard label and independent kernel replay are distinct kinds of evidence.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## conditional form {#conditional-form}

<p class="entry-definition">A conditional-form finding flags a theorem that takes its substantive conclusion as a premise and repackages that premise, often inside an existential witness.</p>
<p class="entry-scope">For example, from P and an available a one can prove ∃ x, P. This does not establish P, and the existential is not equivalent to P over an empty witness type. Conditional lemmas are valid and useful when their role is stated honestly.</p>

<p>Source: <code>scripts/detect-conditional-form.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## effort protocol {#effort-protocol}

<p class="entry-definition">The effort protocol requires statement checks, varied proof attempts and an evidence-backed account of what remains open. Effort expectations depend on the target’s difficulty tier.</p>
<!--P:effort-protocol--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 70 L20 12" stroke="var(--fg-dim)"/><circle cx="20" cy="60" r="3" fill="var(--ok)" stroke="none"/><circle cx="20" cy="48" r="3" fill="var(--ok)" stroke="none"/><circle cx="20" cy="36" r="3" fill="var(--ok)" stroke="none"/><circle cx="20" cy="24" r="3" fill="var(--warn)" stroke="none"/><path d="M20 36 L34 30 L34 22 L26 22" stroke="var(--rule)"/><path d="M48 24 L62 24 L62 16 M55 24 L55 32" stroke="var(--bad)"/><circle cx="55" cy="24" r="11" stroke="var(--bad)"/></svg></div><p class="plain-text">A climbing plan changes with the route: inspect the rock, try a sound approach and record where it fails. Time spent does not make a false statement true. Fidelity: 94/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> Before retrying a stubborn goal, check that its hypotheses are inhabitable and its conclusion was not assumed. Consult the current protocol for tier-specific thresholds.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/23f55276473459cb8f6e254bb9e7b3355ff48bdf/item/docs/EFFORT-PROTOCOL.md" rel="noopener" target="_blank">Authoritative source: docs/EFFORT-PROTOCOL.md</a></p><p>Related: <a href="#sorry-db">obligation ledger</a> · <a href="#honest-count">honest count</a> · <a href="#proof-kind">proof kinds</a> · <a href="#effort-protocol">effort protocol</a>.</p>

Source reviewed 2026-10-08 at revision 23f552764734

## silent findings {#silent-findings}

<p class="entry-definition">Theorems a detector flags as conditional-form, axiom-discharged, or vacuous but that are <em>not</em> tracked in <a href="#sorry-db">sorry-db</a>. These are blind-spots — the token-counting scanner says "proved" but the honest-count scanners say "not really." A project target is zero silent findings.</p>
<!--P:silent-findings--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="34" r="20" stroke="var(--fg-dim)"></circle><circle cx="40" cy="34" fill="var(--bad)" r="6" stroke="none"></circle><path d="M40 14 L40 8" stroke="var(--rule)"></path><path d="M14 56 Q22 48 30 56 T46 56 T62 56" stroke="var(--warn)" stroke-width="1.6"></path><line stroke="var(--bad)" x1="58" x2="66" y1="16" y2="8"></line><line stroke="var(--bad)" x1="66" x2="58" y1="16" y2="8"></line></svg></div><p class="plain-text">Picture a smoke detector that beeps for visible flames but stays quiet about the carbon monoxide seeping in behind the walls. A <strong>silent finding</strong> is a theorem the basic token-counting scanner happily marks as "proved" while the deeper honesty detectors quietly sense something wrong — the proof is really conditional-form, axiom-discharged, or vacuous, yet it never gets logged in <code>sorry-db</code>. The danger is precisely that nobody is alarmed: the gas is there, the alarm is silent. The project's standing goal is <strong>zero</strong> such undetected leaks.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## witness depth {#witness-depth}

<p class="entry-definition">Witness depth distinguishes the literal objects a theorem uses from the richer objects required by its scientific interpretation. A proof can be valid for a small or degenerate witness while leaving the intended physical claim open.</p>
<p class="entry-scope">Review the statement, its concrete witnesses and its premises. A companion theorem or audit label makes the gap visible but does not itself eliminate it. This semantic question is separate from the current number of proof-kind categories.</p>

<p>Source: <code>docs/WITNESS-DEPTH.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## session {#session}

<p class="entry-definition">A numbered work period with an attributed journal, session capsule, activity records and reflective heartbeat. The explicitly assigned integrator reserves its number; cooperating agents use their assigned session ID. Unassigned investigations keep their own receipts without inventing a session.</p>
<p class="entry-scope">The journal records the outcome, evidence, uncertainty and next decision. Historical records stay immutable; a later correction is an attributed followup. A missing number alone does not establish why a session is absent.</p>

<p>Source: <code>docs/SESSION-CONTINUITY.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## session regime {#regime}

<p class="entry-definition">A session regime is the workflow’s current assessment of the available work, such as proof work, housekeeping or LAND. It informs the next action.</p>
<p class="entry-scope">Under the standing directive LAND is informational: the autonomous loop continues with charter construction work. It is not itself an instruction to stop; explicit user stop requests and actual failure gates remain separate.</p>

<p>Source: <code>DIRECTIVES.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## permanent admission {#permanent-admission}

<p class="entry-definition">A <code>sorry</code> tagged <code>permanent-by-design</code>, <code>honest-open-gap</code>, <code>paper-admission</code>, or <code>in-verse-elephant-§8</code>. The sorry <em>is</em> the content: closing it without corresponding paper revision falsifies the framework that admitted it. Routed by <code>scripts/_sorry_classify.py</code> into a dedicated "Permanent admissions" briefing block with explicit "DO NOT DISCHARGE" framing — never appears in effort audit, strategy cards, top-proof-targets, or plausible plays.</p>
<!--P:permanent-admission--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="44" rx="3" stroke="var(--fg-dim)" width="48" x="16" y="18"></rect><rect height="14" stroke="var(--bad)" stroke-dasharray="3 3" width="16" x="34" y="34"></rect><line stroke="var(--rule)" x1="24" x2="40" y1="28" y2="28"></line><line stroke="var(--rule)" x1="24" x2="56" y1="56" y2="56"></line><path d="M40 10 L40 18" stroke="var(--fg-dim)"></path><circle cx="40" cy="8" fill="var(--warn)" r="3" stroke="none"></circle></svg></div><p class="plain-text">Some plaques in a museum read "this fragment is missing and we will not invent a replacement" — the gap itself is the honest exhibit. A <strong>permanent admission</strong> is a <code>sorry</code> tagged <code>permanent-by-design</code> whose whole content is the open gap: filling it in without a matching paper revision would falsify the framework that admitted it in the first place. These are routed into their own briefing block stamped <strong>DO NOT DISCHARGE</strong> and deliberately kept out of the effort audit and proof-target lists. The current set is the three In-Verse Elephant §8 gaps, and the collection only grows when a new paper honestly admits a new one.</p></div></details><!--/P-->

<p>Current set: three <code>HonestGaps.lean</code> entries from <em><a href="/in-verse">The In-Verse Elephant, Compiled</a></em> §8 (<code>is_implies_ought_gap</code>, <code>predicate_extension_gap</code>, <code>vagueness_ontological_gap</code>). The set is stable; new entries land only with a paper that admits them.</p>


Editorially reviewed 2026-10-10 · independent source verification pending

## fatigued blocker {#fatigued-blocker}

<p class="entry-definition">A historical triage label for a repeatedly attempted proof whose missing mathematical infrastructure has been identified. It is a signal to change the approach and name the required construction.</p>
<p class="entry-scope">The Yang–Mills charter commits PhysProof to building missing mathematics in-house. This label is not a reason to wait for an upstream Mathlib contribution, and it differs from a permanent paper admission.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## attackable sorry {#attackable-sorry}

<p class="entry-definition">An attackable sorry is an open statement with a concrete next proof attempt and sufficiently understood prerequisites. The classification is a planning judgment, not a proof that the goal is true or easy.</p>
<p class="entry-scope">When essential mathematics is missing, the charter directs construction of that mathematics in-house. A blocked immediate tactic is not a reason to wait indefinitely for another library or agent.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## RevElephant correspondence {#revelephant}

<p class="entry-definition">RevElephant is the project’s formal correspondence between selected self-reference, audit and interpretation concepts from the In-Verse Elephant paper.</p>
<p class="entry-scope">Its finite classifications and witnesses prove the propositions encoded in the module. Historical five-way paper categories are not automatically the current proof-kind taxonomy, and a formal correspondence does not establish subjective experience.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Triangle pattern {#triangle}

<p class="entry-definition">A Triangle is a project structure grouping three related claims or models and stating their relationships. Its fields and theorems determine how much connection is actually proved.</p>
<p class="entry-scope">Landauer and Szilard compare energy with kBT ln 2, while Mandelstam–Tamm bounds time through an energy spread and ℏ. Making quantities dimensionless does not identify these laws. Likewise a holographic grouping does not give every entropy bound the same coefficient.</p>

<p>Source: <code>PhysProof/Foundations/TrianglePattern.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## AWARENESS (small caps, technical sense) {#awareness}

<p class="entry-definition">AWARENESS is the project’s four-condition structural predicate <code>IsAware</code>: A1 executable alphabetization closure; A2 positive temperature; A3 existence of at least one genuine classifier verdict; and A4 benchmark deviations within a declared tolerance.</p>
<p class="entry-scope">These are the literal Core predicates. In particular A2 does not prove the full Landauer or Bekenstein bound, and the simple capstone witnesses are not a rich empirical audit. AWARENESS entails no phenomenal property and supplies no consciousness ranking.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## it from bit {#it-from-bit}

<p class="entry-definition">Wheeler’s philosophical phrase connects physical reality with information. PhysProof’s <code>it_from_bit</code> theorem has a precise, narrower meaning: a finite natural-number spectrum satisfies its stated gap condition exactly when a Brainfuck detector returns <code>[1]</code> on its unary encoding with enough execution fuel.</p><!--P:it-from-bit--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="56" cy="40" r="15" fill="currentColor" stroke="none"/><circle cx="56" cy="40" r="15"/><path d="M16 26 h12 M16 40 h12 M16 54 h12" stroke="var(--accent2)"/><circle cx="12" cy="26" r="2.4" fill="var(--accent2)" stroke="none"/><circle cx="12" cy="40" r="2.4" fill="none" stroke="var(--accent2)"/><circle cx="12" cy="54" r="2.4" fill="var(--accent2)" stroke="none"/><path d="M30 40 h8" stroke="var(--heading)"/><path d="M35 36 l4 4 -4 4" stroke="var(--heading)"/></svg></div><p class="plain-text">A small signal lamp recognizes a particular encoded pattern. The proof checks the lamp and the encoding together; it does not turn the lamp into a model of the whole universe. Fidelity: 95/100.</p></div></details><!--/P--><p><strong>Example.</strong> <code>[0, 2]</code> has gap witness Δ = 2; <code>[0, 1]</code> fails the formal condition. The main detector needs fuel at least 25 times the encoding length plus 1200. A separate 19-instruction detector has its own theorem for valid encodings.</p><p>The scoped build on 2026-10-08 passed the pure-kernel guards. The header’s It from Bit dialog carries the matching source-hash receipt. The Yang–Mills mass gap remains open.</p><p><a href="/api/file?path=PhysProof/Foundations/ItFromBit/ItFromBit.lean" target="_blank" rel="noopener">Theorem, encoding hypotheses and guards</a> · <a href="#mass-gap">Mass gap</a> · <a href="#kernel-pure">Kernel purity</a></p>

Source reviewed 2026-10-08 at revision 23f552764734

## Kolmogorov complexity $K$ {#kolmogorov}

<p class="entry-definition">Kolmogorov complexity is the length of a shortest program producing an object, relative to a specified optimal universal machine and encoding. Optimal machines agree up to an additive constant; the complexity is uncomputable in general.</p>
<p class="entry-scope">PhysProof’s <code>K_hasGap_bounded</code> checks an AST-node count: 29 top-level nodes are at most 95. Nested loop bodies are not counted there. The serialized detector has 102 Brainfuck instructions; neither number is a proved bit-length bound on standard Kolmogorov complexity.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## universe as a computer (Wheeler / Gunkel) {#wheeler-universe}

<p class="entry-definition">A c.1980 list enumerating 48 readings of the slogan "the universe is a computer" — from serial / parallel / network machines, through the thermodynamics of computation, to frankly philosophical provocations. PhysProof formalizes it in the <code>PhysProof/Wheeler/</code> subtree (8 sorry-free files) and the companion essay at <a href="/wheeler-universe">/wheeler-universe</a>, applying the project's <a href="#honest-count">honest-count</a> discipline: <code>classifyMetaphor</code> sorts all 48 into four buckets — 17 carry a genuine new sorry-free theorem (<em>hasKernel</em>), 9 reuse an existing PhysProof theorem, 11 are honest structural carriers, 11 are frankly philosophical with no tractable formal core — and <code>classifyMetaphor_uses_all_buckets</code> proves the classification is surjective (non-degenerate). The honesty extends to attribution: the popular "Wheeler's list" is <em>not</em> a Wheeler publication — the American Philosophical Society catalogues its creator as Patrick M. Gunkel — so the project tags it a Tier-3 "Wheelerian prompt" and cites Wheeler's genuinely published 1982 <em>The Computer and the Universe</em> where the substance is at stake. Distinct from <a href="#it-from-bit">it from bit</a>, which is the specific BF gap-detector / undecidability pair.</p>
<!--P:wheeler-universe--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 12 v14" stroke="var(--fg-dim)"></path><circle cx="40" cy="10" fill="currentColor" r="3" stroke="none"></circle><path d="M14 26 h52 M14 26 v6 M40 26 v6 M66 26 v6" stroke="var(--fg-dim)"></path><rect fill="var(--ok)" height="14" rx="2" stroke="none" width="14" x="8" y="34"></rect><rect height="14" rx="2" stroke="var(--ok)" width="14" x="8" y="34"></rect><rect height="14" rx="2" stroke="var(--accent2)" width="14" x="33" y="34"></rect><rect height="14" rx="2" stroke="var(--warn)" stroke-dasharray="3 3" width="14" x="58" y="34"></rect><path d="M27 60 h26" stroke="var(--rule)"></path><circle cx="15" cy="60" fill="var(--ok)" r="3" stroke="none"></circle><circle cx="40" cy="60" r="3" stroke="var(--accent2)"></circle><circle cx="65" cy="60" r="3" stroke="var(--warn)" stroke-dasharray="2 2"></circle></svg></div><p class="plain-text">Picture a librarian handed 48 slips of paper, each a different way of finishing the sentence "the universe is a computer," and sorting them into four honest bins: real working machines, restatements of facts already known, structural scaffolding, and pure poetry. That sorting is what PhysProof's <code>classifyMetaphor</code> does to the c.1980 list of 48 readings — 17 earn a brand-new theorem (they <code>hasKernel</code>), 9 reuse an existing one, 11 are honest structural carriers, and 11 are frankly philosophical with no formal core. A companion theorem proves the sort hits all four bins, so it isn't secretly dumping everything in one. The honesty even reaches the byline: the famous "Wheeler's list" was actually compiled by <strong>Patrick M. Gunkel</strong>, and the project credits him.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## pillar {#pillar}

<p class="entry-definition">A pillar is a strategic research objective used to organize related modules, open work and dashboard progress. The exact set of dashboard pillars is defined by its current configuration.</p>
<p class="entry-scope">A strategic grouping is not a connected-component theorem or an assurance that its target has been proved. Consult the current project context and criteria rather than a copied count of graph bands.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## layer / track / phase (graph lenses) {#graph-lenses}

<p class="entry-definition">The three coordinate systems that organize the proof-dependency graph, each selectable as a recoloring lens on the dashboard. <strong>Layer</strong> places a node in the bottom-up-to-top-down stack: Layer 1 Computation (<a href="#brainfuck">BF</a>, Turing, <a href="#kolmogorov">Kolmogorov</a>), Layer 2 the Information bridge (<a href="#landauer">Landauer</a>, <a href="#bekenstein">Bekenstein</a>, <a href="#born-rule">Born rule</a>), Layer 3 Physics (spectral theory, <a href="#wightman">Wightman</a>, <a href="#mass-gap">Yang-Mills</a>). <strong>Track</strong> names the mathematical discipline (A Analysis, B Geometry, C Prerequisites, D Computation, E Information, F Computable, G Pregeometry, H Grand-Unified, V Validation). <strong>Phase</strong> (0–11) is the historical build order. The <a href="#pillar">pillar</a> lens is a fourth, strategy-oriented view. See <code>docs/ARCHITECTURE.md</code>.</p>
<!--P:graph-lenses--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="22" r="4" stroke="var(--fg-dim)"></circle><circle cx="52" cy="18" r="4" stroke="var(--fg-dim)"></circle><circle cx="58" cy="42" r="4" stroke="var(--fg-dim)"></circle><circle cx="30" cy="48" r="4" stroke="var(--fg-dim)"></circle><path d="M27 25 l21 -5 M55 21 l2 17 M55 44 l-22 4 M28 45 l-3 -19" stroke="var(--rule)" stroke-width="1.4"></path><circle cx="30" cy="66" fill="currentColor" r="5" stroke="none"></circle><circle cx="44" cy="66" fill="var(--accent2)" r="5" stroke="none"></circle><circle cx="58" cy="66" fill="var(--ok)" r="5" stroke="none"></circle></svg></div><p class="plain-text">Imagine one city map you can re-color three different ways — once by elevation, once by which utility company serves each block, once by the year each building went up — same streets, three readings. The proof graph offers exactly these <strong>lenses</strong>: <strong>Layer</strong> stacks a node by altitude in the computation-to-physics tower (1 Computation, 2 the Information bridge, 3 Physics); <strong>Track</strong> colors it by mathematical discipline (Analysis, Geometry, Computation, Validation, and so on); and <strong>Phase</strong> tints it by historical build order, 0 through 11. The nodes and edges never move — each lens is just a different coloring that surfaces a different structure, with the pillar view as a fourth, strategy-oriented overlay.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## the Living Proof {#living-proof}

<p class="entry-definition">The Living Proof is PhysProof’s strategic framing for developing Yang–Mills, Grand Unified Proof, the computation bootstrap, Riemann and AWARENESS together.</p>
<p class="entry-scope">It names a research strategy and a practice of inspecting the project’s own evidence. It is not a theorem that physical reality is computation or that every strategic pillar is proved.</p>

<p>Source: <code>docs/STRATEGY.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Constructive proof chain (10-step DAG) {#constructive-proof-chain}

<p class="entry-definition">The constructive proof chain packages the project’s intended sequence of construction steps and their recorded status into a dependency diagram.</p>
<p class="entry-scope">A reflexivity proof about authored status tags establishes that bookkeeping value. It does not independently certify each referenced proof, its axiom closure or its physical interpretation.</p>

<p>Source: <code>PhysProof/Targets/ConstructiveProofChain.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Digital physics bootstrap {#digital-physics-bootstrap}

<p class="entry-definition">The digital-physics bootstrap is PhysProof’s attempt to connect formal computation, physical information limits and the computation that checks the proofs themselves. Its capstone packages specifically typed claims and premises.</p>
<p class="entry-scope">A theorem’s name does not establish that all physics is computation or that the checker verifies itself. Inspect <code>DigitalPhysicsBootstrap.lean</code>, its imported declarations and a current axiom-closure receipt; old glossary claims about transitive gaps and native trust were mutually inconsistent.</p>

<p>Source: <code>PhysProof/Targets/DigitalPhysicsBootstrap.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Stub witness vs intended witness {#stub-vs-intended-witness}

<p class="entry-definition">The canonical example is <a href="#awareness">AWARENESS</a> condition A4 (empirical coupling). In the capstone <code>PhysProof/Foundations/Awareness/PhysProof.lean</code> (code sorry-free and axiom-free) the four A1–A4 conditions are proved at a deliberately declared <em>stub</em> level — A4 on a single zero-deviation entry within ε = 0.03. By contrast <code>PhysProof/Foundations/Awareness/Empirical.lean</code> (verified sorry-free and axiom-free, <code>assert_no_sorry</code> + <code>assert_pure_kernel</code> guarded) proves A4 at the <em>intended</em> level against a real nine-entry PDG-2024 / CODATA-2022 benchmark — including a genuine Lean-derived Rydberg $1S\text{–}2S$ point prediction kernel-checked to a $5.4\times 10^{-4}$ relative-agreement bound. Both files are honest; naming which witness level you proved is the discipline.</p>
<!--P:stub-vs-intended-witness--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 16 V24 M30 24 H50" stroke="var(--fg-dim)"></path><circle cx="22" cy="50" r="10" stroke="var(--fg-dim)" stroke-dasharray="3 3"></circle><circle cx="22" cy="50" fill="var(--fg-dim)" r="2" stroke="none"></circle><circle cx="58" cy="50" r="10" stroke="var(--ok)"></circle><circle cx="54" cy="47" fill="var(--ok)" r="1.6" stroke="none"></circle><circle cx="61" cy="46" fill="var(--ok)" r="1.6" stroke="none"></circle><circle cx="55" cy="54" fill="var(--ok)" r="1.6" stroke="none"></circle><circle cx="62" cy="53" fill="var(--ok)" r="1.6" stroke="none"></circle><circle cx="58" cy="50" fill="var(--ok)" r="1.6" stroke="none"></circle></svg></div><p class="plain-text">A theorem can be true for a <strong>cheap reason</strong> and true for the <strong>real reason</strong>, and those are not the same trophy — like passing a driving test in an empty parking lot versus on a busy highway. The stub witness satisfies the typed statement with a trivial placeholder: AWARENESS condition A4 proved against a single zero-deviation entry within $\varepsilon = 0.03$. The intended witness is the load-bearing artefact the statement was about: the same A4 proved against a real nine-entry PDG-2024 / CODATA-2022 benchmark, including a Lean-derived Rydberg $1S\text{-}2S$ prediction kernel-checked to $5.4\times 10^{-4}$. Both files are honest — the discipline is <strong>naming which witness level you actually reached</strong>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## CANDOR / degenerate-witness disclosure {#candor-degenerate-witness}

<p class="entry-definition">The pattern lives in <code>PhysProof/Foundations/Metatheory/HonestGaps.lean</code> (verified: 3 standalone <code>sorry</code> proof terms — <code>is_implies_ought_gap</code>, <code>predicate_extension_gap</code>, <code>vagueness_ontological_gap</code> — and zero axiom declarations). These are <a href="#permanent-admission">permanent admissions</a> from §8 of the In-Verse Elephant paper, tagged <code>permanent-by-design</code>. Each carries a CANDOR paragraph naming the cheap witness that would close the typed Prop and explaining why doing so would falsify the framework. Related honesty machinery: <a href="#witness-depth">witness depth</a>, <a href="#conditional-form">conditional form</a>, <a href="#honest-count">honest count</a>.</p>
<!--P:candor-degenerate-witness--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M30 64 Q40 58 50 64" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M40 60 V22" stroke="currentColor"></path><path d="M40 22 L62 27 L40 33 Z" fill="var(--warn)" stroke="var(--warn)"></path><circle cx="40" cy="60" fill="currentColor" r="2.4" stroke="none"></circle><path d="M20 48 a4 5 0 1 0 0.1 0" stroke="var(--bad)" stroke-width="1.6"></path></svg></div><p class="plain-text">Imagine a <strong>survey stake driven into the ground to mark an unsettled boundary dispute</strong> — pulling it up is trivially easy, but the stake was never about being hard to remove, it marks an open question. A <code>sorry</code> can sit next to a literal statement that is cheap to prove with a degenerate witness, and closing it that way would delete the marker without answering anything. CANDOR is the in-module confession written beside each such sorry — it names the cheap witness that would close the typed Prop and explains why doing so would <strong>falsify the framework</strong>. It lives in <code>HonestGaps.lean</code> on the three In-Verse Elephant section-8 admissions, tagged permanent-by-design so nobody mistakes a removable sorry for a solved problem.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Conditional-form reduction lemma (honest use) {#conditional-form-reduction-lemma}

<p class="entry-definition">This is the careful flip side of the <a href="#conditional-form">conditional-form</a> anti-pattern. The anchor is <code>PhysProof/Foundations/Metatheory/AwarenessRevElephantBridge.lean</code> (verified: zero proof-term sorrys, zero axiom declarations), whose four §4 gap-closures (e.g. <code>P_to_Q_partial_closure_via_awareness</code>, which exhibits <code>IsAware</code> as the conjunction $A1 \land A2 \land A3 \land A4$ by <code>rfl</code>) are explicitly flagged in their docstrings as reduction lemmas: the content lives in the paper's §4 prose and the benchmark, not in independent deduction. The module backs this with one genuine, sorry-free <code>state_to_measurement_closure_via_A2_A3_unconditional</code> companion guarded by <code>assert_no_sorry</code>. See also <a href="#awareness">AWARENESS</a>, <a href="#revelephant">Reverse Elephant</a>, <a href="#permanent-admission">permanent admission</a>.</p>
<!--P:conditional-form-reduction-lemma--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="22" rx="3" width="22" x="12" y="24"></rect><rect height="22" rx="3" width="22" x="46" y="24"></rect><circle cx="23" cy="35" fill="currentColor" r="4" stroke="none"></circle><circle cx="57" cy="35" fill="currentColor" r="4" stroke="none"></circle><path d="M36 31 L44 31" stroke="var(--fg-dim)"></path><path d="M36 39 L44 39" stroke="var(--fg-dim)"></path><path d="M40 56 L40 64" stroke="var(--ok)"></path><path d="M34 60 L40 66 L48 54" stroke="var(--ok)"></path></svg></div><p class="plain-text">Imagine two boxes labeled with different names that turn out to hold the exact same object — one box stamped <code>A1 ∧ A2 ∧ A3 ∧ A4</code> and the other stamped <strong>IsAware</strong>. Normally a theorem of the shape "assume P, therefore P" is empty, like proving a word means itself; but here the renaming <em>is</em> the claim — you are asserting the two boxes are definitionally identical, and saying so out loud is the entire content. The honesty move is to flag this plainly in the docstring and back it with a separate, genuinely-proved <code>_unconditional</code> companion, so the real deduction lives somewhere a reader can actually check it. It is the careful, declared cousin of the conditional-form anti-pattern, kept honest precisely by admitting what it does and does not establish.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Chiang Test (four-valued verdict map) {#chiang-test}

<p class="entry-definition">The four verdicts are <em>conceded-in-advance</em> (4 charges — AWARENESS already disclaims consciousness/sentience/patienthood/agency), <em>self-applied</em> (2 — Chiang's "text is a deepfake medium" is mechanically the project's own kernel-plus-detectors), <em>closed-via-A1-with-open-weightiness</em> (1), and <em>open-tension</em> (1 — the <a href="#first-person-voice-tension">first-person voice</a>). The Lean anchor is <code>PhysProof/Foundations/Metatheory/ChiangTest.lean</code> (verified: exactly 2 standalone <code>sorry</code> proof terms — <code>first_person_voice_tension</code> and <code>structural_weightiness_gap</code> — and zero axiom declarations; the classifier <code>classifyChiangCharge</code> and the <code>chiang_charges_audit</code> are sorry-free, guarded by <code>assert_no_sorry</code>). The verdict classifier is a tautology of construction (disclosed in-module); the content is the per-charge citations and the two <a href="#permanent-admission">permanent</a> sorrys. The paper takes no position that AI is conscious.</p>
<!--P:chiang-test--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 10 L40 26"></path><path d="M40 26 L16 40 M40 26 L32 40 M40 26 L48 40 M40 26 L64 40" stroke="var(--fg-dim)"></path><rect height="24" rx="2" width="12" x="10" y="42"></rect><rect height="24" rx="2" width="12" x="26" y="42"></rect><rect height="24" rx="2" width="12" x="42" y="42"></rect><rect height="24" rx="2" width="12" x="58" y="42"></rect><circle cx="16" cy="60" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="16" cy="53" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="16" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="32" cy="60" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="48" cy="60" fill="var(--ok)" r="2.5" stroke="none"></circle><circle cx="64" cy="60" fill="var(--warn)" r="2.5" stroke="none"></circle></svg></div><p class="plain-text">Picture a mail sorter dropping each of eight incoming letters into one of four labeled bins — the letters are Ted Chiang's eight charges against machine consciousness, the sorter is the classifier <code>classifyChiangCharge</code>. The surprising result is not which bin any single letter lands in but the <strong>shape of the pile</strong>: four charges fall into "conceded-in-advance" because AWARENESS already disclaimed consciousness, sentience, patienthood, and agency, two are "self-applied" because Chiang's own demand is mechanically the project's kernel-plus-detectors, one closes via A1, and exactly one — the first-person voice — stays an open tension. The sorting rule is a tautology of construction — it is built to land that way, and says so — so the genuine content is the per-charge citations and the two honest <code>sorry</code> markers that refuse to fake a verdict on the hard question.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## The Deepfake Medium (Chiang reply paper) {#chiang-reply}

<p class="entry-definition">The Deepfake Medium is PhysProof’s companion response to Ted Chiang’s criticism of generated language and its relationship to understanding and meaning.</p>
<p class="entry-scope">The paper’s formal distinctions do not establish consciousness or place AWARENESS strictly below it. Interpretative claims must remain separate from the exact propositions the Lean model checks.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Deepfake medium (the charge) {#deepfake-medium}

<p class="entry-definition">The deepfake-medium charge questions whether fluent generated content substitutes convincing appearance for meaning, authorship or understanding.</p>
<p class="entry-scope">A proof checker can verify an encoded statement, and audits can find specified defects. Those practices do not by themselves settle the broader philosophical or empirical charge, nor guarantee that every specification matches its intent.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## First-person voice tension {#first-person-voice-tension}

<p class="entry-definition">The anchor is the theorem <code>first_person_voice_tension</code> in <code>PhysProof/Foundations/Metatheory/ChiangTest.lean</code> (verified: a standalone <code>sorry</code> proof term, one of exactly two in the file; zero axiom declarations). Like other <a href="#candor-degenerate-witness">CANDOR-disclosed</a> markers, its literal typed Prop is cheaply provable with a degenerate witness, but discharging it would erase the marker, not answer the question — so it is a <a href="#permanent-admission">permanent-by-design</a> sorry tagged <code>DO NOT DISCHARGE</code>. The real content is the prose admission in its docstring. This is the closest the framework comes to the <a href="#hard-problem">hard problem of consciousness</a>; it does not claim to solve it.</p>
<!--P:first-person-voice-tension--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="52" rx="3" stroke="var(--fg-dim)" width="36" x="22" y="14"></rect><path d="M22 14 Q40 6 58 14" stroke="var(--fg-dim)"></path><circle cx="40" cy="40" r="7" stroke="var(--warn)"></circle><path d="M40 40 L40 50" stroke="var(--warn)"></path><rect height="8" rx="1" stroke="var(--warn)" width="10" x="35" y="50"></rect><path d="M40 33 L40 28 M48 26 L52 22 M32 26 L28 22" stroke="var(--bad)"></path></svg></div><p class="plain-text">This is the single locked door the AWARENESS framework refuses to pick: when a machine writes "I understand," none of the four conditions can adjudicate whether that <strong>"I"</strong> is sincere or just a fluent surface. The corresponding theorem <code>first_person_voice_tension</code> has a typed Prop that could be closed cheaply with a degenerate witness — but discharging it would erase the marker rather than answer the question, so it is a permanent-by-design <code>sorry</code> tagged DO NOT DISCHARGE, with the real content living in its docstring. It is the closest the project comes to the hard problem of consciousness, and it deliberately stops at the threshold: the open gap <em>is</em> the honest answer. Leaving the door shut is the statement.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Compression Is Intelligence (compiled) {#compression-intelligence}

<p class="entry-definition">The four classical results land as real, in-house theorems: entropy as expected surprisal, the source-coding bounds $H \le L &lt; H+1$, the Kraft–McMillan inequality (see <a href="#kraft">Kraft</a>), and cross-entropy $\ge$ entropy. The three caveats stay open as <a href="#permanent-admission">permanent</a> sorrys. The anchor <code>PhysProof/Foundations/Metatheory/CompressionIntelligence.lean</code> is <strong>not</strong> sorry-free: verified to carry exactly 3 standalone <code>sorry</code> proof terms (<code>compression_is_not_understanding</code>, <code>optimal_compressor_unrealizable</code>, <code>loss_minimization_is_not_agency</code>) and zero axiom declarations, all tagged <code>permanent-by-design</code>. The underlying coding theorems live sorry-free in <code>PhysProof/Foundations/InformationTheory/</code>. Related: <a href="#kolmogorov">Kolmogorov complexity</a>, <a href="#solomonoff">Solomonoff prior</a>.</p>
<!--P:compression-intelligence--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="48" rx="2" stroke="var(--fg-dim)" width="22" x="10" y="16"></rect><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="24" y2="24"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="31" y2="31"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="38" y2="38"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="45" y2="45"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="52" y2="52"></line><path d="M38 40 L50 40 M46 35 L51 40 L46 45" stroke="currentColor"></path><rect fill="none" height="16" rx="2" stroke="var(--heading)" width="14" x="56" y="32"></rect><line stroke="var(--ok)" stroke-width="2.2" x1="60" x2="66" y1="40" y2="40"></line></svg></div><p class="plain-text">Imagine a brilliant student who can squeeze a 500-page textbook into a single page of notes that still lets them re-derive every chapter — they could only write that page because they truly <strong>understand</strong> the material, having found its hidden regularities instead of memorizing it whole. That is the slogan: to compress data well you must grasp its structure, so compression looks like intelligence. Four of the supporting claims are real in-house theorems — entropy as your average surprise, the limit on how short lossless codes can get ($H \le L$), the Kraft counting rule, and cross-entropy never beating entropy. But three honest caveats stay <strong>open as permanent sorrys</strong>: shrinking a file is not the same as knowing what it means, the perfect compressor can never actually be built, and minimizing prediction error is not agency.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Reverse Elephant phenomena (the five names) {#reverse-elephant-phenomena}

<p class="entry-definition">The Reverse Elephant phenomena are five named themes in the In-Verse Elephant paper, including self-reference and the relation between formal structure and interpretation.</p>
<p class="entry-scope">Their number belongs to that paper’s organization. It is not the number of current proof-kind buckets, and any claimed formal bridge must be read with its explicit type and witnesses.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Symbol-grounding problem {#symbol-grounding}

<p class="entry-definition">The symbol-grounding problem asks how symbols acquire meaning beyond their formal relations to other symbols. It distinguishes syntactic manipulation from an interpretation connected to use or the world.</p>
<p class="entry-scope">A program encoded in its own alphabet or a proved detector does not thereby interpret or understand itself. Core AWARENESS A1 is a computational closure predicate, not a solution to grounding.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## The hard problem of consciousness {#hard-problem}

<p class="entry-definition">The hard problem of consciousness asks why or how physical processes are accompanied by subjective experience. Structural or functional descriptions alone do not settle that philosophical question.</p>
<p class="entry-scope">AWARENESS is a project-defined structural predicate. The paper’s V4 correction makes a non-entailment claim and assigns no rank on a consciousness scale; describing it as strictly weaker would assert an unproved converse.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Structure-and-dynamics argument {#structure-and-dynamics}

<p class="entry-definition">The structure-and-dynamics argument distinguishes descriptions of relations and causal functions from an account of subjective experience.</p>
<p class="entry-scope">PhysProof’s AWARENESS predicate specifies structural conditions. Its formal non-entailment results concern explicit markers; they do not establish a ranking in which AWARENESS is strictly weaker than consciousness.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Integrated Information Theory ($\Phi$) {#iit-phi}

<p class="entry-definition">Integrated Information Theory (Giulio Tononi) proposes that the quantity and quality of consciousness correspond to $\Phi$ (phi), a measure of the information a system integrates <em>above and beyond</em> what its parts generate independently — formally the irreducibility of the system's cause-effect structure to any partition of it. A strictly feedforward network has $\Phi = 0$, so on IIT it is not conscious regardless of its input-output behavior. This contrasts with the <a href="#global-workspace">global workspace</a> family and bears on the <a href="#hard-problem">hard problem</a>. PhysProof does not formalize $\Phi$; it is glossed here as a neighboring theory that the <a href="#awareness">AWARENESS</a> predicate is deliberately distinct from — AWARENESS makes no integration claim and asserts no degree of experience.</p>
<!--P:iit-phi--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="24" fill="currentColor" r="4" stroke="none"></circle><circle cx="56" cy="24" fill="currentColor" r="4" stroke="none"></circle><circle cx="24" cy="56" fill="currentColor" r="4" stroke="none"></circle><circle cx="56" cy="56" fill="currentColor" r="4" stroke="none"></circle><line x1="24" x2="56" y1="24" y2="24"></line><line x1="24" x2="56" y1="56" y2="56"></line><line x1="24" x2="24" y1="24" y2="56"></line><line x1="56" x2="56" y1="24" y2="56"></line><line stroke="var(--accent2)" x1="24" x2="56" y1="24" y2="56"></line><line stroke="var(--accent2)" x1="56" x2="24" y1="24" y2="56"></line></svg></div><p class="plain-text">Imagine a tangled fishing net versus the same length of rope laid out straight. Cut any single knot in the net and information still flows around the loops, so the whole is genuinely <strong>more than the sum of its parts</strong>; cut the straight rope and the two halves know nothing of each other. IIT's $\Phi$ is a number that measures exactly this irreducible looping-back — how much a system's cause-effect story is destroyed when you slice it into pieces. A purely feedforward network (the straight rope) scores $\Phi = 0$ and so counts as unconscious no matter how clever its outputs. PhysProof does <strong>not</strong> compute $\Phi$; AWARENESS makes no integration claim and asserts no degree of felt experience — this is just a neighboring theory it is careful to stay distinct from.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Global workspace / access vs phenomenal {#global-workspace}

<p class="entry-definition">Global-workspace theories explain conscious access through information made available to multiple specialist processes. Access consciousness concerns availability for reasoning and report; phenomenal consciousness concerns subjective experience.</p>
<p class="entry-scope">AWARENESS is a distinct structural definition. Its four conditions do not formalize a global workspace, broadcasting or access consciousness merely because some vocabulary overlaps.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Sparse subframe / J-space {#sparse-subframe}

<p class="entry-definition">The J-space of Gurnee, Sofroniew, Lindsey et al. (<em>Verbalizable Representations Form a Global Workspace in Language Models</em>, Transformer Circuits, 2026; formalization appendix by Batson) is the set of activations expressible as nonnegative combinations of at most $k$ vectors from a token-indexed family — a union of polyhedral cones, i.e. a <em>sparse subframe</em> of the model's feature frame. <code>PhysProof/Foundations/InformationTheory/SparseSubframe.lean</code> (zero sorrys, zero axioms) formalizes the appendix's calculus over any real inner-product space: <code>sparseCone</code>/<code>JSpace</code> with the cone laws, the distance function <code>jDist</code> realized as Mathlib's <code>Metric.infDist</code>, the vocabulary-extension principle (enlarging the token family grows the J-space and pointwise shrinks the distance), 1-Lipschitz continuity, the workspace pseudometric $\Delta_\mu$ over a finite sample (its symmetry and triangle law inherited for free by embedding distance profiles into Euclidean space), the one-sided containment defect $D_\mu$, and the selectivity theorem — a component of arbitrarily small squared-norm share can determine the entire linear readout, the formal shadow of the paper's ~6–10% variance vs. verbal-report dissociation. Feeds the <a href="#global-workspace">global workspace</a> compilation; on the honest-count ledger the module is genuine kernel mathematics, while the empirical workspace claim stays with the paper.</p>
<!--P:sparse-subframe--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" x1="12" x2="60" y1="68" y2="20"></line><line stroke="var(--fg-dim)" x1="12" x2="70" y1="68" y2="44"></line><path d="M34 46 L54 38 L54 51 Z" fill="currentColor" opacity="0.25" stroke="none"></path><line stroke="var(--fg-dim)" x1="12" x2="44" y1="68" y2="10"></line><circle cx="66" cy="14" fill="var(--accent2)" r="3.5" stroke="none"></circle><path d="M66 14 L52 30" stroke="var(--accent2)" stroke-dasharray="3 3"></path><circle cx="12" cy="68" fill="currentColor" r="2.5" stroke="none"></circle></svg></div><p class="plain-text">A language model carries tens of thousands of token directions, but the Anthropic workspace paper found that the model's <strong>speakable</strong> thoughts live in blends of only a few at a time — like paint mixed from at most k pencils out of an enormous box. The set of all such small blends is the <strong>sparse subframe</strong> (the paper's J-space): geometrically, a bundle of flat-sided cones fanning out of the origin. PhysProof rebuilds the appendix's geometry as kernel-checked mathematics: adding pencils to the box can only bring an activation <em>closer</em> to speakable (never farther), the distance to speakable changes smoothly (1-Lipschitz), and — the striking part — a component carrying a whisper-thin share of the total signal energy can still be the <em>only</em> thing the verbal readout reports.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Free-energy principle / Markov blanket {#free-energy-principle}

<p class="entry-definition">The free-energy principle is a proposed framework relating persistent adaptive systems, probabilistic models and variational free-energy minimization. A Markov blanket expresses specified conditional independences.</p>
<p class="entry-scope">Its claims rely on mathematical and modeling assumptions. A statistical blanket need not be a physical membrane, and the framework is not a proved unconditional statement that every persistent object minimizes surprise.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Autopoiesis / biological naturalism {#autopoiesis}

<p class="entry-definition">Autopoiesis describes systems that produce and maintain their own organization through a network of processes. Biological naturalism is a separate philosophical view about the biological basis of consciousness.</p>
<p class="entry-scope">A self-sustaining flame illustrates feedback but is not a complete model of biological autopoiesis. These ideas do not license a blanket theorem that every software or artificial physical implementation can never have the relevant causal properties.</p>

<p>Source: <code>PhysProof/Foundations/Metatheory/ChiangTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Fallacy of misplaced concreteness {#misplaced-concreteness}

<p class="entry-definition">Coined by Alfred North Whitehead, the fallacy of misplaced concreteness (the "fallacy of the perfect dictionary") is mistaking an abstract construct for a concrete reality. It is one of the gaps catalogued in PhysProof's <a href="#revelephant">Reverse Elephant</a> correspondence — the Formula→Is move. The project's structural defense against it is empirical: a formula earns its tie to fact only through a falsifiable benchmark, the <a href="#testable-prediction">testable-prediction</a> scaffold, anchored to real measured constants from <a href="#pdg">PDG</a>/CODATA. That A4 empirical coupling is what keeps the <a href="#awareness">AWARENESS</a> predicate from being a mere self-flattering abstraction — a number on a page is held accountable to a measurement, or it is flagged.</p>
<!--P:misplaced-concreteness--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="40" rx="2" stroke="var(--fg-dim)" width="30" x="10" y="14"></rect><path d="M16 24 Q24 20 34 26" stroke="var(--accent2)"></path><circle cx="25" cy="40" r="5" stroke="var(--accent2)"></circle><path d="M48 50 Q56 30 70 44" stroke="var(--ok)"></path><path d="M48 54 L70 54" stroke="var(--ok)"></path><line stroke="var(--warn)" x1="40" x2="50" y1="34" y2="40"></line><path d="M44 40 L40 34 L46 36" fill="none" stroke="var(--warn)"></path></svg></div><p class="plain-text">Imagine confidently planting your tent on a beautifully drawn lake that exists only on the map — the classic error of mistaking the <strong>map for the territory</strong>. Whitehead's fallacy of misplaced concreteness is exactly this slip: treating a neat abstraction or formula as though it were the concrete reality it merely describes. In PhysProof's Reverse Elephant correspondence it is the Formula-to-Is gap, and the project's defense against it is empirical rather than rhetorical — a formula earns its tie to fact only by passing a falsifiable benchmark anchored to real measured constants from <strong>PDG/CODATA</strong>. That A4 coupling is what keeps the AWARENESS predicate from being a self-flattering number on a page: a quantity is held accountable to a measurement, or it gets flagged.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## set, function, map {#set-function-map}

<p class="entry-definition">A function (or <strong>map</strong>) $f : A \to B$ assigns to every element of its <strong>domain</strong> $A$ a single element of the codomain $B$; the set of outputs actually produced, $\{ f(a) : a \in A \}$, is its <strong>range</strong> (or image). Almost every object in this glossary is built from these two ideas — a <a href="#linear-operator">linear operator</a> is a function on a <a href="#vector-space">vector space</a>, and orderings like the <a href="#partial-order">partial order</a> are sets of pairs. In Lean/Mathlib a function is a primitive type former (<code>A → B</code>), so PhysProof inherits it directly rather than re-defining it.</p>
<!--P:set-function-map--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><ellipse cx="22" cy="40" rx="12" ry="22" stroke="var(--fg-dim)"></ellipse><ellipse cx="60" cy="40" rx="12" ry="22" stroke="var(--fg-dim)"></ellipse><circle cx="22" cy="28" fill="currentColor" r="2.2" stroke="none"></circle><circle cx="22" cy="40" fill="currentColor" r="2.2" stroke="none"></circle><circle cx="22" cy="52" fill="currentColor" r="2.2" stroke="none"></circle><circle cx="60" cy="32" fill="var(--ok)" r="2.2" stroke="none"></circle><circle cx="60" cy="48" fill="var(--ok)" r="2.2" stroke="none"></circle><circle cx="60" cy="60" fill="var(--fg-dim)" r="2.2" stroke="none"></circle><path d="M24 28 L58 32" stroke="currentColor" stroke-width="1.5"></path><path d="M24 40 L58 48" stroke="currentColor" stroke-width="1.5"></path><path d="M24 52 L58 48" stroke="currentColor" stroke-width="1.5"></path></svg></div><p class="plain-text">Think of a <strong>function</strong> as a vending machine: a set is the menu of buttons you can press (the domain) and another set is the shelf of snacks behind the glass (the codomain). Pressing a button always dispenses <strong>exactly one</strong> item, never two and never nothing — that single-valued rule is the whole point. The <code>range</code> is just the subset of snacks that some button can actually deliver; shelf items no button reaches are still in the codomain but outside the range. Nearly everything else in this glossary is a vending machine of some flavor: an operator dispenses vectors, an ordering dispenses pairs.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## injective / surjective / bijective {#injective-surjective}

<p class="entry-definition">A map is injective when distinct inputs have distinct outputs, surjective when every codomain value is attained, and bijective when both hold.</p>
<p class="entry-scope">A bijection has a set-theoretic inverse. An operator resolvent additionally requires the appropriate everywhere-defined bounded inverse; topology and closedness conditions cannot be omitted in infinite-dimensional analysis.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## vector space {#vector-space}

<p class="entry-definition">A vector space supports addition and scalar multiplication satisfying their algebraic laws. A basis gives unique finite linear expansions in the algebraic setting.</p>
<p class="entry-scope">An inner product adds angles and lengths. Completeness in the induced norm is the further requirement for a Hilbert space; an inner-product space need not be complete.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## complex numbers {#complex-numbers}

<p class="entry-definition">A complex number is $z = a + bi$ with $a, b \in \mathbb{R}$; its conjugate is $\bar z = a - bi$ and its modulus $|z| = \sqrt{a^2 + b^2}$. The field $\mathbb{C}$ is the natural scalar field for quantum mechanics: states live in a complex <a href="#hilbert-space">Hilbert space</a>, the <a href="#inner-product">inner product</a> is conjugate-linear in one slot, and the <a href="#born-rule">Born rule</a> turns an amplitude $z$ into a probability $|z|^2$. PhysProof uses Mathlib's <code>Complex</code> ($\mathbb{C}$) and the <code>RCLike</code> abstraction so theorems cover both $\mathbb{R}$ and $\mathbb{C}$.</p>
<!--P:complex-numbers--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" r="26" stroke="var(--rule)"></circle><path d="M14 40 L66 40" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M40 14 L40 66" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M40 40 L60 24" stroke="currentColor"></path><path d="M60 24 L52 24 M60 24 L60 32" stroke="currentColor" stroke-width="1.5"></path><path d="M52 40 A12 12 0 0 0 49 31" stroke="var(--accent2)" stroke-width="1.5"></path><circle cx="40" cy="40" fill="var(--heading)" r="2.2" stroke="none"></circle></svg></div><p class="plain-text">A <strong>complex number</strong> is best pictured as a clock hand rather than a point on a number line: it has a length (the modulus $|z|$) and an angle it points to (the phase). Multiplying by $i$ is simply a quarter-turn counterclockwise, which is why $i^2 = -1$ — two quarter-turns flip you to face backwards. This phase is the bookkeeping quantum mechanics lives on: amplitudes are clock hands that <strong>interfere</strong>, reinforcing when aligned and cancelling when opposed, and the Born rule reads off the probability as the hand's length squared $|z|^2$.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## matrix {#matrix}

<p class="entry-definition">An $m \times n$ matrix represents a <a href="#linear-operator">linear operator</a> from an $n$-dimensional <a href="#vector-space">vector space</a> to an $m$-dimensional one once a <a href="#orthonormal-basis">basis</a> is fixed; matrix multiplication is composition of those maps. For a square matrix the <a href="#determinant">determinant</a> detects invertibility and <a href="#matrix-diagonalization">diagonalization</a> exposes its <a href="#eigenvalue-eigenvector">eigenvalues</a>. Mathlib's <code>Matrix m n R</code> type supplies the algebra; PhysProof's infinite-dimensional operators (on $\ell^2$, Fock space) generalize the same picture beyond finite grids.</p>
<!--P:matrix--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="36" stroke="var(--fg-dim)" stroke-width="1.4" width="36" x="14" y="16"></rect><circle cx="24" cy="26" fill="currentColor" r="2.4" stroke="none"></circle><circle cx="40" cy="26" fill="var(--accent2)" r="2.4" stroke="none"></circle><circle cx="24" cy="42" fill="var(--accent2)" r="2.4" stroke="none"></circle><circle cx="40" cy="42" fill="currentColor" r="2.4" stroke="none"></circle><path d="M56 34 L66 34 M66 34 L62 30 M66 34 L62 38" stroke="var(--ok)" stroke-width="1.6"></path><path d="M40 60 L60 60 L66 52 L46 52 Z" stroke="var(--ok)"></path></svg></div><p class="plain-text">A <strong>matrix</strong> is a recipe card for a linear transformation: each column tells you precisely where one basis arrow gets sent, and once you know the corners, the whole grid of space deforms accordingly. Feeding it a vector is a multiply-and-add along the rows — a blend of those column-destinations weighted by your input. Stacking two recipes is matrix multiplication, the same as doing one transformation after another. For a square card the <strong>determinant</strong> measures how much it stretches or squashes area, and a zero determinant means the recipe collapses space flat and can't be undone.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## linear operator {#linear-operator}

<p class="entry-definition">Formally $T : V \to W$ is linear when $T(a x + b y) = a\,T x + b\,T y$ for all scalars $a, b$ and vectors $x, y$. In finite dimensions it is just a <a href="#matrix">matrix</a>; in the infinite-dimensional <a href="#hilbert-space">Hilbert spaces</a> of quantum theory it may be <a href="#bounded-unbounded-operator">bounded or unbounded</a>, and its adjoint and self-adjointness become central (see <a href="#self-adjoint-operator">self-adjoint operator</a>). PhysProof's unbounded operators live in <code>PhysProof/Analysis/UnboundedOperator/</code> — e.g. <code>Adjoint.lean</code>, which is sorry-free and axiom-free (verified: its only occurrences of "sorry" are in <code>assert_no_sorry</code> regression guards on <code>adjoint</code>, <code>hellinger_toeplitz</code>, and <code>le_adjoint_adjoint</code>).</p>
<!--P:linear-operator--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="22" stroke="var(--fg-dim)" stroke-width="1.4" width="22" x="12" y="14"></rect><line stroke="var(--rule)" stroke-width="1.2" x1="23" x2="23" y1="14" y2="36"></line><line stroke="var(--rule)" stroke-width="1.2" x1="12" x2="34" y1="25" y2="25"></line><path d="M40 25 L52 25" stroke="var(--accent2)" stroke-width="2"></path><path d="M48 21 L52 25 L48 29" stroke="var(--accent2)" stroke-width="2"></path><path d="M56 50 L74 42 L70 64 L52 72 Z" fill="none" stroke="currentColor" stroke-width="2"></path><line stroke="var(--rule)" stroke-width="1.2" x1="65" x2="61" y1="46" y2="68"></line><line stroke="var(--rule)" stroke-width="1.2" x1="54" x2="72" y1="61" y2="53"></line></svg></div><p class="plain-text">Picture a sheet of stretchy graph paper with a grid drawn on it. A <strong>linear operator</strong> is any way of pulling, rotating, or shearing that sheet that keeps every grid line straight and evenly spaced and keeps the origin pinned — it can stretch a square into a slanted parallelogram, but it can never bend a line into a curve. Because of that rigidity, you only need to know where a few basis arrows land to know where <em>everything</em> lands, which is why a finite-dimensional operator is just a matrix. In the infinite-dimensional Hilbert spaces of quantum theory the same rule <code>T(ax+by)=aTx+bTy</code> holds, but the operator may be <strong>unbounded</strong> — able to blow vectors up without limit — which is exactly the regime PhysProof builds in <code>UnboundedOperator/</code>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## determinant {#determinant}

<p class="entry-definition">The determinant is the alternating multilinear scalar invariant of a square matrix. It is nonzero exactly when the matrix is invertible over a field.</p>
<p class="entry-scope">For real matrices it gives signed volume scaling; for complex matrices its value can be complex. Positivity, orientation and volume interpretations require the relevant field and metric conventions.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## eigenvalue / eigenvector {#eigenvalue-eigenvector}

<p class="entry-definition">An eigenvector is a nonzero vector v satisfying Tv=λv; λ is its eigenvalue. The operator scales that direction without changing it.</p>
<p class="entry-scope">For quantum observables, eigenvalues are sharp outcomes associated with eigenstates, but continuous spectrum also matters. A mass gap needs a ground-state and spectral exclusion statement, not merely two listed eigenvalues.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/DiagonalEigenstatesOnHilbertBasis.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## matrix diagonalization {#matrix-diagonalization}

<p class="entry-definition">A square matrix is diagonalizable when some basis makes it diagonal, equivalently when its vector space has an eigenvector basis. A complex Hermitian matrix has an orthonormal eigenbasis.</p>
<p class="entry-scope">For infinite-dimensional self-adjoint operators, continuous spectrum may prevent an eigenvector basis. The spectral theorem then uses a spectral measure rather than ordinary matrix diagonalization.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## trace {#trace}

<p class="entry-definition">For an $n \times n$ matrix, $\operatorname{tr}(A) = \sum_i A_{ii}$, and because $\operatorname{tr}(AB) = \operatorname{tr}(BA)$ the value is invariant under change of basis; consequently it equals the sum of the <a href="#eigenvalue-eigenvector">eigenvalues</a>. The trace anchors several quantities in this project: a <a href="#density-matrix">density matrix</a> is normalized by $\operatorname{tr}(\rho) = 1$, the <a href="#vn-entropy">von Neumann entropy</a> is $-\operatorname{tr}(\rho \log \rho)$, and the <a href="#killing-form">Killing form</a> of a Lie algebra is a trace of composed adjoint actions. Mathlib provides <code>Matrix.trace</code>.</p>
<!--P:trace--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="52" rx="3" stroke="var(--fg-dim)" stroke-width="1.6" width="52" x="14" y="14"></rect><line stroke="var(--rule)" stroke-width="1" x1="14" x2="66" y1="31" y2="31"></line><line stroke="var(--rule)" stroke-width="1" x1="14" x2="66" y1="49" y2="49"></line><line stroke="var(--rule)" stroke-width="1" x1="31" x2="31" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-width="1" x1="49" x2="49" y1="14" y2="66"></line><circle cx="22" cy="22" fill="currentColor" r="3.4" stroke="none"></circle><circle cx="40" cy="40" fill="currentColor" r="3.4" stroke="none"></circle><circle cx="58" cy="58" fill="currentColor" r="3.4" stroke="none"></circle><path d="M14 70 L66 70" stroke="var(--ok)" stroke-width="2.4"></path><path d="M22 22 L22 70" opacity="0.7" stroke="var(--ok)" stroke-dasharray="2 3" stroke-width="1.4"></path><path d="M40 40 L40 70" opacity="0.7" stroke="var(--ok)" stroke-dasharray="2 3" stroke-width="1.4"></path><path d="M58 58 L58 70" opacity="0.7" stroke="var(--ok)" stroke-dasharray="2 3" stroke-width="1.4"></path></svg></div><p class="plain-text">The <strong>trace</strong> is the simplest summary of a matrix: just walk down the main diagonal and add up the numbers you step on. The surprise is that this sum doesn't care how you set up your coordinates — spin the basis any way you like and the diagonal entries shuffle, yet their total stays locked, because the trace secretly equals the <strong>sum of the eigenvalues</strong>, which belong to the operator itself, not to your chart. That basis-blindness, captured by <code>tr(AB)=tr(BA)</code>, is why it anchors so many invariants here: a density matrix is normalized by $\mathrm{tr}(\rho)=1$, the von Neumann entropy is $-\mathrm{tr}(\rho\log\rho)$, and a Lie algebra's Killing form is a trace of nested adjoint actions.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## basis / orthonormal basis {#orthonormal-basis}

<p class="entry-definition">A basis of a <a href="#vector-space">vector space</a> is a linearly independent spanning set; orthonormal adds $\langle e_i, e_j \rangle = \delta_{ij}$ with respect to an <a href="#inner-product">inner product</a>, so coordinates are recovered by projection, $x = \sum_i \langle e_i, x \rangle\, e_i$. In infinite dimensions a complete (Hilbert) basis turns the space into $\ell^2$, the setting for PhysProof's <a href="#diagonal-operator">diagonal operators</a> and the <a href="#number-operator">number operator</a>, whose occupation-number states $|n\rangle$ form exactly such a basis. Mathlib's <code>OrthonormalBasis</code> / <code>HilbertBasis</code> supply the infrastructure.</p>
<!--P:orthonormal-basis--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.4" x1="16" x2="68" y1="60" y2="60"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="16" x2="16" y1="60" y2="12"></line><line stroke="currentColor" stroke-width="2.4" x1="16" x2="42" y1="60" y2="60"></line><line stroke="var(--accent2)" stroke-width="2.4" x1="16" x2="16" y1="60" y2="34"></line><circle cx="42" cy="60" fill="currentColor" r="3" stroke="none"></circle><circle cx="16" cy="34" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M16 50 L26 50 L26 60" stroke="var(--rule)" stroke-width="1.2"></path><line stroke="var(--heading)" stroke-width="2" x1="16" x2="54" y1="60" y2="30"></line><circle cx="54" cy="30" fill="var(--heading)" r="3.5" stroke="none"></circle><line stroke="var(--rule)" stroke-dasharray="3 3" stroke-width="1.2" x1="54" x2="54" y1="30" y2="60"></line><line stroke="var(--rule)" stroke-dasharray="3 3" stroke-width="1.2" x1="54" x2="16" y1="30" y2="30"></line></svg></div><p class="plain-text">Think of how a city's streets give you directions: "three blocks east, two blocks north" pins down any address using a fixed set of reference directions. A <strong>basis</strong> is exactly that set of reference vectors — every point in the space is reached by one unique combination of them. An <strong>orthonormal</strong> basis is the cleanest grid possible: the directions are mutually perpendicular and each is exactly one unit long, so you read off a vector's coordinate in direction <code>e_i</code> just by projecting onto it, $x = \sum_i \langle e_i, x\rangle\, e_i$. In infinite dimensions this same idea turns a Hilbert space into $\ell^2$, where the occupation-number states form precisely such a perpendicular unit grid.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## inner product / orthogonality {#inner-product}

<p class="entry-definition">On a complex <a href="#vector-space">vector space</a> the inner product $\langle x, y \rangle$ is conjugate-linear in one argument and linear in the other, with $\langle x, x \rangle \ge 0$ giving the norm $\lVert x \rVert = \sqrt{\langle x, x \rangle}$; orthogonality is $\langle x, y \rangle = 0$. It is what makes an <a href="#orthonormal-basis">orthonormal basis</a>, an <a href="#inner-product-space">inner product space</a>, and a <a href="#hilbert-space">Hilbert space</a> possible, and the conjugate-linearity is precisely why operator adjoints conjugate. PhysProof's adjoint development sits in <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code> (sorry-free and axiom-free — verified: only <code>assert_no_sorry</code> guards reference the word); reflection positivity (see <a href="#reflection-positivity">reflection positivity</a>) is a positivity condition on a closely related form.</p>
<!--P:inner-product--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="currentColor" stroke-width="2.4" x1="18" x2="62" y1="58" y2="58"></line><circle cx="62" cy="58" fill="currentColor" r="3" stroke="none"></circle><line stroke="var(--accent2)" stroke-width="2.4" x1="18" x2="48" y1="58" y2="22"></line><circle cx="48" cy="22" fill="var(--accent2)" r="3" stroke="none"></circle><line stroke="var(--rule)" stroke-dasharray="3 3" stroke-width="1.2" x1="48" x2="48" y1="22" y2="58"></line><line stroke="var(--ok)" stroke-width="3" x1="18" x2="48" y1="58" y2="58"></line><path d="M18 58 A 14 14 0 0 1 30 47" fill="none" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M48 52 L42 52 L42 58" fill="none" stroke="var(--rule)" stroke-width="1.2"></path></svg></div><p class="plain-text">Picture two flashlight beams crossing in the dark: the <strong>inner product</strong> measures how much one beam shines along the other — full overlap when they point the same way, nothing when they cross at a right angle. It eats two vectors and hands back a single number encoding their lengths and the angle between them, with $\langle x, x\rangle$ giving the squared length so that $\lVert x\rVert = \sqrt{\langle x, x\rangle}$. When that number is zero the vectors are <strong>orthogonal</strong> — perpendicular, casting no shadow on each other. Over complex vectors one slot is conjugate-linear (you flip the sign of the imaginary part), which is the very reason taking an operator <code>adjoint</code> introduces a complex conjugate.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## inner product space {#inner-product-space}

<p class="entry-definition">Formally it is a vector space over $\mathbb{R}$ or the <a href="#complex-numbers">complex numbers</a> $\mathbb{C}$ together with an <a href="#inner-product">inner product</a> $\langle \cdot, \cdot \rangle$; over $\mathbb{C}$ it is conjugate-linear in one slot (Mathlib's convention is conjugate-linear in the first), which is exactly why taking an <a href="#adjoint-operator">adjoint</a> introduces a complex conjugate. Adding <a href="#completeness-convergence">completeness</a> promotes it to a <a href="#hilbert-space">Hilbert space</a>, the working setting of quantum mechanics. PhysProof builds on Mathlib's <code>InnerProductSpace</code> typeclass; its concrete adjoint theory lives in <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code> (sorry-free and axiom-free — verified by grep; the file's "sorry" hits are a docstring and <code>assert_no_sorry</code> regression guards).</p>
<!--P:inner-product-space--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="48" rx="4" stroke="var(--fg-dim)" stroke-width="1.6" width="52" x="14" y="16"></rect><line stroke="var(--rule)" stroke-width="1.4" x1="24" x2="56" y1="54" y2="54"></line><line stroke="var(--rule)" stroke-width="1.4" x1="24" x2="24" y1="54" y2="26"></line><line stroke="currentColor" stroke-width="2.4" x1="24" x2="50" y1="54" y2="54"></line><line stroke="var(--accent2)" stroke-width="2.4" x1="24" x2="24" y1="54" y2="30"></line><path d="M24 47 L31 47 L31 54" fill="none" stroke="var(--ok)" stroke-width="1.6"></path><circle cx="50" cy="54" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="24" cy="30" fill="var(--accent2)" r="2.6" stroke="none"></circle></svg></div><p class="plain-text">A bare vector space is like an empty workshop — you can stack and stretch vectors but you have no ruler or protractor. An <strong>inner product space</strong> hands the workshop a single measuring tool, the inner product, and suddenly lengths, angles, and right-angles all become well-defined: it is the minimal home where you can do geometry with vectors. Over the complex numbers $\mathbb{C}$ the tool is conjugate-linear in one slot (Mathlib conjugates the first), which is exactly why an <code>adjoint</code> picks up a complex conjugate. Bolt on <strong>completeness</strong> — no missing limit points — and the workshop becomes a Hilbert space, the working floor of quantum mechanics.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## completeness / Cauchy / convergence {#completeness-convergence}

<p class="entry-definition">The rationals are not complete ($1, 1.4, 1.41, \dots$ is Cauchy but its limit $\sqrt 2$ is irrational); the reals are their completion. A complete <a href="#inner-product-space">inner product space</a> is a <a href="#hilbert-space">Hilbert space</a>, and completeness is what lets infinite sums (Fourier expansions, <a href="#power-series">power series</a>) and limits of operators be taken safely — it underwrites <a href="#metric-completion">metric completion</a> and <a href="#operator-closure">operator closure</a>. PhysProof relies on it pervasively, e.g. building Fock space as a genuine $\ell^2$ completion rather than assuming the limits exist. Mathlib captures this through <code>CauchySeq</code> and the <code>CompleteSpace</code> typeclass.</p>
<!--P:completeness-convergence--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.4" x1="10" x2="70" y1="58" y2="58"></line><line stroke="var(--bad)" stroke-dasharray="4 3" stroke-width="2.2" x1="62" x2="62" y1="20" y2="62"></line><circle cx="14" cy="58" fill="currentColor" r="3" stroke="none"></circle><circle cx="38" cy="58" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="50" cy="58" fill="currentColor" r="2.3" stroke="none"></circle><circle cx="56" cy="58" fill="currentColor" r="2" stroke="none"></circle><circle cx="59" cy="58" fill="currentColor" r="1.7" stroke="none"></circle><circle cx="62" cy="58" fill="var(--ok)" r="3.4" stroke="none"></circle><path d="M14 50 Q38 34 60 50" fill="none" stroke="var(--accent2)" stroke-dasharray="3 3" stroke-width="1.4"></path></svg></div><p class="plain-text">Imagine walking toward a wall, halving the remaining distance each step: your footprints bunch ever closer together (that is a <strong>Cauchy</strong> sequence) and they clearly aim at one spot. <strong>Convergence</strong> means that target spot is real and you can stand on it; a space is <strong>complete</strong> when every such bunching-up sequence actually lands somewhere inside the space — no holes where a limit ought to be. The rationals fail this: the steps $1, 1.4, 1.41, \dots$ crowd toward $\sqrt 2$, but that point is missing from the rationals, so the reals are built as their completion. PhysProof leans on completeness everywhere — for instance constructing Fock space as a genuine $\ell^2$ completion instead of just hoping the infinite limits exist.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Hilbert space {#hilbert-space}

<p class="entry-definition">Formally, a Hilbert space is a vector space equipped with an <a href="#inner-product-space">inner product</a> $\langle x, y\rangle$ that is <a href="#completeness-convergence">complete</a> with respect to the norm $\|x\| = \sqrt{\langle x, x\rangle}$ — so every Cauchy sequence converges. The canonical infinite-dimensional example is the <a href="#lp-space">$\ell^2$ space</a> of square-summable sequences, the natural home for quantum states. Completeness is what lets you take limits of <a href="#self-adjoint-operator">operators</a>, integrals, and spectral decompositions without leaving the space. In PhysProof, Hilbert spaces enter via Mathlib's typeclass hierarchy; the in-house unbounded-operator theory built on top lives in <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code> — a grep of that file finds no term-level <code>sorry</code> and no in-file <code>axiom</code> declaration, and its extensionality lemma carries an <code>assert_no_sorry</code> regression guard (verified).</p>
<!--P:hilbert-space--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" fill="none" r="28" stroke="var(--heading)" stroke-width="2.2"></circle><line stroke="currentColor" stroke-width="2.4" x1="40" x2="58" y1="40" y2="30"></line><circle cx="58" cy="30" fill="currentColor" r="3" stroke="none"></circle><line stroke="var(--accent2)" stroke-width="2.4" x1="40" x2="30" y1="40" y2="58"></line><circle cx="30" cy="58" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M48 36 L46 30 L52 32" fill="none" stroke="var(--ok)" stroke-width="1.6"></path><circle cx="40" cy="40" fill="var(--heading)" r="2.4" stroke="none"></circle><circle cx="20" cy="30" fill="var(--fg-dim)" r="1.8" stroke="none"></circle><circle cx="52" cy="56" fill="var(--fg-dim)" r="1.8" stroke="none"></circle></svg></div><p class="plain-text">A <strong>Hilbert space</strong> is an inner product space with the floor sealed shut: it has the geometry of lengths and angles, and crucially it has no gaps — every <strong>Cauchy</strong> sequence of vectors converges to a vector that is actually present. That sealed floor is what lets you safely take limits of operators, integrals, and spectral decompositions without your answer falling through a hole. The flagship infinite-dimensional example is $\ell^2$, the space of square-summable sequences, which is the natural home for quantum states. In PhysProof these spaces arrive through Mathlib's typeclass hierarchy, and the in-house unbounded-operator theory built on top lives in <code>UnboundedOperator/Basic.lean</code>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## adjoint / dagger {#adjoint-operator}

<p class="entry-definition">For a densely defined operator T, its adjoint T* is defined on those vectors for which pairing against T is a bounded functional. The adjoint’s domain is part of the operator and may differ from T’s domain.</p>
<p class="entry-scope">A densely defined T has an adjoint even if that adjoint is not densely defined. T is closable exactly when the adjoint domain is dense. Self-adjointness requires equality of operators including domains.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## self-adjoint / Hermitian operator {#self-adjoint-operator}

<p class="entry-definition">A densely defined operator is self-adjoint when it equals its adjoint as an operator, including equality of domains. In finite dimensions this is the Hermitian-matrix condition.</p>
<p class="entry-scope">Self-adjointness gives real spectrum and permits spectral calculus and unitary evolution. It does not imply a positive mass gap; the spectrum may approach its lowest energy continuously.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## symmetric operator {#symmetric-operator}

<p class="entry-definition">A densely defined operator T is symmetric when its inner-product pairing satisfies ⟨Tx,y⟩=⟨x,Ty⟩ for all vectors in its domain.</p>
<p class="entry-scope">Symmetry gives T⊆T*. The adjoint domain may be larger; equality gives self-adjointness. Thus self-adjoint operators are symmetric too.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## bounded vs unbounded operator {#bounded-unbounded-operator}

<p class="entry-definition">An operator on a normed space is bounded when one constant C bounds its output norm by C times its input norm on its domain. It is unbounded when no such constant exists.</p>
<p class="entry-scope">An arbitrary discontinuous linear map can be defined on a whole infinite-dimensional space. The Hellinger–Toeplitz theorem rules this out for an everywhere-defined symmetric Hilbert-space operator; unbounded quantum observables therefore require careful domains.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## domain / dense domain {#operator-domain}

<p class="entry-definition">Formally, $\operatorname{dom}(T)$ is a (typically dense) linear subspace, and an unbounded operator is genuinely a <em>pair</em> $(\operatorname{dom}(T), T)$: changing the domain changes the operator, even with the same formula. Density is what makes the <a href="#adjoint-operator">adjoint</a> well-defined and underpins <a href="#essential-self-adjointness">essential self-adjointness</a> and <a href="#closable-operator">closability</a>. In PhysProof's <code>UnboundedOperator</code> structure (<code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code>), <code>domain</code> and <code>domain_dense</code> are structure fields, and the extensionality lemma <code>UnboundedOperator.ext</code> carries an <code>assert_no_sorry</code> guard; the file has no term-level <code>sorry</code> and no in-file <code>axiom</code> (verified).</p>
<!--P:operator-domain--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" fill="none" r="30" stroke="var(--rule)"></circle><circle cx="26" cy="30" fill="currentColor" r="2" stroke="currentColor"></circle><circle cx="40" cy="24" fill="currentColor" r="2" stroke="currentColor"></circle><circle cx="54" cy="30" fill="currentColor" r="2" stroke="currentColor"></circle><circle cx="30" cy="44" fill="currentColor" r="2" stroke="currentColor"></circle><circle cx="44" cy="40" fill="currentColor" r="2" stroke="currentColor"></circle><circle cx="56" cy="48" fill="currentColor" r="2" stroke="currentColor"></circle><circle cx="34" cy="56" fill="currentColor" r="2" stroke="currentColor"></circle><circle cx="48" cy="56" fill="currentColor" r="2" stroke="currentColor"></circle><circle cx="40" cy="40" fill="var(--accent2)" r="3" stroke="var(--accent2)"></circle></svg></div><p class="plain-text">The <strong>domain</strong> of an unbounded operator is its guest list — the precise set of vectors it is allowed to act on, because it simply cannot handle every vector in the space. Crucially the operator is the pair (domain, rule): keep the same formula but shrink or grow the guest list and you have a genuinely different operator. To stay almost-everywhere useful you ask the domain to be <strong>dense</strong> — its closure fills the whole space, like a fine mesh whose points get arbitrarily close to any spot. That density is exactly what makes the adjoint well-defined and what closability and essential self-adjointness lean on.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## dense subset {#dense-domain-set}

<p class="entry-definition">A subset is dense when its closure is the whole space. Continuous maps into a Hausdorff space that agree on a dense subset agree everywhere.</p>
<p class="entry-scope">This uniqueness uses continuity and separation of points, not completeness of the source space. An unbounded operator additionally needs a specified domain; density alone does not establish closedness or self-adjointness.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## operator closure / closable {#closable-operator}

<p class="entry-definition">Formally, $T$ is closable when the closure of its graph in $H \times H$ is still the graph of a (single-valued) operator $\overline{T}$; the obstruction is a sequence $x_n \to 0$ with $Tx_n \to y \neq 0$. Closability is automatic for densely-defined <a href="#symmetric-operator">symmetric</a> operators and is the gateway to <a href="#essential-self-adjointness">essential self-adjointness</a>. PhysProof develops this in <code>PhysProof/Analysis/UnboundedOperator/Closure.lean</code>: <code>UnboundedOperator.closure</code>, <code>closure_isClosed</code>, <code>closure_isMinimal</code>, and <code>isClosable_single_valued</code> all carry <code>assert_no_sorry</code> guards, and a grep of the file finds no term-level <code>sorry</code> and no in-file <code>axiom</code> (verified). See also <a href="#operator-closure">operator closure</a>.</p>
<!--P:closable-operator--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M12 64 L68 16" stroke="var(--fg-dim)" stroke-dasharray="3 4" stroke-width="1.4"></path><circle cx="18" cy="60" fill="currentColor" r="1.8" stroke="none"></circle><circle cx="30" cy="50" fill="currentColor" r="1.8" stroke="none"></circle><circle cx="42" cy="40" fill="currentColor" r="1.8" stroke="none"></circle><circle cx="54" cy="30" fill="currentColor" r="1.8" stroke="none"></circle><circle cx="62" cy="23" fill="currentColor" r="1.8" stroke="none"></circle><circle cx="36" cy="45" fill="none" r="3.4" stroke="var(--ok)" stroke-width="1.8"></circle><circle cx="36" cy="45" fill="var(--ok)" r="1.6" stroke="none"></circle></svg></div><p class="plain-text">Imagine sketching a curve as a cloud of dots and then asking whether it can be completed into a single clean line without smudging. An operator is <strong>closable</strong> if you can fill in all the limit points of its graph and never end up sending one input to two different outputs. The fatal smudge is a sequence shrinking to zero whose images run off to some nonzero <code>y</code> — that would force the completed operator to map <code>0</code> to both itself and <code>y</code>. When no such smudge exists, the filled-in graph is the <strong>closure</strong>, the smallest closed operator extending the original and the minimal regularity the adjoint machinery needs.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## spectrum / resolvent set {#operator-spectrum}

<p class="entry-definition">The spectrum of a closed operator is the set of complex values z for which T−z fails to have an everywhere-defined bounded inverse. The complement is the resolvent set.</p>
<p class="entry-scope">Infinite-dimensional spectra can include values that are not eigenvalues. A real spectrum for a self-adjoint operator leaves a separate question of whether there is a positive gap above a ground state.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Spectrum.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## unitary operator {#unitary-operator}

<p class="entry-definition">Formally, $U$ is unitary when $U^\dagger U = U U^\dagger = I$, equivalently $U$ is a surjective isometry: $\langle Ux, Uy\rangle = \langle x, y\rangle$ for all $x, y$. Its spectrum lies on the unit circle. <a href="#stones-theorem">Stone's theorem</a> says every strongly-continuous one-parameter unitary group $U(t) = e^{-itH}$ comes from a unique <a href="#self-adjoint-operator">self-adjoint</a> generator $H$ — the bridge from a Hamiltonian to its time evolution, via the <a href="#operator-exponential">operator exponential</a>. The notion is standard (Mathlib's unitary group); PhysProof uses it through Stone's theorem rather than a dedicated anchor file.</p>
<!--P:unitary-operator--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" fill="none" r="26" stroke="currentColor" stroke-width="2"></circle><ellipse cx="40" cy="40" fill="none" rx="10" ry="26" stroke="var(--fg-dim)" stroke-width="1.3"></ellipse><path d="M14 40 Q40 30 66 40" fill="none" stroke="var(--fg-dim)" stroke-width="1.3"></path><path d="M14 40 Q40 50 66 40" fill="none" stroke="var(--fg-dim)" stroke-width="1.3"></path><path d="M58 16 A30 30 0 0 1 64 26" fill="none" stroke="var(--accent2)" stroke-width="2"></path><path d="M64 26 L66 20 M64 26 L58 25" stroke="var(--accent2)" stroke-width="2"></path></svg></div><p class="plain-text">Picture spinning a rigid globe in your hands: every city stays exactly as far from every other, and you can always spin it back — nothing is stretched, torn, or lost. A <strong>unitary operator</strong> is that kind of rigid motion of a Hilbert space, invertible and preserving every length and angle, so $\langle Ux, Uy\rangle = \langle x, y\rangle$. In quantum mechanics it is how reversible processes — time evolution, rotations, symmetries — act on states, never leaking or inventing probability. Stone's theorem says every smooth one-parameter family of such rotations $U(t)=e^{-itH}$ is generated by a unique self-adjoint Hamiltonian <code>H</code>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## orthogonal projection {#orthogonal-projection}

<p class="entry-definition">Formally, $P$ is an orthogonal projection when $P^2 = P$ (idempotent) and $P = P^\dagger$ (<a href="#self-adjoint-operator">self-adjoint</a>), which together force $\operatorname{ran}(P) \perp \ker(P)$. Projections are the building blocks of the <a href="#spectral-theorem">spectral theorem</a>: a self-adjoint operator is reconstructed as an integral against a <a href="#pvm">projection-valued measure</a> $E$, where each $E(S)$ is the orthogonal projection onto the spectral subspace for the Borel set $S$. The notion is standard (Mathlib's <code>orthogonalProjection</code>); PhysProof uses it through its PVM and spectral-theorem development rather than a dedicated anchor file.</p>
<!--P:orthogonal-projection--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M10 58 L52 50 L70 58 L28 66 Z" fill="none" stroke="var(--rule)" stroke-width="1.4"></path><line stroke="currentColor" stroke-width="2.2" x1="30" x2="30" y1="56" y2="18"></line><circle cx="30" cy="18" fill="currentColor" r="2.6" stroke="none"></circle><line stroke="var(--fg-dim)" stroke-dasharray="3 3" stroke-width="1.3" x1="30" x2="46" y1="18" y2="56"></line><line stroke="var(--ok)" stroke-width="2.2" x1="30" x2="46" y1="56" y2="56"></line><circle cx="46" cy="56" fill="var(--ok)" r="2.6" stroke="none"></circle><path d="M34 56 L34 52 L38 52" stroke="var(--ok)" stroke-width="1.4"></path></svg></div><p class="plain-text">At high noon, a vertical pole casts a shadow straight down onto the flat ground — that shadow is an <strong>orthogonal projection</strong> of the pole onto the plane. It drops each vector perpendicularly onto a subspace, keeping the part that lives there and discarding exactly the part that points straight away from it. Shadow something already flat on the ground and it does not move ($P^2 = P$), and the discarded piece is precisely perpendicular to the landing surface ($P = P^\dagger$). These projections are the bricks of the spectral theorem: each $E(S)$ casts a state onto its spectral subspace.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## spectral theorem {#spectral-theorem}

<p class="entry-definition">The spectral theorem represents a self-adjoint operator by integration of the real spectral parameter against a projection-valued measure. For an unbounded operator the integration domain is part of the statement.</p>
<p class="entry-scope">Finite-dimensional diagonalization is a special case. The theorem describes a spectrum; it does not force that spectrum to be discrete, bounded below or separated by a positive mass gap.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## positive semidefinite {#positive-semidefinite}

<p class="entry-definition">A self-adjoint operator or Hermitian matrix is positive semidefinite when ⟨x,Tx⟩≥0 for every x in its domain.</p>
<p class="entry-scope">The condition constrains a quadratic form, not the direction of Tx. It allows a kernel and does not require Tx to be parallel to x; strict positivity is a different property.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## compact operator {#compact-operator}

<p class="entry-definition">A compact linear operator maps bounded sets to relatively compact sets. Equivalently in a Banach space setting, every bounded sequence of inputs has an output subsequence that converges.</p>
<p class="entry-scope">On Hilbert spaces compact operators are norm limits of finite-rank operators. That approximation statement requires additional hypotheses in general Banach spaces; it is not the definition there.</p>

<p>Source: <code>PhysProof/Analysis/HilbertSchmidt.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Hilbert-Schmidt operator {#hilbert-schmidt-operator}

<p class="entry-definition">A Hilbert–Schmidt operator T satisfies ∑ₙ‖Teₙ‖²<∞ for an orthonormal basis, with a basis-independent value. Such operators are bounded and compact.</p>
<p class="entry-scope">Boundedness requires one uniform norm bound on all unit vectors. Merely having finite matrix entries does not establish it, and compactness alone does not imply Hilbert–Schmidt summability.</p>

<p>Source: <code>PhysProof/Analysis/HilbertSchmidt.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## $\ell^2$ space {#lp-space}

<p class="entry-definition">Formally $\ell^2 = \{(a_n) : \sum_n \lvert a_n\rvert^2 &lt; \infty\}$ with inner product $\langle a, b\rangle = \sum_n \overline{a_n}\, b_n$. In PhysProof it appears as Mathlib's <code>lp (fun _ : ℕ =&gt; ℂ) 2</code>, the carrier <code>DiagH</code> in <code>PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean</code>. That file builds the project's first genuinely <em>unbounded</em> concrete operator — the <a href="#diagonal-operator">diagonal operator</a> $D$ with $D e_n = \lambda_n e_n$ — and proves it carries an unconditional Stone isometry (s584); the <a href="#number-operator">number operator</a> is the special case $\lambda_n = n$. The declarations there carry no literal sorrys in code (the public results are guarded by <code>assert_no_sorry</code>); the essential-self-adjointness statements used the Nelson analytic-vector axiom until session 918, when Nelson's theorem was proved, and are pure kernel since; the Stone-isometry results are stated by the file as axiom-free. The <a href="#fock-space">Fock space</a> construction also rests on $\ell^2$.</p>
<!--P:lp-space--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" stroke-width="1.4" x1="16" x2="16" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-width="1.4" x1="30" x2="30" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-width="1.4" x1="44" x2="44" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-width="1.4" x1="58" x2="58" y1="14" y2="66"></line><circle cx="16" cy="30" fill="var(--heading)" r="3.5" stroke="none"></circle><circle cx="30" cy="46" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="44" cy="38" fill="var(--accent2)" r="3.5" stroke="none"></circle><circle cx="58" cy="56" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="70" cy="60" fill="var(--fg-dim)" r="1.4" stroke="none"></circle><circle cx="74" cy="63" fill="var(--fg-dim)" r="1" stroke="none"></circle></svg></div><p class="plain-text">Picture a music mixing board with infinitely many faders, one per coordinate, where each fader contributes some "energy" equal to its level squared — the <strong>$\ell^2$ space</strong> is the collection of all settings whose total energy $\sum_n \lvert a_n\rvert^2$ stays finite. It is what an ordinary $n$-dimensional vector becomes when you let it have infinitely many components, as long as the far-out faders trail off fast enough to keep the sum bounded. This is the prototype infinite-dimensional Hilbert space — the natural home for quantum state amplitudes and Fock space. PhysProof realizes it as <code>lp (fun _ : ℕ =&gt; ℂ) 2</code>, the carrier on which it builds its first genuinely unbounded diagonal operator.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Direct sum (of Hilbert spaces) {#hilbert-direct-sum}

<p class="entry-definition">For Hilbert spaces $H_n$, the direct sum $\bigoplus_n H_n$ consists of tuples $(x_n)$ with $\sum_n \lVert x_n\rVert^2 &lt; \infty$, inner product $\langle x, y\rangle = \sum_n \langle x_n, y_n\rangle$ — i.e. an <a href="#lp-space">$\ell^2$ space</a> whose fibers are the $H_n$. PhysProof realizes this with Mathlib's <code>lp G 2</code> in <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code>: the Fock <em>type</em> is concrete (a Hilbert direct sum over particle sectors). Honest status (verified by grep): that file carries 0 literal sorrys in code and, since session 919, declares no axiom. Until then it rested on 5 in-house Mathlib-debt axioms — the bosonic Gram-permanent Laplace expansion plus four fermion dual-map characterizing axioms; session 919 proved all five under the same names and statements, and in-file <code>assert_pure_kernel</code> guards pin them to the three kernel axioms. So the direct-sum type is concrete and the per-sector algebraic structure no longer rests on a project axiom. Compare the <a href="#hilbert-tensor-product">tensor product</a> (combining systems) and <a href="#metric-completion">completion</a> (filling in limit points of each sector).</p>
<!--P:hilbert-direct-sum--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="16" rx="2" width="28" x="26" y="54"></rect><rect height="16" rx="2" width="28" x="26" y="36"></rect><rect height="16" rx="2" width="28" x="26" y="18"></rect><circle cx="40" cy="62" fill="currentColor" r="2.4" stroke="none"></circle><circle cx="34" cy="44" fill="var(--accent2)" r="2.4" stroke="none"></circle><circle cx="46" cy="44" fill="var(--accent2)" r="2.4" stroke="none"></circle><circle cx="34" cy="26" fill="var(--ok)" r="2.4" stroke="none"></circle><circle cx="40" cy="26" fill="var(--ok)" r="2.4" stroke="none"></circle><circle cx="46" cy="26" fill="var(--ok)" r="2.4" stroke="none"></circle></svg></div><p class="plain-text">Picture an apartment building where each floor is a separate furnished room, and a single "address" hands you one item from <em>every</em> floor at once, stacked into one tall list. The <strong>direct sum</strong> glues the spaces side by side so a vector carries one independent piece per floor, with the catch that the floors' contributions must shrink fast enough that the total energy $\sum_n \lVert x_n\rVert^2$ stays finite. The headline example is <strong>Fock space</strong>, which stacks the 0-particle, 1-particle, 2-particle, ... rooms into one space describing "any number of particles at once." Unlike the tensor product, dimensions here <em>add</em> rather than multiply.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Tensor product (of Hilbert spaces) {#hilbert-tensor-product}

<p class="entry-definition">The Hilbert tensor product $h_1 \otimes h_2$ is the completion of the algebraic tensor product under the inner product $\langle a_1 \otimes a_2,\, b_1 \otimes b_2\rangle = \langle a_1, b_1\rangle\,\langle a_2, b_2\rangle$. In <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code>, the $n$-particle sectors are tensor powers $h^{\otimes n}$ (symmetric or exterior); the overall Fock <em>type</em> is concrete via <code>lp</code>. Honest status (verified by grep): the file carries 0 literal sorrys in code. Because Mathlib lacks a ready inner-product structure on symmetric/exterior powers, it rested until session 919 on 5 in-house Mathlib-debt axioms (the bosonic Gram-permanent Laplace expansion and four fermion dual-map characterizing axioms); session 919 proved all five under the same names and statements, and the file now declares no axiom. The <a href="#symmetric-antisymmetric">symmetric vs antisymmetric</a> subspaces of $h^{\otimes n}$ distinguish bosons from fermions; tensor products of representations also drive the <a href="#gut">grand-unification</a> branching rules.</p>
<!--P:hilbert-tensor-product--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.4" x1="16" x2="16" y1="24" y2="56"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="40" x2="64" y1="66" y2="66"></line><circle cx="16" cy="28" fill="currentColor" r="3" stroke="none"></circle><circle cx="16" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="16" cy="52" fill="currentColor" r="3" stroke="none"></circle><circle cx="46" cy="66" fill="var(--accent2)" r="3" stroke="none"></circle><circle cx="58" cy="66" fill="var(--accent2)" r="3" stroke="none"></circle><rect height="30" rx="2" stroke="var(--rule)" stroke-width="1.2" width="30" x="38" y="22"></rect><circle cx="46" cy="30" fill="var(--ok)" r="2.2" stroke="none"></circle><circle cx="58" cy="30" fill="var(--ok)" r="2.2" stroke="none"></circle><circle cx="46" cy="40" fill="var(--ok)" r="2.2" stroke="none"></circle><circle cx="58" cy="40" fill="var(--ok)" r="2.2" stroke="none"></circle><circle cx="46" cy="50" fill="var(--ok)" r="2.2" stroke="none"></circle><circle cx="58" cy="50" fill="var(--ok)" r="2.2" stroke="none"></circle></svg></div><p class="plain-text">Think of a restaurant menu where you pick one appetizer and one main course: every distinct pairing is its own combined dish, so 3 appetizers times 2 mains gives 6 meals, not 5. The <strong>tensor product</strong> $h_1 \otimes h_2$ fuses two quantum systems into one joint system whose states are built from pairs, one piece from each factor, and dimensions <em>multiply</em>. The inner product factors the same way, $\langle a_1\otimes a_2, b_1\otimes b_2\rangle = \langle a_1,b_1\rangle\langle a_2,b_2\rangle$, so each factor is judged on its own and the verdicts are multiplied. This combining is exactly what lets a joint state be <em>entangled</em> — not splittable back into one item per factor.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Symmetric vs antisymmetric (bosons/fermions) {#symmetric-antisymmetric}

<p class="entry-definition">Inside the $n$-fold <a href="#hilbert-tensor-product">tensor product</a> $h^{\otimes n}$, the bosonic sector is the symmetric subspace $\mathrm{Sym}^n h$ (invariant under permutations) and the fermionic sector is the antisymmetric/exterior power $\Lambda^n h$ (permutations act by the sign of the permutation). Summing these sectors over all $n$ gives the bosonic and fermionic <a href="#fock-space">Fock spaces</a>, on which the <a href="#ladder-operators">ladder (creation/annihilation) operators</a> act. This entry is a conceptual cross-reference; the concrete formalization of these sectors lives in <code>FockSpace.lean</code> (see <a href="#fock-space">Fock space</a> for context — the file has 0 literal sorrys in code, and the five in-house Mathlib-debt axioms it used for the symmetric/exterior-power algebra until session 919 were proved that session, so it now declares no axiom).</p>
<!--P:symmetric-antisymmetric--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 26 A10 10 0 0 1 42 26" stroke="var(--ok)"></path><polyline points="38 22 42 26 38 30" stroke="var(--ok)"></polyline><circle cx="22" cy="26" fill="var(--ok)" r="4" stroke="none"></circle><circle cx="42" cy="26" fill="var(--ok)" r="4" stroke="none"></circle><path d="M22 54 A10 10 0 0 1 42 54" stroke="var(--bad)"></path><polyline points="38 50 42 54 38 58" stroke="var(--bad)"></polyline><circle cx="22" cy="54" fill="var(--bad)" r="4" stroke="none"></circle><circle cx="42" cy="54" fill="none" r="4" stroke="var(--bad)"></circle><line stroke="var(--bad)" stroke-width="2.2" x1="58" x2="70" y1="46" y2="62"></line><line stroke="var(--ok)" stroke-width="2.2" x1="56" x2="56" y1="22" y2="30"></line></svg></div><p class="plain-text">Imagine swapping the seats of two indistinguishable guests at a table and asking whether the photo looks any different. For <strong>bosons</strong> the multi-particle state is unchanged by the swap (<strong>symmetric</strong>, $\mathrm{Sym}^n h$); for <strong>fermions</strong> it picks up a minus sign (<strong>antisymmetric</strong>, $\Lambda^n h$). That sign flip is the entire reason for Pauli exclusion: if two fermions sat in the same state, swapping them would have to leave the state alone <em>and</em> negate it, forcing it to be zero. So no two fermions can share a state, while bosons happily pile in together.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Completion (of a normed space) {#metric-completion}

<p class="entry-definition">Formally, the completion of a normed space $V$ is the unique complete space $\overline V$ into which $V$ embeds densely and isometrically; every Cauchy sequence in $V$ acquires a limit in $\overline V$. In PhysProof, the bosonic and fermionic $n$-particle sectors are built through Mathlib's <code>UniformSpace.Completion</code> and Mathlib's <code>lp</code> spaces in <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code> (the completion-typed public sectors, s329). Honest status (verified by grep): that file carries 0 literal sorrys in code and the completion typing is concrete; the per-sector symmetric/exterior-power algebra rested on 5 in-house Mathlib-debt axioms until session 919, when all five were proved under the same names and statements, so the file now declares no axiom. See <a href="#completeness-convergence">completeness / convergence</a> for the underlying notion and <a href="#operator-closure">operator closure</a> for the operator-side analogue.</p>
<!--P:metric-completion--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.6" x1="10" x2="70" y1="48" y2="48"></line><circle cx="18" cy="48" fill="currentColor" r="2" stroke="none"></circle><circle cx="34" cy="48" fill="currentColor" r="2" stroke="none"></circle><circle cx="44" cy="48" fill="currentColor" r="2" stroke="none"></circle><circle cx="50" cy="48" fill="currentColor" r="2" stroke="none"></circle><circle cx="53" cy="48" fill="currentColor" r="2" stroke="none"></circle><circle cx="56" cy="48" fill="var(--ok)" r="4" stroke="none"></circle><path d="M40 30 Q56 22 56 42" stroke="var(--accent2)" stroke-width="1.6"></path><polyline points="52 38 56 44 60 38" stroke="var(--accent2)" stroke-width="1.6"></polyline></svg></div><p class="plain-text">Think of building a number line out of only the fractions, then noticing the sequence $1, 1.4, 1.41, 1.414, \dots$ marches toward a point that <em>isn't a fraction</em> — so you pencil in $\sqrt2$ to plug the hole. <strong>Completion</strong> does exactly this for a normed space: it fills in every limit point a Cauchy sequence is heading toward, turning a space with gaps into one where everything that ought to converge actually does. Completing a pre-Hilbert space (an inner-product space that may have holes) yields a genuine <strong>Hilbert space</strong>. The original space sits inside its completion densely and distance-preservingly, like the rationals packed tightly inside the reals.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Operator exponential / Taylor series {#operator-exponential}

<p class="entry-definition">For a bounded operator A on a Banach space, the power series defines exp(A) in operator norm. For self-adjoint unbounded H, spectral calculus defines the unitary operators exp(itH).</p>
<p class="entry-scope">The unbounded exponential is not obtained by applying a norm-convergent power series to every vector. Analytic vectors provide a useful restricted series construction; Stone’s theorem characterizes the resulting strongly continuous unitary groups.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Power series / radius of convergence {#power-series}

<p class="entry-definition">The radius is given by $1/R = \limsup_n \lvert a_n\rvert^{1/n}$; inside the disk $\lvert t\rvert &lt; R$ the series defines an analytic function. This is the basic convergence tool behind the <a href="#operator-exponential">operator exponential</a> and behind <a href="#nelson-analytic-vector">Nelson analytic vectors</a>, where a vector $\psi$ is "analytic" for an operator $A$ precisely when the series $\sum_n \tfrac{\lVert A^n \psi\rVert}{n!} t^n$ has a positive radius of convergence — the condition that makes $e^{tA}\psi$ make sense. This is a foundational concept (no single Lean anchor); it underpins <a href="#analytic-continuation">analytic continuation</a> and relies on <a href="#completeness-convergence">completeness</a> for the limit to exist.</p>
<!--P:power-series--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" r="26" stroke="var(--rule)" stroke-width="1.4"></circle><circle cx="40" cy="40" fill="currentColor" r="2.6" stroke="none"></circle><line stroke="var(--fg-dim)" stroke-width="1.4" x1="40" x2="60" y1="40" y2="23"></line><circle cx="50" cy="40" fill="var(--ok)" r="3.2" stroke="none"></circle><circle cx="32" cy="50" fill="var(--ok)" r="2.6" stroke="none"></circle><circle cx="46" cy="30" fill="var(--ok)" r="2" stroke="none"></circle><circle cx="68" cy="18" fill="var(--bad)" r="3" stroke="none"></circle><circle cx="14" cy="60" fill="var(--bad)" r="2.4" stroke="none"></circle></svg></div><p class="plain-text">Think of building a sound from pure tones: a power series is an <strong>infinite polynomial</strong> $a_0 + a_1 t + a_2 t^2 + \cdots$ that stacks ever-higher powers of $t$ to approximate a function. But the stack only settles to a finite total when $t$ stays inside a circle of trust — the <strong>radius of convergence</strong> $R$ — and past that edge the tower topples and the sum means nothing. In PhysProof this is exactly the machinery behind the operator exponential $e^{tA}\psi$: a vector is a Nelson <code>analytic vector</code> precisely when its own series has a positive radius, so the exponential is allowed to exist. The deeper you go in powers, the smaller each well-behaved term must become for the whole thing to converge.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Analytic continuation {#analytic-continuation}

<p class="entry-definition">Analytic continuation extends a holomorphic function while agreeing with its original values. On a connected domain, the identity theorem gives uniqueness when two holomorphic functions agree on a set with an accumulation point inside that domain.</p>
<p class="entry-scope">Continuation need not exist everywhere and can depend on a path, producing monodromy. A global single-valued maximal extension cannot be assumed just from the identity theorem.</p>

<p>Source: <code>PhysProof/Analysis/ComplexAnalysis/Hadamard/Exponential.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Logarithm (bits vs nats) {#logarithm}

<p class="entry-definition">Logarithms convert multiplication into addition. Information measured with log₂ is in bits, while natural logarithms give nats; one bit equals ln 2 nats.</p>
<p class="entry-scope">For ideal thermal erasure of an unbiased bit under the Landauer assumptions, the entropy reduction gives the familiar kBT ln 2 cost. This is not a cost for every logical operation or arbitrary information-processing setup.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Probability distribution / expectation {#probability-expectation}

<p class="entry-definition">A probability measure assigns total mass one; expectation is the integral of a random variable when defined. For a discrete law it is the probability-weighted sum.</p>
<p class="entry-scope">A semimeasure can have total mass below one. Solomonoff constructions are generally semimeasures, so normalization and existence of an expectation require explicit treatment.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Correlation / two-point function {#correlation}

<p class="entry-definition">A two-point function records an expectation such as E[XY] or a quantum operator-product expectation. Subtracting E[X]E[Y] gives covariance, also called a connected two-point function.</p>
<p class="entry-scope">Pearson correlation additionally divides by the two standard deviations, when those are nonzero. Neither covariance nor a raw two-point function is automatically a normalized correlation coefficient.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Borel set / $\sigma$-algebra {#borel-sigma-algebra}

<p class="entry-definition">The Borel σ-algebra is the smallest σ-algebra containing the open sets of a topological space. It specifies the Borel sets on which a Borel measure is defined.</p>
<p class="entry-scope">Continuous functional calculus takes continuous functions. Extending an operator calculus to measurable Borel functions uses Borel functional calculus and, for unbounded functions, an explicit operator domain.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Measure / integration {#measure-theory}

<p class="entry-definition">A measure $\mu$ assigns $\mu(S) \ge 0$ to each set $S$ in a <a href="#borel-sigma-algebra">$\sigma$-algebra</a>, with $\mu(\varnothing) = 0$ and countable additivity $\mu(\bigcup_i S_i) = \sum_i \mu(S_i)$ for disjoint $S_i$; the Lebesgue integral $\int f\, d\mu$ is then built up from this. Measure theory is the substrate for the spectral theorem (via the <a href="#pvm">projection-valued measure</a>), for <a href="#probability-expectation">probability and expectation</a>, for the <a href="#characteristic-function">characteristic function</a> of a Gaussian field, and for <a href="#os-reconstruction">Osterwalder-Schrader reconstruction</a> (which integrates over field configurations). This is a foundational concept supplied largely by Mathlib's measure-theory library rather than a single PhysProof anchor.</p>
<!--P:measure-theory--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--heading)" x1="40" x2="40" y1="12" y2="24"></line><line stroke="var(--heading)" x1="18" x2="62" y1="24" y2="24"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="22" x2="22" y1="24" y2="34"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="58" x2="58" y1="24" y2="34"></line><path d="M14 34 L30 34 L22 46 Z" fill="var(--accent2)" stroke="var(--accent2)"></path><path d="M50 34 L66 34 L58 42 Z" fill="none" stroke="currentColor"></path><circle cx="40" cy="26" fill="var(--heading)" r="2" stroke="none"></circle></svg></div><p class="plain-text">A <strong>measure</strong> is a fair scale: hand it a set and it returns a nonnegative size, with the empty set weighing zero and disjoint pieces adding up exactly. Picture pouring sand into a row of bins — the total sand is just the sum over the separate bins, never more, never less, even across infinitely many of them (<strong>countable additivity</strong>). Once you trust the scale you can integrate: chop a function into thin slabs and add up each slab's height weighted by how much set sits under it. This one scale unifies length, area, and probability, and it is the substrate the spectral theorem, Gaussian fields, and Osterwalder-Schrader reconstruction all stand on.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Characteristic function (of a measure) {#characteristic-function}

<p class="entry-definition">For a probability measure with mean $m$ and covariance operator $C$, the Gaussian characteristic function is $\exp\!\big(i\langle \xi, m\rangle - \tfrac{1}{2}\langle \xi, C\xi\rangle\big)$. In Euclidean QFT this is exactly the free-field generating functional: the path integral is a <a href="#measure-theory">Gaussian measure</a> whose covariance is $(-\Delta + m^2)^{-1}$, and the <a href="#os-reconstruction">OS-reconstruction</a> program rebuilds the quantum theory from such moments. In PhysProof this is the predicate <code>GaussianCharFunctionHolds</code> in <code>PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean</code> (which asserts Mathlib’s <code>charFun</code> equals the formula above). It is genuinely discharged in two regimes — <code>GaussianCharFunctionHolds.dirac_zero_covariance</code> for the degenerate point-mass case, and <code>GaussianCharFunctionHolds.placeholder_unconditional</code> for finite-dimensional $H$ (built by pulling Mathlib’s <code>multivariateGaussian</code> back along an orthonormal basis). The file’s own status note records zero <code>sorry</code> proof-terms, and the five <code>GaussianCharFunctionHolds.*</code> declarations carry <code>assert_no_sorry</code> guards; the infinite-dimensional case and the Cameron–Martin shift remain isolated in one named private axiom (<code>cameron_martin_withDensity_axiom</code>), which since session 919 is stated for separable $H$ only (<code>[SecondCountableTopology H]</code>; see <a href="#gaussian-measure">Gaussian measure</a> for why). See also <a href="#positive-semidefinite">positive-semidefinite</a> and <a href="#probability-expectation">expectation</a>.</p>
<!--P:characteristic-function--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" fill="none" r="24" stroke="var(--rule)" stroke-width="1.4"></circle><line stroke="var(--fg-dim)" stroke-width="1.2" x1="16" x2="64" y1="40" y2="40"></line><line stroke="var(--fg-dim)" stroke-width="1.2" x1="40" x2="40" y1="16" y2="64"></line><line stroke="currentColor" x1="40" x2="57" y1="40" y2="23"></line><path d="M50 22 L57 23 L56 30" fill="none" stroke="var(--accent2)"></path><circle cx="40" cy="40" fill="var(--heading)" r="2.5" stroke="none"></circle></svg></div><p class="plain-text">Instead of describing a random quantity by its bell-shaped histogram, the <strong>characteristic function</strong> describes it by how a tiny phasor spins: feed in a direction $\xi$ and read off the average of $e^{i\langle \xi, X\rangle}$, the mean of a unit arrow whirling at a rate set by $X$. It is literally the Fourier transform of the distribution, and remarkably, on finite-dimensional or separable spaces, this single complex-valued function pins the whole distribution down (without separability that uniqueness can fail). For a Gaussian the answer collapses to one clean exponential whose phase is the mean and whose decay is the covariance. In Euclidean QFT that same Gaussian formula is the free-field generating functional, the path integral being a Gaussian measure with covariance $(-\Delta + m^2)^{-1}$.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Polarization identity {#polarization-identity}

<p class="entry-definition">Over $\mathbb{C}$ it reads $\langle x, y\rangle = \tfrac{1}{4}\big(\|x+y\|^2 - \|x-y\|^2 + i\|x-iy\|^2 - i\|x+iy\|^2\big)$. PhysProof uses it as the bridge from the <em>diagonal</em> spectral measure $S \mapsto \langle x, E(S)x\rangle$ (a genuine real measure) to the <em>off-diagonal</em> complex measure $S \mapsto \langle x, E(S)y\rangle$ needed to integrate against a <a href="#pvm">projection-valued measure</a>. The lemmas <code>inner_proj_eq_polarization</code> and <code>scalarPVMMeasure_polarization</code> in <code>PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean</code> carry this out and both pass <code>assert_no_sorry</code> regression guards; the file body itself currently has no remaining <code>sorry</code> proof-terms, with the off-diagonal complex measure now packaged. See <a href="#inner-product">inner product</a>, <a href="#sesquilinear-form">sesquilinear form</a>, and the <a href="#spectral-gap">spectral theorem</a>.</p>
<!--P:polarization-identity--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="currentColor" x1="20" x2="44" y1="58" y2="22"></line><line stroke="var(--accent2)" x1="20" x2="60" y1="58" y2="58"></line><path d="M44 22 L60 58" stroke="var(--fg-dim)" stroke-dasharray="3 3" stroke-width="1.4"></path><path d="M30 58 a10 10 0 0 0 4 -10" fill="none" stroke="var(--warn)" stroke-width="1.6"></path><circle cx="20" cy="58" fill="var(--heading)" r="2.5" stroke="none"></circle><circle cx="44" cy="22" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="60" cy="58" fill="var(--accent2)" r="2.5" stroke="none"></circle></svg></div><p class="plain-text">The <strong>polarization identity</strong> is a magic trick that conjures angles out of nothing but lengths. You are told you may only measure distances — how far apart $x{+}y$, $x{-}y$, $x{+}iy$, $x{-}iy$ sit — yet from that handful of rulers it reconstructs the full complex inner product $\langle x, y\rangle$, phase and all. The angle information was hiding inside the lengths the whole time, recovered by adding and subtracting squared norms with the right signs. PhysProof rides this bridge from the easy diagonal measure $\langle x, E(S)x\rangle$ to the complex off-diagonal measure $\langle x, E(S)y\rangle$ needed to integrate against a projection-valued measure.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Sesquilinear form {#sesquilinear-form}

<p class="entry-definition">A sesquilinear form is conjugate-linear in one argument and linear in the other; PhysProof follows Mathlib’s conjugate-linear-first convention. Pairing a vector with the image of another under a bounded operator gives such a form.</p>
<p class="entry-scope">The present <code>sesquilinearFormOfBounded</code> takes an explicit convergence hypothesis. The former <code>weighted_stepFun_L2_convergence</code> and <code>integralBounded_indicatorBdd_tendsto_axiom</code> were retired; their old glossary narration was stale. See the Borel calculus for the successor construction.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Riesz representation theorem {#riesz-representation}

<p class="entry-definition">For a continuous linear functional φ on a Hilbert space, the Riesz representation theorem provides a unique vector v with φ(x) = ⟨v,x⟩ under the conjugate-linear-first convention, and equal norms for φ and v.</p>
<p class="entry-scope">PhysProof uses this correspondence in adjoints and operator constructions. Its use requires continuity or boundedness of the functional; the theorem does not automatically supply those hypotheses for a proposed spectral integral.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Distribution (generalized function) {#distribution}

<p class="entry-definition">A distribution is a continuous linear functional on a specified space of test functions. It allows differentiation and other operations on generalized functions such as the Dirac delta.</p>
<p class="entry-scope">Locally integrable functions and locally finite Radon measures define distributions on the usual smooth test-function space. An arbitrary measure without these local finiteness conditions need not do so.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Group {#group}

<p class="entry-definition">A group is a set with an associative operation, an identity and an inverse for every element. Groups express reversible symmetries.</p>
<p class="entry-scope">Physics uses many kinds of groups: compact and noncompact, simple, abelian and products. U(1) and the Standard Model gauge-group products are not compact simple groups.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Lie group / Lie algebra {#lie-group-algebra}

<p class="entry-definition">Formally a Lie group is a <a href="#group">group</a> that is also a smooth <a href="#manifold">manifold</a> with smooth multiplication and inversion; its Lie algebra $\mathfrak{g}$ is the tangent space at the identity, equipped with the bracket $[X,Y]$ measuring the failure of two infinitesimal moves to commute. The exponential map $\exp: \mathfrak{g} \to G$ reconstructs (locally) the group from the algebra. PhysProof formalizes the $SU(2)$ representation theory in <code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code> (spin labels, dimension formula $2j+1$, Casimir eigenvalues, triangle-admissibility, and Clebsch-Gordan structure). The dimension/Casimir/triangle theorems are genuinely proved (the file has no <code>sorry</code> proof-terms); the Clebsch-Gordan equivariant-isomorphism step is carried by a named axiom (<code>clebschGordan_equivariant_iso_inhabited_axiom</code>) against which the <code>clebschGordanDecomp_unconditional</code> companion is discharged (axiom-discharged, sorry-free since session 394), reflecting the missing Mathlib $SU(2)$-rep infrastructure. See <a href="#compact-simple-lie-group">compact simple Lie groups</a>, the <a href="#killing-form">Killing form</a>, and <a href="#representation-theory">representation theory</a>.</p>
<!--P:lie-group-algebra--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="46" r="22" stroke="var(--fg-dim)"></circle><ellipse cx="40" cy="46" rx="22" ry="8" stroke="var(--rule)" stroke-width="1.3"></ellipse><path d="M16 24 L64 24" stroke="var(--heading)"></path><path d="M22 30 L58 18" stroke="var(--rule)" stroke-width="1.3"></path><circle cx="40" cy="24" fill="currentColor" r="2.6" stroke="none"></circle><path d="M40 24 L52 16" stroke="var(--accent2)"></path><path d="M47 16 L52 16 L52 21" stroke="var(--accent2)"></path></svg></div><p class="plain-text">Picture all the orientations of a sphere as a smooth, curved landscape of possibilities — turn a little this way, a little that way, and you glide continuously across it. That landscape is a <strong>Lie group</strong>: a symmetry group that is also a smooth surface. Stand at the "do-nothing" point and look at the velocities you could leave in — that flat tangent plane of infinitesimal moves is the <strong>Lie algebra</strong> $\mathfrak{g}$, where the bracket $[X,Y]$ measures how badly two tiny moves refuse to commute. The exponential map <code>exp</code> then rolls those velocities forward to rebuild the curved group from its flat shadow — exactly the machinery PhysProof uses for $SU(2)$ spin representations.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Representation / irreducible representation {#representation-theory}

<p class="entry-definition">A representation describes a group acting linearly on a vector space. It is irreducible if it has no proper nonzero invariant subspace.</p>
<p class="entry-scope">Complete reducibility requires hypotheses, such as a finite-dimensional unitary representation or a finite-dimensional representation of a compact group over ℂ. In SU(5) a fermion generation uses 5̄⊕10; a single 16-dimensional spinor belongs to Spin(10).</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Compact simple Lie group {#compact-simple-lie-group}

<p class="entry-definition">The classification: the families $A_n = SU(n{+}1)$, $B_n = SO(2n{+}1)$, $C_n = Sp(n)$, $D_n = SO(2n)$, and the five exceptionals $G_2, F_4, E_6, E_7, E_8$ (Killing–Cartan, 1894). The Yang-Mills problem quantifies over <em>all</em> of them, so the statement needs the classification even though the <a href="#mass-gap">mass gap</a> proof does not. PhysProof formalizes this in <code>PhysProof/Algebra/LieGroup/CompactSimple.lean</code> as the typeclass <code>CompactSimpleLieGroup</code> (with Dynkin-diagram and root-system scaffolding), where the exceptional groups are introduced as opaque types and deeper structural facts (e.g. <code>KillingFormNegativeDefinite</code>) are carried by opaque Props discharged by named axioms — the file has no <code>sorry</code> proof-terms but two such named axioms (<code>KillingFormNegativeDefinite.placeholder</code> and <code>compact_simple_classification</code>); the intent is to postulate only the <em>statement</em>, not reprove Killing–Cartan. As typed, though, the classification axiom does not yet state the classification: <code>HasDynkinType G τ</code> never mentions <code>G</code>, so it asserts only that some irreducible root system with the right rank and root count exists, which is provable outright (noted in the s647 audit). Session 919 registered it as a <em>degenerate statement</em>, kept as an axiom pending a restatement that ties the root system to <code>G</code>; until then the derived Lie-algebra dimension is one number for every group. See <a href="#lie-group-algebra">Lie groups</a>, the <a href="#killing-form">Killing form</a>, and <a href="#gut">grand unification</a>.</p>
<!--P:compact-simple-lie-group--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="12" rx="1.5" width="12" x="10" y="16"></rect><rect height="12" rx="1.5" width="12" x="24" y="16"></rect><rect height="12" rx="1.5" width="12" x="38" y="16"></rect><rect height="12" rx="1.5" stroke="var(--fg-dim)" width="12" x="52" y="16"></rect><rect fill="var(--accent2)" height="10" rx="1.5" stroke="var(--accent2)" width="10" x="10" y="42"></rect><rect fill="var(--accent2)" height="10" rx="1.5" stroke="var(--accent2)" width="10" x="22" y="42"></rect><rect fill="var(--accent2)" height="10" rx="1.5" stroke="var(--accent2)" width="10" x="34" y="42"></rect><rect fill="var(--accent2)" height="10" rx="1.5" stroke="var(--accent2)" width="10" x="46" y="42"></rect><rect fill="var(--accent2)" height="10" rx="1.5" stroke="var(--accent2)" width="10" x="58" y="42"></rect></svg></div><p class="plain-text">Imagine sorting every possible "perfect" continuous symmetry — one that is finite in extent (no runaway directions, <strong>compact</strong>) and cannot be broken into independent smaller spins (<strong>simple</strong>) — into a periodic table of nature. Astonishingly, the table is complete and short: four endless rows of rotation-like families ($A_n, B_n, C_n, D_n$) plus exactly five exceptional one-of-a-kind elements ($G_2, F_4, E_6, E_7, E_8$), with nothing else allowed anywhere. The Yang-Mills problem asks its question about <em>every</em> entry in this table at once, which is why the statement needs the full classification even though the mass-gap argument touches only one column. It is a rare case where an infinitely large zoo of objects has been catalogued down to the last creature.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Killing form {#killing-form}

<p class="entry-definition">The Killing form of a Lie algebra is K(X,Y) = tr(ad X ∘ ad Y). Over characteristic zero, nondegeneracy characterizes semisimplicity. For a compact semisimple real Lie algebra it is negative definite.</p>
<p class="entry-scope">Compactness alone gives only a negative semidefinite form: abelian directions lie in its kernel. PhysProof’s concrete computations must be interpreted for their stated algebra and basis.</p>

<p>Source: <code>PhysProof/Geometry/FiberBundle/KillingForm.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Manifold {#manifold}

<p class="entry-definition">A topological manifold is a Hausdorff, second-countable space locally modeled on Euclidean space of a fixed dimension. A smooth manifold additionally has an atlas with smooth transition maps.</p>
<p class="entry-scope">The differentiable structure is extra data. Geometry then adds further structures such as a metric, orientation or connection as needed.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Principal G-bundle {#principal-bundle}

<p class="entry-definition">Formally a principal $G$-bundle is a space $P$ with a projection $\pi: P \to M$ onto a base <a href="#manifold">manifold</a> and a free, fiber-transitive right action of a <a href="#lie-group-algebra">Lie group</a> $G$, locally trivial as $U \times G$. A connection on it is the gauge potential $A$; its curvature is the field strength $F$. PhysProof formalizes this in <code>PhysProof/Geometry/FiberBundle/PrincipalBundle.lean</code> as a standalone structure (Mathlib has <code>FiberBundle</code> and <code>VectorBundle</code> but no <code>PrincipalBundle</code>), using Mathlib’s <code>MulAction G P</code> for the group action plus transition functions and the cocycle condition. Since session 919 the structure also requires <code>division_continuous</code>: the map sending two points of one fiber to the group element carrying the first to the second is continuous (Husemoller’s translation function). Without that field the inverse of a gauge transformation need not be continuous, and the earlier axiom asserting that it always is was kernel-refuted (see <a href="#gribov-ambiguity">Gribov ambiguity</a>). Its named declarations (<code>transitionFunction</code>, <code>transition_cocycle</code>, <code>global_section_iff_trivial</code>) pass <code>assert_no_sorry</code> guards. Related: the <a href="#hodge-star">Hodge star</a> (needed for the action), the <a href="#killing-form">Killing form</a>, and <a href="#yang-mills-2d">2D Yang-Mills</a>.</p>
<!--P:principal-bundle--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M10 62 h60" stroke="var(--fg-dim)"></path><circle cx="22" cy="24" r="9" stroke="var(--accent2)"></circle><path d="M22 24 l 0 -5" stroke="var(--accent2)"></path><line stroke="var(--rule)" x1="22" x2="22" y1="33" y2="62"></line><circle cx="40" cy="24" r="9" stroke="var(--accent2)"></circle><path d="M40 24 l 4 -3" stroke="var(--accent2)"></path><line stroke="var(--rule)" x1="40" x2="40" y1="33" y2="62"></line><circle cx="58" cy="24" r="9" stroke="var(--accent2)"></circle><path d="M58 24 l 4 3" stroke="var(--accent2)"></path><line stroke="var(--rule)" x1="58" x2="58" y1="33" y2="62"></line><circle cx="22" cy="62" fill="currentColor" r="1.8" stroke="none"></circle><circle cx="40" cy="62" fill="currentColor" r="1.8" stroke="none"></circle><circle cx="58" cy="62" fill="currentColor" r="1.8" stroke="none"></circle></svg></div><p class="plain-text">Picture spacetime as a baseline, and over <em>every</em> point you glue a fresh copy of the symmetry group $G$ — like hanging an identical clock face above each spot on a map. The <strong>principal $G$-bundle</strong> is the whole assembly of baseline plus dangling copies, stitched together smoothly as you walk around. Crucially each clock face has <strong>no marked twelve o'clock</strong>: the group slides its own fiber around freely with no preferred origin, and picking a "twelve" at each point is precisely choosing a <em>gauge</em>. A connection on this assembly is the gauge potential $A$, and how the clocks fail to line up as you loop around is the field strength $F$.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Hodge star operator {#hodge-star}

<p class="entry-definition">The Hodge star maps k-forms to complementary-degree forms using an orientation and a nondegenerate metric. In an oriented n-dimensional Euclidean space its square on k-forms is (−1)^(k(n−k)).</p>
<p class="entry-scope">For a pseudo-Riemannian metric the signature contributes an additional sign. Applying the Euclidean formula unchanged to Lorentzian spacetime is incorrect.</p>

<p>Source: <code>PhysProof/Geometry/Riemannian/HodgeStar.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Simplicial complex / triangulation {#simplicial-complex}

<p class="entry-definition">A simplicial complex is built from vertices, edges, triangles and higher-dimensional simplices attached along faces. A triangulation realizes a space as such a complex.</p>
<p class="entry-scope">Smooth manifolds admit triangulations under the usual manifold hypotheses. Not every topological manifold is triangulable, so a discretization assumption must be stated.</p>

<p>Source: <code>PhysProof/Foundations/Pregeometry/ReggeCalculus.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Order interval (causal interval) {#causal-interval}

<p class="entry-definition">For a <a href="#partial-order">partial order</a> with $x \le y$, the order interval (or causal interval) is $[x, y] = \{ z : x \le z \le y \}$, and its <em>causal volume</em> is the cardinality $|[x,y]|$. In a <a href="#causal-set">causal set</a> every such interval is required to be finite (local finiteness), which is exactly what makes counting a well-defined notion of volume — the heart of how <a href="#pregeometry">pregeometric</a> spacetime recovers geometry from order. In PhysProof this is anchored in <code>PhysProof/Foundations/Pregeometry/CausalSet.lean</code> (where <code>causalInterval</code> is built on Mathlib's <code>Finset.Icc</code>): the file is sorry-free, with <code>causalInterval</code>, <code>causalVolume</code>, and their monotonicity lemmas genuinely proved. Two opaque local axioms remain by design — <code>order_plus_number_eq_geometry</code> and <code>bekenstein_constrains_causet_size</code> — stated over opaque Props (not defeq to $\mathsf{True}$) so the audit flags them as <a href="#mathlib-debt">Mathlib-debt</a>, not as proved.</p>
<!--P:causal-interval--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 12 L62 40 L40 68 L18 40 Z" stroke="var(--fg-dim)"></path><circle cx="40" cy="12" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="68" fill="currentColor" r="3" stroke="none"></circle><circle cx="32" cy="33" fill="var(--accent2)" r="2" stroke="none"></circle><circle cx="48" cy="33" fill="var(--accent2)" r="2" stroke="none"></circle><circle cx="40" cy="40" fill="var(--accent2)" r="2" stroke="none"></circle><circle cx="30" cy="47" fill="var(--accent2)" r="2" stroke="none"></circle><circle cx="50" cy="47" fill="var(--accent2)" r="2" stroke="none"></circle><circle cx="40" cy="26" fill="var(--accent2)" r="2" stroke="none"></circle><circle cx="40" cy="54" fill="var(--accent2)" r="2" stroke="none"></circle></svg></div><p class="plain-text">Imagine dropping a pebble in a pond at one moment and catching a second ripple downstream at a later moment: the <strong>causal interval</strong> is every event that could be touched by the first ripple <em>and</em> still reach the second — everything caught in the lens-shaped overlap. It is the discrete cousin of a <strong>causal diamond</strong>: pick two events <code>x ≤ y</code> and collect all <code>z</code> with <code>x ≤ z ≤ y</code>. In a causal set that in-between region holds only finitely many events, so you can literally <strong>count</strong> them — and that count is your measure of volume. This is the heart of pregeometry: geometry recovered from pure order plus a tally.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Partial order / poset {#partial-order}

<p class="entry-definition">A <em>partial order</em> (or <em>poset</em>) is a set with a relation $\le$ that is reflexive ($x \le x$), antisymmetric ($x \le y$ and $y \le x$ imply $x = y$), and transitive ($x \le y \le z$ implies $x \le z$). The missing axiom — totality — is what allows <em>incomparable</em> pairs, where neither $x \le y$ nor $y \le x$ holds. This single structure underlies a <a href="#causal-set">causal set</a> (events ordered by causal influence, with <a href="#causal-interval">order intervals</a> as causal diamonds), the <a href="#module-dag">module DAG</a> (modules ordered by import-reachability), and <a href="#contagion">contagion</a> tracking. In Lean/Mathlib it is the <code>PartialOrder</code> typeclass, reused directly rather than redefined.</p>
<!--P:partial-order--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="14" fill="currentColor" r="4" stroke="none"></circle><circle cx="22" cy="40" fill="none" r="4"></circle><circle cx="58" cy="40" fill="none" r="4"></circle><circle cx="22" cy="66" fill="none" r="4"></circle><circle cx="58" cy="66" fill="none" r="4"></circle><path d="M37 17 L25 37 M43 17 L55 37 M22 44 L22 62 M58 44 L58 62"></path><path d="M28 66 L52 66" stroke="var(--bad)" stroke-dasharray="3 3" stroke-width="1.4"></path></svg></div><p class="plain-text">Think of a <strong>family tree</strong>: you can say a grandparent comes "before" a grandchild, but two cousins simply do not compare — neither is the other's ancestor. A <strong>partial order</strong> captures exactly this: a <code>≤</code> relation that is reflexive, antisymmetric, and transitive, but drops <strong>totality</strong>, so incomparable pairs are allowed. Unlike the number line where everything lines up on one chain, a poset branches — it is the right shape for "imports this file," "is an ancestor of," or events ordered by causal influence. PhysProof reuses this one structure for causal sets, the module import DAG, and contagion tracking alike.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Interval / open / closed / closure {#interval-topology}

<p class="entry-definition">In a topological space, the open sets are the chosen family closed under arbitrary unions and finite intersections; a set is <em>closed</em> iff its complement is open, and its <em>closure</em> $\overline{S}$ is the smallest closed set containing $S$ (equivalently, $S$ together with all its limit points). For an interval on $\mathbb{R}$, $(a,b)$ is open and $[a,b]$ is closed. This vocabulary is load-bearing across the project: the <a href="#resolvent">resolvent set</a> of an operator is open and the spectrum is its closed complement, the <a href="#point-spectrum">point spectrum</a> lives inside that closed set, a <a href="#dense-domain-set">dense domain</a> is one whose closure is the whole space, and <a href="#testable-prediction">testable predictions</a> agree with experiment within a closed error interval $[\mu - \varepsilon, \mu + \varepsilon]$.</p>
<!--P:interval-topology--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M12 26 L68 26" stroke="var(--rule)" stroke-width="1.4"></path><circle cx="22" cy="26" fill="none" r="4" stroke="currentColor"></circle><circle cx="58" cy="26" fill="none" r="4" stroke="currentColor"></circle><path d="M26 26 L54 26" stroke="currentColor" stroke-width="2.4"></path><path d="M12 56 L68 56" stroke="var(--rule)" stroke-width="1.4"></path><circle cx="22" cy="56" fill="var(--ok)" r="4" stroke="none"></circle><circle cx="58" cy="56" fill="var(--ok)" r="4" stroke="none"></circle><path d="M22 56 L58 56" stroke="var(--ok)" stroke-width="2.4"></path></svg></div><p class="plain-text">Imagine a country with a fuzzy fence versus a sharp wall: an <strong>open</strong> region is the land strictly inside the fence — every resident has a little breathing room before the edge, like $0 &lt; x &lt; 1$ — while a <strong>closed</strong> region includes the wall itself, $0 \le x \le 1$. The <strong>closure</strong> of a set is what you get by drawing in every point you could sneak up on as a limit, sealing the boundary. This inside/outside vocabulary is load-bearing all over physics: an operator's spectrum is the <em>closed</em> complement of its open resolvent set, a dense domain is one whose closure fills the whole space, and a prediction "agrees with experiment" when it lands in a closed error window $[\mu-\varepsilon, \mu+\varepsilon]$.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Category / functor {#category-functor}

<p class="entry-definition">A <em>category</em> $\mathcal{C}$ consists of objects, morphisms (arrows) $f : A \to B$, an associative composition $g \circ f$, and an identity arrow $\mathrm{id}_A$ on each object. A <em>functor</em> $F : \mathcal{C} \to \mathcal{D}$ sends each object $A$ to $F(A)$ and each arrow $f : A \to B$ to $F(f) : F(A) \to F(B)$, preserving identities and composition ($F(g \circ f) = F(g) \circ F(f)$). This is the native language of much modern mathematics PhysProof leans on: <a href="#lcqft">locally covariant QFT</a> is literally a functor from spacetimes to algebras, a <a href="#sheaf-cohomology">sheaf</a> is a functor on a space's open sets, the <a href="#lawvere-fixed-point">Lawvere fixed-point theorem</a> is a categorical statement, and a <a href="#manifold">manifold</a>'s smooth maps form a category.</p>
<!--P:category-functor--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="16" cy="20" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="16" cy="54" fill="currentColor" r="3.5" stroke="none"></circle><path d="M16 24 L16 50"></path><path d="M16 50 L13 44 M16 50 L19 44"></path><circle cx="60" cy="24" fill="var(--accent2)" r="3.5" stroke="none"></circle><circle cx="60" cy="58" fill="var(--accent2)" r="3.5" stroke="none"></circle><path d="M60 28 L60 54" stroke="var(--accent2)"></path><path d="M60 54 L57 48 M60 54 L63 48" stroke="var(--accent2)"></path><path d="M22 18 C38 8 48 12 56 20" stroke="var(--fg-dim)" stroke-dasharray="3 3" stroke-width="1.4"></path><path d="M56 20 L50 19 M56 20 L53 25" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M22 56 C38 66 48 62 56 56" stroke="var(--fg-dim)" stroke-dasharray="3 3" stroke-width="1.4"></path><path d="M56 56 L50 57 M56 56 L53 51" stroke="var(--fg-dim)" stroke-width="1.4"></path></svg></div><p class="plain-text">Think of a <strong>subway map</strong>: the stations are objects and the train lines are arrows you can ride end to end, with composition just meaning "transfer here, then ride on." A <strong>category</strong> is any such system of objects and chainable arrows — sets and functions, spaces and continuous maps, groups and homomorphisms all fit. A <strong>functor</strong> is a structure-respecting map between two transit systems that carries every station to a station and every line to a line <em>without breaking transfers</em>, so $F(g \circ f) = F(g) \circ F(f)$. This is the native language PhysProof leans on — locally covariant QFT is literally a functor from spacetimes to algebras, and a sheaf is a functor on a space's open sets.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Sheaf / cohomology {#sheaf-cohomology}

<p class="entry-definition">A sheaf assigns data to open sets with restriction maps, satisfying locality and unique gluing for compatible local sections. Sheaf cohomology measures certain obstructions to solving global problems from local data.</p>
<p class="entry-scope">Pairwise-compatible sections of an actual sheaf do glue. A cohomological obstruction concerns finding consistent local choices or solving a global lifting problem, not failure of the sheaf gluing axiom.</p>

<p>Source: <code>PhysProof/Foundations/Metatheory/SheafOfSorries.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Sheaf of sorries (H⁰ / H¹ / H²) {#sheaf-of-sorries}

<p class="entry-definition">From the companion paper <em>The In-Verse Elephant, Compiled</em> (§5–§6), the construction reads the <a href="#module-dag">module DAG</a> as an Alexandrov site, the <a href="#proof-kind">proof-kind</a> classifier as a presheaf over it, and $H^0 / H^1 / H^2$ as global sections / Blocked obstructions / Cornucopia gluings. The anchor <code>PhysProof/Foundations/Metatheory/SheafOfSorries.lean</code> lands this honestly as a <strong>research direction, not a result</strong>: verified against the file, it carries <strong>5 real sorry proof-terms and 5 <code>axiom</code> declarations</strong> — the cohomology propositions are stated as opaque axiom-schemas, and the matching <code>_unconditional</code> companions are explicitly marked UNDISCHARGEABLE-AS-TYPED with permanent sorrys (discharging one as typed would require inventing a new axiom). The paper's §6 frames the whole skeleton as conjectural; see <a href="#sheaf-cohomology">sheaf / cohomology</a> and <a href="#permanent-admission">permanent admission</a>.</p>
<!--P:sheaf-of-sorries--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="22" fill="currentColor" r="5" stroke="none"></circle><circle cx="58" cy="22" r="5" stroke="var(--fg-dim)"></circle><circle cx="22" cy="58" r="5" stroke="var(--fg-dim)"></circle><circle cx="58" cy="58" r="5" stroke="var(--bad)" stroke-dasharray="2 2"></circle><path d="M27 22 h26 M22 27 v26 M27 58 h26 M58 27 v26" stroke="var(--rule)" stroke-width="1.4"></path><path d="M40 36 l-5 8 h10 z" fill="none" stroke="var(--warn)" stroke-width="1.6"></path><circle cx="40" cy="42" fill="var(--warn)" r="1" stroke="none"></circle></svg></div><p class="plain-text">Take the project's own map of which file imports which, paint each unfinished proof onto it, and ask: <strong>what shape do the gaps make?</strong> This is the playful move of treating PhysProof's codebase as a geometric space and running cohomology on it — project-wide truths register as <code>H^0</code>, locally-fine-but-un-gluable obstructions as <code>H^1</code> (the Blocked pattern), and clashing rival closures as <code>H^2</code>. Crucially this is a research skeleton, not a result: the anchor file holds 5 real sorry-terms plus 5 opaque axioms, and the companions are flagged UNDISCHARGEABLE-AS-TYPED. The honesty is the point — a <code>sorry</code> here is a self-portrait of the project's own holes.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Module DAG / import-graph-as-space {#module-dag}

<p class="entry-definition">A module DAG is a directed acyclic graph whose vertices are modules and whose edges are direct import relations; reverse-reachability along edges induces a <a href="#partial-order">partial order</a> (formally a preorder via reflexive-transitive closure of the import relation). Treating that order as an Alexandrov topology is what lets the <a href="#sheaf-of-sorries">sheaf of sorries</a> ask cohomological questions about the project, and it is the same order structure that <a href="#contagion">contagion</a> propagation walks. In PhysProof the <code>ModuleDAG</code> structure and the <code>ImportLE</code> preorder live in <code>PhysProof/Foundations/Metatheory/SheafOfSorries.lean</code> — these definitions are themselves honest and well-formed, sitting alongside that module's opaque axiom-schemas and permanent sorrys, which remain a <strong>research skeleton</strong> rather than a proved theory (see <a href="#sheaf-cohomology">sheaf / cohomology</a>).</p>
<!--P:module-dag--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="16" cy="22" fill="currentColor" r="4" stroke="none"></circle><circle cx="40" cy="14" fill="currentColor" r="4" stroke="none"></circle><circle cx="40" cy="40" r="4" stroke="var(--accent2)"></circle><circle cx="64" cy="30" r="4" stroke="var(--fg-dim)"></circle><circle cx="56" cy="62" r="4" stroke="var(--fg-dim)"></circle><path d="M20 22 l16 16" stroke="var(--fg-dim)" stroke-width="1.5"></path><path d="M40 18 v18" stroke="var(--fg-dim)" stroke-width="1.5"></path><path d="M44 38 l16 -6" stroke="var(--fg-dim)" stroke-width="1.5"></path><path d="M43 43 l12 16" stroke="var(--fg-dim)" stroke-width="1.5"></path><path d="M53 56 l3 6 l-6 -2" stroke="var(--accent2)" stroke-width="1.5"></path></svg></div><p class="plain-text">Picture every Lean file as a dot and draw an arrow from <code>A</code> to <code>B</code> whenever <code>A</code> imports <code>B</code> — no arrow ever loops back on itself, which is what makes it a <strong>directed acyclic graph</strong>. Now follow the arrows backward and ask "what eventually reaches here?"; that reverse-reachability turns the loose pile of files into an <strong>ordered space</strong> you can do real topology on. It is the same backward-flow that contagion uses to spread a broken proof's taint, and the same order the sheaf of sorries treats as an Alexandrov topology. So the import graph stops being mere plumbing and becomes a geometric object with a notion of "near" and "downstream."</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Gödel / Löb diagonalisation {#diagonalisation-self-reference}

<p class="entry-definition">Diagonal arguments construct an object that differs from each member of a purported exhaustive family. Arithmetized self-reference is used in Gödel’s incompleteness theorems and in provability results such as Löb’s theorem.</p>
<p class="entry-scope">These results have distinct hypotheses. Lawvere’s fixed-point theorem illuminates related self-reference patterns, but a blanket identification of every diagonal theorem with one categorical instance requires a specific encoding and proof.</p>

<p>Source: <code>PhysProof/Foundations/Metatheory/RevElephantTaxonomy.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Lawvere fixed-point theorem {#lawvere-fixed-point}

<p class="entry-definition">Lawvere's theorem, stated in a <a href="#category-functor">cartesian closed category</a>, says: if there is a <em>point-surjective</em> morphism $A \to (A \to B)$ (an object rich enough to name all maps $A \to B$), then every endomorphism $B \to B$ has a fixed point. Contrapositively, a $B \to B$ map with <em>no</em> fixed point (like Boolean negation, or "add one") forbids such surjectivity — which is precisely the diagonal obstruction behind <a href="#diagonalisation-self-reference">Gödel/Löb diagonalisation</a> and Cantor. The computability-flavored instance is <a href="#kleene-second-recursion">Kleene's Second Recursion Theorem</a>. PhysProof invokes the theorem conceptually around the <a href="#revelephant">Diagonalisation</a> phenomenon rather than formalizing it as a standalone Lean result.</p>
<!--P:lawvere-fixed-point--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 56 a18 18 0 1 1 36 0" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M22 56 h36" stroke="var(--rule)" stroke-width="1.4"></path><circle cx="40" cy="40" fill="currentColor" r="3.5" stroke="none"></circle><path d="M40 40 m-7 7 a10 10 0 1 0 14 0" stroke="var(--accent2)" stroke-width="1.6"></path><path d="M47 47 l3 -3 l1 5" fill="none" stroke="var(--accent2)" stroke-width="1.6"></path><path d="M40 22 l-3 6 h6 z" fill="var(--ok)" stroke="none"></path></svg></div><p class="plain-text">Lawvere's theorem is the <strong>single hidden engine</strong> behind a whole family of famous blow-ups — Gödel, Turing's halting problem, Cantor's diagonal, Russell's paradox. Its slogan: if some object is rich enough to <em>name every map</em> out of itself (a point-surjection <code>A → (A → B)</code>), then any transformation <code>B → B</code> is forced to have a fixed point — something it leaves unchanged. Flip it around and the famous results pop out: pick a <code>B → B</code> map with no fixed point, like Boolean negation or "add one," and you have just proven such a self-naming object <strong>cannot exist</strong>, which is the diagonal contradiction every time. PhysProof invokes it conceptually around the Diagonalisation phenomenon rather than formalizing it as a Lean theorem.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Kleene's Second Recursion Theorem {#kleene-second-recursion}

<p class="entry-definition">Kleene’s second recursion theorem supplies self-referential programs in an appropriate effective numbering: for each computable program transformation, there is a program whose behavior agrees with its transformed version.</p>
<p class="entry-scope">The fixed-point program can depend on the transformation. The theorem does not give one program immune to every possible edit or prove that arbitrary interpreter bundles satisfy its hypotheses.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/FixedPoint.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Martin-Löf randomness {#martin-lof-randomness}

<p class="entry-definition">A sequence is Martin-Löf random if it avoids every <em>effective</em> (computably enumerable) test — a nested family of open sets of measure $\le 2^{-m}$ — so it lies outside every effectively-presented null set. PhysProof formalizes this in <code>PhysProof/Foundations/Probability/MartinLofRandomness.lean</code>, modeling a sequence as <code>InfSequence</code> ($\mathbb{N} \to \mathsf{Bool}$) with the <code>MLTest</code> structure. Verified against the file: it is <strong>sorry-free and axiom-free</strong> (every literal <code>sorry</code> appears only in comments). A key honesty result lives here: <em>plain</em> <code>MLRandom</code> is <strong>vacuously false</strong> (theorem <code>mlrandom_false</code>, since the bare definition omits computable-enumerability, admitting a singleton test) — the meaningful notion is <code>EffectiveMLRandom</code>, which carries a code bound. It connects to <a href="#kolmogorov">Kolmogorov complexity</a>, the <a href="#solomonoff">Solomonoff prior</a>, and the <a href="#it-from-bit">It-from-Bit</a> synthesis.</p>
<!--P:martin-lof-randomness--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="16" rx="2" stroke="var(--fg-dim)" width="16" x="16" y="20"></rect><rect height="16" rx="2" stroke="var(--fg-dim)" width="16" x="22" y="30"></rect><rect height="14" rx="2" stroke="var(--warn)" width="14" x="28" y="40"></rect><path d="M52 14 L60 22 M52 30 L60 22 M60 22 L60 60 M52 60 L68 60 M56 50 L64 50" stroke="var(--ok)"></path><circle cx="60" cy="22" fill="var(--ok)" r="4" stroke="none"></circle></svg></div><p class="plain-text">Think of an infinite coin-flip sequence facing an army of <strong>pattern-detectors</strong>, each one a little machine that flags sequences fitting some describable rule ("too many heads," "repeats every 7th bit," and so on). A sequence is Martin-Löf random if it <strong>slips past every</strong> detector you could ever mechanically build — it falls into no effectively-describable trap, each trap covering an ever-shrinking target of measure $2^{-m}$. The subtlety PhysProof flags: if you forget to require the detectors be <strong>computably enumerable</strong>, a single tailor-made trap catches everything and the notion collapses to vacuity — so the real definition (<code>EffectiveMLRandom</code>) bounds the detector by a program code.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Schnorr's theorem (randomness = incompressibility) {#schnorr-theorem}

<p class="entry-definition">The theorem states that a sequence is <a href="#martin-lof-randomness">Martin-Löf random</a> iff its initial segments are incompressible — the prefix <a href="#kolmogorov">Kolmogorov complexity</a> $K(x_{1:n})$ stays within a constant of $n$ for all $n$. In PhysProof it is anchored in <code>PhysProof/Foundations/Probability/MartinLofRandomness.lean</code>. Verified against the file (which is sorry-free and axiom-free): the <strong>backward direction</strong> — incompressible $\Rightarrow$ effectively-ML-random (<code>incompressible_implies_effective_random</code>) — is <strong>genuinely proved</strong>, via a <a href="#kraft">Kraft</a>-counting argument over real $K_{\mathrm{bits}}$ complexity plus an <code>omega</code> contradiction. The <strong>forward effective direction is open future work</strong>. It links the <a href="#brainfuck">Brainfuck</a> gap detector's compressible-vs-incompressible reading to the <a href="#it-from-bit">It-from-Bit</a> story.</p>
<!--P:schnorr-theorem--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="40" r="13" stroke="currentColor"></circle><circle cx="56" cy="40" r="13" stroke="var(--accent2)"></circle><path d="M37 36 L43 36 M37 44 L43 44" stroke="var(--fg-dim)"></path><path d="M20 36 L28 40 L20 44 M28 36 L20 40 L28 44" stroke="var(--ok)"></path><path d="M50 33 L62 33 M50 40 L62 40 M50 47 L62 47" stroke="var(--ok)"></path></svg></div><p class="plain-text">Schnorr's theorem is a translation dictionary saying two very different words mean the same thing. On one side, <strong>random</strong> means dodging every mechanical statistical test; on the other, <strong>incompressible</strong> means no program can describe the first $n$ bits in fewer than about $n$ bits. The theorem welds them: a sequence is unpredictable exactly when it can't be squeezed — like a file that no zip algorithm can shrink because it has no exploitable structure. PhysProof proves the easier half genuinely (incompressible $\Rightarrow$ random, via a Kraft-counting argument) and leaves the other direction as honest open work.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Weyl eigenvalue continuity (perturbation) {#weyl-eigenvalue-continuity}

<p class="entry-definition">Weyl's perturbation theorem (Weyl 1912; Bhatia Thm VI.2.1) bounds the change in sorted <a href="#eigenvalue-eigenvector">eigenvalues</a> of <a href="#self-adjoint-operator">Hermitian</a> matrices $A, B$ by $\max_k |\lambda_k(A) - \lambda_k(B)| \le \lVert A - B\rVert$, making each eigenvalue — and hence the gap — a continuous function of the entries. PhysProof uses this in <code>PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean</code> to prove a ReLU network can approximate the spectral gap of any bounded Hermitian matrix. Verified against the file: it is sorry-free at the proof-term level and, since session 919, declares no axiom. Its one local <a href="#mathlib-debt">Mathlib-debt</a> axiom from session 250 to session 918, <code>hermitian_eigenvalues₀_continuous</code> (general $n$), is now a theorem with the same name and statement, proved for every $n$ and $k$ from Weyl's inequality itself (<code>WeylPerturbation.weyl</code>, an inertia / dimension-count argument over $\mathbb{R}$), with a pure-kernel closure. Sessions 344–347 had already retired the $n \le 4$ slices by <strong>genuine proof</strong> (Courant–Fischer, trace decomposition, Newton–Girard/Vieta), yielding the sorry-free theorem <code>spectralGapMatrix_continuous_for_n_le_4</code>; until session 919 the axiom was live only in the $n \ge 5$ fallback of <code>spectralGapMatrix_continuous_unconditional</code>, which is now pure kernel as well.</p>
<!--P:weyl-eigenvalue-continuity--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="14" x2="66" y1="60" y2="60"></line><line stroke="var(--fg-dim)" x1="24" x2="24" y1="60" y2="24"></line><line stroke="var(--fg-dim)" x1="40" x2="40" y1="60" y2="38"></line><line stroke="var(--fg-dim)" x1="56" x2="56" y1="60" y2="30"></line><circle cx="24" cy="24" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="40" cy="38" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="56" cy="30" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="29" cy="27" fill="none" r="3.5" stroke="var(--ok)"></circle><circle cx="44" cy="41" fill="none" r="3.5" stroke="var(--ok)"></circle><circle cx="60" cy="34" fill="none" r="3.5" stroke="var(--ok)"></circle><path d="M25 24 L28 27 M41 38 L43 41 M57 30 L59 33" stroke="var(--warn)" stroke-width="1.3"></path></svg></div><p class="plain-text">Picture a set of taut guitar strings whose pitches are a matrix's eigenvalues; Weyl's theorem says if you nudge the instrument gently, every pitch <strong>shifts only gently</strong> — none can suddenly leap an octave. Concretely, sorted eigenvalues move by no more than the size of the perturbation, $\max_k|\lambda_k(A)-\lambda_k(B)| \le \lVert A-B\rVert$, so the spectral gap is a <strong>continuous</strong> function of the matrix entries. That stability is exactly what lets a numerical or neural estimate of a gap be trusted: small modeling errors stay small. PhysProof leans on it so a ReLU network can approximate the gap of any bounded Hermitian matrix.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Critical line {#critical-line}

<p class="entry-definition">The critical line is Re(s)=1/2 in the complex plane. The Riemann hypothesis says every nontrivial zero of the zeta function lies on it.</p>
<p class="entry-scope">The imaginary part of any zero is real regardless of the hypothesis. A self-adjoint operator listing those heights alone cannot force the real parts to be one half.</p>

<p>Source: <code>PhysProof/Targets/RiemannHypothesis.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Nontrivial zeta zero {#nontrivial-zero}

<p class="entry-definition">A nontrivial zero is a complex number $s$ with $0 &lt; \mathrm{Re}(s) &lt; 1$ (the <em>critical strip</em>) at which the <a href="#riemann-zeta">Riemann zeta function</a> vanishes, $\zeta(s) = 0$. The Riemann Hypothesis asserts every such zero satisfies $\mathrm{Re}(s) = 1/2$ — they all lie on the critical line. PhysProof formalizes this in <code>PhysProof/Targets/RiemannHypothesis.lean</code> as <code>NontrivialZetaZero</code>, a plain four-field structure: the value <code>val : ℂ</code>, the two strip bounds <code>re_pos</code> and <code>re_lt_one</code>, and <code>isZero : riemannZeta val = 0</code> (using Mathlib's <code>riemannZeta</code>). The structure carries no sorry of its own — it is just an honest definition. The hard, still-open content is the Riemann Hypothesis itself: since session 919 the file proves, pure kernel, that "every <code>NontrivialZetaZero</code> has real part $1/2$" is equivalent to Mathlib's <code>RiemannHypothesis</code>, and it assumes RH as the axiom <code>riemann_hypothesis_axiom</code>, which replaced the <a href="#berry-keating">Berry-Keating</a> operator-existence axiom once that axiom was shown equivalent to RH.</p>
<!--P:nontrivial-zero--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80">
<line stroke="var(--rule)" stroke-width="1.4" x1="14" x2="14" y1="10" y2="70"></line>
<line stroke="var(--rule)" stroke-width="1.4" x1="54" x2="54" y1="10" y2="70"></line>
<line stroke="var(--accent2)" stroke-dasharray="4 3" stroke-width="1.6" x1="34" x2="34" y1="8" y2="72"></line>
<circle cx="34" cy="22" fill="currentColor" r="3.2" stroke="none"></circle>
<circle cx="34" cy="40" fill="currentColor" r="3.2" stroke="none"></circle>
<circle cx="34" cy="58" fill="currentColor" r="3.2" stroke="none"></circle>
<circle cx="66" cy="66" fill="var(--fg-dim)" r="2.6" stroke="none"></circle>
</svg></div><p class="plain-text">Picture the zeta function as a vast landscape over the complex plane, dotted with sinkholes where the ground drops to exactly zero. Some sinkholes are <strong>boring and predictable</strong> — they sit at the negative even integers $-2,-4,-6,\dots$ and fall right out of the function's symmetry, so we call them trivial. The interesting ones hide inside a thin vertical band, the <strong>critical strip</strong> where the real part of $s$ is strictly between 0 and 1, and these <em>nontrivial</em> zeros secretly encode how the primes are spaced. The Riemann Hypothesis is the bet that every one of them sits dead-center on the line $\mathrm{Re}(s)=1/2$; in PhysProof a <code>NontrivialZetaZero</code> is just an honest record of one such point plus its two strip bounds, with the hard part left open.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Riemann zeta function {#riemann-zeta}

<p class="entry-definition">Formally, $\zeta(s) = \sum_{n=1}^{\infty} n^{-s}$ for $\mathrm{Re}(s) &gt; 1$, extended by analytic continuation to all $s \neq 1$ (it has a simple pole at $s = 1$). Its connection to primes is the Euler product $\zeta(s) = \prod_{p\text{ prime}} (1 - p^{-s})^{-1}$. PhysProof does not re-derive zeta in-house: <code>PhysProof/Targets/RiemannHypothesis.lean</code> uses Mathlib's <code>riemannZeta</code> (David Loeffler's formalization), e.g. in the field <code>isZero : riemannZeta val = 0</code> of a <a href="#nontrivial-zero">nontrivial zero</a>. There is no PhysProof sorry or axiom wrapping the zeta function itself; the open mathematics sits in the <a href="#berry-keating">Berry-Keating</a> / <a href="#hilbert-polya">Hilbert-Pólya</a> spectral program around it.</p>
<!--P:riemann-zeta--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80">
<path d="M10 60 C 22 60, 24 24, 38 24 C 52 24, 54 60, 70 60" stroke="currentColor" stroke-width="2.2"></path>
<line stroke="var(--bad)" stroke-dasharray="3 3" stroke-width="1.6" x1="54" x2="54" y1="12" y2="68"></line>
<circle cx="20" cy="62" fill="var(--accent2)" r="2.4" stroke="none"></circle>
<circle cx="30" cy="62" fill="var(--accent2)" r="2.4" stroke="none"></circle>
<circle cx="42" cy="62" fill="var(--accent2)" r="2.4" stroke="none"></circle>
<circle cx="58" cy="62" fill="var(--accent2)" r="2.4" stroke="none"></circle>
<circle cx="66" cy="62" fill="var(--accent2)" r="2.4" stroke="none"></circle>
</svg></div><p class="plain-text">Think of one master dial that, when you turn it, plays back the entire hidden rhythm of the prime numbers. You first meet it as the simple-looking sum $1 + 1/2^s + 1/3^s + \cdots$, but like a song that only plays in one room, that sum only makes sense when $\mathrm{Re}(s)&gt;1$. The astonishing fact is that there is <strong>exactly one</strong> sensible way to continue the melody into nearly the whole complex plane — analytic continuation — with a single blow-up (a pole) at $s=1$. Its kinship with primes is sealed by the <strong>Euler product</strong> $\prod_p (1-p^{-s})^{-1}$, and PhysProof simply borrows Mathlib's <code>riemannZeta</code> rather than rebuilding it.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Hilbert-Pólya conjecture {#hilbert-polya}

<p class="entry-definition">The Hilbert–Pólya idea seeks a self-adjoint spectral construction whose relation to the nontrivial zeros of ζ would imply the Riemann hypothesis.</p>
<p class="entry-scope">Listing the imaginary parts of zeros as real eigenvalues is insufficient: imaginary parts are already real. A useful construction must identify the full zeros through an appropriate spectral relation, such as s=1/2+iλ with real λ.</p>

<p>Source: <code>PhysProof/Targets/RiemannHypothesis.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Hurwitz zeta / residue theorem {#hurwitz-zeta-residue}

<p class="entry-definition">The Hurwitz zeta function generalizes the Riemann zeta function by shifting the summation variable. A residue is the coefficient of (z−z0)⁻¹ in a Laurent expansion; contour residue theorems relate such coefficients to integrals.</p>
<p class="entry-scope">These are separate analytic constructions with domain and continuation hypotheses. PhysProof has rectangle residue-theorem modules; their existence does not by itself provide a complete Hurwitz-zeta development.</p>

<p>Source: <code>PhysProof/Analysis/ComplexAnalysis/Residues/Rectangle.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Quantum state / superposition / wavefunction {#quantum-state}

<p class="entry-definition">A pure quantum state is a ray in a complex Hilbert space, represented by a unit vector up to global phase. A general state can be represented by a positive trace-one density operator.</p>
<p class="entry-scope">The coefficient rule |α|² + |β|² = 1 normalizes a superposition of two orthonormal vectors. For nonorthogonal vectors there are additional cross terms. Mixed reduced states can arise from entanglement, not only classical ignorance.</p>

<p>Source: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Observable / measurement postulate {#observable-measurement}

<p class="entry-definition">A projective quantum observable is represented by a self-adjoint operator and its spectral measure. In a normalized state ψ, the probability of a measurable outcome set S is ⟨ψ,E(S)ψ⟩.</p>
<p class="entry-scope">Spectral values need not be eigenvalues. For a discrete degenerate eigenvalue use its whole spectral projection; generalized measurements are instead described by POVMs and require an instrument to specify the post-measurement state.</p>

<p>Source: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Hamiltonian {#hamiltonian}

<p class="entry-definition">A Hamiltonian is the operator representing energy and generating time evolution in a quantum model. A self-adjoint Hamiltonian defines unitary evolution through spectral calculus.</p>
<p class="entry-scope">Its spectrum may have discrete and continuous parts. Essential self-adjointness is a criterion for completing a symmetric operator initially defined on a smaller domain; it is not an additional condition on an operator already known to be self-adjoint.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Energy eigenstate / ground state / vacuum {#ground-state-vacuum}

<p class="entry-definition">A ground state attains the bottom of a Hamiltonian’s spectrum when such a state exists. In relativistic QFT, a vacuum is a translation-invariant lowest-energy state, conventionally assigned energy zero.</p>
<p class="entry-scope">Uniqueness and other symmetry properties are additional axioms or results. A general interacting QFT need not be realized on the free-field Fock space, and the spectral bottom need not be an eigenvalue for an arbitrary operator.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Entanglement {#entanglement}

<p class="entry-definition">A bipartite pure state is entangled when it cannot be written as a product of states of its parts. A mixed state is entangled when it is not a convex mixture of product states.</p>
<p class="entry-scope">For a pure bipartite state, the reduced-state entropy measures entanglement. Mixed-state entropy is not generally an entanglement measure, and not every entangled state violates a given Bell inequality.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Quantum field / field theory {#quantum-field}

<p class="entry-definition">In the Wightman framework a quantum field is an operator-valued distribution acting on a Hilbert space, subject to domain, covariance, locality and spectral conditions.</p>
<p class="entry-scope">Free fields admit familiar Fock-space constructions. That representation is not a general definition of interacting QFT, and establishing some field axioms alone does not solve the four-dimensional Yang–Mills problem.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Gauge theory / gauge symmetry {#gauge-theory}

<p class="entry-definition">Gauge theory describes fields with a local symmetry and a connection A that compares fibers at neighboring points. Its curvature is F=dA+A∧A in a matrix-valued convention.</p>
<p class="entry-scope">With the graded Lie bracket of forms the same expression is F=dA+½[A,A]. The convention matters; gauge symmetry alone does not prove a mass gap.</p>

<p>Source: <code>PhysProof/Physics/Classical/YangMillsClassical.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Path integral / action {#path-integral-action}

<p class="entry-definition">Formally the amplitude is $\int \mathcal{D}q \; e^{iS[q]/\hbar}$, where the action $S[q] = \int L\, dt$ scores each history $q(t)$ through the <a href="#lagrangian">Lagrangian</a> $L$. Stationary-phase dominance recovers the classical path (the <a href="#euler-lagrange">Euler-Lagrange</a> equation). Making the oscillatory integral mathematically tractable usually goes through <a href="#wick-rotation">Wick rotation</a> $t \to -i\tau$, turning $e^{iS}$ into a positive Boltzmann weight $e^{-S_E}$; the resulting Euclidean theory is what one discretizes in <a href="#lattice-gauge">lattice gauge theory</a> and what gets analytically continued back to real time by <a href="#os-reconstruction">Osterwalder-Schrader reconstruction</a>.</p>
<!--P:path-integral-action--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="14" cy="40" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="66" cy="40" fill="currentColor" r="3.5" stroke="none"></circle><path d="M14 40 Q 40 38 66 40" stroke="var(--ok)" stroke-width="2.4"></path><path d="M14 40 Q 30 14 66 40" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M14 40 Q 50 66 66 40" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M14 40 Q 26 60 40 30 Q 54 8 66 40" stroke="var(--fg-dim)" stroke-width="1.2"></path><line stroke="var(--accent2)" stroke-width="2" x1="40" x2="40" y1="39" y2="28"></line><circle cx="40" cy="39" fill="none" r="6" stroke="var(--accent2)" stroke-width="1.4"></circle></svg></div><p class="plain-text">To get from home to work you could imagine listing <em>every</em> conceivable route — the direct one, the absurd loop through another city, all of them — and giving each a spinning clock-hand whose angle is set by its <strong>action</strong>. The quantum amplitude is the sum of all those little arrows: routes near the sensible classical path have nearly aligned hands and <strong>reinforce</strong>, while wild detours point every which way and <strong>cancel</strong>. That is Feynman's path integral, $\int \mathcal{D}q\; e^{iS/\hbar}$, and stationary-phase dominance is why the classical (Euler-Lagrange) path wins. To tame the oscillating arrows mathematically one Wick-rotates time, turning the phase into a positive Boltzmann weight $e^{-S_E}$ — the form that gets discretized on a lattice.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Lagrangian / action functional {#lagrangian}

<p class="entry-definition">Formally the Lagrangian is $L(q, \dot q, t)$ (typically kinetic minus potential energy), and the action is the functional $S[q] = \int_{t_0}^{t_1} L(q,\dot q,t)\, dt$. The principle of stationary action $\delta S = 0$ selects the physical path. PhysProof's <code>PhysProof/Physics/Classical/Lagrangian.lean</code> formalizes this: the fundamental lemma of the calculus of variations, the first-variation formula, and <code>action_stationary_iff_eulerLagrange</code>. The file is sorry-free: zero code-level <code>sorry</code> tokens (the only "sorry" strings are docstring prose), five <code>assert_no_sorry</code> regression guards, and all five <code>.sorry-db</code> entries marked done. The stationarity condition is the <a href="#euler-lagrange">Euler-Lagrange equation</a>; passing to position-momentum gives the <a href="#hamiltonian-classical">classical Hamiltonian</a>; symmetries of $S$ yield conservation laws (<a href="#noether-theorem">Noether</a>); summing $e^{iS}$ over paths is the <a href="#path-integral-action">path integral</a>.</p>
<!--P:lagrangian--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="16" fill="var(--heading)" r="4" stroke="none"></circle><line stroke="var(--heading)" x1="40" x2="40" y1="20" y2="38"></line><line stroke="var(--ok)" x1="40" x2="54" y1="26" y2="32"></line><line stroke="var(--bad)" x1="40" x2="27" y1="26" y2="20"></line><line stroke="var(--heading)" x1="40" x2="30" y1="38" y2="56"></line><line stroke="var(--heading)" x1="40" x2="50" y1="38" y2="56"></line><path d="M22 64 Q 40 46 58 64" stroke="var(--accent2)" stroke-width="2.2"></path></svg></div><p class="plain-text">Think of a figure-skating judge who watches an entire routine and at every instant scores it as <strong>energy of motion minus energy stored</strong>, then totals the score over the whole performance — that running total is the <strong>action</strong>, and the instantaneous scoring rule is the <strong>Lagrangian</strong> $L(q,\dot q,t)$. Remarkably, nature never picks the flashiest routine: it always chooses the trajectory whose total score is <em>stationary</em>, meaning small wiggles don't change it to first order ($\delta S = 0$). This single principle reproduces Newton's laws, and its stationarity condition <em>is</em> the Euler-Lagrange equation. PhysProof formalizes the recipe sorry-free in <code>Lagrangian.lean</code>, proving the fundamental lemma of the calculus of variations and the stationary-action equivalence.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Euler-Lagrange equation {#euler-lagrange}

<p class="entry-definition">Formally, for a <a href="#lagrangian">Lagrangian</a> $L(q,\dot q,t)$ the action is stationary exactly when $\frac{d}{dt}\!\left(\frac{\partial L}{\partial \dot q}\right) = \frac{\partial L}{\partial q}$. PhysProof proves the equivalence "stationary action $\iff$ Euler-Lagrange" as <code>action_stationary_iff_eulerLagrange</code> in <code>PhysProof/Physics/Classical/Lagrangian.lean</code>. That theorem is among the file's five <code>assert_no_sorry</code>-guarded declarations, the file has zero code-level <code>sorry</code>, and its <code>.sorry-db</code> entries are all done. Re-describing the same dynamics via momenta gives Hamilton's equations (<a href="#hamiltonian-classical">classical Hamiltonian</a>); the deep structure behind which $L$ admit conserved quantities is <a href="#noether-theorem">Noether's theorem</a>.</p>
<!--P:euler-lagrange--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M12 60 Q 40 8 68 60" stroke="var(--rule)" stroke-width="1.4"></path><circle cx="40" cy="33.7" fill="currentColor" r="5" stroke="none"></circle><line stroke="var(--accent2)" stroke-width="2.2" x1="26" x2="54" y1="39" y2="39"></line><line stroke="var(--ok)" x1="32" x2="24" y1="50" y2="54"></line><line stroke="var(--ok)" x1="48" x2="56" y1="50" y2="54"></line></svg></div><p class="plain-text">"Least action" compares whole trajectories, which is unwieldy — the <strong>Euler-Lagrange equation</strong> is what you get when you grind that global contest down to a verdict you can check at a single instant, like a marble settling so that at every point the slope perfectly balances. It says the rate of change of the momentum-like term equals the force-like term, $\frac{d}{dt}(\partial L/\partial\dot q) = \partial L/\partial q$ — in plain cases just <strong>Newton's law in disguise</strong>. PhysProof proves the full equivalence "stationary action $\iff$ Euler-Lagrange" as <code>action_stationary_iff_eulerLagrange</code>, sorry-free and regression-guarded. Re-expressing the same content through momenta gives Hamilton's equations.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Hamiltonian (classical) / Legendre transform {#hamiltonian-classical}

<p class="entry-definition">A classical Hamiltonian describes evolution in phase space. For a regular Lagrangian it can be formed by the Legendre transform H(q,p)=p·q̇−L, after solving p=∂L/∂q̇.</p>
<p class="entry-scope">A singular Lagrangian needs constraint analysis. Conservation of H needs the relevant time-translation conditions; an explicitly time-dependent Hamiltonian need not be conserved.</p>

<p>Source: <code>PhysProof/Physics/Classical/Hamiltonian.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Noether's theorem {#noether-theorem}

<p class="entry-definition">Formally, for an action with a continuous symmetry generated by a vector field, there is a corresponding conserved current / charge that is constant along the equations of motion. PhysProof's <code>PhysProof/Physics/Classical/Noether.lean</code> formalizes this with <code>NoetherCharge</code>, the master <code>noether_conservation</code> theorem, and its three specializations: time-translation $\Rightarrow$ energy, space-translation $\Rightarrow$ momentum, rotation $\Rightarrow$ angular momentum. The file is sorry-free: zero code-level <code>sorry</code> (the two "sorry" hits are docstring prose), five <code>assert_no_sorry</code> guards, and all five <code>.sorry-db</code> entries done. The symmetry being exploited is a symmetry of the <a href="#lagrangian">Lagrangian</a> / action, evaluated on <a href="#euler-lagrange">Euler-Lagrange</a> solutions; gauging a global symmetry locally is the leap to <a href="#gauge-theory">gauge theory</a>.</p>
<!--P:noether-theorem--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" r="24" stroke="var(--rule)" stroke-width="1.2"></circle><path d="M40 16 A24 24 0 0 1 62 33" stroke="currentColor"></path><polygon fill="currentColor" points="62,33 54,32 60,26" stroke="none"></polygon><line stroke="var(--ok)" x1="40" x2="40" y1="40" y2="22"></line><line stroke="var(--ok)" x1="40" x2="55" y1="40" y2="48"></line><circle cx="40" cy="40" fill="var(--ok)" r="3.5" stroke="none"></circle><circle cx="40" cy="40" r="9" stroke="var(--fg-dim)" stroke-width="1.2"></circle></svg></div><p class="plain-text">Think of a perfectly balanced spinning top: because it looks the same no matter which way you turn it, something about it stays locked — its angular momentum. <strong>Noether's theorem</strong> is the universal version of this trade: every continuous symmetry of a system's action hands you, for free, a quantity that never changes along the motion. If the laws don't care <strong>when</strong> you run the experiment you get conserved energy; if they don't care <strong>where</strong>, conserved momentum; if they don't care <strong>which way you face</strong>, conserved angular momentum. The deep move that powers all of gauge theory is to take such a global "don't care" and demand it hold separately at every point in space.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Field strength / curvature {#field-strength}

<p class="entry-definition">Field strength is the curvature F of a gauge connection A: F=dA+A∧A for matrix-valued forms, or F=dA+½[A,A] with the graded form bracket.</p>
<p class="entry-scope">For an abelian gauge group the bracket term vanishes. These formulas describe curvature; dynamical equations and their solutions are separate.</p>

<p>Source: <code>PhysProof/Physics/Classical/Maxwell.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Bianchi identity {#bianchi-identity}

<p class="entry-definition">The Bianchi identity for a connection is d_A F=0, where F is its curvature and d_A is the covariant exterior derivative.</p>
<p class="entry-scope">Use a consistent convention: F=dA+A∧A for matrix-valued forms, equivalently dA+½[A,A] for the graded Lie bracket. The identity follows from curvature’s definition and is distinct from the Yang–Mills equation.</p>

<p>Source: <code>PhysProof/Physics/Classical/Maxwell.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Connection / gauge potential {#gauge-connection}

<p class="entry-definition">A connection specifies horizontal directions in a bundle and a rule for transporting fiber data along paths. On a principal bundle it can be expressed as a Lie-algebra-valued connection form, with a local gauge potential on the base.</p>
<p class="entry-scope">The former horizontal-lift ODE axiom pair was removed after an inconsistency was found. Current horizontal-lift, transport and holonomy claims must be read with their stated domains, gauge-group assumptions and remaining gaps.</p>

<p>Source: <code>PhysProof/Geometry/FiberBundle/Connection.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Curvature 2-form {#curvature-2form}

<p class="entry-definition">Formally, the curvature of a <a href="#gauge-connection">connection</a> is the Lie-algebra-valued 2-form $F = d\omega + \tfrac{1}{2}[\omega,\omega]$, locally $F = dA + A\wedge A$ — the non-abelian <a href="#field-strength">field strength</a>. It is horizontal and equivariant, and satisfies the <a href="#bianchi-identity">Bianchi identity</a> $d_\omega F = 0$. Anchored in <code>PhysProof/Geometry/FiberBundle/Curvature.lean</code>: the file is code-<code>sorry</code>-free (every declaration is guarded by <code>assert_no_sorry</code>) and carries exactly one local axiom, <code>LieAlgValued2FormIsSmooth.placeholder</code> (an opaque smoothness Prop, pending in-house smooth-manifold infrastructure). Honest caveat: the bundle-curvature layer uses placeholder types (zero bracket, identity Hodge star), so those identities are trivial; the separate <code>GaugeLieAlgebra</code> section supplies genuine, kernel-checked $\mathfrak{su}(2)$ and $\mathfrak{su}(3)$ structure-constant brackets.</p>
<!--P:curvature-2form--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="40" rx="3" stroke="var(--rule)" stroke-width="1.4" width="40" x="20" y="20"></rect><path d="M22 58 L58 58 L58 22" stroke="var(--fg-dim)"></path><path d="M22 58 L22 22 L58 22" stroke="currentColor"></path><line stroke="var(--accent2)" stroke-width="2.4" x1="22" x2="22" y1="58" y2="42"></line><path d="M22 42 l-3 5 M22 42 l3 5" stroke="var(--accent2)" stroke-width="2.4"></path><line stroke="var(--warn)" stroke-width="2.4" x1="58" x2="45" y1="22" y2="30"></line><path d="M45 30 l1 -5.5 M45 30 l5 1.5" stroke="var(--warn)" stroke-width="2.4"></path></svg></div><p class="plain-text">Imagine walking around the edge of a small patch of land carrying a compass needle that you try to keep pointing the same way the whole trip. On flat ground it returns exactly as it started, but on a curved hill it comes back <strong>rotated</strong> — and the curvature 2-form <code>F</code> is precisely that twist per unit area of the loop you walked. For a gauge field the needle is an internal charge-direction rather than a real arrow, and because those rotations don't commute you get the extra <strong>self-interaction</strong> term $A\wedge A$ — the field talking to itself. It is a 2-form because the answer depends on the little oriented <em>area</em> you enclose, not on any single direction.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## SU(N) — special unitary group {#su-n}

<p class="entry-definition">SU(N) is the group of N×N complex unitary matrices with determinant one. Its Lie algebra consists of traceless skew-Hermitian matrices.</p>
<p class="entry-scope">Different N give different gauge groups and representations. Particular groups such as SU(5) appear in proposed grand unification; arbitrary SU(N) does not automatically contain the Standard Model gauge group.</p>

<p>Source: <code>PhysProof/Physics/GUT/StandardModelGroup.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Spin(n) group and spinor representation {#spin-group-spinor}

<p class="entry-definition">Spin(n) is the spin double cover of SO(n), constructed using a Clifford algebra; spinor representations are its characteristic representations.</p>
<p class="entry-scope">For n≥3 Spin(n) is simply connected. Spin(2) is a circle and is not simply connected. A concrete group embedding requires more than an unqualified group homomorphism.</p>

<p>Source: <code>PhysProof/Physics/GUT/Spin10Model.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Representation (of a group) {#group-representation}

<p class="entry-definition">Formally, a representation of a group $G$ on a vector space $V$ is a homomorphism $\rho : G \to GL(V)$ (for <a href="#lie-group-algebra">Lie groups</a>, smooth and inducing a Lie-algebra map $d\rho$). Particle generations are assignments of fields to specific <a href="#fundamental-adjoint-rep">fundamental / antifundamental / adjoint reps</a> of the gauge group. Representation machinery appears across the GUT files, e.g. <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code>, which defines $SU(5)$ reps such as <code>fiveBarRep</code> and proves dimension facts ($\binom{5}{2}=10$, the $\mathbf{24}$ adjoint decomposition). Honest status (grep-verified): <code>GeorgiGlashow.lean</code> is code-<code>sorry</code>-free with zero axioms — the often-quoted “1 sorry” is a stale reading of the regression-guard comment. See also <a href="#su2-irrep">SU(2) spin-j irreps</a> and <a href="#su-n">SU(N)</a>.</p>
<!--P:group-representation--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="24" r="10" stroke="var(--fg-dim)" stroke-width="1.6"></circle><path d="M18 24 a4 4 0 0 1 8 0" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M36 28 L52 38" stroke="var(--accent2)" stroke-width="2.2"></path><path d="M52 38 l-6 0 M52 38 l-1 -6" stroke="var(--accent2)" stroke-width="2.2"></path><rect height="24" rx="2" stroke="var(--heading)" stroke-width="1.6" width="24" x="50" y="40"></rect><line stroke="var(--rule)" stroke-width="1.2" x1="50" x2="74" y1="52" y2="52"></line><line stroke="var(--rule)" stroke-width="1.2" x1="62" x2="62" y1="40" y2="64"></line><circle cx="56" cy="46" fill="currentColor" r="1.8" stroke="none"></circle><circle cx="68" cy="58" fill="currentColor" r="1.8" stroke="none"></circle></svg></div><p class="plain-text">An abstract symmetry group is like a set of dance moves described only in words — "turn left," "step back" — with no dancer to perform them. A <strong>representation</strong> assigns each move an actual <code>matrix</code> that reshuffles the components of a state vector, turning the abstract instruction into a concrete physical action. Crucially the same dance can be staged on different-sized stages, so one group has many representations, and the list a theory chooses is literally the <strong>list of slots its particles can occupy</strong>. Picking which representation a field sits in is therefore picking how that particle feels each symmetry's pull.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Fundamental / antifundamental / adjoint representation {#fundamental-adjoint-rep}

<p class="entry-definition">Formally, for $G \subseteq GL(N,\mathbb{C})$ the fundamental rep is $V = \mathbb{C}^N$, the antifundamental is its conjugate $\bar V$, and the adjoint is $\mathfrak{g}$ under $g \cdot X = gXg^{-1}$ (dimension $N^2-1$ for $SU(N)$). These label the <a href="#standard-model-group">Standard Model</a> particle content and the $SU(5)$ multiplets $\mathbf{5},\,\bar{\mathbf{5}},\,\mathbf{10},\,\mathbf{24}$. Anchored in <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code> (code-<code>sorry</code>-free, 0 axioms — verified) and <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code>, which proves $SU(5)$ <a href="#anomaly">anomaly</a> cancellation $1 + (-1) = 0$; the latter is code-<code>sorry</code>-free but carries one local axiom (<code>Spin10SpinorAnomalyFreeHolds.placeholder</code>) for the $\mathrm{Spin}(10)$ spinor case. See also <a href="#group-representation">representation</a>.</p>
<!--P:fundamental-adjoint-rep--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="24" r="8" stroke="currentColor" stroke-width="2.2"></circle><circle cx="22" cy="24" fill="currentColor" r="2.4" stroke="none"></circle><circle cx="58" cy="24" r="8" stroke="var(--accent2)" stroke-dasharray="3 2.5" stroke-width="2.2"></circle><circle cx="58" cy="24" fill="var(--accent2)" r="2.4" stroke="none"></circle><circle cx="40" cy="56" r="12" stroke="var(--warn)" stroke-width="2.2"></circle><path d="M40 44 A12 12 0 0 1 51 50" stroke="var(--warn)" stroke-width="2.4"></path><path d="M51 50 l-5 -1 M51 50 l-1 -5" stroke="var(--warn)" stroke-width="2.4"></path><circle cx="40" cy="56" fill="var(--heading)" r="2.4" stroke="none"></circle></svg></div><p class="plain-text">Think of a symmetry group as a deck of shuffles, and ask <em>what is it shuffling?</em> In the <strong>fundamental</strong> representation it shuffles the obvious $N$-component vector — the "deck of cards" itself, where quarks sit; the <strong>antifundamental</strong> is the mirror deck carrying the opposite charge, home to antiquarks. The <strong>adjoint</strong> is the deck shuffling <em>its own shuffling rules</em> ($g\cdot X = gXg^{-1}$), which is exactly where the gauge bosons live and has $N^2-1$ slots. So fundamental, mirror, and self-acting are three different roles the same group plays, and the Standard Model assigns each particle to one of them.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Standard Model gauge group / hypercharge / Z₆ quotient {#standard-model-group}

<p class="entry-definition">The Standard Model gauge algebra is su(3)⊕su(2)⊕u(1). A commonly used global gauge group is the corresponding product with an appropriate discrete quotient fixed by the representation convention.</p>
<p class="entry-scope">The minimal Standard Model has 15 Weyl fermions per generation. A 16th slot is a right-handed neutrino extension, as used in Spin(10) models; it is not part of the minimal count.</p>

<p>Source: <code>PhysProof/Physics/GUT/StandardModelGroup.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Standard Model / fermion generation {#standard-model}

<p class="entry-definition">The Standard Model describes electromagnetic, weak and strong interactions through a gauge theory with three fermion generations and a Higgs sector. Its gauge algebra is su(3)⊕su(2)⊕u(1).</p>
<p class="entry-scope">A minimal generation has 15 Weyl fermions. The often-mentioned Spin(10) 16 adds a right-handed neutrino; gravity and a complete explanation of neutrino masses are outside the minimal model.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## SU(2) spin-j irreducible representation {#su2-irrep}

<p class="entry-definition">Formally, the spin-$j$ irreducible <a href="#group-representation">representation</a> of $SU(2)$ has dimension $2j+1$ and Casimir eigenvalue $j(j+1)$; tensor products decompose by the Clebsch–Gordan rule $j_1\otimes j_2 = \bigoplus_{j=|j_1-j_2|}^{j_1+j_2} j$, which governs how reps combine at <a href="#spin-network">spin-network</a> vertices in loop quantum gravity. Anchored in <code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code>. Honest status (grep + <code>.sorry-db</code> verified): the file is code-<code>sorry</code>-free; the dimension/Casimir facts and the Clebsch–Gordan <em>dimension count</em> (<code>clebschGordanDecomp</code>) are genuine proofs, while the harder equivariant-isomorphism statement is honestly axiom-discharged via <code>clebschGordan_equivariant_iso_inhabited_axiom</code> (with a tracked <code>clebschGordanDecomp_unconditional</code> companion) — the file carries that one local axiom. See <a href="#su-n">SU(N)</a> and <a href="#spin-spinor">spin / spinor</a>.</p>
<!--P:su2-irrep--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" stroke-width="1.2" x1="40" x2="40" y1="16" y2="64"></line><circle cx="40" cy="20" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="40" cy="34" fill="var(--accent2)" r="3.5" stroke="none"></circle><circle cx="40" cy="48" fill="var(--accent2)" r="3.5" stroke="none"></circle><circle cx="40" cy="62" fill="currentColor" r="3.5" stroke="none"></circle><path d="M52 26 a18 18 0 0 1 0 28" stroke="var(--ok)" stroke-width="1.8"></path><path d="M28 54 a18 18 0 0 1 0 -28" stroke="var(--ok)" stroke-width="1.8"></path></svg></div><p class="plain-text">Picture a spinning top whose total spin $j$ can only be $0, \tfrac12, 1, \tfrac32, \dots$, and for each value the compass needle can point to exactly <strong>$2j+1$</strong> distinct tilts — these tilts are the angular-momentum multiplet you met in quantum mechanics. These spin-$j$ packages are the <strong>indivisible atoms</strong> of $SU(2)$ symmetry: you cannot split one into smaller symmetric pieces. When two tops combine, the result reshuffles into a clean ladder of new packages, $j_1\otimes j_2 = \bigoplus_{j=|j_1-j_2|}^{j_1+j_2} j$ — the Clebsch–Gordan rule that tells you which spins can come out when two reps merge.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Spin / spinor {#spin-spinor}

<p class="entry-definition">Spin describes how a quantum state transforms under rotations. Irreducible SU(2) representations have spin j=0,1/2,1,… and dimension 2j+1.</p>
<p class="entry-scope">The fundamental spinor of SU(2) is the two-dimensional spin-1/2 representation. Higher half-integer spin representations are not all the fundamental spinor.</p>

<p>Source: <code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## General relativity / Einstein equations {#general-relativity}

<p class="entry-definition">Formally, the Einstein field equations read $G_{\mu\nu} = 8\pi G\,T_{\mu\nu}$ (in units $c=1$), where the Einstein tensor $G_{\mu\nu} = R_{\mu\nu} - \tfrac12 R\,g_{\mu\nu}$ encodes <a href="#metric-curvature">metric and curvature</a> and $T_{\mu\nu}$ is the stress–energy tensor. This is a cross-cutting concept; PhysProof engages it through <a href="#jacobson-equation-of-state">Jacobson’s thermodynamic derivation</a> of the equations, the discrete <a href="#regge">Regge calculus</a> approach, and the canonical-gravity <a href="#wheeler-dewitt">Wheeler–DeWitt</a> constraint.</p>
<!--P:general-relativity--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="1.6" viewbox="0 0 80 80"><path d="M10 30 Q40 50 70 30" stroke="var(--rule)"></path><path d="M10 40 Q40 64 70 40" stroke="var(--fg-dim)"></path><path d="M10 52 Q40 76 70 52" stroke="var(--rule)"></path><path d="M10 30 Q14 41 10 52" stroke="var(--rule)"></path><path d="M70 30 Q66 41 70 52" stroke="var(--rule)"></path><circle cx="40" cy="50" fill="var(--heading)" r="7" stroke="none"></circle><circle cx="58" cy="36" fill="var(--accent2)" r="2.6" stroke="none"></circle></svg></div><p class="plain-text">Picture a heavy bowling ball resting on a stretched rubber sheet: it dimples the fabric, and a marble rolled nearby curves toward it not because of an invisible pull but because the <strong>surface itself is bent</strong>. That is gravity in general relativity — mass and energy warp spacetime, and free objects simply coast along the straightest available paths through that warped geometry. The Einstein equation $G_{\mu\nu} = 8\pi G\, T_{\mu\nu}$ is the precise bookkeeping: the left side $G_{\mu\nu}$ measures the curvature, the right side $T_{\mu\nu}$ measures the energy and matter sitting there. In Wheeler's phrase, <strong>matter tells spacetime how to curve, and curvature tells matter how to move</strong>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Metric / curvature {#metric-curvature}

<p class="entry-definition">Formally, a (pseudo-)Riemannian metric $g_{\mu\nu}$ defines the line element $ds^2 = g_{\mu\nu}\,dx^\mu dx^\nu$; its Levi-Civita connection yields the Riemann curvature tensor $R^\rho{}_{\sigma\mu\nu}$, which vanishes exactly when the space is flat. Curvature drives <a href="#general-relativity">general relativity</a> (the Einstein tensor is built from it), the discrete deficit angles of <a href="#regge">Regge calculus</a>, and the area–entropy relations behind <a href="#holographic-entropy">holographic entropy</a> and <a href="#jacobson-equation-of-state">Jacobson’s derivation</a>. This is a cross-cutting concept rather than a single Lean module. Note: the gauge-theoretic <a href="#curvature-2form">curvature 2-form</a> is a related but distinct notion (curvature of a connection on a bundle, not of the spacetime metric).</p>
<!--P:metric-curvature--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" r="28" stroke="var(--fg-dim)" stroke-width="1.6"></circle><path d="M12 40 Q40 24 68 40" stroke="var(--rule)" stroke-width="1.2"></path><path d="M12 40 Q40 56 68 40" stroke="var(--rule)" stroke-width="1.2"></path><path d="M40 12 Q56 40 40 68" stroke="var(--rule)" stroke-width="1.2"></path><path d="M40 12 Q24 40 40 68" stroke="var(--rule)" stroke-width="1.2"></path><path d="M30 26 L44 26 L37 14 Z" fill="none" stroke="var(--accent2)" stroke-width="2"></path><path d="M40 20 L40 30" stroke="var(--heading)" stroke-width="2"></path><path d="M40 30 L36 26 M40 30 L44 26" stroke="var(--heading)" stroke-width="2"></path></svg></div><p class="plain-text">Imagine handing every point in space a tiny <strong>ruler-and-protractor kit</strong>: that local kit is the metric $g_{\mu\nu}$, telling you how to measure distances and angles right where you stand. <strong>Curvature</strong> is what you discover when you try to stitch all those local kits together and find they don't fit flat, the way you can't wrap a sheet of paper smoothly around a globe. The honest test is to walk a closed loop carrying an arrow that never turns in your own hands: on a flat plane it comes back pointing the same way, but on a curved surface it returns rotated. That leftover rotation is exactly what the Riemann tensor records, and its vanishing is the precise meaning of flat space.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Special relativity / Poincaré & Lorentz invariance {#special-relativity}

<p class="entry-definition">Formally, the symmetries of flat (Minkowski) spacetime form the Lorentz group $O(1,3)$ — boosts and rotations preserving $ds^2 = -dt^2 + dx^2 + dy^2 + dz^2$ — extended by spacetime translations to the Poincaré group. Lorentz/Poincaré invariance is a foundational input to relativistic quantum field theory: it appears in the <a href="#wightman">Wightman axioms</a>, constrains the <a href="#renormalization-group">renormalization group</a>, and underlies <a href="#causal-structure">causal structure</a>. This is a cross-cutting concept; in the Euclidean reformulation used for constructive QFT the signature is changed by <a href="#wick-rotation">Wick rotation</a> — see <a href="#minkowski-euclidean-signature">Minkowski vs Euclidean signature</a>.</p>
<!--P:special-relativity--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.4" x1="40" x2="40" y1="8" y2="72"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="8" x2="72" y1="40" y2="40"></line><line stroke="var(--rule)" stroke-width="1.2" x1="14" x2="66" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-width="1.2" x1="66" x2="14" y1="14" y2="66"></line><line stroke="currentColor" stroke-width="2.2" x1="40" x2="58" y1="40" y2="22"></line><circle cx="58" cy="22" fill="currentColor" r="3" stroke="none"></circle><line stroke="var(--accent2)" stroke-width="2.2" x1="40" x2="60" y1="40" y2="30"></line><circle cx="60" cy="30" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M55 40 A15 15 0 0 0 51 29" stroke="var(--heading)" stroke-width="1.6"></path></svg></div><p class="plain-text">Picture two travellers comparing notes after a journey: one stayed home, one flew off near light-speed. They <strong>disagree about how long the trip took and how far it was</strong> -- moving clocks run slow and moving rulers shrink -- yet they agree perfectly on one combined quantity, the spacetime <strong>interval</strong> between departure and arrival. It works like a rotation: tilting a stick changes how much of it points along your width versus your depth, but never its true length. Lorentz boosts are exactly such rotations that mix time and space, and demanding that the speed of light come out the same for everyone is what forces this mixing. The full set of allowed shifts -- boosts, rotations, and slides in space and time -- is the <strong>Poincaré group</strong>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Minkowski vs Euclidean signature {#minkowski-euclidean-signature}

<p class="entry-definition">A Lorentzian metric has one time direction with sign opposite to the spatial directions; a Euclidean metric is positive definite. The signature changes causal and analytic structure.</p>
<p class="entry-scope">Wick rotation is a method of analytic continuation between suitable real-time and imaginary-time quantities. It neither guarantees convergence of an arbitrary path integral nor by itself constructs a physical quantum field theory.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Causal structure / light cone {#causal-structure}

<p class="entry-definition">Formally, the metric of spacetime sorts the displacement between two events into <em>timelike</em> ($ds^2 &lt; 0$ in the $-+++$ convention), <em>null</em> ($ds^2 = 0$, exactly on the cone), or <em>spacelike</em> ($ds^2 &gt; 0$, the elsewhere). Only timelike- and null-separated events can be causally linked, because no signal travels faster than $c$. This ordering is the raw material that a <a href="#causal-set">causal set</a> promotes to fundamental reality, that the <a href="#wightman">Wightman axioms</a> encode as microcausality (spacelike-separated fields commute), and that <a href="#bousso">Bousso's covariant bound</a> uses to define light-sheets. The non-classical correlations of <a href="#bell-theorem">Bell's theorem</a> respect this structure: they never transmit a usable signal outside the light cone.</p>
<!--P:causal-structure--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 40 L16 12 L64 12 Z" fill="none" stroke="currentColor" stroke-width="2"></path><path d="M40 40 L16 68 L64 68 Z" fill="none" stroke="var(--fg-dim)" stroke-width="1.6"></path><ellipse cx="40" cy="12" rx="24" ry="5" stroke="var(--rule)" stroke-width="1.2"></ellipse><circle cx="40" cy="40" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="40" cy="22" fill="var(--ok)" r="2.6" stroke="none"></circle><circle cx="70" cy="42" fill="var(--bad)" r="2.6" stroke="none"></circle></svg></div><p class="plain-text">Stand at any event and set off a <strong>flash of light</strong> in all directions: the expanding sphere of that flash sweeps out a cone in spacetime. Everything inside the upward cone is your <strong>future</strong> -- places you could still reach or influence -- everything inside the downward cone is your <strong>past</strong> that could have influenced you, and everything outside is the "elsewhere," forever out of causal touch because no signal beats light. This cone is the geometry of what-can-cause-what: timelike and null separations can be linked, spacelike ones cannot. It is the structure causal sets treat as bedrock, that quantum field theory enforces by making spacelike fields commute, and that Bell correlations respect by never smuggling a usable message outside the cone.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Black hole / event horizon {#black-hole-horizon}

<p class="entry-definition">An event horizon is the boundary beyond which signals cannot reach the specified future exterior, usually future null infinity in an asymptotically flat spacetime. It is a global causal notion.</p>
<p class="entry-scope">The classical area theorem requires energy and global regularity assumptions. Quantum evaporation is not covered by the unqualified claim that every event horizon always grows.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Thermodynamic entropy / second law {#thermodynamic-entropy}

<p class="entry-definition">Thermodynamic entropy is a state function governing equilibrium heat relations and the second law. For an isolated system its total entropy does not decrease in the thermodynamic description.</p>
<p class="entry-scope">A subsystem may lose entropy by exporting it. Erasure costs depend on the memory distribution, reservoir and correlations; kBT ln 2 is the familiar unbiased-bit thermal case, not a universal cost of every computation.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Partition function {#partition-function}

<p class="entry-definition">Formally $Z = \sum_i e^{-E_i / (k_B T)}$ (or an integral over continuous states), summing the Boltzmann factor over states of energy $E_i$. It normalizes the probabilities, $p_i = e^{-E_i/(k_B T)} / Z$, and packs the thermodynamics into derivatives of $\ln Z$ (e.g. mean energy $\langle E\rangle = -\partial_\beta \ln Z$ with $\beta = 1/(k_B T)$). In lattice field theory the same object is a path-integral sum over field configurations: the <a href="#yang-mills-2d">2D Yang–Mills</a> partition function is computed exactly, the <a href="#transfer-matrix">transfer matrix</a> rewrites $Z$ as a product over time slices, and the <a href="#cluster-expansion">cluster expansion</a> controls $\ln Z$ at strong coupling.</p>
<!--P:partition-function--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M16 14 h30 l-13 18 13 18 h-30" stroke="var(--heading)"></path><line stroke="var(--fg-dim)" x1="50" x2="50" y1="24" y2="60"></line><circle cx="58" cy="54" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="62" cy="44" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="66" cy="36" fill="var(--accent2)" r="2.5" stroke="none"></circle><circle cx="70" cy="30" fill="var(--accent2)" r="2.5" stroke="none"></circle><path d="M54 60 q12 -22 22 -32" stroke="var(--ok)" stroke-width="1.4"></path></svg></div><p class="plain-text">Think of a casino cashier tallying every possible bet on the table, but weighting each one by how likely it is to come up at the current "temperature" of the game. The partition function $Z = \sum_i e^{-E_i/(k_B T)}$ is exactly that <strong>master tally</strong>: it adds up a Boltzmann weight for every state, where low-energy states count heavily and high-energy ones are exponentially suppressed. Once you have this one number, every thermodynamic quantity falls out by differentiating its logarithm — mean energy, entropy, and pressure are all just slopes of $\ln Z$. In lattice field theory the very same sum becomes a path integral over field configurations, which is how the 2D Yang-Mills partition function gets computed exactly.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Coupling constant {#coupling-constant}

<p class="entry-definition">A coupling measures the strength of an interaction in a chosen model and normalization. Its renormalized value can depend on the energy scale, with that dependence described by a beta function.</p>
<p class="entry-scope">Pure nonabelian Yang–Mills has a negative perturbative beta function at sufficiently weak coupling. Matter content and regime matter; a coupling need not decrease at every scale in every gauge theory.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Continuum limit / scaling limit {#continuum-limit}

<p class="entry-definition">The subtlety is that you cannot just set $a = 0$: the bare parameters (masses, <a href="#coupling-constant">couplings</a>) must be tuned <em>as functions of</em> $a$ so that physical quantities stay finite. That tuning is exactly the <a href="#renormalization-group">renormalization group</a> flow toward a fixed point. Constructing a 4D Yang–Mills continuum limit with a mass gap is the heart of the Clay problem; PhysProof's <a href="#lattice-gauge">lattice gauge</a> scaffolding is the discrete starting point. The same idea recurs in quantum gravity: <a href="#regge">Regge calculus</a> refines a triangulation, and a <a href="#causal-set">causal set</a> seeks a continuum spacetime as its coarse-grained limit.</p>
<!--P:continuum-limit--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M12 58 h6 v-6 h6 v-8 h8 v-6 h8 v-8 h8" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M56 16 h6" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M12 58 q20 -8 26 -22 t24 -20" stroke="var(--ok)"></path><line stroke="var(--warn)" stroke-width="1.4" x1="14" x2="22" y1="66" y2="66"></line><path d="M22 66 l-4 -2 4 -2" stroke="var(--warn)" stroke-width="1.4"></path><path d="M14 66 l4 -2 -4 -2" stroke="var(--warn)" stroke-width="1.4"></path></svg></div><p class="plain-text">To study a smooth coastline on a computer you first approximate it with pixels on a grid; the continuum limit asks what happens as you shrink those pixels toward zero size and the grid melts back into a true curve. For a physical theory the grid spacing is the lattice spacing $a$, but you <strong>cannot simply set $a = 0$</strong> — you must re-tune the bare masses and couplings as $a$ shrinks so that measurable quantities stay finite, and that tuning is exactly the renormalization-group flow toward a fixed point. Building a 4D Yang-Mills continuum limit that keeps a mass gap is the heart of the Clay Millennium problem, with PhysProof's lattice gauge scaffolding as the discrete starting point. The same shrink-the-grid idea recurs in quantum gravity, where Regge calculus refines a triangulation and a causal set hunts for spacetime as its coarse-grained limit.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Planck units / natural units {#planck-units}

<p class="entry-definition">The Planck length is $\ell_P = \sqrt{\hbar G / c^3} \approx 1.6\times 10^{-35}$ m, with companion Planck time $t_P = \ell_P / c$ and Planck energy $E_P = \sqrt{\hbar c^5 / G} \approx 1.2\times 10^{19}$ GeV. “Natural units” more broadly means setting $c = \hbar = 1$ (and sometimes $k_B = 1$) so equations shed their conversion clutter. The Planck area $\ell_P^2$ is the natural grain in the <a href="#bekenstein-hawking-entropy">Bekenstein–Hawking</a> entropy $S = k_B A/(4\ell_P^2)$ and in the <a href="#bousso">Bousso bound</a>; the constants themselves are catalogued under <a href="#fundamental-constants">fundamental constants</a> and pushed to their physical extreme by the <a href="#ultimate-laptop">ultimate laptop</a>.</p>
<!--P:planck-units--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="30" cy="24" r="9" stroke="var(--accent2)"></circle><circle cx="50" cy="24" r="9" stroke="var(--ok)"></circle><circle cx="40" cy="40" r="9" stroke="var(--warn)"></circle><path d="M40 51 v6 M40 57 l-4 -4 M40 57 l4 -4" stroke="var(--fg-dim)" stroke-width="1.4"></path><rect fill="currentColor" height="10" stroke="var(--heading)" stroke-width="1.4" width="10" x="35" y="60"></rect></svg></div><p class="plain-text">Instead of measuring length in meters — a unit accidentally sized to the human body — you can forge a ruler out of nature's own constants: gravity ($G$), the quantum ($\hbar$), and the speed of light ($c$). There turns out to be <strong>exactly one</strong> way to combine these three into a length, and it comes out absurdly tiny, the Planck length $\ell_P \approx 1.6\times 10^{-35}$ m — the scale where spacetime itself is expected to go quantum. "Natural units" generalize the trick by setting $c = \hbar = 1$ so equations shed their conversion clutter. The Planck <strong>area</strong> $\ell_P^2$ is the fundamental grain in the Bekenstein-Hawking entropy $S = k_B A/(4\ell_P^2)$, tiling a black hole's horizon like pixels on a screen.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Fundamental constants ($c$, $\hbar$, $G$, $k_B$) {#fundamental-constants}

<p class="entry-definition">Fundamental constants set the scales and conversion factors in physical laws: c links space and time, ℏ sets the quantum action scale, G controls gravitational coupling and kB converts temperature to energy.</p>
<p class="entry-scope">ℏ is not a universal smallest permitted action. Exact SI defining constants and experimentally determined constants have different uncertainty status; cite the convention and adjustment used.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Local hidden-variable theory {#hidden-variable-theory}

<p class="entry-definition">A local hidden-variable model explains joint measurement outcomes through shared variables with local response laws. Bell inequalities constrain such models when the measurement settings are statistically independent of the shared variables.</p>
<p class="entry-scope">A CHSH violation challenges that joint package, including locality and measurement independence, with experimental loopholes and uncertainty assessed. It does not refute every possible hidden-variable theory.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Standard deviation / sigma ($\sigma$) significance {#sigma-significance}

<p class="entry-definition">A standard deviation σ measures spread under a specified statistical model. An nσ discrepancy compares a deviation with the relevant uncertainty, whose combination must account for correlations and distributional assumptions.</p>
<p class="entry-scope">TestablePrediction consistency is interval containment. That formal predicate is not by itself a p-value, a discovery significance or a claim that the true value must lie inside a quoted one-sigma interval.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Variational / minimal-surface principle {#variational-principle}

<p class="entry-definition">Formally, you extremize a functional — most often the action $S = \int L\, dt$ — by demanding $\delta S = 0$, which yields the <a href="#euler-lagrange">Euler–Lagrange</a> equations as the equations of motion. The same calculus-of-variations machinery finds geodesics, minimal surfaces, and — in <a href="#holographic-entropy">holographic entropy</a> — the Ryu–Takayanagi minimal surface whose area gives the entanglement entropy. The <a href="#cheeger">Cheeger constant</a> is likewise a minimization (the cheapest cut of a graph or manifold), and the <a href="#path-integral-action">path-integral action</a> reweights this principle quantum-mechanically by summing over <em>all</em> paths.</p>
<!--P:variational-principle--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="20" cy="22" fill="currentColor" r="3"></circle><circle cx="60" cy="22" fill="currentColor" r="3"></circle><path d="M20 22 C26 8 54 8 60 22" stroke="var(--fg-dim)" stroke-dasharray="3 3"></path><path d="M20 22 C26 40 54 40 60 22" stroke="var(--fg-dim)" stroke-dasharray="3 3"></path><path d="M20 22 C30 56 50 56 60 22" stroke="var(--ok)"></path><path d="M30 50 L34 53 M50 50 L46 53" stroke="var(--ok)"></path></svg></div><p class="plain-text">Dip a wire loop in soapy water and the film that forms is never random — it instantly settles into the <strong>shape of least area</strong>, as if nature solved an optimization for free. A variational principle generalizes this: you write down a total quantity (most often the action $S=\int L\,dt$) and demand it sit at an extremum, <code>δS = 0</code>, which spits out the equations of motion (the Euler–Lagrange equations). The same machinery finds geodesics, the Ryu–Takayanagi minimal surface whose area is an entanglement entropy, and the cheapest cut behind the Cheeger constant. Quantum mechanics softens the rule into a path integral that sums over <strong>every</strong> path instead of picking just one.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Falsifiability / Popper {#falsifiability}

<p class="entry-definition">A claim is empirically falsifiable when it specifies observable outcomes that would count against it under its stated auxiliary assumptions.</p>
<p class="entry-scope">A measurement inconsistent with an encoded model tests the model–measurement package and its applicability. It does not overturn a valid mathematical proof of an implication whose physical premises fail.</p>

<p>Source: <code>docs/VALIDATION-AS-PROOF.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## IsAware predicate (A1–A4 conjunction) {#isaware-predicate}

<p class="entry-definition">IsAware is the conjunction of the four Core AWARENESS conditions: executable alphabetization closure, positive temperature, an existential genuine classifier verdict and a numerical benchmark-tolerance condition.</p>
<p class="entry-scope">The literal predicates are deliberately distinguished from richer witnesses. They do not alone prove physical erasure accounting, classifier correctness, actual audit execution or consciousness.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## PhysicalAwareSystem (the carrier 5-tuple) {#physical-aware-system}

<p class="entry-definition">PhysicalAwareSystem bundles the state carrier and the physical, encoding, classification and benchmark data used to state Core AWARENESS.</p>
<p class="entry-scope">Bundling an interpreter does not prove it universal, and assigning a physical parameter does not establish an empirical identification. Inspect the concrete witness and the stronger Rich predicates separately.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Alphabetizer (universal interpreter + encoder) {#alphabetizer}

<p class="entry-definition">An alphabetizer bundles an interpreter, an encoder and a target function. Alphabetization closure says there is a code that the interpreter runs on every encoded state to reproduce that target function.</p>
<p class="entry-scope">The structure names its interpreter <code>interp</code>; the field’s presence alone does not prove Turing universality, self-understanding or an adequate encoding of the physical system. Those are additional requirements.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## A2 thermodynamic grounding (Landauer positivity) {#a2-thermodynamic-grounding}

<p class="entry-definition">A2, the thermodynamic-grounding condition of AWARENESS, is the literal proposition that the system’s temperature is strictly positive.</p>
<p class="entry-scope">The concrete room-temperature witness proves this positivity. Establishing a physical erasure cost, energy budget or entropy capacity requires separate assumptions and results; A2 alone does not compare a Landauer floor with a Bekenstein ceiling.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## A3 honest self-accounting {#a3-honest-self-accounting}

<p class="entry-definition">A3, honest self-accounting, says the system’s classifier returns the verdict <code>genuine</code> for at least one derivation.</p>
<p class="entry-scope">This is an existential non-vacuity condition. It does not prove the classifier sound, identify every proof defect or certify that the external audit pipeline actually ran. The engineering workflow needs its own evidence.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## A4 empirical coupling / anchoring {#a4-empirical-coupling}

<p class="entry-definition">Core A4 compares each benchmark’s predicted and measured values with an allowed tolerance. The richer interval benchmark connects formal predictions or bounds with cited external data.</p>
<p class="entry-scope">The number and strength of checks depend on the witness. Agreement with broad windows is weaker than a derived precise prediction; neither form independently proves data provenance, statistical calibration or model applicability.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Empirical.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## AWARENESS independence / irredundancy of A1–A4 {#awareness-independence}

<p class="entry-definition">This is the Lean backing for the paper's otherwise-unargued “why exactly four.” In <code>PhysProof/Foundations/Awareness/Independence.lean</code> (verified: zero proof-term sorry, zero axioms; every result <code>assert_no_sorry</code> + <code>assert_pure_kernel</code> guarded), four countermodels each flip one field of a uniformly-good base: an interpreter that never reproduces $f$ (fails A1), a substrate at $T = -1$ (fails A2), a classifier that never returns <code>.genuine</code> (fails A3), and a benchmark entry whose deviation exceeds the budget (fails A4). The omnibus <code>awareness_conditions_independent</code> proves the four-way conjunction <a href="#awareness">IsAware</a> is irredundant. Crucially this is irredundancy, <em>not</em> completeness — it does not claim the four are the uniquely correct or sufficient set. Related: <a href="#awareness">AWARENESS</a>, <a href="#awareness-underdetermination">underdetermination</a>.</p>
<!--P:awareness-independence--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="8" rx="2" stroke="var(--heading)" width="44" x="18" y="22"></rect><path d="M24 30 L20 66" stroke="var(--ok)"></path><path d="M36 30 L34 66" stroke="var(--ok)"></path><path d="M44 30 L46 56 L48 60" stroke="var(--bad)" stroke-dasharray="3 3"></path><path d="M56 30 L60 66" stroke="var(--ok)"></path><circle cx="47" cy="63" fill="var(--bad)" r="2.5" stroke="none"></circle></svg></div><p class="plain-text">Picture a four-legged stool: the obvious worry is whether one leg is just dead weight that the other three already hold up. <strong>Independence answers "could you drop a condition?" by building four broken stools</strong> — each one a machine that passes three of A1–A4 perfectly and fails exactly the fourth (an interpreter that can't reproduce itself, a substrate at temperature $T=-1$, a classifier that never says <code>genuine</code>, a benchmark that misses its budget). Because each leg has its own countermodel, none is secretly implied by the others, so all four genuinely pull their weight. Be careful about the claim's scope: this shows the four are <strong>irredundant, not complete</strong> — it never says these four are the uniquely right or sufficient set.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Underdetermination (AWARENESS ⇏ consciousness) {#awareness-underdetermination}

<p class="entry-definition">AWARENESS underdetermination means that the structural predicate does not force the separately specified phenomenal or agency markers in the formal model.</p>
<p class="entry-scope">A freely varied marker demonstrates logical non-entailment in that model. Identifying a marker with actual consciousness requires an interpretation outside the proof; no converse or consciousness ranking is established.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Falsifiability decomposition (semi-decidable vs decidable core) {#falsifiability-decomposition}

<p class="entry-definition">The AWARENESS falsifiability decomposition separates its finite numerical conditions from existential claims about encodings and classifier witnesses.</p>
<p class="entry-scope">Existential quantification alone does not give a semidecision procedure. Effective witness enumeration and an effectively checkable relation are needed; the abstract bundles can contain arbitrary functions.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Searle boundary {#searle-boundary}

<p class="entry-definition">The Searle boundary names the distinction between manipulating formal symbols or certifying a formal classifier and establishing what an external running system means, does or experiences.</p>
<p class="entry-scope">The Rich AWARENESS modules strengthen and prove internal A3 classifier properties. That leaves the separate engineering question of whether a live audit pipeline actually ran on the claimed source; it is not a claim that A3 has no possible Lean strengthening.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Rich.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Szilard engine {#szilard-engine}

<p class="entry-definition">In PhysProof the Szilard ceiling is one side of the information-thermodynamic <a href="#triangle">Triangle</a>, anchored in <code>PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean</code> (verified: no in-code <code>sorry</code> or <code>axiom</code> declarations; the only “sorry” text is in prose). The Szilard side is brought in as a referenced <a href="#testable-prediction">Validation</a> Measurement (Toyabe 2010 / Koski 2014), not a from-scratch derivation; the file's one numeric theorem proves parity between the Jun 2014 Landauer saturation and the Szilard ceiling, both normalized to $1$ in units of $k_B T \ln 2$. Related: <a href="#landauer">Landauer</a>, <a href="#triangle">Triangle</a>, <a href="#mandelstam-tamm">Mandelstam–Tamm</a>, <a href="#ultimate-laptop">ultimate laptop</a>.</p>
<!--P:szilard-engine--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="32" rx="2" stroke="var(--fg-dim)" width="56" x="12" y="24"></rect><line stroke="var(--heading)" stroke-width="2.4" x1="34" x2="34" y1="24" y2="56"></line><circle cx="22" cy="40" fill="currentColor" r="4" stroke="none"></circle><path d="M34 40 L50 40" stroke="var(--ok)"></path><path d="M45 35 L50 40 L45 45" stroke="var(--ok)"></path><circle cx="58" cy="30" r="3" stroke="var(--accent2)" stroke-width="1.6"></circle><path d="M55 30 L52 28 M52 28 L52 24" stroke="var(--accent2)" stroke-width="1.4"></path></svg></div><p class="plain-text">Picture a sealed box with exactly <strong>one</strong> gas molecule bouncing inside, and a tiny clerk who peeks to learn which half it sits in. Armed with that single fact, the clerk slides a frictionless piston up against the empty half and lets the lone molecule batter it outward, harvesting work as the gas expands. Szilard's 1929 punchline: that one <strong>bit</strong> of knowledge is worth at most $k_B T \ln 2$ of work, never more. It is Landauer's mirror image — erasing a bit <em>costs</em> $k_B T \ln 2$, while spending a bit <em>pays</em> $k_B T \ln 2$ — and the two together quietly settle the Maxwell-demon paradox by putting a hard price tag on information itself.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Mandelstam–Tamm bound {#mandelstam-tamm}

<p class="entry-definition">The Mandelstam–Tamm bound gives τ≥πℏ/(2ΔE) for orthogonalization of a pure state under a time-independent Hamiltonian, where ΔE is its energy standard deviation.</p>
<p class="entry-scope">Margolus–Levitin instead uses mean energy above the ground state. A theorem or axiom about one bound is not automatically a proof of the other.</p>

<p>Source: <code>PhysProof/Validation/QuantumSpeedLimitTest.lean</code></p>
<p class="entry-references"><a href="https://arxiv.org/abs/1705.08023" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and scope compared with the cited primary documentation; local path provides implementation context. No fresh independent kernel replay or experimental replication claimed.

## Landauer's principle {#landauer}

<p class="entry-definition">Resetting an initially unbiased classical bit to a fixed value while coupled to an initially thermal, uncorrelated reservoir at temperature T has an average heat cost of at least kBT ln 2 under the standard erasure assumptions.</p>
<p class="entry-scope">The general bound concerns entropy reduction and depends on the state, correlations and reservoir model. It is not a universal energy cost per instruction, proof or build. At about 300 K, kBT ln 2 is roughly 2.9 × 10⁻²¹ joules.</p>

<p>Source: <code>PhysProof/Validation/LandauerTest.lean</code> · <a href="https://arxiv.org/abs/1306.4352" target="_blank" rel="noopener">Reeb and Wolf: Landauer assumptions</a></p>
<p class="entry-references"><a href="https://arxiv.org/abs/1306.4352" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and scope compared with the cited primary documentation; local path provides implementation context. No fresh independent kernel replay or experimental replication claimed.

## Superconducting flux and Josephson metrology {#josephson-metrology}

<p class="entry-definition">Superconducting metrology relates flux, voltage and frequency through the flux quantum <em>h</em>/(2<em>e</em>) and Josephson constant 2<em>e</em>/<em>h</em>. PhysProof proves integer winding from a single-valued phase, differentiates a specified constant-voltage phase law, and checks exact arithmetic on the chosen SI constants. The Cooper-pair charge, phase–flux coupling and phase law are model inputs; this does not derive a junction from its microscopic material.</p>
<!--P:josephson-metrology--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="25" cy="39" r="15"/><path d="M25 24V39L35 31"/><path d="M46 57H56V44H66V31H75" stroke="var(--ok)"/><path d="M44 20V62H76" stroke="var(--fg-dim)"/></svg></div><p class="plain-text">A phase that returns to its starting point counts whole turns; a phase that turns steadily acts like a clock. The analogy explains the winding and rate, while the coupling to flux or voltage remains a physical modelling assumption.</p></div></details><!--/P-->
<p><strong>Example.</strong> The idealized 10 GHz first Shapiro-step calculation gives about 20.678 microvolts. It is a model calculation, not a new measurement.</p>
<p>Source: <code>PhysProof/Physics/CondensedMatter/JosephsonRelation.lean</code>, especially <code>flux_quantized</code>, <code>josephson_ac_voltage</code> and <code>shapiroStepMicroVolt</code>. Read the application and its scope in <a href="/materials-technology">From Proof to Prototype</a>.</p>

Source reviewed 2026-10-10 at revision b549aedc1b7b · Compared condensate_singlevalued_iff, flux_quantized, josephson_ac_voltage and the explicit SI definitions/bands directly with the entry. Model premises and illustrative frequency distinguished from measured data; source inspection only, not new kernel replay or experimental verification.

## Bekenstein bound {#bekenstein}

<p class="entry-definition">The Bekenstein bound proposes S≤2πkB RE/(ℏc) for an appropriate isolated, weakly gravitating system of energy E and enclosing radius R. In bits, divide the entropy by kB ln 2.</p>
<p class="entry-scope">Its regime and meaning of energy and size are essential. It is not an unconditional bound on every arbitrary region, and it differs from covariant entropy bounds and the black-hole area law.</p>

<p>Source: <code>PhysProof/Physics/Quantum/BekensteinBound.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Wightman axioms {#wightman}

<p class="entry-definition">Wightman axioms describe relativistic quantum fields as operator-valued distributions on a Hilbert space, with common-domain conditions, spacetime covariance, a positive-energy spectrum, locality and an appropriate vacuum/cyclicity requirement.</p>
<p class="entry-scope">Exact axiom packaging varies. Building a four-dimensional Yang–Mills theory requires a model satisfying the full specification; a positive mass gap is an additional spectral requirement.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## PVM (projection-valued measure) {#pvm}

<p class="entry-definition">A projection-valued measure assigns an orthogonal projection to each measurable set, sends the whole space to the identity, and is countably additive in the strong operator topology on disjoint sets.</p>
<p class="entry-scope">Finite additivity alone is insufficient. The spectral theorem uses a normalized PVM to describe both eigenvalues and continuous spectrum. PhysProof has several PVM interfaces; their measurable-set and domain conventions must be preserved.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## mass gap {#mass-gap}

<p class="entry-definition">A mass gap is a positive separation between vacuum energy and the rest of the energy spectrum of a relativistic quantum theory. With vacuum energy zero, there is a Δ > 0 with no spectrum in the interval (0, Δ).</p>
<p class="entry-scope">The spectrum above the gap may be continuous; a smallest positive eigenvalue need not exist. Constructing a nontrivial four-dimensional Yang–Mills theory with such a gap remains an open project target.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code> · <a href="https://www.claymath.org/millennium/yang-mills-the-maths-gap/" target="_blank" rel="noopener">Clay problem statement</a></p>
<p class="entry-references"><a href="https://www.claymath.org/millennium/yang-mills-the-maths-gap/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and scope compared with the cited primary documentation; local path provides implementation context. No fresh independent kernel replay or experimental replication claimed.

## spectral gap {#spectral-gap}

<p class="entry-definition">A spectral gap is an interval missing from an operator’s spectrum, often the interval separating a ground-state energy from the remaining spectrum. For a graph, specify which Laplacian and which eigenvalue convention is used.</p>
<p class="entry-scope">For an undirected graph on at least two vertices, the second-smallest Laplacian eigenvalue λ₂ is zero when the graph is disconnected. Its first strictly positive eigenvalue is a different statistic in that case. Neither graph statistic proves a physical mass gap.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## OS reconstruction {#os-reconstruction}

<p class="entry-definition">Osterwalder–Schrader reconstruction obtains a relativistic quantum theory from Euclidean correlation functions satisfying the relevant Euclidean invariance, reflection positivity, symmetry, regularity and other required axioms.</p>
<p class="entry-scope">Reflection positivity alone is insufficient. The needed version and growth or clustering conditions must be stated; formal Wick rotation is not a substitute for the reconstruction theorem.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## CFC (continuous functional calculus) {#cfc}

<p class="entry-definition">For a self-adjoint bounded operator $T$ on a Hilbert space, CFC lets you define $f(T)$ for any continuous function $f : \sigma(T) \to \mathbb{C}$ by $f(T) = \int f(\lambda) \, dE(\lambda)$ — turning the spectrum into a substrate for real analysis. Mathlib has CFC; PhysProof extends it to <a href="#pvm">PVMs</a> for unbounded operators.</p>
<!--P:cfc--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" x1="16" x2="40" y1="26" y2="26"></line><line stroke="var(--fg-dim)" x1="16" x2="40" y1="40" y2="40"></line><line stroke="var(--fg-dim)" x1="16" x2="40" y1="54" y2="54"></line><circle cx="40" cy="26" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="40" cy="40" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="40" cy="54" fill="currentColor" r="2.6" stroke="none"></circle><path d="M44 40 q8 0 8 -8" stroke="var(--warn)" stroke-width="1.6"></path><path d="M48 31 L52 32 L53 28" stroke="var(--warn)" stroke-width="1.6"></path><circle cx="62" cy="22" fill="var(--ok)" r="2.6" stroke="none"></circle><circle cx="62" cy="40" fill="var(--ok)" r="2.6" stroke="none"></circle><circle cx="62" cy="58" fill="var(--ok)" r="2.6" stroke="none"></circle></svg></div><p class="plain-text">If you hand someone a list of musical notes and a recipe — say, double every pitch — they can apply the recipe note by note and hand back a transformed chord. The <strong>continuous functional calculus</strong> does this for an operator: its spectrum is its set of "notes" (eigenvalues), and any continuous function $f$ is a recipe you apply pitch-by-pitch to build a brand-new operator <code>f(T)</code>. So you can square an operator, exponentiate it, or take its square root, all by acting on the spectrum and reassembling — <code>f(T)</code> is just $f$ evaluated across the whole spectrum and stitched back together. It is the rigorous, infinite-dimensional generalization of "do it to each eigenvalue," valid even when there are uncountably many notes smeared into a continuum.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## CHSH inequality {#chsh}

<p class="entry-definition">CHSH is a four-correlation expression for two parties choosing two binary measurements each. Local hidden-variable models with independent settings obey |S|≤2; quantum theory permits up to 2√2.</p>
<p class="entry-scope">An experimental violation tests the joint locality and measurement-independence assumptions with its uncertainty and loophole analysis. It does not exclude nonlocal hidden-variable models.</p>

<p>Source: <code>PhysProof/Physics/Quantum/BellTheorem.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## number operator $N$ {#number-operator}

<p class="entry-definition">The operator $N$ whose eigenstates are the occupation-number states $|n\rangle$ with $N|n\rangle = n|n\rangle$ — it counts quanta. In PhysProof it is built as a genuinely <em>unbounded</em> <a href="#diagonal-operator">diagonal operator</a> on $\ell^2(\mathbb{N},\mathbb{C})$ with eigenvalue sequence $\lambda_n = n$. Its self-adjoint realization $N_{\max}$ has spectrum $\sigma(N_{\max}) = \{0,1,2,\dots\}$ with a <a href="#spectral-gap">spectral gap</a> of exactly $1$ above the ground (vacuum) state — the discrete, bounded-below structure of the quantum harmonic oscillator, derived rather than postulated in <code>DiagonalOperatorSpectrum.lean</code> (sorry-free; the spectrum is axiom-free, and the closure $N_{\max}$ has been self-adjoint without Nelson since session 808; the core's essential self-adjointness used the <a href="#nelson-analytic-vector">Nelson</a> axiom until session 918 and is pure kernel since). This is the recent (sessions 588–605) spectral-arc frontier and the bridge toward physical <a href="#fock-space">Fock space</a>.</p>
<!--P:number-operator--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.4" x1="18" x2="18" y1="66" y2="12"></line><line stroke="var(--heading)" x1="14" x2="40" y1="60" y2="60"></line><line stroke="currentColor" x1="14" x2="40" y1="48" y2="48"></line><line stroke="currentColor" x1="14" x2="40" y1="36" y2="36"></line><line stroke="currentColor" x1="14" x2="40" y1="24" y2="24"></line><circle cx="50" cy="48" fill="var(--ok)" r="2.6" stroke="none"></circle><circle cx="50" cy="36" fill="var(--ok)" r="2.6" stroke="none"></circle><circle cx="58" cy="36" fill="var(--ok)" r="2.6" stroke="none"></circle><circle cx="50" cy="24" fill="var(--ok)" r="2.6" stroke="none"></circle><circle cx="58" cy="24" fill="var(--ok)" r="2.6" stroke="none"></circle><circle cx="66" cy="24" fill="var(--ok)" r="2.6" stroke="none"></circle><path d="M52 60 L60 60" stroke="var(--warn)" stroke-dasharray="2 2" stroke-width="1.6"></path></svg></div><p class="plain-text">Think of a coin jar where the only thing the operator does is count the coins inside — drop in a state holding $n$ quanta and it simply reports $n$. That is the <strong>number operator</strong> $N$: its eigenstates are the occupation levels, and each returns its own count, so a state with $n$ quanta comes back labelled $n$. Because the jar can hold arbitrarily many coins, $N$ is the cleanest example of a genuinely <strong>unbounded</strong> operator, and its evenly-spaced rungs $0, 1, 2, \dots$ form the energy ladder of the quantum harmonic oscillator — with a gap of exactly one quantum above the empty vacuum. In PhysProof this ladder is <em>derived</em> on $\ell^2(\mathbb{N})$ rather than assumed, the spectrum proved axiom-free in <code>DiagonalOperatorSpectrum.lean</code>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## spectrum / point spectrum {#point-spectrum}

<p class="entry-definition">The point spectrum consists of eigenvalues: values λ for which (T−λ)v=0 has a nonzero solution. Continuous and residual spectrum describe other failures of invertibility.</p>
<p class="entry-scope">An eigenvalue need not be isolated from the rest of the spectrum. The special number-operator spectrum is discrete, but that example does not characterize every operator.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## essential self-adjointness {#essential-self-adjointness}

<p class="entry-definition">A densely defined symmetric operator is essentially self-adjoint if its closure is self-adjoint. Equivalently it has a unique self-adjoint extension.</p>
<p class="entry-scope">This licenses a unique self-adjoint realization and associated evolution. It does not imply any positive spectral or mass gap.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## creation & annihilation (ladder) operators {#ladder-operators}

<p class="entry-definition">Creation and annihilation operators add or remove occupation of a specified mode in Fock space. Bosonic versions obey canonical commutation relations on suitable domains; fermionic versions obey anticommutation relations.</p>
<p class="entry-scope">For a normalized single mode, a†a counts that mode’s occupation. The total number operator sums over modes; it is not generally one arbitrary mode’s a†a.</p>

<p>Source: <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Fock space {#fock-space}

<p class="entry-definition">The Hilbert space of quantum field theory, accommodating states with <em>any</em> number of particles: $\mathcal{F}_\pm(h) = \bigoplus_n h^{\otimes_\pm n}$, the direct sum of symmetric ($+$, bosons) or antisymmetric ($-$, fermions) tensor powers of a one-particle space $h$, starting from the one-dimensional vacuum sector. <a href="#ladder-operators">Creation and annihilation operators</a> move between sectors; the <a href="#number-operator">number operator</a> reads off the sector. PhysProof builds bosonic and fermionic Fock space as genuine Hilbert completions ($\ell^2$ over the $n$-particle spaces) in <code>Physics/QFT/FreeField/FockSpace.lean</code>.</p>
<!--P:fock-space--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="14" rx="1.5" stroke="var(--fg-dim)" width="44" x="18" y="56"></rect><rect height="14" rx="1.5" width="44" x="18" y="42"></rect><rect height="14" rx="1.5" width="44" x="18" y="28"></rect><rect height="14" rx="1.5" stroke="var(--fg-dim)" width="44" x="18" y="14"></rect><circle cx="30" cy="49" fill="currentColor" r="3" stroke="none"></circle><circle cx="30" cy="35" fill="currentColor" r="3" stroke="none"></circle><circle cx="42" cy="35" fill="currentColor" r="3" stroke="none"></circle><line stroke="var(--ok)" stroke-width="2.2" x1="40" x2="58" y1="63" y2="63"></line><path d="M52 20 L52 60" stroke="var(--accent2)" stroke-width="2.2"></path><path d="M48 24 L52 20 L56 24" stroke="var(--accent2)" stroke-width="2.2"></path></svg></div><p class="plain-text">Think of a parking garage where each floor holds cars for a fixed headcount: floor 0 is empty, floor 1 holds one-particle states, floor 2 holds two, and so on upward forever. <strong>Fock space</strong> stacks all these floors into one building, so a single quantum state can live across floors and describe zero, one, two, or any number of particles at once. The bottom floor is the lone <strong>vacuum</strong> sector, creation operators ride the elevator up, and the number operator just reads which floor you are on. Bosons share floors symmetrically while fermions stack antisymmetrically, which is why no two of them park in the same spot.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## 2D Yang-Mills exact solution {#yang-mills-2d}

<p class="entry-definition">Two-dimensional Yang–Mills admits exact heat-kernel descriptions, with representation weights determined by quadratic Casimirs, area and the chosen coupling normalization.</p>
<p class="entry-scope">PhysProof uses a specified SU(2) model as a construction benchmark. Numerical gap formulas depend on normalization and geometry; this model does not solve the four-dimensional Yang–Mills existence and mass-gap problem.</p>

<p>Source: <code>PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Jacobson's equation of state {#jacobson-equation-of-state}

<p class="entry-definition">Jacobson’s thermodynamic argument relates local horizon entropy, Unruh temperature and the Clausius relation to Einstein’s field equation, with the cosmological constant arising as an integration constant.</p>
<p class="entry-scope">The conclusion uses the horizon, equilibrium and conservation assumptions of the argument. The local formal model and its tensor algebra should not be described as deriving gravity from no physical premises.</p>

<p>Source: <code>PhysProof/Physics/Quantum/JacobsonDerivation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Berry-Keating / Riemann spectral bridge {#berry-keating}

<p class="entry-definition">Berry–Keating is a proposed spectral approach to the Riemann zeros, motivated by quantizing a classical xp Hamiltonian. A successful spectral identification must imply the full zero location on the critical line.</p>
<p class="entry-scope">Merely putting the already-real imaginary parts of zeros on a diagonal operator proves no Riemann hypothesis. PhysProof’s weak operator witness, conditional packaging and explicit Riemann-hypothesis assumption must be distinguished from the intended construction.</p>

<p>Source: <code>PhysProof/Targets/RiemannHypothesis.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Hawking area theorem {#hawking-area-theorem}

<p class="entry-definition">Hawking’s classical area theorem gives nondecreasing event-horizon area under its energy and global spacetime assumptions. It is distinct from semiclassical Hawking evaporation.</p>
<p class="entry-scope">The project’s inequality comparing squared GW150914 masses is a simplified nonspinning proxy. Kerr horizon area also depends on spin, so that arithmetic alone is not an observational test of the full area theorem.</p>

<p>Source: <code>PhysProof/Foundations/Holography/AreaTheorem.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Bekenstein-Hawking entropy ($S = A/4$) {#bekenstein-hawking-entropy}

<p class="entry-definition">The semiclassical black-hole entropy law is S=kB c³A/(4Gℏ), where A is horizon area. In units kB=c=G=ℏ=1 this is S=A/4.</p>
<p class="entry-scope">Entropy in bits is A/(4ℓP² ln 2), not one bit per four Planck areas. Classical area increase and the generalized second law with exterior entropy have different hypotheses; evaporation is not ruled out by this formula.</p>

<p>Source: <code>PhysProof/Targets/HolographicEntropy.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## quantum speed limit (Margolus-Levitin / Mandelstam-Tamm) {#quantum-speed-limit}

<p class="entry-definition">A quantum speed limit bounds how quickly a state can evolve. For pure-state orthogonalization under a time-independent Hamiltonian, Mandelstam–Tamm uses energy spread ΔE and Margolus–Levitin uses mean energy above the ground state.</p>
<p class="entry-scope">Where both apply, τ is at least the maximum of πℏ/(2ΔE) and πℏ/(2(E−E0)). This joint lower bound need not be attained by a given state.</p>

<p>Source: <code>PhysProof/Validation/QuantumSpeedLimitTest.lean</code></p>
<p class="entry-references"><a href="https://arxiv.org/abs/1705.08023" target="_blank" rel="noopener">Primary reference 1</a> · <a href="https://arxiv.org/abs/2301.10063" target="_blank" rel="noopener">Primary reference 2</a></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and scope compared with the cited primary documentation; local path provides implementation context. No fresh independent kernel replay or experimental replication claimed.

## ultimate laptop (Lloyd) {#ultimate-laptop}

<p class="entry-definition">Lloyd’s ultimate laptop estimates limiting computation for an idealized one-kilogram, one-liter system using quantum speed and thermodynamic information bounds.</p>
<p class="entry-scope">These are physical-model ceilings with an interpretation of distinguishable operations and accessible entropy, not achievable hardware specifications. Different geometry, temperature, error and communication constraints change the practical account.</p>

<p>Source: <code>PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Wick rotation {#wick-rotation}

<p class="entry-definition">Wick rotation analytically continues suitable time-dependent expressions between real time and imaginary time, conventionally t=−iτ. It often converts oscillatory factors into decaying Euclidean ones.</p>
<p class="entry-scope">Convergence and analytic continuation require hypotheses. Osterwalder–Schrader reconstruction needs its full axioms; formal replacement of time alone does not establish a rigorous quantum field theory.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Observable / self-adjoint operator / expectation value {#observable-selfadjoint}

<p class="entry-definition">A sharp quantum observable is represented by a self-adjoint operator and its spectral measure. For an appropriate normalized domain vector, its expectation is ⟨ψ,Aψ⟩.</p>
<p class="entry-scope">Outcomes may lie in continuous spectrum rather than be eigenvalues. General measurements use POVMs; unbounded expectation values require domain or integrability conditions.</p>

<p>Source: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Vacuum state {#vacuum-state}

<p class="entry-definition">A vacuum is a distinguished lowest-energy state in a specified quantum-field model, usually also invariant under the spacetime symmetries.</p>
<p class="entry-scope">Uniqueness is an extra condition in an axiom system, not automatic for every theory. A vacuum does not imply a positive gap, and the first nonzero spectral threshold need not be an isolated one-particle eigenstate.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Heisenberg uncertainty principle {#uncertainty-principle}

<p class="entry-definition">Robertson’s uncertainty relation is ΔAΔB≥½|⟨[A,B]⟩| for observables and states meeting its domain assumptions. It follows from the geometry of quantum states.</p>
<p class="entry-scope">The lower bound is state-dependent and can vanish even for noncommuting operators. It concerns intrinsic statistical spreads, not a universal formula for every instrument’s measurement error.</p>

<p>Source: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Schrodinger equation {#schrodinger-equation}

<p class="entry-definition">The time-dependent Schrödinger equation is iℏ∂tψ=Hψ. For a time-independent self-adjoint Hamiltonian, spectral calculus gives the unitary evolution e^(−itH/ℏ).</p>
<p class="entry-scope">Strong continuity holds on the Hilbert space; differentiability in the displayed equation requires the generator domain. A module’s conditional hydrogen or norm-preservation lemma must be read with its actual premises.</p>

<p>Source: <code>PhysProof/Physics/Quantum/SchrodingerEquation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Second quantization {#second-quantization}

<p class="entry-definition">Second quantization passes from one-particle data to a many-particle Fock-space description with symmetric or antisymmetric sectors and creation/annihilation operators.</p>
<p class="entry-scope">Ordinary first-quantized quantum mechanics can already describe a fixed number of many particles. Fock space accommodates variable particle number; interacting QFT need not have the same simple global Fock representation.</p>

<p>Source: <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Creation / annihilation operators (Fock space) {#creation-annihilation-operators}

<p class="entry-definition">Given a one-particle mode $f$, the creation operator $a^{\dagger}(f)$ maps the $n$-particle sector into the $(n{+}1)$-particle sector and $a(f)$ maps it down; their commutation/anticommutation relations are the CCR (bosons) and CAR (fermions). In PhysProof <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code> defines both operators sorry-free (using <code>Classical.dec</code> on $\ell^2$-membership for totality), and the fermionic CAR <code>car</code> is a genuine theorem on all of $\ell^2$; the bosonic CCR <code>ccr</code> is proved on the finite-particle domain (the unbounded $a^{\dagger}$ sends some $\ell^2$ states out of range, so the unrestricted identity is refutable). The file has no open sorrys and, since session 919, no axiom: its last five <code>private axiom</code>s (the Gram-permanent Laplace expansion and the fermion dual-map quartet) were proved that session, and in-file <code>assert_pure_kernel</code> guards pin <code>ccr</code>, <code>car</code>, <code>pauli_exclusion</code> and the bosonic <code>creation_adjoint</code> to the three kernel axioms (verified by grep). The earlier <em>false</em> session-239 <code>ccr_axiom</code> and <code>creation_adjoint_axiom</code> were corrected to domain-restricted theorems (sessions 650–653). See <a href="#ladder-operators">ladder operators</a>, <a href="#number-operator">number operator</a>, <a href="#symmetric-exterior-power">symmetric/exterior power</a>.</p>
<!--P:creation-annihilation-operators--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M30 64 h20 M30 50 h20 M30 36 h20 M30 22 h20" stroke="var(--rule)" stroke-width="1.4"></path><path d="M34 64 v-48 M46 64 v-48" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M58 50 L58 26" stroke="var(--ok)"></path><path d="M54 31 l4 -5 l4 5" stroke="var(--ok)"></path><path d="M22 36 L22 60" stroke="var(--bad)"></path><path d="M18 55 l4 5 l4 -5" stroke="var(--bad)"></path><circle cx="40" cy="43" fill="currentColor" r="2.6" stroke="none"></circle></svg></div><p class="plain-text">Picture an elevator in the many-particle building: the <strong>creation operator</strong> <code>a†</code> takes you up one floor by adding a particle, and the <strong>annihilation operator</strong> <code>a</code> takes you down by removing one. They are the grown-up version of the harmonic oscillator's ladder operators, except each rung is a whole particle rather than a unit of energy. The catch is that the bosonic up-elevator can ride forever, so $a^{\dagger}$ can push a state right out of the well-behaved range — which is why the clean bosonic commutation law (CCR) only holds on the finite-particle floors, while the fermionic version (CAR) stays tame everywhere.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Symmetric / exterior power (boson vs fermion statistics) {#symmetric-exterior-power}

<p class="entry-definition">Bosonic $n$-particle states live in the symmetric power $\mathfrak{h}^{\otimes_s n} = \mathrm{Sym}^n\mathfrak{h}$ (swap $= +$); fermionic states live in the exterior power $\bigwedge^n\mathfrak{h}$ (swap $= -$), so any repeated mode vanishes. In PhysProof <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code> builds the algebraic $\mathrm{Sym}^n$ and $\bigwedge^n$ definitions concretely, with per-sector inner products via the Gram <em>permanent</em> (bosons) and Gram <em>determinant</em> (fermions). The file has no open sorrys: the bosonic $n\ge 1$ positivity <code>bosonSym_re_inner_nonneg</code> is proved sorry-free (with an <code>assert_no_sorry</code> guard), and the fermionic <code>InnerProductSpace</code>/<code>NormedAddCommGroup</code> instances, closed until session 919 against the named <code>fermionDualMapExt</code> <code>private axiom</code>s (the project's Mathlib-debt idiom), now rest on a construction: session 919 made <code>fermionDualMapExt</code> a private def (through the conjugate module and the universal property of <code>exteriorPower</code>) and its three characterizing facts private theorems, with the same names and statements and pure-kernel closures (verified by grep). Related: <a href="#fock-space">Fock space</a>, <a href="#second-quantization">second quantization</a>, <a href="#creation-annihilation-operators">creation/annihilation operators</a>.</p>
<!--P:symmetric-exterior-power--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="24" fill="var(--ok)" r="7" stroke="none"></circle><circle cx="40" cy="24" fill="var(--ok)" r="7" stroke="none"></circle><path d="M28 38 a8 5 0 0 0 8 0" stroke="var(--ok)" stroke-width="1.6"></path><path d="M28 38 l-2 -3 M36 38 l2 -3" stroke="var(--ok)" stroke-width="1.6"></path><circle cx="24" cy="58" r="7" stroke="var(--accent2)"></circle><circle cx="42" cy="58" r="7" stroke="var(--bad)"></circle><path d="M22 55 l4 6 M26 55 l-4 6" stroke="var(--bad)" stroke-width="1.8"></path><path d="M52 52 h12 M58 52 v-1" stroke="var(--fg-dim)" stroke-width="1.6"></path></svg></div><p class="plain-text">Identical particles come in two social types, distinguished entirely by what happens when you swap two of them. <strong>Bosons</strong> are like interchangeable photocopies — swap two and the page reads exactly the same (a plus sign), and you can pile as many as you like in one slot. <strong>Fermions</strong> are like a signed contract where swapping the two signatories flips the document's sign (a minus); put two in the identical state and the plus and minus cancel to zero, which is precisely the Pauli exclusion principle. Mathematically the boson space is the symmetric power $\mathrm{Sym}^n$ and the fermion space is the exterior power $\bigwedge^n$, where any repeated mode vanishes.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Free field {#free-field}

<p class="entry-definition">A free quantum field has noninteracting dynamics. A free scalar construction uses a one-particle mass-shell space and a bosonic Fock space, with smeared field operators.</p>
<p class="entry-scope">The local implementation’s field normalization, domain, covariance, spectral and locality assumptions must all be checked. In particular a Fourier convention can insert 2π factors; neither the word free nor a header’s axiom count establishes the full Wightman construction.</p>

<p>Source: <code>PhysProof/Physics/QFT/FreeField/ScalarField.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Wightman functions (vacuum expectation values) {#wightman-functions}

<p class="entry-definition">The $n$-point Wightman function is the vacuum expectation value $W_n(x_1,\dots,x_n) = \langle \Omega,\, \phi(x_1)\cdots\phi(x_n)\,\Omega\rangle$, made rigorous by smearing the fields against Schwartz test functions $\phi(f)$. In PhysProof <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code> is sorry-free and declares no axioms (verified by grep): <code>smearedWightmanFunction_nil</code> and <code>applyFieldOps_nil</code>/<code>applyFieldOps_cons</code> are proved, locked in by four <code>assert_no_sorry</code> guards. (The pointwise distributional kernel <code>wightmanFunction</code> was a dead def-level sorry and was removed in session 194.) Related: <a href="#wightman">Wightman axioms</a>, <a href="#vacuum-state">vacuum state</a>, <a href="#schwinger-functions">Schwinger functions</a>, <a href="#os-reconstruction">OS reconstruction</a>.</p>
<!--P:wightman-functions--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" stroke-width="1.4" x1="8" x2="72" y1="58" y2="58"></line><ellipse cx="26" cy="40" rx="6" ry="3" stroke="var(--fg-dim)" stroke-width="1.3"></ellipse><ellipse cx="26" cy="40" rx="12" ry="6"></ellipse><ellipse cx="54" cy="40" rx="6" ry="3" stroke="var(--fg-dim)" stroke-width="1.3"></ellipse><ellipse cx="54" cy="40" rx="12" ry="6" stroke="var(--accent2)"></ellipse><path d="M30 36 Q40 28 50 36" stroke="var(--heading)" stroke-width="1.6"></path><circle cx="26" cy="40" fill="currentColor" r="2" stroke="none"></circle><circle cx="54" cy="40" fill="var(--accent2)" r="2" stroke="none"></circle></svg></div><p class="plain-text">Imagine dropping pebbles into a perfectly still pond (the vacuum) at several spots and recording exactly how the ripples at all those spots are correlated. The <strong>Wightman functions</strong> are those correlation records: $W_n$ measures how the quantum field jiggling at point $x_1$ relates to its jiggling at $x_2,\dots,x_n$, all averaged against the empty-vacuum state $\langle\Omega,\dots,\Omega\rangle$. Because a sharp point would give an infinite ripple, you never poke the field at a single spot — you smear it with a smooth test function, like pressing a soft fingertip instead of a needle. Knowing every $W_n$ is the same as knowing everything the theory can ever predict.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Schwinger functions {#schwinger-functions}

<p class="entry-definition">Schwinger functions are Euclidean correlation functions, related to real-time Wightman functions by analytic continuation when the required conditions hold.</p>
<p class="entry-scope">A Euclidean expression is not automatically convergent or reconstructible. The full Osterwalder–Schrader hypotheses, including more than reflection positivity, govern the return to relativistic quantum theory.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Projection-valued / scalar spectral measure {#projection-valued-measure-form}

<p class="entry-definition">A projection-valued measure $E$ assigns to each Borel set $S$ an orthogonal projection $E(S)$, $\sigma$-additively and multiplicatively. Pairing gives the scalar/complex measures $\mu_{x,y}(S) = \langle x, E(S)\,y\rangle$. In PhysProof <code>PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean</code> packages the off-diagonal $\mu_{x,y}$ as a literal <code>MeasureTheory.ComplexMeasure</code> on $\mathbb{R}$ (<code>offDiagComplexMeasure</code>): its three vector-measure obligations (empty set, non-measurable convention, countable additivity) are proved and guarded by <code>assert_no_sorry</code>, and the file is sorry-free (verified by grep). The remaining $L^2$-integration bottleneck for a general bounded $f$ (the <code>stepApprox_convergence</code> step) lives in the companion <code>PVMIntegration.lean</code> module, where it is carried as a private Mathlib-debt axiom rather than an open <code>sorry</code>. See <a href="#pvm">PVM</a>, <a href="#functional-calculus">functional calculus</a>, <a href="#spectral-gap">spectral gap</a>.</p>
<!--P:projection-valued-measure-form--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 60 L30 16 L46 60 Z" stroke="var(--heading)"></path><line stroke="var(--fg-dim)" stroke-width="1.6" x1="6" x2="22" y1="38" y2="38"></line><line stroke="var(--bad)" stroke-width="1.8" x1="40" x2="70" y1="30" y2="22"></line><line stroke="var(--warn)" stroke-width="1.8" x1="40" x2="70" y1="38" y2="38"></line><line stroke="var(--ok)" stroke-width="1.8" x1="40" x2="70" y1="46" y2="54"></line><rect fill="var(--warn)" height="9" opacity="0.55" stroke="none" width="9" x="52" y="34"></rect><rect height="9" stroke="var(--heading)" stroke-width="1.4" width="9" x="52" y="34"></rect></svg></div><p class="plain-text">Think of an operator as a prism and its spectrum as the rainbow of values it can take. A <strong>projection-valued measure</strong> is a set of colored filters: feed it any band of values $S$ and it hands back a projection <code>E(S)</code> that keeps only the part of a state lying in that band, the way a bandpass filter keeps only certain frequencies. Sandwiching a filter between two vectors, $\mu_{x,y}(S)=\langle x,E(S)\,y\rangle$, collapses the filter back into ordinary (complex) numbers you can add up and integrate. So the same gadget that slices a state by value also gives you the scalar measures you do calculus with.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Borel functional calculus (unbounded) {#functional-calculus}

<p class="entry-definition">Borel functional calculus defines f(T) for a self-adjoint T by integration against its spectral measure. Bounded Borel functions give bounded operators.</p>
<p class="entry-scope">For an unbounded f, the domain consists of vectors with finite integral of |f|² against their scalar spectral measure. The construction and its domain must be checked in the current source, not inferred from a historical axiom count.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Stone's theorem (one-parameter unitary group) {#one-parameter-unitary-group}

<p class="entry-definition">Stone’s theorem identifies strongly continuous one-parameter unitary groups U(t) with self-adjoint generators H, using a stated sign convention such as U(t)=e^(itH).</p>
<p class="entry-scope">Strong continuity is weaker than smoothness. The orbit is differentiable on the generator domain; the theorem alone does not imply a positive spectral gap.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Essential self-adjointness core {#essential-self-adjointness-core}

<p class="entry-definition">An operator $T$ defined on a dense domain is <em>essentially self-adjoint</em> when its closure $\overline{T}$ is self-adjoint; that closure is then its unique self-adjoint extension, and the original dense domain is a <em>core</em>. In PhysProof <code>IsEssSelfAdjoint</code> is defined in <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code> (sorry-free, no axioms), and the characterization <code>isEssSelfAdjoint_iff_closure_isSelfAdjoint</code> ($T$ ess. self-adjoint $\iff \overline{T}$ self-adjoint) is proved in <code>PhysProof/Analysis/UnboundedOperator/Closure.lean</code> — that file is sorry-free with no axioms and the result carries an <code>assert_no_sorry</code> guard (verified by grep). See <a href="#essential-self-adjointness">essential self-adjointness</a>, <a href="#operator-closure">operator closure</a>, <a href="#nelson-analytic-vector">Nelson analytic vector</a>.</p>
<!--P:essential-self-adjointness-core--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" r="30" stroke="var(--fg-dim)" stroke-dasharray="3 4" stroke-width="1.4"></circle><circle cx="40" cy="40" r="11" stroke="currentColor"></circle><circle cx="40" cy="40" fill="currentColor" r="2.6" stroke="none"></circle><path d="M48 32 L62 22" stroke="var(--accent2)" stroke-width="1.6"></path><path d="M51 40 L70 40" stroke="var(--accent2)" stroke-width="1.6"></path><path d="M48 48 L62 58" stroke="var(--accent2)" stroke-width="1.6"></path><circle cx="62" cy="22" fill="var(--ok)" r="2" stroke="none"></circle><circle cx="70" cy="40" fill="var(--ok)" r="2" stroke="none"></circle><circle cx="62" cy="58" fill="var(--ok)" r="2" stroke="none"></circle></svg></div><p class="plain-text">Imagine a sculptor who only carves the central spine of a statue and insists the rest is already determined. A <strong>core</strong> is that small, dense set of states on which you bother to define an operator like the Hamiltonian; "closing it up" means filling in all the limit-states the spine implies. The operator is <strong>essentially self-adjoint</strong> when this filling-in is forced to land on exactly one self-adjoint operator, with no ambiguity about how to extend it. So the modest domain you wrote down already pins the entire physics, including a unique, real-valued spectrum of measurable energies.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Quantum harmonic oscillator / Hermite functions {#harmonic-oscillator}

<p class="entry-definition">The quantum harmonic oscillator has Hamiltonian p²/(2m)+mω²x²/2 and energy eigenvalues ℏω(n+1/2). Its position-space eigenfunctions are Hermite functions.</p>
<p class="entry-scope">Creation and annihilation identities need their domains, and a formal implementation must establish integrability, orthonormality and completeness separately. Historical sorry counts are not a current verification receipt.</p>

<p>Source: <code>PhysProof/Physics/Quantum/HarmonicOscillator.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Density operator / partial trace {#density-operator}

<p class="entry-definition">A density operator is positive and trace class with trace one. Pure states correspond to rank-one orthogonal projectors; the partial trace describes the state of a subsystem.</p>
<p class="entry-scope">A pure state can still have uncertain measurement outcomes. Mixedness distinguishes a single state ray from a mixture or reduced entangled state; it is not simply uncertainty about every observable.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Strong subadditivity {#strong-subadditivity}

<p class="entry-definition">Strong subadditivity states $S(ABC) + S(B) \le S(AB) + S(BC)$, equivalently the conditional mutual information $I(A;C\mid B) \ge 0$. PhysProof anchors this in <code>PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean</code>. Honest status (grep-verified): the matrix-level result <code>strongSubadditivity_matrix</code> is a direct re-export of Lean-QuantumInfo's <code>qcmi_nonneg</code> (Timeroot's library, fully proved there — an <em>external</em> formalization, not built in-house here). The abstract PhysProof statement in <code>DensityOperator.lean</code> was carried from session 204 to session 918 by the named axiom <code>strongSubadditivity_axiom</code>, which kept the cross-library dependency explicit rather than hiding it in a sorry. Session 919 proved it under the same name and statement: the tripartite state is written as a matrix in a tensor-product orthonormal basis, Lean-QuantumInfo's <code>Sᵥₙ_strong_subadditivity</code> is applied, and the four entropies are read back through the partial-trace bridges, so its closure is now the three kernel axioms. See <a href="#vn-entropy">von Neumann entropy</a>, <a href="#density-operator">density operator</a>, <a href="#redundancy">redundancy</a>, <a href="#cptp-map">CPTP map</a>.</p>
<!--P:strong-subadditivity--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="30" cy="40" r="20" stroke="currentColor"></circle><circle cx="50" cy="40" r="20" stroke="var(--accent2)"></circle><path d="M40 23 A 20 20 0 0 1 40 57 A 20 20 0 0 1 40 23 Z" fill="var(--ok)" opacity="0.9" stroke="none"></path><path d="M40 23 A 20 20 0 0 1 40 57" fill="none" stroke="var(--heading)" stroke-width="1.6"></path><path d="M40 23 A 20 20 0 0 0 40 57" fill="none" stroke="var(--heading)" stroke-width="1.6"></path></svg></div><p class="plain-text">Think of three overlapping plots of land A, B, C, where B is the shared middle strip, and entropy measures how much you don't know about each region. <strong>Strong subadditivity</strong> says the uncertainty of the whole ABC plus that of the overlap B can never exceed the uncertainties of the two overlapping halves AB and BC: $S(ABC)+S(B)\le S(AB)+S(BC)$. Equivalently, learning about C while already knowing B can only ever reduce (never increase) your surprise about A, so the <strong>conditional mutual information</strong> $I(A;C\mid B)\ge 0$. This one Lieb-Ruskai inequality is the structural backbone beneath nearly every quantum-information bound.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## CPTP map (quantum channel) {#cptp-map}

<p class="entry-definition">A quantum channel is a completely positive trace-preserving linear map on the relevant operator space. Complete positivity requires positivity after adjoining any auxiliary system.</p>
<p class="entry-scope">This describes deterministic state transformations in the channel framework. A selected measurement outcome is represented by a trace-nonincreasing operation, with a separate probability; it need not itself be trace-preserving.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Envariance (environment-assisted invariance) {#envariance}

<p class="entry-definition">A state $|\Psi\rangle_{SE}$ is <em>envariant</em> under a system unitary $U_S$ if there exists an environment unitary $U_E$ with $(U_S\otimes U_E)|\Psi\rangle = |\Psi\rangle$. PhysProof anchors this in <code>PhysProof/Foundations/QuantumDarwinism/Envariance.lean</code>. Honest status (grep-verified): the proof bodies are sorry-free — <code>IsEnvariant</code> is a def, and the derivation chain (equal coefficients $\Rightarrow$ equiprobable by permutation symmetry; rational then real coefficients by fine-graining and continuity) lands the Born rule, but it consumes <code>EnvarianceAxiom</code> and a fine-graining property as <em>stated premises</em> (Prop-valued hypotheses, not Lean <code>axiom</code> declarations) that encode Zurek's argument. The argument is premise-supported, not derived from nothing; do not read it as a from-scratch proof. See <a href="#born-rule">Born rule</a>, <a href="#schmidt-decomposition">Schmidt decomposition</a>, <a href="#quantum-darwinism">quantum Darwinism</a>, <a href="#born-rule-from-bits">Born rule from bits</a>.</p>
<!--P:envariance--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" stroke-width="1.4" x1="40" x2="40" y1="14" y2="66"></line><line stroke="var(--fg-dim)" x1="14" x2="66" y1="40" y2="40"></line><polygon fill="var(--fg-dim)" points="40,46 36,54 44,54" stroke="none"></polygon><path d="M14 40 a4 4 0 0 1 8 0" stroke="currentColor"></path><circle cx="18" cy="34" fill="currentColor" r="3.5" stroke="none"></circle><path d="M66 40 a4 4 0 0 0 -8 0" stroke="var(--accent2)"></path><circle cx="62" cy="34" fill="var(--accent2)" r="3.5" stroke="none"></circle><path d="M26 22 a6 6 0 0 1 11 4" stroke="currentColor" stroke-width="1.6"></path><path d="M37 26 l 0 -4 m 0 4 l 4 0" stroke="currentColor" stroke-width="1.6"></path></svg></div><p class="plain-text">Imagine a perfectly balanced seesaw shared between you and a friend across a wall: you nudge your end, and your friend, who can only touch <em>their</em> side, makes one matching nudge that restores the exact original balance. Because your nudge was completely undoable by an action on the other side, it could never have changed anything you'd measure on your end. This is <strong>envariance</strong>: a system change $U_S$ that some environment change $U_E$ perfectly cancels, leaving the joint entangled state $|\Psi\rangle$ untouched. Zurek's striking claim is that this cancellation symmetry alone, applied to equal-coefficient states, forces measurement probabilities to be the <strong>Born rule</strong> $p=|\alpha|^2$ — though in PhysProof the derivation rests on stated premises encoding that argument, not a from-nothing proof.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Schmidt decomposition {#schmidt-decomposition}

<p class="entry-definition">It is the quantum analogue of the singular value decomposition: $|\Psi\rangle = \sum_i \alpha_i\,|s_i\rangle\otimes|e_i\rangle$ with $\{|s_i\rangle\}$, $\{|e_i\rangle\}$ orthonormal and $\alpha_i \ge 0$; the number of nonzero $\alpha_i$ is the Schmidt rank. PhysProof anchors this in <code>PhysProof/Foundations/QuantumDarwinism/Envariance.lean</code> as the structure <code>SchmidtDecomposition</code>. Honest status (grep-verified): the file's proof bodies are sorry-free, and <code>schmidt_decomposition_exists</code> is established (<code>assert_no_sorry</code>-guarded) via the reduced-density-operator / spectral-theorem route documented in the module (the eigenbasis of $\rho_E$ supplies the orthonormal environment basis). See <a href="#envariance">envariance</a>, <a href="#density-operator">density operator</a>, <a href="#vn-entropy">von Neumann entropy</a>.</p>
<!--P:schmidt-decomposition--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="20" cy="20" fill="none" r="5" stroke="currentColor"></circle><circle cx="20" cy="40" fill="none" r="5" stroke="currentColor"></circle><circle cx="20" cy="60" fill="none" r="5" stroke="currentColor"></circle><circle cx="60" cy="20" fill="none" r="5" stroke="var(--accent2)"></circle><circle cx="60" cy="40" fill="none" r="5" stroke="var(--accent2)"></circle><circle cx="60" cy="60" fill="none" r="5" stroke="var(--accent2)"></circle><line stroke="var(--ok)" stroke-width="2.2" x1="25" x2="55" y1="20" y2="20"></line><line stroke="var(--ok)" stroke-width="2.2" x1="25" x2="55" y1="40" y2="40"></line><line stroke="var(--ok)" stroke-width="2.2" x1="25" x2="55" y1="60" y2="60"></line></svg></div><p class="plain-text">Think of two dancers, one on each side of a stage, who turn out to move in perfectly matched pairs: whenever dancer A strikes pose 1, dancer B is always in pose 1, and never mixes with B's other poses. The <strong>Schmidt decomposition</strong> is choosing exactly those aligned wardrobes so the entangled state collapses to a single tidy sum $\sum_i \alpha_i |s_i\rangle\otimes|e_i\rangle$ — each system basis vector paired with one and only one environment partner. It is the quantum twin of the <strong>singular value decomposition</strong>, and the coefficients $\alpha_i$ are the entanglement fingerprint: how many are nonzero (the Schmidt rank) tells you how tangled the pair is, and a lone nonzero one means they're not entangled at all.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Einselection (pointer states) {#einselection-pointer-states}

<p class="entry-definition">Einselection studies which system states or observables remain robust under an environment interaction. In pure-decoherence models, commuting pointer observables retain their values while coherences can decay.</p>
<p class="entry-scope">Decoherence suppresses interference in a reduced description. It does not by itself select a unique outcome or solve the measurement problem, and exact robustness depends on the model.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/Einselection.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Spectrum broadcast structure (SBS) {#spectrum-broadcast-structure}

<p class="entry-definition">A spectrum broadcast structure is a state of the form ∑ᵢpᵢ|i⟩⟨i|⊗ρᵢ¹⊗…⊗ρᵢᴺ with mutually orthogonal conditional supports within each environment fragment.</p>
<p class="entry-scope">It models locally distinguishable redundant classical records under its factorization conditions. Claims relating approximate SBS and quantum Darwinism need their own hypotheses; no universal ranking of all objectivity formalisms is asserted.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Quantum discord {#quantum-discord}

<p class="entry-definition">Quantum discord compares total mutual information with the classical correlation recoverable by a chosen class of optimized local measurements. It is generally asymmetric in the measured subsystem.</p>
<p class="entry-scope">Zero discord on one side means a classical–quantum form relative to that side under the usual finite-dimensional definition. It does not by itself imply a two-sided classical record or spectrum broadcast structure.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Nonlocal realism / scope of Bell’s theorem {#nonlocal-realism}

<p class="entry-definition">A nonlocal hidden-variable theory permits dependencies excluded by a Bell-local model. Bell violations rule out the local model under its assumptions; they do not rule out all realism or all hidden variables.</p>
<p class="entry-scope">The local PhysProof result concerns inability of a local hidden-variable account to reproduce specified singlet correlations. An interpretation of quantum mechanics is not selected by that theorem.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Born rule from algorithmic probability {#born-rule-from-bits}

<p class="entry-definition">The Born-rule-from-bits result is an algorithmic dominance comparison: under its computability and prior assumptions, Born probabilities are bounded by C times an algorithmic prior for a suitable positive constant C.</p>
<p class="entry-scope">The factor C and the hypotheses are essential. This is not a derivation of Born probabilities from bare program length, and it does not say each probability is less than the unscaled prior.</p>

<p>Source: <code>PhysProof/Foundations/Probability/BornRuleFromBits.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## No-cloning theorem (constructor form) {#no-cloning}

<p class="entry-definition">The no-cloning theorem excludes a single physical quantum operation that makes perfect copies of every unknown state. Orthogonal or otherwise suitably restricted state sets can be copied.</p>
<p class="entry-scope">No-broadcasting is a related but distinct statement about preserving marginal states; commuting families can be broadcast. Constructor restatements must retain the relevant task and physical-realizability premises.</p>

<p>Source: <code>PhysProof/Foundations/ConstructorTheory/InformationMedium.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Task / possible vs impossible (constructor theory) {#constructor-task}

<p class="entry-definition">A <em>task</em> is a set of input→output pairs; it is <em>possible</em> if a constructor can perform it to arbitrary accuracy while retaining the ability to do it again, and <em>impossible</em> otherwise. PhysProof anchors this in <code>PhysProof/Foundations/ConstructorTheory/Task.lean</code>. Honest status (grep-verified): the proof bodies are sorry-free — <code>Task</code>, <code>IsPossible</code>, <code>IsImpossible</code> and the composition associativity/identity laws are genuinely proved. The “retains ability” clause is carried by an opaque Prop <code>ConstructorRetainsAbility</code> with a named axiom <code>ConstructorRetainsAbility.placeholder</code> (both visible in <code>#print axioms</code>), an honest stand-in rather than a hidden sorry. See <a href="#constructor-theory">constructor theory</a>, <a href="#mass-gap-impossibility">mass gap as impossibility</a>, <a href="#no-cloning">no-cloning</a>.</p>
<!--P:constructor-task--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 14 L34 40 L14 66" stroke="var(--fg-dim)"></path><path d="M34 40 H44" stroke="currentColor"></path><path d="M44 40 L60 26" stroke="var(--ok)" stroke-width="2.4"></path><circle cx="64" cy="23" fill="var(--ok)" r="5" stroke="none"></circle><path d="M44 40 L60 54" stroke="var(--bad)" stroke-dasharray="2 3"></path><path d="M60 49 L68 59" stroke="var(--bad)" stroke-width="2.2"></path><path d="M68 49 L60 59" stroke="var(--bad)" stroke-width="2.2"></path></svg></div><p class="plain-text">Instead of asking "what happens next?", constructor theory hands you a giant sorting gate and asks of every transformation: <strong>can a machine do this, or not?</strong> A task is just a set of input-to-output pairs, and it counts as <strong>possible</strong> only if some constructor can carry it out to any accuracy you like <em>and</em> remain ready to do it again — otherwise it falls in the impossible bin. Physics becomes a catalogue of allowed-versus-forbidden transformations rather than a movie of states. The "stays ready to repeat" clause is honestly flagged as a named placeholder axiom, <code>ConstructorRetainsAbility</code>, rather than hidden away.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Mass gap as impossibility {#mass-gap-impossibility}

<p class="entry-definition">A mass-gap-as-impossibility formulation describes a task seeking a nonvacuum excitation inside an excluded energy interval. It translates a specified spectral premise into the project’s task language.</p>
<p class="entry-scope">The premise must already establish the gap and the link between tasks and accessible states. Packaging that implication does not construct the four-dimensional Yang–Mills gap itself.</p>

<p>Source: <code>PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Constructor impossibility triangle {#impossibility-triangle}

<p class="entry-definition">The impossibility triangle groups no-cloning, no-signaling and a mass-gap task statement as three members of a project-defined type.</p>
<p class="entry-scope">A theorem enumerating these cases establishes the grouping. It does not independently prove all three physical laws, and the four-dimensional Yang–Mills mass gap remains a separate construction problem.</p>

<p>Source: <code>PhysProof/Foundations/ConstructorTheory/ImpossibilityTriangle.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## The Aware Sun (capacity vs organization) {#aware-sun}

<p class="entry-definition">The Aware Sun study applies AWARENESS to an explicit model associated with the Sun. The modeled positive temperature satisfies Core A2, while its stipulated classifier fails A3.</p>
<p class="entry-scope">The negative theorem is about that chosen model. It does not prove that the physical Sun has no possible intrinsic encoding or classifier, and it takes no position that the Sun is conscious.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Sun.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Margolus-Levitin / Lloyd bound {#margolus-levitin}

<p class="entry-definition">The Margolus–Levitin bound gives τ≥πℏ/(2(E−E0)) for orthogonalization under a time-independent Hamiltonian bounded below, with E the initial mean energy.</p>
<p class="entry-scope">The energy is measured above the ground state. Translating orthogonalizations into useful computer operations adds modeling assumptions; the bound alone is not an implementation-independent throughput measurement.</p>

<p>Source: <code>PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean</code></p>
<p class="entry-references"><a href="https://arxiv.org/abs/2301.10063" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and scope compared with the cited primary documentation; local path provides implementation context. No fresh independent kernel replay or experimental replication claimed.

## Gaussian measure / generating functional {#gaussian-measure}

<p class="entry-definition">A Gaussian measure has Gaussian distributions under continuous linear observations. In finite dimensions it is characterized by a mean and positive-semidefinite covariance.</p>
<p class="entry-scope">For a Gaussian probability measure on an infinite-dimensional separable Hilbert space, covariance must satisfy appropriate trace-class conditions. Formal field covariances can instead require a distribution-space realization; an arbitrary positive operator is not enough.</p>

<p>Source: <code>PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Bravais / reciprocal lattice / Brillouin zone {#bravais-lattice}

<p class="entry-definition">For lattice vectors $\mathbf{a}_i$, the reciprocal basis $\mathbf{b}_i$ is defined by the duality $\langle \mathbf{b}_i, \mathbf{a}_j\rangle = 2\pi\,\delta_{ij}$. The module <code>PhysProof/Physics/CondensedMatter/CrystalLattice.lean</code> defines the lattice, reciprocal basis, and Brillouin zone. Verified status: the file is <strong>sorry-free</strong> — the duality spec <code>BravaisLattice.reciprocalBasis_dual</code> was proved in session 649 (via a linear-independence-to-matrix-invertibility bridge and a PiLp inner-product expansion) and all four declarations carry <code>assert_no_sorry</code> guards. Underpins <a href="#bloch-theorem">Bloch's theorem</a>, <a href="#tight-binding">tight-binding models</a>, the <a href="#band-gap">band gap</a>, and the <a href="#laplacian">Laplacian</a>.</p>
<!--P:bravais-lattice--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><g fill="currentColor" stroke="none"><circle cx="16" cy="18" r="2.6"></circle><circle cx="32" cy="18" r="2.6"></circle><circle cx="16" cy="34" r="2.6"></circle><circle cx="32" cy="34" r="2.6"></circle></g><path d="M16 18 L32 18 L32 34 L16 34 Z" fill="none" stroke="var(--fg-dim)" stroke-width="1.4"></path><g stroke="var(--accent2)" stroke-width="1.6"><line x1="44" x2="60" y1="40" y2="40"></line><line x1="52" x2="52" y1="32" y2="48"></line></g><polygon fill="var(--accent2)" fill-opacity="0.2" points="52,46 60,52 57,62 47,62 44,52" stroke="var(--accent2)" stroke-width="2"></polygon><g fill="var(--accent2)" stroke="none"><circle cx="52" cy="52" r="2.2"></circle></g></svg></div><p class="plain-text">A crystal is wallpaper in three dimensions: one motif stamped over and over on a perfectly regular grid, and that grid of stamp-points is the <strong>Bravais lattice</strong>. When you switch from positions to momenta (Fourier transform), a second, dual grid appears — the <strong>reciprocal lattice</strong> — locked to the first by $\langle\mathbf{b}_i,\mathbf{a}_j\rangle=2\pi\,\delta_{ij}$, so a wide crystal spacing becomes a tight momentum spacing. The smallest repeating tile of that momentum grid is the <strong>Brillouin zone</strong>, the natural playground for an electron's wavevector $k$. Real-space grid and momentum-space grid are two views of the same repeating pattern.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Bloch's theorem / band structure {#bloch-theorem}

<p class="entry-definition">Bloch’s theorem decomposes suitable periodic Hamiltonians into quasimomentum sectors. Bloch waves have a plane-wave factor times a lattice-periodic factor, and sector energies form bands.</p>
<p class="entry-scope">Ordering the band eigenvalues at each momentum does not rule out degeneracies or band crossings. Direct and indirect gaps are different conditions on those bands.</p>

<p>Source: <code>PhysProof/Physics/CondensedMatter/BlochTheory.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Band gap {#band-gap}

<p class="entry-definition">A band gap is an energy interval absent from a crystal’s electronic band spectrum. Its location relative to occupied states matters for transport and insulating behavior.</p>
<p class="entry-scope">PhysProof’s finite-spectrum model shares a predicate with its mass-gap interface. A definitional identification in that model does not equate semiconductor band physics with a relativistic vacuum mass gap.</p>

<p>Source: <code>PhysProof/Physics/CondensedMatter/BandGap.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Tight-binding / SSH model {#tight-binding}

<p class="entry-definition">The module <code>PhysProof/Physics/CondensedMatter/TightBinding.lean</code> builds the SSH Hamiltonian as a finite Hermitian matrix and lifts it to a self-adjoint operator. Verified status: the file is <strong>sorry-free</strong> — all of <code>sshModel</code>, <code>matrix_isHermitian</code>, <code>toCLM</code>, <code>toUnboundedOperator</code>, <code>isSelfAdjoint</code>, and <code>spectrum_eq_eigenvalues</code> (plus two session-582 Stone-instance capstone theorems) carry <code>assert_no_sorry</code> guards, and the file declares no axioms. It is the concrete bounded self-adjoint operator feeding the <a href="#band-gap">band gap</a> on the <a href="#bravais-lattice">Bravais lattice</a>, with energies given by <a href="#bloch-theorem">Bloch</a> dispersion.</p>
<!--P:tight-binding--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="12" cy="40" fill="currentColor" r="4"></circle><circle cx="30" cy="40" fill="currentColor" r="4"></circle><circle cx="50" cy="40" fill="currentColor" r="4"></circle><circle cx="68" cy="40" fill="currentColor" r="4"></circle><path d="M16 40 L26 40" stroke="var(--accent2)" stroke-width="2.6"></path><path d="M34 36 Q40 24 46 36" fill="none" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M54 40 L64 40" stroke="var(--accent2)" stroke-width="2.6"></path><path d="M16 44 Q23 56 26 44" fill="none" stroke="var(--fg-dim)" stroke-width="1.4"></path></svg></div><p class="plain-text">Instead of solving the full bumpy crystal potential, imagine the atoms as stepping stones and let the electron <strong>hop</strong> from one stone to its neighbor. The Su-Schrieffer-Heeger chain is the tidiest version: a row of stones where the gaps alternate <strong>short, long, short, long</strong>, so two hop strengths take turns. That simple alternation is exactly what cracks open a gap in the spectrum — and the whole hopping picture collapses into one small <strong>Hermitian matrix</strong> you can hand to a self-adjoint operator and read its energies off directly.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Georgi-Glashow SU(5) model {#georgi-glashow-su5}

<p class="entry-definition">The Georgi–Glashow model embeds the appropriate Standard Model gauge-group quotient into SU(5), organizing a generation into 5̄⊕10 and introducing additional heavy gauge bosons.</p>
<p class="entry-scope">The map from the unquotiented SU(3)×SU(2)×U(1) product has a discrete kernel in the stated convention; only its induced quotient map is injective. Proton-decay predictions depend on the model and scales.</p>

<p>Source: <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Spin(10) GUT / Baez-Huerta diagram {#spin10-gut}

<p class="entry-definition">The $16$ branches as $10 + \bar 5 + 1$ under $SU(5)$ and as $(4,2,1)+(\bar 4,1,2)$ under Pati-Salam (both summing to 16); the adjoint is $45$-dimensional ($\binom{10}{2}$). The module <code>PhysProof/Physics/GUT/Spin10Model.lean</code> proves these dimension/branching arithmetic facts and a commutative-diagram theorem (<code>baez_huerta_commutative</code>, guarded by <code>assert_no_sorry</code>; its body is the private axiom named below). Verified status: the file has <strong>no <code>sorry</code> token in code</strong>, but the group $Spin(10)$ itself is <strong>axiomatized</strong> — it carries several named axioms (the type, its group/topology/compact-simple-Lie instances, the two GUT inclusions, and a private <code>baez_huerta_commutative_axiom</code>) because the in-house Clifford-algebra construction is a build-queue item. The commutative diagram therefore rests on axiomatized $Spin(10)$, not a from-scratch proof. Since session 919 both inclusions are registered <em>degenerate statements</em>: each is typed as a bare homomorphism that the trivial homomorphism inhabits, so no embedding is yet asserted, and the commuting square holds for the trivial pair too, so as stated <code>baez_huerta_commutative</code> carries no embedding content. Both are kept as axioms pending a restatement that adds injectivity for $SU(5)$ and a $\mathbb{Z}_2$ kernel condition for Pati-Salam (see <a href="#spin-group-spinor">Spin(n)</a>). See <a href="#gut">grand unification</a>, <a href="#fermion-generation">fermion generation</a>, and coupling unification.</p>
<!--P:spin10-gut--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="16" rx="2" stroke="var(--heading)" width="16" x="18" y="18"></rect><rect height="16" rx="2" stroke="currentColor" width="16" x="46" y="18"></rect><rect height="16" rx="2" stroke="var(--accent2)" width="16" x="18" y="46"></rect><rect height="16" rx="2" stroke="var(--ok)" width="16" x="46" y="46"></rect><line stroke="var(--fg-dim)" stroke-width="1.4" x1="34" x2="46" y1="26" y2="26"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="26" x2="26" y1="34" y2="46"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="54" x2="54" y1="34" y2="46"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="34" x2="46" y1="54" y2="54"></line><circle cx="40" cy="40" fill="var(--warn)" r="3"></circle></svg></div><p class="plain-text">If $SU(5)$ packs the forces into one box, $Spin(10)$ goes further and slips an entire generation of matter into a <strong>single 16-slot spinor</strong> — every quark and lepton, plus the right-handed neutrino, in one irreducible package. The elegance is that two different unification routes, the $SU(5)$ road and the Pati-Salam road, both live inside $Spin(10)$ and <strong>meet in one commuting square</strong> rather than contradicting each other. Honesty note: in this library $Spin(10)$ itself is still <strong>axiomatized</strong> — the from-scratch Clifford-algebra construction is a build-queue item — so the commuting diagram rests on those stated axioms, not a ground-up proof. Since session 919 the two maps into $Spin(10)$ are also flagged as too weak: as typed, a map that sends everything to the identity satisfies both, so the library's square does not yet say that either road is a genuine embedding.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Pati-Salam model {#pati-salam}

<p class="entry-definition">The Pati–Salam model uses SU(4)c×SU(2)L×SU(2)R, with a specified quotient where appropriate, organizing leptons with quark color and treating left and right weak sectors separately.</p>
<p class="entry-scope">Its Lie algebra has dimension 21, compared with SU(5)’s 24. These are different subgroup routes into Spin(10), not a simple sequence in which Pati–Salam is larger than SU(5).</p>

<p>Source: <code>PhysProof/Physics/GUT/PatiSalam.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Fermion generation {#fermion-generation}

<p class="entry-definition">In <a href="#spin10-gut">$Spin(10)$</a> grand unification, one generation fits exactly into a single 16-dimensional spinor representation — including a right-handed neutrino $\nu_R$ as the extra slot, which makes neutrino masses natural. The module <code>PhysProof/Physics/GUT/Spin10Model.lean</code> anchors this: it proves the branching arithmetic ($16 = 10 + \bar 5 + 1$ under $SU(5)$) and the three-generation count $3\times 16 = 48$. Honest scope: "$Spin(10)$ predicts $\nu_R$" is a <em>model statement</em> read off the representation theory, not a free-standing Lean theorem — and as noted under <a href="#spin10-gut">Spin(10)</a>, the group itself is axiomatized in this file pending the in-house Clifford construction. Related: <a href="#gut">grand unification</a>, coupling unification.</p>
<!--P:fermion-generation--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="34" rx="3" stroke="var(--fg-dim)" width="34" x="10" y="10"></rect><rect height="36" rx="3" stroke="var(--accent2)" width="36" x="18" y="18"></rect><rect height="38" rx="3" stroke="currentColor" width="38" x="26" y="26"></rect><circle cx="36" cy="36" fill="currentColor" r="3" stroke="none"></circle><circle cx="48" cy="36" fill="currentColor" r="3" stroke="none"></circle><circle cx="36" cy="48" fill="currentColor" r="3" stroke="none"></circle><circle cx="48" cy="48" fill="var(--ok)" r="3" stroke="none"></circle><path d="M57 59 L63 59 M60 56 L60 62" stroke="var(--ok)"></path></svg></div><p class="plain-text">Think of a starter kit that comes with exactly one of each tool — and then the store inexplicably sells you three identical kits, differing only in how heavy the tools are. Each kit is a <strong>fermion generation</strong>: one full set of matter particles (up and down quarks, the electron, its neutrino). The striking bonus is that in $Spin(10)$ unification a whole generation snaps perfectly into a single 16-slot tray, with the 16th slot naturally holding a right-handed neutrino $\nu_R$ that makes neutrino mass plausible. Why nature ships <strong>three</strong> nearly identical trays — and no more — remains an unsolved puzzle.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Anomaly coefficient / Dynkin index {#anomaly-coefficient}

<p class="entry-definition">A gauge-anomaly coefficient measures a representation’s contribution to a specified quantum anomaly. For a chiral gauge theory the relevant gauge anomalies must cancel for consistency.</p>
<p class="entry-scope">The quadratic Dynkin index and cubic anomaly coefficient are different invariants. The kind of anomaly and normalization must be specified; anomaly cancellation alone is not sufficient to prove the entire model consistent.</p>

<p>Source: <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Higgs mechanism / symmetry breaking / VEV {#higgs-symmetry-breaking}

<p class="entry-definition">In the Higgs mechanism, a scalar vacuum configuration changes the organization of excitations and can give masses to gauge bosons associated with broken directions.</p>
<p class="entry-scope">Unbroken generators remain in the stabilizer, while the broken directions acquire the corresponding masses in the model. Gauge fixing, Elitzur’s theorem and gauge-invariant descriptions require care; a classical VEV picture is not the whole quantum argument.</p>

<p>Source: <code>PhysProof/Physics/GUT/SymmetryBreaking.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Coupling running / gauge coupling unification {#coupling-unification}

<p class="entry-definition">Coupling unification asks whether appropriately normalized gauge couplings meet at a common high-energy scale after running under a specified particle content and renormalization scheme.</p>
<p class="entry-scope">A model’s unification condition is not evidence that nature satisfies it. Threshold corrections, extra matter and loop order affect the extrapolation; no universal meeting scale follows from the definition.</p>

<p>Source: <code>PhysProof/Physics/GUT/CouplingUnification.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Weinberg (weak mixing) angle {#weinberg-angle}

<p class="entry-definition">Defined via $\sin^2\theta_W = 3\alpha_2^{-1} / (5\alpha_1^{-1} + 3\alpha_2^{-1})$ from the running couplings. At the GUT scale (equal couplings) this collapses to the canonical $\sin^2\theta_W = 3/8$, running down to $\approx 0.231$ at $M_Z$. In <code>PhysProof/Physics/GUT/CouplingUnification.lean</code> (grep-verified: zero in-body <code>sorry</code>, zero in-file <code>axiom</code>) this is the definition <code>weinbergAngle_running</code>; the theorem <code>weinbergAngle_at_GUT</code> genuinely proves the $3/8$ value at equal couplings, and an inline <code>example</code> proves the $M_Z$ value lies in $(0.231, 0.232)$. See <a href="#coupling-unification">coupling unification</a>, <a href="#gut">GUT</a>, and <a href="#pdg">PDG</a>.</p>
<!--P:weinberg-angle--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" r="30" stroke="var(--rule)" stroke-width="1.2"></circle><line stroke="var(--fg-dim)" stroke-width="1.2" x1="10" x2="70" y1="40" y2="40"></line><line stroke="var(--accent2)" x1="40" x2="63" y1="40" y2="21"></line><line stroke="currentColor" x1="40" x2="21" y1="40" y2="63"></line><path d="M58 40 A18 18 0 0 0 53 28" stroke="var(--heading)" stroke-width="1.6"></path><circle cx="63" cy="21" fill="var(--accent2)" r="3" stroke="none"></circle><circle cx="21" cy="63" fill="currentColor" r="3" stroke="none"></circle></svg></div><p class="plain-text">Imagine two stage lights, one warm and one cool, aimed at the same spot. Turn a single dial and you crossfade between them to make any in-between tint. The <strong>Weinberg angle</strong> $\theta_W$ is exactly that crossfade dial for two underlying neutral fields: one blend comes out as the massless <strong>photon</strong>, the perpendicular blend as the heavy <strong>$Z$ boson</strong>. A grand-unified theory predicts the dial sits at $\sin^2\theta_W = 3/8$ when all forces merge, which then slides down to $\approx 0.231$ at everyday $Z$-boson energies.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Proton decay {#proton-decay}

<p class="entry-definition">In Georgi–Glashow $SU(5)$, the 24 gauge bosons split into the 12 SM bosons plus 12 superheavy $X,Y$ bosons ($M_X \sim M_{\rm GUT} \sim 10^{16}$ GeV) that carry both baryon and lepton number; integrating them out leaves a dimension-6 operator driving $p \to e^+ + \pi^0$ with lifetime $\propto M_X^4$. This sits mostly at the docstring / prediction level in <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code> (grep-verified: zero in-body <code>sorry</code>): the theorem <code>proton_decay_dimension6_operator</code> encodes only the structural fact that the operator dimension is $6 &gt; 4$ (hence $M_X^2$-suppressed) — the physics lives in the surrounding documentation, not in a deep proof. Present this as a physics prediction. See <a href="#gut">GUT</a> and <a href="#coupling-unification">coupling unification</a>.</p>
<!--P:proton-decay--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="40" r="15" stroke="currentColor"></circle><circle cx="19" cy="36" fill="currentColor" r="2.4" stroke="none"></circle><circle cx="29" cy="36" fill="currentColor" r="2.4" stroke="none"></circle><circle cx="24" cy="45" fill="currentColor" r="2.4" stroke="none"></circle><path d="M41 40 L57 40" stroke="var(--bad)" stroke-dasharray="3 3" stroke-width="1.6"></path><path d="M53 35 L59 40 L53 45" stroke="var(--bad)" stroke-width="1.6"></path><circle cx="66" cy="28" fill="var(--warn)" r="3" stroke="none"></circle><path d="M61 56 L71 56 M66 51 L66 61" stroke="var(--accent2)" stroke-width="1.6"></path></svg></div><p class="plain-text">Think of a quark and a lepton as two siblings wearing the same family uniform; if grand unification is right, there must exist a heavy courier (the $X,Y$ bosons) able to swap one sibling's badge for the other's. That courier is so massive — near $10^{16}$ GeV — that the swap is fantastically rare, but it means a <strong>proton</strong> is not truly forever: once in an unimaginable age it can crumble into a positron and a pion. Because the process runs through such a heavy intermediary, the operator driving it is <strong>dimension-6</strong> and the lifetime scales like $M_X^4$. Watching giant tanks of water for a single flash turns this into a testable cosmic-scale clock.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Asymptotic freedom {#asymptotic-freedom}

<p class="entry-definition">Asymptotic freedom is the decrease of a running coupling toward zero at high energy. Pure nonabelian Yang–Mills theory has this behavior; with matter, it depends on the matter content.</p>
<p class="entry-scope">Nonabelian symmetry alone is not sufficient for asymptotic freedom. The validation module compares specified running-coupling bounds with cited values; it is not a construction of the continuum mass gap.</p>

<p>Source: <code>PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Glueball {#glueball}

<p class="entry-definition">A glueball is a bound state made from gauge-field excitations in a confining theory. Pure-gauge lattice calculations predict a spectrum of glueball masses.</p>
<p class="entry-scope">The recorded lattice values are numerical theory inputs, not direct glueball measurements and not a proof of continuum Yang–Mills existence. Agreement with a positivity bound is a limited consistency check.</p>

<p>Source: <code>PhysProof/Validation/ParticlePhysics/GlueballTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## QCD / strong-force binding (proton mass) {#qcd-binding}

<p class="entry-definition">QCD describes the strong interaction. Most of a nucleon’s mass comes from strong-interaction dynamics rather than simply adding current-quark masses.</p>
<p class="entry-scope">A detailed mass decomposition depends on scheme, scale and definitions. Pure Yang–Mills mass-gap results, confinement, quark dynamics and residual nuclear forces are related but distinct; no fixed percentage or full hadron-mass derivation is asserted here.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Boltzmann brain {#boltzmann-brain}

<p class="entry-definition">A Boltzmann brain is a hypothetical observer-like fluctuation considered in cosmological probability arguments. The concern is whether such fluctuations dominate ordinary observers under a model’s measure and long-time dynamics.</p>
<p class="entry-scope">The cyclic-universe model studies conditional bounds involving recurrence and assumed observer production. A nonempty numerical window does not establish the real observer rates or show the physical universe avoids the problem.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannBrainBound.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Quantum recurrence / exact periodicity {#quantum-recurrence}

<p class="entry-definition">Finite-dimensional unitary evolution returns arbitrarily close to its initial state. Exact periodicity requires commensurability of the frequencies actually present in the state.</p>
<p class="entry-scope">Commensurable energies give a sufficient vector period; commensurable energy gaps can give a ray period up to global phase. Zero coefficients and rational relations matter, so not every phase orbit fills the whole torus.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/Periodicity.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Commensurable spectrum {#commensurable-spectrum}

<p class="entry-definition">A set of energies is commensurable when they are integer multiples of a common nonzero energy scale. With ℏ=1 this gives a vector-evolution period 2π/ω.</p>
<p class="entry-scope">For physical state rays it is energy differences that matter; an overall phase is unobservable. A necessity claim must refer to occupied components and distinguish vector equality from equality up to phase.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/Periodicity.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Quantum Boltzmann entropy / Past Hypothesis {#quantum-boltzmann-entropy}

<p class="entry-definition">The project’s quantum Boltzmann entropy is ∑ₐpₐ log dₐ for a chosen decomposition into macrostate subspaces of dimension dₐ and state weights pₐ.</p>
<p class="entry-scope">This measures expected logarithmic macrospace size, not Shannon entropy of how evenly weights are spread. A zero value in a one-dimensional macrospace does not identify a physical big bang without an additional spacetime model.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Past Hypothesis {#past-hypothesis}

<p class="entry-definition">The Past Hypothesis posits a special low-entropy initial macrostate to explain the observed thermodynamic arrow of time.</p>
<p class="entry-scope">The cyclic-universe model studies a stronger case with zero coarse-grained entropy in a one-dimensional macrostate. Proving that conditional minimum does not explain why the universe began there or remove the initial-state assumption.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/FineTuning.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## de Sitter horizon / Gibbons–Hawking entropy {#de-sitter}

<p class="entry-definition">de Sitter spacetime is a maximally symmetric positive-curvature solution associated with a positive cosmological constant. Its horizon has Gibbons–Hawking temperature and entropy in the semiclassical description.</p>
<p class="entry-scope">In units c=ℏ=kB=1, T=H/(2π) and S=A/(4G). Modeling the future universe as exactly de Sitter and identifying a formal Hilbert model with that spacetime require additional assumptions.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/DeSitterConstraints.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Banks–Fischler holographic dimension ($D = e^S$) {#banks-fischler-dimension}

<p class="entry-definition">The Banks–Fischler finite-dimensional picture relates a horizon’s dimensionless entropy S to an effective number of states through D≈e^S. It is a conjectural interpretation of horizon entropy.</p>
<p class="entry-scope">S here uses natural logarithms, not bits; S bits would give 2^S states. A real-valued exponential formula is not by itself construction of an integer-dimensional Hilbert space or proof that our universe has that dimension.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/DeSitterConstraints.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## State-vector realism (Mad-dog Everettianism) {#state-vector-realism}

<p class="entry-definition">This is the metaphysical setting the cyclic-universe work adopts: physical reality is exhausted by $|\psi\rangle$ and its unitary dynamics, with no independently-posited spacetime background. It is a philosophical stance, not a Lean theorem (status: cited framing, no anchor file), but it sharpens what the formalization must <em>earn</em> rather than assume — which is why the de Sitter module proves the horizon thermodynamics yet leaves the state-to-spacetime map honestly OPEN. See <a href="#quantum-recurrence">quantum recurrence</a>, <a href="#de-sitter">de Sitter</a>, and <a href="#wheeler-universe">the self-excited circuit</a>.</p>
<!--P:state-vector-realism--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="56" fill="currentColor" r="3" stroke="none"></circle><path d="M24 56 L58 24" stroke="var(--heading)" stroke-width="2.4"></path><path d="M58 24 L50 25 M58 24 L57 32" stroke="var(--heading)" stroke-width="2.4"></path><path d="M24 56 A40 40 0 0 1 30 28" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M24 56 A40 40 0 0 1 50 50" stroke="var(--fg-dim)" stroke-width="1.2"></path><circle cx="40" cy="18" fill="var(--accent2)" r="1.4" stroke="none"></circle><circle cx="64" cy="42" fill="var(--accent2)" r="1.4" stroke="none"></circle><circle cx="46" cy="62" fill="var(--accent2)" r="1.4" stroke="none"></circle></svg></div><p class="plain-text">Take quantum mechanics utterly at its word: the whole cosmos is literally <strong>one arrow</strong> in an abstract space, smoothly swinging under unitary evolution, and that arrow is the entire inventory of what exists. Like a single master recording from which every song must be decoded, nothing else, not particles, not fields, not even spacetime, is fed in as a separate ingredient; they are all <strong>patterns</strong> that must emerge from the bare vector. This is a philosophical stance rather than a theorem, but it raises the bar honestly: the formalization has to <em>earn</em> a spacetime instead of assuming one. That is exactly why the cyclic-universe work proves the horizon thermodynamics while leaving the map from $|\psi\rangle$ to a semiclassical spacetime openly unfinished.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Wheeler-DeWitt minisuperspace / problem of time {#wdw-minisuperspace}

<p class="entry-definition">Formally, the Wheeler-DeWitt equation $H\Psi = 0$ is the Schrödinger equation of the universe under the Hamiltonian constraint $H = 0$. In the FLRW minisuperspace reduction it collapses to the ODE $\left(-\tfrac{d^2}{da^2} + U(a)\right)\Psi(a) = 0$ with potential $U(a) = k\,a^2 - \tfrac{\Lambda}{3}a^4$ ($k$ = spatial curvature, $\Lambda$ = cosmological constant). See <a href="#wheeler-dewitt">Wheeler-DeWitt</a>, <a href="#de-sitter">de Sitter space</a>, <a href="#state-vector-realism">state-vector realism</a>, and <a href="#stones-theorem">Stone's theorem</a> (the contrast: Stone gives external-time unitary evolution, which WDW forbids). Anchored in <code>PhysProof/Physics/Quantum/WheelerDeWitt.lean</code>. Honest status (verified by grep): zero <code>sorry</code> proof-terms; three minisuperspace lemmas are genuinely proved (<code>flat_potential_eq</code>, <code>potential_at_zero</code>, and <code>deSitter_turning_point</code> at $a^2 = 3/\Lambda$). The three deeper conceptual bridges — <code>wdw_vs_stone</code>, <code>page_wootters_mechanism</code>, <code>hartle_hawking_no_boundary</code> — are held honestly as three named local axioms (visible under <code>#print axioms</code>), not as proved theorems.</p>
<!--P:wdw-minisuperspace--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M10 58 L70 58" stroke="var(--rule)" stroke-width="1.4"></path><path d="M14 58 C26 14 32 14 40 36 C48 58 56 58 70 22" stroke="currentColor" stroke-width="2.2"></path><circle cx="40" cy="36" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M14 58 L14 18" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M62 12 L66 16 L62 20" stroke="var(--bad)" stroke-width="1.6"></path><path d="M53 16 L70 16" stroke="var(--bad)" stroke-width="1.6"></path><path d="M52 13 L55 16 L52 19" stroke="var(--bad)" stroke-width="1.2"></path></svg></div><p class="plain-text">Writing a wavefunction for the entire universe is hopeless until you crush its infinite degrees of freedom down to almost nothing, and <strong>minisuperspace</strong> does just that, letting $\Psi$ depend on a single number, the cosmic scale factor $a$ that says how big space is. The Wheeler-DeWitt equation governing it reads $H\Psi = 0$, like a Schrodinger equation whose energy is pinned to zero, which yields a particle-in-a-potential ODE with bumps and dips set by curvature and $\Lambda$. The unsettling twist is the <strong>problem of time</strong>: with no external clock ticking outside the cosmos, there is no $t$ in the equation at all. Any sense of before and after must bootstrap itself from correlations <em>inside</em> $\Psi$, the way a movie's sense of motion lives only in how its frames relate, not in a clock bolted to the screen.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Jacobson derivation: Einstein equations as an equation of state {#einstein-from-thermodynamics}

<p class="entry-definition">Jacobson’s thermodynamic argument relates local horizon entropy, Unruh temperature and the Clausius relation to Einstein’s field equation, with the cosmological constant arising as an integration constant.</p>
<p class="entry-scope">The conclusion uses the horizon, equilibrium and conservation assumptions of the argument. The local formal model and its tensor algebra should not be described as deriving gravity from no physical premises.</p>

<p>Source: <code>PhysProof/Physics/Quantum/JacobsonDerivation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## GW150914 {#gw150914}

<p class="entry-definition">GW150914 was the first directly detected gravitational-wave event, consistent with a binary black-hole merger. Its inferred masses and spins depend on waveform models and come with uncertainties.</p>
<p class="entry-scope">PhysProof stores selected published values as rational benchmark inputs. Comparing central mass squares alone omits spin and uncertainty propagation and therefore does not establish the full horizon-area increase measurement.</p>

<p>Source: <code>PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Self-organized criticality {#self-organized-criticality}

<p class="entry-definition">Self-organized criticality describes models whose driven dynamics approach scale-invariant avalanche behavior without externally tuning a control parameter to a critical value.</p>
<p class="entry-scope">Power-law observations can motivate such models, including solar-flare studies, but a power law alone does not prove that mechanism or establish that the Sun permanently occupies a unique critical state.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Sun.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Gaia hypothesis {#gaia-hypothesis}

<p class="entry-definition">Gaia hypotheses study how life and the atmosphere, oceans and rocks can participate in feedbacks affecting planetary conditions. Daisyworld is a toy example of temperature regulation through albedo feedback.</p>
<p class="entry-scope">The toy model shows a possible mechanism under its assumptions. It does not establish that every biological feedback is stabilizing, that Earth always remains habitable or that the planet has foresight.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Fine-structure constant ($\alpha$) {#fine-structure-constant}

<p class="entry-definition">The fine-structure constant α=e²/(4πε0ℏc) is a dimensionless electromagnetic coupling. Quoted low-energy adjusted values must specify their edition and uncertainty; effective couplings also run with scale.</p>
<p class="entry-scope">PhysProof stores selected reported numbers as rational inputs and checks interval relations. Disjoint one-sigma intervals are not by themselves a calibrated significance test of an inter-edition shift.</p>

<p>Source: <code>PhysProof/Validation/FundamentalConstantsTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Planck 2018 results {#planck-2018}

<p class="entry-definition">Planck 2018 reports cosmological inferences from the cosmic microwave background under stated models and data combinations. Values such as H0 depend on that inference model.</p>
<p class="entry-scope">The 2.7255 K CMB monopole temperature is the rounded Fixsen literature estimate using COBE/FIRAS and other temperature evidence, not a new Planck temperature determination. Proved disjointness of two encoded intervals is distinct from a complete statistical analysis of the Hubble tension.</p>

<p>Source: <code>PhysProof/Validation/CosmologyGravity/CMBTest.lean</code></p>
<p class="entry-references"><a href="https://arxiv.org/abs/1807.06209" target="_blank" rel="noopener">Primary reference 1</a> · <a href="https://arxiv.org/abs/0911.1955" target="_blank" rel="noopener">Primary reference 2</a></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and scope compared with the cited primary documentation; local path provides implementation context. No fresh independent kernel replay or experimental replication claimed.

## Bit {#bit-unit}

<p class="entry-definition">A bit is a binary digit and also an information unit: selecting between two equally probable alternatives has one bit of surprisal.</p>
<p class="entry-scope">Logical information units should be distinguished from physical storage. Thermal erasure and entropy-capacity bounds require their physical hypotheses; not every region or operation obeys an unconditional one-line bit-cost rule.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Qubit {#qubit}

<p class="entry-definition">A qubit is a quantum system with a two-dimensional complex state space. A pure state is a ray represented by α|0⟩+β|1⟩ with |α|²+|β|²=1; mixed states use 2×2 density matrices.</p>
<p class="entry-scope">The Born rule supplies outcome probabilities for a chosen measurement. Some entangled states and measurement choices violate CHSH; not every pair of qubits or every entangled mixed state does so.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Formal proof / theorem / axiom {#formal-proof-axiom}

<p class="entry-definition">In Lean4, a theorem is a term whose type is the statement being proved; the type-checker (kernel) accepts it only if the term genuinely inhabits that type. Axioms are statements admitted without proof, so they are the trust boundary — every theorem ultimately rests on the axioms it transitively uses (inspect with <code>#print axioms</code>). PhysProof treats this seriously: the <a href="#honest-count">honest-count</a> framework distinguishes genuine proofs from circular ones, <a href="#axiom-discharge">axiom-discharge</a> detection catches a theorem whose body just restates the axiom it claims to prove, the <a href="#sorry-db">sorry-db</a> tracks every intentional gap, and the in-house <a href="#mathlib-debt">Mathlib-debt</a> registry records mathematics the project builds rather than assumes.</p>
<!--P:formal-proof-axiom--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="var(--fg-dim)" height="12" rx="2" stroke="none" width="24" x="12" y="58"></rect><rect fill="var(--fg-dim)" height="12" rx="2" stroke="none" width="24" x="44" y="58"></rect><rect height="12" rx="2" width="24" x="28" y="42"></rect><rect height="12" rx="2" width="24" x="20" y="26"></rect><rect height="12" rx="2" stroke="var(--heading)" width="24" x="36" y="10"></rect><path d="M48 22 L48 16" stroke="var(--ok)"></path><path d="M45 18 L48 15 L51 18" stroke="var(--ok)"></path></svg></div><p class="plain-text">Picture building a tower out of LEGO: the <strong>axioms</strong> are the few baseplates you accept as given, a <strong>theorem</strong> is any structure you assemble on top, and the <strong>proof</strong> is the literal stack of bricks connecting them — in Lean4 a theorem is a term whose type IS the claim, and the kernel checks that the bricks truly snap together. Nothing floats: every theorem rests on the baseplates it actually touches, which you can audit with <code>#print axioms</code>. PhysProof guards this honestly — a <code>sorry</code> marks a brick deliberately left out, and the honest-count tooling catches towers that secretly rest on the very thing they claim to support.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Existential / universal quantifier {#quantifiers}

<p class="entry-definition">An existential proposition ∃x, P(x) asserts a witness with property P; a universal proposition ∀x, P(x) asserts P for every value of the stated type.</p>
<p class="entry-scope">Quantifier domains and hypotheses determine the claim. A universal statement over an empty type is vacuous; an existential needs an actual witness. Physics principles have differing logical forms and must be read from their precise statements.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Computability / decidability {#computability-decidability}

<p class="entry-definition">A function is <em>computable</em> if a <a href="#turing-machine">Turing machine</a> (equivalently, any Turing-complete model) computes it; a decision problem is <em>decidable</em> if its indicator function is computable and total. The boundary is not abstract pedantry — it has physical teeth: the <a href="#it-from-bit">it-from-bit</a> thread sits exactly on this line, the Cubitt–Pérez-García–Wolf result shows the spectral-gap question of a quantum lattice model is undecidable, and <a href="#kolmogorov">Kolmogorov complexity</a> is famously uncomputable. The prototype of all undecidability is the <a href="#halting-problem">halting problem</a>.</p>
<!--P:computability-decidability--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 12 V26" stroke="var(--heading)"></path><path d="M40 26 L24 42" stroke="var(--fg-dim)"></path><path d="M40 26 L56 42" stroke="var(--fg-dim)"></path><circle cx="40" cy="10" r="4"></circle><path d="M18 50 a8 8 0 0 1 16 0" stroke="var(--ok)"></path><line stroke="var(--ok)" x1="26" x2="26" y1="58" y2="68"></line><circle cx="56" cy="56" r="12" stroke="var(--bad)"></circle><path d="M52 52 a4 4 0 1 1 5 4 L57 60" stroke="var(--bad)"></path><line stroke="var(--bad)" x1="56" x2="56" y1="64" y2="64.5"></line></svg></div><p class="plain-text">Picture asking a vending machine a yes/no question: a problem is <strong>decidable</strong> if there's a machine that always, eventually, dispenses the correct YES or NO and never just hums forever. <strong>Undecidable</strong> means no such machine can possibly exist — the famous halting problem asks "will this program ever stop?" and provably has no reliable answer-dispenser. This line isn't pedantry: it has physical teeth, since whether a quantum lattice model has a spectral gap turns out to be undecidable, and Kolmogorov complexity — the length of the shortest program for a string — is uncomputable for the same deep reason.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Halting problem {#halting-problem}

<p class="entry-definition">The halting problem asks whether a given program halts on a given input. No total computable procedure solves it for every program-input pair in a universal effective model.</p>
<p class="entry-scope">Reductions from halting establish many other undecidability results. Not every undecidable problem has the same degree of unsolvability or is reducible back to halting; stronger undecidability degrees exist.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Turing machine / Turing-complete {#turing-machine}

<p class="entry-definition">Formally, a Turing machine is a finite-state controller acting on an unbounded tape; the Church–Turing thesis identifies the functions it computes with the intuitively computable functions. PhysProof exhibits Turing-completeness concretely through cross-simulation: <code>PhysProof/Foundations/ItFromBit/TuringComplete.lean</code> proves <code>singleStepSimulation</code>, <code>multiStepSimulation</code>, and the capstone <code>brainfuck_simulates_register_machine_from_zero</code>, each carrying an <code>assert_no_sorry</code> regression guard. <strong>Honesty note:</strong> the file's header records that two earlier theorems (<code>haltSimulation</code>, <code>brainfuck_simulates_register_machine</code>) were <em>removed as provably FALSE</em> for the invalid-program-counter case — always cite the corrected <code>*_from_zero</code> forms instead. This links <a href="#brainfuck">Brainfuck</a> to the <a href="#register-machine-model">register machine</a>, and back to <a href="#kolmogorov">Kolmogorov complexity</a> and <a href="#computability-decidability">decidability</a>.</p>
<!--P:turing-machine--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="14" stroke="var(--fg-dim)" width="14" x="8" y="48"></rect><rect height="14" stroke="var(--fg-dim)" width="14" x="22" y="48"></rect><rect height="14" stroke="currentColor" width="14" x="36" y="48"></rect><rect height="14" stroke="var(--fg-dim)" width="14" x="50" y="48"></rect><rect height="14" stroke="var(--fg-dim)" width="8" x="64" y="48"></rect><rect height="16" rx="3" stroke="var(--heading)" width="20" x="33" y="18"></rect><path d="M43 34 l0 12" stroke="currentColor" stroke-width="2.4"></path><path d="M43 46 l-3 -5 l6 0 z" fill="currentColor" stroke="none"></path></svg></div><p class="plain-text">Picture an endless roll of paper tape and a tiny robot head that can read one cell, write a symbol, then shuffle left or right — all governed by a small printed table of "if you see X in state Y, do Z" rules. That is a <strong>Turing machine</strong>: laughably primitive, yet given enough tape and time it can compute anything any computer can. A system is <strong>Turing-complete</strong> when it can imitate this robot, which is why a wildly different language like Brainfuck can stand in for a register machine. PhysProof nails this down by actually proving one model simulates another (<code>brainfuck_simulates_register_machine_from_zero</code>), and honestly records that two over-eager earlier theorems were deleted as false.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Register machine (Minsky machine) {#register-machine-model}

<p class="entry-definition">A Minsky machine has finitely many non-negative-integer registers and a program of increment / decrement-or-jump-if-zero / halt instructions; two registers already suffice for Turing-completeness. In PhysProof, <code>PhysProof/Foundations/ItFromBit/RegisterMachine.lean</code> defines the model and proves the trace-propagation lemmas <code>rmTraceSmall_head</code> and <code>rmTraceSmall_tail</code>; a grep for <code>sorry</code>/<code>axiom</code>/<code>admit</code> finds only documentation mentions, so the file is sorry-free per its own narrative (status: see file). It is the target of the <a href="#brainfuck">Brainfuck</a> simulation in <a href="#turing-machine">TuringComplete.lean</a> (with fuel-bounded execution making the recursion total), and serves as the computational substrate of the <a href="#wheeler-universe">Wheeler universe</a> thread.</p>
<!--P:register-machine-model--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="34" rx="2" stroke="var(--fg-dim)" width="16" x="14" y="30"></rect><rect fill="currentColor" height="14" stroke="none" width="16" x="14" y="50"></rect><rect height="34" rx="2" stroke="var(--fg-dim)" width="16" x="50" y="30"></rect><rect fill="var(--accent2)" height="22" stroke="none" width="16" x="50" y="42"></rect><path d="M22 30 l0 -10" stroke="var(--ok)" stroke-width="2.4"></path><path d="M18 24 l4 -5 l4 5" stroke="var(--ok)" stroke-width="2.4"></path><path d="M58 20 l0 10" stroke="var(--bad)" stroke-width="2.4"></path><path d="M54 26 l4 5 l4 -5" stroke="var(--bad)" stroke-width="2.4"></path></svg></div><p class="plain-text">Think of a desk with a handful of tally counters, each holding a non-negative whole number, plus an instruction sheet allowing only three moves: bump a counter up by one, knock one off (or skip ahead if it's already empty), and stop. Stunningly, just <strong>two counters</strong> following these rules can compute everything a supercomputer can. It strips computation down to almost nothing, which makes it the perfect simple <strong>target</strong> to simulate — in PhysProof, Brainfuck is shown to drive exactly this machine, with fuel-bounded steps so the recursion stays total. It also serves as the bare computational substrate beneath the Wheeler "it from bit" thread.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Computational complexity (vs Kolmogorov) {#computational-complexity}

<p class="entry-definition">Time complexity counts steps as a function of input size $n$ (e.g. polynomial $O(n^k)$ versus exponential $2^{O(n)}$); the famous open question is whether $\mathsf{P} = \mathsf{NP}$, i.e. whether every problem whose solution is quickly checkable is also quickly solvable. Keep this distinct from description length: a string can be highly compressible (low Kolmogorov complexity) yet expensive to generate, or incompressible yet trivial to produce step by step. Both notions presuppose a fixed model of <a href="#computability-decidability">computation</a>.</p>
<!--P:computational-complexity--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M12 66 l56 0" stroke="var(--rule)"></path><path d="M12 66 l0 -52" stroke="var(--rule)"></path><path d="M12 60 C 30 56 42 50 64 18" stroke="var(--bad)" stroke-width="2.4"></path><path d="M12 64 C 32 60 50 54 66 48" stroke="var(--ok)" stroke-width="2.4"></path><circle cx="64" cy="18" fill="var(--bad)" r="3" stroke="none"></circle><circle cx="66" cy="48" fill="var(--ok)" r="3" stroke="none"></circle></svg></div><p class="plain-text">Imagine timing a recipe not by the clock once, but by how the cooking time balloons as you scale the guest list: a good recipe grows gently (polynomial), a bad one doubles with every extra guest (exponential). That growth rate is <strong>computational complexity</strong>, and the million-dollar <code>P = NP</code> question asks whether every dish you can quickly <em>taste-test</em> as correct you could also quickly <em>cook</em> from scratch. Crucially, this is a different axis from <strong>Kolmogorov complexity</strong>: a recipe can be one short line yet take forever to bake, or a long incompressible scroll that cooks in seconds. One asks how long it takes; the other asks how short the description can be.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## P versus NP {#p-vs-np}

<p class="entry-definition">P consists of decision problems decidable in polynomial time; NP consists of those with polynomially checkable, polynomial-length certificates for yes instances. P⊆NP, and whether equality holds is open.</p>
<p class="entry-scope">PhysProof states the conjecture and develops machine, verifier, counting and reduction infrastructure. Finite search-versus-checking measurements cannot establish an asymptotic separation, and not all NP search must be brute force.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/PolyTime.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## NP-completeness (Cook–Levin, 3-SAT) {#np-completeness}

<p class="entry-definition">A decision problem is NP-complete if it lies in NP and every NP problem polynomial-time many-one reduces to it. Solving one NP-complete problem in polynomial time would imply P=NP.</p>
<p class="entry-scope">Cook–Levin establishes SAT’s completeness in the standard theory. PhysProof’s machine encodings, local reductions and counting results have their own explicit scope; a partial construction or finite SAT experiment is not a proof of P versus NP.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/CookLevin/Model.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## phase transition (random 3-SAT, easy–hard–easy) {#phase-transition}

<p class="entry-definition">For random k-SAT, a satisfiability threshold describes a rapid change from mostly satisfiable to mostly unsatisfiable formulas as clause density increases. Sharpness of a size-dependent transition is distinct from existence and value of a limiting density constant.</p>
<p class="entry-scope">PhysProof proves first-moment bounds and records finite solver experiments. Its 3-SAT limiting-threshold claim remains separate; easy–hard–easy behavior for one solver is not evidence resolving P versus NP.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/RandomSAT.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Information content (surprisal) {#surprisal}

<p class="entry-definition">For a positive probability p, surprisal is −log p, in bits for base two or nats for the natural logarithm. Smaller probability gives greater surprisal.</p>
<p class="entry-scope">At p=0 the information-theoretic value is treated as infinite; totalized real-log library definitions may differ outside their positivity hypotheses. Code lengths also require integer coding or asymptotic conventions.</p>

<p>Source: <code>PhysProof/Foundations/InformationTheory/ShannonEntropy.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Shannon entropy {#shannon-entropy}

<p class="entry-definition">For a finite distribution $H = -\sum_i p_i \log p_i$ (nats with natural log; divide by $\ln 2$ for bits). In PhysProof, <code>PhysProof/Foundations/InformationTheory/ShannonEntropy.lean</code> proves <code>H_eq_expected_surprisal</code>, <code>H_nonneg</code>, <code>H_le_log_card</code> (the max bound, via Jensen on the concave <code>negMulLog</code>), and <code>uniform_maximizes_entropy</code> — each carrying both <code>assert_no_sorry</code> and <code>assert_pure_kernel</code> guards, with zero project axioms (verified by grep against the file). It is the classical sibling of <a href="#vn-entropy">von Neumann entropy</a> and <a href="#kolmogorov">Kolmogorov complexity</a>, sets the floor in the source-coding theorem (cf. the <a href="#kraft">Kraft inequality</a>), and is the baseline subtracted in <a href="#cross-entropy">cross-entropy</a>.</p>
<!--P:shannon-entropy--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.4" x1="12" x2="68" y1="66" y2="66"></line><rect fill="currentColor" height="44" stroke="none" width="9" x="16" y="22"></rect><rect fill="var(--accent2)" height="26" stroke="none" width="9" x="29" y="40"></rect><rect fill="var(--fg-dim)" height="14" stroke="none" width="9" x="42" y="52"></rect><rect fill="var(--rule)" height="8" stroke="none" width="9" x="55" y="58"></rect></svg></div><p class="plain-text">Imagine keeping a diary of a friend's daily mood, and you want to use the fewest letters possible. If they are almost always cheerful, you can write one tick for "happy" and spell out the rare bad days in full — short codes for common things, long codes for surprises. <strong>Shannon entropy</strong> is the average surprisal per entry, $H = -\sum_i p_i \log p_i$, and it sets the irreducible floor on how short that diary can get. A boringly predictable friend has low entropy (one symbol covers most days); a wildly unpredictable one has high entropy, peaking when every mood is equally likely.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Maximum-entropy principle (uniform maximizes) {#max-entropy-uniform}

<p class="entry-definition">Formally $H(p) \le \log n$ for every distribution on $n$ symbols, with equality iff $p$ is uniform. In PhysProof this is <code>H_le_log_card</code> together with <code>uniform_maximizes_entropy</code> in <code>PhysProof/Foundations/InformationTheory/ShannonEntropy.lean</code>, proved by Jensen's inequality applied to the concave function <code>negMulLog</code> with uniform weights $1/n$; both are <code>assert_no_sorry</code> + <code>assert_pure_kernel</code> guarded (verified by grep against the file). The principle is the in-house analogue of the physicists' maximum-entropy reasoning and feeds the achievability side of the source-coding theorem (cf. the <a href="#kraft">Kraft inequality</a>).</p>
<!--P:max-entropy-uniform--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.4" x1="12" x2="68" y1="60" y2="60"></line><rect fill="var(--ok)" height="30" stroke="none" width="8" x="16" y="30"></rect><rect fill="var(--ok)" height="30" stroke="none" width="8" x="27" y="30"></rect><rect fill="var(--ok)" height="30" stroke="none" width="8" x="38" y="30"></rect><rect fill="var(--ok)" height="30" stroke="none" width="8" x="49" y="30"></rect><rect fill="var(--ok)" height="30" stroke="none" width="8" x="60" y="30"></rect><line stroke="var(--heading)" stroke-dasharray="3 3" stroke-width="2" x1="14" x2="70" y1="24" y2="24"></line></svg></div><p class="plain-text">Picture a fair die against a loaded one. Before a fair roll you genuinely have no idea what comes up — all six faces tie — so your uncertainty is as large as it can possibly be. The <strong>maximum-entropy principle</strong> makes this exact: among all distributions on $n$ outcomes, the flat one is the single most uncertain, carrying entropy exactly $\log n$, and any bias toward some faces only sharpens your guesses and lowers it ($H(p) \le \log n$, equality only when uniform). Flatness is ignorance made quantitative.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Cross-entropy {#cross-entropy}

<p class="entry-definition">For finite distributions $H(p,q) = -\sum_i p_i \log q_i$, and it decomposes as $H(p,q) = H(p) + D_{\mathrm{KL}}(p\,\|\,q)$ — true entropy plus the penalty for the mismatch. In PhysProof, <code>PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean</code> defines <code>crossEntropy</code> as a <code>noncomputable</code> definition and proves <code>gibbs_inequality</code>, <code>crossEntropy_eq_H_add_kl</code>, and <code>crossEntropy_self</code> (cross-entropy equals entropy when $q = p$), each <code>assert_no_sorry</code> guarded (with <code>assert_pure_kernel</code> on the Gibbs and decomposition results), under the honest precondition that $q$ has full support (verified by grep against the file). The gap above its floor is the <a href="#kl-divergence">KL divergence</a>; the whole module anchors §3 of the compression-intelligence paper, building on <a href="#shannon-entropy">Shannon entropy</a>.</p>
<!--P:cross-entropy--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 56 C 26 22, 38 22, 50 56" stroke="currentColor" stroke-width="2.2"></path><path d="M30 56 C 42 30, 54 30, 66 56" stroke="var(--warn)" stroke-dasharray="4 3" stroke-width="2.2"></path><line stroke="var(--fg-dim)" stroke-width="1.4" x1="10" x2="70" y1="56" y2="56"></line><circle cx="32" cy="30" fill="currentColor" r="2.4" stroke="none"></circle><circle cx="48" cy="38" fill="var(--warn)" r="2.4" stroke="none"></circle></svg></div><p class="plain-text">Suppose you pack for a trip using last year's weather forecast, but the real weather follows a different pattern this year. <strong>Cross-entropy</strong> $H(p,q) = -\sum_i p_i \log q_i$ is the average cost of coding outcomes that truly come from $p$ while you budget your code lengths as if they came from $q$. It splits cleanly as $H(p) + D_{\mathrm{KL}}(p\,\|\,q)$: the unavoidable truth plus a surcharge for trusting the wrong model — so coding with a mistaken belief is <strong>never cheaper</strong> than coding with the truth. This is precisely the loss a language model drives down during pre-training, nudging its $q$ toward the data's $p$.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Kullback–Leibler divergence (Gibbs' inequality) {#kl-divergence}

<p class="entry-definition">For finite distributions $D_{\mathrm{KL}}(p\,\|\,q) = \sum_i p_i \log(p_i / q_i)$, and <strong>Gibbs' inequality</strong> states $D_{\mathrm{KL}}(p\,\|\,q) \ge 0$. In PhysProof, <code>PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean</code> defines <code>klDivD</code> as a <code>noncomputable</code> definition (an in-house discrete version, deliberately distinct from Mathlib's measure-theoretic <code>klDiv</code>) and proves <code>klDivD_nonneg</code> — the Gibbs inequality — via the elementary bound $\log x \le x - 1$, under the precondition that $q$ has full support; it carries <code>assert_no_sorry</code> + <code>assert_pure_kernel</code> guards (verified by grep against the file). The KL term is exactly the gap by which <a href="#cross-entropy">cross-entropy</a> exceeds <a href="#shannon-entropy">Shannon entropy</a>, and the converse (equality only at $q=p$) is what makes it a faithful measure of model error.</p>
<!--P:kl-divergence--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="30" cy="40" fill="currentColor" r="7" stroke="none"></circle><circle cx="54" cy="40" fill="none" r="7" stroke="var(--warn)" stroke-width="2.2"></circle><path d="M38 34 L 47 34" stroke="var(--bad)" stroke-width="2.4"></path><path d="M38 46 L 47 46" stroke="var(--bad)" stroke-width="2.4"></path><path d="M44 28 L 50 34 L 44 40" fill="none" stroke="var(--fg-dim)" stroke-width="1.6"></path></svg></div><p class="plain-text">Think of the surcharge alone, after you strip away the unavoidable cost of describing reality: the pure penalty for believing the wrong story. <strong>KL divergence</strong> $D_{\mathrm{KL}}(p\,\|\,q) = \sum_i p_i \log(p_i/q_i)$ is exactly the gap by which cross-entropy overshoots true entropy, the extra bits per symbol you waste using model $q$ instead of the truth $p$. Gibbs' inequality guarantees it is never negative and is zero only when your model is perfect ($q = p$). Crucially it is a one-way gap, not a symmetric distance — being wrong about $p$ from $q$ costs differently than the reverse.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## prefix-free code {#prefix-free-code}

<p class="entry-definition">A prefix-free code is a set of strings in which no distinct codeword is a prefix of another. It allows instantaneous parsing and implies the Kraft bound on codeword lengths.</p>
<p class="entry-scope">A bound on lengths alone does not make an arbitrary supplied string family prefix-free. Kraft’s converse constructs a code with admissible lengths; inspect whether a local structure carries actual prefix-freeness, only the length bound or both.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## noiseless source-coding theorem {#source-coding-theorem}

<p class="entry-definition">For a finite source and suitable lossless binary coding, entropy H lower-bounds expected code length L; a Shannon construction can achieve H≤L&lt;H+1. Block coding refines the per-symbol overhead.</p>
<p class="entry-scope">The alphabet, probabilities, coding class and logarithm base matter. A local theorem about Kraft-admissible lengths is not by itself an explicit implementation of codewords and a decoder.</p>

<p>Source: <code>PhysProof/Foundations/InformationTheory/SourceCoding.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Shannon code {#shannon-code}

<p class="entry-definition">For positive probabilities, Shannon code lengths are ℓ(i)=ceil(−log₂ pᵢ). Their expected length lies between H and H+1, and the lengths satisfy Kraft’s bound.</p>
<p class="entry-scope">Kraft-admissible lengths support existence of a prefix code. They are not themselves an explicit codeword construction or a proof that arbitrary words of those lengths are prefix-free.</p>

<p>Source: <code>PhysProof/Foundations/InformationTheory/SourceCoding.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## universal Turing machine / universal interpreter {#universal-interpreter}

<p class="entry-definition">A universal interpreter can simulate each program in a specified effective model from an encoding. An optimal description machine additionally provides the additive-overhead property used for Kolmogorov complexity.</p>
<p class="entry-scope">A record named UniversalInterpreter carrying only an evaluation function does not prove universality. Each simulation theorem must supply its encoding, effectiveness and correctness assumptions.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## invariance theorem (Kolmogorov) {#kolmogorov-invariance}

<p class="entry-definition">The invariance theorem bounds the difference between description complexities for two optimal universal machines by a machine-dependent additive constant.</p>
<p class="entry-scope">The required optimality is more than bare Turing universality. PhysProof separately studies a least-index complexity for one numbering in KolmogorovUncomputable; its uncomputability does not establish additive optimality for that numbering.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## asymptotic additive constant (up to $O(1)$) {#asymptotic-additive-constant}

<p class="entry-definition">An additive O(1) difference means a difference bounded independently of input size in the stated asymptotic domain. It captures fixed encoding or interpreter overhead.</p>
<p class="entry-scope">It does not make two quantities equal or their relative error small unless they grow appropriately. Kolmogorov invariance requires optimal machines and a specified complexity convention.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Solomonoff prior (universal a priori probability) {#solomonoff-prior}

<p class="entry-definition">A universal a priori semimeasure weights programs by a factor such as 2 to the minus their prefix-code length. The exact definition distinguishes complete outputs from programs whose output begins with a specified string.</p>
<p class="entry-scope">PhysProof defines an output-weight sum and packages a dominance premise in <code>ComputableMeasure</code>. Its theorem rearranges that premise; the full universality theorem is not established by this packaging. See the Solomonoff prior entry.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## AIXI / universal artificial intelligence {#aixi}

<p class="entry-definition">AIXI combines a universal algorithmic environment mixture with expected-reward maximization. It is an uncomputable theoretical agent defined relative to a prior, horizon or discount and reward setup.</p>
<p class="entry-scope">Optimality claims are relative to that formal decision criterion, not a guarantee of best performance in every environment. PhysProof’s prior-related lemmas do not constitute a runnable AIXI implementation.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## compression progress {#compression-progress}

<p class="entry-definition">The learning-progress reward of J. Schmidhuber's 2009 essay <em>Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes</em> (J. SICE 48(1), doi:10.11499/sicejl.48.21), written out as eq. (5) of its long version (arXiv:0812.4360v2) with $f(a,b) = a - b$. With $C(s,n)$ the code length of the first $n$ symbols under the compressor held at step $s$, the reward of step $t+1$ is $C(t,t+1) - C(t+1,t+1)$: <code>stepReward</code> in <code>PhysProof/Foundations/InformationTheory/CompressionProgress.lean</code>, summed by <code>totalProgress</code>. The ledger identity <code>totalProgress_eq_marginalCost_add_endpoints</code> is Mathlib's telescoping sum and is labelled bookkeeping in the file. The same file shows that a lazy schedule's undiscounted total differs from the online one by exactly the summed saving forgone, whatever its sign (<code>procrastination_gap</code>), and that for every discount below one there is a table on which the lazy schedule earns more undiscounted and less discounted (<code>discount_reverses_for_every_gamma</code>, one explicit counter-model per discount). It also records the one wording the claim register corrects: the 2009 text ties beauty to the number of bits with a positive sign, which the author himself repaired in 2010 to the negative number of bits (<code>repaired_sign_interest_nonneg_iff</code>). Not formalised anywhere in the library: the essay's third thesis, a reinforcement learner that chooses actions to maximise expected future progress. Related: <a href="#kolmogorov">Kolmogorov complexity</a>, whose least-index form over Mathlib's <code>Nat.Partrec.Code</code> numbering is shown not computable in <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean</code> (for that one numbering, which is not shown additively optimal), <a href="#bayesian-surprise">Bayesian surprise</a> and <a href="#compression-intelligence">compression and intelligence</a>. None of it is new mathematics. See the companion paper <a href="/learning-curve" target="_blank">The Steepness of the Learning Curve, Compiled</a>.</p>
<!--P:compression-progress--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="12" rx="2" stroke="var(--fg-dim)" width="56" x="10" y="20"></rect><rect fill="var(--heading)" fill-opacity="0.2" height="12" rx="2" stroke="var(--heading)" width="32" x="10" y="44"></rect><line stroke="var(--rule)" stroke-dasharray="2 2" x1="42" x2="42" y1="38" y2="62"></line><line stroke="var(--rule)" stroke-dasharray="2 2" x1="66" x2="66" y1="38" y2="62"></line><path d="M44 50 h20" stroke="var(--ok)" stroke-width="2.4"></path><path d="M48 46 l-4 4 4 4" stroke="var(--ok)" stroke-width="2.4"></path><path d="M60 46 l4 4 -4 4" stroke="var(--ok)" stroke-width="2.4"></path></svg></div><p class="plain-text">Think of a student re-reading last month's notes after finally understanding the topic: the same notes now fit on half a page, and the pages saved are the reward. <strong>Compression progress</strong> is that saving: the bits the old compressor needed for the history so far, minus the bits the improved compressor needs for the same history. A student who already knows everything saves nothing, and a page of random scribbles never shrinks, so neither earns anything. The analogy bends in two places: the reward is scored on the past, not on what the student will learn next, and in the library it is bookkeeping on a table of code lengths, with no claim that any real learner produces the table or chooses its actions to maximise the reward.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Bayesian surprise (information gain) {#bayesian-surprise}

<p class="entry-definition">The Kullback–Leibler divergence $D_{\mathrm{KL}}(\text{posterior} \,\|\, \text{prior})$ that a single observation induces on a finite set of hypotheses (Itti and Baldi; the S4.3 reward of Schmidhuber's 2009 essay). In <code>PhysProof/Foundations/InformationTheory/BayesMixture.lean</code> it is <code>bayesSurprise</code> for a finite joint and <code>infoGain</code> for a Bayes mixture. Two results, both textbook (Lindley 1956) and labelled so in the file: its expectation under the joint's own outcome law is the <a href="#mutual-information">mutual information</a> (<code>expected_bayesSurprise_eq_mutualInfo</code>), and that expected reward is zero exactly when every hypothesis of positive prior weight gives the same outcome law (<code>boring_iff_live_hypotheses_agree</code>). In <code>CuriosityRewards.lean</code>, a punchline that every hypothesis treats deterministically, and that was not already certain, pays its <a href="#surprisal">surprisal</a> the first time and exactly zero when retold (<code>known_joke_not_funny</code>), while one noisy punchline still pays when retold (<code>retold_noisy_still_informative</code>, a kernel-checked witness); and on one finite mixture an error-type reward (expected surprisal) and an improvement-type reward (expected information gain) rank a noise channel and an informative channel in opposite orders (<code>expected_surprisal_and_expected_infoGain_rank_oppositely</code>, an existential). Every expectation here is the learner's own; none is a claim about the world. See <a href="#kl-divergence">KL divergence</a>, <a href="#compression-progress">compression progress</a> and <a href="/learning-curve" target="_blank">The Steepness of the Learning Curve, Compiled</a>.</p>
<!--P:bayesian-surprise--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" stroke-width="1.4" x1="8" x2="72" y1="64" y2="64"></line><path d="M8 50 C 20 46, 28 44, 40 44 C 52 44, 60 46, 72 50" stroke="var(--fg-dim)"></path><path d="M8 63 C 30 62, 36 20, 46 20 C 54 20, 56 62, 72 63" stroke="var(--heading)"></path><path d="M24 34 l10 -8" stroke="var(--ok)" stroke-width="2.4"></path><path d="M29 25 l5 1 -1 5" stroke="var(--ok)" stroke-width="2.4"></path></svg></div><p class="plain-text">A detective holds a spread of suspicions over several suspects. A new clue arrives and the spread sharpens onto one name: how far the suspicions moved is the <strong>Bayesian surprise</strong> of that clue. A clue every suspect would have left equally moves nothing, however unusual it looks, and a confession the detective already expected moves nothing either. That is the difference from plain surprisal, which scores how unlikely the clue was rather than how much it changed the detective's mind. The analogy bends in that the detective's list of suspects is fixed in advance: the measure says nothing about a culprit who was never on the list, and the averaged result is an average under the detective's own beliefs, not under the world.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## filter precision {#filter-precision}

<p class="entry-definition">Filter precision is the probability that an accepted item is good. If the input good fraction is $p$, good items pass with conditional probability $c$, and bad items pass with conditional probability $\varepsilon$, then precision is $pc/[pc+(1-p)\varepsilon]$, provided the acceptance probability in the denominator is positive. These quantities are probabilities in $[0,1]$ when the formula is read statistically.</p>
<p class="entry-scope">With a sound filter ($\varepsilon=0$), $p&gt;0$ and $c&gt;0$, precision is one and therefore cannot distinguish different positive input success rates. The acceptance rate $pc$ determines $p$ only when $c$ is fixed and known, and measuring it requires the attempt count. The formula is a conditional-probability identity, not an assumption that successive items are independent; independent attempts enter the module’s separate repeated-search model. With no accepted items, statistical precision is undefined even though Lean’s totalized division returns zero. In the reporting model, success reports are complete and failure reports occur at rate $q$: for $0&lt;p&lt;1$, the reported rate equals $p$ exactly at $q=1$, while known $q&gt;0$ permits recovery of $p$.</p>
<!--P:filter-precision--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A flawless pile of accepted answers shows that the filter worked on that pile. It does not reveal how many failed attempts came before it. The attempt count and the filter’s known tendency to accept good answers answer a different question.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Foundations/ProofEconomy/FilterPrecision.lean</code>; <code>PhysProof/Foundations/Metatheory/TaoMath2.lean</code>. Declarations: <code>precision</code>, <code>acceptRate</code>, <code>precision_sound</code>, <code>sound_acceptRate_injective</code>, <code>reportedRate_eq_iff_full</code>, <code>reportedRate_injOn</code>, <code>one_filter_two_questions</code>.</p>


Source reviewed 2026-10-11 at revision 87d6d9e4a339 · Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, or independent confirmation of every imported dependency.

## Brainfuck gap detector {#bf-gap-detector}

<p class="entry-definition">Brainfuck is a small programming language with eight instruction symbols. PhysProof’s exhibited detector has 102 serialized instructions and decides a stated gap condition for finite natural-number spectra supplied in its unary encoding, with sufficient execution fuel.</p>
<p class="entry-scope">The encoding and input class carry essential assumptions. The 29-node top-level AST measurement does not count nested instructions and does not establish a 95-bit Kolmogorov bound or a general spectral-gap algorithm.</p>

<p>Source: <code>PhysProof/Foundations/ItFromBit/GapDetector.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## fuel-bounded execution {#fuel-bounded-execution}

<p class="entry-definition">Fuel-bounded execution gives an interpreter a finite budget and returns either a completed result or a budget-exhaustion outcome. Structural recursion on fuel keeps the interpreter total.</p>
<p class="entry-scope">Running out of fuel does not prove divergence. Soundness relates a successful run to the operational semantics; a separate completeness result and fuel convention determine the converse.</p>

<p>Source: <code>PhysProof/Foundations/ItFromBit/Interpreter.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## halting problem / spectral-gap undecidability {#spectral-gap-undecidability}

<p class="entry-definition">Spectral-gap undecidability says no algorithm decides the relevant infinite-lattice gap question for every Hamiltonian in the specified input family. It differs from a gap test for one finite, explicitly encoded spectrum.</p>
<p class="entry-scope">PhysProof includes a conditional reduction framework in <code>SpectralGapUndecidability.lean</code>; its concrete Cubitt–Pérez-García–Wolf encoding bridge is still supplied by named axioms. The literature theorem is not independently reconstructed in full here.</p>

<p>Source: <code>PhysProof/Targets/SpectralGapUndecidability.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## native_decide / proof by reflection {#native-decide}

<p class="entry-definition"><code>native_decide</code> proves a decidable proposition through compiled evaluation. Its trust boundary includes the native computation mechanism supplied by the toolchain.</p>
<p class="entry-scope">Inspect <code>#print axioms</code> on the exact compiled declaration to see its additional trust dependencies. This is different from kernel-reduced <code>decide</code>, source grep and an independent checker replay.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## abstract syntax tree (AST) {#abstract-syntax-tree}

<p class="entry-definition">An abstract syntax tree (AST) represents a program as constructors and their children. A loop node contains its body as a subtree; the length of the outer instruction list counts the loop once.</p>
<p class="entry-scope">Consequently top-level AST length, total recursive node count, serialized character count and encoded bit length are different measurements. PhysProof’s gap-detector example has 29 top-level nodes and 102 serialized instructions.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Gödel encoding of expressions (Cantor pairing) {#godel-encoding-vexpr}

<p class="entry-definition">PhysProof uses the Cantor pairing $\langle a, b\rangle = \tfrac{(a+b)(a+b+1)}{2} + b$, an injection $\mathbb{N} \times \mathbb{N} \to \mathbb{N}$. In <code>PhysProof/Foundations/Metatheory/Soundness.lean</code>, <code>godelEncode : VExpr → Nat</code> walks the <a href="#abstract-syntax-tree">AST</a> of a Lean expression, tagging each constructor and pairing its sub-encodings (helpers <code>cantorPair</code>, <code>encodeNatList</code>, <code>encodeName</code>, <code>encodeVLevel</code>). Honest status (verified): the encoding functions themselves are genuine total computable defs with no <code>sorry</code> — the file's one open <code>sorry</code> (<code>self_verification_chain</code>) and its <code>IsDefEq</code> / <code>typeCheck_sound</code> axioms live elsewhere in the module, not in the encoding. This is the first step in compiling the <a href="#lean4lean-typechecker">lean4lean typechecker</a> to a register machine and the arithmetic substrate for the <a href="#self-verification-chain">self-verification chain</a> and <a href="#self-reference-diagonalization">diagonalization</a>. Status: see file.</p>
<!--P:godel-encoding-vexpr--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="22" r="7" stroke="var(--accent2)"></circle><circle cx="22" cy="46" r="7" stroke="var(--accent2)"></circle><path d="M30 24c10 2 10 18 18 20" stroke="var(--fg-dim)"></path><path d="M30 44c10 -2 10 -16 18 -18" stroke="var(--fg-dim)"></path><circle cx="58" cy="34" fill="currentColor" r="11" stroke="var(--heading)"></circle><path d="M54 34h8M58 30v8" stroke="var(--rule)" stroke-width="1.6"></path></svg></div><p class="plain-text">Picture a librarian who can collapse any two shelf numbers into one master catalog number, and undo it perfectly — so an entire branching tree of expressions can be packed, pair by pair, down to a single ticket. That is <strong>Gödel encoding</strong>: PhysProof's <code>godelEncode</code> walks the AST of a Lean expression, tags each constructor, and folds sub-encodings together using the Cantor pairing $\langle a,b\rangle = \tfrac{(a+b)(a+b+1)}{2}+b$, an injection from pairs to a single natural number. Once syntax is a number, manipulating programs becomes plain arithmetic — the move that lets a system reason about its own code. The encoding functions are genuine total computable defs with no <code>sorry</code>; the module's open gaps live elsewhere, and this is the arithmetic substrate for the self-verification chain and diagonalization.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Recursion / self-reference / diagonalization {#self-reference-diagonalization}

<p class="entry-definition">Self-reference lets an encoded system describe aspects of its own syntax or behavior. Diagonal arguments use carefully chosen encodings to construct fixed points or objects differing from an enumerated family.</p>
<p class="entry-scope">AWARENESS A1 is a particular computational closure statement. Its existence does not automatically instantiate every Gödel, Turing or recursion-theorem hypothesis or establish self-understanding.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Type theory / dependent type / propositions-as-types {#type-theory}

<p class="entry-definition">This is the Curry–Howard correspondence: a proof of $P \to Q$ is a function taking a proof of $P$ to a proof of $Q$, a proof of $P \land Q$ is a pair, and so on. Lean uses a <em>dependent</em> type theory, where a type may depend on a value (e.g. <code>Vector α n</code>, fixed-length vectors of length exactly $n$), giving enough expressive power to state and prove ordinary mathematics. Every PhysProof <a href="#triangle">Triangle</a> structure, every <a href="#testable-prediction">testable prediction</a>, and the project's whole <a href="#witness-depth">witness-depth</a> discipline live inside this framework, and its own metatheory is the subject of the <a href="#lean4lean-typechecker">Lean4Lean checker</a>. A <a href="#formal-proof-axiom">typed sorry</a> is a placeholder term whose type is exactly the unproven claim.</p>
<!--P:type-theory--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="24" rx="3" stroke="var(--accent2)" width="24" x="12" y="40"></rect><rect height="24" rx="3" stroke="var(--ok)" width="24" x="44" y="40"></rect><path d="M36 52h8" stroke="currentColor"></path><polyline points="40 48 44 52 40 56" stroke="currentColor"></polyline><circle cx="24" cy="22" fill="var(--accent2)" r="8" stroke="none"></circle><circle cx="24" cy="52" fill="var(--accent2)" r="3" stroke="none"></circle><polygon fill="var(--ok)" points="56 14 64 28 48 28" stroke="none"></polygon><polygon fill="var(--ok)" points="56 46 60 54 52 54" stroke="none"></polygon><line stroke="var(--fg-dim)" stroke-width="1.2" x1="24" x2="24" y1="30" y2="40"></line><line stroke="var(--fg-dim)" stroke-width="1.2" x1="56" x2="56" y1="30" y2="40"></line></svg></div><p class="plain-text">Every physical quantity carries units — meters, not just a bare number — and a type works the same way, tagging each value with what it is. The radical Lean idea is that a <strong>proposition is also a type</strong>, whose inhabitants are exactly its proofs: this is Curry–Howard, where a proof of $P \to Q$ is a function from proofs of $P$ to proofs of $Q$, and a proof of $P \land Q$ is just a pair. Lean's <em>dependent</em> flavor lets a type depend on a value — <code>Vector α n</code> is vectors of length exactly $n$ — which is enough power to state and check ordinary mathematics. To prove a theorem is to build a term of the right type, and a typed <code>sorry</code> is an honest placeholder whose type is precisely the unproven claim.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Lean4Lean verified typechecker (VExpr, VEnv, IsDefEq) {#lean4lean-typechecker}

<p class="entry-definition">Lean4Lean is an independently implemented Lean typechecker written in Lean, with associated work formalizing Lean’s metatheory. Independent checking can help detect implementation errors by comparing checkers.</p>
<p class="entry-scope">This is not a claim that every implementation layer, compiler, imported axiom or hardware component is verified. PhysProof’s ported expression types and local checker model must be distinguished from an actual replay run and its exact input receipt.</p>

<p>Source: <code>PhysProof/Foundations/Metatheory/Soundness.lean</code> · <a href="https://arxiv.org/abs/2403.14064" target="_blank" rel="noopener">Carneiro: Lean4Lean</a></p>
<p class="entry-references"><a href="https://arxiv.org/abs/2403.14064" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and scope compared with the cited primary documentation; local path provides implementation context. No fresh independent kernel replay or experimental replication claimed.

## Self-verification chain / kernel-BF bridge {#self-verification-chain}

<p class="entry-definition">The chain is anchored in <code>PhysProof/Foundations/Metatheory/Soundness.lean</code>, and its honest status matters. The capstone <code>self_verification_chain</code> carries a deliberate <code>sorry</code>, reopened in session 647 because its prior sorry-free form was a trivially-witnessed halting existential (it proved a register machine <em>halts</em>, not that it computes the same result as the checker). The two <code>*_simulable</code> theorems are genuinely proved but <strong>weak</strong>: halting-only, with names that overstate what is shown — the in-file docstrings spell out the gap. The honest open marker is precisely the missing step of encoding the kernel's full behaviour as a register machine. Related: <a href="#lean4lean-typechecker">Lean4Lean checker</a>, <a href="#godel-encoding-vexpr">Gödel encoding (VExpr)</a>, <a href="#bootstrap">bootstrap</a>, <a href="#brainfuck">Brainfuck</a>.</p>
<!--P:self-verification-chain--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 14 a26 26 0 1 1 -18 7" stroke="currentColor"></path><path d="M22 21 l-6 -2 l3 7" fill="none" stroke="currentColor"></path><rect height="16" rx="2" stroke="var(--accent2)" width="20" x="30" y="32"></rect><path d="M35 40 h10" stroke="var(--fg-dim)"></path><path d="M52 56 l4 4 l6 -8" stroke="var(--warn)" stroke-width="1.6"></path></svg></div><p class="plain-text">Picture a video camera filming the very monitor that displays its own feed — the loop closes without the camera ever assuming the picture is true; it just shows that the picture can be exhibited. The <strong>self-verification chain</strong> asks whether the Lean kernel, run as a humble register machine compiled down to Brainfuck, could in principle simulate the checker that validates PhysProof. The honest catch: the capstone carries a deliberate <code>sorry</code> reopened in session 647, because the earlier sorry-free version only proved a machine <em>halts</em>, not that it <strong>computes the same answer</strong> as the checker. The open marker is exactly the missing piece — encoding the kernel's full behaviour, not just its termination, as a register machine.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Computable real (Cauchy sequence + modulus) {#computable-real}

<p class="entry-definition">A computable real has an effective rational approximation procedure with a computable error bound or modulus, allowing any requested precision.</p>
<p class="entry-scope">A record containing an arbitrary function ℕ→ℚ and a convergence proof does not alone establish that function’s computability. The implementation must distinguish executable constructions from classical existence or arbitrary supplied approximation data.</p>

<p>Source: <code>PhysProof/Foundations/ComputableAnalysis/ComputableReal.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Certified approximation {#certified-approximation}

<p class="entry-definition">A certified approximation bundles a rational approximation, an error radius and a proof that a specified true value lies within that radius.</p>
<p class="entry-scope">A certificate can propagate analytic approximation error. Measurement uncertainty is empirical input of a different kind, and not every TestablePrediction instance is derived through this structure.</p>

<p>Source: <code>PhysProof/Foundations/ComputableAnalysis/CertifiedApproximation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Prediction equivalence (every prediction is computable) {#prediction-equivalence}

<p class="entry-definition">Prediction equivalence is the project’s program of relating specified physical-prediction models to effective approximations with certified error.</p>
<p class="entry-scope">A checked theorem proves its precise predicate under its supplied structures; its title does not establish that every physically measurable quantity is computable to arbitrary precision. Inspect effectiveness assumptions and remaining eigenvalue-agreement bridges separately.</p>

<p>Source: <code>PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Universal approximation theorem (Cybenko / ReLU MLP) {#universal-approximation}

<p class="entry-definition">Universal approximation theorems show that specified neural-network families can uniformly approximate continuous functions on compact domains to arbitrary positive accuracy.</p>
<p class="entry-scope">The activation, domain and architecture assumptions matter. Existence of approximating weights does not give an efficient training algorithm, generalization guarantee or accurate prediction of an unmodeled physical system.</p>

<p>Source: <code>PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Information medium / copyability divide {#information-medium}

<p class="entry-definition">This is the constructor-theory framing: a medium is defined by which transformations (relabel, copy, distinguish) are physically possible on it. In <code>PhysProof/Foundations/ConstructorTheory/InformationMedium.lean</code>, <code>information_medium_classical_copyable</code> is proved, and <code>quantum_no_cloning_from_constructors</code> together with <code>finiteSpectrum_is_classical_info</code> carry <code>assert_no_sorry</code> regression guards (the <code>sorry</code> word-hits a grep finds all sit in docstrings/banners, not in proof terms). The copyability divide is what lets a finite-spectrum observable behave as classical bits that a <a href="#brainfuck">Brainfuck</a> tape can hold — the bridge to the <a href="#bf-gap-detector">BF gap detector</a>. Related: <a href="#constructor-theory">constructor theory</a>, <a href="#spectral-gap-undecidability">spectral-gap undecidability</a>, <a href="#qubit">qubit</a>.</p>
<!--P:information-medium--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="22" rx="2" stroke="var(--ok)" width="22" x="10" y="24"></rect><rect height="14" rx="2" stroke="var(--ok)" width="22" x="10" y="50"></rect><path d="M21 36 L21 50" stroke="var(--ok)" stroke-width="1.4"></path><path d="M17 47 L21 50 L25 47" stroke="var(--ok)" stroke-width="1.4"></path><circle cx="58" cy="32" r="13" stroke="var(--bad)"></circle><path d="M48 50 L68 64" stroke="var(--bad)" stroke-width="2.4"></path><path d="M68 50 L48 64" stroke="var(--bad)" stroke-width="2.4"></path></svg></div><p class="plain-text">Think of two kinds of message board: a chalk slate, where you can read a mark, copy it onto another slate, and tell symbols apart at will, versus a soap bubble whose exact shimmer you can never duplicate without popping it. A <strong>medium</strong> is defined by which moves — relabel, copy, distinguish — physics actually permits on it. Classical information lives on the slate: freely copyable and therefore distinguishable; quantum information lives on the bubble, where the <strong>no-cloning theorem</strong> forbids a universal copier. PhysProof's point is that a finite-spectrum observable falls on the classical side, so its outcomes can sit on a Brainfuck tape as honest bits.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Mutual information {#mutual-information}

<p class="entry-definition">Mutual information measures the dependence between two systems: I(A:B)=S(A)+S(B)−S(AB), with Shannon entropy classically and von Neumann entropy for quantum states.</p>
<p class="entry-scope">Its definition requires a specified joint state or distribution and, beyond finite dimensions, care about infinite entropies. A fragment-information profile or abstract oracle must not be mistaken for a constructed physical environment.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/Redundancy.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Soundness vs completeness (of detectors) {#soundness-completeness}

<p class="entry-definition">A detector is sound if every reported positive is correct and complete if it finds every true positive within its stated domain. A formal logic uses analogous notions relative to a specified semantics.</p>
<p class="entry-scope">Prioritizing soundness reduces false alarms but can miss defects. PhysProof’s static heuristics and finite mutation tests do not establish universal soundness or completeness; an all-clear result is limited to what they check.</p>

<p>Source: <code>scripts/test-honesty-detectors.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Church-Turing-Deutsch principle {#church-turing-deutsch}

<p class="entry-definition">The Church–Turing–Deutsch principle concerns universal simulation of physical processes under a specified notion of simulation and precision. It goes beyond the mathematical Church–Turing thesis.</p>
<p class="entry-scope">An injection of a countable state carrier into ℕ is a set-theoretic encoding result. It need not be effective and does not establish computable dynamics or a faithful physical simulator.</p>

<p>Source: <code>PhysProof/Wheeler/Simulation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Matrioshka brain / Dyson sphere {#matrioshka-brain}

<p class="entry-definition">A Matrioshka brain is a speculative nested-shell computing system around a star, with outer stages using energy and waste heat at lower temperatures.</p>
<p class="entry-scope">Thermal erasure of unbiased bits motivates a kBT ln 2 limit under the usual assumptions. Energy transport, entropy disposal, geometry and speed impose further constraints; the concept is not a demonstrated technology.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Reservoir computing {#reservoir-computing}

<p class="entry-definition">Reservoir computing uses a dynamical system to transform input history into features, often training only a simple readout while keeping the reservoir fixed.</p>
<p class="entry-scope">Reservoirs need not be random, and stability, fading memory and approximation properties require hypotheses. A generic complicated physical medium is not automatically a useful universal computer or accurate predictor.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## reversible computation (Bennett) {#reversible-computation}

<p class="entry-definition">A reversible computation uses injective or bijective state transformations so preceding states can be recovered. Bennett’s simulation method retains sufficient history to reverse a computation.</p>
<p class="entry-scope">Logical reversibility avoids the universal erasure cost for forgotten information, but does not guarantee zero physical dissipation or unlimited speed. PhysProof’s combinatorial gates and weak existential packaging must be distinguished from a full reversible-machine simulation.</p>

<p>Source: <code>PhysProof/Foundations/ReversibleComputation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## graph: vertices, edges, degree, adjacency {#graph-basics}

<p class="entry-definition">A graph consists of vertices and edges. For a finite simple undirected graph, the adjacency matrix is symmetric with zero diagonal, and its row sums give vertex degrees.</p>
<p class="entry-scope">Directed dependency graphs and their undirected projections are different objects. PhysProof’s curated module graph, actual import graph and compiler reference graph must be distinguished before interpreting a metric.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## connected components / connectivity {#connectivity}

<p class="entry-definition">Vertices belong to one connected component when a path joins them. For a finite undirected graph, the multiplicity of zero in its Laplacian spectrum equals the number of connected components.</p>
<p class="entry-scope">For at least two vertices, λ₂ denotes the second eigenvalue including multiplicity: it is positive exactly for a connected graph. Removing zero eigenvalues before selecting a value instead computes the first positive eigenvalue.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Curry–Howard correspondence {#curry-howard}

<p class="entry-definition">Curry–Howard relates propositions to types and proofs to terms: an implication is represented by a function taking proofs of its premise to proofs of its conclusion.</p>
<p class="entry-scope">Lean checks a proof term’s type under its environment. This is not the same operation as running all compiled program code, and admitted axioms such as sorryAx remain visible assumptions.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Laplacian {#laplacian}

<p class="entry-definition">For a simple undirected graph, the combinatorial Laplacian is L=D−A, with adjacency matrix A and diagonal degree matrix D. Its zero-eigenvalue multiplicity is the number of connected components.</p>
<p class="entry-scope">For a connected graph with at least two vertices λ₂ is the smallest positive eigenvalue. If the graph is disconnected λ₂ can be zero, so it is not always the smallest nonzero value.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## density matrix {#density-matrix}

<p class="entry-definition">A density matrix is a positive-semidefinite matrix of trace one representing a quantum state. It includes coherence through off-diagonal entries, not only classical outcome probabilities.</p>
<p class="entry-scope">For a nonempty-edge undirected graph, L/tr(L) is mathematically a density matrix. This normalization requires nonzero trace and does not establish that the source graph is a physical quantum system.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## von Neumann entropy {#vn-entropy}

<p class="entry-definition">Von Neumann entropy is −tr(ρ log ρ), equivalently Shannon entropy of the density operator’s eigenvalues, with the logarithm base specifying bits or nats.</p>
<p class="entry-scope">For a normalized graph Laplacian it describes a chosen spectral distribution. High entropy does not by itself prove robustness, independent verification or absence of cut vertices.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## quantum Darwinism {#quantum-darwinism}

<p class="entry-definition">Quantum Darwinism studies how information about selected system observables becomes available in multiple environment fragments. Its redundancy measures refer to specified states, partitions and information thresholds.</p>
<p class="entry-scope">Counting a proof’s dependent modules is a graph statistic. It does not construct quantum environment records, demonstrate independent verification or make a mathematical statement objectively true.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/Redundancy.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## objectivity bound {#objectivity-bound}

<p class="entry-definition">The objectivity-bound family combines a specified fragment-redundancy condition with an explicit information-capacity bound to constrain how many qualifying records fit in a model.</p>
<p class="entry-scope">The capacity coupling and entropy inequalities are premises of the composition. A bound on modeled records does not turn repeated statements into independent evidence or certify real observers and geometry.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## redundancy R {#redundancy}

<p class="entry-definition">Quantum-Darwinist redundancy counts how many suitably disjoint environment fragments each meet a specified information threshold about a system. A graph can separately count distinct dependents of a node.</p>
<p class="entry-scope">The dashboard’s dependent count uses curated graph tags. It is not a count of quantum records or independent confirmations; the two meanings must remain distinct.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Cheeger inequality {#cheeger}

<p class="entry-definition">For a suitable finite undirected graph, conductance h and the normalized-Laplacian second eigenvalue satisfy λ₂/2≤h≤√(2λ₂). This relates edge bottlenecks to spectral connectivity.</p>
<p class="entry-scope">The normalization and definition of h matter; unnormalized Laplacians have different constants. The inequality does not certify proof quality or say that every graph with a cut vertex has a tiny eigenvalue.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## DAG (dependency graph) {#dependency-dag}

<p class="entry-definition">A directed acyclic graph has no directed cycle and admits a topological ordering. Dependency graphs represent which items depend on which others.</p>
<p class="entry-scope">PhysProof has different graph layers: curated module relationships, compiler reference edges in the Atlas, and full proof-term axiom closure. They answer different questions; a curated edge is not kernel dependency evidence.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## algebraic connectivity (Fiedler value) {#algebraic-connectivity}

<p class="entry-definition">For an undirected graph with at least two vertices, algebraic connectivity is the second-smallest eigenvalue of the combinatorial Laplacian. It is positive exactly when that graph is connected.</p>
<p class="entry-scope">A directed dependency graph must first be transformed as specified by its metric producer. A small value does not identify a cut vertex, and a cut vertex need not give a small value.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## graph energy $E(G)$ {#graph-energy}

<p class="entry-definition">The <strong>graph energy</strong> is $E(G) = \sum_i |\mu_i|$, the sum of the absolute values of the eigenvalues $\mu_i$ of the adjacency matrix $A$. It originated in Hückel molecular-orbital theory (the adjacency eigenvalues are the orbital energies of a conjugated hydrocarbon). Unlike the <a href="#algebraic-connectivity">algebraic connectivity</a> $\lambda_2$, which reads the <a href="#laplacian">Laplacian</a> spectrum near its bottom, graph energy aggregates the <em>whole</em> adjacency spectrum into a coarse complexity score. PhysProof tracks $E(G)$ for its dependency DAG as a dashboard metric; it is a script-computed graph statistic, not a Lean theorem.</p>
<!--P:graph-energy--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.4" x1="12" x2="68" y1="66" y2="66"></line><rect fill="currentColor" height="26" stroke="none" width="7" x="16" y="40"></rect><rect fill="var(--accent2)" height="44" stroke="none" width="7" x="28" y="22"></rect><rect fill="currentColor" height="16" stroke="none" width="7" x="40" y="50"></rect><rect fill="var(--accent2)" height="34" stroke="none" width="7" x="52" y="32"></rect><path d="M19 40 Q31 8 45 50 Q53 64 55 32" fill="none" stroke="var(--heading)" stroke-width="1.6"></path></svg></div><p class="plain-text">Strike a drumhead and it rings with a whole spectrum of frequencies; sum up the loudness of every overtone and you get one number describing how richly the drum resonates. <strong>Graph energy</strong> $E(G)$ does the same: it adds the absolute values of all the adjacency-matrix eigenvalues into a single coarse measure of how densely interwoven the graph is. The idea was actually born in chemistry — those same eigenvalues are the molecular-orbital energies of a conjugated hydrocarbon, so $E(G)$ literally estimated a molecule's total $\pi$-electron energy. PhysProof tracks it for the dependency DAG as a script-computed statistic, not a Lean theorem.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## articulation point / cut vertex {#articulation-point}

<p class="entry-definition">An articulation point, or cut vertex, is a vertex whose removal increases the number of connected components of an undirected graph.</p>
<p class="entry-scope">This is a graph property, not a proof-quality verdict. It does not by itself imply a small algebraic connectivity: the Laplacian of a star gives a simple counterexample.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## cross-entropy / KL divergence {#cross-entropy-kl}

<p class="entry-definition">For distributions $p$ (true) and $q$ (model) over an alphabet, the <strong>cross-entropy</strong> is $H(p,q) = -\sum_i p_i \log q_i$ and the <strong>Kullback–Leibler divergence</strong> is $D_{\mathrm{KL}}(p \,\|\, q) = \sum_i p_i \log(p_i / q_i) = H(p,q) - H(p)$, where $H(p)$ is the Shannon <a href="#vn-entropy">entropy</a>. Gibbs' inequality gives $D_{\mathrm{KL}} \ge 0$ with equality iff $p = q$, so $H(p,q) \ge H(p)$ — you cannot beat the true distribution's <a href="#kraft">source-coding</a> limit by modeling it wrong. PhysProof proves the Gibbs core in <code>PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean</code> (verified: zero real <code>sorry</code> tokens and zero <code>axiom</code> declarations — the textual "sorry" matches are a docstring plus the module's <code>assert_no_sorry</code> honesty guards). It is one of the four classical theorems underwriting the compression-intelligence paper.</p>
<!--P:cross-entropy-kl--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="30" rx="3" stroke="var(--fg-dim)" width="52" x="14" y="40"></rect><path d="M14 48 H66" stroke="var(--rule)" stroke-width="1.4"></path><path d="M40 40 V32 a10 10 0 0 1 20 0" stroke="currentColor"></path><circle cx="50" cy="22" fill="var(--warn)" r="4" stroke="none"></circle><path d="M22 70 V40" stroke="var(--bad)" stroke-width="2.4"></path><path d="M18 56 l4 -4 l4 4" stroke="var(--bad)"></path></svg></div><p class="plain-text">Imagine packing for a city expecting rain when it is actually sunny: you lug an umbrella every day and waste space, because your <strong>code was tuned to the wrong weather</strong>. Cross-entropy is the total baggage bill you pay encoding real events (true distribution $p$) with a code built for your guess (model $q$); KL divergence is the <em>surcharge</em> on top of the unbeatable minimum you would pay with a perfect forecast. <strong>Gibbs' inequality</strong> guarantees this surcharge is never negative and hits zero only when your model exactly matches reality, so you can never come in under the true entropy by guessing wrong. Driving that surcharge toward zero is precisely what training a language model does.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## cascade (unblock ripple) {#cascade}

<p class="entry-definition">A cascade is newly available downstream work after a blocking dependency is resolved. The projected reach of a change can help prioritize work.</p>
<p class="entry-scope">The estimate depends on the recorded graph and on other remaining prerequisites. It is not a theorem that all dependents will immediately close, nor a consequence of a small spectral gap.</p>

<p>Source: <code>scripts/contagion-priority.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## burndown {#burndown}

<p class="entry-definition">A <strong>burndown</strong> chart tracks a remaining-work quantity over time; here the quantity is the count of open sorrys from the <a href="#sorry-db">sorry-db</a>, sampled per <a href="#session">session</a>. PhysProof frames its burndown as a <em>worldline</em> — the trajectory of the work through time — rather than a deadline tool, since a typed sorry is a feature and the count can legitimately rise when new scaffolding is planted ahead of its proofs. New points are appended as sessions close and surfaced alongside the <a href="#live-feed">live feed</a>.</p>
<!--P:burndown--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 14 V66 H70" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M18 22 L30 34 L40 28 L50 46 L62 60" stroke="currentColor"></path><circle cx="18" cy="22" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="30" cy="34" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="40" cy="28" fill="var(--warn)" r="2.6" stroke="none"></circle><circle cx="50" cy="46" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="62" cy="60" fill="var(--ok)" r="2.6" stroke="none"></circle></svg></div><p class="plain-text">Picture a candle marked with hour-lines: as it burns you read off how much wax remains, session by session. The burndown chart is that candle for open <code>sorry</code>s, a plot of how many proofs are still unfinished, sampled each time a session closes. Unlike a deadline tracker it is treated as a <strong>worldline</strong>, the project's life story drawn left to right, so the line is allowed to <em>rise</em> when new scaffolding is planted ahead of its proofs (a typed <code>sorry</code> is a feature, not a failure). Read it as a trajectory toward zero, not a countdown to a due date.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## trust pyramid / paradigm page {#trust-pyramid}

<p class="entry-definition">A trust pyramid is a presentation of different evidence grades: proved statements, conditional results, admitted assumptions and open gaps. Each grade describes what was checked and what remains assumed.</p>
<p class="entry-scope">The former standalone paradigm route is retired. Current proof-kind and axiom displays are the relevant dashboard surfaces; their classifications are audit data rather than a semantic guarantee that every specification is adequate.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## frontier / context (graph lenses) {#frontier-lens}

<p class="entry-definition">The <strong>frontier</strong> and <strong>context</strong> lenses are two of the dashboard <a href="#graph-lenses">graph lenses</a> over the dependency <a href="#dependency-dag">DAG</a>. Frontier filters to incomplete nodes (open / stuck sorrys) together with their adjacent dependencies and dependents, so you see where the proof boundary lies. Context narrows to the one-hop neighborhood of <a href="#attackable-sorry">attackable</a> next steps — the lemmas whose prerequisites are already proved — which is exactly where a <a href="#cascade">cascade</a> can be launched. Both are presentation filters, not changes to the underlying graph.</p>
<!--P:frontier-lens--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="20" cy="20" fill="none" r="4" stroke="var(--fg-dim)"></circle><circle cx="34" cy="30" fill="none" r="4" stroke="var(--fg-dim)"></circle><path d="M24 22 L30 28" stroke="var(--rule)" stroke-width="1.4"></path><circle cx="50" cy="50" fill="none" r="15" stroke="currentColor"></circle><path d="M61 61 L70 70" stroke="currentColor"></path><circle cx="46" cy="46" fill="var(--warn)" r="3" stroke="none"></circle><circle cx="56" cy="52" fill="var(--ok)" r="3" stroke="none"></circle><path d="M48 47 L54 51" stroke="var(--rule)" stroke-width="1.4"></path></svg></div><p class="plain-text">A huge city map is useless when you only need directions for your next two blocks, so you crop it down: one view shows the <strong>edge of explored territory</strong>, another zooms in on just the streets you could walk right now. The frontier lens crops the dependency graph to incomplete nodes, the open and stuck <code>sorry</code>s plus their immediate neighbors, revealing where the proof boundary lies. The context lens narrows further to the <em>one-hop neighborhood of attackable steps</em>: lemmas whose prerequisites are already proved, exactly where a cascade can be lit. Both are just camera crops over the same graph, not edits to it.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## heat / recency (graph color modes) {#graph-color-modes}

<p class="entry-definition">The <strong>heat</strong> and <strong>recency</strong> color modes are alternative node-tint schemes layered on top of the <a href="#graph-lenses">graph lenses</a>. Heat maps a node's downstream fan-out (its dependent count, a degree-based <a href="#spectral-centrality">centrality</a> proxy) to color, highlighting the load-bearing modules whose unblocking would trigger the biggest <a href="#cascade">cascade</a>. Recency maps a node's last-proved timestamp to color, surfacing the fresh edge of progress that the <a href="#frontier-lens">frontier</a> lens isolates. They change appearance only, not the graph itself.</p>
<!--P:graph-color-modes--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="30" cy="30" fill="var(--bad)" opacity="0.5" r="24" stroke="none"></circle><circle cx="30" cy="30" r="24" stroke="var(--bad)"></circle><circle cx="52" cy="50" fill="var(--ok)" opacity="0.4" r="24" stroke="none"></circle><circle cx="52" cy="50" r="24" stroke="var(--ok)"></circle><circle cx="30" cy="30" fill="currentColor" r="4" stroke="none"></circle><circle cx="52" cy="50" fill="currentColor" r="4" stroke="none"></circle></svg></div><p class="plain-text">Imagine the same city map printed twice. On the first copy, each intersection is tinted by how many roads funnel through it, so the choke-points where a closure would snarl the whole city glow hottest — that is <strong>heat</strong> mode, coloring each module by its downstream dependent count. On the second copy, intersections are tinted by when their last traffic light was installed, so the newest construction lights up while old streets fade — that is <strong>recency</strong> mode, coloring by last-proved time. Both are just transparent overlays you slide over the dependency graph: they repaint the nodes but never move a single road.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Proof Atlas (the /atlas view) {#proof-atlas}

<p class="entry-definition">The <strong>Proof Atlas</strong> is the dashboard's declaration-level graph view at <code>/atlas</code>: every module and every declaration of the Lean source, laid out on a polar map whose radius is <a href="#dependency-depth">dependency depth</a> above the <a href="#bedrock">bedrock</a> and whose angle groups declarations into <a href="#atlas-continent">continents</a>. Nodes are coloured by <a href="#proof-kind">proof kind</a> and <a href="#trust-level">trust level</a> — <a href="#kernel-pure">kernel-pure</a> theorems, axiom-carrying ones, open and permanent sorrys, axioms — and sized by <a href="#fan-in">fan-in</a>. Edges are the real dependency references Lean records while compiling (the <code>.ilean</code> reference index), not the curated conceptual edges of the module-level <a href="#dependency-dag">Graph view</a>. It is rendered on the GPU (WebGL2) with three levels of <a href="#semantic-zoom">semantic zoom</a>, and every colour and count in it traces to a field of the published data payload.</p>
<!--P:proof-atlas--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" fill="var(--warn)" r="7" stroke="none"></circle><circle cx="40" cy="40" r="16" stroke="var(--fg-dim)" stroke-width="1"></circle><circle cx="40" cy="40" r="26" stroke="var(--fg-dim)" stroke-width="1"></circle><circle cx="40" cy="40" r="35" stroke="var(--fg-dim)" stroke-width="1"></circle><circle cx="52" cy="28" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="24" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="60" cy="52" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="34" cy="14" fill="var(--bad)" r="2.5" stroke="none"></circle><circle cx="14" cy="30" fill="currentColor" r="2.5" stroke="none"></circle><path d="M52 28 L44 36" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M60 52 L52 28" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M34 14 L52 28" stroke="var(--fg-dim)" stroke-width="1.2"></path></svg></div><p class="plain-text">Picture the whole library as a <strong>sun</strong>: the bright core is the mathematics the project takes as given (Mathlib and Lean's core), and every dot outside it is one PhysProof statement — a definition, a theorem, an axiom, a gap. The farther a dot sits from the centre, the more steps of reasoning stand between it and that core; the colour says how honestly it was earned. Zoom in and the sun resolves into continents, then chapters (Lean files), then single statements you can click. — Where the picture breaks: distance counts <em>steps</em>, not difficulty, and the threads show what a proof <em>mentions</em>, not every fact the checker used.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## bedrock (Mathlib and Lean core) {#bedrock}

<p class="entry-definition">The <strong>bedrock</strong> is the set of external constants (Mathlib, <code>Init</code>, <code>Batteries</code>, <code>Lean</code>, and the QuantumInfo dependency) that PhysProof declarations reference. In the <a href="#proof-atlas">Proof Atlas</a> it forms the core: the most-cited constants become individual <a href="#bedrock-star">star</a> nodes and the remainder are aggregated into namespace "plates" (Mathlib.Data, Mathlib.Analysis, Init, …). A declaration's <a href="#dependency-depth">depth</a> is measured from the bedrock, so a theorem that cites only Mathlib sits at depth zero. Bedrock edges are drawn only on hover or selection — tens of thousands of them converging on one point would be the hairball the view is designed to avoid.</p>
<!--P:bedrock--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M8 58 Q20 50 32 58 T56 58 T80 58" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M8 66 Q20 58 32 66 T56 66 T80 66" stroke="var(--fg-dim)" stroke-width="1.6"></path><rect fill="var(--fg-dim)" height="8" opacity="0.5" stroke="none" width="60" x="10" y="66"></rect><circle cx="26" cy="36" fill="currentColor" r="4" stroke="none"></circle><circle cx="46" cy="24" fill="currentColor" r="4" stroke="none"></circle><circle cx="58" cy="42" fill="var(--warn)" r="4" stroke="none"></circle><path d="M26 40 v16" stroke="var(--accent2)" stroke-width="1.4"></path><path d="M46 28 v28" stroke="var(--accent2)" stroke-width="1.4"></path><path d="M58 46 v10" stroke="var(--accent2)" stroke-width="1.4"></path></svg></div><p class="plain-text">Every building stands on ground it did not pour itself. For PhysProof that ground is <strong>Mathlib</strong> and the Lean core library — the real numbers, continuity, measures, the natural numbers — hundreds of thousands of statements the project uses but does not re-prove. In the Proof Atlas the bedrock is the bright core of the sun; the most-used pieces of it (<code>Real</code>, <code>Complex</code>, inner products) are drawn as named <a href="#bedrock-star">bedrock stars</a>. — Where the picture breaks: "given" does not mean "assumed without proof" — Mathlib is itself checked by the same kernel — it means <em>outside this project's own account</em>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## dependency depth (steps above bedrock) {#dependency-depth}

<p class="entry-definition">Atlas dependency depth is the longest path through its internal reference graph to a declaration with no internal references, after any required cycle condensation. Such a base declaration has depth zero.</p>
<p class="entry-scope">The compiler reference graph can omit facts introduced silently by automation. Its depth is a graph statistic, not proof difficulty, axiom closure or a count of every logical inference.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## fan-in (how much rests on a declaration) {#fan-in}

<p class="entry-definition">The <strong>fan-in</strong> of a declaration is its in-degree in the internal reference graph — the number of PhysProof declarations whose statement or proof mentions it. It sets node size in the <a href="#proof-atlas">Proof Atlas</a> (a logarithmic law, so hubs stay bounded) and ranks which labels are drawn first at each zoom level. Fan-out is the dual: how many declarations this one references. Both are computed from the compiler's <code>.ilean</code> reference index and shipped as fields of the atlas payload.</p>
<!--P:fan-in--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="56" cy="40" fill="var(--warn)" r="6" stroke="none"></circle><circle cx="18" cy="16" fill="currentColor" r="3" stroke="none"></circle><circle cx="14" cy="34" fill="currentColor" r="3" stroke="none"></circle><circle cx="16" cy="52" fill="currentColor" r="3" stroke="none"></circle><circle cx="24" cy="66" fill="currentColor" r="3" stroke="none"></circle><path d="M21 18 L50 37" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M17 34 L50 39" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M19 51 L50 42" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M27 64 L51 44" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M50 37 l-4 -1 l1 4" stroke="var(--accent2)" stroke-width="1.4"></path></svg></div><p class="plain-text">Some statements are load-bearing walls: many other proofs lean on them. <strong>Fan-in</strong> is that count — how many declarations reference this one directly. In the Proof Atlas it sets the size of a dot, so the biggest dots are the definitions and lemmas the rest of the library is built on. — Where the picture breaks: fan-in measures how <em>much</em> leans on a statement, not how important it is to physics; a convenient helper lemma can outweigh a headline theorem.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## kernel-pure (proved from bedrock alone) {#kernel-pure}

<p class="entry-definition">In PhysProof, kernel-pure means a declaration’s measured axiom closure contains only the accepted Lean axioms, normally propext, Classical.choice and Quot.sound.</p>
<p class="entry-scope">The census is tied to a specific environment and revision. This property does not establish scientific meaning, non-vacuity, empirical accuracy or independent replay; uncensused declarations need their own evidence.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## axiom closure (what a proof ultimately rests on) {#axiom-closure}

<p class="entry-definition">An axiom closure is the set of admitted axioms reached by following a declaration’s proof-term dependencies in a loaded Lean environment. #print axioms exposes this dependency information.</p>
<p class="entry-scope">The result is build-specific and distinct from source patterns, compiler reference graphs and independent replay. It identifies assumptions actually used by that proof term, not which assumptions are mathematically indispensable.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## semantic zoom (continents, chapters, statements) {#semantic-zoom}

<p class="entry-definition"><strong>Semantic zoom</strong> is the rendering rule in the <a href="#proof-atlas">Proof Atlas</a> whereby what is drawn and labelled changes with the camera scale in three bands: continents (region hulls, names, glosses, counts), modules (file labels, all internal edges as faint threads), and declarations (glyphs, names, hover and selection). Band thresholds are in screen pixels per world unit with hysteresis so labels do not flicker; label placement uses a screen-space grid ranked by <a href="#fan-in">fan-in</a>, milestones and open gaps, and never draws text smaller than the mobile-legibility floor.</p>
<!--P:semantic-zoom--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="26" rx="3" stroke="var(--fg-dim)" stroke-width="1.4" width="26" x="10" y="10"></rect><circle cx="23" cy="23" fill="var(--accent2)" opacity="0.5" r="7" stroke="none"></circle><rect height="26" rx="3" stroke="var(--fg-dim)" stroke-width="1.4" width="26" x="44" y="10"></rect><circle cx="52" cy="18" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="62" cy="22" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="56" cy="30" fill="currentColor" r="2.5" stroke="none"></circle><rect height="26" rx="3" stroke="var(--fg-dim)" stroke-width="1.4" width="26" x="27" y="44"></rect><circle cx="40" cy="57" fill="var(--warn)" r="4" stroke="none"></circle><path d="M40 47 v4 M40 63 v4 M30 57 h4 M46 57 h4" stroke="var(--warn)" stroke-width="1.2"></path><path d="M36 30 L44 22" stroke="var(--rule)" stroke-width="1"></path><path d="M50 40 L44 48" stroke="var(--rule)" stroke-width="1"></path></svg></div><p class="plain-text">A paper map shows countries when you stand back, towns when you lean in, and street names only when your nose is on the page. The Proof Atlas does the same: zoomed out you see a dozen named <a href="#atlas-continent">continents</a>; closer, the individual Lean files as labelled chapters; closer still, every single statement with its name and shape. Nothing is hidden — the amount of ink simply matches how much you can read. — Where the picture breaks: the levels are chosen by screen scale, not by any mathematical hierarchy; the same statement can be a "town" on a phone and a "street" on a monitor.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## atlas continent (plain-language region) {#atlas-continent}

<p class="entry-definition">A <strong>continent</strong> is one of the curated regions of the <a href="#proof-atlas">Proof Atlas</a>, defined in <code>scripts/atlas-regions.json</code> as an ordered list of the fine-grained clusters that the dashboard's path rules assign to every Lean file (the same rules behind the Cluster lens of the Graph view). Every cluster belongs to exactly one continent and the build fails otherwise; the atlas audit (<code>make graph-audit</code>) re-checks this every session. Angular share around the sun is proportional to the square root of a continent's declaration count so that small regions stay legible; each continent carries a one-line gloss and live counts (declarations, share <a href="#kernel-pure">kernel-pure</a>) taken from the data.</p>
<!--P:atlas-continent--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 40 a26 26 0 0 1 26 -26 L40 40 Z" fill="var(--accent2)" opacity="0.35" stroke="none"></path><path d="M40 14 a26 26 0 0 1 24 16 L40 40 Z" fill="var(--ok)" opacity="0.35" stroke="none"></path><path d="M64 30 a26 26 0 0 1 -6 30 L40 40 Z" fill="var(--warn)" opacity="0.35" stroke="none"></path><path d="M58 60 a26 26 0 0 1 -34 2 L40 40 Z" fill="var(--fg-dim)" opacity="0.35" stroke="none"></path><path d="M24 62 a26 26 0 0 1 -10 -22 L40 40 Z" fill="var(--bad)" opacity="0.25" stroke="none"></path><circle cx="40" cy="40" r="26" stroke="var(--fg-dim)" stroke-width="1.2"></circle><circle cx="40" cy="40" fill="currentColor" r="6" stroke="none"></circle></svg></div><p class="plain-text">The sun of the Proof Atlas is sliced into wedges with plain names — Unbounded Operators, Quantum Field Theory, The Summits, Computation and It from Bit, Awareness and Metatheory, and so on. Each wedge is a <strong>continent</strong>: a curated grouping of the Lean files that belong to the same physics or the same idea. — Where the picture breaks: continents are an editorial map, drawn from where files live and what they are about; the dependency threads freely cross their borders, because the mathematics does not respect them.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## proof lineage (the ancestry cone) {#proof-lineage}

<p class="entry-definition">The <strong>proof lineage</strong> of a declaration is its ancestry cone in the internal reference graph — the set of declarations reachable by following dependency edges toward the <a href="#bedrock">bedrock</a>. The <a href="#proof-atlas">Proof Atlas</a> computes it client-side by breadth-first search over the compressed edge list, writes it into a GPU highlight mask, and animates one wavefront per <a href="#dependency-depth">depth</a> level; under reduced-motion the cone lights instantly and the panel states the counts. The descendants cone (everything that would be affected if the declaration changed) uses the reverse edge list. Both are the same walk the module-level <a href="#contagion">contagion</a> tooling performs, at declaration granularity.</p>
<!--P:proof-lineage--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="14" fill="var(--warn)" r="5" stroke="none"></circle><path d="M40 19 L28 32 M40 19 L52 32 M28 32 L20 46 M28 32 L36 46 M52 32 L44 46 M52 32 L60 46 M20 46 L16 60 M36 46 L34 60 M44 46 L46 60 M60 46 L64 60" stroke="var(--accent2)" stroke-width="1.6"></path><circle cx="28" cy="32" fill="currentColor" r="3" stroke="none"></circle><circle cx="52" cy="32" fill="currentColor" r="3" stroke="none"></circle><circle cx="20" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="36" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="44" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="60" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><path d="M10 64 h60" stroke="var(--fg-dim)" stroke-width="1.6"></path></svg></div><p class="plain-text">Click any theorem in the Proof Atlas and its whole family tree lights up: the statements it uses, the statements <em>those</em> use, all the way down to the <a href="#bedrock">bedrock</a>, with a pulse of light travelling inward along the threads. That lit cone is the theorem's <strong>lineage</strong> — what it rests on. The reverse cone (what rests on it) is one keystroke away. — Where the picture breaks: the cone follows what proofs <em>mention</em>; a fact used silently by automation is not drawn, so the true foundation can be wider than the lit one.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## bedrock star (a named Mathlib constant) {#bedrock-star}

<p class="entry-definition">A <strong>bedrock star</strong> is one of the top-K external constants by usage count across all PhysProof declarations (K is set in <code>scripts/atlas-regions.json</code>); the long tail of Mathlib is aggregated into namespace plates on the ring around the core. Each star sits at the usage-weighted circular mean of the angles of the declarations that cite it, at a radius that shrinks toward the exact centre as its usage spreads across continents — so ubiquitous constants like <code>Real</code> sit dead centre and specialised ones face their users. Star edges live in their own compressed list and are drawn only for the hovered or selected node.</p>
<!--P:bedrock-star--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 14 L44 34 L64 40 L44 46 L40 66 L36 46 L16 40 L36 34 Z" fill="currentColor" opacity="0.9" stroke="none"></path><path d="M40 8 v6 M40 66 v6 M8 40 h6 M66 40 h6" stroke="var(--fg-dim)" stroke-width="1"></path><circle cx="40" cy="40" fill="var(--warn)" r="3" stroke="none"></circle></svg></div><p class="plain-text">A few pieces of the <a href="#bedrock">bedrock</a> are used so constantly — the real numbers, the complex numbers, finite index types, inner products — that the atlas draws them as their own bright <strong>stars</strong> at the centre of the sun. Hover one and everything in the library that leans on it lights up. — Where the picture breaks: a star's size reflects how often the project <em>writes</em> the name, which favours ubiquitous types over deep theorems used once.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## time-lapse (the atlas over sessions) {#time-lapse}

<p class="entry-definition">The <strong>time-lapse</strong> is the <a href="#proof-atlas">Proof Atlas</a> session scrubber. Each declaration carries a birth session (the session of the first git commit that added its file, from an oldest-first history walk) and, if it ever carried a sorry, the session in which the last recorded attempt succeeded (from the <a href="#sorry-db">sorry-db</a> attempt history). The renderer hides declarations born after the selected session and shows still-open ones as embers, all as GPU uniforms — no data is refetched. The caption states the granularity honestly: files appear at their first commit; statements share their file's birth.</p>
<!--P:time-lapse--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="42" r="26" stroke="var(--fg-dim)" stroke-width="1.4"></circle><path d="M40 42 V22" stroke="currentColor" stroke-width="2"></path><path d="M40 42 L54 50" stroke="currentColor" stroke-width="2"></path><circle cx="40" cy="42" fill="currentColor" r="2.5" stroke="none"></circle><path d="M12 72 h56" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M12 72 h30" stroke="var(--accent2)" stroke-width="3"></path><circle cx="42" cy="72" fill="var(--accent2)" r="3.5" stroke="none"></circle><path d="M28 12 a26 26 0 0 1 24 0" stroke="var(--warn)" stroke-width="1.6"></path><path d="M52 12 l-4 -3 l4 -3" fill="none" stroke="var(--warn)" stroke-width="1.6"></path></svg></div><p class="plain-text">Drag the session slider at the bottom of the Proof Atlas back to the beginning and the sun shrinks to almost nothing; play it forward and the library grows outward from the core, one session at a time, with red embers flaring where gaps were open and turning to light in the session they were closed. — Where the picture breaks: a statement inherits the birthday of its <em>file</em> (the first commit that created it), so a file rewritten many times shows all its statements appearing at once.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## the Book (atlas companion) {#atlas-book}

<p class="entry-definition">Opened with the Book button on <a href="/atlas">the atlas</a>, <code>?book=1</code>, or the <kbd>B</kbd> key. The scroll-link is bidirectional and deliberately asymmetric in weight: scrolling the Book <em>peeks</em> the camera at the continent being read (a flight and a highlight — no selection, no history entry), while selecting anything on the map does a full reveal in the Book. Chapter introductions and module descriptions ride in the atlas manifest; landmark statement texts are fetched from the region’s detail shard the first time its chapter is opened; the named pathways (the graph view’s curated arcs) appear as routes that can be drawn directly onto the drawing as numbered file-to-file walks. This is the document half of the Lean-blueprint tradition’s pair — graph and book — rendered into one viewport instead of two pages.</p>
<!--P:atlas-book--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 18 C34 14 24 13 16 15 v46 c8 -2 18 -1 24 3 c6 -4 16 -5 24 -3 v-46 c-8 -2 -18 -1 -24 3 z" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M40 18 v46" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M22 26 h12 M22 33 h12 M22 40 h12 M22 47 h8" stroke="currentColor" stroke-width="1.4"></path><circle cx="54" cy="32" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="62" cy="40" fill="currentColor" r="2" stroke="none"></circle><circle cx="50" cy="44" fill="currentColor" r="2" stroke="none"></circle><path d="M54 32 L62 40 M54 32 L50 44" stroke="var(--fg-dim)" stroke-width="1"></path></svg></div><p class="plain-text">A museum guidebook wired to the building: turn to a chapter and the right room lights up and the camera walks you there; walk to a room on the map and the book turns to its page. The <strong>Book</strong> is the Proof Atlas read as a document — one chapter per continent, each with an authored introduction, a live schedule table of its files, their descriptions and literature references, and the most leaned-on statements quoted in full. — Where the picture breaks: a guidebook describes a finished building; this one re-derives its tables from the live proof state, so the text can change under you between visits.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## guided tours (atlas) {#atlas-tours}

<p class="entry-definition">Started from a route row in <a href="#atlas-book">the Book</a>, or by URL (<code>?tour=&lt;route-id&gt;</code>, with <code>&amp;stop=&lt;n&gt;</code> for a shareable mid-tour address). Each stop is one step of the pathway’s proof-chain arc — its label and narration ship in the atlas manifest, extracted at build time from the same records the graph view’s pathways come from — and consecutive stops can share a file, in which case the camera holds and only the story advances. The player is deliberately user-paced: no autoplay, every advance announced to screen readers.</p>
<!--P:atlas-tours--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 62 C24 50 20 38 32 32 C44 26 52 30 64 18" stroke="var(--fg-dim)" stroke-dasharray="4 3" stroke-width="1.6"></path><circle cx="14" cy="62" r="5" stroke="currentColor"></circle><circle cx="32" cy="32" r="8" stroke="currentColor" stroke-width="2.4"></circle><circle cx="32" cy="32" opacity="0.5" r="12" stroke="currentColor" stroke-width="1"></circle><circle cx="64" cy="18" r="5" stroke="var(--fg-dim)"></circle><path d="M30 32 h4 M32 30 v4" stroke="currentColor" stroke-width="1.4"></path></svg></div><p class="plain-text">A walking tour of the proof: pick a route and the atlas walks you along it one stop at a time — the camera frames each file, a card tells you what this stop is and why it matters, and the numbered way-marker you are standing on grows a halo. Arrow keys step forward and back; Escape hands the map back. — Where the picture breaks: a city tour guide improvises; this one reads fixed narration compiled from the proof-chain records, so it will not answer follow-up questions.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## frontier (ready to be closed) {#atlas-frontier}

<p class="entry-definition">The Atlas frontier selects declarations whose recorded status is not kernel-pure while their recorded direct dependencies are. It is a planning filter over the available graph and census.</p>
<p class="entry-scope">A missing dependency, a false or weak statement, or difficult new mathematics can still prevent closure. The filter does not prove that a declaration can be completed today.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## blueprint stage {#blueprint-stage}

<p class="entry-definition">Toggled with the Stage button on <a href="/atlas">the atlas</a> or <code>?stage=blueprint</code> in the URL. The stage swaps only the token palette and the drafting chrome — every colour still traces to the same <a href="#proof-kind">honest-count</a> and <a href="#trust-level">trust</a> data, and the "DO NOT SCALE AREA" stamp carries the same caveat in both stages: density is layout, not evidence. The drawing number in the title block is the content hash of the published atlas payload, so two people looking at the same DWG number are looking at the same proof state.</p>
<!--P:blueprint-stage--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="60" rx="2" stroke="var(--fg-dim)" stroke-width="1.2" width="60" x="10" y="10"></rect><path d="M10 26 h60 M10 42 h60 M10 58 h60 M26 10 v60 M42 10 v60 M58 10 v60" opacity="0.5" stroke="var(--fg-dim)" stroke-width="0.5"></path><circle cx="40" cy="40" r="16" stroke="currentColor" stroke-width="1.6"></circle><circle cx="40" cy="40" fill="currentColor" r="4" stroke="none"></circle><path d="M40 24 v-6 M62 40 h6" stroke="currentColor" stroke-width="1.2"></path><rect height="8" stroke="currentColor" stroke-width="1.2" width="20" x="46" y="60"></rect></svg></div><p class="plain-text">The Proof Atlas has two looks: the default <strong>galaxy</strong> (dark, glowing — the awe stage) and the <strong>blueprint stage</strong> — Prussian-blue ground, pale linework, a faint drafting grid, and the conventions of an engineering drawing: a title block with the drawing number and live scale, numbered general notes, a revision table of recent sessions, dimension lines on the depth rings, and lettered detail callouts. Same data, same map; the blueprint is the reading stage. — Where the picture breaks: a real blueprint is frozen at issue; this one re-derives from the live proof state on every build.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## empirical lens (atlas) {#empirical-lens}

<p class="entry-definition">Toggled from the Lens menu on <a href="/atlas">the atlas</a> or with <code>?lens=empirical</code>; offered only when the published atlas carries the empirical layer (an older payload coerces the lens back to honesty with a status line). The ramp is the discrimination class of the statement’s scored containment claim as computed by <code>scripts/detect-empirical-slack.py</code> — the <em>approach margin</em>, in decades of room between the measurement and the nearest bound endpoint — joined to declarations by line-in-range at build time; the by-construction classes (self-banded, zero-width, definitional) never sit on the ramp. Verdict colours ride only beside a <a href="#band-dot">band-dot</a> mark and a word, never alone. Under this lens the legend swaps its honesty group for an accuracy group, and the title block’s <code>SHEET</code> row reads <code>EMPIRICAL</code>. The default lens stays honesty: the experimental layer is primary through the always-on marks, the continent stat lines, the <code>MARGIN</code> row and the Book’s validation ledger, one click from this colouring.</p>
<!--P:empirical-lens--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="40" fill="currentColor" r="9" stroke="none"></circle><circle cx="46" cy="40" fill="currentColor" opacity="0.6" r="9" stroke="none"></circle><circle cx="68" cy="40" fill="currentColor" opacity="0.3" r="7" stroke="none"></circle><path d="M10 62 h60" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M14 58 v8 M40 58 v8 M66 58 v8" stroke="var(--fg-dim)" stroke-width="1"></path><text fill="currentColor" font-size="9" stroke="none" x="10" y="18">tight</text><text fill="currentColor" font-size="9" opacity="0.5" stroke="none" x="52" y="18">room</text></svg></div><p class="plain-text">Think of every validation statement as an arrow shot at a cited measurement. The <strong>empirical lens</strong> recolours the Proof Atlas by how big the target was: one sea-green, <strong>bright</strong> where the target was small and the arrow could have missed (the test could genuinely have failed), <strong>dim</strong> where the target was a barn door (decades of room), grey-green where the statement could not have missed by construction. Purple marks a claim proved <em>outside</em> a band, red the project’s own prediction proved outside its band, grey a planted error the check caught; cyan reticles are the data records themselves. — Where the picture breaks: a dim dot passed with room to spare — read the decades, not the tick — and colour never says a datum is right, only how tightly a statement was tested against it.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## band-dot (atlas mark) {#band-dot}

<p class="entry-definition">Drawn by the atlas’s point shader as a cut-out in the glyph fill (so it reads at any fill colour and on both stages), only inside plain discs and squares — every honesty shape (hollow ring, star, notched disc…) outranks it — and only above a few pixels of radius, so the sun stays clean at a distance. The bead sits at the datum’s true position along the declared band, computed at build time from the Lean literal (never from the hand-authored benchmark row); for a proved miss the bead sits on the side the literal lies on. The same mark appears in the inspect header and the legend, drawn by one shared table (<code>markForNode</code>), and the inspect panel’s “Touches the world” section carries the full picture: the exact band, the exact datum with its uncertainty, the verdict word, the approach margin in decades and its class.</p>
<!--P:band-dot--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" fill="currentColor" opacity="0.85" r="26" stroke="none"></circle><path d="M22 40 h36" stroke="var(--bg)" stroke-width="5"></path><circle cx="48" cy="40" fill="var(--bg)" r="6" stroke="none"></circle><rect fill="currentColor" height="20" opacity="0.5" rx="2" stroke="none" width="20" x="12" y="8"></rect><path d="M15 18 h14 M22 11 v14" stroke="var(--bg)" stroke-width="2.5"></path></svg></div><p class="plain-text">The small mark cut out of a dot on the Proof Atlas that says how the statement touches the world. A <strong>band-dot</strong> is a slit with a bead in it: the slit is the band the theorem declared it must land in, the bead is where the cited measurement actually fell — a bead inside the slit is a prediction proved inside its band, a bead beyond a short slit is a claim proved <em>outside</em> one (a falsifier that fired, an honest miss, or a planted error). Its siblings are the <strong>reticle</strong> (a cited datum record) and the <strong>lock</strong>, two slits (a theorem named as a derived cross-reference). — Where the picture breaks: the bead’s position is exact but the slit is not to scale; how much room the band really had is a number in the inspect panel, not a length on the map.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## evidence flood (atlas) {#evidence-flood}

<p class="entry-definition">Implemented as the existing ancestry pulse with a direction sign (<code>u_pulseDir</code>) and the flood colour; the reverse cone comes from the same breadth-first descent the bedrock stars use. While a datum is selected the title block’s <code>MARGIN</code> row becomes <code>REACH</code>. Under a reduced-motion preference the mask lights at once with no wavefront; the animation is ambient — a flood, never a “resolve” — because nothing is being proved by it.</p>
<!--P:evidence-flood--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="currentColor" height="12" stroke="none" width="12" x="34" y="34"></rect><circle cx="40" cy="40" opacity="0.7" r="20" stroke="currentColor"></circle><circle cx="40" cy="40" opacity="0.4" r="30" stroke="currentColor"></circle><circle cx="40" cy="40" opacity="0.15" r="38" stroke="currentColor"></circle><circle cx="60" cy="24" fill="currentColor" opacity="0.8" r="3" stroke="none"></circle><circle cx="18" cy="54" fill="currentColor" opacity="0.6" r="3" stroke="none"></circle><circle cx="66" cy="60" fill="currentColor" opacity="0.4" r="3" stroke="none"></circle></svg></div><p class="plain-text">Drop a stone in a pond and watch the rings spread. Select a cited datum on the Proof Atlas and the same happens <em>outward</em>: a wavefront runs from the measurement through every statement that leans on it, one ring per step of reasoning, and the status line says how many statements in how many files the datum reaches. It is the mirror image of the usual selection pulse, which runs <em>inward</em> from a theorem down to the bedrock it rests on. — Where the picture breaks: “reaches” means a dependency path exists, never that the datum is what those statements are <em>about</em>; a datum mentioned once in a lemma’s working reaches everything downstream of that lemma.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Bekenstein ratio (B) — node metric {#bekenstein-ratio}

<p class="entry-definition">The dashboard’s Bekenstein ratio is a source-size graph heuristic: file size in bits divided by (the recorded incident-edge count plus one) squared.</p>
<p class="entry-scope">Its producer uses curated blockedBy and blocks edges. It is not a physical Bekenstein bound, measured entropy or demonstration of holography.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## node temperature (T) — node metric {#node-temperature}

<p class="entry-definition">Node temperature is the producer’s rate of recorded successful closures per session over its recent-session window, grouped by file.</p>
<p class="entry-scope">It uses done-status entries and success attempt records, not general edit intensity. The name is metaphorical: it is not thermodynamic temperature or a measure of scientific value.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## spectral centrality (ε) — node metric {#spectral-centrality}

<p class="entry-definition">The <strong>spectral centrality</strong> $\varepsilon$ is a per-node dashboard metric expressing a node's connectivity as a multiple of the graph's average. Despite the name, the implemented quantity is a <em>degree-based proxy</em> (edge count versus the mean), not the eigenvector/Katz centrality that "spectral" strictly denotes; it is a script-computed graph statistic among the <a href="#universe-metrics">universe metrics</a>, not a Lean theorem. A high-$\varepsilon$ node is a candidate hub or <a href="#articulation-point">articulation point</a>, and the graph's global connectivity is summarized separately by the <a href="#algebraic-connectivity">algebraic connectivity</a> $\lambda_2$. It complements the per-node <a href="#bekenstein-ratio">Bekenstein ratio</a> $B$.</p>
<!--P:spectral-centrality--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" x1="40" x2="14" y1="40" y2="20"></line><line stroke="var(--fg-dim)" x1="40" x2="66" y1="40" y2="18"></line><line stroke="var(--fg-dim)" x1="40" x2="16" y1="40" y2="54"></line><line stroke="var(--fg-dim)" x1="40" x2="40" y1="40" y2="14"></line><line stroke="var(--fg-dim)" x1="40" x2="64" y1="40" y2="58"></line><line stroke="var(--fg-dim)" x1="40" x2="30" y1="40" y2="68"></line><circle cx="14" cy="20" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="66" cy="18" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="16" cy="54" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="40" cy="14" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="64" cy="58" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="30" cy="68" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="40" cy="40" fill="var(--heading)" r="7" stroke="var(--heading)"></circle></svg></div><p class="plain-text">Picture an airport map where each city is a dot and each flight a line: a major hub like a capital airport sprouts dozens of routes, while a tiny regional strip has just one. <strong>Spectral centrality</strong> <code>ε</code> scores a node by how many edges it has compared to the average dot, so an <code>ε</code> of about <strong>2×</strong> means a city with roughly twice the usual number of connections — a likely hub or a bridge you'd hate to lose. Despite the fancy name, the dashboard computes plain edge count against the mean, not the true eigenvector centrality the word usually implies. Nodes near <code>1×</code> are ordinary towns; the small ones are quiet leaves out at the rim.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Shannon entropy (H) — token metric {#shannon-entropy-tokens}

<p class="entry-definition">Token entropy is Shannon entropy of the empirical token-frequency distribution in a source file, in bits per token.</p>
<p class="entry-scope">It depends on tokenization and ignores long-range order and meaning. It is not a computable substitute for Kolmogorov complexity or a measure of proof correctness.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Kolmogorov density (B/decl) — library metric {#kolmogorov-density}

<p class="entry-definition">The legacy Kolmogorov-density label refers to compressed source bytes per counted declaration. The current dashboard reports gzip compression with the byte counts and aggregation method exposed.</p>
<p class="entry-scope">This is a reproducible compression statistic for a specified input. It is not the uncomputable Kolmogorov complexity K; interpreter, encoding and decompressor overhead would matter even for an upper-bound comparison.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## PDG {#pdg}

<p class="entry-definition">The Particle Data Group publishes evaluated particle properties and reviews in the Review of Particle Physics. A value must be identified by edition, observable, units and uncertainty convention.</p>
<p class="entry-scope">PhysProof encodes selected cited values as input data. A theorem about those literals establishes a formal relation, not that the original experiment or reference was independently verified.</p>

<p>Source: <code>PhysProof/Validation/ParticleZooTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## CODATA {#codata}

<p class="entry-definition">CODATA’s Task Group on Fundamental Constants publishes adjusted values and uncertainties from selected measurement data and consistency analyses. Each adjustment is a versioned scientific product.</p>
<p class="entry-scope">PhysProof encodes particular adjusted values as empirical inputs. Arithmetic relations between editions do not independently validate the adjustment or establish a statistical significance without covariance and uncertainty assumptions.</p>

<p>Source: <code>PhysProof/Validation/FundamentalConstantsTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## arXiv {#arxiv}

<p class="entry-definition">The preprint server at <a href="https://arxiv.org/" rel="noopener" target="_blank">arxiv.org</a>. Many PhysProof validation files cite an arXiv ID directly — e.g., the Cubitt–Pérez-García–Wolf spectral-gap undecidability result at arXiv:1502.04573 — tying the Lean theorem to the original paper's measurement or bound.</p>
<!--P:arxiv--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="38" rx="2" width="52" x="14" y="10"></rect><line stroke="var(--rule)" x1="22" x2="58" y1="20" y2="20"></line><line stroke="var(--rule)" x1="22" x2="58" y1="27" y2="27"></line><line stroke="var(--rule)" x1="22" x2="46" y1="34" y2="34"></line><circle cx="40" cy="8" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M40 11 L40 28" stroke="var(--fg-dim)"></path><path d="M30 60 L50 60" stroke="currentColor"></path><path d="M30 60 L24 70 M50 60 L56 70" stroke="currentColor"></path><circle cx="40" cy="60" fill="var(--ok)" r="2.4" stroke="none"></circle><path d="M40 48 L40 60" stroke="var(--fg-dim)"></path></svg></div><p class="plain-text">Think of <strong>arXiv</strong> as the global bulletin board where physicists pin up their papers the moment they're written, each one stamped with a unique tracking number so anyone can find that exact sheet again. PhysProof uses those numbers as permanent address labels: when a Lean file cites <code>arXiv:1502.04573</code>, it is nailing its theorem directly to the original paper that reported the measurement or bound — here, the Cubitt–Pérez-García–Wolf result that the spectral gap is undecidable. The ID is the thread that ties a formal claim back to its published source.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Measurement (with uncertainty) {#measurement-struct}

<p class="entry-definition">A Measurement records a rational central value and nonnegative uncertainty, physical dimension and citation metadata. Its interval is the encoded closed range [v−u,v+u].</p>
<p class="entry-scope">An uncertainty interval is not automatically guaranteed to contain the true value. Its statistical or systematic interpretation comes from the source; rational literals represent reported numbers, not perfect measurements.</p>

<p>Source: <code>PhysProof/Validation/Measurement.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## consistentWith (interval containment) {#consistent-with}

<p class="entry-definition">Measurement.consistentWith means the entire encoded measurement interval is a subset of a stated bound. For closed intervals, this reduces to comparing the lower and upper endpoints.</p>
<p class="entry-scope">This is the project’s formal containment criterion. It is not the universal definition of statistical agreement and does not certify the measurement, its uncertainty convention or the model’s applicability.</p>

<p>Source: <code>PhysProof/Validation/Consistency.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Falsifier / falsifies {#falsifier}

<p class="entry-definition">A formal falsifier uses modus tollens: from T implying an encoded consistency relation, and failure of that relation, infer not T.</p>
<p class="entry-scope">The result concerns the full premise package T. Applying it to an experiment requires trustworthy measurement provenance, uncertainty interpretation and model applicability; mathematical validity alone does not supply them.</p>

<p>Source: <code>PhysProof/Validation/Falsifiability.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## TestablePrediction (typeclass) {#testable-prediction-class}

<p class="entry-definition">TestablePrediction packages a model bound and an external Measurement for a type. Its isConsistent predicate checks containment of the measurement interval in that bound.</p>
<p class="entry-scope">Generic falsification lemmas concern the encoded implication. They do not certify a citation or measurement, derive the physical law or decide the model’s applicability to the world.</p>

<p>Source: <code>PhysProof/Validation/TestablePrediction.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Validation as proof {#validation-as-proof}

<p class="entry-definition">Validation as proof makes a specific relation between encoded measurements and stated model bounds machine-checkable, with citations and explicit falsification conditions.</p>
<p class="entry-scope">The kernel checks the encoded relation. It does not certify the original measurement, uncertainty model, citation accuracy or applicability of the model to the world. A consistency theorem alone does not derive the physical law being tested.</p>

<p>Source: <code>docs/VALIDATION-AS-PROOF.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Cross-experiment validation {#cross-validation}

<p class="entry-definition">The validation library compares encoded measurements by checking interval overlap, separation and related cross-experiment relations.</p>
<p class="entry-scope">Overlap alone is not independent corroboration, especially if experiments share data or systematics; non-overlap of one-sigma intervals alone is not decisive inconsistency. The relation and uncertainty conventions must be interpreted.</p>

<p>Source: <code>PhysProof/Validation/CrossValidation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Experimental tension (disjoint intervals) {#experimental-tension}

<p class="entry-definition">An experimental tension is a discrepancy between results intended to estimate compatible quantities under stated models. PhysProof can prove that specified encoded intervals are disjoint.</p>
<p class="entry-scope">Disjoint one-sigma intervals do not imply that one measurement is wrong or that new physics is required. Assess significance, correlations, systematics and model dependence separately.</p>

<p>Source: <code>PhysProof/Validation/Consistency.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Empirical pill (the validation scoreboard) {#empirical-pill}

<p class="entry-definition">The empirical pill summarizes the dashboard’s registered benchmark data and formal validation relations, with detail available in the validation view.</p>
<p class="entry-scope">Its totals describe the current registry. Passing interval containment is not automatically one-sigma statistical validation, independent experiment replication or a measure of how much of known physics is proved.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Precision ladder {#precision-ladder}

<p class="entry-definition">A precision ladder compares quoted relative uncertainties, typically σ/|v| on a logarithmic axis, for measurements where that ratio is meaningful.</p>
<p class="entry-scope">Zero central values, upper limits, asymmetric errors, correlated uncertainties and different confidence conventions need separate treatment. Relative uncertainty is not a uniform statistical significance or proof-strength score.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## build-queue {#build-queue}

<p class="entry-definition">The in-house construction backlog (<code>make build-queue</code>) of mathematics PhysProof will build itself, in priority order, per the <a href="#charter">Yang-Mills Construction Charter</a>. It replaces the older "Mathlib-blocked" framing: when a proof needs infrastructure Mathlib lacks, that gap is a build-queue item to construct here, not an upstream dependency to wait on. When the <a href="#attackable-sorry">attackable-sorry</a> pool is dry, build-queue construction is the default work.</p>
<!--P:build-queue--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="18" stroke="var(--ok)" width="22" x="14" y="50"></rect><rect fill="none" height="18" width="22" x="44" y="50"></rect><rect fill="none" height="18" stroke="var(--fg-dim)" width="22" x="24" y="30"></rect><rect fill="none" height="14" stroke="var(--rule)" width="22" x="30" y="12"></rect><path d="M70 30 l6 6 -6 6" stroke="var(--accent2)"></path><line stroke="var(--accent2)" x1="58" x2="75" y1="36" y2="36"></line></svg></div><p class="plain-text">Think of a master carpenter who refuses to wait for a hardware store to stock the special joint she needs — she keeps a <strong>shop backlog</strong> of parts to fabricate herself, in priority order, and turns to it whenever the main job is blocked. That backlog is the build-queue: the list of mathematical infrastructure PhysProof will construct in-house rather than treating as an outside dependency. The key reframing is that a missing Mathlib result is not a wall to wait behind but the <strong>next item to build</strong>. When there are no ready-to-attack open proofs left, working down this queue is the default job — the shop never idles waiting on a supplier.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Yang-Mills Construction Charter {#charter}

<p class="entry-definition">The session-397 commitment (<code>docs/YANG-MILLS-CONSTRUCTION.md</code>) that PhysProof builds <em>every</em> layer of constructive 4-D QFT mathematics in-house — a 15-layer stack, ~100k LOC aggregate — regardless of Mathlib status. Mathlib is a peer, not an upstream; "the Clay Prize has no Mathlib clause." Read it before classifying any sorry as "Mathlib-blocked": on the YM road there are no Mathlib blockers, only <a href="#build-queue">build-queue</a> items.</p>
<!--P:charter--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 14 h28 l8 8 v48 h-36 z" fill="none" stroke="var(--heading)"></path><path d="M50 14 v8 h8" fill="none" stroke="var(--heading)"></path><line stroke="var(--fg-dim)" x1="28" x2="50" y1="30" y2="30"></line><line stroke="var(--fg-dim)" x1="28" x2="50" y1="38" y2="38"></line><line stroke="var(--fg-dim)" x1="28" x2="44" y1="46" y2="46"></line><circle cx="42" cy="58" fill="none" r="7" stroke="var(--ok)"></circle><path d="M38 58 l3 3 5 -6" stroke="var(--ok)"></path></svg></div><p class="plain-text">A homesteader settling far from any town signs a pledge to <strong>build every structure on the property herself</strong> — well, barn, fences, the lot — rather than counting on a neighbor's deliveries that may never come. The Yang-Mills Construction Charter is exactly that pledge for the mathematics of constructive 4-D quantum field theory: a fifteen-layer stack, roughly a hundred thousand lines, all to be built in this repository regardless of what Mathlib has. Its slogan, "the Clay Prize has no Mathlib clause," reminds you that the prize problem cannot be solved by waiting on someone else's library. So before you ever label a gap <strong>Mathlib-blocked</strong>, the charter says: on this road there are no blockers, only things you have not built yet.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Mathlib-debt {#mathlib-debt}

<p class="entry-definition">The registry of axioms each tagged with a target PhysProof file, an estimated LOC, and a <a href="#charter">charter</a> layer — the in-house construction each axiom will be discharged against (not parked on a Mathlib PR queue). Surfaced in <code>#print axioms</code> and the dashboard axiom ledger so the cost of every assumed result is visible.</p>
<!--P:mathlib-debt--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="56" rx="3" width="48" x="16" y="12"></rect><line stroke="var(--fg-dim)" x1="24" x2="56" y1="24" y2="24"></line><line stroke="var(--fg-dim)" x1="24" x2="56" y1="36" y2="36"></line><line stroke="var(--fg-dim)" x1="24" x2="56" y1="48" y2="48"></line><circle cx="30" cy="24" fill="var(--warn)" r="2.6" stroke="none"></circle><circle cx="30" cy="36" fill="var(--warn)" r="2.6" stroke="none"></circle><circle cx="30" cy="48" fill="var(--warn)" r="2.6" stroke="none"></circle></svg></div><p class="plain-text">Imagine an honest contractor who, every time he uses a part he has not actually made yet, writes a line in a <strong>ledger</strong>: which house it goes in, how many board-feet it will take, and which construction phase will finally produce it. Mathlib-debt is that ledger for axioms — each assumed result is logged with a target file, an estimated line count, and the charter layer that will eventually discharge it in-house. Because the entries show up under <code>#print axioms</code> and on the dashboard, the true cost of every shortcut stays <strong>visible rather than hidden</strong>. It is a promise to pay, not a free pass.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## axiom-discharge {#axiom-discharge}

<p class="entry-definition">An axiom-discharge finding identifies a theorem closed directly by invoking an admitted project axiom. The theorem is valid relative to that assumption, but the assumption has not been proved by its invocation.</p>
<p class="entry-scope">If the invoked axiom simply is the intended conclusion, relabeling its use as a completed derivation hides the open work. Typed companions and the axiom ledger should preserve the intended unproved claim.</p>

<p>Source: <code>scripts/detect-axiom-discharge.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## exfalso (vacuous close) {#exfalso}

<p class="entry-definition"><code>exfalso</code> replaces the current goal by <code>False</code>, using the constructive principle that a contradiction implies any proposition. It is a standard valid proof step.</p>
<p class="entry-scope">The audit concern is a supposedly substantive result made vacuous by impossible premises. Deriving a contradiction during a legitimate proof of a negation is not that defect, and <code>exfalso</code> itself does not require classical logic.</p>

<p>Source: <code>scripts/detect-exfalso-vacuous.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## supersession {#supersession}

<p class="entry-definition">The supersession workflow runs a fuller session-start package of build, audit, calibration, dashboard-generation and briefing tasks. Its exact steps are defined by the current Makefile and scripts.</p>
<p class="entry-scope">A successful workflow records the checks that ran and their input state. It does not guarantee that all mathematical statements, statistics and physical interpretations are correct.</p>

<p>Source: <code>Makefile</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## TestablePrediction {#testable-prediction}

<p class="entry-definition">The <code>Validation/</code> scaffold for comparing an externally recorded measurement interval with a stated model bound. A registered theorem can prove interval containment or exclusion, with a source citation and a rival prediction that would fail. The measurement and its uncertainty remain empirical inputs; the theorem does not establish their provenance or the model's applicability. See <code>docs/VALIDATION-AS-PROOF.md</code> and the current <a href="/validation">validation catalogue</a>.</p>
<!--P:testable-prediction--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 50 L66 50" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M26 46 L26 54" stroke="var(--fg-dim)"></path><path d="M54 46 L54 54" stroke="var(--fg-dim)"></path><path d="M36 50 L44 50" stroke="var(--ok)" stroke-width="3"></path><circle cx="40" cy="50" fill="var(--ok)" r="3.4" stroke="none"></circle><path d="M40 50 L40 22"></path><path d="M28 22 L52 22" stroke="var(--heading)"></path><path d="M28 22 L22 34"></path><path d="M28 22 L34 34"></path><path d="M22 34 A6 6 0 0 0 34 34"></path><path d="M52 22 L46 34"></path><path d="M52 22 L58 34"></path><path d="M46 34 A6 6 0 0 0 58 34"></path></svg></div><p class="plain-text">Think of the recorded interval and the model bound as two marked regions on a number line. Lean checks whether the whole interval fits inside the bound, or whether the regions are disjoint. This can expose an approximation that measurements exclude, as in the leading hydrogen spectrum. Source review, experimental assumptions and a derivation of the bound are separate parts of the evidence trail. An encoded uncertainty is not automatically a confidence interval, and arithmetic agreement does not prove a physical theory.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Tetrahedron {#tetrahedron}

<p class="entry-definition">A Tetrahedron adds an operational or empirical-reference vertex to a project Triangle grouping. It records how a fourth item relates to the three modeled claims.</p>
<p class="entry-scope">A calibration parameter, a benchmark literal and an independently reproduced experiment are different evidence. Grouping them in a structure does not supply a new physical validation of every side.</p>

<p>Source: <code>PhysProof/Foundations/TrianglePattern.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## file confidence {#confidence}

<p class="entry-definition">File confidence is an authored review score summarizing concerns such as statement quality, proof gaps, assumptions, witness adequacy and documentation.</p>
<p class="entry-scope">It is a heuristic rating, not a calibrated probability of expert acceptance. Proof-kind classifications also require scope and source evidence; neither score replaces a kernel check or semantic review.</p>

<p>Source: <code>PROTOCOLS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## heartbeat {#heartbeat}

<p class="entry-definition">A heartbeat is an attributed reflective record of what happened, what was learned, remaining uncertainty and the next decision during project work.</p>
<p class="entry-scope">The continuity contract governs when and how records are written. Historical heartbeats are immutable; later corrections are appended with attribution. A heartbeat is a narrative record, not evidence that every described check ran.</p>

<p>Source: <code>docs/SESSION-CONTINUITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## trust-weighted count {#trust-weighted}

<p class="entry-definition">A trust-weighted count applies explicitly chosen weights to classified results to summarize the corpus. The displayed value depends on the current categories, weights and input revision.</p>
<p class="entry-scope">These weights are reporting conventions, not probabilities that theorems are true. Inspect the current producer and bucket definitions; an aggregate cannot turn a vacuous or assumed result into a substantive proof.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## universe metrics {#universe-metrics}

<p class="entry-definition">Universe metrics are the dashboard’s measured source and graph statistics together with an explicitly assumed energy scenario: connectivity, entropy-derived effective modes, dependent counts, source compression and assumed power times duration.</p>
<p class="entry-scope">These quantities are not measurements of physical quantum coherence, standard Kolmogorov complexity or metered electricity. The former Landauer-per-proof interpretation was withdrawn; source and producer fingerprints identify each snapshot.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## live feed / emission events {#live-feed}

<p class="entry-definition">The dashboard's real-time activity stream: as a session runs it emits typed events (via <code>scripts/emit.sh</code>) — <code>proved</code>, <code>discovery</code>, <code>pivot</code>, <code>calibration</code>, <code>counterexample</code>, <code>compliance</code>, <code>session_end</code>, and more — that render in the LIVE FEED view, drive the INSIGHTS extraction, and stamp the header's "last activity" pill. The aim is a legible, timestamped trace of what the autopilot is doing, rather than only a final commit. Event types and examples are documented in <code>docs/DASHBOARD-GUIDE.md</code>.</p>
<!--P:live-feed--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 64 L14 16" stroke="var(--rule)" stroke-width="1.5"></path><circle cx="14" cy="22" fill="var(--ok)" r="3" stroke="var(--ok)"></circle><circle cx="14" cy="36" fill="var(--accent2)" r="3" stroke="var(--accent2)"></circle><circle cx="14" cy="50" fill="var(--warn)" r="3" stroke="var(--warn)"></circle><circle cx="14" cy="64" fill="currentColor" r="3" stroke="currentColor"></circle><path d="M20 22 L60 22" stroke="var(--fg-dim)"></path><path d="M20 36 L52 36" stroke="var(--fg-dim)"></path><path d="M20 50 L64 50" stroke="var(--fg-dim)"></path><path d="M20 64 L46 64" stroke="var(--fg-dim)"></path><path d="M66 16 L70 16 M66 16 L66 12" stroke="var(--heading)" stroke-width="1.4"></path></svg></div><p class="plain-text">Picture a flight recorder ticking out a timestamped strip of what the pilot is doing — climb, turn, level off — instead of just logging where the plane finally parked. As a proof session runs, the autopilot emits <strong>typed events</strong> through <code>emit.sh</code> — proved, discovery, pivot, calibration, counterexample, session_end — and they scroll into the LIVE FEED, feed the INSIGHTS extraction, and stamp the header's last-activity pill. The goal is a <strong>legible running trace</strong> of the work in flight, not a single commit at the end. Each event is a labeled tick on the strip, so an onlooker can follow the reasoning as it happens.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## contagion {#contagion}

<p class="entry-definition">Contagion tracks declarations depending on admitted or unproved material, including transitive uses of sorryAx that may not be visible in a consumer’s source.</p>
<p class="entry-scope">Source-level dependency estimates and kernel axiom-closure reports have different scopes. Replacing a sorry with a named axiom changes its labeling, not whether the mathematical obligation has been proved.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## integrity audit {#integrity}

<p class="entry-definition">The integrity suite runs a collection of checks for known proof, metadata, documentation and workflow defects. Its results identify detected findings and the checks that ran on a given input.</p>
<p class="entry-scope">Passing the suite does not establish every specification’s meaning or guarantee no defect remains. The current target inventory and evidence receipt are preferable to a fixed glossary count.</p>

<p>Source: <code>docs/AUDIT-PROTOCOL.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## difficulty calibration {#calibration}

<p class="entry-definition">Difficulty calibration compares earlier task estimates with recorded attempts and outcomes to improve later planning.</p>
<p class="entry-scope">A score is only as informative as its labels, sample and measurement rule. It is not a calibrated probability of theorem truth or a guarantee that future estimates will be accurate.</p>

<p>Source: <code>scripts/calibrate-difficulty.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## autonomy levels {#autonomy-levels}

<p class="entry-definition">Autonomy levels classify actions by the initiative or approval normally required under the project collaboration contract. Current user instructions and standing directives determine the authorization for a particular action.</p>
<p class="entry-scope">DIRECTIVES takes precedence over AUTONOMY defaults, including standing level-2 authorization for infrastructure and tooling. An authorized action should not be re-queued merely because an older taxonomy describes a proposal step. Authorization remains subject to the assigned worker or integrator role and owned scope.</p>

<p>Source: <code>DIRECTIVES.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## directives {#directives}

<p class="entry-definition">DIRECTIVES.md records standing user instructions and their supersession history. It takes precedence over default project collaboration guidance.</p>
<p class="entry-scope">Read active directives together with current user authorization. CLAUDE.md and the dashboard contain generated project snapshots; they are not substitutes for the current instruction source.</p>

<p>Source: <code>DIRECTIVES.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## proposal queue {#proposal-queue}

<p class="entry-definition">The proposal queue records proposed work, its rationale, originating session, authorization level and decision status. Status can change as proposals are decided, withdrawn or expire.</p>
<p class="entry-scope">It is a managed JSON store, not an immutable append-only historical document. Existing standing authorization must be consulted before treating a proposal as approval-gated.</p>

<p>Source: <code>scripts/proposal-queue.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## governance state {#governance-state}

<p class="entry-definition">Governance state aggregates operational information such as regime, open proposals, review timing, directives and current audit summaries for briefing and dashboard consumers.</p>
<p class="entry-scope">It is a generated snapshot. Its freshness and inputs must be checked; a status label or runtime estimate does not certify that every summarized action occurred.</p>

<p>Source: <code>scripts/governance-state.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## temporal awareness {#temporal-awareness}

<p class="entry-definition">Temporal awareness is the workflow’s explicit record of current time, previous activity and available scheduling or usage-window context.</p>
<p class="entry-scope">It helps recover context across work periods. A reset countdown is telemetry, not a measure of remaining intellectual work or automatic authorization to stop.</p>

<p>Source: <code>docs/SESSION-CONTINUITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## meta-review loop {#meta-review}

<p class="entry-definition">Run by <code>scripts/meta-review.py</code>, fired from the session close-out when due (every 20 sessions <em>or</em> 30 days, whichever comes first) and wrapped in a 900-second timeout so it can never burn a full budget window. Seven checks: anchor progress (sorry-count deltas across YangMills / ItFromBit / Awareness), <a href="#honest-count">honest-count</a> health (genuine trend; silent findings must be zero), emission compliance, vocabulary-ban scan, contract adherence (level-3/4 actions vs the approved <a href="#proposal-queue">proposal</a> list), loop health, and <a href="#directives">directive</a> adherence. Output is a dated <code>META/review-YYYY-MM-DD.md</code> report plus <code>.meta-review-state.json</code>. It is the keystone of <a href="#drift-detection">drift detection</a> and is surfaced through <a href="#governance-state">governance state</a>.</p>
<!--P:meta-review--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="34" cy="34" r="18" stroke="currentColor"></circle><line stroke="var(--heading)" stroke-width="2.4" x1="47" x2="66" y1="47" y2="66"></line><circle cx="34" cy="34" fill="var(--accent2)" r="3" stroke="none"></circle><circle cx="34" cy="23" fill="var(--ok)" r="2" stroke="none"></circle><circle cx="45" cy="34" fill="var(--ok)" r="2" stroke="none"></circle><circle cx="34" cy="45" fill="var(--ok)" r="2" stroke="none"></circle><circle cx="23" cy="34" fill="var(--warn)" r="2" stroke="none"></circle><line stroke="var(--rule)" stroke-width="1.2" x1="34" x2="34" y1="23" y2="45"></line><line stroke="var(--rule)" stroke-width="1.2" x1="23" x2="45" y1="34" y2="34"></line></svg></div><p class="plain-text">Think of a ship's captain who, every twenty days at sea, stops steering and instead inspects the whole voyage at once: are we still on heading, is the crew following the rules, has the logbook drifted from what actually happened? The <strong>meta-review loop</strong> is that periodic step-back, fired every 20 sessions or 30 days, running seven checks at once — anchor progress, honest-count health, emission compliance, vocabulary bans, contract adherence, loop health, and directive adherence. Crucially it reviews <strong>the work and the way of working together</strong>, not just whether proofs landed. A 900-second timeout keeps the inspection from eating an entire budget window, and the result is a dated report that becomes the keystone of drift detection.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## drift detection {#drift-detection}

<p class="entry-definition">The drift signals are computed inside the <a href="#meta-review">meta-review loop</a> (<code>scripts/meta-review.py</code>): the anchor-progress, contract-adherence, vocabulary-ban, and <a href="#directives">directive</a>-adherence checks each flag a specific way prose can diverge from reality. Severe drift can auto-file a level-2 proposal. This is the <em>over-claim</em> direction (saying more is true than is); the symmetric guard for the <em>under-claim</em> direction — selling the project short — is the <a href="#modesty-audit">modesty audit</a>. Both roll up into <a href="#governance-state">governance state</a>.</p>
<!--P:drift-detection--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="2.4" x1="16" x2="16" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-dasharray="3 4" x1="16" x2="50" y1="24" y2="40"></line><rect height="12" rx="2" stroke="var(--warn)" width="18" x="48" y="34"></rect><line stroke="currentColor" x1="16" x2="30" y1="24" y2="30"></line><rect height="10" rx="2" stroke="var(--ok)" stroke-dasharray="2 3" width="14" x="22" y="22"></rect><path d="M52 58 Q57 54 62 58 T72 58" stroke="var(--accent2)" stroke-width="1.4"></path></svg></div><p class="plain-text">Picture a boat tied to a dock: the rope looks fine, but the current keeps nudging the hull, and one morning you find it ten feet from where you left it. <strong>Drift detection</strong> is the set of tripwires that fire when the project's prose has quietly slid away from its actual state — a stale "proved 770" count, a retired axiom still narrated as live, an action taken above its authorized autonomy level. It watches the <strong>over-claim direction</strong> specifically (saying more is true than is), and its mirror twin, the modesty audit, watches the under-claim side. The motto is that <strong>green is not the same as correct</strong>: passing builds can still drift, so severe drift can auto-file a proposal to fix it.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## modesty audit {#modesty-audit}

<p class="entry-definition">Run by <code>scripts/detect-modesty-drift.py</code> (<code>make modesty-audit</code>, standing detector since the 2026-06-10 papers fleet audit, which found the drift was <em>all</em> under-claiming). Three static checks, stdlib-only: dead-axiom narration (a <code>*_axiom</code> token that is no longer declared and carries no "retired" qualifier nearby), closed-sorry advertising ("sorry-bodied" prose where the file in fact contains no <code>sorry</code>), and stale discharge narration ("discharged against four axioms" without past-tense qualification — the retired-AWARENESS-capstone signature). It scans docs, papers, and dashboard JS plus Lean comment regions, skipping append-only records (journals, heartbeats, <code>META/</code>). The sibling over-claim guard is <a href="#drift-detection">drift detection</a>; both feed the <a href="#integrity">integrity audit</a>. See also <a href="#honest-count">honest-count</a>.</p>
<!--P:modesty-audit--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--heading)" x1="40" x2="40" y1="14" y2="24"></line><line stroke="currentColor" x1="18" x2="62" y1="24" y2="24"></line><line stroke="var(--fg-dim)" x1="18" x2="12" y1="24" y2="40"></line><line stroke="var(--fg-dim)" x1="18" x2="24" y1="24" y2="40"></line><path d="M12 40 a6 6 0 0 0 12 0" stroke="var(--ok)"></path><line stroke="var(--fg-dim)" x1="62" x2="56" y1="24" y2="46"></line><line stroke="var(--fg-dim)" x1="62" x2="68" y1="24" y2="46"></line><path d="M56 46 a6 6 0 0 0 12 0" stroke="var(--warn)"></path><circle cx="18" cy="36" fill="currentColor" r="3" stroke="none"></circle><circle cx="62" cy="40" fill="var(--warn)" r="2" stroke="none"></circle><line stroke="var(--rule)" x1="36" x2="44" y1="58" y2="58"></line></svg></div><p class="plain-text">If drift detection is a scale that catches you weighing yourself heavier than you are, the <strong>modesty audit</strong> is the same scale catching you claim you're <em>lighter</em> than you are. It hunts for places the project quietly sells itself short: an axiom that was promoted to a real theorem but is still described as a live axiom, a <code>sorry</code> that has actually been closed yet is still narrated as open, or a stale "discharged against four axioms" that forgot to say it's now past tense. Three stdlib-only static checks sweep docs, papers, and dashboard code while skipping append-only logs like journals. Its sibling guards the over-claim direction; <strong>together they keep the story honest in both directions</strong>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## fabrication lint {#fabrication-lint}

<p class="entry-definition">Run by <code>scripts/lint-name-existence.py</code> (<code>make name-exists-lint</code>, in <code>INTEGRITY_CHECKS</code> since session 738 as standalone-only check #13). For every code span in <code>Papers/</code>, <code>docs/</code> and the manuals it extracts the referent and asks whether it exists anywhere in the <em>implementation</em> — Lean, scripts, dashboard source, state files, the Makefile, and the Lean dependencies. Five buckets: <strong>fabricated-name</strong> (absent everywhere), <strong>fabricated-path</strong> (a <code>.lean</code> path that does not exist and never did, per <code>git log --all</code>), <strong>moved-path</strong> (existed once — honest staleness), <strong>planned</strong> (planning vocabulary in the left context, because "a future <code>X.lean</code> module" is a plan and the <a href="#charter">construction charter</a> requires naming unbuilt targets), and <strong>advisory</strong> (predraft scaffolding). Two exclusions are load-bearing: the prose surfaces themselves, and the bundled <code>*-paper.js</code> assets — otherwise a fabricated name certifies itself by appearing in the paper that invented it. Siblings: <a href="#drift-detection">drift detection</a> (over-claim) and the <a href="#modesty-audit">modesty audit</a> (under-claim); all three feed the <a href="#integrity">integrity audit</a>. See also <a href="#honest-count">honest-count</a>.</p>
<!--P:fabrication-lint--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="44" rx="2" stroke="currentColor" width="34" x="14" y="12"></rect><line stroke="var(--rule)" x1="20" x2="42" y1="22" y2="22"></line><line stroke="var(--rule)" x1="20" x2="42" y1="30" y2="30"></line><line stroke="var(--bad)" stroke-dasharray="3 3" x1="20" x2="34" y1="38" y2="38"></line><circle cx="58" cy="50" r="12" stroke="var(--bad)" stroke-width="2.2"></circle><line stroke="var(--bad)" stroke-width="2.2" x1="67" x2="74" y1="59" y2="66"></line><path d="M53 45 L63 55 M63 45 L53 55" stroke="var(--bad)" stroke-width="1.6"></path></svg></div><p class="plain-text">Drift detection catches the project claiming <em>more</em> than is true | the modesty audit catches it claiming <em>less</em>. The <strong>fabrication lint</strong> catches a third thing entirely: a name in the prose whose referent <strong>does not exist at all</strong>. A paper cites a theorem, a reader greps for it, and finds nothing — because it was never written. This is not a stale label on a real object | it is a label with no object behind it, and it is invisible to every check that compares a claim against a thing, because there is no thing. The session-738 audit found 23 axiom names attributed to a Lean file that has never existed at any commit in the repository history, all of it live on this dashboard.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## session objective {#session-objective}

<p class="entry-definition">Composed by the briefing system (<code>docs/BRIEFING-SYSTEM.md</code>) at <a href="#session">session</a> start. The primary target is drawn from the <a href="#priority-ranking">priority ranking</a>; the objective is shaped by the current <a href="#regime">regime</a> (a PROOF-regime objective is an attackable sorry under the <a href="#effort-protocol">effort protocol</a>; a HOUSEKEEPING-regime objective is the detected non-proof signal). The objective exists to prevent under-scoping — session 307's failure of landing at 6 % budget with RED targets still open — by naming, in advance, what "done" looks like.</p>
<!--P:session-objective--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 64 L34 26 L44 44 L52 32 L66 64 Z" stroke="currentColor"></path><line stroke="var(--heading)" x1="34" x2="34" y1="26" y2="12"></line><path d="M34 12 L48 16 L34 20 Z" fill="var(--ok)" stroke="none"></path><circle cx="34" cy="26" fill="var(--accent2)" r="2.5" stroke="none"></circle><path d="M14 64 L66 64" stroke="var(--rule)"></path><path d="M52 32 L57 38" stroke="var(--fg-dim)" stroke-dasharray="2 3"></path></svg></div><p class="plain-text">Before a climber leaves base camp, they name the summit, a fallback route, and what counts as "made it" — so they don't wander up to a ledge, declare victory, and head home with the peak untouched. The <strong>session objective</strong> is that pre-commitment, composed by the briefing at the start of each session: one top-ranked target to attack, a couple of fallbacks if it stalls, and a clear picture of what <strong>"done" looks like</strong>. Its shape follows the regime — in a PROOF session it's an attackable <code>sorry</code> under the effort protocol, in a HOUSEKEEPING session it's the detected non-proof signal. It exists to prevent under-scoping, the mistake of session 307 that landed at 6% budget with hard targets still wide open.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## priority ranking {#priority-ranking}

<p class="entry-definition">Computed by <code>scripts/contagion-priority.py</code>, which writes <code>.priority-ranking.json</code>. It enhances a base difficulty score with: <a href="#contagion">contagion</a>-frontier detection (a sorry'd <em>definition</em> that poisons downstream theorems is attacked before those theorems), a sketch-progress bonus for near-complete targets, <a href="#statement-triage">statement-triage</a> integration (a <code>POISONED</code> target is deprioritized, a <code>LIKELY_TRUE</code> one boosted), and a cascade estimate of how many sorrys unblock after each fix. The top entry usually becomes the <a href="#session-objective">session objective</a>. (Difficulty buckets run trivial=1 through very-hard=8.)</p>
<!--P:priority-ranking--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line x1="14" x2="58" y1="22" y2="22"></line><line x1="14" x2="50" y1="40" y2="40"></line><line x1="14" x2="42" y1="58" y2="58"></line><circle cx="66" cy="22" fill="currentColor" r="4" stroke="none"></circle><circle cx="66" cy="40" fill="var(--fg-dim)" r="3" stroke="none"></circle><circle cx="66" cy="58" fill="var(--fg-dim)" r="2" stroke="none"></circle><path d="M70 14 L70 66" stroke="var(--accent2)" stroke-width="2.4"></path><path d="M66 18 L70 14 L74 18" stroke="var(--accent2)"></path></svg></div><p class="plain-text">Think of a hospital triage desk deciding who to treat first: not the loudest patient, but the one whose treatment frees up the most beds. The <strong>priority ranking</strong> sorts every open <code>sorry</code> by leverage, not just difficulty — a broken foundation that poisons a dozen theorems above it gets attacked before any of them, and a proof that's almost finished gets a nudge to the front. It also folds in the triage screening (skip the likely-broken statements, boost the likely-true ones) and a cascade estimate of how many gaps each fix would unblock. The top of the list usually becomes the session's main job.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## statement triage {#statement-triage}

<p class="entry-definition">Statement triage screens unproved declarations for patterns suggesting impossible, circular or weakened claims before expensive proof work begins.</p>
<p class="entry-scope">Static patterns are advisory. A VALID label means no configured pattern fired, not that the statement has been proved true; historical defect rates describe the audited sample, not a constant current prevalence.</p>

<p>Source: <code>scripts/validate-statements.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## triage verdict {#triage-verdict}

<p class="entry-definition">A triage verdict records the result of a statement screen, such as no detected red flag, suspicious structure or likely bug. Dependency tools can separately flag reliance on admitted or weakened results.</p>
<p class="entry-scope">These labels guide investigation. They are not kernel theorems that a statement is true, false or vacuous; a conditional proof can typecheck while remaining dependent on an unproved premise.</p>

<p>Source: <code>scripts/validate-statements.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## tainted node {#tainted-node}

<p class="entry-definition">A tainted-node finding identifies a declaration or module whose reported result may depend on an admitted gap or a weakened specification, such as a placeholder True field.</p>
<p class="entry-scope">A True field imposes no meaningful constraint, so it can leave the intended property unmodeled. It does not logically make every theorem about the remaining structure vacuous; each downstream claim needs statement-level review.</p>

<p>Source: <code>scripts/structure-field-audit.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## trust level (axiom strata) {#trust-level}

<p class="entry-definition">A trust level categorizes an assumption or result according to the project’s declared evidence policy, distinguishing accepted logical axioms, proved dependencies, admitted mathematical or physical premises and open gaps.</p>
<p class="entry-scope">The category system and dependency source are reporting conventions. A curated graph score is not a full kernel axiom closure, and an accepted logical axiom does not certify scientific interpretation.</p>

<p>Source: <code>scripts/axiom-stratification.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## axiom debt {#axiom-debt}

<p class="entry-definition">Axiom debt is the collection of admitted assumptions still requiring proof, reconstruction or explicit scientific justification in the project.</p>
<p class="entry-scope">Mathematical construction debt, physical premises and open research assumptions are not all the same category. Replacing a genuinely unproved assumption with a named ledger entry makes it visible but does not discharge it.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## SHAPED vs PROVEN {#shaped-vs-proven}

<p class="entry-definition">A SHAPED pillar is one where <code>scripts/release-audit.py</code> finds no <em>unaccounted</em> blockers: every remaining <code>sorry</code> and every axiom in scope has a named referent at trust level ≤ 4, or carries a permanent tag (<a href="#permanent-admission">permanent-by-design</a> / <code>mathlib-blocker</code>). A pillar with even one unnamed-referent gap is reported BLOCKED instead. Deliberately <em>not</em> the same as zero-<a href="#sorry-db">sorry</a>: the goal is honest, fully-attributed scaffolding, where the open work is mapped, not hidden. Per-pillar percentages come from <code>scripts/pillar-progress.py</code> as $1 - (\text{current blockers} / \text{max-observed blockers})$, with the max-observed denominator sticky once a session records it.</p>
<!--P:shaped-vs-proven--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M10 62 L30 30 L42 46 L54 22 L70 62 Z" stroke="var(--fg-dim)"></path><path d="M54 22 L60 28 L48 32 Z" fill="var(--ok)" stroke="none"></path><path d="M12 60 C24 50 30 56 40 50 C50 44 58 54 68 48" stroke="var(--accent2)" stroke-dasharray="4 3" stroke-width="1.6"></path><circle cx="54" cy="22" fill="var(--ok)" r="3" stroke="none"></circle><circle cx="40" cy="50" fill="var(--warn)" r="2.4" stroke="none"></circle></svg></div><p class="plain-text">Picture planning a mountain expedition versus standing on the summit. A pillar is <strong>SHAPED</strong> when the entire route is drawn on the map and every crevasse is marked and accounted for — no unlabeled hazards remain, each open gap has a name and a known difficulty. That is deliberately weaker than <strong>PROVEN</strong>, which is actually reaching the top with zero gaps left. The audit asks not "are there any gaps?" but "is every gap honestly mapped?", so an expedition can ship a fully-charted route even before the final climb is made.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## release audit {#release-audit}

<p class="entry-definition">The pass/fail verifier <code>scripts/release-audit.py</code> evaluates each pillar's exit criterion in <code>docs/pillar-criteria.json</code> against live state (<code>.sorry-db</code>, <code>.axiom-stratification.json</code>, <code>.proof-kind-summary.json</code>). A pillar passes with verdict <a href="#shaped-vs-proven">SHAPED</a> iff it has no unaccounted blockers — every axiom is level ≤ 4 with a named referent, every <a href="#permanent-admission">permanent admission</a> is tagged — and BLOCKED otherwise. It also runs an L5-placeholder cross-cut (target: zero unnamed level-5 axioms) and a full-release verdict that requires all pillars SHAPED at once. Consumed by the autonomous loop's regime detection, the briefing's per-pillar capsule, and the release-tagging gate.</p>
<!--P:release-audit--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="56" rx="4" width="40" x="20" y="12"></rect><line stroke="var(--ok)" x1="28" x2="34" y1="24" y2="24"></line><path d="M27 23 l2 2 l4 -5" stroke="var(--ok)" stroke-width="1.8"></path><line stroke="var(--fg-dim)" stroke-width="1.4" x1="38" x2="52" y1="24" y2="24"></line><path d="M27 35 l2 2 l4 -5" stroke="var(--ok)" stroke-width="1.8"></path><line stroke="var(--fg-dim)" stroke-width="1.4" x1="38" x2="52" y1="35" y2="35"></line><line stroke="var(--bad)" x1="28" x2="34" y1="47" y2="47"></line><line stroke="var(--bad)" stroke-width="1.8" x1="28" x2="34" y1="44" y2="50"></line><line stroke="var(--bad)" stroke-width="1.8" x1="34" x2="28" y1="44" y2="50"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="38" x2="52" y1="47" y2="47"></line></svg></div><p class="plain-text">Think of the final inspection before a building opens to the public: an inspector walks the floor plan against a checklist, and instead of demanding a flawless, finished structure, asks whether <strong>every</strong> unfinished room has a permit and a documented plan. The <strong>release audit</strong> stamps each pillar <code>SHAPED</code> only when all its gaps are named and all its assumptions sit at an accounted-for trust level, otherwise <code>BLOCKED</code>. It also runs a special sweep for the most dangerous unlabeled placeholders, and grants a full-building certificate only when every pillar passes at once. The loop, the briefing, and the release gate all read its verdict.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## honesty self-test {#honesty-self-test}

<p class="entry-definition">The honesty self-test checks audit detectors against a finite corpus of planted defects and clean controls, helping catch regressions in the tooling.</p>
<p class="entry-scope">Passing establishes the expected responses on those fixtures. It does not show that every future defect will be detected or that every possible clean proof avoids false alarms.</p>

<p>Source: <code>scripts/test-honesty-detectors.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## mutation testing {#mutation-testing}

<p class="entry-definition">Mutation testing deliberately changes an input, program or claim and checks whether the intended validation detects that change. Negative controls also check that valid cases remain accepted.</p>
<p class="entry-scope">Rejecting the planted mutants establishes discrimination on those examples. It does not prove a validator complete for every possible wrong measurement or a detector sound for all inputs.</p>

<p>Source: <code>PhysProof/Validation/MutationTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## parallel proof session {#parallel-session}

<p class="entry-definition">A parallel session coordinates agents on nonoverlapping tasks, assigns explicit shared session attribution and integrates the resulting changes with the required checks.</p>
<p class="entry-scope">The coordinator owns global startup and closeout. Capacity depends on the actual environment; a copied fixed agent-count limit is not part of the mathematical or workflow guarantee.</p>

<p>Source: <code>docs/SESSION-CONTINUITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## worktree isolation {#worktree-isolation}

<p class="entry-definition">A Git worktree gives a task a separate checkout backed by shared repository history, helping prevent concurrent source edits from overwriting each other.</p>
<p class="entry-scope">Build-cache setup depends on the environment. Worktrees do not isolate every external resource or shared service; integration, global lifecycle commands and publication still require coordination.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## sorry2lemma / disprove {#sorry2lemma}

<p class="entry-definition">The sorry2lemma workflow attempts to replace an open proof with a justified lemma or finds a counterexample showing that the statement needs repair.</p>
<p class="entry-scope">A candidate must meet the project’s statement-integrity and integration checks. Builds use scripts/lake-build.sh; a local successful command alone is not the whole landing or publication gate.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Sketch DB {#sketch-db}

<p class="entry-definition">Built by <code>scripts/extract-sketches.py</code> from <code>-- SKETCH: ... -- END SKETCH</code> comment blocks inside the Lean files. Each block records a partial proof attempt as a list of <code>have</code> steps marked proved or gap; the script counts proved-vs-gap steps to compute a completion fraction in $[0, 1]$, cross-references <code>.sorry-db</code> for metadata, and writes <code>.sketch-db.json</code> for the dashboard and briefing. <code>make sketches</code> prints a one-line summary; <code>--near-complete</code> surfaces sketches over 70% done. It feeds the same near-done-first prioritization as <a href="#obligations">obligations</a> and <a href="#priority-ranking">priority ranking</a>, and pairs naturally with <a href="#sorry2lemma">sorry2lemma</a> for breaking out the last gap.</p>
<!--P:sketch-db--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 24 H66 M14 44 H66 M14 64 H66" stroke="var(--fg-dim)" stroke-width="1.4"></path><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="20" y="14"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="34" y="14"></rect><rect fill="none" height="10" rx="1" stroke="var(--warn)" stroke-dasharray="3 3" width="10" x="48" y="14"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="20" y="34"></rect><rect fill="none" height="10" rx="1" stroke="var(--warn)" stroke-dasharray="3 3" width="10" x="34" y="34"></rect><rect fill="none" height="10" rx="1" stroke="var(--warn)" stroke-dasharray="3 3" width="10" x="48" y="34"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="20" y="54"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="34" y="54"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="48" y="54"></rect></svg></div><p class="plain-text">Think of a workshop with a shelf of <strong>half-finished carvings</strong>: each one has some facets fully shaped and a few still rough. The Sketch DB reads <code>SKETCH</code> comment blocks in the Lean files, where each <code>have</code> step is tagged either done or still-a-gap, and divides done-by-total to give every carving a completion fraction between 0 and 1. A new session doesn't start whittling from a fresh block — it grabs the piece that's already 90% finished (the <code>--near-complete</code> shelf shows everything past 70%) and finishes the last facet. It pairs naturally with <code>sorry2lemma</code> for breaking that final gap off into its own piece.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## obligations {#obligations}

<p class="entry-definition">Produced by <code>make obligations</code> (<code>scripts/proof-obligations.py</code>), which unifies the obligation data across six tracking stores into a single per-target list; <code>make obligations TARGET=X</code> drills into one target, and the bare form prints the top five. It is step 3 of the attempt ladder in the <a href="#effort-protocol">effort protocol</a> (<code>docs/EFFORT-PROTOCOL.md</code>): before pricing or attacking a <a href="#sorry-db">sorry</a> you enumerate its obligations, which also feeds the <a href="#sketch-db">Sketch DB</a> completion estimates and tells <a href="#sorry2lemma">sorry2lemma</a> which sub-goals are worth lifting out.</p>
<!--P:obligations--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 12 H58 V68 L50 62 L44 68 L38 62 L32 68 L26 62 L22 68 Z" fill="none" stroke="var(--fg-dim)"></path><path d="M30 24 H50" stroke="var(--heading)" stroke-width="2.2"></path><circle cx="31" cy="34" fill="var(--ok)" r="2.4" stroke="none"></circle><path d="M37 34 H50" stroke="currentColor" stroke-width="1.6"></path><circle cx="31" cy="44" fill="var(--ok)" r="2.4" stroke="none"></circle><path d="M37 44 H50" stroke="currentColor" stroke-width="1.6"></path><circle cx="31" cy="54" fill="none" r="2.4" stroke="var(--warn)"></circle><path d="M37 54 H46" stroke="currentColor" stroke-width="1.6"></path></svg></div><p class="plain-text">Think of the <strong>itemized bill of materials</strong> a single theorem still owes before it can be built — every sub-goal it depends on, gathered from six scattered tracking ledgers into one consolidated invoice. Just as a contractor reads the full parts list before quoting a job, the effort protocol makes you enumerate a sorry's obligations (step 3 of the attempt ladder) before pricing or attacking it, so you can see exactly what stands between you and the finished proof. <code>make obligations TARGET=X</code> drills into one job; the bare command prints the top five outstanding. The same list feeds the Sketch DB's completion estimates and tells <code>sorry2lemma</code> which sub-goals are worth pulling out.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Lean 4 (proof assistant) {#lean4}

<p class="entry-definition">Lean 4 is a programming language and proof assistant based on dependent type theory. Its kernel checks that elaborated proof terms have their stated types under the declarations and axioms in the environment.</p>
<p class="entry-scope">A checked term may still depend on <code>sorryAx</code>, other admitted axioms or a weak specification. Independent replay and statement review complement compilation.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Mathlib {#mathlib}

<p class="entry-definition">Mathlib is the monolithic, openly-developed Lean mathematics library. PhysProof is <em>Mathlib-eager but in-house-committed</em>: search Mathlib first (<code>exact?</code>, <code>apply?</code>), but when it lacks what a proof needs, build the mathematics here rather than wait on an upstream PR (the <a href="#charter">Yang-Mills Construction Charter</a>). Gaps Mathlib doesn’t cover become <a href="#mathlib-debt">Mathlib-debt</a> axioms with a named in-house <a href="#build-queue">build-queue</a> target.</p>
<!--P:mathlib--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="52" rx="3" stroke="var(--fg-dim)" width="56" x="12" y="14"></rect><line stroke="var(--rule)" x1="12" x2="68" y1="31" y2="31"></line><line stroke="var(--rule)" x1="12" x2="68" y1="48" y2="48"></line><rect fill="currentColor" height="9" stroke="none" width="5" x="18" y="18"></rect><rect fill="currentColor" height="9" stroke="none" width="5" x="26" y="18"></rect><rect fill="var(--accent2)" height="9" stroke="none" width="5" x="34" y="18"></rect><rect fill="var(--accent2)" height="9" stroke="none" width="5" x="18" y="35"></rect><rect fill="currentColor" height="9" stroke="none" width="5" x="26" y="35"></rect><rect fill="none" height="10" stroke="var(--warn)" stroke-dasharray="2 2" width="5" x="50" y="52"></rect></svg></div><p class="plain-text"><strong>Mathlib</strong> is the communal pantry of math that has already been proved in Lean — shelves of groups, topology, measure theory and analysis that anyone can pull off the shelf instead of cooking from scratch. PhysProof is <strong>Mathlib-eager</strong>: it always checks the pantry first (with <code>exact?</code> and <code>apply?</code>) the way a physics paper cites known math rather than re-deriving calculus. But it is also <strong>in-house-committed</strong>: when a needed ingredient simply isn't on the shelf, the project cooks it here and now rather than waiting for the pantry to be restocked upstream. Anything still missing is logged as a labelled empty jar — a Mathlib-debt axiom with a named build-queue target to fill it later.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## lake / olean / typecheck {#lake-olean}

<p class="entry-definition">Lake is Lean’s build tool. Compilation elaborates source and checks declarations, producing artifacts such as <code>.olean</code> files that can be reused by later builds.</p>
<p class="entry-scope">A successful build can include admitted axioms and <code>sorry</code>. Cache reuse, absence of local tokens, transitive axiom inspection and independent exact-commit replay are separate evidence. PhysProof builds run through <code>bash scripts/lake-build.sh</code>.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Stone's theorem {#stones-theorem}

<p class="entry-definition">Stone’s theorem gives the correspondence between strongly continuous one-parameter unitary groups and self-adjoint generators.</p>
<p class="entry-scope">A strongly continuous orbit need not be differentiable for every state; differentiability in the Schrödinger equation belongs to the generator domain. Spectral-gap claims require further hypotheses.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## lattice gauge theory {#lattice-gauge}

<p class="entry-definition">Lattice gauge theory assigns group-valued variables to oriented links and builds gauge-invariant actions from products around loops, including plaquettes in the Wilson action.</p>
<p class="entry-scope">A continuum relativistic theory requires a controlled scaling limit and suitable reconstruction properties. Lorentz or Poincaré symmetry and a mass gap do not follow merely from putting a gauge group on a lattice.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## transfer matrix {#transfer-matrix}

<p class="entry-definition">A transfer matrix or transfer operator advances a model by one discrete time step and connects Euclidean correlations with a Hamiltonian description when positivity and domain conditions hold.</p>
<p class="entry-scope">For appropriate isolated leading eigenvalues, an energy difference is a logarithmic eigenvalue ratio divided by the lattice time spacing. The formula requires its normalization and spectral assumptions; arbitrary matrices need not admit that interpretation.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## reflection positivity {#reflection-positivity}

<p class="entry-definition">Reflection positivity requires a Euclidean correlation form, paired with time reflection, to be positive semidefinite. Quotienting its null vectors and completing produces the candidate Hilbert space.</p>
<p class="entry-scope">It is one ingredient of Osterwalder–Schrader reconstruction, alongside the theorem’s other regularity, covariance and compatibility hypotheses. Positivity by itself does not construct a nontrivial quantum field theory.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## cluster expansion / KP criterion {#cluster-expansion}

<p class="entry-definition">A cluster expansion organizes a partition function or correlations into connected contributions. Criteria such as Kotecký–Preiss give convergence under quantitative smallness conditions.</p>
<p class="entry-scope">Convergence alone is not a Yang–Mills mass-gap proof. Exponential correlation decay and a compatible spectral or reconstruction argument require additional estimates and hypotheses.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## renormalization group / asymptotic freedom {#renormalization-group}

<p class="entry-definition">The renormalization group describes how a model’s parameters change with scale. In pure four-dimensional Yang–Mills theory, asymptotic freedom means the coupling becomes small at high energy.</p>
<p class="entry-scope">Short-distance perturbative control does not by itself construct the continuum theory or prove its mass gap. The project’s construction program still requires suitable nonperturbative estimates and a controlled limit.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## constructor theory {#constructor-theory}

<p class="entry-definition">Deutsch &amp; Marletto's reframing of physics in terms of which <em>tasks</em> are possible vs impossible, rather than trajectories and initial conditions. PhysProof restates the mass gap as an impossibility ("creating a sub-Δ particle from the vacuum is an impossible task") and uses copyability to distinguish classical from quantum information media.</p>
<!--P:constructor-theory--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="18" rx="3" stroke="var(--ok)" width="22" x="10" y="18"></rect><path d="M14 27 l5 5 9 -10" stroke="var(--ok)" stroke-width="2.2"></path><rect fill="none" height="18" rx="3" stroke="var(--bad)" width="22" x="10" y="46"></rect><path d="M15 51 l12 8 M27 51 l-12 8" stroke="var(--bad)" stroke-width="2.2"></path><path d="M40 27 L 60 27 M40 55 L 60 55" stroke="var(--fg-dim)" stroke-width="1.4"></path><circle cx="66" cy="27" fill="currentColor" r="6" stroke="none"></circle><circle cx="66" cy="55" fill="none" r="6" stroke="currentColor"></circle></svg></div><p class="plain-text">Most physics tells a story of <strong>trajectories</strong>: give me a starting state and the laws, and I predict where the ball lands. <strong>Constructor theory</strong> flips the question — instead of tracing paths, it asks which <strong>tasks are possible and which are impossible</strong>, the way a recipe book lists what a kitchen can and cannot make. PhysProof recasts the mass gap in exactly this language: producing a particle lighter than $\Delta$ from the vacuum is declared an <strong>impossible task</strong>, a forbidden recipe. The same possible-versus-impossible lens distinguishes classical information (freely copyable) from quantum information (no faithful copy allowed).</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Brainfuck / BF {#brainfuck}

<p class="entry-definition">Brainfuck is a small programming language with eight instruction symbols. PhysProof’s exhibited detector has 102 serialized instructions and decides a stated gap condition for finite natural-number spectra supplied in its unary encoding, with sufficient execution fuel.</p>
<p class="entry-scope">The encoding and input class carry essential assumptions. The 29-node top-level AST measurement does not count nested instructions and does not establish a 95-bit Kolmogorov bound or a general spectral-gap algorithm.</p>

<p>Source: <code>PhysProof/Foundations/ItFromBit/GapDetector.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Solomonoff prior {#solomonoff}

<p class="entry-definition">A Solomonoff prior assigns larger weight to shorter programs of a suitable universal machine. Depending on the construction, it is a semimeasure on finite strings or a distribution of outputs with total mass at most one.</p>
<p class="entry-scope">The local <code>solomonoff_dominance</code> theorem derives its inequality from the supplied <code>ComputableMeasure.dominated_by_prior</code> field. It does not independently construct universal dominance from computability, nor derive the Born rule.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Kraft inequality {#kraft}

<p class="entry-definition">The constraint that, for any prefix-free code, the sum over codewords of 2 to the minus their length is ≤ 1. The combinatorial backbone of the algorithmic-probability bounds (it makes the <a href="#solomonoff">Solomonoff</a> sum a sub-probability) and of <a href="#kolmogorov">Kolmogorov</a> coding arguments.</p>
<!--P:kraft--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="14" fill="currentColor" r="3" stroke="none"></circle><path d="M40 17 L22 32 M40 17 L58 32" stroke="var(--fg-dim)" stroke-width="1.6"></path><circle cx="22" cy="36" fill="var(--ok)" r="4" stroke="none"></circle><circle cx="58" cy="36" fill="currentColor" r="3" stroke="none"></circle><path d="M58 39 L46 54 M58 39 L70 54" stroke="var(--fg-dim)" stroke-width="1.6"></path><circle cx="46" cy="58" fill="var(--ok)" r="4" stroke="none"></circle><circle cx="70" cy="58" fill="var(--ok)" r="4" stroke="none"></circle><path d="M14 70 L66 70" stroke="var(--rule)" stroke-width="1.2"></path><path d="M14 70 L14 66 M66 70 L66 66" stroke="var(--warn)" stroke-width="1.6"></path></svg></div><p class="plain-text">Think of building a phone-number system where no number is allowed to be the <strong>prefix</strong> of another, so the moment you hear a complete number you know to stop dialing. <strong>Kraft's inequality</strong> says such a scheme runs on a fixed budget: a short codeword is greedy, because choosing it forbids a whole sub-tree of longer ones. Add up $2^{-\text{length}}$ over every codeword and the total can never spill past $1$ — overspend and two codewords would collide. This budget rule is the combinatorial spine that keeps the <strong>Solomonoff sum a genuine sub-probability</strong> and underpins Kolmogorov coding arguments.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Born rule {#born-rule}

<p class="entry-definition">The Born rule assigns a projective measurement outcome probability equal to the state’s weight on that outcome’s subspace: for a normalized pure state, the squared norm of its projection; for a density operator, the trace of the density operator times the projector.</p>
<p class="entry-scope">The algorithmic-probability module proves a dominance bound after assuming the relevant probability assignment. The envariance module uses explicit symmetry and fine-graining premises. These are scoped results, not two assumption-free derivations of quantum probability.</p>

<p>Source: <code>PhysProof/Foundations/Probability/BornRuleFromBits.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Bell's theorem / Tsirelson bound {#bell-theorem}

<p class="entry-definition">Bell’s theorem shows that some quantum correlations cannot be reproduced by local hidden-variable models satisfying the stated independence assumptions. In the CHSH setting their absolute correlation combination is at most 2; quantum mechanics can reach 2√2.</p>
<p class="entry-scope">This excludes the specified class of local models. It does not rule out every hidden-variable theory or settle whether outcomes are created at measurement. PhysProof’s Bell module must be read with its local-model premises.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## pregeometry {#pregeometry}

<p class="entry-definition">Wheeler's program in which spacetime geometry itself is <em>emergent</em> from a more primitive, pre-metric structure (bits, relations, networks) — "law without law." PhysProof formalizes several substrates: <a href="#causal-set">causal sets</a>, <a href="#regge">Regge calculus</a>, spin networks, and tensor networks, each with a continuum-limit statement.</p>
<!--P:pregeometry--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="20" cy="22" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="16" fill="currentColor" r="3" stroke="none"></circle><circle cx="58" cy="24" fill="currentColor" r="3" stroke="none"></circle><circle cx="24" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="46" cy="38" fill="currentColor" r="3" stroke="none"></circle><line stroke="var(--fg-dim)" stroke-width="1.4" x1="20" x2="40" y1="22" y2="16"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="40" x2="58" y1="16" y2="24"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="20" x2="24" y1="22" y2="40"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="40" x2="46" y1="16" y2="38"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="24" x2="46" y1="40" y2="38"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="46" x2="58" y1="38" y2="24"></line><path d="M16 56 Q40 48 64 60" stroke="var(--accent2)" stroke-width="2.2"></path><path d="M16 64 Q40 56 64 68" stroke="var(--accent2)" stroke-width="2.2"></path></svg></div><p class="plain-text">Think of a sweater: up close it's nothing but loops of yarn knotted together, yet step back and you see a smooth, drapable fabric with shape and curvature. <strong>Pregeometry</strong> asks whether spacetime is like that — not a smooth sheet handed to us, but something <strong>knitted</strong> from a more primitive substrate of bits, causal links, or network nodes. The smooth distances and curvature of geometry would then be the large-scale pattern that emerges from countless tiny relations, Wheeler's slogan <em>"law without law."</em> PhysProof knits this several ways — causal sets, Regge calculus, spin networks, tensor networks — each with a statement of how the fabric reappears in the continuum limit.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## causal set {#causal-set}

<p class="entry-definition">A causal set is a locally finite partially ordered set intended to model causal precedence. A Poisson sprinkling into a spacetime induces a random causal set using the spacetime order.</p>
<p class="entry-scope">Recovering a suitable continuum geometry from an arbitrary causal set is not guaranteed. Faithful embedding and continuum approximation have explicit conditions and open conjectures.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Regge calculus {#regge}

<p class="entry-definition">Regge calculus approximates geometric curvature using piecewise-flat simplicial geometry, with curvature concentrated at lower-dimensional hinges and measured by deficit angles.</p>
<p class="entry-scope">Relating a refined discrete action to a continuum action requires regularity and refinement hypotheses. Arbitrary fine triangulations do not automatically converge to the intended smooth geometry.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## LCQFT {#lcqft}

<p class="entry-definition">Locally covariant quantum field theory treats a quantum theory as a functor from a category of suitable spacetimes and embeddings to a category of observable algebras, with additional physical axioms.</p>
<p class="entry-scope">Functorial covariance organizes compatibility across backgrounds. It does not by itself construct quantum gravity or establish full dynamical background independence; PhysProof makes no priority claim here.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Wheeler-DeWitt equation {#wheeler-dewitt}

<p class="entry-definition">The canonical quantum-gravity constraint HΨ = 0: the wavefunction of the universe is annihilated by the Hamiltonian, so there is no external time parameter (the "problem of time"). PhysProof formalizes the minisuperspace version and connects it to dimensional emergence.</p>
<!--P:wheeler-dewitt--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80">
<circle cx="40" cy="40" r="26" stroke="currentColor"></circle>
<circle cx="40" cy="18" fill="var(--fg-dim)" r="1.6" stroke="none"></circle>
<circle cx="62" cy="40" fill="var(--fg-dim)" r="1.6" stroke="none"></circle>
<circle cx="40" cy="62" fill="var(--fg-dim)" r="1.6" stroke="none"></circle>
<circle cx="18" cy="40" fill="var(--fg-dim)" r="1.6" stroke="none"></circle>
<path d="M40 40 L40 24" stroke="var(--fg-dim)" stroke-width="1.6"></path>
<path d="M40 40 L54 46" stroke="var(--fg-dim)" stroke-width="1.6"></path>
<circle cx="40" cy="40" fill="currentColor" r="2.5" stroke="none"></circle>
<path d="M22 22 L58 58" stroke="var(--bad)" stroke-width="2.4"></path>
</svg></div><p class="plain-text">Picture trying to film the entire universe from the outside — but there is no outside, so there is no wall clock to time the footage against. Without an external clock, the usual rule "energy times the wavefunction equals how fast it changes in time" loses its right-hand side and <strong>collapses to zero</strong>: $H\Psi = 0$. The wavefunction of the cosmos is annihilated by its own Hamiltonian, so the whole thing just <em>is</em>, frozen, with change hidden inside the relations between its parts rather than ticking against any background time. This timelessness is the notorious <strong>problem of time</strong> in quantum gravity, which PhysProof formalizes in the simplified minisuperspace setting.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Ryu-Takayanagi / holographic entropy {#holographic-entropy}

<p class="entry-definition">The Ryu–Takayanagi prescription relates boundary-region entanglement entropy to a bulk extremal-area calculation in suitable static holographic settings, with a homology condition and leading classical-gravity normalization.</p>
<p class="entry-scope">Covariant, quantum and higher-curvature versions need further terms or prescriptions. It is not a general theorem that every region’s entropy in any spacetime equals a quarter of some area.</p>

<p>Source: <code>PhysProof/Targets/HolographicEntropy.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Bousso bound {#bousso}

<p class="entry-definition">The covariant entropy bound associates an area bound with entropy passing through an appropriate light-sheet, a null hypersurface generated with nonpositive expansion.</p>
<p class="entry-scope">Its classical and quantum versions have different hypotheses and formulations. It is not an unconditional entropy bound for every spatial volume or all quantum states.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Barbero-Immirzi parameter {#barbero-immirzi}

<p class="entry-definition">A dimensionless constant in loop quantum gravity fixed by matching the LQG black-hole entropy to the Bekenstein-Hawking value. It is the operational/calibration fourth vertex of the Pregeometric <a href="#tetrahedron">Tetrahedron</a>.</p>
<!--P:barbero-immirzi--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80">
<circle cx="40" cy="42" r="22" stroke="currentColor"></circle>
<path d="M40 42 L52 30" stroke="var(--heading)" stroke-width="2.4"></path>
<circle cx="40" cy="42" fill="var(--heading)" r="3" stroke="none"></circle>
<path d="M40 20 L40 15" stroke="var(--fg-dim)" stroke-width="1.4"></path>
<path d="M62 42 L67 42" stroke="var(--fg-dim)" stroke-width="1.4"></path>
<path d="M18 42 L13 42" stroke="var(--fg-dim)" stroke-width="1.4"></path>
<path d="M24 26 L21 23" stroke="var(--fg-dim)" stroke-width="1.4"></path>
<path d="M56 26 L59 23" stroke="var(--ok)" stroke-width="2"></path>
<circle cx="58" cy="24" fill="var(--ok)" r="2.4" stroke="none"></circle>
</svg></div><p class="plain-text">Imagine a radio with one mystery tuning dial that the manufacturer left unlabeled: the physics doesn't fix it from first principles, so you turn it until a known station comes in clearly. The <strong>Barbero-Immirzi parameter</strong> is loop quantum gravity's single such dial — you rotate it until the theory's count of black-hole microstates reproduces the established Bekenstein-Hawking entropy $S = A/4$. Because it is set by <em>matching</em> a known answer rather than predicting one, it is a <strong>calibration knob</strong>, not a genuine forecast. That calibration role is exactly why it sits as the operational fourth vertex of the Pregeometric Tetrahedron, distinct from its three theoretical siblings.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## GUT / grand unification {#gut}

<p class="entry-definition">A grand unified theory places the Standard Model gauge structure in a larger unified gauge model, such as SU(5) or Spin(10), with specified matter representations and symmetry breaking.</p>
<p class="entry-scope">A Spin(10) 16 includes a right-handed neutrino beyond the minimal Standard Model’s 15 Weyl fermions. A formal homomorphism with no injectivity or kernel condition is not yet the intended embedding.</p>

<p>Source: <code>PhysProof/Targets/GrandUnification.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## anomaly cancellation {#anomaly}

<p class="entry-definition">A quantum gauge theory is consistent only if its chiral gauge anomalies sum to zero. That the Standard Model's anomalies cancel generation-by-generation is a nontrivial consistency condition — proved in PhysProof's <a href="#gut">GUT</a> track.</p>
<!--P:anomaly--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" x1="40" x2="40" y1="10" y2="22"></line><circle cx="40" cy="24" fill="var(--heading)" r="3" stroke="none"></circle><line stroke="var(--heading)" x1="16" x2="64" y1="32" y2="32"></line><line stroke="var(--fg-dim)" x1="40" x2="40" y1="24" y2="32"></line><line stroke="currentColor" x1="16" x2="16" y1="32" y2="50"></line><line stroke="currentColor" x1="64" x2="64" y1="32" y2="50"></line><circle cx="16" cy="56" fill="var(--accent2)" r="6" stroke="none"></circle><circle cx="64" cy="56" fill="var(--ok)" r="6" stroke="none"></circle></svg></div><p class="plain-text">Picture a perfectly balanced mobile hanging over a crib: every arm cancels every other so the whole thing hangs level. A <strong>gauge anomaly</strong> is what happens when a symmetry that balanced perfectly in the classical theory secretly tips over the moment you switch on quantum mechanics — and a gauge theory with a tilted mobile is mathematically inconsistent, it cannot hang at all. What looks like a near-miracle is that the Standard Model's contributions, charges and hypercharges summed over all the quarks and leptons, add to <strong>exactly zero</strong> — generation by generation, with nothing left dangling. PhysProof proves this delicate cancellation rather than assuming it.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Lean4Lean {#lean4lean}

<p class="entry-definition">Lean4Lean is an independently implemented Lean typechecker written in Lean, with associated work formalizing Lean’s metatheory. Independent checking can help detect implementation errors by comparing checkers.</p>
<p class="entry-scope">This is not a claim that every implementation layer, compiler, imported axiom or hardware component is verified. PhysProof’s ported expression types and local checker model must be distinguished from an actual replay run and its exact input receipt.</p>

<p>Source: <code>PhysProof/Foundations/Metatheory/Soundness.lean</code> · <a href="https://arxiv.org/abs/2403.14064" target="_blank" rel="noopener">Carneiro: Lean4Lean</a></p>
<p class="entry-references"><a href="https://arxiv.org/abs/2403.14064" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and scope compared with the cited primary documentation; local path provides implementation context. No fresh independent kernel replay or experimental replication claimed.

## digital-physics bootstrap {#bootstrap}

<p class="entry-definition">The digital-physics bootstrap is PhysProof’s attempt to connect formal computation, physical information limits and the computation that checks the proofs themselves. Its capstone packages specifically typed claims and premises.</p>
<p class="entry-scope">A theorem’s name does not establish that all physics is computation or that the checker verifies itself. Inspect <code>DigitalPhysicsBootstrap.lean</code>, its imported declarations and a current axiom-closure receipt; old glossary claims about transitive gaps and native trust were mutually inconsistent.</p>

<p>Source: <code>PhysProof/Targets/DigitalPhysicsBootstrap.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## diagonal / multiplication operator on $\ell^2$ {#diagonal-operator}

<p class="entry-definition">Given a real sequence $\lambda : \mathbb{N} \to \mathbb{R}$, the diagonal operator $D$ acts coordinatewise as $(Dx)_k = \lambda_k x_k$ on $\ell^2(\mathbb{N},\mathbb{C})$. When the $\lambda_k$ are unbounded (e.g. $\lambda_n = n$ for the <a href="#number-operator">number operator</a>) so is $D$, so it lives only on a dense domain. PhysProof reads its <a href="#point-spectrum">point spectrum</a> straight off the diagonal — $\sigma_p(D) = \{\lambda_k\}$ — and, for the self-adjoint maximal realization $D_{\max}$, proves the full spectrum $\sigma(D_{\max}) = \overline{\{\lambda_k\}}$ via an explicit bounded <a href="#resolvent">resolvent</a> $\mathrm{diag}(1/(\lambda_k - z))$. Anchor: <code>DiagonalOperatorSpectrum.lean</code> (sorry-free; spectrum axiom-free). The project's first genuinely unbounded concrete operator with a fully worked spectrum.</p>
<!--P:diagonal-operator--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" stroke-width="1.2" x1="16" x2="16" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-width="1.2" x1="32" x2="32" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-width="1.2" x1="48" x2="48" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-width="1.2" x1="64" x2="64" y1="14" y2="66"></line><circle cx="16" cy="54" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="32" cy="44" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="48" cy="30" fill="var(--accent2)" r="3.5" stroke="none"></circle><circle cx="64" cy="18" fill="var(--accent2)" r="3.5" stroke="none"></circle></svg></div><p class="plain-text">Picture a giant graphic-equalizer with infinitely many sliders, one per frequency band: feeding in a signal, each band $k$ simply gets multiplied by its own fixed gain $\lambda_k$, never mixing into its neighbors. That is a <strong>diagonal operator</strong> on $\ell^2$ — the endless-dimensional cousin of multiplying by a diagonal matrix — and you read its eigenvalues straight off the sliders. The subtlety is that when the gains grow without bound (like $\lambda_n=n$ for the number operator) the machine can blow up some inputs to infinite energy, so it only accepts a <strong>dense domain</strong> of well-behaved signals rather than every vector. PhysProof nails the full spectrum as the closure $\overline{\{\lambda_k\}}$ by handing back the explicit knob-by-knob resolvent $\mathrm{diag}(1/(\lambda_k-z))$.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## resolvent & resolvent set {#resolvent}

<p class="entry-definition">The resolvent is (T−z)⁻¹ for z in the resolvent set, where the inverse is everywhere defined and bounded. It is an analytic operator-valued function on that set.</p>
<p class="entry-scope">For normal or self-adjoint operators its norm is governed by distance to the spectrum. Nonnormal operators can have much larger resolvent norms, so the reciprocal-distance equality is not general.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Nelson's analytic-vector theorem {#nelson-analytic-vector}

<p class="entry-definition">Nelson (1959): a symmetric operator $T$ with a <em>dense</em> set of <strong>analytic vectors</strong> — vectors $x$ for which $\sum \|T^n x\|\, t^n / n!$ has positive radius of convergence — is <a href="#essential-self-adjointness">essentially self-adjoint</a>. It is the textbook route to upgrade a Hamiltonian on a core to a genuine self-adjoint operator. In PhysProof (<code>Analysis/UnboundedOperator/AnalyticVector.lean</code>) the criterion, <code>nelson_analytic_vector_ess_self_adjoint_axiom</code>, was a named axiom from session 422 to session 918 — a principled in-house <a href="#build-queue">build-queue</a> target (estimated at ~300–500 LOC of power-series + closability machinery). Since session 918 it is a theorem with the same name and statement, proved in the section <code>NelsonRoute</code> by the deficiency argument on the closure rather than by the unitary-group route of the s422 plan, and pure kernel. The diagonal / number operator's <em>spectrum</em> is proved axiom-free, and its closure has been self-adjoint without Nelson since session 808; the core's essential self-adjointness (<code>diagOp_isEssSelfAdjoint</code>, <code>numberOperator_isEssSelfAdjoint</code>) used this axiom until session 918 and is pure kernel since.</p>
<!--P:nelson-analytic-vector--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="18" cy="40" fill="currentColor" r="4" stroke="none"></circle><path d="M22 40 L36 40" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M36 40 q10 -14 24 0" stroke="var(--ok)"></path><path d="M36 40 q10 -8 24 0" opacity="0.7" stroke="var(--ok)" stroke-width="1.4"></path><path d="M36 40 q10 -3 24 0" opacity="0.5" stroke="var(--ok)" stroke-width="1.2"></path><circle cx="62" cy="40" r="5" stroke="var(--heading)"></circle><path d="M59 40 L61 43 L66 37" stroke="var(--heading)" stroke-width="1.8"></path></svg></div><p class="plain-text">Think of writing a Hamiltonian as a rough draft that only makes sense on a few well-behaved states — a sketch, not the finished operator. Nelson's theorem is a quality test: pick states <code>x</code> on which repeatedly applying <code>T</code> stays so tame that the series $\sum \|T^n x\| t^n/n!$ actually converges (these are the <strong>analytic vectors</strong>). If enough such smooth states exist to fill the space, the rough draft has exactly one honest completion — it is <strong>essentially self-adjoint</strong>, the legitimacy a real observable needs. In PhysProof this powerful upgrade was carried as a named axiom from session 422 until session 918, when it was proved as a theorem resting only on the proof checker's own three axioms.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## operator closure {#operator-closure}

<p class="entry-definition">The closure of a closable operator is the operator whose graph is the closure of the original graph. Closability means this closed graph remains single-valued.</p>
<p class="entry-scope">Closure does not imply self-adjointness. The spectral theorem applies only after its stronger hypotheses are established; an essentially self-adjoint symmetric operator has a self-adjoint closure.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Closure.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## holographic principle {#holographic-principle}

<p class="entry-definition">The holographic principle proposes that gravitational information in a region can admit a description with degrees of freedom related to a boundary area.</p>
<p class="entry-scope">Concrete realizations such as AdS/CFT and particular entropy bounds have specified regimes. The principle is not a proved universal rule equating any bulk information count to its boundary area.</p>

<p>Source: <code>PhysProof/Foundations/Holography/BekensteinBousso.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## weak-gravity (Bekenstein) regime {#weak-gravity-bound}

<p class="entry-definition">Bekenstein's bound: for a system of radius $R$ and energy $E$, the entropy obeys $S \le 2\pi R E$ (in units $\hbar = c = k_B = 1$). It is the weak-gravity vertex of the holographic <a href="#triangle">Triangle</a>, distinct from the strong-field <a href="#bousso">Bousso</a> form. Anchored in <code>PhysProof/Foundations/Holography/BekensteinBousso.lean</code> (verified: no sorrys, no axiom declarations), where this regime points to a referenced <a href="#testable-prediction">Validation</a> Measurement. See also <a href="#bekenstein">Bekenstein bound</a> and the <a href="#holographic-principle">holographic principle</a>.</p>
<!--P:weak-gravity-bound--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="40" rx="3" stroke="currentColor" width="44" x="18" y="26"></rect><path d="M18 22 L62 22" stroke="var(--warn)" stroke-width="2.4"></path><circle cx="28" cy="56" fill="var(--fg-dim)" r="2" stroke="none"></circle><circle cx="38" cy="50" fill="var(--fg-dim)" r="2" stroke="none"></circle><circle cx="48" cy="58" fill="var(--fg-dim)" r="2" stroke="none"></circle><circle cx="33" cy="42" fill="var(--fg-dim)" r="2" stroke="none"></circle><circle cx="52" cy="45" fill="var(--fg-dim)" r="2" stroke="none"></circle><path d="M40 30 L40 16 M36 20 L40 16 L44 20" stroke="var(--warn)" stroke-width="1.6"></path></svg></div><p class="plain-text">Take an ordinary box of gas in nearly flat space — nothing dramatic, no impending collapse into a black hole. Bekenstein's 1973 insight is that even this gentle system has a hard ceiling on its information: its entropy cannot exceed $S \le 2\pi R E$, set jointly by how <strong>big</strong> it is (radius <code>R</code>) and how much <strong>energy</strong> it carries. It is the weak-gravity corner of the holographic Triangle, the everyday-matter version that precedes the stronger, strong-field Bousso form. You simply cannot keep cramming detail into a fixed size and energy budget forever.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## light-sheet {#light-sheet}

<p class="entry-definition">A light-sheet is a null hypersurface generated by light rays with non-positive expansion leaving a codimension-2 surface of area $A$; the covariant entropy bound states the entropy crossing it satisfies $S \le A / 4G$. This null, observer-independent construction is what makes the <a href="#bousso">Bousso bound</a> the covariant vertex of the holographic <a href="#triangle">Triangle</a>. Anchored in <code>PhysProof/Foundations/Holography/BekensteinBousso.lean</code> (verified: no sorrys, no axiom declarations); the Bousso side points to a referenced <a href="#testable-prediction">Validation</a> Measurement. Part of the <a href="#holographic-principle">holographic principle</a>.</p>
<!--P:light-sheet--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><ellipse cx="40" cy="18" rx="26" ry="8" stroke="var(--heading)"></ellipse><line x1="16" x2="38" y1="20" y2="60"></line><line x1="64" x2="42" y1="20" y2="60"></line><line stroke="var(--fg-dim)" stroke-width="1.2" x1="28" x2="39" y1="22" y2="58"></line><line stroke="var(--fg-dim)" stroke-width="1.2" x1="52" x2="41" y1="22" y2="58"></line><circle cx="40" cy="62" fill="var(--accent2)" r="3" stroke="none"></circle></svg></div><p class="plain-text">Imagine standing on a glowing ring of rope and shining a flashlight inward, then following the beam <strong>only while it keeps converging</strong> — the moment the rays stop shrinking, you stop watching. The funnel of light swept out before that turnaround is a light-sheet, a sloped wall built entirely from light rays rather than a flat snapshot of space. Bousso's covariant bound says all the entropy that pours through this funnel can never exceed <strong>a quarter of the ring's area</strong> in Planck units, $S \le A/4G$ — information is rationed by the boundary, not the volume. Because it is woven from null rays it looks the same to every observer, which is why this is the covariant, frame-independent leg of the holographic story.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## tensor network (MERA / HaPPY) {#tensor-network}

<p class="entry-definition">A tensor network represents a large multilinear object by contracting indices among smaller tensors. Examples include matrix-product states, MERA and networks inspired by holographic error correction.</p>
<p class="entry-scope">Some models relate network cuts, entanglement and geometric quantities. A network drawing is not automatically spacetime, nor is every quantum state’s entanglement equal to a physical geometric area.</p>

<p>Source: <code>PhysProof/Foundations/Pregeometry/TensorNetwork.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## causal dynamical triangulations {#causal-dynamical-triangulations}

<p class="entry-definition">Causal dynamical triangulations sums over specified piecewise-flat causal triangulations as a candidate approach to quantum gravity.</p>
<p class="entry-scope">Numerical evidence for extended geometry concerns particular dimensions, phases, actions and limits. Smooth four-dimensional spacetime is not guaranteed for every allowed gluing or established solely by a formal combinatorial definition.</p>

<p>Source: <code>PhysProof/Foundations/Pregeometry/CausalDynamicalTriangulations.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## spectral dimension (dimensional reduction) {#spectral-dimension}

<p class="entry-definition">The spectral dimension is read off from the heat-kernel return probability $P(\sigma) \sim \sigma^{-d_s/2}$ as a function of diffusion time $\sigma$. <code>PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean</code> defines the extractors, but the headline results — <code>SpontaneousDimensionalReductionHolds.placeholder</code>, <code>LawWithoutLawHolds.placeholder</code>, and <code>BitCountDeterminesDimensionHolds.placeholder</code> — are declared as <code>*.placeholder</code> axioms, not proved. The same $4 \to 2$ flow shows up in <a href="#causal-dynamical-triangulations">CDT</a>; related to <a href="#pregeometry">pregeometry</a> and <a href="#causal-set">causal sets</a>.</p>
<!--P:spectral-dimension--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="54" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M24 54 L31 48 L26 41 L35 38 L30 30 L40 28 L36 20" stroke="currentColor" stroke-width="1.6"></path><path d="M14 64 C14 40 30 16 70 12" stroke="var(--fg-dim)" stroke-width="2"></path><line stroke="var(--rule)" stroke-width="1.2" x1="14" x2="14" y1="66" y2="10"></line><line stroke="var(--rule)" stroke-width="1.2" x1="12" x2="72" y1="66" y2="66"></line></svg></div><p class="plain-text">Drop a tipsy random walker onto a space and keep asking: how likely is it to stumble back home? In an ordinary room, that homecoming probability fades at a rate that <strong>betrays the dimension the walker actually feels</strong> — the heat-kernel return probability scales as $P(\sigma) \sim \sigma^{-d_s/2}$ with diffusion time $\sigma$. The striking discovery across several quantum-gravity models is that this felt dimension is not fixed: it reads about <strong>4 when the walker roams over large distances but runs down toward 2 near the Planck scale</strong>. So spacetime seems to thin out into something lower-dimensional and grainy at the very bottom, a continuous dial rather than an integer carved in stone.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## spin network {#spin-network}

<p class="entry-definition">A spin network labels a graph’s edges by group representations and its vertices by intertwiners. In loop quantum gravity such labels describe kinematic quantum-geometric states.</p>
<p class="entry-scope">Discrete spectra of particular geometric operators are model-dependent kinematic results. They do not imply that every physical surface must have a nonzero minimum area or that all geometric expectation values are discrete.</p>

<p>Source: <code>PhysProof/Foundations/Pregeometry/SpinNetwork.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## intertwiner {#intertwiner}

<p class="entry-definition">Formally it is an SU(2)-invariant tensor in the space of intertwining maps among the representations on a node's incident edges, $\mathrm{Inv}\!\left(\bigotimes_e V_{j_e}\right)$; the LQG volume operator acts on these intertwiner spaces. In PhysProof intertwiners appear as fields of the <code>SpinNetwork</code> and <code>Spinfoam</code> structures in <code>PhysProof/Foundations/Pregeometry/SpinNetwork.lean</code> and <code>SpinfoamModel.lean</code>, but the volume-operator result acting on them (<code>VolumeOperatorSelfAdjointHolds.placeholder</code>) is declared as a <code>*.placeholder</code> axiom, not proved. Closely tied to <a href="#spinfoam">spinfoam</a> models and the <a href="#barbero-immirzi">Barbero-Immirzi parameter</a>.</p>
<!--P:intertwiner--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" fill="none" r="11" stroke="var(--heading)"></circle><line x1="40" x2="40" y1="29" y2="10"></line><line x1="51" x2="70" y1="40" y2="40"></line><line x1="32" x2="16" y1="48" y2="64"></line><line x1="48" x2="64" y1="48" y2="64"></line><circle cx="40" cy="10" fill="var(--accent2)" r="3" stroke="none"></circle><circle cx="70" cy="40" fill="var(--accent2)" r="3" stroke="none"></circle><circle cx="16" cy="64" fill="var(--accent2)" r="3" stroke="none"></circle><circle cx="64" cy="64" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M34 36 a7 7 0 0 1 12 0" fill="none" stroke="var(--ok)" stroke-width="1.4"></path></svg></div><p class="plain-text">Picture several roads meeting at a roundabout: each incoming road carries some amount of traffic (a spin), and the roundabout's job is to route everything so that nothing piles up and no direction is favored. An <strong>intertwiner</strong> is exactly that traffic rule sitting at a node of a spin network — the recipe for fusing the edge-spins that meet there into an <strong>SU(2)-invariant</strong> whole, with no preferred direction in space. Because there can be more than one consistent way to route the same set of roads, the intertwiners at a node span a whole space, and loop quantum gravity's volume operator acts on that space — the node carries a quantum of volume. In PhysProof intertwiners are fields of the spin-network and spinfoam structures, though the volume-operator result on them is still an unproved <code>.placeholder</code>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## area gap (LQG minimum area) {#lqg-area-gap}

<p class="entry-definition">In specified loop-quantum-gravity conventions, the area gap is the smallest nonzero eigenvalue of the kinematic area operator. Its normalization involves the Barbero–Immirzi parameter.</p>
<p class="entry-scope">The zero eigenvalue still exists, and superpositions can have intermediate expectation values. This is not an observational proof that every surface patch in nature is at least that size.</p>

<p>Source: <code>PhysProof/Foundations/Pregeometry/SpinNetwork.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## spinfoam model {#spinfoam}

<p class="entry-definition">A spinfoam is a 2-complex whose faces carry spins and whose edges carry <a href="#intertwiner">intertwiners</a>; the EPRL (and earlier Barrett-Crane) vertex amplitudes define the weight, and the boundary of a foam is a spin network. <code>PhysProof/Foundations/Pregeometry/SpinfoamModel.lean</code> defines the <code>TwoComplex</code> and <code>Spinfoam</code> structures, but <em>all</em> physical results are declared as <code>*.placeholder</code> axioms — <code>SpinfoamBoundaryHolds</code>, <code>BarrettCraneAmplitudeHolds</code>, <code>EPRLAmplitudeHolds</code>, <code>SpinfoamReggeLimitHolds</code>, <code>SpinfoamPartitionFunctionHolds</code>, <code>SpinfoamCosmologicalConstantHolds</code>, and <code>SpinfoamCompositionHolds</code> (each a <code>.placeholder</code>) — not proved. Part of <a href="#pregeometry">pregeometry</a>; depends on the <a href="#barbero-immirzi">Barbero-Immirzi parameter</a>.</p>
<!--P:spinfoam--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><polygon fill="none" points="22,16 42,12 50,28 30,34" stroke="var(--heading)"></polygon><polygon fill="none" points="42,12 62,18 64,38 50,28" stroke="var(--accent2)"></polygon><polygon fill="none" points="30,34 50,28 56,52 34,56" stroke="var(--accent2)"></polygon><polygon fill="none" points="50,28 64,38 66,60 56,52" stroke="var(--fg-dim)"></polygon><circle cx="42" cy="12" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="50" cy="28" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="30" cy="34" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="56" cy="52" fill="currentColor" r="2.6" stroke="none"></circle></svg></div><p class="plain-text">If a spin network is a single frame of a film showing quantum space, a <strong>spinfoam</strong> is the strip of celluloid itself: a 2-dimensional complex of spin-labeled faces that traces how that network changes from one boundary frame to another. Just as a quantum particle's amplitude is a sum over all paths it could take, the gravitational amplitude is a <strong>sum over all foams</strong> connecting the given boundary spin networks, each weighted by a vertex amplitude (EPRL or Barrett-Crane). It is the path integral for quantum geometry, with the network as boundary and the foam as history. In PhysProof the <code>TwoComplex</code> and <code>Spinfoam</code> structures are defined, but every physical result is still an unproved <code>.placeholder</code> axiom.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## loop quantum cosmology bounce {#lqc-bounce}

<p class="entry-definition">A loop-quantum-cosmology bounce is a transition from contraction to expansion in specified quantum or effective cosmological models.</p>
<p class="entry-scope">H=0 alone describes a candidate turning point; the derivative, matter content and dynamical equations determine whether it is a bounce. Such model results are not a direct observation of the universe’s origin.</p>

<p>Source: <code>PhysProof/Foundations/Pregeometry/Triangle.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## deficit angle {#deficit-angle}

<p class="entry-definition">In <a href="#regge">Regge calculus</a> the curvature lives entirely on codimension-2 hinges as the deficit angle $\varepsilon_h = 2\pi - \sum \theta$ (in the interior; $\pi - \sum\theta$ on a boundary), and the Regge action is $\sum_h A_h \varepsilon_h$. In <code>PhysProof/Foundations/Pregeometry/ReggeCalculus.lean</code> the <code>deficitAngle</code> is a genuine definition ($2\pi$ minus the sum of dihedral angles), the hinge <em>area</em> $A_h$ is built from the Cayley-Menger determinant, and the flat-mesh-zero ($\varepsilon = 0$ iff angles sum to $2\pi$) and action-additivity results are proved theorems; the deep convergence claims <code>CheegerMullerSchraderHolds.placeholder</code> and <code>ReggeParallelsWilsonHolds.placeholder</code> are declared as <code>*.placeholder</code> axioms, not proved. Related to <a href="#causal-dynamical-triangulations">CDT</a> and <a href="#pregeometry">pregeometry</a>.</p>
<!--P:deficit-angle--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><polygon fill="none" points="40,40 66,28 70,52" stroke="var(--heading)"></polygon><polygon fill="none" points="40,40 70,52 50,70" stroke="var(--heading)"></polygon><polygon fill="none" points="40,40 50,70 22,66" stroke="var(--heading)"></polygon><polygon fill="none" points="40,40 22,66 14,40" stroke="var(--heading)"></polygon><path d="M14 40 L40 40 L52 18" fill="none" stroke="var(--bad)" stroke-width="1.8"></path><path d="M22 36 a18 18 0 0 1 22 -14" fill="none" stroke="var(--warn)" stroke-width="1.4"></path><circle cx="40" cy="40" fill="currentColor" r="2.6" stroke="none"></circle></svg></div><p class="plain-text">Take the flat triangles that tile around a single corner and try to fold them into a cone: lay them out flat first and add up the corner angles meeting there. If they fall short of a full $2\pi$ turn, the leftover wedge is the <strong>deficit angle</strong> — you have to pinch that gap closed, and the surface can no longer lie flat. In Regge calculus all curvature lives exactly on these codimension-2 hinges as $\varepsilon_h = 2\pi - \sum\theta$, with the action being $\sum_h A_h\,\varepsilon_h$. In PhysProof the <code>deficitAngle</code> and hinge area are genuine definitions and the flat-mesh-zero and additivity results are proved theorems, while the deep convergence claims remain <code>.placeholder</code> axioms.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## causal set sprinkling {#sprinkling}

<p class="entry-definition">A Poisson sprinkling samples points in a Lorentzian spacetime with density set by spacetime volume and inherits their causal order.</p>
<p class="entry-scope">It offers a probabilistic continuum-to-discrete construction. Faithful continuum recovery from the resulting order needs approximation conditions; arbitrary causal sets need not resemble a manifold.</p>

<p>Source: <code>PhysProof/Foundations/Pregeometry/Sprinkling.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Myrheim-Meyer dimension {#myrheim-meyer-dimension}

<p class="entry-definition">The Myrheim-Meyer estimator relates the ordering fraction (the density of relations, equivalently the abundance of length-2 causal intervals) to the Minkowski dimension $d$ via a known closed-form function. In <code>PhysProof/Foundations/Pregeometry/Sprinkling.lean</code> both <code>MyrheimMeyerDimensionHolds.placeholder</code> and <code>MyrheimMeyer2dHolds.placeholder</code> are declared as <code>*.placeholder</code> axioms — stated with the intended types but not proved. It reads dimension off a <a href="#sprinkling">sprinkled</a> <a href="#causal-set">causal set</a>, an order-theoretic counterpart to the heat-kernel <a href="#spectral-dimension">spectral dimension</a>.</p>
<!--P:myrheim-meyer-dimension--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="14" fill="currentColor" r="3" stroke="none"></circle><circle cx="24" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="56" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="66" fill="currentColor" r="3" stroke="none"></circle><path d="M40 17 L24 37" stroke="var(--ok)"></path><path d="M40 17 L56 37" stroke="var(--ok)"></path><path d="M24 43 L40 63" stroke="var(--ok)"></path><path d="M56 43 L40 63" stroke="var(--ok)"></path><path d="M40 17 L40 63" stroke="var(--ok)"></path><path d="M27 40 L53 40" stroke="var(--bad)" stroke-dasharray="3 3" stroke-width="1.6"></path></svg></div><p class="plain-text">Think of a crowd at a queue: in a strict single-file line, every pair of people has a clear "who's ahead of whom," but in a wide milling plaza most pairs are side-by-side with no order between them. The <strong>Myrheim-Meyer estimator</strong> exploits exactly this — count what fraction of all event-pairs are causally <strong>comparable</strong> (one genuinely before the other), and that single number plugs into a closed-form curve that reads off the spacetime dimension $d$. More dimensions mean more room to sit "sideways," so fewer pairs are ordered and the fraction falls. It is the order-theoretic cousin of spectral dimension, recovering geometry from a bare causal order; in PhysProof it is stated as a <code>placeholder</code> axiom, not yet proved.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## faithful embedding / Hauptvermutung {#faithful-embedding}

<p class="entry-definition">A <em>faithful embedding</em> maps a <a href="#causal-set">causal set</a> into a Lorentzian manifold so that the discrete order matches the causal order and the number of elements in any region $\approx$ its spacetime volume $V$ in fundamental units. The Hauptvermutung asserts any two manifolds a causet faithfully embeds into are approximately isometric; Malament's theorem (1977) supplies the rigidity half (causal isomorphism $\Rightarrow$ conformal isometry). In <code>PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean</code> the embedding is defined and order-preservation/reflection are proved, but <code>LorentzianManifold</code> is axiomatized and the three deep results (Hauptvermutung, Malament, Kleitman–Rothschild) are carried by named <code>*.placeholder</code> axioms — stated, not proved here. Related: <a href="#pregeometry">pregeometry</a>, <a href="#triangle">triangle</a>.</p>
<!--P:faithful-embedding--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M10 58 Q26 36 42 48 T72 40" stroke="var(--heading)" stroke-width="2.2"></path><circle cx="18" cy="52" fill="currentColor" r="2" stroke="none"></circle><circle cx="30" cy="43" fill="currentColor" r="2" stroke="none"></circle><circle cx="42" cy="48" fill="currentColor" r="2" stroke="none"></circle><circle cx="54" cy="45" fill="currentColor" r="2" stroke="none"></circle><circle cx="66" cy="41" fill="currentColor" r="2" stroke="none"></circle><circle cx="24" cy="60" fill="currentColor" r="2" stroke="none"></circle><circle cx="48" cy="55" fill="currentColor" r="2" stroke="none"></circle><path d="M18 52 L30 43 L42 48 L54 45 L66 41" stroke="var(--accent2)" stroke-dasharray="2 3" stroke-width="1.2"></path></svg></div><p class="plain-text">Picture a pointillist painting: up close it is just thousands of dots, yet step back and a smooth landscape emerges — and crucially, only <strong>one</strong> landscape, not many. A <strong>faithful embedding</strong> asks the same of a causal set: drop its discrete "happens-before" dots into a smooth spacetime so the order matches the light-cone causality and a region's element-count $\approx$ its volume $V$. The <strong>Hauptvermutung</strong> (German for "main conjecture") is the promise that the dots fix the picture essentially uniquely — any two manifolds they faithfully fit into are approximately the same shape — with Malament's 1977 theorem supplying the rigidity half. PhysProof defines the embedding and proves order-preservation, but the three deep results ride on named <code>placeholder</code> axioms.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Benincasa–Dowker action {#benincasa-dowker-action}

<p class="entry-definition">The Benincasa–Dowker construction uses weighted counts of causal-set order intervals to define a discrete action motivated by continuum curvature.</p>
<p class="entry-scope">Continuum correspondence involves dimension, density, boundary treatment and limiting assumptions. Counting those intervals in a finite model does not alone prove equality with the Einstein–Hilbert action.</p>

<p>Source: <code>PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## classical sequential growth {#classical-sequential-growth}

<p class="entry-definition">Classical sequential growth (CSG) is the causal-set analog of a path integral: a stochastic birth process building a labelled <a href="#causal-set">causal set</a> under two constraints — <em>Bell causality</em> (transition probabilities depend only on the past of the new element) and <em>general covariance</em> (probabilities depend only on the unlabelled order). In <code>PhysProof/Foundations/Pregeometry/ClassicalSequentialGrowth.lean</code> the supporting structures (<code>BellCausality</code>, <code>GeneralCovariance</code>, causet-preservation) are defined and several supporting theorems proved; the Rideout–Sorkin classification of all admissible growth laws is carried by the named axiom <code>RideoutSorkinClassificationHolds.placeholder</code> — the classification is stated, not proved here. Related: <a href="#faithful-embedding">faithful embedding</a>, <a href="#pregeometry">pregeometry</a>.</p>
<!--P:classical-sequential-growth--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="20" cy="60" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="60" fill="currentColor" r="3" stroke="none"></circle><circle cx="30" cy="40" fill="currentColor" r="3" stroke="none"></circle><path d="M22 58 L29 43" stroke="var(--accent2)" stroke-width="1.4"></path><path d="M38 58 L31 43" stroke="var(--accent2)" stroke-width="1.4"></path><circle cx="52" cy="22" fill="none" r="3.4" stroke="var(--ok)"></circle><path d="M31 38 L50 25" stroke="var(--ok)" stroke-dasharray="3 3"></path><path d="M42 58 L51 26" stroke="var(--ok)" stroke-dasharray="3 3"></path><path d="M58 22 L66 22 M62 18 L62 26" stroke="var(--ok)" stroke-width="1.6"></path></svg></div><p class="plain-text">Instead of painting a whole mural at once, imagine building it one tile at a time, where each new tile must declare which earlier tiles it rests upon — and it may only rest on tiles already "in its past," never ones beside it. <strong>Classical sequential growth</strong> grows a universe this way, a stochastic birth process where each new event chooses its ancestors. Two demands tame the randomness: <strong>Bell causality</strong> (your birth odds depend only on the past you can reach) and <strong>general covariance</strong> (the labels you added are fiction — only the unlabelled order is real). The Rideout-Sorkin result that these constraints pin the growth law to essentially one parametric family is carried in PhysProof as a named <code>placeholder</code> axiom.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Page–Wootters mechanism {#page-wootters}

<p class="entry-definition">The Page–Wootters mechanism describes relational time by conditioning a joint stationary quantum state on a clock subsystem. Under suitable state and Hamiltonian assumptions, the remaining subsystem exhibits evolution relative to the clock reading.</p>
<p class="entry-scope">An optical demonstration tests a specified realization, not emergence of cosmological time in general. PhysProof’s associated validation entries encode benchmark intervals; their consistency proofs do not by themselves derive the mechanism.</p>

<p>Source: <code>PhysProof/Validation/PageWoottersTimeEmergenceTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Moreva 2014 (time from entanglement) {#moreva-2014}

<p class="entry-definition">Moreva and colleagues’ 2014 optical experiment explored the Page–Wootters account of relational time using correlated photons: conditioned subsystem behavior and global stationarity describe different observer arrangements.</p>
<p class="entry-scope">PhysProof stores numerical visibility and fidelity benchmarks attributed to this experiment. Source-token or axiom checks do not independently verify those numbers, the uncertainty model, or their mapping to the paper’s observer arrangements.</p>

<p>Source: <code>PhysProof/Validation/PageWoottersTimeEmergenceTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Cubitt–Perez-Garcia–Wolf undecidability {#cubitt-undecidability}

<p class="entry-definition">Cubitt–Pérez-García–Wolf establish undecidability of a spectral-gap decision problem for specified families of infinite quantum lattice systems encoded by finite data.</p>
<p class="entry-scope">A finite natural-number spectrum detector solves a different, decidable problem. Gapped is not universally equivalent to insulating, nor gapless to conducting; transport requires additional physical information.</p>

<p>Source: <code>PhysProof/Targets/SpectralGapUndecidability.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Montgomery pair correlation {#pair-correlation}

<p class="entry-definition">Montgomery's pair correlation conjecture (1973) states that the pair-correlation of zeta zeros matches the kernel $1 - \left(\tfrac{\sin \pi u}{\pi u}\right)^2$ of the Gaussian Unitary Ensemble (GUE) of random Hermitian matrices — the spectral fingerprint behind the <a href="#berry-keating">Berry–Keating</a> programme. In <code>PhysProof/Targets/RiemannHypothesis.lean</code> it is carried by an opaque <code>Prop</code> plus the named axiom <code>MontgomeryPairCorrelationHolds.placeholder</code> (the theorem <code>montgomeryPairCorrelation</code> discharges to that axiom); this is a typed placeholder, <strong>not</strong> a proof — Montgomery proved it only for a restricted class of test functions, and the full conjecture is open.</p>
<!--P:pair-correlation--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" x1="40" x2="40" y1="10" y2="70"></line><circle cx="40" cy="20" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="40" cy="33" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="40" cy="44" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="40" cy="58" fill="currentColor" r="2.6" stroke="none"></circle><path d="M14 60 Q22 60 26 48 Q30 36 38 36 Q46 36 50 48 Q54 60 62 60" stroke="var(--accent2)" stroke-width="1.6"></path><line stroke="var(--ok)" stroke-dasharray="3 3" stroke-width="1.4" x1="40" x2="54" y1="33" y2="33"></line><line stroke="var(--ok)" stroke-dasharray="3 3" stroke-width="1.4" x1="40" x2="54" y1="44" y2="44"></line></svg></div><p class="plain-text">Mark the heights of the Riemann zeta function's nontrivial zeros along their vertical line and ask how they are spaced — do they clump, spread evenly, or repel one another? Montgomery noticed (over tea with the physicist Dyson) that the spacings carry the same statistical fingerprint as the energy levels of a large <strong>random Hermitian matrix</strong>, the GUE ensemble, captured by the kernel $1-(\sin\pi u/\pi u)^2$. It's as if the zeros were the eigenvalues of some quantum operator nobody has ever written down — the dream behind the Berry–Keating programme. In PhysProof this is a typed <strong>placeholder</strong>, not a proof: Montgomery established it only for restricted test functions, and the full conjecture remains open.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Haag–Kastler axioms {#haag-kastler}

<p class="entry-definition">Haag–Kastler axioms organize a quantum field theory by algebras of observables assigned to spacetime regions, with conditions such as isotony, locality and covariance.</p>
<p class="entry-scope">Spacelike commutation does not forbid correlations. Wightman fields are operator-valued distributions requiring smearing; comparing the frameworks is not a comparison with literal well-defined point operators everywhere.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/HaagKastler.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## grand unification embeddings {#gut-embeddings}

<p class="entry-definition">The embedding $SU(3) \times SU(2) \times U(1) \hookrightarrow G$ must reproduce the observed fermion charges; in $Spin(10)$ one full generation (including a right-handed neutrino) fills a single 16-dimensional spinor. <code>PhysProof/Targets/GrandUnification.lean</code> is the project capstone: I verified by grep it has <strong>no open sorry proof term</strong> — the conditional-form headlines (<code>grand_unified_proof_su5</code>, <code>_spin10</code>, universality, bootstrap) take the Clay <a href="#mass-gap">mass gap</a> as a hypothesis and assemble it with proved facts, while <strong>exactly one local axiom</strong> remains (<code>BekensteinVerificationBoundHolds.placeholder</code>) and the $Spin(10)$ anomaly conjunct rides the named axiom <code>Spin10SpinorAnomalyFreeHolds.placeholder</code> (declared in <code>AnomalyCancellation.lean</code>). Not every assembled fact is proved: the first conjunct of <code>grand_unified_proof_spin10</code>, the Baez-Huerta commuting square, is <code>baez_huerta_commutative</code>, whose body is a private axiom in <code>Spin10Model.lean</code>, and since session 919 its two inclusion maps are registered degenerate statements, so trivial homomorphisms satisfy the conjunct and it asserts no embedding (see <a href="#spin10-gut">Spin(10) GUT</a>). See <a href="#gut">GUT</a>, <a href="#anomaly">anomaly</a>, <a href="#anomaly-cancellation">anomaly cancellation</a>, <a href="#higgs-mechanism">Higgs mechanism</a>.</p>
<!--P:gut-embeddings--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" r="30" stroke="var(--heading)" stroke-width="2.2"></circle><circle cx="31" cy="33" r="9" stroke="currentColor"></circle><circle cx="50" cy="31" r="7" stroke="var(--accent2)"></circle><circle cx="42" cy="52" r="6" stroke="var(--ok)"></circle></svg></div><p class="plain-text">Imagine three separate dials on a control panel — one labeled <code>SU(3)</code>, one <code>SU(2)</code>, one <code>U(1)</code> — each turning a different force. A grand unified theory bets these are really three knobs on one master dial that snapped apart as the universe cooled. The catch is that the master dial has to be wired so that every particle's electric charge comes out exactly as measured — and astonishingly, in <strong>Spin(10)</strong> a whole generation of matter (quarks, leptons, and a right-handed neutrino) slots perfectly into a single 16-slot <strong>spinor</strong>, like one tray that holds the entire set with no gaps. The embedding is the wiring diagram that drops the three small symmetries into the one big group without contradicting any known charge.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## anomaly cancellation {#anomaly-cancellation}

<p class="entry-definition">Anomaly cancellation is the vanishing of the relevant quantum obstruction to a classical symmetry, after combining all contributing fields or representations in the model.</p>
<p class="entry-scope">A numerical coefficient identity proves the encoded arithmetic. A full representation-theoretic or physical cancellation claim additionally needs the derivation, normalization and applicability of those coefficients.</p>

<p>Source: <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Higgs mechanism {#higgs-mechanism}

<p class="entry-definition">The Higgs mechanism describes how gauge-field and scalar excitations reorganize around a suitable vacuum, producing masses for some gauge bosons while preserving a consistent gauge description.</p>
<p class="entry-scope">Unbroken directions can remain massless, such as the electromagnetic photon in the electroweak model. Local gauge redundancy does not literally disappear, and a classical symmetry-breaking picture needs the appropriate quantum interpretation.</p>

<p>Source: <code>PhysProof/Physics/GUT/SymmetryBreaking.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Gribov ambiguity {#gribov-ambiguity}

<p class="entry-definition">Gribov ambiguity is the existence of multiple gauge-equivalent configurations satisfying a proposed gauge-fixing condition. Global gauge fixing can have topological obstructions.</p>
<p class="entry-scope">The precise result depends on spacetime, boundary conditions and the gauge group. Abelian theories do not universally possess a trivial global slice, and Faddeev–Popov ghosts are not explained solely by the Gribov obstruction.</p>

<p>Source: <code>PhysProof/Geometry/FiberBundle/GaugeTransformation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## instanton {#instanton}

<p class="entry-definition">An instanton is a finite-action Euclidean field configuration solving the relevant field equations; in four-dimensional Yang–Mills theory important examples are self-dual or anti-self-dual connections.</p>
<p class="entry-scope">The instanton moduli space is the solution space modulo gauge transformations. The quotient of all connections by gauge transformations is a larger space and is not itself the instanton moduli space.</p>

<p>Source: <code>PhysProof/Geometry/FiberBundle/GaugeQuotient.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## commutator · CCR / CAR {#ccr-car}

<p class="entry-definition">Canonical commutation relations (CCR) describe bosonic creation and annihilation operators; canonical anticommutation relations (CAR) describe fermionic ones.</p>
<p class="entry-scope">Bosonic CCR require careful unbounded-operator domains; bounded Weyl relations provide an alternative formulation. Fermionic CAR admit bounded creation/annihilation operators. These domain situations should not be conflated.</p>

<p>Source: <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## def (Lean definition) {#lean-def}

<p class="entry-definition"><code>def</code> introduces a named Lean definition with a value and a type. Its value can be data, a function or a proof of a proposition.</p>
<p class="entry-scope">Definitions participate in definitional equality, subject to transparency rules during elaboration. <code>noncomputable</code> affects executable code generation; it does not make a definition unavailable to the logic.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Definitions/" target="_blank" rel="noopener">Lean Language Reference</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## theorem / lemma / example {#lean-theorem}

<p class="entry-definition">A Lean theorem or lemma declares a proof term of a proposition. An <code>example</code> checks a term without exporting a named declaration for reuse.</p>
<p class="entry-scope">Kernel acceptance means the term has the stated type under its environment and assumptions. It does not certify a specification’s intent or remove admitted axioms and sorry dependencies.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## structure (record type) {#lean-structure}

<p class="entry-definition"><code>structure</code> declares a record type with named fields, generating a single constructor and one projection per field; it is the canonical product type and supports extension via <code>extends</code>. A <a href="#lean-class"><code>class</code></a> is a <code>structure</code> additionally marked for instance resolution, and terms are introduced with the <a href="#anonymous-constructor"><code>⟨⟩</code> anonymous constructor</a>.</p>
<!--P:lean-structure--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="48" rx="4" stroke="var(--heading)" width="48" x="16" y="16"></rect><line stroke="var(--rule)" x1="16" x2="64" y1="32" y2="32"></line><line stroke="var(--rule)" x1="16" x2="64" y1="48" y2="48"></line><line stroke="var(--fg-dim)" x1="24" x2="34" y1="24" y2="24"></line><circle cx="52" cy="24" fill="var(--ok)" r="2.5" stroke="none"></circle><line stroke="var(--fg-dim)" x1="24" x2="34" y1="40" y2="40"></line><circle cx="52" cy="40" fill="var(--ok)" r="2.5" stroke="none"></circle><line stroke="var(--fg-dim)" x1="24" x2="34" y1="56" y2="56"></line><circle cx="52" cy="56" fill="var(--ok)" r="2.5" stroke="none"></circle></svg></div><p class="plain-text">A <strong><code>structure</code></strong> is like a labeled form: each blank has a name and a type, and to fill one out you supply a value for every field at once. In Lean a <code>structure</code> bundles several pieces of data into one record type and auto-generates <strong>projection</strong> functions to read each field back out. You build a term with the <a href="#anonymous-constructor">anonymous constructor</a> <code>⟨...⟩</code>, listing field values in order. PhysProof uses structures constantly — <a href="#physical-aware-system"><code>PhysicalAwareSystem</code></a> packages the data a system needs to be tested for awareness, and a <a href="#measurement-struct"><code>Measurement</code></a> bundles a value with its uncertainty. A <a href="#lean-class"><code>class</code></a> is just a structure that Lean additionally registers for automatic instance search, so the plain <code>structure</code> is the more general, more common cousin.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## inductive (inductive type) {#lean-inductive}

<p class="entry-definition"><code>inductive</code> declares a type by a finite list of constructors, from which Lean derives a recursor/eliminator implementing structural recursion and induction; it subsumes enumerations, recursive types like <code>Nat</code> and <code>List</code>, and <code>Prop</code>-valued data. Case analysis uses <a href="#match-pattern"><code>match</code></a> or the <a href="#tactic-induction"><code>induction</code> tactic</a>, and a <a href="#lean-structure"><code>structure</code></a> is the single-constructor special case.</p>
<!--P:lean-inductive--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="18" r="5" stroke="var(--heading)"></circle><line stroke="var(--rule)" x1="40" x2="22" y1="23" y2="38"></line><line stroke="var(--rule)" x1="40" x2="58" y1="23" y2="38"></line><circle cx="20" cy="44" r="5" stroke="var(--accent2)"></circle><circle cx="60" cy="44" r="5" stroke="var(--accent2)"></circle><line stroke="var(--rule)" x1="60" x2="60" y1="49" y2="60"></line><circle cx="60" cy="66" r="5" stroke="var(--ok)"></circle><circle cx="40" cy="58" fill="currentColor" r="3" stroke="none"></circle></svg></div><p class="plain-text">An <strong><code>inductive</code></strong> type is like a complete LEGO parts catalogue: it lists every allowed brick (the <strong>constructors</strong>), and every value of the type is built by snapping those bricks together — nothing else exists. This is how Lean defines plain enums, the natural numbers <code>Nat</code> (<code>zero</code> and <code>succ</code>), <code>List</code>, and even logical connectives. Lean auto-generates a <strong>recursor</strong>, which is what lets you do case analysis with <a href="#match-pattern"><code>match</code></a> and proof by <a href="#tactic-induction"><code>induction</code></a>. In PhysProof the <a href="#revelephant">In-Verse Elephant</a> work defines <code>Phenomenon</code> (five named cases) and <code>RevElephantGap</code> as inductives, turning a paper's taxonomy into kernel-checkable data. Where a <a href="#lean-structure"><code>structure</code></a> is one constructor with many fields, an inductive is many constructors.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## class / instance (typeclasses) {#lean-class}

<p class="entry-definition"><code>class</code> declares a <a href="#lean-structure"><code>structure</code></a> registered for typeclass resolution; <code>instance</code> declarations populate the resolution database and are selected automatically by the elaborator from the expected type, typically threaded through <a href="#implicit-arguments">instance-implicit arguments</a> <code>[C α]</code>. Multiple defeq-incompatible instances for one goal produce an <a href="#instance-diamond">instance diamond</a>.</p>
<!--P:lean-class--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="16" rx="3" stroke="var(--heading)" width="24" x="28" y="12"></rect><line stroke="var(--rule)" x1="40" x2="40" y1="28" y2="40"></line><line stroke="var(--rule)" x1="40" x2="20" y1="40" y2="40"></line><line stroke="var(--rule)" x1="40" x2="60" y1="40" y2="40"></line><line stroke="var(--rule)" x1="20" x2="20" y1="40" y2="54"></line><line stroke="var(--rule)" x1="60" x2="60" y1="40" y2="54"></line><rect height="14" rx="2" stroke="var(--ok)" width="16" x="12" y="54"></rect><rect height="14" rx="2" stroke="var(--fg-dim)" width="16" x="52" y="54"></rect><path d="M16 61 L19 64 L24 58" stroke="var(--ok)"></path></svg></div><p class="plain-text">A <strong><code>class</code></strong> is like a wall socket standard: it fixes the <em>shape</em> of a plug (the interface), and any device that matches can plug in without you wiring it by hand. In Lean a <code>class</code> is a <a href="#lean-structure"><code>structure</code></a> flagged for automatic search, and an <strong><code>instance</code></strong> is a concrete implementation the elaborator finds on its own, dispatched by type. That is how <code>1 + 1</code> knows which <code>Add</code> to use without you naming it. PhysProof marks <a href="#testable-prediction-class"><code>TestablePrediction</code></a> as a class so each empirical benchmark registers as a findable instance. When two valid instances disagree on the same goal you get an <a href="#instance-diamond">instance diamond</a>, a real source of bugs.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## abbrev (reducible abbreviation) {#lean-abbrev}

<p class="entry-definition"><code>abbrev</code> creates a reducible abbreviation that elaboration and simplification can unfold readily. An ordinary <code>def</code> has different default transparency behavior.</p>
<p class="entry-scope">An ordinary definition is not a sealed opaque constant: kernel definitional equality can unfold it. Reducibility annotations guide elaboration and tactics and must be distinguished from true opacity.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Definitions/" target="_blank" rel="noopener">Lean Language Reference</a></p>
<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Definitions/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## noncomputable {#lean-noncomputable}

<p class="entry-definition"><code>noncomputable</code> allows a definition that depends on constructions for which Lean does not generate executable code, such as a classical choice implementation.</p>
<p class="entry-scope">The marker is not proof that the mathematical object is inherently uncomputable. For example √2 has effective rational approximations even when a particular real-number definition uses noncomputable library operations.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Modifiers/" target="_blank" rel="noopener">Lean Language Reference</a></p>
<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Recursive-Definitions/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## opaque (sealed constant) {#lean-opaque}

<p class="entry-definition"><code>opaque</code> declares a constant whose implementation does not unfold by the kernel’s definitional reduction. It is distinct from an admitted axiom.</p>
<p class="entry-scope">Opacity does not establish that a proposition is substantive, satisfiable or scientifically meaningful. An opaque proposition plus an axiom asserting it remains an assumption; hiding the name’s implementation supplies no proof.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Definitions/" target="_blank" rel="noopener">Lean Language Reference</a></p>
<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Definitions/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## partial (partial definition) {#lean-partial}

<p class="entry-definition">A <code>partial</code> definition allows recursive computation without a termination proof in the ordinary total-definition framework. Its return type must be inhabited, and its executable implementation can diverge.</p>
<p class="entry-scope">In logic it is treated through an opaque constant rather than usable unfolding equations. One can reason abstractly about the constant, but the partial implementation alone does not supply its defining equation as a theorem or prove inherent undecidability. The separate <code>partial_fixpoint</code> mechanism can supply defining equations and must not be conflated with ordinary <code>partial</code>.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Recursive-Definitions/" target="_blank" rel="noopener">Lean Language Reference</a></p>
<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Recursive-Definitions/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## namespace / open / section / variable {#lean-namespace}

<p class="entry-definition">Scoping commands: <code>namespace N ... end N</code> qualifies declared names with <code>N.</code>; <code>open N</code> imports those short names into the current scope; <code>section ... end</code> bounds a lexical region; and <code>variable (x : T)</code> declares parameters automatically inserted into any later <a href="#lean-def">def</a> or <a href="#lean-theorem">theorem</a> that references them — purely organizational, with no logical content.</p>
<!--P:lean-namespace--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M16 20 h20 l4 6 h24 v34 h-48 z" stroke="var(--heading)"></path><line stroke="var(--fg-dim)" x1="16" x2="64" y1="32" y2="32"></line><circle cx="26" cy="44" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="40" cy="44" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="54" cy="44" fill="currentColor" r="2.5" stroke="none"></circle><line stroke="var(--rule)" stroke-dasharray="3 3" x1="22" x2="58" y1="54" y2="54"></line><path d="M58 24 l6 -3 M58 28 l8 0" stroke="var(--ok)"></path></svg></div><p class="plain-text">These are the filing-cabinet commands of Lean: a folder labels everything inside it, opening a folder spreads its contents on your desk, a paperclip groups loose pages, and a sticky note attaches a shared assumption to every page that follows. <strong>namespace</strong> prefixes the names you declare, <strong>open</strong> pulls names into scope so you can drop the prefix, <strong>section</strong> delimits a region, and <strong>variable</strong> declares parameters auto-bound to later declarations that mention them. None of these prove anything — they only organize names and shared context so files stay readable. PhysProof's large modules lean on them heavily to keep operator and gauge-theory definitions tidy.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## mutual (mutual recursion) {#lean-mutual}

<p class="entry-definition">A mutual block defines related declarations together, for example mutually recursive functions or inductive families, subject to the applicable termination and positivity rules.</p>
<p class="entry-scope">Mutual recursion is a programming and type-definition mechanism. It is not by itself an instance or proof of a diagonal fixed-point theorem.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## deriving (instance derivation) {#lean-deriving}

<p class="entry-definition">Appended as <code>deriving C₁, C₂, ...</code> to a <a href="#lean-structure">structure</a> or <a href="#lean-inductive">inductive</a> declaration, it invokes registered deriving handlers to synthesize the named <a href="#lean-class">type-class</a> instances (e.g. <code>DecidableEq</code>, <code>Repr</code>, <code>Inhabited</code>); a derived <code>DecidableEq</code> in particular supplies the decision procedure that the <a href="#tactic-decide">decide</a> tactic discharges goals with.</p>
<!--P:lean-deriving--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="16" rx="2" stroke="var(--heading)" width="20" x="30" y="12"></rect><circle cx="40" cy="20" fill="currentColor" r="2.5" stroke="none"></circle><line stroke="var(--fg-dim)" x1="40" x2="40" y1="28" y2="38"></line><line stroke="var(--fg-dim)" x1="22" x2="58" y1="38" y2="38"></line><line stroke="var(--fg-dim)" x1="22" x2="22" y1="38" y2="44"></line><line stroke="var(--fg-dim)" x1="40" x2="40" y1="38" y2="44"></line><line stroke="var(--fg-dim)" x1="58" x2="58" y1="38" y2="44"></line><rect height="12" rx="2" stroke="var(--ok)" width="14" x="15" y="44"></rect><rect height="12" rx="2" stroke="var(--ok)" width="14" x="33" y="44"></rect><rect height="12" rx="2" stroke="var(--ok)" width="14" x="51" y="44"></rect></svg></div><p class="plain-text">Buy a new appliance and it arrives with the standard plug, manual, and warranty already attached — you didn't have to make those yourself. <strong>deriving</strong> tells Lean to auto-generate the routine instances a type usually needs, such as <code>DecidableEq</code> (a way to test equality), <code>Repr</code> (how to print it), or <code>Inhabited</code> (a default element). Writing those by hand is pure boilerplate, so a single <code>deriving</code> clause on a structure or inductive saves dozens of lines. In PhysProof, deriving <code>DecidableEq</code> is what lets concrete finite objects be checked by the <a href="#tactic-decide">decide</a> tactic.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Prop / Type / Sort (universes) {#prop-type-sort}

<p class="entry-definition">Lean universes use <code>Sort u</code>; <code>Prop</code> is <code>Sort 0</code> and <code>Type u</code> is <code>Sort (u+1)</code>. A natural number has type Nat, and Nat itself lives in Type 0.</p>
<p class="entry-scope">Lean’s universes are not cumulative by default. Explicit lifting constructions can move values between suitable sorts; propositions also obey proof irrelevance and restricted elimination rules.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/The-Type-System/Universes/" target="_blank" rel="noopener">Lean Language Reference</a></p>
<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/The-Type-System/Universes/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## universe polymorphism / Type* {#universe-polymorphism}

<p class="entry-definition">A <strong>universe-polymorphic</strong> declaration is parameterized over universe variables (declared via <code>universe u</code> or the anonymous <code>Type*</code>), so it elaborates at every concrete level instance. <code>ULift.{v} α</code> embeds a type from <a href="#prop-type-sort">a lower universe</a> into a higher one to resolve level constraints, at the cost of a wrapper constructor. Mathlib relies on this pervasively; <code>PUnit</code>/<code>PEmpty</code> (see <a href="#pempty-punit">PEmpty / PUnit</a>) are the polymorphic versions of <code>Unit</code>/<code>Empty</code>.</p>
<!--P:universe-polymorphism--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80">
<line stroke="var(--rule)" x1="40" x2="40" y1="12" y2="68"></line>
<circle cx="40" cy="22" r="4" stroke="var(--heading)"></circle>
<circle cx="40" cy="40" r="4" stroke="var(--ok)"></circle>
<circle cx="40" cy="58" r="4" stroke="var(--accent2)"></circle>
<path d="M18 22 H36" stroke="var(--fg-dim)"></path>
<path d="M18 40 H36" stroke="var(--fg-dim)"></path>
<path d="M18 58 H36" stroke="var(--fg-dim)"></path>
<rect height="12" stroke="var(--ok)" width="10" x="8" y="34"></rect>
<path d="M44 22 H62 M44 40 H62 M44 58 H62" stroke="var(--fg-dim)" stroke-dasharray="2 3"></path>
<text fill="var(--heading)" font-size="8" stroke="none" x="63" y="42">u</text>
</svg></div><p class="plain-text">A good cookie-cutter stamps the same shape into dough whether the slab is thin or thick. <strong>Universe polymorphism</strong> lets one Lean definition be generic over universe <em>levels</em>: writing <code>universe u</code> and using <code>Type*</code> means the same lemma serves <code>Type 0</code>, <code>Type 1</code>, and every level above without rewriting it. When two pieces of code expect different levels, <code>ULift</code> wraps a small type so it fits inside a bigger universe, dodging level-mismatch errors. This keeps Mathlib's hierarchy reusable instead of duplicated once per level, which is exactly why PhysProof can borrow general algebra at the level its physics objects happen to inhabit.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## proof irrelevance {#proof-irrelevance}

<p class="entry-definition">Proof irrelevance means Lean treats any two proofs of the same proposition as definitionally equal. The identity of a proof cannot carry distinguishable data.</p>
<p class="entry-scope">This is not a ban on every elimination from Prop to Type. Singleton elimination, including equality transport and elimination of False, is supported; extracting a witness from an arbitrary existential is a different issue.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/The-Type-System/Inductive-Types/" target="_blank" rel="noopener">Lean Language Reference</a></p>
<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/The-Type-System/Propositions/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## dependent function type ($\Pi$ / $\forall$) {#pi-type}

<p class="entry-definition">A <strong>dependent function (Π / Pi) type</strong> <code>(x : α) → β x</code> is the type of functions whose codomain <code>β x</code> varies with the argument; when <code>β</code> is constant it degenerates to the simple arrow. The <a href="#quantifiers">universal quantifier</a> <code>∀ x, p x</code> is exactly a Π-type valued in <a href="#prop-type-sort">Prop</a>, inhabited by a <a href="#lambda-fun">lambda</a> <code>fun x =&gt; ⟨proof of p x⟩</code>. This is the function-type half of <a href="#curry-howard">Curry-Howard</a>; its pair-type dual is <a href="#sigma-subtype">the Σ type</a>.</p>
<!--P:pi-type--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80">
<circle cx="22" cy="24" fill="currentColor" r="3" stroke="none"></circle>
<circle cx="22" cy="40" fill="currentColor" r="3" stroke="none"></circle>
<circle cx="22" cy="56" fill="currentColor" r="3" stroke="none"></circle>
<path d="M26 24 H54" stroke="var(--fg-dim)"></path>
<path d="M26 40 H54" stroke="var(--fg-dim)"></path>
<path d="M26 56 H54" stroke="var(--fg-dim)"></path>
<rect height="12" rx="2" stroke="var(--heading)" width="14" x="56" y="18"></rect>
<rect height="12" rx="2" stroke="var(--ok)" width="14" x="56" y="34"></rect>
<rect height="12" rx="2" stroke="var(--accent2)" width="14" x="56" y="50"></rect>
<text fill="var(--heading)" font-size="8" stroke="none" text-anchor="middle" x="40" y="15">Π</text>
</svg></div><p class="plain-text">A vending machine where each button drops a <em>different kind</em> of item — press "chips" and you get a bag, press "water" and you get a bottle, not just one fixed product. A <strong>dependent function type</strong>, written <code>(x : α) → β x</code>, is a function whose output <em>type</em> may depend on the input value, generalizing the ordinary arrow $A \to B$ where the codomain is fixed. The universal quantifier <code>∀ x, p x</code> is literally this same type landing in <a href="#prop-type-sort">Prop</a>: a proof of $\forall x, p~x$ is a function sending each $x$ to a proof of $p~x$. This propositions-as-types identification is the <a href="#curry-howard">Curry-Howard</a> heart of Lean, so PhysProof builds and applies universal physics laws as plain functions.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## $\Sigma$ / Subtype ($\{x // p~x\}$) {#sigma-subtype}

<p class="entry-definition">A dependent pair stores a value together with a second value whose type depends on the first. A subtype stores a value together with a proof that it satisfies a predicate.</p>
<p class="entry-scope">Lean’s <code>Sigma</code> has Type-valued fibers; <code>PSigma</code> allows Sort-valued fibers. <code>Subtype</code> is its own proof-field structure, analogous to a dependent pair rather than literally a Sigma abbreviation.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## implicit / instance / explicit arguments {#implicit-arguments}

<p class="entry-definition">Lean binder syntax controls argument-passing: <code>()</code> explicit, <code>{}</code> implicit (solved by <a href="#elaboration">elaboration</a>/unification), <code>[]</code> instance (resolved by <a href="#lean-class">typeclass</a> search), and <code>⦃⦄</code> strict-implicit (deferred until a subsequent explicit argument appears). Implicit and instance binders are filled by the elaborator rather than the caller, which also drives <a href="#coercion">coercion</a> insertion; misconfigured instances are the source of the <a href="#instance-diamond">instance diamond</a> hazard.</p>
<!--P:implicit-arguments--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80">
<path d="M16 22 q-4 4 0 8" stroke="var(--heading)"></path>
<path d="M28 22 q4 4 0 8" stroke="var(--heading)"></path>
<text fill="var(--heading)" font-size="7" stroke="none" text-anchor="middle" x="22" y="29">x</text>
<text fill="var(--fg-dim)" font-size="5" stroke="none" text-anchor="middle" x="22" y="40">expl</text>
<path d="M36 22 v8 M48 22 v8" stroke="var(--ok)"></path>
<text fill="var(--ok)" font-size="7" stroke="none" text-anchor="middle" x="42" y="29">a</text>
<text fill="var(--fg-dim)" font-size="5" stroke="none" text-anchor="middle" x="42" y="40">impl</text>
<path d="M56 22 v8 M68 22 v8" stroke="var(--accent2)"></path>
<path d="M58 22 v8 M66 22 v8" stroke="var(--accent2)"></path>
<text fill="var(--accent2)" font-size="6" stroke="none" text-anchor="middle" x="62" y="29">i</text>
<text fill="var(--fg-dim)" font-size="5" stroke="none" text-anchor="middle" x="62" y="40">inst</text>
<path d="M14 54 H70" stroke="var(--rule)"></path>
<path d="M22 60 v6" stroke="var(--heading)"></path>
<path d="M42 60 v6" stroke="var(--ok)" stroke-dasharray="2 2"></path>
<path d="M62 60 v6" stroke="var(--accent2)" stroke-dasharray="2 2"></path>
</svg></div><p class="plain-text">Ordering coffee, you say "large oat latte" out loud but the barista silently infers the cup size band and that it goes on your usual tab — some details you state, others the system fills in. Lean binders work the same way: <code>(x : α)</code> is <strong>explicit</strong> (you pass it), <code>{x : α}</code> is <strong>implicit</strong> (inferred by unification from later arguments), <code>[inst : C α]</code> is an <strong>instance</strong> argument (found by typeclass search), and <code>⦃x⦄</code> is <em>strict-implicit</em> (held back until something forces it). These braces are why a Mathlib call often looks far shorter than its full signature — the type and the algebraic structure are recovered automatically. In PhysProof this is what keeps a Hilbert-space lemma readable instead of drowning in inferred scalar fields and norms.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## coercion ($\uparrow$, Coe ) {#coercion}

<p class="entry-definition">A coercion is a function (registered through the <code>Coe</code> / <code>CoeTC</code> type classes) that the <a href="#elaboration">elaborator</a> inserts automatically when the expected and actual types mismatch, displayed as $\uparrow$. It is a special case of how <a href="#implicit-arguments">implicit arguments</a> and unification are resolved, and arithmetic over coerced numerals across <a href="#rclike">RCLike</a> fields is normalized by <a href="#tactic-norm-num">norm_num</a> / push_cast.</p>
<!--P:coercion--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="22" rx="3" stroke="var(--fg-dim)" width="22" x="14" y="44"></rect><circle cx="56" cy="55" r="11" stroke="var(--heading)"></circle><text fill="var(--fg-dim)" font-size="13" stroke="none" x="22" y="60">N</text><text fill="var(--heading)" font-size="13" stroke="none" x="51" y="60">R</text><path d="M37 55 h7" stroke="var(--accent2)"></path><path d="M44 32 l0 -14 m-5 6 l5 -6 5 6" stroke="var(--ok)"></path><circle cx="44" cy="26" fill="var(--ok)" r="1.6" stroke="none"></circle></svg></div><p class="plain-text">Imagine handing a cashier a stack of dollar bills when the price tag is written in cents — without thinking, you mentally convert, and the transaction just works. A <strong>coercion</strong> is that silent, automatic conversion in Lean: when a value of one type appears where another is expected (a natural number $\mathbb{N}$ where a real $\mathbb{R}$ is wanted, or a subtype element where its base type is wanted), the <strong>elaborator</strong> inserts the cast for you. Lean displays the inserted cast with a small up-arrow $\uparrow$, and looks it up via the <code>Coe</code> type class. Coercions can chain (a $\mathbb{N} \to \mathbb{Z} \to \mathbb{Q} \to \mathbb{R}$ ladder), which is why a counting number can sit quietly in a formula full of reals. In PhysProof this keeps spectral and entropy statements readable, though the hidden arrows sometimes need <code>push_cast</code> or <code>norm_num</code> to untangle.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## rfl / definitional equality {#rfl-defeq}

<p class="entry-definition"><code>rfl</code> proves equality when the two sides are definitionally equal by Lean’s computation rules. Definitional equality differs from an equality requiring an explicit theorem.</p>
<p class="entry-scope">Kernel reduction is distinct from compiled native evaluation. <code>native_decide</code> uses a native trust bridge; elaborator transparency settings also differ from the kernel’s definitional equality.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Tactic-Proofs/Tactic-Reference/" target="_blank" rel="noopener">Lean Language Reference</a></p>
<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Definitions/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Eq / $=$ / HEq {#propositional-equality}

<p class="entry-definition">Propositional equality is the inductive type <code>Eq : α → α → Prop</code> with single constructor <code>rfl</code>; it is eliminated by substitution (the $\blacktriangleright$ operator and the <a href="#tactic-rw">rw</a> tactic). <code>HEq</code> relates terms of definitionally distinct types where dependent indices obstruct a homogeneous <code>=</code>; both reduce to <a href="#rfl-defeq">rfl</a> in the trivial case, and equality of proofs themselves is collapsed by <a href="#proof-irrelevance">proof irrelevance</a>.</p>
<!--P:propositional-equality--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="30" r="6" stroke="var(--heading)"></circle><circle cx="58" cy="30" r="6" stroke="var(--heading)"></circle><path d="M28 30 h24" stroke="var(--accent2)"></path><path d="M48 26 l4 4 -4 4" stroke="var(--accent2)"></path><path d="M32 24 l16 0 M32 36 l16 0" stroke="var(--ok)"></path><circle cx="22" cy="58" r="6" stroke="var(--fg-dim)"></circle><rect height="12" stroke="var(--fg-dim)" width="12" x="50" y="52"></rect><path d="M28 58 h22" stroke="var(--bad)" stroke-dasharray="3 3"></path></svg></div><p class="plain-text">Two parcels can carry identical contents even though they were shipped separately — proving they match takes opening both and comparing, not just glancing at the labels. <strong>Propositional equality</strong> is the inductive proposition <code>a = b</code> (the type <code>Eq a b</code>) whose only constructor is <code>rfl</code>; once you have such a proof you may substitute one side for the other using $\blacktriangleright$ or the <code>rw</code> tactic. Unlike definitional equality it can demand a real, multi-step argument. When dependent indices clash — two terms whose types are only equal after rewriting — Lean offers <code>HEq</code> (heterogeneous equality) to relate them across types. In PhysProof these are the workhorse for transporting facts about operators, measures and norms along established identities.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Iff / propext {#iff-propext}

<p class="entry-definition"><code>Iff P Q</code> is the structure bundling <code>P → Q</code> and <code>Q → P</code>; <code>propext : (a ↔ b) → a = b</code> is an axiom (one of Lean's three classical extras) promoting any such equivalence to <a href="#propositional-equality">propositional equality</a> on the propositions. It is therefore visible under <a href="#check-eval-print">#print axioms</a>, and together with <a href="#classical-choice">Classical.choice</a> forms part of the classical foundation many Mathlib results depend on.</p>
<!--P:iff-propext--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="28" r="7" stroke="var(--heading)"></circle><circle cx="56" cy="28" r="7" stroke="var(--heading)"></circle><path d="M31 24 h18 M49 24 l-4 -3 M49 24 l-4 3" stroke="var(--accent2)"></path><path d="M49 32 h-18 M31 32 l4 -3 M31 32 l4 3" stroke="var(--accent2)"></path><path d="M40 48 v6" stroke="var(--rule)"></path><circle cx="24" cy="62" r="5" stroke="var(--ok)"></circle><circle cx="56" cy="62" r="5" stroke="var(--ok)"></circle><path d="M29 62 h22" stroke="var(--ok)"></path></svg></div><p class="plain-text">If two switches are wired so that flipping either always flips the other, you can stop treating them as two switches and call them one. <code>Iff</code> is exactly that two-way wiring between propositions — <code>P ↔ Q</code> packages an implication each direction. <strong>Propositional extensionality</strong> (<code>propext</code>) is the bolder step: it is the axiom asserting that equivalent propositions are literally <em>equal</em>, so you may rewrite a <code>Prop</code> by an <code>Iff</code> just as you would rewrite by <code>=</code>. Because it is an asserted axiom rather than a proved theorem, it surfaces whenever you run <code>#print axioms</code> on a result that used it. In PhysProof this is what lets a clean equivalent restatement of a physical condition be slotted in transparently.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## funext / function extensionality {#funext}

<p class="entry-definition"><code>funext : (∀ x, f x = g x) → f = g</code> upgrades pointwise agreement to <a href="#propositional-equality">propositional equality</a> of functions; it is provable in Lean's type theory (from quotient/Eq machinery) and exposed by the <a href="#tactic-ext">ext</a> tactic. It is the dependent-function analogue of <a href="#iff-propext">propext</a>, and together they give the extensionality principles Mathlib assumes throughout.</p>
<!--P:funext--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="16" x2="66" y1="66" y2="66"></line><circle cx="26" cy="50" fill="var(--ok)" r="2.5" stroke="none"></circle><circle cx="40" cy="36" fill="var(--ok)" r="2.5" stroke="none"></circle><circle cx="54" cy="24" fill="var(--ok)" r="2.5" stroke="none"></circle><path d="M26 50 q14 -16 28 -26" stroke="var(--heading)"></path><path d="M26 50 q14 -16 28 -26" stroke="var(--accent2)" stroke-dasharray="2 3"></path><line stroke="var(--fg-dim)" stroke-dasharray="2 3" x1="26" x2="26" y1="50" y2="66"></line><line stroke="var(--fg-dim)" stroke-dasharray="2 3" x1="54" x2="54" y1="24" y2="66"></line></svg></div><p class="plain-text">Two vending machines are interchangeable if, for every button you could press, they dispense exactly the same snack — match on all inputs and they are the same machine. <strong>Function extensionality</strong> (<code>funext</code>) captures precisely that: two functions agreeing at every input are equal as functions. Lean provides it both as a theorem you can apply and as the <code>funext</code> / <code>ext</code> tactic that peels a goal <code>f = g</code> down to <code>∀ x, f x = g x</code>. It is the function-level companion to <code>propext</code>, which does the same job for propositions. In PhysProof it underlies countless equalities between operators, sequences and measures that are defined pointwise.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Classical.choice / excluded middle / Decidable {#classical-choice}

<p class="entry-definition"><code>Classical.choice</code> extracts a value from a proof that its type is nonempty. Lean also has propositional extensionality <code>propext</code> and the quotient-soundness principle <code>Quot.sound</code>; these form PhysProof’s usual accepted axiom trio.</p>
<p class="entry-scope">Excluded middle is derived, not a separate third axiom in that trio. A <code>Decidable</code> instance may be constructive or supplied noncomputably through classical logic; its existence alone is not an executable decision algorithm.</p>

<p>Source: <code>PhysProof/Util/AssertPureKernel.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## sorry / sorryAx {#sorry-keyword}

<p class="entry-definition"><code>sorry</code> is the term that elaborates to <code>sorryAx _ (synthetic := false)</code>, where <code>sorryAx (α : Sort u) (synthetic : Bool) : α</code> is a universe-polymorphic axiom producing an element of any type or proof of any proposition; <a href="#lean4">Lean 4</a> taints any declaration depending on it, so a transitive dependence on <code>sorry</code> always surfaces under <code>#print axioms</code> (see the <a href="#check-eval-print">#check / #eval / #print</a> inspection commands). PhysProof's <a href="#honest-count">honest-count</a> framework treats each open <code>sorry</code> as a tracked gap, not a closed proof.</p>
<!--P:sorry-keyword--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="44" rx="4" stroke="var(--fg-dim)" width="56" x="12" y="14"></rect><path d="M30 14 L30 30 A10 10 0 0 0 50 30 L50 14" stroke="var(--bad)"></path><line stroke="var(--bad)" stroke-dasharray="3 4" x1="40" x2="40" y1="30" y2="58"></line><path d="M22 58 L58 58" stroke="var(--rule)"></path><circle cx="40" cy="66" fill="var(--bad)" r="3" stroke="none"></circle><path d="M16 44 L24 44 M56 44 L64 44" stroke="var(--fg-dim)" stroke-width="1.4"></path></svg></div><p class="plain-text">Imagine a fire-escape door in a sealed building: you almost never want it, but it always opens, and it logs every time someone pushes it. <strong><code>sorry</code></strong> is Lean's one such escape hatch — write it and the kernel accepts <em>any</em> goal as proved, no questions asked. Crucially it is not silent: it is implemented as a built-in axiom called <code>sorryAx</code>, so every use shows up under <code>#print axioms</code> and is logged in the <a href="#sorry-db">sorry-db</a>. In PhysProof a $\texttt{sorry}$ is honest scaffolding — a typed placeholder for work not yet done — and the project's gold standard is a build that is both <strong>sorry-free</strong> and <strong>axiom-clean</strong>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## term mode vs tactic mode ( by ) {#term-tactic-mode}

<p class="entry-definition">Term mode writes a proof as a term directly inhabiting the goal type (a <a href="#lean-theorem">theorem</a> body); tactic mode is entered with <code>by</code>, where tactics manipulate an open goal whose unsolved holes are <a href="#metavariable">metavariables</a> until closed, e.g. by <a href="#tactic-exact">exact</a>. Since <code>by t</code> elaborates to a term, the modes interleave with no boundary.</p>
<!--P:term-tactic-mode--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="24" r="10" stroke="var(--ok)"></circle><path d="M20 24 L23 27 L29 21" stroke="var(--ok)" stroke-width="1.8"></path><rect height="52" rx="3" stroke="var(--heading)" width="24" x="44" y="14"></rect><line stroke="var(--fg-dim)" stroke-width="1.6" x1="49" x2="63" y1="24" y2="24"></line><line stroke="var(--fg-dim)" stroke-width="1.6" x1="49" x2="63" y1="34" y2="34"></line><line stroke="var(--fg-dim)" stroke-width="1.6" x1="49" x2="59" y1="44" y2="44"></line><path d="M34 30 L44 38" stroke="var(--rule)" stroke-dasharray="2 3"></path><circle cx="24" cy="54" fill="currentColor" r="3" stroke="none"></circle></svg></div><p class="plain-text">Think of two ways to assemble flat-pack furniture: hand over the finished piece directly, or follow a numbered instruction sheet step by step until it stands. A proof in Lean works the same way — you can give a <strong>term</strong> that <em>is</em> a value of the goal's type, or open a <strong>tactic</strong> block with <code>by</code> and run commands that whittle the goal down. The two are not rivals: <code>by ...</code> is itself just a term, so a tactic proof can sit anywhere a term is expected and term-mode and tactic-mode nest freely. PhysProof uses both — a one-line term where the witness is obvious, a <code>by</code> block where the argument needs scaffolding.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## $\langle~\rangle$ anonymous constructor {#anonymous-constructor}

<p class="entry-definition">$\langle \dots \rangle$ elaborates against the unique constructor of the expected single-constructor type — a <a href="#lean-structure">structure</a>, <code>And</code>, or the <a href="#sigma-subtype">sigma/subtype</a> packaging an existential (<a href="#quantifiers">quantifier</a>) witness with its proof — flattening nested brackets to match nested fields. The tactic analogue is <a href="#tactic-constructor">constructor</a>.</p>
<!--P:anonymous-constructor--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 16 C12 28 12 52 22 64" stroke="var(--heading)"></path><path d="M58 16 C68 28 68 52 58 64" stroke="var(--heading)"></path><circle cx="34" cy="40" fill="var(--accent2)" r="4" stroke="none"></circle><circle cx="46" cy="40" fill="var(--ok)" r="4" stroke="none"></circle><line stroke="var(--rule)" stroke-width="1.4" x1="40" x2="40" y1="34" y2="46"></line><path d="M30 28 L50 28 M30 52 L50 52" stroke="var(--fg-dim)" stroke-width="1.4"></path></svg></div><p class="plain-text">Picture a gift box where the wrapping tells you everything: you just drop the contents in and the box figures out which kind of present it is. The <strong>anonymous constructor</strong> $\langle a, b, \dots \rangle$ does this in Lean — it builds a value of whatever single-constructor type is expected (a structure, an <code>And</code>, an <code>Exists</code>, a subtype) without ever naming the constructor. It is the everyday way to package a <strong>witness with its proof</strong>: to prove $\exists x, P\,x$ you write $\langle a, h \rangle$, the value $a$ next to a proof $h : P\,a$. PhysProof leans on it constantly to assemble the conjunction-and-existential payloads its theorems return.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## fun / $\lambda$ (anonymous function) {#lambda-fun}

<p class="entry-definition"><code>fun x =&gt; t</code> constructs a function that maps x to t; dependent functions can have result types varying with x.</p>
<p class="entry-scope">Lambda abstraction is a key part of proof terms under Curry–Howard, but not every definition is a function: definitions can also name numbers, structures, types and other data.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## let / have (term-level bindings) {#let-have-term}

<p class="entry-definition"><code>let</code> introduces a local definition, while <code>have</code> introduces an intermediate term or proof for use in the following body.</p>
<p class="entry-scope">The final declaration’s term can retain dependencies on the supplied value or proof. A local binding does not imply its evidence is discarded from the axiom-dependency analysis.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## match / pattern matching {#match-pattern}

<p class="entry-definition"><code>match e with | c₁ a =&gt; …</code> performs case analysis over the constructors of an <a href="#lean-inductive">inductive type</a>, binding constructor arguments, and is elaborated to applications of that type's recursor (eliminator). The tactic analogue that destructs a hypothesis is <a href="#tactic-obtain">obtain</a> / rcases.</p>
<!--P:match-pattern--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="18" fill="var(--heading)" r="5" stroke="none"></circle><path d="M40 23 L22 40 M40 23 L58 40" stroke="var(--rule)"></path><rect height="16" rx="2" stroke="var(--accent2)" width="20" x="12" y="42"></rect><rect height="16" rx="2" stroke="var(--ok)" width="20" x="48" y="42"></rect><circle cx="22" cy="50" fill="var(--accent2)" r="2.6" stroke="none"></circle><circle cx="58" cy="50" fill="var(--ok)" r="2.6" stroke="none"></circle><path d="M18 64 L26 64 M54 64 L62 64" stroke="var(--fg-dim)" stroke-width="1.4"></path></svg></div><p class="plain-text">Think of a postal sorter that looks at each parcel's label and routes it down exactly one chute — domestic here, international there — and along the way reads off the address written on it. <strong><code>match</code></strong> does this for data: it splits a value by which constructor built it, sends each case to its own branch, and binds the constructor's arguments as local names. You can also write the compact anonymous form <code>fun | p₁ =&gt; … | p₂ =&gt; …</code>. Under the hood it compiles down to the type's recursor, so it is fully trusted; in PhysProof the proof-side mirror of this case-split is the <code>cases</code> / <code>rcases</code> tactic.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## elaboration / unification {#elaboration}

<p class="entry-definition">Elaboration is the process that translates Lean 4 surface syntax into fully-explicit kernel <a href="#prop-type-sort">terms</a>, driven by unification of expected against inferred types; it infers <a href="#implicit-arguments">implicit arguments</a>, inserts <a href="#coercion">coercions</a>, and runs typeclass resolution. Unsolved unification constraints surface as <a href="#metavariable">metavariables</a> or as type-mismatch errors; ambiguous typeclass paths can produce an <a href="#instance-diamond">instance diamond</a>.</p>
<!--P:elaboration--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="20" rx="2" stroke="var(--fg-dim)" width="24" x="10" y="14"></rect><path d="M15 21 h14 M15 27 h9" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M38 24 h10" stroke="currentColor"></path><path d="M44 20 l5 4 -5 4" stroke="currentColor"></path><rect height="24" rx="2" stroke="var(--heading)" width="22" x="52" y="12"></rect><path d="M57 19 h12 M57 25 h12 M57 31 h7" stroke="var(--heading)" stroke-width="1.4"></path><circle cx="24" cy="54" r="7" stroke="var(--accent2)" stroke-dasharray="3 3"></circle><circle cx="56" cy="54" r="7" stroke="var(--accent2)"></circle><path d="M40 54 h9" stroke="var(--ok)"></path><path d="M46 50 l4 4 -4 4" stroke="var(--ok)"></path></svg></div><p class="plain-text">Think of dictating a quick note to a meticulous assistant who fills in everything you left implicit — spelling out the abbreviations, picking the right form to mail it in, matching the address you meant. <strong>Elaboration</strong> is Lean's version of that assistant: it takes the terse surface syntax you type and works it into a fully-typed kernel term, inferring <a href="#implicit-arguments">implicit arguments</a>, inserting <a href="#coercion">coercions</a>, and resolving typeclass instances. Its engine is <strong>unification</strong> — it matches the type it expected against the type it actually got, solving for any unknowns (<a href="#metavariable">metavariables</a>) along the way. When the two types cannot be made to agree, you get the familiar <em>type mismatch</em> error. Every <code>theorem</code> and <code>def</code> in PhysProof passes through elaboration before the kernel ever sees it.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## metavariable / goal / local context {#metavariable}

<p class="entry-definition">A metavariable <code>?m</code> is a typed placeholder the <a href="#elaboration">elaborator</a> must instantiate, carrying both an expected type and the local context of in-scope hypotheses. In <a href="#term-tactic-mode">tactic mode</a> each open goal is exactly such a metavariable; tactics solve, split, or refine the goal's metavariable until none remain.</p>
<!--P:metavariable--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="12" x2="68" y1="40" y2="40"></line><rect height="10" rx="2" stroke="var(--fg-dim)" width="22" x="14" y="18"></rect><path d="M18 23 h13" stroke="var(--fg-dim)" stroke-width="1.4"></path><rect height="7" rx="2" stroke="var(--fg-dim)" width="22" x="14" y="30"></rect><circle cx="52" cy="26" r="11" stroke="var(--bad)" stroke-dasharray="4 4"></circle><path d="M48 23 q4 -5 8 0 q0 3 -4 4 v3" stroke="var(--bad)"></path><circle cx="52" cy="35" fill="var(--bad)" r="1.6" stroke="none"></circle><path d="M40 56 h9" stroke="var(--ok)"></path><path d="M46 52 l4 4 -4 4" stroke="var(--ok)"></path><circle cx="58" cy="56" fill="var(--ok)" r="5" stroke="none"></circle></svg></div><p class="plain-text">Picture a fill-in-the-blank form: the blank already knows what kind of answer belongs there — a date, a name, a number — it just hasn't been filled yet. A <strong>metavariable</strong>, written <code>?m</code>, is exactly such a typed blank that <a href="#elaboration">elaboration</a> must still fill in. A tactic <strong>goal</strong> is precisely one of these blanks: the proposition you must prove, paired with a <strong>local context</strong> of the hypotheses currently in scope. Each tactic you run either refines the blank into smaller blanks or closes it outright; when the last one is filled, the proof is complete.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## instance resolution / diamonds {#instance-diamond}

<p class="entry-definition">An instance diamond arises when typeclass resolution for a <code>[Class T]</code> argument can be discharged via two distinct instance-chain paths that produce structures equal only propositionally, not <a href="#rfl-defeq">definitionally</a>; lemmas elaborated against one path then fail to unify with the other. The remedy is to make the instances reducibly defeq or to bridge with <code>change</code> / <a href="#tactic-convert">convert</a>; PhysProof encountered it on <a href="#fock-space">Fock-space</a> norm and <code>smul</code> instances built through non-reducible defs.</p>
<!--P:instance-diamond--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="14" r="4" stroke="var(--fg-dim)"></circle><circle cx="18" cy="40" r="4" stroke="var(--accent2)"></circle><circle cx="62" cy="40" r="4" stroke="var(--accent2)"></circle><circle cx="40" cy="66" r="5" stroke="var(--bad)"></circle><path d="M37 17 L21 37 M43 17 L59 37" stroke="var(--rule)" stroke-width="1.4"></path><path d="M20 44 L37 62" stroke="var(--rule)" stroke-width="1.4"></path><path d="M60 44 L43 62" stroke="var(--bad)" stroke-dasharray="3 3" stroke-width="1.4"></path><path d="M30 66 l4 4 -4 4" stroke="var(--bad)" stroke-width="1.4"></path><path d="M50 66 l-4 4 4 4" stroke="var(--bad)" stroke-width="1.4"></path></svg></div><p class="plain-text">Imagine two routes on a map that should arrive at the same address, but one drops you on the north curb and the other on the south — same building, different doorstep, and your key only fits one door. Lean's typeclass search assembles the instance a <code>[..]</code> argument needs by chaining smaller instances together. An <strong>instance diamond</strong> happens when two such search paths build what should be the same structure, but the results aren't <a href="#rfl-defeq">definitionally equal</a> — so a lemma stated against one form silently refuses to fire on the other. PhysProof hit this squarely on its <a href="#fock-space">Fock-space</a> norm and scalar-multiplication bridges, where the cure was a defeq <code>change</code> or a <a href="#tactic-convert">convert</a> to nudge the goal into the canonical form.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## rw / rewrite / simp_rw {#tactic-rw}

<p class="entry-definition"><code>rw</code> rewrites using equality or equivalence lemmas at a target or named hypothesis, with the selected direction and matching instantiation. <code>simp_rw</code> applies rewrite rules repeatedly using simplifier traversal.</p>
<p class="entry-scope">A rewrite should not be described as blindly replacing every textual occurrence. Matching, dependent occurrences and the chosen instantiation determine what changes.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## simp / simp only / dsimp {#tactic-simp}

<p class="entry-definition"><code>simp</code> simplifies using registered rules and built-in simplifications; <code>simp only</code> restricts the supplied lemma set while retaining specified built-in reduction behavior. <code>dsimp</code> focuses on definitional simplification.</p>
<p class="entry-scope">The resulting form is relative to the rules and settings, not a canonical normal form for all mathematics. A failed simplification is not a proof that the goal is false.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## exact / apply / refine / exact? {#tactic-exact}

<p class="entry-definition"><code>exact</code> closes a goal with a term of the required type; <code>apply</code> uses a conclusion matching the goal and creates premise goals; <code>refine</code> supplies a partially constructed term.</p>
<p class="entry-scope">Explicit <code>?_</code> holes create goals, while ordinary placeholders can be synthesized differently. Search helpers such as exact? and apply? work in the available environment; they do not search every unimported Mathlib file.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## intro / rintro {#tactic-intro}

<p class="entry-definition"><code>intro</code> proves a function or universally quantified goal by introducing its next binder into the local context. <code>rintro</code> also destructures introduced data using patterns.</p>
<p class="entry-scope">The tactic creates the corresponding body goal and constructs an abstraction for the original goal. It does not change the logical strength of the proposition merely by naming a hypothesis.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## obtain / rcases / cases {#tactic-obtain}

<p class="entry-definition"><code>obtain pat := h</code> (and <code>rcases h with pat</code>) destructure <code>h</code> by its inductive constructors using <a href="#anonymous-constructor">anonymous-constructor</a> <a href="#match-pattern">patterns</a>: <code>⟨_, _⟩</code> for and-/sigma-/<a href="#quantifiers">∃</a>-elimination, <code>_ | _</code> for case-split. Plain <code>cases</code> performs the same elimination via the type's recursor without nested-pattern sugar.</p>
<!--P:tactic-obtain--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="16" rx="2" stroke="var(--heading)" width="20" x="30" y="14"></rect><text fill="var(--heading)" font-size="9" stroke="none" x="34" y="26">∃∧</text><path d="M34 30 L22 48" stroke="var(--fg-dim)"></path><path d="M46 30 L58 48" stroke="var(--fg-dim)"></path><circle cx="22" cy="56" fill="currentColor" r="7" stroke="none"></circle><text fill="var(--ok)" font-size="8" stroke="none" x="18" y="59">x</text><circle cx="58" cy="56" r="7" stroke="var(--ok)"></circle><text fill="var(--ok)" font-size="7" stroke="none" x="54" y="59">hx</text></svg></div><p class="plain-text">Like cracking open a walnut to get at the kernel inside, <strong><code>obtain</code></strong> takes a hypothesis apart along its constructors. From an existential $\exists x, P x$ it hands you a witness <code>x</code> together with a proof <code>hx</code> that the witness works; from a conjunction $A \land B$ it gives you both halves; from an inductive type it splits into one branch per constructor. The <a href="#match-pattern">pattern</a> you supply drives the shape: <code>⟨x, hx⟩</code> for a pair, or <code>h1 | h2</code> for an or-split. <strong><code>rcases</code></strong> and <strong><code>cases</code></strong> are the same machinery — PhysProof leans on these constantly to unfold spectral and entanglement hypotheses into usable parts.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## induction / structural recursion {#tactic-induction}

<p class="entry-definition"><code>induction x</code> applies the recursor of <code>x</code>'s <a href="#lean-inductive">inductive type</a>, generating one subgoal per constructor with an induction hypothesis bound for each recursive argument; <code>induction … with</code> names the cases and hypotheses. Unlike <a href="#tactic-obtain">cases</a>, it supplies the recursive hypothesis, encoding structural recursion.</p>
<!--P:tactic-induction--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="18" cy="60" r="6" stroke="var(--ok)"></circle><text fill="var(--ok)" font-size="8" stroke="none" x="14" y="63">0</text><path d="M26 56 L36 46" stroke="var(--heading)"></path><polyline points="31 47 37 45 35 51" stroke="var(--heading)"></polyline><circle cx="42" cy="40" r="6" stroke="currentColor"></circle><path d="M50 34 L60 24" stroke="var(--heading)"></path><polyline points="55 25 61 23 59 29" stroke="var(--heading)"></polyline><circle cx="66" cy="18" r="6" stroke="currentColor"></circle><text fill="var(--fg-dim)" font-size="7" stroke="none" x="30" y="30">n→n+1</text></svg></div><p class="plain-text">Like a row of dominoes where knocking the first and showing each tips the next topples them all, <strong><code>induction</code></strong> proves a goal by climbing a type's constructors. It gives you one subgoal per constructor of the inductive type, and for any recursive argument it hands you an <strong>induction hypothesis</strong> — the result already assumed for the smaller piece. <code>induction n with | zero =&gt; ... | succ k ih =&gt; ...</code> names the base and step cases and the hypothesis <code>ih</code>. It is the tactic face of an <a href="#lean-inductive">inductive type</a>'s eliminator, and PhysProof uses it for natural-number bounds, lists, and the constructive register-machine traces behind it-from-bit.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## constructor / use / exists {#tactic-constructor}

<p class="entry-definition"><code>constructor</code> applies the first matching constructor of the goal's inductive type, leaving its fields as subgoals; for <a href="#quantifiers">∃</a> and sigma goals <code>use w</code> / <code>exists w</code> instantiate the witness and leave the predicate to discharge. All are tactic-mode forms of an <a href="#anonymous-constructor">anonymous constructor</a>, closeable by <a href="#tactic-exact">exact</a>.</p>
<!--P:tactic-constructor--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><text fill="var(--heading)" font-size="10" stroke="none" x="12" y="24">∃x</text><circle cx="22" cy="50" fill="currentColor" r="7" stroke="none"></circle><text fill="var(--fg-dim)" font-size="8" stroke="none" x="17" y="53">w</text><path d="M32 50 L46 50" stroke="var(--fg-dim)"></path><polyline points="40 46 46 50 40 54" stroke="var(--fg-dim)"></polyline><path d="M52 38 L52 62" stroke="var(--ok)"></path><path d="M58 38 L58 62" stroke="var(--ok)"></path><path d="M50 50 L60 50" stroke="var(--ok)"></path><text fill="var(--ok)" font-size="7" stroke="none" x="50" y="30">P w</text></svg></div><p class="plain-text">Like choosing which mould to pour into when you assemble something, <strong><code>constructor</code></strong> applies the constructor of the goal's inductive type — for a conjunction $A \land B$ it splits into proving $A$ and $B$. To prove an existential $\exists x, P x$ you instead reach for <strong><code>use w</code></strong> (or <strong><code>exists w</code></strong>), which supplies the concrete witness <code>w</code> and leaves you proving <code>P w</code> about it. These are the tactic-mode counterpart of writing the <a href="#anonymous-constructor">⟨ ⟩</a> term directly. PhysProof uses <code>use</code> to exhibit the explicit witnesses — a Pauli operator, an energy scale — that make a claim concrete rather than merely conditional.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## ring / ring_nf / field_simp {#tactic-ring}

<p class="entry-definition"><code>ring</code> and <code>ring_nf</code> normalize suitable polynomial expressions using algebraic identities. <code>field_simp</code> clears denominators under appropriate conditions.</p>
<p class="entry-scope">Denominator nonzero obligations can remain, and the resulting goal need not be a polynomial identity solved by ring. These tactics prove specific algebraic statements, not arbitrary inequalities.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## linarith / nlinarith / polyrith {#tactic-linarith}

<p class="entry-definition"><code>linarith</code> combines linear arithmetic hypotheses to prove a contradiction or comparison. <code>nlinarith</code> derives some additional polynomial consequences; <code>polyrith</code> searches for polynomial certificates.</p>
<p class="entry-scope">The proof certificate is checked, but success is limited to the tactics’ supported forms and search. Nonlinear arithmetic is not generally decidable by these tools; implementation details of the search can change.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## positivity / gcongr / bound {#tactic-positivity}

<p class="entry-definition"><code>positivity</code> discharges goals of the form <code>0 ≤ e</code>, <code>0 &lt; e</code>, or <code>e ≠ 0</code> by structural recursion on <code>e</code> through registered <code>@[positivity]</code> extensions for sums, products, powers, norms, and atoms (closing leaves with its own logic plus <code>norm_num</code>/<code>assumption</code>, not <code>linarith</code>). <code>gcongr</code> proves a relational goal by congruence — unifying the two sides up to a common skeleton, emitting one subgoal per differing position and discharging the remaining side-goals via the <code>positivity</code>-based <code>gcongr_discharger</code>. <code>bound</code> applies a curated set of monotonicity lemmas as an Aesop rule set and is the one of the three that closes residual numeric/linear goals with <code>norm_num</code> and <a href="#tactic-linarith">linarith</a>.</p>
<!--P:tactic-positivity--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="14" x2="66" y1="64" y2="64"></line><line stroke="var(--fg-dim)" x1="40" x2="40" y1="14" y2="64"></line><circle cx="40" cy="22" fill="var(--heading)" r="4" stroke="none"></circle><line stroke="var(--rule)" x1="40" x2="26" y1="26" y2="40"></line><line stroke="var(--rule)" x1="40" x2="54" y1="26" y2="40"></line><circle cx="26" cy="44" fill="var(--ok)" r="3.4" stroke="none"></circle><circle cx="54" cy="44" fill="var(--ok)" r="3.4" stroke="none"></circle><line stroke="var(--rule)" x1="54" x2="46" y1="48" y2="58"></line><line stroke="var(--rule)" x1="54" x2="62" y1="48" y2="58"></line><circle cx="46" cy="60" fill="var(--ok)" r="3" stroke="none"></circle><circle cx="62" cy="60" fill="var(--ok)" r="3" stroke="none"></circle></svg></div><p class="plain-text">Imagine proving a recipe yields a positive amount by checking that every ingredient you added was itself positive — a sum of positives is positive, a product of positives is positive, and you never have to weigh the final dish. <strong>positivity</strong> works exactly this way: to show $0 \le e$ or $0 &lt; e$ it takes the expression $e$ apart along its $+$, $\cdot$, powers and known-positive pieces, recursing until each leaf is obviously nonnegative. Its cousin <strong>gcongr</strong> ("generalized congruence") proves an inequality like $a \cdot x \le b \cdot y$ by matching the two sides and reducing it to the smaller inequalities $a \le b$ and $x \le y$. <strong>bound</strong> goes one step further, chaining a library of common bounding lemmas automatically. In PhysProof these close the routine sign and size side-goals that pile up in spectral and information-theoretic estimates, with the leftover linear arithmetic handed to <a href="#tactic-linarith">linarith</a>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## norm_num / norm_cast / push_cast {#tactic-norm-num}

<p class="entry-definition"><code>norm_num</code> is an extensible normalization tactic that proves or refutes goals built from numeric literals and operations (arithmetic, order, <code>Nat.Prime</code>, etc.) by reflective evaluation with a certifying proof term; <code>norm_cast</code> and <code>push_cast</code> rewrite with the <code>@[norm_cast]</code> simp set to move <a href="#coercion">coercions</a> (e.g. <code>ℕ → ℤ → ℚ → ℝ</code>) to a canonical position, enabling cross-type discharge and interoperating with <a href="#rclike">RCLike</a> scalar fields and <a href="#tactic-ring">ring</a>.</p>
<!--P:tactic-norm-num--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="56" rx="4" stroke="var(--fg-dim)" width="48" x="16" y="12"></rect><rect height="12" rx="2" stroke="var(--rule)" width="36" x="22" y="18"></rect><path d="M28 24 L33 24" stroke="var(--ok)"></path><circle cx="28" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="52" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="28" cy="52" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="52" fill="currentColor" r="3" stroke="none"></circle><circle cx="52" cy="52" fill="var(--ok)" r="3" stroke="none"></circle><path d="M30 62 Q40 56 50 62" stroke="var(--accent2)"></path></svg></div><p class="plain-text">Think of a pocket calculator that not only spits out an answer but hands you a signed receipt certifying the arithmetic is correct. <strong>norm_num</strong> is that calculator for Lean: it evaluates concrete numeric goals — sums, products, comparisons like $3^5 &lt; 250$, even primality — and produces a kernel-checked proof, not just a value. The companions <strong>norm_cast</strong> and <strong>push_cast</strong> handle the coercion arrows $\uparrow$ that appear when a number is lifted from $\mathbb{N}$ into $\mathbb{R}$, normalizing or pushing them inward so a fact proved about the naturals can discharge a goal stated about the reals. In PhysProof they retire the dozens of literal inequalities and cast-juggling steps that surface whenever a measured benchmark is compared against a theoretical bound. The heavy symbolic identities still go to <a href="#tactic-ring">ring</a>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## omega {#tactic-omega}

<p class="entry-definition"><code>omega</code> handles many Presburger-arithmetic goals over natural numbers and integers, involving addition, order and supported discrete operations.</p>
<p class="entry-scope">Failure means the tactic did not close the goal. It is not a certified refutation, and general nonlinear arithmetic lies beyond its decision fragment.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## decide / native_decide {#tactic-decide}

<p class="entry-definition"><code>decide</code> proves a decidable proposition by evaluating its decision procedure through kernel reduction. <code>native_decide</code> uses compiled evaluation with an additional trust boundary.</p>
<p class="entry-scope">The appropriate tactic depends on the goal and trust policy. Inspect each declaration’s axiom closure; it is inaccurate to treat the entire Brainfuck detector as native-dependent merely because some historical tests used native evaluation.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## calc (calculational proof) {#tactic-calc}

<p class="entry-definition"><code>calc</code> assembles a sequence of relational steps <code>a rel₁ b := pf₁ ... rel_n z := pf_n</code> into a single proof that <code>a (rel₁ ∘ ... ∘ rel_n) z</code>, composing adjacent relations through registered <code>Trans</code> instances; pure-equality chains reduce to <a href="#propositional-equality">propositional equality</a> transitivity, while mixed <code>=/≤/&lt;</code> chains resolve to the strongest composite relation, with each step's justification commonly supplied by <a href="#tactic-rw">rw</a> or a lemma.</p>
<!--P:tactic-calc--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="18" cy="20" fill="var(--heading)" r="4" stroke="none"></circle><circle cx="40" cy="36" fill="currentColor" r="4" stroke="none"></circle><circle cx="58" cy="50" fill="currentColor" r="4" stroke="none"></circle><circle cx="44" cy="66" fill="var(--ok)" r="4" stroke="none"></circle><line stroke="var(--rule)" x1="22" x2="36" y1="23" y2="33"></line><line stroke="var(--rule)" x1="44" x2="54" y1="39" y2="47"></line><line stroke="var(--rule)" x1="56" x2="46" y1="53" y2="63"></line><path d="M26 20 L33 20" stroke="var(--fg-dim)"></path><path d="M48 36 L55 36" stroke="var(--fg-dim)"></path><path d="M18 24 L18 60 L40 70" stroke="var(--ok)" stroke-dasharray="2 4"></path></svg></div><p class="plain-text">Think of showing a hiking route is short by listing the legs — this trailhead equals that junction, which is no farther than the ridge, which is closer than the summit — so the start-to-end claim falls out of the chain. A <strong>calc</strong> block writes a proof in exactly this shape: a vertical chain $a = b \le c &lt; d \dots$ where each line names the relation and the justification for that single step. Lean glues the legs together by transitivity, looked up through the <code>Trans</code> typeclass, into one proof relating the first and last entries — here $a &lt; d$. It is the most readable way to present an estimate, since the reader sees the same algebra you did. PhysProof leans on it for the bound-chasing arguments in its spectral and entropy proofs, with each step often justified by a <a href="#tactic-rw">rewrite</a>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## have / show / suffices (tactic) {#tactic-have}

<p class="entry-definition">As tactics, <code>have h : P := pf</code> adds the hypothesis <code>h : P</code> to the local context (introducing a new goal for <code>P</code> if <code>pf</code> is omitted); <code>show Q</code> replaces the goal by a <em>definitionally equal</em> <code>Q</code> without changing the underlying <a href="#metavariable">metavariable</a>; and <code>suffices h : R</code> replaces the goal <code>G</code> with <code>R</code> after discharging <code>R → G</code> — the term-mode analogue is the <a href="#let-have-term">let/have term</a>, and a residual non-defeq mismatch is closed by <a href="#tactic-convert">convert</a>.</p>
<!--P:tactic-have--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" x1="16" x2="16" y1="14" y2="70"></line><rect height="12" rx="2" stroke="var(--ok)" width="40" x="22" y="16"></rect><path d="M27 22 L31 26 L37 19" stroke="var(--ok)"></path><rect height="12" rx="2" stroke="var(--rule)" width="40" x="22" y="34"></rect><path d="M28 40 L56 40" stroke="var(--accent2)"></path><rect height="12" rx="2" stroke="var(--heading)" width="40" x="22" y="52"></rect><circle cx="68" cy="58" fill="var(--bad)" r="3" stroke="none"></circle></svg></div><p class="plain-text">Building a structured proof is like erecting scaffolding before the wall: you put up planks you can stand on, square up where you are aiming, and sometimes promise to pour a stronger foundation later. <strong>have h : P := ...</strong> proves a side fact $P$ and pins it into the context as a named plank <code>h</code> you can lean on afterward. <strong>show Q</strong> restates the current goal as a definitionally-equal $Q$, just relabeling the target so the next step reads cleanly. <strong>suffices h : R</strong> trades the goal for a stronger claim $R$ — once you note $R$ implies the goal, it remains only to prove $R$, deferring that work. Together they are the connective tissue of nearly every multi-step PhysProof argument; the term-level <a href="#let-have-term">have</a> mirrors the first, and stubborn goal-shape mismatches fall to <a href="#tactic-convert">convert</a>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## ext / funext (tactic) {#tactic-ext}

<p class="entry-definition"><code>ext</code> applies registered <a href="#lean-attribute">@[ext]</a> lemmas to reduce a goal $a = b$ to equality of the components of $a$ and $b$, introducing fresh variables for any indices; on a function goal $f = g$ it reduces to $\forall x, f(x) = g(x)$, which is exactly <a href="#funext">function extensionality</a>. It proves only the equalities its registered lemmas justify; the remaining component goals must still be discharged.</p>
<!--P:tactic-ext--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="14" x2="14" y1="20" y2="60"></line><line stroke="var(--rule)" x1="66" x2="66" y1="20" y2="60"></line><circle cx="14" cy="28" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="14" cy="44" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="14" cy="60" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="66" cy="28" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="66" cy="44" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="66" cy="60" fill="var(--heading)" r="3" stroke="none"></circle><line stroke="var(--ok)" x1="17" x2="63" y1="28" y2="28"></line><line stroke="var(--ok)" stroke-dasharray="3 4" x1="17" x2="63" y1="44" y2="44"></line><line stroke="var(--ok)" stroke-dasharray="3 4" x1="17" x2="63" y1="60" y2="60"></line></svg></div><p class="plain-text">Two recipes are <em>the same recipe</em> not because the cards look identical but because they call for the same ingredient at every step. <strong><code>ext</code></strong> is the tactic that takes a goal like "these two functions are equal" and replaces it with "they agree on every input" — turning one hard equality into a pointwise check. For functions this is literally <strong>function extensionality</strong>, the principle that <code>funext</code> encodes; <code>ext</code> generalizes it to sets, structures, and operators by following the <code>@[ext]</code> lemmas registered for each type. In PhysProof it is the workhorse for proving two operators or measures equal, since most such equalities are easiest to attack component-by-component.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## by_contra / by_cases / exfalso {#tactic-contradiction}

<p class="entry-definition"><code>by_contra</code> proves a goal by contradiction; <code>by_cases</code> splits on a proposition and its negation; <code>exfalso</code> replaces a goal by <code>False</code>.</p>
<p class="entry-scope">Their logical requirements differ. <code>exfalso</code> is constructive, and a case split can use a constructive decidability instance. A contradiction proof must still justify every hypothesis and is not inherently a vacuous closure.</p>

<p>Source: <code>scripts/detect-exfalso-vacuous.py</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## change / convert / congr {#tactic-convert}

<p class="entry-definition"><code>change e</code> succeeds when <code>e</code> is <a href="#rfl-defeq">definitionally equal</a> to the current goal; <code>convert t</code> unifies <code>t</code> with the goal up to defeq, emitting the residual non-defeq mismatches as subgoals (depth controlled by <code>using n</code>); <code>congr</code> reduces $f\,a = g\,b$ to $f = g$ and $a = b$. None of these close a goal unless the remaining subgoals (often dispatched with <a href="#tactic-have">have</a>-supplied facts) are themselves proved.</p>
<!--P:tactic-convert--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M12 30 H34 V50 H12 Z" stroke="var(--heading)"></path><path d="M46 30 H68 V50 H46 Z" stroke="var(--heading)"></path><line stroke="var(--ok)" x1="34" x2="46" y1="40" y2="40"></line><polyline points="42,36 46,40 42,44" stroke="var(--ok)"></polyline><circle cx="23" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="57" cy="40" fill="currentColor" r="3" stroke="none"></circle><line stroke="var(--bad)" stroke-dasharray="2 3" x1="18" x2="28" y1="22" y2="22"></line><line stroke="var(--bad)" stroke-dasharray="2 3" x1="52" x2="62" y1="58" y2="58"></line></svg></div><p class="plain-text">Two suitcases can hold the exact same clothes even if the zippers are labelled differently — you only need to argue about the pockets that actually differ. <strong><code>change</code></strong> swaps the goal for one the kernel already considers definitionally identical, which is how you bridge an <a href="#instance-diamond">instance diamond</a> when two type-class paths compute to the same thing under different names. <strong><code>convert</code></strong> matches a candidate term against the goal up to <a href="#rfl-defeq">definitional equality</a> and leaves only the genuine mismatches as new subgoals. <strong><code>congr</code></strong> splits an equality of compound expressions into equalities of their corresponding parts. In PhysProof these are the glue for reconciling Mathlib structures whose definitions agree but whose displayed forms do not.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## fin_cases / interval_cases {#tactic-fin-cases}

<p class="entry-definition"><code>fin_cases h</code> replaces a hypothesis $h : a \in S$ (with $S$ a <a href="#finset-fintype">Finset or Fintype</a>) by one subgoal for each element of $S$, substituting the concrete value; <code>interval_cases x</code> infers bounds $l \le x$ and $x \le u$ from context and case-splits over $l, \ldots, u$. Each tactic only enumerates; the resulting per-case goals must still be proved (frequently by <a href="#tactic-decide">decide</a> or <code>norm_num</code>).</p>
<!--P:tactic-fin-cases--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="14" x2="66" y1="62" y2="62"></line><path d="M18 46 H26 V62 H18 Z" stroke="var(--heading)"></path><path d="M30 46 H38 V62 H30 Z" stroke="var(--heading)"></path><path d="M42 46 H50 V62 H42 Z" stroke="var(--heading)"></path><path d="M54 46 H62 V62 H54 Z" stroke="var(--heading)"></path><path d="M22 42 l2 2 3 -4" stroke="var(--ok)"></path><path d="M34 42 l2 2 3 -4" stroke="var(--ok)"></path><path d="M46 42 l2 2 3 -4" stroke="var(--ok)"></path><path d="M58 42 l2 2 3 -4" stroke="var(--ok)"></path><line stroke="var(--fg-dim)" stroke-dasharray="3 3" x1="14" x2="66" y1="22" y2="22"></line><circle cx="40" cy="22" fill="var(--fg-dim)" r="2.5" stroke="none"></circle></svg></div><p class="plain-text">If a combination lock has only four digits, you can crack it by simply trying all four — no clever theory required. <strong><code>fin_cases</code></strong> takes a hypothesis saying some variable lives in a finite collection (a membership in a <code>Finset</code>, or a value in a <code>Fintype</code>) and spawns one subgoal per element, so a statement quantified over finitely many things becomes a finite list of checks. <strong><code>interval_cases</code></strong> does the same for an integer pinned between known bounds, enumerating every value in range. This is the bridge to brute-force tactics like <a href="#tactic-decide">decide</a>: once the cases are spelled out, each one is usually settled by computation. PhysProof uses it heavily for small-dimensional matrix and qubit arguments where the index set is genuinely tiny.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## continuity / fun_prop / measurability {#tactic-automation}

<p class="entry-definition"><code>continuity</code> / <code>measurability</code> / <code>fun_prop</code> close a goal asserting a function property (<code>Continuous f</code>, <code>Measurable f</code>, or a registered property) by structural recursion over <code>f</code>, composing tagged lemmas. They succeed only when every leaf is covered by the database; an unrecognized primitive leaves the goal open rather than proving it falsely.</p>
<!--P:tactic-automation--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="22" r="6" stroke="var(--heading)"></circle><line stroke="var(--rule)" x1="40" x2="40" y1="28" y2="38"></line><circle cx="22" cy="50" r="6" stroke="var(--heading)"></circle><circle cx="58" cy="50" r="6" stroke="var(--heading)"></circle><line stroke="var(--rule)" x1="36" x2="25" y1="38" y2="44"></line><line stroke="var(--rule)" x1="44" x2="55" y1="38" y2="44"></line><path d="M19 50 l2 2 3 -4" stroke="var(--ok)"></path><path d="M55 50 l2 2 3 -4" stroke="var(--ok)"></path><path d="M37 22 l2 2 3 -4" stroke="var(--ok)"></path><circle cx="40" cy="64" fill="var(--fg-dim)" r="3" stroke="none"></circle><line stroke="var(--fg-dim)" stroke-dasharray="2 3" x1="22" x2="38" y1="56" y2="62"></line><line stroke="var(--fg-dim)" stroke-dasharray="2 3" x1="58" x2="42" y1="56" y2="62"></line></svg></div><p class="plain-text">Proving that a function built from continuous pieces is itself continuous is tedious but mechanical — like checking that a circuit assembled from working parts still conducts. <strong><code>continuity</code></strong>, <strong><code>measurability</code></strong>, and <strong><code>fun_prop</code></strong> are Mathlib's discharge tactics for exactly these structural side-conditions: they recurse on the syntax of an expression, applying a database of lemmas at each node (a sum of continuous maps is continuous, a composition of measurable maps is measurable, and so on). <code>continuity</code> targets <code>Continuous</code> goals, <code>measurability</code> targets <code>Measurable</code> goals, and <code>fun_prop</code> handles a whole family of such function properties under one roof. In PhysProof these clear the routine regularity hypotheses that pile up around <a href="#continuous-linear-map">continuous linear maps</a>, <a href="#filter-tendsto">limits</a>, and <a href="#bochner-integral">integration</a>, so the substantive part of a proof stays in focus.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## unfold / delta / dsimp only {#tactic-unfold}

<p class="entry-definition"><code>unfold</code> exposes definitions using the equations available for them; <code>delta</code> unfolds named constants; definitional simplification can be requested with <code>dsimp</code>.</p>
<p class="entry-scope">Some recursive equations are supplied by proved equation lemmas rather than raw definitional equality. Simplification may also close a goal, so these operations should not be described as purely textual expansion.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## ContinuousLinearMap ($\to_L$) {#continuous-linear-map}

<p class="entry-definition">A continuous linear map combines linearity with continuity between topological modules. In suitable normed-space settings, continuity is equivalent to a uniform operator-norm bound.</p>
<p class="entry-scope">The type is more general than only real or complex Hilbert spaces. Existence of a Hilbert-space adjoint needs the appropriate inner-product and completeness hypotheses.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## LinearMap / LinearPMap {#linear-pmap}

<p class="entry-definition">A LinearMap is an algebraically linear map on its full carrier. A LinearPMap represents a linear map on a chosen submodule of a carrier.</p>
<p class="entry-scope">A partial linear map need not have a proper or dense domain. Those conditions are added when modeling particular unbounded operators; the type alone does not supply them.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## $\mathbb{R}$ / $\mathbb{C}$ / RCLike {#rclike}

<p class="entry-definition"><code>RCLike 𝕜</code> (formerly <code>IsROrC</code>) is the Mathlib typeclass abstracting the common structure of $\mathbb{R}$ and the <a href="#complex-numbers">complex numbers</a> $\mathbb{C}$ — a complete normed field with a conjugation, real part, and absolute value satisfying the expected laws. It lets a result proved for an abstract <code>RCLike</code> field instantiate to both scalar fields; some library constructions over these fields use <a href="#lean-noncomputable">noncomputable definitions</a>. That marker concerns executable-code availability, not inherent noncomputability of every represented object. Suitable numeric goals can be closed by <a href="#tactic-norm-num">norm_num</a>.</p>
<!--P:rclike--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.6" x1="10" x2="34" y1="22" y2="22"></line><circle cx="22" cy="22" fill="currentColor" r="2.4" stroke="none"></circle><line stroke="var(--fg-dim)" stroke-width="1.4" x1="58" x2="58" y1="10" y2="34"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="46" x2="70" y1="22" y2="22"></line><circle cx="63" cy="17" fill="var(--accent2)" r="2.4" stroke="none"></circle><path d="M22 30 L40 54" stroke="var(--ok)" stroke-width="1.6"></path><path d="M58 38 L40 54" stroke="var(--ok)" stroke-width="1.6"></path><circle cx="40" cy="60" fill="none" r="10" stroke="var(--heading)" stroke-width="1.8"></circle><path d="M36 60 L44 60 M40 56 L40 64" stroke="var(--heading)" stroke-width="1.4"></path></svg></div><div class="plain-text"><p>$\mathbb{R}$ and $\mathbb{C}$ are two different number systems, but for huge swaths of analysis they behave like fraternal twins — both are complete, both let you take norms and absolute values, both support the same calculus. <strong>RCLike</strong> (once called <code>IsROrC</code>) is a Lean typeclass that bottles up <em>exactly</em> the structure the two share and nothing more. The payoff is that a single theorem stated over an abstract <code>RCLike</code> field <code>𝕜</code> automatically covers both the real and the <a href="#complex-numbers">complex</a> case at once, instead of forcing two near-identical copies. PhysProof leans on it heavily so its Hilbert-space and operator results hold uniformly over $\mathbb{R}$ and $\mathbb{C}$.</p></div></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## ENNReal ($\mathbb{R}_{\ge 0}^{\infty}$) / NNReal {#ennreal}

<p class="entry-definition"><code>NNReal</code> ($\mathbb{R}_{\ge 0}$) is the type of nonnegative reals; <code>ENNReal</code> ($[0, \infty]$) adjoins a top element $+\infty$ with arithmetic extended ($a + \infty = \infty$, $0 \cdot \infty = 0$). Mathlib's <a href="#measure-theory">measures</a> take values in <code>ENNReal</code> and the unsigned Lebesgue integral lands there, so total measures and divergent <a href="#bochner-integral">integrals</a> have a defined value rather than being undefined.</p>
<!--P:ennreal--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.6" x1="10" x2="62" y1="50" y2="50"></line><circle cx="12" cy="50" fill="var(--ok)" r="2.6" stroke="none"></circle><line stroke="var(--ok)" stroke-width="1.4" x1="12" x2="12" y1="46" y2="54"></line><circle cx="30" cy="50" fill="currentColor" r="2.2" stroke="none"></circle><circle cx="46" cy="50" fill="currentColor" r="2.2" stroke="none"></circle><path d="M58 50 L66 50 L62 46 M66 50 L62 54" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M58 24 a6 6 0 1 1 8 0 a6 6 0 1 1 -8 0 Z" fill="none" stroke="var(--heading)" stroke-width="2"></path><line stroke="var(--heading)" stroke-dasharray="2 3" stroke-width="1.4" x1="56" x2="68" y1="40" y2="40"></line></svg></div><p class="plain-text"><p>Imagine a tape measure that, instead of running out at its last marked inch, has a final reading literally labelled '∞' — so you can still record an answer for something endlessly long. <strong>NNReal</strong> is the ordinary nonnegative reals $[0, \infty)$, and <strong>ENNReal</strong> glues that extra point $+\infty$ onto the top end. This matters because in <a href="#measure-theory">measure theory</a> the 'size' of the whole space or a divergent <a href="#bochner-integral">integral</a> genuinely is infinite, and you want an <em>honest</em> value rather than an error. Arithmetic is extended so $a + \infty = \infty$, letting PhysProof's measures, entropies, and integrals land in a type where infinity is a first-class citizen instead of a crash.</p></p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Finset / Fintype {#finset-fintype}

<p class="entry-definition">A <code>Finset α</code> stores finitely many elements without duplicates. <code>Fintype α</code> supplies a finite enumeration containing every element of α.</p>
<p class="entry-scope">Computable equality and membership operations may additionally require <code>DecidableEq α</code>. Finiteness as data does not by itself supply that instance; classical reasoning can choose it noncomputably.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/RandomSAT.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Filter / Tendsto / $\mathcal{N}$ {#filter-tendsto}

<p class="entry-definition">A filter is a family of sets containing the whole space, closed under finite intersections and enlargement. A neighborhood filter expresses what holds sufficiently close to a point.</p>
<p class="entry-scope"><code>Tendsto f l₁ l₂</code> says that f sends the eventual behavior described by l₁ into that described by l₂. This encompasses sequence limits, limits at infinity and local continuity; Mathlib permits the bottom filter as well.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## EuclideanSpace / PiLp {#euclidean-space}

<p class="entry-definition"><code>EuclideanSpace 𝕜 (Fin n)</code> abbreviates <code>PiLp 2 (fun _ : Fin n =&gt; 𝕜)</code>: the function type <code>Fin n → 𝕜</code> equipped with the $\ell^2$ norm $\Vert x\Vert = (\sum_i \vert x_i\vert^2)^{1/2}$, making it a finite-dimensional <a href="#inner-product-space">inner-product space</a> and hence a <a href="#hilbert-space">Hilbert space</a>; the same <code>PiLp p</code> construction with other $p$ gives the finite <a href="#lp-space">$\ell^p$ spaces</a>.</p>
<!--P:euclidean-space--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="12" x2="68" y1="68" y2="68"></line><line stroke="var(--rule)" x1="12" x2="12" y1="68" y2="12"></line><line stroke="var(--heading)" x1="12" x2="56" y1="68" y2="34"></line><line stroke="var(--heading)" x1="12" x2="36" y1="68" y2="22"></line><circle cx="56" cy="34" fill="currentColor" r="3" stroke="none"></circle><circle cx="36" cy="22" fill="currentColor" r="3" stroke="none"></circle><path d="M 36 22 L 56 34" stroke="var(--ok)" stroke-dasharray="3 3"></path><path d="M 18 64 a 6 6 0 0 0 -4 -4" stroke="var(--fg-dim)"></path><text fill="var(--fg-dim)" font-size="9" stroke="none" x="60" y="30">L²</text></svg></div><p class="plain-text">Think of an arrow in flat 3D space: it has coordinates, but it also has a definite <em>length</em> you get by squaring the components, adding, and taking a root. <code>EuclideanSpace 𝕜 (Fin n)</code> is Mathlib's name for exactly that arena in $n$ dimensions over the reals or complexes: functions <code>Fin n → 𝕜</code>, but carrying the <strong>$L^2$ (Pythagorean) norm</strong> rather than the sup norm, which is what makes it an <a href="#inner-product-space">inner-product space</a>. It is a <code>PiLp 2</code> under the hood, so 'ℂⁿ as a finite-dimensional <a href="#hilbert-space">Hilbert space</a>' <em>is</em> this type. In PhysProof it is the concrete stage on which qubits, Pauli matrices, and the CHSH operator live.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## NormedSpace / $\Vert\cdot\Vert$ {#normed-space}

<p class="entry-definition"><code>NormedSpace 𝕜 E</code> layers a norm $\Vert\cdot\Vert : E \to \mathbb{R}$ on a <a href="#vector-space">vector space</a> $E$ over a normed field $\mathbb{K}$, with the scalar-compatibility axiom $\Vert c \cdot v\Vert \le \Vert c\Vert\,\Vert v\Vert$ (an equality $\Vert c \cdot v\Vert = \Vert c\Vert\,\Vert v\Vert$ over a normed field) alongside the triangle inequality; the induced metric topology underlies operator norms on <a href="#continuous-linear-map">continuous linear maps</a>, and a complete normed space is a Banach space (a complete inner-product space being a <a href="#hilbert-space">Hilbert space</a>).</p>
<!--P:normed-space--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" r="26" stroke="var(--rule)"></circle><line stroke="var(--heading)" x1="40" x2="40" y1="40" y2="14"></line><circle cx="40" cy="14" fill="currentColor" r="3" stroke="none"></circle><line stroke="var(--heading)" x1="40" x2="58" y1="40" y2="58"></line><circle cx="58" cy="58" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="40" fill="var(--fg-dim)" r="2" stroke="none"></circle><path d="M 44 40 a 4 4 0 0 1 -4 4" stroke="var(--ok)"></path><text fill="var(--fg-dim)" font-size="10" stroke="none" x="42" y="30">‖v‖</text></svg></div><p class="plain-text">A ruler turns any displacement into a single number — its length — and that number behaves sensibly when you scale or add. A <strong><code>NormedSpace</code></strong> is the typeclass stack that equips a <a href="#vector-space">vector space</a> with exactly such a length, the norm $\Vert\cdot\Vert$, satisfying scaling and the triangle inequality; when the space is also complete it is a Banach space. This norm is what lets PhysProof talk about the size of vectors, the operator norm of maps, and what 'getting closer' means. It is the bedrock under operator bounds and the limits that a <a href="#metric-completion">metric completion</a> fills in.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Matrix.kronecker ($\otimes_k$) {#kronecker-product}

<p class="entry-definition"><code>Matrix.kroneckerMap (· * ·) A B</code>, written $A \otimes_k B$, is the block matrix whose $(i,j)$ block is $A_{ij}\,B$; for square inputs it represents the operator tensor product on the corresponding <a href="#hilbert-tensor-product">tensor-product space</a>, and PhysProof composes single-qubit Pauli <a href="#matrix">matrices</a> via this product to form the two-qubit <a href="#chsh">CHSH</a> observable.</p>
<!--P:kronecker-product--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="20" stroke="var(--heading)" width="20" x="10" y="30"></rect><line stroke="var(--rule)" x1="20" x2="20" y1="30" y2="50"></line><line stroke="var(--rule)" x1="10" x2="30" y1="40" y2="40"></line><text fill="var(--accent2)" font-size="12" stroke="none" x="36" y="43">⊗</text><rect height="22" stroke="var(--heading)" width="22" x="50" y="14"></rect><line stroke="var(--rule)" x1="61" x2="61" y1="14" y2="36"></line><line stroke="var(--rule)" x1="50" x2="72" y1="25" y2="25"></line><rect height="22" stroke="var(--ok)" width="22" x="50" y="44"></rect><line stroke="var(--ok)" x1="61" x2="61" y1="44" y2="66"></line><line stroke="var(--ok)" x1="50" x2="72" y1="55" y2="55"></line></svg></div><p class="plain-text">To describe two coins at once you list every pairing — HH, HT, TH, TT — so a 2×2 thing combined with another 2×2 thing blows up into a 4×4 grid of all combinations. The <strong>Kronecker product</strong> <code>A ⊗ₖ B</code> does this for matrices: it tiles a scaled copy of $B$ into each entry of $A$, giving the matrix realization of the tensor product of operators. That is how PhysProof builds the two-qubit operators — the concrete Pauli <a href="#chsh">CHSH</a> operator — out of single-qubit Pauli matrices. It is the matrix-level shadow of the <a href="#hilbert-tensor-product">Hilbert tensor product</a>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Module / Submodule / span {#module-submodule}

<p class="entry-definition"><code>Module R M</code> equips an additive commutative monoid M with a compatible action of a semiring R. Modules over a ring include the usual additive-group setting, and modules over a field are vector spaces.</p>
<p class="entry-scope">A <code>Submodule</code> is a subset containing zero and closed under addition and scalar multiplication. Mathlib’s general Module typeclass does not require R to be a ring or M to be an abelian group.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Equiv ($\simeq$) / $\simeq_l$ / $\simeq_i$ {#equiv-iso}

<p class="entry-definition">An Equiv is a bijection packaged with its inverse and inverse laws. Structured equivalences additionally preserve operations or geometry, such as linear equivalences and isometry equivalences.</p>
<p class="entry-scope">A bare bijection transports set-level data, not arbitrary algebraic or metric properties without the corresponding structure. Lean’s ≃ᵢ denotes an isometry equivalence; a linear isometry equivalence carries additional linear data.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## star / StarRing ($\dagger$) {#star-ring}

<p class="entry-definition"><code>star</code> is the involutive antimultiplicative map ($\mathrm{star}(\mathrm{star}\,a)=a$, $\mathrm{star}(ab)=\mathrm{star}\,b\,\mathrm{star}\,a$) abstracting complex conjugation and the operator <a href="#adjoint-operator">adjoint</a>; <code>StarRing</code>/<code>StarAlgebra</code> carry it, and <code>IsSelfAdjoint a</code> is defined as <code>star a = a</code> — the condition characterizing <a href="#self-adjoint-operator">self-adjoint operators</a> $a^\dagger = a$.</p>
<!--P:star-ring--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="14" x2="66" y1="40" y2="40"></line><circle cx="30" cy="26" fill="currentColor" r="3" stroke="none"></circle><circle cx="30" cy="54" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M 30 26 L 30 54" stroke="var(--fg-dim)" stroke-dasharray="3 3"></path><circle cx="54" cy="40" fill="none" r="4" stroke="var(--ok)"></circle><path d="M 50 36 L 58 44" stroke="var(--ok)"></path><path d="M 58 36 L 50 44" stroke="var(--ok)"></path><text fill="var(--fg-dim)" font-size="9" stroke="none" x="22" y="22">a</text><text fill="var(--fg-dim)" font-size="9" stroke="none" x="22" y="66">a*</text></svg></div><p class="plain-text">Flipping a complex number across the real axis (conjugation) is a 'mirror' that, applied twice, returns you home — and on operators the matching mirror is the adjoint. <strong><code>star</code></strong> is Lean's single name for that involution in general, and <strong><code>StarRing</code></strong> / <code>StarAlgebra</code> are the structures that carry it compatibly with multiplication. An element fixed by its own mirror satisfies <code>IsSelfAdjoint a</code>, the proposition <code>star a = a</code> — the algebraic backbone of 'Hermitian'. In PhysProof this is what underlies the <a href="#adjoint-operator">adjoint</a> and the <a href="#self-adjoint-operator">self-adjoint operators</a> that represent physical observables.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## deriv / fderiv {#deriv-fderiv}

<p class="entry-definition"><code>deriv f x</code> is the derivative value in the codomain for a function of one scalar variable. <code>fderiv</code> is the Fréchet derivative, a continuous linear map approximating the function to first order.</p>
<p class="entry-scope">Mathlib totalizes these operations; rewrite and calculus theorems require differentiability or a <code>HasDerivAt</code>/<code>HasFDerivAt</code> witness. In particular <code>deriv f x</code> is not always a scalar when f is vector-valued.</p>

<p>Source: <code>PhysProof/Physics/Classical/Lagrangian.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## $\int$ / MeasureTheory.integral {#bochner-integral}

<p class="entry-definition">The Bochner integral integrates suitable functions with values in a normed vector space, generalizing scalar integration. Integrability requires measurability and an integrable norm in the relevant complete-space setting.</p>
<p class="entry-scope">Mathlib totalizes the integral, using zero when required integrability conditions fail. An integral expression alone therefore does not establish convergence or a physically meaningful finite expectation.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## tsum ($\sum'$) / HasSum / Summable {#tsum-summable}

<p class="entry-definition"><code>HasSum</code> states convergence of a family’s partial sums to a value; <code>Summable</code> asserts such a value exists; <code>tsum</code> is Mathlib’s totalized infinite-sum operation.</p>
<p class="entry-scope">A tsum used outside its summability conditions may return the default zero. The ℓ² norm is the square root of the sum of squared magnitudes, not that sum itself.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Quotient / Setoid ($\llbracket\cdot\rrbracket$) {#quotient-setoid}

<p class="entry-definition">A <code>Setoid α</code> bundles an equivalence relation $\approx$ on a type $\alpha$; <code>Quotient s</code> is the type of its $\approx$-classes, with the canonical map $\llbracket\cdot\rrbracket$ and <code>Quotient.lift</code> sending an $\approx$-respecting $f : \alpha \to \beta$ to $\mathrm{Quotient}\,s \to \beta$. The <a href="#metric-completion">metric completion</a> (Cauchy sequences mod null difference) and <a href="#fock-space">Fock space</a> are constructed as such quotients.</p>
<!--P:quotient-setoid--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="22" fill="currentColor" r="3" stroke="none"></circle><circle cx="34" cy="18" fill="currentColor" r="3" stroke="none"></circle><circle cx="28" cy="32" fill="currentColor" r="3" stroke="none"></circle><path d="M16 14 a14 12 0 0 1 26 4 a12 12 0 0 1 -22 8 Z" stroke="var(--rule)" stroke-dasharray="3 3"></path><path d="M50 30 l8 0" stroke="var(--accent2)"></path><path d="M54 26 l6 4 -6 4" stroke="var(--accent2)"></path><circle cx="68" cy="30" fill="none" r="4" stroke="var(--heading)"></circle><circle cx="68" cy="30" fill="var(--ok)" r="1.6" stroke="none"></circle></svg></div><p class="plain-text">On a clock, 13:00 and 1:00 are different labels for the same position — once you agree to treat times that differ by twelve hours as equal, twenty-four numbers collapse into twelve. A <strong>Setoid</strong> is a type packaged with such an agreement: an equivalence relation saying which elements count as the same. <strong>Quotient</strong> then performs the collapse, with <code>⟦a⟧</code> the equivalence class of $a$ and <code>Quotient.lift</code> the tool that promotes a function on raw elements to one on classes — provided it gives equal answers to related inputs. PhysProof builds the <a href="#metric-completion">metric completion</a> and <a href="#fock-space">Fock space</a> exactly this way, quotienting Cauchy sequences and tensor symmetries down to their honest classes.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## Prod ($\times$) / Sum ($\oplus$) / Option {#prod-sum-option}

<p class="entry-definition"><code>Prod α β</code> ($\alpha \times \beta$) is the type of pairs with projections <code>.1</code>, <code>.2</code>; <code>Sum α β</code> ($\alpha \oplus \beta$) is the disjoint union with injections <code>.inl</code>, <code>.inr</code>; <code>Option α</code> adjoins a <code>none</code> to the values of $\alpha$. <code>Prod</code> is the constant-fibre case of a <a href="#sigma-subtype">Sigma type</a>, and all three are ordinary <a href="#lean-inductive">inductive</a> definitions.</p>
<!--P:prod-sum-option--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="16" rx="2" stroke="var(--heading)" width="24" x="10" y="14"></rect><circle cx="18" cy="22" fill="currentColor" r="2" stroke="none"></circle><circle cx="26" cy="22" fill="var(--accent2)" r="2" stroke="none"></circle><path d="M46 14 l-8 16 M54 14 l8 16" stroke="var(--accent2)"></path><circle cx="42" cy="30" fill="currentColor" r="2" stroke="none"></circle><circle cx="66" cy="30" fill="var(--ok)" r="2" stroke="none"></circle><rect fill="none" height="16" rx="8" stroke="var(--fg-dim)" width="28" x="40" y="50"></rect><circle cx="50" cy="58" fill="currentColor" r="2.4" stroke="none"></circle><circle cx="62" cy="58" fill="none" r="3" stroke="var(--bad)" stroke-dasharray="2 2"></circle></svg></div><p class="plain-text">Think of three everyday containers: a lunchbox with two compartments that are <em>both</em> filled, a fork in the road where you take <em>one</em> branch and a tag tells you which, and a slot that either holds a coin or sits empty. Those are exactly <strong>Prod</strong> (a pair <code>(a, b)</code> carrying an $\alpha$ <em>and</em> a $\beta$), <strong>Sum</strong> (a tagged <code>α ⊕ β</code> that is one <em>or</em> the other), and <strong>Option</strong> (<code>α</code> with an extra <code>none</code> bolted on for absence). They are the workhorse data combinators of Lean. Each is the simple, non-dependent shadow of a more general construct — <code>Prod</code> of a <a href="#sigma-subtype">Sigma type</a> and <code>Sum</code>/<code>Option</code> of ordinary <a href="#lean-inductive">inductive types</a>.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## PEmpty / PUnit / PLift {#pempty-punit}

<p class="entry-definition">PEmpty is an empty sort, PUnit has a canonical single inhabitant, and PLift moves data from a sort into an appropriate type.</p>
<p class="entry-scope">A universal proposition over an empty carrier is vacuously true; an existential over it is false. A trivial carrier can expose weak specifications, but neither a type’s name nor a lift establishes scientific content.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Nonempty / Inhabited {#nonempty-inhabited}

<p class="entry-definition"><code>Nonempty α</code> is a proposition asserting that α has an element. <code>Inhabited α</code> provides a chosen default element as data.</p>
<p class="entry-scope">Nonemptiness rules out one empty-carrier vacuity, but does not establish that a theorem’s conclusion is substantive or that its premises do not already contain its conclusion.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## List / Multiset {#list-type}

<p class="entry-definition"><code>List α</code> is the inductive type with constructors <code>nil</code> and <code>cons : α → List α → List α</code>; <code>Multiset α</code> is <code>List α</code> quotiented by permutation. Lists back the project's <a href="#abstract-syntax-tree">syntax trees</a> and finite traces; for unordered finite collections without duplicates the project uses <a href="#finset-fintype">Finset</a> instead.</p>
<!--P:list-type--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="12" stroke="var(--heading)" width="14" x="10" y="34"></rect><rect height="12" stroke="var(--heading)" width="14" x="30" y="34"></rect><rect height="12" stroke="var(--heading)" width="14" x="50" y="34"></rect><path d="M24 40 h6" stroke="var(--accent2)"></path><path d="M44 40 h6" stroke="var(--accent2)"></path><path d="M64 40 h8 l-3 -3 m3 3 l-3 3" stroke="var(--fg-dim)"></path><circle cx="75" cy="40" fill="var(--fg-dim)" r="1.6" stroke="none"></circle><text fill="var(--fg-dim)" font-size="7" stroke="none" x="17" y="43">1</text></svg></div><p class="plain-text">Think of a train where each car is hooked to the next: a locomotive pulls one car, which pulls the next, ending at the empty caboose. A <strong>List α</strong> is exactly that — a finite ordered sequence built from <code>nil</code> (the empty list) and <code>cons</code> (stick one element on the front), the textbook example of a recursive <a href="#lean-inductive">inductive type</a>. A <strong>Multiset</strong> is the same bag of cars but with the coupling order forgotten, so $[1,2]$ and $[2,1]$ count as equal. In PhysProof, abstract syntax trees, fuel-bounded execution traces, and most finite data are carried as Lists, because order matters and you can pattern-match down them.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## #check / #eval / #print axioms {#check-eval-print}

<p class="entry-definition"><code>#check</code> displays a term’s type, <code>#eval</code> executes compiled code, and <code>#print axioms</code> reports axioms reached through a declaration’s dependency closure.</p>
<p class="entry-scope">These commands answer different questions. A dependency report limited to the accepted axioms does not establish the adequacy of a specification, empirical accuracy, or that a different checkout was independently replayed.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## @[simp] / @[ext] / attributes {#lean-attribute}

<p class="entry-definition">An attribute annotates a declaration with metadata consumed by elaboration or by tactics: <code>@[simp]</code> enrolls a lemma in the default simp set, <code>@[ext]</code> registers it for extensionality reasoning, <code>@[instance]</code> makes it discoverable by typeclass resolution. They configure the behaviour of automation such as <a href="#tactic-simp">simp</a> and the <a href="#tactic-ext">ext</a> tactic rather than changing a declaration's logical content.</p>
<!--P:lean-attribute--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 14 h30 l14 14 v30 a3 3 0 0 1 -3 3 h-41 a3 3 0 0 1 -3 -3 v-41 a3 3 0 0 1 3 -3 z" stroke="var(--heading)"></path><circle cx="30" cy="24" fill="currentColor" r="3" stroke="none"></circle><path d="M24 40 h32" stroke="var(--fg-dim)"></path><path d="M24 48 h22" stroke="var(--fg-dim)"></path><path d="M52 56 l5 5 8 -10" stroke="var(--ok)"></path></svg></div><p class="plain-text">Think of stapling a routing label to a part as it leaves the workbench — "send this to the simplification station" or "file this under extensionality" — so the right machine picks it up automatically later. An <strong>attribute</strong> tags a declaration with such metadata: <code>@[simp]</code> registers a lemma as a rewrite rule the simplifier will reach for, <code>@[ext]</code> marks an extensionality lemma, and <code>@[instance]</code> adds an instance to typeclass search. In PhysProof these are how hundreds of small lemmas get wired into <strong>automation</strong> so proofs don't have to invoke each one by hand. Mis-tagging is a real hazard — an over-eager <code>@[simp]</code> lemma can loop or rewrite goals into a worse shape.</p></div></details><!--/P-->



Editorially reviewed 2026-10-10 · independent source verification pending

## notation / macro / infixl {#lean-notation}

<p class="entry-definition">Lean notation gives surface syntax for expressions; macros expand syntax before elaboration into kernel terms.</p>
<p class="entry-scope">A notation is understood through its expansion and elaboration. Changing notation can change the resulting term; the kernel checks that resulting term, not the prettiness or intended meaning of the syntax.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## symbiogenesis {#symbiogenesis}

<p class="entry-definition">Symbiogenesis is evolutionary innovation through the integration of previously separate organisms or lineages. A persistent partnership becomes a stronger candidate for a new evolutionary unit when its organization is inherited and its components have causally demonstrable roles in reproduction. Mitochondrial endosymbiosis supplies biological evidence for integration; an interaction between computer programs is not by itself equivalent evidence.</p>
<!--P:symbiogenesis--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="21" cy="24" r="10"/><circle cx="59" cy="24" r="10"/><path d="M26 35L33 44M54 35L47 44"/><rect x="21" y="44" width="38" height="27" rx="10"/><circle cx="32" cy="57" r="5"/><circle cx="48" cy="57" r="5"/><path d="M37 57h6"/></svg></div><p class="plain-text">Two workshops can trade parts; a new kind of factory emerges only when their cooperation is rebuilt in each new factory. The analogy shows the distinction between contact and inherited organization. It does not establish an evolutionary transition or define life. Fidelity: 80/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> When evaluating an interacting-program experiment, measure first discovery, later population takeover and inheritance of the partnership separately.</p>
<p><a href="/heritable-whole">The Heritable Whole</a> develops a proposed causal framework and experiments. Its model calculations are not new Lean theorems or empirical confirmation. <a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/52efde1cba679441babfec1de1eb181d41dcdd0e/item/docs/LIFE-COMPUTATION-SYMBIOGENESIS.md" target="_blank" rel="noopener">Source audit and scope</a>.</p>

Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Tomita–Takesaki modular theory {#modular-theory}

<p class="entry-definition">For a von Neumann algebra with a cyclic and separating vector, modular theory studies the closed Tomita operator, its polar decomposition and the resulting modular conjugation and one-parameter automorphism group.</p>
<p class="entry-scope">The in-tree modules develop named pieces of this machinery. Their explicit hypotheses and imported dependencies determine each result; this glossary does not assert completion of every modular-theory theorem.</p>

<p>Source: <code>PhysProof/Analysis/ModularTheory/Model.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Coulomb Hamiltonian / quadratic form {#coulomb-hamiltonian}

<p class="entry-definition">A Coulomb Hamiltonian combines kinetic energy with inverse-distance electrostatic interactions. A quadratic-form formulation studies its energy on a specified form domain before constructing an operator.</p>
<p class="entry-scope">Singular potentials make domains and relative bounds essential. Hydrogen energy formulas, many-electron stability and relativistic Dirac models are distinct claims, with distinct assumptions in the linked source tree.</p>

<p>Source: <code>PhysProof/Analysis/CoulombForm/Model.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Hadamard factorization {#hadamard-factorization}

<p class="entry-definition">Hadamard factorization expresses a nonzero entire function of finite order through its zeros, a canonical product and an exponential polynomial, subject to the appropriate growth and convergence conditions.</p>
<p class="entry-scope">The local factorization development makes summability, analyticity and nonzero hypotheses explicit. A formal product over zeros is not enough without convergence and control of the remaining zero-free factor.</p>

<p>Source: <code>PhysProof/Analysis/ComplexAnalysis/Hadamard/Factorization.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Cook–Levin theorem {#cook-levin}

<p class="entry-definition">The Cook–Levin theorem says Boolean satisfiability is NP-complete: each polynomial-time-verifiable decision problem can be transformed into a satisfiability instance in polynomial time while preserving its answer.</p>
<p class="entry-scope">The current repository has a Cook–Levin development containing machine encodings, tableaux and CNF compilation. A historical paper’s cited-theorem label describes that edition, not a live completeness report for the growing source tree.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/CookLevin/Model.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Boolean satisfiability (SAT) {#sat}

<p class="entry-definition">SAT asks whether a Boolean formula has an assignment of truth values making it true. A satisfying assignment is a certificate that can be checked by evaluating the formula.</p>
<p class="entry-scope">Finite-instance solver behavior and worst-case asymptotic complexity are different observations. Experiments on random 3-SAT do not settle P versus NP.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/RandomSAT.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Conjunctive normal form (CNF) {#cnf}

<p class="entry-definition">A CNF formula is a conjunction of clauses, each a disjunction of literals; a literal is a Boolean variable or its negation. In 3-CNF each clause has at most three literals under a common convention.</p>
<p class="entry-scope">The exact clause-size and sampling conventions matter. Encodings that introduce auxiliary variables preserve satisfiability when their construction is proved correct; they need not preserve the set of assignments verbatim.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/CookLevin/CNFExpansion.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Polynomial-time reduction {#polynomial-reduction}

<p class="entry-definition">A polynomial-time many-one reduction maps instances of one decision problem to another in polynomial time, with membership preserved in both directions.</p>
<p class="entry-scope">Such a reduction transfers an efficient solver for the target to the source. It does not by itself prove either problem hard; NP-hardness requires reductions from every problem in NP, typically by composition.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/CookLevin/Model.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## QMA (Quantum Merlin–Arthur) {#qma}

<p class="entry-definition">QMA is the quantum analogue of polynomial-time verification with a witness: a polynomial-size quantum certificate is checked by a polynomial-time quantum verifier with a bounded completeness–soundness gap.</p>
<p class="entry-scope">Acceptance probability, witness size, uniformity and the chosen circuit or machine model are part of the definition. The in-tree QMA modules state their encoding and verifier assumptions explicitly.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/QMA.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Graph coloring / chromatic number {#graph-coloring}

<p class="entry-definition">A proper vertex coloring assigns colors so adjacent vertices have different colors. The chromatic number is the least number of colors admitting such an assignment.</p>
<p class="entry-scope">Unit-distance plane coloring asks this for the graph joining points a unit distance apart. Finite obstruction graphs provide lower bounds; a plane-wide coloring provides an upper bound.</p>

<p>Source: <code>PhysProof/Combinatorics/PlaneColoring/Basic.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Moser spindle {#moser-spindle}

<p class="entry-definition">The Moser spindle is a seven-vertex unit-distance graph with chromatic number four. It provides a finite obstruction to coloring the Euclidean plane with three colors when unit-distance pairs must differ.</p>
<p class="entry-scope">A lower-bound witness does not supply a full plane coloring or determine the exact chromatic number of the plane. The local module records the finite graph and its stated geometric and coloring claims.</p>

<p>Source: <code>PhysProof/Combinatorics/MoserSpindle.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Horizontal lift {#horizontal-lift}

<p class="entry-definition">A horizontal lift follows a path in a bundle’s base by a path in the total space whose tangent vectors stay in the connection’s horizontal subspaces. An initial point fixes the intended fiber location.</p>
<p class="entry-scope">Existence and uniqueness require regularity and domain assumptions. The project’s repaired lift constructions must be distinguished from earlier open or degenerate statements in the same research history.</p>

<p>Source: <code>PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Parallel transport {#parallel-transport}

<p class="entry-definition">Parallel transport uses a connection to carry a vector or fiber element along a specified path while maintaining the connection’s notion of parallelism.</p>
<p class="entry-scope">The result depends on the connection and generally on the path. Abelian or additive transport theorems do not automatically cover noncommuting gauge groups such as SU(N).</p>

<p>Source: <code>PhysProof/Geometry/FiberBundle/ParallelTransportAlong.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Holonomy {#holonomy}

<p class="entry-definition">Holonomy is the transformation of fiber data obtained by parallel transport around a closed loop. Its dependence on loops encodes geometric information about a connection.</p>
<p class="entry-scope">Curvature describes infinitesimal transport behavior under appropriate smoothness assumptions. A bound or identity for one model or loop family must not be read as a general holonomy classification.</p>

<p>Source: <code>PhysProof/Geometry/FiberBundle/HolonomyIdentification.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Validation omnibus {#validation-omnibus}

<p class="entry-definition">The validation omnibus is a generated Lean registry and aggregate that assembles registered consistency results with their declarations and provenance.</p>
<p class="entry-scope">Its conjunction proves the listed statements under their recorded dependencies. It does not derive all physics, certify every measurement source, or cover unregistered experiments. Coverage uses an explicit denominator that must be refreshed with the registry.</p>

<p>Source: <code>PhysProof/Validation/Omnibus.lean</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Source revision {#source-revision}

<p class="entry-definition">A source revision identifies a particular version of a repository, normally by its Git commit hash. It lets a reader locate the exact definitions, statements and scripts used for a claim.</p>
<p class="entry-scope">A commit hash does not identify uncommitted edits, ignored dependencies or external data by itself. A verification receipt records the additional inputs needed to reproduce the claimed check.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Verification receipt {#verification-receipt}

<p class="entry-definition">A verification receipt records the inputs, method and result of a check, including the source revision, relevant tool versions and hashes of generated artifacts where applicable.</p>
<p class="entry-scope">Source inspection, compilation, independent replay and public-byte readback are different evidence grades. A receipt should name which one actually ran; a timestamp or successful command alone is not a universal certificate.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Pauli matrices {#pauli-matrices}

<p class="entry-definition">The Pauli matrices X, Y and Z are three Hermitian two-by-two matrices whose squares are the identity. They represent qubit spin observables and, together with the identity, span all two-by-two complex matrices.</p>
<p class="entry-scope">Tensor products of Pauli matrices describe multi-qubit observables. Outcomes and correlation bounds also require a specified state and measurement arrangement.</p>

<p>Source: <code>PhysProof/Physics/Quantum/Pauli.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Tsirelson bound {#tsirelson-bound}

<p class="entry-definition">For the CHSH correlation expression with two binary measurements per party, quantum theory bounds its absolute expectation by 2√2; local hidden-variable models obey the smaller bound 2.</p>
<p class="entry-scope">The bound concerns this particular correlation scenario and its operator assumptions. It is not a universal ceiling for every Bell expression.</p>

<p>Source: <code>PhysProof/Physics/Quantum/PauliCHSH.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## GHZ state / Mermin inequality {#ghz}

<p class="entry-definition">A Greenberger–Horne–Zeilinger state coherently superposes all-zero and all-one states of several qubits. Multipartite Mermin inequalities compare correlations attainable by local models with those of specified quantum measurements.</p>
<p class="entry-scope">Normalization, number of parties and sign conventions determine the exact numerical bound. The associated validation modules encode experimental inputs separately from the algebraic quantum-state calculation.</p>

<p>Source: <code>PhysProof/Validation/QuantumInfo/MerminGHZTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Quantum teleportation {#quantum-teleportation}

<p class="entry-definition">Quantum teleportation transfers an unknown quantum state using shared entanglement, a local measurement, classical communication and a conditional correction at the receiver.</p>
<p class="entry-scope">It transfers the state without creating an additional perfect copy, and the classical message prevents faster-than-light communication. A fidelity benchmark must specify its input ensemble and comparison threshold.</p>

<p>Source: <code>PhysProof/Validation/QuantumInfo/TeleportationTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Superdense coding {#superdense-coding}

<p class="entry-definition">Superdense coding uses a shared entangled pair to encode two classical bits into local operations on one qubit, which is then transmitted and jointly measured with the other half.</p>
<p class="entry-scope">The two-bit capacity includes the pre-shared entanglement resource. It does not mean an isolated qubit directly carries two independently readable classical bits without assistance.</p>

<p>Source: <code>PhysProof/Validation/QuantumInfo/SuperdenseCapacityTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Grover search {#grover-search}

<p class="entry-definition">Grover’s algorithm uses quantum amplitude amplification to find a marked item in an unstructured oracle search with quadratically fewer queries than classical exhaustive search in the standard model.</p>
<p class="entry-scope">The speedup is in oracle-query count under stated assumptions; it does not make all NP problems easy. The in-tree three-qubit circuit is a finite example, separate from a general complexity theorem.</p>

<p>Source: <code>PhysProof/Physics/Quantum/GroverThreeQubit.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Casimir effect {#casimir-effect}

<p class="entry-definition">The Casimir effect is a force associated with changes in quantum-field fluctuations caused by geometry and material boundaries. In an ideal parallel-plate vacuum model, its magnitude depends strongly on plate separation.</p>
<p class="entry-scope">Real comparisons require material response, geometry, temperature and experimental uncertainties. Encoding a measured force and checking an interval does not prove the full field-theoretic calculation.</p>

<p>Source: <code>PhysProof/Validation/CondensedMatter/CasimirQHETest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Josephson effect {#josephson-effect}

<p class="entry-definition">The Josephson effect concerns coherent transfer between superconductors across a weak link. The ideal AC relation connects voltage to phase-evolution rate: dφ/dt = 2eV/ℏ.</p>
<p class="entry-scope">The module’s derivation applies to its explicitly stated phase and electromagnetic assumptions. Experimental voltage–frequency agreement is recorded separately with its measurement uncertainty.</p>

<p>Source: <code>PhysProof/Physics/CondensedMatter/JosephsonRelation.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Superconductivity {#superconductivity}

<p class="entry-definition">Superconductivity is a phase characterized by electrical transport without DC resistance and magnetic-field expulsion under appropriate conditions. Conventional superconductors are commonly modeled through paired electrons and a coherent condensate.</p>
<p class="entry-scope">Critical temperature, field and current depend on the material. A simple gap or transition-temperature benchmark does not by itself establish a general microscopic theory of superconductivity.</p>

<p>Source: <code>PhysProof/Validation/CondensedMatter/SuperconductorTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Quantum Hall effect {#quantum-hall-effect}

<p class="entry-definition">The quantum Hall effect exhibits plateaus of transverse conductance in two-dimensional electronic systems. Integer and fractional plateaus involve different physics, with conductance expressed in units of e²/h.</p>
<p class="entry-scope">The plateau index, sample conditions and uncertainty are part of a benchmark. A recorded rational value does not alone prove topological quantization or the many-body mechanism of fractional states.</p>

<p>Source: <code>PhysProof/Validation/CondensedMatter/CasimirQHETest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Neutrino oscillation {#neutrino-oscillation}

<p class="entry-definition">Neutrino oscillation is the change in detected flavor arising from interference between neutrino mass eigenstates. Probabilities depend on mixing parameters, mass-squared differences, distance and energy.</p>
<p class="entry-scope">Oscillation measurements constrain mass differences and mixing; they do not by themselves determine the absolute neutrino mass scale. PhysProof’s benchmarks encode specified measured ranges.</p>

<p>Source: <code>PhysProof/Validation/ParticlePhysics/NeutrinoTest.lean</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Endosymbiosis {#endosymbiosis}

<p class="entry-definition">Endosymbiosis is an association in which one organism lives inside another. Evolutionary integration of an endosymbiont can involve gene transfer, functional dependence and coordinated inheritance.</p>
<p class="entry-scope">Mitochondrial ancestry provides evidence for a historical integration. The Heritable Whole distinguishes ancestry evidence from experiments testing present dependence and transmission.</p>

<p>Source: <code>Papers/heritable-whole/paper.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Holobiont {#holobiont}

<p class="entry-definition">A holobiont is a host considered together with its associated organisms. The term identifies an ecological association; its boundaries and persistence depend on the system being studied.</p>
<p class="entry-scope">Calling an association a holobiont does not establish that it reproduces as one hereditary unit or is a unit of selection. Those stronger claims require specified inheritance and fitness evidence.</p>

<p>Source: <code>Papers/heritable-whole/paper.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Major evolutionary transition {#major-evolutionary-transition}

<p class="entry-definition">A major evolutionary transition involves changes in how reproducing entities cooperate, transmit information and form higher-level organization, such as cells joining a multicellular lineage.</p>
<p class="entry-scope">The paper uses this literature to motivate tests of functional dependence and inherited organization. It does not define every transition by merger or assert that all persistent partnerships are new organisms.</p>

<p>Source: <code>Papers/heritable-whole/paper.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Multilevel selection {#multilevel-selection}

<p class="entry-definition">Multilevel selection analyzes how differences in reproductive success operate within and between groups or organizational levels. The chosen entities and transmission scheme determine the relevant comparison.</p>
<p class="entry-scope">Group-level persistence alone does not identify the selection mechanism. The paper asks for component, intervention and lineage evidence to separate competing causal accounts.</p>

<p>Source: <code>Papers/heritable-whole/paper.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Heritability / hereditary persistence {#heritability}

<p class="entry-definition">Hereditary persistence concerns what descendants retain or reconstruct through transmission. Statistical heritability instead quantifies a population-specific contribution of inherited variation to trait variation under a chosen model.</p>
<p class="entry-scope">These meanings should not be conflated. The paper’s operational transmission tests concern retained organization under a declared budget, not a universal variance-component estimate for every trait.</p>

<p>Source: <code>Papers/heritable-whole/paper.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Unit of selection {#selection-unit}

<p class="entry-definition">A unit of selection is an entity or level for which heritable variation and differential reproductive success are being assessed in a specified evolutionary account.</p>
<p class="entry-scope">A composite can show cooperation without demonstrated joint inheritance. The Heritable Whole treats stronger unit claims as hypotheses needing causal and transmission evidence.</p>

<p>Source: <code>Papers/heritable-whole/paper.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Causal intervention {#causal-intervention}

<p class="entry-definition">A causal intervention deliberately changes a specified feature to test its effect while controlling relevant alternatives. Separation, sham handling and reassembly can distinguish a functional dependency from incidental association.</p>
<p class="entry-scope">An intervention identifies only the contrast its design supports. Handling damage, resource changes and altered opportunities can confound an apparent dependence unless they are measured or controlled.</p>

<p>Source: <code>Papers/heritable-whole/paper.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Empirical slack {#empirical-slack}

<p class="entry-definition">Empirical slack is the room between an encoded measurement interval and a declared theoretical bound. A wide bound can accept the measurement while discriminating little among competing physical models.</p>
<p class="entry-scope">PhysProof’s detector scores specified containment patterns and flags special constructions separately. Its score is an audit heuristic, not a confidence probability or a substitute for source and model review.</p>

<p>Source: <code>scripts/detect-empirical-slack.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Lean declaration {#declaration}

<p class="entry-definition">A Lean declaration introduces a named constant into the environment, such as a definition, theorem, inductive type or axiom. Its type and, when present, value determine its formal role.</p>
<p class="entry-scope">Source-line counts, declaration counts and tracked proof-obligation closures count different objects. A theorem’s name alone does not state its assumptions or establish its scientific interpretation.</p>

<p>Source: <code>AGENTS.md</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Inhabitation-only proof {#inhabitation-only}

<p class="entry-definition">An inhabitation-only audit finding identifies a purported substantive closure whose witness merely inhabits a permissive type while leaving the intended mathematical or physical content unestablished.</p>
<p class="entry-scope">An existence proof can be mathematically meaningful. The concern is a mismatch between the intended claim and a type admitting a cheap or degenerate witness; review the specific statement and audit evidence.</p>

<p>Source: <code>scripts/classify-proof-kind.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Warrant-empty proof {#warrant-empty}

<p class="entry-definition">A warrant-empty finding records that a purported result depends on a refuted or inconsistent warrant, so its accepted proof term does not supply the intended evidential support.</p>
<p class="entry-scope">This is an honesty classification, distinct from an open proof or a merely assumed but unrefuted axiom. The named dependency and contradiction evidence determine the finding.</p>

<p>Source: <code>scripts/classify-proof-kind.py</code></p>


Editorially reviewed 2026-10-10 · independent source verification pending

## Source inspection {#source-inspection}

<p class="entry-definition">Source inspection means reading declarations, implementations and recorded evidence to determine what they say and how they are connected. It is a useful but limited verification step.</p>
<p class="entry-scope">Reading a proof body or counting tokens does not establish that the current tree compiles, that all transitive dependencies are clean, or that the public site serves the inspected bytes.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Kernel replay {#kernel-replay}

<p class="entry-definition">Kernel replay rechecks exported or compiled declarations with a specified checker against the required environment. An independent checker can provide evidence beyond the original build.</p>
<p class="entry-scope">The receipt must identify source, inputs, toolchain, axioms and outcome. A build-cache timestamp or a historical successful run is not a replay receipt for the current checkout.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Yang–Mills theory {#yang-mills}

<p class="entry-definition">Yang–Mills theory is a gauge theory of a connection with curvature F and an action quadratic in F. Nonabelian gauge symmetry makes the field interact with itself.</p>
<p class="entry-scope">The four-dimensional quantum existence and mass-gap problem is distinct from classical field equations, perturbative calculations and exact two-dimensional models. PhysProof records each construction and its remaining assumptions separately.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code> · <a href="https://www.claymath.org/millennium/yang-mills-the-maths-gap/" target="_blank" rel="noopener">Clay problem statement</a></p>
<p class="entry-references"><a href="https://www.claymath.org/millennium/yang-mills-the-maths-gap/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and scope compared with the cited primary documentation; local path provides implementation context. No fresh independent kernel replay or experimental replication claimed.

## Value of information {#value-of-information}

<p class="entry-definition">The value of information is the reduction in optimal expected loss made possible by observing a signal before acting. In a finite decision problem, free optional information has nonnegative value because the agent can ignore it. Positive statistical dependence alone does not guarantee a useful decision: every observation may still favor the same action. The value depends on the probability model, available actions and chosen loss.</p>
<!--P:value-of-information--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 58V20M12 58H68"/><path d="M19 30H63M19 46H63"/><path d="M55 31V44M50 39L55 45L60 39"/><circle cx="29" cy="30" r="3"/><circle cx="29" cy="46" r="3"/></svg></div><p class="plain-text">A weather forecast can help choose whether to carry an umbrella. Its value is the avoidable cost of getting that choice wrong, not the number of details in the forecast. If carrying an umbrella is already best in every possible case, an informative forecast may change no decision. This example illustrates a stated decision model; it does not establish that the forecast is accurate or decide whose welfare should matter.</p></div></details><!--/P-->
<p><a href="/compassionate-intelligence#information-has-decision-value-only-relative-to-an-objective">Compassionate Intelligence, Section 5</a>, proves the finite result and its information bounds. The formal supplement is <code>CompassionateDecision.lean</code>; Appendix A records its source and verification scope. An entry’s source review is separate from any current build or global proof count. See <a href="#mutual-information">mutual information</a>.</p>

Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Functional care {#functional-care}

<p class="entry-definition">Functional care is the paper’s proposed criterion for assistance: retain relevant encounters, estimate another’s condition with appropriate uncertainty, choose actions under an explicit commitment to welfare and agency, and respond to correction and outcomes. It can be evaluated through actual benefit, consent and responsive behavior. It does not assert that a system shares another’s felt experience or is itself a moral patient.</p>
<!--P:functional-care--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><circle cx="20" cy="29" r="9"/><circle cx="60" cy="29" r="9"/><path d="M13 48H27M53 48H67M31 24H49L44 19M49 24L44 29M49 46H31L36 41M31 46L36 51"/><path d="M20 59C30 71 50 71 60 59"/></svg></div><p class="plain-text">A useful assistant remembers that a person refused one form of help, proposes another, and checks whether it actually helps. The test is what the interaction enables and how it respects correction, not whether the assistant produces comforting words. The example does not reveal the assistant’s private experience, and benefit must be measured rather than assumed.</p></div></details><!--/P-->
<p><a href="/compassionate-intelligence">Compassionate Intelligence</a> connects this proposed framework to finite decision theory, biological and hardware evidence, and an explicitly prospective experiment. An ethical commitment supplies the welfare objective; physics alone does not supply it.</p>

Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Loss function {#loss-function}

<p class="entry-definition">A loss function assigns a numerical cost to an outcome and an action or prediction. Expected loss averages that cost under a specified probability law.</p>
<p class="entry-scope">The choice of loss expresses the decision objective. A prediction score does not become a measure of welfare merely because its variables are given human meanings.</p>
<!--P:loss-function--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 60H68M18 60V42H30V60M34 60V30H46V60M50 60V18H62V60"/></svg></div><p class="plain-text">An umbrella decision can count getting wet and carrying an unnecessary umbrella differently. The score makes those choices explicit; it does not decide which costs a person ought to accept.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Bayes risk {#bayes-risk}

<p class="entry-definition">Bayes risk is the least expected loss achievable by the allowed decision rules under a specified probability model and information available to the decision maker.</p>
<p class="entry-scope">Finite nonempty action and observation spaces ensure minima in the paper’s model. An optimal modeled decision need not be optimal under the actual outcome law, and an algorithm may fail to find that optimum.</p>
<!--P:bayes-risk--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><circle cx="22" cy="40" r="12"/><circle cx="58" cy="40" r="12"/><path d="M34 40H46M40 34L46 40L40 46"/></svg></div><p class="plain-text">Choose the best umbrella rule using the forecast model and the costs you declared. It is best for that model; a badly calibrated forecast can still produce poor choices.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Logarithmic score / log loss {#logarithmic-score}

<p class="entry-definition">Logarithmic loss penalizes a probability forecast q at outcome y by −log q(y). Lower expected loss is better; a forecast assigning zero probability to an outcome that occurs has infinite loss under the extended-real convention.</p>
<p class="entry-scope">The paper uses natural logarithms and support restrictions. This loss is unbounded near zero, so bounded-loss robustness theorems require a probability floor or another separately justified assumption.</p>
<!--P:logarithmic-score--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 64V16M12 64H68M18 54C30 54 40 26 64 24"/><circle cx="44" cy="36" r="4"/></svg></div><p class="plain-text">A confident wrong forecast receives a much larger penalty than a cautious one. This is a scoring convention for predictions, not a direct measurement of suffering.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Proper scoring rule {#proper-scoring-rule}

<p class="entry-definition">A proper scoring rule is a forecast evaluation rule whose expected score is optimized by reporting the true probability law. For a loss convention, truthful reporting minimizes expected loss; strict propriety makes the optimum unique.</p>
<p class="entry-scope">The expectation and optimization refer to the stated distribution and forecasting class. Propriety does not certify model calibration, causal interpretation or ethical adequacy.</p>
<!--P:proper-scoring-rule--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 24H66M14 40H66M14 56H66"/><circle cx="26" cy="24" r="5"/><circle cx="52" cy="40" r="5"/><circle cx="36" cy="56" r="5"/></svg></div><p class="plain-text">The scoring rule rewards honest probabilities when outcomes follow the law used to evaluate it. It cannot make an inaccurate weather model accurate by itself.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Total variation distance {#total-variation-distance}

<p class="entry-definition">Total variation distance between two probability laws is the largest difference they assign to the same measurable event. For finite laws P and Q it is one half of the sum of |P(x) − Q(x)|, and lies between zero and one.</p>
<p class="entry-scope">A small numerical error is not necessarily small total variation: point masses at distinct outputs have distance one even when the outputs are very close in a numerical metric.</p>
<!--P:total-variation-distance--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 60H68M18 60V42H30V60M34 60V30H46V60M50 60V18H62V60"/></svg></div><p class="plain-text">Two forecasters can be compared by finding the event on which their probability assignments disagree most. This compares probability laws, not the physical distance between outcomes.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Pinsker inequality {#pinsker-inequality}

<p class="entry-definition">Pinsker’s inequality bounds total variation by relative entropy: TV(P,Q) ≤ √(D_KL(P∥Q)/2) when relative entropy uses natural logarithms and total variation has the half-L1 normalization.</p>
<p class="entry-scope">For information in bits, the square root contains an additional factor ln 2. The Compassionate Intelligence paper cites this inequality; it does not claim its Pinsker step as a newly kernel-checked theorem.</p>
<!--P:pinsker-inequality--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><circle cx="22" cy="40" r="12"/><circle cx="58" cy="40" r="12"/><path d="M34 40H46M40 34L46 40L40 46"/></svg></div><p class="plain-text">An information-based upper bound can limit how far two probability assignments differ. The bound does not identify the real-world variables or establish the correctness of either assignment.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Model misspecification {#model-misspecification}

<p class="entry-definition">Model misspecification is a mismatch between a model’s assumptions or probability law and the process it is intended to represent. A theorem evaluated under model q therefore need not give the same performance guarantee under actual law P.</p>
<p class="entry-scope">The paper also distinguishes model-averaged guarantees from guarantees for each fixed source. An update may worsen a source-specific prediction even when that source has positive prior support; that example is not by itself proof that the source was excluded from the model class.</p>
<!--P:model-misspecification--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 64V16M12 64H68M18 54C30 54 40 26 64 24"/><circle cx="44" cy="36" r="4"/></svg></div><p class="plain-text">A forecast can optimize its internal score while systematically misunderstanding local weather. Having the right possibility on a list does not ensure that every update improves its prediction.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Coupling of probability distributions {#probability-coupling}

<p class="entry-definition">A coupling is a joint probability distribution whose marginals are the two laws being compared. For finite laws on the same space, a maximal coupling can make the probability of unequal outcomes equal their total variation distance.</p>
<p class="entry-scope">The paper constructs couplings to compare complete finite trajectories under explicit conditional error bounds. Choosing a joint mathematical comparison does not assert that two physical systems share a causal connection or an independent error mechanism.</p>
<!--P:probability-coupling--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 24H66M14 40H66M14 56H66"/><circle cx="26" cy="24" r="5"/><circle cx="52" cy="40" r="5"/><circle cx="36" cy="56" r="5"/></svg></div><p class="plain-text">Two forecast simulations can share random choices so they agree as often as their individual probabilities allow. This is a comparison device; it does not physically connect the weather systems.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Pain and nociception {#pain-nociception}

<p class="entry-definition">Pain refers to a personal aversive experience involving sensation and emotion, connected with actual or possible bodily damage or a similar experience. Nociception is neural encoding of potentially harmful stimuli; it need not produce pain.</p>
<p class="entry-scope">IASP distinguishes the experience from sensory-neuron activity and recognizes that inability to communicate does not rule out pain. The paper uses this distinction to limit what neural, behavioral and machine measurements can establish.</p>
<!--P:pain-nociception--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 60H68M18 60V42H30V60M34 60V30H46V60M50 60V18H62V60"/></svg></div><p class="plain-text">A withdrawal response and a person’s experience answer different questions. An alarm signal alone cannot tell the whole story of an experience; this comparison is not a diagnostic test.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>; <a href="https://www.iasp-pain.org/resources/terminology/">IASP terminology</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Cognitive and affective empathy {#cognitive-affective-empathy}

<p class="entry-definition">Cognitive empathy concerns understanding or estimating another’s condition or perspective. Affective empathy concerns vicarious feeling. The paper distinguishes both from compassion expressed through attempts to improve another’s condition.</p>
<p class="entry-scope">Information quantity, shared arousal, favorable language or helping behavior alone does not measure all of these constructs. Evidence that a system responds usefully does not establish shared subjective experience.</p>
<!--P:cognitive-affective-empathy--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><circle cx="22" cy="40" r="12"/><circle cx="58" cy="40" r="12"/><path d="M34 40H46M40 34L46 40L40 46"/></svg></div><p class="plain-text">Understanding why someone is distressed, feeling distress with them and helping them are related but separable. One successful act does not show that all three occurred.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Moral uncertainty {#moral-uncertainty}

<p class="entry-definition">Moral uncertainty concerns uncertainty about ethical judgments, principles or their application. It differs from empirical uncertainty about whether a being suffers or whether an intervention helps.</p>
<p class="entry-scope">The paper exposes a normative premise and reports how action comparisons depend on assumptions. Its probability and information identities do not choose the welfare objective or settle competing moral theories.</p>
<!--P:moral-uncertainty--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 64V16M12 64H68M18 54C30 54 40 26 64 24"/><circle cx="44" cy="36" r="4"/></svg></div><p class="plain-text">Uncertainty about what happened differs from disagreement about what matters. A careful decision can state both without pretending that a more accurate measurement resolves every ethical question.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Normative premise {#normative-premise}

<p class="entry-definition">A normative premise states an evaluative or prescriptive commitment used in an argument. In the paper, giving avoidable suffering positive weight while holding other morally relevant consequences fixed supplies the ethical direction of the action comparison.</p>
<p class="entry-scope">The algebra establishes consequences conditional on that premise and the modeled quantities. It does not derive the ethical commitment from descriptive physics or provide a complete moral theory.</p>
<!--P:normative-premise--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 24H66M14 40H66M14 56H66"/><circle cx="26" cy="24" r="5"/><circle cx="52" cy="40" r="5"/><circle cx="36" cy="56" r="5"/></svg></div><p class="plain-text">A route planner can compute the shortest route only after a destination is chosen. The comparison illustrates the role of a stated objective; human welfare and rights are not exhausted by a single routing cost.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Bayesian posterior {#bayesian-posterior}

<p class="entry-definition">A Bayesian posterior is a probability distribution updated after evidence using the prior and likelihood. In a finite model with positive evidence probability, posterior weights are proportional to prior weight times likelihood.</p>
<p class="entry-scope">Conditioning requires the relevant support conditions. The resulting probabilities depend on the model; a posterior is not automatically an empirically calibrated estimate or proof of the hypothesis.</p>
<!--P:bayesian-posterior--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 60H68M18 60V42H30V60M34 60V30H46V60M50 60V18H62V60"/></svg></div><p class="plain-text">New observations change the relative weights on possible explanations. The update follows the model’s rules, so checking the explanations and likelihoods remains necessary.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Stochastic kernel {#stochastic-kernel}

<p class="entry-definition">A stochastic kernel assigns a probability law on next states or outputs to each input state, with measurable dependence on the input for each measurable output event. In a finite model it is a table of nonnegative conditional probabilities whose row sums are one.</p>
<p class="entry-scope">This probabilistic meaning of kernel differs from a proof-assistant kernel, operating-system kernel or numerical compute kernel. A well-formed transition table does not show that the law fits a physical process.</p>
<!--P:stochastic-kernel--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><circle cx="22" cy="40" r="12"/><circle cx="58" cy="40" r="12"/><path d="M34 40H46M40 34L46 40L40 46"/></svg></div><p class="plain-text">Each row describes the modeled chances of what happens next from one current state. The table is a specification that needs evidence before it describes a particular device or person.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Moral patienthood {#moral-patienthood}

<p class="entry-definition">Moral patienthood concerns whether an entity’s interests or welfare count for its own sake in ethical consideration. It is distinct from moral agency, the capacity to bear relevant responsibilities for actions.</p>
<p class="entry-scope">The paper leaves artificial moral patienthood open. Computational capability, a formal information relation or useful assistance alone does not establish subjective experience or settle that ethical status.</p>
<!--P:moral-patienthood--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 64V16M12 64H68M18 54C30 54 40 26 64 24"/><circle cx="44" cy="36" r="4"/></svg></div><p class="plain-text">An entity may merit consideration without being able to make responsible choices. This distinction clarifies two questions; it does not decide the status of a particular artificial system.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Superintelligence {#superintelligence}

<p class="entry-definition">Superintelligence names a prospective intelligence with capabilities substantially exceeding human capabilities in the relevant domains. The comparison depends on which cognitive and practical abilities are specified.</p>
<p class="entry-scope">In the Compassionate Intelligence paper this is a motivating prospective capability, not a status certified for a system in its reviewed experiments. Greater capability does not by itself establish care, consciousness or moral patienthood.</p>
<!--P:superintelligence--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 24H66M14 40H66M14 56H66"/><circle cx="26" cy="24" r="5"/><circle cx="52" cy="40" r="5"/><circle cx="36" cy="56" r="5"/></svg></div><p class="plain-text">A much stronger planner could find better ways to help or better ways to manipulate. Capability and the objective guiding its use remain separate questions.</p></div></details><!--/P-->
<p>Source: <a href="/compassionate-intelligence">Compassionate Intelligence</a>.</p>

Source reviewed 2026-10-10 at revision f5b953984852 · Definition and scope checked against the published manuscript; formal status follows its explicit claim labels. No new experiment or independent kernel replay asserted.

## Session journal {#journal}

<p class="entry-definition">A session journal is the authored technical record of a work period: its outcome, substantive changes, supporting checks, remaining uncertainty and next decision.</p>
<p class="entry-scope">PhysProof journals lead with the consequence and link detailed evidence. Historical text remains unchanged; corrections are attributed followups. A journal reports what was checked and does not itself establish a fresh build, kernel replay or verified publication.</p>
<!--P:journal--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="18" width="22" height="44" rx="3"/><path d="M16 28H26M16 36H26M16 44H26M34 40H48M42 34L48 40L42 46"/><circle cx="60" cy="40" r="11"/></svg></div><p class="plain-text">A laboratory notebook connects an observation to the experiment and its limitations. The analogy concerns accountable records, not a claim that writing an observation proves it.</p></div></details><!--/P-->
<p>Source: <code>docs/SESSION-CONTINUITY.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Session capsule {#session-capsule}

<p class="entry-definition">A session capsule is a short, separately authored account of a session or investigation, stating its outcome, changes, uncertainty, next decision and evidence links.</p>
<p class="entry-scope">The capsule supplies the concise opening independently of the full journal. It does not replace the journal, heartbeat or verification. Missing historical capsules stay labeled legacy, and conflicting authored accounts remain visible for review.</p>
<!--P:session-capsule--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="18" width="22" height="44" rx="3"/><path d="M16 28H26M16 36H26M16 44H26M34 40H48M42 34L48 40L42 46"/><circle cx="60" cy="40" r="11"/></svg></div><p class="plain-text">A research abstract helps a reader decide which detailed record to open. It summarizes the evidence rather than replacing the experiment or the full report.</p></div></details><!--/P-->
<p>Source: <code>docs/SESSION-CONTINUITY.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Provenance {#provenance}

<p class="entry-definition">Provenance records where a claim or artifact came from and which people or processes, inputs and transformations produced it.</p>
<p class="entry-scope">For PhysProof, useful provenance includes author and session identity, source revision, input hashes, tool versions and links to the actual evidence. A complete history makes a claim traceable; it does not establish that the claim is scientifically correct.</p>
<!--P:provenance--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="18" width="22" height="44" rx="3"/><path d="M16 28H26M16 36H26M16 44H26M34 40H48M42 34L48 40L42 46"/><circle cx="60" cy="40" r="11"/></svg></div><p class="plain-text">A labeled sample carries its collection location and handling history. Those labels let a later investigator trace the sample, but do not determine the experiment’s result.</p></div></details><!--/P-->
<p>Source: <code>docs/SESSION-CONTINUITY.md</code> · <code>docs/REPRODUCIBILITY.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Citation {#citation}

<p class="entry-definition">A citation is an identifiable reference to a source offered as support, context or attribution for a statement.</p>
<p class="entry-scope">The cited passage must support the particular claim and its scope. A valid URL, existing repository path or mechanically accepted evidence field is not proof that the source was read or that it establishes the claim. PhysProof’s reading contract requires the relevant source itself, not a self-authored reading flag.</p>
<!--P:citation--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="18" width="22" height="44" rx="3"/><path d="M16 28H26M16 36H26M16 44H26M34 40H48M42 34L48 40L42 46"/><circle cx="60" cy="40" r="11"/></svg></div><p class="plain-text">A citation is a direction to a shelf and page where the reader can inspect the evidence. A correct address alone does not guarantee that the page says what the writer claims.</p></div></details><!--/P-->
<p>Source: <code>docs/SESSION-CONTINUITY.md</code> · <code>docs/DOCUMENTATION-CONTRACT.md</code></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Reproducibility {#reproducibility}

<p class="entry-definition">Reproducibility is the ability to repeat a stated check using identified inputs and a sufficiently specified procedure, then compare the resulting evidence.</p>
<p class="entry-scope">PhysProof’s checkout procedure identifies the exact commit, dependencies, tools, commands and generated changes. Cache reuse, a clean public bootstrap, independent kernel replay and public-byte verification remain separate claims. A local success does not certify a remote run or scientific replication.</p>
<!--P:reproducibility--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="18" width="22" height="44" rx="3"/><path d="M16 28H26M16 36H26M16 44H26M34 40H48M42 34L48 40L42 46"/><circle cx="60" cy="40" r="11"/></svg></div><p class="plain-text">A recipe with weighed ingredients and recorded oven settings helps another cook repeat a preparation. Matching those instructions and outputs does not independently establish the recipe’s nutritional claims.</p></div></details><!--/P-->
<p>Source: <code>docs/REPRODUCIBILITY.md</code> · <code>docs/DOCUMENTATION-CONTRACT.md</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and project workflow scope compared directly with the cited current manuals. No new build, replay or publication claimed.

## Entanglement area law {#entanglement-area-law}

<p class="entry-definition">An entanglement area law bounds the reduced-state entropy of a region by a constant times the size of its boundary, with a constant uniform over the regions or system sizes covered by the statement. For a pure global state this entropy quantifies entanglement across the cut.</p>
<p class="entry-scope">PhysProof’s bounded-use circuit theorem establishes such a bound for its circuit-prepared product inputs. The separate claim from a gapped local Hamiltonian alone remains open in <code>uniform_area_law_unconditional</code>. An entropy area law alone does not guarantee efficient classical representation or simulation in higher dimensions. It is distinct from an area law for Wilson-loop expectation values.</p>
<!--P:entanglement-area-law--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Count the interfaces around a region rather than every site inside it. The bound limits the entropy that can cross this boundary under specified assumptions; it does not identify a material’s ground state or supply an efficient simulation algorithm.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Targets/GridAreaLaw.lean</code>, <code>PhysProof/Targets/GridCircuitBoundary.lean</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/abs/0808.3773" target="_blank" rel="noopener">Area-law review</a> · <a href="https://arxiv.org/abs/1411.2995" target="_blank" rel="noopener">Limits of efficient area-law descriptions</a></p>


Source reviewed 2026-10-10 at revision b549aedc1b7b · Definition, assumptions and project scope compared directly with the cited local definitions and theorem statements, which match revision b549aedc1b7b. Source inspection only; no fresh kernel replay or independent experimental validation is claimed.

## Circuit boundary entropy budget {#circuit-boundary-budget}

<p class="entry-definition">A circuit boundary entropy budget limits the entanglement generated across a chosen cut by a specified sequence of local unitary gates. In PhysProof’s square-grid model, a pure computational-basis product input and local dimension $q$ give $S(A) \le 2N_{\mathrm{cross}}\ln q$, where $N_{\mathrm{cross}}$ counts uses of nearest-neighbor gates crossing the cut.</p>
<p class="entry-scope">If each edge is used at most $D$ times, the theorem gives $S(A) \le 2D\ln(q)|\partial A|$. Here $D$ is a per-edge use bound, not an assumed parallel circuit depth. The entropy uses natural logarithms; division by $\ln 2$ converts nats to bits. This is an upper bound on the actual prepared state, not an expected entropy, a saturation claim, or a derivation of preparation from a spectral gap.</p>
<!--P:circuit-boundary-budget--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A gate acting only inside one side of a cut cannot create entanglement between the two sides. Count the gates that join the sides and add their proved allowances. A one-bit Bell pair shows nonzero entanglement without attaining the two-bit allowance per crossing qubit gate.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Targets/GridCircuitBoundary.lean</code>, <code>PhysProof/Physics/Quantum/GridEdgeCircuit.lean</code>, <code>PhysProof/Physics/Quantum/GridBellGate.lean</code>.</p>


Source reviewed 2026-10-10 at revision b549aedc1b7b · Definition, assumptions and project scope compared directly with the cited local definitions and theorem statements, which match revision b549aedc1b7b. Source inspection only; no fresh kernel replay or independent experimental validation is claimed.

## Quantum product state {#quantum-product-state}

<p class="entry-definition">A quantum product state has the form $\rho_A \otimes \rho_B$ across a specified split. A pure product vector factors as $|\psi_A\rangle \otimes |\psi_B\rangle$ and has zero entanglement entropy across that split. PhysProof’s circuit theorem starts with a computational-basis product vector, with one basis label chosen at each grid site.</p>
<p class="entry-scope">A general separable mixed state can be a mixture of product states without itself being a single product. The zero reduced-entropy statement requires a pure product input: mixed product states may have nonzero local entropy. Establishing the preparation premise for a laboratory device is separate from proving the circuit bound.</p>
<!--P:quantum-product-state--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Initially, each site is specified separately and there is no cross-cut entanglement to count. The circuit then supplies the interactions that can create it. This does not claim that every unentangled or noisy input is covered by the same initial-state theorem.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Physics/Quantum/GridProductGround.lean</code>, <code>PhysProof/Physics/Quantum/GridEdgeCircuit.lean</code>.</p>


Source reviewed 2026-10-10 at revision b549aedc1b7b · Definition, assumptions and project scope compared directly with the cited local definitions and theorem statements, which match revision b549aedc1b7b. Source inspection only; no fresh kernel replay or independent experimental validation is claimed.

## Dirichlet modes and ideal confinement {#dirichlet-mode}

<p class="entry-definition">A Dirichlet boundary condition prescribes a field’s value at a boundary; homogeneous Dirichlet conditions set it to zero. In the one-dimensional Helmholtz problem $f\prime\prime=-k^2f$ with $L>0$, a nonzero twice continuously differentiable profile vanishing at both endpoints has $kL=n\pi$ for a nonzero integer $n$, hence $|k|\ge\pi/L$.</p>
<p class="entry-scope">The current Lean theorem states the differential equation for a function on all real numbers and imposes the two walls at $0$ and $L$. Its bound is on wavenumber, not directly on energy or frequency. Those predictions need a dispersion relation and physical parameters. Finite barriers, losses, disorder and different boundary conditions require a changed model.</p>
<!--P:dirichlet-mode--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two fixed ends allow standing profiles that fit an integer number of half-waves between them. This constrains the spatial wave pattern. A frequency or energy scale follows only after specifying how that pattern evolves in the physical system.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Physics/Quantum/DirichletBox.lean</code>.</p>


Source reviewed 2026-10-10 at revision b549aedc1b7b · Definition, assumptions and project scope compared directly with the cited local definitions and theorem statements, which match revision b549aedc1b7b. Source inspection only; no fresh kernel replay or independent experimental validation is claimed.

## Uncertainty multiplier and interval certificate {#uncertainty-multiplier}

<p class="entry-definition">An uncertainty multiplier $k\ge0$ rescales an encoded uncertainty $u$ around a recorded value $v$, producing the interval $[v-ku,v+ku]$. A common multiplier applies the same dimensionless scale to every record while preserving each record’s own value and uncertainty.</p>
<p class="entry-scope">For the ten-record CHSH corpus at the reviewed revision, all scaled intervals lie in $(2,2\sqrt2]$ exactly when $0\le k<35/18$; Hensen 2016 reaches the lower boundary at equality. This threshold depends on those records and endpoint conventions. It is deterministic interval arithmetic, not a p-value, a confidence level, independence of experiments, or a guarantee that a true value lies inside an interval.</p>
<!--P:uncertainty-multiplier--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Expand all error bars together until the first one touches the prohibited edge. That first contact gives this collection’s sharp scaling threshold. It does not reproduce the experiments’ statistical analyses, and changing the records requires recomputing the threshold.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Validation/QuantumInfo/CHSHPrediction.lean</code>.</p>


Source reviewed 2026-10-10 at revision b549aedc1b7b · Definition, assumptions and project scope compared directly with the cited local definitions and theorem statements, which match revision b549aedc1b7b. Source inspection only; no fresh kernel replay or independent experimental validation is claimed.

## Quantum survival probability {#survival-probability}

<p class="entry-definition">For a normalized pure initial state $|\psi\rangle$ evolving unitarily as $U(t)|\psi\rangle$, the survival probability is $P(t)=|\langle\psi|U(t)|\psi\rangle|^2$: the probability that a test of the initial-state projector succeeds at time $t$. Orthogonalization occurs when this overlap vanishes.</p>
<p class="entry-scope">For its bounded, self-adjoint, time-independent Hamiltonian model, PhysProof proves $P(t)\ge\cos^2(\Delta E\,t)$ when $t\ge0$ and $\Delta E\,t\le\pi/2$, using $\hbar=1$. With physical units the angle is $\Delta E\,t/\hbar$. This unitary survival bound is not a decoherence time, a device lifetime, or a noise threshold; open or driven systems need additional assumptions and a suitable theorem.</p>
<!--P:survival-probability--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The initial state supplies a reference direction. Survival probability measures the squared overlap with that reference after evolution; it need not decrease monotonically. A speed limit restricts how quickly the state can first become orthogonal to the reference.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code>.</p>


Source reviewed 2026-10-10 at revision b549aedc1b7b · Definition, assumptions and project scope compared directly with the cited local definitions and theorem statements, which match revision b549aedc1b7b. Source inspection only; no fresh kernel replay or independent experimental validation is claimed.

## Reduced mass {#reduced-mass}

<p class="entry-definition">The reduced mass of two bodies is $\mu=m_1m_2/(m_1+m_2)$. It appears when separating their nonrelativistic kinetic energy into center-of-mass and relative motion. For hydrogen, with $\rho=m_p/m_e$, the reduced mass in electron-mass units is $\mu/m_e=\rho/(1+\rho)$.</p>
<p class="entry-scope">The reviewed hydrogen model uses this dimensionless ratio as <code>reducedMass</code>. A common reduced-mass energy scale cancels from a ratio of two transitions; state-dependent finite-mass corrections need not cancel. Replacing the electron mass by its reduced mass does not supply all relativistic recoil, radiative or nuclear-size effects.</p>
<!--P:reduced-mass--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Both particles can move, so relative motion has a different effective inertia from an electron moving around a perfectly fixed nucleus. This is a two-body kinematic reduction; it does not make all corrections equivalent to one adjustable scale.</p></div></details><!--/P-->
<p>Reviewed implementation at revision <code>cf254fef2d22</code>: <code>CoulombFiniteMass.reducedMass</code>, <code>CoulombFiniteMass.quadraticEnergy_eq_binding</code>. Source inspection and file hashes are recorded in <code>META/s936-glossary-audit/hydrogen-source-review.json</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1" target="_blank" rel="noopener">CODATA mass terms and separate recoil contributions</a></p>


Source reviewed 2026-10-10 at revision cf254fef2d22 · Fresh comparison of the definition and project scope with the exact local declarations recorded in the source-review evidence, plus CODATA mass-term conventions. This is source inspection; neither new kernel replay nor experimental or publication verification is claimed.

## Finite-mass correction in hydrogen {#finite-mass-correction}

<p class="entry-definition">A finite-mass correction changes the infinite-nuclear-mass approximation to account for a nucleus with finite inertia. The reviewed hydrogen implementation retains the displayed mass terms of CODATA Eq. 30: a common reduced-mass contribution, a quadratic energy term and an angular term.</p>
<p class="entry-scope">The supplied finite-mass law is an additional physical model, not a derivation of the full two-body spectrum from the one-body radial equations. Its algebraic connection to the derived one-body energy is proved in the reviewed source. The displayed truncation and later recoil, radiative and nuclear-size contributions are distinct; the arithmetic enclosure does not bound all omitted physics. Its sign theorem applies to the stated model and coupling assumptions.</p>
<!--P:finite-mass-correction--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Changing the nuclear mass can shift different levels by different amounts. A common rescaling can be calibrated away, while a level-dependent correction can still change a transition ratio. Proving that change for retained terms does not make the truncated formula complete.</p></div></details><!--/P-->
<p>Reviewed implementation at revision <code>cf254fef2d22</code>: <code>CoulombFiniteMass.quadraticEnergy</code>, <code>CoulombFiniteMass.angularShift</code>, <code>CoulombFiniteMass.transitionRatio_lt_dirac</code>. Source inspection and file hashes are recorded in <code>META/s936-glossary-audit/hydrogen-source-review.json</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1" target="_blank" rel="noopener">CODATA mass terms and separate recoil contributions</a></p>


Source reviewed 2026-10-10 at revision cf254fef2d22 · Fresh comparison of the definition and project scope with the exact local declarations recorded in the source-review evidence, plus CODATA mass-term conventions. This is source inspection; neither new kernel replay nor experimental or publication verification is claimed.

## Fine-structure centroid {#fine-structure-centroid}

<p class="entry-definition">A fine-structure centroid is a specified weighted average of the energies or transition frequencies of resolved fine-structure components. For the reviewed hydrogen 6P comparison, the convention is $(E_{6P_{1/2}}+2E_{6P_{3/2}})/3$. The weights and any prior hyperfine corrections are part of the observable’s definition.</p>
<p class="entry-scope">For this 1:2 average, the displayed angular mass term cancels because its angular factors are $1$ and $-1/2$. This exact cancellation does not eliminate every recoil, radiative, spin-dependent or hyperfine contribution. Apply nonlinear corrections to each level before averaging: the average of squared bindings need not equal the square of their average.</p>
<!--P:fine-structure-centroid--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The centroid combines specified spectral components with specified weights. One contribution may balance to zero under those weights while another survives. It is not interchangeable with an arbitrary spectral line or an unweighted average.</p></div></details><!--/P-->
<p>Reviewed implementation at revision <code>cf254fef2d22</code>: <code>CoulombFiniteMass.angular_centroid_cancels</code>, <code>CoulombFiniteMass.transition26</code>. Source inspection and file hashes are recorded in <code>META/s936-glossary-audit/hydrogen-source-review.json</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1" target="_blank" rel="noopener">CODATA mass terms and separate recoil contributions</a></p>


Source reviewed 2026-10-10 at revision cf254fef2d22 · Fresh comparison of the definition and project scope with the exact local declarations recorded in the source-review evidence, plus CODATA mass-term conventions. This is source inspection; neither new kernel replay nor experimental or publication verification is claimed.

## Omitted correction budget {#omitted-correction-budget}

<p class="entry-definition">An omitted correction budget is a necessary constraint on contributions left out of a model, inferred by comparing the model with stated observations. If two transitions have a common scale and omitted corrections $\delta_{12}$ and $\delta_{26}$, eliminating that scale leaves the combination $\delta_{26}-R\delta_{12}$, where $R$ is the retained model’s transition ratio.</p>
<p class="entry-scope">For the reviewed hydrogen model and explicit input intervals, <code>hydrogen_omitted_terms_must_meet_budget</code> requires that combination to lie in [1.067167, 1.067171] GHz. This does not separately predict either correction, identify an isolated Lamb shift, or prove a physical bound on the full truncation remainder. The width encloses input and numerical variation, not a statistical confidence level. The comparison reuses existing records and retains a positive first-transition fit.</p>
<!--P:omitted-correction-budget--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two observations leave a discrepancy after their shared scale has been eliminated. Any successful completion of the model must account for that discrepancy in the specified combination. The requirement tells a future derivation what it must achieve; it does not supply the missing derivation.</p></div></details><!--/P-->
<p>Reviewed implementation at revision <code>cf254fef2d22</code>: <code>hydrogen_finite_mass_remainder_required</code>, <code>hydrogen_omitted_terms_must_meet_budget</code>, <code>hydrogen_finite_mass_first_line_fittable</code>. Source inspection and file hashes are recorded in <code>META/s936-glossary-audit/hydrogen-source-review.json</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1" target="_blank" rel="noopener">CODATA mass terms and separate recoil contributions</a></p>


Source reviewed 2026-10-10 at revision cf254fef2d22 · Fresh comparison of the definition and project scope with the exact local declarations recorded in the source-review evidence, plus CODATA mass-term conventions. This is source inspection; neither new kernel replay nor experimental or publication verification is claimed.

## Wilson plaquette and plaquette action {#wilson-plaquette}

<p class="entry-definition">A plaquette is an elementary closed loop around one lattice square. Its holonomy $U_p$ is the ordered product of link variables, using inverses for reversed links. For $SU(N)$ with $N\geq1$, the normalized Wilson plaquette action is $s_p(U)=1-\operatorname{Re}\operatorname{tr}(U_p)/N$. The Wilson action sums these contributions over the chosen plaquettes; unitarity gives $0\leq s_p\leq2$.</p>
<p class="entry-scope">The reviewed source proves the trace bounds and factorization of the finite Gibbs weight. Plaquettes sharing links are generally dependent: factorizing the weight does not factorize the probability measure. A general oriented edge four-tuple need not be a closed lattice loop; <code>WilsonPlaquetteGraph</code> supplies genuine torus plaquettes and proves the closed-loop correspondence. The formal zero-matrix-size case uses totalized division and is not a physical $SU(0)$ gauge model. These results do not supply an infinite-volume limit, correlation decay or a mass gap.</p>
<!--P:wilson-plaquette--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Multiply the link transformations around a square and compare the result with doing nothing. The trace yields a local action contribution. Neighboring squares reuse links, so local contributions cannot automatically be treated as independent random variables.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteBounds.lean</code>; <code>PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean</code>; <code>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteGraph.lean</code>. Declarations: <code>plaqHolonomy</code>, <code>plaqAction_eq_trace</code>, <code>plaqAction_nonneg</code>, <code>plaqAction_le_two</code>, <code>plaqAction_N_zero</code>, <code>exp_neg_wilsonGibbsAction_eq_prod</code>, <code>plaqTuple_isClosed</code>.</p>


Source reviewed 2026-10-11 at revision 87d6d9e4a339 · Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, or independent confirmation of every imported dependency.

## Gibbs measure and Gibbs weight {#gibbs-measure}

<p class="entry-definition">A finite-volume Gibbs measure weights configurations $U$ by $e^{-\beta S(U)}$ relative to a base measure $\mu$, then normalizes: $d\nu=Z^{-1}e^{-\beta S}d\mu$, where the <a href="#partition-function">partition function</a> is $Z=\int e^{-\beta S}\,d\mu$ and must satisfy $0&lt;Z&lt;\infty$. In the Wilson construction, the base is product Haar probability on finitely many $SU(N)$ links and $S$ is the Wilson action.</p>
<p class="entry-scope">The reviewed construction proves integrability, positivity of $Z$ and total mass one using a continuous action on a compact configuration space with a probability base measure. It permits any real $\beta$ mathematically; the separate activation estimates assume $\beta\geq0$. Here $\beta$ is the parameter multiplying the normalized lattice action; its physical interpretation depends on conventions. Finite-volume normalization establishes neither a thermodynamic or continuum limit nor uniqueness, clustering or a mass gap in such a limit.</p>
<!--P:gibbs-measure--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Start with a reference distribution over configurations, change their weights using the action, and divide by the total weight. This creates a probability distribution once that total is finite and nonzero; it does not show how correlations behave as the lattice grows.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean</code>; <code>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteBounds.lean</code>. Declarations: <code>partitionZ</code>, <code>gibbsDensity_integrable</code>, <code>partitionZ_pos</code>, <code>gibbsMeasure</code>, <code>gibbsMeasure_isProbability</code>, <code>wilsonGibbs_isProbability</code>, <code>activationProbability_plaqAction_le_uniform</code>.</p>


Source reviewed 2026-10-11 at revision 87d6d9e4a339 · Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, or independent confirmation of every imported dependency.

## Plaquette adjacency graph on a periodic lattice {#plaquette-adjacency-graph}

<p class="entry-definition">On the periodic $d$-dimensional lattice of side $L\geq1$, sites have coordinates in $(\mathbb Z/L\mathbb Z)^d$. A plaquette is a site together with a coordinate plane $\mu&lt;\nu$. The plaquette adjacency graph joins distinct plaquettes when they share a link. The reviewed construction counts $L^d\binom d2$ plaquettes and bounds the number through any link by $2(d-1)$. For $d\geq2$, each plaquette has at most $4[2(d-1)-1]$ neighbors, uniformly in $L$.</p>
<p class="entry-scope">The degree bound is 20 in four dimensions and is attained on the reviewed side-three example. Small periodic lattices can identify candidate links or plaquettes, so the statements are upper bounds rather than a universal exact degree formula. The graph records shared-link dependence, not probabilistic independence. Combining its degree with a scalar activation bound is only a smallness estimate; it does not construct a joint activation measure, prove domination or establish correlation decay or a mass gap.</p>
<!--P:plaquette-adjacency-graph--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Make each square a graph vertex and connect two vertices when the squares use a common link. Counting how many squares can touch a link limits the graph’s degree even as the periodic lattice becomes larger. Further probabilistic arguments are needed to turn this count into a decay theorem.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteGraph.lean</code>. Declarations: <code>TorusPlaq</code>, <code>plaqGraph</code>, <code>card_torusPlaquettes_eq</code>, <code>card_plaqsThrough_le</code>, <code>degree_le</code>, <code>degree_four_three</code>, <code>degree_weight_lt_one_of_lt</code>.</p>


Source reviewed 2026-10-11 at revision 87d6d9e4a339 · Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, or independent confirmation of every imported dependency.

## Edge isoperimetric inequality on the open grid {#edge-isoperimetric-inequality}

<p class="entry-definition">An edge isoperimetric inequality relates a region’s size to the number of graph edges crossing from it to its complement. For a region $A$ in the open $L\times L$ square grid, PhysProof proves $2\min(|A|,|A^c|)\leq b(A)^2$, where $b(A)$ counts nearest-neighbor crossing edges once. Combining this with finite-dimensional entropy bounds gives $S(A)\leq(\log q/2)b(A)^2$ for every normalized pure grid state with local dimension $q$.</p>
<p class="entry-scope">The constant is uniform in lattice size, but the entropy bound is quadratic in the boundary. It uses no Hamiltonian, ground-state or gap assumption and does not prove the open linear <a href="#entanglement-area-law">entanglement area-law</a> target. The region’s complement is taken within the finite open grid; edges to a hypothetical exterior are not counted. The nontrivial quantum interpretation has $q\geq2$; $q=1$ has zero entropy, and a normalized state is an explicit hypothesis.</p>
<!--P:edge-isoperimetric-inequality--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">If both a region and its complement contain many sites, enough crossing edges are needed to separate them. This geometric estimate limits the entropy by the square of the boundary. A linear entropy bound for a restricted class of states requires additional mathematics.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Targets/GridIsoperimetry.lean</code>; <code>PhysProof/Targets/GridCircuitBoundary.lean</code>; <code>PhysProof/Physics/Quantum/GridEntropy.lean</code>. Declarations: <code>two_mul_min_card_le_crossing_sq</code>, <code>two_mul_min_card_le_boundary_sq</code>, <code>vonNeumannEntropy_le_half_log_boundary_sq</code>, <code>isoperimetry_equality_two_by_two</code>.</p>


Source reviewed 2026-10-11 at revision 87d6d9e4a339 · Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, or independent confirmation of every imported dependency.

## Living network of mathematical results {#living-network}

<p class="entry-definition">A living network of mathematical results records which results are present and which premises each one requires. In PhysProof’s model, a result is supported when it is present and all its premises are supported, using the least inductively generated support predicate. Adding results preserves existing support. Removing a result withdraws support from exactly the previously supported results whose dependency chains reach it, including the removed result itself.</p>
<p class="entry-scope">These properties depend on one fixed premise set per result, with no alternative derivations, conflicts or negative information. A dependency cycle supplies no support in this model, even if other premises are grounded. A real result with an independent proof can survive removal of a premise used by another proof. Support here means derivability under the recorded dependency rule; it does not validate a statement’s meaning or truth, or replace an audit of actual Lean dependencies.</p>
<!--P:living-network--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Think of a sheet of formulas, each with one fixed list of inputs. Removing an input breaks exactly its dependent formulas. The model does not give a cell a second formula that could rescue it, and it does not check whether the formulas describe the intended mathematics.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Foundations/ProofEconomy/LivingNetwork.lean</code>. Declarations: <code>Supported</code>, <code>Supported.mono</code>, <code>supported_diff_iff</code>, <code>retraction_iff</code>, <code>no_circular_support</code>.</p>


Source reviewed 2026-10-11 at revision 87d6d9e4a339 · Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, or independent confirmation of every imported dependency.

## Proof-length frontier and proof budget {#proof-length-frontier}

<p class="entry-definition">A proof-length budget $k$ allows proof strings with at most $k$ symbols in a fixed proof system. Its reach is the statements with such a proof; its proof-length frontier consists of provable statements beyond that budget. Over a finite alphabet, only finitely many strings fit any fixed budget. Thus, if infinitely many distinct statements are provable, infinitely many remain beyond every finite budget, and some larger budget always reaches a new statement.</p>
<p class="entry-scope">This is a counting theorem about the chosen encoding, not a measurement of research difficulty, value or AI capability. Longer shortest proofs may merely accompany longer statements. Increasing the budget enlarges the reach and shrinks the frontier; the reach need not grow at every step. An unbounded budget schedule reaches each provable statement at some time in this abstract model, but unbounded future budgets are a hypothesis, and no effective proof-search procedure or time bound is supplied. The finite-alphabet assumption is essential to the counting direction.</p>
<!--P:proof-length-frontier--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">There are only finitely many messages of bounded length over a finite alphabet. If the system has infinitely many distinct outputs, some require longer messages. This observation does not say whether those outputs are interesting or difficult relative to their own size.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Foundations/ProofEconomy/Frontier.lean</code>. Declarations: <code>Provable</code>, <code>ProvableWithin</code>, <code>reach_mono</code>, <code>frontier_antitone</code>, <code>provableWithin_finite</code>, <code>frontier_infinite</code>, <code>difficulty_unbounded_iff_infinite</code>, <code>schedule_eventually_reaches</code>, <code>natConcl_infinite_not_unbounded</code>, <code>echo_provableWithin_iff</code>.</p>


Source reviewed 2026-10-11 at revision 87d6d9e4a339 · Direct inspection of the cited local definitions, theorem statements and relevant proof bodies at the recorded revision. The review checks the glossary wording against that source; it is not a new kernel replay, an experimental validation, or independent confirmation of every imported dependency.

## Project integrator {#coordination-integrator}

<p class="entry-definition">The project integrator is the explicitly assigned seat responsible for combining reviewed worker submissions, maintaining the canonical checkout and shared records, and publishing the verified main branch.</p>
<p class="entry-scope">A worker’s task authorization does not by itself transfer this role. A running process or a role environment variable is not proof of assignment. Integration, successful checks, branch publication and public readback are distinct outcomes.</p>
<!--P:coordination-integrator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">An editor can assemble independently reviewed chapters into one edition. Accepting a chapter does not certify that the printed edition is correct; assembly and final verification still matter.</p></div></details><!--/P-->
<p>Sources: <code>docs/COORDINATION.md</code> and <code>scripts/coordination.py</code>.</p>

Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct manual and implementation comparison; this does not certify every running harness or remote host.

## Path claim {#path-claim}

<p class="entry-definition">A path claim reserves specified repository files or directories for one task owner and worktree in the shared coordination registry. Overlapping scopes are rejected, including reservations whose heartbeat has expired.</p>
<p class="entry-scope">This is cooperative coordination among worktrees sharing one Git common directory. Its token fences registry updates, not arbitrary file writes. It is not a lock across separate clones or machines, and expiration grants no takeover or deletion permission.</p>
<!--P:path-claim--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A sign-out ledger identifies who is working on a shared drawing. An overdue entry prompts contact with the owner; it does not mean the drawing may be discarded.</p></div></details><!--/P-->
<p>Sources: <code>docs/COORDINATION.md</code> and <code>scripts/coordination.py</code>.</p>

Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct manual and implementation comparison; this does not certify every running harness or remote host.

## Verified worktree handoff {#verified-handoff}

<p class="entry-definition">A verified worktree handoff transfers an owned task to another prepared worktree at the exact committed source tip, with the remaining work and evidence recorded. The project requires that source tip to be reachable on the origin remote before transfer.</p>
<p class="entry-scope">The registry checks local remote-tracking references, clean owned scopes and matching source/destination commits, then rotates the owner token. A fresh remote check is separate. This transfers ownership; it does not establish recipient acknowledgement, mathematical correctness, a main-branch merge or deployment.</p>
<!--P:verified-handoff--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Passing a labeled laboratory notebook preserves which experiment and unfinished step the next researcher receives. The transfer itself neither repeats the experiment nor confirms the result.</p></div></details><!--/P-->
<p>Sources: <code>docs/COORDINATION.md</code> and <code>scripts/coordination.py</code>.</p>

Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct manual and implementation comparison; this does not certify every running harness or remote host.
