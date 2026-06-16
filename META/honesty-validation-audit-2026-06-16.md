# Honesty & Validation Audit — 2026-06-16

> Multi-agent audit (41 agents) of all PhysProof honesty + validation tooling: 10 disjoint
> clusters deeply audited (implementation read + run read-only), top improvements adversarially
> verified against live source, then synthesized into a prioritized roadmap. Refuted findings dropped.
> Raw output: /tmp/claude-1000/-home-mischa-projects-PhysProof/38d9f31f-9d1f-4087-b9c6-095d9f2caf83/tasks/w4d5aa6il.output

**Overall health: solid-with-gaps**

## Executive summary

PhysProof's honesty+validation tooling is broad, conceptually thoughtful, and unusually self-aware — it has a five-bucket classifier, kernel-level guards (assert_not_axiom/assert_pure_kernel/assert_not_vacuous), env_linters, a planted-fraud self-test corpus, and a genuine pre-commit bound-widening ratchet. But the audit reveals a consistent gap between aspiration and enforcement: the strongest detectors are almost all ADVISORY (every fraud detector ships a fail-closed --gate mode that is wired into NO commit or lifecycle hook), the script-layer detectors are overwhelmingly regex/first-token heuristics rather than AST/kernel checks, and the self-test corpus is shallow enough that a green run gives false assurance precisely where the detectors are weakest. Crucially, adversarial verification REFUTED most of the auditors' headline "false-negative" alarms: the dreaded 179-file tactic-mode conditional-form class does not exist in the tree, the degenerate-witness gap is already covered by the kernel assert_not_vacuous, and several proposed gate-promotions would fire false positives on the project's own documented honest idioms (by_cases _unconditional companions, permanent-by-design sorrys, the 72 legitimate _axiom/placeholder discharges). The real, verified problems are narrower but sharp: one live double-counting bug in the headline classifier, ~133 stale "done" entries inflating the flagship genuine-proof count, an `admit`-keyword bypass, a dead directive-violation grep, a self-test that ignores the severity dimension its gates key on, and a deploy-time narrative gate blind to the project's own "axiom-clean" phrase. Overall the substrate is honest about its own limits (docstrings concede the gaps) but under-enforced where it matters and over-claimed by the auditors where it doesn't.

## What is genuinely well-built

