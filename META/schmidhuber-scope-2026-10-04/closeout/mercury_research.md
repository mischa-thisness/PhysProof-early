# Mercury perihelion datum: source check (session 917)

Role: MERCURY SOURCE READER (Schmidhuber close-out, session 917). Author:
Claude (Opus 5.5 subagent). Written 2026-10-05. Nothing in the tracked tree
was edited; everything proposed below is for the main session to land.

## Headline

- `42.9799 ± 0.0009 ″/Julian century` is the **"Gravitoelectric
  (Schwarzschild-like)" row of Table 3** of Park et al. 2017. It is a
  **computed contribution** of JPL's PPN-fitted ephemeris. It is **not** a
  residual obtained by subtracting Newtonian perturbations from a measured
  total, and the paper explicitly contrasts its method with that subtraction.
- Its `± 0.0009` is propagated **only** from the uncertainties of β
  (MESSENGER ranging) and γ (Cassini).
- GR's β = γ = 1 is **not imposed as values**: β is fitted and γ comes from
  Cassini. GR **does** enter as **structure**: the 1/c² dynamics are the PPN
  equations, and by Park's Eq. (1) the row equals GR's term times
  (2 − β + 2γ)/3.
- Verdict on `mercuryGRPrecession_matches_measured`: **in between, nearer
  circular**. The statement is true and correctly proved. Its docstring
  misdescribes it as Einstein's 1915 test against a measured anomalous
  residual. What it actually checks is weaker:
  - that the analytic 1PN formula on the in-tree elements lands within
    ≈ 2 × 10⁻⁵ relative of JPL's numerically isolated term;
  - that the fitted (2 − β + 2γ)/3 is near 1.

  The source states the clean version of the second check directly:
  (β − 1) = (−2.7 ± 3.9) × 10⁻⁵.
- Minimal honest repair, descriptive only. **No statement change and no
  rename is needed; every current Lean statement is true.** The edits are:
  - eight docstring, comment, string and quote sites in the Lean file;
  - the regenerated mirrors of those sites;
  - one published module page.

  Optional addition: a β Measurement and a GR-within-1σ theorem. I compiled
  it lock-free with 0 errors, 0 warnings and the standard axioms only.

## Sources

| Source | Status |
|---|---|
| R. S. Park, W. M. Folkner, A. S. Konopliv, J. G. Williams, D. E. Smith, M. T. Zuber, "Precession of Mercury's Perihelion from Ranging to the MESSENGER Spacecraft", AJ 153:121 (7pp), 2017 March, doi:10.3847/1538-3881/aa5be2. Publisher PDF: https://iopscience.iop.org/article/10.3847/1538-3881/aa5be2/pdf | **FETCHED** by me on 2026-10-05: HTTP 200, 1,439,401 bytes, 7 PDF pages, sha256 `24fb2153f6b78109daa80171cd37006157b73564f8d0ac383532b5c92433380b`. Saved as `closeout/park2017_aj153_121_iop.pdf`, with pdftotext output in `closeout/park2017_aj153_121_iop.txt` and `closeout/park2017_aj153_121_iop.layout.txt`. I also read PDF pages 1, 4 and 6 as images to confirm Eq. (1), Table 1, Table 3 and the GE-method paragraph. |
| MIT DSpace open-access copy (handle 1721.1/109312) | **NOT FETCHED**: AWS WAF "Human Verification" stub (HTTP 405), same as the critic's attempt. Stub deleted. |
| S. P. Pogossian, arXiv:2112.07301 | Fetched by the critic in the scoping pass (`verdicts/critic.md` CP8); **not re-fetched by me**. Its description ("used the PPN formalism with fitted PPN parameters") agrees with the primary. |
| Clemence 1947; Bertotti et al. 2003; Moyer 2000; Le Verrier 1859 | **NOT FETCHED.** They are named here only as Park cites them. |

pdftotext note: the paper's mathematics is set in a Symbol font, so the
`.txt` files read `b` = β, `g` = γ, U+F0B1 = ±, `´` = ×, `v̇` = ϖ̇.

## 1. What the primary says 42.9799 ± 0.0009 is

Quotations are verbatim from the publisher PDF. Locations are journal page
and section.

