# Glossary audit and definitions beside the text

Session 936 · investigation `glossary-audit-2026-10-10` · 2026-10-10

The glossary now contains 615 entries. The audit corrected 336 of the original
540 entries, retained 204 after review, and added 75 concepts. The original
content review, individual dispositions and follow-up corrections are in
`../s936-glossary-audit/`; `integrated-content-review.json` records the final
entry hashes and the additions from the concurrently published Compassionate
Intelligence and materials papers, current project manuals, and the source-reviewed hydrogen finite-mass model.

Every definition and its surrounding prose received an editorial screen.
Source comparisons are a separate claim: 105 entries received fresh comparisons,
six retain earlier source-review records, and 504 remain explicitly pending
deeper source verification. This audit did not independently reprove every
mathematical result, reproduce every experiment or verify every citation against
original measurements. A build receipt also does not establish those claims.

Corrections include the assumptions behind mass gaps and energy bounds, the
difference between measurement containment and experimental validation, Lean
typeclass and tactic details, and distinctions among editorial review, source
provenance and kernel evidence. Scope qualifications remain visible and are
included in the popup definition rather than hidden inside an analogy.

## Reader behavior

One browser client serves the dashboard, papers and essays, glossary and Atlas.
It decorates rendered journals, heartbeats, activity and modal content as they
arrive. Readers can hover, focus or tap a term, read its complete definition,
and open the full entry. Escape, the close button and outside interaction dismiss
the popup; keyboard focus and existing links retain their intended behavior.
Mobile drawers use the Popover top layer when available, with separately tested
fallback handling for transformed dialogs.

The source contains 1503 precise prose forms and 15 code-only forms. Broad
search aliases are not automatic matches. Ambiguous Lean words such as `sorry`,
`intro` and `suffices` match only an entire inline-code label; prose uses qualified
phrases. Uppercase acronyms retain their case. Matching prefers whole words and
the longest phrase, including phrases split by emphasis.

The source text of historical records is unchanged. Code blocks, mathematics,
editable text and controls are excluded from automatic rewriting. Authored
glossary links and Atlas controls can still identify a term explicitly.
Printed exports and external Markdown or PDF viewers cannot execute this web
feature. The web version of each covered reading surface provides the popup.

## Coverage and maintenance

`dashboard/src/data/glossary-entries.json` is the canonical catalog. The shared
HTML reader, search index, narrow popup payload, documentation and Atlas fallback
are generated from it. The browser endpoint uses a content-derived ETag and
revalidation so revised definitions can replace cached copies.

The authored coverage manifest maps 48 current paper/essay sources, 75 Lean
source domains, 679 modules and 45 current manuals. It provides minimum required
concepts, not a proof of universal semantic completeness. New papers and domains
without a map fail the gate; new modules within a known domain and new manuals
appear as review candidates. Entry integrity, duplicate meanings, broken
cross-references and generated-output drift also fail. The remaining source
verification work stays visible as an advisory.

`make glossary-test` runs the coverage fixtures, semantic fixtures, strict source
gates, generation parity and browser suites. `scripts/verify-checkout.py` includes
this target after building the dashboard. The corpus inventory and its limitations
are in `coverage-final.json` and `coverage-method.md`; lexical occurrence counts
do not establish semantic completeness or scientific validity.

## Integration evidence

The work used an isolated checkout and incorporated the already-published
`codex/compassionate-paper-dashboard` and `codex/materials-technology-paper` branches before deployment. Publication
preservation receipts distinguish copied authentic history from new records
authored by this investigation. The shared main checkout's unrelated work was
left in place.

The build, browser and publication logs in this directory record individual
commands and outcomes. `lean-build-receipt.json` describes the initial local
incremental build. `metadata-rebuild-inputs.json` records removal of stale local
compiler metadata followed by actual recompilation, rather than changing file
timestamps to satisfy a freshness check. Final build and publication receipts
record the resulting source hashes and live readback separately.
