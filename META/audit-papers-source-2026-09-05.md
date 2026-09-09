# Papers + Source Audit — sessions 903–905 (2026-09-01 → 2026-09-05)

**Mandate** (Mischa, 2026-09-01, ultracode): *audit and research all existing
papers and source; identify updates and improvements needed; anything to make
them more robust, precise and interesting.*

**Deliverables.** This report; `META/audit-2026-09-03/DIGEST-critical-major.md`
(657 critical and major findings, each with evidence, fix and verifier verdict);
`META/audit-2026-09-03/raw/` (findings and verdicts as JSONL, one file per
unit, plus `aggregate.md` with every finding of every severity);
reproducers `ovd-refute.lean.txt`, `spectral-domain-axiom-refute.lean.txt`,
`bisect-axioms-refute.lean.txt`;
three proposal-queue entries (`prop-2026-09-04-001` L3, `prop-2026-09-05-001` L2,
`prop-2026-09-08-001` L3) and three reproducer probes.
The audit made **no** edits to Lean, papers, dashboard or docs.

**Status: COMPLETE (2026-09-08).** All 117 units — 8 research topics, 35 paper
units, 74 source units — are found *and* adversarially verified. **2,365
findings; 1,925 confirmed, 330 partially confirmed (the defect is real, its
severity or wording corrected), 22 refuted, 87 already-handled, 1
uncheckable.** Per-unit numbers are in §3 (papers) and §4 (source). Every
finding, verdict and corrected fix is in `raw/`; every critical and major
finding with its verdict is in the digest.

---

## 0. Method

1. **Mechanical baseline** — thirteen project instruments run bare at session
   start (quote verifier, `paper-numbers.py --check`, modesty audit, citation
   lint, papers-coverage, paper-manifests, conditional-form, exfalso,
   degenerate-witness, vacuous-axioms, warrant-empty, name-existence lint,
   name-claim lint, measurement hygiene, falsifier lint, signature drift, doc
   freshness). Output in `raw/mechanical-baseline.txt`.
2. **Three checkpointed fleets**, each finder writing every finding to disk
   the moment it was evidenced, each findings file re-read by an adversarial
   verifier (reproduce / already-handled / fix-quality):
   - *field research* — 8 topics, every development web-fetched (257
     developments, 210 confirmed or partially confirmed, 1 refuted);
   - *papers* — 17 paper units × {core = fidelity + hostile referee,
     literature} + a modules/ledgers unit (742 findings);
   - *source* — 64 units covering all 421 Lean files (audit lens = statement
     integrity + axioms + docstring drift + Mathlib subsumption +
     strengthenings), an empirical lens on the Validation units, and two
     cross-cutting units (published counts, toolchain) — 1,366 findings.
3. **Orchestrator hand-verification** of every headline item (§1), by
   `lake env lean` probes, `git log -S`, crossref, and primary-source fetches.

**What went wrong, on the record.** The first two fleet launches (2026-09-01)
ran up to 48 concurrent agents and hit the account's usage window twice before
any agent returned: 6.6 M subagent tokens, zero results, nothing recoverable
from transcripts. The third design (per-unit checkpoint files, waves of three,
verifiers reading files rather than return values) survived four further
window kills with no loss. Lesson recorded in
`memory/feedback_agent_dispatch_incremental_writes.md`.

---

## 1. Headline findings — all reproduced by the orchestrator

### 1.1 Soundness: kernel-refuted or vacuous statements still live

| # | Where | What | Reproduction | Action |
|---|---|---|---|---|
| S1 | `Analysis/Distribution/OperatorValuedDistribution.lean:259` `adjointFieldMap_exists_axiom` | **FALSE**, not merely unprovable as its s197 docstring says: `False` derives from it alone (counter-model `ℓ²(ℕ)`, dense span of the basis, unbounded functional `b_m ↦ m`). 5 carriers, all in-module. Stratification labels it "Physics Standard". | `lake env lean META/audit-2026-09-03/ovd-refute.lean.txt` → `axiom_refuted : False` with axioms `[propext, Classical.choice, Quot.sound, adjointFieldMap_exists_axiom]` (4 s) | **prop-2026-09-04-001 (L3)**: land the hypothesis-form refutation, register, restate the structure with the `adjoint_vector_exists` field the docstring itself names |
| S2 | `Analysis/UnboundedOperator/SpectralTheorem.lean:844` `constructSpectralPVM_domain_scalarMeasure_axiom` (private) | Refuted **and known in-tree since s807/s808**, yet never deleted and not in `.refuted-axioms.json`. 3 carriers, all in-module, zero external consumers. Note the warrant carefully: my reproducer derives `False` from **two** axioms (this one and `spectralPVM_exists_axiom`), so it shows the pair is jointly inconsistent, not which member is false. What isolates the fault is already in the file — `domain_secondMoment_characterisation_yields_false` (:1047) quantifies the PVM assignment universally and derives `False` from the domain characterisation alone, `assert_pure_kernel`, closure `[propext, Classical.choice, Quot.sound]`. The domain axiom is false whatever the spectral PVM is; `spectralPVM_exists_axiom` is a bystander (and ZFC-independent per s805, so unrefutable here). | `#print axioms domain_secondMoment_characterisation_yields_false` → trio only; `spectral-domain-axiom-refute.lean.txt` → `False` live from the pair | **prop-2026-09-05-001 (L2)**: delete with tombstone; deletion costs nothing in the headline (all 3 carriers in-module, 2 are refutation artifacts) |
| S3 | `Foundations/ComputableAnalysis/FiniteDimSpectral.lean:804` `bisectLimit_is_eigenvalue_axiom` and `:841` `bisectNth_converges_to_ith_axiom` (both private) | **Each is FALSE on its own** — cleaner than S2: `False` derives from each axiom alone, no other project axiom in either closure. Countermodel: `A3 = !![-1,0,-2; 0,-2,0; -2,0,1]`, where `computableEigenvalues` returns −1 at index 1 while the true spectrum is {−2, ±√5}. Both s802 docstrings say the *stated reason* is gone but "what this axiom asserts may still be true … kernel-refuting it needs `computableEigenvalues` evaluated to its limit"; that evaluation is what the probe does, and the answer is false. 2 carriers each (the axiom and its public wrapper, both `done`/`axiom_discharged`). | `lake env lean META/audit-2026-09-03/bisect-axioms-refute.lean.txt` → two `False` theorems, closures `[trio, bisectLimit_is_eigenvalue_axiom]` and `[trio, bisectNth_converges_to_ith_axiom]`; countermodel lemmas pure kernel | **prop-2026-09-08-001 (L3)**: land both refutations in hypothesis form, register, restate the two wrappers as open sorrys, correct the two MathLibDebt registry entries that call them ordinary debt. **LANDED 2026-09-08 (s903).** One trap this cell did not name: the obvious restatement — lifting the parent's `hminors` guard onto the wrappers — is VACUOUS for every rational Hermitian matrix of positive dimension (the k=1 minor is `H 0 0 - t`, zero at the rational `t = H 0 0`), so a sorry under it would be a sorry under False. That is now the theorem `hminors_forall_threshold_unsatisfiable`; the wrappers instead carry `IsUnreducedTridiagonal` |
| S4 | `Foundations/ItFromBit/Interpreter.lean:459` `@[implemented_by]` on `bfRun`/`bfRunOnInput` | The compiled fast path (4096-cell, non-negative pointer) is **not extensionally equal** to the spec (`tape : Int → UInt8`): `decide +kernel` gives `some [1]`, `native_decide` gives `some [0]` on `[.moveLeft, .increment, .output]`, and `inconsistent : False` closes from the two. `native_decide` on any `bfRun*` goal is therefore unsound; three bitmap-chain lemmas still carry `native_decide` axioms. | probe `agents/U29/probe1.lean` (output above) | L2: drop `implemented_by` or make the fast interpreter spec-equal (signed tape); re-audit every `native_decide` on `bfRun*` |
| S5 | `Foundations/ItFromBit/TuringComplete.lean:4284` `multiStepSimulation`, `brainfuck_simulates_register_machine_from_zero` | Hypothesis `hWfPC : ∀ s, rmStep rm s = none → s.pc < rm.instructions.length` is **unsatisfiable for every register machine**, so the Turing-completeness headline is vacuous. | probe: `hWfPC_unsat` depends on `[propext]` only | L3: restate the well-formedness hypothesis. **CORRECTED 2026-09-08 (s903):** this cell said `pc = length`, which is REFUTED as a repair — `haltSimulation_of_halt` requires `pc < length`, so the base case becomes unprovable. The raw finding U30__audit-001 and its verifier both said `pc < length` at the FINAL state; the summary row is what drifted. **LANDED** as `hHaltPC : sₙ.pc < rm.instructions.length` + `hWfPC_unsatisfiable`. |
| S6 | `Physics/QFT/Constructive/ThermodynamicLimit.lean:139` `FiniteVolumeSchwingerFamily` | Field `volume_pos : ∀ L : ℕ, 0 < L` is false at `L = 0`, so the structure is **empty**; `thermodynamic_limit_exists` and every theorem over it is vacuous. | probe: `IsEmpty (FiniteVolumeSchwingerFamily d)`, pure kernel | L3. **CORRECTED 2026-09-08 (s903):** neither suggestion applies — there is no `volume` field to assert positivity of, and re-indexing from 1 adds nothing because the hypotheses that need `L > 0` already carry it. **LANDED** by deleting the field and adding a named inhabitation witness. Note also that the s845 witness census had ranked this structure its #1 finding since 2026-08-31 and s846 queued it for triage; the census is report-form and gates nothing |
| S7 | `Physics/QFT/Axioms/WightmanAxioms.lean:847` `schwingerDysonCondition`, consumed by the Clay capstone's `hasClassicalLimit` conjunct (`Targets/YangMillsMassGap.lean:454`) | Demands `⟨Ω, φ(Df) φ(g) Ω⟩ = −i ∫ f g` for the **Wightman** two-point function; that identity is the time-ordered Green's function's, and the Wightman function of any free field satisfies the homogeneous equation instead. The conjunct is unsatisfiable by every physical theory including the file's own free-field sanity check. | statement read; **verifier: confirmed** | L3: restate on the time-ordered / Euclidean two-point function, or drop the conjunct |
| S8 | `Physics/QFT/FreeField/ScalarField.lean:898` `freeScalarField_fieldMap_map_add_axiom` (private) | Asserted additive on **all** of Fock space for every test function; the finder argues it is false by the mechanism the sibling axiom was refuted with. 9 carriers incl. `free_scalar_has_mass_gap` (`Targets/YangMillsMassGap.lean:786`), `freeScalarField_isWightman`. | **not** kernel-checked by me; **verifier: confirmed** | L3: same road as S1 |
| S9 | the two registered refuted PVM axioms (`PVMIntegration.lean:2001`, `:5636`) | still declared; road-001 at 6/12. Not new. | `.refuted-axioms.json` | continue road-001 |

