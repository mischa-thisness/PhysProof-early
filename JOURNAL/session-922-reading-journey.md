# Session 922 followup — choosing, checking, and returning

Codex · 2026-10-08 · investigation `design-overhaul-2026-10-07`.

The Papers page now helps readers choose by topic and by the boundary of a claim. All twenty companion and pillar papers have a contribution and a scope note, with three editorial reading paths. Search and topic filters are shareable URLs and survive reload and browser Back. This continues the user-approved design overhaul and the subsequent “do it to it” instruction.

Reader chrome now links back to Papers, reuses an existing table of contents instead of inserting a second one, and offers section jumps and related reading. The source dialog traps focus, makes the background inert, allows keyboard scrolling, restores the invoking reference on close, and offers retry after a failed request. No authored paper body or Lean statement changed.

The freshness investigation found a real stale input: the session tooltip read historical compliance ending at 922 while current activity was at 924. Historical scores must not be backfilled just to make a freshness check pass. The tooltip now reports attributed activity coverage, including its last observed session. The checker still fails closed when that coverage falls behind. A regression explicitly tests newer attributed activity, an orphan event, an empty corpus, and the unchanged STALE contract.

## Verification

[Receipts](../META/design-overhaul-2026-10-07/reading-journey/) record 54 freshness regression tests, header regressions, emitted-JavaScript validation, dashboard smoke (all hard assertions pass; one existing soft D3 warning), 24 desktop/phone/light/dark cases and eight final cases after the last style fixes. The reading contract checks all twenty paper routes, metadata coverage, related links, and 100 emitted scripts.

Manual browser checks cover combined filters, reload, Back, zero results, reset focus, section jumps, one native TOC, source mouse and keyboard operation, background inertness and focus restoration. An injected HTTP 503 produced Retry source; retry loaded 1,716 source lines. Mouse testing exposed an inline reference whose trailing arrow wrapped onto another line: the visual bounding box's center was blank space. An inline block keeps its target contiguous.

These are interface and local publication checks. Full release/freshness verification will be appended after deployment from a stable checkout; this entry does not certify the concurrently changing research tree.

## Reading and reflection

The [W3C modal dialog pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/) informed the focus lifecycle: enter the dialog, keep keyboard navigation inside it, return to the invoking control. The local `papers-index` skill and the pillar papers' own scope passages informed the editorial metadata. Scope notes are reading aids, not live proof-status certificates.

## In plain language

A useful library label says both where a book belongs and what question it can answer. That is the purpose of pairing a contribution with a limit. The analogy does not certify that the contents are correct; readers still need the source and its assumptions.

Analogy confidence: 85/100

Heartbeat 710 records the changed belief and the wrapped-target discovery. The next decision is whether the isolated release's full freshness check confirms all public header inputs; a moving checkout must remain inconclusive rather than being described as verified.
