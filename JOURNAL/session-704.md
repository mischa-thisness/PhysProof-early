# Session 704 — 2026-07-01→03 (the bulk-lock pass: thirteen literals learn their provenance)

> "make session && derive experimental validation && audit all experiment proofs
> for issues and update and improve." The s703 carry-forward demanded a fresh
> recon; this session ran it as a combined **recon+audit fleet** over all 70
> `Validation/*.lean` files, redesigned the fleet mid-session after two
> total-loss rate-limit deaths, landed **13 asserted→derived locks** across six
> files plus **6 fleet-confirmed audit fixes**, cleared the 16-narrative ops
> debt, and left a ~70-candidate adversarially-verified queue for pass 21.
> Full build **8620 jobs**, every new declaration axiom-clean.

## Goal

Run the validation-derivation campaign's next pass (directive s676) the way the
s702/s703 lessons prescribe: recon first, distrust stale labels, verify
adversarially, build only what survives. Simultaneously audit every experiment
proof in the suite for honesty defects (value mismatches, vacuous locks,
docstring overclaims, stale cross-references) and fix what confirms. Strategy:
one Workflow fleet with two lenses per file, fail-closed verification per the
s673 directive, build-as-verified in the main loop.

**Outcome:** 13 locks landed + 3 bundles strengthened + 6 issues fixed + ops
debt cleared; 0 sorrys added; ~70 verified candidates queued. (One-line verdict:
the suite's literals started explaining themselves.)

## What we proved

Thirteen asserted→derived locks, all `#print axioms` = `[propext,
Classical.choice, Quot.sound]`:

- `berut_encoding_matches_derived` (LandauerTest) — the Bérut 2012 record
  stores `1.02 ± 0.07` kT·ln 2 converted from the paper's raw `(0.71 ± 0.05)` kT;
  the conversion — the exact site of the documented s647 kT-vs-kT·ln 2 slip — is
  now machine-checked against `Real.log_two_gt_d9`/`log_two_lt_d9` within half
  an ulp (`1/200`). Proof: clear the division via `lt_div_iff₀`/`div_lt_iff₀`
  then `nlinarith` off the nine-digit bounds. ~30 lines. Flip test:
  re-introducing the slip breaks 5 sites.
- `awareness_A2_matches_witness` (AwarenessTest) — the 295 K Measurement
  literal equals `Awareness.siliconSubstrate.temperature`, the actual
  `PhysicalSystem` field the capstone's A2 conjunct is proved on. One
  `norm_num`. Flip test breaks exactly 1 site — the lock IS the previously
  missing constraint.
- `von_klitzing_1980_matches_si_exact` (CondensedMatterClassicsTest) — the 1980
  discovery measurement (25812.8 ± 0.2 Ω) provably contains the SI-exact
  `R_K = h/e² = 662607015×10¹⁴/1602176634² Ω ≈ 25812.8074593 Ω`. Since the 2019
  SI redefinition both `h` and `e` are exact, so the theory side is an exact
  rational with zero uncertainty — a new idiom for the campaign. Deviation
  0.0075 Ω, 27× inside the band.
- `sub_mandelstam_tamm_evolution_falsified_tight` + `_rational`
  (QuantumSpeedLimitTest) — the Popper falsifier at the *advertised* `π/2`
  threshold (`¬ consistentWith (Set.Iio mtSaturationCoefficient)`), via the
  interval's upper edge `1.5709 ≥ π/2` from `mtSaturationCoefficient_mem_band`.
  The header promised this falsifier; the implemented one only excluded
  threshold 1. Coarse version kept (ratchet) and relabeled honestly.
- `alpha_codata_shift_is_3_1_sigma` (FundamentalConstantsTest) — the file's
  headline "3.1σ shift in α⁻¹ between CODATA 2018 and 2022" is now a bracketed
  theorem: `3.1²·(σ₁²+σ₂²) ≤ Δ² < 3.2²·(σ₁²+σ₂²)` with `Δ = 93×10⁻⁹`,
  `σᵢ = 21×10⁻⁹` (ratio 3.131). Squared form makes it pure rational
  arithmetic — no square root. Projects all four Measurement literals.
- `alpha_s_1tev_tau_disjoint` + `glueball_0pp_0mp_disjoint` (CrossValidation) —
  the extremal pairs (`0.0923 < 0.316`; `1.760 < 2.525`) that the "pairwise
  disjoint" docstrings needed; the bundled theorems and the 4-domain
  meta-witness were STRENGTHENED to genuine 3-conjunct pairwise statements.
- `Measurement.overlap_iff_not_disjointFrom` + `overlap_iff_bounds`
  (CrossValidation) — the exact dichotomy between the module's overlap witness
  and its `disjointFrom` predicate (`Set.not_disjoint_iff` closes the first by
  `rw` alone), upgrading `intervals_overlap` from sufficient condition to iff.
- `awareness_A3_range_eq` + `awareness_A3_matches_derived` (AwarenessTest) —
  the bucket-count literal `2` is derived: `Set.range classifyProofKindClassifier
  = {genuine, unclassified}` (both inclusions, concrete witnesses `[]` and
  `['a']`), `ncard = 2` via `Set.ncard_pair (by decide)`. The range lemma needs
  only `propext + Quot.sound`.
- `awareness_A4_matches_capstone` + `awareness_isAware_at_measured_budget`
  (AwarenessTest) — the 3% budget literal locked to the capstone's ε by bare
  equality (`value/100 = 0.03`, the un-defeatable drift-lock form), and
  `IsAware physproofSystem (value/100)` with the Measurement literal
  load-bearing in the ε slot.
- `toyabe_koski_exact_szilard_band_matches_derived` (InformationEngineTest) —
  both Maxwell-demon experiments (Toyabe `[0.24, 0.32]`, Koski `[0.15, 0.45]`)
  proved inside the EXACT Szilard band `[0, ln 2]`, closing the crack where a
  measurement in `(ln 2, 0.7]` would have passed the committed rounded band
  while violating the actual Sagawa–Ueda ceiling; the ratcheted `[0, 0.7]`
  instance band untouched, exhibited as a proved outer relaxation.
- `kerr_shadow_coefficient_in_measured_sigma_band` (BlackHoleShadowTest) —
  `√27` bracketed at the measurement's own 1σ width `[5.191, 5.201]`
  (explicitly a coverage tightening, not a new derivation).

## What we advanced but didn't complete

- **The pass-21 queue: ~70 adversarially-verified BUILD candidates** across 35
  files, with full re-derivations/substrate/traps preserved in
  `.work/s704/recon-audit-run2-result.json` and ranked in the roadmap's pass-20
  section. Top confidences: `chsh_tsirelson_matches_derived` cross-wire (95),
  NeutrinoTest's declared bands with NO Lean consistency proofs (93 — a
  scaffold-violation repair), `storz_chsh` LHV falsification (93), BCS
  lower-edge sharpening via `2/3 < ln 2 ⟹ e^{2/3} < 2` (92, two-file sync),
  muon g-2 5σ and Hubble-tension >4σ significance brackets (92 each).
