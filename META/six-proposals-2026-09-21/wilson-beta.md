# prop-2026-08-31-001 — wilson-beta

Researched 2026-09-21 (post-s907) by the six-proposal fleet. READ-ONLY research; nothing here was executed.

## Recommendation (researcher, confidence 87)

Reject (a), (b) and (c): the proposal asks the wrong question. I proved this session, pure-kernel, that `∀ I J, 0 < anchorW β I J` is FALSE at *every* β — so no placement of β makes the structure inhabitable by the constructed object. Instead, keep the name `WilsonLoopExpectation` and replace its fields with the two the constructed W actually satisfies (`∀ I J, |W I J| ≤ 1` and `W 0 0 = 1`), instantiate it with `anchorW β` — the first Wilson-loop instance built from constructed physics — and keep positivity as a hypothesis-bearing theorem where it is true. Breakage is zero: the structure has exactly one code reference in the tree, its own declaration line.

## Reframe — is the proposal asking the right question?

The proposal asks "where should β live in `WilsonLoopExpectation`?" That presupposes β is the missing piece — that with β in scope, `expectation_pos` becomes true of the constructed object. It does not. I proved this session (pure kernel) that `anchorW β 2 1 = 0` for EVERY β: the single-plaquette action leaves 4 of the 2×2 lattice's 8 links free, the 2×1 rectangle crosses one of them exactly once, and the center flip at a free link preserves the Gibbs measure at every β while negating the observable. So `∀ I J, 0 < W I J` is false at β = 0 AND at every β > 0. The right question is: "what is the honest shape of the Wilson-loop interface, given that the constructed W is exactly zero on an identifiable family of loops at every β?" The answer is that the universal positivity field must go — not be relocated, not be conditioned on β, not be weakened to `0 ≤` — and what replaces it is the two-sided bound (proved, universal) plus the exact normalization (proved), with positivity surviving as a hypothesis-bearing theorem at the points where it is actually true. Read that way, road-003 U4b-iii is not blocked on a design decision at all. It is closable this session, with a landing rather than a compromise.

## Adversarial verdict: **REFUTED** (confidence 80)

"Reject their recommendation. Do NOT delete or replace `WilsonLoopExpectation`'s fields. Instead:\n\n1. LAND THEIR MATHEMATICS, IN ONE PLACE THAT COMPILES. Add `plaqHolonomy_centerFlip_miss`, `wilsonGibbsAction_centerFlip_free`, `loopExpectation_free_zero`, `anchorW_two_one_zero`, `anchorW_refutes_universal_positivity` to `PlaquettePositivity.lean` (~45 lines, no new imports -- I verified it reaches RectangleHaarPoint via HaarMomentDerivative). NOT RectangleExpectation.lean: that is an import cycle. This is a genuine strengthening of s888/s895 -- from beta = 0 to every beta -- and it is the real product of their session.\n\n2. TOUCH THE DOCSTRING, NOT THE FIELDS. In `LatticeGaugeTheory.lean` (~704-737), extend the `expectation_pos` docstring with the two facts now proved: (i) at beta = 0 the field is false for EVERY constructed Wilson-Gibbs measure, cite `loopExpectation_haar_zero` (already in the tree, P-general); (ii) at every beta it is false for any measure whose action family leaves a free edge the loop crosses an odd number of times, cite `anchorW_refutes_universal_positivity`. No field change means no signature drift, no `.signature-registry` churn, and no published name silently redefined.\n\n3. TAKE OPTION (b), THE PROPOSAL'S OWN PICK, ENDORSED INDEPENDENTLY BY THE s903 AUDIT VERDICT U48__audit-025. Add a NEW, differently-named weaker interface in a NEW module downstream of PlaquettePositivity (~50 lines) with their two fields -- `expectation_abs_le_one` and `expectation_zero_zero` -- instantiate it with `anchorW beta`, and add `anchorObservable_pos_one_one` (which I confirmed is new, four lines, pure kernel). Name it `BoundedLoopObservable`, not `WilsonLoopObservable`: I verified in kernel that it is inhabited by `fun I J => if I = 0 and J = 0 then 1 else 0`, so it carries no Wilson-loop content and its name must not claim any.\n\n4. REPRICE U4b-iii, DO NOT LAND IT. Road-003 stays 7 landed of 8, with U4b-iii restated as the charter build-queue item it actually is: construct a FULL plaquette family for d=2, L=2 (4 plaquettes, every edge covered twice, no free edges), then decide where beta enters the type. The proposal's question survives, correctly scoped.\n\n5. FIX THE PUBLISHED SURFACES AS A SEPARATE, UNCONDITIONAL ITEM. `Papers/modules/PhysProof_Physics_QFT_Constructive_LatticeGaugeTheory.html:174` AND `.papers-db` both still publish the justification s888 refuted; the page is from commit b0fef32c3, 2026-05-29, three months before s888 (2026-08-26). Regenerate BOTH together. Amend `docs/STRATEGY.md:52`. This is owed whatever is decided about the structure.\n\nRESOLUTION NOTE FOR THE PROPOSAL: 'Answered, not as asked. beta is necessary (loopExpectation_haar_zero, P-general at beta=0) and not sufficient (anchorW_refutes_universal_positivity, every beta, singleton family). The obstruction is the action family, not the type. Option (b) executed as a separately-named weaker interface; expectation_pos preserved as a specification.'"

