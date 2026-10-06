# Mercury repair stager — checkpoint (session 917)

- CP0 2026-10-05T17:20:08-06:00: read ClassicalAndPTATest.lean (582 lines), mercury_research.md, mercury_beta_check.lean. Starting skeptic read + source verification.
- CP1 2026-10-05T17:21:28-06:00: verified in Park PDF text: no "radar" anywhere (abstract: "radiometric range measurements"); Williams 2004 "current best estimate" p.3; RSS sentence p.6. Consistency.lean:113 consistentWith := interval ⊆ bound (NARRATIVE direction reversed, confirmed). PrecisionGRTest ppn_beta has @experiment band [0.999,1.001] (confirmed). FETCHED DE430 IPN PR 42-196 myself: HTTP 200, 3651368 B, sha256 76df7694...196f (same bytes as skeptic).
- CP2 2026-10-05T17:24:59-06:00: staged Lean copy edited (descriptive only). Compiling lock-free now.
- CP3 2026-10-05T17:26:47-06:00: staged ClassicalAndPTATest.lean compiles lock-free 0 errors 0 warnings (also replaced deprecated push_neg -> push Not, pre-existing warning at tracked L572). checks/mercury_docstring_numbers_check.lean 0/0 (all docstring numbers kernel-checked; Table 3 rows re-read from layout text). optional/R12_park2017_ppn_beta.lean 0/0, axioms [propext, Classical.choice, Quot.sound]. Next: published page + papers-db record staging.
- CP4: published page + .papers-db record staged via staging/mercury/apply_page_repairs.py (8 exact-once replacements, P1-P8; HTML tag balance identical to tracked). Final staged Lean recompile 0 errors 0 warnings. Tracked files unmodified (git status clean; base HEAD 00d707139, tracked Lean sha256 ef504f9f..., page sha256 c6e4c85e...).

## Result

**Verdict (both readers agree, stager re-verified against the FETCHED PDF text):** 42.9799 +- 0.0009 is Park et al. 2017 Table 3's "Gravitoelectric (Schwarzschild-like)" row, a term COMPUTED in the MESSENGER-fitted PPN ephemeris. It is not a measured anomalous residual. Every Lean statement in the file is true; the defects are descriptive. Repair is therefore descriptive only.

### Staged files (tracked paths mirrored under staging/mercury/)
- `PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean`: compiles lock-free, 0 errors, 0 warnings (`ClassicalAndPTATest.compile.out`; diff in `ClassicalAndPTATest.lean.diff`).
- `Papers/modules/PhysProof_Validation_CosmologyGravity_ClassicalAndPTATest.html` (diff: `ClassicalAndPTATest.html.diff`) plus `papers-db.ClassicalAndPTATest.record.json`, the same edits applied to the `.papers-db` record. The record keeps its old `input_hash`. Whether the papers generator regenerates the page from scratch after the Lean change has not been checked. If it does, these edits are lost, so land through the record or re-apply the script.
- `checks/mercury_docstring_numbers_check.lean` (+ `.out`): kernel-checks every number in the staged docstrings. Compiles with 0/0.
- `optional/R12_park2017_ppn_beta.lean` (+ `.out`): an OPTIONAL β Measurement and GR-within-1σ theorem, using the house parametrization. Compiles with 0/0. Axioms are [propext, Classical.choice, Quot.sound]. It includes a mutant control. It is not part of the minimal repair.

### Statement changes
- Theorem statements: NONE changed. Names: NONE changed.
- Definition body: in `mercury_perihelion_residual`, the `experimentName` String changes from "Mercury anomalous perihelion residual" to "Mercury perihelion gravitoelectric (1PN) term, PPN-fitted (Park 2017 Table 3)". No proof reads this field. Type, value and uncertainty are unchanged.
- Proof-only change: in `gw170817_total_mass_floor_derived`, `push_neg` becomes `push Not`. This clears the one pre-existing deprecation warning, at tracked L572.
- Comment-code-stripped diff confirms that these are the only two non-comment changes.

### Downstream users of changed declarations
- Tracked Lean: none outside this file.
- META probes use `value`/`uncertainty` and the unchanged theorems, so they are unaffected: `META/schmidhuber-scope-2026-10-04/probes/{c14,c14_skeptic_checks,design_physics_bridge_01_mercury,validation_01_mercury_bits}.lean`.
- Generated mirrors to regenerate after landing:
  - `data/experiment-benchmark.json` (display_name)
  - `.references-db` (REFERENCES line)
  - `.narratives-db:1662`
  - `.module-header-report.json:10167` (section heading)
  - `.proof-atlas` detail JSON
  - `.sorry-db` bodies

