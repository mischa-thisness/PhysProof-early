# prop-2026-09-19-002 — benchmark-line

Researched 2026-09-21 (post-s907) by the six-proposal fleet. READ-ONLY research; nothing here was executed.

## Recommendation (researcher, confidence 85)

YES, but make the split ADDITIVE rather than substitutive: publish "324 pass / 5 fail (2 are negative controls)" instead of the proposal's "324 pass / 3 honest miss / 2 negative control". Keep `pass_count`/`fail_count` in the JSON exactly as they are and add a `control_count` key beside them. This is ~20 lines across 3 files, zero Lean, zero re-proof, and it is the one form of the change that cannot be read as motivated reclassification — because the original harsh claim ("5 fail") is still printed in full. Separately and more urgently: the dashboard panel that already tells the five apart hardcodes the lithium story onto all three non-mutant rows, so it currently tells a reader that the CO-anharmonicity row and the Hogan row are the primordial-lithium problem. That is a live published falsehood and is worth more than the headline line.

## Reframe — is the proposal asking the right question?

The proposal asks "should we split the published fail count?" The sharper question the tree already answers is: "the project HAS a published taxonomy of these five rows — a three-way one, shipped on the dashboard since 2026-08-21 — so why does the headline use a different, cruder vocabulary, and why is one of its three categories currently told to the wrong rows?" Reframed that way, the work is not inventing categories (which is what makes a split look motivated); it is propagating a category scheme that predates the proposal by a month, and repairing a place where it is misapplied. That reframing also settles item 4 by itself: you cannot be accused of coining flattering labels for labels you were already publishing before anyone noticed the number read badly. And it relocates the urgency — the dashboard telling a reader that the CO-anharmonicity row and the Fermilab Holometer row are the primordial-lithium problem (client-app.js:2559-2561) is a false published statement, which outranks a true-but-terse one.

## Adversarial verdict: **SOUND_WITH_CORRECTIONS** (confidence 82)

"YES to the proposal's item (a), NO to item (b) as worded, and re-order the work. Roughly 14 python lines + ~20 JS lines + one doc sentence. Zero Lean. Zero re-proof.\n\n1. FIRST, AND UNDER EXISTING AUTHORITY: fix the live dashboard falsehoods. There are THREE user-visible ones, not one. (i) client-app.js:8090 — the stat-pill tooltip that currently publishes '5 honestly flagged (1 open lithium-7 tension + 2 planted mutants the falsifier correctly rejects)'; 1+2=3, and I confirmed this string in the LIVE page with live data (329/324/5). This is the worst of them. (ii) :2559-2561 — the two-way story ternary that captions the CO-anharmonicity row and the Fermilab Holometer row as the primordial-lithium problem. (iii) :2574 — the modal footer that accounts for 3 of the 5 rows. Plus three stale strings: :2424, :17636 ('324 pass / 5 fail (open tensions, told honestly)'), :17641 ('The four failing rows' — there are five). Reuse tensionKind() from :17646. ~20 lines, one file, needs `make deploy`. None of this touches a Lean statement, a public count, or the honest-count taxonomy, so DIRECTIVES s837 blanket L2 covers it — no proposal required, ship it today.\n\n2. THEN item (a), but implemented with the discriminator the tree already has. Compute control_count in scripts/extract-experiment-benchmark.py from `pass is False and source_path == \"PhysProof/Validation/MutationTest.lean\"` — the same MUTATION_FILE predicate at build-proof-atlas.py:1280 and the same test at client-app.js:2555. ~6 lines: a counter at :265-266, an increment at :315-317, emit at :368-369. NO MutationTest.lean edit, NO new YAML key, NO EXPERIMENT_FIELDS line, no olean rebuild, and it cannot drift from the atlas because it IS the atlas's predicate. Keep pass_count and fail_count numerically unchanged.\n\n3. Item (b): publish the ADDITIVE parenthetical the researcher is right about — `324 pass / 5 fail (2 are negative controls)` — not the proposal's substitutive '324 pass / 3 honest miss / 2 negative control'. render_experiments_passfail (update-doc-state.py:178-183) becomes ~8 lines and MUST return the current string verbatim when control_count is absent or zero, or a stale JSON breaks nine documents in one pass. Drop 'honest miss': I verified the three bound-names (CO's bound is 'Ideal harmonic oscillator equal spacing', Hogan's is 'Holometer null-consistent band (PRL abstract: excluded to 4.6 sigma)', lithium's is 'Standard BBN prediction (Pitrou 2018)') — none is a PhysProof prediction. But note this does NOT sit cleanly beside the atlas's ownMiss = 4, so do not write 'none of our predictions failed' anywhere.\n\n4. DO NOT WRITE THE 'THIRTEEN DEFINITIONAL PASSES' SENTENCE. It is ~4x below the project's own instrument and would land in a doc that already cites that instrument (VALIDATION-AS-PROOF.md:240). Write instead one sentence with no hand-typed number: 'Two of the five failing rows are mutation-test negative controls whose failure is the control working — kernel-guarded in MutationTest.lean, where a silently-repaired mutant fails to compile. The pass side carries its own asymmetry: the Proof Atlas empirical layer grades every claim by whether it could have failed, and a substantial fraction of the corpus could not have (SELF_BANDED_TAUTOLOGY, UNDEFINED_ZERO_WIDTH, UNFALSIFIABLE_BY_WIDTH). Read the ledger, not the ratio.' If Mischa wants a number there, it must be rendered from the atlas at write time via an AUTO-STATE marker, never typed.\n\n5. Deploy: `make end` refills 8 of the 9 marker sites; `make deploy` is required for glossary.js AND for the client-app.js fixes.\n\nSEPARATELY, AND WORTH MORE THAN ALL OF THE ABOVE: extend the atlas's existing yaml_drift check (build-proof-atlas.py:1481-1499) to cover `pass:`. Today it cross-checks value, uncertainty, year and doi against the Lean Measurement literal but not pass, so the benchmark's entire failure column is hand-typed and unguarded. That is the only change in this area that would give control_count — or fail_count — a real warrant."