Also confirmed: `hasMassGap_exists` is degenerate (`HasMassGap` has no vacuum
conjunct, `ClampedIntegral.lean:810`); `OSTheory.hasMassGap` is satisfiable
only by theories with `S₂ ≡ 0` (`OsterwalderSchrader.lean:660`; the
`ym_os_has_mass_gap` witness is `K := fun _ => 0`);
`wightman_to_haagKastler_unconditional` is degenerately true via a constant
HK net (probe compiled, `HaagKastler.lean:882`); `LocCovQFTTheory.einsteinCausality`
is the syntactic tautology `push f₁ a₁ = push f₁ a₁` (`LCQFT.lean:327`);
`quantumDiscord ρ = 0` for every ρ (`SpectrumBroadcast.lean:302`, known in
part since s797); the Born-rule-from-envariance theorem never consumes its
envariance hypothesis (`Envariance.lean:993`).

### 1.2 Fabrication-axis defects (the s738 class, recurring)

| Paper / file | Location | Printed | True | Check |
|---|---|---|---|---|
| awareness | refs.bib `barrett2024`, §3.5 | Barrett 2024, *Neurosci. Consciousness* niae048 | DOI does not exist; the paper is Cea, Negro & Signorelli, *Front. Psychol.* 15:1485433 | crossref |
| awareness | refs.bib `andrews2021`, §3.5 | Andrews 2021, *Synthese* 199, doi 10.1007/s11229-021-03242-0 | DOI → Cato, Rémila & Solal (approval voting); real paper: *Biology & Philosophy* 36:30 | crossref |
| in-verse-elephant | Appendix C blockquote "Claude.Nature.md, Heartbeat 78" | "…a handshake across a fence…" | never existed in Claude.Nature.md, heartbeats.md or any journal; first appears in the paper's landing commit 010d34004; not in quotes.json, so the quote verifier never saw it | `git log -S` |
| compression-intelligence | §8 (:424) | "no pre-baked knowledge of linguistics" [Benedetto et al. 2002] | Grant Sanderson's narration (transcript-part2.md:25) | grep |
| yang-mills | §3 Step 2 (:514) | Lean anchor `wilsonAction_continuous` | never existed, at HEAD or at the paper's pin | grep |
| yang-mills | refs.bib `balaban_1989` / `pdg_2024` / `brydges_federbush_1976` | doi 10.1007/BF01237142 / 10.1093/ptep/ptae127 / 10.1007/BF01608967 | Benedek 1943 "classification of dermatophytes" / Morozumi & Panuluh 2024 seesaw model / crossref 404 | crossref ×3 |
| yang-mills, gup | §11 / refs | Eriksson Master Map "viXra:2602.0117v2" | vixra.org/abs/2602.0117 is an unrelated public-health paper; Eriksson's record is ai.vixra.org 2602.0117 v3 + Zenodo 10.5281/zenodo.18799942, where the author asserts a **complete** solution | fleet WebFetch |
| riemann (predraft) | refs.bib `newman_1980` / `hellinger_toeplitz_1910` | doi 10.1080/00029890.1980.11995128 / 10.1007/BF01456825 | Swart 1980 four-colour paper / Funk 1915 *Kugelfunktionen* | crossref |
| riemann (predraft) | §3, §6.3, drafts | `spectral_theorem` "discharged against the private `spectral_theorem_axiom` at line 2607" | both deleted s797 | grep, MathLibDebt.lean:1039 |
| bootstrap (predraft) | §6.3 (:691) / refs.bib `boyer_moore_1994` | `PhysProof/Validation/ThermoBitsTest.lean` / "Boyer & Moore 1994" | never existed / Kaufmann & Moore, COMPASS '96 | `git log --all`, verifier |
| SpectralMeasure.lean | REFERENCES :97 | Reed & Simon Vol. I, doi 10.6028/nbs.ir.84-3000 | NBS 1984 magnetic-fusion materials report by R. P. Reed & N. J. Simon | crossref |
| Validation/CondensedMatter/SuperconductorTest.lean | `bcs_gap_ratio` source | Townsend & Sutton 1961, doi 10.1098/rspa.1961.0189 | Kurt Mahler, "On the zeros of the derivative of a polynomial" | crossref (fleet) |
| Validation/InformationTheoryBenchmarksTest.lean | `holevo_qubit_bound` | Roccia et al., PRL 121, 020503 (2018) | DOI does not exist | crossref 404 (fleet) |
| Validation/ParticlePhysics/BellTest.lean | `giustina2015`, `shalm2015` | "S = 2.36 ± 0.10", "S = 2.37 ± 0.09" | neither paper reports a CHSH S-value | pdftotext (fleet) |
| QuantumDarwinism/Redundancy.lean, Einselection.lean | machine-enriched REFERENCES | "Zurek 2009, Nature Physics 5:181" carries arXiv 1001.2563 and a TASI hidden-valley abstract | `scripts/enrich-references.py` attached wrong records | grep |

**Tooling consequence.** `verify-paper-quotes.py` checks only manifest entries;
`lint-name-existence.py` has no allowlist for withdrawal notices or named
build targets (14 of its 51 "criticals" today are those); no instrument
checks DOIs against crossref. A DOI-resolution lint over `refs.bib` and the
Lean REFERENCES blocks would have caught eleven of the rows above.

### 1.3 The Lean does not say what the paper says it says

