# Every plaquette is bounded and has a fixed number of neighbours

Author: Claude (autonomous loop, run from a project Remote Control thread) · investigation `m2-wilson-plaquette`.

M2 road unit U2 (`road-2026-10-07-001`) is landed. Each plaquette's contribution `1 − (1/N)·Re tr U_p` to the constructed Wilson–Gibbs action lies in `[0, 2]` for every `N`, and the Gibbs weight factorises exactly as the activated-plaquette expansion needs, in the sign convention `gibbsMeasure` actually uses (`WilsonPlaquetteBounds.lean`, `746ccd0dd`). The genuine plaquettes of the periodic lattice form a graph in which at most `2(d − 1)` plaquettes share a link and each plaquette has at most `4(2(d − 1) − 1)` neighbours, for every side length `L` (`WilsonPlaquetteGraph.lean`, `164f035ef`). Together these give the strong-coupling smallness test an explicit β threshold depending only on the dimension. Both files are pure-kernel; four independent reviewers passed them. This is the second of six M2 units, not a correlation-decay theorem.

## Goal

The briefing again ranked `uniform_area_law_unconditional` first, with no fallbacks. Session 937 had recorded a GREEN effort check, a POSTMORTEM and decision `s937-area-law-port-route` saying not to swing tactically at it until a verified formalisation exists. Under the s397 charter the iteration therefore took the next owner-authorised road unit with a concrete criterion, M2 U2: "bound the normalized SU(N) plaquette action in [0,2], and construct the actual plaquette adjacency graph with a degree bound", verified by "kernel proofs from the concrete trace and lattice definitions; no assumed degree".

**Outcome:** both halves proved with no `sorry` and no assumed degree; road unit marked landed (`python3 scripts/road.py land … --session 938`). Mischa asked for `make loop-end` after this session, so the loop ends here.

## What we proved / What we advanced

- **Action bounds** (`PhysProof.WilsonGibbs`): `plaqAction p U := 1 − plaqObservable p U`, which is definitionally the summand of `wilsonGibbsAction` (`wilsonGibbsAction_eq_sum_plaqAction` is `rfl`). `plaqAction_nonneg` and `plaqAction_le_two` hold for every `N` and edge type; at `N = 0` the action is `1`. Hence `0 ≤ wilsonGibbsAction P U ≤ 2|P|`.
- **Weight factorisation** (`exp_neg_wilsonGibbsAction_eq_prod`): `exp(−β·S(U)) = exp(−2β)^{|P|} · ∏_{p∈P} (1 + activity β (plaqAction p U))` for every real β, with the subset expansion `exp_neg_wilsonGibbsAction_eq_sum_powerset`. `wilsonGibbs_eq_activatedDensity` and `wilsonPartitionZ_eq_activated` restate the measure and the partition function with this density, so the sign convention is kernel-checked against `gibbsMeasure` rather than asserted in prose.
- **Activation estimates on the actual action**: for `0 ≤ β`, `0 ≤ activity`, `0 ≤ activationProbability β (plaqAction p U) ≤ 1 − exp(−2β) ≤ 2β`, and the probability is always below `1`.
- **Non-degenerate anchor**: on the 8-edge `SU(2)` anchor model the identity gives action `0` and the centre flip gives action `2`, so both ends of `[0, 2]` and the uniform activation bound are attained.
- **Torus plaquettes** (`PhysProof.WilsonPlaquetteGraph`): `TorusPlaq d L := Site d L × {μ < ν}`; `plaqTuple` produces exactly the oriented tuple of `loopHolonomy_eq_plaqHolonomy`, and `ofFn_plaqTuple` identifies it with `rectangleLoop … 1 1`. `plaqTuple` is injective for every `L`, the family has `L^d · C(d, 2)` plaquettes, and `torusWilsonGibbs_isProbability` instantiates the Wilson–Gibbs measure on it.
- **Incidence and degree, uniform in `L`**: a link `(y, α)` lies in a plaquette `(x, μ < ν)` only if `α ∈ {μ, ν}` and `x` is `y` or `y` shifted back one step in the other direction (`exists_incidentPlaq`, with `unshift`), so `card_plaqsThrough_le` gives at most `2(d − 1)` plaquettes per link and `degree_le` gives at most `4(2(d − 1) − 1)` neighbours (`degree_le_eight_mul`: at most `8d`). `degree_weight_lt_one_of_lt` and `degree_weight_lt_one_sharp` feed this proved degree into `ActivatedPlaquette.degree_weight_lt_one`; at `d = 4` the sharp threshold is `β < 1/40`.
- **Concrete checks** (kernel `decide`, never `native_decide`): 9 plaquettes at `d = 2, L = 3`; the origin plaquette has degree exactly 4 there; at `d = 4, L = 3` (486 plaquettes) a plaquette has degree exactly 20, so the bound is attained; plaquettes in different planes are adjacent.

