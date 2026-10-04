# Session 914 validation record

Status: implementation, integration, deployment, and exact public-content checks pass. This record distinguishes
isolated checks, whole-repository verification, and remote publication.

## Release reliability

- Deployment browser gate: 15 regressions pass. The baseline failed 14 of
  the 15 cases; the corrected gate rejects missing executables, empty runs,
  hard failures, malformed or absent summaries, and missing core assertions.
- Browser selection: 9 checks pass. A missing default cached Chrome may use
  installed stable Chrome; an explicit path, version, or browser is preserved.
- Real production browser: 16 passed, 0 failed, 1 intentional soft warning
  for blocked D3. Raw output also passes the deployment gate parser.
- Backup light/docs path: 14 regressions pass using real Git repositories and
  rclone local destinations. The independent review caught a symlinked parent
  directory that rclone silently skipped; the repair and trailing-slash control
  now pass. Source repositories are not staged, committed, or modified.
- Full regression umbrella: `make test` failed at the existing import-overlay
  browser test because its expected cached Chrome was absent. Rerunning with
  `PUPPETEER_EXECUTABLE_PATH=/Applications/Google Chrome.app/Contents/MacOS/Google Chrome`
  passed, ending with `Test umbrella green (gate, lifecycle and release-planning checks)`.
- Actual rclone light backup: exit 1 before transfer, Google Drive shared-client
  quota error. Normal rclone operation remains blocked. The additive connector
  fallback below supplies a separately verified off-site snapshot.

## Off-site snapshot

`physproof-s914-light-snapshot-20261004T182516Z.zip` was uploaded into the
existing private `PhysProof-Backup` Drive folder. Metadata readback confirms
the intended parent, 480,974 bytes, and `shared: false`. Connector raw download
followed by local hashing confirms byte-for-byte identity with the uploaded
archive. SHA256:
`0259af277d1911e3cf1cc249c54a72a797db9de71f12bd1e18fa1bd848acb9d7`.

The ZIP contains 9 project memory files, 3 selected project plans, 48 project
documents, and a manifest: 61 entries. All source inputs passed a gitleaks
scan. ZIP CRC, exact inventory, and per-file manifest hashes passed. This is
a point-in-time light snapshot, not an all-refs Git bundle, an operational
timer, or a claim that future rclone backups will succeed. The recovered plan
is identified by provenance in the private manifest. Private contents are
not committed here.

## Preservation and reading

The pre-existing edit to `META/s912-unbounded-scope/PLAN.md` is outside this
session. Its original working-file SHA256 is
`f11bc164f5c9183bbfbd9f0050589101775d0211edd630d81c31a8b4a3984db1`.
Do not restore it or include it in this session's commit.

All four session manuals and all 37 top-level `docs/*.md` files were read,
including repairs of truncated tool outputs. The full main briefing was read
in bounded chunks. Root finished this ingestion after initial agent dispatch
and session startup, so this run did not satisfy the required ordering.
The existing verifier expects Claude `Read` transcript events and does not
attest these Codex command reads. No synthetic transcript or compliance marker
was created. `mark-briefing-ingested.sh` wrote its documented liveness timestamp.

One allowlisted project plan vanished from its original directory during this
session. A separate recovery was reconstructed from its last recorded Write
and four edits, matching the previously observed 25,066-byte length. No original
file hash was captured, so identical length is not a hash comparison. The
original path remains untouched while the user's restore choice is pending.
Private recovery content and provenance stay outside Git.

## Lean

The isolated baseline target build passed 2962 jobs. The initial RED probe
confirmed `BorelPVM.unitaryGroup_generator` was absent and the Stone bijection
axiom failed a pure-kernel guard by depending on itself.