- **Q1. Table 3 (p. 6).** The caption reads: "The Breakdown of Estimated
  Contributions and Uncertainties from the Planets, Asteroids, GE effect, LT
  effect, and Solar Quadrupole Moment to the Precession Rate of Mercury's
  Perihelion Computed in the coordinate Frame Defined in Section 4 (i.e.,
  along Mercury's Mean Orbit Plane)". Relevant rows:
  - "Solar Oblateness 0.0286 ± 0.0011"
  - "Gravitoelectric (Schwarzschild-like) 42.9799 ± 0.0009"
  - "Lense–Thirring (Gravitomagnetic) −0.0020 ± 0.0002"
  - "Total 575.3100 ± 0.0015"

  The table note reads: "This table is similar to a table by Clemence (1947)
  with significant improvements in accuracy and including additional
  effects."
- **Q2. How the row is obtained (Section 4, p. 6).** "The precession due to
  the GE effect was computed by comparing the precession from the
  integration with the speed of light essentially infinite, then subtracting
  the effect due to LT and planetary GM contributions in the PPN
  formulation. Note that this procedure is essentially equivalent to the
  difference between the nominal ephemeris with an ephemeris integrated with
  all of the GM values (except for the Sun), J2 and S⊙ set to zero and the
  speed of light set to infinity."
- **Q3. Its uncertainty (Section 4, p. 6).** "The uncertainty in the GE
  contribution was determined by the uncertainty in γ from the Cassini
  determination (Bertotti et al. 2003) and β from MESSENGER ranging."
- **Q4. Explicitly not a subtraction residual (Section 4, p. 5).** "Also, the
  observed GE precession was estimated in Clemence by subtracting the
  computed planetary effects from the total measured precession of
  perihelion of Mercury, whereas we determine the GE effect by isolating it
  in the numerically integrated ephemeris as described below."
- **Q5. Functional form (Section 2, Eq. (1), p. 1; continuation p. 2).**
  ϖ̇_GE = (2 − β + 2γ) GM⊙ n / (c² a (1 − e²)). The text continues: "The
  standard theory of general relativity, e.g., Einstein's GTR, assumes
  β=γ=1. The GE effect causes a perihelion precession rate of about
  43″/century, which is about 7.5% of the total precession rate."
- **Q6. Fitted parameters.** The abstract and Section 5 give "(β − 1) =
  (−2.7 ± 3.9) × 10⁻⁵ and J2 = (2.25 ± 0.09) × 10⁻⁷". **Table 1 (p. 4)**
  prints the Total row as J2 × 10⁷ = 2.25 ± 0.09 and (β − 1) × 10⁵ =
  **−2.6 ± 3.9**. The paper disagrees with itself by 0.1 × 10⁻⁵; both
  values are within 1σ of GR's 0.
- **Q7. How γ and S⊙ enter (Section 3, p. 3).** "The estimate list includes
  parameters γ and S⊙, but instead of estimating them, we considered their
  uncertainties (Bierman 1977) with a priori uncertainties for γ from the
  Cassini solar conjunction experiment (i.e., 2.3×10⁻⁵) and S⊙ from
  helioseismology (i.e., 15 × 10³⁹ kg m² s⁻¹)." Also (Section 2, p. 3):
  "Instead, we constrain the value of γ to the Cassini experiment value". The
  Cassini value (Section 1) is "(γ − 1) = (2.1 ± 2.3) × 10⁻⁵". **Not
  stated:** whether the solution's nominal γ is 1 or 1 + 2.1 × 10⁻⁵.
- **Q8. Dynamics and estimated set (Section 3, p. 3).** "we numerically
  integrate the PPN governing equations of motion with the LT effect included
  (Moyer 2000; Folkner et al. 2014)". The estimated parameters include "the
  initial position and velocity at the reference epoch for numerical
  integration; the solar mass parameter and solar quadrupole moment; and the
  PPN parameter β."
- **Q9. The total (Section 4, p. 4).** "The precession rate derived in this
  way is unique, within uncertainties, independent of the exact values of
  the constrained parameters (e.g., on γ from Cassini). The combination of
  parameters, regardless of constraints used, must give the same precession
  rate in order to fit the MESSENGER range data." Also from Section 4, p. 6:
  "The uncertainty in the total precession rate (i.e., 0.0015″/century) is
  simply the root-sum-square of the uncertainties shown in Table 3."

**Answer.** The figure is **computed**: the paper's own verb is "computed"
(Q2), and the table caption says "Computed" (Q1). It is a term of the fitted
model, evaluated at the fitted parameters.
- **How the data enter it:**
  - through β, fitted to MESSENGER ranges jointly with J2, the solar GM and
    the orbits;
  - through γ, Cassini's value used as a consider parameter;
  - through the fitted orbit and solar GM.
- **What it is not:** a model-independent anomaly.
- **Does GR's β = γ = 1 enter?** Not as parameter values. It enters as
  structure: by Q5, the row is GR's term times (2 − β + 2γ)/3. The quantity
  in this source closest to "data-fixed" is the total (Q9).

**My own arithmetic (not printed by Park):**

- **A1. Propagation.** σ(ϖ̇_GE)/ϖ̇_GE = √(σβ² + 4σγ²)/3 =
  √((3.9e-5)² + 4·(2.3e-5)²)/3 = 2.01 × 10⁻⁵. That gives 0.00086″/cy, which
  rounds to the printed 0.0009. This reproduces Q3, assuming β and γ are
  uncorrelated.
- **A2. Additivity.** The nineteen Table 3 rows sum exactly to 575.3100.
  This is kernel-checked as an `example` in `closeout/mercury_beta_check.lean`.
- **A3. Le Verrier / Clemence-form residual from Table 3.**
  - Subtracting planets, interactions, asteroids and solar oblateness:
    575.3100 − 532.3321 = **42.9779** = GE + LT.
  - Without subtracting solar oblateness: 43.0065.

  Park prints no uncertainty for either difference. All rows come from the
  same fitted ephemeris (each is computed by zeroing one mass), so this is
  bookkeeping on Table 3, not an independent residual.
- **A4. β = γ = 1 value of Park's own term.** Assume Eq. (1)'s linear
  scaling: 42.9799 / (1 + (−(β−1) + 2(γ−1))/3), with (β − 1) = −2.7 × 10⁻⁵.
  - If the nominal γ − 1 is 0: **42.97951** (shift +0.00039).
  - If the nominal γ − 1 is +2.1 × 10⁻⁵: **42.97891** (shift +0.00099).

  The in-tree analytic value is 42.98069, which is 0.0012 to 0.0018 above
  either. **Not checked** against JPL's ephemeris. This assumes the
  numerically isolated term scales exactly as Eq. (1).

## 2. Every use in the tree

Method: `git grep` at HEAD 00d707139 plus the working tree, for
`mercury_perihelion_residual`, `42.9799`, `429799`, `mercuryGRPrecession`,
`newtonian_mercury_falsified`, `MercuryPerihelionTest`, `MESSENGER` and
`aa5be2`, plus a grep for Mercury in Papers, docs and dashboard.

### Lean: `PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean`

| Line(s) | What it claims | Status |
|---|---|---|
| 10 (`@dashboard` relevance) | "modern radar ranging has driven the precision to milli-arcsecond level (Park et al. 2017)" | Defensible: the total's ±0.0015″/cy is at that level. Leave it. |
| 22–35 (`@experiment`) | display_name "Mercury perihelion residual (Park et al. 2017)"; value 42.9799 ± 0.0009; theory_bound [42.5, 43.5]; "GR: 42.98"; pass: true | **Mislabel** ("residual"). Feeds `data/experiment-benchmark.json` through `scripts/extract-experiment-benchmark.py` (called at `scripts/end-session.sh:411`). |
| 89 | "`mercury_perihelion_residual` : Mercury anomalous perihelion (10⁻⁵ relative)" | **Mislabel.** The 10⁻⁵ is the β/γ-propagated uncertainty of a computed term. |
| 94–100 (Physics context) | "Modern Mercury MESSENGER ranging has measured the residual at 42.9799 ± 0.0009 … an order-of-magnitude improvement on Le Verrier's original 1859 value" | **Wrong.** Not measured as a residual (Q2, Q4). It also compares unlike quantities. (Le Verrier's precision: not checked.) |
| 144 (REFERENCES quote) | "Mercury MESSENGER ranging gives 42.9799 ± 0.0009 arcsec/century anomalous perihelion residual." | **Wrong, and set in quotation marks although it is not a quotation.** Mirrored into `.references-db:19255`, which is regenerated from Lean source. |
| 170 (section header) | "Mercury anomalous perihelion residual (Park et al. 2017)" | **Mislabel.** |
| 172–175 (def docstring) | "anomalous perihelion precession residual after subtracting all known Newtonian planetary perturbations" | **Wrong** (Q2, Q4). |
| 177 (`experimentName`) | "Mercury anomalous perihelion residual" | **Mislabel.** String-only: `.experimentName` is read only by the generic combinators at `Measurement.lean:205/237/289`, never by a Mercury proof. |
| 178–179 (`source`, `doi`) | Park et al., AJ 153, 121 (2017), doi 10.3847/1538-3881/aa5be2 | **Correct** (FETCHED). |
| 183 (`dimension`) | `Dimension.dimensionless` | Side note, out of scope: arcsec/century has dimension 1/time. Same pattern as the M☉ chirp mass in this file. |
| 222 `mercury_perihelion_residual_value` | value = 429799/10000 | True. Sanity check only. |
| 238–243, 273–278 `MercuryPerihelionTest`, `mercuryPerihelionTest_consistent` | Measurement interval ⊆ [42.5, 43.5] | **True.** Under the correct reading: the fitted GR term lies in a ±0.5″ band around 43. That is a coarse check that (2 − β + 2γ)/3 is within about 1 % of 1. Not exactly circular, but weak. Docstring L237 is acceptable. |
| 293–294 (falsifier header) | "any Mercury perihelion theory predicting < 30″/century is inconsistent with Park 2017's 42.9799 ± 0.0009 measurement" | **Misdescribed.** Newtonian theory predicts ≈ 532″/cy of total precession (Table 3's non-relativistic rows), not < 30. It predicts 0 for the GE row by construction, because that row is the finite-c minus infinite-c difference. |
| 296–302 `newtonian_mercury_falsified` | ¬(interval ⊆ [0, 30]) | **True** arithmetic. The physical content "Newton fails the data" lives in Park's fit or in A3, not in this theorem. (Its ¬⊆ is weaker than disjointness in general; here the interval [42.9790, 42.9808] is also disjoint from [0, 30].) |
| 318–326 (s709 section docstring) | "…agreeing with the Park 2017 MESSENGER-ranging measurement at 1σ." | **Misdescribed.** |
| 339 (citing Park for the 1PN formula) | "the standard 1PN result … (Einstein 1915; see e.g. Misner-Thorne-Wheeler §40, Park et al. 2017)" | **Correct for Park.** Eq. (1) at β = γ = 1 gives 3GM n/(c²a(1−e²)), which is 6πGM/(c²a(1−e²)) per orbit. MTW is not checked. |
| 412–419 (`mercuryGRPrecession_matches_measured` docstring) | "GR agrees with the MESSENGER-ranging measurement at 1σ … the modern form of Einstein's 1915 Mercury test … reproduces the measured anomalous residual to within its experimental uncertainty" | **Misdescribed.** The statement `|GR − 42.9799| < 0.0009` is **true**; I re-did it in exact rationals and the margin is 0.000787. |
| 445–452 (bundle) | "Mercury perihelion (1859 classical)" | Names the historical test; minor. It is fixed by R6 and R8 since the bundle reuses the two theorems. |

### Other surfaces

| Surface | Claim | Status / action |
|---|---|---|
| `data/experiment-benchmark.json:1462` | Generated mirror of the `@experiment` block; display_name "Mercury perihelion residual (Park et al. 2017)", witness_level "stub" | Fix at source (L24), then regenerate with `scripts/extract-experiment-benchmark.py`. |
| `.references-db:19255` | Mirror of L144 | Regenerated from Lean source (`scripts/end-session.sh` step 2). |
| `.narratives-db:1662` | "Mercury's anomalous perihelion residual of 42.9799 +/- 0.0009 arcsec/century from MESSENGER spacecraft ranging" | Generated narrative. Regenerate or evict after the Lean fix; whether `scripts/generate-narratives.py` or `scripts/evict-stale-narratives.py` applies is **not checked**. State dotfile: main session only. |
| `.papers-db:1252` → `Papers/modules/PhysProof_Validation_CosmologyGravity_ClassicalAndPTATest.html` (PUBLISHED) | L98: "pins the residual at 42.9799 ± 0.0009 … a confirmation of GR at the 10⁻⁵ relative level". L161: "The MESSENGER residual is not consistent with any theory predicting a perihelion advance in [0, 30]". L168: "Newtonian gravity, even with all known perturbers, cannot account for Mercury's perihelion: the measured value lies more than ten standard deviations outside any such bound" | **Misdescribed and published.** The page is exported from `.papers-db` by `scripts/export-papers-html.py`. Replacement text is in R11. |
| `.file-confidence-shards/C.{md,json}`, `reports/file-confidence-20260508.md:3172` | "solar-system Mercury (43″/century, ranged via MESSENGER to 10⁻⁵ precision)"; "Physical realism: pass" | Audit snapshot, rated without the primary. Re-rate at the next file-confidence pass. No edit proposed. |
| `.empirical-slack-report.json:6187, 6322`; `.signature-registry`; `.sorry-db*`; `.s8xx-build*.log` | Machine mirrors | No prose claim of their own. |
| `JOURNAL/session-351.md:13,27`; `JOURNAL/session-709.md:44` ("agrees with Park 2017's MESSENGER residual 42.9799 ± 0.0009"); `session-351.svg`; `session-709{,.mobile}.svg`; `JOURNAL/activity-archive/activity-2026-07.log:18245`; `heartbeats.md:7708` | Historical records | **Do not edit.** `docs/SESSION-CONTINUITY.md` says: "Preserve historical journal/heartbeat/event text. A later result is an additive annotation". The s917 journal should carry the correction as an annotation. |
| `META/schmidhuber-scope-2026-10-04/maps/validation.md:35` | "NOTE: this is the ANOMALOUS RESIDUAL after subtracting Newtonian planetary perturbations — i.e. it IS the Newtonian model's prediction error, exactly the paper-S1 'deviations' datum." | **Wrong.** This map line seeded candidate c14 ("GR saves ~15 bits on this datum"). c14 was not landed. Any future `CompressionProgressTest` Mercury instance (merged.md Step 9) must use A3's 42.9779 Clemence-form difference, with its missing uncertainty labelled, or not use Mercury at all. |

## 3. Verdict: in between, nearer circular than a genuine test

**Why it is not a genuine GR-versus-measurement test.**
- The datum is GR's own 1/c² term (in PPN form), computed inside the fitted
  ephemeris. A GR formula agreeing with a GR-form term is guaranteed, up to
  two things:
  - (i) the fitted coefficient (2 − β + 2γ)/3;
  - (ii) evaluation conventions: Park's mean-orbit-plane numerical
    extraction over 1000–3000 CE versus the osculating-element analytic
    formula; and in-tree orbital literals with no sourced uncertainty
    (`maps/validation.md:40`).
- The `± 0.0009` band covers only (i). Item (ii) is unquantified.
- By A4, (ii) is plausibly about as large as the 0.00079 margin, or larger.
  So a 1σ "pass" at the 0.0009 level does not discriminate. (That last step
  is my inference, not checked against JPL's ephemeris.)
- By Q4, the paper itself says this number is not the Le Verrier/Clemence
  subtraction residual that the in-tree docstrings describe.

**Why it is not fully circular.**
- β is fitted to MESSENGER ranges, and γ is Cassini's measured value.
- Had the data pushed β away from 1, the row would have moved:
  β − 1 = 0.01 would shift it by about −0.14″ (Eq. (1), my arithmetic).
- So the comparison has some power, but only as an indirect,
  convention-contaminated check of (2 − β + 2γ)/3 ≈ 1.
- The clean form of that check is the source's own β against GR's β = 1
  (R12).

**Statement status.**
- Every Lean statement in the file is **true** and correctly proved.
- The defects are all descriptive: docstrings, a comment header, one
  `String` field, the `@experiment` display name, the reference quote, and
  the published module page.
- No statement change is required.
- The name `mercury_perihelion_residual` asserts a property the datum lacks.
  Renaming it would ripple through `.signature-registry`, the benchmark JSON,
  the empirical-slack report and the papers database. I recommend keeping
  the name and saying in its docstring that it is historical.

## 4. Proposed repairs (exact replacement text)

All Lean repairs (R1–R10) are docstring, comment or string-literal changes.
`#check` output and every theorem statement are unchanged. After landing,
regenerate the mirrors (benchmark JSON, `.references-db`, `.narratives-db`)
and re-export the module page.

**R1. L170, section header.**
Old:
```
/-! ## Mercury anomalous perihelion residual (Park et al. 2017) -/
```
New:
```
/-! ## Mercury perihelion: GR (gravitoelectric) term of the MESSENGER-fitted ephemeris (Park et al. 2017, Table 3) -/
```

**R2. L172–175, docstring of `mercury_perihelion_residual`.**
New:
```
/-- The gravitoelectric (Schwarzschild-like) contribution to Mercury's
    perihelion precession along its mean orbit plane,
    `42.9799 ± 0.0009 arcsec/Julian century` (Park, Folkner, Konopliv,
    Williams, Smith, Zuber, AJ 153, 121 (2017), Table 3).

    **What the number is (primary read in session 917).** A term COMPUTED
    in JPL's ephemeris fitted to MESSENGER ranging: the precession of the
    nominal integration minus that of an integration with the speed of
    light essentially infinite, with the Lense-Thirring and planetary GM
    contributions removed (Park et al., Section 4). It is evaluated at the
    fitted PPN `β` and the Cassini-constrained `γ`, so by Park's Eq. (1) it
    is GR's 1PN term scaled by `(2 − β + 2γ)/3`; its `± 0.0009` comes from
    the `β` and `γ` uncertainties only (Section 4). It is NOT a residual
    obtained by subtracting computed Newtonian perturbations from a measured
    total: Park et al. contrast their method with that subtraction
    (Section 4). The data-fixed figure in the same table is the total
    `575.3100 ± 0.0015″/century`. The declaration name is historical. -/
```

**R3. L177, `experimentName`.** String only; no proof reads it.
Old: `experimentName := "Mercury anomalous perihelion residual"`
New: `experimentName := "Mercury perihelion gravitoelectric (1PN) term, PPN-fitted"`

**R4. L24, `@experiment` display name.**
Old: `display_name: "Mercury perihelion residual (Park et al. 2017)"`
New: `display_name: "Mercury perihelion GR term, PPN-fitted (Park et al. 2017, Table 3)"`
Keep `theory_bound`, `theory_bound_name` and `pass`; they stay true. Then
regenerate `data/experiment-benchmark.json`.

**R5. L89, main-definitions bullet.**
New:
```
- `mercury_perihelion_residual` : Mercury perihelion GR (gravitoelectric) term of the MESSENGER-fitted ephemeris (Park 2017 Table 3; computed, not a residual)
```

**R6. L94–100, Physics context.** Replace the paragraph with:
```
Mercury's anomalous perihelion precession of approximately 43 arcseconds per
Julian century, after subtracting all known Newtonian planetary perturbations,
was one of Einstein's three classical tests of GR (1915). The GR prediction
is `42.98 arcsec/century`. Park et al. (2017) fit JPL's PPN ephemeris to
MESSENGER ranging and report the total precession `575.3100 ± 0.0015″/century`,
the PPN parameter `(β − 1) = (−2.7 ± 3.9) × 10⁻⁵` (with `γ` constrained to the
Cassini value), and a breakdown in which the gravitoelectric (GR) term is
`42.9799 ± 0.0009″/century`. That term is computed in the fitted model at the
fitted `β`, `γ`; it is not a measured residual, so comparing it with the GR
formula checks `(2 − β + 2γ)/3 ≈ 1`, not the existence of the anomaly.
```

**R7. L144, REFERENCES description line.** It is set as a quote, so make it
an accurate paraphrase:
```
  "Table 3: gravitoelectric (Schwarzschild-like) contribution 42.9799 ± 0.0009″/Julian century, computed in the MESSENGER-fitted PPN ephemeris; total precession 575.3100 ± 0.0015″/century; (β − 1) = (−2.7 ± 3.9) × 10⁻⁵ (abstract; Table 1 prints −2.6 ± 3.9)."
```

**R8. L293–294, falsifier header.**
New:
```
/-! ## Falsifier: the fitted GR (1/c²) term lies far outside [0, 30] ″/century.
    Newtonian gravity contributes 0 to this term by construction (the term is
    the finite-c minus infinite-c difference of the ephemeris), so the theorem
    below is the in-model form of "Newton fails". Its data-side support is
    Park et al.'s fit, in which `β − 1 = (−2.7 ± 3.9) × 10⁻⁵`; with `γ` near 1,
    cancelling the term in Eq. (1) would need `β ≈ 4`. The Le Verrier-form
    figure is Table 3's total minus its non-relativistic rows,
    `575.3100 − 532.3321 = 42.9779″/century`; Park et al. print no uncertainty
    for that difference. -/
```

**R9. L325–326, s709 section docstring.**
Old: `kernel-checked rational, agreeing with the Park 2017 MESSENGER-ranging measurement at 1σ.`
New:
```
kernel-checked rational, within 0.0009″ of the gravitoelectric term of Park
et al.'s MESSENGER-fitted ephemeris (Table 3); see
`mercuryGRPrecession_matches_measured` for what that comparison does and does
not test.
```

**R10. L412–419, docstring of `mercuryGRPrecession_matches_measured`.** The
name and statement are kept.
New:
```
/-- **The derived 1PN value lies within 0.0009″ of Park et al.'s fitted GR
    term.** The analytic GR prediction (`β = γ = 1`, the in-file elements,
    `42.98069″/century`) is within `0.0009` of the gravitoelectric term
    `42.9799` in Park et al. 2017, Table 3 — i.e.
    `|GR_derived − value| < uncertainty`, margin `≈ 0.00079″`.

    **Scope (primary read in session 917).** Park's term is not a measured
    anomalous residual. It is the same 1/c² term computed in JPL's
    MESSENGER-fitted PPN ephemeris at the fitted `β` and Cassini `γ`, and its
    `± 0.0009` propagates only the `β`, `γ` uncertainties. The agreement
    therefore checks (i) that the analytic formula on these elements
    reproduces JPL's numerically isolated term to `≈ 2 × 10⁻⁵` relative, and
    (ii) that `(2 − β + 2γ)/3` is close to 1. It is not Einstein's 1915 test
    (measured total minus computed Newtonian perturbations), and the margin
    is of the same order as convention differences not quantified here
    (mean-orbit-plane numerical extraction versus osculating-element formula;
    the solution's nominal `γ`). The direct GR test this source supports is
    its fitted `(β − 1) = (−2.7 ± 3.9) × 10⁻⁵`. -/
```

**R11. Published module page**
(`Papers/modules/PhysProof_Validation_CosmologyGravity_ClassicalAndPTATest.html`,
exported from `.papers-db` by `scripts/export-papers-html.py`; the main
session edits the `.papers-db` entry or regenerates it).

- **Line 98, last sentence.**
  Old: "The modern measurement, from ranging to the MESSENGER orbiter, pins the residual at $42.9799 \pm 0.0009$ arcsec/century (Park et al. 2017), an order-of-magnitude improvement on Le Verrier and a confirmation of GR at the $10^{-5}$ relative level."
  New: "The modern analysis (Park et al. 2017) fits JPL's planetary ephemeris, in parametrized post-Newtonian (PPN) form, to ranging data from the MESSENGER orbiter. It reports a total perihelion precession of $575.3100 \pm 0.0015$ arcsec/century, and a breakdown in which the general-relativistic (gravitoelectric) term is $42.9799 \pm 0.0009$. That term is computed inside the fitted model at the fitted PPN parameters, so its agreement with $42.98''$ checks $(2-\beta+2\gamma)/3 \approx 1$ rather than re-measuring Le Verrier's residual. The direct test of GR in the same paper is $\beta - 1 = (-2.7 \pm 3.9)\times 10^{-5}$, consistent with GR's $\beta = 1$."
- **Line 161.**
  Old: "The MESSENGER residual is <em>not</em> consistent with any theory predicting a perihelion advance in $[0, 30]$ arcsec/century."
  New: "The fitted gravitoelectric term of Park et al. is <em>not</em> consistent with any prediction window in $[0, 30]$ arcsec/century for that term."
- **Line 168, last two sentences.**
  Old: "The lemma is therefore a faithful encoding of the historical fact that Newtonian gravity, even with all known perturbers, cannot account for Mercury's perihelion: the measured value lies more than ten standard deviations outside any such bound, and the formal proof certifies the exclusion at the level of exact arithmetic."
  New: "Newtonian gravity contributes zero to this term by construction (it is the difference between finite- and infinite-speed-of-light integrations), so the lemma is the in-model form of the historical fact; the formal proof certifies the exclusion as exact arithmetic. The data-side evidence is the PPN fit itself. In Le Verrier's form it is Table 3's total minus its non-relativistic rows, $575.3100 - 532.3321 = 42.9779$ arcsec/century; no uncertainty is printed for that difference."

**R12. Optional addition: a test the source actually supports.** Add this to
`ClassicalAndPTATest.lean` after `mercuryGRPrecession_matches_measured`,
with `#check` lines. It is verbatim from `closeout/mercury_beta_check.lean`,
which compiled lock-free with **0 errors and 0 warnings**; `#print axioms`
gives `[propext, Classical.choice, Quot.sound]`. Output is in
`closeout/mercury_beta_check.out`.
```
/-- PPN parameter β from MESSENGER ranging, as `β − 1`:
    `(−2.7 ± 3.9) × 10⁻⁵` (Park et al. 2017, abstract and Section 5; Table 1
    prints `−2.6 ± 3.9`). Estimated by least squares jointly with the solar
    `J₂`, with γ constrained to the Cassini value `(γ − 1) = (2.1 ± 2.3) × 10⁻⁵`
    (Bertotti et al. 2003) and the solar angular momentum to helioseismology,
    both as consider parameters (Park et al. 2017, Section 3). GR predicts
    `β − 1 = 0`. -/
def park2017_ppn_beta_minus_one : Measurement where
  experimentName := "PPN beta from MESSENGER ranging (beta - 1)"
  source := "Park, Folkner, Konopliv, Williams, Smith, Zuber, AJ 153, 121 (2017)"
  doi := "10.3847/1538-3881/aa5be2"
  year := 2017
  value := -27 / 1000000 -- −2.7 × 10⁻⁵
  uncertainty := 39 / 1000000 -- ± 3.9 × 10⁻⁵
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **GR's `β = 1` lies within 1σ of the MESSENGER-fitted β.** The GR value
    `β − 1 = 0` is within the published one-sigma interval of Park et al.
    2017. Scope: a test inside the PPN framework, with γ supplied by Cassini;
    the fit is joint with the solar `J₂`. -/
theorem gr_ppn_beta_within_1sigma_park2017 :
    |(0 : ℝ) - (park2017_ppn_beta_minus_one.value : ℝ)| <
      (park2017_ppn_beta_minus_one.uncertainty : ℝ) := by
  simp only [park2017_ppn_beta_minus_one]
  rw [abs_lt]
  constructor <;> norm_num
```
- **Control.** The check file includes a mutant (β − 1 = −5.0 ± 3.9 × 10⁻⁵)
  for which the negated comparison is proved. So the comparison form can
  fail on other data; it is not true for every input.
- **Honest-count label.** Genuine as arithmetic, data-agrees register, thin:
  a literal compared with GR's literal 0, inside PPN.
- **No `@experiment` entry proposed.** `consistentWith` means "interval ⊆
  bound", which cannot hold for a point prediction. Any band added for the
  dashboard would be invented.

**Not proposed:** renaming `mercury_perihelion_residual` or
`mercuryGRPrecession_matches_measured`; changing any statement; deleting
`newtonian_mercury_falsified`. All are true. The defect is what their prose
says they mean.

## 5. Not checked / caveats

- **Nominal γ.** Park does not state whether the solution's nominal γ is 1
  or 1 + 2.1 × 10⁻⁵. A4's two cases bracket this.
- **A4 is an inference.** It assumes Park's numerically isolated term scales
  exactly as Eq. (1). Not checked against JPL's ephemeris.
- **In-tree orbital literals.** The sources and uncertainties of a, e, T and
  GM in the file are inherited (`maps/validation.md:40`) and not re-checked
  by me.
- **Possible convention offset.** Whether the in-tree mean elements versus
  Park's mean-orbit-plane extraction account for the 0.0012–0.0018 offset
  is not checked.
- **Le Verrier 1859.** His value and precision are not checked. R6 and R11
  drop the "order-of-magnitude improvement" comparison rather than repair it.
- **β discrepancy inside the paper.** The abstract and Section 5 give −2.7;
  Table 1 gives −2.6 (both ± 3.9). R12 uses the abstract value and names
  Table 1's.
- **Out of scope.** The `dimension` field (dimensionless versus 1/time), and
  the general weakness of the ¬⊆ falsifier form. Both are flagged, not
  proposed.
- **Downstream regeneration.** Whether `.narratives-db` regenerates
  automatically after the Lean docstring change is not checked.

## Files written by this role

- `closeout/park2017_aj153_121_iop.pdf`: the primary (publisher PDF, FETCHED).
- `closeout/park2017_aj153_121_iop.txt` and `closeout/park2017_aj153_121_iop.layout.txt`: pdftotext output.
- `closeout/mercury_beta_check.lean` and `closeout/mercury_beta_check.out`: lock-free check of R12 plus the A2/A3 bookkeeping.
- `closeout/mercury_research.md`: this report.

## Checkpoint log

- CP0: read `c14_fidelity.md` F6, `critic.md` CP8, and `ClassicalAndPTATest.lean` lines 167–470. Started the primary-source search.
- CP1: PRIMARY FETCHED from IOPscience (publisher PDF; HTTP 200; 1,439,401 bytes; sha256 above). The MIT DSpace copy returned a WAF stub (HTTP 405), which I deleted. 42.9799 ± 0.0009 is the Table 3 "Gravitoelectric (Schwarzschild-like)" row: a COMPUTED contribution of the PPN-fitted ephemeris (finite-c minus c → ∞), with uncertainty from β (MESSENGER) and γ (Cassini) only. The Table 3 rows sum exactly to 575.3100.
- CP2: git grep of every use done: the Lean file, the published module page, `data/experiment-benchmark.json`, `.references-db`, `.narratives-db`, `.papers-db`, `.empirical-slack-report.json`, `.file-confidence-shards`, `maps/validation.md:35`, and the historical JOURNAL and heartbeat records.
- CP3: `closeout/mercury_beta_check.lean` compiled lock-free with 0 errors and 0 warnings; axioms are propext, Classical.choice and Quot.sound.
- CP4: pages 1, 4 and 6 of the PDF read as images to confirm Eq. (1), Table 1 (−2.6 ± 3.9) and Table 3 with the GE-method paragraph. Report written.

DONE
