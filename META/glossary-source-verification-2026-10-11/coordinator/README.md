# Glossary source verification and reader handoff

The user requested a project-wide glossary audit, complete relevant vocabulary,
and hover/tap definitions throughout the web readers, then explicitly asked to
complete the source-review and publication followup. This investigation completes
the catalogue review on an owned worker branch and supplies the assigned project
integrator with the exact candidate and validation evidence.

The candidate contains 629 entries. The 504 entries lacking source review in the
624-entry predecessor are assigned to three independently authored batches:
178 mathematics/foundations entries, 141 physics/information entries and 185
project/Lean/operations/graph entries. Earlier source reviews retain their dates
when carried forward after source-identity checks. Three coordination concepts
and two plain-language concepts are added in this investigation. No independent
kernel replay or empirical replication is claimed by a source-review label.

The canonical source is `dashboard/src/data/glossary-entries.json`. Definitions,
scope qualifications, analogies, explicit matching phrases and source locators
are reviewed together. Generated glossary HTML, popup/search data, Atlas data and
documentation come from this source. The popup retains the complete qualified
definition; its 350-character search excerpt is a separate field.
Of the 504 completed pending reviews, 326 changed the entry wording and 178
retained it with source evidence. The later confidence-matching renewal is
recorded separately from the initial batch application.

## Coverage and future changes

The authored concept map covers 50 paper/essay sources, 75 source domains,
696 Lean modules and 52 official manuals. Discovery now shares the project's
reading contract, including six root-level manuals. New papers, domains,
modules and manuals are hard failures until their terminology is reviewed and
mapped. The module inventory and corpus mention counts are discovery aids;
they do not prove that every possible mathematical idea has been identified.

New entries distinguish the project integrator, path claims, verified handoffs,
plain-language glosses and analogy fidelity. File confidence and analogy
confidence measure different things. Generic “confidence score” remains a
search alias instead of automatically choosing the file-quality definition.
The plain-language manual now maps to its actual concepts.

Version-2 reviews bind entry wording and matching forms to an authored receipt.
Review metadata and all local evidence hashes must agree with that receipt.
Changed source bytes or wording require renewed review. An unresolved receipt,
hash-only update, unbound secondary source or schema downgrade cannot pass strict
completion. External citations remain dated source reviews; the offline checker
does not repeatedly fetch or verify the publications.

The independent checker review found five defects, all repaired. See
`checker-peer-review.json`, `checker-peer-recheck.json` and the later advisory-only
delta record. Strict completion uses:

```sh
python3 scripts/check-glossary-coverage.py --gate --require-reviewed --corpus
```

## Reader behavior and validation

The inherited shared runtime adds definitions to recognized, unambiguous prose
on papers, essays, stories, journals, heartbeats, glossary entries, Atlas and
other web reading surfaces. It handles hover, keyboard focus and touch, including
late-rendered text and words split across inline formatting. Existing navigation,
mathematics, code blocks, controls and editable content retain their behavior.
First tap previews an eligible link; navigation remains available. Printed PDFs
and external Markdown viewers cannot execute this web runtime.

Historical papers, journals and heartbeat source records are preserved. The
integration tests exercise the built Worker with scoped session/heartbeat data,
actual shipped paper HTML, story routes, the paper API and mobile touch. Those
fixture checks are local product validation, not verification of production KV
contents. Public baseline readback is recorded separately.

`lean-build-integrated-receipt.json` records a successful 9,013-job full wrapper
build after incorporating main revision `01171784a`. HydrogenForm and the root
module were freshly rebuilt; unchanged dependencies used an independent reflink
cache. Six linters reported zero errors in 19,191 declarations plus 20,924
generated declarations. No Lean source was edited by this glossary investigation.
The final repeated full wrapper build after every batch merge also passed.
`final-verification.json` binds the combined glossary, dashboard and browser
results to 17 source/generated input hashes. All 629 entries have current
evidence-bound reviews, with zero pending/stale reviews and zero hard/advisory
coverage findings. All 42 coverage regression tests, eight semantic fixtures,
generation checks, browser interactions, 40 reading routes, eight story routes,
paper API checks and JavaScript syntax checks passed. Dashboard smoke passed
all hard assertions with one existing soft D3 fallback-content warning.
Mobile and desktop popup screenshots were inspected directly.

