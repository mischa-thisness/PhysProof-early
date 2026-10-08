# Session 921 — 2026-10-07 (one theorem over every registered experiment; the research map of experiments to proofs)

Author: Claude Fable. Investigation: `experimental-validation-2026-10-07`.

## Goal

The owner's instruction, verbatim: "we need to add more experimental validation,
derived from our axioms. we need the experiments to inform and validate our proofs.
ultimately we want a single theorem that incorporates all experimental validation in
all of known physics. perform deep research, identify all experiments relevant to any
proofs in the repo. update the dashboard stats accordingly."

Three deliverables followed from it. (1) The single theorem: an honest object of that
shape, built from what the library already kernel-checks. (2) The research map: for
every physics-bearing declaration, which published experiments already test it, which
should, and which theoretical bounds the library can derive rather than assert. (3)
New `Validation/` nodes from the map, with derived bounds where the ledger names the
deriving theorem, and the dashboard stats regenerated from the tree.

`docs/AXIOM-LEDGER.md` §4 already settles what "derived from our axioms" can mean: every
arrow in the validation scaffold runs experiment → refutation, so the sound reading is
(a) bounds that are theorems of the library (`*_matches_derived`) and (b) decidable
rational arithmetic over cited literals. The session worked inside that reading.

**Outcome:** `PhysProof/Validation/Omnibus.lean` exists, builds, and is pure kernel. At
session end its headline `validation_omnibus_conj` lists 245 closed
`TestablePrediction.isConsistent` statements in its type and is proved by their tuple
(222 at the first generation, before the session's new files); `refutationRegistry`
carries 81 closed refutations and `bandRegistry` 59 bespoke positive band claims;
registry lengths close by `simp`; `#print axioms` on every omnibus theorem returns
exactly `propext`, `Classical.choice`, `Quot.sound`. It covers 257 of the 351 benchmark
rows; the 94 others are measurements validated by shapes no registry captures (counts
checked by `decide`, σ-shift theorems, disjointness) and are listed with reasons in
`data/validation-omnibus.json`. It is an aggregation: it proves nothing a constituent
theorem did not, and its content is (i) the single kernel-checked object and (ii) a
completeness contract (`make omnibus-check` fails when a closed consistency theorem
exists that the registry omits). Six research agents produced the experiment map and
seven authoring agents landed five new `Validation/` files (22 new benchmark rows,
every bound derived from an in-house theorem) and three citation-repair passes
(sections below). The dashboard's benchmark stats carry `stats.omnibus`, live since the
first push and refreshed at close-out. What remains open is named under *What should
happen next*.

## What we proved / What we advanced

### The omnibus module (local check, integrated build, no replay)

- `scripts/generate-validation-omnibus.py` scans `Validation/` for closed theorems of
  four exact shapes — `TestablePrediction.isConsistent (alpha := T)`,
  `¬ m.consistentWith B`, `m.consistentWith B`, `m.interval ⊆ B` — and emits the module.
  The first scan registered three "bundle" theorems whose statements are conjunctions
  (`…_long_chain_…_bundle`) and the module failed to typecheck; the scanner now
  captures the statement up to the first `:=` at bracket depth 0 and requires the
  exact shape, so bundles are never registered. Six instance-backed consistency
  theorems written in the bespoke shapes (`bcsRatioTinTest_consistent`,
  `universeEntropyEganLineweaverTest_consistent`, …) are attached to their instances
  when measurement and normalised bound agree; the 59 others become `BandClaim`s.
- A 219-element list literal and a 219-way `And` exceeded Lean's default recursion
  depth; the registry is emitted in chunks of 40 joined by `++`, lengths are proved by
  `simp only [List.length_append, List.length_cons, List.length_nil]`, and the file
  sets `maxRecDepth 32768` (trust-free; no axiom).
- Build receipts: `lake build PhysProof.Validation.Omnibus` green at each regeneration
  (last: 8479 jobs); `lake build PhysProof.Validation.Omnibus PhysProof` (the root
  import) green at 8788 jobs at 18:10 local, on the tree that became `fff24e912`.
  `#print axioms` probe: `META/experimental-validation-2026-10-07/` records none; the
  probe output is quoted in the commit message of `f7118ae20` and the five
  `assert_pure_kernel` guards in the module now carry it build-gated.
- Honest-count classification: the omnibus theorems are genuine as proof form and
  aggregation as content. Their docstrings, the `@dashboard` block and the dashboard
  note all say "aggregation, not derivation". The construction-tautology detector
  should read `validation_omnibus : ∀ v ∈ registry, …` as a disclosed projection;
  the explicit conjunction is the headline precisely because its type names every
  claim.

### The research map (source inspection; citations resolved by the agents)

Six agents (particle/QFT, quantum foundations and information, gravity/cosmology/
holography/pregeometry, condensed matter/thermodynamics/computation, spectral/atomic/
constants, axiom coverage and test strength) wrote per-domain ledgers under
`META/experimental-validation-2026-10-07/ledger-*.jsonl` (one JSON object per finding,
checkpointed per finding) with narrative `.md` companions. Every proposed experiment
carries a DOI or arXiv id that the agent resolved and the title it saw; unresolved
citations are marked `unverified` and were not turned into `Measurement`s.
`SYNTHESIS.md` in the same directory is the merged map: declaration → existing
experiments → proposed experiments → deriving theorem, the uncovered-module list, the
weak-test list, and the priority-1 queue.

Merged totals (`synthesize.py` and a direct count over the ledgers, after all six
reported): **472 findings** — kind `existing` 323, `proposed` 135, `derivable` 14; 105
of the `existing` lines are placeholder-axiom entries that say what observation would
*cover* (never retire) a frontier axiom; evidence grades source-inspected 254,
value-verified 147, unverified 71 (axiom lines with no experiment, and benchmark rows
an agent did not re-resolve); priority 1 on 64 rows, of which **35 are new-node
proposals with resolved citations** (the `queue-p1.json` wave-2 queue; the other 29
are priority-1 tightenings or re-sourcings of existing rows); 66 citations left as
leads; 21 rows the agents flagged as wrong or suspicious. Per domain: particle/QFT
37, quantum information 54, gravity/cosmology 80, condensed matter/thermodynamics
54, spectral/atomic/constants 59, axiom coverage and test strength 188.

Three findings outrank the proposals, and all three are recorded for the owner
rather than acted on:

- **The axiom-experiment coverage figure is phantom** (`s921-axiom-matrix-phantom-edges`).
  Agent F opened all 50 axioms the matrix reports as covered (the 37.6 % headline in
  `make axiom-matrix`, the dashboard and the briefing) and found no Validation module
  carrying a listed experiment imports a module that declares or uses the axiom; the
  edges are sorry-db dashboard-DAG `blocks`/`blockedBy` topology (`particle_zoo_test`
  blocks `ym_mass_gap`, so the ancestors' axioms count as covered). At the kernel
  level the coverage is 0 of 133. The s270 fix removed one kind of phantom edge; this
  is the other kind. Same family as `s918-node-trust-kernel-census`.
- **Fifteen benchmark rows disagree with their sources** (`s921-benchmark-value-defects`):
  a Landauer ratio the source gives above 1 recorded below 1, an information-engine
  row holding the efficiency instead of W/kT, a graviton-mass bound two to three times
  stale, a string tension Bali 2000 never states, a symmetrised asymmetric GW170817
  bound, four dimensionless tags on dimensionful quantities, a self-test that cannot
  fail, and more. Each is kept with an in-source defect note; moving a value or a band
  is the owner's call because of the widening ratchet and the public counts.
- **Citation metadata with a verified replacement** (a top-quark row whose arXiv id
  resolves to a differential-geometry paper, a Higgs DOI pointing at the ATLAS
  couplings paper, a BCS gap-ratio DOI resolving to a polynomial-zeros paper, a
  Tinkham "DOI" that is a Fourier-analysis book, every `gw250114_*` row carrying a
  404 DOI, three GRB 221009A rows citing the afterglow paper) is repaired in-session
  by two repair agents without touching any number; see the landed wave below.

Two things the agents also settled: `proton_charge_radius`'s ten-times error bar
(s739) had already been fixed in s889, and all 42 atomic/constants records in scope
re-derive from their sources; and the CO vibrational fail row is a genuine
refutation of the harmonic ladder (0.987600 reproduced from the catalogued
constants), as are the Hubble-tension and lithium-7 rows.

### The landed wave (worktree agents, one file each; merged into main, rebuilt here)

Every landed theorem below carries `assert_no_sorry` and `assert_pure_kernel`, so each
closure is exactly the kernel three; the counts are from the agents' reports and the
regenerated benchmark.

- **`Validation/QuantumInfo/CHSHCorpusTest.lean`** (781 lines, 8 rows): Rosenfeld 2017,
  Weihs 1998, Nadlinger 2022, Hensen 2016 (second run), Zhang 2022, BIG Bell Test 2018
  (ETH entry), Matsukevich 2008, Ansmann 2009 — each with a `TestablePrediction` on the
  window `Set.Ioc 2 (2√2)`, a consistency theorem, and an LHV refutation
  `¬ consistentWith (Set.Icc 0 2)`. The one file-level derived theorem
  `chshCorpus_window_matches_derived` ties the lower edge to `chsh_inequality` and the
  upper edge to the Pauli operator norm `‖chshOp‖ = 2√2` (`chsh_pauli_norm`, itself
  the abstract Tsirelson ceiling), and states the whole corpus sits in
  `Set.Ioc 2 ‖chshOp‖`. No datum reaches the Tsirelson side, so that side is confirmed
  by containment only, as the file says.
- **`Validation/CosmologyGravity/GW250114MassesTest.lean`** (542 lines, 2 rows): the
  component masses 33.6 ± 1.2 and 32.2 ± 1.3 M☉ (asymmetric bars kept at the larger
  side), with the initial Schwarzschild horizon area derived from them through
  `schwarzschildHorizonArea` and an exact IAU-2015 `GM☉/c²` rational:
  `237371 < A < 237372` km² (from `Real.pi_gt_d6`/`pi_lt_d6`), inside the paper's own
  240 000 ± 24 000 band, for every mass pair in the two 1σ boxes, and below the remnant
  area's lower corner — the Hawking direction. The registrable refutation: a primary
  mass ≥ 52 M☉ would push the initial area above the measured final area. Everything is
  Schwarzschild; the Kerr factor for χ ≤ 0.26 keeps the central value inside but not the
  worst box corner, stated and not proved.
- **`Validation/ParticlePhysics/ChargeAndUnitarityTest.lean`** (910 lines, 4 rows): the
  neutron charge (−0.2 ± 0.8)×10⁻²¹ e and matter neutrality (−0.1 ± 1.1)×10⁻²¹ e against
  the derived point 0 from `electricCharge`/`hypercharge` (`neutronChargeSM = 0`,
  `hydrogenChargeSM = 0` by `norm_num` — a test of the hypercharge assignment, not of
  anomaly cancellation, as the docstrings say); the CKM first-row sum from direct
  determinations 0.9984 ± 0.0007 against the derived point 1
  (`unitary_row1_normsq_sum`) — kernel-checked as a 1σ and 2σ miss with pull exactly
  16/7, inside at 3σ, disjoint from the fit-imposed row in `CPViolationTest`, and a new
  `unitary4_row1_partial_normsq_le_one` showing the deficit has the sign a fourth
  generation permits; and N_ν with the corrected LEP luminosity 2.9963 ± 0.0074 through a
  re-instantiated `lepNeutrinoCountDischarge`. The Standard Model is not claimed refuted.
- **Repair pass 1** (13 files, no numbers changed): `top_mass_cms` re-pointed to the
  ATLAS+CMS combination PRL 132, 261902; `higgs_mass_combined` to PDG 2022 (PTEP 2022
  083C01); `bcs_gap_ratio` to Townsend & Sutton, Phys. Rev. 128, 591 (1962); the two
  Tinkham rows to the book (no DOI); `top_mass_atlas`, `string_tension`, the two Migdal
  rows, `holevo_qubit_bound`, `hom_dip_on_chip_modern`, `heisenberg_phase_scaling`, the
  BCS tin/aluminium rows and `nb_critical_temp` annotated as citation defects; five value
  defects annotated for the owner.
- **Repair pass 2** (5 gravity files, no numbers changed): every `gw250114_*` row's
  404 DOI replaced by the registered `10.1103/kw5g-d732`; the three GRB 221009A rows
  re-pointed to the LHAASO LIV paper PRL 133, 071501 where their claims live, with the
  ten-times-weaker encoded limit and the contested Carpet-2 photon annotated;
  `graviton_mass_upper_limit`, `bec_analog_hawking_agreement_ratio` and `ppn_beta`
  annotated; a label error (PRD 103, 122002 is the GWTC-2 tests-of-GR paper, not
  GWTC-3) fixed.

- **`Validation/LandauerLadderTest.lean`** (760 lines, 3 rows, all in kT ln 2 units):
  Hong 2016 nanomagnets 2.09 ± 0.50, Jun 2014 corrected asymptote 1.024 ± 0.043 (a new
  row; the old `landauer_erasure_jun` 0.99 is left for the owner), Gaudenzi 2018 Fe₈
  molecular magnets at 1 K 1.24 ± 0.35. The floor edge is derived
  (`landauer_ladder_floor_matches_derived`: for `T > 0`, `k_B T ln 2 ≤ Q ↔ 1 ≤ Q/(k_B T ln 2)`
  over the in-house `kB`), each stored ratio is kernel-checked within half an ulp of
  the paper's raw number over Mathlib's `log 2` bounds (the Jun theorem is the kernel
  form of the ledger's finding: 0.99 misses 0.71/ln 2 by 0.034), Hong's whole 1σ interval
  lies above the floor and `¬ consistentWith (Set.Iio 1)` registers as a refutation of
  sub-Landauer erasure. Jun's and Gaudenzi's intervals straddle 1, and the agent handled
  it honestly: bands `[1 − σ, 3]` with a proved characterisation (consistency with that
  band is exactly "central value ≥ 1 and upper edge ≤ 3", which the old 0.99 would fail)
  and `*_straddles_floor` theorems, rather than a fake "refutation" of a non-rival band.
  Gaudenzi's W·τ = 2.31×10⁻³⁰ J·s is checked against h/4 through the s919 identity, with
  the docstring saying this is work × relaxation time, not the Margolus–Levitin
  quantity, and that the ML axiom is not in the closure. The agent rounded Hong and
  Gaudenzi to the resolution their error bars support after the hygiene detector raised
  four high findings on the three-decimal literals; the papers' exact printed numbers
  are the literals inside the conversion theorems.

- **`Validation/ParticlePhysics/HydrogenLikeLadderTest.lean`** (989 lines, 5 rows, 38
  theorems): Grinin 2020's 1S–3S frequency and the constants-free ladder ratio
  ν(1S–3S)/ν(1S–2S), which the repo's `rydbergTransition` makes exactly 32/27
  (`ladder_ratio_1s3s_over_1s2s_matches_derived`; reduced mass and R∞ cancel), with the
  measured ratio inside 32/27·(1 ± 3×10⁻⁶) and outside 32/27·(1 ± 10⁻⁶) — the
  deviation bracketed to (1.30, 1.32)×10⁻⁶, of which α²/48 from the CODATA α accounts
  for (1.10, 1.12)×10⁻⁶ (cited, evaluated in the kernel, not derived); Berkeland 1995's
  1S Lamb shift inside the (7254, 8463) MHz residual that `hydrogen_ionization_dirac_sandwich`
  supplies, used through its conjuncts rather than its literals; muonium 1S–2S (Meyer
  2000) against the reduced-mass Bohr prediction built from `muon_mass_mev` and
  `electron_mass_mev` (2 455 505 829.5 MHz, residual +9.4×10⁻⁶, the same size as
  hydrogen's +9.3×10⁻⁶); and positronium 1³S₁–2³S₁ (Fee 1993) against (3/8)R∞c, kernel-
  refuted at the hydrogen tolerance 3×10⁻⁵ and consistent at 10⁻⁴ — the pair is the
  physics (positronium's recoil structure is absent from the Bohr formula). Five
  registrable refutations; no QED correction is derived, and the file says which numbers
  are evaluations of cited formulas.

- **Repair pass 3** (6 files, no numbers changed): `muon_amu_fnal` relabelled as the
  2023 world average it actually holds (both numbers are in PRL 131, 161802), with the
  FNAL 2025 final and WP2025 figures recorded and the file's tension theorems marked
  historical (0.6σ now); the stale "Parthey 2011" attribution of the 1S–2S datum
  replaced by Matveev 2013 in `SpectralTest` and in the docstrings of
  `Awareness/Empirical.lean` (no declaration touched); `qhe_alpha_inverse` re-pointed to
  CODATA 2018, whose value it holds, with Morel 2020's 5σ-distant value noted;
  Bezginov 2019's Lamb-shift disjointness noted on `lamb_shift_consistent_with_qed`;
  the three dimensionless-tagged constants annotated with the tag that fits
  (`-Dimension.length_` for the Rydberg constant, `Dimension.length_` for the proton
  radius, `PhysConst.G_dim` for the scaled G). Still stale, outside the agent's file
  set: `ParticleZooTest.lean` lines 324–336 (the `electron_mass_mev` header),
  `AwarenessTest.lean:254` and the bundled dashboard copies of the awareness paper
  still say Parthey 2011.

**Final build** (after the concurrent-seat restoration, with both authors' root imports
present): `lake build PhysProof.Validation.Omnibus PhysProof` — Build completed
successfully, 8832 jobs, 0 errors in 15286 declarations, local check (log
`root-build4.log` in this session's scratchpad; not a kernel replay).

**Final regeneration** (after the hydrogen-like ladder, with the scanner extended to
register theorems in nested `PhysProof.*` namespaces — the other author's new
`CosmologyGravity/HawkingRadiatedEnergy.lean` in `namespace PhysProof.Holography` is
now registered too): `validation_omnibus_conj` lists **245** consistency statements,
`refutationRegistry` **81**, `bandRegistry` **59**, over **351** benchmark rows in 83
files (**257** covered, 73.2 %; the 94 uncovered are 91 measurements with no
`TestablePrediction` instance and 3 refutation-only rows). `make omnibus-check` reads
IN SYNC and the module builds pure kernel (8491 jobs). The session added 22 benchmark
rows (329 → 351), 5 Validation files (78 → 83), 23 registered predictions (222 → 245) and
19 registered refutations (62 → 81).

## What worked / what didn't

- The owner's "single theorem" was not new mathematics but a missing registry: the
  library held 222 closed consistency theorems and 62 closed refutations that nothing
  had ever listed in one type. The generator with a sync gate is the durable part.
- A regex over theorem heads is not a parser. The first version matched `(alpha :=`
  inside the statement as the `:=` that ends it (0 theorems registered), then
  registered conjunction "bundles" (type mismatch). Capturing to the first depth-0
  `:=` and shape-checking the whole statement fixed both.
- The session overlapped with the Codex seat's close-out of session 920 in the same
  checkout (18:06–18:15 local). Its `session-loop.sh end` swept this session's
  in-progress generated files into `fff24e912`, auto-generated and committed this
  journal as a stub, reset `.session-number` to 920 and published a `session_end`
  event whose text is a template prompt. Nothing was lost — the swept files were
  complete and `fff24e912` builds — but that was luck, not design. Recorded as a
  follow-up to the open decision `s917-seat-session-numbering`
  (`JOURNAL/continuity/846af175-90dc-49bf-a520-1f0000413ce2.json`) with the
  working-tree snapshot as evidence; memory note `lifecycle_not_concurrent_safe`.

## Literature / Evidence

- Popper, *The Logic of Scientific Discovery* (1959), doi:10.4324/9780203994627 — the
  refutation registry is the modus-tollens half of the scaffold.
- `docs/AXIOM-LEDGER.md` §4 (s787) — why "theorems derived from experiment" is a
  category error and what the sound positive direction is; the omnibus follows it.
- `docs/VALIDATION-AS-PROOF.md`, `docs/WITNESS-DEPTH.md` — the declared/intended
  witness distinction the omnibus docstrings carry.
- Agent citations: see the ledgers; each row records `doi`, `resolution`,
  `resolved_title` and `evidence`.

## In plain language

The library had hundreds of receipts, each already stamped by the kernel: "this measured
number landed inside the window the theory predicted". This session did not stamp a new
receipt. It bound them into one volume with a counted cover sheet, and the count is
checked by the same stamp; a thinner volume holds the receipts that say a number landed
*outside* a rival theory's window, which is how theories are ruled out. The research
agents then read the whole library and wrote the catalogue of which receipts exist for
which claims and which are missing.

Analogy confidence: 80/100

Breaks down where: the binding also enforces completeness (the generator fails when a
stamped receipt is missing from the volume), and "stamped" means a kernel-checked
interval containment, which is narrower than what a notary certifies.

## What should happen next

Four recorded items carry the actionable work; each has a `JOURNAL/continuity/`
record with a stable id.

- `s921-axiom-matrix-phantom-edges` (decision, owner): recompute the published
  axiom-experiment coverage from the kernel closure census or retire it from the
  header until it can be. The deciding observation is the owner's approval of a change
  to how a published instrument computes.
- `s921-benchmark-value-defects` (decision, owner): fifteen rows whose value, band,
  label or dimension tag disagrees with the cited source — which are corrected (with
  the ratchet override recorded), which retired, which kept with their in-source note.
- `s921-omnibus-gate-wiring` (decision): wire `make omnibus-check` into
  `INTEGRITY_CHECKS` after a clean run at the start of a later session on a tree where
  someone else added a `Validation/` file. Three clean runs happened this session on
  the same tree, plus one deliberate drift detection; the generator's planted-fixture
  `--self-test` (mutation-controlled) could join `make test` independently.
- `s917-seat-session-numbering` (follow-up, revised): the lifecycle hazard this session
  hit from the inside — a cooperating author's close-out in the same checkout swept
  this session's files, stubbed its journal and reset the session number. The
  mechanism must cover two authors in one checkout, not only two seats.

Not recorded as decisions, because they are ordinary next work: the 29 remaining
priority-1 proposals in `META/experimental-validation-2026-10-07/queue-p1.json` (EHT
M87* 2018 ring against the √27 band, the LHAASO re-sourcing of the GRB rows, the
Kochen–Specker and Leggett–Garg windows that need a short Peres–Mermin module, the
hydrogen 2S–4P / 2S–8D / H–D rows on the existing Rydberg chain, muon g−2 2025, the
Gaudenzi W·τ datum once its uncertainty is read), and the 11 priority-1 bound
tightenings agent F derived from existing theorems (electron g−2 via
`two_loop_qed_residual_derived`, the hydrogen 1S–2S sites via
`rydbergFrequency_matches_derived`, the Lloyd ceilings via `lloydCeilingDerived`).

## Session audit

- Source inspection: the generator's scan (`--stats`), its planted-fixture
  `--self-test` (PASS; a mutant with the exact-shape anchor removed fails four checks),
  and the six research ledgers (every proposed citation resolved by the agent that
  wrote it; unresolved ones marked and never turned into a `Measurement`).
- Local check: each new or repaired module built green in its agent's worktree and
  again in this checkout after merging (CHSHCorpus/GW250114Masses/ChargeAndUnitarity
  with the five repaired gravity files: 8320 jobs; the thirteen repaired files: 8313;
  LandauerLadder: 8290; HydrogenLikeLadder: 8298); the final `Validation/Omnibus.lean`
  (245/81/59): 8491 jobs; `make omnibus-check` IN SYNC.
- Integrated build: `lake build PhysProof` on the full root import list is the last
  check before the close-out commit; its result is recorded in the capsule. Note that
  the root file in this checkout also imports the other author's uncommitted modules,
  so a green root build here says more than the committed tree alone requires.
- Kernel replay: not run by this session (the other author's close-out ran `envcheck`
  on the earlier tree; see the activity log around 18:10 local).
- Publication: `stats.omnibus` read back from `/api/intelligence` at 18:15 local
  (`registered_predictions: 222`, from the other seat's push of `fff24e912`); the final
  counts (245/81/59, 257 of 351) ship with this session's close-out sync and are read
  back there. Heartbeats 693 and 695 read back publicly (title and session matched).

- Concurrent-seat incident, second instance (recorded as a follow-up to
  `s917-seat-session-numbering`): at 18:59:16 local the cooperating author's lifecycle
  wrote an automatic stub over this authored journal, reset `.session-number` to 920
  and wrote a 329-row `data/experiment-benchmark.json`; at 19:03:42 its checkout
  restored `PhysProof.lean`, `scripts/generate-validation-omnibus.py`, `OPERATIONS.md`
  and `docs/VALIDATION-AS-PROOF.md` to HEAD, dropping this session's uncommitted edits
  (the five root imports, the generator's nested-namespace and self-test patches, two
  documentation sections); it then committed to `main` twice (b0dee7a97, a8af33b25).
  Everything was rebuilt from this session's transcript: the journal from its recorded
  Write/Edit calls, the generator by replaying its five post-commit patch scripts in
  order (self-test PASS afterwards), the documentation edits and the imports from their
  recorded diffs. `make omnibus` then reproduced exactly the pre-incident state (245 /
  81 / 59, 257 of 351, `validation_omnibus_conj` at line 1035, IN SYNC). The lesson is
  the one already in memory: in a shared checkout, commit each deliverable the moment
  it is verified; an uncommitted file has no owner.

## Sorry status changes

None. No sorry was opened or closed; the omnibus adds only closed theorems whose
bodies are existing theorems.
