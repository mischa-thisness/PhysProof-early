---
name: project_dashboard_published_from_absent_clone
description: "s902/s904/s905/s911 — the Mac seat pushes ONLY to sourcehut; merged with history twice (8b0a50c80 s905, 3e520c71e s911, Mac sessions suffixed m). At session start and before every deploy run `git fetch sourcehut && git rev-list --left-right --count main...sourcehut/main` — WITHOUT the fetch the stale ref reads 0 0 (s911 built a dashboard fix the Mac seat had already shipped)."
metadata:
  node_type: memory
  type: project
  originSessionId: 993dec7f-1f66-4839-8a12-27f955b86a69
  modified: 2026-09-07T20:23:37.907Z
---

**The live dashboard and `origin/main` are two different trees, and neither is
a prefix of the other.** Found 2026-09-07 while auditing dashboard freshness.

| Live surface | Stamp | git ref it names | Resolvable locally? |
|---|---|---|---|
| `/api/state` data sync | 2026-09-05T15:57Z | `7d09e3b72` | no |
| `/api/decl-index` + code deploy | 2026-09-06T15:31Z | `2bfbb6d2b` | no |

`git cat-file -t` fails on both; `git fetch origin` does not produce them;
`git log --all -S<name>` finds none of their content. So a clone exists —
most likely one of the Remote Control / cloud sessions — that deploys the
dashboard but has never pushed to `origin`.

**The divergence runs both ways.** That tree has 8 modules this one lacks
(`Foundations/Interpretability/{ClockRepresentation,HiddenSymmetry,
ModularitySignature,ParetoMDL,StarvationBound,VerificationAsymmetry}.lean`,
`Foundations/Metatheory/TegmarkIPAM.lean`, `Validation/VericodingTest.lean`
— 5,605 lines, the Tegmark IPAM 2026 lecture compiled). It also **lacks**
s902's spectral deletions (`5089961c6`): its `SpectralTheorem.lean` is 2,399
lines to this tree's 2,254, still carrying `tendsto_product_tfc` and
`integralBounded_inner_diag_eq_integral`.

That is exactly why the live headline reads **657** and this tree supports
**656**. Both numbers are correct for their own tree. Do not "fix" one to
match the other.

**Why this matters operationally:** `push-dashboard.sh` / `make deploy` from
this tree would overwrite the KV decl-index, atlas and file store, deleting
those 8 modules from the only place they are visible. A routine "the
dashboard looks stale, re-sync it" reflex is destructive here. Check
`/api/atlas/manifest`'s `sources.gitHead` against `git cat-file -t` **before**
any sync or deploy — one command, and it is the whole test.

**How to apply.** The files are preserved verbatim at
`META/orphaned-dashboard-tree-2026-09-07/` (commit `2209178ae`), pulled from
`/api/file`, under `META/` so nothing imports or counts them. That is a
fallback, not the plan: they carry no history. Real reconciliation needs the
machine holding `2bfbb6d2b` to push to `origin`, then a merge there.

## RESOLVED 2026-09-07 — the union is on main

Mischa said "do all"; the reconciliation landed in `1f2385d82`. The 8 modules
were copied from `META/orphaned-dashboard-tree-2026-09-07/` into the tree and
added to the root import. They **build**: full `lake build` clean at 8740 jobs,
11953 declarations, 0 errors, 6 linters passing. Every dependency they name
already existed on main, and none of them touches either axiom retired in
`d00cc333b`, so the union needed no edits — the trees had diverged without
conflicting.

Their three `sorry`s had to be marked `permanent` **by hand**: `sorry-scan.sh`
never derives that status, it only preserves it, so a curated status does not
survive arriving from a foreign tree. Permanent 26 → 29, matching what the
dashboard had been reporting all along.

After landing: nodes 439 and decl-index 430 files, both exactly the live
figures. Headline done stays 647 against the live 657, and the 10 are fully
accounted: 2 declarations deleted in s902's `5089961c6` (a commit the other
clone never had) + 8 sorryAx carriers that `d00cc333b` stopped counting.

**The deploy blocker is gone.** Publishing from main no longer erases anything,
because main is now the superset. What is NOT recovered is the other clone's
git history — `/api/file` serves content, not commits — so if that machine
still exists, pushing it to origin and merging there remains the better record.


