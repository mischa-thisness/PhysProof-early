# Dashboard glossary

Generated from `dashboard/src/data/glossary-entries.json`. Source reviews and broader editorial inspection have separate scopes; review notes identify the evidence available for each entry.

## sorry-db {#sorry-db}

<p class="entry-definition">The sorry database is a ledger of tracked proof obligations and their history. A closed record stays in the ledger with its classification and evidence. Its closure total does not count every theorem in the library.</p>
<!--P:sorry-db--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="14" y="10" width="52" height="60" rx="3" stroke="var(--fg-dim)"/><circle cx="24" cy="22" r="2.4" fill="var(--ok)" stroke="none"/><line x1="32" y1="22" x2="56" y2="22"/><circle cx="24" cy="34" r="2.4" fill="var(--warn)" stroke="none"/><line x1="32" y1="34" x2="56" y2="34"/><circle cx="24" cy="46" r="2.4" fill="var(--bad)" stroke="none"/><line x1="32" y1="46" x2="50" y2="46"/><circle cx="24" cy="58" r="2.4" fill="currentColor" stroke="none"/><line x1="32" y1="58" x2="56" y2="58"/></svg></div><p class="plain-text">Think of a repair ledger: completed jobs keep their receipts beside the original request. The analogy does not certify the specification or capture every theorem. Fidelity: 97/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> For example, closing one tracked obligation updates its record; adding an untracked helper theorem does not add a closure.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/23f55276473459cb8f6e254bb9e7b3355ff48bdf/item/scripts/classify-proof-kind.py" rel="noopener" target="_blank">Authoritative source: scripts/classify-proof-kind.py</a></p><p>Related: <a href="#sorry-db">obligation ledger</a> · <a href="#honest-count">honest count</a> · <a href="#proof-kind">proof kinds</a> · <a href="#effort-protocol">effort protocol</a>.</p>

Source review needs renewal · source changed: scripts/classify-proof-kind.py

## honest-count framework {#honest-count}

<p class="entry-definition">The honest-count framework checks what a recorded closure establishes. It distinguishes genuine, specified, axiom-discharged, vacuous, warrant-empty, inhabitation-only and sorry-transitive. The headline includes genuine, specified and axiom-discharged entries; excluded categories remain visible.</p>
<!--P:honest-count--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="12" y="30" width="30" height="26" rx="2" stroke="var(--fg-dim)"/><path d="M12 30 L27 20 L42 30" stroke="var(--fg-dim)"/><line x1="27" y1="20" x2="27" y2="56" stroke="var(--rule)"/><circle cx="52" cy="34" r="11" stroke="var(--heading)"/><line x1="60" y1="42" x2="70" y2="52" stroke="var(--heading)"/><path d="M48 34 L51 37 L57 30" stroke="var(--ok)"/></svg></div><p class="plain-text">An auditor opens the boxes before counting a shipment. The checks classify recorded proof forms; they cannot guarantee every mathematical specification is correct. Fidelity: 94/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> A theorem that assumes its own conclusion is classified as specified, even when Lean accepts its proof term.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/23f55276473459cb8f6e254bb9e7b3355ff48bdf/item/scripts/classify-proof-kind.py" rel="noopener" target="_blank">Authoritative source: scripts/classify-proof-kind.py</a></p><p>Related: <a href="#sorry-db">obligation ledger</a> · <a href="#honest-count">honest count</a> · <a href="#proof-kind">proof kinds</a> · <a href="#effort-protocol">effort protocol</a>.</p>

Source review needs renewal · source changed: scripts/classify-proof-kind.py

## proof indigestion {#proof-indigestion}

<p class="entry-definition">Proof indigestion is the project’s name for a verification queue growing faster than available checking capacity. In a queue model, excess arrival rate can make the outstanding workload increase.</p>
<p class="entry-scope">The mathematical result is conditional on the model and rates. It is not a measurement or forecast of real proof-production throughput.</p>

<p>Source: <code>PhysProof/Validation/ProofEconomyTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/ProofEconomyTest.lean

## renewable cycle (open problems) {#renewable-cycle}

<p class="entry-definition">A renewable cycle of mathematical problems replenishes a pool of open problems as work produces further questions. PhysProof models this by solving a fraction $s$ of a pool $P_t$ each step and adding $r$ follow-ups per problem solved: $P_{t+1}=[1-s(1-r)]P_t$. For fixed $r$, an undiscounted infinite-horizon harvest sums to $P_0/(1-r)$ when $0&lt;s(1-r)&lt;2$, independently of the admissible speed $s$.</p>
<p class="entry-scope">This is a model developed for <a href="/math-2-0">Math 2.0, Compiled</a>, not a measured law of research. For $P_0&gt;0$, nonnegative harvests no larger than the pool, and a nonnegative pool at every step, require $0\leq s\leq1$ and $s(1-r)\leq1$; convergence alone permits alternating negative pools. A negative $r$ represents net loss of further problems, not a literal negative count of new questions. The speed cancellation assumes fixed renewal per solution and no other inflow. Discounting future harvests or adding renewal from attempts changes the comparison. The model does not measure whether AI changes speed, renewal, the initial stock or the value of the problems.</p>
<!--P:renewable-cycle--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Solving a problem can suggest more questions, so the supply need not behave like a fixed checklist. The formula tracks one stipulated replenishment rule. It does not establish how real mathematical ideas are generated or valued.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Foundations/ProofEconomy/Renewal.lean</code>; <code>PhysProof/Foundations/Metatheory/TaoMath2.lean</code>. Declarations: <code>renewalRatio</code>, <code>pool_succ</code>, <code>harvest_hasSum</code>, <code>lifetime_yield_independent_of_speed</code>, <code>physical_iff</code>, <code>capability_drops_out</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/ProofEconomy/Renewal.lean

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


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Confirmed the research-proposal definition against the original authors and the finite architecture encoding; hub proofs are not empirical brain validation.

## fan effect {#fan-effect}

<p class="entry-definition">The fan effect is an experimentally studied increase in retrieval time as more learned facts share a retrieval cue. Models explain it using assumptions about activation and retrieval.</p>
<p class="entry-scope">PhysProof’s geometric or finite model concerns its stated variables. It does not derive laboratory reaction times merely from graph shape, and no universal claim that alternative predictions have never been tested is made.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Confirmed behavioral meaning and separated the orthogonality-based model from observed reaction times.

## extractable fraction {#extractable-fraction}

<p class="entry-definition">The extractable fraction is a corpus-specific ratio of closures classified as substantively adequate to a stated denominator of checked or claimed results. Its value depends on the review rules, corpus revision and denominator.</p>
<p class="entry-scope">The pinned PhysProof audit and external vericoding audit use different categories and denominators. Their reported defect rates are descriptive comparisons, not independent confirmation of one numerical law.</p>

<p>Source: <code>PhysProof/Validation/VericodingTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/VericodingTest.lean

## vericoding {#vericoding}

<p class="entry-definition">Vericoding combines machine-generated programs or proofs with formal checking against a specification. A checker establishes the encoded specification, while human and empirical review must still assess whether that specification expresses the intended task.</p>
<p class="entry-scope">The companion paper compares pinned benchmark reports and PhysProof’s historical audit. Weak specifications, poor translations and PhysProof proof-kind findings must not be treated as identical categories.</p>

<p>Source: <code>PhysProof/Validation/VericodingTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/VericodingTest.lean

## proof kind {#proof-kind}

<p class="entry-definition">A proof kind is an audit classification of a tracked completed entry: genuine, specified, axiom-discharged, vacuous, warrant-empty, inhabitation-only and sorry-transitive.</p>
<!--P:proof-kind--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="40" cy="14" r="5" stroke="var(--fg-dim)"/><path d="M40 19 L40 30 M40 30 L20 44 M40 30 L33 44 M40 30 L47 44 M40 30 L60 44" stroke="var(--rule)"/><rect x="13" y="46" width="14" height="22" rx="2" stroke="var(--ok)"/><rect x="30" y="46" width="14" height="22" rx="2" stroke="var(--fg-dim)"/><rect x="47" y="46" width="14" height="22" rx="2" stroke="var(--fg-dim)"/><circle cx="20" cy="57" r="3" fill="var(--ok)" stroke="none"/></svg></div><p class="plain-text">A sorter labels receipts by what they establish. Unlike a coin sorter, this audit uses several checks and cannot settle every semantic issue. Fidelity: 93/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> A valid reduction that takes the desired conclusion as a premise is specified; a substantive proof can be genuine. Warrant-empty, inhabitation-only and sorry-transitive records are excluded from the headline.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/23f55276473459cb8f6e254bb9e7b3355ff48bdf/item/scripts/classify-proof-kind.py" rel="noopener" target="_blank">Authoritative source: scripts/classify-proof-kind.py</a></p><p>Related: <a href="#sorry-db">obligation ledger</a> · <a href="#honest-count">honest count</a> · <a href="#proof-kind">proof kinds</a> · <a href="#effort-protocol">effort protocol</a>.</p>

Source review needs renewal · source changed: scripts/classify-proof-kind.py

## sorry-transitive {#sorry-transitive}

<p class="entry-definition">A declaration is sorry-transitive when its proof dependencies reach Lean’s admitted <code>sorryAx</code>, even if its own source contains no <code>sorry</code> token.</p>
<p class="entry-scope">A <code>collectAxioms</code> result describes a particular loaded environment and build. Source grep, a dashboard label and independent kernel replay are distinct kinds of evidence.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source review needs renewal · source changed: scripts/classify-proof-kind.py

## conditional form {#conditional-form}

<p class="entry-definition">A conditional-form finding flags a theorem that repackages its substantive premises as the claimed conclusion, often in an existential witness. The project detector recognizes selected source patterns, including tuples of hypothesis names and certain forwarding proofs.</p>
<p>For example, from P and an available a one can prove ∃ x, P. This does not establish P. A flagged conditional lemma can be useful when its role is disclosed; the detector is a review aid rather than a complete semantic test.</p>
<p>An inventory of supplied ingredients is useful, but it does not produce those ingredients. This analogy concerns the claim being made, not the validity of conditional reasoning.</p>

Source review needs renewal · source changed: scripts/detect-conditional-form.py

## effort protocol {#effort-protocol}

<p class="entry-definition">The effort protocol requires statement checks, varied proof attempts and an evidence-backed account of what remains open. Effort expectations depend on the target’s difficulty tier.</p>
<!--P:effort-protocol--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 70 L20 12" stroke="var(--fg-dim)"/><circle cx="20" cy="60" r="3" fill="var(--ok)" stroke="none"/><circle cx="20" cy="48" r="3" fill="var(--ok)" stroke="none"/><circle cx="20" cy="36" r="3" fill="var(--ok)" stroke="none"/><circle cx="20" cy="24" r="3" fill="var(--warn)" stroke="none"/><path d="M20 36 L34 30 L34 22 L26 22" stroke="var(--rule)"/><path d="M48 24 L62 24 L62 16 M55 24 L55 32" stroke="var(--bad)"/><circle cx="55" cy="24" r="11" stroke="var(--bad)"/></svg></div><p class="plain-text">A climbing plan changes with the route: inspect the rock, try a sound approach and record where it fails. Time spent does not make a false statement true. Fidelity: 94/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> Before retrying a stubborn goal, check that its hypotheses are inhabitable and its conclusion was not assumed. Consult the current protocol for tier-specific thresholds.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/23f55276473459cb8f6e254bb9e7b3355ff48bdf/item/docs/EFFORT-PROTOCOL.md" rel="noopener" target="_blank">Authoritative source: docs/EFFORT-PROTOCOL.md</a></p><p>Related: <a href="#sorry-db">obligation ledger</a> · <a href="#honest-count">honest count</a> · <a href="#proof-kind">proof kinds</a> · <a href="#effort-protocol">effort protocol</a>.</p>

Source reviewed 2026-10-08 at revision 23f552764734

## silent findings {#silent-findings}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="34" r="20" stroke="var(--fg-dim)"></circle><circle cx="40" cy="34" fill="var(--bad)" r="6" stroke="none"></circle><path d="M40 14 L40 8" stroke="var(--rule)"></path><path d="M14 56 Q22 48 30 56 T46 56 T62 56" stroke="var(--warn)" stroke-width="1.6"></path><line stroke="var(--bad)" x1="58" x2="66" y1="16" y2="8"></line><line stroke="var(--bad)" x1="66" x2="58" y1="16" y2="8"></line></svg></div>
<p class="entry-definition">A silent finding is a result present in an honesty detector’s findings but missing from the corresponding tracked project ledger. The classifier reports untracked specified, axiom-discharged and vacuous findings separately.</p>
<p>Silent means unaccounted for in this bookkeeping, not undiscoverable or necessarily an invalid Lean theorem. Inspect the detector, source and disclosure before deciding the finding’s significance.</p>
<p>Think of a test report whose issue has not yet reached the issue tracker: the first job is to reconcile and review the record.</p>

Source review needs renewal · source changed: scripts/classify-proof-kind.py; source changed: scripts/register-axiom-discharged.py

## witness depth {#witness-depth}

<p class="entry-definition">Witness depth distinguishes the literal objects a theorem uses from the richer objects required by its scientific interpretation. A proof can be valid for a small or degenerate witness while leaving the intended physical claim open.</p>
<p class="entry-scope">Review the statement, its concrete witnesses and its premises. A companion theorem or audit label makes the gap visible but does not itself eliminate it. This semantic question is separate from the current number of proof-kind categories.</p>

<p>Source: <code>docs/WITNESS-DEPTH.md</code></p>


Source review needs renewal · source changed: docs/WITNESS-DEPTH.md

## session {#session}

<p class="entry-definition">A numbered work period with an attributed journal, session capsule, activity records and reflective heartbeat. The explicitly assigned integrator reserves its number; cooperating agents use their assigned session ID. Unassigned investigations keep their own receipts without inventing a session.</p>
<p class="entry-scope">The journal records the outcome, evidence, uncertainty and next decision. Historical records stay immutable; a later correction is an attributed followup. A missing number alone does not establish why a session is absent.</p>

<p>Source: <code>docs/SESSION-CONTINUITY.md</code></p>


Source review needs renewal · source changed: docs/SESSION-CONTINUITY.md; source changed: docs/COORDINATION.md

## session regime {#regime}

<p class="entry-definition">A session regime is the workflow’s current assessment of the available work, such as proof work, housekeeping or LAND. It informs the next action.</p>
<p class="entry-scope">Under the standing directive LAND is informational: the autonomous loop continues with charter construction work. It is not itself an instruction to stop; explicit user stop requests and actual failure gates remain separate.</p>

<p>Source: <code>DIRECTIVES.md</code></p>


Source review needs renewal · source changed: DIRECTIVES.md

## permanent admission {#permanent-admission}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="44" rx="3" stroke="var(--fg-dim)" width="48" x="16" y="18"></rect><rect height="14" stroke="var(--bad)" stroke-dasharray="3 3" width="16" x="34" y="34"></rect><line stroke="var(--rule)" x1="24" x2="40" y1="28" y2="28"></line><line stroke="var(--rule)" x1="24" x2="56" y1="56" y2="56"></line><path d="M40 10 L40 18" stroke="var(--fg-dim)"></path><circle cx="40" cy="8" fill="var(--warn)" r="3" stroke="none"></circle></svg></div>
<p class="entry-definition">A permanent admission is a project record deliberately preserving a stated gap, commonly tagged <code>permanent-by-design</code>, <code>honest-open-gap</code>, <code>paper-admission</code> or <code>in-verse-elephant-§8</code>. The sorry classifier gives these tags their own permanent category.</p>
<p>Some such declarations have cheap proofs of their literal propositions; the intended philosophical question lives in accompanying prose. A proof of that weak encoding would not answer the intended question. These markers are not evidence that the literal proposition is mathematically unprovable.</p>
<p>The collection includes the In-Verse Elephant admissions and admissions in other papers. Follow the applicable preservation policy and revise the corresponding paper before changing what an admission asserts. Intuition: an annotated missing piece records a limitation rather than disguising it as a finished result.</p>

Source review needs renewal · source changed: scripts/_sorry_classify.py; source changed: AGENTS.md

## fatigued blocker {#fatigued-blocker}

<p class="entry-definition">A historical triage label for a repeatedly attempted proof whose missing mathematical infrastructure has been identified. It is a signal to change the approach and name the required construction.</p>
<p class="entry-scope">The Yang–Mills charter commits PhysProof to building missing mathematics in-house. This label is not a reason to wait for an upstream Mathlib contribution, and it differs from a permanent paper admission.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code></p>


Source review needs renewal · source changed: docs/YANG-MILLS-CONSTRUCTION.md

## attackable sorry {#attackable-sorry}

<p class="entry-definition">An attackable sorry is the project classifier’s default work category for an open entry that is not classified as a permanent admission, orphan, fatigued blocker or supported statement finding.</p>
<p>The label schedules proof effort; it does not establish that the statement is true, easy or ready for a particular tactic. Statement verification and prerequisite discovery still come first.</p>
<p>It is a place in the work queue, not a certificate that the road is clear.</p>

Source review needs renewal · source changed: scripts/_sorry_classify.py; source changed: AGENTS.md

## RevElephant correspondence {#revelephant}

<p class="entry-definition">RevElephant is PhysProof’s formalized correspondence between selected In-Verse Elephant themes and a historical five-constructor proof-kind model. The module maps genuine, specified, axiom-discharged, vacuous and unclassified cases to five named phenomena.</p>
<p>The finite bijection follows from that authored case assignment. Its exhibit theorems check the assigned labels; the scientific or philosophical relevance of each example requires separate argument. This historical model is not automatically the current dashboard taxonomy and establishes no subjective experience.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Made explicit that the correspondence is an authored classification with a finite bijection, not an independent proof of the philosophical interpretation.

## Triangle pattern {#triangle}

<p class="entry-definition">A Triangle is a project structure grouping three related claims or models and stating their relationships. Its fields and theorems determine how much connection is actually proved.</p>
<p class="entry-scope">Landauer and Szilard compare energy with kBT ln 2, while Mandelstam–Tamm bounds time through an energy spread and ℏ. Making quantities dimensionless does not identify these laws. Likewise a holographic grouping does not give every entropy bound the same coefficient.</p>

<p>Source: <code>PhysProof/Foundations/TrianglePattern.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/TrianglePattern.lean

## AWARENESS (small caps, technical sense) {#awareness}

<p class="entry-definition">AWARENESS is the project’s four-condition structural predicate <code>IsAware</code>: A1 executable alphabetization closure; A2 positive temperature; A3 existence of at least one genuine classifier verdict; and A4 benchmark deviations within a declared tolerance.</p>
<p class="entry-scope">These are the literal Core predicates. In particular A2 does not prove the full Landauer or Bekenstein bound, and the simple capstone witnesses are not a rich empirical audit. AWARENESS entails no phenomenal property and supplies no consciousness ranking.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## it from bit {#it-from-bit}

<p class="entry-definition">Wheeler’s philosophical phrase connects physical reality with information. PhysProof’s <code>it_from_bit</code> theorem has a precise, narrower meaning: a finite natural-number spectrum satisfies its stated gap condition exactly when a Brainfuck detector returns <code>[1]</code> on its unary encoding with enough execution fuel.</p><!--P:it-from-bit--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="56" cy="40" r="15" fill="currentColor" stroke="none"/><circle cx="56" cy="40" r="15"/><path d="M16 26 h12 M16 40 h12 M16 54 h12" stroke="var(--accent2)"/><circle cx="12" cy="26" r="2.4" fill="var(--accent2)" stroke="none"/><circle cx="12" cy="40" r="2.4" fill="none" stroke="var(--accent2)"/><circle cx="12" cy="54" r="2.4" fill="var(--accent2)" stroke="none"/><path d="M30 40 h8" stroke="var(--heading)"/><path d="M35 36 l4 4 -4 4" stroke="var(--heading)"/></svg></div><p class="plain-text">A small signal lamp recognizes a particular encoded pattern. The proof checks the lamp and the encoding together; it does not turn the lamp into a model of the whole universe. Fidelity: 95/100.</p></div></details><!--/P--><p><strong>Example.</strong> <code>[0, 2]</code> has gap witness Δ = 2; <code>[0, 1]</code> fails the formal condition. The main detector needs fuel at least 25 times the encoding length plus 1200. A separate 19-instruction detector has its own theorem for valid encodings.</p><p>The scoped build on 2026-10-08 passed the pure-kernel guards. The header’s It from Bit dialog carries the matching source-hash receipt. The Yang–Mills mass gap remains open.</p><p><a href="/api/file?path=PhysProof/Foundations/ItFromBit/ItFromBit.lean" target="_blank" rel="noopener">Theorem, encoding hypotheses and guards</a> · <a href="#mass-gap">Mass gap</a> · <a href="#kernel-pure">Kernel purity</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/ItFromBit/ItFromBit.lean

## Kolmogorov complexity $K$ {#kolmogorov}

<p class="entry-definition">Kolmogorov complexity is the length of a shortest program producing an object, relative to a specified optimal universal machine and encoding. Optimal machines agree up to an additive constant; the complexity is uncomputable in general.</p>
<p class="entry-scope">PhysProof’s <code>K_hasGap_bounded</code> checks an AST-node count: 29 top-level nodes are at most 95. Nested loop bodies are not counted there. The serialized detector has 102 Brainfuck instructions; neither number is a proved bit-length bound on standard Kolmogorov complexity.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean

## universe as a computer (Wheeler / Gunkel) {#wheeler-universe}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 12 v14" stroke="var(--fg-dim)"></path><circle cx="40" cy="10" fill="currentColor" r="3" stroke="none"></circle><path d="M14 26 h52 M14 26 v6 M40 26 v6 M66 26 v6" stroke="var(--fg-dim)"></path><rect fill="var(--ok)" height="14" rx="2" stroke="none" width="14" x="8" y="34"></rect><rect height="14" rx="2" stroke="var(--ok)" width="14" x="8" y="34"></rect><rect height="14" rx="2" stroke="var(--accent2)" width="14" x="33" y="34"></rect><rect height="14" rx="2" stroke="var(--warn)" stroke-dasharray="3 3" width="14" x="58" y="34"></rect><path d="M27 60 h26" stroke="var(--rule)"></path><circle cx="15" cy="60" fill="var(--ok)" r="3" stroke="none"></circle><circle cx="40" cy="60" r="3" stroke="var(--accent2)"></circle><circle cx="65" cy="60" r="3" stroke="var(--warn)" stroke-dasharray="2 2"></circle></svg></div>
<p class="entry-definition">The project’s “Wheeler universe” collection organizes 48 readings of the idea that the universe is a computer. Its catalogue assigns each reading to a mathematical result, a reused result, structural scaffolding or philosophical interpretation.</p>
<p>At the reviewed revision, the assigned counts are 17, 9, 11 and 11. Lean proves these counts and that every category is used. These are facts about the authored catalogue, not 48 independent proofs that the universe computes, and a category label does not verify its cited physical interpretation.</p>
<p>Intuition: a librarian classifies a shelf of different claims; checking the catalogue does not turn all the books into established physics. The specific finite-spectrum detector result called “It from Bit” must be read separately.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Replaced theorem-count and physical-validation overreach with the precise curatorial classification; removed unsupported historical byline detail from this definition.

## pillar {#pillar}

<p class="entry-definition">A pillar is a strategic research objective used to organize related modules, open work and dashboard progress. The exact set of dashboard pillars is defined by its current configuration.</p>
<p class="entry-scope">A strategic grouping is not a connected-component theorem or an assurance that its target has been proved. Consult the current project context and criteria rather than a copied count of graph bands.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source review needs renewal · source changed: dashboard/src/html/client-app.js; source changed: docs/PROJECT-CONTEXT.md

## layer / track / phase (graph lenses) {#graph-lenses}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="22" r="4" stroke="var(--fg-dim)"></circle><circle cx="52" cy="18" r="4" stroke="var(--fg-dim)"></circle><circle cx="58" cy="42" r="4" stroke="var(--fg-dim)"></circle><circle cx="30" cy="48" r="4" stroke="var(--fg-dim)"></circle><path d="M27 25 l21 -5 M55 21 l2 17 M55 44 l-22 4 M28 45 l-3 -19" stroke="var(--rule)" stroke-width="1.4"></path><circle cx="30" cy="66" fill="currentColor" r="5" stroke="none"></circle><circle cx="44" cy="66" fill="var(--accent2)" r="5" stroke="none"></circle><circle cx="58" cy="66" fill="var(--ok)" r="5" stroke="none"></circle></svg></div>
<p class="entry-definition">Graph lenses organize the module graph by different metadata: layer, mathematical track, project pillar, cluster or historical phase. The frontier lens selects unfinished work and its immediate context.</p>
<p>A lens can change band placement, colors and which nodes are shown. It does not change the underlying proof dependencies. Layer and track labels are project organization choices, not mathematical proofs that the displayed graph has that structure.</p>
<p>Intuition: the same city can be grouped by district or transport network, or cropped around current roadworks. Changing the view helps inspection without changing the roads.</p>

Source review needs renewal · source changed: dashboard/src/html/client-app.js

## the Living Proof {#living-proof}

<p class="entry-definition">The Living Proof is PhysProof’s strategic framing for developing Yang–Mills, Grand Unified Proof, the computation bootstrap, Riemann and AWARENESS together.</p>
<p class="entry-scope">It names a research strategy and a practice of inspecting the project’s own evidence. It is not a theorem that physical reality is computation or that every strategic pillar is proved.</p>

<p>Source: <code>docs/LIVING-PROOF.md</code></p>


Source reviewed 2026-10-12 at revision 5aeacede90d4 · Read the stable Living Proof note against its strategy provenance. Retained the exact five-strand definition, research-practice scope and matching forms. The current review binds the entire stable note; changing it invalidates this review. Evolving strategy status is related context, not a current source dependency. No new theorem, external refresh or kernel replay is claimed.

## Constructive proof chain (10-step DAG) {#constructive-proof-chain}

<p class="entry-definition">The constructive proof chain packages the project’s intended sequence of construction steps and their recorded status into a dependency diagram.</p>
<p class="entry-scope">A reflexivity proof about authored status tags establishes that bookkeeping value. It does not independently certify each referenced proof, its axiom closure or its physical interpretation.</p>

<p>Source: <code>PhysProof/Targets/ConstructiveProofChain.lean</code></p>


Source review needs renewal · source changed: PhysProof/Targets/ConstructiveProofChain.lean

## Digital physics bootstrap {#digital-physics-bootstrap}

<p class="entry-definition">PhysProof’s digital-physics bootstrap studies links between computation and physical models. Its named capstone assumes the finite-spectrum detector equivalence, then chooses a detector, encoding and sufficient fuel for each encoded finite spectrum.</p>
<p>The theorem does not derive all physics from computation or identify a physical Lean-kernel execution with such a spectrum. In the reviewed <code>verified_digital_physics_bootstrap</code>, the typechecker-soundness premise is unused, and the BF-run existence conjunct does not require agreement with the typechecker verdict.</p>
<p>A formal program witness can establish exactly its encoded claim while leaving the intended physical or self-verification bridge open. Inspect the proposition and axiom closure, not the strength suggested by a capstone’s name.</p>

Source review needs renewal · source changed: PhysProof/Targets/DigitalPhysicsBootstrap.lean

## Stub witness vs intended witness {#stub-vs-intended-witness}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 16 V24 M30 24 H50" stroke="var(--fg-dim)"></path><circle cx="22" cy="50" r="10" stroke="var(--fg-dim)" stroke-dasharray="3 3"></circle><circle cx="22" cy="50" fill="var(--fg-dim)" r="2" stroke="none"></circle><circle cx="58" cy="50" r="10" stroke="var(--ok)"></circle><circle cx="54" cy="47" fill="var(--ok)" r="1.6" stroke="none"></circle><circle cx="61" cy="46" fill="var(--ok)" r="1.6" stroke="none"></circle><circle cx="55" cy="54" fill="var(--ok)" r="1.6" stroke="none"></circle><circle cx="62" cy="53" fill="var(--ok)" r="1.6" stroke="none"></circle><circle cx="58" cy="50" fill="var(--ok)" r="1.6" stroke="none"></circle></svg></div>
<p class="entry-definition">A stub witness satisfies a formal statement with a deliberately simplified object; an intended witness must represent the object or evidence the application actually needs. Naming the level prevents a cheap existence proof from being mistaken for an achieved scientific claim.</p>
<p>For AWARENESS, the stub capstone satisfies Core A4 with one zero-deviation benchmark entry. The empirical module instead checks a different predicate, <code>EmpiricallyAnchoredInterval</code>, over nine measurement records: their uncertainty intervals lie within specified theory windows.</p>
<p>Those windows are authored sanity bands. A separate theorem bounds the simple Rydberg point model’s relative discrepancy by <code>5.4 × 10⁻⁴</code>; it does not show agreement at the measurement’s quoted uncertainty. A1–A3 remain stub witnesses in that empirical capstone. More populated records and a changed predicate do not by themselves supply the stronger intended scientific warrant.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Corrected the false same-A4 comparison and made sanity-window containment, relative agreement and measurement-precision agreement distinct.

## CANDOR / degenerate-witness disclosure {#candor-degenerate-witness}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M30 64 Q40 58 50 64" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M40 60 V22" stroke="currentColor"></path><path d="M40 22 L62 27 L40 33 Z" fill="var(--warn)" stroke="var(--warn)"></path><circle cx="40" cy="60" fill="currentColor" r="2.4" stroke="none"></circle><path d="M20 48 a4 5 0 1 0 0.1 0" stroke="var(--bad)" stroke-width="1.6"></path></svg></div>
<p class="entry-definition">A CANDOR note explicitly identifies a cheap or degenerate witness that satisfies a declaration while missing its intended meaning. In <code>HonestGaps.lean</code>, three permanent admission markers disclose exactly this mismatch.</p>
<p>For example, an unconstrained moral predicate can be constantly true, and an existential equality to a measured real number can use that very number. Neither supplies moral warrant or settles ontological vagueness.</p>
<p>The policy preserves these particular markers until their paper-level admissions are revised. The note records the gap between formal vocabulary and intent; it is not a proof that the literal proposition is difficult or unprovable.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Clarified that symbolic admission markers can have provable literal statements and do not become deep results when those statements are discharged.

## Conditional-form reduction lemma (honest use) {#conditional-form-reduction-lemma}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="22" rx="3" width="22" x="12" y="24"></rect><rect height="22" rx="3" width="22" x="46" y="24"></rect><circle cx="23" cy="35" fill="currentColor" r="4" stroke="none"></circle><circle cx="57" cy="35" fill="currentColor" r="4" stroke="none"></circle><path d="M36 31 L44 31" stroke="var(--fg-dim)"></path><path d="M36 39 L44 39" stroke="var(--fg-dim)"></path><path d="M40 56 L40 64" stroke="var(--ok)"></path><path d="M34 60 L40 66 L48 54" stroke="var(--ok)"></path></svg></div>
<p class="entry-definition">A conditional-form reduction lemma openly records that a stated conclusion follows by unpacking definitions or reusing supplied conditions. It can document an interface or equivalence without independently proving the scientific interpretation attached to it.</p>
<p>The AWARENESS bridge’s <code>P_to_Q_partial_closure_via_awareness</code> unfolds <code>IsAware</code> into A1–A4. Its unconditional state-to-measurement companion constructs a <code>Unit</code>-state system with positive temperature and a classifier that always returns <code>genuine</code>. That proves this weak existential, not an independent empirical measurement theory.</p>
<p>Intuition: relabeling a box can be a useful verified translation. It is not evidence that the box contains the intended real-world object.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed the implication that the unconditional companion independently establishes substantive measurement closure.

## Chiang Test (four-valued verdict map) {#chiang-test}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 10 L40 26"></path><path d="M40 26 L16 40 M40 26 L32 40 M40 26 L48 40 M40 26 L64 40" stroke="var(--fg-dim)"></path><rect height="24" rx="2" width="12" x="10" y="42"></rect><rect height="24" rx="2" width="12" x="26" y="42"></rect><rect height="24" rx="2" width="12" x="42" y="42"></rect><rect height="24" rx="2" width="12" x="58" y="42"></rect><circle cx="16" cy="60" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="16" cy="53" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="16" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="32" cy="60" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="48" cy="60" fill="var(--ok)" r="2.5" stroke="none"></circle><circle cx="64" cy="60" fill="var(--warn)" r="2.5" stroke="none"></circle></svg></div>
<p class="entry-definition">The Chiang test is PhysProof’s authored classification of eight charges reconstructed from Ted Chiang’s criticism of machine consciousness. The Lean classifier assigns four to conceded-in-advance, two to self-applied, one to closed-via-condition and one to open-tension.</p>
<p>The count theorem verifies that assignment. It does not independently establish that the criticism has been answered. The condition-based reply leaves its philosophical weight open, alongside the first-person voice issue; both are represented by permanent admission markers whose literal propositions have cheap witnesses.</p>
<p>The paper claims no result establishing AI consciousness. A checker certifies the encoded propositions, while interpretation and evidential adequacy remain separate review tasks.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Distinguished the encoded verdict distribution from a proof that Chiang’s charges are answered; clarified that one partial verdict still leaves weightiness open.

## The Deepfake Medium (Chiang reply paper) {#chiang-reply}

<p class="entry-definition">The Deepfake Medium is PhysProof’s companion response to Ted Chiang’s criticism of generated language and its relationship to understanding and meaning.</p>
<p class="entry-scope">The paper’s formal distinctions do not establish consciousness or place AWARENESS strictly below it. Interpretative claims must remain separate from the exact propositions the Lean model checks.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Confirmed the response’s identity and explicit consciousness limits without adopting the paper’s stronger rhetorical equivalences.

## Deepfake medium (the charge) {#deepfake-medium}

<p class="entry-definition">The deepfake-medium charge questions whether fluent generated content substitutes convincing appearance for meaning, authorship or understanding.</p>
<p class="entry-scope">A proof checker can verify an encoded statement, and audits can find specified defects. Those practices do not by themselves settle the broader philosophical or empirical charge, nor guarantee that every specification matches its intent.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Confirmed the phrase as used in the project response; retained the distinction between typed verification, targeted auditing and semantic adequacy.

## First-person voice tension {#first-person-voice-tension}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="52" rx="3" stroke="var(--fg-dim)" width="36" x="22" y="14"></rect><path d="M22 14 Q40 6 58 14" stroke="var(--fg-dim)"></path><circle cx="40" cy="40" r="7" stroke="var(--warn)"></circle><path d="M40 40 L40 50" stroke="var(--warn)"></path><rect height="8" rx="1" stroke="var(--warn)" width="10" x="35" y="50"></rect><path d="M40 33 L40 28 M48 26 L52 22 M32 26 L28 22" stroke="var(--bad)"></path></svg></div>
<p class="entry-definition">The first-person voice tension is the unresolved question of what warrants a machine-generated “I understand” or another first-person claim. The project records it as a permanent admission in <code>ChiangTest.lean</code>.</p>
<p>Its literal proposition asks for an unconstrained sincerity predicate and a distinct benchmark. A constantly true predicate and a benchmark with different length can satisfy that shape, so proving it would not establish sincerity or experience. The intended tension lives in the paper and CANDOR note.</p>
<p>This marker is not an undecidability theorem and does not prove either consciousness or its absence. It preserves a question the current formal vocabulary does not settle.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed unsupported closest-to-hard-problem rhetoric and explained the actual weak proposition and its permanent status.

## Compression Is Intelligence (compiled) {#compression-intelligence}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="48" rx="2" stroke="var(--fg-dim)" width="22" x="10" y="16"></rect><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="24" y2="24"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="31" y2="31"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="38" y2="38"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="45" y2="45"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="15" x2="27" y1="52" y2="52"></line><path d="M38 40 L50 40 M46 35 L51 40 L46 45" stroke="currentColor"></path><rect fill="none" height="16" rx="2" stroke="var(--heading)" width="14" x="56" y="32"></rect><line stroke="var(--ok)" stroke-width="2.2" x1="60" x2="66" y1="40" y2="40"></line></svg></div>
<p class="entry-definition">“Compression is intelligence” is a modeling slogan examined by the project, not a theorem identifying compression with understanding. The supporting mathematics concerns entropy, code lengths and predictive distributions.</p>
<p>For a finite source with positive probabilities, the source-coding theorem constructs Kraft-admissible binary lengths with <code>H_bits ≤ L &lt; H_bits + 1</code>; the converse bounds every such admissible assignment below by entropy. Cross-entropy bounds require the displayed probability-support assumptions.</p>
<p>The companion module distinguishes these results from semantic understanding, the ideal optimal compressor and agency. Its permanent markers disclose weak literal propositions rather than unresolved proofs of those semantic claims. Intuition: finding regularities can shorten a message without giving the compressor knowledge of what the message means.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed the analogy claiming successful compression entails understanding; made units, source support and Kraft assumptions explicit.

## Reverse Elephant phenomena (the five names) {#reverse-elephant-phenomena}

<p class="entry-definition">The Reverse Elephant taxonomy names anamorphosis, blocked extension, cornucopia and diagonalisation; PhysProof adds phantom for an apparent result that disappears under audit. These are interpretative categories in the companion paper.</p>
<p>The Lean module maps a historical five-constructor proof-kind type bijectively to these five constructors. The mapping is explicitly authored, so the bijection proves the finite correspondence as defined. It does not establish the interpretation of every mathematical example or count the current dashboard categories.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Replaced vague theme count by the exact four-plus-one historical taxonomy and clarified the bookkeeping theorem.

## Symbol-grounding problem {#symbol-grounding}

<p class="entry-definition">The symbol-grounding problem asks how symbols acquire meaning beyond their formal relations to other symbols. It distinguishes syntactic manipulation from an interpretation connected to use or the world.</p>
<p class="entry-scope">A program encoded in its own alphabet or a proved detector does not thereby interpret or understand itself. Core AWARENESS A1 is a computational closure predicate, not a solution to grounding.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Checked the foundational definition and the exact A1 predicate; no understanding is inferred from encoding or self-reference.

## The hard problem of consciousness {#hard-problem}

<p class="entry-definition">The hard problem of consciousness asks why or how physical processes are accompanied by subjective experience. Structural or functional descriptions alone do not settle that philosophical question.</p>
<p class="entry-scope">AWARENESS is a project-defined structural predicate. The paper’s V4 correction makes a non-entailment claim and assigns no rank on a consciousness scale; describing it as strictly weaker would assert an unproved converse.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Structure-and-dynamics argument {#structure-and-dynamics}

<p class="entry-definition">The structure-and-dynamics argument, associated with David Chalmers, holds that explaining physical relations and causal functions does not by itself explain subjective experience. It is a philosophical argument about explanatory scope.</p>
<p>PhysProof’s AWARENESS conditions specify structural properties. Its separation model appends a free Boolean marker that those conditions ignore, demonstrating underdetermination of that marker. This formal construction does not identify real experience with a Boolean or establish an ordering between AWARENESS and consciousness.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Attributed the argument rather than treating it as a settled empirical theorem, and retained the precise marker-model limit.

## Integrated Information Theory ($\Phi$) {#iit-phi}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="24" fill="currentColor" r="4" stroke="none"></circle><circle cx="56" cy="24" fill="currentColor" r="4" stroke="none"></circle><circle cx="24" cy="56" fill="currentColor" r="4" stroke="none"></circle><circle cx="56" cy="56" fill="currentColor" r="4" stroke="none"></circle><line x1="24" x2="56" y1="24" y2="24"></line><line x1="24" x2="56" y1="56" y2="56"></line><line x1="24" x2="24" y1="24" y2="56"></line><line x1="56" x2="56" y1="24" y2="56"></line><line stroke="var(--accent2)" x1="24" x2="56" y1="24" y2="56"></line><line stroke="var(--accent2)" x1="56" x2="24" y1="24" y2="56"></line></svg></div>
<p class="entry-definition">Integrated Information Theory proposes an identity between experience and an irreducible intrinsic cause–effect structure. Its measures depend on the theory version and a specified causal system; they are not ordinary Shannon mutual information.</p>
<p>In IIT 4.0, system integrated information <code>φ_s</code> assesses irreducibility across partitions and helps select a complex. Structure integrated information <code>Φ</code> sums contributions from the complex’s distinctions and relations. A graph that is not strongly connected has zero system integration at that chosen system level under these definitions; this does not settle every subsystem’s status.</p>
<p>These are claims within a theory of consciousness, not a universally established test of experience. PhysProof’s AWARENESS predicate computes neither measure and makes no claim of felt experience.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Corrected version conflation and removed the looping-net analogy, which does not define IIT’s causal irreducibility.

## Global workspace / access vs phenomenal {#global-workspace}

<p class="entry-definition">Global-workspace theories explain conscious access through information made available to multiple specialist processes. Access consciousness concerns availability for reasoning and report; phenomenal consciousness concerns subjective experience.</p>
<p class="entry-scope">AWARENESS is a distinct structural definition. Its four conditions do not formalize a global workspace, broadcasting or access consciousness merely because some vocabulary overlaps.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Sparse subframe / J-space {#sparse-subframe}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" x1="12" x2="60" y1="68" y2="20"></line><line stroke="var(--fg-dim)" x1="12" x2="70" y1="68" y2="44"></line><path d="M34 46 L54 38 L54 51 Z" fill="currentColor" opacity="0.25" stroke="none"></path><line stroke="var(--fg-dim)" x1="12" x2="44" y1="68" y2="10"></line><circle cx="66" cy="14" fill="var(--accent2)" r="3.5" stroke="none"></circle><path d="M66 14 L52 30" stroke="var(--accent2)" stroke-dasharray="3 3"></path><circle cx="12" cy="68" fill="currentColor" r="2.5" stroke="none"></circle></svg></div>
<p class="entry-definition">A sparse subframe in this project is the set of nonnegative combinations of at most <code>k</code> vectors from a chosen family. <code>JSpace</code> is the union of these finite-support cones; it is nonempty because it contains zero.</p>
<p>Extending the vocabulary while preserving every old vector can only enlarge this set and decrease distance to it. The distance function is 1-Lipschitz. A separate theorem, assuming two orthogonal unit vectors, constructs a vector whose arbitrarily small squared-norm component determines its entire chosen linear readout.</p>
<p>The mathematical model supports analysis of a verbalizable-representation lens. It does not prove that an actual language model has a conscious workspace or that every low-energy component carries meaning. Intuition: a restricted palette of vector directions permits some mixtures, and adding directions expands the available mixtures.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Separated the exact sparse-cone model from empirical language-model claims; made vocabulary preservation and orthogonal-unit-vector assumptions visible.

## Free-energy principle / Markov blanket {#free-energy-principle}

<p class="entry-definition">The free-energy principle is a proposed framework relating persistent adaptive systems, probabilistic models and variational free-energy minimization. A Markov blanket expresses specified conditional independences.</p>
<p class="entry-scope">Its claims rely on mathematical and modeling assumptions. A statistical blanket need not be a physical membrane, and the framework is not a proved unconditional statement that every persistent object minimizes surprise.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Confirmed the proposed framework and conditional-independence meaning; the retained limits avoid reading a heuristic argument as an unconditional theorem about every persistent object.

## Autopoiesis / biological naturalism {#autopoiesis}

<p class="entry-definition">Autopoiesis is the self-production of a system’s organization: a network of processes produces components whose interactions regenerate that network and constitute the system as a unity.</p>
<p>The concept was developed to characterize living organization. Mere persistence, feedback or self-copying is not automatically enough to establish the full organization described. Applying it to software or artificial physical systems requires an explicit account of components, production and boundary maintenance.</p>
<p>It does not by itself establish subjective experience, and a simulation of a self-producing process is distinct from demonstrating that organization in the intended physical system.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Focused the entry on self-production, removing unrelated biological-naturalism and flame analogies that could imply too much.

## Fallacy of misplaced concreteness {#misplaced-concreteness}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="40" rx="2" stroke="var(--fg-dim)" width="30" x="10" y="14"></rect><path d="M16 24 Q24 20 34 26" stroke="var(--accent2)"></path><circle cx="25" cy="40" r="5" stroke="var(--accent2)"></circle><path d="M48 50 Q56 30 70 44" stroke="var(--ok)"></path><path d="M48 54 L70 54" stroke="var(--ok)"></path><line stroke="var(--warn)" x1="40" x2="50" y1="34" y2="40"></line><path d="M44 40 L40 34 L46 36" fill="none" stroke="var(--warn)"></path></svg></div>
<p class="entry-definition">Whitehead’s fallacy of misplaced concreteness is treating an abstraction as though it were the concrete reality it describes. A mathematically precise model can still omit relevant features or represent the wrong thing.</p>
<p>For PhysProof, a proved formula, benchmark predicate or theorem label must be connected to the intended system through justified assumptions and evidence. Passing a broad authored interval check does not automatically establish predictive adequacy or settle a philosophical grounding problem.</p>
<p>Intuition: a map can be internally consistent while placing a lake incorrectly. Checking its symbols is useful; comparing it with the actual terrain answers a different question.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed the false perfect-dictionary synonym and the assertion that A4 automatically prevents self-flattering abstraction.

## set, function, map {#set-function-map}

<p class="entry-definition">A set collects elements of a specified ambient type. A function $f:A\to B$ assigns exactly one value $f(a)\in B$ to each $a\in A$. Its domain is $A$, its codomain is $B$, and its range is $\{f(a):a\in A\}$.</p>
<p class="entry-scope">Lean treats functions between types as primitive and represents a set of elements of a type by a membership predicate. A relation is a predicate on pairs; it need not be a function. Partial functions require an explicit domain or a representation of undefined outputs.</p>
<!--P:set-function-map--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A lookup table gives one value for every allowed key. Some codomain values may never occur. The comparison explains total, single-valued functions; a general relation can associate one input with several outputs.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://leanprover-community.github.io/mathematics_in_lean/C04_Sets_and_Functions.html" target="_blank" rel="noopener">C04_Sets_and_Functions.html</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Data/Set/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## injective / surjective / bijective {#injective-surjective}

<p class="entry-definition">A function is injective if $f(x)=f(y)$ implies $x=y$, surjective if every codomain value is attained, and bijective if it has both properties. A bijection has an inverse function.</p>
<p class="entry-scope">These are properties of the specified domain and codomain. A set-theoretic inverse need not preserve continuity, linear structure or norms without additional assumptions. Operator resolvents use a suitable bounded inverse, so bijectivity alone is not the whole analytic condition.</p>
<!--P:injective-surjective--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Injectivity means no two keys lead to the same value; surjectivity means no target value is missed. Together they let the lookup be reversed uniquely, without by themselves saying how continuous that reversal is.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://leanprover-community.github.io/mathematics_in_lean/C04_Sets_and_Functions.html" target="_blank" rel="noopener">C04_Sets_and_Functions.html</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Logic/Function/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## vector space {#vector-space}

<p class="entry-definition">A vector space over a field has vector addition and scalar multiplication satisfying associativity, distributivity, additive-inverse and identity laws. In an algebraic basis, each vector has a unique finite linear expansion.</p>
<p class="entry-scope">Mathlib expresses a vector space through a field, an additive commutative group and a Module instance. The Module abstraction also covers semiring scalars and additive monoids; that broader generality is not itself a vector space. An inner product and completeness are further structures.</p>
<!--P:vector-space--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Vectors can be added and rescaled consistently. Coordinate arrows are useful once a basis is chosen, but the vector-space axioms alone do not assign lengths or angles.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Algebra/Module/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/PiL2.lean" target="_blank" rel="noopener">PiL2.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## complex numbers {#complex-numbers}

<p class="entry-definition">A complex number is $z=a+bi$ with real $a,b$ and $i^2=-1$. Its conjugate is $a-bi$, and its squared modulus is $a^2+b^2$. Addition and multiplication extend real arithmetic to this two-dimensional real plane.</p>
<p class="entry-scope">Mathlib represents Complex using real and imaginary parts. Quantum amplitudes use this arithmetic, but a probability interpretation requires a normalized state and a specified measurement; the modulus of an arbitrary complex number need not be at most one.</p>
<!--P:complex-numbers--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Multiplication by $i$ rotates the complex plane by a quarter turn. Length and phase are useful pictures for nonzero numbers; zero has no uniquely defined phase.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Data/Complex/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## matrix {#matrix}

<p class="entry-definition">An $m\times n$ matrix is an array of scalars. Over a field, after choosing bases, it represents a linear map from an $n$-dimensional vector space to an $m$-dimensional one. Matrix multiplication represents composition in the corresponding order.</p>
<p class="entry-scope">Mathlib’s Matrix row column R uses arbitrary index types; the ordinary finite-matrix algebra requires finite indices for its sums. A square matrix need not be diagonalizable, and an infinite array does not automatically define an everywhere-defined bounded operator on a Hilbert space.</p>
<!--P:matrix--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Each column records the image of one chosen input basis vector. Multiplying by coordinates combines those column vectors. This finite recipe does not settle convergence or domains for an infinite matrix.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/Matrix/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Algebra/Module/LinearMap/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## linear operator {#linear-operator}

<p class="entry-definition">A linear operator preserves addition and scalar multiplication: $T(ax+by)=aT(x)+bT(y)$. For an unbounded operator, this identity is required on its specified linear domain.</p>
<p class="entry-scope">An ordinary LinearMap is algebraic data; continuity and a uniform norm bound are additional conditions. An unbounded-operator declaration includes domain information, which is essential to adjoints and self-adjointness. Source inspection for this entry does not certify the axiom closure of any PhysProof module.</p>
<!--P:linear-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">In finite coordinates a linear operator is determined by the images of basis vectors. It preserves linear combinations, but it can collapse directions; it need not be an invertible deformation of a sheet.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Algebra/Module/LinearMap/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## determinant {#determinant}

<p class="entry-definition">The determinant assigns a scalar to a finite square matrix by an alternating multilinear expression in its rows. It satisfies $\det(AB)=\det(A)\det(B)$. Over a field, a matrix is invertible exactly when its determinant is nonzero.</p>
<p class="entry-scope">Over a commutative ring the correct general condition is that the determinant is a unit, not merely nonzero. The determinant of a complex matrix may be complex; a signed real-volume interpretation uses real coordinates and orientation conventions.</p>
<!--P:determinant--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">For a real diagonal matrix, the determinant multiplies the factors applied along the coordinate directions. A zero factor collapses a direction and makes the matrix singular. This example does not turn a complex determinant into a signed real volume.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/Matrix/Determinant/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/Matrix/NonsingularInverse.lean" target="_blank" rel="noopener">NonsingularInverse.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## eigenvalue / eigenvector {#eigenvalue-eigenvector}

<p class="entry-definition">For a linear operator $T$, an eigenvector is a nonzero vector $v$ satisfying $Tv=\lambda v$; the scalar $\lambda$ is its eigenvalue. For an operator with a restricted domain, $v$ must belong to that domain.</p>
<p class="entry-scope">Eigenvalues describe point spectrum. Infinite-dimensional spectra can also contain values with no eigenvectors, so a list of eigenvalues does not generally describe all spectral behavior. In quantum theory, connecting the operator to an observable requires the measurement model and the relevant self-adjoint realization.</p>
<!--P:eigenvalue-eigenvector--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">An eigenvector spans a direction preserved by the operator up to scalar multiplication. The scalar can be negative, zero or complex; the picture need not mean stretching forward along a real arrow.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/Eigenspace/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <code>PhysProof/Analysis/UnboundedOperator/DiagonalEigenstatesOnHilbertBasis.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## matrix diagonalization {#matrix-diagonalization}

<p class="entry-definition">A finite square matrix is diagonalizable over its scalar field when there is a basis of eigenvectors, equivalently when a change of basis makes its matrix diagonal. A real symmetric or complex Hermitian matrix has an orthonormal eigenbasis with real eigenvalues.</p>
<p class="entry-scope">Diagonalizability depends on the scalar field and is not automatic for arbitrary matrices. The finite-dimensional orthonormal-basis result does not assert that every infinite-dimensional self-adjoint operator has an eigenvector basis.</p>
<!--P:matrix-diagonalization--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Choosing eigenvectors as coordinates makes the transformation act separately on each coordinate. Such a coordinate choice exists under the stated hypotheses; a general matrix can fail to provide enough eigenvectors.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/Spectrum.lean" target="_blank" rel="noopener">Spectrum.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## trace {#trace}

<p class="entry-definition">The trace of a finite square matrix is the sum of its diagonal entries. Over a commutative field, $\operatorname{tr}(AB)=\operatorname{tr}(BA)$ whenever both products make sense, which gives invariance under change of basis.</p>
<p class="entry-scope">For a complex finite matrix, its trace also equals the sum of eigenvalues counted with algebraic multiplicity. Infinite-dimensional operators require additional conditions such as trace class for an ordinary finite trace; summing arbitrary diagonal entries is not automatically justified. This review records the finite-matrix definition and cyclic identity, not a general trace-class construction.</p>
<!--P:trace--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Add the diagonal entries after choosing a basis. A different basis changes those entries but not their sum. That finite-dimensional invariance does not license an unqualified infinite sum.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/Matrix/Trace.lean" target="_blank" rel="noopener">Trace.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/Matrix/Charpoly/Eigs.lean" target="_blank" rel="noopener">Eigs.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## basis / orthonormal basis {#orthonormal-basis}

<p class="entry-definition">An algebraic basis gives unique finite linear expansions. An orthonormal family has $\langle e_i,e_j\rangle=\delta_{ij}$. A Hilbert basis is a complete orthonormal family: each vector is the norm-convergent sum $x=\sum_i\langle e_i,x\rangle e_i$, using the convention linear in the second slot.</p>
<p class="entry-scope">Mathlib distinguishes finite OrthonormalBasis from HilbertBasis, which identifies the space isometrically with square-summable coefficients indexed by the basis. The index set need not be countable; countability follows under suitable separability assumptions. A Hilbert basis generally is not an algebraic basis.</p>
<!--P:orthonormal-basis--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Perpendicular unit directions give coordinates by inner products. In finite dimensions the expansion is finite; in a Hilbert basis it can require a convergent infinite sum. Confusing these two meanings of basis loses a necessary convergence condition.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/PiL2.lean" target="_blank" rel="noopener">PiL2.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/l2Space.lean" target="_blank" rel="noopener">l2Space.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## inner product / orthogonality {#inner-product}

<p class="entry-definition">An inner product is a positive-definite scalar-valued form with conjugate symmetry and linearity in one slot. With Mathlib’s complex convention it is conjugate-linear in the first slot and linear in the second. The induced norm satisfies $\|x\|^2=\langle x,x\rangle$, and $x,y$ are orthogonal when $\langle x,y\rangle=0$.</p>
<p class="entry-scope">An ordinary inner product is positive definite: zero squared norm implies the vector is zero. Mathlib’s most general InnerProductSpace class permits a seminormed ambient group; separation comes from the stronger normed-space assumptions in standard Hilbert-space uses. Completeness is an additional requirement. No module axiom-closure claim follows from this definition.</p>
<!--P:inner-product--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">For real vectors the inner product combines lengths with the angle between them. For complex vectors it also carries phase information, so a literal angle or flashlight-overlap picture captures only part of the structure.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## inner product space {#inner-product-space}

<p class="entry-definition">An <strong>inner-product space</strong> is a real or complex vector space with a positive-definite inner product. The induced norm is $\|x\|=\sqrt{\langle x,x\rangle}$; in the complex case the diagonal is real and nonnegative. Mathlib uses the convention conjugate-linear in the first slot and linear in the second.</p>
<p class="entry-scope">Completeness is an additional requirement: a complete inner-product space is a Hilbert space. Mathlib also supports a more general seminormed setting; positive definiteness follows when the ambient norm separates points.</p>
<!--P:inner-product-space--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The inner product measures length and orthogonality. For real vectors it also gives the usual angle; complex inner products additionally contain phase information.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/UniformSpace/Cauchy.lean" target="_blank" rel="noopener">Cauchy.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## completeness / Cauchy / convergence {#completeness-convergence}

<p class="entry-definition">In a metric space, a sequence converges to $x$ when its distance to $x$ tends to zero. It is <strong>Cauchy</strong> when sufficiently late terms are arbitrarily close to one another. The space is <strong>complete</strong> if every Cauchy sequence has a limit in the space; Mathlib states completeness more generally using Cauchy filters.</p>
<p class="entry-scope">Completeness does not make every sequence or series converge. One must first prove the relevant Cauchy or summability condition, and specify the topology when taking operator limits.</p>
<!--P:completeness-convergence--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Completeness says that a sequence whose terms eventually crowd together cannot approach a missing point outside the space. It does not promise that an arbitrary wandering sequence settles down.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/UniformSpace/Cauchy.lean" target="_blank" rel="noopener">Cauchy.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Hilbert space {#hilbert-space}

<p class="entry-definition">A <strong>Hilbert space</strong> is a real or complex inner-product space complete in the norm induced by its inner product. In Lean this is expressed by compatible inner-product and normed-space structures together with <code>CompleteSpace</code>.</p>
<p class="entry-scope">Completeness supplies limits of Cauchy approximations. Spectral decompositions require additional operator hypotheses, and integrals or infinite expansions require their own convergence conditions. No physical model is validated merely by using a Hilbert space.</p>
<!--P:hilbert-space--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">It combines vector geometry with a guarantee that Cauchy approximations have a destination inside the space. An operator on it still needs its domain and analytic properties checked.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/UniformSpace/Cauchy.lean" target="_blank" rel="noopener">Cauchy.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## adjoint / dagger {#adjoint-operator}

<p class="entry-definition">For a densely defined linear operator $T:D(T)\subseteq H\to H$ on a complex Hilbert space, its <strong>adjoint</strong> $T^*$ is characterized by $\langle y,Tx\rangle=\langle T^*y,x\rangle$ for every $x\in D(T)$. Its domain consists of precisely those $y$ for which such a representing vector exists; density makes that vector unique.</p>
<p class="entry-scope">The adjoint domain may differ from the original domain and need not be dense for an arbitrary densely defined operator. The project constructor <code>adjoint</code> requires closability so its result again satisfies the project type’s dense-domain requirement. An adjoint is not generally an inverse.</p>
<!--P:adjoint-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Move the operator across an inner-product pairing and ask which vectors still permit a representing partner. This characterizes both the adjoint’s action and its permitted inputs.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code>, <a href="https://www.mat.univie.ac.at/~gerald/ftp/book-schroe/schroe2.pdf" target="_blank" rel="noopener">schroe2.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Adjoint.lean

## self-adjoint / Hermitian operator {#self-adjoint-operator}

<p class="entry-definition">A densely defined operator is <strong>self-adjoint</strong> when $T=T^*$, including equality of their domains and agreement of their actions. This is stronger than symmetry for an unbounded operator. A self-adjoint operator on a complex Hilbert space has real spectrum.</p>
<p class="entry-scope">Self-adjointness does not imply a positive spectral gap, a discrete spectrum, or an eigenvector basis. In finite-dimensional complex inner-product spaces it reduces to equality of a matrix with its conjugate transpose.</p>
<!--P:self-adjoint-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The operator and its adjoint agree both on what they do and on every input they accept. Agreement on a smaller common set alone is insufficient.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/Spectrum.lean</code>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/Spectrum.lean" target="_blank" rel="noopener">Spectrum.lean</a>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Adjoint.lean; source changed: PhysProof/Analysis/UnboundedOperator/Spectrum.lean

## symmetric operator {#symmetric-operator}

<p class="entry-definition">A densely defined linear operator $T$ is <strong>symmetric</strong> if $\langle Tx,y\rangle=\langle x,Ty\rangle$ for all $x,y\in D(T)$. Equivalently, $T$ is a restriction of its adjoint: $T\subseteq T^*$.</p>
<p class="entry-scope">The adjoint may have a larger domain, but it need not: self-adjoint operators are also symmetric. Symmetry alone therefore does not establish self-adjointness or its full spectral conclusions.</p>
<!--P:symmetric-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The pairing identity works for every input in the original domain. Self-adjointness additionally checks that the adjoint admits no extra inputs.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Adjoint.lean

## bounded vs unbounded operator {#bounded-unbounded-operator}

<p class="entry-definition">A linear operator $T:D(T)\to H$ between normed spaces is <strong>bounded</strong> if one finite constant $C$ satisfies $\|Tx\|\le C\|x\|$ for every $x\in D(T)$. It is <strong>unbounded</strong> when no such uniform constant exists. For linear maps this boundedness is equivalent to continuity in the domain’s inherited norm.</p>
<p class="entry-scope">An arbitrary algebraic linear map on an infinite-dimensional space can be everywhere defined and discontinuous. For symmetric operators on a Hilbert space, however, the Hellinger–Toeplitz theorem says an everywhere-defined operator is bounded. The project type named UnboundedOperator also contains bounded operators.</p>
<!--P:bounded-unbounded-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A bounded amplifier has one gain limit that works for every allowed input. Checking that each particular output is finite does not establish a uniform gain limit.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/Normed/Operator/BoundedLinearMaps.lean" target="_blank" rel="noopener">BoundedLinearMaps.lean</a>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Basic.lean; source changed: PhysProof/Analysis/UnboundedOperator/Adjoint.lean

## domain / dense domain {#operator-domain}

<p class="entry-definition">The <strong>domain</strong> $D(T)$ of a linear operator is the vector subspace on which its action is specified. For an unbounded operator it is part of the mathematical object: an action formula without its domain generally does not determine the operator.</p>
<p class="entry-scope">PhysProof’s UnboundedOperator explicitly stores a submodule, a proof that it is dense, and a linear map from that submodule to the Hilbert space. Density means approximation in the Hilbert-space norm; it does not mean almost-everywhere membership with respect to a measure. The domain may equal the whole space.</p>
<!--P:operator-domain--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two machines can use the same rule on their common inputs yet be different operators because they admit different inputs. Boundary conditions can be part of those admission rules.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Basic.lean

## dense subset {#dense-domain-set}

<p class="entry-definition">A subset $D$ of a topological space is <strong>dense</strong> when its closure is the whole space. In a metric space, every point can then be approximated arbitrarily closely by points of $D$. A densely defined operator has such a dense domain.</p>
<p class="entry-scope">Two continuous maps into a Hausdorff space that agree on a dense subset agree everywhere. Continuity and the Hausdorff condition matter; completeness is not required for this uniqueness statement. Density alone says nothing about an unbounded operator being closed.</p>
<!--P:dense-domain-set--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Dense test points reach arbitrarily close to every point. They do not have to contain every point, and agreement on them determines a continuous map only under the stated hypotheses.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/Defs/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/Separation/Hausdorff.lean" target="_blank" rel="noopener">Hausdorff.lean</a>, <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Basic.lean

## operator closure / closable {#closable-operator}

<p class="entry-definition">A densely defined linear operator is <strong>closable</strong> if the closure of its graph is still the graph of a single-valued operator. Equivalently in a Hilbert space, if $x_n\to0$ and $Tx_n\to y$, then $y=0$. Its operator closure is the resulting closed extension.</p>
<p class="entry-scope">Taking the graph closure is not automatically safe: a nonzero limit y above zero would make the closed relation multivalued. Closedness or closability alone does not establish self-adjointness.</p>
<!--P:closable-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Add all genuine limiting input-output pairs. Closability says this completion never assigns two outputs to the same input; it is not interpolation or an arbitrary extension.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/Closure.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Basic.lean; source changed: PhysProof/Analysis/UnboundedOperator/Closure.lean

## spectrum / resolvent set {#operator-spectrum}

<p class="entry-definition">For a densely defined operator $T$ on a complex Hilbert space, the <strong>resolvent set</strong> consists of $z$ for which $T-zI:D(T)\to H$ is bijective and its inverse, viewed as a map into $H$, is bounded. The <strong>spectrum</strong> is the complement of the resolvent set.</p>
<p class="entry-scope">The point spectrum consists of eigenvalues; the full spectrum can also contain values with no eigenvector. For a closed operator, bijectivity already implies boundedness of that inverse by the closed graph theorem. A real spectrum alone does not imply a mass gap.</p>
<!--P:operator-spectrum--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The spectrum records where solving the shifted equation fails to yield a bounded inverse. Failure is broader than finding a nonzero vector killed by the shift.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Spectrum.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Spectrum.lean

## unitary operator {#unitary-operator}

<p class="entry-definition">A <strong>unitary operator</strong> on a complex Hilbert space is a surjective complex-linear map preserving inner products. Equivalently, its adjoint is its inverse: $U^*U=UU^*=I$. It preserves norms and inner-product transition amplitudes.</p>
<p class="entry-scope">Complex linearity is essential: a surjective conjugate-linear norm-preserving map is called antiunitary. Stone’s theorem concerns strongly continuous one-parameter groups, including their composition law; it does not apply to an arbitrary time-indexed family or assert differentiability on every vector.</p>
<!--P:unitary-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A unitary transformation preserves Hilbert-space geometry and has a unitary reverse. The rotation analogy describes preservation of geometry, not a requirement that every unitary transformation be an ordinary spatial rotation.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean

## orthogonal projection {#orthogonal-projection}

<p class="entry-definition">An <strong>orthogonal projection</strong> on a Hilbert space is a bounded linear operator $P$ with $P^2=P$ and $P=P^*$. It separates a vector into its component in a closed subspace and its perpendicular remainder.</p>
<p class="entry-scope">Idempotence alone defines a projection that may be oblique; self-adjointness is the orthogonality condition. The project’s projection-valued measures use this bounded, everywhere-defined projection structure.</p>
<!--P:orthogonal-projection--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Projecting onto a plane drops the perpendicular component; projecting an already projected vector changes nothing. In a Hilbert space the same decomposition works for any closed linear subspace.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean

## spectral theorem {#spectral-theorem}

<p class="entry-definition">The <strong>spectral theorem</strong> for a self-adjoint operator $T$ on a complex Hilbert space represents it by a unique projection-valued measure on the Borel subsets of the real line: $T=\int\lambda\,dE(\lambda)$. For unbounded $T$, its domain is determined by finiteness of the spectral second moment.</p>
<p class="entry-scope">This does not imply a discrete spectrum, a lower energy bound or a positive mass gap. The project’s Borel theorem uses the sign-sensitive predicate RepresentsBW; a weaker scalar predicate alone does not determine the representing measure uniquely.</p>
<!--P:spectral-theorem--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Finite-dimensional diagonalization separates a matrix into energy directions. The spectral theorem generalizes this to measurable spectral bands without requiring an eigenvector basis.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/SpectralTheory/BoundedTransformLift.lean; source changed: PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean; source changed: PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean

## positive semidefinite {#positive-semidefinite}

<p class="entry-definition">A Hermitian matrix, or a self-adjoint operator on its domain, is <strong>positive semidefinite</strong> when $\langle x,Tx\rangle\ge0$ for every permitted vector $x$. For a finite complex matrix this is equivalently nonnegativity of the Hermitian quadratic form $x^*Tx$.</p>
<p class="entry-scope">The condition allows a nontrivial kernel. It constrains the quadratic form, not the direction of Tx, and it does not by itself provide a strictly positive uniform lower bound.</p>
<!--P:positive-semidefinite--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A nonnegative quadratic form never gives a negative value when tested on a vector. The output vector itself can still point in a different direction from the input.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/Matrix/PosDef.lean" target="_blank" rel="noopener">PosDef.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## compact operator {#compact-operator}

<p class="entry-definition">A <strong>compact linear operator</strong> between normed spaces maps every bounded set to a set with compact closure. Equivalently, every bounded sequence of inputs has a subsequence whose images converge in the target space.</p>
<p class="entry-scope">Compactness is stronger than boundedness. Finite-rank continuous operators are compact, but compact operators need not have finite rank. Hilbert–Schmidt operators provide one important subclass in the project.</p>
<!--P:compact-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A compact operator sends a bounded collection into an output set that can be approximated at each tolerance by finitely many nearby outputs. It need not discard all but finitely many directions exactly.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/Normed/Operator/Compact.lean" target="_blank" rel="noopener">Compact.lean</a>, <code>PhysProof/Analysis/HilbertSchmidt.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/HilbertSchmidt.lean

## Hilbert-Schmidt operator {#hilbert-schmidt-operator}

<p class="entry-definition">A bounded operator $T$ on a Hilbert space is <strong>Hilbert–Schmidt</strong> if, for an orthonormal Hilbert basis $(e_i)$, the family $\|Te_i\|^2$ is summable. Its Hilbert–Schmidt norm is the square root of that sum; the condition and sum are independent of the chosen orthonormal basis.</p>
<p class="entry-scope">Every Hilbert–Schmidt operator is compact, but compactness alone does not imply this summability. The project’s IsHilbertSchmidt uses a general HilbertBasis and Summable; the separate helper named hilbertSchmidtNormSq is currently restricted to finite bases.</p>
<!--P:hilbert-schmidt-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The squared strengths of all basis-direction outputs must have a finite total. Checking each output separately is weaker, and the norm is the square root of the total.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/HilbertSchmidt.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/HilbertSchmidt.lean

## $\ell^2$ space {#lp-space}

<p class="entry-definition">The space $\ell^2(I,\mathbb C)$ consists of indexed complex families $(a_i)$ with $\sum_i |a_i|^2$ finite. Its inner product is $\sum_i\overline{a_i}b_i$ and its norm is the square root of the sum of squared magnitudes. It is a Hilbert space.</p>
<p class="entry-scope">The sum is a summable family, not merely a totalized Lean tsum expression. PhysProof’s DiagH is the countable case <code>lp (fun _ : ℕ =&gt; ℂ) 2</code>. This carrier definition does not by itself prove spectral claims about a chosen diagonal operator.</p>
<!--P:lp-space--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">An infinite mixing board is allowed when the squared levels have a finite total. There may be infinitely many nonzero levels; finite support is a useful dense subspace, not the whole space.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/l2Space.lean" target="_blank" rel="noopener">l2Space.lean</a>, <code>PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean

## Direct sum (of Hilbert spaces) {#hilbert-direct-sum}

<p class="entry-definition">The <strong>Hilbert direct sum</strong> $\bigoplus_i H_i$ consists of families $(x_i)$ with $\sum_i\|x_i\|^2$ finite. Its inner product is the sum of the component inner products. If every component is complete, the direct sum is complete.</p>
<p class="entry-scope">This Hilbert sum allows infinitely many nonzero components when their squared norms are summable; the algebraic direct sum allows only finite support. PhysProof forms Fock spaces as <code>lp</code> sums of completed particle-number sectors.</p>
<!--P:hilbert-direct-sum--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Each component is a separate room, and a vector has one component in each room. The sum-of-squares condition controls the whole collection; it does not literally represent a fixed amount of physical energy.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/l2Space.lean" target="_blank" rel="noopener">l2Space.lean</a>, <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/FreeField/FockSpace.lean

## Tensor product (of Hilbert spaces) {#hilbert-tensor-product}

<p class="entry-definition">The <strong>Hilbert tensor product</strong> of two Hilbert spaces is the completion of their algebraic tensor product for the inner product $\langle a\otimes b,c\otimes d\rangle=\langle a,c\rangle\langle b,d\rangle$.</p>
<p class="entry-scope">General vectors are limits of finite sums of simple tensors and need not factor as a single tensor. In finite dimensions, dimensions multiply. PhysProof’s particle sectors use completed symmetric or exterior powers; these constructions do not alone establish an interacting quantum field theory.</p>
<!--P:hilbert-tensor-product--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Pairing one basis choice from each factor gives a basis for the finite-dimensional joint space. Superpositions of such pairs include states that cannot be written as one product.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/TensorProduct.lean" target="_blank" rel="noopener">TensorProduct.lean</a>, <code>PhysProof/Mathlib/HilbertTensorProduct.lean</code>, <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Mathlib/HilbertTensorProduct.lean; source changed: PhysProof/Physics/QFT/FreeField/FockSpace.lean

## Symmetric vs antisymmetric (bosons/fermions) {#symmetric-antisymmetric}

<p class="entry-definition">In a complex tensor power, <strong>symmetric</strong> tensors are invariant under permutations of the factors, while <strong>antisymmetric</strong> tensors acquire the permutation’s sign. The corresponding completed sectors describe the usual bosonic and fermionic Fock constructions.</p>
<p class="entry-scope">Over the complex numbers, antisymmetry makes a tensor with two identical one-particle factors zero. This gives Pauli exclusion within that fermionic-state construction; choosing the correct particle statistics is an additional physical input. The project implements algebraic symmetric powers as quotients and fermionic powers through the exterior algebra before completion.</p>
<!--P:symmetric-antisymmetric--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Swapping two labels leaves a symmetric tensor unchanged and negates an antisymmetric tensor. If two factors were identical, the swap would also leave the tensor unchanged, so antisymmetry forces it to vanish.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/TensorPower/Symmetric.lean" target="_blank" rel="noopener">Symmetric.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/ExteriorPower/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/FreeField/FockSpace.lean

## Completion (of a normed space) {#metric-completion}

<p class="entry-definition">The <strong>completion</strong> of a metric space is a complete metric space containing a dense isometric copy of the original space. It is unique up to the isometry compatible with that copy. Every Cauchy sequence in the original space then has a limit in the completion.</p>
<p class="entry-scope">For a pseudometric or general uniform space, the canonical map may identify points that the original uniformity does not separate. Completing an inner-product space preserves its structure and gives a Hilbert space; completing an operator graph is a different construction with a closability requirement.</p>
<!--P:metric-completion--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Completion adds destinations for Cauchy approximations without changing distances between existing points. It does not make an arbitrary divergent sequence converge.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/UniformSpace/Completion.lean" target="_blank" rel="noopener">Completion.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/MetricSpace/Completion.lean" target="_blank" rel="noopener">Completion.lean</a>, <code>PhysProof/Mathlib/HilbertTensorProduct.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Mathlib/HilbertTensorProduct.lean

## Operator exponential / Taylor series {#operator-exponential}

<p class="entry-definition">For a bounded operator $A$ on a real or complex Banach space, the <strong>operator exponential</strong> is the operator-norm convergent series $\exp(A)=\sum_{n=0}^{\infty}A^n/n!$. For an unbounded self-adjoint $H$, spectral calculus defines $\exp(itH)$ for real $t$.</p>
<p class="entry-scope">The unbounded construction is not a power series converging on every vector. Analytic vectors allow a local series construction with explicit iterated-domain and summability hypotheses. A strongly continuous unitary group need not be differentiable on every vector.</p>
<!--P:operator-exponential--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">For a bounded generator, successive powers give increasingly small factorial-weighted corrections. Unbounded generators require a separate spectral or domain-controlled construction.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/Normed/Algebra/Exponential.lean" target="_blank" rel="noopener">Exponential.lean</a>, <code>PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean; source changed: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean

## Power series / radius of convergence {#power-series}

<p class="entry-definition">A <strong>power series</strong> is an expression $\sum_{n=0}^{\infty}a_n(z-z_0)^n$. For scalar real or complex coefficients it converges absolutely inside its radius of convergence and diverges outside; behavior at boundary points must be checked separately.</p>
<p class="entry-scope">A formal power series is algebraic data and need not converge anywhere except its center. For operator applications, the coefficients’ space and topology matter. An analytic vector additionally requires that every operator iterate exists and the factorial-weighted norm series is summable at some positive radius.</p>
<!--P:power-series--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">It is an infinite polynomial whose useful domain depends on convergence. The boundary is not one uniform verdict: different boundary points can behave differently.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/Analytic/ConvergenceRadius.lean" target="_blank" rel="noopener">ConvergenceRadius.lean</a>, <code>PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean

## Analytic continuation {#analytic-continuation}

<p class="entry-definition"><strong>Analytic continuation</strong> extends a holomorphic function to a larger domain while agreeing with it where both are defined. In one complex variable, the identity theorem gives uniqueness on a connected domain if two holomorphic functions agree on a set with an accumulation point inside that domain.</p>
<p class="entry-scope">The uniqueness theorem does not guarantee existence of an extension to any proposed larger domain. A singularity or incompatible continuation around a loop can prevent a global single-valued extension; local agreement must not be treated as a global existence proof.</p>
<!--P:analytic-continuation--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Overlapping analytic descriptions must agree where the identity theorem applies. That matching rule can connect patches, but it does not manufacture a missing patch across a singularity.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/Analytic/IsolatedZeros.lean" target="_blank" rel="noopener">IsolatedZeros.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/Analytic/Uniqueness.lean" target="_blank" rel="noopener">Uniqueness.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Logarithm (bits vs nats) {#logarithm}

<p class="entry-definition">For positive real $x$ and base $b&gt;0$ with $b\ne1$, the <strong>logarithm</strong> $\log_b x$ is the exponent satisfying $b^{\log_b x}=x$. Natural logarithms use base $e$; base-two logarithms measure information in bits rather than nats, with $\log_2 x=\ln x/\ln2$.</p>
<p class="entry-scope">The product law requires its domain conditions. Mathlib extends Real.log to zero and negative arguments by a convention: log 0 = 0 and log x = log |x| for negative x. These totalized values do not make zero or negative numbers ordinary real exponential outputs.</p>
<!--P:logarithm--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Logarithms turn multiplicative scales into additive ones. Changing the base changes the scale, not the underlying amount being compared.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/SpecialFunctions/Log/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/SpecialFunctions/Log/Base.lean" target="_blank" rel="noopener">Base.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Probability distribution / expectation {#probability-expectation}

<p class="entry-definition">A <strong>probability measure</strong> has total mass one. For an integrable real-valued random variable $X$, its <strong>expectation</strong> is the integral $\mathbb E[X]=\int X\,d\mu$; in a discrete model this is the probability-weighted sum of its values.</p>
<p class="entry-scope">A finite signed expectation requires integrability; some nonnegative variables instead have an extended expectation equal to infinity. Mathlib’s Bochner integral is totalized to zero when integrability fails, so the expression alone does not certify a meaningful finite expectation. A subprobability law requires explicit normalization before being called a probability measure.</p>
<!--P:probability-expectation--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A weighted average combines outcomes with their probabilities. Total probability and integrability are separate checks; neither follows from merely writing an integral.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/MeasureTheory/Measure/Typeclasses/Probability.lean" target="_blank" rel="noopener">Probability.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/MeasureTheory/Integral/Bochner/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Correlation / two-point function {#correlation}

<p class="entry-definition">For real random variables with finite second moments, <strong>covariance</strong> is $\operatorname{Cov}(X,Y)=\mathbb E[(X-\mathbb EX)(Y-\mathbb EY)]=\mathbb E[XY]-\mathbb EX\,\mathbb EY$. Pearson correlation divides this by the two standard deviations, when both are nonzero.</p>
<p class="entry-scope">A raw two-point function or connected two-point function is not automatically a normalized correlation coefficient. In a quantum setting the observable ordering and state must also be specified; the classical real-valued covariance formula alone does not settle those conventions.</p>
<!--P:correlation--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Covariance measures how centered values vary together. Dividing by their separate scales makes the Pearson coefficient dimensionless, but the division is unavailable for a constant variable.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Probability/Moments/Covariance.lean" target="_blank" rel="noopener">Covariance.lean</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/WilsonCovarianceComparison.lean

## Borel set / $\sigma$-algebra {#borel-sigma-algebra}

<p class="entry-definition">The <strong>Borel σ-algebra</strong> of a topological space is the smallest σ-algebra containing its open sets. It is closed under complements and countable unions and specifies the measurable sets of a Borel measure.</p>
<p class="entry-scope">A Borel measure need not be defined only on Borel sets: it can be extended or completed. Continuous functional calculus uses continuous functions, while Borel functional calculus uses measurable functions; unbounded functions additionally require an operator domain.</p>
<!--P:borel-sigma-algebra--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Start with open regions and close the collection under countable set operations. This supplies a collection of measurable regions, not a claim that every subset is measurable.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/MeasureTheory/Constructions/BorelSpace/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <code>PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean

## Measure / integration {#measure-theory}

<p class="entry-definition">A <strong>measure</strong> assigns each measurable set a value in $[0,\infty]$, assigns zero to the empty set, and is countably additive on pairwise disjoint measurable sets. A σ-algebra specifies which sets satisfy the measurable-set rules; integration uses their measured sizes.</p>
<p class="entry-scope">Infinite measure is allowed. In Mathlib a Measure also carries a canonical outer-measure extension to all sets, but countable additivity is asserted for measurable sets. Probability adds the separate requirement that total mass equal one.</p>
<!--P:measure-theory--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A measure is a consistent way to assign size. Disjoint measurable pieces add up even in a countable collection; arbitrary overlapping pieces cannot simply be added.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/MeasureTheory/Measure/MeasureSpaceDef.lean" target="_blank" rel="noopener">MeasureSpaceDef.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/MeasureTheory/Measure/Typeclasses/Probability.lean" target="_blank" rel="noopener">Probability.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Characteristic function (of a measure) {#characteristic-function}

<p class="entry-definition">The <strong>characteristic function</strong> of a probability measure on a real inner-product space is $\varphi(\xi)=\int e^{i\langle x,\xi\rangle}\,d\mu(x)$. For a Gaussian with mean $m$ and covariance $C$, it has the form $\exp(i\langle\xi,m\rangle-\langle\xi,C\xi\rangle/2)$.</p>
<p class="entry-scope">PhysProof’s GaussianCharFunctionHolds records this identity. Its inspected unconditional existence theorem is finite-dimensional and assumes a symmetric positive-semidefinite covariance. This does not establish an arbitrary infinite-dimensional free-field measure or an interacting path integral.</p>
<!--P:characteristic-function--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Instead of a histogram, average a rotating unit complex number at each frequency. A Gaussian makes this average an exponential with mean-dependent phase and covariance-dependent decay.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/MeasureTheory/Measure/CharacteristicFunction/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <code>PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean

## Polarization identity {#polarization-identity}

<p class="entry-definition">The <strong>polarization identity</strong> recovers an inner product from its induced norm. With the conjugate-linear-first complex convention, $\langle x,y\rangle=(\|x+y\|^2-\|x-y\|^2+i\|x-iy\|^2-i\|x+iy\|^2)/4$.</p>
<p class="entry-scope">The signs depend on the inner-product convention. The identity uses a norm induced by an inner product, not an arbitrary norm. PhysProof applies it to orthogonal projections to recover off-diagonal pairings from four diagonal spectral measurements.</p>
<!--P:polarization-identity--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Lengths of four suitable combinations contain the missing cross-term and phase information. A single pair of lengths would not supply the full complex inner product.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <code>PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean

## Sesquilinear form {#sesquilinear-form}

<p class="entry-definition">A <strong>sesquilinear form</strong> on a complex vector space is additive in each argument, conjugate-linear in one argument and linear in the other. This project uses the conjugate-linear-first convention. For example, $B(x,y)=\langle x,Ty\rangle$ is such a form when $T$ is complex-linear.</p>
<p class="entry-scope">A sesquilinear form need not be Hermitian or positive. In the inspected PVMIntegration interface, sesquilinearFormOfBounded requires both a bounded function and an explicit convergence hypothesis; boundedness alone is not the supplied proof of that convergence.</p>
<!--P:sesquilinear-form--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Scaling the first input scales the answer by the conjugated scalar, while scaling the second uses the scalar itself. Symmetry and positivity are extra properties, not part of sesquilinearity.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>, <code>PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean

## Riesz representation theorem {#riesz-representation}

<p class="entry-definition">The <strong>Hilbert-space Riesz representation theorem</strong> says that every continuous linear functional $\varphi$ has a unique representing vector $v$ with $\varphi(x)=\langle v,x\rangle$ and $\|\varphi\|=\|v\|$, using the conjugate-linear-first convention.</p>
<p class="entry-scope">The Hilbert space must be complete and the functional continuous. Over the complex numbers the correspondence from representing vectors to linear functionals is conjugate-linear. This theorem is distinct from the Riesz–Markov representation theorem that represents suitable functionals by measures.</p>
<!--P:riesz-representation--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A bounded scalar reading of a Hilbert-space vector can be made by pairing it with one uniquely determined vector. Riesz representation does not prove boundedness of a proposed reading for you.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/InnerProductSpace/Dual.lean" target="_blank" rel="noopener">Dual.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Distribution (generalized function) {#distribution}

<p class="entry-definition">A <strong>distribution</strong> on an open Euclidean set is a continuous linear functional on its smooth compactly supported test functions, with the test-function topology. A tempered distribution instead acts continuously on Schwartz test functions, which decay rapidly with all derivatives.</p>
<p class="entry-scope">The test-function space and topology are part of the definition. PhysProof has both real-valued Schwartz duals and a real-linear complex-valued variant; the latter must not be described as complex-linear on complex tests without the corresponding bridge. General distributions need not be tempered or ordinary pointwise functions.</p>
<!--P:distribution--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Probe a generalized function with a smooth test function and receive a scalar response. This describes objects such as point evaluation without treating them as ordinary functions with finite pointwise values.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/Distribution/Distribution.lean" target="_blank" rel="noopener">Distribution.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/Distribution/TestFunction.lean" target="_blank" rel="noopener">TestFunction.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Analysis/Distribution/TemperedDistribution.lean" target="_blank" rel="noopener">TemperedDistribution.lean</a>, <code>PhysProof/Analysis/Distribution/TemperedDistribution.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/Distribution/TemperedDistribution.lean

## Group {#group}

<p class="entry-definition">A <strong>group</strong> is a set with an associative binary operation, an identity element and an inverse for every element. Commutativity is an additional property, defining an abelian group.</p>
<p class="entry-scope">Topology, smoothness, compactness and simplicity are separate conditions. A group action represents transformations of another object; it need not identify every group element with a distinct transformation unless the action is faithful.</p>
<!--P:group--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Symmetry operations can be composed, doing nothing is available, and every operation can be undone. The order can matter, as it does for rotations about different axes.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Algebra/Group/Defs.lean" target="_blank" rel="noopener">Defs.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Lie group / Lie algebra {#lie-group-algebra}

<p class="entry-definition">A <strong>Lie group</strong> is a smooth manifold with smooth group multiplication and inversion. For a finite-dimensional real Lie group, its <strong>Lie algebra</strong> can be identified with the tangent space at the identity, equipped with the bracket induced by left-invariant vector fields.</p>
<p class="entry-scope">The Lie algebra describes infinitesimal structure; it does not by itself determine a group’s global topology. PhysProof’s SU2Irreps uses twice-spin natural-number labels; its equivariant Clebsch–Gordan isomorphism is built by a theorem rather than assumed by an axiom, from $SU(2)$ matrices acting on homogeneous polynomials, without constructing an $\mathfrak{su}(2)$ Lie-algebra action.</p>
<!--P:lie-group-algebra--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A group describes finite symmetry motions; its Lie algebra describes their infinitesimal directions and how those directions fail to commute. Locally similar motion rules can belong to globally different groups.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Geometry/Manifold/Algebra/LieGroup.lean" target="_blank" rel="noopener">LieGroup.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Geometry/Manifold/Algebra/LeftInvariantDerivation.lean" target="_blank" rel="noopener">LeftInvariantDerivation.lean</a>, <code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code> with the <code>SU2Polynomial*.lean</code> construction chain.</p>


Source reviewed 2026-11-16 at revision d1e7780fc262 · Direct inspection, at the recorded revision, of the local definitions, theorem statements, docstrings and assert_pure_kernel guards cited in the per-entry evidence, plus single-file Lean elaboration of AnomalyCancellation.lean and SU2Irreps.lean against the main build at that revision, with their #print axioms output recorded in the package receipt. Only sentences that the local sources contradict were rewritten, and the reference line names the files read. External citations support the unchanged general definition and are carried forward from the 2026-10-11 review without re-fetching. No physical validation or axiom census beyond the printed declarations is claimed.

## Representation / irreducible representation {#representation-theory}

<p class="entry-definition">A <strong>representation</strong> of a group on a vector space assigns each group element an invertible linear map, respecting composition and identity. It is <strong>irreducible</strong> when the space is nonzero and has no proper nonzero invariant subspace.</p>
<p class="entry-scope">Decomposition into irreducible pieces requires hypotheses. Finite-dimensional unitary representations admit invariant orthogonal complements; continuous finite-dimensional complex representations of compact groups can be made unitary by averaging. Neither statement applies to arbitrary representations without its conditions.</p>
<!--P:representation-theory--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Representations describe how abstract symmetries act on concrete vector coordinates. An irreducible piece has no smaller nonzero subspace that all the symmetries preserve.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/RepresentationTheory/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/RepresentationTheory/Irreducible.lean" target="_blank" rel="noopener">Irreducible.lean</a>, <a href="https://ocw.mit.edu/courses/18-757-representations-of-lie-groups-fall-2023/mit18_757_f23_lec_full.pdf" target="_blank" rel="noopener">mit18_757_f23_lec_full.pdf</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Compact simple Lie group {#compact-simple-lie-group}

<p class="entry-definition">A <strong>compact simple Lie group</strong>, in the convention used here, is a compact connected Lie group whose Lie algebra is nonabelian and simple. A finite central subgroup is allowed; “simple” here does not mean simple as an abstract group.</p>
<p class="entry-scope">Groups with the same simple Lie algebra can differ by finite central quotients, so a Lie-algebra classification alone is not a list of unique global groups. PhysProof’s HasDynkinType currently does not refer to G in its defining body: its declared classification axiom asserts an abstract root-system existence condition, not a classification tied to the input group.</p>
<!--P:compact-simple-lie-group--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The Lie algebra identifies a family of local symmetry rules, while central quotients change global identifications. The project’s current root-system label still needs a mathematical link back to the particular group.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://ocw.mit.edu/courses/18-755-lie-groups-and-lie-algebras-ii-spring-2024/mit18_755_s24_lec17.pdf" target="_blank" rel="noopener">mit18_755_s24_lec17.pdf</a>, <code>PhysProof/Algebra/LieGroup/CompactSimple.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Algebra/LieGroup/CompactSimple.lean

## Killing form {#killing-form}

<p class="entry-definition">The <strong>Killing form</strong> of a finite-dimensional Lie algebra is $K(X,Y)=\operatorname{tr}(\operatorname{ad}_X\circ\operatorname{ad}_Y)$. Over characteristic zero it is nondegenerate exactly for semisimple Lie algebras. For a compact semisimple real Lie algebra it is negative definite.</p>
<p class="entry-scope">Compactness without semisimplicity gives a negative semidefinite form whose kernel is the Lie-algebra center. Coordinate values depend on the basis and normalization: PhysProof’s inspected Gell-Mann basis gives different diagonal values for its two displayed Cartan directions.</p>
<!--P:killing-form--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The form measures how two infinitesimal symmetries act through commutators on the whole algebra. Central directions act trivially in this representation and are therefore invisible to it.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Algebra/Lie/TraceForm.lean" target="_blank" rel="noopener">TraceForm.lean</a>, <a href="https://jde27.uk/lgla/45_killing_2.html" target="_blank" rel="noopener">45_killing_2.html</a>, <code>PhysProof/Geometry/FiberBundle/KillingForm.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Geometry/FiberBundle/KillingForm.lean

## Manifold {#manifold}

<p class="entry-definition">Under the usual finite-dimensional convention, a <strong>topological manifold</strong> is a Hausdorff, second-countable space locally homeomorphic to Euclidean space of a fixed dimension. A <strong>smooth manifold</strong> additionally has compatible charts whose transition maps are smooth.</p>
<p class="entry-scope">A differentiable structure is additional data; a metric, orientation and connection are further structures. Mathlib’s ChartedSpace is more general than this convention and does not itself bundle all these hypotheses; its IsManifold predicate controls regularity of chart changes.</p>
<!--P:manifold--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A curved surface can look like a flat coordinate patch nearby. Compatible overlaps connect those patches, while a metric separately tells you how to measure lengths.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Geometry/Manifold/ChartedSpace.lean" target="_blank" rel="noopener">ChartedSpace.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Geometry/Manifold/IsManifold/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Principal G-bundle {#principal-bundle}

<p class="entry-definition">A <strong>principal $G$-bundle</strong> is a locally trivial bundle whose fibers carry a free transitive $G$-action, with trivializations compatible with that action. The usual geometric convention uses a right action; equivalent left-action conventions are also possible.</p>
<p class="entry-scope">PhysProof’s PrincipalBundle stores a continuous surjective projection, a continuous free transitive left action on fibers and continuous division. Local trivializations are not fields of that core structure, and its LocalSection record does not itself assert continuity. The richer LocallyTrivialPrincipalBundle in LocalTriviality.lean separately supplies an open cover and continuous equivariant charts. Smooth structure and connection data require additional hypotheses; a gauge potential is a local representation of a connection, not the bundle itself.</p>
<!--P:principal-bundle--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Each fiber resembles the group but has no preferred identity until a local section chooses one. Stitching these local choices together requires the local triviality and regularity conditions, not merely a collection of group-shaped fibers.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Geometry/FiberBundle/PrincipalBundle.lean</code>, <code>PhysProof/Geometry/FiberBundle/LocalTriviality.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Geometry/FiberBundle/PrincipalBundle.lean; source changed: PhysProof/Geometry/FiberBundle/LocalTriviality.lean

## Hodge star operator {#hodge-star}

<p class="entry-definition">The <strong>Hodge star</strong> uses an orientation and nondegenerate metric to send degree-$k$ exterior forms in dimension $n$ to degree $n-k$. For positive-definite metric its square on degree-$k$ forms is $(-1)^{k(n-k)}$; if the metric has $q$ negative directions, the exponent gains $q$.</p>
<p class="entry-scope">PhysProof’s inspected implementation uses a chosen orthonormal basis in a real inner-product space and ignores its volume argument. Its displayed square theorem is stated on exterior-basis elements. It does not implement arbitrary supplied orientations or a Lorentzian metric merely because those words occur in surrounding discussion.</p>
<!--P:hodge-star--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The star replaces a basis set of directions by its complementary directions, with signs fixed by orientation and metric. Repeating the replacement can introduce a sign rather than always returning the original form.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://math.stanford.edu/~conrad/diffgeomPage/handouts/star.pdf" target="_blank" rel="noopener">star.pdf</a>, <code>PhysProof/Geometry/Riemannian/HodgeStar.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Geometry/Riemannian/HodgeStar.lean

## Simplicial complex / triangulation {#simplicial-complex}

<p class="entry-definition">A <strong>simplicial complex</strong> consists of simplices organized so that every face is included and intersections follow the face structure. Abstractly it is a family of finite vertex subsets closed under taking faces; its geometric realization glues the corresponding geometric simplices.</p>
<p class="entry-scope">A triangulation is a homeomorphism from the target space to such a realization. Smooth manifolds admit triangulations, but some topological manifolds do not. PhysProof’s inspected SimplicialMesh stores vertices, a simplex count and edge-length data; it does not yet store simplex incidence, so that record alone is not a full simplicial complex.</p>
<!--P:simplicial-complex--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Vertices, edges and filled triangles fit together with all their faces accounted for. Merely knowing how many triangles exist and the distances between vertices does not specify which triangles are present.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://web.stanford.edu/~cm5/Gokova.pdf" target="_blank" rel="noopener">Gokova.pdf</a>, <code>PhysProof/Foundations/Pregeometry/ReggeCalculus.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Pregeometry/ReggeCalculus.lean

## Order interval (causal interval) {#causal-interval}

<p class="entry-definition">In a locally finite partially ordered set, the <strong>causal interval</strong> from $x$ to $y$ is $\{z:x\le z\le y\}$. PhysProof represents this finite set by Finset.Icc and defines its causalVolume as its cardinality.</p>
<p class="entry-scope">Endpoints are included when comparable. Interpreting the count as spacetime volume requires additional embedding, density and continuum-approximation assumptions; it is not established merely by defining a finite interval.</p>
<!--P:causal-interval--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Count all events between the two endpoints in the order, including the endpoints. Calling this count a geometric volume is a proposed physical interpretation with additional conditions.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/CausalSet.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Partial order / poset {#partial-order}

<p class="entry-definition">A <strong>partial order</strong> is a relation $\le$ that is reflexive, transitive and antisymmetric: $a\le b$ and $b\le a$ imply $a=b$. Unlike a total order, it need not compare every pair.</p>
<p class="entry-scope">Reachability including the zero-length path is a preorder on any directed graph; it is a partial order only when directed cycles between distinct vertices are excluded, or after quotienting mutual reachability.</p>
<!--P:partial-order--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">“Is an ancestor of, or is the same person as” illustrates a partial order when ancestry has no cycles. Two unrelated people need not be comparable.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Order/Defs/PartialOrder.lean" target="_blank" rel="noopener">PartialOrder.lean</a>, <code>PhysProof/Foundations/Metatheory/SheafOfSorries.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Metatheory/SheafOfSorries.lean

## Interval / open / closed / closure {#interval-topology}

<p class="entry-definition">A <strong>topology</strong> specifies open sets containing the whole space and closed under arbitrary unions and finite intersections. A set is closed when its complement is open. On the real line, $(a,b)$ excludes its endpoints while $[a,b]$ includes them.</p>
<p class="entry-scope">The empty set is open as the empty union. A set may be both open and closed, or neither; endpoint notation for real intervals should not be confused with a general definition of openness in every space.</p>
<!--P:interval-topology--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Open intervals describe neighborhoods without their endpoints; closed intervals retain those endpoints. In more general spaces the topology, rather than a drawing of a boundary, decides which sets are open.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/Defs/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Category / functor {#category-functor}

<p class="entry-definition">A <strong>category</strong> has objects, morphisms between them, identity morphisms and associative composition. A <strong>functor</strong> maps objects and morphisms between categories while preserving identities and composition.</p>
<p class="entry-scope">A presheaf on a space is a contravariant functor on its open sets: sections restrict from larger opens to smaller ones. A sheaf additionally satisfies unique gluing of compatible local sections; being a functor alone does not supply that condition.</p>
<!--P:category-functor--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A functor translates objects and arrows while keeping the rules for following arrows intact. A sheaf adds a separate local-to-global consistency rule.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/CategoryTheory/Category/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/CategoryTheory/Functor/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/Sheaves/Sheaf.lean" target="_blank" rel="noopener">Sheaf.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Sheaf / cohomology {#sheaf-cohomology}

<p class="entry-definition">A <strong>sheaf</strong> assigns local data and restriction maps with unique gluing for compatible sections on an open cover. For a sheaf $\mathcal F$ of abelian groups, <strong>sheaf cohomology</strong> $H^i(X,\mathcal F)$ is the right-derived functor of global sections; $H^0$ is the global-section group.</p>
<p class="entry-scope">Higher cohomology records obstructions associated with the global-section functor. It does not mean pairwise-compatible sections of a sheaf can fail to glue. PhysProof’s set-valued Čech construction and proof-bucket correspondences need their own coefficient and scope qualifications.</p>
<!--P:sheaf-cohomology--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Local choices can fail to be adjustable into a globally consistent choice; cohomology can record that obstruction. Once sections themselves already agree on all overlaps, the sheaf rule guarantees their gluing.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Topology/Sheaves/Sheaf.lean" target="_blank" rel="noopener">Sheaf.lean</a>, <a href="https://stacks.math.columbia.edu/tag/01FT" target="_blank" rel="noopener">01FT</a>, <code>PhysProof/Foundations/Metatheory/SheafOfSorries.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Metatheory/SheafOfSorries.lean

## Sheaf of sorries (H⁰ / H¹ / H²) {#sheaf-of-sorries}

<p class="entry-definition">The <strong>sheaf-of-sorries</strong> is PhysProof’s proposed description of proof-status assignments over a module dependency graph using restrictions and Čech-style gluing data. Its H0GlobalSections states overlap consistency and set-level gluing; H1CechBlocked and H2CechCornucopia define particular correspondences between nontrivial cocycles and proof-kind buckets.</p>
<p class="entry-scope">The inspected source proves H0 for arbitrary graph/classifier data and supplies particular nontrivial existential witnesses for the H1 and H2 correspondences. Those witnesses do not establish the correspondences for the live repository. Two falsifier directions remain opaque proposition schemas with sorry-bearing companions, retained with explicit scope warnings.</p>
<!--P:sheaf-of-sorries--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A map of local proof classifications can be checked for consistent overlap. Constructing one graph with an obstruction and a matching bucket shows that the pattern is possible, not that every project graph has that pattern.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Metatheory/SheafOfSorries.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Metatheory/SheafOfSorries.lean

## Module DAG / import-graph-as-space {#module-dag}

<p class="entry-definition">A <strong>module DAG</strong> is a directed acyclic graph whose vertices are modules and whose edges record direct imports. PhysProof’s ImportLE reverses import reachability: a dependency is below a module that imports it, including reflexive reachability.</p>
<p class="entry-scope">The local ModuleDAG record only forbids direct self-imports; it does not itself rule out longer cycles or constrain edges to the listed vertices. Valid Lean builds reject cyclic import chains, but that external guarantee is additional to this abstract record. ImportLE is therefore a preorder without further hypotheses.</p>
<!--P:module-dag--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Draw an arrow from an importing file to a dependency. Following arrows finds dependencies; the reflexive ordering also counts each module as reaching itself.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Metatheory/SheafOfSorries.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Metatheory/SheafOfSorries.lean

## Gödel / Löb diagonalisation {#diagonalisation-self-reference}

<p class="entry-definition">A <strong>diagonal argument</strong> constructs an object by examining each proposed object at its own index. For example, for $f:A\to\mathcal P(A)$, the set $D=\{a:a\notin f(a)\}$ differs from $f(a)$ at $a$ for every $a$, so $f$ cannot be surjective.</p>
<p class="entry-scope">This logical use of diagonalisation differs from diagonalising a matrix. Self-reference and fixed-point constructions require an appropriate encoding and hypotheses; a common diagonal pattern does not make all incompleteness or computability theorems the same statement.</p>
<!--P:diagonalisation-self-reference--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A proposed complete list of sets misses the set that reverses the membership decision at each set’s own index. Program fixed points instead use an encoding that allows behavior to refer to its own code.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Logic/Function/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Computability/PartrecCode.lean" target="_blank" rel="noopener">PartrecCode.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Lawvere fixed-point theorem {#lawvere-fixed-point}

<p class="entry-definition"><strong>Lawvere’s fixed-point theorem</strong> says that in a cartesian closed category, a weakly point-surjective map $A\to B^A$ makes every endomorphism of $B$ have a fixed point. For sets, a surjection $f:A\to(A\to B)$ implies that every $g:B\to B$ has some $b$ with $g(b)=b$.</p>
<p class="entry-scope">Weak point-surjectivity is a precise categorical condition on global points and represented maps; it is not automatic from the existence of an evaluation operation. Applying the theorem to syntax or programs needs an encoding that satisfies its hypotheses.</p>
<!--P:lawvere-fixed-point--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Represent the function that applies g to the diagonal value f(a)(a), then evaluate its representing index at itself. That diagonal value is the fixed point.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://tac.mta.ca/tac/reprints/articles/15/tr15.pdf" target="_blank" rel="noopener">tr15.pdf</a>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Logic/Function/Basic.lean" target="_blank" rel="noopener">Basic.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Kleene's Second Recursion Theorem {#kleene-second-recursion}

<p class="entry-definition"><strong>Kleene’s second recursion theorem</strong> supplies a program that behaves like a partial computable procedure given that program’s own code. In the related fixed-point formulation, every total computable transformation $F$ of program codes has a code $e$ with the same partial-function behavior as $F(e)$.</p>
<p class="entry-scope">The fixed point is behavioral, not literal code equality; a different transformation may require a different code. Mathlib proves these statements for its partial-recursive code model. PhysProof’s awareness instance instead uses a behaviorally constant stub interpreter, so its short proof does not establish the intended rich-interpreter bridge.</p>
<!--P:kleene-second-recursion--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">For each computable code-editing rule there is a program whose behavior survives that particular edit. This does not supply one program immune to every possible edit.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/Computability/PartrecCode.lean" target="_blank" rel="noopener">PartrecCode.lean</a>, <code>PhysProof/Foundations/Awareness/FixedPoint.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Martin-Löf randomness {#martin-lof-randomness}

<p class="entry-definition">An infinite binary sequence is <strong>Martin-Löf random</strong> for fair-coin measure when it avoids every effectively null test: every uniformly computably enumerable sequence of open sets $U_n$ with measure at most $2^{-n}$ has some level that does not contain the sequence.</p>
<p class="entry-scope">PhysProof’s MLTest lacks effective openness and makes MLRandom false for every sequence via singleton tests. EffectiveMLTest adds a bounded program-index condition on prefixes; it does not encode standard effective openness. Its name alone therefore does not establish equivalence with the standard mathematical notion.</p>
<!--P:martin-lof-randomness--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A random sequence escapes every uniformly algorithmically generated shrinking exceptional set. Allowing a tailor-made singleton test for every sequence would reject all sequences and destroy this distinction.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://www.lirmm.fr/~ashen/uppsala-notes.pdf" target="_blank" rel="noopener">uppsala-notes.pdf</a>, <code>PhysProof/Foundations/Probability/MartinLofRandomness.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Probability/MartinLofRandomness.lean

## Schnorr's theorem (randomness = incompressibility) {#schnorr-theorem}

<p class="entry-definition">The <strong>Levin–Schnorr characterization</strong> says that an infinite binary sequence is Martin-Löf random for fair-coin measure exactly when there is a constant $c$ such that each length-$n$ prefix has prefix-free Kolmogorov complexity at least $n-c$, using an optimal prefix-free description machine.</p>
<p class="entry-scope">This uses shortest description length, not the smallest natural-number program index. PhysProof’s K_bits currently uses the latter; its incompressible_implies_effective_random proves an implication for its restricted coded-test model. That statement is not the full standard Levin–Schnorr equivalence.</p>
<!--P:schnorr-theorem--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Standard randomness means no prefix can be compressed by an unbounded number of bits. The constant may depend on the sequence and chosen optimal machine, but not on prefix length.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://www.lirmm.fr/~ashen/uppsala-notes.pdf" target="_blank" rel="noopener">uppsala-notes.pdf</a>, <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean</code>, <code>PhysProof/Foundations/Probability/MartinLofRandomness.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean; source changed: PhysProof/Foundations/Probability/MartinLofRandomness.lean

## Weyl eigenvalue continuity (perturbation) {#weyl-eigenvalue-continuity}

<p class="entry-definition"><strong>Weyl’s eigenvalue perturbation bound</strong> says that corresponding ordered eigenvalues of same-size Hermitian matrices change by at most the operator norm of the matrix perturbation: $|\lambda_k(A)-\lambda_k(B)|\le\|A-B\|_{\mathrm{op}}$. This implies their continuity.</p>
<p class="entry-scope">PhysProof’s inspected theorem proves the real symmetric case using the Euclidean operator norm. Its neural approximation theorem is existential and uniform on a fixed entry-bounded finite-dimensional matrix cube. It does not certify an arbitrary trained network, an unbounded matrix family or an infinite-volume mass gap.</p>
<!--P:weyl-eigenvalue-continuity--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A small operator-norm change cannot move an ordered eigenvalue far. Approximating these continuous finite-matrix values on a bounded domain is a separate approximation statement.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean

## Critical line {#critical-line}

<p class="entry-definition">The <strong>critical line</strong> for the Riemann zeta function is $\operatorname{Re}(s)=1/2$. The Riemann hypothesis asserts that all nontrivial zeros lie on this line.</p>
<p class="entry-scope">Assigning real eigenvalues equal to the imaginary parts of zeros does not prove their real parts equal 1/2. PhysProof explicitly proves its stronger Berry–Keating existence property equivalent to the Riemann hypothesis and retains riemann_hypothesis_axiom as an assumption.</p>
<!--P:critical-line--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The conjecture puts every nontrivial zero on one vertical line. Knowing a point’s height is a real number does not locate its horizontal coordinate.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/NumberTheory/LSeries/RiemannZeta.lean" target="_blank" rel="noopener">RiemannZeta.lean</a>, <code>PhysProof/Targets/RiemannHypothesis.lean</code>.</p>


Source reviewed 2026-10-12 at revision 78bee2df6ca5 · Individual local-source renewal after comparing exact historical and current bytes, cited declarations, definition and visible scope. External evidence retains its original revision/access provenance; no external refresh, Lean compilation, axiom census or physical validation was performed.

## Nontrivial zeta zero {#nontrivial-zero}

<p class="entry-definition">A <strong>nontrivial zeta zero</strong> is a zero of the Riemann zeta function other than its negative-even-integer trivial zeros. PhysProof packages such a zero inside the critical strip as a complex value with proofs that $0&lt;\operatorname{Re}(s)&lt;1$ and $\zeta(s)=0$.</p>
<p class="entry-scope">The record is a value together with required proofs; its declaration does not construct a zero. The project relates universal critical-line placement of these records to Mathlib’s RiemannHypothesis and separately assumes that hypothesis in a named axiom.</p>
<!--P:nontrivial-zero--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A record describing a zero is like a form that requires both coordinates and evidence of being a zero. Defining the form is not the same as filling it with a certified value.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/RiemannHypothesis.lean</code>, <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/NumberTheory/LSeries/RiemannZeta.lean" target="_blank" rel="noopener">RiemannZeta.lean</a>.</p>


Source reviewed 2026-10-12 at revision 78bee2df6ca5 · Individual local-source renewal after comparing exact historical and current bytes, cited declarations, definition and visible scope. External evidence retains its original revision/access provenance; no external refresh, Lean compilation, axiom census or physical validation was performed.

## Riemann zeta function {#riemann-zeta}

<p class="entry-definition">The <strong>Riemann zeta function</strong> is given by $\zeta(s)=\sum_{n=1}^{\infty}n^{-s}$ for $\operatorname{Re}(s)&gt;1$ and extends meromorphically to the complex plane, with a simple pole of residue 1 at $s=1$.</p>
<p class="entry-scope">The Dirichlet series formula requires its convergence half-plane; analytic continuation supplies the values elsewhere. Lean’s total function assigns a value even at the pole for formal convenience, which is not a finite analytic value of the meromorphic function there.</p>
<!--P:riemann-zeta--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A convergent series first defines the function in one region. Analytic continuation extends the same function beyond that region, while the pole remains a genuine singularity.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/NumberTheory/LSeries/RiemannZeta.lean" target="_blank" rel="noopener">RiemannZeta.lean</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Hilbert-Pólya conjecture {#hilbert-polya}

<p class="entry-definition">The <strong>Hilbert–Pólya idea</strong> seeks a self-adjoint spectral construction whose connection to all nontrivial zeros of $\zeta$ would force them to have the form $1/2+i\lambda$, with $\lambda$ real.</p>
<p class="entry-scope">Simply putting the imaginary parts of zeros on a diagonal operator proves no critical-line statement: those parts are real regardless of the zeros’ real parts. PhysProof constructs such a weaker diagonal witness; the separate stronger critical-line property is explicitly equivalent to the Riemann hypothesis and remains assumed.</p>
<!--P:hilbert-polya--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">An operator whose eigenvalues list heights of points does not tell you whether the points share one horizontal coordinate. The missing link is precisely the spectral relation to the full zeros.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/RiemannHypothesis.lean</code>.</p>


Source reviewed 2026-10-12 at revision 78bee2df6ca5 · Individual local-source renewal after comparing exact historical and current bytes, cited declarations, definition and visible scope. External evidence retains its original revision/access provenance; no external refresh, Lean compilation, axiom census or physical validation was performed.

## Hurwitz zeta / residue theorem {#hurwitz-zeta-residue}

<p class="entry-definition">For $a&gt;0$ and $\operatorname{Re}(s)&gt;1$, the <strong>Hurwitz zeta function</strong> starts from $\zeta(s,a)=\sum_{n=0}^{\infty}(n+a)^{-s}$ and is continued meromorphically in $s$. A <strong>residue</strong> is the coefficient of $(z-z_0)^{-1}$ near an isolated singularity; residue theorems relate contour integrals to sums of these coefficients.</p>
<p class="entry-scope">These are separate constructions. The pinned Mathlib HurwitzZeta API uses a parameter modulo1 with its documented periodic convention, so arbitrary positive shifts require translation care. PhysProof’s inspected rectangle theorem requires meromorphicity, finitely many simple poles and no boundary poles; its normalized contour integral equals the residue sum.</p>
<!--P:hurwitz-zeta-residue--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A residue extracts the singular coefficient that contributes to a contour integral. A shifted zeta series is one possible analytic function to study, not something automatically supplied by defining rectangles.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/NumberTheory/LSeries/HurwitzZeta.lean" target="_blank" rel="noopener">HurwitzZeta.lean</a>, <code>PhysProof/Analysis/ComplexAnalysis/Residues/ResidueCalcOnRectangles.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/ComplexAnalysis/Residues/ResidueCalcOnRectangles.lean

## Quantum state / superposition / wavefunction {#quantum-state}

<p class="entry-definition">A <strong>pure quantum state</strong> in the Hilbert-space formulation is a ray, represented by a unit vector up to global phase. Finite-dimensional mixed states are positive trace-one density operators; normal mixed states in infinite dimensions use positive trace-class operators of trace one.</p>
<p class="entry-scope">PhysProof’s QuantumState stores a unit-vector representative, while its inspected DensityOperator record is finite-dimensional. Superposition coefficients have squared moduli summing to1 when the component vectors are orthonormal; nonorthogonal components add cross terms.</p>
<!--P:quantum-state--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Different overall phases represent the same pure state. A density operator also describes the statistics of a subsystem of an entangled state, so mixedness is not limited to ignorance about a classical choice.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code>, <code>PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean</code>, <a href="https://cs.uwaterloo.ca/~watrous/TQI/TQI.2.pdf" target="_blank" rel="noopener">TQI.2.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/HilbertSpaceQM.lean; source changed: PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean

## Observable / measurement postulate {#observable-measurement}

<p class="entry-definition">A projective quantum <strong>observable</strong> is described by a self-adjoint operator and its spectral projection measure $E$. For a normalized vector $\psi$, the Born probability of an outcome in a Borel set $S$ is $\langle\psi,E(S)\psi\rangle$.</p>
<p class="entry-scope">Continuous spectra need not consist of eigenvalues. A degenerate discrete outcome uses the full eigenspace projection. PhysProof’s HilbertSpaceQM Observable record is restricted to bounded operators; unbounded operators require their own domains. Generalized measurements use positive effects, and an instrument additionally specifies the resulting state.</p>
<!--P:observable-measurement--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The spectral projection selects the portion of the state associated with an outcome range. Probabilities alone do not specify how every possible measurement apparatus changes the state.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean</code>, <a href="https://cs.uwaterloo.ca/~watrous/TQI/TQI.2.pdf" target="_blank" rel="noopener">TQI.2.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/HilbertSpaceQM.lean; source changed: PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean

## Hamiltonian {#hamiltonian}

<p class="entry-definition">A quantum <strong>Hamiltonian</strong> represents energy and generates time evolution. A self-adjoint Hamiltonian $H$ defines the unitary group $U(t)=e^{-itH/\hbar}$ by spectral calculus, with the sign fixed by the Schrödinger convention.</p>
<p class="entry-scope">The spectrum may contain discrete and continuous parts. For an unbounded H, differentiating the evolution requires a state in its generator domain. Essential self-adjointness concerns uniqueness of a self-adjoint closure of an initial symmetric restriction; it is not an extra condition on an operator already self-adjoint.</p>
<!--P:hamiltonian--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The Hamiltonian determines how each spectral energy component accumulates phase over time. It need not admit a basis of ordinary energy eigenvectors.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Adjoint.lean; source changed: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean; source changed: PhysProof/Physics/Quantum/HilbertSpaceQM.lean

## Energy eigenstate / ground state / vacuum {#ground-state-vacuum}

<p class="entry-definition">A <strong>ground state</strong> is a normalized eigenstate attaining the bottom of a Hamiltonian’s spectrum, when such an eigenstate exists. In a positive-energy relativistic QFT, a <strong>vacuum</strong> is a distinguished invariant state, conventionally assigned zero energy.</p>
<p class="entry-scope">The spectral infimum need not be attained, and vacuum uniqueness is an additional condition. PhysProof’s WightmanTheory explicitly requires normalization, invariance, uniqueness up to scalar and a positive-energy spectral condition. The simpler isVacuumState predicate in HilbertSpaceQM only requires norm1 and HΩ=0; by itself it does not assert positivity or spectral minimality.</p>
<!--P:ground-state-vacuum--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A lowest point in the energy spectrum is not automatically an available state. The QFT vacuum comes with invariance and spectral assumptions beyond merely naming a zero-energy vector.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code>, <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/HilbertSpaceQM.lean; source changed: PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean

## Entanglement {#entanglement}

<p class="entry-definition">For a fixed bipartition, a pure state is <strong>entangled</strong> when it is not a product vector. In finite dimensions a mixed state is entangled when it is not a convex mixture of product density operators.</p>
<p class="entry-scope">Entanglement depends on the specified tensor-product split. In infinite dimensions the definition of separability requires an appropriate closure. Mixed-state entropy alone is not an entanglement measure, and entangled states need not violate a particular Bell test.</p>
<!--P:entanglement--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The joint state can contain correlations that cannot be reproduced by mixing independent quantum states of the two parts. Ordinary classical correlation alone does not establish entanglement.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://cs.uwaterloo.ca/~watrous/TQI/TQI.6.pdf" target="_blank" rel="noopener">TQI.6.pdf</a>, <code>PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean

## Quantum field / field theory {#quantum-field}

<p class="entry-definition">In the Wightman approach, a <strong>quantum field</strong> is an operator-valued distribution: smearing a field with a test function yields an operator on a common dense invariant domain. A relativistic theory adds covariance, locality, vacuum and spectral conditions.</p>
<p class="entry-scope">Individual point values need not be operators. PhysProof’s WightmanTheory stores smeared field maps on its common domain and separately states covariance, bosonic locality and the spectral condition. Its fieldMap field does not itself require linearity or continuity in the test function; these distributional requirements need separate justification. Defining this interface does not construct an interacting theory or establish the four-dimensional Yang–Mills mass gap.</p>
<!--P:quantum-field--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A field is probed over a smooth spacetime region rather than evaluated as a well-behaved operator at an exact point. The axioms specify how those probes fit together; a model must still realize them.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean

## Gauge theory / gauge symmetry {#gauge-theory}

<p class="entry-definition">A <strong>gauge theory</strong> describes fields using local choices of internal frame and transformations between those choices. A connection $A$ compares nearby fibers; in a matrix-valued convention its curvature is $F=dA+A\wedge A$.</p>
<p class="entry-scope">For the graded Lie bracket of forms the equivalent formula is F=dA+½[A,A]. The local YangMillsClassical field-strength implementation takes an explicit bracket parameter; its algebraic and differential identities require the stated bracket and smoothness hypotheses. Gauge symmetry alone supplies neither a quantum construction nor a mass gap.</p>
<!--P:gauge-theory--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Changing a local internal frame changes the coordinates used to describe a field. Curvature measures the mismatch in comparisons around a small loop; an action separately determines dynamics.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Classical/YangMillsClassical.lean</code>, <a href="https://math.stanford.edu/~ralph/fiber.pdf" target="_blank" rel="noopener">fiber.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Classical/YangMillsClassical.lean

## Path integral / action {#path-integral-action}

<p class="entry-definition">A <strong>path integral</strong> formally expresses a quantum transition amplitude as a sum over histories weighted by $e^{iS[q]/\hbar}$, where $S[q]$ is the action. Stationary-phase methods connect suitable semiclassical limits to stationary classical trajectories.</p>
<p class="entry-scope">A formal symbol for an integral is not a constructed measure. Wick rotation can relate suitable real-time and Euclidean theories, but does not automatically guarantee convergence, positivity or reconstruction. PhysProof’s inspected WickRotation compatibility is an opaque predicate supplied by a named axiom; it is not an explicit analytic-continuation identity.</p>
<!--P:path-integral-action--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Each history contributes an amplitude with an action-dependent phase. Nearby phases may reinforce near stationary histories, while others cancel; this is an approximation picture with hypotheses, not a guarantee that one classical path always wins.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://ocw.mit.edu/courses/8-321-quantum-theory-i-fall-2017/e7c103b8e7ee71a613da948682f9a123_MIT8_321F17_lec10.pdf" target="_blank" rel="noopener">e7c103b8e7ee71a613da948682f9a123_MIT8_321F17_lec10.pdf</a>, <code>PhysProof/Physics/QFT/Constructive/WickRotation.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/WickRotation.lean

## Lagrangian / action functional {#lagrangian}

<p class="entry-definition">A <strong>Lagrangian</strong> $L(q,\dot q,t)$ specifies an action functional $S[q]=\int L(q(t),\dot q(t),t)\,dt$. In common mechanical models it is kinetic minus potential energy. Stationary action means the first variation vanishes for the allowed variations.</p>
<p class="entry-scope">Stationarity is not necessarily a minimum. PhysProof’s inspected stationary-action equivalence concerns an autonomous scalar Lagrangian and a C² path, with C² regularity of L jointly in position and velocity and variations vanishing at both endpoints.</p>
<!--P:lagrangian--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The action assigns a number to an entire candidate trajectory. Stationarity asks whether every allowed small perturbation leaves that number unchanged to first order; it need not select a unique or least-scoring path.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Classical/Lagrangian.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Classical/Lagrangian.lean

## Euler-Lagrange equation {#euler-lagrange}

<p class="entry-definition">The <strong>Euler–Lagrange equation</strong> is $\frac{d}{dt}\frac{\partial L}{\partial\dot q}=\frac{\partial L}{\partial q}$. With appropriate differentiability and endpoint conditions it characterizes trajectories stationary under variations of the action.</p>
<p class="entry-scope">PhysProof proves the equivalence for autonomous L on ℝ with a C² path and jointly C² L: the equation at every time is equivalent to stationarity on every interval against C² variations vanishing at its endpoints. Constraints and nonsmooth models require additional treatment.</p>
<!--P:euler-lagrange--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The equation turns a condition on whole perturbed paths into a local balance along the trajectory. For kinetic-minus-potential mechanics that balance recovers Newton’s equation.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Classical/Lagrangian.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Classical/Lagrangian.lean

## Hamiltonian (classical) / Legendre transform {#hamiltonian-classical}

<p class="entry-definition">A classical <strong>Hamiltonian</strong> describes dynamics in position–momentum phase space through Hamilton’s equations. When the velocity-to-momentum map can be inverted, $p=\partial L/\partial\dot q$ gives the Legendre transform $H=p\cdot\dot q-L$.</p>
<p class="entry-scope">PhysProof defines the convex dual as a supremum over velocities. Its equivalence theorem additionally assumes boundedness, attainment and differentiability; these do not follow merely from writing the supremum. Conservation is proved for an autonomous C¹ Hamiltonian along differentiable Hamilton flows. Explicit time dependence or singular Lagrangians need separate analysis.</p>
<!--P:hamiltonian-classical--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Changing from velocity to momentum coordinates can describe the same regular dynamics. The coordinate change and finite supremum must actually exist before the two descriptions can be identified.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Classical/Hamiltonian.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Classical/Hamiltonian.lean

## Noether's theorem {#noether-theorem}

<p class="entry-definition"><strong>Noether’s theorem</strong> relates suitable continuous symmetries of an action to conserved quantities along solutions of its equations of motion. In mechanics, exact infinitesimal configuration symmetry yields a charge formed from conjugate momentum and the symmetry generator.</p>
<p class="entry-scope">PhysProof’s noether_conservation is an autonomous one-dimensional theorem with C² regularity and an explicit infinitesimal-invariance hypothesis. Its NoetherCharge omits the boundary-term contribution, despite ActionSymmetry carrying a gauge_term field. Thus this theorem should not be advertised as the full quasi-symmetry or general field-current theorem.</p>
<!--P:noether-theorem--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A symmetry gives a direction in which the action’s first-order change vanishes. Along the equations of motion, that cancellation becomes a zero time derivative of the associated charge.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Classical/Noether.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Classical/Noether.lean

## Field strength / curvature {#field-strength}

<p class="entry-definition">The <strong>field strength</strong> of a gauge potential is its curvature. In local components, $F_{\mu\nu}=\partial_\mu A_\nu-\partial_\nu A_\mu+[A_\mu,A_\nu]$; for matrix-valued forms this is $F=dA+A\wedge A$.</p>
<p class="entry-scope">The bracket term vanishes for an abelian Lie algebra. In graded-form bracket notation the same expression is dA+½[A,A]. PhysProof’s coordinate definition takes its bracket explicitly; being curvature does not by itself mean the field solves the Yang–Mills equations.</p>
<!--P:field-strength--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Curvature measures the infinitesimal mismatch from comparing fibers around a loop. Noncommuting internal transformations contribute the bracket term.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Classical/YangMillsClassical.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Classical/YangMillsClassical.lean

## Bianchi identity {#bianchi-identity}

<p class="entry-definition">The <strong>Bianchi identity</strong> for a connection’s curvature is $d_A F=0$. It is a differential identity following from the curvature construction, distinct from the Yang–Mills field equation $d_A{*F}=0$.</p>
<p class="entry-scope">PhysProof’s coordinate theorem assumes a smooth gauge field and a bracket with skewness, Jacobi and continuous bilinear realization. Its older bundle covariantExteriorDerivative is instead defined as zero, so the bundle Bianchi proof there is a placeholder identity, not that general differential calculation.</p>
<!--P:bianchi-identity--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The curvature components cannot vary independently because they arise from one connection. The identity expresses that compatibility, while the field equation imposes additional dynamics.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Classical/YangMillsClassical.lean</code>, <code>PhysProof/Geometry/FiberBundle/Curvature.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Classical/YangMillsClassical.lean; source changed: PhysProof/Geometry/FiberBundle/Curvature.lean

## Connection / gauge potential {#gauge-connection}

<p class="entry-definition">A <strong>connection</strong> on a smooth principal bundle specifies equivariant horizontal directions complementary to vertical fiber directions. Equivalently, a suitable Lie-algebra-valued connection form represents this splitting; choosing a local section gives a local gauge potential.</p>
<p class="entry-scope">PhysProof’s ConnectionForm uses coordinate-only TangentData, an identity adjointAction and a placeholder smoothness predicate. These declared interfaces do not themselves give the full smooth geometric connection. Later lift, transport and holonomy modules have additional, separately stated assumptions.</p>
<!--P:gauge-connection--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A connection says which changes count as carrying fiber data without an internal twist while moving along the base. Choosing a local frame turns that geometric rule into a gauge potential.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://math.stanford.edu/~ralph/fiber.pdf" target="_blank" rel="noopener">fiber.pdf</a>, <code>PhysProof/Geometry/FiberBundle/Connection.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Geometry/FiberBundle/Connection.lean

## Curvature 2-form {#curvature-2form}

<p class="entry-definition">The <strong>curvature 2-form</strong> of a connection $\omega$ is $F=d\omega+\tfrac12[\omega,\omega]$ using the graded Lie bracket; locally, for matrices, $F=dA+A\wedge A$. It measures the failure of covariant derivatives to commute and satisfies the Bianchi identity.</p>
<p class="entry-scope">PhysProof’s bundle CurvatureForm currently omits dω and uses a bracket defined as zero, so it is identically zero. Its covariant derivative also returns zero and smoothness is provided through a named placeholder axiom. This does not invalidate the separately implemented coordinate YangMillsClassical theorem, whose genuine bracket and derivative hypotheses are explicit.</p>
<!--P:curvature-2form--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Curvature describes infinitesimal loop-transport mismatch. A record whose curvature is defined to be zero cannot demonstrate that mismatch in a nonflat model.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://math.stanford.edu/~ralph/fiber.pdf" target="_blank" rel="noopener">fiber.pdf</a>, <code>PhysProof/Geometry/FiberBundle/Curvature.lean</code>, <code>PhysProof/Physics/Classical/YangMillsClassical.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Geometry/FiberBundle/Curvature.lean; source changed: PhysProof/Physics/Classical/YangMillsClassical.lean

## SU(N) — special unitary group {#su-n}

<p class="entry-definition">$SU(N)$ is the group of complex $N\times N$ unitary matrices with determinant one. Its real Lie algebra consists of traceless skew-Hermitian matrices, with commutator bracket.</p>
<p class="entry-scope">PhysProof uses Mathlib’s matrix group and a concrete matrix carrier for the Lie algebra. The group alone does not choose particle representations or construct a quantum field theory; an embedding of another gauge group requires a specified map and injectivity proof.</p>
<!--P:su-n--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Unitary transformations preserve the inner product; determinant one further restricts them. These are exact matrix conditions, not an assumption that every such group describes nature.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://github.com/leanprover-community/mathlib4/blob/0c154d67103f74be3a0f2c509f72ccbf5be9f2a7/Mathlib/LinearAlgebra/UnitaryGroup.lean" target="_blank" rel="noopener">UnitaryGroup.lean</a>, <code>PhysProof/Algebra/LieGroup/MatrixLieGroup.lean</code>, <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Algebra/LieGroup/MatrixLieGroup.lean; source changed: PhysProof/Physics/GUT/GeorgiGlashow.lean

## Spin(n) group and spinor representation {#spin-group-spinor}

<p class="entry-definition">$\mathrm{Spin}(n)$ is the spin double cover of $SO(n)$, realizable in a Clifford algebra. For $n\ge3$ it is simply connected; $\mathrm{Spin}(2)$ is a circle. Spinor representations describe its characteristic action on spinor spaces.</p>
<p class="entry-scope">PhysProof’s <code>Spin10</code> is defined as <code>EuclideanSpin.Spin 10</code>, the spin group in the Clifford algebra of the positive Euclidean form on $\mathbb{R}^{10}$; its <code>CompactSimpleLieGroup</code> instance is a theorem, not an axiom. For every $n$ the map to $SO(n)$ is proved to be a covering map, with two-point fibres for $n\ge1$ (<code>toSpecialOrthogonal_two_sheeted</code>). Simple connectivity for $n\ge3$ and the circle at $n=2$ are textbook facts that PhysProof does not prove. SpinorSpace16 is a sixteen-component vector space, and the displayed 16-dimensional branching counts are arithmetic identities; they do not themselves construct a Clifford action or prove a representation branching rule.</p>
<!--P:spin-group-spinor--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A lifted rotation carries information lost when projected to an ordinary rotation. A list of sixteen components still needs the group action to become the intended spinor representation.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://web.ma.utexas.edu/users/dafr/DiracNotes.pdf" target="_blank" rel="noopener">DiracNotes.pdf</a>, <code>PhysProof/Physics/GUT/Spin10Model.lean</code>, <code>PhysProof/Algebra/LieGroup/EuclideanSpin.lean</code>, <code>PhysProof/Algebra/LieGroup/EuclideanSpinCovering.lean</code>.</p>


Source reviewed 2026-11-16 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, docstrings and module headers at the recorded revision, for the PhysProof-scope sentences that this revision changes and the unchanged PhysProof sentences of the same entry. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay, compiler run, axiom census or independent confirmation of imported dependencies; purity statements rest on the assert_pure_kernel guards in the sources.

## Representation (of a group) {#group-representation}

<p class="entry-definition">A linear representation of a group $G$ on $V$ assigns each element an invertible linear map, with $\rho(gh)=\rho(g)\rho(h)$ and $\rho(1)=1$. A smooth Lie-group representation has additional regularity, allowing differentiation to a Lie-algebra representation.</p>
<p class="entry-scope">PhysProof’s LieGroupRep has a genuine homomorphism into linear endomorphisms; inverses follow from the group laws. Its smoothness field is an opaque proposition supplied by a default axiom. The concrete fiveBarRep defines conjugate matrix multiplication, but a file-level sorry count would not establish its complete axiom dependency or analytic regularity.</p>
<!--P:group-representation--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The same symmetry can act on several spaces. A representation states exactly how it acts; it does not by itself select the particles realized in an experiment.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Algebra/LieGroup/Representations.lean</code>, <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Algebra/LieGroup/Representations.lean; source changed: PhysProof/Physics/GUT/GeorgiGlashow.lean

## Fundamental / antifundamental / adjoint representation {#fundamental-adjoint-rep}

<p class="entry-definition">For $SU(N)$, the defining or fundamental representation acts on $\mathbb C^N$, the conjugate representation is called antifundamental, and the adjoint action is $X\mapsto gXg^{-1}$ on its Lie algebra of real dimension $N^2-1$ for $N\ge1$.</p>
<p class="entry-scope">These are different representations, not an exhaustive list of possible matter assignments. PhysProof implements the conjugate SU(5) action in fiveBarRep; tenRep_dim proves a binomial dimension identity, and adjoint_decomposition_dim proves the displayed sum equals24. Such counts do not alone construct the corresponding decompositions.</p>
<!--P:fundamental-adjoint-rep--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The defining action moves vectors; the adjoint action moves the infinitesimal transformation rules themselves. Conjugating a representation reverses its charge assignments where the chosen gauge factors support that interpretation.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code>, <code>PhysProof/Algebra/LieGroup/MatrixLieGroup.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/GUT/GeorgiGlashow.lean; source changed: PhysProof/Algebra/LieGroup/MatrixLieGroup.lean

## Standard Model gauge group / hypercharge / Z₆ quotient {#standard-model-group}

<p class="entry-definition">The Standard Model gauge algebra is $\mathfrak{su}(3)\oplus\mathfrak{su}(2)\oplus\mathfrak u(1)$. A common global group is $SU(3)\times SU(2)\times U(1)$, or a discrete central quotient compatible with the specified representations.</p>
<p class="entry-scope">PhysProof’s StandardModelGroup uses the full circle for U(1); StandardModelGaugeGroup quotients its particular six-element central subgroup. The field table includes a right-handed neutrino extension. Minimal matter has15 Weyl components per generation; including that singlet gives16. The local alias SMNaiveGroup instead has a discrete final factor and should not be mistaken for the continuous gauge group.</p>
<!--P:standard-model-group--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The Lie algebra specifies infinitesimal symmetries. Globally identifying central elements is additional information, and must agree with how fields transform.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/GUT/StandardModelGroup.lean</code>, <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/GUT/StandardModelGroup.lean; source changed: PhysProof/Physics/GUT/GeorgiGlashow.lean

## Standard Model / fermion generation {#standard-model}

<p class="entry-definition">The Standard Model is a quantum gauge theory of strong, weak and electromagnetic interactions, with three fermion generations and a Higgs sector. Its gauge algebra is $\mathfrak{su}(3)\oplus\mathfrak{su}(2)\oplus\mathfrak u(1)$.</p>
<p class="entry-scope">Gravity is not included. The minimal model has15 Weyl fermion components per generation; the right-handed neutrino used in Spin(10) constructions extends that content. PhysProof’s group and charge tables encode selected mathematical ingredients, not a full construction or experimental verification of the interacting Standard Model.</p>
<!--P:standard-model--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A particle table tells us the symmetry assignments. Predicting scattering and other observations also requires interactions, parameters and a justified calculation.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/GUT/StandardModelGroup.lean</code>, <a href="https://math.ucr.edu/home/baez/guts.pdf" target="_blank" rel="noopener">guts.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/GUT/StandardModelGroup.lean

## SU(2) spin-j irreducible representation {#su2-irrep}

<p class="entry-definition">Finite-dimensional irreducible unitary representations of $SU(2)$ are labeled by $j=0,\tfrac12,1,\ldots$, have dimension $2j+1$, and angular-momentum Casimir $j(j+1)$ in units $\hbar=1$. The tensor product of spins $j_1,j_2$ contains spins $|j_1-j_2|$ through $j_1+j_2$ in unit steps.</p>
<p class="entry-scope">PhysProof encodes twice-spin as a natural number and proves the dimension-sum identity for its admissible range. Its <code>ClebschGordanEquivariantIso</code> is a structure, built for every pair of labels by a theorem whose name, kept from the retired axiom, still ends in <code>_axiom</code> (<code>clebschGordan_equivariant_iso_inhabited_axiom</code>). It holds an $SU(2)$-equivariant isomorphism between a direct sum of homogeneous-polynomial representations (degree $2j$ carries spin $j$), one for each spin in the admissible range, and the tensor product of the spin-$j_1$ and spin-$j_2$ representations; a unitary version on the coordinate Hilbert spaces with its equivariance law; and the matching of summands to labels. The summands are proved irreducible; the inspected sources do not prove that every irreducible representation of $SU(2)$ is one of them.</p>
<!--P:su2-irrep--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The label fixes the possible measurements of one spin component, not a finite set of all possible orientations of a classical top.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://www.math.ucdavis.edu/~bxn/introduction_to_qss-lecture4-su2.pdf" target="_blank" rel="noopener">introduction_to_qss-lecture4-su2.pdf</a>, <code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code> with <code>SU2PolynomialRepresentation.lean</code>, <code>SU2PolynomialUnitarity.lean</code>, <code>SU2PolynomialClebschGordan.lean</code>, <code>SU2PolynomialUnitaryClebschGordan.lean</code> and <code>MatrixLieGroup.lean</code>.</p>


Source reviewed 2026-11-16 at revision d1e7780fc262 · Direct inspection, at the recorded revision, of the local definitions, theorem statements, docstrings and assert_pure_kernel guards cited in the per-entry evidence, plus single-file Lean elaboration of AnomalyCancellation.lean and SU2Irreps.lean against the main build at that revision, with their #print axioms output recorded in the package receipt. Only sentences that the local sources contradict were rewritten, and the reference line names the files read. External citations support the unchanged general definition and are carried forward from the 2026-10-11 review without re-fetching. No physical validation or axiom census beyond the printed declarations is claimed.

## Spin / spinor {#spin-spinor}

<p class="entry-definition">Spin describes the transformation of quantum states under spatial rotations. In three spatial dimensions, irreducible $SU(2)$ representations have spin $j$ and dimension $2j+1$; the fundamental spinor is the two-dimensional spin-$\tfrac12$ representation.</p>
<p class="entry-scope">A higher half-integer representation is not the fundamental spinor. The local SU2Irreps file stores twice-spin labels and related arithmetic; it does not by those formulas alone construct all rotation actions or establish a particle’s measured spin.</p>
<!--P:spin-spinor--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Spin labels the rotation rule for a state, not literal rotation of a small rigid ball. Measuring one component has discrete outcomes while superpositions remain possible.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://www.math.ucdavis.edu/~bxn/introduction_to_qss-lecture4-su2.pdf" target="_blank" rel="noopener">introduction_to_qss-lecture4-su2.pdf</a>, <code>PhysProof/Algebra/LieGroup/SU2Irreps.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Algebra/LieGroup/SU2Irreps.lean

## General relativity / Einstein equations {#general-relativity}

<p class="entry-definition">General relativity describes gravity using a Lorentzian spacetime metric. With cosmological constant $\Lambda$, Einstein’s equation is $R_{\mu\nu}-\tfrac12 Rg_{\mu\nu}+\Lambda g_{\mu\nu}=8\pi G T_{\mu\nu}$ in units $c=1$.</p>
<p class="entry-scope">PhysProof’s Jacobson theorem is an algebraic result at a spacetime point: equality of two symmetric bilinear forms on every null vector implies their difference is proportional to the Minkowski metric. Its Ricci and stress-energy inputs are supplied forms, not a constructed curved metric or a derivation of the full differential Einstein equations from a thermodynamic process.</p>
<!--P:general-relativity--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Curvature and matter are related by an equation. The familiar rubber-sheet picture illustrates spatial bending but does not model time or derive gravity from an external downward pull.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://arxiv.org/html/gr-qc/9712019" target="_blank" rel="noopener">9712019</a>, <code>PhysProof/Physics/Quantum/JacobsonDerivation.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/JacobsonDerivation.lean

## Metric / curvature {#metric-curvature}

<p class="entry-definition">A smooth nondegenerate metric measures tangent-vector inner products. Its unique torsion-free metric-compatible connection is the Levi-Civita connection; the Riemann tensor measures its curvature. Vanishing curvature means local flatness, not necessarily a globally Euclidean or Minkowski manifold.</p>
<p class="entry-scope">Curvature describes infinitesimal transport around loops. Global topology can still matter when local curvature vanishes. Gauge curvature is likewise curvature of a connection, but need not arise from a spacetime metric.</p>
<!--P:metric-curvature--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Local rulers and clocks specify a metric; comparing their transport detects curvature. A global loop can also carry topological information, so one loop’s result is not a complete curvature test.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://arxiv.org/html/gr-qc/9712019" target="_blank" rel="noopener">9712019</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Special relativity / Poincaré & Lorentz invariance {#special-relativity}

<p class="entry-definition">Special relativity uses flat Minkowski spacetime. Lorentz transformations preserve its quadratic interval; adding translations gives Poincaré transformations. A time orientation selects the transformations preserving future-directed causality.</p>
<p class="entry-scope">PhysProof proves causal-order invariance for maps preserving the Lorentz form and time orientation, and separately for translations. Preserving the form alone permits time reversal and is not enough to preserve the future order. These geometric statements do not by themselves construct a relativistic interacting quantum field theory.</p>
<!--P:special-relativity--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Observers can assign different time and spatial coordinates to an event pair while agreeing on its interval. Comparing elapsed clock times also requires specifying the observers’ actual paths.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Minkowski vs Euclidean signature {#minkowski-euclidean-signature}

<p class="entry-definition">A Lorentzian metric has one sign opposite to the other spatial signs; the project uses $-+++$. A Euclidean metric is positive definite. Wick rotation relates suitable real-time and imaginary-time quantities by analytic continuation.</p>
<p class="entry-scope">The sign change alters causal structure. Convergence, reflection positivity and analytic continuation require their own hypotheses. PhysProof’s WickTwoPointCompatible is currently an opaque proposition supplied by an axiom; its presence does not compute or prove the continuation of a specified pair of correlation functions.</p>
<!--P:minkowski-euclidean-signature--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Imaginary time can turn some oscillatory expressions into decaying ones. That useful transformation is a method whose domain must be justified, not a universal repair for divergent integrals.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean</code>, <code>PhysProof/Physics/QFT/Constructive/WickRotation.lean</code>, <a href="https://ocw.mit.edu/courses/8-321-quantum-theory-i-fall-2017/e7c103b8e7ee71a613da948682f9a123_MIT8_321F17_lec10.pdf" target="_blank" rel="noopener">e7c103b8e7ee71a613da948682f9a123_MIT8_321F17_lec10.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/WickRotation.lean

## Causal structure / light cone {#causal-structure}

<p class="entry-definition">Causal structure specifies which events can be joined by future-directed causal curves. In flat spacetime with $-+++$ convention, a nonzero displacement is timelike, null or spacelike according as its Lorentz square is negative, zero or positive.</p>
<p class="entry-scope">The project’s MinkowskiPrecedes also requires the final time coordinate to be no earlier than the initial one. Its transitivity and covariance are statements about this flat relation. In a curved spacetime, global reachability is defined using curves, not a coordinate subtraction between distant points.</p>
<!--P:causal-structure--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A light cone separates possible causal directions at an event. Being outside that event’s cone excludes direct causal contact with that event; it does not mean two observers can never meet later.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean</code>, <a href="https://arxiv.org/html/gr-qc/9912119" target="_blank" rel="noopener">9912119</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Black hole / event horizon {#black-hole-horizon}

<p class="entry-definition">A black-hole event horizon is the boundary of the region unable to send signals to a specified future exterior, usually future null infinity in an asymptotically flat spacetime. It is a global causal boundary.</p>
<p class="entry-scope">The classical area theorem requires Einstein’s equation, a suitable energy condition and global predictability assumptions. Quantum evaporation is outside its unqualified classical conclusion. A black-hole shadow is not itself the event horizon: PhysProof’s shadow tests compare encoded angular-size intervals, not a proof of the area theorem or a direct measurement of its boundary.</p>
<!--P:black-hole-horizon--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A one-way causal boundary is defined by where signals can eventually go. Locating it can require the entire future spacetime, unlike seeing an ordinary material surface.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://arxiv.org/html/gr-qc/9912119" target="_blank" rel="noopener">9912119</a>, <code>PhysProof/Validation/CosmologyGravity/BlackHoleTest.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Validation/CosmologyGravity/BlackHoleTest.lean

## Thermodynamic entropy / second law {#thermodynamic-entropy}

<p class="entry-definition">Thermodynamic entropy is an equilibrium state function used to express reversible heat relations and the second law. In the thermodynamic description, the total entropy of an isolated system does not decrease.</p>
<p class="entry-scope">A subsystem can lose entropy by transferring it to its surroundings. Statistical, Shannon, von Neumann and coarse-grained Boltzmann entropies are related but require a specified state and model; they are not interchangeable by name. PhysProof’s SQB is a particular finite coarse-grained formula, not a universal monotonicity theorem for every system.</p>
<!--P:thermodynamic-entropy--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Entropy tracks how a specified thermodynamic process changes the available ways to realize a state. The system boundary and surroundings matter when deciding what should increase.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://www.ocw.mit.edu/ans7870/16/16.unified/thermoF03/chapter_7.htm" target="_blank" rel="noopener">chapter_7.htm</a>, <code>PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Partition function {#partition-function}

<p class="entry-definition">In a canonical ensemble, $Z(\beta)=\sum_i e^{-\beta E_i}$ normalizes the Gibbs weights, with $\beta=1/(k_BT)$. When the sum and its derivatives are justified, $\langle E\rangle=-\partial_\beta\log Z$ for temperature-independent energy levels.</p>
<p class="entry-scope">Continuous-state versions require a specified measure and finite normalization. PhysProof’s lattice partitionFunction integrates products of exponential kernels for a supplied measure and temporalAction. Its definition alone assumes neither integrability nor normalization, and a totalized Lean integral does not certify either.</p>
<!--P:partition-function--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Z is a weighted tally of states. Thermodynamic derivatives are meaningful only after the weights, ensemble and convergence conditions have been specified.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://fb15.pages.uni-marburg.de/ag-von-domaros/teaching/fecomp/canonical-ensemble.html" target="_blank" rel="noopener">canonical-ensemble.html</a>, <code>PhysProof/Physics/QFT/Constructive/TransferMatrix.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/TransferMatrix.lean

## Coupling constant {#coupling-constant}

<p class="entry-definition">A coupling parameter sets interaction strength in a specified model and convention. A renormalized coupling depends on scale; its beta function describes this dependence. For pure $SU(N)$ Yang–Mills at weak coupling, $\mu\,dg/d\mu=-\beta_0g^3+\cdots$ with $\beta_0=11N/(48\pi^2)$.</p>
<p class="entry-scope">Matter content and normalization change the coefficients. The project defines this coefficient and constructs a one-loop-shaped function tending to zero. Its RGFlow record does not impose a differential equation relating coupling and betaFunction. The sign with respect to log lattice spacing is opposite to the sign with respect to log energy scale.</p>
<!--P:coupling-constant--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">An interaction can look different at different resolution scales. A running parameter does not by itself establish confinement or a positive mass gap.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean</code>, <code>PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean</code>, <a href="https://pdg.lbl.gov/2025/reviews/rpp2025-rev-qcd.pdf" target="_blank" rel="noopener">rpp2025-rev-qcd.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean

## Continuum limit / scaling limit {#continuum-limit}

<p class="entry-definition">A continuum limit takes a regulator scale, such as lattice spacing $a$, to zero while controlling specified observables and tuning parameters where necessary. A field-theory construction must also establish the required limiting axioms and nontriviality.</p>
<p class="entry-scope">PhysProof’s ContinuumLimitExists pairs asymptotic freedom with convergence of one abstract real-valued family. Its separate ContinuumMassGap is proved equivalent to positivity of a real number because the gap function can be constant and is not tied to a Wilson-action theory. Thus the named unconditional continuum-gap theorem does not solve the Yang–Mills construction problem.</p>
<!--P:continuum-limit--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Refining a grid is a starting operation. One must show which quantities converge and retain the intended meaning; a freely chosen convergent sequence cannot stand in for that proof.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean

## Planck units / natural units {#planck-units}

<p class="entry-definition">Planck units use $\hbar$, $c$ and $G$ to set characteristic scales, including $\ell_P=\sqrt{\hbar G/c^3}$, $t_P=\ell_P/c$ and $E_P=\sqrt{\hbar c^5/G}$. CODATA2022 gives approximately $1.616\times10^{-35}$m, $5.391\times10^{-44}$s and $1.221\times10^{19}$GeV respectively.</p>
<p class="entry-scope">These scales do not establish minimum lengths, time steps or literal horizon pixels. Natural units can set ℏ=c=1 without setting G=1; Planck units add that convention. PhysProof’s constants already have value1 with retained dimension tags, and the unit classes record equalities for those chosen values rather than deriving measured SI numbers.</p>
<!--P:planck-units--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Changing rulers can simplify equations without changing physics. Building a ruler from constants supplies a scale, not evidence that spacetime is tiled by that ruler.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/PhysicalConstants.lean</code>, <a href="https://physics.nist.gov/cuu/Constants/Table/allascii.txt" target="_blank" rel="noopener">allascii.txt</a>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/PhysicalConstants.lean

## Fundamental constants ($c$, $\hbar$, $G$, $k_B$) {#fundamental-constants}

<p class="entry-definition">Physical constants set scales and conversion factors: c connects space and time, ℏ sets a quantum action scale, G sets gravitational coupling and kB relates temperature to energy.</p>
<p class="entry-scope">In the current SI, c,h,e and kB have exact defining values; G is experimentally determined with uncertainty. ℏ=h/(2π) is not a universal smallest allowed action. PhysProof’s PhysicalConstants module uses value1 conventions with physical dimension tags; its positivity proofs do not measure the constants or establish their SI values.</p>
<!--P:fundamental-constants--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A conversion factor can be fixed by a unit convention while a dimensionless physical prediction remains testable. Always distinguish such choices from measured parameters.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/PhysicalConstants.lean</code>, <a href="https://www.bipm.org/en/measurement-units/si-defining-constants" target="_blank" rel="noopener">si-defining-constants</a>, <a href="https://physics.nist.gov/cuu/Constants/Table/allascii.txt" target="_blank" rel="noopener">allascii.txt</a>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/PhysicalConstants.lean

## Local hidden-variable theory {#hidden-variable-theory}

<p class="entry-definition">A local hidden-variable model represents correlations using shared variables and response laws that depend only on the local measurement setting. Bell constraints also require a setting-independent distribution of those shared variables.</p>
<p class="entry-scope">PhysProof’s LocalHiddenVariableModel uses one probability measure for all settings and measurable responses bounded by1. These are the assumptions behind its CHSH bound; they do not include every hidden-variable proposal. The mathematical contradiction with selected ideal quantum correlations is distinct from assessing experimental loopholes or uncertainty.</p>
<!--P:hidden-variable-theory--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two observers may carry correlated instructions prepared together. Under the model’s locality and independence assumptions, those instructions cannot reproduce every quantum correlation.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Quantum/BellTheorem.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Standard deviation / sigma ($\sigma$) significance {#sigma-significance}

<p class="entry-definition">A standard deviation σ describes spread under a probability model. An nσ discrepancy divides a deviation by the relevant uncertainty; combined uncertainties must account for correlations and the statistical model.</p>
<p class="entry-scope">The interpretation of a tail probability or confidence level needs additional assumptions. PhysProof’s Measurement stores a nonnegative rational width without a distribution or calibration proof, and TestablePrediction.isConsistent asserts interval containment. Neither definition alone supplies a discovery significance or guarantees that the true value lies inside the interval.</p>
<!--P:sigma-significance--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A quoted uncertainty is meaningful only with its interpretation. Showing one interval fits inside another is exact arithmetic about those intervals, not a calculation of how surprising the data are.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Validation/Measurement.lean</code>, <code>PhysProof/Validation/TestablePrediction.lean</code>, <a href="https://physics.nist.gov/cuu/Uncertainty/combination.html" target="_blank" rel="noopener">combination.html</a>.</p>


Source review needs renewal · source changed: PhysProof/Validation/Measurement.lean; source changed: PhysProof/Validation/TestablePrediction.lean

## Variational / minimal-surface principle {#variational-principle}

<p class="entry-definition">A variational principle determines candidate configurations by requiring the first variation of a functional to vanish. For an action $S[q]=\int L(q,\dot q)\,dt$, suitable smoothness and fixed-endpoint variations give the Euler–Lagrange equations.</p>
<p class="entry-scope">Stationarity does not imply a minimum: maxima and saddles can also satisfy the equations. PhysProof proves a scalar autonomous C² version relating the differential equation to stationarity on every interval; it is not automatically a theorem for arbitrary fields, geodesic spaces or quantum path integrals.</p>
<!--P:variational-principle--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A small allowed deformation causes no first-order change at a stationary configuration. Soap films can illustrate some minimization problems, but do not justify identifying every stationary action with a global minimum.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Classical/Lagrangian.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Classical/Lagrangian.lean

## Falsifiability / Popper {#falsifiability}

<p class="entry-definition">An empirical claim is falsifiable when it specifies observable outcomes that would count against the claim together with its auxiliary assumptions and applicability conditions.</p>
<p class="entry-scope">TestablePrediction.falsify is modus tollens: from T implying the encoded consistency predicate and a proof of its negation, it proves ¬T. It does not establish the physical truth of measurement inputs, the adequacy of the theory-to-bound implication or the general philosophy of science. Failed physical premises do not invalidate a correct mathematical implication.</p>
<!--P:falsifiability--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A useful test states in advance what would conflict with the proposed model. Interpreting a conflict also requires checking the instruments and assumptions linking the model to the observation.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Validation/TestablePrediction.lean</code>, <code>docs/VALIDATION-AS-PROOF.md</code>.</p>


Source review needs renewal · source changed: PhysProof/Validation/TestablePrediction.lean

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

<p class="entry-definition">Core A4 requires every listed benchmark entry to satisfy $|\mathrm{predicted}-\mathrm{measured}|\le\varepsilon\,\mathrm{errorBound}$. The interval version requires each encoded measurement interval to lie inside its corresponding theory window.</p>
<p class="entry-scope">The core entry permits arbitrary real inputs, and errorBound has no nonnegativity field there. Benchmark nonemptiness prevents an empty list but does not establish independence or provenance. The interval record names its measurement source; broad supplied windows, precise derived predictions and physical measurements remain different evidence claims.</p>
<!--P:a4-empirical-coupling--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A test suite compares proposed outputs with a declared reference. Passing says exactly what those comparisons say; it does not certify how the reference was obtained.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Awareness/Core.lean</code>, <code>PhysProof/Foundations/Awareness/Empirical.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## AWARENESS independence / irredundancy of A1–A4 {#awareness-independence}

<p class="entry-definition">The project’s awareness-independence theorem proves that none of the four core AWARENESS conditions follows from the conjunction of the other three, over the declared PhysicalAwareSystem carrier at ε=0.03.</p>
<p class="entry-scope">Four explicit countermodels respectively change the interpreter, temperature, classifier or benchmark to fail just one condition. These include Unit-state systems, constant functions and a negative temperature input. The theorem establishes formal irredundancy of these predicates on that carrier, not physical realizability, completeness or a uniquely necessary definition of awareness.</p>
<!--P:awareness-independence--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Four separate requirements can each exclude a different toy example. That proves none is logically redundant in the model, not that the list exhausts the phenomenon being studied.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Awareness/Independence.lean</code>, <code>PhysProof/Foundations/Awareness/Core.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Underdetermination (AWARENESS ⇏ consciousness) {#awareness-underdetermination}

<p class="entry-definition">AWARENESS underdetermination means that the structural predicate does not force the separately specified phenomenal or agency markers in the formal model.</p>
<p class="entry-scope">A freely varied marker demonstrates logical non-entailment in that model. Identifying a marker with actual consciousness requires an interpretation outside the proof; no converse or consciousness ranking is established.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Falsifiability decomposition (semi-decidable vs decidable core) {#falsifiability-decomposition}

<p class="entry-definition">The AWARENESS falsifiability decomposition reassociates its four conditions into an existential pair A1∧A3 and a numerical pair A2∧A4. Refuting either numerical condition therefore refutes the conjunction.</p>
<p class="entry-scope">In the current source, A2/A4 decidability is noncomputable classical real comparison. A1 also quantifies over every physical state, and the alphabet and interpreter have no effective enumeration/evaluation requirements. The reassociation theorem does not prove semidecidability or a terminating test algorithm. Effective coding and checkable relations would need additional assumptions.</p>
<!--P:falsifiability-decomposition--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Sorting obligations by their logical shape can guide testing, but a finite-looking formula containing arbitrary real numbers or functions need not be executable.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Awareness/Separation.lean</code>, <code>PhysProof/Foundations/Awareness/Core.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Searle boundary {#searle-boundary}

<p class="entry-definition">The Searle boundary names the distinction between manipulating formal symbols or certifying a formal classifier and establishing what an external running system means, does or experiences.</p>
<p class="entry-scope">The Rich AWARENESS modules strengthen and prove internal A3 classifier properties. That leaves the separate engineering question of whether a live audit pipeline actually ran on the claimed source; it is not a claim that A3 has no possible Lean strengthening.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Rich.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Szilard engine {#szilard-engine}

<p class="entry-definition">A Szilard engine uses measurement and feedback to extract work from a thermal reservoir. In the ideal symmetric one-particle cycle, perfect knowledge of which half contains the particle permits reversible isothermal expansion yielding $k_BT\ln2$.</p>
<p class="entry-scope">This is an ideal cycle and average-work statement, not a payoff for every individual bit-processing operation. PhysProof stores a rounded theoretical ceiling of 0.693 in W/kT units; dividing that stored value by 0.693 yields 1 by arithmetic. Its separate Landauer comparison uses the stored value 0.99 ± 0.04, which LandauerTest.lean explicitly marks as a known value defect, not a verified experimental interval. Neither theorem derives the thermodynamic cycle or independently validates those input data.</p>
<!--P:szilard-engine--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The measured side determines how to place the piston and extract work during expansion. Returning the controller and memory to their initial state belongs in the full thermodynamic accounting.</p></div></details><!--/P-->
<p class="entry-references">Source review: <a href="https://arxiv.org/html/1402.5907" target="_blank" rel="noopener">1402.5907</a>, <code>PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean</code>, <code>PhysProof/Validation/LandauerTest.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Validation/LandauerTest.lean

## Mandelstam–Tamm bound {#mandelstam-tamm}

<p class="entry-definition">The Mandelstam–Tamm bound gives τ≥πℏ/(2ΔE) for orthogonalization of a pure state under a time-independent Hamiltonian, where ΔE is its energy standard deviation.</p>
<p class="entry-scope">Margolus–Levitin instead uses mean energy above the ground state. A theorem or axiom about one bound is not automatically a proof of the other.</p>

<p>Source: <code>PhysProof/Validation/QuantumSpeedLimitTest.lean</code></p>
<p class="entry-references"><a href="https://arxiv.org/abs/1705.08023" target="_blank" rel="noopener">Primary reference 1</a></p>


Source review needs renewal · source changed: PhysProof/Validation/QuantumSpeedLimitTest.lean; source changed: PhysProof/Physics/Quantum/HilbertSpaceQM.lean

## Landauer's principle {#landauer}

<p class="entry-definition">Resetting an initially unbiased classical bit to a fixed value while coupled to an initially thermal, uncorrelated reservoir at temperature T has an average heat cost of at least kBT ln 2 under the standard erasure assumptions.</p>
<p class="entry-scope">The general bound concerns entropy reduction and depends on the state, correlations and reservoir model. It is not a universal energy cost per instruction, proof or build. At about 300 K, kBT ln 2 is roughly 2.9 × 10⁻²¹ joules.</p>

<p>Source: <code>PhysProof/Validation/LandauerTest.lean</code> · <a href="https://arxiv.org/abs/1306.4352" target="_blank" rel="noopener">Reeb and Wolf: Landauer assumptions</a></p>
<p class="entry-references"><a href="https://arxiv.org/abs/1306.4352" target="_blank" rel="noopener">Primary reference 1</a></p>


Source review needs renewal · source changed: PhysProof/Validation/LandauerTest.lean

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


Source review needs renewal · source changed: PhysProof/Physics/Quantum/BekensteinBound.lean

## Wightman axioms {#wightman}

<p class="entry-definition">Wightman axioms describe relativistic quantum fields as operator-valued distributions on a Hilbert space, with domain and regularity conditions, covariance, positive energy, locality and a cyclic vacuum. A positive mass gap is an additional requirement. PhysProof’s <code>WightmanTheory</code> packages several of these conditions, with bosonic locality; its current record does not explicitly impose every textbook regularity or cyclicity condition. A value of that record alone should not be described as a complete textbook Wightman construction.</p>
<p class="entry-scope">No stored condition of the record forces a quantum field to be nonzero. <code>WightmanTie.zeroFieldTheory</code> keeps any theory’s vacuum, Poincaré representation and spectral data, takes the whole space as domain and sets every smeared field $\phi_\alpha(f)$ to $0$; the result is again a <code>WightmanTheory</code>. It fails <code>isNontrivial</code>, the separate predicate that some $\phi_\alpha(f)\Omega$ is not a multiple of $\Omega$ (<code>zeroFieldTheory_not_isNontrivial</code>). Built from the free scalar theory, it still satisfies the Euclidean Yukawa two-point tie and the existential Euclidean mass-gap form (<code>zeroFieldTheory_schwartzTwoPointTie</code>, <code>zeroFieldTheory_euclidean_massGap</code>), so those constrain the vacuum and Hamiltonian, not the fields; the free theory itself is nontrivial (<code>freeWightman_isNontrivial</code>).</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</a></p>
<p><a href="https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" rel="noopener" target="_blank">Source: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf</a></p>
<p class="entry-references">Also reviewed: <code>HKClustering/WightmanFreeRealization.lean</code>, <code>FreeScalarSchwartzTie.lean</code>; <a href="https://en.wikipedia.org/wiki/Wightman_axioms" target="_blank" rel="noopener">Wightman axioms</a> (textbook list, including vacuum cyclicity).</p>

Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external sources fetched on 2026-11-18. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies. A separate single-file check of the cited declarations against main's build is recorded in the package receipt.

## PVM (projection-valued measure) {#pvm}

<p class="entry-definition">A projection-valued measure assigns an orthogonal projection to each measurable set, sends the whole space to the identity, and is countably additive in the strong operator topology on disjoint sets.</p>
<p class="entry-scope">Finite additivity alone is insufficient. The spectral theorem uses a normalized PVM to describe both eigenvalues and continuous spectrum. PhysProof has several PVM interfaces; their measurable-set and domain conventions must be preserved.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean</code></p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean

## mass gap {#mass-gap}

<p class="entry-definition">A mass gap is a positive separation between vacuum energy and the rest of the energy spectrum of a relativistic quantum theory. With vacuum energy zero, there is a Δ > 0 with no spectrum in the interval (0, Δ).</p>
<p class="entry-scope">The spectrum above the gap may be continuous; a smallest positive eigenvalue need not exist. Constructing a nontrivial four-dimensional Yang–Mills theory with such a gap remains an open project target.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code> · <a href="https://www.claymath.org/millennium/yang-mills-the-maths-gap/" target="_blank" rel="noopener">Clay problem statement</a></p>
<p class="entry-references"><a href="https://www.claymath.org/millennium/yang-mills-the-maths-gap/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean

## spectral gap {#spectral-gap}

<p class="entry-definition">A spectral gap is an interval missing from an operator’s spectrum, often the interval separating a ground-state energy from the remaining spectrum. For a graph, specify which Laplacian and which eigenvalue convention is used.</p>
<p class="entry-scope">For an undirected graph on at least two vertices, the second-smallest Laplacian eigenvalue λ₂ is zero when the graph is disconnected. Its first strictly positive eigenvalue is a different statistic in that case. Neither graph statistic proves a physical mass gap.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py; source changed: PhysProof/Analysis/UnboundedOperator/Spectrum.lean

## OS reconstruction {#os-reconstruction}

<p class="entry-definition">Osterwalder–Schrader reconstruction obtains a relativistic quantum theory from Euclidean correlation functions satisfying the relevant Euclidean invariance, reflection positivity, symmetry, regularity and other required axioms.</p>
<p class="entry-scope">Reflection positivity alone is insufficient. The needed version and growth or clustering conditions must be stated; formal Wick rotation is not a substitute for the reconstruction theorem.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## CFC (continuous functional calculus) {#cfc}

<p class="entry-definition">The continuous functional calculus assigns an operator f(T) to a continuous function on the spectrum of a bounded normal operator T. Self-adjoint operators are an important special case. It extends polynomial evaluation: f(λ)=λ² gives T². A positive self-adjoint operator has a positive square root through this calculus. The construction also works with continuous spectrum, where eigenvectors may be absent.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">For a diagonal matrix, apply f to each diagonal eigenvalue. This is an exact finite-dimensional example; in infinite dimensions the spectral calculus replaces the picture of a list of eigenvalues.</p></details>
<p><a href="https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Basic.html" rel="noopener" target="_blank">Source: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Basic.html</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## CHSH inequality {#chsh}

<p class="entry-definition">CHSH is a four-correlation expression for two parties choosing two binary measurements each. Local hidden-variable models with independent settings obey |S|≤2; quantum theory permits up to 2√2.</p>
<p class="entry-scope">An experimental violation tests the joint locality and measurement-independence assumptions with its uncertainty and loophole analysis. It does not exclude nonlocal hidden-variable models.</p>

<p>Source: <code>PhysProof/Physics/Quantum/BellTheorem.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## number operator $N$ {#number-operator}

<p class="entry-definition">The number operator counts occupation: N|n⟩=n|n⟩. PhysProof’s single-mode model acts on ℓ²(ℕ,ℂ), with its self-adjoint maximal realization having spectrum {0,1,2,…} and a gap of one above zero. The oscillator Hamiltonian is ℏω(N+1/2), so its energy spacing is ℏω. This explicitly solved operator is a model example, not a Yang–Mills mass-gap construction.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">A counter returns n on a state with exactly n quanta. A superposition need not have a definite count, and states must meet the unbounded operator’s domain condition.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean" rel="noopener" target="_blank">Source: PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## spectrum / point spectrum {#point-spectrum}

<p class="entry-definition">The point spectrum consists of eigenvalues: values λ for which (T−λ)v=0 has a nonzero solution. Continuous and residual spectrum describe other failures of invertibility.</p>
<p class="entry-scope">An eigenvalue need not be isolated from the rest of the spectrum. The special number-operator spectrum is discrete, but that example does not characterize every operator.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Spectrum.lean

## essential self-adjointness {#essential-self-adjointness}

<p class="entry-definition">A densely defined symmetric operator is essentially self-adjoint if its closure is self-adjoint. Equivalently it has a unique self-adjoint extension.</p>
<p class="entry-scope">This licenses a unique self-adjoint realization and associated evolution. It does not imply any positive spectral or mass gap.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Adjoint.lean; source changed: PhysProof/Analysis/UnboundedOperator/Closure.lean

## creation & annihilation (ladder) operators {#ladder-operators}

<p class="entry-definition">Creation and annihilation operators add or remove occupation of a specified mode in Fock space. Bosonic versions obey canonical commutation relations on suitable domains; fermionic versions obey anticommutation relations.</p>
<p class="entry-scope">For a normalized single mode, a†a counts that mode’s occupation. The total number operator sums over modes; it is not generally one arbitrary mode’s a†a.</p>

<p>Source: <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/FreeField/FockSpace.lean

## Fock space {#fock-space}

<p class="entry-definition">Fock space over a one-particle Hilbert space h is the Hilbert direct sum of its symmetric tensor powers for bosons, or antisymmetric tensor powers for fermions, including a one-dimensional zero-particle sector. Its vectors may superpose different particle numbers. PhysProof constructs these spaces from completed particle sectors. Fock representations describe free fields and many useful many-body models; an interacting QFT need not share a single global free-particle Fock representation.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">Each floor of a building represents a particle-number sector. A state can have components on several floors; the picture describes a decomposition of a state space, not particles occupying literal floors.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/QFT/FreeField/FockSpace.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/QFT/FreeField/FockSpace.lean</a></p>

Source review needs renewal · source changed: PhysProof/Physics/QFT/FreeField/FockSpace.lean

## 2D Yang-Mills exact solution {#yang-mills-2d}

<p class="entry-definition">Two-dimensional Yang–Mills is a lower-dimensional gauge theory whose heat-kernel descriptions use representation Casimirs. PhysProof’s benchmark uses integer labels j, Casimir j(j+1), dimension 2j+1 and transfer weights exp(−g²j(j+1)/2). Its lowest positive energy is g² for g≠0. This integer-spin model omits the half-integer labels of the full SU(2) representation spectrum. Its normalization-dependent calculation is not a construction of four-dimensional Yang–Mills theory or its mass gap.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Jacobson's equation of state {#jacobson-equation-of-state}

<p class="entry-definition">Jacobson’s equation-of-state argument relates local horizon entropy, Unruh temperature and the Clausius relation to Einstein’s field equation under local-equilibrium and geometric assumptions. PhysProof proves a local Ricci–stress relation up to an undetermined scalar multiple of the metric from its stated Clausius premise. In the physical argument, stress-energy conservation and the Bianchi identity determine the remaining term up to a cosmological constant; the local algebraic result alone does not establish that differential step.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Quantum/JacobsonDerivation.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Quantum/JacobsonDerivation.lean</a></p>
<p><a href="https://arxiv.org/html/gr-qc/9504004v2" rel="noopener" target="_blank">Source: https://arxiv.org/html/gr-qc/9504004v2</a></p>

Source review needs renewal · source changed: PhysProof/Physics/Quantum/JacobsonDerivation.lean

## Berry-Keating / Riemann spectral bridge {#berry-keating}

<p class="entry-definition">Berry–Keating is a proposed spectral approach to the Riemann zeros, motivated by quantizing a classical xp Hamiltonian. A successful spectral identification must imply the full zero location on the critical line.</p>
<p class="entry-scope">Merely putting the already-real imaginary parts of zeros on a diagonal operator proves no Riemann hypothesis. PhysProof’s weak operator witness, conditional packaging and explicit Riemann-hypothesis assumption must be distinguished from the intended construction.</p>

<p>Source: <code>PhysProof/Targets/RiemannHypothesis.lean</code></p>


Source reviewed 2026-10-12 at revision 78bee2df6ca5 · Individual local-source renewal after comparing exact historical and current bytes, cited declarations, definition and visible scope. External evidence retains its original revision/access provenance; no external refresh, Lean compilation, axiom census or physical validation was performed.

## Hawking area theorem {#hawking-area-theorem}

<p class="entry-definition">Hawking’s classical area theorem gives nondecreasing event-horizon area under its energy and global spacetime assumptions. It is distinct from semiclassical Hawking evaporation.</p>
<p class="entry-scope">The project’s inequality comparing squared GW150914 masses is a simplified nonspinning proxy. Kerr horizon area also depends on spin, so that arithmetic alone is not an observational test of the full area theorem.</p>

<p>Source: <code>PhysProof/Foundations/Holography/AreaTheorem.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Bekenstein-Hawking entropy ($S = A/4$) {#bekenstein-hawking-entropy}

<p class="entry-definition">The semiclassical black-hole entropy law in Einstein gravity is S=kB c³A/(4Gℏ), with horizon area A. In units kB=c=G=ℏ=1 it is S=A/4. Entropy in bits is A/(4ℓP² ln 2). The generalized second law also counts exterior entropy; the area formula does not prohibit semiclassical evaporation. More general gravitational actions can modify the entropy formula.</p>
<p><a href="https://arxiv.org/html/gr-qc/9912119v1" rel="noopener" target="_blank">Source: https://arxiv.org/html/gr-qc/9912119v1</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## quantum speed limit (Margolus-Levitin / Mandelstam-Tamm) {#quantum-speed-limit}

<p class="entry-definition">A quantum speed limit bounds how quickly a state can evolve. For pure-state orthogonalization under a time-independent Hamiltonian, Mandelstam–Tamm uses energy spread ΔE and Margolus–Levitin uses mean energy above the ground state.</p>
<p class="entry-scope">Where both apply, τ is at least the maximum of πℏ/(2ΔE) and πℏ/(2(E−E0)). This joint lower bound need not be attained by a given state.</p>

<p>Source: <code>PhysProof/Validation/QuantumSpeedLimitTest.lean</code></p>
<p class="entry-references"><a href="https://arxiv.org/abs/1705.08023" target="_blank" rel="noopener">Primary reference 1</a> · <a href="https://arxiv.org/abs/2301.10063" target="_blank" rel="noopener">Primary reference 2</a></p>


Source review needs renewal · source changed: PhysProof/Validation/QuantumSpeedLimitTest.lean; source changed: PhysProof/Physics/Quantum/MargolusLevitinFinite.lean

## ultimate laptop (Lloyd) {#ultimate-laptop}

<p class="entry-definition">Lloyd’s ultimate laptop estimates limiting computation for an idealized one-kilogram, one-liter system using quantum speed and thermodynamic information bounds.</p>
<p class="entry-scope">These are physical-model ceilings with an interpretation of distinguishable operations and accessible entropy, not achievable hardware specifications. Different geometry, temperature, error and communication constraints change the practical account.</p>

<p>Source: <code>PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Wick rotation {#wick-rotation}

<p class="entry-definition">Wick rotation analytically continues suitable time-dependent expressions between real time and imaginary time, conventionally t=−iτ. It often converts oscillatory factors into decaying Euclidean ones.</p>
<p class="entry-scope">Convergence and analytic continuation require hypotheses. Osterwalder–Schrader reconstruction needs its full axioms; formal replacement of time alone does not establish a rigorous quantum field theory.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Observable / self-adjoint operator / expectation value {#observable-selfadjoint}

<p class="entry-definition">A sharp quantum observable is represented by a self-adjoint operator and its spectral measure. For a normalized vector in the operator domain, its expectation is ⟨ψ,Aψ⟩; more general expectations use suitable integrability. Outcomes may belong to continuous spectrum. General measurements use POVMs. PhysProof’s <code>Observable</code> in <code>HilbertSpaceQM.lean</code> covers bounded operators; unbounded Hamiltonians require the separate domain-aware framework.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Quantum/HilbertSpaceQM.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Quantum/HilbertSpaceQM.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Analysis/UnboundedOperator/Spectrum.lean" rel="noopener" target="_blank">Source: PhysProof/Analysis/UnboundedOperator/Spectrum.lean</a></p>

Source review needs renewal · source changed: PhysProof/Physics/Quantum/HilbertSpaceQM.lean; source changed: PhysProof/Analysis/UnboundedOperator/Spectrum.lean

## Vacuum state {#vacuum-state}

<p class="entry-definition">A vacuum is a distinguished lowest-energy state in a specified quantum-field model, usually also invariant under the spacetime symmetries.</p>
<p class="entry-scope">Uniqueness is an extra condition in an axiom system, not automatic for every theory. A vacuum does not imply a positive gap, and the first nonzero spectral threshold need not be an isolated one-particle eigenstate.</p>

<p>Source: <code>PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean

## Heisenberg uncertainty principle {#uncertainty-principle}

<p class="entry-definition">Robertson’s uncertainty relation is ΔAΔB≥½|⟨[A,B]⟩| for observables and states meeting its domain assumptions. It follows from the geometry of quantum states.</p>
<p class="entry-scope">The lower bound is state-dependent and can vanish even for noncommuting operators. It concerns intrinsic statistical spreads, not a universal formula for every instrument’s measurement error.</p>

<p>Source: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/HilbertSpaceQM.lean

## Schrodinger equation {#schrodinger-equation}

<p class="entry-definition">The time-dependent Schrödinger equation is iℏ∂tψ=Hψ. For a time-independent self-adjoint Hamiltonian, spectral calculus gives the unitary evolution e^(−itH/ℏ).</p>
<p class="entry-scope">Strong continuity holds on the Hilbert space; differentiability in the displayed equation requires the generator domain. A module’s conditional hydrogen or norm-preservation lemma must be read with its actual premises.</p>

<p>Source: <code>PhysProof/Physics/Quantum/SchrodingerEquation.lean</code></p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean; source changed: PhysProof/Physics/Quantum/SchrodingerEquation.lean

## Second quantization {#second-quantization}

<p class="entry-definition">Second quantization passes from one-particle data to a many-particle Fock-space description with symmetric or antisymmetric sectors and creation/annihilation operators.</p>
<p class="entry-scope">Ordinary first-quantized quantum mechanics can already describe a fixed number of many particles. Fock space accommodates variable particle number; interacting QFT need not have the same simple global Fock representation.</p>

<p>Source: <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/FreeField/FockSpace.lean

## Creation / annihilation operators (Fock space) {#creation-annihilation-operators}

<p class="entry-definition">For a one-particle mode f, creation a†(f) raises particle number by one and annihilation a(f) lowers it. Bosonic operators obey commutation relations on appropriate domains; fermionic operators obey anticommutation relations and are bounded for fixed f. PhysProof proves its bosonic CCR on finite-particle states and its fermionic CAR on all Fock vectors. The bosonic Lean functions return zero outside their square-summable output domain to make them total; that branch is not the physical unbounded operator.</p>
<p><strong>Example.</strong> Annihilation sends the vacuum to the zero vector, whereas creation of a nonzero mode produces a one-particle state.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/QFT/FreeField/FockSpace.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/QFT/FreeField/FockSpace.lean</a></p>

Source review needs renewal · source changed: PhysProof/Physics/QFT/FreeField/FockSpace.lean

## Symmetric / exterior power (boson vs fermion statistics) {#symmetric-exterior-power}

<p class="entry-definition">The symmetric n-fold tensor power describes bosonic particle states: exchanging two factors leaves the state unchanged. The exterior power describes fermionic states: exchanging factors changes the sign, and a repeated mode gives zero. In Hilbert-space quantum theory these algebraic spaces receive inner products and are completed. PhysProof uses Gram permanents for bosonic inner products and Gram determinants for fermionic ones before forming the completed Fock sectors.</p>
<p><strong>Example.</strong> Two identical one-particle vectors have zero exterior product, expressing exclusion of two fermions from the same one-particle state.</p>
<p class="entry-scope">Exterior powers also serve as plain representation spaces, with no particle-statistics reading. A $4\times4$ matrix acts on $\Lambda^2\mathbb C^4$ by its matrix of $2\times2$ minors; for $SU(4)$ this action preserves a real six-dimensional subspace, giving a homomorphism $SU(4)\to SO(6)$ whose kernel is exactly $\{I,-I\}$ (<code>exteriorSquareAction_eq_one_iff</code>).</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/d1e7780fc2626629b561abfc788240c4de5af4c3/item/PhysProof/Physics/QFT/FreeField/FockSpace.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/QFT/FreeField/FockSpace.lean</a>; <code>SpecialUnitaryExteriorSquareAction.lean</code>, <code>SpecialUnitaryExteriorSquareKernel.lean</code>.</p>

Source reviewed 2026-11-16 at revision d1e7780fc262 · Direct inspection, at the recorded revision, of the FockSpace sector and Gram-form declarations and of the SU(4) exterior-square action and kernel theorems cited in the evidence, with their module headers and assert_pure_kernel guards, plus single-file Lean elaboration of SpecialUnitaryExteriorSquareKernel.lean against the main build at that revision (its #print axioms output is recorded in the package receipt). FockSpace.lean was read, not re-elaborated. No physical validation or axiom census beyond the printed declarations is claimed.

## Free field {#free-field}

<p class="entry-definition">A free quantum field has noninteracting dynamics. A free scalar construction uses a one-particle mass-shell space and a bosonic Fock space, with smeared field operators.</p>
<p class="entry-scope">The local implementation’s field normalization, domain, covariance, spectral and locality assumptions must all be checked. In particular a Fourier convention can insert 2π factors; neither the word free nor a header’s axiom count establishes the full Wightman construction.</p>

<p>Source: <code>PhysProof/Physics/QFT/FreeField/ScalarField.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/FreeField/ScalarField.lean

## Wightman functions (vacuum expectation values) {#wightman-functions}

<p class="entry-definition">Wightman n-point distributions are vacuum expectations of ordered field products. Formally Wₙ(x₁,…,xₙ)=⟨Ω,φ(x₁)…φ(xₙ)Ω⟩; the rigorous expression smears fields with test functions on a common invariant domain. PhysProof’s <code>smearedWightmanFunction</code> implements that ordered expectation. Reconstruction from a family of such distributions requires the full relevant axioms; a list of arbitrary correlations does not determine a valid QFT.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">They record correlations between several field probes. The probes are smeared over spacetime; the analogy is about correlation, not classical ripples or a claim that every point value must be infinite.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean</a></p>

Source review needs renewal · source changed: PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean

## Schwinger functions {#schwinger-functions}

<p class="entry-definition">Schwinger functions are Euclidean correlation distributions, related to real-time Wightman distributions by analytic continuation under the required conditions. PhysProof currently models a SchwingerFunction as a real-valued functional on real functions; the type is not itself a continuous functional on Schwartz test functions. Reconstruction needs the full Osterwalder–Schrader hypotheses, not reflection positivity or formal Wick rotation alone.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean</a></p>
<p><a href="https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" rel="noopener" target="_blank">Source: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Projection-valued / scalar spectral measure {#projection-valued-measure-form}

<p class="entry-definition">A normalized projection-valued measure E assigns orthogonal projections to Borel subsets of the spectrum, with E(whole space)=I, multiplicativity under intersections and countable additivity in the strong operator topology. Pairing vectors yields complex measures μₓᵧ(S)=⟨x,E(S)y⟩; μₓₓ is positive. These measures support spectral integration. Current domain-aware PhysProof work uses Borel-grade PVMs; legacy all-subsets records carry stronger requirements.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">A spectral filter keeps the part of a state associated with a chosen range of values. Pairing the filtered state with another vector turns this operator-valued selection into a scalar measure.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean" rel="noopener" target="_blank">Source: PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean" rel="noopener" target="_blank">Source: PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean</a></p>

Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean

## Borel functional calculus (unbounded) {#functional-calculus}

<p class="entry-definition">Borel functional calculus defines f(T) for a self-adjoint T by integration against its spectral measure. Bounded Borel functions give bounded operators.</p>
<p class="entry-scope">For an unbounded f, the domain consists of vectors with finite integral of |f|² against their scalar spectral measure. The construction and its domain must be checked in the current source, not inferred from a historical axiom count.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Stone's theorem (one-parameter unitary group) {#one-parameter-unitary-group}

<p class="entry-definition">Stone’s theorem identifies strongly continuous one-parameter unitary groups U(t) with self-adjoint generators H, using a stated sign convention such as U(t)=e^(itH).</p>
<p class="entry-scope">Strong continuity is weaker than smoothness. The orbit is differentiable on the generator domain; the theorem alone does not imply a positive spectral gap.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean</code></p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean

## Essential self-adjointness core {#essential-self-adjointness-core}

<p class="entry-definition">A core for a closed operator A is a subspace of its domain whose restriction has closure A; equivalently it is dense in the graph norm. Hilbert-space density alone is insufficient. A densely defined symmetric operator is essentially self-adjoint when its closure is self-adjoint, so that closure is its unique self-adjoint extension. PhysProof’s closure characterization includes the closability hypothesis.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">A core is a set of inputs sufficient to recover both input and output limits of the operator. Approximating only the input vectors would miss the graph-norm requirement.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Analysis/UnboundedOperator/Adjoint.lean" rel="noopener" target="_blank">Source: PhysProof/Analysis/UnboundedOperator/Adjoint.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Analysis/UnboundedOperator/Closure.lean" rel="noopener" target="_blank">Source: PhysProof/Analysis/UnboundedOperator/Closure.lean</a></p>

Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Adjoint.lean; source changed: PhysProof/Analysis/UnboundedOperator/Closure.lean

## Quantum harmonic oscillator / Hermite functions {#harmonic-oscillator}

<p class="entry-definition">The quantum harmonic oscillator has Hamiltonian p²/(2m)+mω²x²/2 and energy eigenvalues ℏω(n+1/2). Its position-space eigenfunctions are Hermite functions.</p>
<p class="entry-scope">Creation and annihilation identities need their domains, and a formal implementation must establish integrability, orthonormality and completeness separately. Historical sorry counts are not a current verification receipt.</p>

<p>Source: <code>PhysProof/Physics/Quantum/HarmonicOscillator.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/HarmonicOscillator.lean

## Density operator / partial trace {#density-operator}

<p class="entry-definition">A density operator is a positive trace-class operator with trace one. Pure states correspond to rank-one orthogonal projectors, and partial trace gives a subsystem’s state. PhysProof’s DensityOperator implementation is finite-dimensional. A pure state can have uncertain measurement outcomes; mixedness is not simply uncertainty about every observable.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean

## Strong subadditivity {#strong-subadditivity}

<p class="entry-definition">Strong subadditivity says S(ABC)+S(B)≤S(AB)+S(BC), equivalently I(A;C|B)≥0 for finite-dimensional quantum states. PhysProof’s matrix result uses Lean-QuantumInfo’s theorem; its abstract bridge identifies the compatible marginal entropies. Infinite-dimensional versions require care with possibly infinite entropies. The inequality concerns entropies of states, not the surprise of every individual measurement outcome.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">Compare two overlapping regions AB and BC with their overlap B and combined region ABC. Their entropies satisfy this inequality even though quantum conditional entropies can be negative.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean; source changed: PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean

## CPTP map (quantum channel) {#cptp-map}

<p class="entry-definition">A quantum channel is a completely positive trace-preserving linear map on the relevant operator space. Complete positivity requires positivity after adjoining any auxiliary system.</p>
<p class="entry-scope">This describes deterministic state transformations in the channel framework. A selected measurement outcome is represented by a trace-nonincreasing operation, with a separate probability; it need not itself be trace-preserving.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Envariance (environment-assisted invariance) {#envariance}

<p class="entry-definition">A joint state Ψ of system and environment is envariant under a system unitary U when some environment unitary V restores it: (U⊗V)Ψ=Ψ. PhysProof formalizes this symmetry and an equal-coefficient probability argument. Its general Born-rule theorem assumes FineGrainingAxiom, including pᵢ=cαᵢ², and uses normalization to obtain c=1. It therefore does not derive squared-amplitude probabilities from symmetry alone or independently prove a fine-graining/continuity argument.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">One partner can undo the other’s transformation of an entangled pair. The restored joint state expresses a symmetry; a probability conclusion needs additional premises.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/QuantumDarwinism/Envariance.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/QuantumDarwinism/Envariance.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/Envariance.lean

## Schmidt decomposition {#schmidt-decomposition}

<p class="entry-definition">A finite-dimensional bipartite pure state has a Schmidt decomposition Ψ=∑ᵢαᵢsᵢ⊗eᵢ, with orthonormal families and αᵢ≥0. For a normalized state, ∑ᵢαᵢ²=1. The nonzero coefficients determine the reduced-state spectra; their number is the Schmidt rank. Rank one means a product state, while rank alone does not specify the amount of entanglement. PhysProof’s existence theorem treats normalized states in its finite-dimensional setting.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">The singular value decomposition chooses matching orthonormal directions on the two sides so that only paired terms remain.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/QuantumDarwinism/Envariance.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/QuantumDarwinism/Envariance.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/Envariance.lean

## Einselection (pointer states) {#einselection-pointer-states}

<p class="entry-definition">Einselection studies which system states or observables remain robust under an environment interaction. In pure-decoherence models, commuting pointer observables retain their values while coherences can decay.</p>
<p class="entry-scope">Decoherence suppresses interference in a reduced description. It does not by itself select a unique outcome or solve the measurement problem, and exact robustness depends on the model.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/Einselection.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/Einselection.lean

## Spectrum broadcast structure (SBS) {#spectrum-broadcast-structure}

<p class="entry-definition">A spectrum broadcast structure is a state of the form ∑ᵢpᵢ|i⟩⟨i|⊗ρᵢ¹⊗…⊗ρᵢᴺ with mutually orthogonal conditional supports within each environment fragment.</p>
<p class="entry-scope">It models locally distinguishable redundant classical records under its factorization conditions. Claims relating approximate SBS and quantum Darwinism need their own hypotheses; no universal ranking of all objectivity formalisms is asserted.</p>
<p class="entry-scope">PhysProof’s <code>SpectrumBroadcastStructure</code> record stores pointer states, weights and orthogonal fragment records but no joint state, and <code>sbs_characterization</code> only returns its orthogonality field. Separate finite modules treat three fragments in a fixed pointer basis: a state has this form there (<code>FixedPointerSBS3</code>) exactly when it has no pointer coherence, each fragment’s records carry the full pointer information, and the pointer-conditioned fragments have zero total correlation (<code>arbitrary_state_sbs_iff</code>). Under saturated local records, a trace-distance bound to an explicit SBS state and a criterion for SBS in some basis (<code>exists_basis_sbs_iff</code>) follow; a GHZ-type state has perfect local records but no SBS in any basis. The Le–Olaya-Castro approximate converse remains the opaque placeholder <code>StrongQDImpliesApproxSBS</code>, asserted by axiom.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean</code>, <code>PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastPointerDephasing.lean</code>, <code>PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastCommonPointer.lean</code></p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection, at the recorded Git revision, of the cited local definitions, theorem statements, docstrings and module headers for every PhysProof-scope sentence of the entry, changed or unchanged, plus a scratch #print axioms census of each declaration the entry calls proved or placeholder, elaborated against the main checkout's build of that revision. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay of the sources, an axiom census of the whole project or independent confirmation of imported dependencies.

## Quantum discord {#quantum-discord}

<p class="entry-definition">Quantum discord compares quantum mutual information with classical correlation obtained through an optimized class of local measurements; it is generally asymmetric in the measured subsystem. PhysProof’s original quantumDiscord is a different proxy: it subtracts a supremum constrained by joint entropy from joint entropy, without the standard conditional-entropy optimization. Results about that proxy must not be presented as proofs about standard discord. Standard zero discord on one side does not by itself establish a spectrum broadcast structure.</p>
<p class="entry-scope">The separate <code>projectiveDiscord</code> (FiniteQuantumProjectiveDiscord.lean) is the optimized one-sided quantity for finite density matrices: mutual information minus the largest mutual information that survives a complete rank-one projective measurement of the first factor, the optimum over all unitary bases being attained. It lies between zero and the mutual information, vanishes on product states and on states classical on the measured factor, and equals log 2 (natural log) for a Bell pair. General POVMs are not optimized over, and the original proxy is unchanged.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean</a></p>
<p><a href="https://arxiv.org/html/quant-ph/0105072v3" rel="noopener" target="_blank">Source: https://arxiv.org/html/quant-ph/0105072v3</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/d1e7780fc2626629b561abfc788240c4de5af4c3/item/PhysProof/Foundations/QuantumDarwinism/FiniteQuantumProjectiveDiscord.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/QuantumDarwinism/FiniteQuantumProjectiveDiscord.lean</a></p>

Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection, at the recorded Git revision, of the cited local definitions, theorem statements, docstrings and module headers for every PhysProof-scope sentence of the entry, changed or unchanged, plus a scratch #print axioms census of each declaration the entry calls proved or placeholder, elaborated against the main checkout's build of that revision. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay of the sources, an axiom census of the whole project or independent confirmation of imported dependencies.

## Nonlocal realism / scope of Bell’s theorem {#nonlocal-realism}

<p class="entry-definition">A nonlocal hidden-variable theory permits dependencies excluded by a Bell-local model. Bell violations rule out the local model under its assumptions; they do not rule out all realism or all hidden variables.</p>
<p class="entry-scope">The local PhysProof result concerns inability of a local hidden-variable account to reproduce specified singlet correlations. An interpretation of quantum mechanics is not selected by that theorem.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Born rule from algorithmic probability {#born-rule-from-bits}

<p class="entry-definition">The Born-rule-from-bits result is an algorithmic dominance comparison: under its computability and prior assumptions, Born probabilities are bounded by C times an algorithmic prior for a suitable positive constant C.</p>
<p class="entry-scope">The factor C and the hypotheses are essential. This is not a derivation of Born probabilities from bare program length, and it does not say each probability is less than the unscaled prior.</p>

<p>Source: <code>PhysProof/Foundations/Probability/BornRuleFromBits.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/Probability/BornRuleFromBits.lean

## No-cloning theorem (constructor form) {#no-cloning}

<p class="entry-definition">The quantum no-cloning theorem forbids one deterministic physical operation from perfectly copying every unknown pure state; distinct nonorthogonal states cannot both be copied, while an orthogonal set can. PhysProof’s constructor theorem currently proves that x↦(x,x) cannot preserve the additive inner product on a direct product S×S for nonzero states. That norm obstruction is not the standard tensor-product copying theorem and should not be cited as its formal proof.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/ConstructorTheory/InformationMedium.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/ConstructorTheory/InformationMedium.lean</a></p>
<p><a href="https://www.preskill.caltech.edu/ph229/notes/chap4_01.pdf" rel="noopener" target="_blank">Source: https://www.preskill.caltech.edu/ph229/notes/chap4_01.pdf</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/ConstructorTheory/InformationMedium.lean

## Task / possible vs impossible (constructor theory) {#constructor-task}

<p class="entry-definition">Constructor theory describes tasks by allowed input-to-output transformations and asks which can be performed repeatedly to arbitrarily high accuracy. PhysProof’s current Task is a single pair of input and output attributes, and a Constructor supplies an exact transformation between them. Its repeatability condition uses the opaque ConstructorRetainsAbility proposition with a named placeholder axiom. The local record has no approximation parameter, so its existence is a model-level possibility statement rather than a complete physical realizability criterion.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">A task states what a machine should do. Establishing that a physical machine can do it repeatedly requires more than writing the input and output specification.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/ConstructorTheory/Task.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/ConstructorTheory/Task.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/ConstructorTheory/Task.lean

## Mass gap as impossibility {#mass-gap-impossibility}

<p class="entry-definition">A mass-gap-as-impossibility formulation describes a task seeking a nonvacuum excitation inside an excluded energy interval. It translates a specified spectral premise into the project’s task language.</p>
<p class="entry-scope">The premise must already establish the gap and the link between tasks and accessible states. Packaging that implication does not construct the four-dimensional Yang–Mills gap itself.</p>

<p>Source: <code>PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean

## Constructor impossibility triangle {#impossibility-triangle}

<p class="entry-definition">The impossibility triangle groups no-cloning, no-signaling and a mass-gap task statement as three members of a project-defined type.</p>
<p class="entry-scope">A theorem enumerating these cases establishes the grouping. It does not independently prove all three physical laws, and the four-dimensional Yang–Mills mass gap remains a separate construction problem.</p>

<p>Source: <code>PhysProof/Foundations/ConstructorTheory/ImpossibilityTriangle.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## The Aware Sun (capacity vs organization) {#aware-sun}

<p class="entry-definition">The Aware Sun study applies AWARENESS to an explicit model associated with the Sun. The modeled positive temperature satisfies Core A2, while its stipulated classifier fails A3.</p>
<p class="entry-scope">The negative theorem is about that chosen model. It does not prove that the physical Sun has no possible intrinsic encoding or classifier, and it takes no position that the Sun is conscious.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Sun.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Margolus-Levitin / Lloyd bound {#margolus-levitin}

<p class="entry-definition">The Margolus–Levitin bound gives τ≥πℏ/(2(E−E0)) for orthogonalization under a time-independent Hamiltonian bounded below, with E the initial mean energy.</p>
<p class="entry-scope">The energy is measured above the ground state. Translating orthogonalizations into useful computer operations adds modeling assumptions; the bound alone is not an implementation-independent throughput measurement.</p>

<p>Source: <code>PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean</code></p>
<p class="entry-references"><a href="https://arxiv.org/abs/2301.10063" target="_blank" rel="noopener">Primary reference 1</a></p>


Source review needs renewal · source changed: PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean

## Gaussian measure / generating functional {#gaussian-measure}

<p class="entry-definition">A Gaussian measure has Gaussian distributions under continuous linear observations. In finite dimensions it is characterized by a mean and positive-semidefinite covariance.</p>
<p class="entry-scope">For a Gaussian probability measure on an infinite-dimensional separable Hilbert space, covariance must satisfy appropriate trace-class conditions. Formal field covariances can instead require a distribution-space realization; an arbitrary positive operator is not enough.</p>

<p>Source: <code>PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean</code></p>


Source review needs renewal · source changed: PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean

## Bravais / reciprocal lattice / Brillouin zone {#bravais-lattice}

<p class="entry-definition">A Bravais lattice consists of all integer combinations of a linearly independent basis aᵢ. Its reciprocal basis satisfies ⟨bᵢ,aⱼ⟩=2πδᵢⱼ in the convention used here. The first Brillouin zone is the Wigner–Seitz cell around zero in the reciprocal lattice: points at least as close to zero as to any other reciprocal-lattice point. PhysProof encodes these constructions and the reciprocal-duality relation.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">A repeating grid describes positions; its reciprocal grid describes compatible wavevectors. A Brillouin zone is a particular fundamental cell, not just any smallest repeating tile.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/CondensedMatter/CrystalLattice.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/CondensedMatter/CrystalLattice.lean</a></p>

Source review needs renewal · source changed: PhysProof/Physics/CondensedMatter/CrystalLattice.lean

## Bloch's theorem / band structure {#bloch-theorem}

<p class="entry-definition">Bloch’s theorem decomposes suitable periodic Hamiltonians into quasimomentum sectors, with wavefunctions of the form e^{ik·x}uₖ(x) and lattice-periodic uₖ. Sector energies form bands. PhysProof’s BlochTheory module currently records periodic factors and ordered band functions; those records alone are not a spectral decomposition theorem for an arbitrary periodic Hamiltonian. Ordering does not exclude degeneracies or crossings, and pointwise band separation differs from a global gap.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/CondensedMatter/BlochTheory.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/CondensedMatter/BlochTheory.lean</a></p>

Source review needs renewal · source changed: PhysProof/Physics/CondensedMatter/BlochTheory.lean

## Band gap {#band-gap}

<p class="entry-definition">A band gap is an energy interval absent from a crystal’s electronic band spectrum. Its location relative to occupied states matters for transport and insulating behavior.</p>
<p class="entry-scope">PhysProof’s finite-spectrum model shares a predicate with its mass-gap interface. A definitional identification in that model does not equate semiconductor band physics with a relativistic vacuum mass gap.</p>

<p>Source: <code>PhysProof/Physics/CondensedMatter/BandGap.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/CondensedMatter/BandGap.lean

## Tight-binding / SSH model {#tight-binding}

<p class="entry-definition">Tight-binding approximates a quantum system using localized orbitals, hopping amplitudes and on-site energies. PhysProof builds a finite Hermitian matrix for an open SSH chain with alternating hoppings and turns it into a self-adjoint operator. Its gap theorem gives an existential interval above zero for N>1 and unequal hoppings. This does not supply a universal gap size: boundaries, chain length and the difference between finite-chain and bulk spectra matter.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">Orbitals act like sites between which an electron can hop. The hopping picture is an approximation to a physical material, and edge states can change the finite-chain spectrum.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/CondensedMatter/TightBinding.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/CondensedMatter/TightBinding.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/CondensedMatter/BandGap.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/CondensedMatter/BandGap.lean</a></p>

Source review needs renewal · source changed: PhysProof/Physics/CondensedMatter/TightBinding.lean; source changed: PhysProof/Physics/CondensedMatter/BandGap.lean

## Georgi-Glashow SU(5) model {#georgi-glashow-su5}

<p class="entry-definition">The Georgi–Glashow model embeds the appropriate Standard Model gauge-group quotient into SU(5), organizing a generation into 5̄⊕10 and introducing additional heavy gauge bosons.</p>
<p class="entry-scope">The map from the unquotiented SU(3)×SU(2)×U(1) product has a discrete kernel in the stated convention; only its induced quotient map is injective. Proton-decay predictions depend on the model and scales.</p>

<p>Source: <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/GUT/GeorgiGlashow.lean

## Spin(10) GUT / Baez-Huerta diagram {#spin10-gut}

<p class="entry-definition">Spin(10) grand unification places a generation, including a right-handed-neutrino degree of freedom, in a 16-dimensional chiral spinor. The mathematical framework includes SU(5) and Pati–Salam routes. PhysProof defines Spin10 as a Clifford spin group and both maps as homomorphisms, not axioms. The SU(5) map <code>inclSU5_Spin10</code> is <code>GUTStandardModelSpinDiagram.su5Spin10</code>: the continuous lift, through the covering Spin(10) → SO(10), of SU(5)’s real action on $\mathbb{C}^5\cong\mathbb{R}^{10}$, followed by a fixed coordinate change, and it is proved injective. The Pati–Salam map <code>inclPS_Spin10</code> on SU(4)×SU(2)×SU(2) has kernel exactly $\{1,(-I_4,-I_2,-I_2)\}$. The two routes from the Standard Model group into Spin(10) agree by theorem when the Pati–Salam route uses the corrected map <code>betaPlus</code> (<code>baez_huerta_commutative</code>; <code>baez_huerta_commutative_axiom</code> keeps its old name but is also a proved theorem); with the legacy map <code>inclSM_PS</code> they differ (<code>baez_huerta_legacy_inclSM_PS_ne</code>). In Spin10Model the branching of the 16 is still only dimension arithmetic, and group maps are not fermion representations or dynamics.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/d1e7780fc2626629b561abfc788240c4de5af4c3/item/PhysProof/Physics/GUT/Spin10Model.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/GUT/Spin10Model.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/d1e7780fc2626629b561abfc788240c4de5af4c3/item/PhysProof/Physics/GUT/GUTStandardModelSpinDiagram.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/GUT/GUTStandardModelSpinDiagram.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/d1e7780fc2626629b561abfc788240c4de5af4c3/item/PhysProof/Algebra/LieGroup/SpecialUnitarySpinLift.lean" rel="noopener" target="_blank">Source: PhysProof/Algebra/LieGroup/SpecialUnitarySpinLift.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/d1e7780fc2626629b561abfc788240c4de5af4c3/item/PhysProof/Physics/GUT/PatiSalamHyperchargeCandidate.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/GUT/PatiSalamHyperchargeCandidate.lean</a></p>
<p><a href="https://arxiv.org/html/0904.1556v2" rel="noopener" target="_blank">Source: https://arxiv.org/html/0904.1556v2</a></p>

Source reviewed 2026-11-16 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, docstrings and module headers at the recorded revision, for the PhysProof-scope sentences that this revision changes and the unchanged PhysProof sentences of the same entry. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay, compiler run, axiom census or independent confirmation of imported dependencies; purity statements rest on the assert_pure_kernel guards in the sources.

## Pati-Salam model {#pati-salam}

<p class="entry-definition">The Pati–Salam model uses SU(4)c×SU(2)L×SU(2)R, with a specified quotient where appropriate, organizing leptons with quark color and treating left and right weak sectors separately.</p>
<p class="entry-scope">Its Lie algebra has dimension 21, compared with SU(5)’s 24. These are different subgroup routes into Spin(10), not a simple sequence in which Pati–Salam is larger than SU(5).</p>

<p>Source: <code>PhysProof/Physics/GUT/PatiSalam.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/GUT/PatiSalam.lean

## Fermion generation {#fermion-generation}

<p class="entry-definition">A fermion generation is one repeated family of quarks and leptons: an up-type quark, a down-type quark, a charged lepton and a neutrino, with the corresponding color and chiral degrees of freedom. The minimal Standard Model has 15 Weyl components per family; adding a right-handed neutrino gives 16. Spin(10) models organize those 16 in a chiral spinor. PhysProof checks associated dimension sums; those sums do not establish the representation branching or explain why there are three observed families.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/GUT/Spin10Model.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/GUT/Spin10Model.lean</a></p>
<p><a href="https://arxiv.org/html/0904.1556v2" rel="noopener" target="_blank">Source: https://arxiv.org/html/0904.1556v2</a></p>

Source review needs renewal · source changed: PhysProof/Physics/GUT/Spin10Model.lean

## Anomaly coefficient / Dynkin index {#anomaly-coefficient}

<p class="entry-definition">A gauge-anomaly coefficient measures a representation’s contribution to a specified quantum anomaly. For a chiral gauge theory the relevant gauge anomalies must cancel for consistency.</p>
<p class="entry-scope">The quadratic Dynkin index and cubic anomaly coefficient are different invariants. The kind of anomaly and normalization must be specified; anomaly cancellation alone is not sufficient to prove the entire model consistent.</p>

<p>Source: <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/GUT/AnomalyCancellation.lean

## Higgs mechanism / symmetry breaking / VEV {#higgs-symmetry-breaking}

<p class="entry-definition">In the Higgs mechanism, a scalar vacuum configuration changes the organization of excitations and can give masses to gauge bosons associated with broken directions.</p>
<p class="entry-scope">Unbroken generators remain in the stabilizer, while the broken directions acquire the corresponding masses in the model. Gauge fixing, Elitzur’s theorem and gauge-invariant descriptions require care; a classical VEV picture is not the whole quantum argument.</p>

<p>Source: <code>PhysProof/Physics/GUT/SymmetryBreaking.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/GUT/SymmetryBreaking.lean

## Coupling running / gauge coupling unification {#coupling-unification}

<p class="entry-definition">Coupling unification asks whether appropriately normalized gauge couplings meet at a common high-energy scale after running under a specified particle content and renormalization scheme.</p>
<p class="entry-scope">A model’s unification condition is not evidence that nature satisfies it. Threshold corrections, extra matter and loop order affect the extrapolation; no universal meeting scale follows from the definition.</p>

<p>Source: <code>PhysProof/Physics/GUT/CouplingUnification.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Weinberg (weak mixing) angle {#weinberg-angle}

<p class="entry-definition">The weak mixing angle describes the neutral electroweak-field mixture that yields the photon and Z boson. In PhysProof’s GUT-normalized inverse-coupling convention, sin²θW=3α₂⁻¹/(5α₁⁻¹+3α₂⁻¹). Equal positive couplings give 3/8. The MZ example evaluates recorded inverse couplings 59.0 and 29.57 to about 0.2312; it does not derive those values by running down from unification. Beyond tree level, quoted weak mixing angles depend on the renormalization convention.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/GUT/CouplingUnification.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/GUT/CouplingUnification.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Proton decay {#proton-decay}

<p class="entry-definition">Proton decay is a hypothetical baryon-number-violating process predicted by some theories beyond the Standard Model. In SU(5)-type models, heavy gauge-boson exchange can generate dimension-six interactions, with an approximate lifetime scaling as Mₓ⁴ when other factors are fixed. The scale and dominant channel depend on the model. PhysProof records a scaling formula; its operator-dimension example checks only the numerical inequality 6>4. It does not construct the effective operator or prove that physical protons decay.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/GUT/GeorgiGlashow.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/GUT/GeorgiGlashow.lean</a></p>

Source review needs renewal · source changed: PhysProof/Physics/GUT/GeorgiGlashow.lean

## Asymptotic freedom {#asymptotic-freedom}

<p class="entry-definition">Asymptotic freedom is the decrease of a running coupling toward zero at high energy. Pure nonabelian Yang–Mills theory has this behavior; with matter, it depends on the matter content.</p>
<p class="entry-scope">Nonabelian symmetry alone is not sufficient for asymptotic freedom. The validation module compares specified running-coupling bounds with cited values; it is not a construction of the continuum mass gap.</p>

<p>Source: <code>PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean

## Glueball {#glueball}

<p class="entry-definition">A glueball is a bound state made from gauge-field excitations in a confining theory. Pure-gauge lattice calculations predict a spectrum of glueball masses.</p>
<p class="entry-scope">The recorded lattice values are numerical theory inputs, not direct glueball measurements and not a proof of continuum Yang–Mills existence. Agreement with a positivity bound is a limited consistency check.</p>

<p>Source: <code>PhysProof/Validation/ParticlePhysics/GlueballTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/ParticlePhysics/GlueballTest.lean

## QCD / strong-force binding (proton mass) {#qcd-binding}

<p class="entry-definition">QCD describes the strong interaction. Most of a nucleon’s mass comes from strong-interaction dynamics rather than simply adding current-quark masses.</p>
<p class="entry-scope">A detailed mass decomposition depends on scheme, scale and definitions. Pure Yang–Mills mass-gap results, confinement, quark dynamics and residual nuclear forces are related but distinct; no fixed percentage or full hadron-mass derivation is asserted here.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Boltzmann brain {#boltzmann-brain}

<p class="entry-definition">A Boltzmann brain is a hypothetical observer-like fluctuation in cosmological probability models. Whether such fluctuations dominate depends on assumed rates, measures and long-time dynamics. PhysProof proves periodicity and a nonempty numerical window, but its periodic_and_BB_safe capstone does not prove that the model’s actual period lies in that window. A separate count lemma bounds fluctuations when a suitable period inequality and positive rate/volume are supplied.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannBrainBound.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannBrainBound.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Cosmology/CyclicUniverse/FineTuning.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Cosmology/CyclicUniverse/FineTuning.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Quantum recurrence / exact periodicity {#quantum-recurrence}

<p class="entry-definition">Evolution under a fixed finite-dimensional self-adjoint Hamiltonian returns arbitrarily close to its initial state. Exact periodicity is stronger: commensurable occupied energies give a vector period, while commensurable occupied energy differences give a ray period up to global phase. PhysProof proves its exact-period result from integer-multiple energies. Rational relations and zero coefficients matter; a phase orbit need not fill the entire torus.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Cosmology/CyclicUniverse/Spectrum.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Cosmology/CyclicUniverse/Spectrum.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Cosmology/CyclicUniverse/Periodicity.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Cosmology/CyclicUniverse/Periodicity.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Commensurable spectrum {#commensurable-spectrum}

<p class="entry-definition">A set of energies is commensurable when they are integer multiples of a common nonzero energy scale. With ℏ=1 this gives a vector-evolution period 2π/ω.</p>
<p class="entry-scope">For physical state rays it is energy differences that matter; an overall phase is unobservable. A necessity claim must refer to occupied components and distinguish vector equality from equality up to phase.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/Periodicity.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Quantum Boltzmann entropy / Past Hypothesis {#quantum-boltzmann-entropy}

<p class="entry-definition">For genuine mutually orthogonal macrostate projectors, quantum Boltzmann entropy can be written ∑ₐpₐ log dₐ, the expected logarithmic macrospace dimension. It is different from Shannon entropy of the weights. PhysProof uses this formula, but its Coarsegraining record currently imposes only Hermiticity and a sum-to-identity condition; it does not require projectors or connect the dimension labels to ranks. Probability and macrospace interpretations therefore need additional conditions. A zero value alone does not identify a physical big bang.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Past Hypothesis {#past-hypothesis}

<p class="entry-definition">The Past Hypothesis posits a special low-entropy initial macrostate to explain the observed thermodynamic arrow of time.</p>
<p class="entry-scope">The cyclic-universe model studies a stronger case with zero coarse-grained entropy in a one-dimensional macrostate. Proving that conditional minimum does not explain why the universe began there or remove the initial-state assumption.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/FineTuning.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## de Sitter horizon / Gibbons–Hawking entropy {#de-sitter}

<p class="entry-definition">de Sitter spacetime is a maximally symmetric positive-curvature solution with positive cosmological constant. In its semiclassical horizon description, T=H/(2π) and S=A/(4G), using c=ℏ=kB=1. PhysProof’s DeSitterPatch stores positive H and G and defines these thermodynamic quantities; its identities verify relations among those definitions. It does not construct the spacetime or derive a map from a finite quantum state to that geometry.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Cosmology/CyclicUniverse/DeSitterConstraints.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Cosmology/CyclicUniverse/DeSitterConstraints.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Banks–Fischler holographic dimension ($D = e^S$) {#banks-fischler-dimension}

<p class="entry-definition">The Banks–Fischler finite-dimensional picture relates a horizon’s dimensionless entropy S to an effective number of states through D≈e^S. It is a conjectural interpretation of horizon entropy.</p>
<p class="entry-scope">S here uses natural logarithms, not bits; S bits would give 2^S states. A real-valued exponential formula is not by itself construction of an integer-dimensional Hilbert space or proof that our universe has that dimension.</p>

<p>Source: <code>PhysProof/Physics/Cosmology/CyclicUniverse/DeSitterConstraints.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## State-vector realism (Mad-dog Everettianism) {#state-vector-realism}

<p class="entry-definition">In the state-vector-realist program discussed by the cyclic-universe paper, a Hilbert-space state and its Hamiltonian dynamics are treated as fundamental, while spacetime and subsystem structure must be recovered. This is a philosophical and modeling stance, not a Lean theorem or a universal definition shared by all interpretations. PhysProof studies a conditional finite-dimensional model and specified thermodynamic formulas; the physical coarsegraining and state-to-spacetime map remain additional open requirements.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/Papers/quantum-cyclic-universe/index.html" rel="noopener" target="_blank">Source: Papers/quantum-cyclic-universe/index.html</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Cosmology/CyclicUniverse/DeSitterConstraints.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Cosmology/CyclicUniverse/DeSitterConstraints.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Wheeler-DeWitt minisuperspace / problem of time {#wdw-minisuperspace}

<p class="entry-definition">The Wheeler–DeWitt equation is a quantum Hamiltonian constraint ĤΨ=0. A minisuperspace model restricts geometry to finitely many variables; PhysProof uses the scale factor a and a chosen equation −Ψ″+U(a)Ψ=0 with U(a)=ka²−Λa⁴/3. This choice suppresses factor-ordering and additional-matter issues. The local potential identities are proved, while Page–Wootters, no-boundary and time-interpretation bridges remain opaque placeholders. ĤΨ=0 does not mean Ĥ is the zero operator or forbid every internal-time description.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Quantum/WheelerDeWitt.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Quantum/WheelerDeWitt.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Jacobson derivation: Einstein equations as an equation of state {#einstein-from-thermodynamics}

<p class="entry-definition">Jacobson’s equation-of-state argument relates local horizon entropy, Unruh temperature and the Clausius relation to Einstein’s field equation under local-equilibrium and geometric assumptions. PhysProof proves a local Ricci–stress relation up to an undetermined scalar multiple of the metric from its stated Clausius premise. In the physical argument, stress-energy conservation and the Bianchi identity determine the remaining term up to a cosmological constant; the local algebraic result alone does not establish that differential step.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/Quantum/JacobsonDerivation.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/Quantum/JacobsonDerivation.lean</a></p>
<p><a href="https://arxiv.org/html/gr-qc/9504004v2" rel="noopener" target="_blank">Source: https://arxiv.org/html/gr-qc/9504004v2</a></p>

Source review needs renewal · source changed: PhysProof/Physics/Quantum/JacobsonDerivation.lean

## GW150914 {#gw150914}

<p class="entry-definition">GW150914 was the first directly detected gravitational-wave event, consistent with a binary black-hole merger. Its inferred masses and spins depend on waveform models and come with uncertainties.</p>
<p class="entry-scope">PhysProof stores selected published values as rational benchmark inputs. Comparing central mass squares alone omits spin and uncertainty propagation and therefore does not establish the full horizon-area increase measurement.</p>

<p>Source: <code>PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean

## Self-organized criticality {#self-organized-criticality}

<p class="entry-definition">Self-organized criticality describes models whose driven dynamics approach scale-invariant avalanche behavior without externally tuning a control parameter to a critical value.</p>
<p class="entry-scope">Power-law observations can motivate such models, including solar-flare studies, but a power law alone does not prove that mechanism or establish that the Sun permanently occupies a unique critical state.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Sun.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Gaia hypothesis {#gaia-hypothesis}

<p class="entry-definition">Gaia hypotheses study how life and the atmosphere, oceans and rocks can participate in feedbacks affecting planetary conditions. Daisyworld is a toy example of temperature regulation through albedo feedback.</p>
<p class="entry-scope">The toy model shows a possible mechanism under its assumptions. It does not establish that every biological feedback is stabilizing, that Earth always remains habitable or that the planet has foresight.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Fine-structure constant ($\alpha$) {#fine-structure-constant}

<p class="entry-definition">The fine-structure constant α=e²/(4πε0ℏc) is a dimensionless electromagnetic coupling. Quoted low-energy adjusted values must specify their edition and uncertainty; effective couplings also run with scale.</p>
<p class="entry-scope">PhysProof stores selected reported numbers as rational inputs and checks interval relations. Disjoint one-sigma intervals are not by themselves a calibrated significance test of an inter-edition shift.</p>

<p>Source: <code>PhysProof/Validation/FundamentalConstantsTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/FundamentalConstantsTest.lean

## Planck 2018 results {#planck-2018}

<p class="entry-definition">Planck 2018 reports cosmological inferences from the cosmic microwave background under stated models and data combinations. Values such as H0 depend on that inference model.</p>
<p class="entry-scope">The 2.7255 K CMB monopole temperature is the rounded Fixsen literature estimate using COBE/FIRAS and other temperature evidence, not a new Planck temperature determination. Proved disjointness of two encoded intervals is distinct from a complete statistical analysis of the Hubble tension.</p>

<p>Source: <code>PhysProof/Validation/CosmologyGravity/CMBTest.lean</code></p>
<p class="entry-references"><a href="https://arxiv.org/abs/1807.06209" target="_blank" rel="noopener">Primary reference 1</a> · <a href="https://arxiv.org/abs/0911.1955" target="_blank" rel="noopener">Primary reference 2</a></p>


Source review needs renewal · source changed: PhysProof/Validation/CosmologyGravity/CMBTest.lean

## Bit {#bit-unit}

<p class="entry-definition">A bit is a binary digit and also an information unit: selecting between two equally probable alternatives has one bit of surprisal.</p>
<p class="entry-scope">Logical information units should be distinguished from physical storage. Thermal erasure and entropy-capacity bounds require their physical hypotheses; not every region or operation obeys an unconditional one-line bit-cost rule.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Qubit {#qubit}

<p class="entry-definition">A qubit is a quantum system with a two-dimensional complex state space. A pure state is a ray represented by α|0⟩+β|1⟩ with |α|²+|β|²=1; mixed states use 2×2 density matrices.</p>
<p class="entry-scope">The Born rule supplies outcome probabilities for a chosen measurement. Some entangled states and measurement choices violate CHSH; not every pair of qubits or every entangled mixed state does so.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Formal proof / theorem / axiom {#formal-proof-axiom}

<p class="entry-definition">In Lean, a formal proof is a term with the proposition as its type, checked relative to the kernel’s rules and the declarations it uses. An axiom is an admitted declaration without a proof body; <code>#print axioms</code> exposes transitive axiom dependencies. A well-typed proof can still concern a weak, vacuous or conditional statement. PhysProof’s audits check for such issues, but automated checks do not replace inspection of the theorem’s exact meaning.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">The kernel checks how the logical pieces fit together. It does not determine whether the chosen premises describe nature or whether the formal statement captures the intended claim.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/AGENTS.md" rel="noopener" target="_blank">Source: AGENTS.md</a></p>
<p><a href="https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/" rel="noopener" target="_blank">Source: https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/</a></p>

Source review needs renewal · source changed: AGENTS.md

## Existential / universal quantifier {#quantifiers}

<p class="entry-definition">An existential proposition ∃x, P(x) asserts a witness with property P; a universal proposition ∀x, P(x) asserts P for every value of the stated type.</p>
<p class="entry-scope">Quantifier domains and hypotheses determine the claim. A universal statement over an empty type is vacuous; an existential needs an actual witness. Physics principles have differing logical forms and must be read from their precise statements.</p>

<p>Source: <code>AGENTS.md</code></p>


Source review needs renewal · source changed: AGENTS.md

## Computability / decidability {#computability-decidability}

<p class="entry-definition">A function is computable when an effective algorithm in the stated model computes its values. A decision problem is decidable when a total algorithm always returns the correct yes/no answer. Undecidability concerns the whole input family, not failure on every individual instance. For example, Cubitt–Pérez-García–Wolf construct families of two-dimensional lattice Hamiltonians whose gapped/gapless thermodynamic-limit behavior is undecidable. That result is not a claim that every finite-matrix gap calculation is undecidable.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean</a></p>
<p><a href="https://arxiv.org/abs/1502.04573v5" rel="noopener" target="_blank">Source: https://arxiv.org/abs/1502.04573v5</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean

## Halting problem {#halting-problem}

<p class="entry-definition">The halting problem asks whether a given program halts on a given input. No total computable procedure solves it for every program-input pair in a universal effective model.</p>
<p class="entry-scope">Reductions from halting establish many other undecidability results. Not every undecidable problem has the same degree of unsolvability or is reducible back to halting; stronger undecidability degrees exist.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Turing machine / Turing-complete {#turing-machine}

<p class="entry-definition">A Turing machine has finite control and an unbounded tape, with effective rules for reading, writing and moving. Turing-completeness means the ability to simulate universal computation with unbounded resources in the chosen model. PhysProof’s Brainfuck-to-register-machine simulation starts at zero and requires a program of at most 256 instructions, well-formed register references, a valid final program counter and register values below 256 throughout the trace. This is a conditional simulation, not by itself an unrestricted universality theorem.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/ItFromBit/RegisterMachine.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/ItFromBit/RegisterMachine.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/ItFromBit/TuringComplete.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/ItFromBit/TuringComplete.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/ItFromBit/RegisterMachine.lean; source changed: PhysProof/Foundations/ItFromBit/TuringComplete.lean

## Register machine (Minsky machine) {#register-machine-model}

<p class="entry-definition">A register machine stores natural numbers in finitely many registers and follows a finite instruction program. PhysProof uses increment, decrement-or-branch-if-zero and halt, with an explicit program counter. Its fuel-bounded runner returns a halted state or reports exhaustion; exhaustion does not establish divergence. The separate Brainfuck simulation requires register values to remain below 256, because its encoding uses byte cells. General register-machine universality should be distinguished from that restricted simulation.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">A desk of tally counters and a small instruction sheet can describe computation. The counters are unbounded in the abstract model; a byte encoding adds an important bound.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/ItFromBit/RegisterMachine.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/ItFromBit/RegisterMachine.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/ItFromBit/TuringComplete.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/ItFromBit/TuringComplete.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/ItFromBit/RegisterMachine.lean; source changed: PhysProof/Foundations/ItFromBit/TuringComplete.lean

## Computational complexity (vs Kolmogorov) {#computational-complexity}

<p class="entry-definition">Computational complexity studies resources such as time and memory as functions of encoded input size. Polynomial-time and exponential-time bounds describe asymptotic growth, not a guarantee of practical speed. This differs from description complexity: a short program can take a long time to run, and copying a supplied incompressible string can be quick even though describing it from scratch is costly. Every bound needs a computation model and an input convention.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/Complexity/PolyTime.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/Complexity/PolyTime.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/Complexity/PolyTime.lean; source changed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean

## P versus NP {#p-vs-np}

<p class="entry-definition">P consists of decision problems decidable in polynomial time; NP consists of those with polynomially checkable, polynomial-length certificates for yes instances. P⊆NP, and whether equality holds is open.</p>
<p class="entry-scope">PhysProof states the conjecture and develops machine, verifier, counting and reduction infrastructure. Finite search-versus-checking measurements cannot establish an asymptotic separation, and not all NP search must be brute force.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/PolyTime.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/Complexity/PolyTime.lean

## NP-completeness (Cook–Levin, 3-SAT) {#np-completeness}

<p class="entry-definition">A decision problem is NP-complete if it lies in NP and every NP problem polynomial-time many-one reduces to it. Solving one NP-complete problem in polynomial time would imply P=NP.</p>
<p class="entry-scope">Cook–Levin establishes SAT’s completeness in the standard theory. PhysProof’s machine encodings, local reductions and counting results have their own explicit scope; a partial construction or finite SAT experiment is not a proof of P versus NP.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/CookLevin/Model.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## phase transition (random 3-SAT, easy–hard–easy) {#phase-transition}

<p class="entry-definition">For random k-SAT, a satisfiability threshold describes a rapid change from mostly satisfiable to mostly unsatisfiable formulas as clause density increases. Sharpness of a size-dependent transition is distinct from existence and value of a limiting density constant.</p>
<p class="entry-scope">PhysProof proves first-moment bounds and records finite solver experiments. Its 3-SAT limiting-threshold claim remains separate; easy–hard–easy behavior for one solver is not evidence resolving P versus NP.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/RandomSAT.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/Complexity/RandomSAT.lean

## Information content (surprisal) {#surprisal}

<p class="entry-definition">For a positive probability p, surprisal is −log p, in bits for base two or nats for the natural logarithm. Smaller probability gives greater surprisal.</p>
<p class="entry-scope">At p=0 the information-theoretic value is treated as infinite; totalized real-log library definitions may differ outside their positivity hypotheses. Code lengths also require integer coding or asymptotic conventions.</p>

<p>Source: <code>PhysProof/Foundations/InformationTheory/ShannonEntropy.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Shannon entropy {#shannon-entropy}

<p class="entry-definition">For a finite probability distribution p, Shannon entropy is H(p)=−∑ᵢpᵢ log pᵢ, with 0 log 0 interpreted as 0. Natural logarithms give nats; division by ln 2 gives bits. It is expected surprisal. PhysProof proves nonnegativity and the finite-alphabet maximum bound. Under suitable lossless coding assumptions, bit entropy lower-bounds expected code length; it is not an exact integer code length for each outcome.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">Frequent outcomes can receive short codewords and rare outcomes longer ones. Entropy describes the average coding limit under the source model, not a guarantee that every message compresses.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/InformationTheory/ShannonEntropy.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/InformationTheory/ShannonEntropy.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/InformationTheory/SourceCoding.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/InformationTheory/SourceCoding.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Maximum-entropy principle (uniform maximizes) {#max-entropy-uniform}

<p class="entry-definition">Among distributions on a fixed nonempty alphabet of n symbols, H(p)≤log n, and the uniform distribution attains log n. Equality holds only for the uniform distribution. PhysProof’s named maximization theorem proves the bound and attainment; uniqueness requires the corresponding strictness argument. Additional constraints, such as a prescribed mean energy, generally change which distribution maximizes entropy.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">A fair die has maximal entropy among distributions on those six faces. This statement is about a fixed set of alternatives without extra constraints.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/InformationTheory/ShannonEntropy.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/InformationTheory/ShannonEntropy.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Cross-entropy {#cross-entropy}

<p class="entry-definition">For finite distributions p and q, cross-entropy is H(p,q)=−∑ᵢpᵢ log qᵢ. When q is positive wherever p is positive, it equals H(p)+Dkl(p∥q); PhysProof’s core theorem assumes full support of q. It measures expected ideal log-loss under p when using q. If q assigns zero probability to a possible outcome, the standard extended-value cost is infinite, unlike an unqualified totalized real-log expression.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">Using the wrong probability model adds an expected coding penalty. Actual binary codewords also need integer lengths and coding assumptions.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Kullback–Leibler divergence (Gibbs' inequality) {#kl-divergence}

<p class="entry-definition">For finite distributions, Dkl(p∥q)=∑ᵢpᵢ log(pᵢ/qᵢ), with the usual zero-mass conventions. It is nonnegative and vanishes exactly when p=q. It is asymmetric and is not a distance metric. PhysProof’s real-valued core results assume full support of q; if q vanishes where p is positive, standard KL is infinite. Natural logarithms give nats, while base-two logarithms give bits.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">KL is the expected ideal coding penalty for using q when outcomes follow p. It measures mismatch within a specified model, not every kind of scientific error.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## prefix-free code {#prefix-free-code}

<p class="entry-definition">A prefix-free code is a set of strings in which no distinct codeword is a prefix of another. It allows instantaneous parsing and implies the Kraft bound on codeword lengths.</p>
<p class="entry-scope">A bound on lengths alone does not make an arbitrary supplied string family prefix-free. Kraft’s converse constructs a code with admissible lengths; inspect whether a local structure carries actual prefix-freeness, only the length bound or both.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## noiseless source-coding theorem {#source-coding-theorem}

<p class="entry-definition">For a finite source and suitable lossless binary coding, entropy H lower-bounds expected code length L; a Shannon construction can achieve H≤L&lt;H+1. Block coding refines the per-symbol overhead.</p>
<p class="entry-scope">The alphabet, probabilities, coding class and logarithm base matter. A local theorem about Kraft-admissible lengths is not by itself an explicit implementation of codewords and a decoder.</p>

<p>Source: <code>PhysProof/Foundations/InformationTheory/SourceCoding.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Shannon code {#shannon-code}

<p class="entry-definition">For positive probabilities, Shannon code lengths are ℓ(i)=ceil(−log₂ pᵢ). Their expected length lies between H and H+1, and the lengths satisfy Kraft’s bound.</p>
<p class="entry-scope">Kraft-admissible lengths support existence of a prefix code. They are not themselves an explicit codeword construction or a proof that arbitrary words of those lengths are prefix-free.</p>

<p>Source: <code>PhysProof/Foundations/InformationTheory/SourceCoding.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## universal Turing machine / universal interpreter {#universal-interpreter}

<p class="entry-definition">A universal interpreter can simulate each program in a specified effective model from an encoding. An optimal description machine additionally provides the additive-overhead property used for Kolmogorov complexity.</p>
<p class="entry-scope">A record named UniversalInterpreter carrying only an evaluation function does not prove universality. Each simulation theorem must supply its encoding, effectiveness and correctness assumptions.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean

## invariance theorem (Kolmogorov) {#kolmogorov-invariance}

<p class="entry-definition">The invariance theorem bounds the difference between description complexities for two optimal universal machines by a machine-dependent additive constant.</p>
<p class="entry-scope">The required optimality is more than bare Turing universality. PhysProof separately studies a least-index complexity for one numbering in KolmogorovUncomputable; its uncomputability does not establish additive optimality for that numbering.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean; source changed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean

## asymptotic additive constant (up to $O(1)$) {#asymptotic-additive-constant}

<p class="entry-definition">An additive O(1) difference means a difference bounded independently of input size in the stated asymptotic domain. It captures fixed encoding or interpreter overhead.</p>
<p class="entry-scope">It does not make two quantities equal or their relative error small unless they grow appropriately. Kolmogorov invariance requires optimal machines and a specified complexity convention.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean

## Solomonoff prior (universal a priori probability) {#solomonoff-prior}

<p class="entry-definition">A universal a priori semimeasure weights programs by a factor such as 2 to the minus their prefix-code length. The exact definition distinguishes complete outputs from programs whose output begins with a specified string.</p>
<p class="entry-scope">PhysProof defines an output-weight sum and packages a dominance premise in <code>ComputableMeasure</code>. Its theorem rearranges that premise; the full universality theorem is not established by this packaging. See the Solomonoff prior entry.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## AIXI / universal artificial intelligence {#aixi}

<p class="entry-definition">AIXI combines a universal algorithmic environment mixture with expected-reward maximization. It is an uncomputable theoretical agent defined relative to a prior, horizon or discount and reward setup.</p>
<p class="entry-scope">Optimality claims are relative to that formal decision criterion, not a guarantee of best performance in every environment. PhysProof’s prior-related lemmas do not constitute a runnable AIXI implementation.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## compression progress {#compression-progress}

<p class="entry-definition">Compression progress rewards improvement in a compressor’s description of the same data. With C(s,n) the cost assigned by compressor stage s to the first n symbols, PhysProof defines the next reward as C(t,t+1)−C(t+1,t+1). Its accounting and scheduling results apply to supplied cost tables; they do not construct a learner that maximizes future reward or establish a psychological law. This formalizes part of Schmidhuber’s proposed learning-progress criterion.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">After understanding old notes, a student may describe the same content more briefly. The saved length is the reward; the analogy assumes that the shorter description still captures the data.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/InformationTheory/CompressionProgress.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/InformationTheory/CompressionProgress.lean</a></p>
<p><a href="https://arxiv.org/abs/0812.4360v2" rel="noopener" target="_blank">Source: https://arxiv.org/abs/0812.4360v2</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Bayesian surprise (information gain) {#bayesian-surprise}

<p class="entry-definition">The Kullback–Leibler divergence $D_{\mathrm{KL}}(\text{posterior} \,\|\, \text{prior})$ that a single observation induces on a finite set of hypotheses (Itti and Baldi; the S4.3 reward of Schmidhuber's 2009 essay). In <code>PhysProof/Foundations/InformationTheory/BayesMixture.lean</code> it is <code>bayesSurprise</code> for a finite joint and <code>infoGain</code> for a Bayes mixture. Two results, both textbook (Lindley 1956) and labelled so in the file: its expectation under the joint's own outcome law is the <a href="#mutual-information">mutual information</a> (<code>expected_bayesSurprise_eq_mutualInfo</code>), and that expected reward is zero exactly when every hypothesis of positive prior weight gives the same outcome law (<code>boring_iff_live_hypotheses_agree</code>). In <code>CuriosityRewards.lean</code>, a punchline that every hypothesis treats deterministically, and that was not already certain, pays its <a href="#surprisal">surprisal</a> the first time and exactly zero when retold (<code>known_joke_not_funny</code>), while one noisy punchline still pays when retold (<code>retold_noisy_still_informative</code>, a kernel-checked witness); and on one finite mixture an error-type reward (expected surprisal) and an improvement-type reward (expected information gain) rank a noise channel and an informative channel in opposite orders (<code>expected_surprisal_and_expected_infoGain_rank_oppositely</code>, an existential). Every expectation here is the learner's own; none is a claim about the world. See <a href="#kl-divergence">KL divergence</a>, <a href="#compression-progress">compression progress</a> and <a href="/learning-curve" target="_blank">The Steepness of the Learning Curve, Compiled</a>.</p>
<!--P:bayesian-surprise--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" stroke-width="1.4" x1="8" x2="72" y1="64" y2="64"></line><path d="M8 50 C 20 46, 28 44, 40 44 C 52 44, 60 46, 72 50" stroke="var(--fg-dim)"></path><path d="M8 63 C 30 62, 36 20, 46 20 C 54 20, 56 62, 72 63" stroke="var(--heading)"></path><path d="M24 34 l10 -8" stroke="var(--ok)" stroke-width="2.4"></path><path d="M29 25 l5 1 -1 5" stroke="var(--ok)" stroke-width="2.4"></path></svg></div><p class="plain-text">A detective holds a spread of suspicions over several suspects. A new clue arrives and the spread sharpens onto one name: how far the suspicions moved is the <strong>Bayesian surprise</strong> of that clue. A clue every suspect would have left equally moves nothing, however unusual it looks, and a confession the detective already expected moves nothing either. That is the difference from plain surprisal, which scores how unlikely the clue was rather than how much it changed the detective's mind. The analogy bends in that the detective's list of suspects is fixed in advance: the measure says nothing about a culprit who was never on the list, and the averaged result is an average under the detective's own beliefs, not under the world.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9

## filter precision {#filter-precision}

<p class="entry-definition">Filter precision is the probability that an accepted item is good. If the input good fraction is $p$, good items pass with conditional probability $c$, and bad items pass with conditional probability $\varepsilon$, then precision is $pc/[pc+(1-p)\varepsilon]$, provided the acceptance probability in the denominator is positive. These quantities are probabilities in $[0,1]$ when the formula is read statistically.</p>
<p class="entry-scope">With a sound filter ($\varepsilon=0$), $p&gt;0$ and $c&gt;0$, precision is one and therefore cannot distinguish different positive input success rates. The acceptance rate $pc$ determines $p$ only when $c$ is fixed and known, and measuring it requires the attempt count. The formula is a conditional-probability identity, not an assumption that successive items are independent; independent attempts enter the module’s separate repeated-search model. With no accepted items, statistical precision is undefined even though Lean’s totalized division returns zero. In the reporting model, success reports are complete and failure reports occur at rate $q$: for $0&lt;p&lt;1$, the reported rate equals $p$ exactly at $q=1$, while known $q&gt;0$ permits recovery of $p$.</p>
<!--P:filter-precision--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A flawless pile of accepted answers shows that the filter worked on that pile. It does not reveal how many failed attempts came before it. The attempt count and the filter’s known tendency to accept good answers answer a different question.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Foundations/ProofEconomy/FilterPrecision.lean</code>; <code>PhysProof/Foundations/Metatheory/TaoMath2.lean</code>. Declarations: <code>precision</code>, <code>acceptRate</code>, <code>precision_sound</code>, <code>sound_acceptRate_injective</code>, <code>reportedRate_eq_iff_full</code>, <code>reportedRate_injOn</code>, <code>one_filter_two_questions</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/ProofEconomy/FilterPrecision.lean

## Brainfuck gap detector {#bf-gap-detector}

<p class="entry-definition">Brainfuck is a small programming language with eight instruction symbols. PhysProof’s exhibited detector has 102 serialized instructions and decides a stated gap condition for finite natural-number spectra supplied in its unary encoding, with sufficient execution fuel.</p>
<p class="entry-scope">The encoding and input class carry essential assumptions. The 29-node top-level AST measurement does not count nested instructions and does not establish a 95-bit Kolmogorov bound or a general spectral-gap algorithm.</p>

<p>Source: <code>PhysProof/Foundations/ItFromBit/GapDetector.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/ItFromBit/GapDetector.lean

## fuel-bounded execution {#fuel-bounded-execution}

<p class="entry-definition">Fuel-bounded execution gives an interpreter a finite budget and returns either a completed result or a budget-exhaustion outcome. Structural recursion on fuel keeps the interpreter total.</p>
<p class="entry-scope">Running out of fuel does not prove divergence. Soundness relates a successful run to the operational semantics; a separate completeness result and fuel convention determine the converse.</p>

<p>Source: <code>PhysProof/Foundations/ItFromBit/Interpreter.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/ItFromBit/Interpreter.lean

## halting problem / spectral-gap undecidability {#spectral-gap-undecidability}

<p class="entry-definition">Spectral-gap undecidability says no algorithm decides the relevant infinite-lattice gap question for every Hamiltonian in the specified input family. It differs from a gap test for one finite, explicitly encoded spectrum.</p>
<p class="entry-scope">PhysProof includes a conditional reduction framework in <code>SpectralGapUndecidability.lean</code>; its concrete Cubitt–Pérez-García–Wolf encoding bridge is still supplied by named axioms. The literature theorem is not independently reconstructed in full here.</p>

<p>Source: <code>PhysProof/Targets/SpectralGapUndecidability.lean</code></p>


Source review needs renewal · source changed: PhysProof/Targets/SpectralGapUndecidability.lean

## native_decide / proof by reflection {#native-decide}

<p class="entry-definition"><code>native_decide</code> proves a decidable proposition through compiled evaluation. Its trust boundary includes the native computation mechanism supplied by the toolchain.</p>
<p class="entry-scope">Inspect <code>#print axioms</code> on the exact compiled declaration to see its additional trust dependencies. This is different from kernel-reduced <code>decide</code>, source grep and an independent checker replay.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## abstract syntax tree (AST) {#abstract-syntax-tree}

<p class="entry-definition">An abstract syntax tree (AST) represents a program as constructors and their children. A loop node contains its body as a subtree; the length of the outer instruction list counts the loop once.</p>
<p class="entry-scope">Consequently top-level AST length, total recursive node count, serialized character count and encoded bit length are different measurements. PhysProof’s gap-detector example has 29 top-level nodes and 102 serialized instructions.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean

## Gödel encoding of expressions (Cantor pairing) {#godel-encoding-vexpr}

<p class="entry-definition">Gödel encoding represents finite syntax by natural numbers. PhysProof’s <code>godelEncode : VExpr → Nat</code> recursively tags expression constructors and combines their components using Cantor pairing, with helper encodings for lists, names and universe levels. These are total executable definitions. The inspected module does not prove a decoder or injectivity theorem for this complete encoding. Encoding finite expressions is also different from encoding the unrestricted <code>VEnv</code> type: the module proves there is no injective encoding of that entire type into finite byte lists.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">Numbering the nodes of a finite expression tree makes its syntax available to arithmetic operations. A numbering definition still needs a separate correctness argument before one can promise lossless decoding.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/Metatheory/Soundness.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/Metatheory/Soundness.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/Metatheory/Soundness.lean

## Recursion / self-reference / diagonalization {#self-reference-diagonalization}

<p class="entry-definition">Self-reference lets an encoded system describe aspects of its own syntax or behavior. Diagonal arguments use carefully chosen encodings to construct fixed points or objects differing from an enumerated family.</p>
<p class="entry-scope">AWARENESS A1 is a particular computational closure statement. Its existence does not automatically instantiate every Gödel, Turing or recursion-theorem hypothesis or establish self-understanding.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/Metatheory/Soundness.lean

## Type theory / dependent type / propositions-as-types {#type-theory}

<p class="entry-definition">Type theory assigns types to expressions and gives rules for constructing and checking them. Lean uses dependent type theory, where a type can depend on a value, such as a vector type indexed by its length. Propositions are types whose inhabitants count as proofs: a proof of P → Q maps proofs of P to proofs of Q, and a proof of P ∧ Q contains both. A <code>sorry</code> supplies an admitted term of the requested proposition; it does not establish that proposition from justified premises.</p>
<p><a href="https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/" rel="noopener" target="_blank">Source: https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/AGENTS.md" rel="noopener" target="_blank">Source: AGENTS.md</a></p>

Source review needs renewal · source changed: AGENTS.md

## Lean4Lean verified typechecker (VExpr, VEnv, IsDefEq) {#lean4lean-typechecker}

<p class="entry-definition">Lean4Lean is an independently implemented Lean typechecker written in Lean, with associated work formalizing Lean’s metatheory. Independent checking can help detect implementation errors by comparing checkers.</p>
<p class="entry-scope">This is not a claim that every implementation layer, compiler, imported axiom or hardware component is verified. PhysProof’s ported expression types and local checker model must be distinguished from an actual replay run and its exact input receipt.</p>

<p>Source: <code>PhysProof/Foundations/Metatheory/Soundness.lean</code> · <a href="https://arxiv.org/abs/2403.14064" target="_blank" rel="noopener">Carneiro: Lean4Lean</a></p>
<p class="entry-references"><a href="https://arxiv.org/abs/2403.14064" target="_blank" rel="noopener">Primary reference 1</a></p>


Source review needs renewal · source changed: PhysProof/Foundations/Metatheory/Soundness.lean

## Self-verification chain / kernel-BF bridge {#self-verification-chain}

<p class="entry-definition">The self-verification chain is PhysProof’s intended connection from a formal typechecker through encoded machine execution to a Brainfuck program reproducing the checker’s verdict. In the inspected source, <code>self_verification_chain</code> remains admitted. Its conclusion allows an unconstrained input containing the answer, and a separate theorem demonstrates that an echo program satisfies that conclusion without simulating a checker. The two <code>*_simulable</code> results assert only existence of halting runs. A meaningful simulation needs a pinned input encoding and output-correctness relation; the current unrestricted <code>VEnv</code> cannot inject into finite byte lists, so an appropriate restricted environment type is also required.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/Metatheory/Soundness.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/Metatheory/Soundness.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/Metatheory/Soundness.lean

## Computable real (Cauchy sequence + modulus) {#computable-real}

<p class="entry-definition">A computable real has an effective rational approximation procedure with a computable error bound or modulus, allowing any requested precision.</p>
<p class="entry-scope">A record containing an arbitrary function ℕ→ℚ and a convergence proof does not alone establish that function’s computability. The implementation must distinguish executable constructions from classical existence or arbitrary supplied approximation data.</p>

<p>Source: <code>PhysProof/Foundations/ComputableAnalysis/ComputableReal.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/ComputableAnalysis/ComputableReal.lean

## Certified approximation {#certified-approximation}

<p class="entry-definition">A certified approximation bundles a rational approximation, an error radius and a proof that a specified true value lies within that radius.</p>
<p class="entry-scope">A certificate can propagate analytic approximation error. Measurement uncertainty is empirical input of a different kind, and not every TestablePrediction instance is derived through this structure.</p>

<p>Source: <code>PhysProof/Foundations/ComputableAnalysis/CertifiedApproximation.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Prediction equivalence (every prediction is computable) {#prediction-equivalence}

<p class="entry-definition">Prediction equivalence is PhysProof’s program of relating specified prediction models to effective approximations with certified error. Here <code>PhysicalPrediction</code> contains a finite rational Hermitian matrix of dimension at least two and a positive rational precision. The approximation theorem bounds the selected approximation sequence’s distance to its own real limit. Agreement with independently defined eigenvalues has separate hypotheses. The current <code>FiniteSpectrum</code> bridge records scaled, floored diagonal entries, not the matrix’s eigenvalue list. These results do not assert that every physically measurable quantity is computable.</p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean

## Universal approximation theorem (Cybenko / ReLU MLP) {#universal-approximation}

<p class="entry-definition">Universal approximation theorems show that specified neural-network families can uniformly approximate continuous functions on compact domains to arbitrary positive accuracy.</p>
<p class="entry-scope">The activation, domain and architecture assumptions matter. Existence of approximating weights does not give an efficient training algorithm, generalization guarantee or accurate prediction of an unmodeled physical system.</p>

<p>Source: <code>PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean

## Information medium / copyability divide {#information-medium}

<p class="entry-definition">In constructor theory, an information medium is characterized by the information-processing tasks possible on its attributes, including suitable copying and permutations. PhysProof’s <code>InformationMedium</code> is a preliminary task structure: its measurement and copy fields require some possible tasks but do not specify that they distinguish the given attributes or duplicate them. Its named no-cloning result concerns an inner-product-preserving direct-product map, not the standard tensor-product quantum theorem. The finite-spectrum result establishes properties of a binary membership encoding; it is not a physical measurement or storage construction.</p>
<details><summary>Intuition and limits</summary><p class="plain-text">A specification saying “a tool exists” is weaker than one saying what the tool must accomplish. The stronger operational requirements matter when interpreting the structure as an information medium.</p></details>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/ConstructorTheory/InformationMedium.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/ConstructorTheory/InformationMedium.lean</a></p>

Source review needs renewal · source changed: PhysProof/Foundations/ConstructorTheory/InformationMedium.lean

## Mutual information {#mutual-information}

<p class="entry-definition">Mutual information measures the dependence between two systems: I(A:B)=S(A)+S(B)−S(AB), with Shannon entropy classically and von Neumann entropy for quantum states.</p>
<p class="entry-scope">Its definition requires a specified joint state or distribution and, beyond finite dimensions, care about infinite entropies. A fragment-information profile or abstract oracle must not be mistaken for a constructed physical environment.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/Redundancy.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/Redundancy.lean

## Soundness vs completeness (of detectors) {#soundness-completeness}

<p class="entry-definition">A detector is sound if every reported positive is correct and complete if it finds every true positive within its stated domain. A formal logic uses analogous notions relative to a specified semantics.</p>
<p class="entry-scope">Prioritizing soundness reduces false alarms but can miss defects. PhysProof’s static heuristics and finite mutation tests do not establish universal soundness or completeness; an all-clear result is limited to what they check.</p>

<p>Source: <code>scripts/test-honesty-detectors.py</code></p>


Source review needs renewal · source changed: scripts/test-honesty-detectors.py

## Church-Turing-Deutsch principle {#church-turing-deutsch}

<p class="entry-definition">The Church–Turing–Deutsch principle concerns universal simulation of physical processes under a specified notion of simulation and precision. It goes beyond the mathematical Church–Turing thesis.</p>
<p class="entry-scope">An injection of a countable state carrier into ℕ is a set-theoretic encoding result. It need not be effective and does not establish computable dynamics or a faithful physical simulator.</p>

<p>Source: <code>PhysProof/Wheeler/Simulation.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Matrioshka brain / Dyson sphere {#matrioshka-brain}

<p class="entry-definition">A Matrioshka brain is a speculative large computing architecture, commonly pictured as nested layers around a star. Inner layers operate at higher temperatures, and outer layers collect radiation and dispose of heat at lower temperatures. The proposal concerns the use of stellar energy for computation; it is not an observed or demonstrated technology. Thermal transport, available materials, radiation damage and communication delays constrain the design. Bradbury’s original manuscript explicitly presents a work in progress, not a verified engineering capability.</p>
<p><a href="https://gwern.net/doc/ai/scaling/hardware/1999-bradbury-matrioshkabrains.pdf" rel="noopener" target="_blank">Source: https://gwern.net/doc/ai/scaling/hardware/1999-bradbury-matrioshkabrains.pdf</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Reservoir computing {#reservoir-computing}

<p class="entry-definition">Reservoir computing uses a dynamical system to transform input history into features, often training only a simple readout while keeping the reservoir fixed.</p>
<p class="entry-scope">Reservoirs need not be random, and stability, fading memory and approximation properties require hypotheses. A generic complicated physical medium is not automatically a useful universal computer or accurate predictor.</p>

<p>Source: <code>docs/PROJECT-CONTEXT.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## reversible computation (Bennett) {#reversible-computation}

<p class="entry-definition">A reversible computation uses injective or bijective state transformations so preceding states can be recovered. Bennett’s simulation method retains sufficient history to reverse a computation.</p>
<p class="entry-scope">Logical reversibility avoids the universal erasure cost for forgotten information, but does not guarantee zero physical dissipation or unlimited speed. PhysProof’s combinatorial gates and weak existential packaging must be distinguished from a full reversible-machine simulation.</p>

<p>Source: <code>PhysProof/Foundations/ReversibleComputation.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/ReversibleComputation.lean

## graph: vertices, edges, degree, adjacency {#graph-basics}

<p class="entry-definition">A graph consists of vertices and edges. For a finite simple undirected graph, the adjacency matrix is symmetric with zero diagonal, and its row sums give vertex degrees.</p>
<p class="entry-scope">Directed dependency graphs and their undirected projections are different objects. PhysProof’s curated module graph, actual import graph and compiler reference graph must be distinguished before interpreting a metric.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## connected components / connectivity {#connectivity}

<p class="entry-definition">Vertices belong to one connected component when a path joins them. For a finite undirected graph, the multiplicity of zero in its Laplacian spectrum equals the number of connected components.</p>
<p class="entry-scope">For at least two vertices, λ₂ denotes the second eigenvalue including multiplicity: it is positive exactly for a connected graph. Removing zero eigenvalues before selecting a value instead computes the first positive eigenvalue.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## Curry–Howard correspondence {#curry-howard}

<p class="entry-definition">Curry–Howard relates propositions to types and proofs to terms: an implication is represented by a function taking proofs of its premise to proofs of its conclusion.</p>
<p class="entry-scope">Lean checks a proof term’s type under its environment. This is not the same operation as running all compiled program code, and admitted axioms such as sorryAx remain visible assumptions.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Laplacian {#laplacian}

<p class="entry-definition">For a simple undirected graph, the combinatorial Laplacian is L=D−A, with adjacency matrix A and diagonal degree matrix D. Its zero-eigenvalue multiplicity is the number of connected components.</p>
<p class="entry-scope">For a connected graph with at least two vertices λ₂ is the smallest positive eigenvalue. If the graph is disconnected λ₂ can be zero, so it is not always the smallest nonzero value.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## density matrix {#density-matrix}

<p class="entry-definition">A density matrix is a positive-semidefinite matrix of trace one representing a quantum state. It includes coherence through off-diagonal entries, not only classical outcome probabilities.</p>
<p class="entry-scope">For a nonempty-edge undirected graph, L/tr(L) is mathematically a density matrix. This normalization requires nonzero trace and does not establish that the source graph is a physical quantum system.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean; source changed: scripts/compute-universe-metrics.py

## von Neumann entropy {#vn-entropy}

<p class="entry-definition">Von Neumann entropy is −tr(ρ log ρ), equivalently Shannon entropy of the density operator’s eigenvalues, with the logarithm base specifying bits or nats.</p>
<p class="entry-scope">For a normalized graph Laplacian it describes a chosen spectral distribution. High entropy does not by itself prove robustness, independent verification or absence of cut vertices.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean; source changed: scripts/compute-universe-metrics.py

## quantum Darwinism {#quantum-darwinism}

<p class="entry-definition">Quantum Darwinism studies how information about selected system observables becomes available in multiple environment fragments. Its redundancy measures refer to specified states, partitions and information thresholds.</p>
<p class="entry-scope">Counting a proof’s dependent modules is a graph statistic. It does not construct quantum environment records, demonstrate independent verification or make a mathematical statement objectively true.</p>

<p>Source: <code>PhysProof/Foundations/QuantumDarwinism/Redundancy.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/Redundancy.lean; source changed: scripts/compute-universe-metrics.py

## objectivity bound {#objectivity-bound}

<p class="entry-definition">The project’s objectivity-bound family bounds an explicitly defined information-redundancy quantity using fragment entropy and capacity assumptions. Its geometric version also assumes a link from total capacity to a stated regional budget.</p>
<p>The theorem requires positive system entropy, a suitable information threshold, a qualifying fragment and the displayed entropy/capacity inequalities. General confinement alone does not supply the capacity premise.</p>
<p>This is a conditional model theorem. It does not certify actual observers, independent evidence or an unconditional geometric limit on all physical records.</p>

Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean

## redundancy R {#redundancy}

<p class="entry-definition">In the project’s quantum-Darwinism model, redundancy is <code>1 / fδ</code>, where <code>fδ</code> is the infimum of environment-fragment fractions whose mutual information meets the chosen threshold. The states, fragment entropy data and threshold are part of the model.</p>
<p>A large reciprocal fraction suggests many small potential information-bearing fragments under suitable assumptions; the definition alone does not construct that many disjoint independent records. Empty qualifying sets and zero fractions require explicit nondegeneracy hypotheses in meaningful bounds.</p>
<p>The dashboard separately uses a historical “redundancy” field for distinct recorded direct dependents of a graph node. That count measures graph reuse, not quantum information or independent confirmations.</p>

Source review needs renewal · source changed: PhysProof/Foundations/QuantumDarwinism/Redundancy.lean; source changed: scripts/compute-universe-metrics.py

## Cheeger inequality {#cheeger}

<p class="entry-definition">For a connected finite undirected graph with at least two vertices, let h be the minimum edge-boundary size divided by the smaller side’s total degree. If λ₂ is the second eigenvalue of the normalized Laplacian, Cheeger’s inequality gives <code>λ₂/2 ≤ h ≤ √(2λ₂)</code>.</p>
<p>This relates bottlenecks to spectral connectivity. The dashboard computes a combinatorial Laplacian instead, so its eigenvalue cannot be inserted into this formula without changing the normalization and constants.</p>
<p>The inequality is about a specified graph. It does not grade proof quality or imply that every cut vertex produces a tiny eigenvalue.</p>

Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## DAG (dependency graph) {#dependency-dag}

<p class="entry-definition">A directed acyclic graph has no directed cycle and admits a topological ordering. A dependency graph records which items depend on which other items; a general reference graph can contain cycles and need condensation before it is a DAG.</p>
<p>PhysProof’s curated module relationships, compiler reference edges and proof-term axiom closures are distinct evidence. The Atlas condenses strongly connected components when calculating depth.</p>
<p>A drawn or curated edge is not by itself evidence that the kernel used that declaration; the provenance of the graph determines what its paths mean.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py; source changed: scripts/compute-universe-metrics.py

## algebraic connectivity (Fiedler value) {#algebraic-connectivity}

<p class="entry-definition">For an undirected graph with at least two vertices, algebraic connectivity is the second-smallest eigenvalue of the combinatorial Laplacian. It is positive exactly when that graph is connected.</p>
<p class="entry-scope">A directed dependency graph must first be transformed as specified by its metric producer. A small value does not identify a cut vertex, and a cut vertex need not give a small value.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## graph energy $E(G)$ {#graph-energy}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.4" x1="12" x2="68" y1="66" y2="66"></line><rect fill="currentColor" height="26" stroke="none" width="7" x="16" y="40"></rect><rect fill="var(--accent2)" height="44" stroke="none" width="7" x="28" y="22"></rect><rect fill="currentColor" height="16" stroke="none" width="7" x="40" y="50"></rect><rect fill="var(--accent2)" height="34" stroke="none" width="7" x="52" y="32"></rect><path d="M19 40 Q31 8 45 50 Q53 64 55 32" fill="none" stroke="var(--heading)" stroke-width="1.6"></path></svg></div>
<p class="entry-definition">Graph energy is the sum of the absolute values of an undirected graph’s adjacency-matrix eigenvalues. PhysProof computes it numerically on the symmetrized curated dependency graph.</p>
<p>It aggregates the adjacency spectrum into one graph statistic. It is different from the Laplacian’s second eigenvalue and is not a physical energy measurement or a Lean theorem about the project.</p>
<p>Intuition: one number summarizes the magnitudes in a spectrum. It does not by itself identify a bottleneck, prove robustness or measure scientific importance.</p>

Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## articulation point / cut vertex {#articulation-point}

<p class="entry-definition">An articulation point, or cut vertex, is a vertex whose removal increases the number of connected components of an undirected graph.</p>
<p class="entry-scope">This is a graph property, not a proof-quality verdict. It does not by itself imply a small algebraic connectivity: the Laplacian of a star gives a simple counterexample.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## cross-entropy / KL divergence {#cross-entropy-kl}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="30" rx="3" stroke="var(--fg-dim)" width="52" x="14" y="40"></rect><path d="M14 48 H66" stroke="var(--rule)" stroke-width="1.4"></path><path d="M40 40 V32 a10 10 0 0 1 20 0" stroke="currentColor"></path><circle cx="50" cy="22" fill="var(--warn)" r="4" stroke="none"></circle><path d="M22 70 V40" stroke="var(--bad)" stroke-width="2.4"></path><path d="M18 56 l4 -4 l4 4" stroke="var(--bad)"></path></svg></div>
<p class="entry-definition">For probability distributions p and q on a finite alphabet, cross-entropy is <code>−∑ pᵢ log qᵢ</code> and KL divergence is <code>∑ pᵢ log(pᵢ/qᵢ)</code>. With suitable support conditions, cross-entropy equals entropy plus KL divergence.</p>
<p>The project’s finite real-valued implementation proves nonnegativity and zero divergence iff p = q under <code>∀ i, 0 &lt; q.prob i</code>. This hypothesis matters: totalized real logarithms are not the extended-infinite convention for assigning zero model probability to a possible event.</p>
<p>Intuition: using a mismatched probabilistic model can add an expected coding cost under the stated coding assumptions. Reducing training loss on a sample does not by itself prove convergence to the true distribution.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Restored positivity assumptions needed because Real.log is totalized; removed blanket source-token verification and training-convergence claims.

## cascade (unblock ripple) {#cascade}

<p class="entry-definition">A cascade is newly available downstream work after a blocking dependency is resolved. The projected reach of a change can help prioritize work.</p>
<p class="entry-scope">The estimate depends on the recorded graph and on other remaining prerequisites. It is not a theorem that all dependents will immediately close, nor a consequence of a small spectral gap.</p>

<p>Source: <code>scripts/contagion-priority.py</code></p>


Source review needs renewal · source changed: scripts/contagion-priority.py

## burndown {#burndown}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 14 V66 H70" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M18 22 L30 34 L40 28 L50 46 L62 60" stroke="currentColor"></path><circle cx="18" cy="22" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="30" cy="34" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="40" cy="28" fill="var(--warn)" r="2.6" stroke="none"></circle><circle cx="50" cy="46" fill="currentColor" r="2.6" stroke="none"></circle><circle cx="62" cy="60" fill="var(--ok)" r="2.6" stroke="none"></circle></svg></div>
<p class="entry-definition">A burndown chart plots a recorded remaining-work measure over time, such as open proof gaps. Its interpretation depends on the counter’s definition, sampling times and retained history.</p>
<p>New scaffolding, corrected statements or better detection can increase the count. A falling count can also reflect changes of scope, so it is not an independent proof-quality measure.</p>
<p>Intuition: read the line as a history of the recorded workload, with the underlying snapshots and definitions available for inspection.</p>

Source review needs renewal · source changed: docs/SESSION-CONTINUITY.md

## trust pyramid / paradigm page {#trust-pyramid}

<p class="entry-definition">A trust pyramid is a presentation of different evidence grades: proved statements, conditional results, admitted assumptions and open gaps. Each grade describes what was checked and what remains assumed.</p>
<p class="entry-scope">The former standalone paradigm route is retired. Current proof-kind and axiom displays are the relevant dashboard surfaces; their classifications are audit data rather than a semantic guarantee that every specification is adequate.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Source review needs renewal · source changed: docs/DASHBOARD-GUIDE.md; source changed: scripts/classify-proof-kind.py

## frontier / context (graph lenses) {#frontier-lens}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="20" cy="20" fill="none" r="4" stroke="var(--fg-dim)"></circle><circle cx="34" cy="30" fill="none" r="4" stroke="var(--fg-dim)"></circle><path d="M24 22 L30 28" stroke="var(--rule)" stroke-width="1.4"></path><circle cx="50" cy="50" fill="none" r="15" stroke="currentColor"></circle><path d="M61 61 L70 70" stroke="currentColor"></path><circle cx="46" cy="46" fill="var(--warn)" r="3" stroke="none"></circle><circle cx="56" cy="52" fill="var(--ok)" r="3" stroke="none"></circle><path d="M48 47 L54 51" stroke="var(--rule)" stroke-width="1.4"></path></svg></div>
<p class="entry-definition">The module graph’s frontier lens groups open, stuck, ready and explicitly frontier-marked nodes with their immediate neighboring context. Other nodes are excluded from that view.</p>
<p>The context group is the one-hop neighborhood of these frontier nodes; it is not a proof that every prerequisite is already established or that a cascade will close.</p>
<p>Intuition: the lens crops a map around unfinished work. It changes the presentation, not the dependencies or proof obligations.</p>

Source review needs renewal · source changed: dashboard/src/html/client-app.js

## heat / recency (graph color modes) {#graph-color-modes}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="30" cy="30" fill="var(--bad)" opacity="0.5" r="24" stroke="none"></circle><circle cx="30" cy="30" r="24" stroke="var(--bad)"></circle><circle cx="52" cy="50" fill="var(--ok)" opacity="0.4" r="24" stroke="none"></circle><circle cx="52" cy="50" r="24" stroke="var(--ok)"></circle><circle cx="30" cy="30" fill="currentColor" r="4" stroke="none"></circle><circle cx="52" cy="50" fill="currentColor" r="4" stroke="none"></circle></svg></div>
<p class="entry-definition">The module graph’s heat mode colors nodes by the recorded <code>blocks_count</code>. Recency colors them by the age of <code>last_proved_session</code>, falling back to <code>session_last</code> when needed.</p>
<p>These are display overlays. A high dependent count does not prove that resolving the node will complete its dependents, and a recent session value is not always a newly completed proof.</p>
<p>Intuition: the same map can be shaded by connectivity or recorded activity. Neither shading changes its roads or certifies their condition.</p>

Source review needs renewal · source changed: dashboard/src/html/client-app.js

## Proof Atlas (the /atlas view) {#proof-atlas}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" fill="var(--warn)" r="7" stroke="none"></circle><circle cx="40" cy="40" r="16" stroke="var(--fg-dim)" stroke-width="1"></circle><circle cx="40" cy="40" r="26" stroke="var(--fg-dim)" stroke-width="1"></circle><circle cx="40" cy="40" r="35" stroke="var(--fg-dim)" stroke-width="1"></circle><circle cx="52" cy="28" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="24" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="60" cy="52" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="34" cy="14" fill="var(--bad)" r="2.5" stroke="none"></circle><circle cx="14" cy="30" fill="currentColor" r="2.5" stroke="none"></circle><path d="M52 28 L44 36" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M60 52 L52 28" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M34 14 L52 28" stroke="var(--fg-dim)" stroke-width="1.2"></path></svg></div>
<p class="entry-definition">The Proof Atlas is the dashboard’s interactive map of the declarations represented in its published dataset. It combines compiler reference data, source/index records, graph layout and evidence-status classifications.</p>
<p>Its reference edges show recorded mentions, which can omit dependencies introduced by automation. Missing or stale inputs are a coverage limitation; the map is not the full proof-term axiom closure.</p>
<p>Intuition: the map lets readers explore statements and their recorded connections. Distance, size and color summarize chosen data fields, not mathematical difficulty or independent scientific verification.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py; source changed: dashboard/src/atlas/main.js

## bedrock (Mathlib and Lean core) {#bedrock}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M8 58 Q20 50 32 58 T56 58 T80 58" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M8 66 Q20 58 32 66 T56 66 T80 66" stroke="var(--fg-dim)" stroke-width="1.6"></path><rect fill="var(--fg-dim)" height="8" opacity="0.5" stroke="none" width="60" x="10" y="66"></rect><circle cx="26" cy="36" fill="currentColor" r="4" stroke="none"></circle><circle cx="46" cy="24" fill="currentColor" r="4" stroke="none"></circle><circle cx="58" cy="42" fill="var(--warn)" r="4" stroke="none"></circle><path d="M26 40 v16" stroke="var(--accent2)" stroke-width="1.4"></path><path d="M46 28 v28" stroke="var(--accent2)" stroke-width="1.4"></path><path d="M58 46 v10" stroke="var(--accent2)" stroke-width="1.4"></path></svg></div>
<p class="entry-definition">Atlas bedrock represents external constants referenced by the project, such as Lean and Mathlib declarations. Frequently used constants become individual stars; others are grouped into namespace plates.</p>
<p>A node with no recorded internal dependencies has depth zero. That does not mean its complete proof foundation is visible, nor that every external declaration is an unproved assumption.</p>
<p>Intuition: imported mathematics is ground outside the project’s own map. Its verification and axiom dependencies remain relevant even when it is drawn as a single region.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py

## dependency depth (steps above bedrock) {#dependency-depth}

<p class="entry-definition">Atlas dependency depth is the longest path through its internal reference graph to a declaration with no internal references, after any required cycle condensation. Such a base declaration has depth zero.</p>
<p class="entry-scope">The compiler reference graph can omit facts introduced silently by automation. Its depth is a graph statistic, not proof difficulty, axiom closure or a count of every logical inference.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Source review needs renewal · source changed: scripts/build-proof-atlas.py

## fan-in (how much rests on a declaration) {#fan-in}

<p class="entry-definition">The <strong>fan-in</strong> of a declaration is its in-degree in the internal reference graph — the number of PhysProof declarations whose statement or proof mentions it. It sets node size in the <a href="#proof-atlas">Proof Atlas</a> (a logarithmic law, so hubs stay bounded) and ranks which labels are drawn first at each zoom level. Fan-out is the dual: how many declarations this one references. Both are computed from the compiler's <code>.ilean</code> reference index and shipped as fields of the atlas payload.</p>
<!--P:fan-in--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="56" cy="40" fill="var(--warn)" r="6" stroke="none"></circle><circle cx="18" cy="16" fill="currentColor" r="3" stroke="none"></circle><circle cx="14" cy="34" fill="currentColor" r="3" stroke="none"></circle><circle cx="16" cy="52" fill="currentColor" r="3" stroke="none"></circle><circle cx="24" cy="66" fill="currentColor" r="3" stroke="none"></circle><path d="M21 18 L50 37" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M17 34 L50 39" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M19 51 L50 42" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M27 64 L51 44" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M50 37 l-4 -1 l1 4" stroke="var(--accent2)" stroke-width="1.4"></path></svg></div><p class="plain-text">Some statements are load-bearing walls: many other proofs lean on them. <strong>Fan-in</strong> is that count — how many declarations reference this one directly. In the Proof Atlas it sets the size of a dot, so the biggest dots are the definitions and lemmas the rest of the library is built on. — Where the picture breaks: fan-in measures how <em>much</em> leans on a statement, not how important it is to physics; a convenient helper lemma can outweigh a headline theorem.</p></div></details><!--/P-->



Source review needs renewal · source changed: scripts/build-proof-atlas.py

## kernel-pure (proved from bedrock alone) {#kernel-pure}

<p class="entry-definition">In PhysProof, kernel-pure means a declaration’s measured axiom closure contains only the accepted Lean axioms, normally propext, Classical.choice and Quot.sound.</p>
<p class="entry-scope">The census is tied to a specific environment and revision. This property does not establish scientific meaning, non-vacuity, empirical accuracy or independent replay; uncensused declarations need their own evidence.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source review needs renewal · source changed: scripts/axiom-closure-census.py

## axiom closure (what a proof ultimately rests on) {#axiom-closure}

<p class="entry-definition">An axiom closure is the set of admitted axioms reached through a declaration’s type and value dependencies in a loaded Lean environment. The command #print axioms reports this dependency information.</p>
<p>The report can use axiom data exported with imported modules. It is tied to that environment and build, and is distinct from source patterns, compiler reference graphs and independent replay. It reports dependencies of this declaration, not mathematically indispensable assumptions.</p>
<p>Like tracing the ingredients recorded for a recipe and its subrecipes, it describes this construction rather than every possible way to make the result.</p>

Source review needs renewal · source changed: scripts/axiom-closure-census.py

## semantic zoom (continents, chapters, statements) {#semantic-zoom}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="26" rx="3" stroke="var(--fg-dim)" stroke-width="1.4" width="26" x="10" y="10"></rect><circle cx="23" cy="23" fill="var(--accent2)" opacity="0.5" r="7" stroke="none"></circle><rect height="26" rx="3" stroke="var(--fg-dim)" stroke-width="1.4" width="26" x="44" y="10"></rect><circle cx="52" cy="18" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="62" cy="22" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="56" cy="30" fill="currentColor" r="2.5" stroke="none"></circle><rect height="26" rx="3" stroke="var(--fg-dim)" stroke-width="1.4" width="26" x="27" y="44"></rect><circle cx="40" cy="57" fill="var(--warn)" r="4" stroke="none"></circle><path d="M40 47 v4 M40 63 v4 M30 57 h4 M46 57 h4" stroke="var(--warn)" stroke-width="1.2"></path><path d="M36 30 L44 22" stroke="var(--rule)" stroke-width="1"></path><path d="M50 40 L44 48" stroke="var(--rule)" stroke-width="1"></path></svg></div>
<p class="entry-definition">Semantic zoom changes the Atlas’s visual detail with camera scale: broad regions, modules and individual declarations receive different labels and marks at different zoom levels.</p>
<p>Label placement has screen-space budgets and priorities, so not every label is displayed simultaneously. Hovering, selecting and searching provide more detail; screen scale is not a mathematical hierarchy.</p>
<p>Intuition: a map reveals countries, towns and streets as the reader moves closer, while still making choices about which names fit on the page.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed nothing-hidden/every-statement-visible assurances that conflict with finite label budgets.

## atlas continent (plain-language region) {#atlas-continent}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 40 a26 26 0 0 1 26 -26 L40 40 Z" fill="var(--accent2)" opacity="0.35" stroke="none"></path><path d="M40 14 a26 26 0 0 1 24 16 L40 40 Z" fill="var(--ok)" opacity="0.35" stroke="none"></path><path d="M64 30 a26 26 0 0 1 -6 30 L40 40 Z" fill="var(--warn)" opacity="0.35" stroke="none"></path><path d="M58 60 a26 26 0 0 1 -34 2 L40 40 Z" fill="var(--fg-dim)" opacity="0.35" stroke="none"></path><path d="M24 62 a26 26 0 0 1 -10 -22 L40 40 Z" fill="var(--bad)" opacity="0.25" stroke="none"></path><circle cx="40" cy="40" r="26" stroke="var(--fg-dim)" stroke-width="1.2"></circle><circle cx="40" cy="40" fill="currentColor" r="6" stroke="none"></circle></svg></div>
<p class="entry-definition">An Atlas continent is a curated grouping of source modules into a named region. Path rules assign clusters, and the builder checks that every configured cluster belongs to exactly one region.</p>
<p>The layout allocates angular share using the square root of declaration count so smaller groups remain visible. Region boundaries are editorial organization; dependency edges freely cross them.</p>
<p>Intuition: continents are chapter divisions on a mathematical map, not barriers in the mathematics or evidence of completed proofs.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py; source changed: scripts/atlas-regions.json

## proof lineage (the ancestry cone) {#proof-lineage}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="14" fill="var(--warn)" r="5" stroke="none"></circle><path d="M40 19 L28 32 M40 19 L52 32 M28 32 L20 46 M28 32 L36 46 M52 32 L44 46 M52 32 L60 46 M20 46 L16 60 M36 46 L34 60 M44 46 L46 60 M60 46 L64 60" stroke="var(--accent2)" stroke-width="1.6"></path><circle cx="28" cy="32" fill="currentColor" r="3" stroke="none"></circle><circle cx="52" cy="32" fill="currentColor" r="3" stroke="none"></circle><circle cx="20" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="36" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="44" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="60" cy="46" fill="currentColor" r="2.5" stroke="none"></circle><path d="M10 64 h60" stroke="var(--fg-dim)" stroke-width="1.6"></path></svg></div>
<p class="entry-definition">A declaration’s Atlas proof lineage is the set reached by following its recorded dependency-reference edges. The reverse traversal shows recorded descendants that depend on it through one or more such edges.</p>
<p>The Atlas computes these sets by graph traversal and highlights them. They describe the published reference graph, not all kernel dependencies; facts supplied silently by automation can be absent.</p>
<p>Intuition: this is a visible family tree of references. A descendant is a candidate to inspect after a change, not proof that every possible change must alter that descendant.</p>

Source review needs renewal · source changed: dashboard/src/atlas/graph/traverse.js; source changed: dashboard/src/atlas/main.js

## bedrock star (a named Mathlib constant) {#bedrock-star}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 14 L44 34 L64 40 L44 46 L40 66 L36 46 L16 40 L36 34 Z" fill="currentColor" opacity="0.9" stroke="none"></path><path d="M40 8 v6 M40 66 v6 M8 40 h6 M66 40 h6" stroke="var(--fg-dim)" stroke-width="1"></path><circle cx="40" cy="40" fill="var(--warn)" r="3" stroke="none"></circle></svg></div>
<p class="entry-definition">A bedrock star represents an external constant among the Atlas’s most frequently recorded uses. The builder selects a configurable top group and aggregates the remaining references into namespace plates.</p>
<p>Its initial angle follows the weighted directions of its users. Widely spread usage places it nearer the center, followed by layout adjustment; it need not sit at the exact center.</p>
<p>Intuition: a bright landmark helps locate heavily reused imported material. Frequency of recorded use favors ubiquitous types and helpers, and does not directly measure theorem depth or physical importance.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py

## time-lapse (the atlas over sessions) {#time-lapse}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="42" r="26" stroke="var(--fg-dim)" stroke-width="1.4"></circle><path d="M40 42 V22" stroke="currentColor" stroke-width="2"></path><path d="M40 42 L54 50" stroke="currentColor" stroke-width="2"></path><circle cx="40" cy="42" fill="currentColor" r="2.5" stroke="none"></circle><path d="M12 72 h56" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M12 72 h30" stroke="var(--accent2)" stroke-width="3"></path><circle cx="42" cy="72" fill="var(--accent2)" r="3.5" stroke="none"></circle><path d="M28 12 a26 26 0 0 1 24 0" stroke="var(--warn)" stroke-width="1.6"></path><path d="M52 12 l-4 -3 l4 -3" fill="none" stroke="var(--warn)" stroke-width="1.6"></path></svg></div>
<p class="entry-definition">The Atlas time-lapse filters the published graph by recorded session information. Declaration birth is inherited from its file’s earliest recorded history, with rename handling and session interpolation when an explicit session label is absent.</p>
<p>The renderer uses birth and available proof-history fields to vary visibility and status. This is an approximate historical view of the current dataset, not a checkout of every past declaration or proof.</p>
<p>Intuition: the map grows along a timeline, but a statement added late to an old file can inherit the file’s earlier birthday. Unknown and reconstructed dates should not be read as exact authorship timestamps.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py; source changed: dashboard/src/atlas/gl/points.js

## the Book (atlas companion) {#atlas-book}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M40 18 C34 14 24 13 16 15 v46 c8 -2 18 -1 24 3 c6 -4 16 -5 24 -3 v-46 c-8 -2 -18 -1 -24 3 z" stroke="var(--fg-dim)" stroke-width="1.6"></path><path d="M40 18 v46" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M22 26 h12 M22 33 h12 M22 40 h12 M22 47 h8" stroke="currentColor" stroke-width="1.4"></path><circle cx="54" cy="32" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="62" cy="40" fill="currentColor" r="2" stroke="none"></circle><circle cx="50" cy="44" fill="currentColor" r="2" stroke="none"></circle><path d="M54 32 L62 40 M54 32 L50 44" stroke="var(--fg-dim)" stroke-width="1"></path></svg></div>
<p class="entry-definition">The Atlas Book is the document view paired with the graph. It organizes published region and module descriptions, declaration details and curated routes into readable chapters.</p>
<p>Reading a chapter can move the camera toward its region; selecting an item on the map can reveal it in the Book. The text and tables describe the loaded dataset, whose source revision and freshness still matter.</p>
<p>Intuition: a guidebook and a map help locate the same material from two directions. Neither presentation certifies that every statement in the collection is complete.</p>

Source review needs renewal · source changed: dashboard/src/atlas/main.js

## guided tours (atlas) {#atlas-tours}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 62 C24 50 20 38 32 32 C44 26 52 30 64 18" stroke="var(--fg-dim)" stroke-dasharray="4 3" stroke-width="1.6"></path><circle cx="14" cy="62" r="5" stroke="currentColor"></circle><circle cx="32" cy="32" r="8" stroke="currentColor" stroke-width="2.4"></circle><circle cx="32" cy="32" opacity="0.5" r="12" stroke="currentColor" stroke-width="1"></circle><circle cx="64" cy="18" r="5" stroke="var(--fg-dim)"></circle><path d="M30 32 h4 M32 30 v4" stroke="currentColor" stroke-width="1.4"></path></svg></div>
<p class="entry-definition">Atlas tours present curated pathways one stop at a time. Each stop uses the label and narration supplied with the published pathway; consecutive stops can refer to the same file.</p>
<p>The player advances through user controls and announces changes for assistive technology. A route is an authored explanation, not a proof that its narrative order is the full logical dependency order.</p>
<p>Intuition: a walking tour introduces selected landmarks. The narration is fixed content and does not establish additional results beyond the cited statements.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py

## frontier (dependency-review candidates) {#atlas-frontier}

<p class="entry-definition">The Atlas frontier is a planning filter for selected unfinished or assumption-carrying statements whose recorded direct project dependencies have both an eligible declaration status and a known kernel-pure axiom closure. Definition-like statuses, including definitions, structures, instances and opaque declarations, do not qualify a prerequisite by themselves: its census trust must also be kernel-pure.</p>
<p>Missing or unknown census evidence and malformed dependency rows do not qualify. Nodes with no recorded project-reference edges qualify only when their status is open sorry or axiom carrier; an empty row does not establish that there are no mathematical prerequisites.</p>
<p>The filter uses the available compiler reference graph and census. It does not establish that all logical prerequisites are shown, that a statement is correct, or that its proof is feasible or can be completed today. A candidate still needs statement and dependency review.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py

## blueprint stage {#blueprint-stage}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="60" rx="2" stroke="var(--fg-dim)" stroke-width="1.2" width="60" x="10" y="10"></rect><path d="M10 26 h60 M10 42 h60 M10 58 h60 M26 10 v60 M42 10 v60 M58 10 v60" opacity="0.5" stroke="var(--fg-dim)" stroke-width="0.5"></path><circle cx="40" cy="40" r="16" stroke="currentColor" stroke-width="1.6"></circle><circle cx="40" cy="40" fill="currentColor" r="4" stroke="none"></circle><path d="M40 24 v-6 M62 40 h6" stroke="currentColor" stroke-width="1.2"></path><rect height="8" stroke="currentColor" stroke-width="1.2" width="20" x="46" y="60"></rect></svg></div>
<p class="entry-definition">The Atlas blueprint stage changes the visual palette and drafting-style presentation of the same loaded graph. Its title block includes a shortened drawing identifier derived from the published Atlas content hash.</p>
<p>The identifier helps compare payloads; it is not an exact Git revision or an independent proof certificate. The displayed graph can omit dependencies, and its area and density describe layout rather than evidence.</p>
<p>Intuition: two drawing styles can show the same dataset. For reproducibility, use the full source and verification receipts alongside the payload identity.</p>

Source review needs renewal · source changed: dashboard/src/atlas/ui/margin.js; source changed: scripts/build-proof-atlas.py

## empirical lens (atlas) {#empirical-lens}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="40" fill="currentColor" r="9" stroke="none"></circle><circle cx="46" cy="40" fill="currentColor" opacity="0.6" r="9" stroke="none"></circle><circle cx="68" cy="40" fill="currentColor" opacity="0.3" r="7" stroke="none"></circle><path d="M10 62 h60" stroke="var(--fg-dim)" stroke-width="1.2"></path><path d="M14 58 v8 M40 58 v8 M66 58 v8" stroke="var(--fg-dim)" stroke-width="1"></path><text fill="currentColor" font-size="9" stroke="none" x="10" y="18">tight</text><text fill="currentColor" font-size="9" opacity="0.5" stroke="none" x="52" y="18">room</text></svg></div>
<p class="entry-definition">The Atlas empirical lens colors available evidence records and scored claims using the published empirical layer. For containment claims, the associated slack audit measures room between an encoded measurement interval and bound endpoints.</p>
<p>Self-banded, zero-width, negated and other exceptional claims need their own classifications. A tight interval is not automatically an independent prediction, and color does not verify a source measurement or the model’s applicability.</p>
<p>Intuition: the view helps find where a claim is tightly constrained or has generous room. Inspect the numeric bound, source and role of the measurement before drawing a scientific conclusion.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py; source changed: dashboard/src/atlas/gl/points.js

## band-dot (atlas mark) {#band-dot}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" fill="currentColor" opacity="0.85" r="26" stroke="none"></circle><path d="M22 40 h36" stroke="var(--bg)" stroke-width="5"></path><circle cx="48" cy="40" fill="var(--bg)" r="6" stroke="none"></circle><rect fill="currentColor" height="20" opacity="0.5" rx="2" stroke="none" width="20" x="12" y="8"></rect><path d="M15 18 h14 M22 11 v14" stroke="var(--bg)" stroke-width="2.5"></path></svg></div>
<p class="entry-definition">A band-dot is a compact Atlas mark for an encoded value in relation to a declared band. Detailed views can show its uncertainty and the bound together with the recorded verdict.</p>
<p>The source values may be exact rational strings, but drawing uses floating-point coordinates and the compact glyph uses quantized positions. Values beyond the band can be represented by endpoint markers; the tiny slit is not a precision scale.</p>
<p>Intuition: the mark is a signpost toward the actual numbers. Read the bound, uncertainty convention and claim type in the detail panel; the bead alone cannot establish containment of the entire interval.</p>

Source review needs renewal · source changed: scripts/build-proof-atlas.py

## evidence flood (atlas) {#evidence-flood}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="currentColor" height="12" stroke="none" width="12" x="34" y="34"></rect><circle cx="40" cy="40" opacity="0.7" r="20" stroke="currentColor"></circle><circle cx="40" cy="40" opacity="0.4" r="30" stroke="currentColor"></circle><circle cx="40" cy="40" opacity="0.15" r="38" stroke="currentColor"></circle><circle cx="60" cy="24" fill="currentColor" opacity="0.8" r="3" stroke="none"></circle><circle cx="18" cy="54" fill="currentColor" opacity="0.6" r="3" stroke="none"></circle><circle cx="66" cy="60" fill="currentColor" opacity="0.4" r="3" stroke="none"></circle></svg></div>
<p class="entry-definition">The evidence flood highlights recorded descendants of a selected measurement declaration in the Atlas. It uses the reverse reference graph and can animate that reach outward.</p>
<p>A reached statement has a path through the published reference data. This does not prove that the measurement validates the statement, that it is central to the statement’s subject, or that each edge is a logical inference.</p>
<p>Intuition: ripples reveal connections to inspect. The animation proves nothing; source review and theorem hypotheses determine what evidence actually supports a claim.</p>

Source review needs renewal · source changed: dashboard/src/atlas/main.js; source changed: dashboard/src/atlas/graph/traverse.js; source changed: dashboard/src/atlas/gl/points.js

## Bekenstein ratio (B) — node metric {#bekenstein-ratio}

<p class="entry-definition">The dashboard’s Bekenstein ratio is a source-size graph heuristic: file size in bits divided by (the recorded incident-edge count plus one) squared.</p>
<p class="entry-scope">Its producer uses curated blockedBy and blocks edges. It is not a physical Bekenstein bound, measured entropy or demonstration of holography.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## node temperature (T) — node metric {#node-temperature}

<p class="entry-definition">Node temperature is the producer’s rate of recorded successful closures per session over its recent-session window, grouped by file.</p>
<p class="entry-scope">It uses done-status entries and success attempt records, not general edit intensity. The name is metaphorical: it is not thermodynamic temperature or a measure of scientific value.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## spectral centrality (ε) — node metric {#spectral-centrality}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" x1="40" x2="14" y1="40" y2="20"></line><line stroke="var(--fg-dim)" x1="40" x2="66" y1="40" y2="18"></line><line stroke="var(--fg-dim)" x1="40" x2="16" y1="40" y2="54"></line><line stroke="var(--fg-dim)" x1="40" x2="40" y1="40" y2="14"></line><line stroke="var(--fg-dim)" x1="40" x2="64" y1="40" y2="58"></line><line stroke="var(--fg-dim)" x1="40" x2="30" y1="40" y2="68"></line><circle cx="14" cy="20" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="66" cy="18" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="16" cy="54" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="40" cy="14" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="64" cy="58" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="30" cy="68" fill="currentColor" r="3.5" stroke="none"></circle><circle cx="40" cy="40" fill="var(--heading)" r="7" stroke="var(--heading)"></circle></svg></div>
<p class="entry-definition">The dashboard’s historical “spectral centrality” value is a degree proxy: a node’s degree divided by the graph’s mean degree. A value of two means twice the average number of recorded undirected connections.</p>
<p>It is not eigenvector, Katz or Fiedler-vector centrality. High degree identifies a hub by this measure, but does not establish that removing it disconnects the graph; articulation points are tested separately.</p>
<p>Intuition: an airport with many routes is busy on the map. Whether it is the only bridge between regions is a different question.</p>

Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## Shannon entropy (H) — token metric {#shannon-entropy-tokens}

<p class="entry-definition">Token entropy is Shannon entropy of the empirical token-frequency distribution in a source file, in bits per token.</p>
<p class="entry-scope">It depends on tokenization and ignores long-range order and meaning. It is not a computable substitute for Kolmogorov complexity or a measure of proof correctness.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## Kolmogorov density (B/decl) — library metric {#kolmogorov-density}

<p class="entry-definition">The legacy Kolmogorov-density label refers to compressed source bytes per counted declaration. The current dashboard reports gzip compression with the byte counts and aggregation method exposed.</p>
<p class="entry-scope">This is a reproducible compression statistic for a specified input. It is not the uncomputable Kolmogorov complexity K; interpreter, encoding and decompressor overhead would matter even for an upper-bound comparison.</p>

<p>Source: <code>scripts/compute-universe-metrics.py</code></p>


Source review needs renewal · source changed: scripts/compute-universe-metrics.py

## PDG {#pdg}

<p class="entry-definition">The Particle Data Group publishes evaluated particle properties and reviews in the Review of Particle Physics. A value must be identified by edition, observable, units and uncertainty convention.</p>
<p class="entry-scope">PhysProof encodes selected cited values as input data. A theorem about those literals establishes a formal relation, not that the original experiment or reference was independently verified.</p>

<p>Source: <code>PhysProof/Validation/ParticleZooTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/ParticleZooTest.lean

## CODATA {#codata}

<p class="entry-definition">CODATA’s Task Group on Fundamental Constants publishes adjusted values and uncertainties from selected measurement data and consistency analyses. Each adjustment is a versioned scientific product.</p>
<p class="entry-scope">PhysProof encodes particular adjusted values as empirical inputs. Arithmetic relations between editions do not independently validate the adjustment or establish a statistical significance without covariance and uncertainty assumptions.</p>

<p>Source: <code>PhysProof/Validation/FundamentalConstantsTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/FundamentalConstantsTest.lean

## arXiv {#arxiv}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="38" rx="2" width="52" x="14" y="10"></rect><line stroke="var(--rule)" x1="22" x2="58" y1="20" y2="20"></line><line stroke="var(--rule)" x1="22" x2="58" y1="27" y2="27"></line><line stroke="var(--rule)" x1="22" x2="46" y1="34" y2="34"></line><circle cx="40" cy="8" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M40 11 L40 28" stroke="var(--fg-dim)"></path><path d="M30 60 L50 60" stroke="currentColor"></path><path d="M30 60 L24 70 M50 60 L56 70" stroke="currentColor"></path><circle cx="40" cy="60" fill="var(--ok)" r="2.4" stroke="none"></circle><path d="M40 48 L40 60" stroke="var(--fg-dim)"></path></svg></div>
<p class="entry-definition">arXiv is a moderated, openly accessible archive for research articles. An arXiv identifier locates a submission; adding a version suffix identifies a particular revision.</p>
<p>For example, <code>arXiv:1502.04573v5</code> identifies the full version of Cubitt, Pérez-García and Wolf’s theoretical spectral-gap undecidability paper. It is a theorem paper, not an experimental measurement report. arXiv hosting is not peer-review endorsement.</p>
<p>Intuition: an identifier is an address label, not a certificate of correctness. A citation gives readers a source to inspect; verifying that it supports a Lean statement is a separate task.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Corrected the implication that an arXiv identifier identifies a measurement or guarantees a formal theorem-to-source bridge.

## Measurement (with uncertainty) {#measurement-struct}

<p class="entry-definition">A Measurement records a rational central value and nonnegative uncertainty, physical dimension and citation metadata. Its interval is the encoded closed range [v−u,v+u].</p>
<p class="entry-scope">An uncertainty interval is not automatically guaranteed to contain the true value. Its statistical or systematic interpretation comes from the source; rational literals represent reported numbers, not perfect measurements.</p>

<p>Source: <code>PhysProof/Validation/Measurement.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/Measurement.lean

## consistentWith (interval containment) {#consistent-with}

<p class="entry-definition">Measurement.consistentWith means the entire encoded measurement interval is a subset of a stated bound. For closed intervals, this reduces to comparing the lower and upper endpoints.</p>
<p class="entry-scope">This is the project’s formal containment criterion. It is not the universal definition of statistical agreement and does not certify the measurement, its uncertainty convention or the model’s applicability.</p>

<p>Source: <code>PhysProof/Validation/Consistency.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/Consistency.lean

## Falsifier / falsifies {#falsifier}

<p class="entry-definition">A formal falsifier uses modus tollens: from T implying an encoded consistency relation, and failure of that relation, infer not T.</p>
<p class="entry-scope">The result concerns the full premise package T. Applying it to an experiment requires trustworthy measurement provenance, uncertainty interpretation and model applicability; mathematical validity alone does not supply them.</p>

<p>Source: <code>PhysProof/Validation/Falsifiability.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/Falsifiability.lean

## TestablePrediction (typeclass) {#testable-prediction-class}

<p class="entry-definition">TestablePrediction packages a model bound and an external Measurement for a type. Its isConsistent predicate checks containment of the measurement interval in that bound.</p>
<p class="entry-scope">Generic falsification lemmas concern the encoded implication. They do not certify a citation or measurement, derive the physical law or decide the model’s applicability to the world.</p>

<p>Source: <code>PhysProof/Validation/TestablePrediction.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/TestablePrediction.lean

## Validation as proof {#validation-as-proof}

<p class="entry-definition">Validation as proof makes a specific relation between encoded measurements and stated model bounds machine-checkable, with citations and explicit falsification conditions.</p>
<p class="entry-scope">The kernel checks the encoded relation. It does not certify the original measurement, uncertainty model, citation accuracy or applicability of the model to the world. A consistency theorem alone does not derive the physical law being tested.</p>

<p>Source: <code>docs/VALIDATION-AS-PROOF.md</code></p>


Source review needs renewal · source changed: PhysProof/Validation/TestablePrediction.lean

## Cross-experiment validation {#cross-validation}

<p class="entry-definition">The validation library compares encoded measurements by checking interval overlap, separation and related cross-experiment relations.</p>
<p class="entry-scope">Overlap alone is not independent corroboration, especially if experiments share data or systematics; non-overlap of one-sigma intervals alone is not decisive inconsistency. The relation and uncertainty conventions must be interpreted.</p>

<p>Source: <code>PhysProof/Validation/CrossValidation.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/CrossValidation.lean

## Experimental tension (disjoint intervals) {#experimental-tension}

<p class="entry-definition">An experimental tension is a discrepancy between results intended to estimate compatible quantities under stated models. PhysProof can prove that specified encoded intervals are disjoint.</p>
<p class="entry-scope">Disjoint one-sigma intervals do not imply that one measurement is wrong or that new physics is required. Assess significance, correlations, systematics and model dependence separately.</p>

<p>Source: <code>PhysProof/Validation/Consistency.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/Consistency.lean

## Empirical pill (the validation scoreboard) {#empirical-pill}

<p class="entry-definition">The empirical pill summarizes the dashboard’s registered benchmark data and formal validation relations, with detail available in the validation view.</p>
<p class="entry-scope">Its totals describe the current registry. Passing interval containment is not automatically one-sigma statistical validation, independent experiment replication or a measure of how much of known physics is proved.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Source review needs renewal · source changed: dashboard/src/html/client-app.js; source changed: docs/DASHBOARD-GUIDE.md; source changed: dashboard/src/html/validation-report.js

## Precision ladder {#precision-ladder}

<p class="entry-definition">A precision ladder compares reported relative uncertainties, uncertainty divided by the absolute central value, on a logarithmic axis. PhysProof’s current empirical report presents this comparison as an uncertainty atlas, grouped by domain.</p>
<p class="entry-scope">A plotted record needs a finite nonzero central value and a finite positive uncertainty. Records without a usable ratio remain available in the list. The displayed uncertainty is not automatically a standard deviation or confidence interval, and smaller relative uncertainty is not a uniform measure of statistical significance or proof strength.</p>
<p>Sources: <code>dashboard/src/html/client-app.js</code> (older precision-ladder function), <code>dashboard/src/html/validation-report.js</code> (current uncertainty atlas), <code>docs/DASHBOARD-GUIDE.md</code> and <a href="https://physics.nist.gov/cuu/Uncertainty/coverage.html" target="_blank" rel="noopener">NIST uncertainty conventions</a>.</p>


Source review needs renewal · source changed: dashboard/src/html/client-app.js; source changed: dashboard/src/html/validation-report.js; source changed: docs/DASHBOARD-GUIDE.md

## build-queue {#build-queue}

<p class="entry-definition">The in-house construction backlog (<code>make build-queue</code>) of mathematics PhysProof will build itself, in priority order, per the <a href="#charter">Yang-Mills Construction Charter</a>. It replaces the older "Mathlib-blocked" framing: when a proof needs infrastructure Mathlib lacks, that gap is a build-queue item to construct here, not an upstream dependency to wait on. When the <a href="#attackable-sorry">attackable-sorry</a> pool is dry, build-queue construction is the default work.</p>
<!--P:build-queue--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="18" stroke="var(--ok)" width="22" x="14" y="50"></rect><rect fill="none" height="18" width="22" x="44" y="50"></rect><rect fill="none" height="18" stroke="var(--fg-dim)" width="22" x="24" y="30"></rect><rect fill="none" height="14" stroke="var(--rule)" width="22" x="30" y="12"></rect><path d="M70 30 l6 6 -6 6" stroke="var(--accent2)"></path><line stroke="var(--accent2)" x1="58" x2="75" y1="36" y2="36"></line></svg></div><p class="plain-text">Think of a master carpenter who refuses to wait for a hardware store to stock the special joint she needs — she keeps a <strong>shop backlog</strong> of parts to fabricate herself, in priority order, and turns to it whenever the main job is blocked. That backlog is the build-queue: the list of mathematical infrastructure PhysProof will construct in-house rather than treating as an outside dependency. The key reframing is that a missing Mathlib result is not a wall to wait behind but the <strong>next item to build</strong>. When there are no ready-to-attack open proofs left, working down this queue is the default job — the shop never idles waiting on a supplier.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · The queue is derived from charter layer and priority tables, with L2/sorry cross-references. The workshop analogy expresses policy, not proof completion.

## Yang-Mills Construction Charter {#charter}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 14 h28 l8 8 v48 h-36 z" fill="none" stroke="var(--heading)"></path><path d="M50 14 v8 h8" fill="none" stroke="var(--heading)"></path><line stroke="var(--fg-dim)" x1="28" x2="50" y1="30" y2="30"></line><line stroke="var(--fg-dim)" x1="28" x2="50" y1="38" y2="38"></line><line stroke="var(--fg-dim)" x1="28" x2="44" y1="46" y2="46"></line><circle cx="42" cy="58" fill="none" r="7" stroke="var(--ok)"></circle><path d="M38 58 l3 3 5 -6" stroke="var(--ok)"></path></svg></div>
<p class="entry-definition">The Yang–Mills Construction Charter is PhysProof’s commitment to construct the missing mathematics for its four-dimensional Yang–Mills program in-house while reusing suitable Mathlib results.</p>
<p>Its fifteen-layer plan organizes prerequisites and named construction targets. It is a research commitment, not evidence that the layers are complete or a guarantee of a completion date.</p>
<p>It resembles a workshop’s promise to make missing parts rather than wait indefinitely for a supplier; the design and manufacture can still contain unresolved problems.</p>

Source review needs renewal · source changed: docs/YANG-MILLS-CONSTRUCTION.md

## Mathlib-debt {#mathlib-debt}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="56" rx="3" width="48" x="16" y="12"></rect><line stroke="var(--fg-dim)" x1="24" x2="56" y1="24" y2="24"></line><line stroke="var(--fg-dim)" x1="24" x2="56" y1="36" y2="36"></line><line stroke="var(--fg-dim)" x1="24" x2="56" y1="48" y2="48"></line><circle cx="30" cy="24" fill="var(--warn)" r="2.6" stroke="none"></circle><circle cx="30" cy="36" fill="var(--warn)" r="2.6" stroke="none"></circle><circle cx="30" cy="48" fill="var(--warn)" r="2.6" stroke="none"></circle></svg></div>
<p class="entry-definition">Mathlib-debt is the project’s historical label for a registry of missing mathematical constructions and their in-house retirement plans. Plans name target files, charter layers and rough work estimates.</p>
<p>A registry entry records work to do; it does not prove the result or make every consumer depend on it. An admitted axiom appears in #print axioms only when that declaration’s measured dependency closure reaches it.</p>
<p>The ledger is a labelled unpaid construction obligation, not a receipt showing it has been paid.</p>

Source review needs renewal · source changed: PhysProof/Axioms/MathLibDebt.lean

## axiom-discharge {#axiom-discharge}

<p class="entry-definition">An axiom-discharge finding identifies a theorem closed directly by invoking an admitted project axiom. The theorem is valid relative to that assumption, but the assumption has not been proved by its invocation.</p>
<p class="entry-scope">If the invoked axiom simply is the intended conclusion, relabeling its use as a completed derivation hides the open work. Typed companions and the axiom ledger should preserve the intended unproved claim.</p>

<p>Source: <code>scripts/detect-axiom-discharge.py</code></p>


Source review needs renewal · source changed: scripts/detect-axiom-discharge.py

## exfalso (vacuous close) {#exfalso}

<p class="entry-definition"><code>exfalso</code> replaces the current goal by <code>False</code>, using the constructive principle that a contradiction implies any proposition. It is a standard valid proof step.</p>
<p class="entry-scope">The audit concern is a supposedly substantive result made vacuous by impossible premises. Deriving a contradiction during a legitimate proof of a negation is not that defect, and <code>exfalso</code> itself does not require classical logic.</p>

<p>Source: <code>scripts/detect-exfalso-vacuous.py</code></p>


Source review needs renewal · source changed: scripts/detect-exfalso-vacuous.py

## supersession {#supersession}

<p class="entry-definition">A supersession is the project’s expanded session-start workflow, combining calibration, core startup, guards and report or dashboard regeneration through the current Makefile target.</p>
<p>Under the coordination contract, the named integrator owns this global workflow. A worker supplies scoped changes and evidence from its own worktree rather than invoking supersession independently.</p>
<p>Like an opening inspection, it records the checks that ran; a completed checklist does not guarantee every mathematical statement or physical interpretation is correct.</p>

Source review needs renewal · source changed: Makefile; source changed: docs/COORDINATION.md

## TestablePrediction {#testable-prediction}

<p class="entry-definition">The <code>Validation/</code> scaffold for comparing an externally recorded measurement interval with a stated model bound. A registered theorem can prove interval containment or exclusion, with a source citation and a rival prediction that would fail. The measurement and its uncertainty remain empirical inputs; the theorem does not establish their provenance or the model's applicability. See <code>docs/VALIDATION-AS-PROOF.md</code> and the current <a href="/validation">validation catalogue</a>.</p>
<!--P:testable-prediction--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 50 L66 50" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M26 46 L26 54" stroke="var(--fg-dim)"></path><path d="M54 46 L54 54" stroke="var(--fg-dim)"></path><path d="M36 50 L44 50" stroke="var(--ok)" stroke-width="3"></path><circle cx="40" cy="50" fill="var(--ok)" r="3.4" stroke="none"></circle><path d="M40 50 L40 22"></path><path d="M28 22 L52 22" stroke="var(--heading)"></path><path d="M28 22 L22 34"></path><path d="M28 22 L34 34"></path><path d="M22 34 A6 6 0 0 0 34 34"></path><path d="M52 22 L46 34"></path><path d="M52 22 L58 34"></path><path d="M46 34 A6 6 0 0 0 58 34"></path></svg></div><p class="plain-text">Think of the recorded interval and the model bound as two marked regions on a number line. Lean checks whether the whole interval fits inside the bound, or whether the regions are disjoint. This can expose an approximation that measurements exclude, as in the leading hydrogen spectrum. Source review, experimental assumptions and a derivation of the bound are separate parts of the evidence trail. An encoded uncertainty is not automatically a confidence interval, and arithmetic agreement does not prove a physical theory.</p></div></details><!--/P-->



Source review needs renewal · source changed: PhysProof/Validation/TestablePrediction.lean

## Tetrahedron {#tetrahedron}

<p class="entry-definition">A Tetrahedron adds an operational or empirical-reference vertex to a project Triangle grouping. It records how a fourth item relates to the three modeled claims.</p>
<p class="entry-scope">A calibration parameter, a benchmark literal and an independently reproduced experiment are different evidence. Grouping them in a structure does not supply a new physical validation of every side.</p>

<p>Source: <code>PhysProof/Foundations/TrianglePattern.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The definition and empirical/calibration distinction are accurate; replaced an indirect source locator.

## file confidence {#confidence}

<p class="entry-definition">File confidence is an authored review score summarizing concerns such as statement quality, proof gaps, assumptions, witness adequacy and documentation.</p>
<p class="entry-scope">It is a heuristic rating, not a calibrated probability of expert acceptance. Proof-kind classifications also require scope and source evidence; neither score replaces a kernel check or semantic review.</p>

<p>Source: <code>PROTOCOLS.md</code></p>


Source review needs renewal · source changed: PROTOCOLS.md

## heartbeat {#heartbeat}

<p class="entry-definition">A heartbeat is an attributed reflective record of what happened, what was learned, remaining uncertainty and the next decision during project work.</p>
<p class="entry-scope">The continuity contract governs when and how records are written. Historical heartbeats are immutable; later corrections are appended with attribution. A heartbeat is a narrative record, not evidence that every described check ran.</p>

<p>Source: <code>docs/SESSION-CONTINUITY.md</code></p>


Source review needs renewal · source changed: docs/SESSION-CONTINUITY.md

## trust-weighted count {#trust-weighted}

<p class="entry-definition">A trust-weighted count applies explicitly chosen weights to classified results to summarize the corpus. The displayed value depends on the current categories, weights and input revision.</p>
<p class="entry-scope">These weights are reporting conventions, not probabilities that theorems are true. Inspect the current producer and bucket definitions; an aggregate cannot turn a vacuous or assumed result into a substantive proof.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The reporting-convention and non-probability qualifications match the actual implementation.

## universe metrics {#universe-metrics}

<p class="entry-definition">Universe metrics are the dashboard’s measured source and graph statistics together with an explicitly assumed energy scenario: connectivity, entropy-derived effective modes, dependent counts, source compression and assumed power times duration.</p>
<p class="entry-scope">These quantities are not measurements of physical quantum coherence, standard Kolmogorov complexity or metered electricity. The former Landauer-per-proof interpretation was withdrawn; source and producer fingerprints identify each snapshot.</p>

<p>Source: <code>docs/DASHBOARD-GUIDE.md</code></p>


Source review needs renewal · source changed: docs/DASHBOARD-GUIDE.md; source changed: scripts/compute-universe-metrics.py

## live feed / emission events {#live-feed}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 64 L14 16" stroke="var(--rule)" stroke-width="1.5"></path><circle cx="14" cy="22" fill="var(--ok)" r="3" stroke="var(--ok)"></circle><circle cx="14" cy="36" fill="var(--accent2)" r="3" stroke="var(--accent2)"></circle><circle cx="14" cy="50" fill="var(--warn)" r="3" stroke="var(--warn)"></circle><circle cx="14" cy="64" fill="currentColor" r="3" stroke="currentColor"></circle><path d="M20 22 L60 22" stroke="var(--fg-dim)"></path><path d="M20 36 L52 36" stroke="var(--fg-dim)"></path><path d="M20 50 L64 50" stroke="var(--fg-dim)"></path><path d="M20 64 L46 64" stroke="var(--fg-dim)"></path><path d="M66 16 L70 16 M66 16 L66 12" stroke="var(--heading)" stroke-width="1.4"></path></svg></div>
<p class="entry-definition">The live feed is the dashboard’s timestamped stream of attributed project activity and telemetry. The emitter records typed events such as discoveries, proof reports and changes of approach.</p>
<p>An event is an authored report, not proof that the described check succeeded. Production work needs explicit author and investigation attribution and, where required, an integrator-assigned session.</p>
<p>A running log helps readers follow the work between commits. Its claims still need the linked evidence.</p>

Source review needs renewal · source changed: scripts/emit.sh; source changed: docs/SESSION-CONTINUITY.md

## contagion {#contagion}

<p class="entry-definition">Contagion tracks declarations depending on admitted or unproved material, including transitive uses of sorryAx that may not be visible in a consumer’s source.</p>
<p class="entry-scope">Source-level dependency estimates and kernel axiom-closure reports have different scopes. Replacing a sorry with a named axiom changes its labeling, not whether the mathematical obligation has been proved.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source review needs renewal · source changed: scripts/axiom-contagion.py; source changed: scripts/axiom-closure-census.py

## integrity audit {#integrity}

<p class="entry-definition">The integrity suite runs a collection of checks for known proof, metadata, documentation and workflow defects. Its results identify detected findings and the checks that ran on a given input.</p>
<p class="entry-scope">Passing the suite does not establish every specification’s meaning or guarantee no defect remains. The current target inventory and evidence receipt are preferable to a fixed glossary count.</p>

<p>Source: <code>docs/AUDIT-PROTOCOL.md</code></p>


Source review needs renewal · source changed: Makefile

## difficulty calibration {#calibration}

<p class="entry-definition">Difficulty calibration compares earlier task estimates with recorded attempts and outcomes to improve later planning.</p>
<p class="entry-scope">A score is only as informative as its labels, sample and measurement rule. It is not a calibrated probability of theorem truth or a guarantee that future estimates will be accurate.</p>

<p>Source: <code>scripts/calibrate-difficulty.py</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The script reads expected/actual journal labels and updates matching open entries; the definition appropriately limits predictive meaning.

## autonomy levels {#autonomy-levels}

<p class="entry-definition">Autonomy levels classify actions by the initiative or approval normally required under the project collaboration contract. Current user instructions and standing directives determine the authorization for a particular action.</p>
<p class="entry-scope">DIRECTIVES takes precedence over AUTONOMY defaults, including standing level-2 authorization for infrastructure and tooling. An authorized action should not be re-queued merely because an older taxonomy describes a proposal step. Authorization remains subject to the assigned worker or integrator role and owned scope.</p>

<p>Source: <code>DIRECTIVES.md</code></p>


Source review needs renewal · source changed: DIRECTIVES.md; source changed: docs/COORDINATION.md

## directives {#directives}

<p class="entry-definition">DIRECTIVES.md records standing user instructions and their supersession history. It takes precedence over default project collaboration guidance.</p>
<p class="entry-scope">Read active directives together with current user authorization. CLAUDE.md and the dashboard contain generated project snapshots; they are not substitutes for the current instruction source.</p>

<p>Source: <code>DIRECTIVES.md</code></p>


Source review needs renewal · source changed: DIRECTIVES.md

## proposal queue {#proposal-queue}

<p class="entry-definition">The proposal queue records proposed work, its rationale, originating session, authorization level and decision status. Status can change as proposals are decided, withdrawn or expire.</p>
<p class="entry-scope">It is a managed JSON store, not an immutable append-only historical document. Existing standing authorization must be consulted before treating a proposal as approval-gated.</p>

<p>Source: <code>scripts/proposal-queue.py</code></p>


Source reviewed 2026-10-13 at revision 359e06189ca4 · The validated mutable JSON store retains rationale, session, level and status; approval/rejection/withdrawal/expiry mutate state. Existing conversational authorization remains relevant. Local source review; external access dates, where present, are inherited rather than re-fetched.

## governance state {#governance-state}

<p class="entry-definition">Governance state aggregates operational information such as regime, open proposals, review timing, directives and current audit summaries for briefing and dashboard consumers.</p>
<p class="entry-scope">It is a generated snapshot. Its freshness and inputs must be checked; a status label or runtime estimate does not certify that every summarized action occurred.</p>

<p>Source: <code>scripts/governance-state.py</code></p>


Source reviewed 2026-10-13 at revision 359e06189ca4 · The generated snapshot aggregates regime, proposals, review timing, directives and audit summaries and now makes several unavailable/stale inputs explicit. It does not certify completed actions. Local source review; external access dates, where present, are inherited rather than re-fetched.

## temporal awareness {#temporal-awareness}

<p class="entry-definition">Temporal awareness is the workflow’s recorded time and scheduling context, including timestamps, previous-activity estimates and usage-window telemetry.</p>
<p>The temporal helper identifies the latest recorded session end from a dated <code>session_end</code> event or an explicit epoch on a session-end log record. Without valid evidence, the end time remains unknown. A reset countdown is not a measure of remaining intellectual work or authorization to stop.</p>
<p>It is a clock and a bookmark, not a reliable measurement of progress.</p>

Source review needs renewal · source changed: scripts/temporal-check.sh; source changed: DIRECTIVES.md

## meta-review loop {#meta-review}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="34" cy="34" r="18" stroke="currentColor"></circle><line stroke="var(--heading)" stroke-width="2.4" x1="47" x2="66" y1="47" y2="66"></line><circle cx="34" cy="34" fill="var(--accent2)" r="3" stroke="none"></circle><circle cx="34" cy="23" fill="var(--ok)" r="2" stroke="none"></circle><circle cx="45" cy="34" fill="var(--ok)" r="2" stroke="none"></circle><circle cx="34" cy="45" fill="var(--ok)" r="2" stroke="none"></circle><circle cx="23" cy="34" fill="var(--warn)" r="2" stroke="none"></circle><line stroke="var(--rule)" stroke-width="1.2" x1="34" x2="34" y1="23" y2="45"></line><line stroke="var(--rule)" stroke-width="1.2" x1="23" x2="45" y1="34" y2="34"></line></svg></div>
<p class="entry-definition">The meta-review loop periodically combines project signals about anchor progress, honesty findings, emissions, vocabulary, contract adherence, loop behavior and directives.</p>
<p>The current due check uses twenty sessions or thirty days since the last recorded review. These are heuristic summaries of available records; a passing report does not establish complete policy compliance or scientific correctness.</p>
<p>Like reviewing a voyage’s log, it helps identify patterns that are difficult to see during individual maneuvers.</p>

Source reviewed 2026-10-13 at revision 359e06189ca4 · The seven named check families and cadence of 20 sessions or 30 days remain current. First/malformed state additionally forces review; the entry does not claim otherwise or certify exhaustive compliance. Local source review; external access dates, where present, are inherited rather than re-fetched.

## drift detection {#drift-detection}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="2.4" x1="16" x2="16" y1="14" y2="66"></line><line stroke="var(--rule)" stroke-dasharray="3 4" x1="16" x2="50" y1="24" y2="40"></line><rect height="12" rx="2" stroke="var(--warn)" width="18" x="48" y="34"></rect><line stroke="currentColor" x1="16" x2="30" y1="24" y2="30"></line><rect height="10" rx="2" stroke="var(--ok)" stroke-dasharray="2 3" width="14" x="22" y="22"></rect><path d="M52 58 Q57 54 62 58 T72 58" stroke="var(--accent2)" stroke-width="1.4"></path></svg></div>
<p class="entry-definition">Drift detection compares project descriptions or recorded behavior with the state and policies they are meant to describe. PhysProof uses several targeted checks and the periodic meta-review to surface discrepancies.</p>
<p>These checks cover different risks, including stale narration, missing disclosures and operational deviations. They are limited by their inputs and patterns; the modesty audit specifically targets selected stale under-claims.</p>
<p>A warning is a prompt to compare the story with its evidence, not an automatic verdict that the story is false.</p>

Source reviewed 2026-10-13 at revision 359e06189ca4 · Periodic targeted checks compare records against policy; the modesty detector specifically covers selected stale under-claims using documented conservative patterns. Findings remain prompts for checking. Local source review; external access dates, where present, are inherited rather than re-fetched.

## modesty audit {#modesty-audit}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--heading)" x1="40" x2="40" y1="14" y2="24"></line><line stroke="currentColor" x1="18" x2="62" y1="24" y2="24"></line><line stroke="var(--fg-dim)" x1="18" x2="12" y1="24" y2="40"></line><line stroke="var(--fg-dim)" x1="18" x2="24" y1="24" y2="40"></line><path d="M12 40 a6 6 0 0 0 12 0" stroke="var(--ok)"></path><line stroke="var(--fg-dim)" x1="62" x2="56" y1="24" y2="46"></line><line stroke="var(--fg-dim)" x1="62" x2="68" y1="24" y2="46"></line><path d="M56 46 a6 6 0 0 0 12 0" stroke="var(--warn)"></path><circle cx="18" cy="36" fill="currentColor" r="3" stroke="none"></circle><circle cx="62" cy="40" fill="var(--warn)" r="2" stroke="none"></circle><line stroke="var(--rule)" x1="36" x2="44" y1="58" y2="58"></line></svg></div>
<p class="entry-definition">The modesty audit is a static check for selected stale under-claims: retired axioms narrated as live, completed proof work narrated as sorry-bodied, and obsolete axiom-discharge wording.</p>
<p>It scans configured current prose/code-comment surfaces and excludes historical records. Nearby qualifications and reasoned allowlist entries affect findings; source patterns do not establish every statement’s proof status.</p>
<p>It helps find an old label on a repaired component, while leaving the actual repair and its evidence to be checked.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Replaced claims of definitive underclaim detection with heuristic scope.

## fabrication lint {#fabrication-lint}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="44" rx="2" stroke="currentColor" width="34" x="14" y="12"></rect><line stroke="var(--rule)" x1="20" x2="42" y1="22" y2="22"></line><line stroke="var(--rule)" x1="20" x2="42" y1="30" y2="30"></line><line stroke="var(--bad)" stroke-dasharray="3 3" x1="20" x2="34" y1="38" y2="38"></line><circle cx="58" cy="50" r="12" stroke="var(--bad)" stroke-width="2.2"></circle><line stroke="var(--bad)" stroke-width="2.2" x1="67" x2="74" y1="59" y2="66"></line><path d="M53 45 L63 55 M63 45 L53 55" stroke="var(--bad)" stroke-width="1.6"></path></svg></div>
<p class="entry-definition">The fabrication lint checks eligible identifiers and Lean paths mentioned in current prose against the implementation and repository history it searches. It distinguishes absent names, never-seen paths, moved paths and qualified planning mentions.</p>
<p>A token match establishes presence in that search universe, not that the cited theorem has the claimed type or is proved. Conversely, an absence finding needs review for renames, qualification and missing dependencies.</p>
<p>It checks whether a catalogue label points to something; checking what that object actually does is a separate task.</p>

Source review needs renewal · source changed: scripts/lint-name-existence.py

## session objective {#session-objective}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 64 L34 26 L44 44 L52 32 L66 64 Z" stroke="currentColor"></path><line stroke="var(--heading)" x1="34" x2="34" y1="26" y2="12"></line><path d="M34 12 L48 16 L34 20 Z" fill="var(--ok)" stroke="none"></path><circle cx="34" cy="26" fill="var(--accent2)" r="2.5" stroke="none"></circle><path d="M14 64 L66 64" stroke="var(--rule)"></path><path d="M52 32 L57 38" stroke="var(--fg-dim)" stroke-dasharray="2 3"></path></svg></div>
<p class="entry-definition">A session objective states the work the session intends to accomplish and what outcome would count as progress. The briefing derives candidates and fallbacks from current priority, regime and blocker records.</p>
<p>It is a plan to be revised as evidence changes, not proof that a selected statement is true or a license to reserve a session independently of the integrator.</p>
<p>Like naming a destination before setting out, it helps explain a change of route without treating the original route as guaranteed.</p>

Source review needs renewal · source changed: scripts/compose-briefing.py; source changed: docs/COORDINATION.md

## priority ranking {#priority-ranking}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line x1="14" x2="58" y1="22" y2="22"></line><line x1="14" x2="50" y1="40" y2="40"></line><line x1="14" x2="42" y1="58" y2="58"></line><circle cx="66" cy="22" fill="currentColor" r="4" stroke="none"></circle><circle cx="66" cy="40" fill="var(--fg-dim)" r="3" stroke="none"></circle><circle cx="66" cy="58" fill="var(--fg-dim)" r="2" stroke="none"></circle><path d="M70 14 L70 66" stroke="var(--accent2)" stroke-width="2.4"></path><path d="M66 18 L70 14 L74 18" stroke="var(--accent2)"></path></svg></div>
<p class="entry-definition">Priority ranking is a heuristic ordering of proof targets. The current scorer combines a persistence-based score with contagion, sketch-progress, statement-triage and estimated unblocking effects.</p>
<p>The numbers are planning weights, not probabilities of success or theorem truth. A high-ranked target still needs statement verification and a concrete proof plan.</p>
<p>A work queue can prioritize repairing a foundation used by many other tasks, while remaining uncertain how hard the repair will be.</p>

Source review needs renewal · source changed: scripts/contagion-priority.py

## statement triage {#statement-triage}

<p class="entry-definition">Statement triage screens unproved declarations for patterns suggesting impossible, circular or weakened claims before expensive proof work begins.</p>
<p class="entry-scope">Static patterns are advisory. A VALID label means no configured pattern fired, not that the statement has been proved true; historical defect rates describe the audited sample, not a constant current prevalence.</p>

<p>Source: <code>scripts/validate-statements.py</code></p>


Source review needs renewal · source changed: scripts/validate-statements.py

## triage verdict {#triage-verdict}

<p class="entry-definition">A triage verdict records the result of a statement screen, such as no detected red flag, suspicious structure or likely bug. Dependency tools can separately flag reliance on admitted or weakened results.</p>
<p class="entry-scope">These labels guide investigation. They are not kernel theorems that a statement is true, false or vacuous; a conditional proof can typecheck while remaining dependent on an unproved premise.</p>

<p>Source: <code>scripts/validate-statements.py</code></p>


Source review needs renewal · source changed: scripts/validate-statements.py

## tainted node {#tainted-node}

<p class="entry-definition">A tainted-node finding identifies a declaration or module whose reported result may depend on an admitted gap or a weakened specification, such as a placeholder True field.</p>
<p class="entry-scope">A True field imposes no meaningful constraint, so it can leave the intended property unmodeled. It does not logically make every theorem about the remaining structure vacuous; each downstream claim needs statement-level review.</p>

<p>Source: <code>scripts/structure-field-audit.py</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · A True-field scan flags potential statement weakness; co-location and heuristics do not prove every consumer vacuous.

## trust level (axiom strata) {#trust-level}

<p class="entry-definition">A trust level categorizes an assumption or result according to the project’s declared evidence policy, distinguishing accepted logical axioms, proved dependencies, admitted mathematical or physical premises and open gaps.</p>
<p class="entry-scope">The category system and dependency source are reporting conventions. A curated graph score is not a full kernel axiom closure, and an accepted logical axiom does not certify scientific interpretation.</p>

<p>Source: <code>scripts/axiom-stratification.py</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The entry’s warning that a curated score is not a kernel closure is essential and supported by the BFS implementation.

## axiom debt {#axiom-debt}

<p class="entry-definition">Axiom debt is the collection of admitted assumptions still requiring proof, reconstruction or explicit scientific justification in the project.</p>
<p class="entry-scope">Mathematical construction debt, physical premises and open research assumptions are not all the same category. Replacing a genuinely unproved assumption with a named ledger entry makes it visible but does not discharge it.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The entry correctly separates different classes of admitted assumptions and does not equate a ledger with discharge.

## SHAPED vs PROVEN {#shaped-vs-proven}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M10 62 L30 30 L42 46 L54 22 L70 62 Z" stroke="var(--fg-dim)"></path><path d="M54 22 L60 28 L48 32 Z" fill="var(--ok)" stroke="none"></path><path d="M12 60 C24 50 30 56 40 50 C50 44 58 54 68 48" stroke="var(--accent2)" stroke-dasharray="4 3" stroke-width="1.6"></path><circle cx="54" cy="22" fill="var(--ok)" r="3" stroke="none"></circle><circle cx="40" cy="50" fill="var(--warn)" r="2.4" stroke="none"></circle></svg></div>
<p class="entry-definition">SHAPED is the release audit’s verdict when a pillar has no blockers under the configured criteria and available project records. BLOCKED means at least one configured blocker remains.</p>
<p>This planning verdict permits specified named gaps and assumptions. It is not a claim that the pillar is proved, sorry-free, or semantically complete. The progress percentage compares current blockers with the maximum previously observed by that report.</p>
<p>A mapped route is different from reaching the summit, and a map can itself need revision.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed a universal accounting guarantee stronger than the checker.

## release audit {#release-audit}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="56" rx="4" width="40" x="20" y="12"></rect><line stroke="var(--ok)" x1="28" x2="34" y1="24" y2="24"></line><path d="M27 23 l2 2 l4 -5" stroke="var(--ok)" stroke-width="1.8"></path><line stroke="var(--fg-dim)" stroke-width="1.4" x1="38" x2="52" y1="24" y2="24"></line><path d="M27 35 l2 2 l4 -5" stroke="var(--ok)" stroke-width="1.8"></path><line stroke="var(--fg-dim)" stroke-width="1.4" x1="38" x2="52" y1="35" y2="35"></line><line stroke="var(--bad)" x1="28" x2="34" y1="47" y2="47"></line><line stroke="var(--bad)" stroke-width="1.8" x1="28" x2="34" y1="44" y2="50"></line><line stroke="var(--bad)" stroke-width="1.8" x1="34" x2="28" y1="44" y2="50"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="38" x2="52" y1="47" y2="47"></line></svg></div>
<p class="entry-definition">The release audit evaluates the configured pillar and release criteria against project ledgers and generated reports, returning blockers and readiness labels.</p>
<p>Its SHAPED or RELEASE_READY verdict means those configured checks passed on those inputs. It does not certify every theorem, replace a build and semantic review, or authorize a worker to publish.</p>
<p>It is one reviewed checklist in a release process, not a universal certificate of correctness.</p>

Source review needs renewal · source changed: docs/COORDINATION.md

## honesty self-test {#honesty-self-test}

<p class="entry-definition">The honesty self-test checks audit detectors against a finite corpus of planted defects and clean controls, helping catch regressions in the tooling.</p>
<p class="entry-scope">Passing establishes the expected responses on those fixtures. It does not show that every future defect will be detected or that every possible clean proof avoids false alarms.</p>

<p>Source: <code>scripts/test-honesty-detectors.py</code></p>


Source review needs renewal · source changed: scripts/test-honesty-detectors.py

## mutation testing {#mutation-testing}

<p class="entry-definition">Mutation testing deliberately changes an input, program or claim and checks whether the intended validation detects that change. Negative controls also check that valid cases remain accepted.</p>
<p class="entry-scope">Rejecting the planted mutants establishes discrimination on those examples. It does not prove a validator complete for every possible wrong measurement or a detector sound for all inputs.</p>

<p>Source: <code>PhysProof/Validation/MutationTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/MutationTest.lean

## parallel proof session {#parallel-session}

<p class="entry-definition">A parallel session coordinates independent workers on agreed tasks and interfaces, with each writer using its own worktree, branch and shared path claim.</p>
<p>The named integrator assigns sessions and owns global lifecycle, integration and publication. An unassigned investigation keeps local evidence rather than borrowing the canonical session number. Claims coordinate cooperating checkouts; they are not a universal writer fence.</p>
<p>Separate workbenches prevent accidental overlap, while a shared assembly plan is still needed to combine the parts.</p>

Source review needs renewal · source changed: docs/COORDINATION.md

## worktree isolation {#worktree-isolation}

<p class="entry-definition">A Git worktree gives a task a separate checkout backed by shared repository history. PhysProof pairs each writing worktree with a branch and a claim for its owned paths.</p>
<p>Use a separate writable build cache and coordinate shared interfaces. Worktrees still share resources such as Git administration and external services; they do not grant independent authority over integration or publication.</p>
<p>A separate desk protects local papers, but does not create a separate building or an independent release process.</p>

Source review needs renewal · source changed: docs/COORDINATION.md

## sorry2lemma / disprove {#sorry2lemma}

<p class="entry-definition">The sorry2lemma workflow attempts to replace an open proof with a justified lemma or finds a counterexample showing that the statement needs repair.</p>
<p class="entry-scope">A candidate must meet the project’s statement-integrity and integration checks. Builds use scripts/lake-build.sh; a local successful command alone is not the whole landing or publication gate.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The glossary appropriately describes candidate proof/counterexample work and requires statement/build/integration checks.

## Sketch DB {#sketch-db}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M14 24 H66 M14 44 H66 M14 64 H66" stroke="var(--fg-dim)" stroke-width="1.4"></path><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="20" y="14"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="34" y="14"></rect><rect fill="none" height="10" rx="1" stroke="var(--warn)" stroke-dasharray="3 3" width="10" x="48" y="14"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="20" y="34"></rect><rect fill="none" height="10" rx="1" stroke="var(--warn)" stroke-dasharray="3 3" width="10" x="34" y="34"></rect><rect fill="none" height="10" rx="1" stroke="var(--warn)" stroke-dasharray="3 3" width="10" x="48" y="34"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="20" y="54"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="34" y="54"></rect><rect fill="var(--ok)" height="10" rx="1" stroke="none" width="10" x="48" y="54"></rect></svg></div>
<p class="entry-definition">The Sketch DB extracts partial proof outlines from configured comment patterns in Lean files and records a heuristic completion fraction from recognized steps and gap markers.</p>
<p>A step labelled proved by the extractor means its comment lacked a configured gap marker; the extractor does not compile that step. Sketch progress helps planning and needs actual Lean checks before it supports a proof claim.</p>
<p>It is a checklist written beside the work, not an inspection certificate for every checked box.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Corrected the implication that comment-marked steps have been proved.

## obligations {#obligations}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 12 H58 V68 L50 62 L44 68 L38 62 L32 68 L26 62 L22 68 Z" fill="none" stroke="var(--fg-dim)"></path><path d="M30 24 H50" stroke="var(--heading)" stroke-width="2.2"></path><circle cx="31" cy="34" fill="var(--ok)" r="2.4" stroke="none"></circle><path d="M37 34 H50" stroke="currentColor" stroke-width="1.6"></path><circle cx="31" cy="44" fill="var(--ok)" r="2.4" stroke="none"></circle><path d="M37 44 H50" stroke="currentColor" stroke-width="1.6"></path><circle cx="31" cy="54" fill="none" r="2.4" stroke="var(--warn)"></circle><path d="M37 54 H46" stroke="currentColor" stroke-width="1.6"></path></svg></div>
<p class="entry-definition">The obligations report gathers a tracked target’s source signature, hypotheses, recorded blockers, contagion information, sketch progress and strategy hints into one planning view.</p>
<p>These are source and ledger summaries, not a complete kernel-generated list of all mathematical prerequisites. The report consumes Sketch DB information; it does not verify the sketch or produce its completion estimate.</p>
<p>It resembles an itemized work note assembled from several ledgers, whose entries still need checking against the actual job.</p>

Source review needs renewal · source changed: scripts/proof-obligations.py; source changed: Makefile

## Lean 4 (proof assistant) {#lean4}

<p class="entry-definition">Lean 4 is a programming language and proof assistant based on dependent type theory. Its kernel checks that elaborated proof terms have their stated types under the declarations and axioms in the environment.</p>
<p class="entry-scope">A checked term may still depend on <code>sorryAx</code>, other admitted axioms or a weak specification. Independent replay and statement review complement compilation.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Checked the ordinary kernel-checking path and admitted-axiom distinction. The definition describes normal checked operation, not builds run with debugging checks disabled.

## Mathlib {#mathlib}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="52" rx="3" stroke="var(--fg-dim)" width="56" x="12" y="14"></rect><line stroke="var(--rule)" x1="12" x2="68" y1="31" y2="31"></line><line stroke="var(--rule)" x1="12" x2="68" y1="48" y2="48"></line><rect fill="currentColor" height="9" stroke="none" width="5" x="18" y="18"></rect><rect fill="currentColor" height="9" stroke="none" width="5" x="26" y="18"></rect><rect fill="var(--accent2)" height="9" stroke="none" width="5" x="34" y="18"></rect><rect fill="var(--accent2)" height="9" stroke="none" width="5" x="18" y="35"></rect><rect fill="currentColor" height="9" stroke="none" width="5" x="26" y="35"></rect><rect fill="none" height="10" stroke="var(--warn)" stroke-dasharray="2 2" width="5" x="50" y="52"></rect></svg></div>
<p class="entry-definition">Mathlib is the community-developed mathematics library for Lean. PhysProof searches its available declarations first, then develops missing mathematics in this repository under its construction policy.</p>
<p>Search tactics use the imported environment; they do not automatically search every unimported library file. A missing result may be represented as an explicit unfinished proof or a tracked project assumption, but a library gap does not by itself justify introducing an axiom.</p>
<p>Intuition: reuse a well-stocked mathematical pantry, while keeping a clear record of ingredients that still have to be established.</p>

Source review needs renewal · source changed: AGENTS.md; source changed: lake-manifest.json

## lake / olean / typecheck {#lake-olean}

<p class="entry-definition">Lake is Lean’s build tool. Compilation elaborates source and checks declarations, producing artifacts such as <code>.olean</code> files that can be reused by later builds.</p>
<p class="entry-scope">A successful build can include admitted axioms and <code>sorry</code>. Cache reuse, absence of local tokens, transitive axiom inspection and independent exact-commit replay are separate evidence. PhysProof builds run through <code>bash scripts/lake-build.sh</code>.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source review needs renewal · source changed: scripts/lake-build.sh; source changed: docs/REPRODUCIBILITY.md

## Stone's theorem {#stones-theorem}

<p class="entry-definition">Stone’s theorem identifies self-adjoint operators on a complex Hilbert space with strongly continuous one-parameter unitary groups. With the convention $U(t)=e^{itA}$, the generator is the limit $(U(t)x-x)/(it)$ on the dense domain where that limit exists.</p>
<p class="entry-scope">PhysProof defines this difference-quotient domain and states the full equivalence with generator equality in stones_theorem_unconditional. Strong continuity holds for every vector; differentiability requires the generator domain, and arbitrary vectors need not evolve smoothly. This source review checks the statement and its construction route, not a fresh independent replay of every dependency.</p>
<!--P:stones-theorem--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The entire unitary flow determines its infinitesimal generator, including which vectors admit an instantaneous derivative. A continuous movie need not have a velocity at every state.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean

## lattice gauge theory {#lattice-gauge}

<p class="entry-definition">Lattice gauge theory assigns group elements to oriented edges, with inverse elements for reversed transport. Ordered products around plaquettes enter a gauge-invariant Wilson action; the lattice provides a regulator for studying a gauge theory.</p>
<p class="entry-scope">PhysProof’s inspected lattice module uses integer-coordinate site labels and an explicitly supplied finite plaquette set. It proves conjugation covariance and Wilson-action invariance assuming a conjugation-invariant trace. These algebraic results do not by themselves give a finite periodic lattice, a constructed continuum quantum field theory or restored Poincaré symmetry; those require additional measure and limit arguments.</p>
<!--P:lattice-gauge--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Each edge records transport between nearby sites. Multiplying around a small loop detects curvature; refining the grid is a further analytic problem, not a consequence of drawing the loops.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean

## transfer matrix {#transfer-matrix}

<p class="entry-definition">A transfer operator advances a lattice system by one Euclidean time step. When $T=e^{-aH}$ with suitable positive spectral data, the gap between energies corresponding to eigenvalues $\lambda_0&gt;\lambda_1&gt;0$ is $a^{-1}\log(\lambda_0/\lambda_1)$.</p>
<p class="entry-scope">PhysProof’s SpatialLatticeHilbert here is an unrestricted function type, without the claimed L² quotient and completion. Its integral kernel accepts arbitrary measure and temporal action; operator boundedness, integrability and positivity are separate obligations. The exported two-dimensional formulas define selected exponential functions and verify their log-ratio algebra; they do not construct the two largest eigenvalues of the general four-dimensional Wilson operator.</p>
<!--P:transfer-matrix--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Imagine advancing a stack of lattice slices one slice at a time. Reading physical decay rates from that advance requires a genuine operator and its spectrum, not just numbers shaped like exponentials.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Constructive/TransferMatrix.lean</code>, <code>PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/TransferMatrix.lean; source changed: PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean

## reflection positivity {#reflection-positivity}

<p class="entry-definition">Reflection positivity requires the time-reflected Euclidean pairing to be positive semidefinite on suitable observables supported at positive time: schematically $\langle\Theta F,F\rangle\ge0$. Quotienting its null directions and completing produces a Hilbert-space candidate.</p>
<p class="entry-scope">Full Osterwalder–Schrader reconstruction needs the remaining axioms and appropriate regularity, not positivity alone. PhysProof’s OSTheory reflection_positivity field tests only the two-point Schwinger function with real coefficients; it is not the full interacting all-orders condition. Its standalone measure predicate uses a totalized integral over measurable functionals without an integrability premise, so that predicate alone does not establish a finite sesquilinear Hilbert-space pairing. Moreover, OSTheoryCollapse proves that the all-function linearity and translation-covariance fields force every positive-degree Schwinger function to vanish. This is a defect of that record; it does not apply to the standard OS axioms or the separate ReflectionPositive Hilbert-space construction.</p>
<!--P:reflection-positivity--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Reflect a positive-time observable and pair it with itself. Nonnegative results are the starting point for a norm, but zero-length directions and analytic conditions must still be handled.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean</code>, <a href="https://doi.org/10.1007/bf01645738" target="_blank" rel="noopener">bf01645738</a>.</p>
<p class="entry-references">Additional source: <code>PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## cluster expansion / KP criterion {#cluster-expansion}

<p class="entry-definition">A cluster expansion expresses log partition functions and connected correlations through connected collections of interacting polymers. A Kotecký–Preiss bound is a sufficient small-activity criterion for convergence in an appropriate polymer model.</p>
<p class="entry-scope">In the inspected PhysProof module, pressure is the finite sum of absolute activities, not log Z; cluster_expansion_convergence proves a finite exponential-weight bound. The local incompatibility relation is irreflexive, unlike the usual hard-core convention that includes self-incompatibility in the KP sum. The decay result uses polymerDistance=1, and weakCoupling_massGap is a finite activity estimate. None of these statements alone proves spatial correlation decay or a Hamiltonian mass gap.</p>
<p class="entry-scope">Not the <a href="#clustering-of-correlations">cluster property</a>, despite the shared word. Here a cluster is a family of polymers whose incompatibility graph is connected, and the expansion is a method for computing or bounding $\log Z$ and connected correlations. The cluster property is a property of a state: truncated correlations of two observables vanish as their separation grows. A convergent expansion with distance-weighted bounds is one standard way to prove such decay.</p>
<!--P:cluster-expansion--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Connected clusters organize interaction corrections. Controlling a finite list of weights is useful, but it is a different result from showing an infinite expansion converges or correlations decay with distance.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean</code>, <a href="https://webspace.science.uu.nl/~ferna107/papers/ferpro07.pdf" target="_blank" rel="noopener">ferpro07.pdf</a>; <a href="https://arxiv.org/abs/math-ph/0304003" target="_blank" rel="noopener">Ueltschi 2004</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external sources fetched on 2026-11-18. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies. A separate single-file check of the cited declarations against main's build is recorded in the package receipt.

## renormalization group / asymptotic freedom {#renormalization-group}

<p class="entry-definition">The renormalization group describes changes of effective couplings and interactions as the observation or cutoff scale changes. Its beta functions describe scale dependence; fixed points and their nearby flow organize possible limiting behavior.</p>
<p class="entry-scope">For pure SU(N) Yang–Mills theory the perturbative ultraviolet coupling decreases with increasing energy scale; signs reverse when using lattice spacing instead of energy. PhysProof includes explicit logarithmic flows and a CouplingRecursion carrying a recursion and remainder bound. Its named one-loop inhabitant sets the remainder to zero by construction and is not derived from a Wilson measure. Such flows and positivity estimates do not establish the four-dimensional continuum limit or confinement.</p>
<!--P:renormalization-group--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Zooming changes which details are resolved and therefore the parameters of an effective description. A chosen zoom law is a model until it is connected to the underlying theory.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean</code>, <code>PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean</code>, <a href="https://pdg.lbl.gov/2025/reviews/rpp2025-rev-qcd.pdf" target="_blank" rel="noopener">rpp2025-rev-qcd.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean

## constructor theory {#constructor-theory}

<p class="entry-definition">Constructor theory is a proposed formulation of physics in terms of which transformations can be performed arbitrarily accurately while the device retains its ability to perform them again. A task specifies allowed input-output transformations; possibility and impossibility are judged relative to physical laws and permitted resources.</p>
<p class="entry-scope">PhysProof uses a simplified single input/output-set task and a transformation function. Repeatability is supplied by an opaque placeholder axiom. Its spectral bridge assumes a mass gap and vacuum support before proving the corresponding low-energy output task impossible; it does not derive the gap. Quantum no-cloning rules out one universal copier for arbitrary unknown states, not copying every distinguishable set. The local InformationMedium existential fields do not require their witness tasks to actually distinguish or copy the named attributes.</p>
<!--P:constructor-theory--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A repeatable machine is specified by what it can make from stated inputs and resources. A forbidden output may follow from an assumed spectral restriction, but the restriction still needs its own evidence.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/ConstructorTheory/Task.lean</code>, <code>PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean</code>, <code>PhysProof/Foundations/ConstructorTheory/InformationMedium.lean</code>, <a href="https://arxiv.org/pdf/1210.7439" target="_blank" rel="noopener">1210.7439</a>, <a href="https://arxiv.org/pdf/1405.5563" target="_blank" rel="noopener">1405.5563</a>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/ConstructorTheory/Task.lean; source changed: PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean; source changed: PhysProof/Foundations/ConstructorTheory/InformationMedium.lean

## Brainfuck / BF {#brainfuck}

<p class="entry-definition">Brainfuck is a small programming language with eight instruction symbols. PhysProof’s exhibited detector has 102 serialized instructions and decides a stated gap condition for finite natural-number spectra supplied in its unary encoding, with sufficient execution fuel.</p>
<p class="entry-scope">The encoding and input class carry essential assumptions. The 29-node top-level AST measurement does not count nested instructions and does not establish a 95-bit Kolmogorov bound or a general spectral-gap algorithm.</p>

<p>Source: <code>PhysProof/Foundations/ItFromBit/GapDetector.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/ItFromBit/GapDetector.lean

## Solomonoff prior {#solomonoff}

<p class="entry-definition">A Solomonoff prior assigns larger weight to shorter programs of a suitable universal machine. Depending on the construction, it is a semimeasure on finite strings or a distribution of outputs with total mass at most one.</p>
<p class="entry-scope">The local <code>solomonoff_dominance</code> theorem derives its inequality from the supplied <code>ComputableMeasure.dominated_by_prior</code> field. It does not independently construct universal dominance from computability, nor derive the Born rule.</p>

<p>Source: <code>PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## Kraft inequality {#kraft}

<p class="entry-definition">Kraft’s inequality bounds the codeword budget of a binary prefix-free code: $\sum_w2^{-|w|}\le1$. For a D-symbol alphabet the corresponding weight is $D^{-|w|}$; unique decodability also implies the Kraft–McMillan bound.</p>
<p class="entry-scope">PhysProof’s finite bridge requires a length-preserving bijection to a finite uniquely decodable code over a two-symbol alphabet. The separate KraftInequalityHolds predicate is a totalized real tsum bound, so without summability or an actual code witness it should not be read as a valid infinite probability budget. SourceCoding proves that its finite Shannon length assignment satisfies the budget; constructing codewords and establishing a chosen interpreter’s properties remain separate tasks.</p>
<!--P:kraft--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A codeword occupies a branch of a binary tree, blocking all descendants. Prefix-free words occupy disjoint branches, whose total fair-bit weight is at most one.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean</code>, <code>PhysProof/Foundations/InformationTheory/SourceCoding.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Born rule {#born-rule}

<p class="entry-definition">The Born rule assigns measurement probabilities from the quantum state. For a normalized pure state and projector P the probability is $\|P\psi\|^2$; for a density operator it is $\operatorname{tr}(\rho P)$. A general measurement uses positive effects summing to the identity.</p>
<p class="entry-scope">PhysProof’s raw bornProbability is an inner-product square; interpreting it as a probability requires normalized state and outcome data. The algorithmic-probability theorem assumes a computable measure already agreeing with the squared amplitudes. The envariance result assumes FineGrainingAxiom, whose field explicitly states that probabilities are proportional to squared Schmidt coefficients, then obtains the constant1 by normalization. These are conditional comparisons and normalization results, not assumption-free derivations of the Born rule.</p>
<!--P:born-rule--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Project a unit state onto an outcome subspace and square the resulting length. A proof that normalized weights already proportional to squared amplitudes have constant1 confirms the normalization, not why the squared-amplitude law applies physically.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Probability/BornRuleFromBits.lean</code>, <code>PhysProof/Foundations/QuantumDarwinism/Envariance.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Probability/BornRuleFromBits.lean; source changed: PhysProof/Foundations/QuantumDarwinism/Envariance.lean

## Bell's theorem / Tsirelson bound {#bell-theorem}

<p class="entry-definition">Bell’s theorem excludes local hidden-variable models satisfying the stated statistical independence assumptions from reproducing all quantum correlations. In the CHSH form, the classical bound is2 while suitable quantum measurements attain $2\sqrt2$.</p>
<p class="entry-scope">PhysProof proves a CHSH inequality for measurable local responses bounded by1 under one setting-independent probability measure, then a contradiction with four supplied singlet-correlation values. Its quantumCorrelation_singlet is the defined cosine formula. The declaration named tsirelson_bound proves a square-root identity and that the quantum value exceeds2; that declaration does not prove the universal operator upper bound. Experimental tests and their loophole analysis are additional evidence.</p>
<!--P:bell-theorem--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Correlated local instructions have a numerical ceiling under the model’s assumptions. Four ideal quantum correlations cross that ceiling; identifying the ideal setup with a laboratory requires separate analysis.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Quantum/BellTheorem.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## pregeometry {#pregeometry}

<p class="entry-definition">Pregeometry is a research program in which spacetime geometry arises from more primitive data, such as causal relations, combinatorial complexes or quantum networks. The emergence of a smooth metric and dynamics is part of the claim to be established.</p>
<p class="entry-scope">PhysProof explores several such data models, but their existence and structural bridges have different strengths. The inspected bits-to-geometry theorem can reuse the causal set itself as a target with a dimension label and zero volume; a stronger companion uses counting volume. Neither carrier has a smooth atlas or Lorentzian metric. The broad pregeometry thesis remains an opaque proposition discharged by a named placeholder axiom, not a derived account of spacetime emergence.</p>
<!--P:pregeometry--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A woven pattern may resemble a smooth surface at a distance. A pregeometry proposal must show mathematically when that resemblance yields the intended metric and laws; naming a network a spacetime does not do so.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/PregeometryTarget.lean</code>, <code>PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Targets/PregeometryTarget.lean; source changed: PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean

## causal set {#causal-set}

<p class="entry-definition">A causal set is a locally finite partially ordered set intended to model causal precedence; PhysProof additionally requires countability. Local finiteness means every order interval contains finitely many elements, not that the whole set is finite.</p>
<p class="entry-scope">PhysProof uses closed intervals including endpoints, so a link has interval cardinality2. Poisson sprinkling can induce an order from a given spacetime, but recovering a smooth Lorentzian geometry from an arbitrary causal set is not automatic. The project’s LorentzianManifold carrier is a simplified order/volume record; a faithful embedding in that carrier is not itself continuum reconstruction.</p>
<!--P:causal-set--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Events are related by which can causally precede which. Counting intermediate events supplies discrete data; turning those counts into continuum distances requires additional assumptions.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/CausalSet.lean</code>, <code>PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean</code>, <a href="https://arxiv.org/html/1903.11544" target="_blank" rel="noopener">1903.11544</a>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean

## Regge calculus {#regge}

<p class="entry-definition">Regge calculus describes piecewise-flat simplicial geometry through edge lengths. Curvature is concentrated at codimension-two hinges; in the Euclidean interior convention the deficit is $2\pi$ minus the sum of incident dihedral angles, and the geometric action sums hinge volumes times deficits.</p>
<p class="entry-scope">Physical normalization, boundary terms and Lorentzian conventions require separate choices. PhysProof’s SimplicialMesh records edge lengths and a simplex count but no simplex incidence or Euclidean realizability condition; its Hinge accepts an arbitrary angle list. reggeAction computes the declared sum, while the continuum-convergence headline is an opaque proposition supplied by an axiom. Algebraic sum identities do not establish refinement convergence to Einstein gravity.</p>
<!--P:regge--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Flat simplices can fit together with an angular shortfall around a hinge. That shortfall represents curvature only when the supplied lengths, angles and incidence describe an actual geometric complex.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/ReggeCalculus.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Pregeometry/ReggeCalculus.lean

## LCQFT {#lcqft}

<p class="entry-definition">Locally covariant quantum field theory assigns observable algebras to suitable globally hyperbolic spacetimes and injective algebra homomorphisms to suitable isometric embeddings, respecting identity and composition. Causality and time-slice properties impose further physical requirements.</p>
<p class="entry-scope">PhysProof’s inspected LocCovQFT is a functor to bare types and functions, with no algebra operations. Its base spacetime and embedding records use geometric placeholder axioms; the richer companion preserves a supplied symmetric interval function. The local Einstein-causality field is a reflexive equality, and IsCauchyMorphism does not encode an actual Cauchy surface. Thus this file supplies a structural interface, not the full standard LCQFT model or a construction of quantum gravity.</p>
<!--P:lcqft--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The same local experiment should be described compatibly when embedded into different suitable backgrounds. A map between labels is the organizational skeleton; algebraic observables and geometric compatibility supply the physics.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Axioms/LCQFT.lean</code>, <a href="https://arxiv.org/html/math-ph/0112041" target="_blank" rel="noopener">0112041</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Wheeler-DeWitt equation {#wheeler-dewitt}

<p class="entry-definition">The Wheeler–DeWitt equation is a proposed quantum Hamiltonian constraint, schematically $\widehat{\mathcal H}\Psi=0$, on states of geometry and matter. Its lack of an external Schrödinger-time parameter is part of the problem of time in canonical quantum gravity.</p>
<p class="entry-scope">The equation does not say the Hamiltonian operator is identically zero or prove that all relational change disappears. PhysProof’s minisuperspace record supplies a one-variable potential, a wavefunction, first differentiability, a totalized second-derivative equality and square-integrability. It does not require a nonzero normalized state or explicitly assume twice differentiability. The Stone/Page–Wootters conceptual bridges in this file are opaque axiom-held propositions, not deductions from this record.</p>
<!--P:wheeler-dewitt--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A constraint selects allowed descriptions of an entire system. Extracting a clock and evolution within that description is a further construction; deleting the time derivative from an ordinary equation is not a derivation.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/Quantum/WheelerDeWitt.lean</code>, <a href="https://arxiv.org/html/0804.0672" target="_blank" rel="noopener">0804.0672</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Ryu-Takayanagi / holographic entropy {#holographic-entropy}

<p class="entry-definition">In suitable static holographic theories, the Ryu–Takayanagi prescription relates boundary-region entanglement entropy to the area of a bulk minimal surface anchored on its boundary and homologous to the region, with leading classical-gravity factor $1/(4G)$ in natural units.</p>
<p class="entry-scope">Covariant, quantum and higher-curvature settings require appropriate extensions. PhysProof’s RTSetup stores only a boundary size and positive Newton constant; ryuTakayanagiEntropy divides an independently supplied real area by 4G. Its positivity and subadditivity results follow from supplied area inequalities. They do not construct the surface, calculate a boundary density matrix or prove AdS/CFT.</p>
<p class="entry-scope">Separate finite qutrit codes compute boundary entropies from actual partial traces and prove they equal minimal cut costs on small fixed graphs: two contracted four-qutrit perfect tensors for two boundary regions (<code>two_cut_entropy_identity</code>), and a three-qutrit code whose cut cost adds the logical state’s entropy when the cut encloses the bulk vertex, for all eight boundary regions (<code>entropy_eq_min_generalizedCost</code>). These are finite instances, not a general RT theorem.</p>
<!--P:holographic-entropy--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A special duality can translate an entropy calculation into a geometric one. In the current record, the geometric answer is supplied as a number, so the formal result checks the subsequent arithmetic.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/HolographicEntropy.lean</code>, <code>PhysProof/Foundations/Pregeometry/TwoPerfectTensorContraction.lean</code>, <code>PhysProof/Foundations/Pregeometry/ThreeQutritBulkEntropy.lean</code>, <a href="https://arxiv.org/html/hep-th/0603001" target="_blank" rel="noopener">0603001</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection, at the recorded Git revision, of the cited local definitions, theorem statements, docstrings and module headers for every PhysProof-scope sentence of the entry, changed or unchanged, plus a scratch #print axioms census of each declaration the entry calls proved or placeholder, elaborated against the main checkout's build of that revision. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay of the sources, an axiom census of the whole project or independent confirmation of imported dependencies.

## Bousso bound {#bousso}

<p class="entry-definition">The Bousso covariant entropy bound proposes that the entropy on an appropriate light-sheet is at most its initial surface area divided by4 in Planck units. A light-sheet follows orthogonal null rays with nonpositive expansion and terminates at suitable caustics or boundaries.</p>
<p class="entry-scope">Classical matter assumptions and quantum reformulations matter; this is not a bound for every arbitrary spatial volume. PhysProof’s headline BoussoBoundHolds is opaque and axiom-supplied. Its companion assumes S already equals A/(4G), then proves S≤A/(4G) by equality. That identity is not a bound on an independently defined entropy flux.</p>
<!--P:bousso--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The proposed bound compares entropy crossing a contracting light-sheet with its starting area. Assigning the entropy to equal the area formula in advance cannot test or derive that comparison.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/HolographicEntropy.lean</code>, <a href="https://arxiv.org/html/hep-th/0203101" target="_blank" rel="noopener">0203101</a>.</p>


Source review needs renewal · source changed: PhysProof/Targets/HolographicEntropy.lean

## Barbero-Immirzi parameter {#barbero-immirzi}

<p class="entry-definition">The Barbero–Immirzi parameter γ is a dimensionless parameter in the real connection formulation used in loop quantum gravity. It affects the scale of geometric spectra; matching black-hole state counting to the Bekenstein–Hawking entropy can select a value within a specified counting prescription.</p>
<p class="entry-scope">This is not a uniquely measured universal constant fixed independently of those choices. PhysProof records several theoretical literature values as Measurement records with chosen numerical widths and window checks. Meissner’s counting value is approximately0.237533; its source is a calculation, not a laboratory determination with the stored±0.0001 error bar. The project’s Tetrahedron uses such a record as a calibration vertex, and its area formula assumes the supplied γℓP² factor.</p>
<!--P:barbero-immirzi--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A model parameter can be calibrated by making two theoretical descriptions agree. The result depends on those descriptions and should not be mistaken for a new empirical measurement.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Validation/QuantumGravity/ImmirziBarberoTest.lean</code>, <code>PhysProof/Foundations/Pregeometry/SpinNetwork.lean</code>, <code>PhysProof/Foundations/Pregeometry/Triangle.lean</code>, <a href="https://arxiv.org/abs/gr-qc/9612030" target="_blank" rel="noopener">9612030</a>, <a href="https://arxiv.org/html/gr-qc/0407052" target="_blank" rel="noopener">0407052</a>.</p>


Source review needs renewal · source changed: PhysProof/Validation/QuantumGravity/ImmirziBarberoTest.lean

## GUT / grand unification {#gut}

<p class="entry-definition">A grand unified theory places the Standard Model gauge structure in a larger gauge model, such as SU(5) or Spin(10), with specified matter representations and symmetry breaking. These are candidate physical theories; embedding groups alone does not establish the dynamics or empirical predictions.</p>
<p class="entry-scope">PhysProof proves a concrete Standard Model quotient embedding into SU(5). Its SU(5) capstone takes a mass-gap theory and a symmetry-breaking equivalence as inputs; its so-called unconditional companion obtains the mass-gap component from an imported axiom. PhysProof’s Spin(10) carrier is a Clifford spin group (<code>Spin10</code>), and the SU(5) inclusion <code>inclSU5_Spin10</code> is a definition with proved injectivity (<code>inclSU5_Spin10_injective</code>), not an axiom. A Spin(10) 16 includes a right-handed-neutrino degree of freedom beyond the minimal 15 Weyl fields.</p>
<!--P:gut--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A larger symmetry can organize several kinds of particles in one mathematical framework. Showing the organization fits is different from proving nature uses it or deriving all of its dynamical consequences.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/GrandUnification.lean</code>, <code>PhysProof/Physics/GUT/GeorgiGlashow.lean</code>, <code>PhysProof/Physics/GUT/Spin10Model.lean</code>, <code>PhysProof/Targets/YangMillsMassGap.lean</code>, <a href="https://math.ucr.edu/home/baez/guts.pdf" target="_blank" rel="noopener">guts.pdf</a>.</p>


Source reviewed 2026-11-16 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, docstrings and module headers at the recorded revision, for the PhysProof-scope sentences that this revision changes and the unchanged PhysProof sentences of the same entry. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay, compiler run, axiom census or independent confirmation of imported dependencies; purity statements rest on the assert_pure_kernel guards in the sources.

## anomaly cancellation {#anomaly}

<p class="entry-definition">An anomaly is a failure of a classical symmetry relation in the quantized theory. An uncancelled anomaly in a required gauge symmetry obstructs a consistent gauge theory; anomalies of global symmetries can instead carry physical information.</p>
<p class="entry-scope">Cancellation conditions depend on the symmetry, representations and dimension; perturbative chiral coefficients alone are not a complete check of every global or mixed anomaly. PhysProof’s SU(5) check adds predefined coefficients −1 and N−4 at N=5. It verifies that arithmetic, not a derivation of the coefficients from representation traces. For Spin(10) it does compute traces on constructed representations: <code>anomaly_cancels_spin10_spinor</code> proves that both 16-dimensional chiral spinor representations are irreducible and that, for the $\mathfrak{so}(10)$ action $\rho$ on each, $\operatorname{tr}(\rho(A)\{\rho(B),\rho(C)\})=0$ for all $A,B,C$. That is a group-theory identity, not a derivation of the anomaly from a quantized chiral gauge theory. The older name <code>Spin10SpinorAnomalyFreeHolds.placeholder</code> now labels a theorem, not an axiom.</p>
<!--P:anomaly--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A symmetry needed to remove unphysical descriptions must survive the quantum calculation. Checking a supplied list of contributions sums to zero is one step; obtaining the right contributions and considering other obstructions are additional steps.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code> with <code>EuclideanSpin10Spinor.lean</code>, <code>EuclideanSpin10SpinorIrreducible.lean</code> and <code>EuclideanSpin10LieAction.lean</code>, <a href="https://arxiv.org/html/0802.0634" target="_blank" rel="noopener">0802.0634</a>.</p>


Source reviewed 2026-11-16 at revision d1e7780fc262 · Direct inspection, at the recorded revision, of the local definitions, theorem statements, docstrings and assert_pure_kernel guards cited in the per-entry evidence, plus single-file Lean elaboration of AnomalyCancellation.lean and SU2Irreps.lean against the main build at that revision, with their #print axioms output recorded in the package receipt. Only sentences that the local sources contradict were rewritten, and the reference line names the files read. External citations support the unchanged general definition and are carried forward from the 2026-10-11 review without re-fetching. No physical validation or axiom census beyond the printed declarations is claimed.

## Lean4Lean {#lean4lean}

<p class="entry-definition">Lean4Lean is an independently implemented Lean typechecker written in Lean, with associated work formalizing Lean’s metatheory. Independent checking can help detect implementation errors by comparing checkers.</p>
<p class="entry-scope">This is not a claim that every implementation layer, compiler, imported axiom or hardware component is verified. PhysProof’s ported expression types and local checker model must be distinguished from an actual replay run and its exact input receipt.</p>

<p>Source: <code>PhysProof/Foundations/Metatheory/Soundness.lean</code> · <a href="https://arxiv.org/abs/2403.14064" target="_blank" rel="noopener">Carneiro: Lean4Lean</a></p>
<p class="entry-references"><a href="https://arxiv.org/abs/2403.14064" target="_blank" rel="noopener">Primary reference 1</a></p>


Source review needs renewal · source changed: PhysProof/Foundations/Metatheory/Soundness.lean

## digital-physics bootstrap {#bootstrap}

<p class="entry-definition">The digital-physics bootstrap is PhysProof’s proposed connection among formal computation, physical information limits and the computation that checks proofs. Its formal capstones contain specific finite-program and finite-spectrum statements rather than a general theorem identifying the universe with a computer.</p>
<p class="entry-scope">digital_physics_bootstrap uses an assumed finite-spectrum detector correctness equivalence to choose a detector, encoding and fuel for each finite spectrum. There is no formal object identifying that spectrum with a running proof checker. universe_is_typechecker combines a five-element reduction-tag enumeration, nonempty descriptive strings and finite detector correctness. The verified variant does not use its typechecker-soundness premise to connect the detector output to the typechecker verdict.</p>
<!--P:bootstrap--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A proof checker can itself be studied as a computation. Connecting that computation to a measured physical system requires a specified implementation and correspondence; a diagram that loops back to the checker does not supply them.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/DigitalPhysicsBootstrap.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Targets/DigitalPhysicsBootstrap.lean

## diagonal / multiplication operator on $\ell^2$ {#diagonal-operator}

<p class="entry-definition">A multiplication operator multiplies functions or coordinates by a specified coefficient, on a domain where the product remains in the Hilbert space. For a real sequence $\lambda_k$ on $\ell^2$, the diagonal action is $(Dx)_k=\lambda_k x_k$. Its maximal domain is $\{x\in\ell^2:(\lambda_kx_k)_k\in\ell^2\}$.</p>
<p class="entry-scope">PhysProof first defines this action on finite-support vectors and proves that its closure equals the self-adjoint maximal operator. Both have point spectrum $\{\lambda_k\}$; the full spectrum theorem concerns the maximal operator and gives $\overline{\{\lambda_k\}}$. Outside that closure the inverse multiplies by $1/(\lambda_k-z)$. An unbounded coefficient sequence does not define an operator on every vector of $\ell^2$, and these discrete spectrum formulas do not describe every multiplication operator on a general measure space.</p>
<!--P:diagonal-operator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Each coordinate has its own scale factor. A limit of scale factors can belong to the full spectrum without being an eigenvalue: positive factors approaching zero never give a zero coordinate eigenvalue, yet zero lies in their closure.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/DiagonalOperatorMaximal.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean

## resolvent & resolvent set {#resolvent}

<p class="entry-definition">The resolvent of an operator $T$ at $z$ is the inverse $R(z)=(T-zI)^{-1}$ when $T-zI:D(T)\to H$ is bijective and that inverse is bounded as a map $H\to H$. These $z$ form the resolvent set; its complement is the spectrum. The resolvent varies analytically on its open domain.</p>
<p class="entry-scope">Boundedness, surjectivity and the operator domain all matter: absence of an eigenvector alone does not put a point in the resolvent set. For a self-adjoint operator, the resolvent norm is the reciprocal of the distance to the spectrum; a general nonnormal operator can have a much larger norm. PhysProof explicitly requires an everywhere-defined continuous linear inverse with values in the operator domain and proves the resolvent identity and openness.</p>
<!--P:resolvent--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The inverse solves an equation with a unique answer for every input. Its norm measures how much the answer can amplify the input, so uniqueness without a uniform bound is insufficient.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Spectrum.lean</code>, <a href="https://www-fourier.univ-grenoble-alpes.fr/~joye/spectral.pdf" target="_blank" rel="noopener">spectral.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Spectrum.lean

## Nelson's analytic-vector theorem {#nelson-analytic-vector}

<p class="entry-definition">An analytic vector for $T$ belongs to the domain of every power of $T$ and satisfies $\sum_{n\ge0}\|T^n x\|r^n/n!&lt;\infty$ for some $r&gt;0$. Nelson’s analytic-vector theorem says that a densely defined symmetric operator on a complex Hilbert space is essentially self-adjoint if its analytic vectors are dense.</p>
<p class="entry-scope">Each vector may have its own positive radius; finite differentiability or membership in every power domain alone does not supply the series bound. PhysProof encodes an orbit, domain membership, the iteration rule and summability explicitly. The declaration retaining the name nelson_analytic_vector_ess_self_adjoint_axiom is a theorem in the inspected revision, proved through the closure and deficiency-space route. This review inspected that proof and its premises; it does not certify a new kernel replay.</p>
<!--P:nelson-analytic-vector--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Repeated application of the operator must grow slowly enough for a local power series to converge. A dense supply of such vectors, together with symmetry, rules out ambiguity in the self-adjoint closure.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean</code>, <a href="https://www-fourier.univ-grenoble-alpes.fr/~joye/spectral.pdf" target="_blank" rel="noopener">spectral.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Basic.lean; source changed: PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean

## operator closure {#operator-closure}

<p class="entry-definition">An operator is closed when its graph is closed in $H\times H$: if $x_n\to x$ and $Tx_n\to y$, with $x_n\in D(T)$, then $x\in D(T)$ and $Tx=y$. It is closable when the closure of its graph still defines a single-valued operator. That operator, $\overline T$, is its smallest closed extension.</p>
<p class="entry-scope">Closing the graph takes limits of both inputs and outputs, not just the input domain. Closedness alone does not imply self-adjointness. PhysProof’s closure constructor is total, but its graph identity, extension and minimality theorems require IsClosable; without that premise the constructor’s fallback action is not the mathematical graph closure. For a closable operator, the source proves that essential self-adjointness is equivalent to self-adjointness of its closure.</p>
<!--P:operator-closure--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Add all limits of consistent input–output pairs. If the same limiting input could acquire different outputs, there is no single-valued operator closure; the closability condition excludes that ambiguity.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code>, <code>PhysProof/Analysis/UnboundedOperator/Closure.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Basic.lean; source changed: PhysProof/Analysis/UnboundedOperator/Closure.lean

## holographic principle {#holographic-principle}

<p class="entry-definition">The holographic principle proposes that a gravitational region can be described with information content controlled by an appropriate boundary area.</p>
<p class="entry-scope">Entropy bounds and dualities give precise versions with their own conditions. PhysProof’s BekensteinBoussoTriangle collects three Measurement records and proves facts about their stored values; this does not establish a general bulk-boundary duality or entropy bound.</p>
<!--P:holographic-principle--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A boundary can constrain the information assigned to an interior. A successful boundary description needs a specified theory, not just a drawing of a box.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Holography/BekensteinBousso.lean</code>, <a href="https://arxiv.org/abs/hep-th/0203101" target="_blank" rel="noopener">0203101</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## weak-gravity (Bekenstein) regime {#weak-gravity-bound}

<p class="entry-definition">The Bekenstein entropy bound proposes S ≤ 2πk_B RE/(ℏc) for suitable isolated, weakly self-gravitating systems of energy E and enclosing radius R. In units ℏ=c=k_B=1 this is S ≤ 2πRE.</p>
<p class="entry-scope">The physical regime and entropy definition matter. The similarly named side of PhysProof’s holographic triangle stores an M87* mass record, not a universally quantified entropy theorem. Black-hole saturation formulas or numerical consistency checks do not prove this weak-gravity bound.</p>
<!--P:weak-gravity-bound--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Size and energy form a proposed information budget for a suitable physical system. The bookkeeping analogy does not make the bound valid for arbitrary matter or geometry.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Holography/BekensteinBousso.lean</code>, <a href="https://arxiv.org/abs/hep-th/9905177" target="_blank" rel="noopener">9905177</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## light-sheet {#light-sheet}

<p class="entry-definition">A light-sheet is a null hypersurface generated by light rays orthogonal to a spacelike codimension-two surface, followed in a direction of non-positive expansion up to the appropriate caustics or boundaries. The covariant entropy conjecture bounds its entropy by one quarter of the initial area in Planck units.</p>
<p class="entry-scope">This is a spacetime-covariant construction, not an assertion that every observer sees an identical picture. BekensteinBoussoTriangle has Measurement fields rather than null-congruence, expansion or entropy-flux data, so its arithmetic theorems do not construct a light-sheet or prove the general bound.</p>
<!--P:light-sheet--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Imagine a sheet of converging light rays launched from a surface. Its shrinking cross-sections illustrate the geometry, while the entropy bound is an additional physical claim.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Holography/BekensteinBousso.lean</code>, <a href="https://arxiv.org/abs/hep-th/9905177" target="_blank" rel="noopener">9905177</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## tensor network (MERA / HaPPY) {#tensor-network}

<p class="entry-definition">A tensor network represents a tensor or quantum state by contracting shared indices among smaller tensors. Bond dimensions specify the ranges of the contracted indices.</p>
<p class="entry-scope">PhysProof’s TensorNetwork record supplies a graph and symmetric bond dimensions, but no vertex tensors or contraction. Its HaPPYCode carries an opaque perfection premise, and holographicEntropy is defined from a supplied cut size. These structures alone do not derive a physical spacetime geometry or an entanglement-area law.</p>
<p class="entry-scope">Explicit finite tensors are built separately. <code>FourQutritPerfectTensor</code> is the four-qutrit state with amplitude 1/3 on the nine words (i, j, i+j, i+2j) over ℤ/3: every two-site marginal is maximally mixed and each balanced flattening, rescaled by 3, is unitary. <code>TwoPerfectTensorContraction</code> contracts two copies along one qutrit bond into a normalized six-qutrit boundary state; for two specified boundary regions its entropy, computed from actual partial traces, equals the graph min-cut times log 3. Neither builds a <code>HaPPYCode</code> or discharges <code>IsPerfectHaPPY</code>, and they prove no tiling or general network theorem.</p>
<!--P:tensor-network--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Small tables are joined by summing over matching labels. A wiring diagram records the connections, but calculating the result also requires the tables themselves.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/TensorNetwork.lean</code>, <code>PhysProof/Foundations/Pregeometry/FourQutritPerfectTensor.lean</code>, <code>PhysProof/Foundations/Pregeometry/TwoPerfectTensorContraction.lean</code>, <a href="https://arxiv.org/abs/1306.2164" target="_blank" rel="noopener">1306.2164</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection, at the recorded Git revision, of the cited local definitions, theorem statements, docstrings and module headers for every PhysProof-scope sentence of the entry, changed or unchanged, plus a scratch #print axioms census of each declaration the entry calls proved or placeholder, elaborated against the main checkout's build of that revision. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay of the sources, an axiom census of the whole project or independent confirmation of imported dependencies.

## causal dynamical triangulations {#causal-dynamical-triangulations}

<p class="entry-definition">Causal dynamical triangulations (CDT) is a quantum-gravity approach using a path integral over specified causal, piecewise-flat triangulations.</p>
<p class="entry-scope">PhysProof’s FoliatedMesh records time labels and a causal adjacency condition. Its timelikeEdgeSq is not tied to the mesh’s squared edge lengths, and its CDTAction uses simplified simplex counts. cdtReggeLimit proves an algebraic regrouping of that action; the phase and dimensional-reduction results remain opaque placeholder axioms.</p>
<!--P:causal-dynamical-triangulations--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">One assembles candidate histories from permitted building blocks and assigns weights. Counting blocks is only one part of defining and evaluating that sum.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/CausalDynamicalTriangulations.lean</code>, <a href="https://arxiv.org/html/hep-th/0505113" target="_blank" rel="noopener">0505113</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## spectral dimension (dimensional reduction) {#spectral-dimension}

<p class="entry-definition">The spectral dimension measures diffusion scaling: for positive return probability P(σ), d_s(σ)=−2 d log P(σ)/d log σ. A power law P(σ) proportional to σ^(−d/2) gives d_s=d in its scaling regime.</p>
<p class="entry-scope">PhysProof’s spectralDimension uses a forward finite difference on an arbitrary real sequence and returns zero when P(t)=0. Its zero-time and constant-sequence identities are proved. The claimed 4-to-2 flow is an opaque placeholder; it is not a proved universal property of spacetime or an automatic consequence of the estimator.</p>
<!--P:spectral-dimension--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Return frequency helps reveal how widely a walker can spread. Finite size, discretization and a chosen diffusion rule can affect the answer.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean</code>, <a href="https://arxiv.org/html/hep-th/0505113" target="_blank" rel="noopener">0505113</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## spin network {#spin-network}

<p class="entry-definition">A spin network labels graph edges by group representations and vertices by compatible intertwiners. In loop quantum gravity these data describe kinematical quantum-geometric states.</p>
<p class="entry-scope">PhysProof’s SpinNetwork stores a finite graph and symmetric SU(2) twice-spin edge labels. It has no intertwiner or admissibility field. Its area formulas and bounds therefore should not be read as construction of the full gauge-invariant spin-network Hilbert space or its dynamics.</p>
<!--P:spin-network--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The edge labels specify what reaches a junction; an intertwiner specifies how those pieces fit together. Edge labels alone leave that junction rule unspecified.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/SpinNetwork.lean</code>, <a href="https://arxiv.org/html/gr-qc/9602046" target="_blank" rel="noopener">9602046</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## intertwiner {#intertwiner}

<p class="entry-definition">An intertwiner is a linear map T between representations ρ and σ satisfying Tρ(g)=σ(g)T for every group element g. At a spin-network vertex, compatible invariant tensors couple the incident representations, with duals determined by orientation.</p>
<p class="entry-scope">Contrary to the earlier glossary wording, the present SpinNetwork and Spinfoam records do not store intertwiners. The named volume-operator self-adjointness result is an opaque placeholder and does not supply the missing intertwiner spaces or an operator acting on them.</p>
<!--P:intertwiner--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A translator intertwines two actions when acting before translation agrees with translating before the corresponding action. This is an algebraic compatibility rule, not a traffic-flow law.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/SpinNetwork.lean</code>, <code>PhysProof/Foundations/Pregeometry/SpinfoamModel.lean</code>, <a href="https://arxiv.org/html/gr-qc/9602046" target="_blank" rel="noopener">9602046</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## area gap (LQG minimum area) {#lqg-area-gap}

<p class="entry-definition">In a specified loop-quantum-gravity area-operator convention, an area gap is the smallest positive kinematical area eigenvalue. Its value depends on the Barbero–Immirzi parameter, Planck area, state space and surface considered.</p>
<p class="entry-scope">PhysProof defines area_gap(g)=8πg√(3/4), with g=γℓ_P², and proves that its list-based areaEigenvalue is at least this value when g>0 and some twice-spin label is positive. This is a bound on the explicit formula, not a construction of the full area operator. Zero values and intermediate expectation values are not excluded.</p>
<!--P:lqg-area-gap--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A set of allowed readouts can have a smallest positive value while an average lies between readouts. A spectral gap should not be confused with a bound on every average.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/SpinNetwork.lean</code>, <a href="https://arxiv.org/html/gr-qc/9602046" target="_blank" rel="noopener">9602046</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## spinfoam model {#spinfoam}

<p class="entry-definition">A spinfoam describes a history of spin-network data on a two-complex: faces carry representation labels and edges carry intertwiners, with amplitudes fixed by the chosen model.</p>
<p class="entry-scope">PhysProof’s TwoComplex stores finite cell types and boundary lists without requiring those lists to be closed cycles. Spinfoam adds only face labels. The named boundary, Barrett–Crane, EPRL, Regge-limit and partition-function results remain opaque placeholder propositions discharged by axioms; their names do not encode the advertised geometric or analytic statements.</p>
<!--P:spinfoam--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A foam can organize candidate histories between boundary networks. The cells and labels alone do not calculate a transition amplitude or establish convergence of a sum.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/SpinfoamModel.lean</code>, <a href="https://arxiv.org/abs/1205.2019" target="_blank" rel="noopener">1205.2019</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## loop quantum cosmology bounce {#lqc-bounce}

<p class="entry-definition">A loop-quantum-cosmology bounce is a transition from contraction to expansion in a specified quantum or effective cosmological model.</p>
<p class="entry-scope">H=0 alone does not establish a bounce: the evolution and matter assumptions must produce the change in expansion. PhysProof’s Pregeometry.Triangle bundles an area-gap Measurement and proves its stored value is 5.17; that arithmetic does not derive a cosmological trajectory or establish an observed origin of the universe.</p>
<!--P:lqc-bounce--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A turning point can separate shrinking from growing, but a zero speed alone could also mean rest or recollapse. The dynamical equations determine which occurs.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/Triangle.lean</code>, <a href="https://arxiv.org/abs/gr-qc/0602086" target="_blank" rel="noopener">0602086</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## deficit angle {#deficit-angle}

<p class="entry-definition">For an interior hinge in Euclidean piecewise-flat Regge geometry, the deficit angle is ε=2π−Σθ, where the sum is over incident dihedral angles. It measures curvature concentrated at that codimension-two hinge.</p>
<p class="entry-scope">PhysProof implements this subtraction and sums hingeArea×deficitAngle in reggeAction. Its Hinge stores an arbitrary angle list with no constraint deriving those angles from the mesh; the mesh also lacks simplex-incidence data. Zero-deficit and additivity identities are proved, while continuum-convergence claims remain opaque placeholders. Boundary and Lorentzian conventions require separate treatment.</p>
<!--P:deficit-angle--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A missing wedge around the tip of a folded paper cone illustrates positive deficit. The picture does not supply the mesh compatibility conditions or Lorentzian curvature rules.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/ReggeCalculus.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Pregeometry/ReggeCalculus.lean

## causal set sprinkling {#sprinkling}

<p class="entry-definition">A Poisson sprinkling samples spacetime points according to volume, with mean count ρV in a region of volume V, and inherits the spacetime causal order.</p>
<p class="entry-scope">PhysProof’s Sprinkling is a finite injectively embedded point set with a positive density label. It carries no probability measure or Poisson count law. Its order properties follow from the embedding and its finiteness is built in; the expected-count claim remains an opaque placeholder.</p>
<p class="entry-scope">Actual Poisson constructions are separate. The finite-volume sample of the PoissonSpatial modules draws a Poisson number of iid positions from a probability law: each measurable region’s count is Poisson, counts in finitely many disjoint regions are independent, and positions are almost surely distinct for an atomless law. On four-dimensional Minkowski coordinates, the PoissonMinkowski modules build a locally finite Poisson random measure with mean count density times four-volume on every measurable region and a law invariant under the restricted Poincaré group; its points are almost surely distinct, and for every sample the retained points form a countable locally finite causal set. Neither instantiates the finite Sprinkling record; curved manifolds and a probability law on abstract causal sets are not covered.</p>
<!--P:sprinkling--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Random dots can sample a region without a preferred regular grid. A fixed finite collection of dots does not by itself establish the claimed sampling distribution.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/Sprinkling.lean</code>, <code>PhysProof/Foundations/Pregeometry/PoissonSpatial.lean</code>, <code>PhysProof/Physics/QFT/FreeField/PoissonMinkowskiPoincareLaw.lean</code>, <code>PhysProof/Physics/QFT/FreeField/PoissonMinkowskiCausalSet.lean</code>, <a href="https://arxiv.org/html/1903.11544" target="_blank" rel="noopener">1903.11544</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection, at the recorded Git revision, of the cited local definitions, theorem statements, docstrings and module headers for every PhysProof-scope sentence of the entry, changed or unchanged, plus a scratch #print axioms census of each declaration the entry calls proved or placeholder, elaborated against the main checkout's build of that revision. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay of the sources, an axiom census of the whole project or independent confirmation of imported dependencies.

## Myrheim-Meyer dimension {#myrheim-meyer-dimension}

<p class="entry-definition">The Myrheim–Meyer estimator infers dimension from the fraction of distinct comparable pairs in a causal set sampled from a suitable Minkowski interval. If R is the number of related pairs among N points, the ordering fraction is 2R/[N(N−1)].</p>
<p class="entry-scope">The expected-pair ratio E[R]/E[N]² uses a different normalization: Γ(d+1)Γ(d/2)/[4Γ(3d/2)], half the large-N ordering fraction. It is 1/4 in two dimensions, versus ordering fraction 1/2. PhysProof’s generic-dimension statement <code>MyrheimMeyerDimensionHolds</code> remains an opaque placeholder asserted by axiom. The 1+1-dimensional <code>myrheimMeyer_2d</code> is instead a proved concrete statement for every nondegenerate causal diamond: comparable-pair probability 1/2, mean ordering fraction 1/2 for N ≥ 2 iid uniform points, mean related-pair count r²/4 for a Poisson sample of mean size r, and mean fraction 1/2 given at least two points but below 1/2 unconditionally.</p>
<p class="entry-scope">The implemented <code>estimate</code> clips a positive observed R/N² at 1/4 before inverting the Gamma formula, so it never reports d &lt; 2; a nonpositive ratio returns no estimate. Along an iid uniform stream of points in a 2D diamond, its estimates converge almost surely to 2 (<code>ae_dimension_consistency</code>). No sampling law for the ordering fraction, and no estimator consistency, is proved for d &gt; 2. Fluctuations and manifold assumptions remain essential.</p>
<!--P:myrheim-meyer-dimension--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A narrow queue has more comparable pairs than a broad crowd. That comparison is only a guide; dimension inference needs a specified statistical model and consistent counting convention.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/Sprinkling.lean</code>, <code>PhysProof/Foundations/Pregeometry/MyrheimMeyerDimensionConsistency.lean</code>, <code>PhysProof/Foundations/Pregeometry/MyrheimMeyerPoisson.lean</code>, <a href="https://arxiv.org/html/1903.11544" target="_blank" rel="noopener">1903.11544</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection, at the recorded Git revision, of the cited local definitions, theorem statements, docstrings and module headers for every PhysProof-scope sentence of the entry, changed or unchanged, plus a scratch #print axioms census of each declaration the entry calls proved or placeholder, elaborated against the main checkout's build of that revision. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay of the sources, an axiom census of the whole project or independent confirmation of imported dependencies.

## faithful embedding / Hauptvermutung {#faithful-embedding}

<p class="entry-definition">A faithful embedding in causal-set theory relates discrete order to spacetime causality while matching element counts to spacetime volume statistically at a specified density and scale.</p>
<p class="entry-scope">PhysProof’s FaithfulEmbedding records only an injection and order equivalence. Its VolumeFaithfulEmbedding companion requires the volume of the embedded discrete interval image to equal its element count, not the volume of the whole spacetime Alexandrov interval. With a usual non-atomic spacetime volume, such a finite image has zero volume. LorentzianManifold here has no smooth metric or measure-additivity laws; its Hauptvermutung and Malament results are opaque placeholders.</p>
<!--P:faithful-embedding--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Placing ordered dots in a landscape must account for both their order and their density. Matching order alone cannot establish the volume or uniquely recover the landscape.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean</code>, <a href="https://arxiv.org/html/1903.11544" target="_blank" rel="noopener">1903.11544</a>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean

## Benincasa–Dowker action {#benincasa-dowker-action}

<p class="entry-definition">The Benincasa–Dowker action assigns dimension-dependent weights to counts of causal-set intervals of specified cardinalities, motivated by continuum scalar curvature.</p>
<p class="entry-scope">The present local function differs: orderIntervalCount counts k-element subsets inside each open interval, and benincasaDowkerAction sums them over x≤y. A two-element chain evaluates to 6 for this implemented polynomial, but that is not a verification of the standard BD action. The continuum-limit result is an opaque placeholder, with no limit equation in its type.</p>
<!--P:benincasa-dowker-action--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Counting containers of a given size differs from counting every small selection inside each container. Those two inventories generally produce different weighted totals.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean</code>, <a href="https://arxiv.org/html/1001.2725" target="_blank" rel="noopener">1001.2725</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## classical sequential growth {#classical-sequential-growth}

<p class="entry-definition">Classical sequential growth builds causal sets through stochastic births. The Rideout–Sorkin framework imposes internal temporality, normalized transition probabilities, path independence under natural relabeling, and a Bell-causality condition on relative transition probabilities.</p>
<p class="entry-scope">PhysProof’s TransitionRule requires only nonnegative weights. Its BellCausality equates individual weights when restricted orders agree; GeneralCovariance requires relabeling invariance. These are not the full normalized, ratio-based and path-independent conditions of the published classification. RideoutSorkinClassificationHolds is an opaque placeholder discharged by an axiom.</p>
<!--P:classical-sequential-growth--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Events are added one at a time, but assigning positive weights does not yet define a probability process. Normalization and consistency between different birth histories are additional requirements.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Foundations/Pregeometry/ClassicalSequentialGrowth.lean</code>, <a href="https://arxiv.org/html/gr-qc/9904062" target="_blank" rel="noopener">9904062</a>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/Pregeometry/ClassicalSequentialGrowth.lean

## Page–Wootters mechanism {#page-wootters}

<p class="entry-definition">The Page–Wootters mechanism describes relational time by conditioning a stationary joint quantum state on a clock subsystem. Under suitable state and Hamiltonian assumptions, the other subsystem evolves relative to that clock.</p>
<p class="entry-scope">An optical realization illustrates a specified model, not a general cosmological origin of time. PhysProof proves bounds for stored benchmark values and pins an ideal ceiling to a cosine amplitude. Its local observer labels reverse the roles in Moreva’s paper: internal clock correlations reveal evolution, while the external super-observer tests global stationarity.</p>
<!--P:page-wootters--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A clock and the system can be correlated within a stationary joint description. Reading one component selects a conditional description of the other; this does not mean entanglement alone supplies every requirement of a useful clock.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Validation/PageWoottersTimeEmergenceTest.lean</code>, <a href="https://arxiv.org/html/1310.4691" target="_blank" rel="noopener">1310.4691</a>.</p>


Source review needs renewal · source changed: PhysProof/Validation/PageWoottersTimeEmergenceTest.lean

## Moreva 2014 (time from entanglement) {#moreva-2014}

<p class="entry-definition">Moreva and colleagues’ 2014 optical experiment illustrates relational time using entangled photons: an internal observer uses clock-conditioned correlations, while a super-observer tests the stationary global state.</p>
<p class="entry-scope">The reported stationarity fidelity compares the reconstructed joint state with its initial entangled state, not a reduced state with a fully mixed state. PhysProof’s comments reverse the observer roles and give that different fidelity interpretation. Its 0.85±0.10 and 0.95±0.05 benchmarks are stored inputs; their attribution and uncertainty extraction were not established by the inspected paper text and figure descriptions.</p>
<!--P:moreva-2014--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two measurement arrangements ask different questions about the same preparation. Agreement in this optical setup does not decide between all theories of time.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Validation/PageWoottersTimeEmergenceTest.lean</code>, <a href="https://arxiv.org/html/1310.4691" target="_blank" rel="noopener">1310.4691</a>.</p>


Source review needs renewal · source changed: PhysProof/Validation/PageWoottersTimeEmergenceTest.lean

## Cubitt–Perez-Garcia–Wolf undecidability {#cubitt-undecidability}

<p class="entry-definition">Cubitt–Pérez-García–Wolf prove that deciding whether certain translationally invariant nearest-neighbour quantum lattice Hamiltonians have a spectral gap in the thermodynamic limit is algorithmically undecidable.</p>
<p class="entry-scope">The published construction concerns specified two-dimensional families with a strong gapped-or-gapless promise. PhysProof proves an undecidability reduction given a computable halting encoding, but the encoding and its required properties are axioms. A finite spectrum check is a different problem; the local finite-lattice computability theorem also uses an axiom. A spectral gap alone does not determine electrical transport.</p>
<!--P:cubitt-undecidability--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Every finite sample can have a well-defined spectrum while no single algorithm correctly classifies the infinite-size behavior of every encoded member of the family.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/SpectralGapUndecidability.lean</code>, <a href="https://arxiv.org/abs/1502.04573" target="_blank" rel="noopener">1502.04573</a>.</p>


Source review needs renewal · source changed: PhysProof/Targets/SpectralGapUndecidability.lean

## Montgomery pair correlation {#pair-correlation}

<p class="entry-definition">Montgomery’s pair-correlation conjecture predicts the statistics of differences between zeta-zero heights after rescaling to mean spacing one. Away from the diagonal, the predicted density is $1-(\sin(\pi u)/(\pi u))^2$, the corresponding GUE bulk two-point density.</p>
<p class="entry-scope">Montgomery’s original restricted-support result assumed the Riemann hypothesis; later unconditional variants use carefully specified formulations. The full pair-correlation claim remains a conjecture in the cited research. PhysProof’s MontgomeryPairCorrelationHolds is an opaque proposition with a placeholder axiom: its type contains no zero-counting limit or kernel formula.</p>
<!--P:pair-correlation--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Compare the distribution of distances between pairs of marks after normalizing their average spacing. A shared statistical pattern does not construct an operator whose spectrum is the zeta zeros, nor is it the same statistic as nearest-neighbour spacing.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/RiemannHypothesis.lean</code>, <a href="https://arxiv.org/html/2306.04799" target="_blank" rel="noopener">2306.04799</a>, <a href="https://arxiv.org/html/2503.15449v4" target="_blank" rel="noopener">2503.15449v4</a>.</p>


Source reviewed 2026-10-12 at revision 78bee2df6ca5 · Individual local-source renewal after comparing exact historical and current bytes, cited declarations, definition and visible scope. External evidence retains its original revision/access provenance; no external refresh, Lean compilation, axiom census or physical validation was performed.

## Haag–Kastler axioms {#haag-kastler}

<p class="entry-definition">The Haag–Kastler framework describes quantum fields through algebras of observables assigned to spacetime regions. Standard conditions include isotony, commutation for spacelike-separated observables and suitable spacetime covariance; a vacuum representation also carries spectral requirements.</p>
<p class="entry-scope">PhysProof’s current records are weaker: their inclusion and embedding maps lack injectivity fields, the family called poincareAction lacks group-action laws, and spectralCondition states time-translation invariance rather than positive energy. Its unconditional Wightman-to-net transfer uses construction and gap-transfer axioms. Commutation does not mean absence of correlations.</p>
<!--P:haag-kastler--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Each region has a collection of possible measurements; larger regions include more measurements. Agreement of spacelike operations concerns their order of application, not whether their outcomes can be correlated.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/Axioms/HaagKastler.lean</code>, <a href="https://arxiv.org/html/1803.04993" target="_blank" rel="noopener">1803.04993</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Axioms/HaagKastler.lean

## grand unification embeddings {#gut-embeddings}

<p class="entry-definition">A grand-unification embedding places an appropriate Standard Model gauge group inside a larger group, with representations that restrict to the desired particle multiplets and charges. In common SU(5) conventions the embedded group is the product SU(3)×SU(2)×U(1) modulo a central six-element subgroup.</p>
<p class="entry-scope">Global quotients and representation conventions matter. PhysProof’s SU(5) capstone includes an injective map from the quotient. Its Spin(10) inclusions are definitions, not axioms: the SU(5) map is injective, the Pati–Salam map on SU(4)×SU(2)×SU(2) has kernel exactly the two-element sign subgroup, and the two routes from the Standard Model group into Spin(10) agree by theorem when the Pati–Salam route uses the corrected map <code>betaPlus</code> (<code>baez_huerta_commutative</code>; <code>baez_huerta_commutative_axiom</code> keeps its old name but is also a proved theorem). Mass-gap inputs or axiom-backed companions do not establish a physically complete unified theory. The familiar 16-dimensional chiral-spinor packaging includes a right-handed-neutrino degree of freedom as a model choice, not its observation.</p>
<!--P:gut-embeddings--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">An embedding must preserve the structure of the smaller symmetry inside the larger one. Merely assigning a map or obtaining the desired number of slots does not show that particle charges and interactions fit.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Targets/GrandUnification.lean</code>, <code>PhysProof/Physics/GUT/Spin10Model.lean</code>, <code>PhysProof/Physics/GUT/PatiSalamHyperchargeCandidate.lean</code>, <a href="https://math.ucr.edu/home/baez/guts.pdf" target="_blank" rel="noopener">guts.pdf</a>.</p>


Source reviewed 2026-11-16 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, docstrings and module headers at the recorded revision, for the PhysProof-scope sentences that this revision changes and the unchanged PhysProof sentences of the same entry. External citations are carried forward from the 2026-10-11 receipts with their original access date; the general-concept sentences they support are unchanged. This is not a kernel replay, compiler run, axiom census or independent confirmation of imported dependencies; purity statements rest on the assert_pure_kernel guards in the sources.

## anomaly cancellation {#anomaly-cancellation}

<p class="entry-definition">Anomaly cancellation is the vanishing of a specified quantum obstruction to a classical symmetry after all relevant contributions are included. Gauge-anomaly cancellation is required for the corresponding gauge description to remain consistent.</p>
<p class="entry-scope">The anomaly type, dimension, representations and chirality signs must be specified; cancelling a perturbative cubic coefficient is not automatically freedom from every global or mixed anomaly. PhysProof proves arithmetic over recorded SU(5) coefficients and Standard Model hypercharges. For Spin(10) it proves a trace identity on constructed representations: on both irreducible 16-dimensional chiral spinors the symmetric cubic trace of the $\mathfrak{so}(10)$ action vanishes, while a coordinate generator has quadratic trace $-4$, so this is not the cancellation of a zero action (<code>anomaly_cancels_spin10_spinor</code>; <code>Spin10SpinorAnomalyFreeHolds.placeholder</code> keeps the name of a retired axiom but is a theorem). Neither that trace identity nor the hypercharge-sum identities derive the quantum anomaly or its applicability from a chiral gauge theory.</p>
<!--P:anomaly-cancellation--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Contributions can cancel like signed entries in a ledger, but the physical derivation must first establish which entries and signs belong in that ledger.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/GUT/AnomalyCancellation.lean</code> with <code>StandardModelGroup.lean</code>, <code>EuclideanSpin10Spinor.lean</code>, <code>EuclideanSpin10SpinorIrreducible.lean</code> and <code>EuclideanSpin10LieAction.lean</code>, <a href="https://arxiv.org/html/0802.0634" target="_blank" rel="noopener">0802.0634</a>.</p>


Source reviewed 2026-11-16 at revision d1e7780fc262 · Direct inspection, at the recorded revision, of the local definitions, theorem statements, docstrings and assert_pure_kernel guards cited in the per-entry evidence, plus single-file Lean elaboration of AnomalyCancellation.lean and SU2Irreps.lean against the main build at that revision, with their #print axioms output recorded in the package receipt. Only sentences that the local sources contradict were rewritten, and the reference line names the files read. External citations support the unchanged general definition and are carried forward from the 2026-10-11 review without re-fetching. No physical validation or axiom census beyond the printed declarations is claimed.

## Higgs mechanism {#higgs-mechanism}

<p class="entry-definition">The Higgs mechanism describes how gauge-field and scalar excitations around a suitable vacuum combine to produce masses for some gauge bosons while retaining a consistent gauge description.</p>
<p class="entry-scope">Unbroken gauge directions can remain massless. Gauge redundancy does not literally disappear. PhysProof constructs a Standard Model quotient-group equivalence with the stabilizer of a chosen SU(5) vacuum matrix, but its massive-boson count is dimension arithmetic, not a derived mass spectrum; the named Elitzur and FMS results are opaque placeholders.</p>
<!--P:higgs-mechanism--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A chosen background changes how the coupled fluctuations behave. Counting broken directions helps organize those fluctuations, but the dynamics must still determine their masses.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/GUT/SymmetryBreaking.lean</code>, <a href="https://arxiv.org/html/1102.0468" target="_blank" rel="noopener">1102.0468</a>.</p>


Source review needs renewal · source changed: PhysProof/Physics/GUT/SymmetryBreaking.lean

## Gribov ambiguity {#gribov-ambiguity}

<p class="entry-definition">Gribov ambiguity occurs when different gauge-equivalent configurations satisfy the same proposed gauge-fixing condition. Under appropriate geometric and regularity assumptions, choosing one representative continuously on every gauge orbit can be obstructed.</p>
<p class="entry-scope">The gauge group, spacetime, boundary conditions and topology matter. PhysProof distinguishes set-theoretic slices from continuous slices; its no-global-slice theorem assumes an opaque GribovAdmissibleTopology and dispatches to an axiom. It also proves that the topology restriction cannot simply be dropped. This does not justify a blanket assertion about every Abelian or non-Abelian model.</p>
<!--P:gribov-ambiguity--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A naming convention can select the same physical situation more than once. Even when one representative can be chosen abstractly, arranging all such choices continuously is a stronger demand.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Geometry/FiberBundle/GaugeTransformation.lean</code>, <a href="https://arxiv.org/html/1202.1491" target="_blank" rel="noopener">1202.1491</a>.</p>


Source review needs renewal · source changed: PhysProof/Geometry/FiberBundle/GaugeTransformation.lean

## instanton {#instanton}

<p class="entry-definition">An instanton is a finite-action solution of Euclidean field equations; in four-dimensional Yang–Mills theory the term commonly refers to self-dual or anti-self-dual gauge fields.</p>
<p class="entry-scope">An instanton moduli space consists of the relevant solutions modulo gauge transformations, with boundary or framing conventions specified. PhysProof’s GaugeQuotientSpace quotients all of its ConnectionForm data by gauge equivalence; it imposes no finite-action, Euclidean field-equation or self-duality condition. That quotient alone is therefore not an instanton moduli-space construction.</p>
<!--P:instanton--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">First select configurations satisfying the instanton equations, then identify descriptions related by gauge transformations. Identifying every configuration before imposing the equations gives a larger space.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Geometry/FiberBundle/GaugeQuotient.lean</code>, <a href="https://arxiv.org/html/hep-th/0509216" target="_blank" rel="noopener">0509216</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## commutator · CCR / CAR {#ccr-car}

<p class="entry-definition">The commutator is $[A,B]=AB-BA$ and the anticommutator is $\{A,B\}=AB+BA$. Canonical commutation relations (CCR) govern bosonic creation and annihilation operators; canonical anticommutation relations (CAR) govern fermionic ones.</p>
<p class="entry-scope">For example, with the chosen inner-product convention, the mixed relation has right-hand side ⟨f,g⟩ times the identity. PhysProof’s bosonic ccr theorem requires a finite-particle state, so its unbounded operators act on the intended domain. The fermionic car theorem holds on the full Fock space using bounded creation and annihilation maps. Arbitrary commutators are not automatically canonical relations.</p>
<!--P:ccr-car--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Changing the order of two operations may produce a difference or a signed sum governed by an algebraic rule. That rule still needs a space on which both compositions are defined.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Physics/QFT/FreeField/FockSpace.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/FreeField/FockSpace.lean

## def (Lean definition) {#lean-def}

<p class="entry-definition"><code>def</code> introduces a named Lean definition with a value and a type. Its value can be data, a function or a proof of a proposition.</p>
<p class="entry-scope">Definitions participate in definitional equality, subject to transparency rules during elaboration. <code>noncomputable</code> affects executable code generation; it does not make a definition unavailable to the logic.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Definitions/" target="_blank" rel="noopener">Lean Language Reference</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## theorem / lemma / example {#lean-theorem}

<p class="entry-definition">A Lean theorem or lemma declares a proof term of a proposition. An <code>example</code> checks a term without exporting a named declaration for reuse.</p>
<p class="entry-scope">Kernel acceptance means the term has the stated type under its environment and assumptions. It does not certify a specification’s intent or remove admitted axioms and sorry dependencies.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The definition correctly limits kernel acceptance to the stated type and environment.

## structure (record type) {#lean-structure}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="48" rx="4" stroke="var(--heading)" width="48" x="16" y="16"></rect><line stroke="var(--rule)" x1="16" x2="64" y1="32" y2="32"></line><line stroke="var(--rule)" x1="16" x2="64" y1="48" y2="48"></line><line stroke="var(--fg-dim)" x1="24" x2="34" y1="24" y2="24"></line><circle cx="52" cy="24" fill="var(--ok)" r="2.5" stroke="none"></circle><line stroke="var(--fg-dim)" x1="24" x2="34" y1="40" y2="40"></line><circle cx="52" cy="40" fill="var(--ok)" r="2.5" stroke="none"></circle><line stroke="var(--fg-dim)" x1="24" x2="34" y1="56" y2="56"></line><circle cx="52" cy="56" fill="var(--ok)" r="2.5" stroke="none"></circle></svg></div>
<p class="entry-definition">The structure command declares a record with named fields, a constructor and field projections. Fields can depend on earlier fields, and extends supports inherited structure.</p>
<p>A structure resembles a labelled form: a completed value supplies data and proofs for its required fields. PhysicalAwareSystem and Measurement are project examples. Many classes are records too, but Lean also supports class inductive declarations.</p>
<p>Packaging fields only establishes the conditions actually required by their types; an omitted or trivial field does not acquire its intended meaning from the record name.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Retained the form analogy but corrected the blanket characterization of all classes.

## inductive (inductive type) {#lean-inductive}

<p class="entry-definition"><code>inductive</code> declares a type by a finite list of constructors, from which Lean derives a recursor/eliminator implementing structural recursion and induction; it subsumes enumerations, recursive types like <code>Nat</code> and <code>List</code>, and <code>Prop</code>-valued data. Case analysis uses <a href="#match-pattern"><code>match</code></a> or the <a href="#tactic-induction"><code>induction</code> tactic</a>, and a <a href="#lean-structure"><code>structure</code></a> is the single-constructor special case.</p>
<!--P:lean-inductive--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="18" r="5" stroke="var(--heading)"></circle><line stroke="var(--rule)" x1="40" x2="22" y1="23" y2="38"></line><line stroke="var(--rule)" x1="40" x2="58" y1="23" y2="38"></line><circle cx="20" cy="44" r="5" stroke="var(--accent2)"></circle><circle cx="60" cy="44" r="5" stroke="var(--accent2)"></circle><line stroke="var(--rule)" x1="60" x2="60" y1="49" y2="60"></line><circle cx="60" cy="66" r="5" stroke="var(--ok)"></circle><circle cx="40" cy="58" fill="currentColor" r="3" stroke="none"></circle></svg></div><p class="plain-text">An <strong><code>inductive</code></strong> type is like a complete LEGO parts catalogue: it lists every allowed brick (the <strong>constructors</strong>), and every value of the type is built by snapping those bricks together — nothing else exists. This is how Lean defines plain enums, the natural numbers <code>Nat</code> (<code>zero</code> and <code>succ</code>), <code>List</code>, and even logical connectives. Lean auto-generates a <strong>recursor</strong>, which is what lets you do case analysis with <a href="#match-pattern"><code>match</code></a> and proof by <a href="#tactic-induction"><code>induction</code></a>. In PhysProof the <a href="#revelephant">In-Verse Elephant</a> work defines <code>Phenomenon</code> (five named cases) and <code>RevElephantGap</code> as inductives, turning a paper's taxonomy into kernel-checkable data. Where a <a href="#lean-structure"><code>structure</code></a> is one constructor with many fields, an inductive is many constructors.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · Definition, List/Nat analogy and named taxonomy examples match the inspected source. The taxonomy itself does not prove its philosophical interpretation.

## class / instance (typeclasses) {#lean-class}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="16" rx="3" stroke="var(--heading)" width="24" x="28" y="12"></rect><line stroke="var(--rule)" x1="40" x2="40" y1="28" y2="40"></line><line stroke="var(--rule)" x1="40" x2="20" y1="40" y2="40"></line><line stroke="var(--rule)" x1="40" x2="60" y1="40" y2="40"></line><line stroke="var(--rule)" x1="20" x2="20" y1="40" y2="54"></line><line stroke="var(--rule)" x1="60" x2="60" y1="40" y2="54"></line><rect height="14" rx="2" stroke="var(--ok)" width="16" x="12" y="54"></rect><rect height="14" rx="2" stroke="var(--fg-dim)" width="16" x="52" y="54"></rect><path d="M16 61 L19 64 L24 58" stroke="var(--ok)"></path></svg></div>
<p class="entry-definition">A Lean typeclass is a type registered for automatic instance search. Most class declarations use record fields; class inductive declarations, such as Nonempty, are also supported. An instance supplies a value that search can use.</p>
<p>Instance-implicit arguments such as [C α] ask the elaborator to find the required value. Competing instances or different inheritance paths can cause trouble, but multiple candidates alone are not the definition of an instance diamond.</p>
<p>An interface and a catalogue of available implementations are a useful analogy; the selected implementation and its actual assumptions still matter.</p>

Source review needs renewal · source changed: PhysProof/Validation/TestablePrediction.lean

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

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M16 20 h20 l4 6 h24 v34 h-48 z" stroke="var(--heading)"></path><line stroke="var(--fg-dim)" x1="16" x2="64" y1="32" y2="32"></line><circle cx="26" cy="44" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="40" cy="44" fill="currentColor" r="2.5" stroke="none"></circle><circle cx="54" cy="44" fill="currentColor" r="2.5" stroke="none"></circle><line stroke="var(--rule)" stroke-dasharray="3 3" x1="22" x2="58" y1="54" y2="54"></line><path d="M58 24 l6 -3 M58 28 l8 0" stroke="var(--ok)"></path></svg></div>
<p class="entry-definition">namespace qualifies declaration names; open makes selected namespace names available without their prefix; section delimits scoped commands and variables.</p>
<p>A variable command supplies parameters for later declarations. Definitions can generalize variables they use. In theorem proofs, available section variables are determined by the theorem header, include commands and appropriate instance dependencies, so changing a proof does not silently change its statement.</p>
<p>These commands organize names and context like labelled folders. The assumptions introduced into a theorem still belong to its mathematical statement.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Corrected an actual pinned-version variable-generalization rule.

## mutual (mutual recursion) {#lean-mutual}

<p class="entry-definition">A mutual block defines related declarations together, for example mutually recursive functions or inductive families, subject to the applicable termination and positivity rules.</p>
<p class="entry-scope">Mutual recursion is a programming and type-definition mechanism. It is not by itself an instance or proof of a diagonal fixed-point theorem.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The mutual block groups declarations; termination/positivity requirements apply to their kinds, and this is not a diagonal fixed-point theorem.

## deriving (instance derivation) {#lean-deriving}

<p class="entry-definition">Appended as <code>deriving C₁, C₂, ...</code> to a <a href="#lean-structure">structure</a> or <a href="#lean-inductive">inductive</a> declaration, it invokes registered deriving handlers to synthesize the named <a href="#lean-class">type-class</a> instances (e.g. <code>DecidableEq</code>, <code>Repr</code>, <code>Inhabited</code>); a derived <code>DecidableEq</code> in particular supplies the decision procedure that the <a href="#tactic-decide">decide</a> tactic discharges goals with.</p>
<!--P:lean-deriving--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="16" rx="2" stroke="var(--heading)" width="20" x="30" y="12"></rect><circle cx="40" cy="20" fill="currentColor" r="2.5" stroke="none"></circle><line stroke="var(--fg-dim)" x1="40" x2="40" y1="28" y2="38"></line><line stroke="var(--fg-dim)" x1="22" x2="58" y1="38" y2="38"></line><line stroke="var(--fg-dim)" x1="22" x2="22" y1="38" y2="44"></line><line stroke="var(--fg-dim)" x1="40" x2="40" y1="38" y2="44"></line><line stroke="var(--fg-dim)" x1="58" x2="58" y1="38" y2="44"></line><rect height="12" rx="2" stroke="var(--ok)" width="14" x="15" y="44"></rect><rect height="12" rx="2" stroke="var(--ok)" width="14" x="33" y="44"></rect><rect height="12" rx="2" stroke="var(--ok)" width="14" x="51" y="44"></rect></svg></div><p class="plain-text">Buy a new appliance and it arrives with the standard plug, manual, and warranty already attached — you didn't have to make those yourself. <strong>deriving</strong> tells Lean to auto-generate the routine instances a type usually needs, such as <code>DecidableEq</code> (a way to test equality), <code>Repr</code> (how to print it), or <code>Inhabited</code> (a default element). Writing those by hand is pure boilerplate, so a single <code>deriving</code> clause on a structure or inductive saves dozens of lines. In PhysProof, deriving <code>DecidableEq</code> is what lets concrete finite objects be checked by the <a href="#tactic-decide">decide</a> tactic.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · The appliance analogy accurately conveys generated boilerplate; deriving can fail when no applicable handler exists.

## Prop / Type / Sort (universes) {#prop-type-sort}

<p class="entry-definition">Lean universes use <code>Sort u</code>; <code>Prop</code> is <code>Sort 0</code> and <code>Type u</code> is <code>Sort (u+1)</code>. A natural number has type Nat, and Nat itself lives in Type 0.</p>
<p class="entry-scope">Lean’s universes are not cumulative by default. Explicit lifting constructions can move values between suitable sorts; propositions also obey proof irrelevance and restricted elimination rules.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/The-Type-System/Universes/" target="_blank" rel="noopener">Lean Language Reference</a></p>
<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/The-Type-System/Universes/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## universe polymorphism / Type* {#universe-polymorphism}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80">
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
</svg></div>
<p class="entry-definition">A universe-polymorphic declaration is parameterized by universe levels and can be instantiated at levels satisfying its constraints. Mathlib’s Type* notation introduces fresh universe parameters.</p>
<p>ULift wraps a type α : Type s into Type (max s r); it is useful for aligning universe levels without changing the represented values. PUnit and PEmpty are Sort-polymorphic counterparts of unit and empty types.</p>
<p>The same construction can be reused at different type sizes, provided its level constraints fit; a wrapper does not erase those constraints.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Qualified universe instantiation and corrected a too-simple lower-to-higher description.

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



Source reviewed 2026-10-11 at revision 1b243a5077a9 · Dependent arrows and universal quantification use forallE, with lambda expressions supplying functions; the vending-machine analogy preserves input-dependent result type.

## $\Sigma$ / Subtype ($\{x // p~x\}$) {#sigma-subtype}

<p class="entry-definition">A dependent pair stores a value together with a second value whose type depends on the first. A subtype stores a value together with a proof that it satisfies a predicate.</p>
<p class="entry-scope">Lean’s <code>Sigma</code> has Type-valued fibers; <code>PSigma</code> allows Sort-valued fibers. <code>Subtype</code> is its own proof-field structure, analogous to a dependent pair rather than literally a Sigma abbreviation.</p>

<p>Source: <code>PhysProof/Foundations/Awareness/Core.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The distinction between dependent pairs and Subtype matches the literal declarations.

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



Source reviewed 2026-10-11 at revision 1b243a5077a9 · Explicit, implicit, strict implicit and instance-implicit forms agree with the source. Strict implicits remain unapplied without following explicit arguments.

## coercion ($\uparrow$, Coe ) {#coercion}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="22" rx="3" stroke="var(--fg-dim)" width="22" x="14" y="44"></rect><circle cx="56" cy="55" r="11" stroke="var(--heading)"></circle><text fill="var(--fg-dim)" font-size="13" stroke="none" x="22" y="60">N</text><text fill="var(--heading)" font-size="13" stroke="none" x="51" y="60">R</text><path d="M37 55 h7" stroke="var(--accent2)"></path><path d="M44 32 l0 -14 m-5 6 l5 -6 5 6" stroke="var(--ok)"></path><circle cx="44" cy="26" fill="var(--ok)" r="1.6" stroke="none"></circle></svg></div>
<p class="entry-definition">A coercion is a conversion Lean’s elaborator can insert when an expression is used in a compatible expected context. Coe and related classes describe ordinary, dependent, function and sort coercions.</p>
<p>The up-arrow notation can request a coercion explicitly. Not every type mismatch has a conversion, and a hidden cast may need a separate lemma or normalization step in a proof.</p>
<p>Like converting units before comparing quantities, it makes the representation change usable; it does not make unrelated quantities interchangeable.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed the misleading claim that coercions are merely implicit-argument solving.

## rfl / definitional equality {#rfl-defeq}

<p class="entry-definition"><code>rfl</code> proves equality when the two sides are definitionally equal by Lean’s computation rules. Definitional equality differs from an equality requiring an explicit theorem.</p>
<p class="entry-scope">Kernel reduction is distinct from compiled native evaluation. <code>native_decide</code> uses a native trust bridge; elaborator transparency settings also differ from the kernel’s definitional equality.</p>

<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Tactic-Proofs/Tactic-Reference/" target="_blank" rel="noopener">Lean Language Reference</a></p>
<p class="entry-references"><a href="https://lean-lang.org/doc/reference/latest/Definitions/Definitions/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Eq / $=$ / HEq {#propositional-equality}

<p class="entry-definition">Propositional equality is the inductive type <code>Eq : α → α → Prop</code> with single constructor <code>rfl</code>; it is eliminated by substitution (the $\blacktriangleright$ operator and the <a href="#tactic-rw">rw</a> tactic). <code>HEq</code> relates terms of definitionally distinct types where dependent indices obstruct a homogeneous <code>=</code>; both reduce to <a href="#rfl-defeq">rfl</a> in the trivial case, and equality of proofs themselves is collapsed by <a href="#proof-irrelevance">proof irrelevance</a>.</p>
<!--P:propositional-equality--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="30" r="6" stroke="var(--heading)"></circle><circle cx="58" cy="30" r="6" stroke="var(--heading)"></circle><path d="M28 30 h24" stroke="var(--accent2)"></path><path d="M48 26 l4 4 -4 4" stroke="var(--accent2)"></path><path d="M32 24 l16 0 M32 36 l16 0" stroke="var(--ok)"></path><circle cx="22" cy="58" r="6" stroke="var(--fg-dim)"></circle><rect height="12" stroke="var(--fg-dim)" width="12" x="50" y="52"></rect><path d="M28 58 h22" stroke="var(--bad)" stroke-dasharray="3 3"></path></svg></div><p class="plain-text">Two parcels can carry identical contents even though they were shipped separately — proving they match takes opening both and comparing, not just glancing at the labels. <strong>Propositional equality</strong> is the inductive proposition <code>a = b</code> (the type <code>Eq a b</code>) whose only constructor is <code>rfl</code>; once you have such a proof you may substitute one side for the other using $\blacktriangleright$ or the <code>rw</code> tactic. Unlike definitional equality it can demand a real, multi-step argument. When dependent indices clash — two terms whose types are only equal after rewriting — Lean offers <code>HEq</code> (heterogeneous equality) to relate them across types. In PhysProof these are the workhorse for transporting facts about operators, measures and norms along established identities.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · Eq has reflexivity and substitution; HEq allows heterogeneous types. The parcel analogy distinguishes proof of equality from definitional reduction.

## Iff / propext {#iff-propext}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="28" r="7" stroke="var(--heading)"></circle><circle cx="56" cy="28" r="7" stroke="var(--heading)"></circle><path d="M31 24 h18 M49 24 l-4 -3 M49 24 l-4 3" stroke="var(--accent2)"></path><path d="M49 32 h-18 M31 32 l4 -3 M31 32 l4 3" stroke="var(--accent2)"></path><path d="M40 48 v6" stroke="var(--rule)"></path><circle cx="24" cy="62" r="5" stroke="var(--ok)"></circle><circle cx="56" cy="62" r="5" stroke="var(--ok)"></circle><path d="M29 62 h22" stroke="var(--ok)"></path></svg></div>
<p class="entry-definition">Iff P Q packages an implication in each direction. Propositional extensionality, propext, turns P ↔ Q into equality P = Q, allowing substitution in arbitrary proposition-valued contexts.</p>
<p>Lean declares propext as an axiom. It is intuitionistically valid and is distinct from Classical.choice; it is not itself the law of excluded middle.</p>
<p>Two descriptions with equivalent truth conditions can be substituted as propositions, while a proof of one implication alone is insufficient.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed the false classification of propext as inherently classical.

## funext / function extensionality {#funext}

<p class="entry-definition"><code>funext : (∀ x, f x = g x) → f = g</code> upgrades pointwise agreement to <a href="#propositional-equality">propositional equality</a> of functions; it is provable in Lean's type theory (from quotient/Eq machinery) and exposed by the <a href="#tactic-ext">ext</a> tactic. It is the dependent-function analogue of <a href="#iff-propext">propext</a>, and together they give the extensionality principles Mathlib assumes throughout.</p>
<!--P:funext--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="16" x2="66" y1="66" y2="66"></line><circle cx="26" cy="50" fill="var(--ok)" r="2.5" stroke="none"></circle><circle cx="40" cy="36" fill="var(--ok)" r="2.5" stroke="none"></circle><circle cx="54" cy="24" fill="var(--ok)" r="2.5" stroke="none"></circle><path d="M26 50 q14 -16 28 -26" stroke="var(--heading)"></path><path d="M26 50 q14 -16 28 -26" stroke="var(--accent2)" stroke-dasharray="2 3"></path><line stroke="var(--fg-dim)" stroke-dasharray="2 3" x1="26" x2="26" y1="50" y2="66"></line><line stroke="var(--fg-dim)" stroke-dasharray="2 3" x1="54" x2="54" y1="24" y2="66"></line></svg></div><p class="plain-text">Two vending machines are interchangeable if, for every button you could press, they dispense exactly the same snack — match on all inputs and they are the same machine. <strong>Function extensionality</strong> (<code>funext</code>) captures precisely that: two functions agreeing at every input are equal as functions. Lean provides it both as a theorem you can apply and as the <code>funext</code> / <code>ext</code> tactic that peels a goal <code>f = g</code> down to <code>∀ x, f x = g x</code>. It is the function-level companion to <code>propext</code>, which does the same job for propositions. In PhysProof it underlies countless equalities between operators, sequences and measures that are defined pointwise.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · The proof uses Quot.sound to turn pointwise equality into function equality; the input/output analogy matches that theorem.

## Classical.choice / excluded middle / Decidable {#classical-choice}

<p class="entry-definition"><code>Classical.choice</code> extracts a value from a proof that its type is nonempty. Lean also has propositional extensionality <code>propext</code> and the quotient-soundness principle <code>Quot.sound</code>; these form PhysProof’s usual accepted axiom trio.</p>
<p class="entry-scope">Excluded middle is derived, not a separate third axiom in that trio. A <code>Decidable</code> instance may be constructive or supplied noncomputably through classical logic; its existence alone is not an executable decision algorithm.</p>

<p>Source: <code>PhysProof/Util/AssertPureKernel.lean</code></p>


Source reviewed 2026-10-10 at revision 48ee95d0d934 · Definition and stated scope compared with the cited local source or primary documentation during the 2026-10-10 audit. This is source review, not independent kernel replay or experimental replication.

## sorry / sorryAx {#sorry-keyword}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="44" rx="4" stroke="var(--fg-dim)" width="56" x="12" y="14"></rect><path d="M30 14 L30 30 A10 10 0 0 0 50 30 L50 14" stroke="var(--bad)"></path><line stroke="var(--bad)" stroke-dasharray="3 4" x1="40" x2="40" y1="30" y2="58"></line><path d="M22 58 L58 58" stroke="var(--rule)"></path><circle cx="40" cy="66" fill="var(--bad)" r="3" stroke="none"></circle><path d="M16 44 L24 44 M56 44 L64 44" stroke="var(--fg-dim)" stroke-width="1.4"></path></svg></div>
<p class="entry-definition">The Lean keyword sorry admits an inhabitant of the required type through the polymorphic axiom sorryAx. Explicit sorry and synthetic placeholders produced after errors are distinguishable in the elaborator.</p>
<p>A declaration depending on sorryAx remains conditional on that admitted axiom even when compilation succeeds. #print axioms is a dependency inspection; PhysProof’s ledger and scanners are separate tools whose coverage and freshness must be checked.</p>
<p>A typed placeholder reserves the shape of an unfinished part. It is not the completed part, and a project log is not created by Lean’s kernel itself.</p>

Source review needs renewal · source changed: scripts/classify-proof-kind.py

## term mode vs tactic mode ( by ) {#term-tactic-mode}

<p class="entry-definition">Term mode writes a proof as a term directly inhabiting the goal type (a <a href="#lean-theorem">theorem</a> body); tactic mode is entered with <code>by</code>, where tactics manipulate an open goal whose unsolved holes are <a href="#metavariable">metavariables</a> until closed, e.g. by <a href="#tactic-exact">exact</a>. Since <code>by t</code> elaborates to a term, the modes interleave with no boundary.</p>
<!--P:term-tactic-mode--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="24" cy="24" r="10" stroke="var(--ok)"></circle><path d="M20 24 L23 27 L29 21" stroke="var(--ok)" stroke-width="1.8"></path><rect height="52" rx="3" stroke="var(--heading)" width="24" x="44" y="14"></rect><line stroke="var(--fg-dim)" stroke-width="1.6" x1="49" x2="63" y1="24" y2="24"></line><line stroke="var(--fg-dim)" stroke-width="1.6" x1="49" x2="63" y1="34" y2="34"></line><line stroke="var(--fg-dim)" stroke-width="1.6" x1="49" x2="59" y1="44" y2="44"></line><path d="M34 30 L44 38" stroke="var(--rule)" stroke-dasharray="2 3"></path><circle cx="24" cy="54" fill="currentColor" r="3" stroke="none"></circle></svg></div><p class="plain-text">Think of two ways to assemble flat-pack furniture: hand over the finished piece directly, or follow a numbered instruction sheet step by step until it stands. A proof in Lean works the same way — you can give a <strong>term</strong> that <em>is</em> a value of the goal's type, or open a <strong>tactic</strong> block with <code>by</code> and run commands that whittle the goal down. The two are not rivals: <code>by ...</code> is itself just a term, so a tactic proof can sit anywhere a term is expected and term-mode and tactic-mode nest freely. PhysProof uses both — a one-line term where the witness is obvious, a <code>by</code> block where the argument needs scaffolding.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · Tactics operate within term elaboration and ultimately assign proof terms; direct and tactic forms can nest.

## $\langle~\rangle$ anonymous constructor {#anonymous-constructor}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 16 C12 28 12 52 22 64" stroke="var(--heading)"></path><path d="M58 16 C68 28 68 52 58 64" stroke="var(--heading)"></path><circle cx="34" cy="40" fill="var(--accent2)" r="4" stroke="none"></circle><circle cx="46" cy="40" fill="var(--ok)" r="4" stroke="none"></circle><line stroke="var(--rule)" stroke-width="1.4" x1="40" x2="40" y1="34" y2="46"></line><path d="M30 28 L50 28 M30 52 L50 52" stroke="var(--fg-dim)" stroke-width="1.4"></path></svg></div>
<p class="entry-definition">The anonymous constructor notation ⟨a, b, …⟩ uses the single constructor of the expected inductive type. It can build records, conjunctions, existential witnesses, dependent pairs and subtypes.</p>
<p>For ∃ x, P x, the expression ⟨a, h⟩ supplies a witness and its proof. Exists is a proposition, while Sigma and Subtype are different constructions; the shared notation does not identify their types.</p>
<p>The expected box determines how the supplied contents are packaged; extra trailing arguments can form nested constructor applications.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Separated existential witnesses from Sigma/subtype packaging.

## fun / $\lambda$ (anonymous function) {#lambda-fun}

<p class="entry-definition"><code>fun x =&gt; t</code> constructs a function that maps x to t; dependent functions can have result types varying with x.</p>
<p class="entry-scope">Lambda abstraction is a key part of proof terms under Curry–Howard, but not every definition is a function: definitions can also name numbers, structures, types and other data.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The expression constructor models anonymous functions; the entry correctly rejects the claim that every definition is a function.

## let / have (term-level bindings) {#let-have-term}

<p class="entry-definition"><code>let</code> introduces a local definition, while <code>have</code> introduces an intermediate term or proof for use in the following body.</p>
<p class="entry-scope">The final declaration’s term can retain dependencies on the supplied value or proof. A local binding does not imply its evidence is discarded from the axiom-dependency analysis.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · let introduces a local definition; have creates a nondependent let. Dependencies can remain in the final expression.

## match / pattern matching {#match-pattern}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="18" fill="var(--heading)" r="5" stroke="none"></circle><path d="M40 23 L22 40 M40 23 L58 40" stroke="var(--rule)"></path><rect height="16" rx="2" stroke="var(--accent2)" width="20" x="12" y="42"></rect><rect height="16" rx="2" stroke="var(--ok)" width="20" x="48" y="42"></rect><circle cx="22" cy="50" fill="var(--accent2)" r="2.6" stroke="none"></circle><circle cx="58" cy="50" fill="var(--ok)" r="2.6" stroke="none"></circle><path d="M18 64 L26 64 M54 64 L62 64" stroke="var(--fg-dim)" stroke-width="1.4"></path></svg></div>
<p class="entry-definition">Pattern matching analyzes data against alternatives, binding the variables in the successful pattern. Lean supports dependent patterns and optional equations recording the matched value.</p>
<p>The elaborator translates a match into the underlying elimination machinery. A proof using it still has the assumptions and dependencies of its branches; syntax alone does not establish a pure axiom closure.</p>
<p>Like routing a parcel by its label and reading the address, matching selects a case and makes its contents available.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed the blanket inference that recursor compilation alone means fully trusted.

## elaboration / unification {#elaboration}

<p class="entry-definition">Elaboration is the process that translates Lean 4 surface syntax into fully-explicit kernel <a href="#prop-type-sort">terms</a>, driven by unification of expected against inferred types; it infers <a href="#implicit-arguments">implicit arguments</a>, inserts <a href="#coercion">coercions</a>, and runs typeclass resolution. Unsolved unification constraints surface as <a href="#metavariable">metavariables</a> or as type-mismatch errors; ambiguous typeclass paths can produce an <a href="#instance-diamond">instance diamond</a>.</p>
<!--P:elaboration--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="20" rx="2" stroke="var(--fg-dim)" width="24" x="10" y="14"></rect><path d="M15 21 h14 M15 27 h9" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M38 24 h10" stroke="currentColor"></path><path d="M44 20 l5 4 -5 4" stroke="currentColor"></path><rect height="24" rx="2" stroke="var(--heading)" width="22" x="52" y="12"></rect><path d="M57 19 h12 M57 25 h12 M57 31 h7" stroke="var(--heading)" stroke-width="1.4"></path><circle cx="24" cy="54" r="7" stroke="var(--accent2)" stroke-dasharray="3 3"></circle><circle cx="56" cy="54" r="7" stroke="var(--accent2)"></circle><path d="M40 54 h9" stroke="var(--ok)"></path><path d="M46 50 l4 4 -4 4" stroke="var(--ok)"></path></svg></div><p class="plain-text">Think of dictating a quick note to a meticulous assistant who fills in everything you left implicit — spelling out the abbreviations, picking the right form to mail it in, matching the address you meant. <strong>Elaboration</strong> is Lean's version of that assistant: it takes the terse surface syntax you type and works it into a fully-typed kernel term, inferring <a href="#implicit-arguments">implicit arguments</a>, inserting <a href="#coercion">coercions</a>, and resolving typeclass instances. Its engine is <strong>unification</strong> — it matches the type it expected against the type it actually got, solving for any unknowns (<a href="#metavariable">metavariables</a>) along the way. When the two types cannot be made to agree, you get the familiar <em>type mismatch</em> error. Every <code>theorem</code> and <code>def</code> in PhysProof passes through elaboration before the kernel ever sees it.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · The assistant analogy and listed mechanisms accurately describe elaboration; kernel checking remains a distinct stage.

## metavariable / goal / local context {#metavariable}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="12" x2="68" y1="40" y2="40"></line><rect height="10" rx="2" stroke="var(--fg-dim)" width="22" x="14" y="18"></rect><path d="M18 23 h13" stroke="var(--fg-dim)" stroke-width="1.4"></path><rect height="7" rx="2" stroke="var(--fg-dim)" width="22" x="14" y="30"></rect><circle cx="52" cy="26" r="11" stroke="var(--bad)" stroke-dasharray="4 4"></circle><path d="M48 23 q4 -5 8 0 q0 3 -4 4 v3" stroke="var(--bad)"></path><circle cx="52" cy="35" fill="var(--bad)" r="1.6" stroke="none"></circle><path d="M40 56 h9" stroke="var(--ok)"></path><path d="M46 52 l4 4 -4 4" stroke="var(--ok)"></path><circle cx="58" cy="56" fill="var(--ok)" r="5" stroke="none"></circle></svg></div>
<p class="entry-definition">A metavariable is a typed placeholder used during elaboration, with a local context specifying which variables it may depend on. Tactic goals are represented by metavariables.</p>
<p>Tactics can assign a goal or replace it with subgoals. A finished proof requires successful elaboration and checking without unintended admissions; error recovery or sorry can fill holes without proving the intended claim.</p>
<p>It is a typed blank in a form. Filling every blank is necessary bookkeeping, but the supplied evidence still matters.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Qualified the claim that clearing goals establishes a completed proof.

## instance resolution / diamonds {#instance-diamond}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="14" r="4" stroke="var(--fg-dim)"></circle><circle cx="18" cy="40" r="4" stroke="var(--accent2)"></circle><circle cx="62" cy="40" r="4" stroke="var(--accent2)"></circle><circle cx="40" cy="66" r="5" stroke="var(--bad)"></circle><path d="M37 17 L21 37 M43 17 L59 37" stroke="var(--rule)" stroke-width="1.4"></path><path d="M20 44 L37 62" stroke="var(--rule)" stroke-width="1.4"></path><path d="M60 44 L43 62" stroke="var(--bad)" stroke-dasharray="3 3" stroke-width="1.4"></path><path d="M30 66 l4 4 -4 4" stroke="var(--bad)" stroke-width="1.4"></path><path d="M50 66 l-4 4 4 4" stroke="var(--bad)" stroke-width="1.4"></path></svg></div>
<p class="entry-definition">An instance diamond consists of different inheritance or construction paths to the same typeclass structure. It becomes problematic when the paths yield structures that are not definitionally equal.</p>
<p>Mathlib uses compatible inheritance so these paths agree by reduction. If only propositional equality is available, explicit equality or transport may be needed; change by itself requires definitional equality and cannot manufacture it.</p>
<p>Two routes should arrive at the same interface, not merely similarly labelled interfaces. Making the routes agree is the design task.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Corrected the proposed remedy for genuinely non-definitional disagreement.

## rw / rewrite / simp_rw {#tactic-rw}

<p class="entry-definition"><code>rw</code> rewrites using equality or equivalence lemmas at a target or named hypothesis, with the selected direction and matching instantiation. <code>simp_rw</code> applies rewrite rules repeatedly using simplifier traversal.</p>
<p class="entry-scope">A rewrite should not be described as blindly replacing every textual occurrence. Matching, dependent occurrences and the chosen instantiation determine what changes.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Rewrite direction, selected matching occurrences and the reducible reflexivity attempt after rw are checked against the macro.

## simp / simp only / dsimp {#tactic-simp}

<p class="entry-definition"><code>simp</code> simplifies using registered rules and built-in simplifications; <code>simp only</code> restricts the supplied lemma set while retaining specified built-in reduction behavior. <code>dsimp</code> focuses on definitional simplification.</p>
<p class="entry-scope">The resulting form is relative to the rules and settings, not a canonical normal form for all mathematics. A failed simplification is not a proof that the goal is false.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The relative simplifier rule set and retained built-in reductions support the bounded definition; failure is not refutation.

## exact / apply / refine / exact? {#tactic-exact}

<p class="entry-definition"><code>exact</code> closes a goal with a term of the required type; <code>apply</code> uses a conclusion matching the goal and creates premise goals; <code>refine</code> supplies a partially constructed term.</p>
<p class="entry-scope">Explicit <code>?_</code> holes create goals, while ordinary placeholders can be synthesized differently. Search helpers such as exact? and apply? work in the available environment; they do not search every unimported Mathlib file.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Compared placeholder and premise generation with implementation; no global unimported-library search is implied.

## intro / rintro {#tactic-intro}

<p class="entry-definition"><code>intro</code> proves a function or universally quantified goal by introducing its next binder into the local context. <code>rintro</code> also destructures introduced data using patterns.</p>
<p class="entry-scope">The tactic creates the corresponding body goal and constructs an abstraction for the original goal. It does not change the logical strength of the proposition merely by naming a hypothesis.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Introducing binders constructs the body of an abstraction; the pattern variant is documented in Init/RCases.

## obtain / rcases / cases {#tactic-obtain}

<p class="entry-definition"><code>obtain pat := h</code> (and <code>rcases h with pat</code>) destructure <code>h</code> by its inductive constructors using <a href="#anonymous-constructor">anonymous-constructor</a> <a href="#match-pattern">patterns</a>: <code>⟨_, _⟩</code> for and-/sigma-/<a href="#quantifiers">∃</a>-elimination, <code>_ | _</code> for case-split. Plain <code>cases</code> performs the same elimination via the type's recursor without nested-pattern sugar.</p>
<!--P:tactic-obtain--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="16" rx="2" stroke="var(--heading)" width="20" x="30" y="14"></rect><text fill="var(--heading)" font-size="9" stroke="none" x="34" y="26">∃∧</text><path d="M34 30 L22 48" stroke="var(--fg-dim)"></path><path d="M46 30 L58 48" stroke="var(--fg-dim)"></path><circle cx="22" cy="56" fill="currentColor" r="7" stroke="none"></circle><text fill="var(--ok)" font-size="8" stroke="none" x="18" y="59">x</text><circle cx="58" cy="56" r="7" stroke="var(--ok)"></circle><text fill="var(--ok)" font-size="7" stroke="none" x="54" y="59">hx</text></svg></div><p class="plain-text">Like cracking open a walnut to get at the kernel inside, <strong><code>obtain</code></strong> takes a hypothesis apart along its constructors. From an existential $\exists x, P x$ it hands you a witness <code>x</code> together with a proof <code>hx</code> that the witness works; from a conjunction $A \land B$ it gives you both halves; from an inductive type it splits into one branch per constructor. The <a href="#match-pattern">pattern</a> you supply drives the shape: <code>⟨x, hx⟩</code> for a pair, or <code>h1 | h2</code> for an or-split. <strong><code>rcases</code></strong> and <strong><code>cases</code></strong> are the same machinery — PhysProof leans on these constantly to unfold spectral and entanglement hypotheses into usable parts.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · All constructor-pattern examples and the existential/conjunction walnut analogy match recursive cases; obtain also permits an explicit new proof obligation.

## induction / structural recursion {#tactic-induction}

<p class="entry-definition"><code>induction x</code> applies the recursor of <code>x</code>'s <a href="#lean-inductive">inductive type</a>, generating one subgoal per constructor with an induction hypothesis bound for each recursive argument; <code>induction … with</code> names the cases and hypotheses. Unlike <a href="#tactic-obtain">cases</a>, it supplies the recursive hypothesis, encoding structural recursion.</p>
<!--P:tactic-induction--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="18" cy="60" r="6" stroke="var(--ok)"></circle><text fill="var(--ok)" font-size="8" stroke="none" x="14" y="63">0</text><path d="M26 56 L36 46" stroke="var(--heading)"></path><polyline points="31 47 37 45 35 51" stroke="var(--heading)"></polyline><circle cx="42" cy="40" r="6" stroke="currentColor"></circle><path d="M50 34 L60 24" stroke="var(--heading)"></path><polyline points="55 25 61 23 59 29" stroke="var(--heading)"></polyline><circle cx="66" cy="18" r="6" stroke="currentColor"></circle><text fill="var(--fg-dim)" font-size="7" stroke="none" x="30" y="30">n→n+1</text></svg></div><p class="plain-text">Like a row of dominoes where knocking the first and showing each tips the next topples them all, <strong><code>induction</code></strong> proves a goal by climbing a type's constructors. It gives you one subgoal per constructor of the inductive type, and for any recursive argument it hands you an <strong>induction hypothesis</strong> — the result already assumed for the smaller piece. <code>induction n with | zero =&gt; ... | succ k ih =&gt; ...</code> names the base and step cases and the hypothesis <code>ih</code>. It is the tactic face of an <a href="#lean-inductive">inductive type</a>'s eliminator, and PhysProof uses it for natural-number bounds, lists, and the constructive register-machine traces behind it-from-bit.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · Constructor branches, recursive hypotheses and the natural-number domino illustration match the recursor-oriented tactic.

## constructor / use / exists {#tactic-constructor}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><text fill="var(--heading)" font-size="10" stroke="none" x="12" y="24">∃x</text><circle cx="22" cy="50" fill="currentColor" r="7" stroke="none"></circle><text fill="var(--fg-dim)" font-size="8" stroke="none" x="17" y="53">w</text><path d="M32 50 L46 50" stroke="var(--fg-dim)"></path><polyline points="40 46 46 50 40 54" stroke="var(--fg-dim)"></polyline><path d="M52 38 L52 62" stroke="var(--ok)"></path><path d="M58 38 L58 62" stroke="var(--ok)"></path><path d="M50 50 L60 50" stroke="var(--ok)"></path><text fill="var(--ok)" font-size="7" stroke="none" x="50" y="30">P w</text></svg></div>
<p class="entry-definition"><code>constructor</code> applies the first matching constructor of an inductive goal and leaves unresolved constructor arguments as goals. For an existential, an explicit constructor term such as <code>⟨w, hw⟩</code> provides a witness and a proof of its property.</p>
<p>For a conjunction, the two obligations prove its two propositions. For a dependent pair, the second component is data in the type indexed by the first component; it need not be a proposition.</p>
<p>Intuition: assembling a record requires supplying every requested part. Choosing a witness starts an existential proof; the accompanying property still needs a proof.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Separated existential proof obligations from dependent-pair data fields; removed claim that every constructor use is an anonymous single-constructor term.

## ring / ring_nf / field_simp {#tactic-ring}

<p class="entry-definition"><code>ring</code> and <code>ring_nf</code> normalize suitable polynomial expressions using algebraic identities. <code>field_simp</code> clears denominators under appropriate conditions.</p>
<p class="entry-scope">Denominator nonzero obligations can remain, and the resulting goal need not be a polynomial identity solved by ring. These tactics prove specific algebraic statements, not arbitrary inequalities.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Polynomial normalization is correctly bounded and nonzero denominator conditions are retained.

## linarith / nlinarith / polyrith {#tactic-linarith}

<p class="entry-definition"><code>linarith</code> searches for a contradiction from linear arithmetic hypotheses and reconstructs a proof. <code>nlinarith</code> preprocesses additional nonlinear consequences before using this approach.</p>
<p>Success depends on the supported forms and available hypotheses; these tactics do not decide arbitrary nonlinear arithmetic. In the pinned Mathlib source, <code>polyrith</code> is unavailable because its external service shut down. Historical descriptions of that tactic should not be read as current usage instructions.</p>
<p>Intuition: the search proposes a combination of known inequalities, and the proof reconstruction checks that the proposed combination justifies the result.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Checked available tactics against the pinned Mathlib implementation, including the explicit unsupported-polyrith error.

## positivity / gcongr / bound {#tactic-positivity}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="14" x2="66" y1="64" y2="64"></line><line stroke="var(--fg-dim)" x1="40" x2="40" y1="14" y2="64"></line><circle cx="40" cy="22" fill="var(--heading)" r="4" stroke="none"></circle><line stroke="var(--rule)" x1="40" x2="26" y1="26" y2="40"></line><line stroke="var(--rule)" x1="40" x2="54" y1="26" y2="40"></line><circle cx="26" cy="44" fill="var(--ok)" r="3.4" stroke="none"></circle><circle cx="54" cy="44" fill="var(--ok)" r="3.4" stroke="none"></circle><line stroke="var(--rule)" x1="54" x2="46" y1="48" y2="58"></line><line stroke="var(--rule)" x1="54" x2="62" y1="48" y2="58"></line><circle cx="46" cy="60" fill="var(--ok)" r="3" stroke="none"></circle><circle cx="62" cy="60" fill="var(--ok)" r="3" stroke="none"></circle></svg></div>
<p class="entry-definition"><code>positivity</code> attempts to prove that an expression is positive, nonnegative or nonzero using registered extensions. <code>gcongr</code> applies relational congruence lemmas to reduce a comparison to smaller comparisons and side conditions. <code>bound</code> searches with a curated rule set for inequalities.</p>
<p>For example, reducing <code>a*x ≤ b*y</code> to <code>a ≤ b</code> and <code>x ≤ y</code> also requires appropriate sign assumptions, such as <code>0 ≤ x</code> and <code>0 ≤ b</code> over the reals. The side conditions are part of the proof.</p>
<p>Intuition: a positive-ingredient recipe illustrates positivity only when the operations preserve the claimed sign. These tactics discharge justified structural steps; an uncovered step remains an obligation.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Checked the three tactics separately and restored the sign conditions omitted by the multiplication analogy.

## norm_num / norm_cast / push_cast {#tactic-norm-num}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="56" rx="4" stroke="var(--fg-dim)" width="48" x="16" y="12"></rect><rect height="12" rx="2" stroke="var(--rule)" width="36" x="22" y="18"></rect><path d="M28 24 L33 24" stroke="var(--ok)"></path><circle cx="28" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="52" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="28" cy="52" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="52" fill="currentColor" r="3" stroke="none"></circle><circle cx="52" cy="52" fill="var(--ok)" r="3" stroke="none"></circle><path d="M30 62 Q40 56 50 62" stroke="var(--accent2)"></path></svg></div>
<p class="entry-definition"><code>norm_num</code> simplifies supported concrete numerical expressions using extensions that produce proofs. <code>norm_cast</code> and <code>push_cast</code> use registered cast lemmas to reorganize coercions between number types.</p>
<p>For example, a concrete comparison such as <code>(3 : ℕ)^5 &lt; 250</code> can be reduced to checked arithmetic. Cast rewriting requires appropriate lemmas for the source and target types; it does not make every cross-type statement interchangeable.</p>
<p>Intuition: the calculator supplies a mathematical receipt for its answer. The resulting proof still has the logical dependencies of the lemmas it uses; a numeric-looking goal is not automatically decidable by this tactic.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Replaced universal canonical-position and arithmetic-decision wording with supported numeric evaluation and theorem-driven cast rewrites.

## omega {#tactic-omega}

<p class="entry-definition"><code>omega</code> handles many Presburger-arithmetic goals over natural numbers and integers, involving addition, order and supported discrete operations.</p>
<p class="entry-scope">Failure means the tactic did not close the goal. It is not a certified refutation, and general nonlinear arithmetic lies beyond its decision fragment.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The bounded many-goals description avoids asserting complete Presburger decision coverage for this implementation.

## decide / native_decide {#tactic-decide}

<p class="entry-definition">Ordinary decide proves a decidable proposition by reducing its decision procedure and supplying a proof checked by Lean’s kernel. native_decide uses compiled evaluation.</p>
<p>In the project’s Lean 4.36.0-rc1 toolchain, native_decide compiles and evaluates a closed Boolean expression. When the result is true, Lean adds a generated axiom asserting that the expression equals true.</p>
<p>The kernel checks the proof built from that axiom; it does not replay the native computation. The proof therefore also trusts the compiler and native evaluator. Inspect the exact declaration’s axiom closure to identify that additional trust dependency.</p>

Source review needs renewal · source changed: lean-toolchain

## calc (calculational proof) {#tactic-calc}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="18" cy="20" fill="var(--heading)" r="4" stroke="none"></circle><circle cx="40" cy="36" fill="currentColor" r="4" stroke="none"></circle><circle cx="58" cy="50" fill="currentColor" r="4" stroke="none"></circle><circle cx="44" cy="66" fill="var(--ok)" r="4" stroke="none"></circle><line stroke="var(--rule)" x1="22" x2="36" y1="23" y2="33"></line><line stroke="var(--rule)" x1="44" x2="54" y1="39" y2="47"></line><line stroke="var(--rule)" x1="56" x2="46" y1="53" y2="63"></line><path d="M26 20 L33 20" stroke="var(--fg-dim)"></path><path d="M48 36 L55 36" stroke="var(--fg-dim)"></path><path d="M18 24 L18 60 L40 70" stroke="var(--ok)" stroke-dasharray="2 4"></path></svg></div>
<p class="entry-definition"><code>calc</code> assembles a chain of proved relational steps into a proof between the first and last expressions. Lean checks that adjacent endpoints agree and composes the relations using available <code>Trans</code> instances.</p>
<p>For ordinary ordered types, a chain <code>a = b ≤ c &lt; d</code> can yield <code>a &lt; d</code>. The result depends on the registered transitivity instances; Lean does not search for a universally strongest composite relation.</p>
<p>Intuition: a route is certified one leg at a time. Every leg needs its own justification, and the connecting rule must apply to those particular relations.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Replaced strongest-composite-relation claim with the actual registered Trans instance mechanism.

## have / show / suffices (tactic) {#tactic-have}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" x1="16" x2="16" y1="14" y2="70"></line><rect height="12" rx="2" stroke="var(--ok)" width="40" x="22" y="16"></rect><path d="M27 22 L31 26 L37 19" stroke="var(--ok)"></path><rect height="12" rx="2" stroke="var(--rule)" width="40" x="22" y="34"></rect><path d="M28 40 L56 40" stroke="var(--accent2)"></path><rect height="12" rx="2" stroke="var(--heading)" width="40" x="22" y="52"></rect><circle cx="68" cy="58" fill="var(--bad)" r="3" stroke="none"></circle></svg></div>
<p class="entry-definition"><code>have h : P := pf</code> establishes a local fact <code>h : P</code>. <code>show Q</code> selects the first goal whose target unifies with <code>Q</code> and replaces its displayed target by the unified form. <code>suffices h : R</code> allows the proof to proceed by showing that <code>R</code> suffices, then proving <code>R</code>.</p>
<p>The sufficing proposition need not be strictly stronger: the proof must supply the relevant implication to the original goal. A mismatched type does not become equal merely because it is restated; conversion tactics may leave further equality obligations.</p>
<p>Intuition: intermediate facts are scaffolding for a proof. Each plank must itself be supported, and changing the work plan does not discharge the remaining obligations.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Distinguished goal selection/unification from mere relabeling and sufficiency from a strictly stronger proposition.

## ext / funext (tactic) {#tactic-ext}

<p class="entry-definition"><code>ext</code> applies registered <a href="#lean-attribute">@[ext]</a> lemmas to reduce a goal $a = b$ to equality of the components of $a$ and $b$, introducing fresh variables for any indices; on a function goal $f = g$ it reduces to $\forall x, f(x) = g(x)$, which is exactly <a href="#funext">function extensionality</a>. It proves only the equalities its registered lemmas justify; the remaining component goals must still be discharged.</p>
<!--P:tactic-ext--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="14" x2="14" y1="20" y2="60"></line><line stroke="var(--rule)" x1="66" x2="66" y1="20" y2="60"></line><circle cx="14" cy="28" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="14" cy="44" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="14" cy="60" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="66" cy="28" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="66" cy="44" fill="var(--heading)" r="3" stroke="none"></circle><circle cx="66" cy="60" fill="var(--heading)" r="3" stroke="none"></circle><line stroke="var(--ok)" x1="17" x2="63" y1="28" y2="28"></line><line stroke="var(--ok)" stroke-dasharray="3 4" x1="17" x2="63" y1="44" y2="44"></line><line stroke="var(--ok)" stroke-dasharray="3 4" x1="17" x2="63" y1="60" y2="60"></line></svg></div><p class="plain-text">Two recipes are <em>the same recipe</em> not because the cards look identical but because they call for the same ingredient at every step. <strong><code>ext</code></strong> is the tactic that takes a goal like "these two functions are equal" and replaces it with "they agree on every input" — turning one hard equality into a pointwise check. For functions this is literally <strong>function extensionality</strong>, the principle that <code>funext</code> encodes; <code>ext</code> generalizes it to sets, structures, and operators by following the <code>@[ext]</code> lemmas registered for each type. In PhysProof it is the workhorse for proving two operators or measures equal, since most such equalities are easiest to attack component-by-component.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · Checked component-wise extensionality and its analogy; remaining component equalities are explicitly required.

## by_contra / by_cases / exfalso {#tactic-contradiction}

<p class="entry-definition"><code>by_contra</code> proves a goal by contradiction; <code>by_cases</code> splits on a proposition and its negation; <code>exfalso</code> replaces a goal by <code>False</code>.</p>
<p class="entry-scope">Their logical requirements differ. <code>exfalso</code> is constructive, and a case split can use a constructive decidability instance. A contradiction proof must still justify every hypothesis and is not inherently a vacuous closure.</p>

<p>Source: <code>scripts/detect-exfalso-vacuous.py</code></p>


Source review needs renewal · source changed: scripts/detect-exfalso-vacuous.py

## change / convert / congr {#tactic-convert}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M12 30 H34 V50 H12 Z" stroke="var(--heading)"></path><path d="M46 30 H68 V50 H46 Z" stroke="var(--heading)"></path><line stroke="var(--ok)" x1="34" x2="46" y1="40" y2="40"></line><polyline points="42,36 46,40 42,44" stroke="var(--ok)"></polyline><circle cx="23" cy="40" fill="currentColor" r="3" stroke="none"></circle><circle cx="57" cy="40" fill="currentColor" r="3" stroke="none"></circle><line stroke="var(--bad)" stroke-dasharray="2 3" x1="18" x2="28" y1="22" y2="22"></line><line stroke="var(--bad)" stroke-dasharray="2 3" x1="52" x2="62" y1="58" y2="58"></line></svg></div>
<p class="entry-definition"><code>change Q</code> replaces a target by a definitionally equal one. <code>convert t</code> tries to use a term of a related type by generating equality obligations and simplifying them with congruence. Congruence tactics reduce compound equalities to sufficient component equalities.</p>
<p><code>convert t using n</code> limits congruence depth. Unrestricted descent can create obligations stronger than needed, and can fail where <code>exact t</code> succeeds; it does not guarantee a minimal set of genuine differences.</p>
<p>Intuition: reconciling two descriptions can require checking their parts. The chosen decomposition matters, and every residual equality must still be proved.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Corrected the claim that convert leaves only genuine mismatches; congruence depth can introduce unnecessarily strong subgoals.

## fin_cases / interval_cases {#tactic-fin-cases}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="14" x2="66" y1="62" y2="62"></line><path d="M18 46 H26 V62 H18 Z" stroke="var(--heading)"></path><path d="M30 46 H38 V62 H30 Z" stroke="var(--heading)"></path><path d="M42 46 H50 V62 H42 Z" stroke="var(--heading)"></path><path d="M54 46 H62 V62 H54 Z" stroke="var(--heading)"></path><path d="M22 42 l2 2 3 -4" stroke="var(--ok)"></path><path d="M34 42 l2 2 3 -4" stroke="var(--ok)"></path><path d="M46 42 l2 2 3 -4" stroke="var(--ok)"></path><path d="M58 42 l2 2 3 -4" stroke="var(--ok)"></path><line stroke="var(--fg-dim)" stroke-dasharray="3 3" x1="14" x2="66" y1="22" y2="22"></line><circle cx="40" cy="22" fill="var(--fg-dim)" r="2.5" stroke="none"></circle></svg></div>
<p class="entry-definition"><code>fin_cases</code> splits a finite membership hypothesis, or a value whose type has a <code>Fintype</code> instance, into cases. <code>interval_cases</code> enumerates the possible natural-number or integer values allowed by suitable bounds.</p>
<p>A membership hypothesis can refer to a list, multiset or finite set; <code>Fintype</code> is a typeclass supplying finite enumeration, not itself a set. Each resulting branch still requires a proof.</p>
<p>Intuition: if a dial has exactly four possible positions, checking all four exhausts it. A four-digit lock has many more combinations; the size of the actual finite domain determines the work.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Corrected Fintype-as-set confusion and the four-digit lock analogy.

## continuity / fun_prop / measurability {#tactic-automation}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="22" r="6" stroke="var(--heading)"></circle><line stroke="var(--rule)" x1="40" x2="40" y1="28" y2="38"></line><circle cx="22" cy="50" r="6" stroke="var(--heading)"></circle><circle cx="58" cy="50" r="6" stroke="var(--heading)"></circle><line stroke="var(--rule)" x1="36" x2="25" y1="38" y2="44"></line><line stroke="var(--rule)" x1="44" x2="55" y1="38" y2="44"></line><path d="M19 50 l2 2 3 -4" stroke="var(--ok)"></path><path d="M55 50 l2 2 3 -4" stroke="var(--ok)"></path><path d="M37 22 l2 2 3 -4" stroke="var(--ok)"></path><circle cx="40" cy="64" fill="var(--fg-dim)" r="3" stroke="none"></circle><line stroke="var(--fg-dim)" stroke-dasharray="2 3" x1="22" x2="38" y1="56" y2="62"></line><line stroke="var(--fg-dim)" stroke-dasharray="2 3" x1="58" x2="42" y1="56" y2="62"></line></svg></div>
<p class="entry-definition"><code>continuity</code>, <code>measurability</code> and <code>fun_prop</code> automate proofs of supported regularity properties using registered lemmas. <code>continuity</code> uses an Aesop rule set; the current <code>measurability</code> implementation also uses <code>fun_prop</code> for function properties.</p>
<p><code>fun_prop</code> decomposes functions and combines suitable property lemmas, sometimes leaving side conditions for a supplied discharger. Imports and registered rules matter: a missing lemma can make a valid goal fail.</p>
<p>Intuition: an assembled circuit can be checked from justified facts about its parts and connections. Automation succeeds only when its proof search establishes the needed conditions.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Distinguished the current implementations and avoided describing all three as one identical recursive algorithm.

## unfold / delta / dsimp only {#tactic-unfold}

<p class="entry-definition"><code>unfold</code> exposes definitions using the equations available for them; <code>delta</code> unfolds named constants; definitional simplification can be requested with <code>dsimp</code>.</p>
<p class="entry-scope">Some recursive equations are supplied by proved equation lemmas rather than raw definitional equality. Simplification may also close a goal, so these operations should not be described as purely textual expansion.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Definition unfolding and use of recursive equation lemmas are distinguished from pure textual substitution.

## ContinuousLinearMap ($\to_L$) {#continuous-linear-map}

<p class="entry-definition">A continuous linear map combines linearity with continuity between topological modules. In suitable normed-space settings, continuity is equivalent to a uniform operator-norm bound.</p>
<p class="entry-scope">The type is more general than only real or complex Hilbert spaces. Existence of a Hilbert-space adjoint needs the appropriate inner-product and completeness hypotheses.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Adjoint.lean

## LinearMap / LinearPMap {#linear-pmap}

<p class="entry-definition">A LinearMap is an algebraically linear map on its full carrier. A LinearPMap represents a linear map on a chosen submodule of a carrier.</p>
<p class="entry-scope">A partial linear map need not have a proper or dense domain. Those conditions are added when modeling particular unbounded operators; the type alone does not supply them.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Adjoint.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The definition imposes neither density nor properness of the domain; those extra model assumptions are correctly separated.

## $\mathbb{R}$ / $\mathbb{C}$ / RCLike {#rclike}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.6" x1="10" x2="34" y1="22" y2="22"></line><circle cx="22" cy="22" fill="currentColor" r="2.4" stroke="none"></circle><line stroke="var(--fg-dim)" stroke-width="1.4" x1="58" x2="58" y1="10" y2="34"></line><line stroke="var(--fg-dim)" stroke-width="1.4" x1="46" x2="70" y1="22" y2="22"></line><circle cx="63" cy="17" fill="var(--accent2)" r="2.4" stroke="none"></circle><path d="M22 30 L40 54" stroke="var(--ok)" stroke-width="1.6"></path><path d="M58 38 L40 54" stroke="var(--ok)" stroke-width="1.6"></path><circle cx="40" cy="60" fill="none" r="10" stroke="var(--heading)" stroke-width="1.8"></circle><path d="M36 60 L44 60 M40 56 L40 64" stroke="var(--heading)" stroke-width="1.4"></path></svg></div>
<p class="entry-definition"><code>RCLike 𝕜</code> is Mathlib’s abstraction for real or complex scalar analysis. It combines a complete normed field, a real algebra, conjugation and real/imaginary-coordinate operations satisfying specified laws.</p>
<p>A theorem stated with suitable <code>RCLike</code> assumptions can apply to both ℝ and ℂ. This is a chosen library interface, not a claim that every fact shared by the two number systems follows from the name alone.</p>
<p>Intuition: one interface lets two scalar systems use the same analytical tools. Additional hypotheses in each theorem still matter; a noncomputable definition concerns executable code availability.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed the unqualified exactly-all-shared-structure assertion; stated the actual abstraction and instantiation scope.

## ENNReal ($\mathbb{R}_{\ge 0}^{\infty}$) / NNReal {#ennreal}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--fg-dim)" stroke-width="1.6" x1="10" x2="62" y1="50" y2="50"></line><circle cx="12" cy="50" fill="var(--ok)" r="2.6" stroke="none"></circle><line stroke="var(--ok)" stroke-width="1.4" x1="12" x2="12" y1="46" y2="54"></line><circle cx="30" cy="50" fill="currentColor" r="2.2" stroke="none"></circle><circle cx="46" cy="50" fill="currentColor" r="2.2" stroke="none"></circle><path d="M58 50 L66 50 L62 46 M66 50 L62 54" stroke="var(--fg-dim)" stroke-width="1.4"></path><path d="M58 24 a6 6 0 1 1 8 0 a6 6 0 1 1 -8 0 Z" fill="none" stroke="var(--heading)" stroke-width="2"></path><line stroke="var(--heading)" stroke-dasharray="2 3" stroke-width="1.4" x1="56" x2="68" y1="40" y2="40"></line></svg></div>
<p class="entry-definition"><code>NNReal</code> is the type of nonnegative real numbers. <code>ENNReal</code> adds a greatest element ∞, giving the extended nonnegative reals [0, ∞]. It is the codomain used for measures and nonnegative Lebesgue integrals.</p>
<p>Extended arithmetic includes <code>a + ∞ = ∞</code> and <code>0 * ∞ = 0</code>. These conventions are part of this type; signed or vector-valued integrals use different constructions and need separate integrability conditions.</p>
<p>Intuition: a nonnegative measure can record infinite size explicitly instead of running off the end of a finite scale.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Checked the nonnegative extended codomain, retaining its infinity intuition while explicitly separating it from signed/vector integral totalization.

## Finset / Fintype {#finset-fintype}

<p class="entry-definition">A <code>Finset α</code> stores finitely many elements without duplicates. <code>Fintype α</code> supplies a finite enumeration containing every element of α.</p>
<p class="entry-scope">Computable equality and membership operations may additionally require <code>DecidableEq α</code>. Finiteness as data does not by itself supply that instance; classical reasoning can choose it noncomputably.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/RandomSAT.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/Complexity/RandomSAT.lean

## Filter / Tendsto / $\mathcal{N}$ {#filter-tendsto}

<p class="entry-definition">A filter is a family of sets containing the whole space, closed under finite intersections and enlargement. A neighborhood filter expresses what holds sufficiently close to a point.</p>
<p class="entry-scope"><code>Tendsto f l₁ l₂</code> says that f sends the eventual behavior described by l₁ into that described by l₂. This encompasses sequence limits, limits at infinity and local continuity; Mathlib permits the bottom filter as well.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code></p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Basic.lean

## EuclideanSpace / PiLp {#euclidean-space}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="12" x2="68" y1="68" y2="68"></line><line stroke="var(--rule)" x1="12" x2="12" y1="68" y2="12"></line><line stroke="var(--heading)" x1="12" x2="56" y1="68" y2="34"></line><line stroke="var(--heading)" x1="12" x2="36" y1="68" y2="22"></line><circle cx="56" cy="34" fill="currentColor" r="3" stroke="none"></circle><circle cx="36" cy="22" fill="currentColor" r="3" stroke="none"></circle><path d="M 36 22 L 56 34" stroke="var(--ok)" stroke-dasharray="3 3"></path><path d="M 18 64 a 6 6 0 0 0 -4 -4" stroke="var(--fg-dim)"></path><text fill="var(--fg-dim)" font-size="9" stroke="none" x="60" y="30">L²</text></svg></div>
<p class="entry-definition"><code>EuclideanSpace 𝕜 (Fin n)</code> abbreviates <code>PiLp 2 (fun _ : Fin n =&gt; 𝕜)</code>. For an <code>RCLike</code> scalar field it gives n coordinates with the Euclidean norm, the square root of the sum of squared coordinate magnitudes.</p>
<p>This finite real/complex inner-product space is complete. The wrapper carries the ℓ² norm rather than the ordinary finite-function type’s supremum norm.</p>
<p>Intuition: coordinates describe an arrow, and the Pythagorean rule measures its length. The scalar and finiteness assumptions are what justify the Hilbert-space interpretation.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Made the real/complex scalar assumption explicit and retained the square-root norm interpretation.

## NormedSpace / $\Vert\cdot\Vert$ {#normed-space}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="40" cy="40" r="26" stroke="var(--rule)"></circle><line stroke="var(--heading)" x1="40" x2="40" y1="40" y2="14"></line><circle cx="40" cy="14" fill="currentColor" r="3" stroke="none"></circle><line stroke="var(--heading)" x1="40" x2="58" y1="40" y2="58"></line><circle cx="58" cy="58" fill="currentColor" r="3" stroke="none"></circle><circle cx="40" cy="40" fill="var(--fg-dim)" r="2" stroke="none"></circle><path d="M 44 40 a 4 4 0 0 1 -4 4" stroke="var(--ok)"></path><text fill="var(--fg-dim)" font-size="10" stroke="none" x="42" y="30">‖v‖</text></svg></div>
<p class="entry-definition"><code>NormedSpace 𝕜 E</code> adds a module structure over a normed field compatible with an existing seminorm on E: <code>‖c • v‖ ≤ ‖c‖ * ‖v‖</code>. Over a normed field this yields the usual norm-scaling equality.</p>
<p>Mathlib permits a <code>SeminormedAddCommGroup</code> carrier here; nondegeneracy is an additional condition. With a genuine norm and completeness, the space is a Banach space. A complete inner-product space is a Hilbert space.</p>
<p>Intuition: scaling an arrow scales its measured length. A seminorm may assign length zero to a nonzero arrow, so a true distance interpretation requires the stronger normed setting.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Corrected the class-layer description: the norm and triangle inequality already belong to the carrier’s seminormed structure.

## Matrix.kronecker ($\otimes_k$) {#kronecker-product}

<p class="entry-definition"><code>Matrix.kroneckerMap (· * ·) A B</code>, written $A \otimes_k B$, is the block matrix whose $(i,j)$ block is $A_{ij}\,B$; for square inputs it represents the operator tensor product on the corresponding <a href="#hilbert-tensor-product">tensor-product space</a>, and PhysProof composes single-qubit Pauli <a href="#matrix">matrices</a> via this product to form the two-qubit <a href="#chsh">CHSH</a> observable.</p>
<!--P:kronecker-product--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="20" stroke="var(--heading)" width="20" x="10" y="30"></rect><line stroke="var(--rule)" x1="20" x2="20" y1="30" y2="50"></line><line stroke="var(--rule)" x1="10" x2="30" y1="40" y2="40"></line><text fill="var(--accent2)" font-size="12" stroke="none" x="36" y="43">⊗</text><rect height="22" stroke="var(--heading)" width="22" x="50" y="14"></rect><line stroke="var(--rule)" x1="61" x2="61" y1="14" y2="36"></line><line stroke="var(--rule)" x1="50" x2="72" y1="25" y2="25"></line><rect height="22" stroke="var(--ok)" width="22" x="50" y="44"></rect><line stroke="var(--ok)" x1="61" x2="61" y1="44" y2="66"></line><line stroke="var(--ok)" x1="50" x2="72" y1="55" y2="55"></line></svg></div><p class="plain-text">To describe two coins at once you list every pairing — HH, HT, TH, TT — so a 2×2 thing combined with another 2×2 thing blows up into a 4×4 grid of all combinations. The <strong>Kronecker product</strong> <code>A ⊗ₖ B</code> does this for matrices: it tiles a scaled copy of $B$ into each entry of $A$, giving the matrix realization of the tensor product of operators. That is how PhysProof builds the two-qubit operators — the concrete Pauli <a href="#chsh">CHSH</a> operator — out of single-qubit Pauli matrices. It is the matrix-level shadow of the <a href="#hilbert-tensor-product">Hilbert tensor product</a>.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · The block-matrix definition, two-by-two to four-by-four illustration and concrete Pauli use match the source.

## Module / Submodule / span {#module-submodule}

<p class="entry-definition"><code>Module R M</code> equips an additive commutative monoid M with a compatible action of a semiring R. Modules over a ring include the usual additive-group setting, and modules over a field are vector spaces.</p>
<p class="entry-scope">A <code>Submodule</code> is a subset containing zero and closed under addition and scalar multiplication. Mathlib’s general Module typeclass does not require R to be a ring or M to be an abelian group.</p>

<p>Source: <code>PhysProof/Analysis/UnboundedOperator/Basic.lean</code></p>


Source review needs renewal · source changed: PhysProof/Analysis/UnboundedOperator/Basic.lean

## Equiv ($\simeq$) / $\simeq_l$ / $\simeq_i$ {#equiv-iso}

<p class="entry-definition">An Equiv is a bijection packaged with its inverse and inverse laws. Structured equivalences additionally preserve operations or geometry, such as linear equivalences and isometry equivalences.</p>
<p class="entry-scope">A bare bijection transports set-level data, not arbitrary algebraic or metric properties without the corresponding structure. Lean’s ≃ᵢ denotes an isometry equivalence; a linear isometry equivalence carries additional linear data.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Confirmed the distinction between a bijection and structured equivalences, including notation.

## star / StarRing ($\dagger$) {#star-ring}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><line stroke="var(--rule)" x1="14" x2="66" y1="40" y2="40"></line><circle cx="30" cy="26" fill="currentColor" r="3" stroke="none"></circle><circle cx="30" cy="54" fill="var(--accent2)" r="3" stroke="none"></circle><path d="M 30 26 L 30 54" stroke="var(--fg-dim)" stroke-dasharray="3 3"></path><circle cx="54" cy="40" fill="none" r="4" stroke="var(--ok)"></circle><path d="M 50 36 L 58 44" stroke="var(--ok)"></path><path d="M 58 36 L 50 44" stroke="var(--ok)"></path><text fill="var(--fg-dim)" font-size="9" stroke="none" x="22" y="22">a</text><text fill="var(--fg-dim)" font-size="9" stroke="none" x="22" y="66">a*</text></svg></div>
<p class="entry-definition"><code>star</code> is an operation used for conjugation or adjoints. With <code>StarRing</code>, it is an additive involution that reverses multiplication: <code>star (a*b) = star b * star a</code>. <code>StarModule</code> expresses compatibility with scalar multiplication.</p>
<p><code>IsSelfAdjoint a</code> means <code>star a = a</code>. A bare <code>Star</code> instance only provides the operation; the involution and multiplication laws require the corresponding stronger classes. For unbounded operators, domains also matter.</p>
<p>Intuition: a mirror applied twice returns the original object when the involution law is available. The operator-adjoint interpretation needs the appropriate operator structure, not merely the name of the operation.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Distinguished the bare operation from its laws and replaced the unsupported StarAlgebra-class wording with the actual StarModule interface.

## deriv / fderiv {#deriv-fderiv}

<p class="entry-definition"><code>deriv f x</code> is the derivative value in the codomain for a function of one scalar variable. <code>fderiv</code> is the Fréchet derivative, a continuous linear map approximating the function to first order.</p>
<p class="entry-scope">Mathlib totalizes these operations; rewrite and calculus theorems require differentiability or a <code>HasDerivAt</code>/<code>HasFDerivAt</code> witness. In particular <code>deriv f x</code> is not always a scalar when f is vector-valued.</p>

<p>Source: <code>PhysProof/Physics/Classical/Lagrangian.lean</code></p>


Source review needs renewal · source changed: PhysProof/Physics/Classical/Lagrangian.lean

## $\int$ / MeasureTheory.integral {#bochner-integral}

<p class="entry-definition">The Bochner integral integrates functions taking values in a normed vector space. In Mathlib, <code>Integrable f μ</code> combines almost-everywhere strong measurability with a finite integral of the norm.</p>
<p>The integral is totalized: the current definition returns zero if its completeness or integrability requirements fail. Writing an integral expression therefore does not prove that it converges or represents a physical finite expectation.</p>
<p>Intuition: integrating vectors adds weighted arrows, but a meaningful limit requires the stated regularity and size conditions.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Specified almost-everywhere strong measurability and the actual totalization branches.

## tsum ($\sum'$) / HasSum / Summable {#tsum-summable}

<p class="entry-definition"><code>HasSum f a</code> states that the sums of a family converge to a. <code>Summable f</code> asserts that such a limit exists; <code>tsum</code>, written <code>∑' i, f i</code>, chooses its totalized value.</p>
<p>The default summation filter ranges over all finite subsets, giving unconditional summation. An ordered conditionally convergent series requires the appropriate different filter. When summability fails, the totalized sum is zero; in non-separated topologies limits may also be nonunique.</p>
<p>The ℓ² norm is the square root of a sum of squared magnitudes, not the sum itself. As with an integral, a sum expression alone is not a convergence proof.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Clarified unconditional finite-set convergence and the distinction from ordered conditional series.

## Quotient / Setoid ($\llbracket\cdot\rrbracket$) {#quotient-setoid}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><circle cx="22" cy="22" fill="currentColor" r="3" stroke="none"></circle><circle cx="34" cy="18" fill="currentColor" r="3" stroke="none"></circle><circle cx="28" cy="32" fill="currentColor" r="3" stroke="none"></circle><path d="M16 14 a14 12 0 0 1 26 4 a12 12 0 0 1 -22 8 Z" stroke="var(--rule)" stroke-dasharray="3 3"></path><path d="M50 30 l8 0" stroke="var(--accent2)"></path><path d="M54 26 l6 4 -6 4" stroke="var(--accent2)"></path><circle cx="68" cy="30" fill="none" r="4" stroke="var(--heading)"></circle><circle cx="68" cy="30" fill="var(--ok)" r="1.6" stroke="none"></circle></svg></div>
<p class="entry-definition">A <code>Setoid α</code> packages an equivalence relation on α. <code>Quotient s</code> identifies related representatives, and <code>Quotient.lift</code> defines a function on classes when the original function gives equal outputs on related inputs.</p>
<p>For example, clock labels differing by twelve hours can represent the same position. A function on clock positions must be independent of which equivalent label is chosen.</p>
<p>Quotient constructions occur in mathematical completions and algebraic tensor constructions. The project’s algebraic boson sectors use symmetric powers; their analytic Hilbert/Fock-space properties require further structure and proofs.</p>

Source review needs renewal · source changed: PhysProof/Physics/QFT/FreeField/FockSpace.lean

## Prod ($\times$) / Sum ($\oplus$) / Option {#prod-sum-option}

<p class="entry-definition"><code>Prod α β</code> ($\alpha \times \beta$) is the type of pairs with projections <code>.1</code>, <code>.2</code>; <code>Sum α β</code> ($\alpha \oplus \beta$) is the disjoint union with injections <code>.inl</code>, <code>.inr</code>; <code>Option α</code> adjoins a <code>none</code> to the values of $\alpha$. <code>Prod</code> is the constant-fibre case of a <a href="#sigma-subtype">Sigma type</a>, and all three are ordinary <a href="#lean-inductive">inductive</a> definitions.</p>
<!--P:prod-sum-option--><details><summary>Intuition and limits</summary><div class="plain"><div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect fill="none" height="16" rx="2" stroke="var(--heading)" width="24" x="10" y="14"></rect><circle cx="18" cy="22" fill="currentColor" r="2" stroke="none"></circle><circle cx="26" cy="22" fill="var(--accent2)" r="2" stroke="none"></circle><path d="M46 14 l-8 16 M54 14 l8 16" stroke="var(--accent2)"></path><circle cx="42" cy="30" fill="currentColor" r="2" stroke="none"></circle><circle cx="66" cy="30" fill="var(--ok)" r="2" stroke="none"></circle><rect fill="none" height="16" rx="8" stroke="var(--fg-dim)" width="28" x="40" y="50"></rect><circle cx="50" cy="58" fill="currentColor" r="2.4" stroke="none"></circle><circle cx="62" cy="58" fill="none" r="3" stroke="var(--bad)" stroke-dasharray="2 2"></circle></svg></div><p class="plain-text">Think of three everyday containers: a lunchbox with two compartments that are <em>both</em> filled, a fork in the road where you take <em>one</em> branch and a tag tells you which, and a slot that either holds a coin or sits empty. Those are exactly <strong>Prod</strong> (a pair <code>(a, b)</code> carrying an $\alpha$ <em>and</em> a $\beta$), <strong>Sum</strong> (a tagged <code>α ⊕ β</code> that is one <em>or</em> the other), and <strong>Option</strong> (<code>α</code> with an extra <code>none</code> bolted on for absence). They are the workhorse data combinators of Lean. Each is the simple, non-dependent shadow of a more general construct — <code>Prod</code> of a <a href="#sigma-subtype">Sigma type</a> and <code>Sum</code>/<code>Option</code> of ordinary <a href="#lean-inductive">inductive types</a>.</p></div></details><!--/P-->



Source reviewed 2026-10-11 at revision 1b243a5077a9 · Pair, tagged choice and optional-value definitions support all three container analogies; constant-family Sigma is a conceptual correspondence, not claimed definitional identity.

## PEmpty / PUnit / PLift {#pempty-punit}

<p class="entry-definition">PEmpty is an empty sort, PUnit has a canonical single inhabitant, and PLift moves data from a sort into an appropriate type.</p>
<p class="entry-scope">A universal proposition over an empty carrier is vacuously true; an existential over it is false. A trivial carrier can expose weak specifications, but neither a type’s name nor a lift establishes scientific content.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Confirmed empty-carrier vacuity and lift behavior without attributing scientific meaning to a trivial carrier.

## Nonempty / Inhabited {#nonempty-inhabited}

<p class="entry-definition"><code>Nonempty α</code> is a proposition asserting that α has an element. <code>Inhabited α</code> provides a chosen default element as data.</p>
<p class="entry-scope">Nonemptiness rules out one empty-carrier vacuity, but does not establish that a theorem’s conclusion is substantive or that its premises do not already contain its conclusion.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The data/proposition distinction is exact; nonemptiness does not remove circular or weak conclusions.

## List / Multiset {#list-type}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><rect height="12" stroke="var(--heading)" width="14" x="10" y="34"></rect><rect height="12" stroke="var(--heading)" width="14" x="30" y="34"></rect><rect height="12" stroke="var(--heading)" width="14" x="50" y="34"></rect><path d="M24 40 h6" stroke="var(--accent2)"></path><path d="M44 40 h6" stroke="var(--accent2)"></path><path d="M64 40 h8 l-3 -3 m3 3 l-3 3" stroke="var(--fg-dim)"></path><circle cx="75" cy="40" fill="var(--fg-dim)" r="1.6" stroke="none"></circle><text fill="var(--fg-dim)" font-size="7" stroke="none" x="17" y="43">1</text></svg></div>
<p class="entry-definition"><code>List α</code> is a finite ordered sequence built from <code>nil</code> and <code>cons</code>. <code>Multiset α</code> identifies lists that differ only by permutation. <code>Finset α</code> is a multiset with no repeated elements.</p>
<p>A list preserves order and multiplicity. A multiset forgets order but retains repeated occurrences; a finite set forgets both ordering and duplication.</p>
<p>Intuition: linked train cars illustrate a list; an unordered bag illustrates a multiset. The project chooses the representation according to which distinctions a definition needs.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Removed unsupported project-wide claim that syntax trees and most finite data are Lists; retained the directly supported combinator distinctions.

## #check / #eval / #print axioms {#check-eval-print}

<p class="entry-definition"><code>#check</code> displays a term’s type, <code>#eval</code> executes compiled code, and <code>#print axioms</code> reports axioms reached through a declaration’s dependency closure.</p>
<p class="entry-scope">These commands answer different questions. A dependency report limited to the accepted axioms does not establish the adequacy of a specification, empirical accuracy, or that a different checkout was independently replayed.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The entry properly separates type inspection, execution and dependency reporting; no proof or empirical truth is inferred from evaluation.

## @[simp] / @[ext] / attributes {#lean-attribute}

<div aria-hidden="true" class="plain-svg"><svg fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" viewbox="0 0 80 80"><path d="M22 14 h30 l14 14 v30 a3 3 0 0 1 -3 3 h-41 a3 3 0 0 1 -3 -3 v-41 a3 3 0 0 1 3 -3 z" stroke="var(--heading)"></path><circle cx="30" cy="24" fill="currentColor" r="3" stroke="none"></circle><path d="M24 40 h32" stroke="var(--fg-dim)"></path><path d="M24 48 h22" stroke="var(--fg-dim)"></path><path d="M52 56 l5 5 8 -10" stroke="var(--ok)"></path></svg></div>
<p class="entry-definition">An attribute invokes registered behavior associated with a declaration. For example, <code>@[simp]</code> registers simplification rules, <code>@[ext]</code> supports extensionality reasoning and <code>@[instance]</code> registers typeclass instances.</p>
<p>These attributes guide elaboration and automation. Some attribute handlers also generate auxiliary declarations; any generated logical declarations must meet Lean’s checking rules. An attribute label is not itself a proof of the intended scientific claim.</p>
<p>Intuition: routing labels tell tools which facts to use. Poorly chosen rules can make proof search slower or simplification less useful, even when each registered theorem is valid.</p>

Source reviewed 2026-10-11 at revision 1b243a5077a9 · Confirmed the named simp/ext/instance routing behavior; attributes may also run handlers that generate auxiliary declarations, so metadata is not the whole general mechanism.

## notation / macro / infixl {#lean-notation}

<p class="entry-definition">Lean notation gives surface syntax for expressions; macros expand syntax before elaboration into kernel terms.</p>
<p class="entry-scope">A notation is understood through its expansion and elaboration. Changing notation can change the resulting term; the kernel checks that resulting term, not the prettiness or intended meaning of the syntax.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Directly checked parser/macro construction; the original scope statement correctly ties meaning to expanded and elaborated terms.

## symbiogenesis {#symbiogenesis}

<p class="entry-definition">Symbiogenesis is evolutionary innovation through the integration of previously separate organisms or lineages. A persistent partnership becomes a stronger candidate for a new evolutionary unit when its organization is inherited and its components have causally demonstrable roles in reproduction. Mitochondrial endosymbiosis supplies biological evidence for integration; an interaction between computer programs is not by itself equivalent evidence.</p>
<!--P:symbiogenesis--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="21" cy="24" r="10"/><circle cx="59" cy="24" r="10"/><path d="M26 35L33 44M54 35L47 44"/><rect x="21" y="44" width="38" height="27" rx="10"/><circle cx="32" cy="57" r="5"/><circle cx="48" cy="57" r="5"/><path d="M37 57h6"/></svg></div><p class="plain-text">Two workshops can trade parts; a new kind of factory emerges only when their cooperation is rebuilt in each new factory. The analogy shows the distinction between contact and inherited organization. It does not establish an evolutionary transition or define life. Fidelity: 80/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> When evaluating an interacting-program experiment, measure first discovery, later population takeover and inheritance of the partnership separately.</p>
<p><a href="/heritable-whole">The Heritable Whole</a> develops a proposed causal framework and experiments. Its model calculations are not new Lean theorems or empirical confirmation. <a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/52efde1cba679441babfec1de1eb181d41dcdd0e/item/docs/LIFE-COMPUTATION-SYMBIOGENESIS.md" target="_blank" rel="noopener">Source audit and scope</a>.</p>

Source reviewed 2026-10-11 at revision 6612b05aa026 · Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.

## Tomita–Takesaki modular theory {#modular-theory}

<p class="entry-definition">Tomita–Takesaki modular theory associates structure to a von Neumann algebra and a cyclic, separating vector. The closure of the antilinear map taking aξ to a*ξ has a polar decomposition into modular conjugation and the square root of a positive modular operator, which generates a modular automorphism group.</p>
<p class="entry-scope">PhysProof’s StandardModularData explicitly requires a normalized cyclic, separating vector, a nondegenerate spectral calculus, an involutive conjugation and the Tomita-graph identity. These are supplied structural data in Model.lean; defining sigma from them is not, by itself, a proof constructing all such data for every von Neumann algebra and state.</p>
<!--P:modular-theory--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The algebra and reference state together determine this additional flow. It need not be ordinary physical time, and its relation to a physical Hamiltonian depends on the setting.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/ModularTheory/Model.lean</code>, <a href="https://arxiv.org/html/1803.04993" target="_blank" rel="noopener">1803.04993</a>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Coulomb Hamiltonian / quadratic form {#coulomb-hamiltonian}

<p class="entry-definition">A Coulomb Hamiltonian combines kinetic energy with inverse-distance electrostatic interactions. A quadratic-form formulation studies its energy on a specified form domain before constructing an operator.</p>
<p class="entry-scope">Singular potentials make domains and relative bounds essential. Hydrogen energy formulas, many-electron stability and relativistic Dirac models are distinct claims, with distinct assumptions in the linked source tree.</p>

<p>Source: <code>PhysProof/Analysis/CoulombForm/Model.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Hadamard factorization {#hadamard-factorization}

<p class="entry-definition">Hadamard factorization expresses a nonzero entire function of finite order as its zero at the origin, a convergent canonical product over the other zeros with multiplicities, and an exponential of a polynomial. Growth controls the product genus and the polynomial degree.</p>
<p class="entry-scope">PhysProof’s Factorization.lean first constructs a zero-free entire quotient under an explicit inverse-zero summability hypothesis. Growth.lean then proves a polynomial-exponential factorization and degree bound from a global bound on log(1+‖f(z)‖), with nonnegative exponent, entire-function and nonzero hypotheses. These assumptions cannot be replaced by a merely formal product.</p>
<!--P:hadamard-factorization--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The zeros determine the vanishing factors, while a controlled zero-free factor supplies the remaining information. Convergence and growth ensure that this is an equality of functions, not just a list of roots.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Analysis/ComplexAnalysis/Hadamard/Factorization.lean</code>, <code>PhysProof/Analysis/ComplexAnalysis/Hadamard/Growth.lean</code>, <a href="https://people.math.harvard.edu/~ctm/home/text/class/harvard/213a/10/html/home/course/course.pdf" target="_blank" rel="noopener">course.pdf</a>.</p>


Source review needs renewal · source changed: PhysProof/Analysis/ComplexAnalysis/Hadamard/Factorization.lean

## Cook–Levin theorem {#cook-levin}

<p class="entry-definition">The Cook–Levin theorem says Boolean satisfiability is NP-complete: every polynomial-time-verifiable decision problem reduces to satisfiability by a polynomial-time transformation preserving its answer, and SAT is itself in NP. In the inspected PhysProof development, <code>originalNP_reduces</code> supplies an actual timed finite-alphabet machine reduction to a specified encoded CNF language. That result establishes its NP-hardness. Membership of that encoded language in NP, a conversion to 3-CNF, and P versus NP are separate claims.</p>
<p><a href="https://www.cs.toronto.edu/~sacook/homepage/1971.pdf" rel="noopener" target="_blank">Source: https://www.cs.toronto.edu/~sacook/homepage/1971.pdf</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/Complexity/CookLevin/Model.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/Complexity/CookLevin/Model.lean</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Foundations/Complexity/CookLevin/TimedTableau.lean" rel="noopener" target="_blank">Source: PhysProof/Foundations/Complexity/CookLevin/TimedTableau.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Boolean satisfiability (SAT) {#sat}

<p class="entry-definition">SAT asks whether a Boolean formula has an assignment of truth values making it true. A satisfying assignment is a certificate that can be checked by evaluating the formula.</p>
<p class="entry-scope">Finite-instance solver behavior and worst-case asymptotic complexity are different observations. Experiments on random 3-SAT do not settle P versus NP.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/RandomSAT.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/Complexity/RandomSAT.lean

## Conjunctive normal form (CNF) {#cnf}

<p class="entry-definition">A CNF formula is a conjunction of clauses, each a disjunction of literals; a literal is a Boolean variable or its negation. In 3-CNF each clause has at most three literals under a common convention.</p>
<p class="entry-scope">The exact clause-size and sampling conventions matter. Encodings that introduce auxiliary variables preserve satisfiability when their construction is proved correct; they need not preserve the set of assignments verbatim.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/CookLevin/CNFExpansion.lean</code></p>


Source review needs renewal · source changed: PhysProof/Foundations/Complexity/RandomSAT.lean

## Polynomial-time reduction {#polynomial-reduction}

<p class="entry-definition">A polynomial-time many-one reduction maps instances of one decision problem to another in polynomial time, with membership preserved in both directions.</p>
<p class="entry-scope">Such a reduction transfers an efficient solver for the target to the source. It does not by itself prove either problem hard; NP-hardness requires reductions from every problem in NP, typically by composition.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/CookLevin/Model.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## QMA (Quantum Merlin–Arthur) {#qma}

<p class="entry-definition">QMA is the quantum analogue of polynomial-time verification with a witness: a polynomial-size quantum certificate is checked by a polynomial-time quantum verifier with a bounded completeness–soundness gap.</p>
<p class="entry-scope">Acceptance probability, witness size, uniformity and the chosen circuit or machine model are part of the definition. The in-tree QMA modules state their encoding and verifier assumptions explicitly.</p>

<p>Source: <code>PhysProof/Foundations/Complexity/QMA.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Graph coloring / chromatic number {#graph-coloring}

<p class="entry-definition">A proper vertex coloring assigns colors so that adjacent vertices have different colors. For a finitely colorable graph, its chromatic number is the smallest number of colors in a proper coloring.</p>
<p class="entry-scope">For unit-distance plane coloring, vertices are points of the Euclidean plane and adjacency means distance exactly one. PhysProof’s ProperColoring requires this condition for every such pair. Its separate WeakMeasurableColoring uses an almost-everywhere measure condition and must not be silently substituted for proper coloring. Finite obstruction graphs supply lower bounds; a coloring of the whole plane supplies an upper bound.</p>
<!--P:graph-coloring--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Colors separate pairs connected by the specified adjacency rule. On the unit-distance graph, nearby points need not differ unless their distance is exactly one.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Combinatorics/PlaneColoring/Basic.lean</code>, <code>PhysProof/Combinatorics/MoserSpindle.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Moser spindle {#moser-spindle}

<p class="entry-definition">The Moser spindle is a seven-vertex, eleven-edge unit-distance graph with chromatic number four. It obstructs any three-coloring of the Euclidean plane in which points at distance one must have different colors.</p>
<p class="entry-scope">PhysProof supplies an explicit edge list, checks absence of a three-coloring and existence of a four-coloring, and proves that its specified plane coordinates give unit length to every listed edge. This finite witness gives a lower bound, not a coloring of the whole plane or its exact chromatic number.</p>
<!--P:moser-spindle--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two linked diamond-shaped pieces force incompatible color choices when only three colors are available. The contradiction concerns this finite configuration, so any plane coloring containing it needs more colors.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Combinatorics/MoserSpindle.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Horizontal lift {#horizontal-lift}

<p class="entry-definition">A horizontal lift of a base path is a path in the bundle’s total space that projects to it and whose velocity lies in the connection’s horizontal subspace. A chosen initial point specifies where the lift starts in its fiber.</p>
<p class="entry-scope">Existence and uniqueness require the stated regularity and domain conditions. PhysProof proves chart-level ODE results, including interval existence and uniqueness for bounded continuous linear fields. Its TrivConnectionData stores basePath and baseVel separately without a field asserting that one differentiates to the other; that link is additional when interpreting its ODE as the lift of an actual differentiable base path. This does not alone supply general principal-bundle patching.</p>
<!--P:horizontal-lift--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The connection specifies which motion counts as horizontal while following a route in the base. An algebraic candidate velocity is not yet a solved path with the required derivative.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean

## Parallel transport {#parallel-transport}

<p class="entry-definition">Parallel transport uses a connection to carry a vector or fiber element along a specified path by taking the endpoint of the appropriate horizontal lift.</p>
<p class="entry-scope">The result generally depends on the connection and path. PhysProof’s parallelTransportAlong works in its additive-group bundle setting and takes a named subdivision and chart sequence. Endpoint independence is proved for lifts over that same subdivision; the cited result does not establish independence across arbitrary chart choices or a general non-Abelian SU(N) transport theory.</p>
<!--P:parallel-transport--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A rule for maintaining direction along a route determines the endpoint. Choosing a different route can change that endpoint even if the starting and ending base points agree.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Geometry/FiberBundle/ParallelTransportAlong.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Holonomy {#holonomy}

<p class="entry-definition">Holonomy is the transformation obtained by parallel transport around a closed loop. For a fixed connection and base point, the transformations from suitable loops form the holonomy group.</p>
<p class="entry-scope">Curvature controls infinitesimal loop transport under appropriate regularity. PhysProof’s HolonomyIdentification.lean proves a quantitative leading-area expansion for rectangular loops with constant connection coefficients, including a remainder bound. It separately defines the general C1 identification statement; the constant-family theorem is not a proof of that assertion for every varying connection or a classification of holonomy groups.</p>
<!--P:holonomy--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Carry a direction around a loop and compare it on returning. A change can reveal curvature, but one measured loop does not determine all possible loop transformations.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PhysProof/Geometry/FiberBundle/HolonomyIdentification.lean</code>.</p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Direct comparison of the definition, prerequisites, example or analogy and visible scope with the sources enumerated in the per-entry evidence. Local source inspection and primary documentation review only; no new kernel replay or physical validation is claimed. Exact dependency revisions and inspected sections are recorded in the evidence.

## Validation omnibus {#validation-omnibus}

<p class="entry-definition">The validation omnibus is a generated Lean registry and aggregate that assembles registered consistency results with their declarations and provenance.</p>
<p class="entry-scope">Its conjunction proves the listed statements under their recorded dependencies. It does not derive all physics, certify every measurement source, or cover unregistered experiments. Coverage uses an explicit denominator that must be refreshed with the registry.</p>

<p>Source: <code>PhysProof/Validation/Omnibus.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/Omnibus.lean

## Source revision {#source-revision}

<p class="entry-definition">A source revision identifies a particular version of a repository, normally by its Git commit hash. It lets a reader locate the exact definitions, statements and scripts used for a claim.</p>
<p class="entry-scope">A commit hash does not identify uncommitted edits, ignored dependencies or external data by itself. A verification receipt records the additional inputs needed to reproduce the claimed check.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source review needs renewal · source changed: docs/REPRODUCIBILITY.md

## Verification receipt {#verification-receipt}

<p class="entry-definition">A verification receipt records the inputs, method and result of a check, including the source revision, relevant tool versions and hashes of generated artifacts where applicable.</p>
<p class="entry-scope">Source inspection, compilation, independent replay and public-byte readback are different evidence grades. A receipt should name which one actually ran; a timestamp or successful command alone is not a universal certificate.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source review needs renewal · source changed: docs/REPRODUCIBILITY.md

## Pauli matrices {#pauli-matrices}

<p class="entry-definition">The Pauli matrices X, Y and Z are three Hermitian two-by-two matrices whose squares are the identity. They represent qubit spin observables and, together with the identity, span all two-by-two complex matrices.</p>
<p class="entry-scope">Tensor products of Pauli matrices describe multi-qubit observables. Outcomes and correlation bounds also require a specified state and measurement arrangement.</p>

<p>Source: <code>PhysProof/Physics/Quantum/Pauli.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Tsirelson bound {#tsirelson-bound}

<p class="entry-definition">For the CHSH correlation expression with two binary measurements per party, quantum theory bounds its absolute expectation by 2√2; local hidden-variable models obey the smaller bound 2.</p>
<p class="entry-scope">The bound concerns this particular correlation scenario and its operator assumptions. It is not a universal ceiling for every Bell expression.</p>

<p>Source: <code>PhysProof/Physics/Quantum/PauliCHSH.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## GHZ state / Mermin inequality {#ghz}

<p class="entry-definition">A Greenberger–Horne–Zeilinger state coherently superposes all-zero and all-one states of several qubits. Multipartite Mermin inequalities compare correlations attainable by local models with those of specified quantum measurements.</p>
<p class="entry-scope">Normalization, number of parties and sign conventions determine the exact numerical bound. The associated validation modules encode experimental inputs separately from the algebraic quantum-state calculation.</p>

<p>Source: <code>PhysProof/Validation/QuantumInfo/MerminGHZTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/QuantumInfo/MerminGHZTest.lean

## Quantum teleportation {#quantum-teleportation}

<p class="entry-definition">Quantum teleportation transfers an unknown quantum state using shared entanglement, a local measurement, classical communication and a conditional correction at the receiver.</p>
<p class="entry-scope">It transfers the state without creating an additional perfect copy, and the classical message prevents faster-than-light communication. A fidelity benchmark must specify its input ensemble and comparison threshold.</p>

<p>Source: <code>PhysProof/Validation/QuantumInfo/TeleportationTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/QuantumInfo/TeleportationTest.lean

## Superdense coding {#superdense-coding}

<p class="entry-definition">Superdense coding uses a shared entangled pair to encode two classical bits into local operations on one qubit, which is then transmitted and jointly measured with the other half.</p>
<p class="entry-scope">The two-bit capacity includes the pre-shared entanglement resource. It does not mean an isolated qubit directly carries two independently readable classical bits without assistance.</p>

<p>Source: <code>PhysProof/Validation/QuantumInfo/SuperdenseCapacityTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/QuantumInfo/SuperdenseCapacityTest.lean

## Grover search {#grover-search}

<p class="entry-definition">Grover’s algorithm uses quantum amplitude amplification to find a marked item in an unstructured oracle search with quadratically fewer queries than classical exhaustive search in the standard model.</p>
<p class="entry-scope">The speedup is in oracle-query count under stated assumptions; it does not make all NP problems easy. The in-tree three-qubit circuit is a finite example, separate from a general complexity theorem.</p>

<p>Source: <code>PhysProof/Physics/Quantum/GroverThreeQubit.lean</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9

## Casimir effect {#casimir-effect}

<p class="entry-definition">The Casimir effect is a force associated with changes in quantum-field fluctuations caused by geometry and material boundaries. In an ideal parallel-plate vacuum model, its magnitude depends strongly on plate separation.</p>
<p class="entry-scope">Real comparisons require material response, geometry, temperature and experimental uncertainties. Encoding a measured force and checking an interval does not prove the full field-theoretic calculation.</p>

<p>Source: <code>PhysProof/Validation/CondensedMatter/CasimirQHETest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/CondensedMatter/CasimirQHETest.lean

## Josephson effect {#josephson-effect}

<p class="entry-definition">The Josephson effect is coherent current transfer across a weak link between superconductors. In the ideal conventional junction model, the phase difference obeys dφ/dt = 2eV/ℏ, relating a constant voltage to an oscillation frequency 2eV/h. PhysProof defines the linear phase φ(t)=φ₀+(2e/ℏ)Vt and proves its derivative and voltage rearrangement. This is a kinematic calculation under that supplied phase model; it does not derive the junction’s microscopic dynamics or experimentally establish its voltage–frequency accuracy.</p>
<p><a href="https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=31547" rel="noopener" target="_blank">Source: https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=31547</a></p>
<p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/CondensedMatter/JosephsonRelation.lean" rel="noopener" target="_blank">Source: PhysProof/Physics/CondensedMatter/JosephsonRelation.lean</a></p>

Source reviewed 2026-10-11 at revision 1b243a5077a9

## Superconductivity {#superconductivity}

<p class="entry-definition">Superconductivity is a phase characterized by electrical transport without DC resistance and magnetic-field expulsion under appropriate conditions. Conventional superconductors are commonly modeled through paired electrons and a coherent condensate.</p>
<p class="entry-scope">Critical temperature, field and current depend on the material. A simple gap or transition-temperature benchmark does not by itself establish a general microscopic theory of superconductivity.</p>

<p>Source: <code>PhysProof/Validation/CondensedMatter/SuperconductorTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/CondensedMatter/SuperconductorTest.lean

## Quantum Hall effect {#quantum-hall-effect}

<p class="entry-definition">The quantum Hall effect exhibits plateaus of transverse conductance in two-dimensional electronic systems. Integer and fractional plateaus involve different physics, with conductance expressed in units of e²/h.</p>
<p class="entry-scope">The plateau index, sample conditions and uncertainty are part of a benchmark. A recorded rational value does not alone prove topological quantization or the many-body mechanism of fractional states.</p>

<p>Source: <code>PhysProof/Validation/CondensedMatter/CasimirQHETest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/CondensedMatter/CasimirQHETest.lean

## Neutrino oscillation {#neutrino-oscillation}

<p class="entry-definition">Neutrino oscillation is the change in detected flavor arising from interference between neutrino mass eigenstates. Probabilities depend on mixing parameters, mass-squared differences, distance and energy.</p>
<p class="entry-scope">Oscillation measurements constrain mass differences and mixing; they do not by themselves determine the absolute neutrino mass scale. PhysProof’s benchmarks encode specified measured ranges.</p>

<p>Source: <code>PhysProof/Validation/ParticlePhysics/NeutrinoTest.lean</code></p>


Source review needs renewal · source changed: PhysProof/Validation/ParticlePhysics/NeutrinoTest.lean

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


Source reviewed 2026-10-11 at revision 1b243a5077a9 · Widths and endpoint margins drive a heuristic with explicit exceptional classes; wide containment is not predictive derivation.

## Lean declaration {#declaration}

<p class="entry-definition">A Lean declaration introduces a named constant into the environment, such as a definition, theorem, inductive type or axiom. Its type and, when present, value determine its formal role.</p>
<p class="entry-scope">Source-line counts, declaration counts and tracked proof-obligation closures count different objects. A theorem’s name alone does not state its assumptions or establish its scientific interpretation.</p>

<p>Source: <code>AGENTS.md</code></p>


Source reviewed 2026-10-11 at revision 1b243a5077a9 · The declaration datatype distinguishes axioms, definitions, theorems and inductives and exposes types/values; counts and names do not establish scientific interpretation.

## Inhabitation-only proof {#inhabitation-only}

<p class="entry-definition">An inhabitation-only audit finding identifies a purported substantive closure whose witness merely inhabits a permissive type while leaving the intended mathematical or physical content unestablished.</p>
<p class="entry-scope">An existence proof can be mathematically meaningful. The concern is a mismatch between the intended claim and a type admitting a cheap or degenerate witness; review the specific statement and audit evidence.</p>

<p>Source: <code>scripts/classify-proof-kind.py</code></p>


Source review needs renewal · source changed: scripts/classify-proof-kind.py

## Warrant-empty proof {#warrant-empty}

<p class="entry-definition">A warrant-empty finding records that a purported result depends on a refuted or inconsistent warrant, so its accepted proof term does not supply the intended evidential support.</p>
<p class="entry-scope">This is an honesty classification, distinct from an open proof or a merely assumed but unrefuted axiom. The named dependency and contradiction evidence determine the finding.</p>

<p>Source: <code>scripts/classify-proof-kind.py</code></p>


Source review needs renewal · source changed: scripts/classify-proof-kind.py

## Source inspection {#source-inspection}

<p class="entry-definition">Source inspection means reading declarations, implementations and recorded evidence to determine what they say and how they are connected. It is a useful but limited verification step.</p>
<p class="entry-scope">Reading a proof body or counting tokens does not establish that the current tree compiles, that all transitive dependencies are clean, or that the public site serves the inspected bytes.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source review needs renewal · source changed: docs/REPRODUCIBILITY.md

## Kernel replay {#kernel-replay}

<p class="entry-definition">Kernel replay rechecks exported or compiled declarations with a specified checker against the required environment. An independent checker can provide evidence beyond the original build.</p>
<p class="entry-scope">The receipt must identify source, inputs, toolchain, axioms and outcome. A build-cache timestamp or a historical successful run is not a replay receipt for the current checkout.</p>

<p>Source: <code>docs/REPRODUCIBILITY.md</code></p>


Source review needs renewal · source changed: docs/REPRODUCIBILITY.md

## Yang–Mills theory {#yang-mills}

<p class="entry-definition">Yang–Mills theory is a gauge theory of a connection with curvature F and an action quadratic in F. Nonabelian gauge symmetry makes the field interact with itself.</p>
<p class="entry-scope">The four-dimensional quantum existence and mass-gap problem is distinct from classical field equations, perturbative calculations and exact two-dimensional models. PhysProof records each construction and its remaining assumptions separately.</p>

<p>Source: <code>docs/YANG-MILLS-CONSTRUCTION.md</code> · <a href="https://www.claymath.org/millennium/yang-mills-the-maths-gap/" target="_blank" rel="noopener">Clay problem statement</a></p>
<p class="entry-references"><a href="https://www.claymath.org/millennium/yang-mills-the-maths-gap/" target="_blank" rel="noopener">Primary reference 1</a></p>


Source review needs renewal · source changed: docs/YANG-MILLS-CONSTRUCTION.md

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


Source review needs renewal · source changed: docs/SESSION-CONTINUITY.md

## Session capsule {#session-capsule}

<p class="entry-definition">A session capsule is a short, separately authored account of a session or investigation, stating its outcome, changes, uncertainty, next decision and evidence links.</p>
<p class="entry-scope">The capsule supplies the concise opening independently of the full journal. It does not replace the journal, heartbeat or verification. Missing historical capsules stay labeled legacy, and conflicting authored accounts remain visible for review.</p>
<!--P:session-capsule--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="18" width="22" height="44" rx="3"/><path d="M16 28H26M16 36H26M16 44H26M34 40H48M42 34L48 40L42 46"/><circle cx="60" cy="40" r="11"/></svg></div><p class="plain-text">A research abstract helps a reader decide which detailed record to open. It summarizes the evidence rather than replacing the experiment or the full report.</p></div></details><!--/P-->
<p>Source: <code>docs/SESSION-CONTINUITY.md</code></p>


Source review needs renewal · source changed: docs/SESSION-CONTINUITY.md

## Provenance {#provenance}

<p class="entry-definition">Provenance records where a claim or artifact came from and which people or processes, inputs and transformations produced it.</p>
<p class="entry-scope">For PhysProof, useful provenance includes author and session identity, source revision, input hashes, tool versions and links to the actual evidence. A complete history makes a claim traceable; it does not establish that the claim is scientifically correct.</p>
<!--P:provenance--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="18" width="22" height="44" rx="3"/><path d="M16 28H26M16 36H26M16 44H26M34 40H48M42 34L48 40L42 46"/><circle cx="60" cy="40" r="11"/></svg></div><p class="plain-text">A labeled sample carries its collection location and handling history. Those labels let a later investigator trace the sample, but do not determine the experiment’s result.</p></div></details><!--/P-->
<p>Source: <code>docs/SESSION-CONTINUITY.md</code> · <code>docs/REPRODUCIBILITY.md</code></p>


Source review needs renewal · source changed: docs/SESSION-CONTINUITY.md; source changed: docs/REPRODUCIBILITY.md

## Citation {#citation}

<p class="entry-definition">A citation is an identifiable reference to a source offered as support, context or attribution for a statement.</p>
<p class="entry-scope">The cited passage must support the particular claim and its scope. A valid URL, existing repository path or mechanically accepted evidence field is not proof that the source was read or that it establishes the claim. PhysProof’s reading contract requires the relevant source itself, not a self-authored reading flag.</p>
<!--P:citation--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="18" width="22" height="44" rx="3"/><path d="M16 28H26M16 36H26M16 44H26M34 40H48M42 34L48 40L42 46"/><circle cx="60" cy="40" r="11"/></svg></div><p class="plain-text">A citation is a direction to a shelf and page where the reader can inspect the evidence. A correct address alone does not guarantee that the page says what the writer claims.</p></div></details><!--/P-->
<p>Source: <code>docs/SESSION-CONTINUITY.md</code> · <code>docs/DOCUMENTATION-CONTRACT.md</code></p>


Source review needs renewal · source changed: docs/SESSION-CONTINUITY.md

## Reproducibility {#reproducibility}

<p class="entry-definition">Reproducibility is the ability to repeat a stated check using identified inputs and a sufficiently specified procedure, then compare the resulting evidence.</p>
<p class="entry-scope">PhysProof’s checkout procedure identifies the exact commit, dependencies, tools, commands and generated changes. Cache reuse, a clean public bootstrap, independent kernel replay and public-byte verification remain separate claims. A local success does not certify a remote run or scientific replication.</p>
<!--P:reproducibility--><details><summary>Intuition and limits</summary><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="18" width="22" height="44" rx="3"/><path d="M16 28H26M16 36H26M16 44H26M34 40H48M42 34L48 40L42 46"/><circle cx="60" cy="40" r="11"/></svg></div><p class="plain-text">A recipe with weighed ingredients and recorded oven settings helps another cook repeat a preparation. Matching those instructions and outputs does not independently establish the recipe’s nutritional claims.</p></div></details><!--/P-->
<p>Source: <code>docs/REPRODUCIBILITY.md</code> · <code>docs/DOCUMENTATION-CONTRACT.md</code></p>


Source review needs renewal · source changed: docs/REPRODUCIBILITY.md

## Entanglement area law {#entanglement-area-law}

<p class="entry-definition">An entanglement area law bounds the reduced-state entropy of a region by a constant times the size of its boundary, with a constant uniform over the regions or system sizes covered by the statement. For a pure global state this entropy quantifies entanglement across the cut.</p>
<p class="entry-scope">PhysProof’s bounded-use circuit theorem establishes such a bound for its circuit-prepared product inputs. The separate claim from a gapped local Hamiltonian alone remains open in <code>uniform_area_law_unconditional</code>. An entropy area law alone does not guarantee efficient classical representation or simulation in higher dimensions. It is distinct from an area law for Wilson-loop expectation values.</p>
<!--P:entanglement-area-law--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Count the interfaces around a region rather than every site inside it. The bound limits the entropy that can cross this boundary under specified assumptions; it does not identify a material’s ground state or supply an efficient simulation algorithm.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Targets/GridAreaLaw.lean</code>, <code>PhysProof/Targets/GridCircuitBoundary.lean</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/abs/0808.3773" target="_blank" rel="noopener">Area-law review</a> · <a href="https://arxiv.org/abs/1411.2995" target="_blank" rel="noopener">Limits of efficient area-law descriptions</a></p>


Source review needs renewal · source changed: PhysProof/Targets/GridAreaLaw.lean; source changed: PhysProof/Targets/GridCircuitBoundary.lean

## Circuit boundary entropy budget {#circuit-boundary-budget}

<p class="entry-definition">A circuit boundary entropy budget limits the entanglement generated across a chosen cut by a specified sequence of local unitary gates. In PhysProof’s square-grid model, a pure computational-basis product input and local dimension $q$ give $S(A) \le 2N_{\mathrm{cross}}\ln q$, where $N_{\mathrm{cross}}$ counts uses of nearest-neighbor gates crossing the cut.</p>
<p class="entry-scope">If each edge is used at most $D$ times, the theorem gives $S(A) \le 2D\ln(q)|\partial A|$. Here $D$ is a per-edge use bound, not an assumed parallel circuit depth. The entropy uses natural logarithms; division by $\ln 2$ converts nats to bits. This is an upper bound on the actual prepared state, not an expected entropy, a saturation claim, or a derivation of preparation from a spectral gap.</p>
<!--P:circuit-boundary-budget--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A gate acting only inside one side of a cut cannot create entanglement between the two sides. Count the gates that join the sides and add their proved allowances. A one-bit Bell pair shows nonzero entanglement without attaining the two-bit allowance per crossing qubit gate.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Targets/GridCircuitBoundary.lean</code>, <code>PhysProof/Physics/Quantum/GridEdgeCircuit.lean</code>, <code>PhysProof/Physics/Quantum/GridBellGate.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/GridEdgeCircuit.lean; source changed: PhysProof/Targets/GridCircuitBoundary.lean

## Quantum product state {#quantum-product-state}

<p class="entry-definition">A quantum product state has the form $\rho_A \otimes \rho_B$ across a specified split. A pure product vector factors as $|\psi_A\rangle \otimes |\psi_B\rangle$ and has zero entanglement entropy across that split. PhysProof’s circuit theorem starts with a computational-basis product vector, with one basis label chosen at each grid site.</p>
<p class="entry-scope">A general separable mixed state can be a mixture of product states without itself being a single product. The zero reduced-entropy statement requires a pure product input: mixed product states may have nonzero local entropy. Establishing the preparation premise for a laboratory device is separate from proving the circuit bound.</p>
<!--P:quantum-product-state--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Initially, each site is specified separately and there is no cross-cut entanglement to count. The circuit then supplies the interactions that can create it. This does not claim that every unentangled or noisy input is covered by the same initial-state theorem.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Physics/Quantum/GridProductGround.lean</code>, <code>PhysProof/Physics/Quantum/GridEdgeCircuit.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/GridEdgeCircuit.lean; source changed: PhysProof/Physics/Quantum/GridProductGround.lean

## Dirichlet modes and ideal confinement {#dirichlet-mode}

<p class="entry-definition">A Dirichlet boundary condition prescribes a field’s value at a boundary; homogeneous Dirichlet conditions set it to zero. In the one-dimensional Helmholtz problem $f\prime\prime=-k^2f$ with $L>0$, a nonzero twice continuously differentiable profile vanishing at both endpoints has $kL=n\pi$ for a nonzero integer $n$, hence $|k|\ge\pi/L$.</p>
<p class="entry-scope">The current Lean theorem states the differential equation for a function on all real numbers and imposes the two walls at $0$ and $L$. Its bound is on wavenumber, not directly on energy or frequency. Those predictions need a dispersion relation and physical parameters. Finite barriers, losses, disorder and different boundary conditions require a changed model.</p>
<!--P:dirichlet-mode--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two fixed ends allow standing profiles that fit an integer number of half-waves between them. This constrains the spatial wave pattern. A frequency or energy scale follows only after specifying how that pattern evolves in the physical system.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Physics/Quantum/DirichletBox.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/DirichletBox.lean

## Uncertainty multiplier and interval certificate {#uncertainty-multiplier}

<p class="entry-definition">An uncertainty multiplier $k\ge0$ rescales an encoded uncertainty $u$ around a recorded value $v$, producing the interval $[v-ku,v+ku]$. A common multiplier applies the same dimensionless scale to every record while preserving each record’s own value and uncertainty.</p>
<p class="entry-scope">For the ten-record CHSH corpus at the reviewed revision, all scaled intervals lie in $(2,2\sqrt2]$ exactly when $0\le k<35/18$; Hensen 2016 reaches the lower boundary at equality. This threshold depends on those records and endpoint conventions. It is deterministic interval arithmetic, not a p-value, a confidence level, independence of experiments, or a guarantee that a true value lies inside an interval.</p>
<!--P:uncertainty-multiplier--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Expand all error bars together until the first one touches the prohibited edge. That first contact gives this collection’s sharp scaling threshold. It does not reproduce the experiments’ statistical analyses, and changing the records requires recomputing the threshold.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Validation/QuantumInfo/CHSHPrediction.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Validation/QuantumInfo/CHSHPrediction.lean

## Quantum survival probability {#survival-probability}

<p class="entry-definition">For a normalized pure initial state $|\psi\rangle$ evolving unitarily as $U(t)|\psi\rangle$, the survival probability is $P(t)=|\langle\psi|U(t)|\psi\rangle|^2$: the probability that a test of the initial-state projector succeeds at time $t$. Orthogonalization occurs when this overlap vanishes.</p>
<p class="entry-scope">For its bounded, self-adjoint, time-independent Hamiltonian model, PhysProof proves $P(t)\ge\cos^2(\Delta E\,t)$ when $t\ge0$ and $\Delta E\,t\le\pi/2$, using $\hbar=1$. With physical units the angle is $\Delta E\,t/\hbar$. This unitary survival bound is not a decoherence time, a device lifetime, or a noise threshold; open or driven systems need additional assumptions and a suitable theorem.</p>
<!--P:survival-probability--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The initial state supplies a reference direction. Survival probability measures the squared overlap with that reference after evolution; it need not decrease monotonically. A speed limit restricts how quickly the state can first become orthogonal to the reference.</p></div></details><!--/P-->
<p>Source: <code>PhysProof/Physics/Quantum/HilbertSpaceQM.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/HilbertSpaceQM.lean

## Reduced mass {#reduced-mass}

<p class="entry-definition">The reduced mass of two bodies is $\mu=m_1m_2/(m_1+m_2)$. It appears when separating their nonrelativistic kinetic energy into center-of-mass and relative motion. For hydrogen, with $\rho=m_p/m_e$, the reduced mass in electron-mass units is $\mu/m_e=\rho/(1+\rho)$.</p>
<p class="entry-scope">The reviewed hydrogen model uses this dimensionless ratio as <code>reducedMass</code>. A common reduced-mass energy scale cancels from a ratio of two transitions; state-dependent finite-mass corrections need not cancel. Replacing the electron mass by its reduced mass does not supply all relativistic recoil, radiative or nuclear-size effects.</p>
<!--P:reduced-mass--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Both particles can move, so relative motion has a different effective inertia from an electron moving around a perfectly fixed nucleus. This is a two-body kinematic reduction; it does not make all corrections equivalent to one adjustable scale.</p></div></details><!--/P-->
<p>Reviewed implementation at revision <code>cf254fef2d22</code>: <code>CoulombFiniteMass.reducedMass</code>, <code>CoulombFiniteMass.quadraticEnergy_eq_binding</code>. Source inspection and file hashes are recorded in <code>META/s936-glossary-audit/hydrogen-source-review.json</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1" target="_blank" rel="noopener">CODATA mass terms and separate recoil contributions</a></p>


Source review needs renewal · source changed: PhysProof/Validation/ParticlePhysics/HydrogenRecoilEnclosure.lean; source changed: PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean

## Finite-mass correction in hydrogen {#finite-mass-correction}

<p class="entry-definition">A finite-mass correction changes the infinite-nuclear-mass approximation to account for a nucleus with finite inertia. The reviewed hydrogen implementation retains the displayed mass terms of CODATA Eq. 30: a common reduced-mass contribution, a quadratic energy term and an angular term.</p>
<p class="entry-scope">The supplied finite-mass law is an additional physical model, not a derivation of the full two-body spectrum from the one-body radial equations. Its algebraic connection to the derived one-body energy is proved in the reviewed source. The displayed truncation and later recoil, radiative and nuclear-size contributions are distinct; the arithmetic enclosure does not bound all omitted physics. Its sign theorem applies to the stated model and coupling assumptions.</p>
<!--P:finite-mass-correction--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Changing the nuclear mass can shift different levels by different amounts. A common rescaling can be calibrated away, while a level-dependent correction can still change a transition ratio. Proving that change for retained terms does not make the truncated formula complete.</p></div></details><!--/P-->
<p>Reviewed implementation at revision <code>cf254fef2d22</code>: <code>CoulombFiniteMass.quadraticEnergy</code>, <code>CoulombFiniteMass.angularShift</code>, <code>CoulombFiniteMass.transitionRatio_lt_dirac</code>. Source inspection and file hashes are recorded in <code>META/s936-glossary-audit/hydrogen-source-review.json</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1" target="_blank" rel="noopener">CODATA mass terms and separate recoil contributions</a></p>


Source review needs renewal · source changed: PhysProof/Validation/ParticlePhysics/HydrogenRecoilEnclosure.lean; source changed: PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean

## Fine-structure centroid {#fine-structure-centroid}

<p class="entry-definition">A fine-structure centroid is a specified weighted average of the energies or transition frequencies of resolved fine-structure components. For the reviewed hydrogen 6P comparison, the convention is $(E_{6P_{1/2}}+2E_{6P_{3/2}})/3$. The weights and any prior hyperfine corrections are part of the observable’s definition.</p>
<p class="entry-scope">For this 1:2 average, the displayed angular mass term cancels because its angular factors are $1$ and $-1/2$. This exact cancellation does not eliminate every recoil, radiative, spin-dependent or hyperfine contribution. Apply nonlinear corrections to each level before averaging: the average of squared bindings need not equal the square of their average.</p>
<!--P:fine-structure-centroid--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The centroid combines specified spectral components with specified weights. One contribution may balance to zero under those weights while another survives. It is not interchangeable with an arbitrary spectral line or an unweighted average.</p></div></details><!--/P-->
<p>Reviewed implementation at revision <code>cf254fef2d22</code>: <code>CoulombFiniteMass.angular_centroid_cancels</code>, <code>CoulombFiniteMass.transition26</code>. Source inspection and file hashes are recorded in <code>META/s936-glossary-audit/hydrogen-source-review.json</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1" target="_blank" rel="noopener">CODATA mass terms and separate recoil contributions</a></p>


Source review needs renewal · source changed: PhysProof/Validation/ParticlePhysics/HydrogenRecoilEnclosure.lean; source changed: PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean

## Omitted correction budget {#omitted-correction-budget}

<p class="entry-definition">An omitted correction budget is a necessary constraint on contributions left out of a model, inferred by comparing the model with stated observations. If two transitions have a common scale and omitted corrections $\delta_{12}$ and $\delta_{26}$, eliminating that scale leaves the combination $\delta_{26}-R\delta_{12}$, where $R$ is the retained model’s transition ratio.</p>
<p class="entry-scope">For the reviewed hydrogen model and explicit input intervals, <code>hydrogen_omitted_terms_must_meet_budget</code> requires that combination to lie in [1.067167, 1.067171] GHz. This does not separately predict either correction, identify an isolated Lamb shift, or prove a physical bound on the full truncation remainder. The width encloses input and numerical variation, not a statistical confidence level. The comparison reuses existing records and retains a positive first-transition fit.</p>
<!--P:omitted-correction-budget--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two observations leave a discrepancy after their shared scale has been eliminated. Any successful completion of the model must account for that discrepancy in the specified combination. The requirement tells a future derivation what it must achieve; it does not supply the missing derivation.</p></div></details><!--/P-->
<p>Reviewed implementation at revision <code>cf254fef2d22</code>: <code>hydrogen_finite_mass_remainder_required</code>, <code>hydrogen_omitted_terms_must_meet_budget</code>, <code>hydrogen_finite_mass_first_line_fittable</code>. Source inspection and file hashes are recorded in <code>META/s936-glossary-audit/hydrogen-source-review.json</code>.</p>
<p class="entry-references"><a href="https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1" target="_blank" rel="noopener">CODATA mass terms and separate recoil contributions</a></p>


Source review needs renewal · source changed: PhysProof/Validation/ParticlePhysics/HydrogenRecoilEnclosure.lean; source changed: PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean

## Wilson plaquette and plaquette action {#wilson-plaquette}

<p class="entry-definition">A plaquette is an elementary closed loop around one lattice square. Its holonomy $U_p$ is the ordered product of link variables, using inverses for reversed links. For $SU(N)$ with $N\geq1$, the normalized Wilson plaquette action is $s_p(U)=1-\operatorname{Re}\operatorname{tr}(U_p)/N$. The Wilson action sums these contributions over the chosen plaquettes; unitarity gives $0\leq s_p\leq2$.</p>
<p class="entry-scope">The reviewed source proves the trace bounds and factorization of the finite Gibbs weight. Plaquettes sharing links are generally dependent: factorizing the weight does not factorize the probability measure. A general oriented edge four-tuple need not be a closed lattice loop; <code>WilsonPlaquetteGraph</code> supplies genuine torus plaquettes and proves the closed-loop correspondence. The formal zero-matrix-size case uses totalized division and is not a physical $SU(0)$ gauge model. These results do not supply an infinite-volume limit, correlation decay or a mass gap.</p>
<!--P:wilson-plaquette--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Multiply the link transformations around a square and compare the result with doing nothing. The trace yields a local action contribution. Neighboring squares reuse links, so local contributions cannot automatically be treated as independent random variables.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteBounds.lean</code>; <code>PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean</code>; <code>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteGraph.lean</code>. Declarations: <code>plaqHolonomy</code>, <code>plaqAction_eq_trace</code>, <code>plaqAction_nonneg</code>, <code>plaqAction_le_two</code>, <code>plaqAction_N_zero</code>, <code>exp_neg_wilsonGibbsAction_eq_prod</code>, <code>plaqTuple_isClosed</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean; source changed: PhysProof/Physics/QFT/Constructive/WilsonPlaquetteGraph.lean

## Gibbs measure and Gibbs weight {#gibbs-measure}

<p class="entry-definition">A finite-volume Gibbs measure weights configurations $U$ by $e^{-\beta S(U)}$ relative to a base measure $\mu$, then normalizes: $d\nu=Z^{-1}e^{-\beta S}d\mu$, where the <a href="#partition-function">partition function</a> is $Z=\int e^{-\beta S}\,d\mu$ and must satisfy $0&lt;Z&lt;\infty$. In the Wilson construction, the base is product Haar probability on finitely many $SU(N)$ links and $S$ is the Wilson action.</p>
<p class="entry-scope">The reviewed construction proves integrability, positivity of $Z$ and total mass one using a continuous action on a compact configuration space with a probability base measure. It permits any real $\beta$ mathematically; the separate activation estimates assume $\beta\geq0$. Here $\beta$ is the parameter multiplying the normalized lattice action; its physical interpretation depends on conventions. Finite-volume normalization establishes neither a thermodynamic or continuum limit nor uniqueness, clustering or a mass gap in such a limit.</p>
<!--P:gibbs-measure--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Start with a reference distribution over configurations, change their weights using the action, and divide by the total weight. This creates a probability distribution once that total is finite and nonzero; it does not show how correlations behave as the lattice grows.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean</code>; <code>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteBounds.lean</code>. Declarations: <code>partitionZ</code>, <code>gibbsDensity_integrable</code>, <code>partitionZ_pos</code>, <code>gibbsMeasure</code>, <code>gibbsMeasure_isProbability</code>, <code>wilsonGibbs_isProbability</code>, <code>activationProbability_plaqAction_le_uniform</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean

## Plaquette adjacency graph on a periodic lattice {#plaquette-adjacency-graph}

<p class="entry-definition">On the periodic $d$-dimensional lattice of side $L\geq1$, sites have coordinates in $(\mathbb Z/L\mathbb Z)^d$. A plaquette is a site together with a coordinate plane $\mu&lt;\nu$. The plaquette adjacency graph joins distinct plaquettes when they share a link. The reviewed construction counts $L^d\binom d2$ plaquettes and bounds the number through any link by $2(d-1)$. For $d\geq2$, each plaquette has at most $4[2(d-1)-1]$ neighbors, uniformly in $L$.</p>
<p class="entry-scope">The degree bound is 20 in four dimensions and is attained on the reviewed side-three example. Small periodic lattices can identify candidate links or plaquettes, so the statements are upper bounds rather than a universal exact degree formula. The graph records shared-link dependence, not probabilistic independence. Combining its degree with a scalar activation bound is only a smallness estimate; it does not construct a joint activation measure, prove domination or establish correlation decay or a mass gap.</p>
<!--P:plaquette-adjacency-graph--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Make each square a graph vertex and connect two vertices when the squares use a common link. Counting how many squares can touch a link limits the graph’s degree even as the periodic lattice becomes larger. Further probabilistic arguments are needed to turn this count into a decay theorem.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteGraph.lean</code>. Declarations: <code>TorusPlaq</code>, <code>plaqGraph</code>, <code>card_torusPlaquettes_eq</code>, <code>card_plaqsThrough_le</code>, <code>degree_le</code>, <code>degree_four_three</code>, <code>degree_weight_lt_one_of_lt</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/WilsonPlaquetteGraph.lean

## Edge isoperimetric inequality on the open grid {#edge-isoperimetric-inequality}

<p class="entry-definition">An edge isoperimetric inequality relates a region’s size to the number of graph edges crossing from it to its complement. For a region $A$ in the open $L\times L$ square grid, PhysProof proves $2\min(|A|,|A^c|)\leq b(A)^2$, where $b(A)$ counts nearest-neighbor crossing edges once. Combining this with finite-dimensional entropy bounds gives $S(A)\leq(\log q/2)b(A)^2$ for every normalized pure grid state with local dimension $q$.</p>
<p class="entry-scope">The constant is uniform in lattice size, but the entropy bound is quadratic in the boundary. It uses no Hamiltonian, ground-state or gap assumption and does not prove the open linear <a href="#entanglement-area-law">entanglement area-law</a> target. The region’s complement is taken within the finite open grid; edges to a hypothetical exterior are not counted. The nontrivial quantum interpretation has $q\geq2$; $q=1$ has zero entropy, and a normalized state is an explicit hypothesis.</p>
<!--P:edge-isoperimetric-inequality--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">If both a region and its complement contain many sites, enough crossing edges are needed to separate them. This geometric estimate limits the entropy by the square of the boundary. A linear entropy bound for a restricted class of states requires additional mathematics.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Targets/GridIsoperimetry.lean</code>; <code>PhysProof/Targets/GridCircuitBoundary.lean</code>; <code>PhysProof/Physics/Quantum/GridEntropy.lean</code>. Declarations: <code>two_mul_min_card_le_crossing_sq</code>, <code>two_mul_min_card_le_boundary_sq</code>, <code>vonNeumannEntropy_le_half_log_boundary_sq</code>, <code>isoperimetry_equality_two_by_two</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/Quantum/GridEntropy.lean; source changed: PhysProof/Targets/GridCircuitBoundary.lean; source changed: PhysProof/Targets/GridIsoperimetry.lean

## Living network of mathematical results {#living-network}

<p class="entry-definition">A living network of mathematical results records which results are present and which premises each one requires. In PhysProof’s model, a result is supported when it is present and all its premises are supported, using the least inductively generated support predicate. Adding results preserves existing support. Removing a result withdraws support from exactly the previously supported results whose dependency chains reach it, including the removed result itself.</p>
<p class="entry-scope">These properties depend on one fixed premise set per result, with no alternative derivations, conflicts or negative information. A dependency cycle supplies no support in this model, even if other premises are grounded. A real result with an independent proof can survive removal of a premise used by another proof. Support here means derivability under the recorded dependency rule; it does not validate a statement’s meaning or truth, or replace an audit of actual Lean dependencies.</p>
<!--P:living-network--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Think of a sheet of formulas, each with one fixed list of inputs. Removing an input breaks exactly its dependent formulas. The model does not give a cell a second formula that could rescue it, and it does not check whether the formulas describe the intended mathematics.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Foundations/ProofEconomy/LivingNetwork.lean</code>. Declarations: <code>Supported</code>, <code>Supported.mono</code>, <code>supported_diff_iff</code>, <code>retraction_iff</code>, <code>no_circular_support</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/ProofEconomy/LivingNetwork.lean

## Proof-length frontier and proof budget {#proof-length-frontier}

<p class="entry-definition">A proof-length budget $k$ allows proof strings with at most $k$ symbols in a fixed proof system. Its reach is the statements with such a proof; its proof-length frontier consists of provable statements beyond that budget. Over a finite alphabet, only finitely many strings fit any fixed budget. Thus, if infinitely many distinct statements are provable, infinitely many remain beyond every finite budget, and some larger budget always reaches a new statement.</p>
<p class="entry-scope">This is a counting theorem about the chosen encoding, not a measurement of research difficulty, value or AI capability. Longer shortest proofs may merely accompany longer statements. Increasing the budget enlarges the reach and shrinks the frontier; the reach need not grow at every step. An unbounded budget schedule reaches each provable statement at some time in this abstract model, but unbounded future budgets are a hypothesis, and no effective proof-search procedure or time bound is supplied. The finite-alphabet assumption is essential to the counting direction.</p>
<!--P:proof-length-frontier--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">There are only finitely many messages of bounded length over a finite alphabet. If the system has infinitely many distinct outputs, some require longer messages. This observation does not say whether those outputs are interesting or difficult relative to their own size.</p></div></details><!--/P-->
<p>Reviewed source: <code>PhysProof/Foundations/ProofEconomy/Frontier.lean</code>. Declarations: <code>Provable</code>, <code>ProvableWithin</code>, <code>reach_mono</code>, <code>frontier_antitone</code>, <code>provableWithin_finite</code>, <code>frontier_infinite</code>, <code>difficulty_unbounded_iff_infinite</code>, <code>schedule_eventually_reaches</code>, <code>natConcl_infinite_not_unbounded</code>, <code>echo_provableWithin_iff</code>.</p>


Source review needs renewal · source changed: PhysProof/Foundations/ProofEconomy/Frontier.lean

## Project integrator {#coordination-integrator}

<p class="entry-definition">The project integrator is the explicitly assigned seat responsible for combining reviewed worker submissions, maintaining the canonical checkout and shared records, and publishing the verified main branch.</p>
<p class="entry-scope">Under the 2026-10-11 seat policy, the active autonomous loop holds this role; while it is stopped, the Claude thread assigned in the project thread holds it. Restarting the loop returns the role to the loop. A worker’s task authorization does not by itself transfer this role. A running process or a role environment variable is not proof of assignment. Integration, successful checks, branch publication and public readback are distinct outcomes.</p>
<!--P:coordination-integrator--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">An editor can assemble independently reviewed chapters into one edition. Accepting a chapter does not certify that the printed edition is correct; assembly and final verification still matter.</p></div></details><!--/P-->
<p>Sources: <code>docs/COORDINATION.md</code> and <code>scripts/coordination.py</code>.</p>

Source review needs renewal · source changed: docs/COORDINATION.md; source changed: scripts/coordination.py

## Path claim {#path-claim}

<p class="entry-definition">A path claim reserves specified repository files or directories for one task owner and worktree in the shared coordination registry. Overlapping scopes are rejected, including reservations whose heartbeat has expired.</p>
<p class="entry-scope">This is cooperative coordination among worktrees sharing one Git common directory. Its token fences registry updates, not arbitrary file writes. It is not a lock across separate clones or machines, and expiration grants no takeover or deletion permission.</p>
<!--P:path-claim--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A sign-out ledger identifies who is working on a shared drawing. An overdue entry prompts contact with the owner; it does not mean the drawing may be discarded.</p></div></details><!--/P-->
<p>Sources: <code>docs/COORDINATION.md</code> and <code>scripts/coordination.py</code>.</p>

Source review needs renewal · source changed: docs/COORDINATION.md; source changed: scripts/coordination.py

## Verified worktree handoff {#verified-handoff}

<p class="entry-definition">A verified worktree handoff transfers an owned task to another prepared worktree at the exact committed source tip, with the remaining work and evidence recorded. The project requires that source tip to be reachable on the origin remote before transfer.</p>
<p class="entry-scope">The registry checks local remote-tracking references, clean owned scopes and matching source/destination commits, then rotates the owner token. A fresh remote check is separate. This transfers ownership; it does not establish recipient acknowledgement, mathematical correctness, a main-branch merge or deployment.</p>
<!--P:verified-handoff--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Passing a labeled laboratory notebook preserves which experiment and unfinished step the next researcher receives. The transfer itself neither repeats the experiment nor confirms the result.</p></div></details><!--/P-->
<p>Sources: <code>docs/COORDINATION.md</code> and <code>scripts/coordination.py</code>.</p>

Source review needs renewal · source changed: docs/COORDINATION.md; source changed: scripts/coordination.py

## Plain-language gloss (PLG) {#plain-language-gloss}

<p class="entry-definition">A plain-language gloss (PLG) is the project’s intuitive explanation of a technical result, using an analogy or metaphor together with a rating of its fidelity and, when required, an explanation of where it breaks down.</p>
<p class="entry-scope">PLGs are used in journals, heartbeats, selected proof emissions and node explanations. The contract requires text and a rating on a 0–100 scale; ratings below 60 require a breakdown clause. Passing the shared validator checks disclosure fields, not semantic fidelity, proof validity or empirical accuracy.</p>
<!--P:plain-language-gloss--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A sketch beside a technical diagram can help a reader recognize its intended relationships; its annotation must also name the places where the sketch stops matching.</p></div></details><!--/P-->
<p>Sources: <code>docs/PLAIN-LANGUAGE-PROTOCOL.md</code> and <code>scripts/plg_lib.py</code>.</p>

Source reviewed 2026-10-11 at revision 88f15150308a · Direct manual and validator comparison by independent project reviewer and coordinator. Disclosure validation is distinct from scientific evaluation.

## Analogy fidelity {#analogy-fidelity}

<p class="entry-definition">Analogy fidelity is an authored assessment of how closely an explanatory metaphor preserves the mathematical or physical relationships it represents. A PLG records this assessment on a 0–100 scale.</p>
<p class="entry-scope">The project bands are structurally faithful (90–100), good intuition (60–89), evocative but lossy (30–59) and loose mnemonic (0–29). A score below 60 requires a stated limitation. The number is not a calibrated probability, a file-confidence rating or evidence that the associated theorem is proved. A faithful analogy can describe an open problem; a proved theorem can have a weak analogy.</p>
<!--P:analogy-fidelity--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A subway map can preserve connections while distorting distances. The useful comparison and its distortion should both be stated; the rating does not check the railway itself.</p></div></details><!--/P-->
<p>Sources: <code>docs/PLAIN-LANGUAGE-PROTOCOL.md</code> and <code>scripts/plg_lib.py</code>.</p>

Source reviewed 2026-10-11 at revision 88f15150308a · Direct manual and validator comparison by independent project reviewer and coordinator. Disclosure validation is distinct from scientific evaluation.

## Conditional expectation {#conditional-expectation}

<div aria-hidden="true" class="plain-svg"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="10" y="15" width="60" height="50" rx="5"/><path d="M10 40H70M40 15V65"/><circle cx="25" cy="28" r="4"/><circle cx="55" cy="53" r="4"/></svg></div>
<p class="entry-definition">On a probability space, the <strong>conditional expectation</strong> $\mathbb E[F\mid\mathcal G]$ of an integrable real observable $F$ is an integrable, $\mathcal G$-measurable observable with the same integral as $F$ on every event in the sub-σ-algebra $\mathcal G$. It is unique up to equality almost everywhere, not necessarily at every input.</p>
<p class="entry-scope">For the finite-volume Wilson law and a block $B$, $\mathcal G_B$ contains the information in the links <em>outside</em> $B$. The normalized <a href="#heat-bath">heat-bath</a> average $K_BF$ is a version of this conditional expectation for bounded measurable real $F$, at every real coupling. In $L^2$ it is an <a href="#orthogonal-projection">orthogonal projection</a>, with $\operatorname{Var}(F)=\operatorname{Var}(K_BF)+\mathbb E[(F-K_BF)^2]$. Equality of the two variances holds exactly when $F=K_BF$ almost everywhere. A proper block can retain positive variance, so contraction need not be strict.</p>
<p class="entry-scope">If $B\subseteq C$, then $\mathcal G_C\subseteq\mathcal G_B$: averaging more links retains less outside information. The concrete averages satisfy $K_B(K_CF)=K_CF$ pointwise and $K_C(K_BF)=K_CF$ almost everywhere for bounded measurable real $F$. These nested-block identities do not assert arbitrary-block commutation, mixing or a spectral gap.</p>
<!--P:conditional-expectation--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Keep the outside readings and average over the allowed inside readings with their conditional weights. Two versions can differ on a set of probability zero. The average is an observable; it is not a randomly drawn replacement configuration.</p></div></details><!--/P-->
<p>Reviewed sources: <code>WilsonBlockConditionalExpectation.lean</code>, <code>WilsonBlockL2.lean</code>, <code>WilsonBlockTower.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/WilsonBlockL2.lean

## Heat bath and block resampling {#heat-bath}

<div aria-hidden="true" class="plain-svg"><svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2"><rect x="9" y="22" width="23" height="36" rx="4"/><rect x="48" y="22" width="23" height="36" rx="4"/><path d="M33 31H46L41 26M47 49H34L39 54"/><circle cx="20" cy="40" r="5"/><circle cx="59" cy="40" r="5"/></svg></div>
<p class="entry-definition">A <strong>heat-bath update</strong> resamples a chosen block from its conditional equilibrium distribution while holding the outside fixed. In the finite-volume Wilson construction, write $R_B(U,V)$ for inserting fresh links $V$ into block $B$ of $U$. The fresh product-Haar law is weighted by $e^{-\beta S(R_B(U,V))}$ and divided by its positive finite integral $Z_B(U)$; pushing this law through $R_B$ gives the distribution of the updated configuration.</p>
<p class="entry-scope">The resulting <a href="#stochastic-kernel">Markov kernel</a> is measurable, reversible and invariant for the actual normalized <a href="#gibbs-measure">Wilson Gibbs measure</a> at every real coupling. Reversibility means the stationary input/output pair law is unchanged by exchanging the pair. Invariance means an equilibrium input gives an equilibrium output; it does not mean each configuration stays fixed or that the update can be deterministically undone. There are finitely many lattice links, but the $SU(N)$ configuration space is continuous.</p>
<p class="entry-scope">The averaged observable is $K_BF(U)=\mathbb E[F(U')\mid U]$, identified with <a href="#conditional-expectation">conditional expectation</a> given the outside links for bounded measurable real $F$. Its variance can decrease. A randomly updated equilibrium sample $U'$ instead retains the original law and hence the original observable variance. An empty block gives the identity update; the whole block draws the actual Gibbs law; at zero coupling the update uses unweighted Haar links. At nonzero coupling plain Haar replacement is not generally the heat bath. Normalization, stationarity and same-block idempotence alone do not prove convergence, a mixing rate, a spectral gap or a continuum limit.</p>
<!--P:heat-bath--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Hold a frame of outside links in place, draw new inside links with the boundary-dependent Gibbs weights, and insert them. Repeated draws can fluctuate even when their conditional mean is unchanged. The name does not by itself model a physical reservoir or specify a simulation algorithm with a proved mixing time.</p></div></details><!--/P-->
<p>Reviewed sources: <code>WilsonBlockResampling.lean</code>, <code>WilsonBlockConditionalExpectation.lean</code>, <code>WilsonBlockL2.lean</code>, <code>WilsonBlockKernel.lean</code>.</p>


Source review needs renewal · source changed: PhysProof/Physics/QFT/Constructive/WilsonBlockResampling.lean; source changed: PhysProof/Physics/QFT/Constructive/WilsonBlockL2.lean

## C*-algebra {#c-star-algebra}

<p class="entry-definition">A <strong>C*-algebra</strong> is a complex Banach algebra with an involution $x\mapsto x^*$ (conjugate-linear, reversing products) satisfying the C*-identity $\|x^*x\|=\|x\|^2$. Examples are the bounded operators on a <a href="#hilbert-space">Hilbert space</a> and their norm-closed *-subalgebras, and, in the commutative case, the continuous functions vanishing at infinity on a locally compact Hausdorff space. The Gelfand–Naimark theorem says every C*-algebra is isomorphic to a norm-closed *-subalgebra of the bounded operators on some Hilbert space.</p>
<p class="entry-scope">PhysProof uses Mathlib’s <code>CStarAlgebra</code> and <code>NonUnitalCStarAlgebra</code> classes. A <a href="#haag-kastler">Haag–Kastler net</a> record gives each region a C*-algebra with star-homomorphisms into a global one, which need not be injective. Its vacuum field asks only $\omega(1)=1$ and $\operatorname{Re}\,\omega(a^*a)\ge0$; a state also needs $\omega(a^*a)$ to be real, so the field is weaker than positivity.</p>
<p class="entry-scope"><code>exists_four_exponentials</code> proves that every element $x$ of a unital C*-algebra is a sum $\sum_{i=1}^{4} c_i\,e^{ih_i}$ of four unitary exponentials of self-adjoint elements $h_i$ of the same algebra, with $|c_i|\le\|x\|$, without taking the logarithm of an arbitrary unitary.</p>
<!--P:c-star-algebra--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Think of every bounded measurement one could make on a quantum system, closed under sums, products, adjoints and norm limits. The C*-identity ties the size of an element to the size of its square x*x, which forces the norm to be determined by the algebra itself. The picture omits non-unital algebras and the fact that the abstract algebra comes before any chosen Hilbert space. Fidelity: 78/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> The complex $n\times n$ matrices with conjugate transpose and the operator norm form a C*-algebra. With the Frobenius norm instead the C*-identity fails for $n\ge2$: the identity matrix has $\|I^*I\|=\sqrt n$ but $\|I\|^2=n$.</p>
<p class="entry-references">Source review: <code>HaagKastler.lean</code>, <code>FourExponentialDecomposition.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Analysis/CStarAlgebra/Classes.lean" target="_blank" rel="noopener">Mathlib CStarAlgebra/Classes.lean</a>; <a href="https://en.wikipedia.org/wiki/C*-algebra" target="_blank" rel="noopener">C*-algebra</a>.</p><p>Related: <a href="#star-ring">StarRing</a> · <a href="#cfc">continuous functional calculus</a> · <a href="#bounded-unbounded-operator">bounded operator</a> · <a href="#haag-kastler">Haag–Kastler axioms</a>.</p>


Source reviewed 2026-11-15 at revision b5e30e24cb74 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-15 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Clustering of correlations (cluster property) {#clustering-of-correlations}

<p class="entry-definition">A state has the <strong>cluster property</strong> when the truncated (connected) correlation $\omega(A\,\alpha_x(B))-\omega(A)\,\omega(B)$ of two observables tends to zero as their separation $x$ grows. <strong>Exponential clustering</strong> asks for a bound $C\,e^{-\Delta r}$ at separation $r$; it is expected with a mass gap, while massless particles can give power-law decay.</p>
<p class="entry-scope">It is not a <a href="#cluster-expansion">cluster expansion</a>, a series method that can prove such decay, and not the cluster states of the GridThreeBoxCluster modules.</p>
<p class="entry-scope"><code>HKTheory.hasMassGap</code> is, despite its name, an exponential clustering bound in the spacelike interval between two regions, and it is false for the free massive scalar net at every rate (<code>free_scalar_not_hasMassGap</code>). <code>HasCommutationClustering</code> measures separation instead by how long the time translates of one observable commute with the other; the free net satisfies it exactly for $0&lt;\Delta\le2\pi m$ (<code>hasCommutationClustering_iff</code>). The two are logically independent (<code>clustering_hasMassGap_independent</code>).</p>
<p class="entry-scope"><code>fredenhagen_1985</code> proves Fredenhagen’s abstract theorem: a unit vacuum spanning the zero-energy space, energy spectrum in $\{0\}\cup[m,\infty)$ with $m&gt;0$, and commutation of $B$ with the time translates of $A$ for $|t|\le\tau$ bound their truncated correlation by $e^{-m\tau}$ times vector norms. It has no regions; deriving the interval from spacelike separation is a separate step. <code>SchwartzEuclideanTwoPoint</code> has a rate-free Euclidean cluster field.</p>
<!--P:clustering-of-correlations--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two far-apart experiments become statistically independent: learning one outcome tells you less and less about the other as they separate, and exponential clustering says the leftover dependence shrinks by a fixed factor per unit distance. The picture leaves out operator ordering and the choice of separation measure, which is exactly where the formal predicates differ. Fidelity: 80/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>Commutation.lean</code>, <code>Fredenhagen.lean</code>, <code>HKClustering/Separation.lean</code>, <code>HaagKastler.lean</code>, <code>TubeDensity/Refutation.lean</code>, <code>SchwartzOSTheory.lean</code>, <code>GridThreeBoxClusterControls.lean</code>; <a href="https://en.wikipedia.org/wiki/Cluster_decomposition" target="_blank" rel="noopener">Cluster decomposition</a>.</p><p>Related: <a href="#mass-gap">mass gap</a> · <a href="#haag-kastler">Haag–Kastler net</a> · <a href="#correlation">connected correlation</a> · <a href="#spectral-gap">spectral gap</a>.</p>


Source reviewed 2026-11-15 at revision b5e30e24cb74 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-15 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## E8 root system {#e8-root-system}

<p class="entry-definition">The <strong>E8 root system</strong> is a set of 240 vectors spanning $\mathbb R^8$, all of squared length 2 in the standard normalization. In coordinates it consists of the 112 vectors with two entries $\pm1$ and six zeros, and the 128 vectors with every entry $\pm\tfrac12$ and an even number of minus signs. Reflection in any root maps the set to itself, and $2\langle\alpha,\beta\rangle/\langle\beta,\beta\rangle$ is always an integer. It is irreducible and is the root system of the 248-dimensional exceptional simple <a href="#lie-group-algebra">Lie algebra</a> $\mathfrak e_8$.</p>
<p class="entry-scope"><code>E8FiniteRoots</code> enumerates the 240 vectors exactly, checks their count, length and simple-reflection closure by kernel evaluation, and proves they span $\mathbb R^8$. <code>E8RootSystem.pairing</code> makes them a Mathlib <code>RootPairing</code> that is a crystallographic, reduced, irreducible root system. <code>E8SimpleBase</code> gives eight simple roots whose Cartan matrix is Mathlib’s <code>CartanMatrix.E₈</code>; <code>E8CartanGeometry</code> shows it has determinant one and is positive definite.</p>
<p class="entry-scope">These are finite linear-algebra facts about the root system. Separate Geck-construction modules use it to build a split real Lie algebra of dimension 248 (<code>algebra_dimension</code>) and a compact group; those are further theorems, not part of what the root system is.</p>
<!--P:e8-root-system--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Picture 240 arrows of equal length in eight dimensions, arranged so that mirroring the whole set in the hyperplane perpendicular to any one arrow returns the same set, and any two arrows meet at one of a few allowed angles. That rigid symmetry lets a finite list of arrows encode a 248-dimensional Lie algebra. The image does not convey the Lie algebra or group constructions, which are separate theorems. Fidelity: 72/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> $(1,-1,0,0,0,0,0,0)$ and $(\tfrac12,\dots,\tfrac12)$ are roots. $(\tfrac12,\dots,\tfrac12,-\tfrac12)$ is not, because it has exactly one minus sign.</p>
<p class="entry-references">Source review: <code>E8RootSystem.lean</code>, <code>E8FiniteRoots.lean</code>, <code>E8SimpleBase.lean</code>, <code>E8CartanGeometry.lean</code>, <code>E8GeckRootIdentification.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/LinearAlgebra/RootSystem/Defs.lean" target="_blank" rel="noopener">Mathlib RootSystem/Defs.lean</a>; <a href="https://en.wikipedia.org/wiki/E8_(mathematics)" target="_blank" rel="noopener">E8 (mathematics)</a>.</p><p>Related: <a href="#lie-group-algebra">Lie algebra</a> · <a href="#compact-simple-lie-group">compact simple Lie group</a> · <a href="#killing-form">Killing form</a>.</p>


Source reviewed 2026-11-15 at revision b5e30e24cb74 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-15 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Forward tube (future tube) {#forward-tube}

<p class="entry-definition">The <strong>forward tube</strong> (future tube) of one spacetime variable is the set of complex points $z=x+iy$ whose imaginary part lies in the open forward light cone, $y^0&gt;|\vec y|$; for example $(i,0,0,0)$, while real points lie on its boundary. If the energy-momentum spectrum lies in the closed forward cone, vacuum correlation functions extend analytically from real spacetime into the tube. Several-point versions constrain successive difference variables; conventions, including which part carries the cone, vary.</p>
<p class="entry-scope">PhysProof’s <code>futureTube</code> is $\{z\in\mathbb C^4:\operatorname{Im}z_0-\|\operatorname{Im}\vec z\|&gt;0\}$. For the free massive scalar field, the vacuum-subtracted correlation of two Fock vectors is holomorphic there (<code>differentiableOn_correlation</code>), bounded on the closed tube by $e^{-2\pi m\sqrt{-\langle\operatorname{Im}z,\operatorname{Im}z\rangle}}$ times the vacuum-removed norms (<code>norm_correlation_le</code>), and has the real translation correlations as boundary values (<code>observableCorrelation_boundary_value</code>). For any finite positive measure carried by the closed forward cone, <code>ForwardConeLaplace</code> proves its Fourier–Laplace transform analytic on the tube and continuous on the closed tube, with $L^1$-smeared boundary values (<code>analyticOn_coneLaplace</code>, <code>tendsto_coneLaplace_smeared</code>); no theory’s Wightman function is identified with such a transform. Both results take one variable; no general n-point analyticity is proved.</p>
<p class="entry-scope"><code>WightmanForwardTubeProperty</code> is degenerate: it asks only for some function analytic on an open tube with value $\|\Omega\|^2$ at the origin, which lies outside that tube, so a constant satisfies it and <code>wightman_forward_tube_analyticity_axiom</code> carries no analytic content; neither result above retires it. The thin timelike tubes of FreeScalarFiniteTubeGeometry and TubeDensity are real spacetime regions, not this tube.</p>
<!--P:forward-tube--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Shifting time into the imaginary direction turns oscillating phases into decaying weights when energies are nonnegative. The forward tube lets all four coordinates take such imaginary shifts, provided the shift points inside the future light cone, where every allowed energy-momentum still produces decay rather than growth. The picture covers this damping only; boundary values of general Wightman distributions need more than pointwise limits. Fidelity: 75/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>FreeScalarFutureTubeCorrelation.lean</code>, <code>CPTTheorem.lean</code>, <code>FreeScalarFiniteTubeGeometry.lean</code>, <code>TubeDensity/Reduction.lean</code>, <code>ForwardConeLaplace.lean</code>, <code>ForwardConeLaplaceW3.lean</code>; <a href="https://en.wikipedia.org/wiki/Tube_domain" target="_blank" rel="noopener">Tube domain</a>; <a href="https://en.wikipedia.org/wiki/Wightman_axioms" target="_blank" rel="noopener">Wightman axioms</a>.</p><p>Related: <a href="#wightman-functions">Wightman functions</a> · <a href="#analytic-continuation">analytic continuation</a> · <a href="#causal-structure">light cone</a> · <a href="#wick-rotation">Wick rotation</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external sources fetched on 2026-11-18. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies. A separate single-file check of the cited declarations against main's build is recorded in the package receipt.

## Quantum error-correcting code {#quantum-error-correcting-code}

<p class="entry-definition">A <strong>quantum error-correcting code</strong> encodes the states of a logical system into a subspace, the code space, of a larger physical Hilbert space, usually by an isometry, so that a specified class of errors can be undone: after an allowed error a recovery <a href="#cptp-map">quantum channel</a> returns the original logical state, including its entanglement with any outside reference. An $[[n,k,d]]$ code encodes $k$ logical qubits into $n$ physical qubits with code distance $d$. Erasure, the loss of known subsystems, is one such error model.</p>
<p class="entry-scope"><code>ThreeQutritErasureCode</code> builds the three-qutrit code $|a\rangle\mapsto 3^{-1/2}\sum_b|b,a+b,a+2b\rangle$ over $\mathbb Z/3$ with an isometric encoder. A fixed decoder on any two shares recovers every logical density matrix and its entanglement with a finite reference (<code>recoverReference_erasure</code>); each single share is maximally mixed, so no one-share decoder exists (<code>no_single_share_decoder</code>).</p>
<p class="entry-scope"><code>GridThreeBoxClusterDecoder</code> gives a CPTP decoder from three grid sites for a fixed two-dimensional cluster-state code, recovering every logical pure state; a single-site logical Z rules out reading it as distance three (<code>GridThreeBoxClusterLogicalPauli</code>). These are fixed finite codes: no general Knill–Laflamme-type correctability criterion, threshold or fault tolerance is proved, and the <a href="#tensor-network">HaPPY code</a> record’s perfection premise is an opaque Prop supplied by the axiom <code>IsPerfectHaPPY.placeholder</code>.</p>
<!--P:quantum-error-correcting-code--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Like splitting a secret among three keepers so that any two can rebuild it while any one alone learns nothing, a quantum code spreads information into correlations between subsystems. Unlike a classical backup it cannot copy the state; recovery works because the information was never stored in any single piece. Fidelity: 85/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>ThreeQutritErasureCode.lean</code>, <code>ThreeQutritOperatorReconstruction.lean</code>, <code>GridThreeBoxClusterDecoder.lean</code>, <code>GridThreeBoxClusterLogicalPauli.lean</code>, <code>GridThreeBoxClusterCodePrivacy.lean</code>, <code>TensorNetwork.lean</code>; <a href="https://en.wikipedia.org/wiki/Quantum_error_correction" target="_blank" rel="noopener">Quantum error correction</a>.</p><p>Related: <a href="#density-operator">partial trace</a> · <a href="#entanglement">entanglement</a> · <a href="#no-cloning">no-cloning theorem</a> · <a href="#tensor-network">tensor network</a>.</p>


Source reviewed 2026-11-15 at revision b5e30e24cb74 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-15 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Schwartz space (rapidly decreasing test functions) {#schwartz-space}

<p class="entry-definition">The <strong>Schwartz space</strong> $\mathcal S(\mathbb R^n)$ consists of smooth functions that, together with all their derivatives, decay faster than every inverse power of $|x|$: every seminorm $\sup_x |x|^k\,|D^j f(x)|$ is finite. These seminorms make it a complete metrizable locally convex space, the Fourier transform maps it onto itself, and its continuous dual is the space of tempered <a href="#distribution">distributions</a>.</p>
<p class="entry-scope">Mathlib’s <code>SchwartzMap E F</code> uses exactly this condition, $\|x\|^k\,\|D^n f(x)\|\le C$ for all $k,n$, with the topology from those seminorms. PhysProof’s Wightman test-function type <code>SchwartzSpace4</code> is the real-valued Schwartz space on four real coordinates, and the Osterwalder–Schrader test spaces <code>Test n</code> are real-valued Schwartz functions on $4n$ coordinates. Complex-valued test functions therefore need an explicit bridge.</p>
<p class="entry-scope"><code>tendsto_cutoff</code> proves that smooth compactly supported cutoffs of a real Schwartz function on a finite-dimensional real inner-product space converge to it in the full Schwartz topology, not only pointwise. Smoothness and integrability alone do not make a function Schwartz; every derivative must decay rapidly.</p>
<!--P:schwartz-space--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A Schwartz function is a smooth bump whose tails, and the tails of all its slopes, vanish faster than any polynomial grows, so pairing it with anything of polynomial growth gives a finite answer. That is why such functions serve as probes for tempered distributions. The picture says nothing about the topology, which is part of the definition. Fidelity: 85/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> The Gaussian $e^{-|x|^2}$ is a Schwartz function. On $\mathbb R$, $1/(1+x^2)$ is smooth and integrable but decays only like $x^{-2}$, so it is not.</p>
<p class="entry-references">Source review: <code>WightmanAxioms.lean</code>, <code>SchwartzTestFunctions.lean</code>, <code>SchwartzCutoffApproximation.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Analysis/Distribution/SchwartzSpace/Basic.lean" target="_blank" rel="noopener">Mathlib SchwartzSpace/Basic.lean</a>; <a href="https://en.wikipedia.org/wiki/Schwartz_space" target="_blank" rel="noopener">Schwartz space</a>.</p><p>Related: <a href="#distribution">distribution theory</a> · <a href="#wightman">Wightman axioms</a> · <a href="#schwinger-functions">Schwinger functions</a>.</p>


Source reviewed 2026-11-15 at revision b5e30e24cb74 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-15 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Fourier transform (2π convention) and Fourier series {#fourier-transform}

<p class="entry-definition">The <strong>Fourier transform</strong> splits a function into plane waves. In the ordinary-frequency convention $\hat f(\xi)=\int f(x)\,e^{-2\pi i\langle x,\xi\rangle}dx$, with the opposite sign in the inverse and no prefactors, so $\xi$ counts cycles per unit; angular conventions put $\omega=2\pi\xi$. A <strong>Fourier series</strong> is the periodic analogue, with coefficients $\int_0^1e^{-2\pi ikt}f(t)\,dt$. The <strong>Riemann–Lebesgue lemma</strong> says $\hat f(\xi)\to0$ as $|\xi|\to\infty$ for integrable $f$, with no rate.</p>
<p class="entry-scope">Mathlib’s transform uses this convention; on the free scalar field its $2\pi$ sets mass units. On the mass shell, time shifts by $t$ multiply inverse transforms of <a href="#schwartz-space">Schwartz</a> test functions by $e^{2\pi it\omega_p}$ (<code>massShellRestrictionFn_timeTranslation</code>), so one-particle energy is $2\pi\omega_p\ge2\pi m$, and the allowed <a href="#mass-gap">gap</a> and commutation-clustering rates are exactly $0&lt;\Delta\le2\pi m$ (<code>freeWightman_hasMassGap_iff</code>, <code>hasCommutationClustering_iff</code>). <code>momentumOperator</code>, built from Mathlib’s $L^2$ Fourier isometry, is momentum at $\hbar=1/2\pi$.</p>
<p class="entry-scope">Some docstrings’ Fourier transforms are angular: <a href="#characteristic-function">characteristic functions</a> (<code>charFn_eq_of_extends</code>) use $e^{+i\langle x,\xi\rangle}$. <code>kernel_fourier</code> takes a Gaussian of variance $2\varepsilon$ to $e^{-4\pi^2\varepsilon\xi^2}$, not the angular $e^{-\varepsilon\xi^2}$ (<code>kernel_fourier_angular</code>). <code>coefficient_eq_fourierCoeff</code> and <code>tendsto_inner_phaseL2_atTop</code> use Mathlib’s circle coefficients and Riemann–Lebesgue.</p>
<!--P:fourier-transform--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A chord heard as separate notes: the transform says how much of each pure tone is present. Measuring pitch in cycles per second instead of radians per second is the 2π convention, so any rate read off a phase gains a factor 2π when it is converted into the angular units of a Hamiltonian. The picture leaves out convergence, the L² extension and the choice of sign. Fidelity: 80/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>ScalarMassShell.lean</code>, <code>WightmanFreeRealization.lean</code>, <code>Commutation.lean</code>, <code>MomentumOperatorSpectrum.lean</code>, <code>GaussianTimeLocalization.lean</code>, <code>UniformStripFourierExtension.lean</code>, <code>WeightedPhaseWeakMixing.lean</code>, <code>Cylindrical.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Analysis/Fourier/FourierTransform.lean" target="_blank" rel="noopener">Mathlib FourierTransform.lean</a>; <a href="https://en.wikipedia.org/wiki/Fourier_transform" target="_blank" rel="noopener">Fourier transform</a>.</p>


Source reviewed 2026-11-19 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-19 (UTC) for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## L²(μ) space (square-integrable functions) {#l2-function-space}

<p class="entry-definition">For a measure $\mu$, <strong>$L^2(\mu)$</strong> consists of the measurable functions with $\int|f|^2\,d\mu&lt;\infty$, two functions being the same element when they agree $\mu$-almost everywhere; without that identification $\|f\|_2=(\int|f|^2d\mu)^{1/2}$ would not be a norm. With $\langle f,g\rangle=\int\overline f\,g\,d\mu$ it is complete, a <a href="#hilbert-space">Hilbert space</a>. The <a href="#lp-space">ℓ² space</a> of sequences is the counting-measure case.</p>
<p class="entry-scope">Mathlib’s <code>Lp ℂ 2 μ</code> is this quotient for any measure, finite or not. Its elements have values only almost everywhere, so formulas for representatives hold a.e. (<code>phaseL2_coeFn</code>, <code>indicatorOp_coeFn</code>), and on Lebesgue measure the multiplication projection for the point $\{0\}$ is zero (<code>singleton_zero</code>). The free scalar’s one-particle space is $L^2$ of the mass-shell measure $d^3p/2\omega_p$ (<code>OneParticleSpace</code>), and multiplication by $e^{it\omega}$ for a measurable, even unbounded, real $\omega$ is an isometry of $L^2$ of any measure (<code>isometry_phaseL2</code>).</p>
<!--P:l2-function-space--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Two recordings that differ only at isolated instants carry the same energy, and an energy measurement cannot tell them apart; L² keeps exactly what such measurements see, so functions that differ on a set of measure zero are one vector. The picture leaves out completeness, which is what makes it a Hilbert space. Fidelity: 78/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> The indicator of $[0,1)$ is a unit vector of $L^2(\mathbb R)$ (<code>norm_packet</code>); the indicator of the rationals is its zero vector, because the rationals form a null set.</p>
<p class="entry-references">Source review: <code>PhaseMultiplicationOnL2.lean</code>, <code>MeasurableMapPVMOnL2.lean</code>, <code>ScalarMassShell.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/MeasureTheory/Function/LpSpace/Basic.lean" target="_blank" rel="noopener">Mathlib LpSpace/Basic.lean</a>; <a href="https://en.wikipedia.org/wiki/Lp_space" target="_blank" rel="noopener">Lp space</a>.</p><p>Related: <a href="#measure-theory">measure theory</a> · <a href="#orthogonal-projection">orthogonal projection</a> · <a href="#diagonal-operator">multiplication operator</a>.</p>


Source reviewed 2026-11-19 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-19 (UTC) for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Strong operator topology (strong convergence of operators) {#strong-operator-topology}

<p class="entry-definition">Bounded operators $T_a$ converge to $T$ in the <strong>strong operator topology</strong> when $\|T_ax-Tx\|\to0$ for every fixed vector $x$: the topology of pointwise convergence, generated by the seminorms $T\mapsto\|Tx\|$. It is weaker than the operator-norm topology, which needs $\sup_{\|x\|\le1}\|T_ax-Tx\|\to0$. On $\ell^2$ the projections $P_n$ onto the first $n$ coordinates converge strongly to the identity, yet $\|I-P_n\|=1$ for every $n$.</p>
<p class="entry-scope">Mathlib gives continuous linear maps the operator-norm topology; the strong one is the separate type <code>PointwiseConvergenceCLM</code>. The PhysProof results below state it directly, as $T_av\to T_0v$ for each $v$ along a filter. Countable additivity of indicator projections on $L^2$ is such a limit (<code>indicatorOp_iUnion_disjoint</code>), and a <a href="#one-parameter-unitary-group">strongly continuous unitary group</a> has $t\mapsto U(t)x$ continuous for each $x$ (<code>StronglyContUnitaryGroup</code>), as phase multiplication does (<code>continuous_phaseL2_apply</code>).</p>
<p class="entry-scope"><code>tendsto_exp_apply_of_uniform_bound</code> carries strong convergence through the exponential series, $e^{T_a}v\to e^{T_0}v$, under a uniform bound $\|T_a\|\le C$ and with no norm-convergence premise. The $P_n$ example is a textbook fact, not a cited PhysProof theorem.</p>
<!--P:strong-operator-topology--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Checking a set of lenses scene by scene: for every fixed scene the image eventually comes into focus, but there may be no single moment at which all scenes are sharp together, which is what norm convergence demands. The picture leaves out the uniform bound that the exponential result assumes. Fidelity: 75/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>StrongExponentialApproximation.lean</code>, <code>MeasurableMapPVMOnL2.lean</code>, <code>StonesTheorem.lean</code>, <code>PhaseMultiplicationOnL2.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Topology/Algebra/Module/Spaces/PointwiseConvergenceCLM.lean" target="_blank" rel="noopener">Mathlib PointwiseConvergenceCLM.lean</a>; <a href="https://en.wikipedia.org/wiki/Strong_operator_topology" target="_blank" rel="noopener">Strong operator topology</a>.</p><p>Related: <a href="#pvm">projection-valued measure</a> · <a href="#bounded-unbounded-operator">bounded operator</a> · <a href="#filter-tendsto">Tendsto</a>.</p>


Source reviewed 2026-11-19 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-19 (UTC) for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Chiral (half-spin) spinor and Dirac spinor {#chiral-spinor}

<p class="entry-definition">For even $n=2m$ the complexified <a href="#clifford-algebra">Clifford algebra</a> of $\mathbb R^n$ has one irreducible module $S$, of dimension $2^m$: the <strong>Dirac spinor</strong> space. Under the spin group it splits as $S^+\oplus S^-$, two inequivalent irreducible <strong>half-spin</strong> (chiral, Weyl) representations of dimension $2^{m-1}$. They are the eigenspaces of the volume element $\omega=e_1\cdots e_n$, which anticommutes with vectors, so a single vector swaps them. A Lorentzian Dirac spinor has four components and two Weyl halves.</p>
<p class="entry-scope">PhysProof’s EuclideanSpin10 modules build them for $n=10$, Euclidean: <code>DiracSpace</code> is $\mathbb C^{32}$ on five bits (<code>dirac_dimension</code>) with <code>diracRep</code>, and <code>chiral b</code> is the 16-dimensional span of basis spinors of one bit parity (<code>chiral_dimension</code>), which each gamma flips (<code>parity_flip</code>). The volume element acts by $i$ on <code>chiral false</code> and $-i$ on <code>chiral true</code> (<code>chiral_volume</code>), so every intertwiner from the first to the second is zero (<code>chiral_intertwiner_zero</code>) and they are not isomorphic; both are irreducible (<code>chiralRep_isIrreducible</code>) and unitary (<code>chiralUnitary</code>).</p>
<p class="entry-scope">The $\mathfrak{so}(10)$ action $\tfrac14\sum A_{ij}\gamma_i\gamma_j$ is faithful on $S$ (<code>diracLieHom_injective</code>) and its symmetric cubic trace vanishes on each half (<code>chiralMatrixAction_cubic</code>). Reading a 16 as a fermion generation is physics: see <a href="#spin10-gut">Spin(10) GUT</a>.</p>
<!--P:chiral-spinor--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The 32 Dirac components split into two 16-component halves that rotations never mix, like light split by a polarizer; the volume element plays the polarizer, and a single gamma matrix (a reflection) swaps the halves. The picture omits that calling one half left-handed is a convention, and that in dimensions divisible by four each half is self-dual. Fidelity: 70/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> Five bits give $2^5=32$ basis spinors: 16 with an even number of ones (<code>chiral false</code>) and 16 with an odd number (<code>chiral true</code>).</p>
<p class="entry-references">Source review: <code>EuclideanSpin10Spinor.lean</code>, <code>EuclideanSpin10SpinorIrreducible.lean</code>, <code>EuclideanSpin10SpinorUnitary.lean</code>, <code>EuclideanSpin10LieAction.lean</code>; <a href="https://en.wikipedia.org/wiki/Spin_representation" target="_blank" rel="noopener">Spin representation</a>, <a href="https://en.wikipedia.org/wiki/Dirac_spinor" target="_blank" rel="noopener">Dirac spinor</a>.</p><p>Related: <a href="#spin-group-spinor">spinor representation</a> · <a href="#spin-spinor">spinor</a> · <a href="#representation-theory">irreducible representation</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Clifford algebra {#clifford-algebra}

<p class="entry-definition">The <strong>Clifford algebra</strong> $\mathrm{Cl}(V,Q)$ of a vector space $V$ with a quadratic form $Q$ is the associative algebra generated by $V$ with the <strong>Clifford relation</strong> $v^2=Q(v)$ (some authors use $-Q$). Orthogonal vectors anticommute, and products of distinct vectors of an orthogonal basis form a basis, so the dimension is $2^n$ for $n=\dim V$. The grade involution $v\mapsto-v$ splits it into even and odd parts; reversion reverses products, and Clifford conjugation is their composite. Matrices $\gamma_i$ obeying these relations (gamma matrices) represent it.</p>
<p class="entry-scope">PhysProof uses Mathlib’s <code>CliffordAlgebra</code> for $Q(x)=\sum_i x_i^2$ on $\mathbb R^n$; <code>clifford_finrank</code> proves dimension $2^n$. Mathlib’s star is Clifford conjugation, so a unit vector has $v^*v=-1$ (<code>unit_vector_star_mul</code>) and is not unitary; <code>mem_spin_iff_even_unit_word</code> shows that <code>spinGroup</code> consists exactly of products of an even number of unit vectors. Mathlib’s <code>lipschitzGroup</code> is the subgroup generated by invertible vectors.</p>
<p class="entry-scope">For $n=10$, <code>EuclideanSpin10Spinor</code> builds ten signed bit-flip operators on $\mathbb C^{32}$ (<code>gamma_square</code>, <code>gamma_anticommute</code>) and the algebra map <code>cliffordRep</code>. Only Euclidean signature is formalized in these modules.</p>
<!--P:clifford-algebra--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Multiply vectors so that a vector times itself is its squared length and perpendicular vectors anticommute. A product of two unit vectors then encodes a rotation as two mirror reflections, which is how the spin group sits inside the algebra. The picture omits the sign convention (some authors use −Q), indefinite or degenerate forms and characteristic 2. Fidelity: 76/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> For orthogonal unit vectors, $(e_1e_2)^2=-e_1e_1e_2e_2=-1$, so a bivector squares to $-1$ like the imaginary unit (<code>pair_sq_of_orthogonal</code>). The <a href="#pauli-matrices">Pauli matrices</a> obey the Clifford relations of $\mathbb R^3$.</p>
<p class="entry-references">Source review: <code>EuclideanSpin.lean</code>, <code>EuclideanSpinUnitFactorization.lean</code>, <code>EuclideanSpin10Spinor.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/LinearAlgebra/CliffordAlgebra/SpinGroup.lean" target="_blank" rel="noopener">Mathlib SpinGroup.lean</a>, <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/LinearAlgebra/CliffordAlgebra/Star.lean" target="_blank" rel="noopener">Star.lean</a>; <a href="https://en.wikipedia.org/wiki/Clifford_algebra" target="_blank" rel="noopener">Clifford algebra</a>.</p><p>Related: <a href="#spin-group-spinor">Spin(n)</a> · <a href="#chiral-spinor">chiral spinor</a> · <a href="#exterior-algebra">exterior algebra</a> · <a href="#special-orthogonal-group">SO(n)</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Exterior algebra and compound matrices {#exterior-algebra}

<p class="entry-definition">The <strong>exterior algebra</strong> $\Lambda(V)$ of a vector space $V$ is the associative algebra generated by $V$ with $v\wedge v=0$, hence $u\wedge v=-v\wedge u$. Wedges of basis vectors in increasing order form a basis indexed by subsets, so $\dim\Lambda^kV=\binom nk$ and $\dim\Lambda V=2^n$. A linear map $A$ induces $\Lambda^kA$, whose matrix in that basis is the <strong>compound matrix</strong> $C_k(A)$ of $k\times k$ minors; $C_k(AB)=C_k(A)C_k(B)$ strengthens the Cauchy–Binet formula. If 2 is invertible, a <a href="#clifford-algebra">Clifford algebra</a> is isomorphic to $\Lambda(V)$ as a vector space, not as an algebra unless $Q=0$.</p>
<p class="entry-scope">PhysProof uses Mathlib’s <code>ExteriorAlgebra</code>: <code>cliffordBasis</code> carries the subset basis through <code>equivExterior</code> to the $2^n$ Clifford coordinates. <code>exteriorEuler</code>, built from wedging and contraction, multiplies each basis wedge by its degree (<code>exteriorEuler_basis</code>), used to prove that an even Clifford element commuting with all coordinate vectors is a real scalar (<code>even_axis_centralizer_scalar</code>).</p>
<p class="entry-scope">The tree’s compound matrix is the second compound of a complex $4\times4$ matrix: <code>compound</code> lists its $2\times2$ minors, with <code>compound_wedge</code> and <code>compound_mul</code>, and <code>matrix_eq_sign_of_compound_eq_one</code> shows $C_2(A)=1$ forces $A=\pm I$. Fermion states use the <a href="#symmetric-exterior-power">exterior power</a>.</p>
<!--P:exterior-algebra--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Wedge products measure oriented areas and volumes: u∧v is the parallelogram of u and v with a sign for its orientation, and it vanishes when the vectors are parallel. A compound matrix records how a linear map scales and turns every coordinate parallelogram at once. The picture omits the setting over general rings and how signs combine in higher degrees. Fidelity: 74/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> For $A=\mathrm{diag}(a,b,c,d)$, $C_2(A)=\mathrm{diag}(ab,ac,ad,bc,bd,cd)$. If $C_2(A)=1$ then $ab=ac$ gives $b=c$; likewise all four entries agree, with square 1, so $A=\pm I$.</p>
<p class="entry-references">Source review: <code>EuclideanSpin.lean</code>, <code>EuclideanCliffordContractionKernel.lean</code>, <code>SpecialUnitaryExteriorSquareAction.lean</code>, <code>SpecialUnitaryExteriorSquareKernel.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/LinearAlgebra/CliffordAlgebra/Contraction.lean" target="_blank" rel="noopener">Mathlib Contraction.lean</a>; <a href="https://en.wikipedia.org/wiki/Exterior_algebra" target="_blank" rel="noopener">Exterior algebra</a>, <a href="https://en.wikipedia.org/wiki/Compound_matrix" target="_blank" rel="noopener">Compound matrix</a>.</p><p>Related: <a href="#determinant">determinant</a> · <a href="#hodge-star">Hodge star</a> · <a href="#special-orthogonal-group">SO(n)</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Special orthogonal group SO(n) and its Lie algebra so(n) {#special-orthogonal-group}

<p class="entry-definition">The <strong>special orthogonal group</strong> $SO(n)$, or rotation group, consists of the real $n\times n$ matrices with $AA^{\mathsf T}=1$ and $\det A=1$. It is the identity component of $O(n)$, a compact Lie group of dimension $n(n-1)/2$ whose Lie algebra $\mathfrak{so}(n)$ is the skew-symmetric matrices. By the <strong>Cartan–Dieudonné theorem</strong> each element of $O(n)$ is a product of at most $n$ orthogonal reflections, each of determinant $-1$, so a rotation uses an even number. For $n&gt;2$ the fundamental group has order 2 and Spin(n) is the universal cover.</p>
<p class="entry-scope"><code>SpecialOrthogonalGroup</code> is this matrix subtype, proved compact; <code>liealgebra_dim'</code> gives the skew matrices dimension $n(n-1)/2$, and <code>SU2_double_covers_SO3</code> a two-to-one surjection $SU(2)\to SO(3)$. <code>exists_even_reflection_factorization</code> transports Mathlib’s Cartan–Dieudonné theorem: each element is a product of an even number, at most $n$, of nonzero-normal <code>reflectionMatrix</code> factors. Givens rotations, each turning one coordinate plane, generate the group (<code>eq_top_of_givens_mem</code>).</p>
<p class="entry-scope">The Clifford <a href="#spin-group-spinor">Spin(n)</a> maps onto it (<code>toSpecialOrthogonal_surjective</code>) with kernel $\{1,-1\}$ for $n&gt;0$ (<code>toSpecialOrthogonal_kernel_set</code>), as a covering map (<code>toSpecialOrthogonal_isCoveringMap</code>). These modules do not prove Spin(n) simply connected.</p>
<!--P:special-orthogonal-group--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Rotations are the rigid motions that fix the origin and keep handedness; each can be built from an even number of mirror flips, at most one per dimension. The picture omits the Lie algebra of infinitesimal rotations and the topology: in SO(3) one full turn is a loop that cannot be shrunk to a point, though two full turns can. Fidelity: 78/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> $-I\in SO(2)$ is a product of two reflections (<code>two_dimensional_nontrivial_factorization</code>).</p>
<p class="entry-references">Source review: <code>SpecialOrthogonalGroup.lean</code>, <code>SpecialOrthogonalReflections.lean</code>, <code>SpecialOrthogonalGivensGeneration.lean</code>, <code>CompactSimple.lean</code>, <code>EuclideanSpinActionKernel.lean</code>, <code>EuclideanSpinCovering.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Analysis/InnerProductSpace/Projection/FiniteDimensional.lean" target="_blank" rel="noopener">Mathlib reflections_generate_dim</a>; <a href="https://en.wikipedia.org/wiki/Orthogonal_group" target="_blank" rel="noopener">Orthogonal group</a>, <a href="https://en.wikipedia.org/wiki/Cartan%E2%80%93Dieudonn%C3%A9_theorem" target="_blank" rel="noopener">Cartan–Dieudonné theorem</a>, <a href="https://en.wikipedia.org/wiki/Givens_rotation" target="_blank" rel="noopener">Givens rotation</a>.</p><p>Related: <a href="#su-n">SU(N)</a> · <a href="#clifford-algebra">Clifford algebra</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Exceptional group G2 (automorphisms of the octonions) {#g2}

<p class="entry-definition"><strong>G2</strong> names the smallest of the five exceptional simple Lie groups. Its compact real form is $\mathrm{Aut}(\mathbb O)$, the invertible real-linear maps of the octonions with $g(xy)=g(x)g(y)$ (Cartan, 1914): a compact, simply connected Lie group of dimension 14 and rank 2 with trivial center. Automorphisms fix 1 and preserve the seven imaginary octonions, so $G_2\subset SO(7)$. The name also covers the complex and split forms and the Lie algebra $\mathfrak g_2$.</p>
<p class="entry-scope"><code>SOConnectivity</code> defines <code>G₂</code> as <code>Octonion.Aut</code>, the invertible continuous linear maps of $\mathbb H\times\mathbb H$ preserving the Cayley–Dickson product. A theorem, <code>instCompactSimpleLieGroupG₂</code>, fills every field of PhysProof’s topological <a href="#compact-simple-lie-group">compact simple Lie group</a> interface: a topological group, compact, path connected, Hausdorff, nonabelian, no small subgroups, and no proper nontrivial connected normal subgroup even without closedness (<code>normal_connected_eq_bot_or_top</code>). The center is trivial (<code>center_aut_eq_bot</code>); each automorphism acts on the imaginary octonions by a 7×7 orthogonal matrix of determinant one (<code>imaginaryMatrix_det_eq_one</code>).</p>
<p class="entry-scope">Not proved for this group: dimension 14, rank 2, a smooth structure (no small subgroups stands in; Gleason–Yamabe is not formalized), a Lie algebra of type $G_2$, simple connectivity, or an embedding into SO(7). In <code>CompactSimple</code>, 14 and 2 are entries of a label table for the abstract Dynkin type, and <code>lieDim</code> is chosen through the axiom <code>compact_simple_classification</code>, whose content does not depend on the group. The name rests on the classical identification.</p>
<!--P:g2--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">G2 collects every rigid turning of the eight octonion directions that leaves the multiplication table intact. Fixing 1 leaves seven imaginary directions, and the table is so rigid that only a 14-dimensional family survives of the 21-dimensional rotations of those seven. The kernel proves that the family is compact and connected, has trivial center and has no proper nontrivial connected normal subgroup; it does not count the 14. Fidelity: 74/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>SOConnectivity.lean</code>, <code>CompactSimple.lean</code> and seven <code>Octonion*.lean</code> modules; <a href="https://math.ucr.edu/home/baez/octonions/node14.html" target="_blank" rel="noopener">Baez, The Octonions §4.1</a>; <a href="https://en.wikipedia.org/wiki/G2_(mathematics)" target="_blank" rel="noopener">G2 (mathematics)</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, guard lines and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition, plus (repair round, 2026-11-18) a #print axioms listing of every cited repository declaration, elaborated against the main checkout's compiled modules at the same revision (axiom-check.json). The review checks the glossary wording against those sources; it does not rebuild the cited modules, replay their proofs independently or confirm imported dependencies.

## Octonions (𝕆) and the Cayley–Dickson construction {#octonions}

<p class="entry-definition">The <strong>octonions</strong> $\mathbb O$ form an eight-dimensional real algebra with unit, conjugation $x\mapsto\bar x$ and a positive norm $|x|^2=x\bar x$ that is multiplicative, $|xy|=|x||y|$, so every nonzero octonion is invertible and there are no zero divisors. The product is neither commutative nor associative, but it is alternative: $x(xy)=(xx)y$ and $(xy)y=x(yy)$. The <strong>Cayley–Dickson construction</strong> doubles an algebra with conjugation: pairs of quaternions with $(a,b)(c,d)=(ac-d^*b,\,da+bc^*)$ give the octonions. By Hurwitz’s theorem $\mathbb R,\mathbb C,\mathbb H,\mathbb O$ are the only normed division algebras over $\mathbb R$.</p>
<p class="entry-scope"><code>OctonionAutomorphism</code> takes <code>Space</code> $=\mathbb H\times\mathbb H$ with exactly that product as <code>mul</code>; Baez writes $(ac-db^*,\,a^*d+cb)$, and $(a,b)\mapsto(a,b^*)$ carries one product to the other. <code>mul</code> is a plain function, neither the componentwise product of pairs nor a Mathlib algebra instance. Proved: dimension 8 (<code>finrank_space</code>), multiplicative norm (<code>normSq_mul</code>), no zero divisors (<code>mul_eq_zero_iff</code>), two-sided inverses (<code>inverse_formula</code>), both alternative laws and an explicit failure of associativity (<code>not_associative</code>). Hurwitz’s theorem is not formalized.</p>
<!--P:octonions--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Each doubling step buys twice the dimensions and gives up a rule: the quaternions give up commutativity, the octonions give up associativity but keep a multiplicative length, so division still works. The next doubling, the sedenions, loses division as well. The picture says what is lost, not why the norm survives. Fidelity: 80/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> With $\ell=(0,1)$: $(ij)\ell=(0,k)$ but $i(j\ell)=(0,-k)$.</p>
<p class="entry-references">Source review: <code>OctonionAutomorphism.lean</code>; <a href="https://math.ucr.edu/home/baez/octonions/node5.html" target="_blank" rel="noopener">Baez, The Octonions §2.2</a>; <a href="https://en.wikipedia.org/wiki/Cayley%E2%80%93Dickson_construction" target="_blank" rel="noopener">Cayley–Dickson construction</a>; <a href="https://en.wikipedia.org/wiki/Octonion" target="_blank" rel="noopener">Octonion</a>.</p><p>Related: <a href="#complex-numbers">complex numbers</a> · <a href="#normed-space">normed space</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, guard lines and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition, plus (repair round, 2026-11-18) a #print axioms listing of every cited repository declaration, elaborated against the main checkout's compiled modules at the same revision (axiom-check.json). The review checks the glossary wording against those sources; it does not rebuild the cited modules, replay their proofs independently or confirm imported dependencies.

## Quaternions (ℍ) and unit quaternions {#quaternions}

<p class="entry-definition">The <strong>quaternions</strong> $\mathbb H$ are the numbers $q=a+bi+cj+dk$ with real $a,b,c,d$ and Hamilton’s rules $i^2=j^2=k^2=ijk=-1$, so $ij=k=-ji$. They form a four-dimensional real associative division algebra that is not commutative. The conjugate is $\bar q=a-bi-cj-dk$, and $|q|^2=q\bar q=a^2+b^2+c^2+d^2$ is multiplicative. The unit quaternions form the sphere $S^3$ as a group isomorphic to $SU(2)$, which double-covers the rotation group $SO(3)$. By Frobenius’s theorem $\mathbb R$, $\mathbb C$ and $\mathbb H$ are the only finite-dimensional associative real division algebras.</p>
<p class="entry-scope">Mathlib’s <code>Quaternion ℝ</code> (ℍ) has a squared norm and a division-ring instance. <code>QuaternionSphere</code> makes its unit sphere a nonabelian analytic Lie group, a concrete fibre for the fibre-bundle modules. The octonion modules also build on ℍ: the octonion automorphisms fixing ℍ pointwise are exactly $(a,b)\mapsto(a,qb)$ for unit $q$ (<code>quaternionFixerHomeomorph</code>). <code>SU2Sphere</code> implements Hamilton’s product on $\mathbb R^4$ separately (<code>quatMul</code>) and proves that SU(2) is isomorphic to $S^3$ as a group (<code>mulEquivSphere</code>) and as a space (<code>homeomorphSphere</code>).</p>
<p class="entry-scope">Under $x\mapsto a\,x\,\bar b$, SU(2)×SU(2) maps onto SO(4) (<code>quaternionAction_surjective</code>) with kernel exactly the two diagonal signs (<code>quaternionAction_eq_one_iff</code>). No in-tree theorem links <code>quatMul</code> to Mathlib’s ℍ, and Frobenius’s theorem is not formalized in PhysProof.</p>
<!--P:quaternions--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Unit complex numbers turn the plane; unit quaternions turn three-dimensional space, but each rotation is represented twice, by q and −q, and the order of two turns matters, as with a book turned about two different axes. The picture omits the four-dimensional action of a pair of unit quaternions. Fidelity: 78/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> $q=\tfrac12(1+i+j+k)$ has $|q|=1$ and $q^3=-1$.</p>
<p class="entry-references">Source review: <code>SU2Sphere.lean</code>, <code>SpecialUnitaryQuaternionAction.lean</code>, <code>SpecialUnitaryQuaternionSurjective.lean</code>, <code>OctonionQuaternionStabilizer.lean</code>, <code>QuaternionSphere.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Algebra/Quaternion.lean" target="_blank" rel="noopener">Mathlib Quaternion.lean</a>; <a href="https://en.wikipedia.org/wiki/Quaternion" target="_blank" rel="noopener">Quaternion</a>.</p><p>Related: <a href="#complex-numbers">complex numbers</a> · <a href="#su-n">special unitary group</a> · <a href="#spin-group-spinor">spin group</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, guard lines and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition, plus (repair round, 2026-11-18) a #print axioms listing of every cited repository declaration, elaborated against the main checkout's compiled modules at the same revision (axiom-check.json). The review checks the glossary wording against those sources; it does not rebuild the cited modules, replay their proofs independently or confirm imported dependencies.

## Cluster state (graph state) {#cluster-state}

<p class="entry-definition">A <strong>graph state</strong> puts a qubit at each vertex of a graph, prepares every qubit in $|+\rangle=(|0\rangle+|1\rangle)/\sqrt2$ and applies a controlled-Z gate along every edge; equivalently it is the joint $+1$ eigenvector of the operators $X_v\prod_{w\sim v}Z_w$, one per vertex. A <strong>cluster state</strong> is a graph state on a connected piece of a lattice, such as a chain or a square grid, and serves as the resource of one-way quantum computation. The four-qubit chain state is locally equivalent to $\tfrac12(|0000\rangle+|0011\rangle+|1100\rangle-|1111\rangle)$ and not to the <a href="#ghz">GHZ state</a>. The name is unrelated to the <a href="#clustering-of-correlations">cluster property</a> and the <a href="#cluster-expansion">cluster expansion</a>.</p>
<p class="entry-scope">PhysProof has one such vector, not the general construction. On a $3\times3$ qubit grid, <code>threeBoxClusterState</code> is $\tfrac12(|0000\rangle+|0011\rangle+|1100\rangle-|1111\rangle)$ on one active site in each region F, G, H, K of a partition, with the other five sites in $|0\rangle$. Two Bell blocks and one CZ prepare it (<code>threeBoxClusterCircuit_prepares</code>), and $I_3(F{:}G{:}H)=-\log 2$, where the GHZ control is positive (<code>threeBoxCluster_tripartiteInformation_neg</code>). Reading it as the chain state, up to Hadamards on the F and K sites, is this review’s check, not a Lean theorem. Further <code>GridThreeBoxCluster</code> modules build on this fixed vector; the library has no general graph-state or stabilizer formalism.</p>
<!--P:cluster-state--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Draw a graph, put a coin balanced between heads and tails on every dot, and add one phase kick across every drawn line: the drawing is the recipe. Measuring dots one at a time then steers what remains, which is how one-way computation spends the state. The picture hides that different drawings can give equivalent states. Fidelity: 68/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>GridThreeBoxClusterControls.lean</code>, <code>GridThreeBoxClusterCircuit.lean</code>, <code>GridThreeBoxBellControls.lean</code>, <code>GridThreeBoxGHZControls.lean</code>; <a href="https://en.wikipedia.org/wiki/Cluster_state" target="_blank" rel="noopener">Cluster state</a>, <a href="https://en.wikipedia.org/wiki/Graph_state" target="_blank" rel="noopener">Graph state</a>, <a href="https://arxiv.org/abs/quant-ph/0405119" target="_blank" rel="noopener">Scarani et al. 2004</a>.</p><p>Related: <a href="#entanglement">entanglement</a> · <a href="#quantum-error-correcting-code">quantum error-correcting code</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Maximally entangled state / Bell pair {#maximally-entangled-state}

<p class="entry-definition">A pure state of two systems of dimensions $d\le d'$ is <strong>maximally entangled</strong> when the reduced <a href="#density-operator">density operator</a> of the smaller system is maximally mixed, $I/d$: its $d$ Schmidt coefficients all equal $d^{-1/2}$ and its <a href="#vn-entropy">von Neumann entropy</a> is the maximum, $\log d$. A standard example is $d^{-1/2}\sum_i|i\rangle|i\rangle$. The four two-qubit <strong>Bell states</strong> $(|00\rangle\pm|11\rangle)/\sqrt2$ and $(|01\rangle\pm|10\rangle)/\sqrt2$ are maximally entangled and form an orthonormal basis, the Bell basis; two qubits in one of them are a Bell pair (EPR pair).</p>
<p class="entry-scope"><code>GridEdgeBell</code> prepares a Bell pair on any grid edge by Hadamard then CNOT (<code>edgeBellGate_prepares</code>); each endpoint has entropy $\log 2$. <code>GridBellLayer</code> places Bell pairs on any list of disjoint edges, and that output is the unique gapped ground state of an explicit onsite/edge model. <code>GridMaximalCut</code> gives, for every cut with equally many sites on each side, a state of entropy $|A|\log q$ (<code>exists_maximalCut_state</code>) from an arbitrary pairing of configurations, not a product of Bell pairs.</p>
<p class="entry-scope">Half-grid maximal-cut states defeat any linear boundary bound valid for all states (<code>GridAllStateAreaObstruction</code>); no Hamiltonian or gap is asserted for them, and the gapped <a href="#entanglement-area-law">entanglement area law</a> target <code>uniform_area_law_unconditional</code> remains open.</p>
<!--P:maximally-entangled-state--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Like two sealed envelopes holding matching random cards: either one alone is a fair coin, yet opened together they always agree. The picture breaks exactly where entanglement matters: a Bell pair keeps its perfect correlation when both halves are measured in the same rotated basis, which pre-printed cards cannot do. Fidelity: 65/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>GridEdgeBell.lean</code>, <code>GridBellLayer.lean</code>, <code>GridMaximalCut.lean</code>, <code>GridAllStateAreaObstruction.lean</code>, <code>GridAreaLaw.lean</code>; <a href="https://en.wikipedia.org/wiki/Bell_state" target="_blank" rel="noopener">Bell state</a>, <a href="https://en.wikipedia.org/wiki/Quantum_entanglement" target="_blank" rel="noopener">Quantum entanglement</a>.</p><p>Related: <a href="#entanglement">entanglement</a> · <a href="#schmidt-decomposition">Schmidt decomposition</a> · <a href="#bell-theorem">Bell’s theorem</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Parent Hamiltonian {#parent-hamiltonian}

<p class="entry-definition">A <strong>parent Hamiltonian</strong> of a given state is a <a href="#hamiltonian">Hamiltonian</a>, usually a sum of local terms, that has the state as a <a href="#ground-state-vacuum">ground state</a>. It is frustration-free when the state minimizes every term separately; uniqueness of the ground state and a <a href="#spectral-gap">spectral gap</a> are further properties. Injective matrix product states have local, frustration-free, gapped parents with the state as unique ground state. Without locality the question is empty: $I-|\Omega\rangle\langle\Omega|$ has any unit vector $\Omega$ as unique ground state with gap one.</p>
<p class="entry-scope"><code>GridParentHamiltonian</code> builds that projector for every normalized grid vector (<code>parentHamiltonian_uniqueGround</code>); <code>GridGapOnlyAreaObstruction</code> uses it to show that a unit gap and bounded norm alone give no linear entropy-boundary bound. Local parents with unique ground state and gap at least one exist for disjoint Bell pairs (<code>bellLayerState_local_ground</code>, onsite/edge terms) and for the cluster vector (<code>threeBoxClusterGround_ground_gap</code>, nine commuting projectors on at most three sites).</p>
<p class="entry-scope">No onsite/nearest-neighbour model with positive gap has an opposite-corner Bell pair on a $2\times2$ grid as unique ground state (<code>oppositeCornerBell_no_positive_gap_local_ground</code>), and no Hermitian sum of terms on at most two sites has the cluster vector as unique ground state (<code>threeBoxCluster_twoBody_not_uniqueGround</code>). These finite exact results neither prove nor refute the <a href="#entanglement-area-law">entanglement area law</a> target <code>uniform_area_law_unconditional</code>.</p>
<!--P:parent-hamiltonian--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Every lock has some key cut exactly for it, so owning a key proves nothing. The real question is whether a key made from a small standard blank, a few local terms, opens this lock and no other. The picture omits the gap, which measures how firmly the wrong keys are refused. Fidelity: 75/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>GridParentHamiltonian.lean</code>, <code>GridGapOnlyAreaObstruction.lean</code>, <code>GridBellLayer.lean</code>, <code>GridThreeBoxClusterGround.lean</code>, <code>GridBellGapObstruction.lean</code>, <code>GridThreeBoxClusterTwoBody.lean</code>, <code>GridState.lean</code>, <code>GridAreaLaw.lean</code>; <a href="https://arxiv.org/abs/1210.6613" target="_blank" rel="noopener">Fernández-González et al. 2012</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Perfect tensor (absolutely maximally entangled state) {#perfect-tensor}

<p class="entry-definition">A tensor with $2n$ legs of equal dimension is <strong>perfect</strong> when, for every split of its legs into a set $A$ and its complement with $|A|\le|A^c|$, it is proportional to an isometry from $A$ to $A^c$. Read as a pure state of $2n$ parties, any $n$ of them are then maximally entangled with the other $n$, and every set of at most $n$ parties has a maximally mixed reduced state; such states are called absolutely maximally entangled. Perfect tensors are the building blocks of the HaPPY holographic codes.</p>
<p class="entry-scope"><code>FourQutritPerfectTensor</code> builds one case, four qutrit legs with amplitude $1/3$ on the nine words $(i,j,i+j,i+2j)$ over $\mathbb Z/3$: both sides of all three balanced cuts are maximally mixed (<code>all_balanced_marginals</code>), so are the four one-site marginals (<code>all_single_marginals</code>), and each balanced flattening rescaled by 3 is unitary. <code>ThreeQutritErasureCode</code> uses it as a one-to-three encoder. <code>TwoPerfectTensorContraction</code> joins two copies along one bond and matches two boundary entropies to min-cut times $\log 3$ (<code>two_cut_entropy_identity</code>); a product-state control shows the graph alone does not fix them.</p>
<p class="entry-scope">No general perfect-tensor predicate, tiling or network theorem is proved, and the <a href="#tensor-network">HaPPY code</a> record’s perfection premise is still the opaque <code>IsPerfectHaPPY</code>, supplied by the axiom <code>IsPerfectHaPPY.placeholder</code>; these constructions do not discharge it.</p>
<!--P:perfect-tensor--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Four keepers share a secret so evenly that any two keepers’ notes look like pure noise, yet any two together fix the other two exactly. That picture is classical; the tensor also keeps every phase coherent, which is why reading one leg as input gives a quantum code rather than a classical one. Fidelity: 72/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>FourQutritPerfectTensor.lean</code>, <code>TwoPerfectTensorContraction.lean</code>, <code>ThreeQutritErasureCode.lean</code>, <code>TensorNetwork.lean</code>; <a href="https://arxiv.org/abs/1503.06237" target="_blank" rel="noopener">Pastawski–Yoshida–Harlow–Preskill 2015</a>.</p><p>Related: <a href="#quantum-error-correcting-code">quantum error-correcting code</a> · <a href="#holographic-entropy">Ryu-Takayanagi</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Haar measure {#haar-measure}

<p class="entry-definition">A <strong>Haar measure</strong> on a locally compact Hausdorff group $G$ is a nonzero regular Borel measure that is finite on compact sets and invariant under left translation, $\mu(gS)=\mu(S)$. Haar’s theorem gives existence and uniqueness up to a positive constant. On a compact group the total mass is finite, so there is exactly one Haar probability measure, and it is also right-invariant. <a href="#measure-theory">Lebesgue measure</a> is a Haar measure on $(\mathbb R^n,+)$.</p>
<p class="entry-scope"><code>suHaar N</code> is Mathlib’s <code>haarMeasure</code> normalized on the whole group $SU(N)$: total mass one is proved (<code>suHaar_univ</code>), and right invariance follows from uniqueness of probability Haar (<code>suHaar_right_invariant</code>). <code>configMeasure N E</code> is its product over a finite edge set, the base measure of the Wilson <a href="#gibbs-measure">Gibbs measure</a>; site gauge transformations of the periodic lattice preserve it (<code>measurePreserving_siteGauge_haar</code>). <code>normalizedHaar G</code> is the same normalization for any compact group.</p>
<p class="entry-scope">Mathlib’s <code>Measure.haar</code> instead gives mass one to a choice-selected compact set, so its total mass on a compact group is not determined; these modules normalize on the whole group. The products are finite: the reviewed modules construct no infinite-volume or continuum gauge-field measure.</p>
<!--P:haar-measure--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Haar measure is the uniform distribution on a group: shifting everything by one group element moves no probability, so no element is favoured. Drawing a random SU(2) link “uniformly” means drawing from it. The picture fails on a non-compact group such as the real line, which has no uniform probability, only an invariant measure of infinite total mass. Fidelity: 82/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> On the circle group the normalized Haar measure is $d\theta/2\pi$. <code>su2_lattice_anchor</code> checks total mass one for $SU(2)$ on eight edges, the edge count of the $2\times2$ periodic lattice.</p>
<p class="entry-references">Source review: <code>WilsonConfiguration.lean</code>, <code>WilsonTorusGaugeMeasure.lean</code>, <code>MassGapFromLattice.lean</code>; <a href="https://en.wikipedia.org/wiki/Haar_measure" target="_blank" rel="noopener">Haar measure</a>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/MeasureTheory/Measure/Haar/Basic.lean" target="_blank" rel="noopener">Mathlib Haar/Basic.lean</a>.</p><p>Related: <a href="#gibbs-measure">Gibbs measure</a> · <a href="#lattice-gauge">lattice gauge theory</a> · <a href="#compact-simple-lie-group">compact simple Lie group</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Jentzsch’s theorem (Perron–Frobenius for positivity-improving operators) {#jentzsch-theorem}

<p class="entry-definition">The <strong>Perron–Frobenius theorem</strong>: a square matrix with strictly positive entries has a simple positive eigenvalue $r$ with a positive eigenvector, exceeding the modulus of every other eigenvalue (for irreducible nonnegative matrices, other eigenvalues of modulus $r$ can occur). <strong>Jentzsch’s theorem</strong> carries this to integral operators with positive kernel. In operator form, $T$ on real $L^2(X,\mu)$ is <em>positivity-improving</em> if every nonzero $f\ge0$ goes to $Tf&gt;0$ a.e.; then an eigenvalue $\|T\|$ is simple, with an a.e. strictly positive eigenvector.</p>
<p class="entry-scope"><code>IsPositivityImproving.topEigenspace_simple</code> proves that simplicity from positivity improvement alone, given one nonzero eigenvector for $\|T\|$. For compact self-adjoint $T\neq0$, <code>jentzsch_of_positivityImproving</code> adds existence, an a.e. positive unit eigenvector $v_0$ and $|\lambda|&lt;\|T\|$ for every eigenvector orthogonal to it; <code>jentzsch_uniformGap_of_positivityImproving</code> adds one bound $\delta&lt;\|T\|$ on $v_0^\perp$. Positivity-preserving is not enough: the identity on two points has a two-dimensional top eigenspace.</p>
<p class="entry-scope">The only lattice-gauge operator proved positivity-improving at this revision is the link-reflection Gram operator of the Wilson weight on the 4D side-four torus, $\beta\ge0$ (<code>realTransfer_isPositivityImproving</code>); <code>wilsonGram_groundState</code> gives it a simple a.e.-positive top eigenvector with every other eigenvalue strictly below $\|T\|$. It is not the <a href="#transfer-matrix">transfer matrix</a>, no gap size is estimated, and no Yang–Mills mass gap follows.</p>
<!--P:jentzsch-theorem--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">If every part of a system passes some influence to every other part, the most persistent pattern cannot split into a positive camp and a negative camp: merging the camps scores at least as well, so the top pattern has one sign everywhere, and two one-signed patterns are never orthogonal, so there is only one. The picture suggests mixing over time; the theorem is an inequality about one fixed operator. Fidelity: 74/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PerronFrobenius.lean</code>, <code>JentzschSimplicity.lean</code>, <code>WilsonTransferL2Real.lean</code>, <code>WilsonGramPerronFrobenius.lean</code>; <a href="https://en.wikipedia.org/wiki/Perron%E2%80%93Frobenius_theorem" target="_blank" rel="noopener">Perron–Frobenius theorem</a>.</p><p>Related: <a href="#eigenvalue-eigenvector">eigenvalue</a> · <a href="#compact-operator">compact operator</a> · <a href="#reflection-positivity">reflection positivity</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Minlos’s theorem (Bochner–Minlos theorem) {#minlos-theorem}

<p class="entry-definition"><strong>Minlos’s theorem</strong> (Bochner–Minlos): on a nuclear space $A$, every continuous positive-definite functional $C$ with $C(0)=1$ is the Fourier transform of a unique probability measure $\mu$ on the dual $A'$: $C(f)=\int e^{i\omega(f)}\,d\mu(\omega)$. It is used to build probability measures on spaces of distributions; the Gaussian case $C(f)=e^{-\|f\|^2/2}$ gives the white-noise measure.</p>
<p class="entry-scope"><code>minlos_extension</code> starts from a <code>CylindricalMeasure</code>, a linearly consistent family of finite-dimensional marginals, rather than from a bare functional, so the finite-dimensional Bochner step is avoided. If its characteristic functional is continuous and the separable space $E$ satisfies <code>IsHilbertNuclear</code> (countably many Hilbertian seminorms generating the topology, with Hilbert–Schmidt inclusions), some probability measure on <code>WeakDual ℝ E</code> has exactly those marginals, unique by <code>eq_of_extends</code>. The σ-algebra is the cylinder σ-algebra, not a Borel one.</p>
<p class="entry-scope">The spaces proved <code>IsHilbertNuclear</code> at this revision are $\mathbb R$ and the rapidly decreasing sequences $s$ (<code>isHilbertNuclear_rapidDecrease</code>). On such spaces <code>minlos_gaussian</code> gives the centred Gaussian with characteristic functional $e^{-B(f,f)/2}$ for a symmetric positive semidefinite form $B$ with continuous $f\mapsto B(f,f)$. Schwartz space is not shown nuclear (no Hermite isomorphism $\mathcal S(\mathbb R)\cong s$), so no free-field measure on tempered distributions follows yet.</p>
<!--P:minlos-theorem--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A characteristic functional answers every question of the form “what is the average of exp(i times measurement f)?”. Minlos says that on a nuclear space a consistent, continuous set of answers comes from one genuine random linear functional. Nuclearity keeps that random object a functional on the test space instead of something too rough to evaluate. Fidelity: 70/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>Minlos.lean</code>, <code>CylindricalBasic.lean</code>, <code>CylindricalExtension.lean</code>, <code>GaussianCylindrical.lean</code>, <code>MinlosSupport.lean</code>, <code>RapidDecreaseNuclear.lean</code>; <a href="https://en.wikipedia.org/wiki/Nuclear_space" target="_blank" rel="noopener">Nuclear space</a>.</p><p>Related: <a href="#characteristic-function">characteristic function</a> · <a href="#gaussian-measure">Gaussian measure</a> · <a href="#schwartz-space">Schwartz space</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## White noise (Gaussian white noise) {#white-noise}

<p class="entry-definition"><strong>White noise</strong> is a random signal whose values at distinct times or indices have mean zero, a common variance and no correlation, so its power spectrum is flat. In <strong>Gaussian white noise</strong> the values are jointly Gaussian, hence independent. In continuous time it is not a function: Gaussian white noise on $\mathbb R$ is a random tempered distribution $w$ with $\mathbb E\,e^{i\langle w,\varphi\rangle}=e^{-\|\varphi\|_2^2/2}$ and formal covariance $\delta(t-s)$; its law exists and is unique by the Bochner–Minlos theorem.</p>
<p class="entry-scope"><code>whiteNoise_exists</code> and <code>whiteNoise_unique</code> give exactly one probability measure on the dual $s'$ of the rapidly decreasing sequences (cylinder σ-algebra) whose finite marginals are the centred Gaussians with covariance <code>ell2Cov</code> $(f,g)=\sum_n f_ng_n$; its characteristic functional is $e^{-\sum_n f_n^2/2}$. This is discrete white noise. That the coordinates $\omega(\delta_n)$ are independent standard Gaussians is the classical reading, not a stated theorem, and nothing carries the measure to $\mathcal S'(\mathbb R)$.</p>
<p class="entry-scope">The phrase is also used loosely: <code>noisyZ</code> is an equal mixture of a Z-basis record state and the maximally mixed two-qubit state, and the coin net in <code>HKClustering/WhiteNoise.lean</code> puts independent fair coins at the points of Minkowski space. Neither is the Gaussian measure above.</p>
<!--P:white-noise--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">White noise is static with no memory: the hiss at one instant says nothing about the next, and every pitch is equally loud. The picture fails in continuous time, where a single instant would have infinite variance; only averages against test functions are genuine random numbers. Fidelity: 80/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>RapidDecreaseWhiteNoise.lean</code>, <code>RapidDecreaseNuclear.lean</code>, <code>GaussianCylindrical.lean</code>, <code>WhiteNoise.lean</code>, <code>SpectrumBroadcastPointerAlgebra.lean</code>; <a href="https://en.wikipedia.org/wiki/White_noise" target="_blank" rel="noopener">White noise</a>; <a href="https://en.wikipedia.org/wiki/Nuclear_space" target="_blank" rel="noopener">Nuclear space</a>.</p><p>Related: <a href="#gaussian-measure">Gaussian measure</a> · <a href="#characteristic-function">characteristic function</a> · <a href="#distribution">distribution theory</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Holevo quantity (Holevo χ) and the Holevo bound {#holevo-quantity}

<p class="entry-definition">For an ensemble preparing $\rho_i$ with probability $p_i$, the <strong>Holevo quantity</strong> is $\chi=S\big(\sum_ip_i\rho_i\big)-\sum_ip_iS(\rho_i)$, with $S$ the <a href="#vn-entropy">von Neumann entropy</a>; it is the quantum <a href="#mutual-information">mutual information</a> between label and system in $\sum_ip_i|i\rangle\langle i|\otimes\rho_i$. <strong>Holevo’s theorem</strong>: the classical mutual information between the label and the outcome of any measurement is at most $\chi$, which is itself at most $\log d$ in dimension $d$.</p>
<p class="entry-scope">PhysProof defines <code>holevoInformation</code> for finite ensembles in nats and proves it equals the cq mutual information (<code>cq_mutualInfo_eq_holevo</code>). For every finite POVM the label–outcome information $I$ obeys $0\le I\le\chi\le H(p)$, with $H(p)$ the prior’s <a href="#shannon-entropy">Shannon entropy</a> (<code>measuredInformation_bounds</code>; the Holevo step uses an explicit dilation and the dependency’s strong subadditivity). Accessible information is not defined. The top end is characterized: $\chi=H(p)$, equivalently some POVM reads out $H(p)$, exactly when records with nonzero prior have orthogonal supports (<code>cq_mutualInfo_eq_pointerEntropy_iff</code>, <code>exists_saturating_povm_iff</code>). When a measurement attains $\chi$ itself is not characterized. The <code>hHolevo</code> premise of <code>redundancy_le_of_capacity_classical</code> is an assumed profile inequality, not this theorem.</p>
<!--P:holevo-quantity--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A sender writes a message by choosing which state to prepare. The Holevo quantity is how much the uncertainty of the mixture drops once the label is known, and Holevo’s theorem says no reading of the system recovers more than that drop: a qubit is a one-page letter that carries at most one bit. The picture hides that the best reading can fall short of the bound and that the bound does not name the best reading. Fidelity: 72/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> Two orthogonal qubit records with equal priors have $\chi=\ln2$; choosing a $Z$ or $X$ readout by a fair coin extracts only $\tfrac12\ln2$ (<code>halfZX_information_control</code>).</p>
<p class="entry-references">Source review: <code>FiniteQuantumHolevoSaturation.lean</code>, <code>FiniteQuantumPOVMInformation.lean</code>, <code>ObjectivitySharpness.lean</code>; <a href="https://cs.uwaterloo.ca/~watrous/TQI/TQI.5.pdf" target="_blank" rel="noopener">Watrous, TQI ch. 5</a>; <a href="https://en.wikipedia.org/wiki/Holevo%27s_theorem" target="_blank" rel="noopener">Holevo’s theorem</a>.</p><p>Related: <a href="#quantum-darwinism">quantum Darwinism</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, docstrings and module headers at the recorded revision, of the Lean-QuantumInfo dependency files at the revision pinned in lake-manifest.json (read from the local package checkout), plus the external pages fetched on 2026-11-18 for the general definitions. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## POVM (positive operator-valued measure) {#povm}

<p class="entry-definition">A <strong>POVM</strong> with finitely many outcomes is a family of positive semidefinite operators $E_x$ (effects) with $\sum_x E_x=1$; measuring a <a href="#density-operator">density operator</a> $\rho$ gives outcome $x$ with probability $\operatorname{tr}(\rho E_x)$. A <a href="#observable-measurement">projective measurement</a> is the case where every effect is a projection. A POVM may have more outcomes than the dimension, and Naimark’s theorem realizes it as a projective measurement on a larger space. The effects fix the outcome law, not the state after measurement.</p>
<p class="entry-scope">PhysProof uses the Lean-QuantumInfo structure <code>POVM X d</code>: a finite outcome type, a finite dimension, and <code>POVM.measure</code> for the outcome law. The quantum Darwinism modules build binary POVMs from one effect (<code>effectPOVM</code>), merge outcomes through a function (<code>coarsePOVM</code>) and prove a square-root isometric dilation whose outcome marginal is the Born law (<code>povmDilation_isometry</code>, <code>povmEmbedded_retained</code>). <code>projectiveDiscord</code> optimizes over rank-one projective bases only, not POVMs. Continuous outcome spaces are not covered.</p>
<!--P:povm--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A POVM turns a quantum state into weighted dice: each outcome owns a positive weight operator, the weights add up to the whole, and the state sets the odds. A sharp question splits the space into perpendicular rooms; a POVM may use overlapping, blurred rooms, which can serve some tasks better. The picture leaves out what happens to the system afterwards. Fidelity: 75/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> Flip a fair coin, then measure a qubit in the $Z$ or $X$ basis: the four effects $\tfrac12|0\rangle\langle0|$, $\tfrac12|1\rangle\langle1|$, $\tfrac12|{+}\rangle\langle{+}|$, $\tfrac12|{-}\rangle\langle{-}|$ form a POVM that is neither projective nor commuting (<code>halfZX_operator_control</code>).</p>
<p class="entry-references">Source review: <code>FiniteQuantumRecordDiscrimination.lean</code>, <code>FiniteQuantumPOVMInformation.lean</code>, <code>FiniteQuantumPOVMDecoding.lean</code>, <code>FiniteQuantumProjectiveDiscord.lean</code>; <a href="https://cs.uwaterloo.ca/~watrous/TQI/TQI.2.pdf" target="_blank" rel="noopener">Watrous, TQI ch. 2</a>; <a href="https://en.wikipedia.org/wiki/POVM" target="_blank" rel="noopener">POVM</a>.</p><p>Related: <a href="#born-rule">Born rule</a> · <a href="#cptp-map">quantum channel</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, docstrings and module headers at the recorded revision, of the Lean-QuantumInfo dependency files at the revision pinned in lake-manifest.json (read from the local package checkout), plus the external pages fetched on 2026-11-18 for the general definitions. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Trace distance and the Helstrom measurement {#trace-distance-helstrom}

<p class="entry-definition">The <strong>trace distance</strong> of two density operators is $T(\rho,\sigma)=\tfrac12\|\rho-\sigma\|_1$, half the sum of the absolute eigenvalues of $\rho-\sigma$. It lies in $[0,1]$, equals 1 exactly for orthogonal supports, and for states diagonal in one basis is the <a href="#total-variation-distance">total variation distance</a> of the diagonals. The Holevo–Helstrom theorem: given $\rho_0$ or $\rho_1$ with priors $\lambda,1-\lambda$, every measurement guesses right with probability at most $\tfrac12+\tfrac12\|\lambda\rho_0-(1-\lambda)\rho_1\|_1$, attained by a projective <strong>Helstrom measurement</strong>; with equal priors this is $(1+T)/2$.</p>
<p class="entry-scope">PhysProof uses Lean-QuantumInfo’s <code>TrDistance</code> on finite-dimensional states and proves the equal-prior case: <code>binarySuccess_isGreatest</code> makes $(1+T)/2$ the greatest binary-POVM success, attained by <code>helstromPOVM</code>, whose accepting effect projects onto the nonnegative eigenspace of $\rho-\sigma$. <code>traceDistance_le_one</code> and <code>state_traceDistance_triangle</code> are proved without the dependency’s admitted trace-norm lemma. The spectrum-broadcast approximations state errors in this distance, e.g. $T\le\sqrt C$ for a conditional correlation $C$ in nats (<code>quantum_approximation</code>); the opaque <code>StrongQDImpliesApproxSBS</code> is unchanged.</p>
<!--P:trace-distance-helstrom--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">You are handed one of two sealed boxes and may make one well-chosen inspection. The trace distance is the largest gap in odds any inspection can open between the two boxes; the Helstrom measurement is an inspection that opens it fully. The picture hides that the best inspection depends on both states and that only a single copy is examined. Fidelity: 74/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> Qubits with Bloch vectors $(0,0,\tfrac12)$ and $(\tfrac12,0,0)$ do not commute; $T=\sqrt2/4\approx0.354$ and the best equal-prior guess is right with probability $\approx0.677$ (<code>mixed_noncommuting_control</code>).</p>
<p class="entry-references">Source review: <code>FiniteQuantumRecordDiscrimination.lean</code>, <code>FiniteQuantumPerfectRecords.lean</code>, <code>SpectrumBroadcastPointerDephasing.lean</code>, <code>SpectrumBroadcastDiagonalApproximation.lean</code>, <code>SpectrumBroadcastQuantumApproximation.lean</code>, <code>SpectrumBroadcast.lean</code>; <a href="https://cs.uwaterloo.ca/~watrous/TQI/TQI.3.pdf" target="_blank" rel="noopener">Watrous, TQI ch. 3</a>; <a href="https://en.wikipedia.org/wiki/Trace_distance" target="_blank" rel="noopener">Trace distance</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements, docstrings and module headers at the recorded revision, of the Lean-QuantumInfo dependency files at the revision pinned in lake-manifest.json (read from the local package checkout), plus the external pages fetched on 2026-11-18 for the general definitions. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Klein–Gordon equation {#klein-gordon-equation}

<p class="entry-definition">The <strong>Klein–Gordon equation</strong> $\partial_t^2\phi-\nabla^2\phi+m^2\phi=0$, often written $(\Box+m^2)\phi=0$ with $\Box=\partial_t^2-\nabla^2$ (units $\hbar=c=1$; restored, $\partial_t^2$ gains $1/c^2$ and $m^2$ becomes $m^2c^2/\hbar^2$), is the relativistic wave equation of a free spin-0 field of mass $m$. A plane wave $e^{-i(Et-\vec p\cdot\vec x)}$ solves it exactly when $E^2=|\vec p|^2+m^2$, so the spacetime Fourier transform of a solution lies on the mass shell, with positive- and negative-frequency parts on its two sheets. For $m=0$ it is the ordinary wave equation.</p>
<p class="entry-scope">In Mathlib’s Fourier convention (phase $e^{2\pi i\langle x,\xi\rangle}$) the mass term becomes $(2\pi m)^2$: <code>kleinGordon</code> is $\partial_0^2-\sum_i\partial_i^2+(2\pi m)^2$ on real Schwartz test functions. The equation is derived, not assumed: tests <code>kleinGordon</code> $f$ have zero Fourier restriction to the positive mass shell (<code>restriction_kleinGordon</code>), so the positive-frequency and Pauli–Jordan distributions annihilate them (<code>distribution_kleinGordon</code>), and the classical field built from a spatial Schwartz amplitude satisfies the pointwise equation with mass $2\pi m$ (<code>classicalSolution_kleinGordon</code>). Solving the equation does not by itself give causal support; that needs Cauchy data and uniqueness.</p>
<!--P:klein-gordon-equation--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A taut string obeys the wave equation. The mass term acts as if every point of the string were also tied to its rest position by a spring, so waves get a lowest frequency, set by m, and frequency and wavenumber obey E² = p² + m². The picture is classical: it leaves out that the quantum field is operator-valued and that negative-frequency solutions are reinterpreted rather than discarded. Fidelity: 76/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PauliJordanWaveEquation.lean</code>, <code>PauliJordanClassicalSolution.lean</code>, <code>ScalarMassShell.lean</code>; <a href="https://en.wikipedia.org/wiki/Klein%E2%80%93Gordon_equation" target="_blank" rel="noopener">Klein–Gordon equation</a>.</p><p>Related: <a href="#free-field">free field</a> · <a href="#schrodinger-equation">Schrödinger equation</a> · <a href="#distribution">distribution theory</a> · <a href="#schwartz-space">Schwartz space</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, structure fields, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Mass shell (mass hyperboloid) {#mass-shell}

<p class="entry-definition">The <strong>mass shell</strong> of a particle of mass $m&gt;0$ is the set of four-momenta with $p_0^2-|\vec p|^2=m^2$ (units $c=1$; in signature $(-,+,+,+)$ it reads $\langle p,p\rangle=-m^2$), a two-sheeted hyperboloid. Its positive-energy sheet is the graph $p_0=\omega(\vec p)=\sqrt{|\vec p|^2+m^2}$ over 3-momentum; time-orientation-preserving Lorentz transformations map it to itself, and $d^3p/(2\omega)$ is, up to normalization, the invariant measure on it. For $m=3$, the boost along $x^1$ with $\cosh\eta=5/3$ takes the rest momentum $(3,0,0,0)$ to $(5,4,0,0)$. Momenta of real particles are on shell; virtual particles are off shell.</p>
<p class="entry-scope">PhysProof charts the positive sheet by $\vec p\in\mathbb R^3$: <code>onShellEnergy</code> is $\omega$, with $\omega^2=\|\vec p\|^2+m^2$ (<code>onShellEnergy_sq</code>); <code>massShellEmbed</code> sends $\vec p$ to $(\omega,\vec p)$, and <code>massShellMeasure</code> has density $1/(2\omega)$; <code>OneParticleSpace</code> is $L^2$ of it. The set <code>massShell</code> is all of $\mathbb R^3$, the chart domain. <code>shell_shellMap</code> proves that each restricted Lorentz matrix keeps $(\omega(\vec p),\vec p)$ on the sheet and <code>measurePreserving_shellMap</code> that the induced map preserves $d^3p/(2\omega)$ (both for $m&gt;0$). In Mathlib’s Fourier convention one-particle energies are $2\pi\omega$, so the particle threshold is $2\pi m$ (<code>positive_sector_energy_gap</code>).</p>
<!--P:mass-shell--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Picture energy as height above the plane of 3-momenta: a free particle’s allowed momenta lie on a bowl whose lowest point, the particle at rest, sits at height m. Boosts slide points along the bowl without leaving it, and the weight 1/(2ω) is the area element that slides with them. The bowl picture omits the lower sheet and the massless cone. Fidelity: 82/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>ScalarMassShell.lean</code>, <code>MassShellLorentz.lean</code>, <code>MassShellSpectrum.lean</code>; <a href="https://en.wikipedia.org/wiki/On_shell_and_off_shell" target="_blank" rel="noopener">On shell and off shell</a>.</p><p>Related: <a href="#free-field">free field</a> · <a href="#special-relativity">special relativity</a> · <a href="#measure-theory">measure theory</a> · <a href="#mass-gap">mass gap</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, structure fields, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Poincaré cover (ℝ⁴ ⋊ SL(2,ℂ)) {#poincare-cover}

<p class="entry-definition">The restricted Poincaré group $\mathbb R^4\rtimes SO^+(1,3)$ combines translations with proper orthochronous Lorentz transformations. Its double (universal) cover, the <strong>Poincaré cover</strong> $\mathbb R^4\rtimes SL(2,\mathbb C)$, uses the complex $2\times2$ matrices of determinant one, acting on Minkowski vectors written as Hermitian matrices by $X\mapsto AXA^\dagger$, which preserves $\det X=x_0^2-|\vec x|^2$. The induced map onto $SO^+(1,3)$ is two-to-one with kernel $\{\pm I\}$: rotations by $\theta$ about $x^3$ lift continuously from $I$ to $\mathrm{diag}(e^{-i\theta/2},e^{i\theta/2})$, which reaches $-I$ at $\theta=2\pi$. Spin-½ fields need the cover; representations of the Lorentz group itself cannot describe them.</p>
<p class="entry-scope"><code>PoincareCover</code> is $\mathbb R^4\times$<code>SL2C</code> with $(a,A)(b,B)=(a+\Lambda(A)b,\,AB)$, where $\Lambda=$ <code>sl2c_to_lorentz</code> is a continuous homomorphism into <code>RestrictedLorentzGroup</code> built from that action; a private lemma gives $\Lambda(-A)=\Lambda(A)$. No in-tree theorem proves $\Lambda$ surjective, its kernel $\{\pm I\}$ or a covering property, though PoincareGroup’s comments call it a 2:1 cover; here these are textbook facts.</p>
<p class="entry-scope"><code>WightmanTheory.poincareRep</code> and the Haag–Kastler <code>poincareAction</code> are indexed by <code>PoincareCover</code>; the Wightman record demands strong continuity only of translations. The free scalar’s Fock family <code>poincare</code> is multiplicative (<code>poincare_mul</code>) and strongly continuous on the whole cover (<code>continuous_poincare</code>).</p>
<!--P:poincare-cover--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The cover is a finer set of controls for the same spacetime motions: each Lorentz transformation has two settings, A and -A. A full turn of a rotation brings spacetime back but flips the setting from I to -I, and only a second turn restores it; spin-½ states notice the flip as a sign. The picture leaves out boosts and the topology that makes the cover universal. Fidelity: 80/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>PoincareGroup.lean</code>, <code>WightmanAxioms.lean</code>, <code>FockAntiunitaryPoincare.lean</code>, <code>FockPoincareStrongContinuity.lean</code>, <code>HaagKastler.lean</code>; <a href="https://en.wikipedia.org/wiki/Poincar%C3%A9_group" target="_blank" rel="noopener">Poincaré group</a>; <a href="https://en.wikipedia.org/wiki/Lorentz_group" target="_blank" rel="noopener">Lorentz group</a>; <a href="https://en.wikipedia.org/wiki/Wightman_axioms" target="_blank" rel="noopener">Wightman axioms</a>.</p><p>Related: <a href="#special-relativity">special relativity</a> · <a href="#spin-spinor">spinor</a> · <a href="#lie-group-algebra">Lie group</a> · <a href="#wightman">Wightman axioms</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, structure fields, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Spectrum condition (positive energy) {#spectrum-condition}

<p class="entry-definition">The <strong>spectrum condition</strong> requires the joint spectrum of the energy–momentum operators $(P_0,\vec P)$, the generators of spacetime translations, to lie in the closed forward cone $\{p:\ p_0\ge0,\ p_0^2-|\vec p|^2\ge0\}$. Energy is then nonnegative in every inertial frame and no state has spacelike total momentum. It is a stability assumption of the Wightman axioms, which call it the spectral condition, and of the Haag–Kastler framework; the positive sheet of a mass shell lies inside the cone.</p>
<p class="entry-scope">PhysProof’s <code>forwardLightCone</code> is $\{p:\ 0\le p_0,\ \langle p,p\rangle\le0\}$ for the $(-,+,+,+)$ form <code>lorentzInner</code>. <code>WightmanTheory.spectralCondition</code> (W3) requires the joint Borel spectral measure of the four energy–momentum operators to vanish on every measurable set outside it, and <code>translations_generated</code> ties those operators to <code>poincareRep</code>. For the free massive scalar, the joint spectral measure generating its Fock translations satisfies this (<code>forwardCone_support</code>). For a finite measure supported in the cone, the Laplace transform is analytic on the forward tube (<code>analyticOn_coneLaplace_W3</code>); no Wightman two-point function is identified with such a transform.</p>
<p class="entry-scope"><code>HKTheory.spectralCondition</code> states no spectrum condition: it asks only that the vacuum functional be invariant under time translations, a special case of <code>vacuum_invariant</code>, and its docstring calls it a placeholder.</p>
<!--P:spectrum-condition--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Think of the spectrum as the catalogue of energy and momentum values the theory can carry. The condition says every entry points into the future light cone, so no inertial observer can extract energy from the vacuum. The picture hides that the joint spectrum is a projection-valued measure rather than a list, and it says nothing about a gap above zero. Fidelity: 78/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>WightmanAxioms.lean</code>, <code>ForwardConeLaplaceW3.lean</code>, <code>FreeScalarTranslationSpectrum.lean</code>, <code>HaagKastler.lean</code>, <code>Convention.lean</code>; <a href="https://en.wikipedia.org/wiki/Wightman_axioms" target="_blank" rel="noopener">Wightman axioms</a>.</p><p>Related: <a href="#wightman">Wightman axioms</a> · <a href="#forward-tube">forward tube</a> · <a href="#pvm">projection-valued measure</a> · <a href="#mass-gap">mass gap</a> · <a href="#haag-kastler">Haag–Kastler axioms</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, structure fields, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Cartan matrix (Dynkin diagram) {#cartan-matrix}

<p class="entry-definition">The <strong>Cartan matrix</strong> of a reduced crystallographic root system with simple roots $\alpha_i$ has integer entries $A_{ij}=2(\alpha_i,\alpha_j)/(\alpha_j,\alpha_j)$ (some texts transpose it): 2 on the diagonal, $0,-1,-2$ or $-3$ elsewhere, positive definite after a positive diagonal rescaling. The <strong>Dynkin diagram</strong> draws a node per simple root, $A_{ij}A_{ji}$ edges between nodes $i$ and $j$, and an arrow toward the shorter root; diagram, matrix and root system determine one another up to isomorphism.</p>
<p class="entry-scope">Not the Cartan subalgebra, Cartan involution, Killing–Cartan classification or modular-representation Cartan matrix.</p>
<p class="entry-scope"><code>E8SimpleBase.cartan_matrix</code> shows the constructed E8 base has Mathlib’s Bourbaki matrix <code>CartanMatrix.E₈</code>; <code>E8CartanGeometry</code> rederives its determinant one (Mathlib also proves it) and proves it positive definite by an explicit LDL <code>factorization</code>. <code>rootEquivalence</code> identifies the E8 Lie algebra’s root system with the constructed one because the matrices agree; <code>treeSign</code> two-colours the E8 Dynkin tree, $DAD=4I-A$ for its sign matrix $D$.</p>
<p class="entry-scope"><code>DynkinType</code> in <code>CompactSimple.lean</code> lists nine type labels, not graphs; <code>HasDynkinType</code> records only rank and root count, which cannot separate $B_n$ from $C_n$ or $E_6$ from $B_6$, $C_6$ (<code>dynkinType_dimCollision_sound</code>), though their Cartan matrices differ.</p>
<!--P:cartan-matrix--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">The Cartan matrix is the root system compressed to a table of angles and length ratios between its simple roots, and the Dynkin diagram is the same table drawn as a graph: no edge for a right angle, one, two or three edges as the angle opens, an arrow toward the shorter root. From the table alone the whole root system can be rebuilt. The image hides the choice of base and of numbering, and the transpose convention. Fidelity: 82/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> $A_2$ has $\begin{pmatrix}2&amp;-1\\-1&amp;2\end{pmatrix}$, determinant 3; its Dynkin diagram is two nodes and one edge.</p>
<p class="entry-references">Source review: <code>E8SimpleBase.lean</code>, <code>E8CartanGeometry.lean</code>, <code>E8GeckConstruction.lean</code>, <code>E8GeckRootIdentification.lean</code>, <code>CompactSimple.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/LinearAlgebra/RootSystem/CartanMatrix.lean" target="_blank" rel="noopener">Mathlib RootSystem/CartanMatrix.lean</a>, <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/LinearAlgebra/Matrix/Cartan/Basic.lean" target="_blank" rel="noopener">Matrix/Cartan/Basic.lean</a>; <a href="https://en.wikipedia.org/wiki/Cartan_matrix" target="_blank" rel="noopener">Cartan matrix</a>.</p><p>Related: <a href="#e8-root-system">E8 root system</a> · <a href="#matrix">matrix</a> · <a href="#determinant">determinant</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Cartan subalgebra {#cartan-subalgebra}

<p class="entry-definition">A <strong>Cartan subalgebra</strong> $\mathfrak h$ of a Lie algebra $\mathfrak g$ is a nilpotent subalgebra equal to its own normalizer. If $\mathfrak g$ is finite-dimensional semisimple over an algebraically closed field of characteristic zero, $\mathfrak h$ is maximal abelian with $\operatorname{ad}$ diagonalizable, all choices are conjugate, $\dim\mathfrak h$ is the rank, and $\mathfrak g=\mathfrak h\oplus\bigoplus_{\alpha}\mathfrak g_\alpha$ with one-dimensional root spaces whose weights form a root system. Over $\mathbb R$ a <em>split</em> one acts with real eigenvalues, like the traceless diagonal matrices in $\mathfrak{sl}_n(\mathbb R)$.</p>
<p class="entry-scope">Mathlib’s <code>IsCartanSubalgebra</code> is this definition. <code>E8GeckConstruction.Cartan</code> is an 8-dimensional abelian one in the split real E8 algebra; <code>cartan_triangularizable</code> proves it splits over $\mathbb R$ by self-adjointness, and its 240 one-dimensional root spaces give dimension 248. <code>compactCartan_isCartan</code> puts $i\mathfrak h$ in the compact form, self-centralizing, its exponential rotating the simple-root planes.</p>
<p class="entry-scope">The su(3) generators $T_3,T_8$ that the <a href="#killing-form">Killing form</a> entry calls Cartan directions span a Cartan subalgebra in the textbook sense; <code>gellMann_cartan_maximality</code> proves anything commuting with $T_3$ lies in their span, without Mathlib’s predicate.</p>
<!--P:cartan-subalgebra--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A Cartan subalgebra is a largest set of symmetry generators that can all be diagonalized at once, like isospin and hypercharge for su(3): their eigenvalues label the states, and every other generator shifts those labels by a root. The picture fits semisimple and compact algebras; for general Lie algebras the definition is nilpotent and self-normalizing, not abelian. Fidelity: 72/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> In $\mathfrak{sl}_2$, $\mathfrak h=\{\operatorname{diag}(a,-a)\}$; $\operatorname{ad}\operatorname{diag}(1,-1)$ has eigenvalues $2,0,-2$ on $e,h,f$.</p>
<p class="entry-references">Source review: <code>E8GeckConstruction.lean</code>, <code>E8GeckRootIdentification.lean</code>, <code>E8GeckCompactCartan.lean</code>, <code>Curvature.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Algebra/Lie/CartanSubalgebra.lean" target="_blank" rel="noopener">Mathlib Lie/CartanSubalgebra.lean</a>; <a href="https://en.wikipedia.org/wiki/Cartan_subalgebra" target="_blank" rel="noopener">Cartan subalgebra</a>.</p><p>Related: <a href="#lie-group-algebra">Lie algebra</a> · <a href="#killing-form">Killing form</a> · <a href="#e8-root-system">E8 root system</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Root system (simple roots) {#root-system}

<p class="entry-definition">A <strong>root system</strong> is a finite set $\Phi$ of nonzero vectors, the roots, that spans a real inner-product space and is mapped to itself by the reflection in each root’s orthogonal hyperplane. It is <em>crystallographic</em> when every $2(\beta,\alpha)/(\alpha,\alpha)$ is an integer, <em>reduced</em> when $\pm\alpha$ are the only roots proportional to $\alpha$, and <em>irreducible</em> when it does not split into two nonempty orthogonal parts. <strong>Simple roots</strong> form a base: linearly independent roots in which every root has integer coefficients all $\ge0$ or all $\le0$. The reflections generate the finite Weyl group.</p>
<p class="entry-scope">Mathlib’s <code>RootPairing</code> also stores coroots. <code>E8RootSystem.pairing</code> makes the 240 E8 vectors a crystallographic, reduced, irreducible root system, and <code>E8SimpleBase.base</code> gives eight simple roots from same-sign integer coordinates (<code>root_mem_or_neg_mem</code>); <code>rootEquivalence</code> identifies it with the roots of the split E8 Lie algebra. These modules use single reflections and build no Weyl group.</p>
<p class="entry-scope"><code>CompactSimple.lean</code> has its own <code>RootSystem</code> structure, used only in <code>HasDynkinType</code>, whose body never mentions the group; so the declared axiom <code>compact_simple_classification</code> asserts only that some irreducible root system with the right rank and root count exists. No theorem relates it to the E8 pairing.</p>
<!--P:root-system--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Think of a kaleidoscope: put a mirror perpendicular to each arrow and every mirror maps the whole pattern of arrows to itself. Crystallographic means the arrows sit on a lattice, and the simple roots are a minimal set of arrows from which every other arrow is built with coefficients of one sign. The picture hides the coroots that Mathlib stores separately and says nothing about which Lie algebra produced the arrows. Fidelity: 75/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> $A_2$ is six equal vectors in the plane at successive angles of 60°; two at 120° form a base, and the Weyl group is the six symmetries of an equilateral triangle.</p>
<p class="entry-references">Source review: <code>E8RootSystem.lean</code>, <code>E8SimpleBase.lean</code>, <code>E8GeckRootIdentification.lean</code>, <code>CompactSimple.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/LinearAlgebra/RootSystem/Defs.lean" target="_blank" rel="noopener">Mathlib RootSystem/Defs.lean</a>, <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/LinearAlgebra/RootSystem/Base.lean" target="_blank" rel="noopener">Base.lean</a>; <a href="https://en.wikipedia.org/wiki/Root_system" target="_blank" rel="noopener">Root system</a>.</p><p>Related: <a href="#e8-root-system">E8 root system</a> · <a href="#lie-group-algebra">Lie algebra</a> · <a href="#compact-simple-lie-group">compact simple Lie group</a> · <a href="#inner-product">inner product</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Simple and semisimple Lie algebra (Lie ideal) {#simple-lie-algebra}

<p class="entry-definition">A <strong>Lie ideal</strong> of a Lie algebra $\mathfrak g$ is a subspace $I$ with $[\mathfrak g,I]\subseteq I$. $\mathfrak g$ is <strong>simple</strong> if it is non-abelian with no ideals but $0$ and $\mathfrak g$, which excludes dimension one. A finite-dimensional $\mathfrak g$ is <strong>semisimple</strong> if its only solvable ideal is $0$; in characteristic zero this is equivalent to being a direct sum of simple ideals, and to a nondegenerate <a href="#killing-form">Killing form</a>. The finite-dimensional simple complex Lie algebras form four infinite families and five exceptional ones, $\mathfrak e_8$ the largest.</p>
<p class="entry-scope">Mathlib’s <code>LieAlgebra.IsSimple</code> is the two-ideal definition and <code>IsSemisimple</code> the direct-sum form. <code>E8GeckKillingForm.isSemisimple</code> proves the split real E8 algebra semisimple from its zero center and a positive trace form; <code>E8GeckSimplicity.isSimple</code> proves it simple from its irreducible root system, and <code>E8GeckCompactSimplicity.isSimple</code> the compact form simple by another route, each with <code>product_not_simple</code> as control. <code>E8GeckScalarCentroid</code>: every adjoint-module endomorphism is a real scalar.</p>
<p class="entry-scope">A <a href="#compact-simple-lie-group">compact simple Lie group</a> is simple in a different, group-level sense.</p>
<!--P:simple-lie-algebra--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">An ideal is a part of the algebra that bracketing with anything cannot leave, the Lie analogue of a normal subgroup. A simple Lie algebra has no such part, so it cannot be split into independent symmetry factors; a semisimple one is a sum of such indivisible factors with no abelian, U(1)-like piece. The picture fits compact gauge algebras and says nothing about global group topology. Fidelity: 78/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> Traceless matrices form an ideal of $\mathfrak{gl}_n$ (<code>slIdeal</code>); <code>isSemisimple_sl</code> proves $\mathfrak{sl}_n$ semisimple in characteristic zero, while the identity lies in the Killing radical of $\mathfrak{gl}_n$ (<code>not_isKilling_matrix</code>). Simplicity of $\mathfrak{sl}_n$ is not proved there.</p>
<p class="entry-references">Source review: <code>E8GeckKillingForm.lean</code>, <code>E8GeckSimplicity.lean</code>, <code>E8GeckCompactSimplicity.lean</code>, <code>E8GeckScalarCentroid.lean</code>, <code>SpecialLinearKilling.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Algebra/Lie/Semisimple/Defs.lean" target="_blank" rel="noopener">Mathlib Lie/Semisimple/Defs.lean</a>; <a href="https://en.wikipedia.org/wiki/Simple_Lie_algebra" target="_blank" rel="noopener">Simple Lie algebra</a>, <a href="https://en.wikipedia.org/wiki/Semisimple_Lie_algebra" target="_blank" rel="noopener">Semisimple Lie algebra</a>, <a href="https://en.wikipedia.org/wiki/Lie_algebra" target="_blank" rel="noopener">Lie algebra</a>.</p><p>Related: <a href="#lie-group-algebra">Lie algebra</a> · <a href="#killing-form">Killing form</a> · <a href="#e8-root-system">E8 root system</a>.</p>


Source reviewed 2026-11-18 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-18 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Covering map / double cover / simply connected {#covering-map}

<p class="entry-definition">A continuous map p : E → B is a <strong>covering map</strong> when every point of B has an open neighbourhood U that is <strong>evenly covered</strong>: p⁻¹(U) is a disjoint union of open sheets, each mapped homeomorphically onto U, so every fibre is discrete. A <strong>double cover</strong> has two sheets. A space is <strong>simply connected</strong> when it is path connected and every loop contracts to a point; a simply connected covering space is a <strong>universal cover</strong>. Maps from a simply connected, locally path-connected space lift through a covering, uniquely once one value is fixed.</p>
<p class="entry-scope">Mathlib’s <code>IsCoveringMap</code> does not require surjectivity. <code>toSpecialOrthogonal_isCoveringMap</code> proves Spin(n) → SO(n) a covering for every n, two-sheeted for n ≥ 1 (<code>toSpecialOrthogonal_two_sheeted</code>); Spin(1) is a disconnected double cover. SU(n) is simply connected for n ≥ 1 by a two-chart van Kampen induction (<code>simplyConnected</code>); with local path connectedness, SU(n) → SO(2n) then lifts uniquely to Spin(2n) with 1 ↦ 1 (<code>existsUnique_pointedLift</code>). Simple connectivity of Spin(n), and so its role as universal cover of SO(n) for n ≥ 3, is not proved. <code>SU2_double_covers_SO3</code> is a purely algebraic statement: a surjective homomorphism with two-element kernel. For <code>PoincareCover</code>, the map <code>sl2c_to_lorentz</code> from SL(2,ℂ) to the Lorentz group is proved continuous (<code>continuous_sl2c_to_lorentz</code>), but no covering property is stated for either.</p>
<!--P:covering-map--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A spiral staircase over a circular courtyard: from above, each spot of the courtyard has several steps directly over it, and near any spot the staircase looks like separate flat copies. A double cover has exactly two steps over every spot. The image hides that a covering can be disconnected and that lifting needs the source to be simply connected. Fidelity: 70/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>EuclideanSpinCovering.lean</code>, <code>SpecialUnitarySimplyConnected.lean</code>, <code>SpecialUnitarySpinLift.lean</code>, <code>SpecialOrthogonalGroup.lean</code>, <code>PoincareGroup.lean</code>, <code>FockPoincareStrongContinuity.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Topology/Covering/Basic.lean" target="_blank" rel="noopener">Mathlib Covering/Basic.lean</a>; <a href="https://en.wikipedia.org/wiki/Covering_space" target="_blank" rel="noopener">Covering space</a>, <a href="https://en.wikipedia.org/wiki/Spin_group" target="_blank" rel="noopener">Spin group</a>.</p><p>Related: <a href="#spin-group-spinor">spin group</a> · <a href="#su-n">SU(N)</a> · <a href="#manifold">manifold</a> · <a href="#lie-group-algebra">Lie group</a>.</p>


Source reviewed 2026-11-19 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-19 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## No small subgroups (NSS) {#no-small-subgroups}

<p class="entry-definition">A <a href="#group">group</a> with a topology has <strong>no small subgroups</strong> (NSS) when some neighbourhood of the identity contains no subgroup except {1}. The circle group has NSS; the additive p-adic integers do not, since every neighbourhood of 0 contains a subgroup $p^k\mathbb Z_p$. Gleason, Montgomery–Zippin and Yamabe showed that among locally compact groups the <a href="#lie-group-algebra">Lie groups</a> are exactly those with NSS, which answered <strong>Hilbert’s fifth problem</strong>.</p>
<p class="entry-scope"><code>CompactSimpleLieGroup</code> has NSS as a field (<code>noSmallSubgroups</code>) in place of a smooth structure. The Gleason–Montgomery–Zippin–Yamabe theorem is not formalized in PhysProof or the pinned Mathlib, so in Lean the field supplies no smooth or Lie-group structure, although mathematically a compact Hausdorff group with NSS is a Lie group. Inside the interface, with compactness and simplicity, it gives a finite center (<code>center_finite</code>). NSS is proved for SU(n) and SO(n) through the matrix exponential (<code>SOConnectivity</code>), for any group with a faithful continuous homomorphism into a real Banach algebra (<code>noSmallSubgroups_of_faithful_hom</code>, used for octonion automorphisms and E8), and for Spin(n), whose vector action is not faithful, by also excluding −1 (<code>spin_noSmallSubgroups</code>).</p>
<!--P:no-small-subgroups--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">In a Lie group, any element close enough to the identity eventually walks away when you keep repeating it, so no subgroup can hide inside a tiny ball. In a p-adic group whole subgroups live arbitrarily close to the identity. The picture says nothing about the deep converse, that this property already forces smooth structure. Fidelity: 70/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>CompactSimple.lean</code>, <code>OctonionAutomorphismNSS.lean</code>, <code>SOConnectivity.lean</code>, <code>EuclideanSpinNSS.lean</code>, <code>E8GeckCompactSimple.lean</code>; <a href="https://en.wikipedia.org/wiki/Hilbert%27s_fifth_problem" target="_blank" rel="noopener">Hilbert’s fifth problem</a>.</p><p>Related: <a href="#compact-simple-lie-group">compact simple Lie group</a> · <a href="#lie-group-algebra">Lie group</a> · <a href="#manifold">manifold</a>.</p>


Source reviewed 2026-11-19 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-19 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Normal subgroup / quotient group / simple group {#normal-subgroup-simple-group}

<p class="entry-definition">A subgroup N of a <a href="#group">group</a> G is <strong>normal</strong> when gNg⁻¹ = N for every g in G; exactly then the cosets of N form the <strong>quotient group</strong> G/N. Kernels of homomorphisms are normal, and every normal subgroup is one; the center, the elements commuting with all others, is normal. A <strong>simple group</strong> is a nontrivial group whose only normal subgroups are {1} and G (Mathlib’s <code>IsSimpleGroup</code>). For Lie groups “simple” usually means a weaker condition, used by the <a href="#compact-simple-lie-group">compact simple Lie group</a> entry: no proper nontrivial normal subgroup that is connected and closed. A finite center is then allowed.</p>
<p class="entry-scope">Spin(10) shows the gap. <code>spin10_compactSimple</code> proves the connected-closed condition, yet the kernel {1, −1} of its map to SO(10) is a proper nontrivial normal subgroup (<code>spin10_kernel_nontrivial_proper_control</code>), so Spin(10) is not simple as an abstract group. Likewise SU(2) meets the interface (<code>instCompactSimpleLieGroupSU</code>) while its two-element center is a proper nontrivial normal subgroup (<code>su2_center_ne_bot_and_ne_top</code>). For PSU(n) = SU(n)/center, n ≥ 2, every normal subgroup is trivial or the whole group (<code>psu_algebraically_simple</code>); no <code>IsSimpleGroup</code> instance is stated for it. The compact E8 group has one (<code>groupSimple</code>), with trivial center (<code>center_eq_bot</code>). The classical <code>YMGaugeGroup</code> class asks for <code>IsSimpleGroup</code>, so by the SU(2) center fact it excludes SU(2), an example its docstring lists.</p>
<!--P:normal-subgroup-simple-group--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">A normal subgroup is a sub-collection of symmetries that looks the same from every vantage point, so collapsing it to a single point leaves a smaller group behind. A simple group admits no such collapse. The image cannot show the topological filter that the Lie-group convention adds: a finite, scattered normal subgroup is ignored there. Fidelity: 70/100.</p></div></details><!--/P-->
<p class="entry-references">Source review: <code>CompactSimple.lean</code>, <code>EuclideanSpinSimple.lean</code>, <code>SOConnectivity.lean</code>, <code>E8GeckCompactGroupSimplicity.lean</code>, <code>YangMillsClassical.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/GroupTheory/Subgroup/Simple.lean" target="_blank" rel="noopener">Mathlib Subgroup/Simple.lean</a>; <a href="https://en.wikipedia.org/wiki/Normal_subgroup" target="_blank" rel="noopener">Normal subgroup</a>, <a href="https://en.wikipedia.org/wiki/Simple_group" target="_blank" rel="noopener">Simple group</a>.</p><p>Related: <a href="#group">group</a> · <a href="#compact-simple-lie-group">compact simple Lie group</a> · <a href="#su-n">SU(N)</a> · <a href="#spin-group-spinor">spin group</a>.</p>


Source reviewed 2026-11-19 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-19 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.

## Topological group / identity component {#topological-group}

<p class="entry-definition">A <strong>topological group</strong> is a <a href="#group">group</a> with a topology in which multiplication and inversion are continuous; a <strong>compact group</strong> is one whose space is compact. Its <strong>identity component</strong>, the largest connected set containing the identity, is always a closed normal subgroup. An open subgroup is automatically closed, since its complement is a union of open cosets, so a connected group has no open subgroup but itself.</p>
<p class="entry-scope">PhysProof uses Mathlib’s <code>IsTopologicalGroup</code>. The <code>CompactSimpleLieGroup</code> interface lists it beside compactness, connectedness and the Hausdorff property as separate fields. Concrete carriers take subspace topologies: SU(n) and SO(n) from matrices (<code>instIsTopologicalGroupSU</code>), Spin(n) from its Clifford algebra (<code>spinTopologicalGroup</code>, <code>spinCompactSpace</code>; connected for n ≥ 2 by <code>spin_connected_of_two_le</code>). The compact E8 group is the identity component <code>IdentityAut</code> of an automorphism group, and its simplicity proof uses that an open subgroup is the whole group (<code>open_subgroup_eq_top</code>).</p>
<!--P:topological-group--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">Picture the rotations of a ball: you can compose and undo them, and two rotations that differ by a tiny twist count as close. The identity component is everything you can reach from “do nothing” by turning continuously. The picture hides that topology and algebra are separate data that must be checked to fit, field by field. Fidelity: 75/100.</p></div></details><!--/P-->
<p><strong>Example.</strong> Spin(1) has exactly two elements, 1 and −1 (<code>spin_one_two_elements</code>): a compact group that is not connected (<code>spin_one_covering_disconnected_control</code>).</p>
<p class="entry-references">Source review: <code>CompactSimple.lean</code>, <code>EuclideanSpin.lean</code>, <code>EuclideanSpinCompact.lean</code>, <code>EuclideanSpinConnected.lean</code>, <code>EuclideanSpinActionKernel.lean</code>, <code>EuclideanSpinCovering.lean</code>, <code>SOConnectivity.lean</code>, <code>E8GeckCompactExponential.lean</code>, <code>E8GeckCompactGroupSimplicity.lean</code>; <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Topology/Algebra/Group/Defs.lean" target="_blank" rel="noopener">Mathlib Group/Defs.lean</a>, <a href="https://raw.githubusercontent.com/leanprover-community/mathlib4/9d581dfff2e41de989072ea63abf3daf69311520/Mathlib/Topology/Algebra/Group/Subgroup.lean" target="_blank" rel="noopener">Group/Subgroup.lean</a>; <a href="https://en.wikipedia.org/wiki/Topological_group" target="_blank" rel="noopener">Topological group</a>.</p><p>Related: <a href="#group">group</a> · <a href="#lie-group-algebra">Lie group</a> · <a href="#compact-simple-lie-group">compact simple Lie group</a> · <a href="#manifold">manifold</a>.</p>


Source reviewed 2026-11-19 at revision d1e7780fc262 · Direct inspection of the cited local definitions, theorem statements and module headers at the recorded revision, plus the external pages fetched on 2026-11-19 for the general definition. The review checks the glossary wording against those sources; it is not a new kernel replay, compiler run, axiom census or independent confirmation of imported dependencies.
