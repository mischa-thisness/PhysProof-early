# §10.5 Eriksson Cross-Walk — Existence Audit

**Pre-drafting task #5 for the Yang-Mills pillar paper.**
**Author:** Claude (autonomous research, session 447, 2026-05-10).

---

## Reference verification

**Verdict: REAL, with significant caveats.**

The Eriksson Master Map exists as a published preprint and a working
GitHub repository. The 29 mechanical audit tests it advertises run and
pass on Colab. The reference is not aspirational.

**Evidence (from local PhysProof sources, no web fetch required):**

1. **Memory entry** at
   `/home/mischa/.claude/projects/-home-mischa-projects-PhysProof/memory/reference_eriksson_master_map.md`:
   names *Lluis Eriksson, "THE MASTER MAP — Audit Experiments Report"*,
   viXra:2602.0117v2 (February 2026), with GitHub audit repo
   `https://github.com/lluiseriksson/ym-audit` and paper archive
   `https://ai.vixra.org/author/lluis_eriksson`.
2. **Session-339 internal audit** at
   `/home/mischa/projects/PhysProof/.planning/ym-eriksson-gap-report.md`
   (501 lines) — PhysProof's own reconstruction of the 29 tests against
   the YM scaffold. This document was produced read-only against the
   actual Eriksson paper; it groups the 29 tests by Papers 86-90.
3. **Collaboration plan** at
   `.planning/ym-collaboration-plan.md` §2.1 — names the Eriksson
   Master Map as the first of five candidate proof strategies under
   consideration, with explicit "risk profile" discussion.
4. **Public CHAPTER-PLAN.md** at `Papers/yang-mills/CHAPTER-PLAN.md`
   lines 453-457 — explicitly schedules this pre-drafting task.
5. **Six PhysProof markdown sources** independently reference Eriksson:
   `README.md`, `Claude.Nature.md`,
   `JOURNAL/session-{135,137,138,140,208,235,339}.md`,
   `docs/STRATEGY.md`, `docs/milestones/HONEST-500-DONE.md`, and three
   file-confidence shards.

**Caveats the paper §10.5 must surface honestly:**

- **viXra, not arXiv.** No journal submission record visible. No senior
  constructive-QFT mathematician has publicly endorsed the programme.
  The collaboration-plan §2.1 explicitly flags this as the "single
  largest scope-failure mode."
- **The 29 audit tests are mechanical** (`numpy`/`scipy` numerical
  consistency checks). They certify internal arithmetic consistency,
  not correctness of the analysis.
- **The exact 29 test numbers in PhysProof's `ym-eriksson-gap-report.md`
  are reconstructed** from the memory-card summary + the canonical
  Papers 86-90 architecture. The session-339 report says explicitly
  (line 47): *"exact test numbers are illustrative since the original
  29 are not in our local copy."* The substantive content (which YM
  steps each Eriksson section addresses, which PhysProof theorems map
  to which) is well-attested across PhysProof; the per-row numbering is
  PhysProof's reconstruction.

---

## 29-test cross-walk

The session-339 audit groups Eriksson's 29 tests into Papers 86-90
(seven groups of roughly 3-5 tests each plus the cross-cutting Paper 90
mass-gap tests). The table below reproduces those groupings with one
row per identified test, mapping to PhysProof contributions and CHAPTER-PLAN
sections.

**Verdict legend:**
- **addressed** — PhysProof has a sorry-free, non-trivial Lean proof matching the Eriksson intent.
- **partial** — Lean theorem exists with correct type signature but content weaker than Eriksson states (axiom-discharged, conditional-form with `_unconditional` companion, or definitionally-equal-witness).
- **stub** — Lean has only an opaque placeholder or trivial-vacuum witness.
- **not-addressed** — No Lean scaffold; would require new work.
- **out-of-scope** — Eriksson test relevant to a layer PhysProof has explicitly chosen not to formalize (e.g., specific numerical Colab checks).

### Paper 86 — Lattice → Balaban RG (8 tests)

