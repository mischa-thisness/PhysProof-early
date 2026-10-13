# Caller-bound ingestion advisory

Task `session-ingestion-identity-2026-10-13` uses a fresh worktree and branch
`codex/session-ingestion-identity` from fetched main
`6e6a59ec36c05874dc43829382b87d164657e56e`. The integrator authorized this narrow
follow-up after actual session 955's ingestion output claimed a peer-Claude
4/4 documentation result while the actual Codex transcript remained unverified
under its 17-document routed contract. This worker never reran actual ingestion,
startup, closeout, a statistics emitter or publication.

## Change

`mark-briefing-ingested.sh` accepts `--transcript CALLER_PATH` for its optional
documentation advisory. It never discovers a transcript automatically. No path,
a missing verifier or an unsupported/unavailable caller yields explicit
UNDETERMINED / UNVERIFIED output. The timestamp, strategy/session-start events,
existing optional SVG attempt and liveness behavior are retained. `--verify`
remains the separate read-only handshake branch and cannot be combined with
`--transcript`.

The advisory reads the generated briefing's exact `Selected topics:` declaration
and validates it through the shared manifest. An explicitly provided
`PHYSPROOF_DOC_TOPICS` must agree; missing, ambiguous or contradictory scope
remains unverified instead of silently dropping to the four core documents.
The child verifier receives the explicit path and routed topics. A success
claim requires matching exit status, supported transcript format, transcript
path, mandated count and complete coverage fields. Failed or inconsistent
output cannot print a compliance claim just because child stdout says so.

This result is an advisory snapshot of the supplied path. It does not authenticate
who supplied that path, establish a Codex reading adapter, grant dispatch
permission, or predict a later check with different inputs. The standalone
verifier's legacy newest-Claude discovery mode remains unchanged. The runtime
paragraph in `docs/DOCUMENTATION-CONTRACT.md` now documents this distinction.

## Verification

`validation.json` binds the source/test hashes to `validation.log`:

- Shell syntax check passes.
- Existing auto-wired briefing pipeline suite passes all 42 tests, including
  eight added marker methods with multiple negative controls.
- All 15 dispatch tests and all 8 transcript-classification methods pass.
- All 20 verifier self-test controls pass.
- `git diff --check` passes.

The marker controls use a disposable HOME and project directory with a fully
read synthetic peer transcript. Omitting the caller path cannot borrow that
peer's coverage. Explicit supported Claude fixtures pass their complete routed
contract; zero-read callers stay incomplete. Missing files, Codex envelopes,
malformed records, missing/mismatched topics, failed verifier processes, wrong
transcript paths, incorrect denominators and malformed successful verdicts
remain unverified. Timestamp and legitimate event calls are checked even when
the advisory is unverified. Argument errors are checked before mutation.

`baseline-negative-control.json` and its log retain the same no-caller test run
against the fetched base's real marker. It fails its assertion because that
marker prints a peer-derived CONTRACT MET result. This is an expected isolated
fixture failure, not a session reading receipt. The coordinator independently
reviewed the draft and reran all 42 pipeline tests successfully before commit.

No new Makefile wiring is needed: both existing test umbrellas already run
`tests/test-briefing-pipeline.py`. No submitted backend or frontend worktree was
edited, and the verifier, dispatch hook, actual session 955 records and original
opening briefing remain untouched by this follow-up.

## Integrator handoff

The authored glossary entries `citation` and `reproducibility` reference
`docs/DOCUMENTATION-CONTRACT.md`; `glossary-bindings.json` records these bindings.
No current entry references the marker script. The integrator owns semantic
review renewal and generated glossary changes. The relevant documentation change
is the runtime-check paragraph beginning "For a runtime check": explicit marker
path, routed-scope agreement, advisory uncertainty and separate liveness.

Integration, combined validation, runtime adoption and publication are separate
steps. An actual Codex transcript still remains unverified; no synthetic fixture
or authored marker is offered as proof of its reading coverage.
