# Mercury skeptic — session 917 checkpoint

Role: independently establish from the primary source what Park et al. 2017
(AJ 153:121) reports as 42.9799 +- 0.0009 arcsec/century, and try to REFUTE
the reader's reading (closeout/mercury_research.md) and proposed repair.

## Progress

- [start] checkpoint file created.
- [M1] Independent fetch attempted 2026-10-05: IOP PDF (curl, two header sets) -> Radware bot-manager captcha (HTML, 14,367 B);
  IOP article HTML via WebFetch -> 302 to validate.perfdrive.com captcha; MIT DSpace repository copy (both bitstream paths) ->
  AWS WAF captcha / 405; Wayback snapshots of both (20240731201905 IOP, 20220706224949 MIT) -> HTTP 429 after retries;
  Unpaywall/Semantic Scholar list only those two hosts; NTRS: no record. So I could NOT obtain an independent copy of the bytes.
  Fallback: I read the reader's on-disk PDF bytes myself (NOT the reader's quotes or .txt): sha256 24fb2153...380b,
  1,439,401 B, pdfinfo Creator "IOPP", Subject "The Astronomical Journal, 153(2017) 121. doi:10.3847/1538-3881/aa5be2",
  CreationDate 2017-02-21 (= the paper's publication date), 7 pages. My own pdftotext + 200-dpi page renders of p.1 Eq.(1),
  p.4 Table 1, p.6 Table 3. Provenance: publisher-generated IOP PDF; the bytes' fetch is the reader's, the reading is mine.
- [M2] Read the PDF myself. CONFIRMED against page images: Table 3 (p.6) row "Gravitoelectric (Schwarzschild-like) 42.9799 +- 0.0009",
  "Total 575.3100 +- 0.0015", 19 rows, sum exactly 575.3100 (my Decimal sum). Eq.(1) p.1 (2-b+2g)GM n/(c^2 a(1-e^2)) with no /3.
  Table 1 (p.4) Total (b-1)x10^5 = -2.6 +- 3.9; abstract + Sec.5 print -2.7 +- 3.9. All eight reader quotes are verbatim and on the
  pages stated. Sigma propagation sqrt(3.9^2+4*2.3^2)e-5/3*42.98 = 0.000864 (mine) matches.
- [M3] Skeptic findings so far (details in Findings below):
  (a) Sec.2 p.3 says "we constrain the value of gamma to the Cassini experiment value" -> reader's "Park does not say" understated.
  (b) "Le Verrier-form 42.9779" mislabelled: 575.3100-532.3321 subtracts solar oblateness too; it equals GE+LT IDENTICALLY by the
      table's own sum. Planets+asteroids only (Park's own description of Clemence: "computed planetary effects") gives 43.0065.
      No subtraction of Table 3 rows from Table 3's total yields an independent residual.
  (c) +-0.0015 on the total is, per Park p.6, "simply the root-sum-square of the uncertainties shown in Table 3".
  (d) Analytic formula at beta=gamma=1 with 3 standard element sets: 42.98058-42.98071 (spread 5e-6 rel). Park's GE row is BELOW
      it by 0.0007-0.0018 under every reading of which beta/gamma the nominal ephemeris carries; cause not identified.
  (e) In-file sites reader missed: L9 "strong-field GR" (Mercury is 1PN weak-field), L64-67 PLAIN gloss, L128-137 NARRATIVE
      (containment direction reversed), L378-383 "first-principles", L10 "radar ranging". Downstream consumers missed:
      META/audit-2026-09-03 U58 "VERIFIED (IOP abstract)" (abstract does not print 42.9799), the Schmidhuber claim register
      (register_implement.md bridge anchor; merged.md rows 3/26, compiled_paper.md row 3), .proof-atlas detail JSON.