The new bounded/unbounded spectral distance identity and L2 strong-convergence
bridge have passed their module build and both pure-kernel assertions. The
complete Stone target then passed 2962 jobs in the isolated worktree,
including generator/domain equality, the same-signature bijection theorem,
and the Dirac controls. `stones_theorem_unconditional` has exactly the
standard kernel trio as its axiom closure. Independent source review found
no mathematical defect, weakening, vacuity, circularity, new admissions, or
unsafe proof mechanism. The complete canonical build then passed 8760 jobs,
with process exit 0 and `.last-build-output.exit` equal to 0. All nine new
root pure-kernel assertions and both retirement/dependency guards passed in
that environment. The root module took 78 seconds. The source audit reports
all 449 modules reachable and zero severity findings; its 36 unsevered
axiom-trace records are informational. Session commit `3af4a3c40` was pushed
to SourceHut by `make end`; publication verification is recorded separately below.

## Closeout boundaries

`make end` exited 0 and created the session commit. It did not provide a clean
verdict on every auxiliary measurement: briefing compliance recording failed,
the existing glossary link checker reported advisory candidates, and macOS
`grep` rejected an existing `-P` invocation. Its creative-event count of zero
was also invalid: the script uses GNU awk's three-argument `match`, which the
installed macOS awk rejects. Direct Python counting found four creative events
after the second `session_start` (the briefing reset), with further events
earlier in this same session. The public events API independently contained the
actual strategy, discovery, explanation, proof, and build updates. These are
instrumentation limitations, not a claim of complete lifecycle compliance.

The ordinary closeout backup stopped before transfer on the missing allowlisted
plan. The separate, downloaded-and-hash-verified Drive snapshot above remains
the evidence for this session's off-site copy; the generic failure message
does not know about that fallback. The restore choice remains pending.

After commit, all four Lean source hashes still matched the files used by the
successful full build. The foreign plan retained its original hash, was absent
from the commit, and its temporary skip-worktree flag was removed. Preservation
branch `preserve-offdiag-299cd7a2` still points to
`299cd7a2ae57a0bbd0f6b2f134c6d874065465ea`. The app subsequently confirmed the
Stone Borel worktree as archived, with its recoverable snapshot retained.

## Publication

`make deploy` exited 0 without skip flags. Live JavaScript syntax passed;
the repaired mandatory browser gate ran 16 passing assertions and no failing
assertions, with the deliberately blocked D3 request reported as a soft warning.
All six deployment API probes passed. The uploader published four changed Lean
files, the declaration index, Atlas `1128ac5335ed`, 235 paper entries, and the
845-session journal archive. The journal API confirmed session 914.

The independent follow-up made 12 HTTP checks with redirects disabled and
verified response content. All four Lean source files match local bytes. The
journal Markdown and both SVGs match exactly, as does heartbeat 677's title and
body. The old Stone axiom name is a theorem in the public declaration index and
is absent from its axiom index. The Atlas manifest matches in full. Its
1,345,984-byte identity payload and 359,138-byte gzip response both match the
corresponding local bytes. The first attempt incorrectly compared an identity
response with a gzip file; header inspection and exact decoded-byte comparison
identified negotiation as the cause. Explicit `identity` and `gzip` requests
then both passed. No site change or relaxed content comparison was required.

The live dashboard reported a clean build and commit `3af4a3c40`, matching the
full SourceHut main SHA at verification. See `publication-receipt.json` for
timestamps, source hashes, declaration locations, and Atlas hashes. This receipt
is intentionally committed after the release it identifies. The follow-up
commit adds verification records, generated closeout snapshots, and a comment
clarifying the already-tested missing-Puppeteer behavior; it changes no Lean
source or deployed application behavior.

## Local raw evidence

- `/tmp/stone-borel-baseline.log`
- `/tmp/stone-borel-red.log`
- `/tmp/stone-borel-implementation.log`
- `/tmp/physproof-s914-full-build.log`
- `/tmp/physproof-s914-audit.log`
- `/tmp/physproof-s914-browser-gate-red.log`
- `/tmp/physproof-s914-browser-smoke.log`
- `/tmp/physproof-s914-make-test.log`
- `/tmp/physproof-s914-make-test-system-chrome.log`
- `/tmp/physproof-s914-briefing-handshake.log`
- `/tmp/physproof-s914-end.log`
- `/tmp/physproof-s914-deploy.log`
- `/tmp/physproof-s914-publication.log`

Temporary logs are diagnostic evidence, not durable off-site copies.
