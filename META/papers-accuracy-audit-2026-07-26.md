# Papers Accuracy Audit — sessions 738 (2026-07-25/26)

Directed audit. User instruction: *"audit all of the papers for accuracy.
research, verify, amend."*

**Scope.** Every `Papers/` surface: 8 LIVE papers (awareness, aware-sun,
chiang-reply, compression-intelligence, in-verse-elephant,
quantum-cyclic-universe, yang-mills, validation-as-proof), 3 predraft
pillars (bootstrap, gup, riemann), `theorem-shorts/signed-riesz`, and
`Papers/README.md`. **Excluded:** `Papers/modules/` (~235 auto-generated
per-declaration renders — auditing them audits the generator, not
hand-written claims).

**Method.** (1) mechanical baselines; (2) read-only research agents, one per
paper unit, each verifying external citations via web, recomputing numbers,
and checking Lean-anchor claims against the repo; (3) **orchestrator
adjudication with independent re-verification of every load-bearing finding
before amendment**; (4) amendments + erratum entries; (5) re-run audits +
build + smoke.

**Headline.** 7 critical, 25 major, ~35 minor/nit findings. 6 published
papers amended and redeployed; the 3 predraft pillars documented for
pre-publication repair. Three agent findings were **rejected** on
re-verification (§5) — the audit auditing itself.

---

## 1. Mechanical baselines

| Check | Before | After |
|---|---|---|
| `verify-paper-quotes.py` | 6 FOUND, 0 failing, **2 flagged "stale attribution, fix pending"** | 6 FOUND, **0 stale** |
| `make modesty-audit` | **16 dead-axiom + 6 closed-sorry + 1 stale-discharge** | **0 / 0 / 0** |
| `paper-numbers.py --check` | OK | OK |
| `lake build` | green | green (8644 jobs, 0 errors, linters clean) |
| `tests/dashboard-smoke.js` | — | all hard assertions pass (1 pre-existing soft warning) |

The quote flag had a root cause worth recording: awareness's printed
heartbeat attributions were **already fixed** in V4.0, but `quotes.json`'s
`claimed_source` / `paper_attribution_stale` fields lagged — so every run
since V4.0 re-reported a fix that had already happened. The manifest was the
stale artifact, not the paper.

---

## 2. Critical findings

**SUN-C1 — a cited theorem that does not exist** (aware-sun, live in the
deployed bundle). Appendix B listed
`sun_restEnergy_suffices_wholeEarth_quantum` as *genuine*. No such
declaration exists in the repo; the real one is
`..._abInitio` (`GapSimulation` → `GaiaSimulation.lean:353`). Verified by
grep over all `*.lean`. → corrected.

**SUN-C2 — a figure still displaying the physics error its own paper
retracted.** V4.0 was a *public erratum* withdrawing the claim that the
~10³² Lloyd-vs-radiated gap was reversibility headroom. But
`fig17-three-budgets.svg` was never redrawn: it still read
`≥ 10³⁰× reversible headroom` with bars `10⁴⁹ (irrev.)` / `10⁸¹ (rev.)`,
contradicting the corrected caption printed directly beneath it.
Independently recomputed: the gap is 7.353×10³¹ = (4.671×10²⁰ s stock/flow)
× (1.574×10¹¹ reversibility) — reversibility the **smaller** factor, exactly
as the V4.0 prose says. → figure relabelled; alt text fixed.

**SUN-C3 — a bound generalized past what the Lean proves.** The
`< 10⁻⁸ M☉` material claim was asserted for "both needs" (swarm +
computronium). `material_program_is_planetary`'s third conjunct is
`10^8 * computroniumMass_kg … < solarMass_kg` — **computronium alone** (read
directly). Swarm 2.812×10²³ kg + computronium 2.396×10²¹ = 1.43×10⁻⁷ M☉,
14× above the claimed bound. → claim rescoped in text, table, and label.

**RH-01 — a citation carrying a different paper's DOI** (riemann predraft,
propagated into the Lean source). `berry_keating_1999a` gave *Nonlinearity*
12(2) 295–301, doi `10.1088/0951-7715/12/2/009`. I fetched that DOI: it
resolves to **L. Kaplan, "Scars in quantum chaotic wavefunctions"**,
*Nonlinearity* 12(2) R1 (1999) — a different paper by a different author.
"H = xp and the Riemann zeros" is a **book chapter** (NATO ASI Series B 370,
pp. 355–367). This is precisely the wrong-title-match graft the repo's own
Next-Priority-1 enricher guard exists to prevent. The bad journal/pages had
propagated into **4 Lean docstrings** in `Targets/RiemannHypothesis.lean`
plus the draft and index.html. → entry rebuilt as `@incollection` with a
correction note; all 4 Lean docstrings and both paper surfaces fixed.

---

## 3. Major findings (published papers — all amended)

### Fabricated / misattributed sources

