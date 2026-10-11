# Claude/Codex coordination investigation, 2026-10-11

Mischa directly authorized investigation of Claude's protocol, reconciliation,
concurrent theorem-proving verification, and agent/harness documentation changes.
No session number was reserved or borrowed from the active loop. The work is on
`codex/coordination-consensus`, in its own managed worktree. Landing on `main`,
adoption by running seats, and publication are separate, pending actions for the
designated integrator (the existing loop).

The signed verified source commit is `6369a3114e442ff2416f9dc17dad0c020f018241`.
[verified-source-binding.json](verified-source-binding.json) ties the source
hashes in the earlier build receipts to that exact commit. Subsequent evidence
commits add records only.

## Agreement and its scope

The canonical operational contract is [docs/COORDINATION.md](../../docs/COORDINATION.md).
It reconciles the original Claude proposal at `3e2bdbfb4` and current main at
`4660db7a2`. The original proposal remains unchanged as historical evidence.
Both models' instructions now point to one contract: one designated integrator;
isolated writing worktrees; explicit scopes and stable interfaces; atomic shared
claims; token-rotating, exact-tip handoffs; staged validation; and owner-reviewed
cleanup. Expired claims retain ownership. Workers submit commits and evidence;
they do not independently reserve sessions, close the shared session, or publish.

The review was performed by separate **Claude Code CLI** sessions using
`claude-fable-5-1`. This is not agreement from the original Claude desktop
conversation. Current tool inventory exposes Chrome but no native app control or
Claude live-session messaging connector. A handoff record also does not prove its
recipient has read it. The first two reviews accepted the contract's shape with
requested revisions; review requests and responses are retained alongside this
report. The [final independent Claude verdict](claude-agreement.json) is **agree** for
this limited contract, with no test-certification or desktop-adoption claim.
Its two nonblocking wording notes are addressed here: the test total is an
aggregate of latest source-bound suite results, and variants are described by
their rejected compilation rather than treating rejection alone as falsity.

The six initial revisions cover integrator-owned shared files; handoff token
revocation and pushed tips; fixture/corpus separation; strict axiom and false
variant checks; fast-forward-only canonical updates; and explicit session
attribution. Later review required author/executor disclosure, proof-error
localization, live source-detector comparison, and an honest limit on emission
evidence. Those are addressed below. Full lifecycle/publish fencing and global
resource scheduling remain pending; documented policy is not API enforcement.

## Implemented harness changes

- `scripts/coordination.py`: a flock-protected registry in the Git common
  directory, atomic replacement, path overlap rejection, branch/worktree/token
  checks, evidence hashes, and retained history. Stale claims keep blocking.
  Handoff requires an origin-reachable tip and a clean, canonical destination
  on a named handoff branch at that exact tip. Origin tracking refs still need
  fresh remote verification for production use.
- Registry review reproduced and fixed branch switching, Git pathspec magic,
  and dirty/symlinked handoff destination defects. Corrupt records, non-finite
  expiry, duplicate keys and overlapping reservations fail closed.
- The Lake wrapper always asks Lake to validate its current inputs after a
  wait; it no longer returns an old wrapper exit status or honors inherited
  `SKIP_BUILD` as proof of freshness. Per-worktree locks still do not constitute
  a host-wide build scheduler.
- Legacy proof-plan replacement takes the same lock as updates and refuses
  active/unknown assignments instead of overwriting them. Completed plans and
  prompts are archived. This is separate from cross-seat ownership.
- Worktree setup copies private build state without copying `.env` and refuses
  a symlinked `.lake`. The post-commit candidate exits for linked worktrees and
  non-main branches before publication paths.
- Both SessionStart pruners and both lifecycle cleanup blocks retain worktrees
  and branches. Automatic destruction is disabled, including clean old trees.
- `AGENTS.md`, `CLAUDE.md`, `AUTONOMY.md`, append-only `DIRECTIVES.md`, operations,
  continuity/parallel/session manuals, mandatory-doc routing, and both identical
  proof-session-end skills share these terms. Historical directives and generated
  CLAUDE snapshots are preserved. Private agent memories were not edited.
- Claude's earlier deploy-ordering, failed-closeout-commit, read-only seat and
  receipt-scanning safeguards are included and exercised by their tests. A
  low-entropy credential-detection failure found in the final suite is retained
  in the regression evidence; its narrow entropy-independent credential-field rule and targeted passing rerun are separate records.

The registry was bootstrapped during this implementation; the four proof claims
were acquired before proof-file writes. Coordinator implementation scopes were
registered once that registry existed. A claim coordinates cooperating tools;
it does not revoke arbitrary shell access or enforce cross-machine isolation.

## Actual independent proof work

The standalone Lake package is `tests/coordination/lean`, pinned to
`leanprover/lean4:v4.30.0-rc1`. It defines a finite natural-number list cost and
imports only `Std` for its mathematical work. It is not reachable from
`PhysProof.lean` and is not a physics or experimental-validation accomplishment.

| Author | Declaration | Signed source commit | Axiom dependencies |
|---|---|---|---|
| Codex subagent | `totalCost_append` | `ec24c39d712afeedc72c0c5fa12b4bd3218765cf` | none |
| Claude Code | `totalCost_replicate` | `977f9915a2b867c745a1e17cd2555183311c7940` | `propext` |
| Codex subagent | `totalCost_map_double` | `803a1fb5d5f0188fa5d63a52d1d880847cd01d33` | none |
| Claude Code | `totalCost_map_add` | `6a6b2ea839cff7f7442eb2da996c0ef3b8f82f21` | `propext`, `Quot.sound` |