## Scientific scope findings retained for maintainers

The glossary now states the reviewed implementation's actual content. This does
not repair the underlying formalization. The per-entry receipts and batch
source-finding ledgers retain the precise source hashes, locators and primary
comparisons. Representative followups include:

- The local cluster-expansion theorem bounds finite absolute activities; it
  does not establish a convergent connected expansion of log Z. Its
  incompatibility condition also differs from the classical hard-core KP test.
- The existing `OSTheoryCollapse` proofs establish degeneracy of the current
  OSTheory record. This must be distinguished from the separate genuine
  reflection-positive bilinear-form quotient and completion.
- The Page–Wootters benchmark comments reverse the experiment's observer roles
  and describe a different fidelity comparison. The numerical extraction
  provenance remains unresolved and is identified as such.
- Haag–Kastler, Wightman, bundle, spin-network and embedding structures carry
  different subsets of their conventional requirements. The definitions name
  the missing conditions without erasing richer companion constructions.
- The Benincasa–Dowker local count uses subsets where the cited action counts
  order intervals. Classical sequential growth lacks several conditions of the
  standard normalized stochastic dynamics.
- Source review distinguishes theorem statements, hypotheses, imported axioms,
  finite model checks, empirical benchmark inputs and independent physical
  evidence. A completed glossary review does not upgrade any of these categories.

See `scientific-peer-review.json`, `../batches/math/source-findings.json`,
`../batches/physics/source-findings.json` and `../batches/project/README.md`.

## Publication handoff

The worker branch is `codex/glossary-source-verification`. The exact accepted
worker tips are recorded in `submissions.json`; `integration-review.json`
checks their committed receipt bytes before applying the 504 replacements.
The final signed submission, receipt hashes and registry evidence identify the
candidate to merge. The candidate is not a production deployment receipt.

All 871 candidate files fall within the union of the five recorded glossary
claims. The coordinator and gate claims submit the same final coordinator
commit; the shared registry records its exact SHA after commit and remote
readback. The three child submissions are:

| Task | Branch | Submitted SHA |
|---|---|---|
| `glossary-source-math-2026-10-11` | `codex/glossary-review-math` | `6a3c2672a77cdf3d53b84411835213d902fca55d` |
| `glossary-source-physics-2026-10-11` | `codex/glossary-review-physics` | `8e053a6f0067f4965f3ab0f61638c4510119896e` |
| `glossary-source-project-2026-10-11` | `codex/glossary-review-project` | `72c61026183555d32a54c082cd55cd3991fdacb1` |

The final coordinator task is `glossary-source-verification-2026-10-11`; its
supplemental test claim is `glossary-source-verification-gate-2026-10-11`.
All three submitted child SHAs are ancestors of the coordinator candidate.

The current coordination contract assigns main integration and publication to
the designated integrator. This investigation has no assigned session and does
not reserve or close one. The integrator should merge the submitted candidate,
regenerate pure generated files if main has advanced, run the appropriate
integration checks, publish from the canonical checkout and verify the public
catalogue, runtime version and representative hover/focus/tap behavior. Preserve
the worker batches and close their registry submissions only after disposition.

`public-baseline-readback.json` records 618 publicly served entries at
`01171784a`, distinct from this 629-entry candidate. The separate scoped proposal
in `dashboard-guide-followup.md` updates a guide owned by another active task;
this investigation does not overwrite that owner's file.

Open followup: assigned-integrator publication and public readback of the exact
candidate, plus separate proof-maintainer disposition of the source limitations
listed above. Branch submission is not recipient acknowledgement or deployment.