| Paper | Printed | Kernel | Check |
|---|---|---|---|
| awareness §5.2, §7; in-verse Agreement 1 | "K(hasGap) ≤ 95" for the 102-character program | `K_hasGap_bounded : gapDetectorLength ≤ 95`, `gapDetectorUnaryAST.length = 29` (top-level nodes; loops count once); the 102 is `gapDetectorUnaryStr.length`, not bounded | `#eval` |
| awareness Def 4.1 | `I ≤ 2π k_B R E/(ħ c ln 2)` | the entropy form carries `k_B`; the bits form does not | units |
| awareness §9 | four RevElephant closures "genuine, zero sorry, zero axiom" | `state_to_measurement_closure_via_A2_A3` is CONDITIONAL-FORM (counted done, self-annotated) | `.conditional-form-report.json` |
| in-verse §8 | `is_implies_ought_gap` "no moral-judgment output is derivable" | the Prop is a positive existential | `HonestGaps.lean:144` |
| in-verse §5 | "SU(5), Spin(10), Pati-Salam, each with its own axiom-discharged capstone" | no Pati-Salam capstone exists | grep |
| in-verse §6/§9/App. B | "the live-graph Ĥ¹ computation remains unattempted" | done s879 (`LiveImportHollow.lean`: β₁ = 0 over F₂, 3018 hollow triangles) — the falsifier's abelian shadow **fired** | file |
| proof-indigestion §11.1 | `chromatic_number_of_plane_ge_four` "proves χ(ℝ²) ≥ 4" | states only two finite Moser-spindle facts | grep |
| proof-indigestion §11.1 | optimization-constants DB "require independent validation before research use" (quoted) | phrase never existed in the repo's history | fleet git grep |
| quantum-cyclic-universe capstone | "(iv) a Boltzmann-Brain-safe period exists; every conjunct derived from the premise" | conjunct (iv) is `(10:ℝ)^10 < exp((10:ℝ)^66)`, a closed numeral | `BoltzmannBrainBound.lean:126` |
| einselection §5.1; `CollectiveComputationTest.lean` | DKF 2012 "72 ± 8% predictive accuracy vs 30 ± 13% dense shuffled null; KL 0.04 vs 0.21 (dense null)" | 72 ± 8% is the fraction of each sparse basis' groups composed of kin/policers/alpha vs 30 ± 13% under random substitution; 0.04 vs 0.21 bits compares sparse coding to the **spin-glass model** | PMC3435159 |
| yang-mills §3/§6/§8/§12 | `lattice_to_wightman_unconditional_strong` "remains open" (×4) | closed s450; the same paper's V0.2 note says so | grep |
| yang-mills §1/§8/§12 | "nine sorry-free unconditional companions"; "Fig. 1's vertices are Lean modules and edges are import statements"; "109 nodes … at HEAD" | 7 of 9 impure per census; the figure is a `.sorry-db` `blockedBy` DAG; the graph is 128 nodes today | census, generator |
| bootstrap (predraft) :128 | `#print axioms it_from_bit` = trio + 23 `native_decide` axioms (the s738 fix) | exactly the trio since s787 — the correction aged out | probe |
| bootstrap (predraft) | `it_from_bit_not_LHV_unconditional` "named-open"; `landauer_bridge` proves "computation costs energy" | proved s450; `landauer_bridge` proves `0 < landauerBound …`, positivity of a defined real | grep, `DigitalPhysicsBootstrap.lean:511` |
| gup (predraft) §3.2 | "the 16 of Spin(10) is real or pseudoreal, so its cubic Casimir vanishes" | the 16 is complex (16 ≇ 16̄, which is why it is a chiral GUT); the vanishing has a different reason | representation theory |
| gup (predraft) | SU(5) embedding "(U,V,e^{iθ}) ↦ diag(e^{−2iθ/3}U, e^{iθ}V), kernel Z₆ generated by …" | not well defined on U(1) (θ mod 6π); the stated generator is not in the kernel | python |
| riemann (predraft) §9 | "N(10¹³) ≈ 1.97 × 10¹³ (Gourdon)" | N(10¹³) = 4.31 × 10¹³; Gourdon computed the first 10¹³ zeros (height ≈ 2.4 × 10¹²) | python |
| signed-riesz | Mathlib 4.30 has `MeasureTheory.RealRMK.rieszMeasure`; Lean anchor at `SignedRiesz.lean:1207` | unknown identifier (the Real RMK file exists, the name does not); the theorem is at :1223 today, :1177 at the closing commit | probe, git show |
| validation-as-proof | "Eight node-bounds have been converted" (Conclusion); Lean4Lean "20–50 % the speed of the C++ reference" | sixty (the s738 refresh missed the Conclusion); Lean4Lean is 20–50 % **slower**, i.e. 67–83 % of reference speed | grep, arXiv |

### 1.3a Withdrawn on verification — including one of mine

Seven findings were refuted by the verifier pass. One was in §1.3 of this
report's first draft, hand-checked by me, and wrong:

- **`brain_far_below_landauer_ceiling` (common-model) — WITHDRAWN.** I read
  `(861:ℝ)/10 * 10^9 * 10 * 10^9 < 67/10 * 10^21` as carrying an extra 10⁹ in
  the neuron count, and concluded the kernel proves a factor 7.8 where the
  paper claims 10⁹–10¹⁰. It does not. The trailing `10^9` is the *headroom
  factor being proved*: the inequality says (86.1e9 neurons × 10 spikes/s) ×
  10⁹ < ceiling, i.e. ceiling / spike-rate > 10⁹ — exactly the paper's claim —
  and the residual 7.78 is the margin beyond nine orders. The verifier proved
  the two forms interderivable in Lean and found the in-repo `@experiment`
  block already recording the bound with that same 10⁹ divided out. My proposed
  fix would have entered a false "transcription error" into the record. This is
  the s738 lesson landing on the auditor: an over-correction is a defect the
  audit itself introduces.
- **`common-model-L-020`**: Table 1 has sixteen numbered assumptions, but
  Table 2 lists twenty-three; the fix would have put an error into eleven
  surfaces.
- **`validation-as-proof-L-012`**: PDG 2026 exists (that half confirmed), but
  the sentence challenged is accurate and the repo half of the evidence was
  wrong.
- Also refuted: `awareness-C-015` (the mutation labels do match the Lean),
  `compression-intelligence-L-004`, `common-model-L-021` (both
  over-corrections against sources read only in part), and
  `validation-as-proof-L-015` (the dead-link claim is false; a different real
  defect sits underneath).

Seventeen further findings were **already handled** — covered by an open
proposal, a prior audit, or a documented deliberate choice — and are reported
as such, not as new defects.

### 1.4 Priority, currency and count claims

- **"the Wightman axioms (first formalization in any proof assistant)"**
  (README:21, :422; CLAUDE.md:12; yang-mills): `xiyin137/OSreconstruction`
  (GitHub created 2026-02-13, a `WightmanQFT` structure) predates PhysProof's
  `WightmanAxioms.lean` (2026-03-12) and the claim text (2026-03-20). Qualify
  or withdraw; the same table's other "first" claims stand against physlib
  (739 files at 2026-09-01, no Wightman/OS/Fock/Landauer/Bekenstein/CHSH/Jacobson
  modules).
- **`ReflectionPositivity.lean:10`** "No proof assistant has formalized
  reflection positivity" is false: OSforGFF (Douglas et al., v3.2, Aug 2026,
  0 sorries / 0 axioms, all five OS axioms for the massive GFF in every
  d ≥ 2). The s888 PORT decision exists (`META/osforgff-audit-2026-08-26.md`)
  but the yang-mills paper (V0.2, 2026-07-26), the charter's Layer 3/4/10 text
  and README predate it. Siblings by the same group — `bochner`, `gaussian-field`,
  `hille-yosida`, `reflection-positivity`, **`lgt`** (strong-coupling mass gap
  for d ≥ 2 lattice U(n) Yang–Mills via Dobrushin: prior art for road-003's
  D1 summit), `pphi2` — are cite-and-bridge items for Layers 3/4/10/12.
- **Claimed 4-D constructions** (Faizal & Shabir, *Fortschr. Phys.* 74:e70097,
  2026; the withdrawn Jacobsen 2025 preprint) vs the yang-mills sentence "no
  piece of the existing literature comes within reach" — a "claimed
  constructions, not endorsed" paragraph is owed.
- **Data currency.** sin²θ_W 0.23129 ± 0.00004 (PDG 2024) vs PDG 2026
  0.23122 ± 0.00006 (1.75σ shift, inside the theory bound — a shift-detection
  candidate, *not* a falsifier event; the finder over-labelled it); muon g−2
  SM prediction is WP20 while WP25 (arXiv:2505.21476) retires the 5σ tension
  the file header advertises; m_b(m_b) PDG 2026 4.196 ± 0.012 sits outside the
  encoded 1σ band; Lamb shift: Bezginov 2019 (3× more precise) lies outside
  the encoded record; Higgs "ATLAS+CMS combined" cites an ATLAS-only paper;
  GWTC-5.0, GWTC-4 graviton bound, EHT 2017–2021, DESI DR2 (touches the
  constant-Λ premise of the cyclic paper and WheelerDeWitt), Carpet-3, LQC
  covariance critique — all verifier-confirmed with URLs in
  `raw/findings/pregeometry-holography-gravity.jsonl` and
  `particle-data-codata.jsonl`. **PDG 2026 exists** (IJMPA 41, 2630011) and no
  PDG-2026 Measurement is in the tree.
