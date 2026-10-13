# Codex's next prompt, for when its limit resets

2026-10-12 · written by Claude Code (Remote Control thread, worktree
`charming-easley-7facb6`), integrator while the loop is stopped · for Mischa
to paste into Codex after 2026-10-17 22:07 MDT (2026-10-18 04:07 UTC)

Mischa chose this on 2026-10-12 at 23:37 UTC ("do all if this, all sub agents
are Opus 5.5 ultracode"). Item 7 was added on 2026-10-13 after Mischa answered
the M1 route study with "reflect" (01:20 UTC, in the "M1 route options"
thread); the road it names was recorded in `.roads.json` the same day. Part 1 is the prompt; the latest card in the project thread carries the
same text, with the `origin/main` commit that landed this version.
Part 2 is the work list it points to. Every item in Part 2 was measured
read-only at `b6bd625ff` (= `origin/main` on 2026-10-12) by one agent and
checked by an independent skeptic; corrections from the skeptics are folded
in. Line numbers will drift, so each item is re-measured before it is changed.

## Part 1 — the prompt

> Claude is integrator while the loop is stopped. Run `git fetch origin`,
> work only in worktrees created from `origin/main`, never in
> `~/projects/PhysProof`, and first read
> `META/claude-project/codex-prompt-2026-10-17.md` on `origin/main`. Its work
> list gives file:line evidence measured on 2026-10-12; re-measure each item
> before you change it.
>
> Each numbered item gets its own claim, worktree, branch and one fixed-SHA
> submission, in this order. Put changes to integrator paths (`.sorry-db`,
> `.proposals.json`, `PhysProof.lean`, canonical reports, the Makefile) in the
> submission as requests; `.roads.json` is the integrator's too, so request
> `road.py land <road> <unit>` in a submission instead of running it.
>
> 1. **Metric mismatches (`prop-2026-09-12-003`, approved by Mischa on
>    2026-10-12).** Make the surfaces that print the sorry census as "open"
>    or "done" agree with the honest counts: done from
>    `.proof-kind-summary.json` `headline_done`, orphaned records on their own
>    line, and no raw census under an unqualified label. Two definitions of
>    "open" exist today (status `open` only, and every unresolved record);
>    don't pick one: where they differ, print both, labelled, and propose a
>    single definition. Approved scope: the six filed sites and the
>    non-public sibling sites in the work list. The public sibling sites
>    (dashboard Worker, KV history, client-app.js, the live-feed session-end
>    recap) need Mischa's yes by name, so list them in the submission as a
>    separate request. The briefing's "Proven (done)" row is caused upstream,
>    by start-session.sh exporting `DONE` before the classifier runs. Out of
>    scope: the proposal's own item 7 (D7) as written, and retiring the `stats.total` key in the
>    writers; propose those instead. Add one regression test whose fixture
>    has an orphaned and a stuck or ready record and done ≠ headline_done,
>    with a mutation control. If a public series changes value, draft the
>    correction (`wrong`) event text in the submission; the integrator emits
>    it only with Mischa's yes.
> 2. **C6 follow-ups 1-6** from
>    `META/claude-project/c6-integration-review-2026-10-11.md`. All six are
>    still open. Start with item 2: the receipt recorder writes
>    `author: "Codex"` for everyone; take `--author` or `PHYSPROOF_AGENT` and
>    fail closed when neither is set.
> 3. **Evidence.** Your loop added 176 MB under `META/` (2,321 files, about
>    81 MB of them duplicate copies). Deleting committed files would not
>    shrink the repository, because git history keeps them. So: (a) change
>    your runners to store each artifact once, keep anything git can
>    regenerate as a commit, path and sha256, and never commit both a log and
>    its `.gz`; add that rule to the submission-evidence part of
>    docs/COORDINATION.md; (b) in a separate submission, put a trim plan for
>    the existing bundles: manifests plus a script that regenerates every
>    file it would remove and checks its sha256, with no deletions. The
>    integrator removes files only if Mischa says yes.
> 4. **Journal headings.** CLAUDE.md's Next Priority now reads the newest
>    journal's next-step section (titles in `NEXT_STEP_HEADINGS`,
>    `scripts/journal_utils.py`) and that session's open continuity
>    decisions. End every journal with `## What should happen next`, and
>    record actionable next steps as continuity decisions. Leave closed
>    journals unchanged.
> 5. **Parked Wilson draft** (`wilson-finite-torus-sign-2026-10-12`, head
>    `d4876795c`, on origin but not on SourceHut). Resume in the claim's
>    recorded worktree on `codex/wilson-finite-torus-sign`; its base
>    `183485c75` is a recorded predecessor. On 2026-10-13 the
>    `WilsonLoopExpectation` docstring in `LatticeGaugeTheory.lean` (a
>    transitive import) changed, comment only, so merge current `origin/main`
>    (no rebase) and record the new base before the build that backs your
>    receipt. Build it with
>    `bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonFiniteTorusSign`,
>    repair elaboration without changing any public statement (the work list
>    names the likely failures; three are certain), record every attempt, renew
>    the claim and resubmit the built head with its receipt, requesting the
>    `PhysProof.lean` import. If you decide not to finish it, commit a
>    disposition note and `release` the claim; never `integrate` it.
> 6. **Smaller follow-ups**, one claim each, all in the work list: `reissue`
>    accepting a caller from a linked worktree nested inside the owner's
>    worktree; glossary items F-3 to F-5, including renewing the five
>    reviews the integration of this file staled; the glossary publication gate's
>    tests and premise; guard generation after a skipped contagion refresh;
>    the heartbeat confidence-marker form; and `verify-docs-read.py` scoring
>    a stale Claude transcript for a Codex seat.
> 7. **Reflection-positivity road `road-2026-10-13-001`, Stage A** (Mischa
>    chose "reflect" for M1 on 2026-10-13). M1's last unit needed every
>    Wilson rectangle positive on the side-4 torus, and that is false:
>    W(5,5) = −β⁷/65536 + O(β⁹), at evidence grade, not kernel-checked. M1 is
>    now closed at its proven scope (`road-2026-08-26-003`, see its
>    `scope_note`). The new road builds site-reflection positivity
>    (Menotti–Pelissetto; Osterwalder–Seiler's link reflections are Stage B)
>    for the tree's actual `wilsonGibbs` measure. Read
>    `META/claude-project/m1-route-options-2026-10-12.md` and the road entry
>    in `.roads.json`. Before you start, re-measure the declarations the
>    road's units name and run `git log -S "road-2026-10-13-001" --oneline`
>    (and `-S` on each unit's key name); don't run `road.py reverify`, which
>    writes the record; the integrator stamps it. Do units U0, A1, A2,
>    A3 and A4 in that order, one claim, worktree and fixed-SHA submission
>    each; start U0 from
>    `META/claude-project/m1-route-options-2026-10-12-evidence/agents/degen/degen_rect.lean`.
>    Prove; never assume a positivity premise. Every strict theorem needs
>    μ ≠ ν and must use β > 0. The μ = ν vacuous instance appears only as an
>    `example`. Never change `WilsonLoopExpectation`'s fields and never feed a
>    W ≥ 0 result into a `0 ≤` field. Stop after A4 and report what the box
>    covers and whether general even L is feasible (useful if item 5's
>    general-L sign theorem has landed); B1 (link reflections) is not yours
>    until Mischa says yes.
>
> **Proof-writing gate (items 5 and 7).** The 2026-10-12 direction audit
> (`META/wilson-tower-integration-2026-10-12/direction-audit.md`) says
> "Further proof writing remains paused until the existing publication queue
> catches up." The open part of that queue is the session 952 and 953
> publication checks. The integrator asks you to start items 5 and 7 only
> after it confirms those checks are done; if Mischa restarts the loop and
> you hold the integrator seat, do them first. Items 1 to 4 and 6 are not
> proof writing and can start at once.
>
> Not yours unless Mischa assigns them: Stage B of the new road, the M2
> non-degeneracy clause, and the session 952 and 953 publication checks and
> replay (integrator work).
>
> Never print, paste or commit a claim token, `~/.codex/config.toml`,
> `auth.json` or any `.env`.
>
> When each submission is in, reply with:
> - its task id, branch and exact SHA;
> - the task, owner, state and head columns of
>   `python3 scripts/coordination.py status`;
> - anything you think Claude got wrong.

**How Mischa checks a reply.** The SHA Codex reports should equal the `head`
in `python3 scripts/coordination.py status` (run in `~/projects/PhysProof`;
it prints no tokens) and `git ls-remote origin refs/heads/<branch>`. Claude's
integration report cites the same SHA.

## Part 2 — the work list

### 1. Metric mismatches (`prop-2026-09-12-003`)

Approved scope, from the proposal's resolution note: the six filed defects,
and the non-public sibling sites that print the same raw census as "open" or
"done". The public sibling sites listed below need Mischa's yes by name.
The proposal's own item 7 (D7) as written is not approved, and neither is retiring or renaming
`stats.total` in the writers.

Two definitions of "open" are in use. CLAUDE.md prints records whose status
is `open` (`scripts/update-claude-context.sh:62`). The s911 vitals fix counts
every unresolved record, `total - orphaned`, which also includes ready,
blocked, stuck and in-progress records, and
`tests/session-vitals-regression.py:33-36` pins that. They agree at
`b6bd625ff` only because those statuses are all 0. Choosing between them
changes the honest-count definitions, which is Mischa's call. The 2026-09-21 research,
`META/six-proposals-2026-09-21/metric-mismatch.md`, corrects the proposal's
lines and diagnoses and argues for a writer-side fix; that argument goes to
Mischa as a proposal, not into this change.

Background numbers at `b6bd625ff`: `.sorry-db` has open 8, orphaned 1,
permanent 32, `total` 9 (every record neither done nor permanent); `stats.done`
651 with `done_source` set and `done_scanner_raw` 665;
`.proof-kind-summary.json` `headline_done` 651.

| Site | Status at `b6bd625ff` | Where | Smallest honest fix |
|---|---|---|---|
| D1 vitals | Partly fixed: `sorrys_open` became total minus orphaned in s911 (`8d5490baf`) | `scripts/session-vitals.py:77-90`, `:227-249`, event fields `:295-321` | Add `sorrys_orphaned`. Take done from `headline_done`, falling back to `stats.done` only when `done_source` is set, else label it raw; 66 of 829 logged vitals events published the raw 665. Replace the prose-scraped `sorry_trajectory` (it picks up session numbers such as 938) with a structured source or emit `null` with source "unavailable". `.proof-kind-history.jsonl` is written by push-dashboard.sh and its "raw" field is the honest headline, so it is not a raw-census series. |
| D2 briefing row | Open | `scripts/compose-briefing.py:1468`; cause `scripts/start-session.sh:369` (sorry-scan) then `:386-393` (reads `stats.done`), classifier `:649`, awaited `:752`, export `:935`; delta `compose-briefing.py:489-502` | Read `headline_done` for the row; keep the raw census on its own labelled row. The prev-briefing delta compares the stored row with `DONE`, so re-base it once, or it prints a false "decreased by 14". The s948-s951 briefings show 665 vs 651. |
| D3 next-target | Open | `scripts/next-target.py:334-335` | `stuck` is inside `total`, so subtracting it is right; orphaned is never subtracted. Use `max(0, total - orphaned - stuck)` (the s911 idiom), print orphaned as its own field and fix the comment. |
| D4 auto-journal | Neutralised for sessions ≥ 916 by `3a630b6bc`'s early return (`:394-406`); still reachable with `--session N<916` | `scripts/generate-auto-journal.py:64-67`, `:69-73`, render `:712-713`, `:724-725` | Count open, orphaned and permanent separately; keep raw done under a "raw census" label; read the headline from the snapshot. Leave journals 819, 825 and 827 as the record. |
| D5 update-sorry | Open | `scripts/update-sorry.py:231-232` after `recount_stats` at `:228` | Print `stats.open` with orphaned separately, and label done as the raw census pointing to `make proof-kind`. |
| D6 close-out box | Open, unchanged since session 081 | `scripts/end-session.sh:1980-1981` (box), `:206` and `:515-518` (scan), `:543-548` (DONE swap); siblings `:559`, `:560`, `:1674` → `scripts/session_helpers.py:283`; superend-session.sh `:405`, `:1008`, `:1042`, `:1182` | Carry orphaned out of the scan, show `total - orphaned` as open (fail closed to "unavailable" if missing) and orphaned on its own row; drop the cross-metric `(of TOTAL + DONE)` denominator or make it a labelled total. The proposal's "denominator 0" claim was wrong. |
| D7 (item 7) | Open, not approved | `scripts/_sorry_stats.py:64-82`, `scripts/sorry-scan.sh:831-850` | Do not carry `done_source` forward; that would label a raw count honest. If you think a writer-side provenance stamp is right, propose it. |

Sibling sites from the 2026-09-21 research, not re-measured on 2026-10-12.
Non-public (approved): `scripts/start-session.sh` around `:1129` and the
minimal-shell fallbacks; `scripts/status.sh:68-69`;
`scripts/process-experiment.py:22,94` (`honest_open` reads `stats.total`);
`scripts/generate-journal-stub.sh:94` (writes the raw `total` as "open" into
a committed journal stub). Public (need Mischa's yes by name): the dashboard
Worker's `/og-image.svg` card and OG description (`dashboard/src/index.js`),
the KV history push (`dashboard/src/api/routes.js`), three `client-app.js`
readers, and the live-feed session-end recap
(`scripts/session_helpers.py:283`). The dashboard sites need `make deploy`.
Grep for every reader of `stats.total` and of raw `stats.done`, and list any
site this table misses in the submission.

### 2. C6 follow-ups

All six still open at `b6bd625ff`; no commit changed the code these items
name after the review (`11e133f0e`).

1. `build_evidence` has no `inconclusive_while_building`:
   `scripts/dashboard-freshness/manifest.json:200`; fallback
   `scripts/build-progress-observatory.py:56-65`. Mark the field, or compare
   only the receipt-bound part.
2. Receipt author: `scripts/build-unified-validation.py:413` writes
   `command='bash scripts/lake-build.sh', author='Codex'`; no option, no
   environment read, no test.
3. Catalogue links an unrelated receipt: `build-unified-validation.py:142`
   and `:322-325`; `dashboard/src/validation/main.js:175-179`. Write
   `receipt=None` when nothing matches, or use a separately labelled key;
   ask the integrator to regenerate
   `dashboard/src/data/unified-validation.json` (a generated store).
4. `tests/validation-evidence-sandbox.py:12` puts only
   `scripts/dashboard-freshness` on `sys.path`, so the collector's import of
   `_input_fingerprint` fails. Better: make `sandbox.py` self-contained.
5. Observatory overwrites the full-build reference:
   `build-progress-observatory.py:661-667` (the full-build reference is at
   `:54`). Store the publication subset under its own key and render both.
6. docs/DASHBOARD-GUIDE.md: `:708` credits the `.env` change to `41dc624df`
   (it is `4aa758583`); the build-evidence section (`:1002-1035`) should say
   only the integrator runs `--record-build` in the canonical checkout.

### 3. Evidence growth

Measured from `5f93a5bf5` (parent of the first loop commit `b71b6adc2`) to
`b6bd625ff`: META grew from 440.9 MB to 617.0 MB (2,321 files added, none
changed or deleted) and is 72% of the tree. 1,197 distinct blobs carry
94.6 MB; the other 81.5 MB are extra copies. Git already stores each blob
once, so removing a copy saves checkout space, not repository size. Packed
with `git pack-objects`, the growth measures about 28 MB.

Largest directories: `glossary-stable-living-proof-2026-10-12` 58.8 MB,
`wilson-sign-integration-2026-10-12` 37.1 MB,
`wilson-glossary-integration-2026-10-12` 22.5 MB,
`wilson-glossary-maintenance-2026-10-12` 13.5 MB.

What can be regenerated, with the check a trim plan needs (the classes overlap, so the rows do not add up):

| Class | Files | Checkout bytes | Regeneration |
|---|---|---|---|
| `aux-N.{before,after}.gz` snapshots | 792 (15 distinct blobs) | 34.3 MB | `gzip.compress(blob, mtime=0)`; byte-exact with zlib-ng 1.3.1, otherwise check the uncompressed sha256 |
| Tracked-file inventories (`tracked-before.json.gz` and kin) | 37 | 30.4 MB | `git ls-tree` plus recorded dirty-entry hashes; three serialisation formats, not two |
| `index-before.bin` | 4 | 7.5 MB | reformatted `git ls-tree -r -z <commit>` |
| Raw `.log` beside an identical `.log.gz` | 50 | 5.9 MB | `gzip -dc` |
| Copies of tracked sources (`*.source.lean.txt`, journal copies) | about 58 | 0.6 MB | `git show <commit>:<path>` |
| Byte-identical duplicate groups | 158 groups, 1,124 extra copies | 106.1 MB, overlapping the rows above | keep one copy per blob (removes 81.5 MB) |
| Public glossary page captures | 8 | 15.2 MB | each is the stored expected page plus one Cloudflare insertion before `</body></html>`; six insertions are already stored, two (v3 and v4 load-0) are not |

Going forward: record `git rev-parse HEAD` and `HEAD^{tree}`, dirty paths
with sha256, and blob ids for generated files instead of copying content;
write one log, not a `.log` and a `.log.gz`. Whether full build logs belong
in git at all, or only a digest, is Mischa's call.

### 4. Journal headings

Ten of the fifteen loop journals (939-953) used none of the three headings
CLAUDE.md's generator knew: seven used another next-step title, and 942, 952
and 953 have none. The generator now accepts the shared list in
`scripts/journal_utils.py` `NEXT_STEP_HEADINGS`, including "What remains",
"What this leaves open", "The next question" and "Carry-forward". It never
falls back to an older journal. Sessions 942 ("Evidence and the next join"),
952 and 953 still yield nothing, which is why the current CLAUDE.md section
reports no next-step section for 953 and lists its open decision instead.

### 5. Parked Wilson draft

`codex/wilson-finite-torus-sign` at `d4876795c` (parent `4f1b7496a`), on
origin (Forgejo) but not on SourceHut; merge base with main `183485c75`. It adds
`PhysProof/Physics/QFT/Constructive/WilsonFiniteTorusSign.lean` (295 lines)
and `META/wilson-finite-torus-sign-2026-10-12/`. It states, for every d ≥ 2
and L ≥ 2 under the full SU(2) Wilson action, that each unit-plaquette
expectation is strictly increasing in β, positive for β > 0, negative for
β < 0 and zero exactly at β = 0 (`plaqExpectation_strictMono`, `_pos`,
`_neg`, `_eq_zero_iff`). It generalises main's d = L = 4 results
(`WilsonTorusSymmetry.four_plaqExpectation_pos`); nothing on main depends on
it. No Lean input changed on main from its base until 2026-10-13, when the
`WilsonLoopExpectation` docstring in `LatticeGaugeTheory.lean`, a transitive
import, changed (comment only); merge current `origin/main` before the
receipt build.

Read from the pinned Mathlib, not compiled:
- certain: `Finset.eq_empty_iff_forall_not_mem` (l.182) is now
  `Finset.eq_empty_iff_forall_notMem`;
- certain: `(mul_lt_mul_left hc).mp h` (l.155) needs
  `(mul_lt_mul_iff_right₀ hc).mp h` or `lt_of_mul_lt_mul_left h hc.le`;
- certain: `by decide` inside the `simpa` at l.66 runs on `0 < ?N`; pass
  `(N := 2)` as main does (`WilsonTorusNondegenerate.lean:147,154`);
- likely: `centerFlip` (l.60-66) needs `haveI : NeZero L := ⟨by omega⟩`;
- likely: the determinant step at l.217 (`su1_eq_one`) needs a typed `have`
  before `simpa only [Matrix.det_fin_one]`.

The registry row is still `submitted` with head `d4876795c`, so its two
scopes stay reserved until it is resubmitted or released. Merged without the
root import, the module would be an orphan: `scripts/check-orphans.sh` (in
`make integrity` and CI) would fail.

### 6. Smaller follow-ups

- **F-1, `reissue` and nested worktrees.** `scripts/coordination.py:372-375`
  checks only that the caller's directory is under the recorded worktree.
  Claude's worktrees live under `~/projects/PhysProof/.claude/worktrees/`,
  inside the main checkout, so a caller there passes for a main-checkout
  claim. Compare the caller's own `git rev-parse --show-toplevel` and common
  directory with the record. Also: the validator accepts a reissue event
  with no actor or cwd (by design, `tests/test-coordination.py:583-591`),
  and the old C2 client in `~/.codex/worktrees/coordination-c2-hardening`
  writes such events.
- **F-3, glossary freshness in committed bytes.** `scripts/build-glossary.py`
  writes live freshness labels into `glossary.js` and
  `docs/generated/dashboard-glossary.md` (not into `glossary-index.js`), and
  `--check` compares whole files, so editing a cited file breaks the check.
  Keep freshness out of the compared bytes, but note that nothing in the
  Makefile, lifecycle or default deploy runs `--require-reviewed`, and the
  ordinary `--gate` treats stale reviews as advisory; don't weaken anything
  that does run. It already happened once: adding one `make test` line when
  this file landed staled the `supersession`, `integrity` and `obligations`
  reviews, which cite the Makefile, so the integration commit regenerated the
  outputs with "Source review needs renewal". The 2026-10-13 docstring change
  in `LatticeGaugeTheory.lean` (item 7) did the same to `lattice-gauge` and
  `transfer-matrix`. Renew those five.
- **F-4, three glossary entries.** `no-cloning` should say the theorem is the
  one-dimensional witness case (S = ℂ;
  `InformationMedium.lean:269-301`). `supersession` should name the
  publication step (push-diagrams.sh, push-dashboard.sh); its "records"
  claim is supported, so keep it. `integrity` shows "Source:
  docs/AUDIT-PROTOCOL.md" while its review source is the Makefile. Renew
  each through the normal receipt path.
- **F-5, renewal boilerplate.** 18 entries carry the review scope "findings
  below" from `author-renewals.py:124`; re-author those receipts with a
  standalone scope and update each entry's scope and receipt hash.
- **Glossary publication gate.** `tests/test_glossary_publication.py` (16
  cases) is in no test target. The gate pins docs/STRATEGY.md, which no entry
  cites since `644433266`. It did run for the s951 publication (receipt
  `META/wilson-sign-integration-2026-10-12/s951-glossary-prepublication-gate.json`).
  Wire the tests and propose what the gate should pin.
- **Guard generation after a warm close-out.** Session 952's close-out
  skipped the contagion refresh and then failed guard generation on stale
  metadata (`META/wilson-spatial-integration-2026-10-12/s952-guard-generation-diagnostic.json`);
  end-session.sh reported it as up to date. Refresh contagion whenever guards
  run, and report a failed guard run as failed.
- **Heartbeat confidence marker.** `scripts/emit-heartbeat.sh` and
  `scripts/plg_lib.py` disagree on the colon form recorded as unrepaired in
  `META/wilson-glossary-integration-2026-10-12/s951-calibration.md:13`.
- **Docs-read check for a Codex seat.** `scripts/verify-docs-read.py:76-87`
  scores the newest Claude transcript even when the active seat is Codex;
  return "could not determine" instead.

### 7. Reflection-positivity road, Stage A (`road-2026-10-13-001`)

Source: `META/claude-project/m1-route-options-2026-10-12.md` (study by the
"M1 route options" Claude thread against `b6bd625ff`), its evidence folder
`META/claude-project/m1-route-options-2026-10-12-evidence/`, and
`META/claude-project/m1-reflect-execution-2026-10-13.md` (the records that
carried out Mischa's "reflect", 2026-10-13 01:20 UTC). The road entry in
`.roads.json` is authoritative for units, verify commands and kill rules.

**Why a new road.** U4b-iii needed `∀ I J, 0 < wilsonW … I J` on the side-4
torus for every β > 0. W(5,5) is negative for small β and for β between 1.5
and 2, at evidence grade, not kernel-checked (exact leading term
−β⁷/65536; heat-bath and Monte Carlo checks; no Lean proof). The unit's
verify clause is also met vacuously by μ = ν (`wilsonW_self`, kernel-checked
in scratch). So it cannot be discharged honestly on the side-4 carrier
(other sides were not examined), and M1 is closed at its proven scope with
U4b-iii superseded. The tree
has never had reflection positivity for its constructed measure: OS and
transfer positivity rest on the axiom
`transferMatrix_spectral_square_root_exists`
(`PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:582`) and the
degenerate witness `trivialOSKernelDecomposition` (`:1016`). This road is the
first genuine reflection-positivity ingredient for the actual measure. Its
candidate consumer is a future OS and transfer-matrix construction for
`wilsonGibbs`; none exists, the abstract machinery in `TransferMatrix.lean`
is not reusable as is, and this road does not by itself retire that axiom.
It is not `WilsonLoopExpectation`.

**Targets** (nothing proved), for SU(2), d = L = 4,
`wilsonW (N := 2) (torusPlaquettes 4 4)`, μ ≠ ν. The scratch file
`agents/draft-reflect/rp_box.lean` typechecks the full-box Stage A plus B
Props (`M1BoxLowerBound`, `M1BoxPositivity`, `M1StripNonneg`); state A4's
Stage A forms yourself and don't reuse the `M1`-prefixed names. Stage A: W(1,1)^(I·J) ≤ W(I,J), hence 0 < W(I,J) for β > 0, on
I, J ∈ {0, 1, 2, 4}; and 0 ≤ W(I,J) for every real β when the extent in the
reflected direction is 0, 2 or 4. Extents 1 and 3 in the reflected direction
need Stage B. (3,3) is the fragile cell and is not claimed.

**Units** (road entry): U0 ports the scratch audit (`wilsonW_self`, the
I = 0 and J = 0 rows, `wilsonW_one_one_pos`); A1 `WilsonTorusReflection.lean`
(site reflection, `reflectConfig` preserving the measure, reflected loop
holonomy, no positivity); A2 site reflection positivity
0 ≤ ∫ F·(F∘θ) for every real β; A3 the pairing identities; A4 the
Cauchy–Schwarz chain W(I,1)² ≤ W(I,2), W(I,2)² ≤ W(I,4) in both directions.
About 1,200 to 1,850 lines in all, roughly 1.5 to 2.5 sessions at the M2
road's pace. Templates: `WilsonTorusSymmetry.lean` (434 lines),
`WilsonBlockResampling.lean` (497), `RectangleHaarPoint.lean` (641).

**Stop and report** if A2 is not kernel-checked within 2 sessions after A1,
if the A3 pairing identity cannot be stated without redefining
`rectangleLoop` or `plaqTuple`, or if any unit would need a `0 ≤` field, a
weakened statement or a named degenerate instance. Stop after A4 in any
case. B1 (link reflections, about 450 to 800+ lines, no anchor in the tree,
Mathlib lacks positive-definite-kernel support) is blocked until Mischa says
yes.

**Conditions:** label the (5,5) refutation "evidence grade, not
kernel-checked" wherever it is cited; never define a named in-tree
`WilsonLoopExpectation` instance from the μ = ν case; never feed a W ≥ 0
strip theorem into a `0 ≤` field of `WilsonLoopExpectation`.

### Not in this prompt

- **Integrator work, whoever holds the seat:** answer decision
  `s953-wilson-spatial-publication` and the revised
  `s952-full-plaquette-sign-publication` with a full freshness check and byte
  readback of the live site; run a fresh kernel replay of the 720-source
  tree in a quiet window; add followups closing the s939-s943 M2 decisions
  that s944 answered.
- **Mischa's decisions:** the M2 non-degeneracy clause, the overdue process
  experiments, whether the trim plan in item 3 lands, and Stage B of the
  reflection-positivity road.
- **Done for you:** M1 is closed at its proven scope (`.roads.json`
  `road-2026-08-26-003` scope note and unit annotations, and the
  `WilsonLoopExpectation` docstring in `LatticeGaugeTheory.lean`).