- **The Shapiro-step lock must ship with a citation fix**: the fleet confirmed
  the Measurement's "20.7 µV at 10 GHz, Shapiro 1963" attribution is wrong —
  Shapiro's PRL 11, 80 (1963) drove at ~9.3 and ~24.85 GHz, not 10 GHz. The
  lock (h·f/(2e) with CODATA-exact arithmetic) is verified BUILD but blocked on
  pairing with the reword.
- **The fleet's issue-verification tail**: three resume cycles each died at a
  session limit before the issue verifiers and synthesis finished; the resumed
  run was still banking verdicts at close-out. Scout-level issue reports for
  all 70 files exist; only 6 issues reached CONFIRMED with the adversarial
  gate. The remainder re-runs cheaply via `resumeFromRunId`.

## What worked / what didn't

- **Per-file fleet granularity (the session's engineering lesson).** Two
  8-cluster-scout runs died at session limits with zero salvage (~2.2M tokens)
  because the resume journal banks only *completed* agents. The per-file
  redesign (70 small scouts) hit three more limit deaths and lost nothing —
  every completion was already banked. Completion is the unit of salvage.
- **Build-as-verified pipelining.** The first two locks landed while 60 scouts
  were still reading; the fleet's verifiers then returned REJECT-as-duplicate
  on those very candidates, discovering the landed theorems by reading the live
  tree. Fail-closed verification composes with concurrent building; the file
  system is the coordination layer.
- **The verifiers did design work.** The A4 lock's monotone-defeat vector (at
  the stub witness, `IsAware` holds for any ε ≥ 0, so a naive fixer could
  re-prove a flipped literal instead of restoring it) and its mitigation (land
  the bare-equality lemma alongside) came from a verify note, not from me.
