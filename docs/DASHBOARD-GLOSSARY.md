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