- **validation-as-proof — a reference to a journal that does not exist.**
  "Singh, S., et al. (2025). *Gaming the system: Goodhart's law exemplified
  in AI leaderboard controversy.* AI Evaluation Studies." Verified: that
  **title** is a Collinear AI *blog post* (Jambholkar, Rajani & Bakshi,
  2025-05-15); the **27-private-Llama-4-variants** finding it is cited for is
  Singh et al., *The Leaderboard Illusion* (arXiv:2504.20879); no journal
  "AI Evaluation Studies" is findable. Two real sources conflated into one
  unreal one. → cites the arXiv paper the claim comes from.
- **aware-sun — a fabricated co-author.** "Huston, M. J., & Wright, J. T.
  (2023)" for arXiv:2309.06564; verified via arXiv that **Wright is the sole
  author**. → corrected with full title, ApJ 956(1):34, DOI.
- **aware-sun — a dangling citation anchor.** `#ref-dyson` had no reference
  entry at all, while Appendix E claimed Dyson 1960 as a V4.0 source upgrade.
  → entry added (*Science* 131(3414):1667–1668).
- **awareness / in-verse / chiang-reply — a wrong title live in three
  papers.** `carneiro2024` read "Lean4Lean: a formal verification of the Lean
  4 kernel"; arXiv:2403.14064 is "**Lean4Lean: Verifying a Typechecker for
  Lean, in Lean**". → corrected in 6 files.

### Numbers matching no source

- **in-verse — an "electron g−2" passage with muon-scale numbers.** The paper
  answered its own A4 example with "(11659 209.1 ± 0.6)×10⁻¹⁰ … the PDG 2024
  measurement 11659 208.8 ± 0.6", claiming 0.5σ. From
  `data/experiment-benchmark.json`: the electron anomaly is
  11 596 521.8059×10⁻¹⁰ (Fan et al., PRL 130, 071801), the muon
  11 659 205.9×10⁻¹⁰ (Fermilab, PRL 131, 161802). The printed values match
  **neither**, and the PDG-2024 attribution matches nothing in the benchmark
  live or at the pinned commit. → replaced with the real entries; the
  fabricated σ dropped.
- **aware-sun — the whole-Earth atom equation.** Printed
  `5.97×10²⁴/(40 × 1.66×10⁻²⁷)` evaluates to **8.99×10⁴⁹**, not the stated
  1.3×10⁵⁰. The *result* is right, the *assumption* wrong: bulk-Earth
  number-average is ≈27 u, which reproduces 1.33×10⁵⁰. The Lean literal was
  always correct. → assumption fixed in body + Appendix A.
- **aware-sun — Jia et al. 2020 mischaracterized as ab-initio DFT.** It is
  **DeePMD**, a neural-network surrogate trained on DFT data. True Kohn–Sham
  DFT is ~10¹⁵ ops/atom/step, which would shrink the whole-Earth Lloyd margin
  from ~10⁹ to ~3. The verdict's **sign** survives, the **margin** does not.
  → fidelity caveat added rather than keeping the favourable number silently.

### Stale descriptions of the project's own Lean

- **in-verse — the five-axiom sheaf skeleton, stale in 4 zones × 2
  surfaces.** Both surfaces described `SheafOfSorries.lean` as five
  level-4 axioms whose promotion was *"deferred until Mathlib's
  Alexandrov-sheaf infrastructure stabilizes."* Sessions 711–713 took that
  path **in-house**: the three cohomological schemas are definitional `Prop`s
  over the new `CategoryTheory/CechSetCohomology.lean` (zero axioms, zero
  sorrys), and all three companions are **proved** (H⁰ universal + Ĥ¹
  hollow-triangle, s711; Ĥ² hollow-tetrahedron, s713). Only the two
  falsifier axioms remain, deliberately unproved. → 8 zones rewritten; the
  same stale passage in **CLAUDE.md** corrected.
- **in-verse — `predicate_extension_gap` described by its retired
  statement** (the pre-s646 typing the project's own audit found provable in
  the direction that *refutes* the Williamson reading). → gloss corrected.
- **chiang-reply — the s646 degenerate-witness CANDOR missing from the
  prose.** `ChiangTest.lean` discloses that both permanent sorrys' literal
  Props close with degenerate witnesses; the paper, revised *after* that
  audit, still said "not vacuous … the scanners pass it" without noting those
  scanners are **syntactic**. The module says the admission lives "in the
  docstrings *and the paper prose*" — it did not. → disclosed on both
  surfaces.

### Characterization errors in external work (validation-as-proof unless noted)

- **MMLU "frontier models exceed 99% in 2026"** — leaderboards top out in the
  low 90s. → "cluster in the low 90s (saturated, not solved)".
- **Schaeffer 2023 cited as measurement** — the arXiv comments field says
  "**3 pages, satire**"; the model ("phi-CTNL" = *fictional*) and results are
  invented. → recast as making the point by construction.
- **Phi-4's 82-point gap** presented as demonstrating contamination; the
  Phi-4 report attributes it to deliberate post-training hallucination
  mitigation. → stated as suggestive, with the source's own explanation.
