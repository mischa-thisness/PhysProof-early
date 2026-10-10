# Gap result: Somaschi supplementary count model

Status: primary publisher supplement found and read in full; numeric value unchanged; estimator/error ingredients strengthened; sigma/coverage convention remains unspecified.

## Exact attempts

1. https://www.nature.com/articles/nphoton.2016.23 — web tool initially failed with a Nature identity-provider redirect. Search indexing exposed the supplementary-information entry. A normal HTTPS retrieval of the same public article succeeded and its actual supplement hyperlink was parsed; HTML saved as research/temp/quantum-primary/somaschi-publisher-gap.html.
2. https://media.springernature.com/original/springer-static/esm/art%3A10.1038%2Fnphoton.2016.23/MediaObjects/41566_2016_BFnphoton201623_MOESM3_ESM.pdf — web tool could not retrieve this URL. Normal HTTPS retrieval succeeded with HTTP200, application/pdf, 1,746,723 bytes. Saved as research/temp/quantum-primary/somaschi2016-supplement.pdf and extracted to the matching .txt. The complete 13-page text was inspected.

No generic-paper substitutes or uninspected snippets were used for the methodological claim.

## Primary evidence

Supplement pp.3–4, Analysis of photon statistics: multiple double-exponential correlation peaks plus a constant baseline represent the correlation histograms and dark counts; extracted peak areas give the observables. One short source quotation: “The area of the peaks are used to extract M and g²(0).” The text attributes uncertainties to measured-signal Poisson noise, excitation-power fluctuations and errors in R,T and interferometer visibility. It supplies neither an explicit confidence level nor a sufficiently complete covariance/propagation prescription to reproduce the width here. No 1σ label is inferred.

The supplement independently repeats g2(0)=.0028±.0012 for QD3 at .75Pπ. It reports filtering apparatus details and, on p.7, much larger g2 without the etalon, strengthening the need to describe this as the filtered collected mode. The measured scalar is an estimator from fitted coincidence histograms. The mathematical weighted-variance floor does not itself prove that detector model.

An adjacent discrepancy is retained: corrected HOM indistinguishability is .9945±.0045 in supplement p.4 versus .9956±.0045 in the inspected arXiv main manuscript. This is a distinct observable and does not change the g2 certificate; it should not be silently reconciled or turned into a new validation.

## Updated artifacts and integration effect

Updated research/notes/qa-somaschi2016.md, research/temp/claims-qa-somaschi2016.json and the corresponding row in research/ledger-quantum-atomic.jsonl. The observation remains a primary apparatus measurement, with an explicit fitted-estimator method field. The uncertainty_type is now poisson_and_parameter_propagation_coverage_unspecified. The merged reviewed-ledger, evidence digest and root UI need the coordinator's usual regeneration/update; this agent did not edit them.

Root prose may now say: the supplement identifies Poisson noise and measured-parameter errors in the extracted peak-area estimator; confidence convention is not specified. No root code or data literal changed. The scoped deterministic-certificate verdict remains high confidence; apparatus-description confidence increases, calibrated statistical confidence remains unestablished.