### Claims the verifier REFUTED

- THEIR PROSE SENTENCE IS ~4x WRONG, IN THE FLATTERING DIRECTION. They propose writing into docs/VALIDATION-AS-PROOF.md: 'Thirteen of the 324 passes are definitional identities whose bound equals the measured value by construction.' (a) 2 of their 13 do NOT have a degenerate bound: holometer_null_result (bound [-1,1], value 0.0, uncertainty 1.0 — a real Fermilab null result) and sdc_linear_optics_classical_bound (bound [1.584,1.586], unc 0.001); beta_coefficient_su2 is [0.04643,0.04645], also non-degenerate. (b) 10 degenerate-bound rows sit OUTSIDE their 13 — I measured 18 rows with lo==hi, only 8 of which are in their set (the other 10 include cognitive_cycle_s [0.05,0.05], physproof_external_referee_reports [0,0], vericoding_spec_count_total [12504,12504], yao_lean_subset_count [423,423], aifeynman_solved [100,100], engels_month_tasks [144,144], engels_weekday_tasks [49,49]). (c) DECISIVE: the project's own instrument already grades this and gives a far larger number. .proof-atlas/manifest.json (generated 2026-09-20T18:42:22, sessionMax 907) publishes validation.margin.byConstruction = 116 of 415 scored, and validation.klass = {SELF_BANDED_TAUTOLOGY 55, UNDEFINED_ZERO_WIDTH 57, UNFALSIFIABLE_BY_WIDTH 4}. Mapping down to benchmark rows via .empirical-slack-report.json (stale, 2026-08-30 — flagged as such), 51 benchmark rows, 50 of them passes, carry a by-construction claim. Their 'thirteen' would be published in a doc that at line 240 ALREADY cites the atlas empirical layer as the authority on this. That makes it a seventh sibling of the already-open prop-2026-09-12-003 metric-mismatch family. This defect sits in the exact sentence they call 'what makes the change honest rather than flattering'.
- 'The kind: negative-control YAML field I propose mirrors the existing witness_level mechanism (s647), so it should behave identically' — FALSE. witness_level is NOT in EXPERIMENT_FIELDS. It is set at scripts/extract-experiment-benchmark.py:302-303 as an enrichment field with a per-file @dashboard-block fallback defaulting to 'stub'. Their prescribed path (add 'kind' to the :207 whitelist) is a DIFFERENT mechanism, and it fails OPEN: parse_experiment_blocks yaml.safe_loads the whole block and normalize_experiment copies only whitelisted keys, so an unknown YAML key is silently dropped today. Forget the whitelist line and the field vanishes with no error and control_count reads 0.
- 'All nine sites refill [at make end]' — wrong for site 9. dashboard/src/html/glossary.js:1795 is one of the nine marker sites and is dashboard SOURCE. end-session.sh:908 rewrites it, but make end is a DATA sync — the project's own deploy-notice block at end-session.sh:1895-1948 exists for exactly this case. So 1 of the 9 published sites needs make deploy too, not only the client-app.js fix they correctly flagged.
- Their consumer list of pass_count/fail_count undercounts by one: they name client-app.js:1884, :2479, :6217, :17598 and paper-numbers.py:188-189. There is a fifth in client-app.js, at :8087 (var ebPass = hasExp ? (ebStats.pass_count || 0) : 0). That is the same class of miss they charged the proposal with — and it is the line that feeds the worst live defect (see refuted claim below).
- THEY MISSED A LIVE PUBLISHED FALSEHOOD WORSE THAN THE ONE THEY FOUND, ABOUT EXACTLY THESE FIVE ROWS. dashboard/src/html/client-app.js:8090 (clean at HEAD; present in dashboard/dist/index.js built 2026-09-20 12:42) builds the main validation stat-pill tooltip as: ebTotal + ' Lean-theorem experiments across ' + ebDomains + ' domains — ' + ebPass + ' pass' + ', ' + ebFailN + ' honestly flagged (1 open lithium-7 tension + 2 planted mutants the falsifier correctly rejects)'. ebFailN = max(0, ebTotal - ebPass). I FETCHED THE LIVE SITE: https://physproof.thisness.us/ returns 200, 2,093,838 bytes, and contains this string; https://physproof.thisness.us/api/intelligence returns total_experiments 329 / pass_count 324 / fail_count 5. So the live tooltip reads '5 honestly flagged (1 open lithium-7 tension + 2 planted mutants...)'. 1 + 2 = 3, not 5. It is arithmetically self-contradicting inside a single published string, it stamps a three-row taxonomy onto five rows, and it sits on the main stat rail rather than inside a modal.
- Two further hardcoded-three-row sites they missed, both in the same file: client-app.js:2574 — the modal footer 'The two mutants prove the gate rejects wrong numbers; the lithium row proves the project publishes the tension instead of tuning the band' accounts for 3 of the 5 rows (it is in the live bundle); and client-app.js:17636 — the falsifiers view prints '324 pass / 5 fail (open tensions, told honestly)', labelling all five as open tensions, ELEVEN LINES ABOVE the three-way taxonomy at :17646 that contradicts it. Plus the stale comment at :2424 ('tension + two deliberate mutants'). Total: five hardcoded-three-row sites, THREE of them user-visible published text — not the one they found.
- THEIR REFRAME IS ONE LAYER BEHIND THE TREE. They reframe to 'propagate the hand-written three-way JS taxonomy at client-app.js:17646 (s873, 2026-08-21)'. The stronger fact: scripts/build-proof-atlas.py:1280 defines MUTATION_FILE, and :1551/:1560 already separate EMPQ.MUTANT from EMPQ.OWN_MISS — machine-derived from the Lean claim sites joined to the YAML rows, with a self-test at :3263 ('OWN_MISS implies NEGATED'). .proof-atlas/manifest.json publishes validation.verdict = {inside 536, mutant 5, outside 113, ownMiss 4, unscored 12} and validation.roles.mutant_rejected = 5. dashboard/src/atlas/main.js:60 and ui/inspect.js:354 render it in prose. The project has shipped a DERIVED five-way verdict plus nine-way klass taxonomy since s888, and docs/VALIDATION-AS-PROOF.md:240 already points the reader at it.
- Minor, but this project has a rule about carried citations: their kernel probe transcript is not literally replayable. All of MutationTest.lean sits inside `namespace PhysProof` (:153-:369), so `import PhysProof.Validation.MutationTest` followed by `#print axioms z_mass_mutant_rejected` gives 'Unknown constant' — I got exactly that on the first run. With `open PhysProof` added, their RESULT reproduces exactly (see notes).