- **Published counts.** README:176 prints "8 raw sorry tokens" against 33 in
  source (the AUTO-STATE key reads the wrong `.sorry-db` field); **seven**
  declarations inside "genuine 557" have `sorryAx` in their kernel closure
  (`holonomy`, `holonomyGroup`, `holonomyGroup_one_mem`, `parallelTransport`,
  `parallelTransport_const_loop`, `wick_rotation_wightman_to_schwinger`,
  `massGap_equivalence` — the s837 684→682 class again; correcting it moves
  genuine 557 → 550). *A mid-audit recount of mine said ten; that used a
  substring name match and wrongly attributed three `_unconditional`
  companions' closures to their base theorems. Caught by the sibling session's
  re-query, 2026-09-07.* **Two of this
  section's findings were fixed on 2026-09-07 by a sibling session** (commits
  191ed445e, bd4c9659a, 2209178ae): the two declarations deleted in s902
  (`tendsto_product_tfc`, `integralBounded_inner_diag_eq_integral`) are no
  longer counted — the headline is now **656 = 557 genuine + 21 specified +
  78 axiom-discharged**, warrant-empty 12 — and `.sorry-db`'s per-node
  `axiom_count` now counts `private axiom`, reconciling with
  `.axiom-stratification.json` at 158. Every count printed elsewhere in this
  report as 657/79/13 is the pre-fix figure. Still open: `killingForm_negative_definite` (MatrixLieGroup) is pure-kernel but
  labelled axiom-discharged; six SO(3) theorems and eleven Hille–Yosida
  theorems are excluded as `stale`; README:154 says "Six papers are published"
  (fourteen are live); README:136 still carries the "strictly weaker than
  phenomenal consciousness" phrasing V4.0 retired; CLAUDE.md says twelve
  papers at the top and eleven at line 188; `site-registry.js` and the
  dropdown print V4.0/V1.3/V1.3/V2/V1.0 for papers served at V4.1/V1.4/V1.4/V2.1/V2.1;
  `einselection-coarse-grained` is absent from `Papers/README.md`'s
  "authoritative" ledger; modesty drift regressed 0 → 30 since s738 (26
  narrations of the deleted `spectral_theorem_axiom`); the toolchain proposal
  approved 2026-08-02 "execute in s785" is unexecuted and expired 2026-09-01;
  19 of 47 `INTEGRITY_CHECKS` cannot fail; the `barePropField` linter has
  been unable to fire since s253.

---

## 2. Field research (complete, verifier-checked)

257 developments across 8 topics, 210 confirmed or partially confirmed
(metadata corrections), 1 refuted (a 2015 preprint re-uploaded in 2025).
Full tables in `raw/aggregate.md` §"Field research". The items that change
what a paper may say are in §1.4; the rest are enhancement leads, of which
the strongest are:

- **Quantum Darwinism**: Zhu et al. (not "Touil et al.") for the
  superconducting-circuit observation, in both QD papers and both refs.bib;
  Riedel is the dropped first author of NJP 2012; nine 2025–2026 theory papers
  (redundancy bounds, SBS ⇒ Holevo, metrological objectivity, QEC/QD no-go)
  bear on the open SBS ⇒ hHolevo item.
- **Machine awareness**: the Anthropic system cards of 2026-04-07 and
  2026-09-01 document the co-author model's own self-report hedges — the
  strongest lab-side statement of `first_person_voice_tension`; Gurnee et al.
  2026 (verbalizable global-workspace representations) bears on the
  chiang-reply GWT row; Kean et al. follow-ups; CMC 2026 corpus.
- **Proof economy**: Tao's written ICM version (arXiv:2608.16753) should
  replace the slides as primary source; the Palomar registry (Tao, 2026-08-18,
  live with 30 entries — PhysProof has 0, a second falsifiable zero, and
  `MoserSpindle.lean` fits its Challenge track); First Proof batch 3 scores
  exposition separately (a scheduled external Measurement for the
  exposition-channel model); the Leiden Declaration (IMU-endorsed) vs the
  Claude co-authorship byline is a conflict to name.
- **Toolchain**: Lean v4.33.1 stable, v4.34.0-rc2; the approved move to
  v4.32.2 lands one minor behind OSforGFF and physlib; the v4.31/v4.33
  transparency changes, not renames, are the expected proof-breakers.

---

## 3. Papers — per unit

Counts are finder output; "verifier" is the adversarial pass status. The
critical and major items for every unit are in
`META/audit-2026-09-03/DIGEST-critical-major.md`; the two or three that
matter most per paper are called out here.

| unit | findings | crit / major / minor / enh | verdict conf/part/refut | already-handled | confirmed crit+major |
|---|---|---|---|---|---|
| awareness__core | 28 | 0 / 9 / 15 / 4 | 23 / 4 / 1 | 1 | 9 |
| awareness__literature | 22 | 2 / 3 / 11 / 6 | 18 / 4 / 0 | 0 | 5 |
| in-verse-elephant__core | 28 | 1 / 11 / 16 / 0 | 26 / 2 / 0 | 0 | 12 |
| in-verse-elephant__literature | 15 | 0 / 3 / 7 / 5 | 13 / 2 / 0 | 0 | 3 |
| chiang-reply__core | 17 | 0 / 4 / 12 / 1 | 15 / 2 / 0 | 0 | 4 |
| chiang-reply__literature | 14 | 0 / 3 / 8 / 3 | 11 / 3 / 0 | 0 | 3 |
| compression-intelligence__core | 20 | 0 / 4 / 13 / 3 | 17 / 3 / 0 | 0 | 4 |
| compression-intelligence__literature | 14 | 1 / 2 / 5 / 6 | 10 / 3 / 1 | 0 | 3 |
| proof-indigestion__core | 17 | 0 / 4 / 10 / 3 | 13 / 4 / 0 | 6 | 4 |
| proof-indigestion__literature | 17 | 0 / 2 / 9 / 6 | 14 / 3 / 0 | 0 | 2 |
| language-of-thought__core | 13 | 0 / 2 / 9 / 2 | 12 / 1 / 0 | 0 | 2 |
| language-of-thought__literature | 13 | 0 / 0 / 9 / 4 | 11 / 2 / 0 | 0 | 0 |
| common-model__core | 22 | 1 / 7 / 11 / 3 | 15 / 6 / 1 | 0 | 7 |
| common-model__literature | 28 | 0 / 7 / 16 / 5 | 21 / 5 / 2 | 0 | 6 |
| aware-sun__core | 26 | 0 / 3 / 20 / 3 | 23 / 3 / 0 | 0 | 3 |
| aware-sun__literature | 14 | 0 / 4 / 5 / 5 | 9 / 5 / 0 | 1 | 4 |
| objectivity-geometry__core | 11 | 0 / 0 / 9 / 2 | 11 / 0 / 0 | 0 | 0 |
| objectivity-geometry__literature | 15 | 0 / 2 / 6 / 7 | 14 / 1 / 0 | 0 | 2 |
| einselection-coarse-grained__core | 17 | 1 / 1 / 13 / 2 | 16 / 1 / 0 | 0 | 2 |
| einselection-coarse-grained__literature | 11 | 0 / 3 / 4 / 4 | 9 / 2 / 0 | 0 | 3 |
| quantum-cyclic-universe__core | 15 | 0 / 3 / 9 / 3 | 15 / 0 / 0 | 0 | 3 |
| quantum-cyclic-universe__literature | 9 | 0 / 2 / 6 / 1 | 9 / 0 / 0 | 0 | 2 |
| validation-as-proof__core | 23 | 0 / 6 / 14 / 3 | 20 / 3 / 0 | 0 | 6 |
| validation-as-proof__literature | 32 | 0 / 13 / 16 / 3 | 26 / 4 / 2 | 0 | 12 |
| yang-mills__core | 49 | 1 / 25 / 21 / 2 | 43 / 6 / 0 | 0 | 26 |
| yang-mills__literature | 21 | 3 / 6 / 8 / 4 | 20 / 1 / 0 | 0 | 9 |
| bootstrap__core | 26 | 1 / 14 / 9 / 2 | 23 / 3 / 0 | 1 | 15 |
| bootstrap__literature | 19 | 1 / 5 / 8 / 5 | 17 / 2 / 0 | 1 | 6 |
| gup__core | 35 | 1 / 16 / 17 / 1 | 29 / 6 / 0 | 3 | 17 |
| gup__literature | 28 | 2 / 13 / 12 / 1 | 23 / 5 / 0 | 0 | 15 |
| riemann__core | 33 | 4 / 16 / 12 / 1 | 30 / 3 / 0 | 3 | 20 |
| riemann__literature | 29 | 3 / 9 / 13 / 4 | 27 / 2 / 0 | 1 | 12 |
| signed-riesz__core | 19 | 0 / 8 / 11 / 0 | 17 / 2 / 0 | 0 | 8 |
| signed-riesz__literature | 13 | 0 / 5 / 6 / 2 | 9 / 4 / 0 | 0 | 5 |
| modules-and-ledgers__core | 29 | 0 / 13 / 16 / 0 | 24 / 5 / 0 | 0 | 13 |
| **total** | **742** | **10 / 165 / 336 / 231** | **633 / 102 / 7** | **17** | **252** |