- **NSF FMitF** $7.5M→**$10.5M**; the 2024 revision widened field areas
  *within CISE*, not beyond CS. **ARIA** davidad → founding PD (Technical
  Advisor since April 2026; Nora Ammann now PD). **NUREG/CR-6698** USL is
  `1 − K_L − Δ_SM − Δ_AOA`; 5–10% extrapolation requires an *added
  subcritical margin*, not revalidation; two authors (Dean **& Tayloe**).
  **Sandia** finding is scarcity of *published* implementations. **Mathlib**
  counts given with access date. **Wheeler PhilArchive stats** time-bounded
  to their January 2026 snapshot (unverifiable — PhilArchive blocks fetch).
- **compression-intelligence — the BCL 2002 corpus is not Indo-European.**
  It is 52 UDHR translations spanning "essentially all the main linguistic
  groups of the Euro-Asiatic continent (Romance, Celtic, Germanic,
  Ugro-Finnic, Slavic, Baltic, Altaic)" plus Maltese (Afro-Asiatic) and
  Basque (non-IE isolate), whose correct separation is *part of the result*.
- **quantum-cyclic-universe — a claim attributed to Carroll et al. that they
  deny.** The paper said real amplitudes *and* real-entry projectors are
  something "the paper notes one may always choose". Fetched from
  arXiv:2605.30405v1: *"We can choose the α_k's to be real … **but that will
  generally introduce phases into the matrix elements M^(a)_{kk'}**."* The
  Lean was always honest (`SQB_even` takes both hypotheses). → corrected.

---

## 4. Predraft pillars — documented, NOT amended (unpublished)

Beyond RH-01 (§2) and the two items I fixed because they live in the Lean or
the always-loaded docs, these await pre-publication repair:

- **BS-01 [major] bootstrap discloses a transitive `sorryAx` that no longer
  exists.** The paper (12 files + 22 index.html hits) says
  `#print axioms it_from_bit` returns the standard trio "plus one transitive
  `sorryAx`", and cites a *commented-out* guard at `GapCorrectness.lean:657`
  as evidence. I verified at HEAD: **11 `assert_no_sorry` guards active at
  648–658, zero commented**, and `.kernel-sorry-db` has no `it_from_bit`
  entry. The 2026-06 audit re-enabled them after the Lean v4.29.0-rc6
  regression that justified skipping them was resolved. The paper's
  *argument* survives (`native_decide` is used across 12 of 14 modules, so
  the compiler-trust boundary is real) but the axiom's **name** is wrong —
  the residue is `Lean.ofReduceBool`, not `sorryAx`. **Blocking
  pre-publication step: actually run `#print axioms it_from_bit` and use the
  observed output** (I did not infer-and-edit 34 sites on an unrun command).
- **GP-01 [major, FIXED in the Lean] a false inequality.** The paper and the
  upstream docstring said `alpha_s_mz_tev_disjoint` proves "the M_Z upper edge
  of 0.1189 sits below the 1 TeV lower edge of 0.0829" — asserting
  0.1189 < 0.0829. `disjointFrom_of_upper_lt_lower m₁ m₂` needs m₁'s upper
  below m₂'s lower, and the theorem is `alpha_s_1tev.disjointFrom alpha_s_mz`,
  so what is discharged is 1 TeV upper 0.0923 < M_Z lower 0.1171 (gap
  0.0248). → **the Lean docstring is corrected**; the paper text still needs
  the same fix.
- **GP-02 [major] axiom count and strata wrong.** "11 axioms = 7 L3
  mathlib-debt + 4 L4" is really **12 = 1 L2 + 6 L3 + 5 L4** per
  `.axiom-stratification.json` (the artifact the paper's own verification
  column cites): the missing one is
  `Spin10SpinorAnomalyFreeHolds.placeholder`, and L2 = Mathlib Debt while
  L3 = Physics Standard (the paper conflates them).
- **GP-03 [major]** `constructive_yang_mills_existence_axiom` is declared at
  `Targets/YangMillsMassGap.lean:378`, not in `MathLibDebt.lean` (which holds
  exactly one live axiom); it appears there only as a registry string.
- **RH-02 / BS-05 / GP-05 [major, cross-cutting] systematic Lean
  line-reference drift**, +6 to +251 lines, across all three papers (their
  content dates to session 447; HEAD is 738). Recommended structural fix:
  cite declaration names plus a pinned SHA rather than raw line numbers, or
  add a pre-publication script that re-resolves every `*.lean:NNN`.
- Plus BS-02 (ACL2 attributed to Boyer & Moore; it is **Kaufmann & Moore
  1996**), BS-03 (Wheeler 1990 publisher is Addison-Wesley, not Westview),
  BS-04 (the "seven modules / ~15,000 lines" pairing is true on neither
  reading — 7 modules ≈ 7,400 lines, 14 ≈ 12,465), RH-03, RH-04
  (Hilbert–Pólya "1914" has no publication behind it), GP-04, GP-06..GP-08.

**A finding about our own always-loaded docs:** the agent brief I wrote
described `gup/` as *"Generalized Uncertainty Principle and the Mass Gap"*
and `riemann/`'s two tracks as *"random-matrix and Selberg-zeta"*, because
that is what `Papers/README.md` said. Both are wrong: `gup/` is **"Grand
Unified Proof: the Dependency Graph"** (SU(5)/Spin(10)/Pati-Salam — the
directory name is historical), and the two tracks are **Mathlib-upstream vs
in-house**. `docs/STRATEGY.md` had it right ("Pillar 2: Grand Unified
Proof"). → both README descriptions corrected. A stale ledger propagated a
wrong premise into this very audit; that is the argument for the ledger being
load-bearing.

---

## 5. Findings I REJECTED on re-verification

Recorded because an audit that only confirms its agents is not an audit.

1. **aware-sun asteroid-belt "over-correction".** An agent reported the
   paper's withdrawal ground — "the belt-mass literature ranges ~2.4–3.2×10²¹
   kg and straddles our figure" — as wrong, since Pitjeva & Pitjev 2018 give
   one tight value (2.394×10²¹) essentially identical to ours, and proposed
   replacing the hedge with a sharper coincidence claim. I searched before
   narrowing a hedge: the range is **real** (Dawn ~2.1, P&P 2.39, others
   2.8–3.2, Krasinsky 3.6 ×10²¹). The hedge is correct and the withdrawal
   stands on its stated ground. The **actual** defect is narrower — the
   *range* was attributed to a single-value paper. → fixed as an attribution
   correction; my own premature edit reverted.
2. **validation-as-proof "FoMR is a hallucinated NSF program".** Reading the
   sentence: the paper *already says* «the query's reference to "NSF FoMR"
   appears to be a misremembering: no NSF solicitation by that exact name
   exists». It was being correct about a nonexistent program. → no change.
3. **Wheeler 1990 "year/venue mismatch"** (validation-as-proof) — the entry
   correctly cites the Zurek volume with page numbers, so the PhilArchive
   record's 1989 dating is not a defect. → no change.

---

## 6. Independent arithmetic scorecard (orchestrator, python3, primary constants)

aware-sun, from IAU nominal / CODATA:

| Quantity | Paper | Recomputed | Verdict |
|---|---|---|---|
| Stock/flow M☉c²/L☉ | ~4.7e20 s | 4.670e20 | ✓ |
| Landauer @ CMB / photosphere | ~1e49 / ~1e45 | 1.468e49 / 6.930e45 | ✓ |
| Sink-rate ratio | ≈2118 | 2118.2 | ✓ |
| Lloyd 2E/πℏ | ~1e81 | 1.079e81 | ✓ |
| Bekenstein 2πER/(ℏc ln2) | ~3.6e82 bits | 3.566e82 | ✓ |
| V4 gap factorization | (4.7e20)×(1.6e11) | 7.351e31 | ✓ |
| Earth atoms @ 40 u | 1.3e50 | **8.99e49** | ✗ → 27 u |

cyclic-universe: T_dS = ħH₀/2π = **2.29e-34 eV**, not ~1e-33 (4.4×
overstated). S_dS − S_universe = 122.41 − 104.49 = **17.92 orders** — the
18-OOM gap belongs to the *entropy*, not to D ∼ e^{S_dS}. T_* = 2π/ω_* =
**1.31e11 yr**, not 1e10 (the 2π was dropped).

compression: the §4 strict gap is **(log4−log3)/2 = 0.1438**, not 0.2877.

---

## 7. Amendments applied

**Published papers**, each with an erratum entry (the paper's own changelog
is the canonical mechanism for correcting a published paper): aware-sun
**V4.0→V4.1**, in-verse-elephant **V1.3→V1.4** (both surfaces), chiang-reply
**V1.3→V1.4** (both surfaces), compression-intelligence **V2.0→V2.1** (both
surfaces), quantum-cyclic-universe **V2→V2.1** (new Revision-history section
— it had none), validation-as-proof (Corrections section). Figures redrawn:
aware-sun fig16 + fig17, cyclic fig4 (an `e^(10⁶)` glyph for `e^(10⁶⁶)`).
All 6 rebundled into `dashboard/src/assets/*-paper.js` and verified clean of
every corrected string.

**Papers/README.md** — ledger rebuilt: the **aware-sun paper was missing
entirely**; six versions stale; anchor file counts recounted (Awareness
7→14, InformationTheory 3→5, Metatheory 4→10 present); modules ~184→**235**;
header arithmetic "five standalone"→"six"; yang-mills corrected to the
**V0.1 / 2026-05-11** the paper itself prints; gup and riemann descriptions
corrected (§4).

**Lean docstrings** — 13 spots across 7 files that narrated since-closed work
as open or carried a wrong citation: `hilbertSchmidt_isCompact` (s649),
`logSobolev_implies_spectral_gap` (s649, ×5), FockSpace CCR (s653),
SheafOfSorries H2 (s713, ×3), Explore.lean frontier count, the retired
"strictly weaker" ordering in `AwarenessRevElephantBridge.lean`,
`stuck`→`permanent` in `CompressionIntelligence.lean`, a `Coarsegraining`
docstring claiming an idempotency field the structure lacks, the 4
Berry–Keating citations (RH-01), and the GP-01 false inequality.

**Infrastructure** — `.modesty-allowlist.json` +6 verified false positives
with reasons (one where the glossary's claim is *true* and the detector
resolves a cross-file mention against the wrong file); `quotes.json` synced.

---

## 8. Not audited (honest gaps)

- **awareness** (V4.0) — the deep Lean-vs-English fidelity pass, the
  nine-entry PDG/CODATA benchmark, and residual retired-ordering language.
  Three runs died on credit/session limits; a fourth was relaunched at the
  time of writing. A partial signal from a dead run — "one wrong-paper
  attribution and a 4.4σ staleness" in the benchmark area — was **not
  substantiated** and is recorded only as a lead, not a finding.
- **yang-mills** (V0.1) — the V0.2 staleness refresh list, ~38 bib entries,
  the Clay/Wightman/OS characterizations. Two known-stale items remain
  allowlisted with documented reasons.
- **validation-as-proof internals** — printed repo counts ("224 benchmarks",
  "21 bounds", the 54/26/21% partition) and md↔html drift. Only its external
  citations are done.
- **theorem-shorts/signed-riesz** — unaudited.

**Deploy-drift verification** against the live URLs could not be completed:
`physproof.thisness.us` returns 403 to automated fetch from this
environment. The published state was verified instead against the in-repo
`dashboard/src/assets/*-paper.js` bundles, which **are** the deployed
content — all three aware-sun criticals were confirmed live there, and all
are clean after rebundling.

---

## 9. Second wave (agents that reported after the first commit)

### awareness (V4.0) — 1 critical, 6 major

**AW-01 [CRITICAL] the A1 claim describes a theorem the Lean does not
state.** §5.2 says `K_hasGap_bounded` "asserts K(hasGap) ≤ 95, where K is
prefix-free Kolmogorov complexity with respect to a universal interpreter …
proved by explicit construction." Verified in
`AlgorithmicInfo/KolmogorovComplexity.lean`: the statement is
`theorem K_hasGap_bounded : gapDetectorLength ≤ 95 := by native_decide`,
i.e. a **bare AST-length bound** on an exhibited literal. `K` never appears
in the type; there is no prefix-free condition; and the file's only
`UniversalInterpreter` instance (`bfInterpreter`) has body
`eval := fun p => none  -- conservative: return none for all inputs`,
self-labelled "a placeholder … not truly universal". The "decides gap-hood"
content is a *different* theorem in a *different* file
(`gapDetectorUnary_correct`). Also `native_decide`, so compiler-trust rather
than kernel reduction. **Not yet amended** — this needs the paper's §5.2
rewritten around what is actually proved (an exhibited-program length bound,
which is still the substance of A1) and is the top follow-up.

**AW-02..AW-07 [MAJOR], not yet amended except AW-04/AW-05:** the abstract
credits the in-Lean surjective classifier with auditing "PhysProof's 818
pinned declarations" when `bfClassify` classifies five toy Brainfuck words
and the 818 audit is the Python pipeline the paper itself names as a
permanent extra-Lean boundary (it also lists six buckets under
"five-bucket", mixing two taxonomies); the rich capstone's `native_decide`
posture is disclosed in `Rich.lean` but nowhere in either paper surface
(zero hits for `native_decide`/`ofReduceBool`), while the paper advertises
kernel purity elsewhere; the hydrogen 1S-2S value is **Matveev 2013**
(2 466 061 413 187 018(11) Hz, verified) filed under a **Parthey 2011**
citation (whose value is …035(10), 1.55σ away); and `proton_mass_mev` is a
self-labelled CODATA-**2018** value sitting **4.4σ** from the CODATA 2022 the
paper names as its source (938.272 088 16 vs 938.272 089 43(29), verified at
NIST) — no theorem breaks, since the window is [900, 980] MeV, but the
provenance label and σ-scale claim are falsified. *This substantiates the
"4.4σ staleness" lead that the first aborted run died holding.*

**AW-04 / AW-05 [MAJOR, FIXED]:** two retired claims still live in
`index.html` only. §9 said AWARENESS "contains phenomenal consciousness as a
proper subset" — half (i) of the ordering V4.0 retired as unavailable and
operationally false. And §5.2's "the map … *is* the territory" flourish
survived, though V2's own changelog records softening exactly that phrase
(the softening was applied to the preceding paragraph, which main.tex has,
and missed the following one, which main.tex does not). → both corrected.

### validation-as-proof internals — 2 high, 4 medium (all FIXED)

The paper claimed **"eight node-bounds"** carry a `*_matches_derived`
cross-reference; the live count via the dashboard chip's own regex is **60**
(verified: 60 matching theorem declarations under `PhysProof/Validation/`).
A 7.5× understatement, all of it real work landed since the snapshot. Its
adversarial-recon exclusion list also named three bounds as *not yet* derived
that now carry derived bands (Rydberg, optimal-cloning 5/6, Tsirelson). Plus
drifted counts: 224→**227** experiments, 166→**163** axioms, 42.2%→**42.9%**
coverage. "65 Validation files" and "seven domains" verified **exactly
right**. The `~15–20% / 6–8%` headline AIAA-validation figure is now an
understatement (≈26.4% × 42.9% ≈ 11%) and still needs a recompute — the
paper under-claims itself, which is the honest direction, but the number is
wrong. Confirmed with no finding: the commit-time no-widening hook is real in
both halves (`.git/hooks/pre-commit` + `INTEGRITY_CHECKS` membership), the
54/26/21% partition is exact against the roadmap, the mutation layer matches,
the Triangle narrative and its verbatim s271 journal quote check out, md↔html
drift is nil, and the overclaim sweep is clean.

### signed-riesz — critical check PASSED; 2 high (FIXED)

**The theorem does not overstate its Lean anchor** — the `∃!`, every
hypothesis (including the load-bearing `PseudoMetrizableSpace`), and the
Jordan-part form all match term for term; sorry-free and classifier-`genuine`
confirmed with two `assert_no_sorry` guards. But: the citation line was
**1178** where `signed_riesz_representation` is declared at **1207** (7
sites) — in a paper whose stated purpose is citation-stable extraction, the
citation missed the theorem. And `rudin_1991` was *Functional Analysis* (2nd
ed., 1991) while its own note described §6/§6.19 on signed measures and
Riesz–Markov–Kakutani — that is *Real and Complex Analysis* (3rd ed., 1987);
metadata and note described two different books, cited 4×. Also the arc
self-description: "eighteen-**session**" and "fourteen calendar sessions" for
what was **18 iterations (7–24) across 12 sessions** (408–419). → all fixed;
one `hahn_1921` entry left flagged as needs-confirmation (search budget
exhausted).

### Papers/README.md — my own second-pass defects (FIXED)

The rebuild in §7 fixed eight of nine ledger defects but **introduced one**:
the compression bullet read "V2.1" in its header and "LIVE · **V1.4**" in its
status — chiang's version, copy-pasted. Also left stale: the claim-sort
(8→**17** claims since V2.0, and a fourth anchor module `LossUniqueness.lean`
unnamed), `aware-sun` missing from the HTML-first list in both places
(three HTML-first papers, not two), theorem-shorts described as "growing ·
regenerated session-by-session" when exactly one short exists and nothing
regenerates it, three conflicting dates for validation-as-proof, yang-mills
296→**297 KB**, and the `/cyclic-universe` slug never given. → all corrected
in a second pass.

## 10. Deploy note

`make deploy` ran and **the amended papers are live** — verified by fetching
the deployed pages: aware-sun prints Version 4.1 with 4 `abInitio` hits and
no live retired claim (its one "reversible headroom" hit is my erratum
*quoting* the retired wording); in-verse prints Version 1.4 with the bad g−2
numbers gone; all eight paper routes return HTTP 200.

The deploy's post-verification nonetheless **failed**, on
`/api/session/738 → 404`. That is not a broken site: it was the verifier
correctly observing that the current session had no journal yet, because I
deployed before writing it. Root cause was ordering, not breakage. A
separate `HTTP 413 "Request too large"` on one sync layer is the known
payload-cap issue (see `memory/project_dashboard_payload_cap.md`) and is
unrelated to this audit.



---

## 11. Yang-Mills (V0.1, pin `9a75b26f6`) — 3 criticals, all fixed

The audit's most severe unit. Its *machine-checked* discipline is excellent —
at the pin commit essentially every number, line, status and tag verifies,
and Figure 1 reproduces node-for-node (109 = 97 green + 10 yellow + 1 orange
+ 1 red, recomputed from the generating script's own logic). The failures are
concentrated in **prose the drafting agents wrote about the repo and the
literature**.

**YM-01 [CRITICAL] 23 fabricated axiom names in a file that has never
existed.** The §7 table's last 23 rows named a `Wilson*` / `Schwinger*` /
`ContinuumLimit*` / `OSReconstruction*` placeholder family attributed to
`PhysProof/Foundations/Pregeometry/RPI.lean`. I verified independently:
`git log --all -- '*RPI.lean'` is **empty** — the file has never existed at
any commit — and each of the 23 names appears in exactly three places
(`drafts/07-axioms.tex`, `index.html`, and the deployed bundle) and in **no
Lean file at any commit**. This was false at publication, not stale. → all 23
rows **excised from both surfaces** and replaced with an unconditional
withdrawal note. I deliberately did **not** substitute the replacement list
an agent proposed: enumerating the genuine in-scope remainder is a V0.2 job
to be done from `.axiom-stratification.json`, not from a list I have not
verified myself.

**YM-02 [CRITICAL] a fabricated quotation, chronologically impossible.** §6.2
presented as a direct quote: *"Streater and Wightman write that reflection
positivity is «the magic that turns Euclidean field theory into a quantum
field theory» [Streater & Wightman 1964, §2.4]."* Reflection positivity was
introduced by **Osterwalder & Schrader in 1973** — nine years after that
book. The attribution cannot be true. → quotation withdrawn, replaced with an
unquoted statement correctly sourced to OS 1973, with the withdrawal named
in place.

**YM-03 [CRITICAL] Magnen–Rivasseau–Sénéor 1993 wrong on both load-bearing
attributes.** The paper credited them with "a substantive mass-gap result" in
(2+1) dimensions. Their 1993 work (CMP 155, 325–384) constructs
**four**-dimensional SU(2) Yang-Mills with a fixed **infrared** cutoff and
proves non-perturbative Slavnov identities — **no mass gap, and not 2+1
dimensions**. → corrected in place with the withdrawal named.

**Also fixed:** three cited Lean identifiers that do not exist
(`plaquetteVariable_gauge_invariant` → `wilsonAction_gauge_invariant`;
`lattice_yang_mills_existence_unconditional` →
`lattice_to_wightman_unconditional`), "Stein's theorem" where the argument is
Stone's, and "33 % — 33 of the 123 axioms" (33/123 = 26.8 %; a reported 33 %
implies a numerator near 41).

**Documented for V0.2, not amended:** the §7 scope mismatch (only 13 of the 51
named axioms are in `scope_paths`; 15 are real axioms outside it, one of them
the Riemann pillar's); Balaban's 1984–1989 programme cited three times to
Glimm & Jaffe's 1987 textbook while a correct `balaban_1989` entry sits
uncited (20 of 38 references are orphans, with `glimm_jaffe_1987` absorbing
23 citations as a citation sink); Figure 1's yellow-node legend contradicting
§5 and the generating script (all 10 yellow nodes are `status=done` —
"axiom-discharged majority", not "open with a retirement plan", which are
different epistemic positions for the paper's headline artefact); an axiom
presented as open that was already a theorem at the pin; the Eriksson
cross-walk prose summing to 33 against its own 39-row table (real split
10/21/6/2); §8 contradicting §3 on which step is orange; and a false
reproducibility claim (`build.sh` records no commit stamp, and Figure 1's
"109" is a hardcoded literal in the generator).

**Version resolved:** the paper prints **V0.1 / 2026-05-11** and git agrees on
both fields; `docs/POST-PUBLICATION-PLAN.md` is wrong on both (it says V1 /
2026-05-10). The README now matches the paper.

Bibliography coverage was limited: 5 of 38 entries metadata-verified, because
the WebSearch budget was exhausted by an earlier aborted run of this same
audit. The five load-bearing unverified entries to prioritize next are
`osterwalder_seiler_1978`, `reed_simon_1975`, `stone_1932`,
`magnen_seneor_1976`, `brydges_federbush_1976`.


---

## 12. Wave 4 — awareness critical fixed, bootstrap settled by measurement

**AW-01 [CRITICAL] fixed.** The awareness §5.2 A1 passage now states what the
Lean states: `gapDetectorUnaryAST.length ≤ 95`, a length bound on an exhibited
literal, with the three qualifications named in place (K is never applied to
hasGap; no prefix-free condition; the only UniversalInterpreter instance returns
`none` for every input; and the bound closes by `native_decide`). The
decides-gap-hood content is relocated to its actual theorem
(`gapDetectorUnary_correct`). Also fixed: AW-02 (abstract no longer credits the
in-Lean classifier with the Python pipeline'''s 818-declaration audit), AW-03 (the
rich capstone'''s native_decide posture, disclosed in Rich.lean since s706, is now
stated in both surfaces), AW-06 (hydrogen 1S-2S is Matveev 2013, not Parthey
2011). awareness → **V4.1** with a full erratum. Left open and named in the
erratum: the CODATA-2018-under-a-2022-label provenance gap (proton entry 4.4σ)
and the ~110 unchecked HTML-only paragraphs.

**BS-01 settled by running the command.** I ran `#print axioms` against a built
environment rather than reasoning about it. Observed for
`PhysProof.it_from_bit`: `propext`, `Classical.choice`, `Quot.sound` **plus 23
per-declaration `<decl>._native.native_decide.ax_N_M` axioms** — and **no
`sorryAx`**. So the paper'''s claim was false, *and the agent'''s inferred
replacement (`Lean.ofReduceBool`) was also wrong* — this Lean version emits
per-declaration native_decide axioms instead. A second instance of the
heartbeat-462 pattern: the agent'''s finding was a correct pointer with an
incorrect patch. bootstrap'''s fabricated printed output block is replaced with
the observed output, the section heading and headline framings corrected, and a
correction banner inserted; the surrounding prose is explicitly marked superseded
pending a V1 rewrite (it is an unpublished predraft).


---

## 13. Four follow-ups executed (user: "do all of this")

### (1) Fabrication detector — `scripts/lint-name-existence.py`, gated

New lint, `make name-exists-lint`, member of `INTEGRITY_CHECKS`. Asks the
question no existing detector asked — *does the referent the prose names
exist?* — and buckets findings as `fabricated-name` / `fabricated-path`
(never existed at any commit) / `moved-path` / `planned` / `advisory`.
`--self-test` replays the s738 ground truth: **ALL PASS** on 6 fabrications
and 28 controls.

Validating against real ground truth caught five flaws that intuition would
have shipped, which is the argument for building a detector *from* a
confirmed defect set rather than from a theory of defects:

1. **Dotted-name tails.** `WilsonActionGaugeInvariant.placeholder` passed
   because `placeholder` occurs in dozens of real `*.placeholder` axioms. The
   discriminating component of a dotted name is the head.
2. **Wrong universe.** A Lean-only token set produced **759** false
   positives — JSON keys, Makefile variables, Python helpers. The right
   question is language-agnostic: does the referent exist anywhere in the
   *implementation*?
3. **Self-certification, layer 1.** With `scripts/` in the universe, the
   lint's own docstring and test fixtures made all six fabrications "exist".
4. **Self-certification, layer 2.** `dashboard/src/assets/*-paper.js` are
   bundled copies of the prose, so a published paper certified its own
   invented names one step removed.
5. **Planned ≠ claimed.** `SubstratePolymorphism.lean` has never existed, but
   all three citations call it "a *future* module". The charter positively
   requires naming target files that do not exist yet, so flagging these
   would punish the build-queue discipline.

Live: **133 critical** (from 883 pre-tuning) — a real triage backlog, not
noise. It also found two defects while being debugged: the awareness paper
cited `Nat.Partrec.Code.fixed_point_2` where Mathlib's name is
`fixed_point₂` (Unicode subscript — grep the paper's spelling and you get
nothing), and a batch of Yang-Mills paths needing planned-vs-claimed triage.

### (2) CODATA provenance — the drift lock earned its keep

The naive fix would have been wrong twice.

**First:** the (ratio, m_e, m_p) triple was a mutually consistent
CODATA-**2018** set. Refreshing the proton alone drives
`proton_mass_chain_exact_gap`'s residual from 3.8e-10 to 1.27e-6 = **4.4σ**,
making `proton_mass_chain_within_sigma` **false**. The CODATA-2022 triple is
self-consistent at 0.009σ, so the honest move refreshes all of it together —
now recorded in-file as that lock's physics content.

**Second:** `neutron_beta_decay_Q_value` then broke on the rebuild, and its
own docstring had **predicted exactly this**, naming the CODATA-2022 neutron
value and saying a drift would force "a deliberate re-pin". That is how the
audit learned `m_n` was also 2018-vintage. Re-pinned: Q = 0.78233341 →
**0.78233355931** MeV. (The docstring's predicted 0.78233483 was computed
against the old m_p/m_e; with the whole triple on 2022 the true value is the
one now pinned.) A drift lock firing as designed is the best single outcome
of this session.

Values NIST-verified: m_p 938.27208943(29), m_n 939.56542194(48), m_e
0.51099895069(16) MeV. The electron's recorded σ was also 62× too wide. The
two-file proton delta was re-derived (1/6250000 → 143/1e8) and its docstring
corrected: it no longer measures a *truncation* gap but a *vintage* gap. Plus
10 citations crediting the CODATA-2018 author team for the 2022 adjustment.

### (3) Yang-Mills V0.2

A Revision-history section added (the paper had none), so the corrections are
on the record. The 23 fabricated `RPI.lean` rows and the impossible
Streater–Wightman quotation are withdrawn *in print*; Balaban's programme is
repointed from Glimm & Jaffe's textbook to the uncited `balaban_1989` entry
(same for Magnen & Sénéor's φ⁴₃ and the project's own fifteen-layer
taxonomy); Figure 1's yellow legend is reconciled with §5 and its generator;
the §7 scope claim is rescoped; Eriksson 8/17/6/2 → 10/21/6/2. Named as
*still open* rather than left implicit: the §7 table is not yet rebuilt from
the live stratification (**74** in-scope axioms at HEAD — 32 L2 / 5 L3 / 37
L4, computed this session), 20 of 38 references remain uncited, 33 of 38 bib
entries unverified.

### (4) Awareness HTML surplus — and four findings against this session's own work

Real surplus: **70 of 186** body blocks carry 158 HTML-only sentences. The
prior "~110 paragraphs" was inflated by the 60-entry bibliography, which
lives in `refs.bib`. Thirteen findings — and four were defects *this session
introduced or left*:

- The V4.1 A1 fix corrected §5.2 and **missed the §7 twin on both surfaces**,
  which still asserted `K(hasGap) ≤ 95`. This was the report's critical
  finding.
- The retired-claim excision at `:575` replaced a sentence's head and left
  its tail, producing an unparseable sentence.
- One "map is the territory" was fixed; a second in §6 was missed.
- The `native_decide` disclosure landed in the TeX while its guard silently
  skipped the HTML — whose changelog had been written to say "now stated".

Also fixed: two HTML-only 3σ claims contradicting the paper's own σ-shape
retraction, an A1 mislabel undoing V2's fixed-point separation, a false
"graph is exported from `blueprint.tex`" provenance claim (no exporter
exists), and four smaller items.

**The advertised content-parity checker does not exist.** `paper-numbers.py
--check` greps each surface against a pinned snapshot *independently* and
never diffs the two; `verify-paper-quotes.py` checks quote→source
provenance. So the README's "content-identical … for every … proposition"
and the V4.0 changelog's "checker-enforced content-parity" were both
unbacked. Both now state the measured truth. The load-bearing surplus — the
Appendix-C confabulation caveat, the reply to the Lean-syntax objection, the
debt-schedule framing — is queued for promotion into the LaTeX edition, which
is currently the *less* honest of the two surfaces.