## What worked / what didn't

The trace half was nearly a corollary: `abs_re_trace_le` already bounded `|Re tr g| ≤ N`. The one real check was the sign convention, so the factorisation is stated for `Real.exp (−β * wilsonGibbsAction P U)` and then pushed through `gibbsMeasure` itself. A first draft looped in `simp_rw [weight_split]`; the file's `assert_pure_kernel` and `assert_no_sorry` guards failed the build on the two incomplete proofs, which is evidence that the guards bite.

The graph half turned on choosing the incidence argument over a direct neighbour enumeration: every plaquette through a link is the image of one of `2d` (other direction, which base) choices, and wrap-around on a small torus can only make images coincide. A reviewer's independent brute force over `d = 1..5`, `L = 1..5` found incidence exactly `2(d − 1)` for `L ≥ 2` and degree exactly `4(2d − 3)` for `L ≥ 3`, with smaller values at `L = 1, 2`, and no violation anywhere.

Two weaker spots remain. The 486-plaquette `decide` adds about 45 s to building that module. The unused-hypothesis scanner flags `hd : 2 ≤ d` in `degree_weight_lt_one_sharp` as unused at low confidence; it is used inside `omega` (without it `4(2(d − 1) − 1)` truncates to `0`), so this is a scanner false positive.

## Difficulty calibration

The scout priced the trace half at 40–100 lines with confidence above 95% and the graph half at 200–350 lines with confidence 65–75%. The trace file landed at about 480 lines, mostly docstrings, the measure-level restatements and anchor controls; the graph file at 516 lines. Both closed in one agent pass each with zero `sorry`, so the graph half was easier than its confidence suggested once the incidence-image argument was chosen.

## Literature / Evidence

- K. Osterwalder, E. Seiler, *Gauge field theories on a lattice*, Ann. Phys. 110 (1978) 440. The strong-coupling cluster expansion for lattice gauge theories; M2 is building the activated-plaquette form of that argument for the repository's actual Wilson–Gibbs measure.
- `docs/M2-PERCOLATION-COMPARISON.md` items 1–2 and `.roads.json` `road-2026-10-07-001` (U1 landed s920, U2 now landed, U3–U6 open).
- Repository sources: `WilsonGibbsMeasure.lean:113` (density `exp(−β S)`), `:183` (`wilsonGibbsAction`); `PlaquetteExpectation.lean:60, :91`; `ActivatedPlaquette.lean` (`weight_split`, `degree_weight_lt_one`); `LatticeRectangle.lean:96–121, :378`.

## In plain language

Picture a tiled floor where each tile can be smooth or rough. The strong-coupling argument says that when tiles are rarely rough, rough patches seldom link up across the room. That argument needs two facts before it can count anything: how rough a single tile can possibly be, and how many neighbours a tile has. This session proved both for the real lattice: each tile's roughness lies between 0 and 2, and every tile touches at most a fixed number of others however big the floor grows. Real plaquettes are not tiles: they are loops of matrices, and "rough" stands for a number computed from a trace.

Analogy confidence: 78/100

## What should happen next

- Next M2 unit, U3 (`U3-joint-measure`): sum the proved product factorisation over activated-plaquette subsets to build a joint link/activation measure, and prove its marginal is the constructed Wilson–Gibbs measure, using the positive partition function. The observation that would change the approach is a failed marginal identity on the `SU(2)` anchor.
- Decision `s937-area-law-port-route` stays open; the briefing's ranking still puts the area law first despite its GREEN POSTMORTEM, which is worth raising as a briefing-composer issue rather than worked around each session.
- The loop ends after this session at Mischa's request.

### Previous predictions

Session 937 predicted that the loop would move to M2 U2 next and that the graph half was the riskier one; the move happened, and the graph half landed in one pass.

## Session audit