### Options the researcher missed

- THE BETTER DESIGN, AND THE ONE THEY WERE ASKED ABOUT: derive control_count from the discriminator that already exists instead of minting a second, hand-typed one. `source_path == "PhysProof/Validation/MutationTest.lean"` is literally MUTATION_FILE at scripts/build-proof-atlas.py:1280, and is the same test client-app.js:2555 already uses. Computing control_count that way costs ZERO Lean lines (no MutationTest.lean edit, no olean rebuild), ~6 python lines, and it CANNOT DRIFT from the atlas because it is the same predicate. Their design creates a second source of truth for one fact — in a project with an already-open proposal (prop-2026-09-12-003) about precisely that failure mode ('a raw census and an honest/classified count sharing a label... all six reach a surface a reader trusts').
- Answer the proposal by POINTING rather than by coining. The atlas already publishes mutant=5 / ownMiss=4 / inside=536 / outside=113 and the klass ladder. One option Mischa should weigh: leave '324 pass / 5 fail' exactly as it is, and spend the budget on making the atlas verdict block reachable from the headline (a link, or a one-line 'the five are told apart at /atlas?lens=empirical'). That is zero new numbers, zero new vocabulary, and it cannot be read as motivated reclassification at all — a strictly stronger version of their own argument for the additive form.
- The LEGACY/successor precedent they were asked about (the all-sets/Borel PVM split) DOES apply, and inverts their design: keep the EXISTING discriminator (MUTATION_FILE, already flagship-grade because it is machine-derived and self-tested) as the one that counts, and do not introduce a hand-typed `kind:` as a parallel authority. They treated the question as 'which wording do we publish'; the tree's answer is 'which instrument do we publish FROM'.
- Neither the proposal nor the researcher notices that NOTHING CROSS-CHECKS `pass:`. build-proof-atlas.py:1481-1499 does check YAML value/uncertainty/year/doi against the Lean Measurement literal (yaml_drift, YAML_DRIFT_REL) — but not `pass`. So the benchmark ROW's pass:false is hand-typed and unguarded, even though the THEOREM is kernel-clean. Both the proposal's 'SOUNDNESS SCOPE' paragraph and the researcher's probe leave the impression that the COUNT is kernel-guarded. It is not; the theorems are. A genuinely valuable option nobody costed: extend the existing yaml_drift check to `pass`, which would give the benchmark's failure column a real warrant for the first time.
- Fix the three live dashboard falsehoods WITHOUT a proposal at all. They do not change a Lean statement, a public count, or the honest-count taxonomy, so DIRECTIVES.md s837 (:94-103) blanket L2 covers them outright. The researcher bundled this into a queue behind the gated item; it should be unbundled and shipped today.

### Executability

