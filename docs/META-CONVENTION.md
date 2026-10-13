# META evidence convention

`META/<topic>/` is the durable home for investigation records: the question,
the commits examined, what was checked and what was found. The optimization
audit of 2026-10-13 (`META/optimization-audit-2026-10-13/report.md`,
FOOTPRINT-02/03/04, RECORDS-01/03/04/05/07, DASHBOARD-11) measured what
happens when raw payload rides along: META grew from 2.4 MiB to 589 MiB in six
weeks, 72% of the checkout, with 145 MB of byte-identical copies and 1,884
archive files git cannot compress. This convention is forward-only: it binds
new records and changes nothing already committed.

## What belongs in `META/<topic>/`

- **An authored `README.md` or `report.md`, always.** It names the question,
  the exact commit(s), the commands run and where the evidence lives. A
  directory without a `.md` has no entry point.
- **Small JSON receipts.** Log digests (`*.digest.json`), evidence manifests
  (`evidence.manifest.json`), verification receipts and timings, each well
  under 256 KiB so they can be read in review.
- **Patches** (`*.patch`) when the cited tree is not an ancestor of `main` and
  may never be pushed; a bare commit hash can dangle.

## What does not

| Kind | Instead |
|---|---|
| Raw build or console logs (`*.log`, `*.out`, `*console*`) | `digest-log`, commit the digest; `put` the bytes in the store |
| Tarballs, zips, `.olean`/`.ilean`, `.bin`, `git ls-files -s` dumps | cite commit + path + sha256; `put` the bytes if they matter |
| Copies of tracked trees (`.lean`/`.html` snapshots) | cite commit + path; keep a patch when the tree is unmerged |
| Screenshots | one copy per distinct hash, preferably in the store with a manifest entry |
| Snapshot-per-check artifacts (before/after dumps) | `put` once; later checks reference the same hash (`identical_to`) |

Plain logs pack 20-30x inside git, but every clone and worktree still pays the
full bytes; gz/png/tar blobs pack at 96-100% and defeat delta compression; tree
copies duplicate what git already holds. `.gitignore` already excludes
`*.tar.gz`, build console logs and `.state/cache/`.

## The tool: `scripts/evidence-receipt.py`

```sh
# 1. digest a log (deterministic: the same bytes give the same digest)
python3 scripts/evidence-receipt.py digest-log .last-build-output \
  --exit-code 0 --command 'bash scripts/lake-build.sh' \
  --output META/<topic>/full-build.digest.json
# 2. keep the raw bytes outside git, one blob per sha256
python3 scripts/evidence-receipt.py put .last-build-output \
  --manifest META/<topic>/evidence.manifest.json \
  --producer 'bash scripts/lake-build.sh' --commit "$(git rev-parse HEAD)" --exit-code 0
# 3. check the store before relying on it; mirror it before leaving a machine
python3 scripts/evidence-receipt.py verify --manifest META/<topic>/evidence.manifest.json
python3 scripts/evidence-receipt.py mirror --manifest META/<topic>/evidence.manifest.json \
  --dest <owner-chosen destination>
# 4. before committing
python3 scripts/evidence-receipt.py guard --staged
```

A digest records sha256, bytes, line count, exit code, the producer command,
error and warning counts by kind, per-file counts (top 20), the first 5 and
last 20 lines, and sorry warnings in the Lean 4.30 form ``declaration uses
`sorry` ``, using the same regex as `scripts/brute-prove.py`. Lean emits one
warning per declaration, so this count exceeds the number of sorry tokens
(59 against 40 at `f965fdf84`); label it "sorry warnings", never "open
sorrys". `.sorry-db` remains the source of truth for the public counts.

The store is `.state/cache/evidence/blobs/<sha256>`: gitignored and local to
the checkout (`--store` or `PHYSPROOF_EVIDENCE_STORE` selects another, for
example one shared by several worktrees). Identical bytes are stored once; the
manifest keeps every original path, and files from outside the repository are
recorded by basename so home paths stay out of committed receipts. `verify`
re-hashes every referenced blob. `mirror` copies blobs to a local directory
or to an explicit `host:path` rsync target and never contacts the network
otherwise. **The durable destination is an owner decision**; legion-cachy is
proposed. A sha256 detects loss but cannot recover it: mirror before deleting
a local store, and treat an unmirrored store as one machine's cache.

## How a digest satisfies the submit rule

`docs/COORDINATION.md` requires every `submit --evidence` path to be a regular
file blob committed at the submitted HEAD with matching SHA-256; it does not
require the raw log. A digest or manifest is that regular file: `integrate`
checks the receipt's own hash, and the receipt carries the raw artifact's
sha256 and byte count so anyone holding the blob can check it too. The worker
still records the exact commit, toolchain, command and exit code, and a
snapshot remains an observation of those bytes, not a freshness claim
(`.state/README.md`). The contract's wording will be aligned after the
integrator's evidence-retention policy lands; until then this page describes
the practice and the contract text is unchanged.

## The guard

`guard` reports, and exits 1 on, staged or named files that

- end in `.gz`, `.tgz`, `.tar`, `.zip`, `.olean`, `.ilean` or `.bin`, anywhere;
- under `META/`, are raw logs over 256 KiB or any non-`.md` file over 1 MiB;
- are new root-level `*.log` files.

Each finding prints the `digest-log` or `put` command that replaces the file.
`PHYSPROOF_ALLOW_LARGE_EVIDENCE=1` turns a block into a report for one
deliberate exception (say why in the commit message);
`.githooks/evidence-guard-allowlist` (one glob per line, absent by default)
exempts standing fixtures such as `tests/fixtures/atlas/*.bin`. Whether
`.githooks/pre-commit` runs the guard is being agreed with the integrator;
until then run `guard --staged` yourself before committing, and
`guard --tracked` to survey what HEAD already holds. The guard examines only
what you stage or name, never records you did not touch.

## Existing records stay

Nothing above moves, rewrites or deletes a committed record. Continuity
records pin hundreds of META paths that must keep resolving; journals and
admissions are immutable. Retro-externalising or compressing the existing
payload is an owner decision (audit finding RECORDS-08), never a worker task,
and would not be a history rewrite in any form. `.state/README.md` governs the
root state classes and receipt bundles; this page governs `META/` only. It is
not on the mandatory reading core; routing it by topic in
`scripts/mandatory_docs.py` is requested from the integrator.