- [M4] Independent corroboration FETCHED by me: (i) INSPIRE-HEP API record 2736448, abstract sourced "IOP": no 42.9799 in it;
  prints total 575.3100 +- 0.0015 and J2 (beta MathML dropped). (ii) A. Yahalom, arXiv:2205.03228v1 (sha256 10a73ee4...345a),
  Table 1 reproduces Park's grouping: "Gravitational tugs of other solar bodies 532.3035 / Oblateness of the Sun 0.0286 /
  General Relativity effect (Schwarzschild - like) 42.9799 / Lense-Thirring -0.0020 / Total predicted 575.31".
  (iii) Folkner et al. 2014, IPN PR 42-196 (DE430/431), https://ipnpr.jpl.nasa.gov/progress_report/42-196/196C.pdf
  (sha256 76df7694...196f): Sun GM = 132712440041.939400 km^3/s^2. (iv) JPL SSD approx_pos.html (Standish) Mercury
  Table 1 a=0.38709927 AU, e=0.20563593, Ldot=149472.67411175 deg/cy; Table 2 a=0.38709843, e=0.20563661.
- [M5] Re-ran reader's closeout/mercury_beta_check.lean lock-free (copy in my scratchpad): 0 errors, 0 warnings, axioms
  [propext, Classical.choice, Quot.sound]. In-tree precedent PrecisionGRTest.lean:35-47 / :284-286 (ppn_beta, value=beta,
  band [0.999,1.001], @experiment present) contradicts the reader's stated reason for no @experiment on R12.

## Findings (skeptic)

VERDICT: the reader's core reading SURVIVES. 42.9799 +- 0.0009 is Table 3's GE row, a computed contribution isolated in
JPL's MESSENGER-fitted PPN ephemeris; its +- covers beta (MESSENGER) and gamma (Cassini) only; Park contrasts it with
Clemence's subtraction; every in-tree Lean statement is true and the defects are descriptive. I could not refute any of
these. Corrections and omissions:

1. gamma nominal value. Reader: "Park does not say whether the nominal gamma is 1 or 1 + 2.1e-5". Sec.2 p.3: "Instead, we
   constrain the value of gamma to the Cassini experiment value." Not a printed nominal, but the wording favours 1+2.1e-5.
2. "-2.7 vs -2.6: the paper disagrees with itself" -> say "prints -2.7 (abstract, Sec.5) and -2.6 (Table 1, Total); the
   paper does not explain the difference" (a rounding difference of an unprinted value is possible; not checked).
3. "Le Verrier-form difference 575.3100 - 532.3321 = 42.9779" is mislabelled. 532.3321 includes solar oblateness (0.0286);
   Park describes Clemence's method as subtracting "the computed planetary effects". Table 3's rows sum to its total
   exactly, so total minus Newtonian rows is IDENTICALLY GE + LT = 42.9779 (planets+asteroids only: 43.0065). No
   subtraction inside Table 3 yields an independent residual. The reader's own check file says this correctly
   ("equals GE + LT"); R8's wording must match it, and no Measurement should be built on 42.9779.
4. "The figure the paper treats as data-fixed is the total, 575.3100 +- 0.0015": the value claim is Park's (Sec.4 p.4,
   "unique, within uncertainties"), but the +-0.0015 is "simply the root-sum-square of the uncertainties shown in Table 3"
   (p.6), and the total is itself extracted numerically (quadratic + 14 periodic terms, 1000-3000 CE) from the fitted
   ephemeris. Say both.
5. Offset numbers are conditional. Eq.(1) at beta=gamma=1 with in-tree literals 42.98069; with fetched Standish elements
   42.98048-42.98072 (spread ~5.6e-6 relative). Park's row is below every one of these:
   - by 0.0006-0.0008 if the row were at beta=gamma=1;
   - by 0.0010-0.0012 at fitted beta with gamma = 1;
   - by 0.0016-0.0018 at fitted beta with Cassini gamma (the reading Sec.2 and Sec.3 favour).
   So "Park's own beta=gamma=1 value is 42.9789-42.9795" holds only under the fitted-beta reading. The conclusion
   survives every reading: the convention offset is >= 0.0006, comparable to or larger than the 0.00079 margin, so the
   1-sigma pass does not discriminate. Sharper: at Park's own fitted parameters, Eq.(1) with the in-tree literals gives
   42.98168 (gamma Cassini) or 42.98108 (gamma = 1), which is 0.0012-0.0018 (1.3-2 sigma) above the row. The in-tree
   "1 sigma agreement" exists only because GR's beta=gamma=1 value is compared with a row computed at fitted beta.
   Cause of the offset not identified.
