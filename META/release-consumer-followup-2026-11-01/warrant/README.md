# Warrant consumer followup

Reviewed base: `9ab92ddc5895c5df0318234e5b35d7b73053e023`.
Only `scripts/detect-warrant-empty.py` and this evidence directory were changed
by this lane. The report remains advisory; no carrier finding becomes a new
publication or proof gate.

The baseline probe reproduced `AttributeError` for pure sibling JSON `[]`,
`null`, and a string. It also demonstrated an adjacent acceptance fallback:
with no strict evaluator, a matching timestamp and a list of pure names were
accepted, and `analyze` labelled the census current. The old self-test passed
despite those defects. Both observations are retained unchanged in
`baseline-boundary.log`, `baseline-self-test.log`, and `baseline-receipt.json`.

The corrected loader checks sibling shape before dictionary access and accepts
names only after an actual strict current result. Missing input is passed as
explicit `None`, not an invitation to reload another file. Missing APIs,
evaluation failure, malformed status objects, truthy non-boolean values and
inconsistent current/status fields all remain unverified. No timestamp or
historical-schema fallback can establish current evidence. Timestamp agreement
is retained separately as `census_mtime_matches` and does not veto a byte-current
observation.

Legacy structurally readable census carriers, refutation artifacts, headline
joins and module fractions remain raw reported observations under an explicit
scope. An unverified sibling does not suppress those counts or turn a carrier
finding into an exit failure. A malformed raw census carrier/count structure
returns the existing cannot-tell exit 2 before any report write. The report
explicitly says that census currency does not establish source-to-artifact
correspondence. This is not a general audit of registry, short-name joining or
all historical report semantics.

The existing `--self-test` now runs **50 controls** through both entrypoints:

```sh
python3 -B scripts/detect-warrant-empty.py --self-test
PYTHONDONTWRITEBYTECODE=1 make warrant-empty-selftest
```

The positive content-bound case calls the real `census_status` implementation.
It reuses the existing isolated Git/content fixture from
`tests/test-honesty-evidence.py`; artifact bytes and toolchain discovery are
explicitly synthetic. No evaluator is stubbed to return a successful current
result. Negative cases cover missing/malformed sibling data, corrupt bindings,
pair mismatch, legacy schema, missing or failing evaluator, malformed status,
same-mtime source edits, malformed raw census data and raw report-only behavior.
Reports produced by these tests live only in the temporary fixture.

Both self-test entrypoints, the corrected boundary probe, syntax parsing and
whitespace checks passed. Commands, output hashes and unchanged source identities
are retained in `final-receipt.json`. The boundary probe can be repeated without
canonical report writes:

```sh
python3 -B META/release-consumer-followup-2026-11-01/warrant/boundary-probe.py
```

Final detector SHA-256:
`313d95a6fe40bebbd549bd19fd748be96d75a34e7c29ca2fa9fcbb8620e60acc`.
Final validation receipt SHA-256:
`536746c7f5e646f2ed425908540ca47d58c750fb0666c053983d28c1e3bd6b78`.

No Lean build, census query, kernel replay, canonical report generation,
registry mutation, commit or publication was performed. The parent owns review,
signing and integration; local fixture success is not a release acceptance claim.