- **Flip tests as reflex.** Every lock got one (or inherited the shape of a
  flipped sibling). The breakage-count taxonomy: Landauer flip broke 5 sites
  (corroborated literal), Awareness A2 flip broke 1 (the lock is the sole
  witness) — both readings are honest, but they mean different things.
- **What didn't work: cluster-level fan-out under session limits.** Also:
  `make regenerate` as the fix for stale narratives — the cache key hashes
  `.sorry-db` counts rather than live file tokens, so regeneration was a no-op;
  eviction had to come first.

## Proof patterns discovered

- **Exact-SI-rational lock**: when a constant's SI-2019 ingredients are exact
  (`h`, `e`, `K_J`, `R_K`), the theory side is an exact rational — state the
  containment `(big-integer ratio) ∈ measurement.interval` and close by
  `norm_num`; zero theory-side uncertainty, arbitrarily old measurements
  checkable against it. (`von_klitzing_1980_matches_si_exact`.)
- **Significance bracket in squared form**: `k ≤ Δ/σ < k+ε` with σ a quadrature
  combination needs no square root — state `k²·(σ₁²+σ₂²) ≤ Δ² < (k+ε)²·(σ₁²+σ₂²)`
  and close by `norm_num`/`push_cast`. Works for every "Nσ tension" headline in
  the suite (α shift landed; muon g-2 5σ and Hubble >4σ queued on the same shape).
- **Exact-band-inside-rounded-band**: when a committed instance band is a
  rounded proxy of a transcendental ceiling (0.7 for ln 2), do NOT touch the
  ratcheted band — prove consistency with the exact band AND exhibit the
  committed band as a proved outer relaxation (`Icc_subset_Icc` + the d9
  bounds). (`toyabe_koski_exact_szilard_band_matches_derived`.)
- **Bare-equality drift-lock over restatement-lock**: a lock of the form
  `theorem P(literal)` can sometimes be re-proved at a drifted literal
  (monotone statements); the bare equality `literal = witness` cannot. When
  both are available, land both. (A4; fleet-designed.)
- **Half-ulp conversion lock**: a stored rounded conversion `x/c ≈ v` is locked
  by `|x/c − v| < half-ulp` — tight enough that the historical error mode
  (storing `x` un-converted) is excluded by orders of magnitude.
  (`berut_encoding_matches_derived`.)

## Difficulty calibration

- `berut_encoding_matches_derived`: expected EASY, actually EASY — but the
  goal-shape after `abs_lt` needed `lt_sub_iff_add_lt` before `lt_div_iff₀`
  (one probe iteration).
- `von_klitzing_1980_matches_si_exact`: expected MEDIUM (30-digit integer
  arithmetic), actually EASY — `norm_num` handles the cross-multiplication
  without complaint.
- `awareness_A3_range_eq`: expected MEDIUM (range extensionality), actually
  EASY — `rintro ⟨d, rfl⟩; cases d` plus two concrete witnesses; first-try
  compile.