### Claims the verifier REFUTED

- THEIR CENTRAL REFRAME IS WRONG: 'beta is not the missing piece' / 'the proposal asks the wrong question'. The tree ALREADY contains `loopExpectation_haar_zero` (PhysProof/Physics/QFT/Constructive/RectangleHaarPoint.lean:201), whose signature is `(P : Finset (Fin 4 -> E x Bool)) (e0 : E) (l : List (E x Bool)) (hodd : Odd (hits l e0)) : loopExpectation (N := 2) (E := E) P 0 l = 0` -- GENERAL in the plaquette family P. So `forall I J, 0 < expectation I J` is already false at beta = 0 for EVERY constructed Wilson-Gibbs measure, degenerate or not, and has been since s895. beta IS a missing piece. Their new theorem shows there is a SECOND missing piece (the action family). The proposal's question was incomplete, not wrong.
- THEIR REFUTATION IS A PROPERTY OF THE SINGLETON ACTION FAMILY, NOT OF beta OR OF WILSON LOOPS. Measured: `anchorW` (RectangleExpectation.lean:239) is `wilsonW` over a ONE-element Finset on d=2, L=2. I enumerated the lattice by #eval: 8 edges total, 4 touched by the action plaquette, 4 free. Measured: NO full plaquette family exists anywhere in the tree -- `grep -rn 'allPlaquettes|plaquetteSet|fullPlaq'` over PhysProof/ returns zero hits, and every constructed measure is `{p}` or `{anchorPlaquette}`. So the recommendation deletes a field from a general specification because the only available witness is a degenerate toy. That is fitting the spec to the witness.
- THEIR REPLACEMENT STRUCTURE IS STRICTLY WEAKER THAN OPTION (c), WHICH THEY REJECTED. Current fields give `0 < W <= 1`; option (c) gives `0 <= W <= 1`; theirs gives `-1 <= W <= 1` plus `W 0 0 = 1`. I verified pure-kernel (`lake env lean`, axioms `[propext, Classical.choice, Quot.sound]`) that their structure is inhabited by `fun I J => if I = 0 and J = 0 then 1 else 0` -- the zero-everywhere-but-the-origin fiction, which the CURRENT structure excludes. Their own section 4 argument ('the structure admits fictions and excludes the truth') therefore applies with greater force to their replacement, which they present as the fix for it.
- THEIR PLACEMENT PLAN DOES NOT COMPILE. Cost item (3) puts `anchorW_two_one_zero` and `anchorObservable_pos_one_one` in `RectangleExpectation.lean`. Both need `plaqExpectation_pos`, which lives in `PlaquettePositivity.lean:103`. I proved the cycle two ways: (i) a probe importing exactly RectangleExpectation's own three PhysProof imports fails with `error(lean.unknownIdentifier): Unknown identifier PhysProof.LatticeRectangle.plaqExpectation_pos`; (ii) PlaquettePositivity's transitive import closure is ['GibbsDensityIntegral','HaarMomentDerivative','HaarPointExpectation','LatticeGaugeTheory','LatticeRectangle','LoopObservableNondegenerate','PlaquetteExpectation','RectangleExpectation','RectangleHaarPoint','WilsonConfiguration','WilsonGibbsMeasure'] -- it CONTAINS RectangleExpectation. So their 'WHAT BREAKS: nothing' is false: their own item (3) is an import cycle. (Their separate claim that PlaquettePositivity needs no new imports IS correct -- it reaches RectangleHaarPoint via HaarMomentDerivative:54.)
- 'KEEPING THE NAME MEANS STALE PROSE ... A LOUD, GREPPABLE FAILURE INSTEAD OF A SILENT ONE' IS FALSE, AND THEY CONTRADICT THEMSELVES. Lean docstrings are strings; deleting a field produces no build error in any of the 26 prose references. They admit exactly this in their own inference list ('nothing in the build checks a docstring ... so a miss is silent'). Keeping the name produces ZERO build-time signal while silently redefining a published name to mean something weaker.
- THE `.refuted-axioms.json` PRECEDENT IS A CATEGORY ERROR. I read the registry: its own `description` field says 'Registry of project AXIOMS that are KERNEL-REFUTED (False is derivable from the axiom as stated)'. All 7 `retired` entries are axioms (adjointFieldMap_exists_axiom, constructSpectralPVM_domain_scalarMeasure_axiom, bisectLimit_is_eigenvalue_axiom, bisectNth_converges_to_ith_axiom, freeScalarField_fieldMap_map_add_axiom, integralBounded_indicatorBdd_tendsto_axiom, weighted_stepFun_L2_convergence). A refuted AXIOM makes the tree unsound and must go. A STRUCTURE asserts nothing; a field no currently-available object satisfies leaves it uninstantiated, never unsound. There is no soundness pressure here, so the 'refuted -> deleted' precedent does not transfer.
- THE STALE-SURFACE SWEEP UNDERCOUNTS. They name only `Papers/modules/PhysProof_Physics_QFT_Constructive_LatticeGaugeTheory.html`. I measured the identical refuted sentence 'strictly positive on opens' in `.papers-db` (grep -c returns 1) -- and this project's own memory note `papers_export_traps` (s894/895) records that `.papers-db` runs BEHIND the module pages, so regenerating one without the other is a known trap. They also missed `docs/STRATEGY.md:52` -- a GOVERNING document in CLAUDE.md's always-load list -- which reads 'The repo currently has no genuine Wilson-Gibbs measure -- WilsonLoopExpectation has *assumed* fields'. That sentence goes false under their change and is outside their 10-file sweep. `.signature-registry` also carries a `WilsonLoopExpectation` entry, so a field change is a signature-drift event they never mention.
- THEY DID NOT SURFACE THE EXISTING AUDIT VERDICT ON THIS EXACT QUESTION. `META/audit-2026-09-03/raw/verdicts/U48__audit.jsonl` finding U48__audit-025 is `reproduce: confirmed`, `handled: already_handled`, and endorses option (b) verbatim, adding two concrete items -- instantiate `anchorW` at (0,0) and (1,1), and add `expectation_zero_zero : expectation 0 0 = 1` as a new provable field. They re-derived `expectation_zero_zero` without citing it. Worse, their own refutation KILLS that audit's other prescription ('leave general (I,J) positivity as a sorry field-proof'): that sorry would now sit on a statement proved FALSE for the anchor. That is a genuine, reportable consequence of their work and they never drew it.
- MINOR: 'grep -n \bsorry\b | grep -v assert_no_sorry returns nothing across all eight' does not reproduce exactly -- it returns two lines, `WilsonGibbsMeasure.lean:263` and `WilsonConfiguration.lean:146`, both ordinary comments ('no project axiom, no sorry, no native_decide'). The substantive claim (the modules are sorry-free) is confirmed. MINOR: their legacy `SpectralMeasure` count of 95 did not reproduce -- my comment-stripper returns 174 substring occurrences and a raw word-boundary grep returns 274 lines. The order-of-magnitude point (vs 1) stands.