**awareness (V4.1; L3-gated).** Two fabricated DOIs (§1.2); `K_hasGap_bounded`
bounds 29 top-level AST nodes, not the 102-character program, in §5.2, §7 and
Figure 4 (which still prints the "K ≤ 95 bits" invariance V4.1 retracted);
Def 4.1's Bekenstein formula carries `k_B` in the bits form; §9 calls a
conditional-form theorem genuine; the `native_decide` disclosure is stale since
s787 (kernel `decide`, `assert_pure_kernel`-guarded); Theorem 5.A's "retired via
ItFromBit glue" describes the s706 rich grade, not the s314 stub; §5.2 names a
`Foundations/Thermodynamics/` path that never existed; Figure 7 predates the
s706 rich layer; Block 2025 is a *defender*, not a critic, of the meat-machine
position; Bérut 2012 is a colloidal, not photonic, verification; the §3.5
novelty claim now has a competitor to examine (Spivack 2026, Zenodo).
Enhancement: the Anthropic system cards as the lab-side statement of the
first-person tension.

**in-verse-elephant (V1.4; L3-gated).** The Appendix C quotation (§1.2);
`is_implies_ought_gap` polarity; the Pati-Salam exhibit; "Ĥ¹ unattempted" is
false and the falsifier's abelian shadow fired (s879); Agreement 2's tracked
gap was closed for AWARENESS by `Rich.lean` (s706) three weeks before V1.4;
`spectral_gap_implies_exponential_decay` (the Anamorphosis exhibit) never uses
its mass-gap hypothesis; `closureWitness`'s Unit arms are inhabited
independently of the A_i; the two falsifier "axioms" are opaque Prop-valued
constants, not asserted propositions; Jaimungal's video is titled
*Consciousness, Irreducibility, and the Local to Global*.

**chiang-reply (V1.4).** §6 misdescribes the `_unconditional` convention
(`physproof_isAware` is genuine since s340 and its companion sorry-free since
s258); the §7 "heartbeat 85" quotation is CLAUDE.md prose; "a Word document
*provably* lacks A1" has no Lean model behind it; the typed Props of both
permanent sorrys are provable outright with inert hypotheses (probe) — the
paper should say so, as the module's CANDOR does; Kleiner 2024 is
mischaracterized; Butlin 2023 and the 2026 TiCS paper are collapsed into one
entry.

**compression-intelligence (V2.1).** The BCL quotation (§1.2); §4 still says
"all … assert_pure_kernel-guarded" where the V2.1 note promised a narrower
wording; the forced-log biconditional is stated without the `c ≤ 0` sign
condition in §10 (and the Lean proves the two directions under different
hypotheses); the abstract's "only non-tautological content" undersells that
each permanent Prop is provable with a degenerate witness (the module says so);
the forced-log result is the classical uniqueness of the logarithmic scoring
rule (McCarthy 1956, Bernardo 1979, Gneiting & Raftery 2007 §4), not "an
argument most treatments skip"; Faddeev's Math-Net.Ru URL points at a Kadets
paper.

**proof-indigestion (V1.1).** `chromatic_number_of_plane_ge_four` and
`recorded_bounds_are_not_tight` state numeral facts, not χ(ℝ²) claims; the
optimization-database quotation is fabricated (C27a is the right id, and the
entry was AI-drafted — a good reason to cite the kernel-checked version); the
stage profile "13 published papers" counts three unpublished predrafts; the
falsifier of `physproof_definitive_rate_eq_zero` is misdescribed in three
ledgers; Tao's written version, Palomar and First Proof batch 3 are owed
citations.

**language-of-thought (V1.0).** "a predicate defined three years earlier" —
AWARENESS is three months older than Kean et al.; "In June 2026 we published
… global workspaces" — s713 is 2026-07-12. Otherwise clean at the major level.

**common-model (V1.0).** (The Landauer headroom finding was refuted on
verification — §1.3a.) `hdm_retrievalTime_linear_in_fan` has one hypothesis, not the four
idealisations the abstract says it carries; the "non-commutativity is
necessary" claim generalizes a triple-product fact past Plate's HRR; the
`SemanticConvergence`/`ProofTheoreticConvergence` definitions encode
reflexivity, not cross-architecture entailment; `precisionBits_finite` is
`⟨_, rfl⟩`; Table 1 has sixteen assumptions, not twenty-three; two phantom
author names (Charles L. Jackson → Philip C. Jackson; Rebekah Young → Jeremy
T. Young); the "4.25 unassigned decades" arithmetic is not in the kernel and recomputes
to 3.24 without an unnamed gap. Three findings in this paper were refuted on
verification (§1.3a).

**aware-sun (V4.1).** `PowerBudget`/`EnergyBudget` do not make the old
comparison unstateable (rate constants are bare ℚ; probe states it); five
"quantum" fidelity labels survive in figs 9/11/12/16 despite V4.1's "all
corrected"; the README is at V3.2; "Huston & Wright 2023" survives inline
after V4.1 said it was corrected; Wright 2023 argues *against* Matrioshka
nesting; the 2.7 K sink figures omit the radiator-area caveat the Lean
anchor carries.

**objectivity-geometry (V1.1) and einselection (V1.0).** Zhu et al. and
Riedel–Zurek–Zwolak attributions (§2); the DKF benchmark mis-encodes its
source (§1.3) — this is the tree's first classical CAS benchmark and its
Measurements carry the right numbers for the wrong quantity; "Zurek 2003,
Eqs. 3.3–3.5" are the chaos-timescale equations, not einselection.
Objectivity-geometry's core lens found no major defects.

**quantum-cyclic-universe (V2.1).** Capstone conjunct (iv) (§1.3);
`dimension_determined_by_Lambda` is `rfl` of a definition presented in a
green theorem box; the coarse-graining structure lacks idempotency; CDD's
commensurability uses coprime integers and attributes the periodicity
observation to Carroll's earlier paper.

**validation-as-proof.** The s738 corrections section exists in the markdown
and not in the served HTML; "Eight node-bounds" survives in the Conclusion;
Lean4Lean speed inverted; Klein et al. quotations not in the SOSP paper;
Wheeler 1990 pagination belongs to a different volume; "Douglas, F. (n.d.)"
is a nonexistent tracking page while Douglas's actual 2026 paper
(arXiv:2607.06379) and the Bobbin group's LeanBET (arXiv:2605.16169) fill the
gaps the paper says are unfilled; PDG 2026 has landed with no gate.

**yang-mills (V0.2; 70 findings, the largest surface).** Fabricated anchor
and three bad DOIs (§1.2); four "remains open" for a theorem closed in s450;
Figure 1 misdescribed (blockedBy DAG, not import DAG; 109 → 128 nodes; the
yellow gloss stale; `mass_gap_lattice` is a tracking id, not a declaration);
"reproducible at HEAD via release-audit.py" — the script emits a blocker
list, not a verdict map, and the graph has moved; "nine sorry-free
companions" — seven impure; "fifty axioms with retirement plans" — 36 are
`*Holds.placeholder`; "each commit triggers CI" — no CI exists; Glimm–Jaffe
cited for the SSH model and for "mass gap ⇒ confinement" (neither is there,
and the latter is false in a Higgs phase); the refuted PVM axiom described as
a Layer-1 blocker; the §12 witness-depth paragraphs contradict §6; the
Eriksson record and the author's complete-solution assertion (§1.2); OSforGFF,
lgt, Faizal–Shabir and the "first Wightman" claim (§1.4). Enhancement: the
paper's Stone's-theorem uniqueness claim is correct against the pinned
Mathlib and should say so with the grep.

