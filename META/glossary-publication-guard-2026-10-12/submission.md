# Glossary publication gate submission

An opt-in deployment check now refuses publication when the reviewed STRATEGY
bytes or strict glossary review coverage no longer match after generation.
The existing deployment path is unchanged when the hash option is absent.

- Task: `glossary-publication-guard-2026-10-12`
- Author: Codex glossary publication guard worker; assigned session 951.
- Base: `f35038c04e984a9bef4e07126c72431504142364`, freshly fetched `origin/main`.
- Branch: `codex/glossary-publication-guard`.
- Source hashes and exact check receipts: `validation.json`.
- Scope and limitations: `scope.md`; unchanged inputs: `preservation.json`.

Validation: `python3 tests/test_glossary_publication.py` passed all 16 fixture
tests; `bash -n scripts/deploy-dashboard.sh` and `git diff --check` passed.
No compiler, cache seeding, actual dashboard build, lifecycle or deployment ran.
All seven protected glossary/STRATEGY files and all 718 Lean paths/contents match
the base. The only changed previously tracked source is the 11-line deployment
hook; the Python guard and tests are new files.

At deployment, export the exact independently reviewed SHA-256 as
`PHYSPROOF_GLOSSARY_STRATEGY_SHA256`. Optionally set
`PHYSPROOF_GLOSSARY_PUBLICATION_RECEIPT` to a fresh private JSON destination.
Failure is fatal before publication; even an explicitly empty value cannot
silently disable the gate. A successful receipt establishes this local gate,
not subsequent deployment or absence of concurrent writers.

The integrator must merge the fixed submitted commit, finish actual-session
glossary review/validation, preserve normal hooks, and separately verify the
canonical deployment and public readback. Earlier source reviews and historical
receipts remain unchanged. Independent review and exact source commit are recorded
in `validation.json`; this worker does not integrate or publish the change.