### Options the researcher missed

- (d) KEEP THE STRUCTURE UNCHANGED, LAND THE REFUTATION, REPRICE U4b-iii. The new theorems are the real result. Land them; amend the `expectation_pos` DOCSTRING only (no field change, so no signature drift, no published-name redefinition) to record that the field is unsatisfiable by any single-plaquette-action measure at any beta, and unsatisfiable by ANY constructed measure at beta = 0. Then U4b-iii is answered rather than landed: the honest answer to 'where should beta live' is 'beta is necessary and not sufficient -- the tree has never constructed a full plaquette family'. Road stays 7/8 with U4b-iii repriced to a build-queue item.
- (e) OPTION (b) AS BOTH THE PROPOSAL AND THE s903 AUDIT INDEPENDENTLY RECOMMEND -- a SECOND, DIFFERENTLY-NAMED weaker interface. This buys everything additive they want (the instance, the two-sided bound, W(0,0)=1, anchorObservable_pos_one_one) at zero cost to the published spec, and makes the weakening visible as a distinct, weaker TYPE rather than a silent redefinition of a published NAME. Name it for what it is (`BoundedLoopObservable`, not `WilsonLoopObservable`), since it is satisfied by the zero-but-the-origin fiction and carries no Wilson-loop content. This is my recommendation, combined with (d)'s docstring amendment.
- (f) THE BorelPVM LEGACY PRECEDENT, WHICH THEY DISMISSED ON A DEFECTIVE ARGUMENT. They rejected it because the legacy `SpectralMeasure` had ~95 code references and this has 1, and because the 'additive-only mandate' is in no governing doc (I confirmed: `grep -rn 'additive-only' AUTONOMY.md DIRECTIVES.md PROTOCOLS.md OPERATIONS.md CLAUDE.md docs/` returns empty; it survives only in s725-751 journals, `.references-db`, `.strategy-index.json`, and two Lean docstrings). But reference count is an argument about BREAKAGE, and breakage is zero either way; it is not an argument about whether a condemned interface may be kept beside a successor. The precedent's actual content -- keep the condemned grade, let a successor carry the flagship -- is precisely option (e), and it transfers cleanly.
- (g) BUILD THE FULL PLAQUETTE FAMILY. `wilsonW` is already general in `P : Finset (Fin 4 -> Edge d L x Bool)`. On d=2, L=2 there are 4 plaquettes over 8 edges, each edge covered exactly twice, so a full family has NO free edges and their center-flip argument dies. That is the genuine charter build-queue item U4b-iii should become. It does not make `expectation_pos` provable (beta = 0 still refutes it, P-generally), which is exactly why beta must still enter the type -- the proposal's original question, now correctly scoped.

### Executability

