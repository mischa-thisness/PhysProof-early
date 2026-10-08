# s920 verify — empirical pill (adversarial)

Verifier: subagent, read-only. Started 2026-10-06 ~19:05 MDT. HEAD 50f5f1589674f48ff9809d2718bbdab00e9d2a68.
Claim under test: mapper slice empirical.md F1/F2/F6/F7/F8 as summarised in the brief.


---

## Verifier B — F4 "validated" strict-bounds clause (adversarial)

Verifier: subagent, read-only. Started 2026-10-06 (HEAD 50f5f1589). Claim under test: F4 as quoted in the brief
(validated N/M strict bounds; code-bundled; stale_now no; gap = disconnected from Lean + F6 fallback).
Findings appended one at a time below.

---

# s920 verify — "sources" pill (literature) (adversarial)

Verifier: a separate subagent, read-only. Started 2026-10-06 ~19:06 MDT. HEAD 50f5f1589. I am appending this section to verify-empirical.md because the brief told me to; it has nothing to do with the empirical pill section above.

## L1. Chain and live value (CONFIRMED)
- Client: `dashboard/src/html/client-app.js:8278-8280` renders the pill only `if (intelData && intelData.literature && intelData.literature.total_distinct)`.
- Endpoint: `dashboard/src/api/routes.js:548-551`. GET /api/intelligence returns KV "intelligence" as is.
- Store merge: `scripts/push-dashboard.sh:1063-1078` copies `.literature-index.json` into `intelligence['literature']`, with `generated` passed through from the store (line 1069). The `except Exception: pass` at 1077-1078 means a malformed store leaves the key out without any message, and the pill disappears.
- The store is untracked: `git ls-files --error-unmatch .literature-index.json` gives "did not match any file(s) known to git", rc=1. It is ignored by `.gitignore:97`.
- Producer: `scripts/extract-literature.py:35` (OUT_PATH), `:159` (write), `:43` (SESSION_RE), `:94` (glob `session-*.md`). The only argument it reads is `--quiet` (line 80). There is no output flag.
- Live (curl GET /api/intelligence at ~19:06 MDT): generated 2026-10-07T00:19:07+00:00, total_distinct 471, total_citations 716, journals_with_literature 204, journals_parsed 844. This matches the local store field for field (mtime 2026-10-06 18:19:07.78 -0600).
- Fresh, read-only: I imported the module with OUT_PATH redirected to `META/s920-header-freshness/scratch/verify-literature/fresh.json` and got 471 / 716 / 204 / 844. With the widened regex `session-(\d+)[^/]*\.md$` I got 471 / 716 / 204 / **850** parsed. So the 6 suffixed journals add nothing today. The shipped store's mtime is unchanged.
- **Stale now: NO.**

## L2. Which paths regenerate the store (CONFIRMED, and narrower than the mapper said)
- Running `grep -rl "extract-literature\|literature-index"` over the whole repo, excluding .lake, node_modules, META, JOURNAL and .git, finds callers only in `scripts/end-session.sh:413` and `scripts/superend-session.sh:589`. The other hits are the producer itself, the push-dashboard.sh comment at :1061, client-app.js help text, .gitignore and old `.loop-cycle-*.log` / `.resume-*.log` logs. Nothing in .githooks/, .claude/, the Makefile or a daemon config calls it.
- `end-session.sh:413` is unconditional. It sits at top level after `wait` at 357-367 and is outside every `if $SKIP_REDUNDANT` / `$WARM_END` block. I checked this with an awk scan of unindented if/fi between lines 160 and 420: the last top-level `fi` before 413 is at 355. So `--warm` loop closes regenerate it as well.
- The mapper's `|| echo` "fail-open" note is accurate, but only an exception can trigger it. The producer always exits 0 (docstring :23), so a crash does not stop make end, and push-dashboard.sh then ships the previous file.
- `refresh-dashboard-metrics.sh:21-39`: 19 producers, none of them extract-literature.py (CONFIRMED by cat -n). `deploy-dashboard.sh:51` calls it, then `:863` push-dashboard.sh.
- I checked the cited publish paths that do not regenerate: `Makefile:300` (supersession → push-dashboard.sh), `:881` (regenerate), `:889` (deploy), `:896` (sync), `start-session.sh:1101/1103` (SKIP_JOURNALS=1 push), `start-parallel-session.sh:275`, `push.sh:69` (`dashboard)` exec push-dashboard.sh). All CONFIRMED.
- **Correction to the mapper. `session-loop.sh` loop_publish is not an independent stale path.** Both of its call sites run directly after end-session.sh in the same iteration: `session-loop.sh:714` (`end-session.sh --warm`) is followed by `:727` loop_publish, and `:895` (final end-session.sh) by `:906` loop_publish. Phase A has therefore just regenerated the store. The only exposure is a journal Literature edit made between end-session Phase A and the deploy a few minutes later, which no agent does mid-close-out.

### B1 — cited lines: CONFIRMED with small offsets
- Count loop client-app.js:8085-8101 (`var valPassCount = 0, valTotalCount = 0;` at 8085, `valPassCount++` at 8097): confirmed.
- Tooltip clause is at client-app.js:8142 (not 8139): `if (hasBounds) ttl.push(valPassCount + '/' + valTotalCount + ' strict bounds cleared by measurement at 1σ');`
- Fallback pill value client-app.js:8152-8153 (`} else if (hasBounds) { vPillVal += ... valPassCount + '/' + valTotalCount ...`): confirmed; only reached when `hasExp` is false (8129-8130, 8148).
- Alias client-app.js:4096 `if (which === 'validation' || which === 'validated' || which === 'experiments') { renderValidationModal(); ...}`: confirmed.
- client-app.js:18572 `var PHYS_DATASETS = ${JSON.stringify(BUNDLED_DATA)};` and 18880 `var FORMAL_BOUNDS = [`, 19077 `function checkBound(`: confirmed.
- client-app.js:28 `import { BUNDLED_DATA, MASSGAP_PIPELINE } from '../lib/bundled-data.js';` (compile-time import into the worker bundle).