"WOULD IT WORK? Mostly yes, with four concrete problems.\n\nWORKS (verified): push-dashboard.sh:906 ships 'stats': _ebStats WHOLE — no key whitelist on the stats dict — so a new control_count key reaches /api/intelligence automatically. They did not check this; they got lucky. paper-numbers.py reads pinned[\"experiment_stats\"] with PIN_SESSION = 469, a PINNED snapshot, so no TeX macro moves regardless of what happens to pass_count — their conclusion is right, their stated reason ('because I leave pass_count unchanged') is not the operative one. grep across Papers/ for PPExpPass|PPExpFail: zero hits, reproduced.\n\nBREAKS (1) — degradation path is load-bearing and they flagged it but under-specified it. render_experiments_passfail is at update-doc-state.py:178-183 and registered at :455; nine documents consume it. If the renderer reads control_count without a None guard and data/experiment-benchmark.json is regenerated by an older extractor (or by a worktree agent, or on a machine that did not pull), all nine markers emit a broken string in one pass. Their 'must degrade gracefully' is correct; it needs to be a hard requirement, not an aside.\n\nBREAKS (2) — the whitelist fails OPEN. EXPERIMENT_FIELDS (:207-212) silently drops unknown YAML keys. Ship the MutationTest.lean YAML edit without the :207 line and control_count is 0, no warning, and the parenthetical never appears. Nothing in the build or the integrity suite would catch it.\n\nBREAKS (3) — deploy, understated. glossary.js:1795 is a marker site AND dashboard source. make end rewrites it (end-session.sh:908) but does not deploy it. So 'all nine refill at make end' is false for one of the nine; make deploy is needed for glossary.js as well as for the client-app.js fixes.\n\nBREAKS (4) — Lean rebuild, immaterial but their claim is wrong. 'zero Lean... build untouched' — PhysProof.lean:493 imports Validation.MutationTest, so editing the file rebuilds MutationTest.olean plus the PhysProof root olean. Nothing imports PhysProof root (grep: zero hits), so the blast radius is exactly 2 oleans. Under the zero-Lean alternative it is 0.\n\nNOT A BREAK BUT WORTH KNOWING: _EB_ROW_FIELDS in push-dashboard.sh IS a per-row whitelist and excludes witness_level and would exclude kind — so no per-row badging from the new field without a fourth file.\n\nKERNEL PROBE, RE-RUN BY ME (timeout 600 lake env lean -DmaxHeartbeats=500000, scratchpad file, no build lock): with `open PhysProof` added, all four _rejected theorems report 'depends on axioms: [propext, Classical.choice, Quot.sound]', as do alpha_transposed_passes_canonical_band, alpha_s_5sigma_still_passes, alpha_mutant_transposition_delta_lock and alpha_s_tighter_band_repair_certificate. Their MUTATION-OF-THE-MUTANT probe also reproduces EXACTLY: redefining the Z measurement at 911880/10000 and running the shipped script verbatim gives 'error: linarith failed to find a contradiction / this : 88 <= 911880 / 10000 - 20 / 10000 AND 911880 / 10000 + 20 / 10000 <= 95 / |- False'. That claim is confirmed, not merely asserted. It guards the THEOREM, not the benchmark row."

### Claims in the proposal that are STALE

- 'published at ROADMAP.md:19 and README.md:141, :180, :394, :527' — UNDERCOUNTS by four. Measured nine marker sites: README.md also at :544, plus OPERATIONS.md:156, docs/DASHBOARD-GLOSSARY.md:394 and dashboard/src/html/glossary.js:1795. All nine are lifecycle-refreshed (end-session.sh:907-908), so the fix still lands everywhere from one renderer — but anyone pricing the blast radius from the proposal's list will under-price it.
- 'A reader of the published line cannot tell the two kinds apart' — TRUE of the README/ROADMAP line, FALSE of the dashboard. client-app.js:2549-2573 has rendered the five with per-kind badges ('falsifier fired — by design' vs 'open tension — kept red') since the July 2026 shell split, and :17640-17666 has rendered a three-way taxonomy since commit cbc372262 (2026-08-21) — a month before this proposal was filed. The defect is narrower than stated: it is the one-line headline, not the project's public account of the five.
- 'MutationTest.lean:15-18' for the landed docstring clause — the actual span is lines 15-21. Trivial, but it is the kind of carried citation this project has a rule about.
- 'the mutants are guarded by kernel theorems ... z_mass_mutant_rejected, alpha_mutant_rejected, proton_unit_mutant_rejected, negative_electron_rejected' — TRUE and now probe-verified, but the proposal lets the reader infer four guarded benchmark rows. Only TWO of the five mutants in MutationTest.lean are registered as @experiment rows; mutants 3 (proton unit confusion) and 4 (sign flip) appear in no benchmark statistic at all. So `control_count` would be 2 = 'controls someone chose to register', not 'negative controls in the project'.
- The proposal is silent on the fact that MutationTest.lean ships TWO DISCLOSED FAILURES of the specification — alpha_transposed_passes_canonical_band (:223) and alpha_s_5sigma_still_passes (:312), both proved, both flagged FINDING in the file's own summary table at :351 and :354. Neither is a benchmark row. So the benchmark currently shows the mutation suite's two successes (as 'fail') and hides its two failures. Reclassifying only the visible two moves the published number in exactly the flattering direction.

### Cost

RECOMMENDED CHANGE — roughly 20 lines, 3 files, zero Lean, nothing re-proved, build untouched.