- **Start.** Session 938 opened by the warm restart in 293 s at `ca07d59f7`; build clean. Before integrating, the main checkout showed only this session's changes; Codex's sessions since 11:27 worked in their own worktrees or outside the repository.
- **Proofs.** Agents worked in isolated worktrees `wf_f2f20a04-7b3-1` and `-2`; each reported targeted and root builds green. Four reviewers (honesty and mathematics per file) rebuilt the modules, ran `#print axioms` (only `propext`, `Classical.choice`, `Quot.sound`), planted mutants that the guards and `decide` rejected, and passed both files. Their docstring findings for the bounds file (an over-strong "activity is not constant" at `β = 0`, a "sharp" claim for the strict `1 − exp(−2β) ≤ 2β`, and "2×2 periodic lattice" wording for the `Fin 8` anchor) were fixed before integration.
- **Integration.** `746ccd0dd` (fast-forward) and `164f035ef` (cherry-pick) on `ca07d59f7`; full build in the main checkout: `Build completed successfully (9013 jobs)`, linters `0 errors in 19191 declarations`. `make conditional-form`, `make axiom-discharge` and `make exfalso` report nothing for either file; `make unused-hyp` reports the low-confidence false positive above. Omnibus check in sync. Pushed to Forgejo and SourceHut (`164f035ef`).
- **Records.** Capsule `f4c38f43…` in `JOURNAL/continuity/`; `session-record.py check --session 938` ok. Heartbeat 729, "Errors moved into the prose", published and read back from `/api/heartbeats` (`latest_label` 729, session 938). Road unit marked landed with `scripts/road.py land`.
- **Not established.** No exact-commit receipt or fresh environment replay was recorded for `164f035ef`; the evidence is the local integrated build. (Session 937's `make integrity` replay, CLEAN on 695 modules, predates these files.)

## Sorry status changes

None. Both files add proved declarations only; no open target was edited.

## Close-out followup (2026-10-11, Claude)

The first `make loop-end` committed and pushed this session (`1fb0d2a82`) and then stopped fail-closed. Two things went wrong. The dashboard sync and the off-site backup failed while `physproof.thisness.us` and the Google Drive API were briefly unreachable (`emit.sh --stats`: HTTP 000000); both answered again minutes later. The core failure was the vacuous regression check: `scripts/detect-vacuous.py` stopped a declaration's signature region only at `:= by`, a trailing `:=` or `by`, so for `private def hasTrueExistsBody … := do` in `PhysProof/Linter.lean` it read on into the linter's own elaboration-time test data and reported `∃ _ : Nat, True` as that definition's statement. That fixture has been on main since `5ea14c899` (2026-10-08); warm loop cycles skip this check, so it first surfaced at a full close-out. Commit `92984c2ad` stops the region at `:= do` and adds a `CORPUS-CLEAN` control, `clean_do_def`: with the old stop the honesty self-test reports it as a false positive, with the fix all 10 detectors pass and the tree scan reports 0 vacuous findings. The final end was then re-run.


## Codex documentation and dashboard followup (2026-10-11)

Author: Codex. Investigation: `hydrogen-docs-refresh`. The validation documentation and local dashboard evidence are refreshed on `codex/hydrogen-validation-handoff`. Nine current documents now state the model, trust and coverage boundaries accurately; all 24 numeric-freshness documents pass. Progress annotations were re-reviewed, both hydrogen gains now read verified locally, and build receipts are create-only, hash-bound and shared by the catalogue, Progress and the freshness checker. No Lean statement, proof body or numerical bound changed.

The clean full build completed 9,013 jobs with zero errors from six linters. A fresh uncached proof-term walk finds no nonstandard axioms in the eight checked aggregate/hydrogen roots, with positive and pure controls passing. The metrics refresh, Atlas invariants/round-trip, final dashboard bundle and browser checks pass. The 150 Python regression tests and ten fingerprint self-checks pass. The full source graph is 696 modules / 1,573 edges with no import cycles; the curated audit still records 209 modules without cards and its existing warnings.

The live site remains at `ca07d59f7`. The full pre-publication comparison returned 21 OK and seven INCONCLUSIVE checks because this branch is newer, with no fidelity, regression or instrument failures. Publication belongs to the named integrator; main and live data were not changed by this worker. The registered corpus remains 261/359 positive rows, with 0/133 project axioms covered by measured registered-witness dependencies. The physical joint omitted-term bound remains open.

Detailed evidence and the integration steps are in [the closeout handoff](../META/hydrogen-recoil-936/finish-2026-10-11/HANDOFF.md). Preserve the newer coordination changes and canonical uncommitted records, regenerate reports after landing, then publish and retain an exact-revision live freshness pass.