### B2 — live value: CONFIRMED 18/22
- `curl -s https://physproof.thisness.us/` -> 200, 2,203,401 B, `cache-control: public, max-age=300, stale-while-revalidate=3600` (curl -I, 2026-10-07 01:06:07 UTC).
- node script (scratchpad scripts/valcount.js, extracts `var PHYS_DATASETS = ...;`, `var FORMAL_BOUNDS = [...]`, `function checkBound(...)` from the
  live HTML and replays client-app.js:8085-8101): `RESULT 18/22`. The 4 failures match the mapper: Q_erase, Q_quantum (landauer-bound),
  0⁺⁺ 1.66 ≤ 1.66 (glueball-hierarchy), α_s(1.5T) (asymptotic-freedom), each detail ending "(does not violate LHV)".

### B3 — writers of bundled-data.js: none (mapper CONFIRMED)
- `grep -rln -e bundled-data -e BUNDLED_DATA scripts dashboard/src Makefile .githooks tests` -> only readers:
  dashboard/src/api/data.js:6 (import; Tier-3 fallback for /api/data/*), client-app.js:28, scripts/check-dashboard-build.sh:72 and
  scripts/check-doc-freshness.py:636 (both lint prose literals in the file; neither writes it), scripts/check-insider-density.py:914 (exclusion regex).
- No producer, no publish path regenerates it. Last commit b38e77a2a 2026-08-05 (`git log -5 -- dashboard/src/lib/bundled-data.js`).

# s920 verify — "derived" pill (⊢ N + files_with/files_total micro-meter) (adversarial)

### D1 — cited lines: CONFIRMED, small offsets
- Producer block: comment header at scripts/push-dashboard.sh:122, regex at :136 `^\s*theorem\s+(\w*_matches_derived\w*)\b`, glob `PhysProof/Validation/**/*.lean` at :140, nested write `sorry_db['derived_bounds'] = {count, items[:200], files_with, files_total}` at :154-157, bare `except Exception: pass` at :158-159. CONFIRMED (the mapper's ":121-159" range is right).
- Client: pill at client-app.js:8168 `var derivedB = (db && db.derived_bounds) || null;`, render guarded by `count > 0` (:8169), meter at :8176-8178. Modal at :2757 reads `appData.state.sorry_db.derived_bounds`. The mapper's ":2756" is one line off.
- Store: the only `put("current-state")` is routes.js:718, inside `/api/sync` (:684). It writes `sorry_db: body.sorry_db` verbatim (:711), so derived_bounds is replaced wholesale on every sync. `grep -rn current-state dashboard/src` finds no other writer. CONFIRMED.

### D2 — writers and publish paths: none missed (mapper CONFIRMED)
- Callers of /api/sync: `grep -rln api/sync scripts .githooks Makefile dashboard` gives exactly one POST, push-dashboard.sh:1296. The other hits are comments or a client-side code sample. No `wrangler kv ... put` of current-state anywhere in scripts/ or Makefile (grep: none).
- Every cited caller line is CONFIRMED verbatim: deploy-dashboard.sh:863, end-session.sh:1744, start-session.sh:1101 (and :1103, the broken-build branch), superend-session.sh:906, start-parallel-session.sh:275, push.sh:69, session-loop.sh:275-276 (calls deploy-dashboard.sh). Makefile :300 (supersession), :881 (regenerate) and :896 (sync) also call it.
- No path publishes without recomputing, because the recompute sits inside the only writer. `published_without_regen_by: []` is CONFIRMED.
- .githooks/post-commit has no push-dashboard or /api/sync call (`grep -n "push-dashboard\|api/sync\|deploy" .githooks/post-commit`: no hits). A commit that adds a `*_matches_derived` theorem therefore reaches the pill only at the next lifecycle push. That is the generic commit-to-publish lag (publish-paths.md F7, verify-physics-signature.md V8), not something specific to this stat.

### D3 — live value vs fresh recompute: IDENTICAL (not stale now)
- `curl -s https://physproof.thisness.us/api/state` (saved to scratch/verify-empirical-derived-state.json): git_hash 50f5f1589, synced_at = lastSync 2026-10-07T00:32:43.688Z, derived_bounds count 66, files_with 38, files_total 85, 66 items.
- Read-only Python recompute with the same regex over the working tree: 66 / 38 / 85. Item set difference is empty both ways, and the item lists are equal in order.
- `git status --porcelain -- PhysProof/Validation` is empty, so the working tree equals HEAD for this input. The last commit touching Validation is e844da3bc at 2026-10-06T23:56:26Z, before the 00:32:43Z sync.
- Seats: `git ls-remote sourcehut refs/heads/main` returns 50f5f1589674f48ff9809d2718bbdab00e9d2a68, which is HEAD. The Mac seat's publish target is level with this tree right now, so no cross-seat divergence exists today.

### D4 — client delivery: the HTTP cache and lite poll self-heal (mapper's "client race does not affect it" CONFIRMED, with mechanism)
- derived_bounds travels only in the full /api/state body. The lite body (routes.js:290-303) carries `lastSync` but no `state`.
- After a push, the lite tick sees `appData.lastSync !== newData.lastSync` (client-app.js:21537-21538). It sets `_stateHydrated=false` and schedules a full refetch (:21540-21541). `_stateHydrated` returns to true only when a full payload lands (:21559).
- An overlapping or swallowed 80 ms refetch (`_fetchInFlight` guard, :21481) only delays the full fetch to the next poll.
- The HTTP cache is `public, max-age=10, stale-while-revalidate=60` (routes.js:174-178; curl -I confirms). Suppose a post-push full fetch falls inside the SWR window and the browser serves the previous full body. That body carries the OLD lastSync, so the next lite tick sees a mismatch again and refetches (:21537). By then the background revalidation has refreshed the cache entry.
- Worst case is therefore about 70 s plus one poll. A stale full body cannot stick, because the staleness signal (lastSync) travels inside the same body.
- The header re-renders on the full fetch: `appData = newData` followed by `renderHeader(); renderStats();` (client-app.js:21756, :21798-21799).

### D5 — the mapper's four residuals, each checked
1. **Cross-seat last-writer-wins: REAL in mechanism, not manifest today, and generic.** routes.js:710-718 (inside the /api/sync handler at :684) writes current-state with no ordering against the stored git_hash. push-dashboard.sh has no ancestry check before the POST (`grep -n "is-ancestor\|merge-base\|api/state" scripts/push-dashboard.sh`: no hits).
   - It has been reached historically: the memory record project_dashboard_published_from_absent_clone describes a divergent Mac tree carrying `Validation/VericodingTest.lean`, which would move files_total.
   - Today sourcehut main = HEAD = the live git_hash (D3).
   - This is not specific to derived_bounds. It applies to every field in the /api/sync payload.
2. **"Counts source text, not the build": NOT manifest.**
   - Every one of the 66 regex matches is a compiled declaration. For each, `.lake/build/lib/lean/<file>.ilean` exists, is newer than its source, and has the theorem in `decls`: 0 missing, 0 older than source, 0 not found.
   - A body scan from each theorem line to the next top-level command, with comments stripped, finds no `sorry` token in any of the 66.
   - The theoretical hole stays: a theorem inside a `/- -/` block comment, or in a file that fails to compile, would still be counted. It is a correctness concern, not a freshness one.
3. **AreaTheorem out of scope: CONFIRMED.** PhysProof/Foundations/Holography/AreaTheorem.lean:305 `theorem gw150914_horizon_area_theorem_matches_derived` lies outside the Validation glob. The atlas treats it the same way on purpose (build-proof-atlas.py:1666 excludes non-Validation files from the lock count).
4. **Atlas lock marks: CONFIRMED, not a header stat.** The regex is at build-proof-atlas.py:1296 (the mapper said :1295; that line is the comment above it). The atlas is rebuilt only by deploy-dashboard.sh:58 and `make atlas`/`atlas-force` (Makefile:1234-1235). A `make end` without a deploy refreshes the pill but leaves the atlas locks behind. That belongs to the atlas page, not the header.

## L3. NEW, beyond the mapper: the pill is regenerated but has been frozen since s907, because the producer can no longer parse the journal format (CONFIRMED)
- In `.literature-index.json`, `per_session_counts` covers the last 40 sessions with literature. Its newest key is **907**: `{..., '901': 3, '906': 4, '907': 4}`. No session after 907 contributes anything.
- I scanned every journal read-only with the producer's own regexes: **390** journals have a `## Literature` heading but zero countable bold-lead bullets. These include session-902..905, 902m..905m and 909..915.
- s909 (`JOURNAL/session-909.md:47-51`) and s913 (`:106-116`, which cites Stone, Annals of Math 33 (1932), DOI 10.2307/1968538) write their literature as prose. `BULLET_RE` (`extract-literature.py:41`) only matches `- **...**`, so these count as 0.
- s917, s918 and s919 title the section `## Literature / Evidence` (`session-917.md:268`, `session-918.md:126`, `session-919.md:204`). `SECTION_RE` (`:38`) requires `Literature\s*$`, so the section is not found at all. s919:206-221 contains six real citations (Margolus–Levitin 1998, Cybenko 1989, Lieb–Ruskai 1973, Berry–Keating 1999, Husemoller, Solovay 1971), written as plain `- ` bullets that are not bold. The producer would miss them even if the heading regex accepted the title.
- s916 has no Literature heading.
- Consequence: the "sources" number has no path by which it can rise for sessions written in the current style. Every make end recomputes it, stamps it with a fresh `generated`, and gets the same 471. The fresh stamp makes it look current. This is a larger freshness defect than the publish-path gap, because no wiring fix changes it.

### D6 — VERDICT: real=false (the mapper's "not stale" holds; I could not refute it)
- The pill's value is recomputed from source inside the only KV writer path, push-dashboard.sh:136-157, which feeds the single POST at :1296. No publish path can ship an old derived_bounds. The live value (66/38/85) equals a fresh recompute item for item.
- The client cannot keep an old body past about 70 s plus one poll (D4).
- What remains is not a freshness gap specific to this stat:
  - the commit-to-publish lag shared by every header stat (no post-commit push);
  - cross-seat last-writer-wins, generic to /api/sync and not manifest today;
  - source text versus build, a correctness concern that is not manifest (all 66 compiled, no sorry).
- Smallest fix, if the generic cross-seat guard is wanted: in routes.js `/api/sync`, before the put at :718, read the stored `current-state.git_hash`. Reject with 409 unless the incoming body carries `force` or an `ancestor_of_live` flag that push-dashboard.sh computes with `git merge-base --is-ancestor <live_hash> HEAD` after a `curl /api/state?lite=1` (the lite body would need git_hash added). That one guard covers every publish path, because they all funnel through push-dashboard.sh:1296. No change is needed for the derived pill itself.
- UNCHECKED: whether any Validation file currently fails to compile while its stale .ilean still lists the decl. All ileans are newer than their sources, but I did not run lake.
- Size of the miss, read-only: I took the producer's strict key set (471) and parsed sessions 908-919 leniently (heading `Literature\b.*`, plain `- ` bullets, Evidence bullets excluded). That gives **12 distinct keys that are not in the 471**. About 10 are genuine sources: s917 Schmidhuber, Lindley, Bellemare, Mittal–Gupta; s918 method of types (Cover); s919 Margolus–Levitin, Cybenko, Lieb–Ruskai, Berry–Keating, Husemoller. Two are evidence or preprint lines. This does not include the prose citations in s909-915.
- A fully lenient parse of every journal gives 1053 distinct, written to `scratch/verify-literature/lenient.json`. It over-counts, because old plain bullets are not always citations, so it is only an upper indication and not a corrected value.

## L4. The post-Phase-A edit actually happens, and the close-out workflow causes it (CONFIRMED in git history)
- In end-session.sh the extract runs in Phase A (`:413`). The journal-quality diagnosis that flags missing journal sections runs afterwards in Phase B (`:963`, `journal-quality.py --diagnose`). A close-out can therefore tell the agent to add a Literature section after the literature index has already been built.
- Real instance, s906. `a14d51a0e` (2026-09-19T17:05:03, "s906: road-001 U6 complete...") is the make end commit: it touches `.session-number`, `.sorry-db`, `.proof-kind-history.jsonl` and `JOURNAL/activity.log`. 107 s later, `7510fc235` (17:06:50, "journal 906: the five sections the close-out flagged as missing") adds `## Literature` with 4 bold-lead bullets (`git show 7510fc235` hunk at +115).
- Measured at HEAD, those 4 keys come from s906 alone: `parlett|1998`, Horn & Johnson Thm 4.5.7, "cauchy interlacing", Reed & Simon I Thm VII.2. That is +4 distinct sources the s906 close-out store did not contain.
- On the Linux first-parent line, the next commit that touches the close-out stores is `1ad0ddb18`/`e4326b763` on 2026-09-25: `git log --first-parent --since=2026-09-19T17:06 -- .sorry-db .proof-kind-history.jsonl JOURNAL/activity.log`. The only exception is the 2026-09-21 Mac merge `2d6aed402`. Any `make session` or `make deploy` on this seat in that window shipped a store without those 4 sources. I cannot see whether a publish actually happened in the window, because no dated publish log exists in git (UNCHECKED).
- Across 88 first-parent commits in the last 400 JOURNAL-touching commits that changed Literature keys (`scratch/verify-literature/lit-changes-400.jsonl`), every other case is a journal written before its close-out. One more, s849 `d043652c3`, came after a `session 849:` commit, but that commit is itself labelled the 849 close-out run, so it is not a gap. The gap is reachable, it has happened once in about 90 sessions, and it is small: +4 on 471.

## L5. Does the mapper's fix reach every publish path? (CONFIRMED yes, but the mapper misstated why)
- `refresh-dashboard-metrics.sh` is called from `push-dashboard.sh:77`, unguarded, under `set -euo pipefail` (`:13`), and from `deploy-dashboard.sh:51`. A line added there therefore runs on every push-dashboard.sh invocation: make sync (`Makefile:896`), regenerate (`:881`), supersession (`:300`), start-session.sh:1101/1103, start-parallel-session.sh:275, push.sh:69, end-session.sh:1744, superend-session.sh:906 and deploy-dashboard.sh:863. It also runs once more at deploy-dashboard.sh:51.
- Heartbeats are already regenerated at push time (`push-dashboard.sh:83`, extract-heartbeats.py), and references at `refresh-dashboard-metrics.sh:34`. The narratives input to the PLG pill is UNCHECKED.
- `|| exit $?` matches the neighbouring lines. The producer always exits 0 unless it crashes (`:23`), so this only turns a crash into a failed push, which is the fail-closed behaviour wanted.
- The wiring fix does nothing for L3. The pill would still read 471 on every publish.
## V1 — server-side store and publish paths: mapper CONFIRMED (no unregenerated publish path found)

- push-dashboard.sh:13 `set -euo pipefail`; push-dashboard.sh:77 `bash scripts/refresh-dashboard-metrics.sh "$UNIVERSE_FILE"` (unconditional).
- refresh-dashboard-metrics.sh:5 `set -euo pipefail`; :21 sorry-scan.sh `|| exit $?`; :29 `python3 scripts/extract-experiment-benchmark.py || exit $?`.
  So every push-dashboard.sh run rewrites data/experiment-benchmark.json from Validation/ source + fresh .sorry-db before shipping, fail-closed.
- push-dashboard.sh:906-928 reads data/experiment-benchmark.json into intelligence.experiment_benchmark {stats, generated, experiments(trimmed)};
  the block is wrapped in `except Exception: pass` (:927-928) — a parse failure would silently DROP the key (pill falls back to the code-bundled
  bound count), but the producer it just ran writes that file, so this is only reachable if the producer writes invalid JSON. Not observed.
- Only writer of KV "intelligence": routes.js:744 inside POST /api/sync (grep of dashboard/src/api/routes.js + dashboard/src/index.js for
  `intelligence` -> only :549 get and :744 put). deploy-dashboard.sh writes KV directly only for claude-md (:538), lean-file:* (:597),
  decl-index (:623), atlas blobs (:660/:662), paper:* (:696) — never "intelligence". No other script references /api/sync
  (`grep -rn /api/sync scripts/ .githooks/ Makefile` -> only push-dashboard.sh and a comment at deploy-dashboard.sh:534).
- Therefore "published_without_regen_by: []" holds for this store. Live = fresh right now: local data/experiment-benchmark.json generated
  2026-10-07T00:31:48.730162+00:00 (differs from HEAD only in the `generated` stamp; HEAD stamp 00:19:07, same 329/324/5/7 domains).

### B4 — REFUTES the mapper's "There is no upstream for it to drift from": bundled-data.js duplicates Lean Validation records and HAS drifted from them
The bundled measurements that feed the 22 strict-bound rows are hand copies of records that also live in PhysProof/Validation/, and two
Lean-side corrections never reached the bundled copy:
- α_s(m_τ): PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:223 `value := 314 / 1000 -- 0.314` (docstring :130 "refreshed s726
  from PDG 2014's 0.330(14)"; commit 0c32b022e 2026-07-23 "value-refresh pass LANDED — alpha_s(m_tau) 0.330(14)/PDG2014 -> 0.314(14)/PDG2024").
  bundled-data.js:163 still `symbol: 'α_s(τ)', value: 0.330, uncertainty: 0.014` (in since 9ddf3c782, 2026-03-28), inside a dataset stamped
  `updated: '2024-08-15'` (couplingRunning), so the stamp also misdates the PDG 2014 value.
- Glueballs: PhysProof/Validation/ParticlePhysics/GlueballTest.lean:217-218 0⁺⁺ `1710/1000 ± 94/1000` (also 2⁺⁺ ±0.124 :233, 0⁻⁺ ±0.125 :245),
  restored the dropped ±80 MeV systematic in s797 (commit 04348a63e 2026-08-07 "two false experimental records fixed"; docstring :207-211).
  bundled-data.js:36-38 still carry the stat-only σ 0.050 / 0.030 / 0.035, i.e. the record the s797 audit called false.
- α_s high-Q row: bundled-data.js:168 `α_s(1.5T)` 0.087 ± 0.006 at Q≈1.5 TeV; the Lean row is alpha_s_1tev 0.0876 ± 0.0047 at 1 TeV
  (AsymptoticFreedomTest.lean:54/247). FORMAL_BOUNDS' bound 0.0829 (client-app.js:18880 block, `label: 'α_s(1 TeV) > 0.0829'`) equals
  0.0876 − 0.0047, the LEAN row's lower edge, but is applied to the BUNDLED 1.5 TeV row: two sources mixed in one test.
- The latticeQCD dataset is stamped `updated: '2006-03-01'` (node dump of live PHYS_DATASETS; scratchpad valcount.js output).
Effect on the header number TODAY: none. Re-running the strict test with the Lean values gives the same verdicts — α_s(τ) 0.314−0.014 > 0.0829
pass; 0⁺⁺ 1.71−0.094 = 1.616 ≤ 1.66 fail; 2⁺⁺/0⁻⁺ pass; α_s(1 TeV) `node -e "console.log((0.0876-0.0047)>0.0829)"` -> false (fail) — so
18/22 is unchanged. The staleness is in the INPUTS (values shown by the Data view and the modal's band rows), not in the N/M count, and
there is no mechanism that would carry the next Lean refresh into it. This is exactly the "aggregate fresh, inputs stale" pattern.

### B5 — not staleness, but the N/M itself overclaims: 6 of the 18 passes are never tested
checkBound (client-app.js:19077-19120) tests only `bound.type === 'lower'`, `=== 'equals'` and `formalBound.tsirelson`; `allPass` starts true
(client-app.js:19085) and is returned as 'pass' when no branch fires. FORMAL_BOUNDS carries 5 bounds of type 'range' or 'tension'
(hubble-tension, weinberg-angle, muon-gminus2-tension, bcs-gap-ratio, top-yukawa). Live replay (valcount.js) shows those 6 matched rows
(H₀ ×2, m_W/m_Z, a_μ, 2Δ/kT_c, m_t) as `"status":"pass","nDetails":0` — zero checks performed. So "18/22 strict bounds cleared by measurement
at 1σ" is 12 tested passes + 6 vacuous passes out of 16 tested + 6 untested. One vacuous pass would FAIL if tested: top-yukawa's range
`m_t/v ∈ [0.69, 0.72]` is matched against symbol `m_t` = 172.57 GeV (wrong quantity). The modal draws range bands for these rows
(client-app.js:2688-2690 vzParseBandStr) but takes the verdict from the same checkBound (client-app.js:2497-2511).
- Correction to L4. I cannot date the end of the s906 window from git. A make end whose staged diff is only state files skips its commit ("VACUOUS CYCLE", `end-session.sh:1509-1523`), so a later make end could have regenerated the store without leaving a commit. The 2026-09-25 commits are the next close-out commits; they are not proof that no regeneration happened earlier.

## L6. Client race (F6): code-level CONFIRMED, live symptom NOT reproduced by me
- `loadIntelData` (`client-app.js:5932-5983`) sets `intelData` at `:5951`. On resolve it repaints only the graph (when on /graph) and `refreshHardNowChip()` (`:5966`). It never calls `renderStats()`.
- The first intel load is deferred to idle (`:8820`, `:22676`). The push path force-refetches intel (`:21553`) in parallel with the 80 ms `fetchData()` re-render (`:21541`), which calls `renderStats()` at `:21799`. So the pill can lag by one render, either missing on first paint or showing the previous push's value, whenever intel resolves after the stats render.
- I could not reproduce the symptom. A headless render (`google-chrome-stable --headless=new --dump-dom`, virtual-time budgets 1500, 4000 and 15000 ms) of https://physproof.thisness.us/ shows the pill each time, rendered with 471. The DOM has 2 matches of `pp-stat-label">sources`; one is the JS string literal, which also appears once in the raw curl HTML. The mapper's own `scratch/dom-progress-4000.html` and `dom-progress-20000.html` also contain the pill. "Missing until repaint, CONFIRMED headless" is therefore not supported by the dumps I can see. It is a timing race that I am treating as PLAUSIBLE.

## L7. Two seats (UNCHECKED on the Mac)
- Because the store is untracked, each seat ships its own copy. The Mac's local value is UNCHECKED. Every journal after s907 contributes 0 (L3), so any seat holding journals ≤ s907 computes 471 today and no divergence is visible. If push-time regeneration lands, divergence between seats reduces to divergence between their git trees, the same as for every other stat derived from journals.

## VERDICT (sources pill)
- **real = true, but narrower than the mapper stated.** Staleness is not present now: live, store and fresh values are all 471/716/204/844. The publish-without-regeneration gap is reachable and has happened once (s906, +4 distinct, L4). The cause is structural: make end extracts literature in Phase A (`:413`), but flags missing journal sections in Phase B (`:963`). session-loop's loop_publish is not an independent path (L2), and the client "missing pill" symptom was not reproduced (L6).
- **Smallest wiring fix that covers every publish path:** add one line to `scripts/refresh-dashboard-metrics.sh` after line 29, `python3 scripts/extract-literature.py --quiet || exit $?`. That helper is called from `push-dashboard.sh:77` and `deploy-dashboard.sh:51`, which together reach every publish path listed in L5. `end-session.sh:413` and `superend-session.sh:589` then become redundant but harmless. No producer `--output` flag is needed for the wiring.
- **Larger, separate defect (L3), which no wiring fixes:** the producer has been structurally blind to the current journal format since s907. It misses `## Literature / Evidence` headings and plain or prose citations, so the pill is frozen at 471 while ~10+ real sources from s917-919 (and prose citations in s909-915) go uncounted. The fix is a producer/format decision: widen `SECTION_RE` to `^#{2,3}\s+Literature\b[^\n]*$` and accept plain `- ` citation bullets, excluding the Evidence sub-list, or fix a journal citation convention that journal-quality enforces. It changes the published number, so it is an owner-visible change. Widening `SESSION_RE` for suffixed journals changes nothing today (L1).

## V2 — live value: mapper CONFIRMED

- `curl -s https://physproof.thisness.us/api/intelligence` (2026-10-07 ~01:08Z): experiment_benchmark.generated 2026-10-07T00:31:48.730162+00:00,
  329 rows / 78 files / pass 324 / fail 5 / domains {condensed_matter 28, cosmology_gravity 40, information_theory 44, other 74,
  particle_physics 78, quantum_gravity 34, quantum_info 31}; pass=false rows = co_vibrational_spacing_ratio, bbn_lithium7_observed,
  hogan_holographic_noise_prediction, z_mass_mutant_rejected, alpha_inverse_mutant_rejected. /api/state lastSync 2026-10-07T00:32:43.688Z.
- Local store stats == live stats (python dict equality True), generated stamps equal.
- Independent fresh derivation: `python3 scripts/extract-experiment-benchmark.py --json > META/s920-header-freshness/scratch/verify-eb-fresh.json`
  (stdout branch, producer:422-425; the write branch :426-433 not taken). mtimes of data/experiment-benchmark.json and .sorry-db unchanged
  (stat before/after diff empty). Fresh vs live: 0 differing stats keys; 329 vs 329 rows, identical (source_file,name) key sets, 0 pass diffs.
- stale_now = NO.

## V3 — first-load client race: code path CONFIRMED, but NOT reachable under realistic network/CPU conditions (my own headless runs)

Code facts (checked):
- loadIntelData (client-app.js:5932-5983) success branch sets intelData, re-renders only the graph (5957-5959) and refreshHardNowChip()
  (5968). It never calls renderStats (the comment at 5963-5967 says so explicitly).
- renderStats has exactly three callers: navigateTo (18539), popstate (21409), fetchData full path (21799) (`grep -n "renderStats()"`).
- Initial intel fetch is deferred: requestIdleCallback at 22676 (no timeout) and 8820 (timeout 3000). Comment 22670-22675 states intel
  "is not needed for first paint" — false for the header pill, which reads it on first paint. Comment 8817-8819 ("Every reader either
  awaits this promise ... or re-renders when it resolves") and 16908-16911 ("loadIntelData re-renders /live exactly once") are false for
  the header.
- With intelData null, the pill falls back to the code-bundled FORMAL_BOUNDS x PHYS_DATASETS count in amber (client-app.js:8125-8159,
  `else if (hasBounds)` branch), still labelled "empirical".

Reachability test (my scripts in session scratchpad vemp/probe.cjs; puppeteer + /usr/bin/google-chrome-stable headless; every non-GET
request aborted; no interception delay; pill sampled every 50 ms):
| profile | state req -> done | intel req -> done | first pill text |
|---|---|---|---|
| / normal | 1.288 -> 2.273 s | 1.351 -> 1.947 s | "329 ... ▲5" at 2.73 s (intel already loaded) |
| / CPU x4 | 1.165 -> 1.957 | 1.446 -> 1.765 | "329 ... ▲5" at 3.92 |
| / 1.6 Mb/s, 150 ms RTT | 5.155 -> 13.154 | 5.236 -> 8.776 | "329 ... ▲5" at 13.82 |
| /live CPU x6 + 1.6 Mb/s | 5.759 -> 14.197 | 6.298 -> 9.856 | "329 ... ▲5" at 16.22 |
In all four, intel finished first and the pill NEVER showed the 18/22 fallback. Reason: compressed sizes — `curl -H 'Accept-Encoding: gzip, br'`:
/api/state?include=sessions,events,sysmetrics = 1,074,899 B (ttfb 0.49 s); /api/intelligence = 207,791 B br (ttfb 0.28 s); the idle
callback fires 0.06-0.54 s after the state request starts. The mapper's reproduction needed an artificial 12 s delay on intel.
Remaining reachable trigger on first load: the intel fetch FAILING (non-2xx, network error, or `{}`) — the catch branch (5978-5981)
nulls the promise with no retry timer; a later lazy reader (11730, 16912, modal opens) may refetch, but even a successful refetch does
not repaint the header. Not reproduced (would require a real failure); code path read.

## V4 — post-push client race: REPRODUCED without any artificial delay, but via the HTTP cache (see V5 for the real-push model)

Probe vemp/probe-push.cjs: load page, wait 15 s, then client-side only: tag the in-memory intel object `__mark='old'`, wrap
window.renderStats to log which intel object each call sees, set appData.lastSync to 1970 (no POST, no real push).
The next lite tick sees lastSync rotate -> fetchData heavyStale block (client-app.js:21532-21557) fires loadIntelData(true) and an 80 ms
full-state refetch. The forced intel returns a NEW object (no __mark).
| profile | forced intel req -> done | full state req -> done | renderStats calls (time, intel seen) | intel in memory at end |
|---|---|---|---|---|
| / normal | 31.005 -> 31.210 | 31.067 -> 31.149 | 30.993 old, 31.178 old | NEW (unpainted) |
| / 1.6 Mb/s | 35.554 -> 36.831 | 35.611 -> 35.695 | 35.539 old, 35.716 old | NEW (unpainted) |
| /live CPU x6 + 1.6 Mb/s | -> 24.844 | 21.363 -> 21.795 | 19.257 old, 21.918 old | NEW (unpainted) |
So the header keeps painting the previous intel while the new one sits in memory; no further renderStats occurred in the 25-60 s windows.
CAVEAT (why this is not yet a real-push measurement): the full state came back in 82-84 ms because /api/state is served
`cache-control: public, max-age=10, stale-while-revalidate=60` with a weak ETag (curl -I; routes.js:263-271 ETag = hash(last-sync|
last-activity|include|lite)). In the simulation the server ETag never changed, so the browser answered from its HTTP cache (SWR) and
the extra REQ with no DONE right after is the background revalidation. In a real push the ETag changes; if the viewer's cached full
response is >70 s old the refetch is a full ~1.07 MB 200, which normally loses to the ~208 KB intel fetch.

### B6 — the F6 fallback (pill shows the bundled 18/22 instead of 329): code path real, NOT reproduced under realistic load
- Code: boot calls fetchData() then defers intel to idle (client-app.js:22668 `fetchData();`, :22676 requestIdleCallback(loadIntelData); graph
  boot also :8820). loadIntelData's success branch never calls renderStats (client-app.js:5946-5968, comment :5963). renderStats call sites are
  only :18539 (route change), :21409 (popstate), :21799 (fetchData full render) (`grep -n "renderStats()"`). So if the first full render runs
  with intelData null, `hasExp` is false and :8152-8153 paint the bundled N/M under the "empirical" label until the next full render.
- Reachability: the parallel verifier's raw probe outputs in the shared session scratchpad (vemp/p-normal-root.json, r-slow4g-root.json,
  r-cpu4-root.json, r-cpu6slow-live.json) show /api/intelligence finishing BEFORE the full /api/state in every profile
  (normal 1.455 s vs 1.792 s; slow4g 8.776 vs 13.154; cpu4 1.765 vs 1.957; cpu6slow /live 9.856 vs 14.197), and the first painted pill is
  "329…▲5" each time. The mapper's 18/22 needed an artificial 12 s client-side delay on intel. The case that remains reachable is intel
  FAILING or returning {} (client-app.js:5969-5975 empty branch, catch branch), where the pill holds a different quantity under the same
  label: degraded mode, not staleness.
- My own headless rerun (scratchpad scripts/race.js) did not complete: "Navigation timeout of 120000 ms exceeded" / detached frame, with
  load average 10.79 from concurrent probes. Independent reproduction: UNCHECKED.

### B7 — a publish path the mapper did not list: the code-deploy path itself has a browser-cache lag
The SPA shell that embeds PHYS_DATASETS/FORMAL_BOUNDS is served `Cache-Control: public, max-age=300, stale-while-revalidate=3600`
(dashboard/src/index.js:877; live `curl -I /` confirms). The comment at :873 says "Shell changes only at deploy". So even after a `make deploy`
that edits bundled-data.js, a returning browser can show the old N/M for up to 300 s, and one more stale load within the following hour (SWR).
This is minor and applies to every code-bundled header literal. It does not make any data push able to refresh the stat.

### B8 — VERDICT (Verifier B): real = TRUE, narrowly; the mapper's framing needs two corrections
1. CONFIRMED: live 18/22 = working tree 18/22; no producer; only a code deploy changes it; data pushes cannot (B1-B3).
2. REFUTED: "There is no upstream for it to drift from." The bundled rows duplicate PhysProof/Validation records, and two Lean corrections
   have NOT reached the copy: α_s(m_τ) 0.330 → 0.314 (s726, 0c32b022e, 2026-07-23) and the glueball σ restored (s797, 04348a63e, 2026-08-07).
   The INPUTS have been stale for 2.5 months. The displayed N/M happens to match what the Lean values give (18/22, B4), so the header number
   is not wrong today. It can change only if a future Lean edit flips a threshold verdict, and two rows sit exactly on their threshold
   by construction (glueball bound 1.66 = 1.71 − 0.05; α_s bound 0.0829 = 0.0876 − 0.0047).
3. DOWNGRADED: the F6 fallback is not reproduced under realistic throttling (B6). It shows a different quantity only when intel fails or is empty.
4. ADDED (correctness, not freshness): 6 of the 18 "passes" are vacuous. checkBound has no branch for 'range'/'tension' (B5), and one of
   those rows would fail if tested (top-yukawa vs m_t).
Smallest fix that closes the gap on every publish path: every path already runs push-dashboard.sh:77 → refresh-dashboard-metrics.sh:29
(extract-experiment-benchmark.py from Lean), and push-dashboard.sh:911-915 already ships value, uncertainty and theory_bound for every row
(live: 329/329 rows carry all three). So compute the strict-1σ clause from those rows, not from FORMAL_BOUNDS × PHYS_DATASETS.
Preferred: add `stats.strict_1sigma_{pass,total}` in extract-experiment-benchmark.py (one definition for the header and the modal), then have
client-app.js:8085-8101 and :2496-2511 read it. For illustration only, a naive interval-containment test over the live rows gives 319/327
(2 bounds unparsed; scratchpad scripts/strict_from_eb.py). This is a definitional change for the owner to approve, not a drop-in number.
Also delete the :8152-8153 fallback and render "…" until intel arrives. If the bundled channel stays (for the Data view), label it as
code-bundled and fix or exclude the range/tension rows in checkBound.

## V5 — post-push race with a real-push network model: does NOT bite

Same probe with `page.setCacheEnabled(false)` set just before the simulated push (vemp/probe-push-nocache.cjs), which models a real
push whose new ETag forces a full 200 body (the case when the viewer's cached full response is older than max-age 10 + SWR 60 s):
| profile | forced intel req -> done | full state req -> done | renderStats calls | end |
|---|---|---|---|---|
| / normal | 31.027 -> 31.431 | 31.088 -> 31.756 | 31.016 old, 31.773 NEW | painted NEW |
| /live normal | 16.344 -> 16.510 | 16.371 -> 16.799 | 16.112 old, 16.812 NEW | painted NEW |
| / 1.6 Mb/s | 35.515 -> 37.652 | 35.577 -> 42.265 | 35.504 old, 42.278 NEW | painted NEW |
The ~208 KB intel response beats the ~1.07 MB state response, so the full-path renderStats (client-app.js:21799) repaints the header.
When the full refetch IS answered from the browser HTTP cache (push <=70 s after the viewer's last full fetch), the cached body carries
the PREVIOUS lastSync; fetchData assigns it (`appData = newData`, client-app.js:21757) so the next lite tick sees heavyStale again
(client-app.js:21532-21534) and re-renders, by which time the first forced intel has landed — self-heals within one poll interval
(5 s on /live, ~30 s on / per the request logs). Code reading; not reproduced with a real push (forbidden).
Residual practical triggers, code-read only, NOT reproduced: (a) the one-shot intel fetch fails or returns `{}` (catch / empty branch,
client-app.js:5973-5981) — on first load the pill then shows the code-bundled bound count (amber "N/M") under the "empirical" label;
after a push it keeps the previous push's numbers; no retry timer exists and a later successful lazy refetch still does not repaint;
(b) a KV read of "intelligence" that lags the new "last-sync" (routes.js:549 get without cacheTtl; separate KV keys, eventually
consistent) — the single forced refetch (client-app.js:21553) gets old intel and nothing retries until the next push.

## V6 — background-tab load: also fine

vemp/probe-bg.cjs (dashboard tab loaded hidden behind a blank front tab, foregrounded at +20 s; document.visibilityState sampled):
/ : intel done 1.413 < state done 1.612, pill "329 ... ▲5" at 1.88 s while hidden; still correct when visible at 20.14 s.
/live : intel 1.203 < state 1.423, pill correct at 1.56 s (hidden) and 20.09 s (visible). 18/22 fallback never seen.

## V7 — last writer wins: CONFIRMED in code, and a concrete publish-without-regen path the mapper missed (non-main checkouts)

- routes.js:684-760: /api/sync stores `git_hash: body.git_hash` (:714) and writes "intelligence" wholesale (:744); no comparison with the
  stored git_hash, no monotonicity check on anything. Live state.git_hash = 50f5f1589 (`curl /api/state?include=`), and
  `git fetch -q sourcehut && git rev-list --left-right --count main...sourcehut/main` = `0 0` (I ran this fetch; it updates only the
  remote-tracking ref). So no cross-seat regression is live now.
- Reachable in practice: memory project_dashboard_published_from_absent_clone records the live data/atlas naming trees other than this
  one in s902, s904 (gitHead 7cb872ea8, a Mac-seat tree) and Mac-seat sessions 911 and 913-916 publishing while this seat was diverged.
- NEW (mapper's published_without_regen_by=[] covered only main's scripts): `git worktree list` shows checkouts that can still publish:
  /home/mischa/projects/.physproof-merge (8b0a50c80, 154 commits behind main) and /home/mischa/projects/.physproof-verify-s904
  (1df553bf3, 229 behind). Both have `.env -> /home/mischa/projects/PhysProof/.env` (symlink, so credentials resolve). Their
  scripts/push-dashboard.sh predate 53888e285: no refresh-dashboard-metrics.sh call (grep empty); they read data/experiment-benchmark.json
  as-is (.physproof-verify-s904/scripts/push-dashboard.sh:890-892) and POST it (:1197). That worktree's on-disk store is generated
  2026-09-09T03:05:06Z with 321 experiments / 77 files / 316 pass / 5 fail (read with python), and its own producer
  (`--stats`, read-only branch) gives 321/77/316/5 from its sources. Any `make sync`, `make deploy`, `make session` (start-session
  background push), or `bash scripts/push-dashboard.sh` run in that directory would roll the live pill 329 -> 321 and overwrite every
  other intelligence-sourced stat, and the server would accept it. Same for the Mac seat whenever it is behind main.
  (Not run, obviously; reachability is by file reads and git only.)

## V8 — other mapper points

- (3) `pass` is the declared docstring field: producer:235-236 `elif field == 'pass' and val is not None: val = bool(val)`. Provenance
  caveat, not staleness. CONFIRMED.
- (4) "Spans 15 orders of magnitude" is a literal at client-app.js:8143 (and :2588 in the modal). From the fresh rows: 230 rows with
  value != 0 and uncertainty > 0, relative precision 3e-15 .. 11.0 = 15.56 decades. True today; not data-bound. CONFIRMED.

## VERDICT

real = TRUE, but narrower and shifted from the mapper's statement.
- Server-side regeneration on main: mapper correct, every main-checkout publish path regenerates fail-closed (V1). stale_now = no (V2).
- Mapper gap (1), the client race, is real code (no repaint when intel lands) but its "CONFIRMED" relied on an artificial 12 s / 5 s
  intel delay. In 9 realistic runs (normal, CPU x4, 1.6 Mb/s, CPU x6 + 1.6 Mb/s, hidden tab, real-push network model on / and /live)
  the header always painted the fresh intel (V3, V5, V6). My no-delay simulated push did leave new intel unpainted (V4), but only
  because the browser HTTP cache (max-age=10, SWR=60) answered the full refetch; in a real push that cached body carries the old
  lastSync and the next lite tick re-renders (self-heals). Practical triggers left: intel fetch failure, `{}` reply, or KV lag (code only).
- Mapper gap (2), last writer wins, is the real reachable staleness: no guard on /api/sync, two seats that both publish, and two local
  stale worktrees with working credentials whose push scripts ship an old, unregenerated store (321 vs 329) (V7).

Smallest fix that covers every publish path (including checkouts whose scripts cannot be edited):
1. Server, routes.js /api/sync (~6 lines): require `body.base_git_hash` and reject with 409 when the stored current-state.git_hash is
   non-empty and differs from it, unless `body.force === true`. Old checkouts send no base_git_hash, so they are refused; two seats
   racing are refused (compare-and-swap).
2. Pusher, push-dashboard.sh just before the POST (~10 lines): GET /api/state?include= -> live git_hash; `git fetch -q` both remotes;
   refuse unless `git merge-base --is-ancestor <live> HEAD` (an unknown object counts as refusal); send `base_git_hash: <live>`.
   deploy-dashboard.sh:863, make end/sync/session/supersession and session-loop all go through this one script.
3. Client (latent, cheap): in loadIntelData's success branch (client-app.js:5952-5968) repaint the header after the swap when appData is
   loaded (renderStats(), keeping the .pp-stats-extra expanded state), and give the catch/empty branches (5973-5981) one delayed retry.
   Correct the false comments at client-app.js:8817-8819, 16908-16911 and 22670-22674 ("not needed for first paint").