"PARTIALLY. The mathematics compiles; the plan does not.\n\nWHAT I REPRODUCED (all via `timeout 600 lake env lean -DmaxHeartbeats=500000`, this session): I copied their `wl_probe5_final.lean` unchanged and re-ran it. `Probe.loopExpectation_free_zero`, `Probe2.anchorW_two_one_zero` and `Probe2.anchorW_refutes_universal_positivity` all report `depends on axioms: [propext, Classical.choice, Quot.sound]`. Pure kernel, sorry-free, exit 0. I independently re-derived `anchorObservable_pos_one_one` in my own file: same axiom set. Their kernel work is real and is the most valuable thing in the submission.\n\nWHAT BREAKS THAT THEY DID NOT MENTION:\n1. IMPORT CYCLE (blocking). Their cost item (3) places `anchorW_two_one_zero` and `anchorObservable_pos_one_one` in `RectangleExpectation.lean`. Both need `plaqExpectation_pos` (PlaquettePositivity.lean:103). A probe carrying exactly RectangleExpectation's three PhysProof imports fails: `Unknown identifier PhysProof.LatticeRectangle.plaqExpectation_pos`. And PlaquettePositivity's transitive closure contains RectangleExpectation (via HaarMomentDerivative:54 -> RectangleHaarPoint:56 -> RectangleExpectation). So satisfying item (3) requires RectangleExpectation to import PlaquettePositivity -- a cycle. Fix is easy (both theorems go in PlaquettePositivity, or a new downstream module) but it falsifies their 'WHAT BREAKS: nothing' and their cost table. This is exactly the s904 lesson: a green standalone probe proves the mathematics, not the placement.\n2. `docs/STRATEGY.md:52` -- a governing, always-load document -- asserts `WilsonLoopExpectation` has *assumed* fields. Goes false. Not in their 10-file sweep.\n3. `.papers-db` carries the same refuted sentence as the module HTML (1 hit). Per the project's own `papers_export_traps` memory, the two drift; regenerating one alone is a known trap. Their item (5) names only the HTML.\n4. `.signature-registry` has a `WilsonLoopExpectation` entry; changing fields is a signature-drift event.\n5. Their `WilsonLoopExpectation.le_one` in RectangleExpectation is fine (the structure lives in LatticeGaugeTheory, which RectangleExpectation imports). That one placement works.\n\nI did not run `lake build` (read-only), so like them I inherit the stale-olean caveat. Zero code consumers is confirmed independently: my own comment-stripper over `PhysProof/**/*.lean` returns exactly one code occurrence, `LatticeGaugeTheory.lean:716: structure WilsonLoopExpectation where`."

### Claims in the proposal that are STALE

- 'WilsonLoopExpectation (LatticeGaugeTheory.lean:652)' — it is at :716 (docstring :704). The file grew, partly from s905's witness-census additions to the same file (commit 731efcedf, +67 lines above it).
- 'it changes a published structure that other declarations ... reference' — FALSE. Measured: 1 code occurrence, its own declaration. Zero other declarations reference it.
- 'The structure is referenced by creutzRatio/stringTension consumers' — FALSE. Both take `W : ℕ → ℕ → ℝ` (:683, :701) and never mention the structure.
- 'at least one paper references it' — MISLEADING. The only Papers/ hit is a generated module HTML page, not a companion paper. The real finding is worse than the claim: that page was generated 2026-05-29, three months BEFORE s888, and still publishes the exact justification s888 refuted.
- 'it makes every existing instance a compile error until amended' (cost of option (a)) — VACUOUS. There are no existing instances. Option (a)'s stated cost is zero.
- 'the structure's expectation_pos is TRUE of the constructed object on beta > 0' — FALSE, and this is the load-bearing error. `anchorW β 2 1 = 0` at every β (proved this session, pure kernel). What is true at β>0 is `0 < plaqExpectation {p} β p`, the 1×1 case on a singleton action family — not the universal `∀ I J` field.
- Option (b)'s 'a SECOND structure carrying beta, with the s895 theorems as its fields' — not executable as stated. The s895 theorems have no `∀ I J` positivity to put in a field; a β-carrying successor with the same positivity field is equally uninhabitable.
- Option (c) is rejected in the proposal for the wrong reason. It is not that weakening `0 < W` to `0 ≤ W` retires a TRUE statement — the statement is false. `0 ≤ W I J` universally is also unproved (the observable is sign-indefinite). (c) is wrong, but as an unproved weakening, not as a forfeited proof.
- The task's suggested fourth option (the BorelPVM LEGACY precedent) does not transfer: that legacy grade was kept under an additive-only mandate that is in no current governing doc, and it had 95 code references against this structure's 1.

### Cost

