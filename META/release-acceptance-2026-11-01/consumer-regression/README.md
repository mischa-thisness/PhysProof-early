# Current census consumer regression correction

Base: `4f5c5ada31397ffb2759011d7d7f790deed67be8`. Worktree and task:
`release-acceptance-2026-11-01`; fixture scope additionally belongs to
`release-acceptance-fixtures-2026-11-01`. This lane changes only the two named
consumers and their tests. Parent owns integration and publication.

The progress observatory and dashboard freshness derivation now require the
strict census evaluator to accept the exact census and pure sibling pair.
Missing, malformed, unbound, stale, or unevaluable evidence cannot establish
current purity. Progress exposes the evaluator status/reasons and keeps
unmeasured assumption counts null. Named declarations must occur in the
validated sibling; module arithmetic cannot make an absent name pure.

The progress helper was also missing `importlib`, so valid bound evidence
could never pass its new path. The import is restored. Current timestamp and
retrospective-history fallbacks are removed. Separately reviewed historical
comparisons retain their exact source/census fingerprint gates. Dashboard
root/submodule timestamp diagnostics remain visible but neither admit missing
evidence nor veto a byte-identical observation accepted by content binding.

## Retained reproductions

`baseline-receipt.json` records the unmodified 4f tests: progress 33/33 and
root-census 7/7 passed. Their positive fixtures lacked content binding and
therefore did not test actual strict acceptance.

Run `python3 META/release-acceptance-2026-11-01/consumer-regression/reproduce-landed.py`.
It obtains exact Git object source and executes bounded functions with explicit
synthetic inputs. `landed-reproduction.json` records the current-census fallback,
the atlas stage-6 reuse of a prior current flag for a newly reloaded malformed
pair, and warrant rejection-path exceptions for JSON list/null/string siblings.
Atlas and warrant production files remain untouched for Gemini's lane. The
warrant malformed-schema behavior is inherited, rather than introduced by 4f.

The first bounded missing-import probe did not independently establish the
whole module's globals. The additive
`reproduce-import-full-module.py` / `full-module-import-reproduction.json`
correct that evidence limitation: they execute the complete old module with
its real imports, confirm `importlib` is absent, and show the actual strict API
accepting the fixture while the old consumer reports unverified. The initial
reproducer and outputs are preserved.

## Validation

`final-receipt.json` binds the final five changed Python files and command/log
hashes. All 120 distinct cases passed: progress 43, root/strict-dashboard 18,
and the existing local Worker dashboard integration suite 59. Syntax
compilation and `git diff --check` passed. The broad integration fixture did
not require source changes.

The existing `tests/test-census-contract-root-module.py` entrypoint explicitly
loads nine shared `DashboardCensusTests` alongside its nine own controls.
Thus `make test-proof-evidence` reaches every strict-dashboard control without
a Makefile change. The standalone new test file can also run those nine
controls; its separate passing run is repeated coverage, not nine additional
distinct tests. Parent owns the final aggregate runner receipt.

Positive fixtures run the actual `capture_binding` and `census_status` APIs
over real temporary Git/file inventories. Compiler artifacts and toolchain
discovery are explicitly synthetic; no consumer evaluator is stubbed to
return current. Controls cover absent/corrupt bindings and siblings, evaluator
absence/failure, legacy timestamp-only data, same-mtime edits, missing/omitted
root modules, changed root/submodule artifacts, and absent named coverage.
Byte-identical timestamp changes remain accepted with diagnostic differences.

The first root-module test attempt had one fixture error: its timestamp maximum
included a dependency source. That failed log is retained. The corrected
fixture uses the production source set; the final entrypoint passes 18/18.

## Limits

These checks establish consumer behavior, not a fresh project census, Lean
build, source-to-artifact correspondence, external kernel acceptance, or live
publication. A current census observation remains distinct from the exact
private-rebuild/selected-kernel release gate. The existing observatory's
normalization of private names and lexical inventory is unchanged; this lane
does not claim a new exact compiled-name ownership resolver. No foreign
checkout, canonical store, live hook, mailbox, or registry was changed.
