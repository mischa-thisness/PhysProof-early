# Session 724 — 2026-07-16 (Pass-28 build wave: fleet of 6 + provenance sweep)

## Goal

Run the pass-28 build session over the priced queue (s723 carry-forward #1):
the 50 CONFIRMED + 31 RESCOPED specs in
`.work/s723/pass28-verify-verdicts-wave{1,2,3}.json`, via the delegated
counterexample-or-close pattern, with the PDG-mislabel sweep (carry-forward #2)
folded in and the workspace-essay glossary registration (carry-forward #12)
cleared. This session ran as two loop iterations: an earlier iteration landed
WBosonTest (2 items), QuarkMassTest (2), HOMDipTest (5), the GUTTest
honest-negation pair, and prepared the file-disjoint A/B halves — then was
interrupted **mid-item**, leaving NeutrinoTest with an applied docstring fix
whose kernel lock did not exist. This iteration completed the dangling pair
inline, dispatched six worktree agents over the remaining 37 half items,
applied all six batches to main, ran the four-file unowned PDG sweep itself,
and cleared the glossary housekeeping signal.

**Outcome:** both build halves fully drained — half A 22/22, half B 26/26 —
with 0 stale, 0 refused, 0 sorrys added, 0 bands widened. This iteration alone:
39 fleet items + 2 inline items + 3 bonus edition sweeps + 4 unowned-file sweep
commits + 1 cross-batch collision fix + 1 deferred docstring half + glossary
entry. 18 session commits total; full `lake build` clean (8639 jobs);
dashboard smoke green.

## What we proved

**Inline (orchestrator), NeutrinoTest.lean** — completing the interrupted item
pair `nnu_docstring_within_uncertainty_false` (CONFIRMED 95) +
`lep_nnu_two_sigma_tension_lock` (CONFIRMED 92):
- `three_outside_lep_one_sigma` — ℚ-level: `2.9840 + 0.0082 = 2.9922 < 3`.
  The old docstring's "exactly 3 (within measurement uncertainty)" was FALSE
  by the file's own literals; the pull is exactly `160/82 = 80/41 ≈ 1.95σ`.
- `lep_nnu_three_not_mem_1sigma`, `lep_nnu_three_mem_2sigma`,
  `lep_nnu_two_sigma_tension_lock` — the ℝ-interval tension pair mirroring the
  PrecisionGRTest Hulse–Taylor idiom: 3 excluded at 1σ yet contained at 2σ
  with margin exactly 0.0004. Flip-sensitive: migrating the row to the
  corrected Voutsinas/Janot–Jadach value (2.9963 ± 0.0074) breaks the 1σ leg.

**Agent A1 (ParticleZoo / QuarkMass / Higgs / LambShift)** — 7 landed:
- `particle_zoo_count_prose_defect` — the "13/16" count fossil corrected to
  the kernel-true 11 masses + 1 width + 2 lifetimes = 14.
- `particle_zoo_testable_prediction_layer_absent` — 14 TestablePrediction
  triples (271 LOC), bands verbatim from the already-committed Icc theorems.
- `leutwyler_ratio_gmor_meson_route` — LO-ChiPT meson route to
  `m_s/m_ud ∈ [25,30]` via cross-file PDG meson literals (acyclic import).
- `higgs_quartic_lambda_derived` — λ = m_H²/(2v²) ∈ [0.129, 0.130]: first
  kernel witness for the file's 0.129 prose.
- `lamb_qed_prediction_instance_missing` — QED-prediction node instance.
- `pdg2024_label_vs_ptep2022_doi_mismatch` (RESCOPED) — HiggsTest six-site
  harmonization to PDG 2022 per its DOI; **G_F digit primary-verified**: the
  file literal 1.1663787(6) is CODATA-2018/2022 + PDG-2020, while PDG
  2022/2024 constants tables list 1.1663788(6) — recorded in the docstring,
  literal deliberately unchanged (value edits out of prose-defect scope).
- Bonus QuarkMassTest sweep — all five quark-mass values pinned against
  rpp2022/rpp2024 primaries as **PDG 2024 Navas** numbers (d 4.70 vs 2022's
  4.67, s 93.5 vs 93.4, c 1.273, b 4.183, u σ symmetric 0.07): value leg wins,
  DOI corrected to PRD 110, 030001 across 5 rows + 5 defs + refs.

**Agent A2 (CondensedMatterBenchmarks / QuantumAlgorithm / Teleportation /
Bell / SuperDenseCoding)** — 5/5:
- `codata_2022_vs_2018_doi_mislabel` — 6-site harmonization (K_J/R_K are
  2019-SI exact, so the edition label carries zero numeric content — stated).
- `heisenberg_classical_scaling_excluded` — strict 1σ exclusion of η = 1/2.
- `sycamore_xeb_missing_testable_prediction` — instance over the committed
  Ioo (0,1) band; the Arute uncertainty-deflation side-finding named in the
  docstring but deliberately NOT fixed (unpriced separate item).
- `bell_test_missing_tsirelson_instances_x3` — Aspect/Giustina/Shalm.
- `sdc_linear_optics_bound_matches_derived` — the log₂3 kernel bracket, with
  an honest proof-route deviation (below).

**Agent A3 (LQC / MuonG-2 / ClassicalPTA / BlackHoleShadow / PageWootters)** —
8/8: `lqc_critical_density_matches_derived`, `lqc_area_gap_matches_derived`
(+ theory-band a-fortiori), `muon_schwinger_term_excluded_from_fnal_interval`
(4-clause honest negation incl. the 2×10⁴σ clause),
`muon_amu_sm_consistent_with_qed_band`, `gw170817_total_mass_floor_derived`
(+ chirp lower-edge tie), `eht_band_nesting_mono_lock` (first
`consistentWith_mono` proof-term use in the repo),
`m87_ring_bands_backed_by_kerr_thetag` + `m87_theta_g` (named `_backed_by_`,
not `_matches_derived`, with the mandatory Paper-VI circularity note), and
`page_wootters_ceiling_matches_derived` (sign-insensitivity disclosed).

**Agent B1 (QuantumCloning / CHSHLoopholeFree / MerminGHZ / Awareness)** — 7/7:
the Sciarrino prose pair + `sciarrino_yaml_085_bound_unprovable` (the YAML
0.85 edge provably never contained the 1σ interval — 0.853 > 0.85; the
kernel band Icc (7/9) (86/100) is byte-identical since s331),
`hensen_chsh_long_chain` + `chsh_cross_file_measurement_coherence`,
`merminGHZQMIdealTest_consistent` + `merminGHZLHVCeilingTest_consistent`,
`mermin_pan_nine_sigma_derived`, `mermin_violation_ratio_exceeds_chsh`,
`awareness_A1_witness_length_lock`.

**Agent B2 (UltimateLaptop / QCD / CrossValidation)** — 7 landed + sweep:
`lloyd_2003_gap_derived` + prose harmonized to the kernel (10³⁷,10³⁸)
bracket; both UltimateLaptop rows kernel-witnessed (the Lloyd instance
honestly named a self-band drift lock, not experiment-vs-theory);
`lloydCeilingDerived_not_in_committed_band_nor_interval`;
`higgs_w_distinct_particles` (CrossValidation half);
`strong_coupling_mz_alpha_s_mz_duplicate_lock` (+ the pass-23 header prose
fix); `strongCouplingMZTest_consistent` over Ioo (0,1/2) verbatim from YAML.
**Honest dedup disclosed:** two verifier waves specified statement-identical
theorems under two names — landed once, duplication refused.

**Agent B3 (LorentzViolationGRB / CondensedMatterClassics / CyclicUniverse /
BlackHole / TopQuark)** — 5/5 + bonus: three GRB LIV instances (asserted-window
discipline, contested-caveat preserved),
`aluminum_coherence_free_electron_derivation_excluded` (the trap docstring ×2
+ kernel negation: free-electron ξ₀ ≈ 2363 nm ∉ [1400,1800] nm via
`Real.pi_lt_d6`), `derived_dS_entropy_exceeds_universe_band` (12-dex margin),
the Sgr A* GRAVITY M/D pairing restoration (4.297×10⁶ M☉ @ 8.277 kpc, Keck
alternative named), and `top_yukawa_matches_derived_via_fermi` (exact-ℚ
`higgs_vev` divisor lock + derived y_t² = 2√2·G_F·m_t² ∈ [0.982, 0.983]).

**Orchestrator PDG-mislabel sweep (unowned files, 4 commits)** — the
edition-triple-check applied with primary-source re-derivation (pdftotext
against PDG PDFs):
- **CPViolationTest** — the deepest catch: all four CKM values are the PDG
  2022 **global-fit** outputs (fit table: 0.97435(16), 0.22500(67),
  0.04182(+85/−74), J = 3.08(+15/−13)×10⁻⁵) wearing PDG-2024 labels AND
  method labels claiming direct determinations ("from superallowed beta
  decays" — the direct value is 0.97373(31); "from kaon decays" — direct Kℓ3
  is 0.2231(6)). Both mislabel axes fixed; wing-symmetrization disclosed.
- **AsymptoticFreedomTest** — α_s(m_τ) = 0.330(14) matches NEITHER its 2024
  label NOR its 2022 DOI: it is the **PDG 2014** τ pre-average ("unchanged
  from its value in the 2012 review" — verified in rpp2014-rev-qcd.pdf);
  PDG 2022 quotes 0.312(15). Also relabeled α₁⁻¹/α₂⁻¹ as what they are:
  GUT-normalized DERIVED values from PDG-2022-era MS-bar inputs
  (recomputation shown in docstrings), and split the chimeric REFERENCES
  entry into the two true citations (Navas 2024; Olive 2014).
- **NeutrinoTest + GlueballTest** — value-stable relabels (Δm²₂₁ 7.53(18)e−5,
  m_π± 139.57039(18) are the PDG 2022 listings; labels harmonized to the DOI).

## What we advanced but didn't complete

- **G_F final-digit refresh** (HiggsTest): the literal is the
  CODATA-2018/PDG-2020 digit (…87 vs the 2022/2024 tables' …88). Documented
  in-docstring; an actual literal update is a deliberate band-touching item
  for a future pass, not a prose fix.
- **α_s(m_τ) value refresh**: the 2014 value is now honestly labeled 2014;
  refreshing to PDG 2022's 0.312(15) would touch the committed running/
  disjointness theorems — queue as its own verified item if wanted.
- **Arute/Sycamore uncertainty-deflation** side-finding (named in the
  TeleportationTest docstring) — unpriced, needs its own verify pass.
- **31 RESCOPED beyond the halves**: the A/B halves covered 48 items; the
  remaining RESCOPED specs (those not folded into the halves) stay banked in
  the wave verdicts for a future tranche.

## What worked / what didn't

**Worked.**
- *Verify-then-build at full depth:* 48/48 half items drained in one session
  (two iterations), because every spec arrived adversarially priced with
  line-level evidence. Swings are cheap when specs are banked.
- *Fleet protocol:* 6 file-disjoint worktree agents, blocking honesty
  instructions, not-already-landed checks, commit-early. All six returned
  clean JSON, 3 honest deviations/refusals correctly disclosed (B2's
  statement-identical dedup; B2's FILE-2 ownership deferral; A2's proof-route
  deviation) — the delegation-discipline streak extends.
- *Primary-source re-derivation:* every provenance verdict this session came
  from reading the actual PDG PDFs (pdftotext + grep on literals), not from
  matching labels. Four new catches, three polarities.

**Didn't (and the lesson).**
- *Worktree isolation hides join collisions:* A1's new `ZBosonMassTest` in
  ParticleZooTest collided with WBosonTest's same-named pair (landed by the
  earlier iteration) — invisible in both worktrees, surfacing only when the
  MuonGMinus2Test importer built on main. Fix: file-qualified rename
  (`ZooZBosonMassTest`) + repo-wide scan of the other 13 names (clean). The
  orchestrator's importer-build step is load-bearing; keep it.
- *The spec's giant-exponent sandwich was unbuildable as written:* norm_num's
  power-literal cap rejected `2^1584 < 3^1000` (A2). The verifier verified
  the *mathematics*, not the *tactic budget* — a new failure axis for verify
  passes to price (see pattern below).

## Proof patterns discovered

- **Convergent-bracket for irrational logs** (A2, SuperDenseCoding): to
  kernel-bracket log₂3 without big-exponent norm_num, use small
  continued-fraction convergents: `2^198 < 3^125` (lower, 198/125 = 1.584
  exact) and `3^41 < 2^65` (upper, 65/41 ≈ 1.58537 < 1.586). Generalizes to
  any log_b(a) bracket: pick convergents of the continued fraction.
- **Edition-triple-check with polarity** (sweep): the GUTTest precedent
  generalized three ways in one session — label-lies (CKM → 2022), DOI-lies
  (quark/top/α_s(M_Z) → 2024 Navas), both-lie (α_s(m_τ) → 2014). Operational
  rule: re-derive the VALUE from the primary first; the value picks the
  edition; then harmonize the other two legs to it.
- **Tension-pair lock** (NeutrinoTest, mirroring PrecisionGRTest): for a
  ~2σ anomaly, land `x ∉ 1σ-interval ∧ x ∈ 2σ-interval` as one named pair —
  states the fluctuation precisely instead of over- or under-claiming, and
  both legs are flip-sensitive to value drift.
- **Join-collision check for parallel instance layers**: when N agents add
  phantom-type TestablePrediction instances in parallel, grep the repo for
  every new type name before commit — same-quantity rows in different files
  invite same-named instances.

## Difficulty calibration

- s723's deliberately aggressive volume prediction — "a single dedicated
  build session lands ≥25 of the 50 CONFIRMED" — **verified with headroom**
  (all 48 half items landed within session 724's two iterations; this
  iteration alone landed 41). Per hb 446's sandbagging concern the dial was
  priced to be missable in the slow direction; it wasn't missed. The next
  volume prediction should price *harder* content, not more items.
- s723's "PDG sweep lands in ≤ half a session" — verified: the unowned-file
  half took ~40 minutes of wall-clock inside this iteration, the owned-file
  half rode along with the fleet at zero marginal dispatch cost.
- hb 449's staleness hypothesis — "verification pins specs to HEAD, so
  build-time staleness should run lower than verify-time (15%)" — **strongly
  confirmed: 0/39 fleet items stale** (falsifier threshold ≥5 of 50; A1 even
  re-checked post-fast-forward and found 0). The banked-spec cache holds.

## Literature

All provenance claims this session were checked against primaries (fetched
and text-extracted during the session, not recalled):

- Workman et al. (Particle Data Group), *Review of Particle Physics*, PTEP
  2022, 083C01 — DOI 10.1093/ptep/ptac097. CKM fit table (0.97435(16),
  0.22500(67), 0.04182(+85/−74), J = 3.08(+15/−13)×10⁻⁵); direct
  |V_ud| = 0.97373(31) (superallowed), |V_us| = 0.2231(6) (Kℓ3);
  α_s(M_τ²) = 0.312(15); α_s(M_Z²) = 0.1179(9).
- Navas et al. (Particle Data Group), *Review of Particle Physics*, Phys.
  Rev. D 110, 030001 (2024) — DOI 10.1103/PhysRevD.110.030001.
  α_s(M_Z) = 0.1180(9); m_t = 172.57(29) (Listings average); quark masses
  d 4.70, s 93.5, c 1273, b 4183 MeV.
- Olive et al. (Particle Data Group), *Review of Particle Physics*, Chin.
  Phys. C 38, 090001 (2014) — DOI 10.1088/1674-1137/38/9/090001.
  α_s(M_τ²) = 0.330 ± 0.014, "unchanged from its value in the 2012 review".
- LEP EWWG, Phys. Rept. 427, 257 (2006) — DOI 10.1016/j.physrep.2005.12.006.
  N_ν = 2.9840 ± 0.0082 from the Z invisible width.
- Voutsinas, Perez, Dam, Janot, Phys. Lett. B 800, 135068 (2020) and Janot &
  Jadach, Phys. Lett. B 803, 135319 (2020) — the beam-beam luminosity
  correction giving N_ν = 2.9963 ± 0.0074 (cited as the docstring's
  provenance caveat; the file pins the 2006 dataset).
- Sciarrino & De Martini, Phys. Rev. A 72, 062313 (2005) — phase-covariant
  cloning F_cov = 0.833 ± 0.02 (year/journal prose fixed by B1).
- GRAVITY Collaboration (Abuter et al.), A&A 657, L12 (2022) — Sgr A*
  M = 4.297×10⁶ M☉ at D = 8.277 kpc (pairing restored); Do et al. (Keck),
  Science 365, 664 (2019) — 3.975×10⁶ M☉ @ 7.959 kpc (named alternative).
- Gurnee, Sofroniew, Lindsey et al., *Verbalizable Representations Form a
  Global Workspace in Language Models*, Transformer Circuits (2026-07-06),
  Appendix "Formalization of the J-space" (Batson) — the sparse-subframe
  glossary entry's subject.

## Formalization insights

- `norm_num` has a practical power-literal ceiling: `2^1584 < 3^1000` fails
  where `2^198 < 3^125` closes instantly. Tactic budgets are part of a
  spec's buildability, orthogonal to its mathematical truth.
- Zero-uncertainty Measurements make `simp` close containment goals outright,
  so a trailing `norm_num` errors with "no goals" — the fleet's specs now
  carry the drop-the-tail fallback (B1 hit it, spec had priced it).
- `Measurement.consistentWith_mono` had never been used as a proof term
  before A3's EHT nesting lock; the cross-def defeq transfer worked without
  a `show` bridge.
- A worktree fleet's builds prove per-file health, not join health: name
  collisions between phantom types are only visible to an importer build on
  the merged tree. The orchestrator must own that step.

## In plain language

This session was a warehouse re-labeling audit with a robot crew. Months of
earlier work had verified 98 "repair tickets" against the shelves; today six
robots each took a disjoint aisle and executed every remaining ticket —
tightening screws (new kernel locks), installing missing gauges
(TestablePrediction instances), and rewriting shelf cards that named the
wrong catalog year, the wrong publisher, or even the wrong *method* of
measurement. Three cards turned out to cite a 2014 number dressed in 2024
clothes; four more claimed a committee average was a direct lab reading. The
robots refused two tickets' worth of dishonest shortcuts on their own, and
the one clash — two robots installing same-named gauges on the same quantity
in different aisles — was caught at the loading dock when the aisles merged.
**Confidence 84/100.** Where the metaphor breaks: the "screws and gauges" are
theorems whose truth the Lean kernel re-checks on every build (no warehouse
label does that), and "refusing a ticket" here is a formal act — declining to
prove a statement whose literals contradict it — not a judgment call about
effort.

## How this connects to the mass gap

The Yang-Mills pillar's empirical face is the QCD validation chain, and this
session hardened exactly that chain: α_s at three scales (with its provenance
finally straight across 2014/2022/2024 editions), the perturbative-band
instance for α_s(M_Z), the duplicate-lock tying QCDTest's copy to
AsymptoticFreedomTest's, quark masses pinned to Navas 2024, the pion mass
(the pseudo-Goldstone whose lightness is the chiral shadow of the gap), and
the glueball file's provenance. Asymptotic freedom — the running the
AsymptoticFreedomTest theorems keep kernel-checked — is the experimental
fingerprint of the negative β-function that makes the mass-gap problem
well-posed; every edition-straightened literal tightens the empirical anchor
under `yang_mills_existence_and_mass_gap`'s eventual unconditional form. And
the honest-count machinery this campaign exercises (locks, honest negations,
disclosed deviations) is the same discipline that keeps the Clay-facing count
trustworthy.

## What should happen next

1. **Pass-28 residue tranche**: the RESCOPED items beyond the drained halves
   (the wave verdicts minus 48 half items minus the extras landed here) —
   price a fresh half-split; fold in the Arute uncertainty-deflation item and
   the `aspect1982_disjoint_from_2015_trio` subsumption check (s723 carry).
2. **Deliberate value-refresh items** (band-touching, need their own verify
   pass): G_F …87→…88 digit; α_s(m_τ) 0.330(14)→0.312(15) with the running/
   disjointness theorems re-proved.
3. **Riemann carry decision** (4th consecutive narrative): one bounded
   scoping pass on `isDiscrete_riemannZetaZeros` + the s596 diagOpMax route,
   or strike it from the carry — this journal votes *probe next session*,
   since the validation queue no longer crowds it out.
4. **Prediction (calibration hook):** the residue tranche lands ≥12 items in
   its first dedicated iteration; the two value-refresh items, if verified,
   land together in ≤ half a session. The riemann probe produces either a
   named witness path or a strike-decision in one bounded pass (no third
   outcome).

## Open questions

- When two verifier waves emit statement-identical specs under different
  names (B2's QCD pair), is that redundancy a bug or a feature? It cost a
  dedup disclosure here, but it also *independently confirmed* the spec.
  Possible middle: verifiers hash their proposed statements so waves can
  cite rather than re-specify.
- The join-collision class: should `detect-degenerate-witness` or a new
  linter own "same-quantity TestablePrediction instances in multiple files",
  or is the cross-file coherence lock idiom (z_mass, bell_chsh) the honest
  steady state?

## Sorry status changes

None — 7 open / 682 done unchanged. This session's ~60 new declarations are
new kernel theorems and instances (never sorry'd), not sorry-db closures; the
scanner picks them up as fresh tracked declarations at cycle. The 17
permanent admissions are untouched.

## Session audit (22 dimensions)

Briefing-time integrity: 15/22 PASS, 5 warnings (axiom traces all CLEAN;
sorry-docs 17/24; 3 compiler-trust declarations; import hygiene 46 nuclear;
1 vacuous-axiom structure — the intentional SheafOfSorries skeleton),
2 skipped (Dashboard YAML, Proof chain). No new warnings introduced: 0 band
widenings (the one YAML edit was the sanctioned 0.85→0.86 harmonization to
the s331 kernel band, ratchet-bypassed with in-commit justification after
orchestrator re-verification), 0 new axioms, 0 new sorrys, full build clean
(8639 jobs, all linters). Glossary coverage now fully clean (506 entries,
advisory gap cleared).

## Files modified

33 Lean files, +2464/−205 (session-wide, both iterations): NeutrinoTest,
WBosonTest, QuarkMassTest, HOMDipTest, GUTTest, CPViolationTest,
AsymptoticFreedomTest, GlueballTest, ParticleZooTest, HiggsTest,
LambShiftTest, CondensedMatterBenchmarksTest, QuantumAlgorithmBenchmarksTest,
TeleportationTest, BellTest, SuperDenseCodingTest,
LoopQuantumCosmologyBounceTest, MuonGMinus2Test, ClassicalAndPTATest,
BlackHoleShadowTest, PageWoottersTimeEmergenceTest, QuantumCloningTest,
CHSHLoopholeFreeTest, MerminGHZTest, AwarenessTest, UltimateLaptopTest,
QCDTest, CrossValidation, LorentzViolationGRBTest,
CondensedMatterClassicsTest, CyclicUniverseTest, BlackHoleTest,
TopQuarkTest. Plus dashboard/src/html/glossary.js,
scripts/check-glossary-coverage.py, JOURNAL/session-724{.svg,.mobile.svg}.

## Activity log highlights

- `discovery pass28_build` — tree archaeology: the prior iteration died
  mid-item, leaving a docstring pointing at a nonexistent theorem.
- `discovery pdg_mislabel_sweep` — the 2014-value-in-2024-clothes catch +
  the global-fit-posing-as-direct-measurement catch (pdftotext vs primaries).
- `proved lep_nnu_two_sigma_tension_lock` — the dangling appendix written.
- `proved pass28_A2_batch` / `pass28_B1_B3_batches` — batch applies with the
  ratchet-bypass re-verification story.
- `calibration pass28_build` — ≥25-of-50 prediction verified with headroom;
  hb 449 staleness falsifier did NOT fire (0/39 vs 15% at verify time).
- `milestone glossary_workspace` — housekeeping signal cleared.
- 6 × agent strategy/proved streams from the worktrees (fleet emitted ~60
  events total during the wave).

## Post-wave directed arc: empirical + derived stats rebuilt (user directive)

After the build wave, Mischa directed a from-scratch redesign of the two
validation-facing header stats and their modals ("be creative and rethink
these items... visually interesting"). Landed as commits `e2ee3b493` +
`371a052d4`, both deployed and verified live.

**What shipped.** The empirical pill gained a micro domain-silhouette and an
amber flagged-rows count; its modal became an instrument panel — verdict fact
chips, a **precision ladder** (all 226 experiments at log₁₀(σ/|v|) in 7
labeled domain rows, spanning 15 orders of magnitude from the graviton-mass
bound to the GW170817 speed ratio), the 3 failing rows told as stories
(lithium-7 = genuine BBN tension kept red; 2 MutationTest mutants = the
falsifier firing by design), per-domain accordion ledgers with **band-dot
verdict charts** (proved band as cyan wash, measurement dot ± σ whiskers in
verdict color) on all 226 rows, a century-of-measurements decade chart
(1929–2026), top-labs chips + DOI meter, and the strict 1σ FORMAL_BOUNDS
cross-join with per-row charts. The derived pill gained a file-coverage
micro-meter; its modal got an asserted→derived upgrade diagram, a 65-cell
campaign waffle map (green depth = derivations per file), per-domain reach
meters, and the per-file theorem ledger — honest-scope panel preserved.
Chart builders are the `vz*` helpers in shell.js; styles under `.vz-*` in
styles/base.js; dataviz discipline throughout (single-hue magnitude charts,
status colors only as verdicts with icon+word, domains identified by labels
not a 7-hue palette). New glossary entry `precision-ladder`; `empirical-pill`
entry refreshed.

**Rendering-is-auditing (heartbeat 451).** Drawing the data surfaced two
honest-count defects invisible in the prose modals: (1) the sync regex's
`\b` anchor silently dropped the `*_matches_derived_4digit` family — pill
said 55, source has 59; fixed to `\w*_matches_derived\w*` in
push-dashboard.sh; (2) the campaign map's denominator mixed universes (70
tree files vs the 65 anchored files the cells show) — now divided honestly
with infrastructure files in a footnote. Data plumbing also fixed:
`theory_bound` added to `_EB_ROW_FIELDS` (the band charts need the interval),
`derived_bounds` gained `files_with`/`files_total` + item cap 40→200, and the
derived modal joins benchmark basenames against derived full paths on the
file leaf.

**Gates.** Smoke pass; 20/20 functional modal probe (local code + prod data
via request interception); inline-JS vm.Script valid; mobile overflow=0 at
320/360/390/768; modal-content overflow=0 at 390; glossary hard gate clean;
two `make deploy` runs with all four post-deploy layers green; final
zero-pageerror probe against production confirmed 225 accordion charts
render from live data.

## Hypothesis test: axiom-ledger chart conversion (hb 451 falsifier run)

Heartbeat 451 predicted pill-to-chart conversions surface data defects prose
hides, falsifier: the axiom-ledger conversion finds zero. **The falsifier did
not fire — three defects in one surface:** (1) the axioms pill read
`intelData.axiom_stratification`, a key push-dashboard never ships, so the
pill was INVISIBLE on production (the modal got the `intelligence.axioms`
fallback in 2026-07; the pill never did); (2) the old modal truncated each
trust level at 30 rows — 51 of Physics Extended's 81 axioms hidden behind a
"+ 51 more"; (3) `stats.avg_trust_level` (2.3) averages NODE trust but sits
beside `total_axioms`/`by_level` where every reader takes it for the axiom
mean (3.18) — mislabel, not miscount. A fourth, softer catch: a name-by-name
census (163 = 163, source vs report) initially flagged 3 "missing" axioms
that turned out to be doc-comment prose tripping the census regex — the count
itself is clean.

Landed: pill fixed + micro stacked ordinal trust bar; modal rebuilt in the vz
idiom (`renderAxiomLedgerModal`) — trust ladder with empty-by-design rungs
made explicit, blast-radius panel (189/310 pristine nodes; the two-averages
note names the s724 misreading), where-they-live file bars, untruncated
per-level ledger, retirement + simulator link; push-dashboard ships
`intelligence.axiom_stats`; the stratifier now also emits `avg_axiom_level` +
`avg_node_trust_level` (legacy `avg_trust_level` kept for
check-doc-freshness / release-audit). Probe 12/12 with local code + prod
data; page JS vm-valid.