The coordinator's `totalCost_two_batches` composes the append and repetition
lemmas. All five declarations have concrete nonempty instances and pass an
explicit `Lean.collectAxioms` whitelist (`propext`, `Classical.choice`,
`Quot.sound` only). There is no `sorryAx`, custom axiom or native-evaluation
axiom in the accepted declarations.

The first wave establishes independent authorship and overlapping worker tasks,
including manual reading. A second solve-only wave narrows the timing evidence:

- Claude request: 17:45:30.497198 UTC to a completed-output write at
  17:45:55.366312 UTC; reported API duration 24.244 seconds.
- Codex solve-only task: 17:45:49.109368 UTC to source write at
  17:46:07.492513 UTC.
- These observed request/task intervals overlap by about 6.26 seconds. They
  do not expose token-level server execution. Compiler invocations were
  deliberately serialized, and no simultaneous compiler capacity is claimed.

The Codex subagent wrote, built and committed its own files. For each initial
tools-disabled Claude solve, the coordinator acquired the designated Claude
claim and acted as an explicit execution adapter, copying the returned source
verbatim into that claimed worktree. A tools-enabled continuation of that same
Claude CLI session then built, repaired, signed, pushed and submitted it. This
is not a claim that a text-only model request performed filesystem operations.
Published copies of two Claude receipts omit their public signing-key fingerprint
after the generic-key scanner matched it; [receipt-sanitization.json](receipt-sanitization.json)
records original and published hashes. Original worker receipts remain intact.
Actual Git authors/committers, model identities, executor roles, input/output
hashes and observed identity environment are in
[authorship-and-execution.json](authorship-and-execution.json).

Three worker proofs passed their first compilation. Claude's map-add proof
failed once in the empty-list case: `rfl` did not reduce `0 * c` with variable
`c`. Claude changed that proof line to `simp [totalCost]`, preserving the exact
statement. The failed log, original response, one-line repair and successful
source hashes are preserved. Error-recovery `sorryAx` in the failed compilation
is not accepted as a proof. All four final commits were pushed to the workers'
branches and explicitly merged into this integration branch.

## Validation evidence

- [proof-checks/receipt.json](proof-checks/receipt.json): combined positive build,
  all five axiom checks, five +1-conclusion variants rejected, and a final positive
  rebuild. Each variant changes only the conclusion by adding one; it
  retains the original proof script and records a type/proof error within the
  changed theorem. Source SHA256 and Git blob hashes are bound to every run.
  Mutants are transient `.lean` modules, removed afterwards; retained copies
  have `.lean.txt` suffixes outside the package.
- [full-build-receipt.json](full-build-receipt.json): full root-library wrapper
  build exited 0, reporting **9,011 jobs**. The private cache was seeded by
  copy-on-write and reused. This is not a fresh dependency bootstrap or an
  independent kernel replay of all physics. The compressed full log preserves
  cached diagnostic replay and the actual isolated-worktree compile trace.
- [overlap-refusal.json](overlap-refusal.json): a real claim attempt from the
  Claude worktree on Codex's reserved file was rejected.
- [regressions/summary.json](regressions/summary.json): source-bound harness test
  results, syntax, Python, routing and skill validation; earlier failures are
  retained rather than overwritten. Final aggregate: **10 suites, 68 test methods, zero skips, all passed**.
  This uses the latest source-bound result for each suite: nine original
  passes, with targeted reruns replacing the scanner failure and the expanded
  wrapper suite. It is not one new full-suite execution after every edit.
  Earlier failures and targeted reruns remain recorded.
- [corpus-before.json](corpus-before.json), [corpus-after.json](corpus-after.json):
  all **695** physics source files are byte-identical. The base-to-merged-head
  diff is empty for `PhysProof/`, `PhysProof.lean`, Lake configuration, manifest
  and toolchain. The four detectors were rerun on live `PhysProof` source via
  `--root PhysProof`, with cache loading/update paths disabled.

The source-detector results are equal before and after: 24 conditional-form and
3 tautological findings among 11,746 extracted theorems; 62 axiom-discharge
findings over 136 declared axioms; one exfalso finding of low severity; and one
high-severity vacuity finding. The vacuity command consequently exits 1 in both
runs. These pre-existing findings are not suppressed and are not a failed
coordination invariant. `.sorry-db` and the existing axiom-census file are also
byte-identical. Census-byte equality is preservation evidence, not a fresh
measurement of the physics library's axiom closure.

Every fixture build records `LAKE_NO_EMIT=1`; a dedicated sentinel regression
tests that the wrapper does not call an emitter even with `.env` present. The
original authoring window did not capture before/after hashes of main's live
event/heartbeat/session stores. It therefore cannot certify the absence of
every side effect across all concurrent processes. Normal configured Git hooks
were retained; their actual source fingerprint differs from this branch's
candidate hook, which was exercised in disposable repositories. No claim is
made that running agents automatically reloaded the new guards.

## Reproduce and adopt

From this branch, run `make test-coordination-proofs` for the standalone
kernel/source replay. It produces a new source-bound receipt and does not repeat
the original independent model-authoring run. Run the ten listed Python harness
suites for the registry, claims, build, cleanup, secret-scanner and lifecycle
regressions. Production adoption belongs to the existing integrator: review the
submitted branch against the then-current main, preserve concurrent work, merge
explicitly, run full build and required smoke, then advance main. No deployment
was performed in this investigation, and no dashboard visual change was made.

Pending work remains explicit: universal landing/publication gates; enforced
lifecycle ownership and succession; cross-clone/machine claims; shared heavy-job
scheduling; heartbeat/proposal/session collision guards; and acknowledgment by
the original desktop Claude conversation. Agreement by an independent reviewer
and passing local tests do not establish any of those guarantees.