- Kernel-level honesty primitives are genuinely sound and immune to regex fragility: assert_not_axiom/assert_pure_kernel use Lean.collectAxioms in the kernel environment (the same primitive #print axioms uses), and assert_not_vacuous's isVacuous is structural and careful (checks pre-whnf form, requires syntactic == not isDefeq so 1+1=2 is not flagged, correctly handles the forced-witness ∃ x,x=c case without misfiring on genuine ∃ m,n=m+1). These are hard build gates via #lint only ... in PhysProof.lean.
- The bound-widening ratchet (check-bound-widening.py) is a real, frugal, fail-loud pre-commit hard gate: a char-preserving comment/string state machine, balanced-paren argument extraction, rational-literal reduction that RAISES on unverifiable expressions (exit 2, loud), tighten/add/remove pass and only widening fails. It correctly turns calibration into validation for the forms it tracks.
- Honest engineering hygiene throughout: the s647 canonical _lean_decl_re consolidation fixed the private/attributed-axiom blind spot across multiple detectors; _sorry_stats.recount_stats is a single source of truth after the s647 total=len(all) corruption; attempt-log.py and sorry-scan.sh correctly use flock; atomic JSON writes with post-write validation; fail-closed-on-empty-scan semantics in narrative-audit --gate and the detector --gate modes.
- axiom-dependency-matrix.find_axiom_usage is the best-engineered usage model in the repo (comment-strip + decl-region masking + namespace-scoped bare matching + unique-short-name guard against the 65-way placeholder collision) with an inline self-test — it is the correct model the two broken siblings should adopt.
- The project documents its own honesty limits rather than hiding them: WITNESS-DEPTH.md concedes the type system cannot see stub-vs-rich depth, assert_not_vacuous's docstring enumerates exactly what it cannot catch, and the StonesTheorem source pre-annotates the by_cases pattern that would otherwise be a false positive — a culture that makes the auditors' over-claims detectable.

## Systemic findings (cross-cutting)

### [MEDIUM] Every fraud detector ships a fail-closed --gate mode that is wired into NO commit or lifecycle hook
detect-conditional-form, detect-axiom-discharge, detect-exfalso-vacuous, and detect-totalised-operator-axiom each implement a correct --gate (exit 1 on findings, exit 2 on empty scan) that is invoked nowhere — only narrative-audit's --gate (deploy) and the bound-widening gate (pre-commit) fire automatically. The entire script-layer fraud surface is advisory. HOWEVER, verification showed that naively turning these on would false-positive heavily (detect-axiom-discharge --gate exits 1 on all 72 legitimate _axiom/placeholder discharges; a bare conditional-form --gate trips on 20 intentional self-annotated capstones). So the fix is not 'turn on the gates' but 'add self-annotation/companion exemptions, then gate on the residual' — a real but careful piece of work.
*Clusters: conditional-form, axiom-honesty, integrity-meta-gate, classifier-lean-primitives*

### [MEDIUM] Detection is regex/first-token across the cluster; the kernel-accurate data exists but is used only for sorry-contagion
detect-axiom-discharge inspects only the first tactic line (break after first match), missing intro-then-exact / projection / fun-wrap; tautology-audit's hyp regex truncates on inner parens; detect-vacuous is textual lhs==rhs; modesty-drift and validate-statements are pure regex. collectAxioms follows TYPES, so bridge-lemma axiom leakage (7 caught manually in s573) is invisible to every regex detector — yet the kernel-true closure data already exists in .kernel-sorry-db and is consumed only to count sorry contagion. Verification tempered this: most named first-token false-negatives have ZERO live instances today (the discharge/tactic-mode gaps are dormant, not leaking), so this is hardening, not an active breach.
*Clusters: conditional-form, axiom-honesty, vacuous-exfalso-tautology, classifier-lean-primitives, modesty-narrative-graph, validation-as-proof*

### [MEDIUM] The self-test corpus is shallow and the harness checks only name-presence, so green gives false assurance on the dimensions the gates actually key on
test-honesty-detectors.py asserts only that a fixture NAME appears in findings — it unions conditional_form+tautological buckets and ignores severity, yet the exfalso/conditional --gate exits and the classify-proof-kind vacuous bucket key on severity=='high'. A self-indict-phrase regression (high->low) passes the self-test green while silently dropping the theorem from the live vacuous headline. The corpus also tests only central cases (term-mode ⟨⟩, bare exact axiom, literal True) and omits tautology-audit entirely from the manifest. Verification confirmed the severity gap is real and consequential but de-prioritized the bucket-swap concern (no consumer distinguishes the two unioned buckets).
*Clusters: integrity-meta-gate, conditional-form, vacuous-exfalso-tautology*

### [HIGH] The flagship 'genuine proofs' headline count is structurally non-falsifiable downward and currently inflated
The .sorry-db 'done' state is write-once and append-only: a sorry vanishing always flips to 'done' with no distinction between proved / deleted / renamed / axiomatized, and the count-floor guard actively REFUSES any scan that would shrink done by >5. Verification found ~133 done entries (not the claimed ~94) referencing declarations absent from the tree (23 missing-file + 110 vanished-decl), of which 5 are now axioms (math survives as an assumption, not a proof). The headline would honestly drop ~812->679. Additionally, classify-proof-kind double-counts duplicate done entries (axiom_discharged shows 76 vs 73 unique) and the consistency guard is structurally blind because both sides share the duplication.
*Clusters: sorry-db-pipeline, classifier-lean-primitives*

### [MEDIUM] Three duplicated, divergent implementations of foundational predicates create cross-tool disagreement
Axiom-usage is computed three ways at three correctness levels (dependency-matrix correct, axiom-debt broken self-counting private axioms -> reports 0 unused implausibly, stratification over-attributing by file co-location). Comment/sorry stripping is reimplemented 3-4 times with divergent string-literal handling (sorry-scan extract_code is string-aware; sorry-doc-audit splits on '--' only and false-flags 'sorry' in strings). recount_stats arithmetic has 3 hand-synced copies. Axiom level taxonomy diverges 0-6 vs 0-3. Two clusters benefit from consolidation onto the known-correct implementation.
*Clusters: axiom-honesty, sorry-db-pipeline, unused-hyp-witness-depth, integrity-meta-gate*

### [MEDIUM] Several close-out 'audits' in the autonomous loop are dead, advisory, or inverted relative to make test/integrity
The directive-violation close-out grep matches tokens the renderer never emits (always reports 'clean', emit unreachable). The honesty self-test is a hard gate via make test but only emits a 'stuck' event in end-session.sh (PHASE_FAILURES untouched). scope-creep-detect claims to fire as a daemon but is wired nowhere. The effort layer's one real gate (effort-session-audit --strict) enforces that an attempt was LOGGED, never that work happened, and is fully bypassable via EFFORT_AUDIT_SKIP=1 with no frequency limit. The autonomous path that actually ships sessions is weaker than the manual make targets.
*Clusters: process-honesty, integrity-meta-gate*

### [LOW] Auditor over-claiming: the adversarial-verification layer refuted the majority of headline false-negative alarms
Of the verified improvements, most claim_is_real=true but would_help=false because the threat does not exist in the live tree or the fix would harm: the 179-file tactic-mode conditional-form class is fictitious (0 hits); the degenerate-witness ∃/Σ-PEmpty gap is already covered by kernel assert_not_vacuous; deploying assert_not_vacuous broadly would stamp PASSING certificates on the_bootstrap_unconditional and universe_bit_count_bound_unconditional which the project ITSELF tags as floor-witness vacuous; the exfalso-decouple fix would misclassify the one honest live K_auxInterp_one dite-case-elimination as fraud. This is itself a strength (the verification caught the auditors) but a caution: roadmap items must be the refined recommendations, not the raw proposals.
*Clusters: conditional-form, vacuous-exfalso-tautology, classifier-lean-primitives, unused-hyp-witness-depth, axiom-honesty*

## Aggregate coverage gaps (fraud/validation classes NO tool covers)

- WITNESS-DEPTH and MODESTY-DRIFT — the two extra honesty dimensions named in the framework — have NO corpus fixtures and NO self-test manifest entry. detect-witness-depth.py is a naming-convention bookkeeper mis-marketed as a depth detector (every signal is syntactic _unconditional suffix matching; smuggled_hypotheses is a binder-NAME diff that is always empty for a genuine same-signature stub-vs-rich gap). The central fraud pattern — a theorem proved at a stub witness (P:=Unit, alphabetizer:=fun _=>[], single-entry benchmark) vs the rich witness, same signature, no companion — is invisible to every tool. Real coverage needs elaboration-level inspection of structure VALUES, which nothing attempts.
- Floor-witness satisfiability existentials (∃ R E ΔS, 0<R ∧ 0<E ∧ 0≤ΔS ∧ ΔS≤2RE, closeable by ⟨1,1,0⟩) are explicitly out of scope for assert_not_vacuous AND caught by no other guard — yet the project's OWN docstrings tag the_bootstrap_unconditional and universe_bit_count_bound_unconditional as vacuous-at-the-floor. These sit in the 'genuine' bucket. This is the scariest gap: known-weak statements counted as genuine proofs with zero machine detection.
- Validation/ proof-force vacuity: a consistency proof whose measurement interval is degenerate (uncertainty huge enough to make the claim trivially loose), or `consistentWith ... := sorry`, passes the bound-widening gate untouched — the gate checks only bound TEXT, never that the proof exerts force, and never couples the bound to the (editable) Measurement value/uncertainty. The validation-as-proof framing depends on bound AND measurement being pre-registered; only the bound is ratcheted.
- The totalised-false-axiom class expressed as a PREDICATE with no = glyph (IsAdjointPair (creation f) (annihilation f), Commute, IsSelfAdjoint) — exactly the creation_adjoint shape — has no detector; detect-totalised matches only spaced =/≠/=ᵐ over Memℓp/dite+else-0 totalisation, missing Summable/Function.extend totalisation too.
- Sub-agent model honesty (Opus-only) has no auditable ground truth: the dispatch layer chooses the model and writes no artifact recording it, so audit_opus_only can only grep journals for the literal 'sonnet' — a silent default-model dispatch leaves zero trace. Any real Opus-only gate must live at dispatch time in the orchestrator, not in a post-hoc journal grep.
- No corroboration links a logged effort attempt to any observable artifact (git diff, a #check that ran, tokens spent). The entire effort layer measures bookkeeping discipline, not effort; the EFFORT-PROTOCOL >=200k-token/target minimum is documented but implemented nowhere. (Verification cautions that effort-check gates nothing — it is a self-coaching meter whose GREEN merely authorizes bailing — so this is a lower-stakes gap than it appears.)
- An `admit`-closed proof (admit is a literal sorry synonym in this exact toolchain, macro-expanding to sorryAx) is counted sorry-free by the scanner and flips to 'done'. The build-level assert_no_sorry still catches it at compile, but the .sorry-db/dashboard bookkeeping labels it genuine — a one-keyword bookkeeping bypass.

## Redundancy / consolidation opportunities

- Consolidate the three axiom-usage implementations onto axiom-dependency-matrix.find_axiom_usage (the only correct one: comment-strip + decl-region masking + namespace-scoped bare matching). axiom-debt.count_usages is BROKEN (^\s*axiom regex self-counts all 40 private axioms, so it reports 0 unused across 166 axioms — a dead private axiom can never surface for deletion) and stratification's trust-BFS over-attributes by file co-location. Extract into scripts/_axiom_usage.py and have both broken siblings import it.
- Consolidate comment/sorry-token stripping into one shared string-aware module. sorry-scan.sh extract_code is string-aware; sorry-doc-audit.py splits on '--' only and false-flags a 'sorry' inside a string literal — the two tools disagree on the sorry set. detect-axiom-discharge / detect-totalised / axiom-contagion / dependency-matrix each reimplement nesting-aware stripping with differing behavior. Promote the string-aware enumerator to _lean_comments.py as canonical.
- Fold structure-field-audit.py (regex True-field scanner, 15th integrity dim) into the kernel linters: it is a strictly-weaker offline twin of barePropField/vacuousDecl, misses True-via-abbreviation and multi-line field types, and its 'tainted' metric is guilt-by-file-association. The kernel linters already see the same fields with full type info.
- Deduplicate the three near-identical Lean-decl-body extractors (detect-conditional-form.extract_theorems / detect-axiom-discharge.extract_theorem_proofs / detect-exfalso-vacuous.extract_theorems_with_context) into one shared function via _lean_decl_re — they are drift-prone copies of the same parse.
- witness-depth's witness_axioms body-scan duplicates detect-axiom-discharge more weakly (substring vs structural) and even consumes .axiom-discharge-report.json — it should defer entirely to that report. Its is_specified_conditional/orphan_specified are pure reads of .conditional-form-report.json (a join/view, not independent detection).
- Three hand-synced copies of recount_stats arithmetic (_sorry_stats.py canonical + inline in sorry-scan.sh + update-sorry.py) must be kept identical by hand; the s647 corruption was exactly a fourth copy diverging. Route all writers through the canonical helper.

## Prioritized roadmap (verified improvements only)

### #1  Add a stale-done validator: exclude vanished/missing/axiomatized 'done' entries from the genuine-proof headline
**HIGH impact / M effort** · kind: close-false-negative · clusters: sorry-db-pipeline, classifier-lean-primitives

*Why now:* The flagship 'N genuine proofs' number is structurally non-falsifiable downward and verified inflated by ~133 entries (812->679 honest): 23 missing-file + 110 vanished-decl, 5 of which are now axioms (assumptions, not proofs). This is the single largest honesty gap in the substrate and it inflates the project's most public claim.

*First step:* In scripts/sorry-scan.sh done-line-rederive loop, when neither DECL_RE nor the anon-instance fallback matches in a still-present file, set decl_present=False; add an `axiom` arm to recognize the 5 axiomatized entries as a distinct 'demoted to axiom' status (name resolves but is not a proof). GUARD against the universe-annotation false positive (structure HKTheory.{w,x} -> DECL_RE captures 'HKTheory.' != 'HKTheory', 1 live honest victim). Compute genuine_done as done AND not vacuous AND decl_present. Ship as an advisory census line FIRST (report decl-present/vanished/missing/axiomatized buckets) before loosening the count-floor guard, so a DECL_RE regression cannot be laundered as 'vanished'. Coordinate the ~133 headline drop with a narrative ('honest re-count of stale provenance') across dashboard/README/CLAUDE.md.

### #2  Wire the honesty self-test into the end-session close-out gate (PHASE_FAILURES / INTEGRITY_CRITICAL)
**HIGH impact / S effort** · kind: strengthen-gate · clusters: integrity-meta-gate, process-honesty

*Why now:* The self-test is a hard gate via make test/integrity but the autonomous loop closes sessions via end-session.sh, where a FAIL only emits a 'stuck' event and close-out proceeds — so a silently-regressed detector ships and the next session reports 0 fraud with false confidence. The corpus is currently green (6/6), so wiring it in fails nothing today.

*First step:* In end-session.sh ~L393 use the set-e-safe capture `ST_RC=0; python3 scripts/test-honesty-detectors.py --quiet 2>/dev/null || ST_RC=$?` (the proposed `cmd; ST_RC=$?` trips set -euo pipefail and aborts before the increment) and on non-zero set INTEGRITY_CRITICAL (route through the L1322 commit guard so the bad session does NOT commit, strictly stronger than PHASE_FAILURES which fires only after push at L1608). Keep an ALLOW_HONESTY_SELFTEST_FAIL=1 escape hatch mirroring ALLOW_INTEGRITY_REGRESSION.

### #3  Dedupe by full (file, decl_name, line) identity before bucketing in classify-proof-kind.py and prune stale ghosts at the source
**HIGH impact / S effort** · kind: fix-bug · clusters: classifier-lean-primitives, sorry-db-pipeline

*Why now:* The published honest count is itself off by an artifact (axiom_discharged shows 76 vs 73 unique) and the consistency guard is structurally blind because both sides share the duplication. A self-described honest-count framework whose headline is mis-counted by a join artifact undermines its own premise.

*First step:* Do NOT dedupe by base name (killingForm_negative_definite is TWO distinct legitimate theorems — abstract CompactSimple vs concrete MatrixLieGroup — and ~17 cross-file base names like adjoint/ccr/generator are legitimately shared). Fix the root cause in sorry-scan.sh (~L451): when status==done and the file exists but DECL_RE finds no matching decl in it, mark the entry stale and exclude it from stats.done and bucket counts (this overlaps rank 1). In classify-proof-kind, dedupe by the FULL (file,decl_name,line) tuple and make the consistency guard compare against unique-identity done counts; emit an advisory warning on divergence, never abort (cross-file same-base-name proofs are legitimate).

### #4  Recognize 'axiom-clean' (and 'sorry-clean') as zero-axiom claims in the narrative-audit OVERCLAIM deploy gate
**HIGH impact / S effort** · kind: close-false-negative · clusters: modesty-narrative-graph

*Why now:* This lands on the ONE deploy-time hard gate, in the honesty-critical OVERCLAIM direction. _AXIOM_ZERO matches 'axiom-free' but not 'axiom-clean' — the project's OWN preferred phrase, used in 4 live narratives — so a file that loses axiom-free status while keeping an 'axiom-clean' narrative publishes a false zero-axiom claim straight past the gate (claimed_axiom stays None -> overclaim check skipped).

*First step:* Add 'axiom-clean' to the _AXIOM_ZERO alternation (line 73). Semantics verified safe: actual_counts counts only LOCAL ^axiom declarations, so 'axiom-clean over the three standard logical axioms' correctly maps to zero local axioms. DROP the speculative riders the auditor proposed ('a single sorry'->1 via NUM_WORDS, and global 'a'/'single' quantifier matching) — they have zero live occurrences and risk mis-binding 'a' as a quantifier across unrelated prose. Optionally add 'sorry-clean' to _SORRY_ZERO as a cheap symmetric companion.

### #5  Assert per-finding SEVERITY in the honesty self-test (drop the bucket-swap half)
**HIGH impact / M effort** · kind: close-false-negative · clusters: integrity-meta-gate, vacuous-exfalso-tautology

*Why now:* The self-test extractor discards severity, yet classify-proof-kind.py builds the live 'vacuous' bucket from ONLY exfalso findings with severity=='high'. A has_self_indict regression downgrading fraud_exfalso_high from high->low keeps the name in findings (self-test stays green) while silently removing the theorem from the live vacuous headline and dashboard — an untested, consequential blind spot.

*First step:* In test-honesty-detectors.py make names_from_exfalso_vacuous return a {name:severity} map and bind expected severity in the manifest (fraud_exfalso_high->high; _low/absurd/private->low); evaluate_case asserts per-name severity match. DROP the proposed expected_bucket assertion (fraud_qft_existence->conditional_form): no consumer distinguishes conditional_form vs tautological — both gates and classify-proof-kind union the two — so a bucket assertion only over-constrains and would redden the gate on a legitimate reclassification.

### #6  Add tautology-audit to the honesty self-test corpus + manifest (with correct negative controls)
**MEDIUM impact / M effort** · kind: new-fraud-fixture · clusters: vacuous-exfalso-tautology, integrity-meta-gate

*Why now:* tautology-audit.py is the only proves-nothing-cluster detector with NO self-test coverage, yet it has 194 live load-bearing findings and bespoke regexes (HYP_RE, conclusion-restates-hyp) exercised by nothing — a regression there ships silent. The self-test (in INTEGRITY_CHECKS, no || true) is the single gate protecting these detectors and it passes green today.

*First step:* Add a --root flag to tautology-audit.py reusing scan_all's os.walk + _strip_block_comments (it currently hardcodes PROJECT_DIR/PhysProof). Add tautology_fixture.lean with positive cases that DO fire — `(h:P):P:=h` (tautology/high), a `⟨f y, rfl⟩` trivial_existence, a `, trivial⟩`+'placeholder' placeholder_dep — and negative controls that AVOID all four patterns: use `by omega`/`by linarith`, NEVER rfl/⟨_,rfl⟩/`, trivial⟩` (the auditor's proposed 'genuine arithmetic rfl' control is FALSE: tautology-audit flags every := rfl as definitional_rfl, so it would turn the gate red). Wire the harness to read the report's decl_name key.

### #7  Extend the bound-widening gate to track the load-bearing theoreticalBound := and interval ⊆ Set.Icc forms
**MEDIUM impact / M effort** · kind: close-false-negative · clusters: validation-as-proof

*Why now:* The ratchet (a real pre-commit hard gate) matches only consistentWith (Set.Icc ...). Verification proved 8 theoreticalBound := Set.Icc fields (BoussoBoundTest, CondensedMatterBenchmarks, UltimateLaptop, SpectralTest) have values NOT mirrored by any caught consistentWith bound — BoussoBoundTest uses `interval ⊆ Set.Icc` and has zero caught bounds, so all 4 field+proof copies can be widened with exit 0, the exact silent-accommodation attack the gate exists to block.

*First step:* Extend BOUND_RE to alternation over `consistentWith\s*\(\s*Set\.Icc`, `theoreticalBound\s*:=\s*Set\.Icc`, and `⊆\s*Set\.Icc` (read_arg already does generic lo/hi extraction). Key the field bound by its enclosing anonymous instance#N. EXPLICITLY DROP the `∈ Set.Icc` membership trigger the auditor proposed: it appears in 22 non-pre-registered contexts (derived-ratio sub-checks, falsifier HYPOTHESIS premises where widen/tighten honesty is inverted, negated non-membership) and would false-positive a hard commit gate. Add one fixture per new form to test-bound-widening.sh.

### #8  Count `admit` as a sorry token in the two substrate scanners
**MEDIUM impact / S effort** · kind: close-false-negative · clusters: sorry-db-pipeline

*Why now:* admit is a literal sorry synonym in this exact toolchain (Init/Tactics.lean: macro "admit" -> sorry, elaborating to sorryAx), so an admit-closed proof flips to 'done' and is labeled genuine in .sorry-db/dashboard. The build-level assert_no_sorry still catches it at compile, so this is a one-keyword BOOKKEEPING bypass (defense-in-depth / label accuracy), not an open build hole — frame it that way.

*First step:* In sorry-scan.sh:297 change the token pattern to `\b(?:sorry|admit)\b` (extract_code already strips comments/docstrings/strings; all 17 source 'admit' occurrences are prose in comments, and `\b` excludes admits/admitted). Mirror in sorry-doc-audit.py:101 after spot-checking its weaker '--'-split de-commenting on the 17 sites. Do NOT blanket-mirror to the advisory sketch scanners (detect-vacuous, extract-sketches, etc.) which use exact-equality and gain nothing. Keep sorryAx-as-bare-identifier a separate advisory grep.

### #9  Add the project's real retirement verbs (copula-anchored removed/excised, anchored discharged) to modesty-drift RETIRE_QUALIFIERS
**MEDIUM impact / S effort** · kind: reduce-false-positive · clusters: modesty-narrative-graph

*Why now:* modesty-drift's qualifier vocabulary omits the project's own retirement verbs, so it false-positives on honest historical narration ('the s239 car_axiom was DISCHARGED to a genuine theorem', 'was FALSE and has been removed'). Verified each missed context returns any_match=False. The noise (down to ~2-3 from 9 FockSpace findings after the safe subset) is why the inverse-drift direction has no gate.

*First step:* Add ONLY the copula-anchored pattern `\b(?:was|were|been|is|are)\s+(?:in fact\s+)?(?:removed|excised|expunged)\b` and a copula+past-tense anchor for discharged. CRITICAL: do NOT add bare `\bdischarged\b` to RETIRE_QUALIFIERS — line 265 folds RETIRE_QUALIFIERS into DISCHARGE_SUPPRESS, and bare 'discharged' would suppress the 'axiom-discharged against the four awareness axioms' OVERCLAIM check (check 3, the retired-AWARENESS-capstone fraud detector). Add the anchored discharged pattern to a separate list NOT folded into DISCHARGE_SUPPRESS. Do NOT suppress the .session-briefing*.md findings — those are REAL stale TODOs.

### #10  Fix the dead directive-violation close-out grep in end-session.sh
**LOW impact / S effort** · kind: fix-bug · clusters: process-honesty

*Why now:* end-session.sh:655 greps directive-audit output for 'VIOLAT|violation|_NOT_ HONOURED' — tokens render_summary never emits — so close-out always reports 'Directive audit: clean' and the directive_violation emit is unreachable dead code (verified grep count = 0 even with WARN directives). Latent: no directive reaches fail/error today, so this arms a quiet channel for a genuine future regression rather than changing behavior now.

*First step:* Replace the grep with the JSON route (locale/mode-proof): `DIR_VIOL=$(python3 scripts/directive-audit.py --json 2>/dev/null | python3 -c 'import json,sys; r=json.load(sys.stdin); print(sum(1 for x in r.get("results",[]) if x.get("status") in ("fail","error")))')` with the existing `${DIR_VIOL:-0}` fallback. Reuse the .directive-audit.json the first invocation already wrote rather than re-running. Verify the adjacent META_DUE grep (L656, 'DRIFT|drift detected|CRITICAL') for the same dead-grep class in the same patch.

### #11  Extend detect-axiom-discharge to term-mode projection/eta + leading-inert-tactic discharge (with honest-companion exclusion)
**MEDIUM impact / M effort** · kind: close-false-negative · clusters: axiom-honesty

*Why now:* The first-token-only detector misses axiom.mp/.1/.symm projections, fun-wrap eta, and intro-then-exact discharge. These are trivial to write and would let a circular proof pass as genuine. Verification stresses this is DORMANT hardening (0 live instances of all six patterns today), and the naive 'scan ALL tactic lines' fix would false-positive 4/4 on honest by_cases _unconditional companions (StonesTheorem even pre-annotates this) — so it must be done carefully, not bluntly.

*First step:* Add term-mode projection/eta detection only (axiom.mp/.1/.symm as the whole first token; `fun ...=>AXIOM` post-arrow head) — verified 0 false-positive surface today. For the leading-tactic case, escalate past the first line ONLY when every preceding line is in a closed whitelist of inert tactics (intro/simp/dsimp/rw) AND the `exact AXIOM` is applied with NO locally-introduced hypotheses — explicitly excluding any proof containing by_cases/rcases/obtain/have/case/constructor. Add fraud fixtures PAIRED with honest CLEAN controls modeled on stones_theorem_unconditional and scalarMeasure_eq, landing detector + fixture in one commit (never fixture-first).

### #12  Consolidate the three axiom-usage implementations onto axiom-dependency-matrix.find_axiom_usage; fix axiom-debt's 0-unused bug
**MEDIUM impact / M effort** · kind: consolidate-redundancy · clusters: axiom-honesty

*Why now:* axiom-debt --summary reports 0 unused across all 166 axioms — implausible and verified-broken: its ^\s*axiom regex misses all 40 private axioms, so each private axiom's own decl line self-counts as +1 usage and a truly-dead private (possibly false) axiom can never surface for deletion. The correct usage model already exists with an inline self-test; two siblings reimplement it incorrectly.

*First step:* Extract find_axiom_usage (+ _strip_lean_comments, _find_axiom_decl_regions, _namespaces_opened_in_file) into scripts/_axiom_usage.py; have axiom-debt.count_usages and axiom-stratification.compute_trust_scores import it instead of their own ^\s*axiom / file-co-location heuristics. Verify axiom-debt --summary then reports a nonzero unused count.

### #13  Consolidate comment/sorry-token stripping into one string-aware canonical module
**MEDIUM impact / M effort** · kind: consolidate-redundancy · clusters: sorry-db-pipeline, integrity-meta-gate, axiom-honesty

*Why now:* The foundational 'is this a real sorry/decl' predicate is implemented 3-4 times with divergent string-literal handling — sorry-doc-audit splits on '--' only and false-flags a 'sorry' inside a string literal that the authoritative scanner correctly ignores, so the tools disagree on the sorry set. This is the substrate inconsistency that makes downstream honesty reports disagree.

*First step:* Promote sorry-scan.sh's string-aware extract_code logic into _lean_comments.py as the canonical sorry-token enumerator and comment stripper; have sorry-doc-audit.py and the three decl-body extractors import the SAME function (mirroring the s647 _lean_decl_re consolidation precedent). Treat as correctness-neutral cleanup, lower priority than the gate fixes above.