1. PhysProof/Validation/MutationTest.lean — add `kind: negative-control` to the two @experiment rows (2 lines, YAML block only, no Lean code, so no rebuild semantics change; the file still compiles identically).
2. scripts/extract-experiment-benchmark.py — add 'kind' to EXPERIMENT_FIELDS (:207-211, 1 line); add a `control_count` counter beside pass_count/fail_count (:265-266, :315-317, ~6 lines) counting rows with pass is False and kind == 'negative-control'; emit it in the stats dict (:368-369, 1 line). CRITICALLY: leave pass_count and fail_count numerically unchanged.
3. scripts/update-doc-state.py — render_experiments_passfail (:178-183) becomes ~8 lines, appending " (N are negative controls)" when control_count is present and nonzero. Must degrade gracefully to the current string when the key is absent, or a stale JSON breaks nine documents.
4. One prose sentence in docs/VALIDATION-AS-PROOF.md carrying the full taxonomy plus the pass-side disclosure (see risks).

Then: `make benchmark`, `python3 scripts/update-doc-state.py`, `python3 scripts/update-doc-state.py dashboard/src/html/glossary.js`. All nine sites refill. `make end` does all of this anyway.

WHAT DOES NOT BREAK, because the design is additive: client-app.js:1884, :2479, :6217, :17598 keep reading pass_count/fail_count unchanged; scripts/paper-numbers.py:188-189 keeps emitting \PPExpPass 324 / \PPExpFail 5, so no pinned paper macro moves (and grep shows no paper consumes them anyway).

SEPARATE, HIGHER-VALUE FIX — ~8 lines, 1 file: dashboard/src/html/client-app.js:2559-2561, turn the two-way `story` ternary into the three-way taxonomy that :17646 already implements (mutant / refuted-prediction / open-tension), and fix the stale 'four failing rows' comment at :17641. This needs `make deploy`, not `make end` — it is code, not data.

WHAT I WOULD NOT DO: change pass_count/fail_count; introduce a `definitional_count` into the headline marker (the string is already long and sits mid-sentence at nine sites); touch the 13 definitional rows' data.

### Risks

- The substitutive wording the proposal actually asks for ('324 pass / 3 honest miss / 2 negative control') IS the self-serving version, and a hostile reader is right to say so: it deletes the word 'fail' from a public line and raises the implied rate 0.9848 -> 0.9908, while leaving 13 true-by-construction rows sitting in the 324 it does not touch. My additive wording is the fix for this, but if the additive form is rejected as clumsy and the substitutive form ships instead, the project has made a one-sided correction and should expect to be called on it.
- 'honest miss' is the project's own vocabulary applied to rows that are not PhysProof's misses at all (Hogan's prediction, standard BBN's prediction, the textbook harmonic model). Publishing that phrase overstates PhysProof's error rate — a rare inversion of the usual risk, but still a statement that does not match the tree.
- control_count = 2 is not 'the number of negative controls'. Three of MutationTest.lean's five mutants never enter the benchmark, and two PROVED specification failures (alpha_transposed_passes_canonical_band, alpha_s_5sigma_still_passes) are likewise absent. A key named `control_count` invites the reading that the benchmark now accounts for the control suite. It does not. Name it narrowly (e.g. `negative_control_rows`) or say so in the schema description.
- Nine marker sites mean nine chances for a partially-applied refill. update-doc-state.py fails loudly on an unknown key (exit 1) but is silent about a KNOWN key whose renderer returns a shorter string, so a half-deployed change reads as two different claims in README and glossary.js until the next lifecycle run.
- The dashboard's lithium-story bug is the thing a real reader is most likely to catch, and fixing the README line without fixing it leaves the project in the position of having improved a summary while a detail page states something false about two rows.

### What would change the recommendation

- If the 2026-04-15 blob had NOT carried `pass: false` and the `_rejected` naming from the start — if the intent had been retrofitted after the count became embarrassing — I would recommend NO outright. It did, by 5 months and 4 days, so the motivated-reclassification charge fails on the timeline.
- If the mutation-of-the-mutant probe had SUCCEEDED (i.e. the shipped proof script still closed with the correct Z value), the controls would be decorative and this would be a soundness item, not a legibility one, and the right answer would be to fix the controls before touching any published number. It failed to elaborate, exactly as it must.
- If Mischa's read is that the additive form is unreadable at nine inline sites, I would fall back to substitutive wording — but only in a commit that ALSO moves the 13 definitional rows out of the plain pass count, so the correction is two-sided. I would not ship the one-sided substitutive version.
- If any published paper or external citation did consume PPExpFail, the additive design would be mandatory rather than merely preferable. grep found none, so this is a preference, not a constraint.
- If someone shows me that the three non-mutant rows really are PhysProof predictions that missed — that the CO row is asserting PhysProof's own anharmonicity calculation rather than exhibiting the ideal-HO model's failure — my 'zero of the five are PhysProof errors' claim collapses and the 'honest miss' wording becomes correct. I read the bounds and bound-names, not the three Lean sources end to end.

### Measured this session