Related: [[push_publishes_everyone_beneath]] (its inverse — here the risk is
work that was *never* pushed), [[project_sourcehut_remote_diverged]],
[[feedback_publish_path_measures_nothing]], [[make_end_never_deploys_code]].


## Update s903 (2026-09-08)

`/api/atlas/manifest` now reports `sources.gitHead = a1d69174e`, and
`git cat-file -t` resolves it **in this repo** — it is the commit s903 started
from. Commit `1f2385d82` ("reconcile the divergent clone: land the 8 orphaned
modules on main") is presumably why. So the specific symptom this record was
written about — a live head existing nowhere we control — is no longer visible.

s903 still did NOT deploy. One manifest field is not proof the publish path is
safe, and this record's own finding is that the divergence ran BOTH ways. The
guardrail (integration-prompt #4) should be lifted deliberately, by checking the
served module set against the repo, not inferred from one field.


## RESOLVED s903 (2026-09-08) — deploy performed, divergence closed

Mischa asked for a deploy. Checked the guardrail's precondition first rather
than either obeying or ignoring it:

- all 8 previously-orphaned modules are on main (commit `1f2385d82` landed them
  verbatim; the two trees had diverged **without conflicting**), so the recorded
  hazard — a deploy from main DELETING them — no longer existed;
- `make deploy` ran clean, all four post-deploy layers green (HTML, JS syntax,
  Puppeteer 16/0, API routes + atlas bin under budget);
- after it, all 8 modules still answer 200, and `/api/atlas/manifest`
  `sources.gitHead` is now `91f61259a`, which `git merge-base --is-ancestor`
  confirms is an ancestor of our HEAD.

**The divergence is closed.** Treat this record as history, not as a live
guardrail. The one thing worth carrying forward is the check itself: before
publishing, confirm the live `gitHead` resolves in this repo AND that whatever
the live tree serves and main does not has been landed first.

Found during the same deploy: `push-dashboard.sh` published
`build_status: 'unknown'` on every deploy because it read only an env var that
`start-session.sh` sets and the deploy path does not. Fixed to fall back to
`.last-build-output.exit` + `.build-clean-stamp`. See
[[publish_path_measures_nothing]] — same shape, third instance.

**s904 (2026-09-18) — it recurred.** `/api/atlas/manifest` `sources.gitHead`
reads `7cb872ea8de4e12b01feebd316f4a779d167efae`, `generated` 2026-09-12,
`sessionNumber` 904 — and that object exists in NO branch, worktree or
reflog of this repository (`git cat-file -t` fails; 6334 commits in
`--all`). The s903 "divergence closed" verdict was true at 91f61259a and is
stale: something deployed on 2026-09-12 from a clone we do not have. The
manifest's `moduleLabels/Descs/Refs` are 436-long label lists with no module
names (the names sit in the detail shards under a key I did not find), so
the "nothing the live tree serves is missing from main" comparison needs the
atlas exporter's own module list, not the manifest. Flagged to the s904 peer
seat before its close-out deploy. **The check is per-deploy, not one-time.**
Measured by the peer seat (s904, 2026-09-18): the live decl-index serves 437
files and SEVEN are absent from main — Foundations/Complexity/
{BoundedVerificationAsymmetry, PhysicalSearchBudget, PolyTime, RandomSAT},
Foundations/Interpretability/FuelBoundedAgreeBF, Foundations/Metatheory/
PvsNPCompiled, Validation/SATHardnessTest — a P-vs-NP-compiled arc from a clone
that ran as "session 904" on 2026-09-12. Pulled verbatim into
`META/orphaned-dashboard-tree-2026-09-18/`; level-3 proposal filed with the
s902-style options (land them on main first, or accept deletion). Until it is
decided, `make deploy` from ANY seat deletes seven real modules from the live
site.

## RE-OPENED 2026-09-18 (s904 close-out) — the guardrail is NOT retired

The check failed again: `/api/atlas/manifest` `sources.gitHead` =
`7cb872ea8` (generated 2026-09-12T02:56Z, `sessionNumber` 904), absent from
every branch/worktree/reflog. The live decl-index serves 437 files; **7 are
not on main** (Foundations/Complexity/{BoundedVerificationAsymmetry,
PhysicalSearchBudget,PolyTime,RandomSAT}, Foundations/Interpretability/
FuelBoundedAgreeBF, Foundations/Metatheory/PvsNPCompiled,
Validation/SATHardnessTest — a P-vs-NP-compiled arc, 4,710 lines). Preserved
verbatim at `META/orphaned-dashboard-tree-2026-09-18/` (commit 7926dcccd);
`prop-2026-09-18-001` (level 3) holds the options. s904 did NOT deploy.
The other clone also ran as **session 904** on 09-12, so journal numbering
collides — Mischa's call. A session summary that says "guardrail CLOSED (s903)"
is stale the moment another machine deploys; the one-command check
(`curl …/api/atlas/manifest | jq .sources.gitHead` then `git cat-file -t`)
must run before EVERY deploy, and the file-set diff (live `/api/decl-index`
`f` list vs `git ls-files`) is the second command when it fails.

**RESOLVED s905 (2026-09-18) — and the "absent clone" was never absent.** It was
a *Mac seat* line: 43 commits 2026-09-03..17 (its own sessions 902–905) pushed
ONLY to sourcehut, because the Mac cannot reach the local Forgejo `origin`
(localhost:2222). `git fetch sourcehut` then `git merge-base --is-ancestor
<gitHead> sourcehut/main` would have found it at any point. This machine's
mirror sync had been REFUSING every push under its rewind guard (main not a
descendant of sourcehut/main) while superend's ledger said "SSH auth failed"
— prop-2026-08-12-004's exact defect hid the divergence. Merged with history
as 8b0a50c80 (Mischa, option B); pushed; sourcehut fast-forwarded to
99b1706e6; `make deploy` from main verified 4/4 layers; live gitHead =
99b1706e6, all seven modules served.
**Standing rule:** before any deploy AND at session start, `git fetch
sourcehut && git rev-list --left-right --count main...sourcehut/main` — a
non-zero right count means another seat is pushing somewhere this machine
doesn't look.


## s911 (2026-09-25) — the check ran, on a stale ref, and read "0 0"

I did run `git rev-list --left-right --count main...sourcehut/main` at session
start, exactly as this note says. It printed `0 0` because I had fetched
`origin` but not `sourcehut`: the remote-tracking ref was three days old. The Mac
seat had pushed nine commits on 2026-09-22, including its own **session 911**
(a dashboard correspondence audit) that fixed the same three failing-row
dashboard strings I then rebuilt from scratch. Found only when I fetched before
cycling. Merged as `3e520c71e` (their journal -> `JOURNAL/session-911m.*`,
client-app.js took theirs, generated data took ours, logs union-merged, one of
their browser tests needed the Linux Chrome flags).

**How to apply:** the check is ONE command with the fetch inside it —
`git fetch -q sourcehut && git rev-list --left-right --count main...sourcehut/main`.
A divergence count on an unfetched ref is not a measurement. Session numbers
also collide when both seats run: the Mac line gets the `m` suffix at merge
(Mischa's s905 rule), so a loop session should not assume `.session-number`
is globally unique until sourcehut is merged.

## s917 merge (2026-10-04..05) — third divergence; the numbering rule REVERSED

The Mac seat (ChatGPT Atlas / Codex; Mischa calls it "astra") ran sessions
913-916 on sourcehut while this seat's s913 was open; both proved the same
Borel calculus / support / Stone results from the s912 plan. Merged as
998a1ea5b (three parents: main, sourcehut/main 39e63df19, the unmerged branch
codex/session-replay-strong-convergence d9a7e1e9b) + b4725b17b, pushed to both
remotes. **Mischa's decision: "Mac numbers stand"** — the s905 suffix-m rule was
reversed because the Mac line's new continuity records (docs/SESSION-CONTINUITY.md)
are create-only and keyed by session/heartbeat number. This seat's s913 work is
session 917; its heartbeats 672/673 became 680/681. Record:
META/s913-mac-merge/MERGE-RECORD.md. **Nothing mechanical reserves 917**: the
allocator takes highest JOURNAL/session-N.md + 1 on either seat. Also check the
codex/* branches on sourcehut, not just main: one held work the Mac never merged.

**s917 — after a two-seat merge, `make deploy` stops at the Proof Atlas
preflight** ("STALE ilean" for every merge-touched module): the merge checks
sources out AFTER the merged oleans were built, and the preflight compares
mtimes (`scripts/build-proof-atlas.py` ~l.370-392). Lake's hash traces say
up to date. Verify with `flock -w 600 .lake-build.lock lake build --no-build
<modules>` (exit 0, "All targets up-to-date"), then `touch` only those
`.ilean` files and redeploy; never pass `--allow-stale` blind.
