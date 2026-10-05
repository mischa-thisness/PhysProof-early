# c14 fidelity / duplication / novelty checkpoint (2026-10-04)
Target: META/schmidhuber-scope-2026-10-04/probes/c14.lean

## F1 paper quotes located (sicejl_48_21.txt)
- S1, lines 24-27 right column: "Einstein's general relativity theory yields additional compression progress as it compactly explains many previously unexplained deviations from Newton's predictions."
- S3.7 line 182-183: "An unusually large compression breakthrough deserves the name discovery."
- S3.8 lines ~219-221: "any objective theory of what is good art must take the subjective observer as a parameter"

## F2 in-tree duplicate search: none found
Searches over PhysProof/ (git grep -i): "bits saved|bitsSaved|compression progress|compressionProgress|residualBits|discovery_bits|signal.to.noise|two.part"; "dlReal|fitDescriptionLength|logPlus" outside ParetoMDL.lean; "mercury" outside ClassicalAndPTATest.lean (only GaiaSimulation mass hits); "newton.*predict|lookup.table|observer.relative".
No theorem compares two theories' description length on a Measurement. Nearest: Mercury agreement mercuryGRPrecession_matches_measured (ClassicalAndPTATest.lean:421) and gr_prediction_not_mem_hulse_taylor_1sigma (PrecisionGRTest.lean:407) - reused, not duplicated.

## F3 fidelity verdict: ADJACENT (with one about-the-paper-not-in-it half)
- S1 sentence is qualitative ("additional compression progress", "many ... deviations"); it names no datum, no bit count, no resolution. c14 instantiates it on ONE deviation (Mercury) plus Hulse-Taylor, in a residual-bit convention (AI Feynman dlReal) the paper does not use. The paper's compressor cost is program length / code under a predictor; dlReal is by its own file "not derived from a coding theorem" (ParetoMDL.lean:76-77, read). So: an illustration of S1, not S1 compiled.
- S3.7 "unusually large compression breakthrough deserves the name discovery": paper's own example there is NEWTON's law on falling apples (lines 183-187), not GR on Mercury. c14 has no threshold for "unusually large"; calling 15 bits "a discovery" is the candidate's gloss.
- S3.8 observer parameter: the paper's observer is a compressor with a learning state (prior knowledge + learning algorithm). c14's "observer" is a measurement resolution ε plus a model-cost offset. That is a different parameter. mercury_discovery_is_observer_relative is true of ε, not of Schmidhuber's O. Adjacent at best.
- progress_without_consistency / consistency_without_progress: the paper never mentions interval consistency or Popper. This half is about-the-paper-not-in-it (a PhysProof-internal comparison). No fault in the paper is claimed by c14, so nothing to test charitably.

## F4 Mathlib overlap: none as a statement; ingredients only
Real.logb_div (Log/Base.lean:87), Real.logb_le_logb (:189), Real.logb_lt_logb (:197). No Mathlib description-length or Measurement content. Generic lemmas (residualBitsSaved_eq, antitone, two_part_progress_iff) are 3-10 line consequences; not one-liners from a single Mathlib lemma. No probe compiled by me for this (not needed).

## F5 prior art: NEW PACKAGING of textbook/folklore
- Two-part MDL comparison (new model wins iff extra model bits < data bits saved): textbook MDL (Rissanen; Grunwald 2007 - both unfetched, from memory; lit/prior_art.md:171 marks Rissanen 1986 content unfetched).
- Bits saved at resolution sigma ~ log2(signal/noise): the Gaussian-channel / fixed-precision coding heuristic, folklore; in-tree Shannon-Hartley mention at Validation/InformationTheoryBenchmarksTest.lean:10.
- dlReal convention: Udrescu-Tan et al., AI Feynman 2.0, arXiv:2006.10782 (abstract fetched via arXiv API: title/authors/NeurIPS 2020 confirmed; the section-2 formula not re-fetched).
- "Progress vs consistency are independent": standard MDL-vs-falsification point; lookup-table = memoriser, known (lit/prior_art.md:224-227).
- Not found (not searched on the web: WebFetch/WebSearch hit session limit): a prior statement of Mercury's bit value by resolution. The specific numbers are new only as arithmetic on in-tree literals.

## F6 numbers
- Hulse-Taylor 0.9983 +- 0.0016: VERIFIED. arXiv:1606.02744 abstract (fetched via export.arxiv.org API): "is 0.9983 pm 0.0016". ApJ 829, 55 journal ref itself unfetched (arXiv comment says "Accepted by APJ").
- Park 2017 bibliographic record: VERIFIED via Crossref (doi 10.3847/1538-3881/aa5be2, AJ 153, 121, Park/Folkner/Konopliv/Williams/Smith/Zuber).
- 42.9799 +- 0.0009 arcsec/century: UNVERIFIED. Not in the abstract. The abstract's only precession figure is "total precession rate of Mercury's perihelion as 575.3100 +- 0.0015''/century". Body/table unfetched (IOP fetch blocked by tool limit; one web search for "42.9799" returned nothing). CAUTION (from memory, unverified): in Park's table 42.98 is the estimated Schwarzschild-like GR CONTRIBUTION computed with fitted PPN beta, gamma, i.e. a model-dependent term, not an independently measured "anomaly after subtracting Newton". If so, (a) the in-tree docstring ClassicalAndPTATest.lean:172-175 mislabels it, and (b) "GR saves 15 bits on this datum" is partly circular: the datum was produced assuming a PPN-GR framework. This must be checked against the paper body before any landing.
- Newton's 0 (both data): NOT a measurement; stipulated named defs. Prose only under Measurement discipline. For Hulse-Taylor, "Newton predicts ratio 0" means "no orbital decay", fine as normalisation but stipulated.
- 15, 16, 23, 24, 8, 9, 1/2: derived, kernel-checked per prober (c14.out, not recompiled by me); my hand arithmetic agrees: log2(42.9799/0.0009)=15.54, at sigma with |GR-v|~0.00079 saving ~15.13; HT ~8.74; sum ~23.87. They are dlReal-convention numbers, not Kraft code lengths.
- cG = 15 and eps = 43 in mercury_discovery_is_observer_relative: chosen witnesses with no source; 43 arcsec/century resolution has no historical Measurement. Prose only.
- Orbital-element literals behind the GR value carry no uncertainty/DOI (maps/validation.md:40) - inherited weakness, so "GR-v > 0.0007" (needed for <16 every-resolution and <24) rests on unsourced-precision literals; margin 0.00079 vs sigma 0.0009 is thin.

## F7 bucket / register
- Honest-count bucket if merged as is: GENUINE for the numeric bounds, closed form, antitone, observer_relative, progress_without_consistency, ledger (no sorry, kernel axioms only per c14.out; no conclusion-as-hypothesis).
  Exceptions to label: consistency_without_progress conjunct 2 is definitional (stipulated model cost) - flag as specified/definitional, not a finding; gr_two_part_progress_iff is a generic instance with no Mercury content.
  Witness-depth caveat: "Newton" enters only as the literal 0; "observer" only as eps. Proved at the declared level, not at the paper's level (compressor with learning state).
- Register verdict: "numerical illustration in an adopted convention" / data-agrees register, not "theorem of the paper". Novelty grade: new-packaging.
- Recommendation: land only as a Validation-side illustration AFTER verifying 42.9799+-0.0009's provenance in Park's body; rename "discovery"/"observer" to resolution-neutral names or docstring the gap; do not headline as a new proof compiled from Schmidhuber 2009.
DONE
