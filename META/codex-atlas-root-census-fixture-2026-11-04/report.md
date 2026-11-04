# Atlas root-module census fixture repair

The Atlas stage-one fixture supplied the old `cache_pair_usable` stub but no
`census_status` interface. The current production code correctly rejected that
unverifiable census, so the test's otherwise-current root-module control failed.
This failure was reproduced on the task's unchanged base before editing.

Only `tests/test-root-module-lifecycle.py` changes. Its Atlas fixture now supplies
a tiny internally consistent census/pure pair, a synthetic captured binding,
and temporary compiler-metadata paths in `.lake/build/lib/lean`. It calls the
real `census_status` and content/coverage validators. It does not stub a successful
status verdict or change production validation. The synthetic input pattern
follows the existing `tests/test-axiom-census-cache.py` tests; it is not an actual
compiled census or source-to-artifact certificate.

The existing successful root-module control now also checks census acceptance
and its pair identity. The stale-root control still requires exit 3 and now
checks that acceptance is false and no cache key was computed. A new negative
control supplies an otherwise consistent pair with incomplete coverage: the
real evaluator rejects it with exit 1 before any cache key or acceptance token.
The root-module cache-key-change test remains intact.

## Validation

- Baseline: the original current-root control fails with exit 1 because its
  obsolete census stub cannot produce a current complete pair.
- Attempt 1: the complete 32-test affected suite fails because the strengthened
  stale control referenced `sha` while still discarding that tuple field. This
  author error, exact source, diff and log are preserved.
- Attempt 2: the one-line tuple-binding correction yields a complete affected
  suite pass, **32 tests**, exit 0. Final source SHA256:
  `13c2385390f3eb94d6271cfdea42b415a96e5485a56c41d920d37cdaf8e05c75`.
  Raw affected-suite log SHA256:
  `a515095f00086eaccdfaf9c47152fce734560bfa08236b96a0fea1ab6042bdb3`.
- The single requested `make test-session` run passes the repaired Atlas suite
  and continues further, but **fails overall**, exit 2, in the unchanged
  `tests/session-vitals-ui.mjs`: `ReferenceError: scResearchContext is not defined`.
  The stop is Makefile line 718. Remaining later commands were not reached.
  Raw aggregate log SHA256:
  `9838b72691a1e5018950115b0301c2c805d4c057b1329c53afb71ac9c36e791e`.
  That unrelated failure is reported, not repaired or suppressed in this task.

## Ownership and limits

Task `codex-atlas-root-census-fixture-2026-11-04` uses the isolated branch
`codex/atlas-root-census-fixture-2026-11-04` at exact release base
`5e0ee4a493d0442c54e725e0ce25963dbad2839f`. Only the test file and this META
directory are owned. Production Atlas/census/binding sources are unchanged.
The earlier statement-repair routing package is not a dependency of this task.

Tests run with explicit Codex worker identity, no assigned session, no emitter,
and `PYTHONDONTWRITEBYTECODE=1`. All synthetic writes occur in temporary fixtures.
There is no Lean compilation, production lifecycle, deploy, registry change,
canonical integration or publication claim. Passing the affected suite does
not establish a passing aggregate session suite.