**bootstrap / gup / riemann (predrafts, unpublished).** Every `File.lean:NNN`
citation is stale by 5–16 lines (bootstrap ≈ 60 sites; gup all; riemann all);
`it_from_bit` axioms (§1.3); `ThermoBitsTest.lean`; `compile_eq` lives in
TuringComplete.lean; gup's Spin(10) representation-theory error and
ill-defined SU(5) embedding (§1.3); gup's blocker inventory (8 sorrys in
SymmetryBreaking.lean → 0; CouplingUnification is 25 kB with s708 theorems;
`release-audit --pillar gup` gives 1 blocker, exit 1); gup's PDG value
0.23121 matches PDG 2020, not 2024; riemann's `spectral_theorem_axiom`
narration, two bad DOIs, Nelson JMP 14:1373 (nonexistent), "Mathlib ships the
PNT in LSeries.PrimeCounting" (no such module), N(10¹³), Wightman 1959 as the
Hilbert–Pólya record (Odlyzko: first published mention is Montgomery 1973),
Platt 2010 vs Platt–Trudgian 2021, the Alpöge–Furman 2026 two-thirds result
superseding Conrey's 2/5. Riemann's `berryKeatingConjecture_unconditional` is
`Nonempty (BerryKeatingOperator H)` — the paper's own s711 HONESTY NOTE says it
is not the Berry–Keating conjecture, and the paper's step-10 prose says the
opposite.

**signed-riesz (short).** Every line number is off (1207 → 1223 today, 1177
at the closing commit); "guarded by assert_no_sorry at the closing commit" —
the guards were added two sessions later; the Mathlib name does not exist;
"Rudin 1991 Functional Analysis" survives in the served HTML after the s738
fix reached refs.bib only; 18 iterations across "fourteen" sessions (12);
Cybenko's Lemma 1 is about bounded sigmoidal functions, not ReLU; Folland's
theorem needs no metrizability.

**modules-and-ledgers.** `.papers-db` is three months behind the tree
(0/235 cache hashes match HEAD); three module pages narrate declarations that
no longer exist (`landauer_berut_sub_saturation`,
`landauer_long_chain_jun_brackets_limit_berut_undersaturates`,
`glueball_2pp_0mp_disjoint`), one calls `uv_stability` sorry-free and one
calls `strong_qd_implies_approx_sbs` a sorry-free theorem (it is an axiom);
the render-audit's four "failures" were fixed on disk in s894/s895 and the
JSON is stale; README's "Six papers"; the dropdown and `site-registry.js`
version cells.

---

## 4. Source — per unit (all 74 units, all verified)

| unit | files | findings | crit / major / minor / enh | verdict conf/part/refut | handled |
|---|---|---|---|---|---|
| U00 PhysProof (small dirs) | 1 | 12 | 0 / 1 / 6 / 5 | 11 / 0 / 1 | 1 |
| U01 Algebra/LieGroup (part 1) | 5 | 29 | 0 / 3 / 19 / 7 | 21 / 8 / 0 | 0 |
| U02 Algebra/LieGroup (part 2) | 1 | 13 | 0 / 2 / 5 / 6 | 10 / 3 / 0 | 1 |
| U03 Analysis (small dirs) | 10 | 22 | 1 / 3 / 14 / 4 | 18 / 3 / 1 | 2 |
| U04 Analysis/Hermitian | 1 | 11 | 0 / 1 / 5 / 5 | 8 / 3 / 0 | 0 |
| U05 Analysis/Measure | 2 | 15 | 0 / 0 / 9 / 6 | 13 / 2 / 0 | 1 |
| U06 Analysis/SpectralGap | 1 | 14 | 0 / 1 / 9 / 4 | 13 / 1 / 0 | 0 |
| U07 Analysis/SpectralTheory (part 1) | 4 | 11 | 0 / 1 / 5 / 5 | 10 / 1 / 0 | 0 |
| U08 Analysis/SpectralTheory (part 2) | 2 | 17 | 0 / 1 / 9 / 7 | 16 / 1 / 0 | 0 |
| U09 Analysis/UnboundedOperator (part 1) | 4 | 14 | 0 / 1 / 9 / 4 | 10 / 4 / 0 | 0 |
| U10 Analysis/UnboundedOperator (part 2) | 19 | 15 | 0 / 2 / 8 / 5 | 13 / 2 / 0 | 0 |
| U11 Analysis/UnboundedOperator (part 3) | 5 | 14 | 0 / 0 / 8 / 6 | 11 / 3 / 0 | 0 |
| U12 Analysis/UnboundedOperator (part 4) | 5 | 17 | 1 / 5 / 8 / 3 | 14 / 3 / 0 | 2 |
| U13 Analysis/UnboundedOperator (part 5) | 3 | 11 | 1 / 2 / 4 / 4 | 9 / 2 / 0 | 0 |
| U14 Analysis/UnboundedOperator (part 6) | 6 | 12 | 0 / 3 / 6 / 3 | 9 / 3 / 0 | 1 |
| U15 Axioms | 1 | 20 | 0 / 7 / 11 / 2 | 17 / 3 / 0 | 0 |
| U16 Bridge (small dirs) | 1 | 11 | 0 / 2 / 7 / 2 | 7 / 4 / 0 | 0 |
| U17 CategoryTheory (small dirs) | 1 | 10 | 0 / 2 / 6 / 2 | 8 / 2 / 0 | 1 |
| U18 Combinatorics (small dirs) | 1 | 8 | 0 / 2 / 4 / 2 | 8 / 0 / 0 | 2 |
| U19 Computable (small dirs) | 1 | 17 | 0 / 4 / 9 / 4 | 15 / 2 / 0 | 0 |
| U20 Foundations | 6 | 32 | 1 / 9 / 19 / 3 | 26 / 5 / 1 | 1 |
| U21 Foundations (small dirs) | 7 | 28 | 2 / 8 / 14 / 4 | 24 / 4 / 0 | 3 |
| U22 Foundations/Awareness | 15 | 21 | 0 / 2 / 15 / 4 | 16 / 5 / 0 | 1 |
| U23 Foundations/Cognition | 8 | 23 | 0 / 2 / 14 / 7 | 20 / 3 / 0 | 0 |
| U24 Foundations/ComputableAnalysis (part 1) | 6 | 18 | 4 / 4 / 7 / 3 | 17 / 1 / 0 | 0 |
| U25 Foundations/ComputableAnalysis (part 2) | 2 | 15 | 0 / 7 / 4 / 4 | 14 / 1 / 0 | 0 |
| U26 Foundations/ConstructorTheory | 4 | 19 | 0 / 8 / 8 / 3 | 15 / 4 / 0 | 2 |
| U27 Foundations/InformationTheory | 6 | 13 | 0 / 0 / 4 / 9 | 12 / 1 / 0 | 0 |
| U28 Foundations/InformationThermodynamics | 5 | 22 | 0 / 6 / 12 / 4 | 19 / 3 / 0 | 1 |
| U29 Foundations/ItFromBit (part 1) | 13 | 19 | 1 / 5 / 10 / 3 | 16 / 3 / 0 | 0 |
| U30 Foundations/ItFromBit (part 2) | 1 | 15 | 1 / 3 / 5 / 6 | 13 / 2 / 0 | 0 |
| U31 Foundations/Metatheory | 14 | 21 | 0 / 4 / 15 / 2 | 19 / 2 / 0 | 0 |
| U32 Foundations/Pregeometry | 12 | 25 | 2 / 4 / 13 / 6 | 21 / 3 / 1 | 1 |
| U33 Foundations/ProofEconomy | 4 | 9 | 0 / 1 / 3 / 5 | 8 / 1 / 0 | 0 |
| U34 Foundations/QuantumDarwinism | 15 | 25 | 0 / 5 / 15 / 5 | 16 / 7 / 1 | 2 |
| U35 Geometry (small dirs) | 1 | 10 | 0 / 2 / 5 / 3 | 7 / 3 / 0 | 3 |
| U36 Geometry/FiberBundle (part 1) | 11 | 22 | 0 / 7 / 12 / 3 | 17 / 5 / 0 | 1 |
| U37 Geometry/FiberBundle (part 2) | 11 | 21 | 0 / 5 / 10 / 6 | 20 / 1 / 0 | 1 |
| U38 Geometry/FiberBundle (part 3) | 8 | 14 | 1 / 4 / 6 / 3 | 11 / 2 / 1 | 3 |
| U39 Interactive (small dirs) | 1 | 15 | 0 / 5 / 8 / 2 | 12 / 1 / 2 | 2 |
| U40 Mathlib | 7 | 19 | 0 / 2 / 14 / 3 | 17 / 1 / 1 | 0 |
| U41 Physics (small dirs) | 3 | 28 | 0 / 12 / 12 / 4 | 26 / 2 / 0 | 1 |
| U42 Physics/Classical | 5 | 19 | 0 / 9 / 8 / 2 | 17 / 2 / 0 | 0 |
| U43 Physics/CondensedMatter | 6 | 20 | 0 / 7 / 10 / 3 | 18 / 2 / 0 | 0 |
| U44 Physics/Cosmology/CyclicUniverse | 8 | 22 | 0 / 6 / 11 / 5 | 18 / 3 / 1 | 5 |
| U45 Physics/GUT | 7 | 19 | 1 / 4 / 11 / 3 | 16 / 3 / 0 | 1 |
| U46 Physics/QFT/Axioms (part 1) | 8 | 26 | 0 / 6 / 15 / 5 | 22 / 3 / 1 | 3 |
| U47 Physics/QFT/Axioms (part 2) | 2 | 19 | 1 / 3 / 12 / 3 | 18 / 1 / 0 | 1 |
| U48 Physics/QFT/Constructive (part 1) | 18 | 25 | 1 / 7 / 11 / 6 | 21 / 4 / 0 | 1 |
| U49 Physics/QFT/Constructive (part 2) | 5 | 16 | 0 / 4 / 8 / 4 | 12 / 3 / 1 | 2 |
| U50 Physics/QFT/FreeField | 3 | 16 | 1 / 4 / 7 / 4 | 14 / 2 / 0 | 3 |
| U51 Physics/Quantum (part 1) | 13 | 30 | 0 / 11 / 17 / 2 | 27 / 3 / 0 | 3 |
| U52 Targets (part 1) | 11 | 53 | 0 / 15 / 31 / 7 | 46 / 7 / 0 | 6 |
| U53 Targets (part 2) | 5 | 25 | 1 / 9 / 12 / 3 | 19 / 6 / 0 | 1 |
| U54 Util (small dirs) | 5 | 14 | 0 / 3 / 10 / 1 | 12 / 2 / 0 | 1 |
| U55 Validation (part 1) | 19 | 27 | 4 / 8 / 13 / 2 | 24 / 2 / 1 | 0 |
| U55 Validation (part 1) — empirical | 19 | 13 | 0 / 6 / 5 / 2 | 11 / 2 / 0 | 0 |
| U56 Validation (part 2) | 8 | 15 | 2 / 7 / 5 / 1 | 13 / 2 / 0 | 0 |
| U56 Validation (part 2) — empirical | 8 | 13 | 0 / 3 / 8 / 2 | 8 / 5 / 0 | 3 |
| U57 Validation/CondensedMatter | 7 | 21 | 0 / 5 / 10 / 6 | 20 / 1 / 0 | 1 |
| U57 Validation/CondensedMatter — empirical | 7 | 17 | 0 / 7 / 10 / 0 | 14 / 3 / 0 | 0 |
| U58 Validation/CosmologyGravity | 10 | 14 | 0 / 4 / 6 / 4 | 14 / 0 / 0 | 0 |
| U58 Validation/CosmologyGravity — empirical | 10 | 17 | 0 / 1 / 9 / 7 | 14 / 2 / 1 | 2 |
| U59 Validation/ParticlePhysics (part 1) | 16 | 25 | 2 / 10 / 9 / 4 | 24 / 1 / 0 | 0 |
| U59 Validation/ParticlePhysics (part 1) — empirical | 16 | 16 | 0 / 7 / 8 / 1 | 15 / 1 / 0 | 0 |
| U60 Validation/ParticlePhysics (part 2) | 3 | 15 | 0 / 2 / 9 / 4 | 15 / 0 / 0 | 0 |
| U60 Validation/ParticlePhysics (part 2) — empirical | 3 | 12 | 0 / 3 / 6 / 3 | 11 / 1 / 0 | 0 |
| U61 Validation/QuantumGravity | 11 | 43 | 3 / 11 / 23 / 6 | 38 / 5 / 0 | 1 |
| U61 Validation/QuantumGravity — empirical | 11 | 13 | 1 / 5 / 6 / 1 | 9 / 4 / 0 | 5 |
| U62 Validation/QuantumInfo | 9 | 16 | 0 / 5 / 9 / 2 | 14 / 2 / 0 | 0 |
| U62 Validation/QuantumInfo — empirical | 9 | 15 | 0 / 8 / 3 / 4 | 12 / 3 / 0 | 3 |
| U63 Wheeler | 8 | 22 | 0 / 5 / 13 / 4 | 13 / 9 / 0 | 0 |
| toolchain-and-deps (cross-cutting) | — | 10 | 1 / 3 / 5 / 1 | 10 / 0 / 0 | 2 |
| published-counts (cross-cutting) | — | 11 | 0 / 5 / 5 / 1 | 9 / 2 / 0 | 1 |
| **total** | **421 files** | **1366** | **55 crit / 602 major (all findings)** | **1155 / 196 / 14** | **78** |