Small and almost entirely additive. (1) `LatticeGaugeTheory.lean` lines 704–737 (34 lines): keep `structure WilsonLoopExpectation`, delete the `expectation_pos` field (false of the constructed object) and the `expectation_le_one` field (derive it), add `expectation_abs_le_one : ∀ I J, |expectation I J| ≤ 1` and `expectation_zero_zero : expectation 0 0 = 1`; rewrite the docstring. Net ~-10/+18 lines. (2) `PlaquettePositivity.lean` (+~40 lines): append `plaqHolonomy_centerFlip_miss`, `wilsonGibbsAction_centerFlip_free`, `loopExpectation_free_zero` — NO new imports needed, it already imports HaarMomentDerivative and GibbsDensityIntegral. (3) `RectangleExpectation.lean` (+~30 lines): `WilsonLoopExpectation.le_one`, `anchorObservable`, `anchorW_two_one_zero`, `anchorObservable_pos_one_one`. (4) Docstring sweep: 26 prose references across 10 files, chiefly the "no WilsonLoopExpectation instance" / "every instance is spec-level data" sentences in PlaquetteExpectation, RectangleExpectation, HaarMomentDerivative, HaarPointExpectation, RectangleHaarPoint, LatticeRectangle, PlaquettePositivity. (5) Regenerate `Papers/modules/PhysProof_Physics_QFT_Constructive_LatticeGaugeTheory.html` (line 174 publishes a refuted claim). (6) road-003 U4b-iii → landed, road complete 8/8; proposal → resolved. WHAT BREAKS: nothing — zero code consumers, measured. WHAT MUST BE RE-PROVED: nothing existing; the three new theorems need a full `lake build` (they pass `lake env lean` pure-kernel today).

### Risks

- My three new theorems were verified with `lake env lean`, which the s904 memory note records as reading stale upstream oleans. A full `lake build` must confirm before landing. If `loopExpectation_free_zero` fails there, the whole reframe collapses back to the proposal's framing.
- 26 prose references across 10 files must be swept. Nothing in the build checks a docstring, so a missed one recreates exactly the `detect-refuted-called-debt.py` defect class — prose describing a field that no longer exists.
- Keeping the name `WilsonLoopExpectation` while changing its fields means any external citation of `.expectation_pos` now names a nonexistent field. I judge that a feature (loud, greppable failure) rather than a bug, but it is a published-surface change.
- The honest restatement is still inhabitable by toys (`fun _ _ => 1`). It does not become a tight specification — it becomes one the real object can also satisfy, which it could not before.
- `anchorW β 2 1 = 0` is a real physical fact about a single-plaquette action on a 2×2 lattice, not a defect in the construction. Someone may read the landed theorem as a failure of the construction rather than as the correct value; the docstring must say so explicitly.
- Regenerating the module HTML page may touch the `.papers-db` export path, which memory records as lagging two module pages — a separate known trap.

### What would change the recommendation