6. In-file sites the reader missed (ClassicalAndPTATest.lean): L9 desc "Three independent tests of strong-field GR —
   Mercury perihelion" (1PN weak field; GM/(c^2 a) = 2.5e-8, my arithmetic; the module page L88 itself says
   "weak-field"); L10 relevance "modern radar ranging has driven the precision to milli-arcsecond level" (reader: "leave
   it"; I disagree: MESSENGER is radiometric spacecraft ranging per Park's abstract, and placed after "43'' anomalous" the
   clause repeats the conflation); L64-67 PLAIN ("old pre-Einstein band ... never catch the planet's needle"); L128-137
   NARRATIVE ("published uncertainty interval contains a GR-consistent prediction window", the wrong way round:
   Consistency.lean:113 consistentWith := m.interval ⊆ bound); L378-383 "derived first-principles perihelion advance"
   (the s709 honest-scope note L339-344 says the formula is cited); L345-350 GM = 1.32712440018e20 labelled "JPL DE430",
   but DE430 (FETCHED) is 1.32712440041939e20 (numerically irrelevant at 1.8e-10, but a wrong attribution).
7. Published page sites missed (Papers/modules/...ClassicalAndPTATest.html): L88 "measured today to milli-arcsecond
   precision by radar ranging"; L118 "Mercury's residual is 429799 / 10000"; L131 "contains the MESSENGER residual"; L94
   "After Le Verrier's 1859 analysis ... a residual ... about 43'' per century" (Le Verrier's own figure was about 38'',
   from memory, NOT checked).
8. Downstream consumers missed:
   (a) META/audit-2026-09-03/raw/findings/U58__empirical.progress.md:19 "Park 2017 42.9799±0.0009: VERIFIED (IOP
       abstract)". The abstract does not contain 42.9799: I read it in the PDF and in INSPIRE's IOP-sourced abstract. The
       stamp is unsupported. Annotate it in the s917 journal and leave the historical file unedited.
   (b) The Schmidhuber claim register: register_implement.md lists mercury_perihelion_residual among its bridge anchors;
       design/merged.md rows 3 and 26 and design/compiled_paper.md row 3 anchor "GR ... explains deviations from Newton's
       predictions" and "discovery" on it. The datum is GR's own term in the fitted ephemeris, and Newton's value for
       this row is 0 by construction. It cannot anchor an observed deviation from Newton. Any register or paper row
       that cites it needs the corrected description. The data-side anchor is the beta fit (R12), which holds only
       within PPN. The c14 "15 bits" figure is log2 of the row over its beta/gamma-propagated sigma, not of a Newtonian
       residual.
   (c) .proof-atlas/detail-8ffaf3cc792c-d7.json mirrors the docstrings (generated). .work/golden/* (gitignored) holds
       snapshots of the references and narratives; I did not check whether any test reads them.
9. Names. "No rename" leaves three identifiers asserting the misreading: mercury_perihelion_residual,
   newtonian_mercury_falsified and mercuryGRPrecession_matches_measured. A docstring saying "the name is historical" is
   the pattern memory notes name_asserts_a_property and disclaimer_is_not_a_fix warn against. Options: rename and keep
   @[deprecated] aliases for the old names, or keep the names and list them as known misnomers in the register and
   journal. This is the main session's call; I do not insist.
10. R12 adjustments. The stated reason for omitting @experiment is refuted by PrecisionGRTest.lean's ppn_beta and
    PPNBetaTest (house band [0.999, 1.001], value = beta). Better: use the house parametrization (beta, not beta - 1),
    place it beside or cross-reference PrecisionGRTest.ppn_beta (LLR, beta - 1 = (4.1 ± 7.8)e-5), keep the sharper
    |1 - beta| < sigma theorem, and if @experiment is omitted, give the honest reason: the house band would be about 25
    sigma wide. Mark Bertotti 2003 "as quoted by Park" (it is not in the reader's FETCHED list). Note, not checked: Park
    p.3 calls Williams et al. 2004 (1.2 ± 1.1)e-4 "the current best estimate", which differs from the in-tree LLR value.
    R12 compiles clean (re-run M5).

DONE