Per-area highlights beyond §1:

- **Algebra/LieGroup.** `lieDim` is `rfl`-equal across SU(2), SU(3), E₈, G₂
  (the name asserts a dimension the definition does not carry);
  `LieGroupRep.IsIrreducible`'s `V ≠ PUnit` guard admits the zero
  representation; `bakryEmeryStep` in the proof chain names a keyResult that
  does not exist.
- **Analysis.** `CameronMartinSpace := Set.range μ.covariance` while its own
  docstring says `Range(C^{1/2})` (Bogachev Thm 2.4.5); `OSHilbertSpace` has
  no instances (not even `AddCommGroup`); Courant–Fischer exports only "the
  min-max value is *some* eigenvalue"; `exponential_decay_implies_spectral_gap`'s
  hypothesis set became vacuous when `SpectralMeasure` gained `represents`
  (s771); the nelson analytic-vector axiom's only two carriers are provable
  without it; the PVMIntegration header narrates the s157 state; the
  RMKSpectralConstruction header narrates s739; the Hille–Yosida arc is
  recorded `stale`; BoundedTransformLift contradicts itself seven-to-one on
  whether the (refuted) domain axiom is superseded.
- **Axioms/MathLibDebt.lean.** The registry lists axioms deleted in s803 and
  s840 as outstanding, omits two live `mathlib_debt_*` axioms, never marks the
  two kernel-refuted axioms as refuted, counts 62 "outstanding items" of which
  at least 6 name no live axiom, and states the Margolus–Levitin lower bound
  against a constant rounded *up* past πħ/2 (so the saturating datum is
  excluded by the axiom).
- **Foundations.** `typeCheck_sound` is declared an axiom but is a one-line
  theorem (its hypothesis is refutable); `IsDefEq.closedN'` is stronger than
  the Lean4Lean theorem it cites and false in the intended model; the
  Lean4Lean adapter's four axioms mention no `IsDefEq`; `ProofKind` has five
  constructors while the honest-count framework has six buckets (the
  RevElephant bijection is built on the old taxonomy); the Sun.lean PLAIN gloss
  describes the opposite of its headline theorem; six sites attribute the
  1S–2S value to Parthey 2011 when Matveev 2013 is bound; the Lloyd/Tetrahedron
  "face" claim is refuted by probe; `OrthogonalizingEvolution` is uninhabitable
  anywhere in-house since s801; `quantumDiscord ≡ 0`; the SSA axiom has no
  in-house retirement plan; QD REFERENCES blocks carry wrong arXiv ids.