- A full `lake build` in which `loopExpectation_free_zero` or `anchorW_two_one_zero` fails to compile — i.e. my pure-kernel result was a stale-olean artifact.
- A plaquette family P covering every link of the lattice, together with a proof of `∀ I J, 0 < wilsonW P β x μ ν I J` for β > 0. That would make option (a) live and my reframe wrong. I doubt it exists: with a full action, `wilsonGibbsAction_singleton` no longer applies and the tree proves no positivity at all, not even at (1,1).
- Evidence that `WilsonLoopExpectation` is cited by name in an external publication in a way that forbids changing its fields — then keep the fields, mark the structure LEGACY-with-refutation in the BorelPVM style, and add the honest successor alongside. That is the proposal's option (b), and it becomes correct only under that constraint.
- A standing project rule I did not find that forbids removing a field from a published structure. I checked AUTONOMY.md, DIRECTIVES.md, PROTOCOLS.md, OPERATIONS.md, CLAUDE.md and docs/*.md for 'additive-only' and found nothing current.
- Mischa preferring a rename (`WilsonLoopObservable`) over re-fielding in place — same work, same cost; I chose in-place to preserve the published name, but it is a taste call, not a proof call.

### Measured this session

- Line number STALE: the proposal cites `LatticeGaugeTheory.lean:652`; the structure is at `:716`, docstring opening at `:704`, last field at `:737` (`sed -n '704,737p'`).
- `WilsonLoopExpectation` has exactly **1** comment-stripped code occurrence in all of `PhysProof/**/*.lean` — its own `structure WilsonLoopExpectation where` line at :716. Total references 27, of which 26 are prose, spread over 10 files (python comment-stripper + `grep -rl | wc -l`, run this session).
- Lean itself confirms zero instances: `example : Nonempty PhysProof.Constructive.WilsonLoopExpectation := by exact?` → `exact? could not close the goal`, with PlaquettePositivity + RectangleExpectation imported.
- `creutzRatio` (:683) and `stringTension` (:701) take `W : ℕ → ℕ → ℝ` directly. Neither mentions the structure. The proposal's blast-radius claim — 'referenced by creutzRatio/stringTension consumers' — is FALSE.
- The only `Papers/` hit is `Papers/modules/PhysProof_Physics_QFT_Constructive_LatticeGaugeTheory.html`, a GENERATED module page (commit b0fef32c3, 2026-05-29), not a companion paper. s888 landed 2026-08-26 (commit 5b9695952) — the page predates the refutation by 3 months and its line 174 still publishes the refuted justification verbatim: 'strict positivity (the integrand is continuous and product Haar measure is strictly positive on opens)'. `grep -c 's888|refut|sign-indefinite|β = 0'` on that page returns 0.
- The eight s895/s888 modules are real and clean: every `sorry` substring hit is an `assert_no_sorry` line (counts match exactly per file); `grep -n '\bsorry\b' | grep -v assert_no_sorry` returns nothing across all eight.
- `plaqExpectation_pos` (PlaquettePositivity.lean:103) is real: `{β : ℝ} (hβ : 0 < β) : 0 < plaqExpectation (N := 2) {p} β p` — note the **singleton** plaquette family `{p}`. `su2_anchor_zero_at_haar_positive_beyond` (:159) is real, both under `assert_no_sorry` + `assert_pure_kernel`.
- There is NO positivity theorem for `wilsonW` anywhere: `grep -rn '0 < wilsonW|0 < loopExpectation|0 < anchorW|wilsonW_pos'` returns exactly one hit — `RectangleHaarPoint.lean:515`, which is a NEGATION at β = 0.
- PROBE: the residual obligation of a `WilsonLoopExpectation` instance from `anchorW β` is exactly `⊢ 0 < anchorW β I J` for arbitrary `I J` (trace_state). `expectation_le_one` discharges cleanly via `le_of_abs_le (abs_anchorW_le_one β I J)`.
- PROBE: `0 < anchorW β 0 0` and `0 < anchorW β 1 1` (β>0, via `wilsonW_one_one` + `plaqExpectation_pos`, 4 lines — NEW, nobody had written it) both elaborate. `0 < anchorW β 2 1`: `exact?` fails.
- **DECISIVE, kernel-checked this session:** `hits (rectangleLoop O 0 1 2 1) (shiftBy O 0 1, 0) = 1` (ODD, by `decide`), and that edge differs from all four edges of `anchorW`'s single action plaquette (4 × `decide`). `wilsonGibbsAction P U = ∑_{p∈P}(1 − (1/N)Re tr(plaqHolonomy U p))` (WilsonGibbsMeasure.lean:183) depends on U only through P's edges.
- **I PROVED IT:** new theorems `plaqHolonomy_centerFlip_miss`, `wilsonGibbsAction_centerFlip_free`, `loopExpectation_free_zero` ⟹ `anchorW_two_one_zero (β : ℝ) : anchorW β 2 1 = 0` for EVERY β, and `anchorW_refutes_universal_positivity (β) : ¬ (∀ I J, 0 < anchorW β I J)`. All three `#print axioms` → `[propext, Classical.choice, Quot.sound]` (pure kernel, sorry-free).
- The structure IS trivially inhabitable: `fun _ _ => 1` and `fun i j => Real.exp (-σ*i*j)` both elaborate as instances. So it admits fictions and (measured above) provably excludes the constructed physics.
- The honest restatement WORKS: `WilsonLoopObservable` with fields `expectation_abs_le_one` + `expectation_zero_zero` is inhabited by `anchorW β` via `abs_anchorW_le_one` / `anchorW_zero_zero`, plus `anchorObservable_pos_one_one` for β>0. Both pure kernel.
- The BorelPVM precedent does NOT apply: legacy all-sets `SpectralMeasure` has **95** comment-stripped code occurrences vs this structure's **1**; and 'additive-only mandate' appears in NO current governing doc (AUTONOMY.md, DIRECTIVES.md, PROTOCOLS.md, OPERATIONS.md, CLAUDE.md, docs/*.md all return empty) — only in s725–751 journals and one BorelSpectralMeasure docstring.
- The LIVE precedent is `.refuted-axioms.json`: 0 live axioms, 7 retired, ALL of shape refuted→DELETED (most recent: `weighted_stepFun_L2_convergence`, refuted s800, deleted s906 — one session ago). Zero entries of shape 'refuted → kept with a disclaimer'.
- road-003 has 8 ingredients, 7 `landed`, `U4b-iii-instance-with-restriction` `open`. The proposal's '7 of 8' is accurate.
- The witness census (`.unwitnessed-structure-report.json`, generated 2026-09-19, 440 files, 239 structures) does NOT contain `WilsonLoopExpectation` — its finding rule is `binder_sites ≥ 3` with zero witnesses, and this structure has ZERO binder sites.

### Full reasoning

# road-003 U4b-iii — the proposal is asking the wrong question

## 1. The proposal's premise is refuted, and I refuted it in kernel

The rationale's load-bearing sentence is:

> "the structure's `expectation_pos` is TRUE of the constructed object on beta > 0 and FALSE at beta = 0, and the type cannot say which."

The first half is false. Here is the argument, all of it kernel-checked this session.

`anchorW β` is `wilsonW` over a **singleton** plaquette family — one plaquette on a d=2, L=2 lattice (RectangleExpectation.lean:239). `wilsonGibbsAction P U = ∑_{p∈P}(1 − (1/N)·Re tr(plaqHolonomy U p))` (WilsonGibbsMeasure.lean:183), so the action depends on `U` **only through the four edges of that one plaquette**. The lattice has 8 edges. Four are free — the action never sees them.