- `Measurement.overlap_iff_not_disjointFrom`: expected EASY, actually TRIVIAL —
  `rw [Set.not_disjoint_iff]` closes the whole iff (the rw's terminal rfl).
- `toyabe_koski_exact_szilard_band`: expected EASY, actually EASY — two no-op
  `push_cast`s were the only probe warnings.

## Statement verification findings

- **MutationTest's undisclosed passing mutant (medium, fixed).** The
  digit-transposition α⁻¹ mutant is "caught" only by the tight CODATA 1σ band
  that exists inside the test file itself; against the framework's canonical
  `[137, 137.04]` band (the file it imports), the mutant PASSES. Same finding
  class the file honestly discloses for α_s — now disclosed for this mutant
  too, as the kernel-checked `alpha_transposed_passes_canonical_band`, with the
  summary table carrying both rows. A mutant is only as caught as the band it
  is tested against is tight.
- **Consistency.lean docstring was mathematically false as stated** ("two
  disjoint measurements cannot both be consistent with any Icc bound that fits
  inside their gap" — disjoint intervals ARE both consistent with a wide bound,
  and a gap-interior bound is consistent with NEITHER). Sentence replaced; the
  theorem itself was always correct.
- **Measurement.lean's zero-uncertainty example claimed a singleton interval
  without proving it** — the example now proves `interval = {42}`.
- **QuantumSpeedLimitTest's falsifier was weaker than its advertisement**
  (threshold 1 vs the promised π/2) — fixed by the tight falsifier above.
- **Fleet-confirmed citation defect (queued with its lock):** JosephsonTest's
  "20.7 µV at 10 GHz, Shapiro 1963" — the 1963 experiment used ~9.3/24.85 GHz.

## Infrastructure / ops

- **Narrative ops-debt cleared 16 → 0** (the s701/s704 named debt): evicted the
  16 stale `.narratives-db` entries then regenerated (the cache key hashes
  `.sorry-db` counts, not live file tokens — "regenerate" alone is a no-op for
  improved files), plus 4 honest-prose exclusions in `narrative-audit.py`
  (resolved-phrasing counts now claim 0-open; "sorry-free" suffix binds to the
  ZERO reading; "OS axioms" reads as the axiom system; "rules out N axioms"
  reads as meta-tooling prose). A 10-case adversarial spot-check confirmed the
  honesty-critical OVERCLAIM direction still fires. Deploy gate passes clean.
- **Workflow fleet telemetry:** ~470 agents, ~12.6M subagent tokens across
  5 runs/resumes, 70/70 files scouted, ~105 candidates → ~83 BUILD verdicts
  (13 built + ~70 queued), 6 issues CONFIRMED / 1 refuted at the adversarial
  gate before the tail was cut by the last limit death.

## Literature

- Bérut, Arakelyan, Petrosyan, Ciliberto, Dillenschneider & Lutz, "Experimental
  verification of Landauer's principle linking information and thermodynamics,"
  *Nature* 483, 187–189 (2012). doi:10.1038/nature10872 — the 0.71 kT slowest-cycle
  record now conversion-locked in Lean.
- Toyabe, Sagawa, Ueda, Muneyuki & Sano, "Experimental demonstration of
  information-to-energy conversion and validation of the generalized Jarzynski
  equality," *Nature Physics* 6, 988–992 (2010) — the Toyabe engine ratio now
  proved inside the exact `[0, ln 2]` band.
- Koski, Maisi, Sagawa & Pekola, "Experimental realization of a Szilard engine
  with a single electron," *PNAS* 111, 13786 (2014). doi:10.1073/pnas.1406966111.
- von Klitzing, Dorda & Pepper, "New method for high-accuracy determination of
  the fine-structure constant based on quantized Hall resistance," *PRL* 45,
  494 (1980) — now provably consistent with the SI-exact `h/e²`.
- Tiesinga, Mohr, Newell & Taylor, CODATA 2022, *Rev. Mod. Phys.* 97, 025002
  (2025) — the 3.1σ α⁻¹ shift vs CODATA 2018, now a bracketed theorem.
- Mandelstam & Tamm, *Izv. Akad. Nauk SSSR Ser. Fiz.* 9, 122 (1945); Margolus &
  Levitin, *Physica D* 120, 188 (1998) — the QSL falsifier now enforces the
  advertised π/2.

## In plain language

Imagine a museum where every exhibit's number plate was typed by hand from the
original papers — accurate, but nothing stops a future curator from mistyping
one. This session bolted thirteen of those plates to the objects they describe:
now the plate for the Landauer experiment is arithmetically welded to the
paper's raw number through the exact ln 2 conversion where a typo once slipped
in; the resistance-standard plate is welded to the modern exact definition; the
"3.1σ" headline is welded to the two measurements it summarizes. If anyone
bends a welded plate, the whole building's alarm (the build) goes off. The
audit walked every hall with a skeptical inspector and found the fire-drill
exhibit quietly failing its own drill — which is now documented on the plate
instead of hidden.

Where the analogy breaks: the "welds" are kernel-checked equalities and containments
of varying strength — some lock to external constants like `h/e²`, some only tie two
internal copies together like the A2 witness, and the plate metaphor flattens that
distinction.

Analogy confidence: 84/100

## Formalization insights

- **Measurement literals are external inputs, not derivation targets — but their
  *provenance* is derivable.** The campaign's honest frame: a measured value like
  Bérut's 0.71 kT stays a cited empirical number; what becomes a theorem is the
  *arithmetic tying it to the stored form* (the ln 2 conversion in
  `berut_encoding_matches_derived`), or the *identity tying it to a formal witness*
  (295 K = `siliconSubstrate.temperature`). `docs/VALIDATION-AS-PROOF.md`'s "the bound
  is the load-bearing number" now extends to "the provenance of the bound is the theorem."
- **Exact-SI constants collapse the theory-side uncertainty to zero.** Post-2019,
  `h`, `e`, `K_J`, `R_K` are exact by definition, so `von_klitzing_1980_matches_si_exact`
  compares a 1980 measurement against a theory value with NO error bar — a shape unique
  to SI-defined constants, distinct from every PDG/CODATA band in the suite.

## How this connects to the mass gap

Indirect but real: the `Validation/` suite is the A4 empirical-anchoring leg of the
AWARENESS capstone and the credibility floor under the whole library. This session
tightened the anchoring in two AWARENESS-specific ways — `awareness_A2_matches_witness`
and `awareness_A3_matches_derived`/`awareness_A4_matches_capstone` now Lean-enforce that
the benchmark copies of the capstone's own witnesses (temperature, classifier fibre
count, ε budget) cannot drift from the `Foundations/Awareness/PhysProof.lean` witness
they mirror. The Yang-Mills road itself is untouched this session (the fatigued QFT
blockers — `Wightman_massGap_implies_OS_massGap` et al. — stay charter-Layer build-queue
items, correctly bypassed per the briefing's own redirect note).

## Sorry status changes

None. Zero sorrys added, zero closed — every one of the 13 locks and 6 fixes is a new
sorry-free, axiom-clean theorem or a docstring/proof correction. Open count stays 12
(11 permanent admissions + the fatigued attackable pool), all untouched.

## Session audit

- **Honesty gate:** every lock flip-tested (literal changed → build breaks → reverted)
  or shape-inherited from a flipped sibling; every lock `#print axioms` =
  `[propext, Classical.choice, Quot.sound]`; every honest-scope boundary named in-module
  (what IS derived vs what stays cited/external).
- **Ratchet respected:** no committed consistency band widened — the Toyabe/Szilard
  work ADDS an exact-band theorem and exhibits the rounded `[0, 0.7]` band as a proved
  outer relaxation rather than rewriting the instance.
- **Narrative/deploy gate:** DRIFT 16 → 0, `narrative-audit --gate` passes clean; the
  matcher fixes were adversarially spot-checked to keep the OVERCLAIM direction firing.

## What should happen next

1. **Pass 21 from the verified queue** (`.work/s704/recon-audit-run2-result.json`
   + roadmap pass-20 table) — start at chsh_tsirelson cross-wire (95),
   NeutrinoTest scaffold repair (93), storz_chsh (93), BCS e^{2/3} sharpening
   (92, two-file sync, band tightening 11/5→3 is ratchet-legal). Shapiro lock
   ships WITH its citation fix.
2. **Resume the fleet's issue-verification tail** (`resumeFromRunId
   wf_23ca0e94-db2`) to finish the ~200 remaining issue verdicts + synthesis;
   apply confirmed fixes.
3. Do NOT re-verify the landed 13 — flip tests + axiom checks are on record.
4. The genuine multi-session builds are unchanged (Casimir mode-sum, ML
   mean-energy QSL, stat-mech/Lorentzian/loop-engine keystones).
