# PhysProof glossary

The canonical entries are authored in [`dashboard/src/data/glossary-entries.json`](../dashboard/src/data/glossary-entries.json). Edit that source, then run:

```sh
python3 scripts/build-glossary.py
python3 scripts/check-glossary-coverage.py --gate
python3 scripts/check-glossary-semantic.py
```

The generator produces the [reading glossary](https://physproof.thisness.us/glossary), its search index and the [complete generated documentation](generated/dashboard-glossary.md). This page is a routing document, not a second dictionary. Stable entry IDs preserve existing links.

Definitions distinguish a scientific concept from the exact scope of its PhysProof formalization. A source review is not a fresh build, an axiom-closure census or independent kernel replay. Each entry records its editorial review separately from source verification. Source-review metadata identifies the examined revision and scope; entries without that evidence remain explicitly pending deeper source verification even after the full editorial screen.

The shared reader runtime presents matching glossary terms in rollover, focus and tap popups on web reading surfaces. Matching uses reviewed lexical forms; historical paper, journal and heartbeat source text stays intact. Printed documents and external Markdown viewers do not execute the web popup runtime.

The session 936 [content audit](../META/s936-glossary-audit/content-review.json) records an editorial disposition for every entry in that snapshot, and the coverage manifest links project domains and papers to required terms. These inventories make coverage inspectable; they do not claim that every possible future concept is already defined.

The session 938 [followup audit](../META/glossary-resume-2026-10-11/README.md) reviews the later Math 2.0 entries, adds six concepts from newly integrated modules, and refreshes the module inventory. Its source comparisons, local build and real public reader checks have separate receipts. The integrator handoff distinguishes the published catalog from the followup branch awaiting publication.

New papers, source directories, modules and current manuals fail the coverage
gate until their terminology has been reviewed and the concept map or module
inventory updated. A module inventory entry acknowledges that review; it is
not proof that every declaration has a separate glossary entry. Existing
technical vocabulary can cover new material when the map names the relevant
concepts and explains the scope.
Manual discovery uses the official reading contract, including root-level
manuals such as `AGENTS.md`, `OPERATIONS.md` and `PROTOCOLS.md`, plus `docs/*.md`.

Version-2 source-review records bind the reader-facing entry and its matching
forms to an immutable authored receipt and the inspected local source hashes.
The receipt must contain a completed source-review disposition, findings and
scoped evidence for every claimed source. Every local evidence file must have
the same hash in the receipt and the review snapshots; updating a hash alone
cannot renew a review. Review date, revision, sources and scope must also agree
with the authored receipt.
Changing the wording or a source makes the review stale; altering its receipt
fails the integrity check. The generator labels stale reviews as needing
renewal. These are identity checks, not automated judgments of mathematical
truth. External citations retain their access date; the offline check does not
re-fetch them. Earlier reviews may be carried forward when their source
identities agree, retaining the original review date and explicitly recording
that this is not a new semantic reading.

Use `python3 scripts/check-glossary-coverage.py --gate --require-reviewed`
for a completion check that requires current version-2 evidence for every
entry. Pending, stale and unbound legacy reviews all fail this check. The ordinary
gate keeps that backlog visible without conflating incomplete source review
with malformed glossary data. Run `make glossary-test` after the dashboard
build to check generated definitions, matching, reader interactions and routes.