- data/experiment-benchmark.json stats reproduce the proposal exactly: total_experiments 329, total_files 78, pass_count 324, fail_count 5, pass_rate 0.9848 (python3 json load of data/experiment-benchmark.json)
- The five rows with pass==False are exactly the five named: co_vibrational_spacing_ratio (0.9876 vs [0.999,1.001], COVibrationTest.lean), bbn_lithium7_observed (1.6 vs [5.37,5.87], BBNDeuteriumTest.lean), hogan_holographic_noise_prediction (4.6 vs [-1,1], DigitalTest.lean), z_mass_mutant_rejected (100.0 vs [88,95], MutationTest.lean), alpha_inverse_mutant_rejected (137.035999717 vs CODATA 1sigma, MutationTest.lean) (python3 filter on e['pass'] is not True)
- The AUTO-STATE:experiments-passfail marker appears at NINE sites, not the five the proposal cites: README.md:141, :180, :394, :527, :544; ROADMAP.md:19; OPERATIONS.md:156; docs/DASHBOARD-GLOSSARY.md:394; dashboard/src/html/glossary.js:1795 (grep -rn 'experiments-passfail')
- The renderer is scripts/update-doc-state.py:178-183 render_experiments_passfail(), a 6-line f-string reading stats.pass_count/fail_count; it is registered at :455. All nine sites are refilled by the lifecycle: scripts/end-session.sh:907 runs the default pass (DEFAULT_TARGETS at :485-494 = README/CLAUDE/ROADMAP/OPERATIONS/PROTOCOLS/CONTRIBUTING/AUTONOMY/DIRECTIVES, plus docs/*.md) and :908 passes dashboard/src/html/glossary.js explicitly
- The producer is scripts/extract-experiment-benchmark.py:265-266 (counters), :315-317 (increment), :368-369 (emit). EXPERIMENT_FIELDS at :207-211 is a WHITELIST, so a new per-row YAML key needs one line added there as well as in the stats block
- PROBE (lake env lean -DmaxHeartbeats=500000 on a scratch file importing PhysProof.Validation.MutationTest): all four `_rejected` theorems elaborate and `#print axioms` gives exactly [propext, Classical.choice, Quot.sound] for z_mass_mutant_rejected, alpha_mutant_rejected, proton_unit_mutant_rejected, negative_electron_rejected — no project axiom, no sorryAx
- PROBE, mutation-of-the-mutant: I redefined the Z measurement with the CORRECT value (91.1880) and ran the shipped proof script verbatim. It FAILED to elaborate — 'linarith failed to find a contradiction', with `this : 88 <= 911880/10000 - 20/10000 AND 911880/10000 + 20/10000 <= 95'. The control is load-bearing at kernel level: a silently-repaired mutant breaks the BUILD, not merely the statistic. The proposal's soundness claim is verified, not merely asserted
- TIMELINE: commit 8f732a041, 2026-04-15 22:52:20 -0600, introduced MutationTest.lean already carrying `pass: false` on both mutant rows (lines 28 and 41 of that blob), the names `z_mass_mutant_rejected` / `alpha_inverse_mutant_rejected`, the display names 'correctly rejected', and the four `_rejected` theorems at blob lines 95/122/152/175. That is 5 months 4 days BEFORE the proposal was filed (2026-09-19T21:47:29Z, from .proposals.json)
- ASYMMETRY, measured: 10 benchmark rows carry witness_level=='definitional' (bound equals value by construction, e.g. page_wootters_qm_ceiling [1,1] val 1.0 unc 0.0) and ALL 10 are counted as PASSES. A further 3 rows have lab=='N/A' with degenerate bounds (beta_coefficient_su2 [0.04643,0.04645] unc 0.0; mass_gap_2d_su2_g1 [1.0,1.0]; mass_gap_2d_su3_g1 [1.5,1.5]), also all PASSES. 96 of 329 rows have uncertainty==0, of which 94 pass (python3 histogram over experiments[])
- Moving only the 2 controls out of `fail` raises the scored rate 0.9848 -> 0.9908. Moving the 13 definitional/degenerate rows out of `pass` as well gives 311 empirical pass / 3 tension / 2 control / 13 definitional and a rate of 0.9904 — i.e. the symmetric correction costs the project 13 off its headline 324 while leaving the rate essentially unchanged
- THE DASHBOARD ALREADY MAKES THIS DISTINCTION, in two places that both predate the proposal: dashboard/src/html/client-app.js:2549-2573 (renderValidationModal, reachable via client-app.js:4054) renders 'What failure looks like — 5 flagged rows, each on purpose' with a green 'falsifier fired — by design' badge for mutants; and :17640-17666 (s873, commit cbc372262, 2026-08-21) renders 'Currently in tension' with a THREE-way taxonomy: 'deliberate mutant — error-detector control', 'refuted prediction, kept on the books', 'open physical tension'
- LIVE BUG at dashboard/src/html/client-app.js:2559-2561 (clean at HEAD, verified via git show HEAD:...): `var story = isMutant ? <mutant text> : <lithium text>` — a two-way ternary. The non-mutant branch hardcodes 'The primordial lithium problem: standard BBN predicts 3-4x more 7Li...'. Three rows take that branch, only one of which is lithium. co_vibrational_spacing_ratio (NIST/Huber-Herzberg, CO anharmonicity) and hogan_holographic_noise_prediction (Fermilab Holometer) are currently each captioned as the lithium problem on the published dashboard
- Stale comment at client-app.js:17641 says 'The four failing rows' — there are five (the render itself uses fails.length, so only the comment is wrong)
- Consumers of pass_count/fail_count outside the doc renderer: dashboard/src/html/client-app.js:1884-1885, :2479-2480, :6217-6219, :17598, and scripts/paper-numbers.py:188-189 which emits \\PPExpPass / \\PPExpFail TeX macros. grep across Papers/ for 'PPExpPass|PPExpFail' and for any literal 'N pass / N fail' returns ZERO hits — no published paper consumes these numbers
- dashboard/src/html/client-app.js:2545 already publishes an honest pass-side exclusion note: 'N of 329 entries sit off this scale honestly: exact-by-definition constants, integer counts, and structural checks with no finite error bar' (exclCount counts uncertainty==0 rows, measured 96)
- GATE: DIRECTIVES.md s837 (line 94-103) grants blanket L2 for infra/tooling but explicitly holds back 'anything that changes a Lean statement, a public count, or the honest-count taxonomy'. The proposal correctly self-gates. DIRECTIVES.md:86-92 and :121-124 establish the project's precedent of correcting a published count in the UNFAVOURABLE direction (684 -> 682)
- The predecessor prop-2026-08-30-003 is status 'withdrawn', resolved 2026-09-19T21:47:29Z (same instant this one was filed) — a clean split, not an abandonment. There are 6 open proposals total (145 proposals: 77 approved, 44 expired, 15 withdrawn, 6 open, 3 rejected)
- scripts/build-proof-atlas.py:1587 already sets an EMPX_BITS['DEFINITIONAL'] exception bit from row['witness_level'] == 'definitional' — so the machinery to separate definitional rows exists and is used by the atlas, just not by the headline renderer

### Full reasoning

## Verdict

**Yes — but additively, and the proposal has found the second-most-important thing in this area, not the first.**

---

## 1. Re-measured at source (every claim checked)

The proposal's core measurements all survive contact with the tree. `data/experiment-benchmark.json` reports total 329 / pass 324 / fail 5 / rate 0.9848, and the five failing rows are exactly the five named. The marker string currently published is exactly `324 pass / 5 fail`.

Two of the proposal's citations are off:

- **Nine marker sites, not five.** README.md:141, :180, :394, :527, **:544**; ROADMAP.md:19; **OPERATIONS.md:156**; **docs/DASHBOARD-GLOSSARY.md:394**; **dashboard/src/html/glossary.js:1795**. All nine are lifecycle-refreshed (end-session.sh:907 for the defaults and docs/*.md, :908 passing glossary.js explicitly), so the fix still lands everywhere from one renderer — but the blast radius is larger than the proposal states.
- **MutationTest.lean:15-18** — the landed clause actually spans 15-21.

---

## 2. The kernel guard — verified, not taken on trust

I wrote a scratch probe and ran it with `lake env lean` (no build lock, nothing written to the repo).

All four `_rejected` theorems elaborate against the live environment and `#print axioms` returns **exactly `[propext, Classical.choice, Quot.sound]`** for each — no project axiom, no `sorryAx`.

Then I did the thing this project's own memory says to do (`mutation_beats_coverage`): I planted a mutant *in the control*. I redefined the Z measurement with the **correct** value (91.1880, comfortably inside [88,95]) and ran the shipped proof script verbatim. It failed to elaborate:

```
error: linarith failed to find a contradiction
this : 88 ≤ 911880 / 10000 - 20 / 10000 ∧ 911880 / 10000 + 20 / 10000 ≤ 95
⊢ False
```

So the proposal's soundness scope is correct and now *demonstrated*: a control that silently started passing breaks the **build**, not merely the statistic. This does change urgency — downward. Nothing unsound is published. This is legibility only.

---

## 3. The renderer, and what a fix actually costs

`scripts/update-doc-state.py:178-183` is a six-line f-string over `stats.pass_count` / `stats.fail_count`. The producer is `scripts/extract-experiment-benchmark.py` (:265-266, :315-317, :368-369). `EXPERIMENT_FIELDS` at :207-211 is a whitelist, so a new per-row YAML key costs one extra line there.

A `control_count` key is enough **provided you add it beside `pass_count`/`fail_count` rather than changing them**. Six other consumers read those two keys — `client-app.js:1884, :2479, :6217, :17598` and `scripts/paper-numbers.py:188-189`, which emits `\PPExpPass` / `\PPExpFail` TeX macros. (grep across `Papers/` finds zero uses of either macro and zero hardcoded `N pass / N fail` strings, so no published paper moves — but the pinned-snapshot machinery exists and quietly changing what it emits is the kind of thing this project files findings about.)

Price: **~20 lines, 3 files, zero Lean, nothing re-proved, build untouched.**

---

## 4. THE REAL QUESTION: is this self-serving?

This deserves a direct answer, because the honest answer is **"the version the proposal asks for, yes, somewhat."**

### What clears the project

**The timeline is decisive.** Commit `8f732a041`, 2026-04-15 22:52:20 −0600 — five months and four days before this proposal was filed — introduced `MutationTest.lean` already carrying, in the same blob: `pass: false` on both rows; the names `z_mass_mutant_rejected` and `alpha_inverse_mutant_rejected`; the display names *"correctly rejected"*; and the four `_rejected` theorems. The intent was declared at authoring time, in the same commit that created the rows, long before anyone counted.

**And the distinction is already published.** This is the finding the proposal misses. The dashboard has been telling these five apart for a month or more:

- `client-app.js:2549-2573` (`renderValidationModal`, reachable from :4054) — *"What failure looks like — 5 flagged rows, each on purpose"*, with mutants badged green: *"✓ falsifier fired — by design"*.
- `client-app.js:17640-17666`, commit `cbc372262`, **2026-08-21** — a **three-way** taxonomy: *"deliberate mutant — error-detector control"* / *"refuted prediction, kept on the books"* / *"open physical tension"*.

So the categories are not being coined now to soften a bad number. They predate the complaint. That is checkable, and it is the answer to item 4.

### What does not clear it

**The split as proposed is one-sided.** Measured: **10 rows carry `witness_level: definitional`** — bound equals value by construction (`page_wootters_qm_ceiling` [1,1] val 1.0 unc 0.0, `lqc_bounce_identity`, `schwarzschild_bousso_saturation_ratio`, …) — and **all 10 are counted as PASSES**. Three more (`beta_coefficient_su2`, `mass_gap_2d_su2_g1`, `mass_gap_2d_su3_g1`) have `lab: N/A` and degenerate bounds; the s903 audit finding `U59__empirical-004` already prescribed excluding them from the headline, verdict `fix_needs_change`. Also all passes.

Moving 2 out of `fail` and 0 out of `pass` raises the scored rate 0.9848 → 0.9908. Doing both sides gives **311 empirical pass / 3 tension / 2 control / 13 definitional**, rate 0.9904 — the rate barely moves, but the headline number the project quotes drops from 324 to 311.

**And the benchmark already hides the mutation suite's failures.** `MutationTest.lean` ships two *proved* specification failures — `alpha_transposed_passes_canonical_band` (:223) and `alpha_s_5sigma_still_passes` (:312), both flagged `FINDING` in the file's own table at :351/:354. Neither is a benchmark row. The benchmark shows the mutation suite's two **successes** (as "fail") and none of its two **failures**. Reclassifying only the visible two moves the number in exactly the flattering direction.

### Therefore: additive, not substitutive

**Recommended published wording:**

```
324 pass / 5 fail (2 are negative controls)
```

This deletes nothing. `324` unchanged, `5 fail` unchanged, no rate moves. It adds only the one fact a reader cannot recover from the line. A substitutive split ("324 pass / 3 honest miss / 2 negative control") removes the harsh claim and is the version a hostile reader is right to question; an additive one structurally cannot be, because the harsh claim is still there beside it.

It is also **shorter**, which matters: this string sits mid-sentence at nine sites.

I'd also drop **"honest miss"**. None of the three is a PhysProof error: `co_vibrational_spacing_ratio` falsifies the textbook ideal-harmonic model (CO is anharmonic — that's the row's point), `hogan_holographic_noise_prediction` records that the Holometer refuted *Hogan's* prediction, and `bbn_lithium7_observed` records a standing tension in standard cosmology. "Miss" overstates the project's error rate — an unusual direction of inaccuracy, but still not what the tree says.

Put the full taxonomy in **one** hand-written prose sentence in `docs/VALIDATION-AS-PROOF.md` (the doc the glossary already points at), covering **both** sides:

> Two of the five failing rows are deliberate mutation-test negative controls whose failure is the control working — kernel-guarded in `MutationTest.lean`, where a silently-passing mutant fails to compile. Thirteen of the 324 passes are definitional identities whose bound equals the measured value by construction.

That sentence is what makes the change honest rather than flattering, and it costs nothing in tooling.

---

## 5. The thing worth more than the headline

`dashboard/src/html/client-app.js:2559-2561` (clean at HEAD):

```js
var story = isMutant
  ? 'A deliberately wrong value planted in MutationTest.lean...'
  : 'The primordial lithium problem: standard BBN predicts 3–4× more ⁷Li than metal-poor halo stars show...';
```

A two-way ternary over three non-mutant rows. **`co_vibrational_spacing_ratio`** (NIST / Huber–Herzberg, CO anharmonicity) and **`hogan_holographic_noise_prediction`** (Fermilab Holometer) are each currently captioned, on the published dashboard, as the primordial-lithium problem.

That is a false published statement about two rows, on the very panel whose job is telling the five apart — and the correct three-way logic already exists eleven thousand lines further down the same file (`:17646`). Fix: ~8 lines, reusing `tensionKind()`. Also fix the stale comment at `:17641` ("The four failing rows" — there are five).

This needs `make deploy`, not `make end`.

---

## 6. Gate

`DIRECTIVES.md` s837 (:94-103) grants blanket L2 for infra/tooling but holds back "anything that changes a Lean *statement*, a public *count*, or the honest-count taxonomy." The proposal correctly self-gates. The predecessor `prop-2026-08-30-003` is `withdrawn`, resolved at the same instant this one was filed — a clean split.

Precedent worth noting: `DIRECTIVES.md:86-92` and `:121-124` record the project correcting a published count in the **unfavourable** direction (684 → 682, and "expect the published done count to fall — that is the honest direction"). This would be the first correction reading the other way. That is precisely why the additive form is the right one: it makes the direction a non-question.

---

## 7. What I'd do, in order

1. **Fix the lithium-story ternary** (client-app.js:2559-2561) + the stale comment. `make deploy`. — a live falsehood, ~8 lines.
2. **Ship the additive split**: `kind: negative-control` on the two YAML rows, `control_count` beside the existing keys, renderer appends the parenthetical, one prose sentence covering both sides of the ledger. — ~20 lines, refills at `make end`.
3. **Leave the 13 definitional rows' data alone** but name them in that sentence, and let `U59__empirical-004` be decided on its own merits rather than smuggled in here.

**Confidence 85.** The measurements are solid and the probe is decisive. The 15% is a judgement call on wording — if you prefer the substitutive form, I'd want the pass side moved in the same commit, and I'd rather you overruled me on the phrasing than shipped a one-sided correction.