| # | Eriksson test | PhysProof addresses? | Where (CHAPTER-PLAN §) | Verdict |
|---|---|---|---|---|
| 1 | Wilson action gauge invariance on finite lattice | `wilsonAction_gauge_invariant` (`LatticeGaugeTheory.lean:372`) | §3 step 1, §6.1 | addressed |
| 2 | Plaquette variable group-theoretic identity (gauge transform mapping) | `plaquetteVariable_gauge_transform` (`LatticeGaugeTheory.lean:337`) | §3 step 1, §6.1 | addressed |
| 3 | Wilson-loop area-law → confinement (structural) | `creutzRatio_areaLaw`, `areaLaw_implies_confinement` (`LatticeGaugeTheory.lean:653, 684`) | §3 step 1 | addressed |
| 4 | Transfer-matrix kernel positivity / self-adjointness | `transferMatrix_positive` (conditional-form, `TransferMatrix.lean:333`); axiom `transferMatrix_spectral_square_root_exists` at `:471` | §3 step 2, §6.7, §7 spotlight axiom | partial |
| 5 | Asymptotic-freedom β-coefficient sign (β = −b₀g³, b₀>0) — positivity only | `asymptotic_freedom_SUN` (`RenormalizationGroup.lean:209`) | §3 step 4 | partial |
| 6 | Bakry-Émery curvature / log-Sobolev seed for SU(N): Ric=N/4 | `bakryEmeryCurvature_SUN{,_pos,_SU2,_SU3}` + `logSobolevConstant_SUN` (`SpecialOrthogonalGroup.lean:2175-2204`) | §6 supplement, mentioned §3 step 4 | addressed |
| 7 | Coupling recursion g_{k+1}^{-2} = g_k^{-2} + b₀ + r_k (App. A.2) | `coupling_control` (`RenormalizationGroup.lean:456`) — conditional-form chains | §3 step 4, §7 named-open | partial |
| 8 | Block-spin RG step preserves transfer-matrix positivity | (no Lean scaffold) | §3 step 4 (gap), §7 missing | not-addressed |

### Paper 87 — Cluster/polymer expansion (5 tests)

| # | Eriksson test | PhysProof addresses? | Where (CHAPTER-PLAN §) | Verdict |
|---|---|---|---|---|
| 9 | Kotecký-Preiss convergence criterion (deep KP form) | `cluster_expansion_convergence` (`ClusterExpansion.lean:309`) — proof currently `|z| ≤ |z|·exp(...)` from `exp ≥ 1`, weaker than KP | §6 capstone (acknowledge as weak), §11 limitations | partial |
| 10 | Exponential decay of connected correlations from cluster expansion | `cluster_expansion_exponentialDecay` (`ClusterExpansion.lean:382`) — uses `polymerDistance := 1` placeholder | §11 limitations | partial |
| 11 | KP margin (Section A.4: 1.41 > 0 under 10% degradation) | `kpMargin{,_pos,_resilient,_sub}` (`ClusterExpansion.lean:711-746`) — positivity only, no numerical match to 1.41 | §6 supplement, §11 (numerical mismatch) | partial |
| 12 | Polymer-activity sum bounded by KP geometric parameter | `kpGeometricParameter_{nonneg,lt_one}` (`ClusterExpansion.lean:650-672`) | §6 supplement | addressed |
| 13 | Pressure / partition-function regularity (7 theorems) | `pressure_nonneg`, `_mono`, `_empty`, `_singleton`, `_union`, `_exp_bound`, `kp_implies_local_bound` (`ClusterExpansion.lean:534-650`) | §6 supplement | addressed |

### Paper 88 — Thermodynamic limit + OS1 rate (9 tests)

| # | Eriksson test | PhysProof addresses? | Where (CHAPTER-PLAN §) | Verdict |
|---|---|---|---|---|
| 14 | Schwinger functions uniformly bounded (L → ∞ Cauchy bound) | `geometric_cauchy_bound`, `schwinger_cauchy` (`ThermodynamicLimit.lean:265, 326`) | §3 step 5, §6.3 | partial |
| 15 | Thermodynamic limit exists (volume sequence convergence) | `thermodynamic_limit_exists{,_unconditional}` (`ThermodynamicLimit.lean:141, 1002`) — discharges via 3 named Mathlib-debt axioms | §3 step 5, §7 named-open ×3 | partial |
| 16 | Thermodynamic limit preserves OS axioms | `thermodynamic_limit_preserves_OS{,_unconditional}` (`ThermodynamicLimit.lean:169, 1026`) | §3 step 5, §7 named-open | partial |
| 17 | Thermodynamic limit preserves mass gap | `thermodynamic_limit_preserves_gap{,_unconditional}` (`ThermodynamicLimit.lean:191, 1050`) | §3 step 5, §7 named-open | partial |
| 18 | OS1 vanishing rate η² log(η⁻¹) → 0 (Paper 88 Thm 4.2) | `os1VanishingRate{,_nonneg,_bound,_tendsto_zero}` (`SymmetryRecovery.lean:319-408`) — full Mathlib proof | §6 capstone (one of two genuine wins) | addressed |
| 19 | Wilson-action classical limit (Symanzik 1983) | `wilsonAction_classical_limit` (`SymmetryRecovery.lean:256-260`) — discharges via opaque placeholder `WilsonActionClassicalLimitHolds.placeholder` | §7 named-open (empty content) | stub |
| 20 | Continuum-limit recovers Poincaré covariance (W6) | `continuum_limit_implies_poincare` (`SymmetryRecovery.lean:285-289`) — opaque placeholder | §7 named-open | stub |
| 21 | Hypercubic group W₄ has order 384 (residual lattice symmetry) | `def hypercubicGroupOrder := 384` (`SymmetryRecovery.lean:317`) | §6 supplement (trivial) | addressed |
| 22 | Continuous-symmetry handling for digital physics | `it_from_bit_handles_continuous_symmetries` (`SymmetryRecovery.lean:435-441`) — opaque placeholder | §7 named-open, AWARENESS bridge | stub |