The 2×1 rectangle crosses one of those free edges exactly once. Measured by `decide`:

```
hits (rectangleLoop O 0 1 2 1) (shiftBy O 0 1, (0 : Fin 2)) = 1      -- ODD
(shiftBy O 0 1, 0) ≠ each of the four action-plaquette edges          -- 4 × decide
```

The center flip at a free edge therefore preserves the whole Wilson–Gibbs measure at **every** β (the density `exp(−β·S)` is unchanged because `S` is unchanged; Haar is left-invariant), while `loopObservable_centerFlip_mul` negates the observable. An integral equal to its own negation is zero.

I proved it:

```lean
theorem plaqHolonomy_centerFlip_miss (e₀ : E) (U : ConfigSpace 2 E)
    (p : Fin 4 → E × Bool) (h : ∀ i, (p i).1 ≠ e₀) :
    plaqHolonomy (centerFlip e₀ * U) p = plaqHolonomy U p := by
  unfold plaqHolonomy
  rw [edgeFactor_centerFlip_miss e₀ U (p 0) (h 0),
      edgeFactor_centerFlip_miss e₀ U (p 1) (h 1),
      edgeFactor_centerFlip_miss e₀ U (p 2) (h 2),
      edgeFactor_centerFlip_miss e₀ U (p 3) (h 3)]

theorem wilsonGibbsAction_centerFlip_free (e₀ : E)
    (P : Finset (Fin 4 → E × Bool))
    (hfree : ∀ p ∈ P, ∀ i, (p i).1 ≠ e₀) (U : ConfigSpace 2 E) :
    wilsonGibbsAction (N := 2) P (centerFlip e₀ * U)
      = wilsonGibbsAction (N := 2) P U := by
  unfold wilsonGibbsAction
  refine Finset.sum_congr rfl ?_
  intro p hp
  rw [plaqHolonomy_centerFlip_miss e₀ U p (hfree p hp)]

/-- If the loop traverses an edge the action never touches an ODD number
of times, its expectation is exactly zero at EVERY β. -/
theorem loopExpectation_free_zero (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (e₀ : E) (l : List (E × Bool)) (hodd : Odd (hits l e₀))
    (hfree : ∀ p ∈ P, ∀ i, (p i).1 ≠ e₀) :
    loopExpectation (N := 2) (E := E) P β l = 0 := by
  unfold loopExpectation wilsonGibbs
  rw [integral_gibbsMeasure (configMeasure 2 E) (wilsonGibbsAction P)
        (continuous_wilsonGibbsAction P) β (loopObservable (N := 2) l)]
  have : ∫ U, Real.exp (-β * wilsonGibbsAction (N := 2) P U) *
      loopObservable (N := 2) l U ∂(configMeasure 2 E) = 0 := by
    refine integral_eq_zero_of_mul_left_eq_neg (g := centerFlip e₀) ?_
    intro U
    rw [wilsonGibbsAction_centerFlip_free e₀ P hfree U,
        loopObservable_centerFlip_mul e₀ l hodd U, mul_neg]
  rw [this, mul_zero]

theorem anchorW_two_one_zero (β : ℝ) : anchorW β 2 1 = 0 := by
  unfold anchorW wilsonW
  exact loopExpectation_free_zero _ β freeEdge _ (by decide) (by decide)

theorem anchorW_refutes_universal_positivity (β : ℝ) :
    ¬ (∀ I J : ℕ, 0 < anchorW β I J) := by
  intro h
  have := h 2 1
  rw [anchorW_two_one_zero β] at this
  exact lt_irrefl 0 this
```

`#print axioms` on all of these returns `[propext, Classical.choice, Quot.sound]`. Sorry-free, pure kernel. Full probe source is at `/tmp/claude-1000/-home-mischa-projects-PhysProof/0192243d-a2e3-41eb-befe-5f21c2389637/scratchpad/wl_probe5_final.lean` — **copy it out of tmpfs before it dies** (the s904 memory note).

**Consequence: β is not the missing piece.** Options (a) and (b) both preserve a `∀ I J, 0 < expectation I J` field. Neither produces a type the constructed object can inhabit — at any β, in either structure. The proposal's three options are three answers to a question that does not have the premise it assumes.

## 2. The pincer

The only β>0 positivity in the tree is `plaqExpectation_pos`, and it routes through `wilsonGibbsAction_singleton` — it **requires** the singleton action family. That is exactly the regime where free links exist and universal positivity is now refuted. Go the other way, to a full plaquette family with no free links, and `loopExpectation_free_zero` no longer applies — but neither does `plaqExpectation_pos`, so there is then no positivity proved at all, not even at (1,1).

Either way, no structure with a universal positivity field is instantiable from the construction today.

## 3. The blast radius is zero, and the proposal's measurement of it is wrong

The proposal says option (a) "changes a published structure that other declarations and at least one paper reference" and "makes every existing instance a compile error".

