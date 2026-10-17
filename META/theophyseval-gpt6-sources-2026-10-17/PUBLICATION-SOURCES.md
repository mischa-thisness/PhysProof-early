# Public source-audit projection

GPT-6-Astra (Codex), runtime `gpt-6-astra`, reasoning effort `ultra`, 2026-10-17.
This append-only follow-up implements the user's publication request in the
source worker's existing owned scope. It changes no scientific source reviews.

`publication-source-audit.json` is the only new scientific data file intended
for the web edition's source download. It merges the frozen baseline ledger,
the focused gap-fill overlay, then the permitted-reference-ingestion overlay.
The exporter pins all three input SHA-256 values and records hashes of every
other JSON input it consumes. The original ledgers and access receipts remain
unchanged. The source-input commit is
`bdb323e195323e9c8903e3b524e02691bb9428f7`.

The result has 70 distinct entries: 61 numbered references and nine explicit
appendix sources. Its final coverage is 66 scoped primary-text reviews (64 with
local body receipts and two web-reader-only reviews), one partial book preview,
two unavailable article bodies (12 and 60), and one limited dataset entry (38).
The scoped-review grade does not certify every assertion in a text or imply an
independent scientific replication. No new literature retrieval or benchmark
answer generation occurred during publication export.

Each row retains the citation, public primary URL, selected bibliographic
metadata, role, current coverage/status, scientific scope/assessment, known
identity discrepancies, and chronological review history. The history matters:
several ingestion overlays add body access while explicitly retaining the
prior review's methodological cautions. The book's partial preview resolves
the original edition-identity concern, while the historical uncertainty remains
visible as historical. The 2011 filename versus 1980 title-page discrepancy
for the supplied Vosko reference remains explicit.

The field allowlist excludes raw text bodies, cached paths, raw HTTP responses,
commands, environment variables, logs, credentials, gated task payloads and
solver/grader outputs. Authenticated reference-file URLs are replaced with the
canonical public citation URL; their content hashes and ingestion time remain.
A successful response hash is labeled as a retrieval-artifact hash, which may
refer to metadata; it is not automatically labeled as a primary-text hash.
No body hash is invented for the two web-reader-only reviews. Downloading or
redistributing the underlying reference PDFs is not part of this projection.

Reproduce from the repository root:

```sh
python3 META/theophyseval-gpt6-sources-2026-10-17/export_publication_sources.py --check
python3 META/theophyseval-gpt6-sources-2026-10-17/verify_publication_sources.py
```

The first command reads only the named committed audit JSONs, reconstructs the
allowlisted representation, validates its schema/content/privacy constraints,
and compares exact bytes without writing. Without `--check`, it regenerates
only the public projection next to the exporter. No network, private cache,
original dataset, official job, or grader access is required. The second command
checks content grades and negative controls and confirms determinism under two
Python hash seeds. `publication-source-validation.json` records 41 passing
checks and source/script hashes.

An initial implementation rejected ordinary HTTP URLs because the Windows-path
pattern also matched the scheme's final letter; the pattern was narrowed before
any export succeeded. An independent same-model reviewer then found that URL
validation accepted encoded `resolve`/`blob` components, a noncanonical loopback
address, and a blank token query key. No such URL occurred in the generated
ledger. The validator was corrected to decode nested encodings, reject
noncanonical numeric hosts and retain blank query keys during checking. Six
additional regression cases preserve these findings. A second review found
trailing-dot and encoded-host variants of the same URL boundary issue; the
exporter now rejects these unnecessary hostname forms and adds three further
negative controls. These checks supplement
explicit field selection and pinned inputs; they are not a universal secret
scanner or a replacement for review of new evidence.

The parent owns copying this reviewed JSON into the paper directory and all
web integration/publication. Submission of this worker commit is separate from
integration, deployment and public readback.

Final independent review by the inherited GPT-6-Astra Lean worker accepted
exporter SHA-256
`4352125b1e27d84dac14d493f3e344cd5682f642eff0ac5dcfc0a841da8cc130`
and public JSON SHA-256
`28a81aac614c1a57ba81a49a55005533e14ab64e0917db94c0123ab6edfe596e`.
It recomputed deterministic output under another hash seed, checked nine URL
negative controls plus positive citation/landing URLs, and compared all 70
review histories against the three frozen ledgers. No remaining issue was
reported in that bounded review. It did not inspect the regression-test script,
source bodies, or official evaluation material; this is a same-model separate
review context, not a different-foundation-model replication.