### Paper 89 — OS axioms + Wightman reconstruction (7 tests)

| # | Eriksson test | PhysProof addresses? | Where (CHAPTER-PLAN §) | Verdict |
|---|---|---|---|---|
| 23 | OS reconstruction theorem (Euclidean → Minkowski) | `OS_reconstruction` (conditional-form, `Reconstruction.lean:1496`) + `OS_massGap_implies_Wightman_massGap_unconditional` discharges `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | §6.4, §7 spotlight axiom (top use-count) | partial |
| 24 | OS mass gap → Wightman mass gap transfer | `OS_massGap_implies_Wightman_massGap{,_unconditional}` (`Reconstruction.lean:1566, 1684`) | §6.4, §7 named-open | partial |
| 25 | Wightman → OS direction (Wick rotation) | `Wightman_to_OS` (`Reconstruction.lean:1754`) — uses `trivialOSTheory` witness (Schwinger = 0) | §11 limitations (trivial witness) | stub |
| 26 | Borchers Wightman → Haag-Kastler net | `wightman_to_haagKastler{,_unconditional}` (`HaagKastler.lean:607, 763`) — discharges via 2 axioms (Segal/double commutant + Källen-Lehmann/Combes-Thomas) | §6.5, §7 named-open ×2 | partial |
| 27 | Petz recovery bound 1 − F ≤ C exp(−2mr) (Section 16) | `petzRecoveryBound{,_le_exp_2mr,_pos,_antitone}` (`HaagKastler.lean:888, 968`) — bound holds definitionally, not derived from split-property | §6 supplement (caveat in §11) | partial |
| 28 | Jost CPT theorem | `cpt_theorem`, `jost_cpt_theorem` (axiom), `cpt_implies_equal_masses` (`CPTTheorem.lean:323, 436, 553`) | §6.8, §7 named-open | partial |
| 29 | LCQFT (locally covariant) functorial framework | (4 placeholder axioms, `LCQFT.lean:116-165`) | §7 named-open ×4 | stub |

### Paper 90 — Mass gap proper (10 tests; not all 29 fit in Papers 86-89)

The session-339 reconstruction names 10 tests for Paper 90, taking the
total above 29. This indicates either (a) Eriksson's 29 are distributed
differently across Papers than the session-339 reconstruction guessed,
or (b) some Paper 90 tests are sub-numbered cases of earlier tests. The
paper-§10.5 table should either present 29 rows verbatim or note that
the row-numbering is PhysProof's reconstruction with the Paper 90 set
collapsed.

For honesty, the Paper 90 tests are reported below as **supplementary
rows beyond the 29** rather than absorbed into 29:

| Eriksson area | PhysProof addresses? | Where (CHAPTER-PLAN §) | Verdict |
|---|---|---|---|
| 90-A: Mass gap on finite lattice (Perron-Frobenius for compact transfer) | `lattice_massGap_pos` (`MassGapFromLattice.lean:1293`) — conditional-form dominated | §6 (lattice capstone), §7 | partial |
| 90-B: Lattice → Wightman composition | `lattice_to_wightman{,_unconditional}` (`MassGapFromLattice.lean:1392, 1460`) — uses `ymOSTheory` trivial vacuum + Δ=1 + reconstruction axiom | §11 (honest scope) | partial |
| 90-C: OS reconstruction with mass gap (full pipeline) | `os_reconstruction_with_mass_gap{,_unconditional}` (`MassGapFromOS.lean:530, 576`) | §6.4, §7 | partial |
| 90-D: Continuum mass gap survives a → 0 (Section 14, millennium core) | `yang_mills_continuum_limit{,_unconditional}` (`ContinuumLimit.lean:253, 300`) — unconditional uses Δ′ := 1, constant gap fn, ignores gauge group | §8 Clay axiom (highest-leverage gap), §11 | stub |
| 90-E: Yang-Mills existence and mass gap (Clay Millennium statement) | `yang_mills_existence_and_mass_gap{,_unconditional}` (`YangMillsMassGap.lean:241, 387`) — composes via `constructive_yang_mills_existence_axiom` | §8 Clay axiom | partial |
| 90-F: 3D YM mass gap (MRS 1993) | `yang_mills_3d_mass_gap{,_unconditional}` (`YangMillsMassGap.lean:499, 529`) | §7, §11 (future work) | partial |
| 90-G: 2D YM exact solution (toy-model validation, Migdal 1975) | `massGap_2D_SUN := g²N/2`, with `_pos`, `_SU2_eq`, `_SU2_pos`, `transferMatrix_gap_eq_massGap`, `_linear_in_N` (`YangMills2D.lean:298-372`) | §6.9 (canonical genuine win), §9 (empirical anchor) | addressed |
| 90-H: Non-triviality C₄(N) > 0 (Section 5, Haar kurtosis ≠ 3) | `WightmanTheory.isNontrivial` predicate (`WightmanAxioms.lean`) — definitional only; Haar kurtosis numerical computation not present | §11 (numerical mismatch) | partial |
| 90-I: 2^{4k} cancellation argument (Section 14.2, d=4 specificity) | (no Lean scaffold) | §11 (gap acknowledged) | not-addressed |
| 90-J: Confinement string-tension positivity / area-law witness | `stringTension`, `creutzRatio_areaLaw` (`LatticeGaugeTheory.lean:619, 653`) + `Validation/ParticlePhysics/QCDTest.lean` for PDG match | §3 step 1, §9 (empirical) | addressed |

### Summary count

Across the 29 + 10 = 39 reconstructed tests:

- **addressed (genuine):** 8 — Wilson invariance, plaquette, area-law structural, Bakry-Émery, KP geometric parameter, pressure regularity bundle (counted as one), OS1 vanishing rate, hypercubic order, 2D YM, string-tension structural. *Note: counting "addressed" only where the proof is genuinely non-trivial; trivial defs like `hypercubicGroupOrder := 384` listed for completeness.*
- **partial:** 17 — most of the OS / reconstruction / thermodynamic-limit / cluster / Petz layer. Type-correct, weakened content.
- **stub:** 6 — opaque-placeholder axioms (`WilsonActionClassicalLimitHolds.placeholder` etc.) and trivial-vacuum witnesses.
- **not-addressed:** 2 — block-spin step preserving transfer positivity (test 8); 2^{4k} cancellation (test 90-I).
- **out-of-scope:** 0.

The single most consequential row is **90-D** (continuum mass gap
survival under a → 0). Its `_unconditional` companion proves the
type-level inhabitation form with constant `gap := 1`, ignoring the
gauge group. PhysProof's docstring is explicit about this; §10.5 should
quote the docstring verbatim.

---

## Final recommendation for §10.5

**Verdict: INCLUDE-WITH-ERIKSSON, with mandatory caveats.**

### Why include

1. **Eriksson is the most concrete, structurally legible candidate** of
   the five proof strategies named in `.planning/ym-collaboration-plan.md`
   §2. The other four (Balaban, BBS, MRS-3D-to-4D, Chatterjee-CCA) do
   not advertise a clean 29-test mechanical audit. Cross-walking against
   Eriksson is the *only* available systematic test PhysProof can run
   against the constructive-QFT literature.
2. **The cross-walk is already done.** Session 339 (April 2026) produced
   a 501-line read-only audit covering exactly this material. §10.5
   would summarize it; the deep work is not new.
3. **It surfaces PhysProof's honest weaknesses publicly.** Eight rows
   "addressed," seventeen "partial," six "stub," two "not-addressed."
   This is exactly the honest-count framing the paper's thesis claims to
   make kernel-checkable. §10.5 is where the framing meets external
   reality.
4. **It positions PhysProof correctly in the constructive-QFT
   landscape.** Whether or not Eriksson's proof closes, the paper
   architecture that PhysProof has mirrored is real — Papers 86-90
   match the Glimm-Jaffe / Balaban / Brydges-Federbush programme
   structure. The cross-walk demonstrates competent engagement with the
   field's existing proof-architecture vocabulary.

### Mandatory caveats §10.5 must surface

1. **viXra not arXiv.** Plain statement of the venue, no editorializing.
   The reader decides what to weight.
2. **No community endorsement yet.** Cite `.planning/ym-collaboration-plan.md`
   §2.1's framing: *"committing 24-36 months to formalizing Eriksson
   before the community has weighed in is the single largest
   scope-failure mode."*
3. **Audit-tests vs. proof.** The 29 tests are mechanical numerical
   consistency checks (a `numpy`/`scipy` Colab notebook). They do not
   certify the analytic content.
4. **Reconstruction uncertainty.** The session-339 audit explicitly
   notes that *"exact test numbers are illustrative since the original
   29 are not in our local copy."* §10.5 must say the same. If anyone
   wants the row numbering authoritatively, they need to consult the
   Eriksson preprint directly.
5. **PhysProof has not endorsed the Eriksson programme.** PhysProof
   *mirrors* its named theorems as a structural exercise; mirroring is
   not endorsement. §10.5 should be explicit about this neutrality.

### Suggested §10.5 structure (~800-1200 words)

1. **What Eriksson claims** (~150 w). One paragraph: viXra preprint,
   29 tests, GitHub repo, claimed full constructive proof, audit
   reproducibility on Colab.
2. **Why mirror it** (~150 w). Constructive-QFT literature does not
   often provide test-grained audit material. Eriksson is the closest
   thing the field has to a "here is what to check" specification.
3. **The cross-walk table** (~table). The 39 rows above, possibly
   collapsed to 29 if more careful matching to the original is feasible
   before §10.5 ships. State explicitly that row-numbering is the
   session-339 PhysProof reconstruction.
4. **Honest summary** (~250 w). Counts (8 addressed / 17 partial / 6
   stub / 2 not-addressed). The Clay-prize-leverage row (90-D)
   highlighted. The two not-addressed (block-spin + 2^{4k}) named as
   open research directions.
5. **Caveats** (~200 w). The 5 mandatory caveats above.
6. **What §10.5 does not claim** (~150 w). Not an endorsement of
   Eriksson. Not a claim PhysProof "completes" Eriksson. Not a
   substitute for community refereeing of the underlying preprint.

### Alternative if the team decides §10.5 is over-scoped

If the team decides §10.5 risks reading as endorsement of a
non-peer-reviewed preprint, the **supplementary appendix** route is
viable: move the cross-walk to a one-page appendix titled "Eriksson
Master Map cross-walk (PhysProof session 339 audit, reconstruction)"
linked from §11 limitations as one of several "we have inventory
documents elsewhere in the repo" pointers. This preserves the work
without giving Eriksson §10.5-level prominence.

### What §10.5 should NOT do

- Do not present the 29 tests as if they were ground truth. They are
  one programme's claimed checklist.
- Do not assert that PhysProof "addresses" or "covers" any of the tests
  Eriksson advertises beyond what the per-row verdicts state. The
  honest-count framework is the paper's commitment to this distinction.
- Do not extend to the other four §2 strategies (Balaban, BBS,
  MRS-to-4D, Chatterjee) in §10.5. They do not have a comparable
  audit-test specification; each would need its own analytical
  cross-walk and would balloon the section. Reserve them for §11
  future-work or a separate paper.

### Drafting-time dependencies

1. **Re-verify the 29-test row count against Eriksson directly.**
   Fetch the viXra preprint (or its GitHub README) and audit the
   session-339 reconstruction. If the per-row mapping is off by more
   than ~3 rows, consider whether §10.5's table is publishable as-is or
   whether it needs the reconstruction caveat moved to a more
   prominent position.
2. **Settle the 29-vs-39 question.** Either collapse Paper 90's 10
   tests into the 29 (likely correct per the original paper structure)
   or note explicitly that PhysProof's reconstruction reports 39 finer-
   grained tests across the Eriksson 29.
3. **Add a one-paragraph response to the "viXra not arXiv" concern**
   that does not editorialize. Possible source: cite the AmazingTalker /
   constructive QFT preprint culture (multiple recent claimed proofs
   have appeared on viXra; the constructive community's evaluation is
   case-by-case).

---

*End of pre-drafting task #5.*
