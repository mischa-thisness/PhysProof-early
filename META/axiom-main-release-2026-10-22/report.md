# Twelve axiom retirements integrated with Gemini session 999

The reviewed twelve-retirement batch is integrated with fetched main
`a455f6ae47a1ab860b583c417733a1135e40894d`. The full combined Lean build passes
**9,202 jobs**, and the actual-data dashboard browser check passes **95
assertions**. The source declaration census is **124 to 112**, with twelve
removed axioms and none added.

The user explicitly requested commit, push and deployment to main. This release
uses an isolated worktree and ordinary fast-forward remote updates. Gemini's
canonical checkout, active session lifecycle and experimental source edits are
preserved. The release claims no new session number.

## Mathematics and scope

| Retired assumptions | Count | Replacement |
|---|---:|---|
| G2 carrier, group and topology | 3 | Concrete Cayley-Dickson octonion automorphisms |
| Spin10 carrier, group and topology | 3 | Concrete Euclidean Clifford spin group |
| Scalar representation multiplication, domain and unitarity | 3 | Dense vacuum-word covariance and completed Fock estimates |
| Scalar momentum data and translation-generator tie | 2 | Strongly continuous coordinate translations and their Stone generators |
| Scalar vacuum uniqueness | 1 | Spatial weak mixing on completed Fock space |

The exact original declaration names and types are preserved. All seventeen
production Lean modules from the reviewed batch are byte-identical to its
submitted source; eleven additional archived Lean scan copies are also
preserved. All 142 Validation source files match Gemini's session 999 main
exactly. This release does not claim new experimental observations or source
validation for those external measurements.

The six group-data constructions have only standard logical dependencies.
Compact simplicity remains a separate assumption. The six Scalar replacements
retain their genuine representation-data, covariance and vacuum-invariance
premises. ScalarField still has those three model assumptions plus joint Borel
spectral measure, spectral support and locality. The three new construction
support branches are separate follow-up work and are not counted here.

## Verification

The first full build, at `931956883e6690fcf5f09c96f440f769d3400a30`, passed
9,202 jobs and rebuilt 188 modules. Gemini then advanced main. A second signed
merge preserved session 999, and a second full build at
`336eed9e8b793d1e99f89fc970b62bd843cd87f2` passed 9,202 jobs, rebuilding 47
modules. Both raw logs and source-bound receipts are retained.

The second receipt covers 889 Lean/configuration inputs. An independent reviewer
rehashes all 7,088 recorded build artifacts and all 886 fresh interface files;
857 unchanged source inputs preserve actual predecessor hashes and mtimes.
There are no missing artifacts, stale interfaces, changed source inputs or
normalized timestamps. This is an incremental local build with recorded cache
lineage, **not independent clean kernel replay**. Existing project admissions
and rigor findings remain visible.

Normal dashboard producers, JavaScript validation, narrative-overclaim gate,
frontend build, strict Atlas generation and binary roundtrip pass. Dashboard
smoke passes all hard checks with one soft warning. The separate actual-data
browser run uses no API interception and verifies all twelve declaration kinds,
remaining model dependencies, exact source bytes/lines, the visible 112 count,
the axiom ledger, the checked build receipt and the Atlas inspector. No uncaught
browser exceptions occurred. The checked local preview is
`http://127.0.0.1:8805/`.

The combined graph initially exceeded the existing 768 KiB transport budget.
Reviewed fix `d85eab4dd33531784a65389ca138523138455e05` selects the smallest of
standard-library gzip configurations, retains the original compression as a
candidate and keeps the exact graph and budget. Independent review verified
every decompressed byte. With session 999 included, Atlas `d6482ab2bffd`
contains 25,874 nodes and compresses to **784,761 bytes**, below 786,432. The
existing documentation-coverage warning remains disclosed.

## Evidence and release boundary

- `full-build02-result.json`, `build-lineage02.json`, `snapshot-before02.json`:
  exact source and artifact receipts.
- `independent-build-review02.json`: independent hash-bound review.
- `integration-review02.json`: preserved proof and Gemini source hashes.
- `browser02/twelve-browser-check.json`: 95 actual-data assertions and screenshots.
- `dashboard-validation02.json`: source invariants and generated artifact hashes.
- `preflight01-generated.json` and archive: preserved first-round generated
  stores before incorporating Gemini's new main; no foreign dirty files reset.

This document records the prepublication gates. Landing, deployment and public
readback are recorded separately in the release follow-up evidence. A local
preview or submitted branch is not publication.