Measured, comment-stripped, across all of `PhysProof/**/*.lean`:

| | count |
|---|---|
| `WilsonLoopExpectation` code references | **1** (its own `structure` line, :716) |
| total references incl. prose | 27 |
| prose-only | 26, across 10 files |
| instances | **0** (`exact? ` on `Nonempty WilsonLoopExpectation` fails) |
| binder sites | **0** |

`creutzRatio` (:683) and `stringTension` (:701) take `W : ℕ → ℕ → ℝ`. They never mention the structure. There are no instances to break. Option (a)'s stated cost is vacuous.

The "paper" is `Papers/modules/PhysProof_Physics_QFT_Constructive_LatticeGaugeTheory.html`, a generated module page from commit b0fef32c3 (2026-05-29) — three months before s888 (2026-08-26). Its line 174 still publishes the exact justification s888 refuted: *"strict positivity (the integrand is continuous and product Haar measure is strictly positive on opens)"*. The page has zero mentions of the refutation. That is a live honesty defect on a published surface, independent of this decision.

## 4. The structure admits fictions and excludes the truth

Both of these elaborate as instances:

```lean
noncomputable def toyInstance : WilsonLoopExpectation where
  expectation := fun _ _ => 1
  expectation_pos := fun _ _ => by norm_num
  expectation_le_one := fun _ _ => le_refl 1
```

and the `exp(−σIJ)` area-law toy. So the structure is not vacuous — it is worse. It is a specification that `fun _ _ => 1` satisfies and the constructed Wilson-loop expectation provably cannot. That is the inversion a specification is supposed to prevent.

## 5. Why the two precedents point opposite ways, and which one governs

The task pointed me at BorelPVM / BorelSpectralMeasure — a condemned grade kept as LEGACY. It does not transfer:

- the legacy all-sets `SpectralMeasure` has **95** comment-stripped code occurrences; this has **1**. It was kept because deleting it would have broken the tree.
- its own docstring says it "stays in place (**additive-only mandate**)". That mandate appears in **no** current governing document — I checked AUTONOMY.md, DIRECTIVES.md, PROTOCOLS.md, OPERATIONS.md, CLAUDE.md and every `docs/*.md`. It survives only in s725–751 journals.

The governing precedent is one session old. `.refuted-axioms.json`: 0 live, 7 retired, **every one** of shape refuted → deleted, refutation recorded in `retired`. The most recent is `weighted_stepFun_L2_convergence` (refuted s800, deleted s906). There is not a single entry of shape "refuted → kept with a disclaimer".

## 6. The recommendation, concretely

Keep the published **name**; replace the **fields** with the theorems the constructed object satisfies. I verified this instantiates:

```lean
structure WilsonLoopExpectation where
  expectation : ℕ → ℕ → ℝ
  expectation_abs_le_one : ∀ I J, |expectation I J| ≤ 1
  expectation_zero_zero : expectation 0 0 = 1

theorem WilsonLoopExpectation.le_one (W : WilsonLoopExpectation) (I J : ℕ) :
    W.expectation I J ≤ 1 := le_of_abs_le (W.expectation_abs_le_one I J)

/-- THE FIRST INSTANCE BUILT FROM CONSTRUCTED PHYSICS. -/
noncomputable def anchorObservable (β : ℝ) : WilsonLoopExpectation where
  expectation := anchorW β
  expectation_abs_le_one := abs_anchorW_le_one β
  expectation_zero_zero := anchorW_zero_zero β

/-- Positivity where it is actually true — a theorem with hypotheses,
not a field pretending to be universal. -/
theorem anchorObservable_pos_one_one {β : ℝ} (hβ : 0 < β) :
    0 < (anchorObservable β).expectation 1 1 := by
  show 0 < anchorW β 1 1
  unfold anchorW
  rw [wilsonW_one_one]
  exact plaqExpectation_pos (E := Edge 2 2) ((fun _ => 0 : Site 2 2), 0) _
    rfl (by decide) (by decide) (by decide) hβ
```

Both pure kernel. Note `anchorObservable_pos_one_one` is also new — the (1,1) positivity of the constructed anchor had never been written down, and it falls out in four lines from two landed theorems.

Keeping the name means stale prose citing `.expectation_pos` now names a field that does not exist: a loud, greppable failure instead of a silent one.

**Homes.** `loopExpectation_free_zero` belongs in `PlaquettePositivity.lean` — it already imports both `HaarMomentDerivative` and `GibbsDensityIntegral`, so no new imports and no cycle risk. The instance belongs in `RectangleExpectation.lean`, which owns `anchorW`. The structure edit is in `LatticeGaugeTheory.lean:704–737`.

**This closes road-003.** U4b-iii stops being a design question and becomes a landing: 8/8 units, with the first Wilson-loop expectation instance in the tree built entirely from constructed objects, and a new refutation theorem explaining precisely why the old field had to go.

## 7. What I would want checked before landing

A full `lake build`. My theorems pass `lake env lean` against existing oleans, and the s904 memory note records that command reading stale upstream artifacts. Everything in section 1 rests on that build agreeing.
