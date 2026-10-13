# Let Search Wander: companion paper and reading-page integration

Mischa asked to generate the actual companion paper after the STOKE research,
Lean formalization and executable experiment were prepared. This followup
adds the manuscript, print and reading editions, plain-language explanations,
references, claim audit, and a permanent searchable Papers card.

Author: Codex. Investigation `stoke-paper-2026-10-13`, no session assigned.
The exact reviewed predecessor is
`0495096bf3ea7479c3612d27207a8dfaedb86f98` (`codex/stoke-integration`).
The predecessor is deliberate: the paper describes those checked sources and
recorded runs. It does not inherit unrelated changes in the canonical checkout.

## Reviewable result

The canonical manuscript is `Papers/stochastic-superoptimization/paper.md`.
The same directory holds the generated reading edition, `paper.pdf`, the PDF
receipt, bibliography, plain-language edition and claim audit. The latter
contains the experiment and verification receipts as well as exact source
hashes and declaration locators. The interactive NOT example is explanatory
JavaScript; it does not execute Lean or certify the Python search.

`/stochastic-superoptimization` serves the reading edition with the shared
navigation, glossary and source-viewer helpers. Five named downloads supply
PDF, Markdown, plain language, BibTeX and claim-audit JSON. The permanent
Papers card is searchable by STOKE/superoptimization and participates in the
verification and information topic filters. No temporary header promotion
is introduced.

The paper preserves the source boundaries: initial correctness and successful
outputs, a finite admitted domain, a counterexample-count bound rather than
search termination, a neighborhood-specific NOT obstruction, the prior
hand-found encoded-domain detector improvement, and the deliberately trapped
comparison in the small Python experiment. The known source erratum is
attributed to its authors. No x86 replication, Python-to-Lean correspondence,
global optimality, mathematical priority or new physics result is claimed.

## Landing

Use the exact submitted HEAD of `codex/stoke-paper-web`; the registry pins
the final commit and evidence blobs. Merge the complete branch history,
which includes the manuscript worker and the original STOKE integration.
The final validation receipt records the separately reviewed manuscript SHA
and source hashes, commands, results and remaining publication boundary.

The designated integrator should:

1. Verify the fixed submission and its claimed scopes. Reconcile concurrent
   registry/navigation changes without discarding either contribution.
2. Apply the predecessor's
   `META/stoke-2026-10-13/integration/canonical-landing.patch` for the root
   Lean import and project-context link, if not already landed.
3. Apply `canonical-manifest.patch` in this directory. It adds only the exact
   new Lean module to the paper-manifest producer. Regenerate its canonical
   import/debt inputs and generated manifest at the integrated tip. Import
   graph debt is distinct from transitive Lean axiom evidence.
4. Run the required full wrapper build with the root import present,
   canonical report lifecycle, dashboard build and browser gates. The new
   paper does not change the already checked Lean source.
5. Push verified main, publish through the designated integrator, and rerun
   `node tests/stoke-paper-routes.mjs --url https://physproof.thisness.us`
   for public reading-route, downloads and Papers-card readback. Record source,
   deployment and readback revisions separately.
6. Close the submitted STOKE and companion-paper claims with
   `coordination.py integrate` after a fresh fetch verifies their ancestry.

Local build and browser results are in this directory. No canonical-main
advance, production deployment or public readback is claimed by this worker.
The primary checkout and other active seats remain under their existing owners.

## Final local validation and generated outputs

The tested source commit is `2addaa05157a6ca27d72af5f763c4496a0bf128a`;
the final manuscript worker submission is
`e3c23b340f1f04015752222636d6dcc421368e2c`. Dashboard build, focused route
and five-download checks, shared reading contract, JavaScript validation,
glossary tests and dashboard smoke all exit zero. The smoke has one soft
D3-blocked fallback warning. Glossary coverage has zero hard failures and
12 advisories; see the retained log rather than treating that as strict
reviewed coverage.

The catalog addition changes a whole-file source-review fingerprint for six
glossary entries. The generated glossary correctly labels those reviews as
needing renewal; this worker has not renewed them. The validation receipt
records hashes of those generated outputs and the generated unified-validation
fingerprint used during the local build. They are excluded from the authored
change so the integrator regenerates its canonical stores at the landed tip.

## Narrow concurrent file handoff

After fixed-SHA submission, the owner releases the old catalog claim and
reclaims only `.agents/skills/papers-index/SKILL.md` and
`dashboard/src/data/glossary-coverage.json` under
`stoke-paper-catalog-retained-2026-10-13`. This explicitly frees
`dashboard/src/html/client-app.js` for the session 954 integrator's separately
reviewed experimental-display patch. The single new Papers card remains
preserved in this submitted branch and must survive its eventual integration.
The release is not a claim that the paper has landed. See
`client-app-owner-handoff.json` and registry history for the precise scope.

### Coverage-map ownership followup

The retained catalog claim is subsequently split once more: the owner releases
`dashboard/src/data/glossary-coverage.json` for the designated integrator and
retains only the papers-index skill under
`stoke-paper-index-retained-2026-10-13`. The coverage file is an authored
requirements map and source inventory, not disposable generated output. Its
three STOKE-specific additions remain preserved at signed source commit
`4ab7775fa86c866c752f8e5ab29b1bc61905b040` for later paper integration. See
`coverage-owner-handoff.json` for the precise preservation instructions.