### Disagreements and how they were staged
- **L10 `@dashboard` relevance "radar ranging ... milli-arcsecond (Park et al. 2017)".** The reader says leave it; the skeptic says change it. Left unedited, with a `-- NOTE` comment in the staged file. Stager finding: "radar" does not occur in Park's text; the abstract says "radiometric range measurements". The same issue appears on published page L88 ("milli-arcsecond precision by radar ranging"), which was also left unedited.
- **"Le Verrier-form 42.9779".** The skeptic's correction is adopted, because the reader's own check file supports it. Table 3's rows sum to its total exactly, so total minus the non-relativistic rows is GE+LT = 42.9779 identically (43.0065 if solar oblateness is kept). No independent residual is available and no Measurement was built on it.
- **"Park does not say" nominal γ.** Staged as "the paper does not print the β, γ used for this row; Section 2: 'we constrain the value of γ to the Cassini experiment value'", which both readers support.
- **β −2.7 vs −2.6.** Staged as "abstract and Section 5 print −2.7; Table 1 prints −2.6". The "disagrees with itself" wording was dropped.
- **Offset numbers.** Kernel-checked here at Eq. (1) scaling with the in-file elements:
  - the in-file value is 42.98069 and the margin is in (0.00078, 0.00079);
  - at fitted β with γ=1, the offset is in (0.00117, 0.00118), about 1.3σ;
  - at fitted β with Cassini γ, the offset is in (0.00177, 0.00178), about 2.0σ.
  - Both scaled values are outside 1σ. The cause of the offset is not identified.
- **R12 parametrization and `@experiment` reason.** The house β convention is used. `@experiment` is omitted, because the house band [0.999, 1.001] is more than 25σ wide. The reader's "cannot hold for a point prediction" reason is refuted by `PrecisionGRTest.ppn_beta` and is not used.
- **Names.** The task fixes the names, so they are kept. Each of the three docstrings carries a "Known misnomer" paragraph, and the rename-with-@[deprecated]-alias decision is left to the main session. The skeptic's caution applies (memory: name_asserts_a_property, disclaimer_is_not_a_fix).

### Edits only one reader raised (in-tree facts, verified by the stager, uncontested)
- **L9 "strong-field GR"** now reads "GR in different regimes ... weak-field, first post-Newtonian".
- **PLAIN gloss.** The falsifier sentence and the containment direction are fixed, a breaks clause is added, and confidence goes from 80 to 70.
- **NARRATIVE containment direction.** `consistentWith := interval ⊆ bound`, Consistency.lean:113.
- **"first-principles".** Replaced with "cited 1PN formula", matching the file's own honest-scope note.
- **GM_⊙ attribution.** The in-file 1.32712440018e20 is NOT the DE430 value. FETCHED by the stager: IPN PR 42-196 Table 8, Sun 132712440041.939400 km³/s², sha256 76df7694...196f, saved as closeout/de430_ipnpr_42-196C.pdf. The value is kept; the attribution now reads "source not re-checked". The difference is 1.80e-10 relative and is kernel-checked.
- **Published page.** L118 and L131 ("residual" mislabel) and the L184 bundle wording are fixed, and a scope-section clause is added.

### Not staged (main session)
- **Published page L190, Scope section.** It says the module does "not ... compute the 42.98″ prediction". That has been stale since s709, which added `mercuryGRPrecession_arcsec_per_century`. Neither reader raised it; it was found by the stager.
- **Page L94 "Le Verrier's 1859 ... about 43″".** The skeptic recalls about 38″ from memory. Not checked; left.
- **Historical records: annotate in the s917 journal, do not edit.** These are JOURNAL s351/s709, heartbeats.md:7708, and the META/audit-2026-09-03 U58:19 "VERIFIED (IOP abstract)". That stamp is unsupported: the abstract does not print 42.9799.
- **Claim register rows that cite this datum must be re-described** before the register lands. These are design/merged.md rows 3/26, compiled_paper.md row 3, the register_implement.md anchor list, and maps/validation.md:35. The c14 "15 bits" figure is log2(row/σ_βγ).
- **Other open items:**
  - file-confidence re-rating;
  - the `dimension` field (dimensionless vs 1/time);
  - Park p.3 calling Williams et al. 2004 (1.2±1.1)e-4 "the current best estimate" next to the in-tree LLR β (Williams 2012). This is a citation-context note only; not checked further.

DONE