- **Physics/QFT and Targets.** §1.1 S5–S7 and the degenerate `OSTheory.hasMassGap`;
  `ym_wightman_from_os` (the file's "Main theorem") is conditional-form
  recorded genuine; `os_reconstruction_with_mass_gap_unconditional`'s `os` and
  `hgap` binders are decorative; `lattice_massGap_uniform` ("the KEY UNSOLVED
  PART") repackages its hypothesis; `operatorLogTransferMatrix := fun _ => 0`
  so `latticeHamiltonian ≡ 0`; the HolographicEntropy `_unconditional`
  companions are self-flagged vacuous yet counted genuine; CPT axiom A is
  provable for every qft (docstring names the witness); `landauer_bridge`
  proves positivity of a defined real; `verified_digital_physics_bootstrap`
  concludes its own hypothesis; NeuralVerification narrates a retired axiom
  and two "headline" theorems that are warrant-empty by their own docstrings.
- **Validation (empirical).** Sixteen records mis-sourced or mis-encoded:
  Giustina/Shalm S-values, Aspect DOI, `alpha_s_1tev` symmetrization, Higgs
  "combined", muon g−2 WP20, Lamb shift, m_b, Casimir agreement window, QHE
  ratio "1 ± 0", BKT temperature (a representative value labelled a
  Measurement), FQHE 1/3 (a theoretical constant labelled a Measurement),
  graphene plateaus (definitional uncertainty attributed to Novoselov's
  apparatus), Berry phase, `bcs_gap_ratio` DOI, Holevo DOI, Toyabe 28 % (an
  efficiency, not W/kT), Koski 0.30 ± 0.15 (not in the paper), Jun 2014
  (0.71 ± 0.03 kT = 1.024 ± 0.043 kT ln 2, not 0.99 ± 0.04), Micius ratio.

---

## 5. Recommendations, ranked (autonomy level per AUTONOMY.md)

**L3 — propose and wait**
1. The soundness bundle — `prop-2026-09-04-001` (S1), `prop-2026-09-08-001`
   (S3, two axioms), and S4–S8 — each with its probe, each fixed by
   *strengthening or restating*, never by weakening (Core Principle 5). Four
   project axioms are now known false: `adjointFieldMap_exists_axiom`,
   `constructSpectralPVM_domain_scalarMeasure_axiom`,
   `bisectLimit_is_eigenvalue_axiom`, `bisectNth_converges_to_ith_axiom`. Only
   the last two are single-axiom refutations; S2 is a joint inconsistency whose
   culprit an in-tree pure-kernel theorem isolates.
2. **awareness V4.2** erratum bundle (§3); **in-verse V1.5** erratum bundle
   (§3) — both L3-gated papers.
3. Lean statement fixes listed in §1.3/§4 (`CameronMartinSpace`, `HasMassGap` vacuum conjunct, `OSTheory.hasMassGap`,
   cyclic conjunct (iv), `chromatic_number_of_plane_ge_four` → a real
   χ(ℝ²) ≥ 4, `lieDim`, DKF Measurements re-described, muon g−2 WP25 twin,
   PDG-2026 shift theorems for sin²θ_W and m_b, `hWfPC`, `volume_pos`,
   `schwingerDysonCondition`).
4. Honest-count taxonomy: `integralBounded_indicatorBdd_tendsto` counted
   axiom-discharged rather than warrant-empty; seven `sorryAx`-closure
   declarations inside "genuine"; `stale`-excluded SO(3) and Hille–Yosida
   theorems; `killingForm_negative_definite` mislabel; `ProofKind` six-bucket
   upgrade.

**L2 — execute under the s837 blanket (tooling) or propose (non-gated paper content)**
5. `prop-2026-09-05-001` (S2). Drop or fix the `implemented_by` fast path (S3).
6. **yang-mills V0.3** (§3 list) and per-paper erratum passes for chiang-reply,
   compression-intelligence, proof-indigestion, common-model, aware-sun,
   objectivity-geometry, einselection, cyclic, validation-as-proof,
   signed-riesz (DIGEST for the item lists).
7. Tooling: DOI-resolution lint over refs.bib + Lean REFERENCES; quote
   verifier coverage of unregistered `<cite>` attributions; name-existence
   lint allowlist for withdrawal notices and named build targets; `.papers-db`
   regeneration (and a guard for the two known regressions); `barePropField`
   linter repair; the 19 cannot-fail integrity targets labelled as such;
   `verify-paper-quotes.py` writing META/ reports from a read-only check;
   the render-audit JSON regenerated.
8. README/CLAUDE.md/dashboard prose: "first Wightman" qualification; "Six
   papers" → fourteen; eleven → twelve; "strictly weaker" retired phrasing;
   einselection ledger row; `site-registry.js` and dropdown version cells;
   MathLibDebt registry sweep; warrant-empty 13 → 12 and the 8-token
   AUTO-STATE key.
9. Execute or re-file the expired toolchain proposal (v4.30.0-rc1 → v4.32.2,
   approved 2026-08-02).

**L1 — execute**
10. Docstring drift sweep: 26 `spectral_theorem_axiom` narrations;
    PVMIntegration/RMKSpectralConstruction/BoundedTransformLift headers;
    aware-sun README at V3.2; ~60 stale `File.lean:NNN` citations in the
    predrafts and the signed-riesz short; the Parthey → Matveev attribution;
    NeuralVerification's retired-axiom narration.
11. refs.bib metadata (Butlin split; Jackson/Young names; Faddeev URL; Zhu et
    al.; Riedel; Rudin/Folland editions; Cybenko section numbers).

---

## 6. What would make the papers more interesting (from the referee and research lenses)

- **yang-mills**: bridge theorems to OSforGFF's OS0–OS4 and to `lgt`'s
  strong-coupling gap turn Layers 4/10/12 from "new build" into "peer
  result + bridge", and the Faizal–Shabir cross-walk gives §11 a second
  external programme to audit against.
- **objectivity-geometry / einselection**: formalize SBS ⇒ hHolevo
  (Korbicz–Horodecki–Horodecki 2014) — the literature agents found nine
  2025–2026 papers that make the halved bound the live regime; encode Zhu et
  al.'s superconducting redundancy curve once its uncertainty is published.
- **proof-indigestion**: register `MoserSpindle.lean` with Palomar and add
  "0 Palomar entries" as a second falsifiable zero; ingest First Proof batch 3
  exposition scores on 2026-10-14 as the first external estimate of the
  exposition-channel cost; engage the Leiden Declaration's authorship
  recommendation.
- **awareness / chiang-reply / language-of-thought**: the two Anthropic system
  cards give the first-person-voice tension a documented lab-side counterpart
  with numbers; Gurnee et al. 2026 supplies an access-structure result for the
  GWT row.
- **common-model**: the Landauer headroom theorem, once correct, is the
  paper's most quotable number — state it as a ratio theorem (≥ 10⁹) rather
  than a bare inequality.
- **quantum-cyclic-universe**: a DESI-DR2 falsifier record (w₀wₐ at 3.1σ,
  pre-registered 5σ threshold) is the natural empirical hook the paper lacks.
- **validation-as-proof**: PDG 2026 is the pre-registered gate the paper
  promised; land one PDG-2026 Measurement per shifted record (sin²θ_W, m_b,
  muon g−2) and the paper's third architectural enhancement becomes real.

---

## 7. Not audited / limits

- **Nothing is left unverified.** All 117 units are found and verified.
  Verification rates: research 82 % confirmed / 17 % partially / 1 refuted;
  papers 85 % / 14 % / 1 %; source 85 % / 14 % / 1 %. "Partially" almost always
  means the defect is real and the severity or wording needed correcting.
  22 findings were refuted outright, one of them mine (§1.3a); 87 were already
  covered by an open proposal, a prior audit or a documented deliberate choice.
- **One finding is uncheckable** (`cannot_check`) and is marked as such in
  `raw/verdicts/`.
- What the audit did *not* do: it read the served HTML and the in-repo bundles,
  not the live site (403 to automated fetch); it sampled rather than read all
  235 per-module HTML pages; and it proposes rather than applies every fix.
- The live site returns 403 to automated fetch; deployed content was audited
  through the in-repo bundles, which the finders confirmed match `index.html`
  for every paper checked.
- `Papers/modules/` (235 pages) was sampled and hash-checked, not read.
- One artifact of the audit itself: `verify-paper-quotes.py` wrote
  `META/QUOTE-AUDIT-2026-09-01.md` and `-09-03.md` as a side effect; two
  agent-created scratch files exist under `META/audit-2026-09-03/`.

## 8. Integration

Mischa directed full integration on 2026-09-08 ("I want all findings fully
integrated into the project"), which is the AUTONOMY.md approval for the
Level-3 items — the gated papers, the Lean statement changes, and the public
counts those move. The self-contained next-session prompt, with the batch
order, the four guardrails and the per-batch protocol, is
`META/audit-2026-09-03/INTEGRATION-PROMPT.md`. Actionable total: **2,255
findings** (confirmed or partially confirmed, not already-handled) — 49
critical, 566 major, 1,049 minor, 492 enhancement, 99 informational; roughly
1,074 L1, 566 L2, 359 L3.

## 9. Files

- `META/audit-2026-09-03/DIGEST-critical-major.md` — all 397 critical/major items, one line each, with proposed fixes.
- `META/audit-2026-09-03/raw/findings/*.jsonl`, `raw/verdicts/*.jsonl` — every finding and verdict; `raw/aggregate.md` renders them all; `raw/aggregate.py` regenerates it.
- `META/audit-2026-09-03/raw/mechanical-baseline.txt` — the thirteen instruments' output on 2026-09-01.
- `META/audit-2026-09-03/ovd-refute.lean.txt`, `spectral-domain-axiom-refute.lean.txt` — reproducers for S1 and S2 (`lake env lean <file>`).
- Proposals: `prop-2026-09-04-001` (L3), `prop-2026-09-05-001` (L2).
