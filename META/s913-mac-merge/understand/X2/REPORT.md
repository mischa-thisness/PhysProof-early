# X2 REPORT — Mac dashboard changes + glossary conflict (append-only)

## F1 (MEASURED) scope
git diff --stat BASE..THEIRS: esbuild.config.mjs(+1/-1), api/routes.js(+22), html/client-app.js(+22), html/glossary.js(1 line), html/progress.js(new 344), html/spectral-gap.html(new 263), index.js(+9), lib/site-registry.js(+4), docs/DASHBOARD-GLOSSARY.md(1 line), scripts/build-progress-observatory.py(new 605).
BASE..OURS touched in dashboard/: assets/bootstrap-paper.js, assets/objectivity-geometry-paper.js, html/glossary.js (1 line), docs/DASHBOARD-GLOSSARY.md (2 lines). Only glossary.js + the .md are two-sided.
Worktree status: all dashboard files staged clean (M/A), docs/DASHBOARD-GLOSSARY.md is UU.

## F2 (MEASURED) docs/DASHBOARD-GLOSSARY.md conflict = AUTO-STATE session only
Hunk at worktree lines 556-562: OURS 913 / BASE 912 / THEIRS 915. Regenerable (scripts/update-doc-state.py on make end). Resolution: take OURS "913". OURS AWARENESS rewording (line 88) auto-merged, THEIRS did not touch it.
Sync mechanism: BY HAND. glossary.js line 1 "mirrors docs/DASHBOARD-GLOSSARY.md"; the .md header says "Non-authoritative companion ... live glossary wins". No generator; checkers: scripts/check-glossary-semantic.py, check-doc-freshness.py, check-doc-staleness.py.

## F3 (MEASURED) glossary.js: disjoint one-line edits, auto-merge coherent textually
OURS: line 337 (AWARENESS entry: "Strictly weaker than phenomenal consciousness." -> non-entailment wording). THEIRS: line 1144 (Stone entry rewritten). Different lines, no key added/removed on either side.
"strictly weaker" in merged tree: glossary.js 2 hits, .md 1 hit, all are the retirement sentences ("retired the earlier strictly weaker wording"); the affirmative claim is NOT reintroduced. New Mac files (progress.js, spectral-gap.html, build-progress-observatory.py): 0 hits.

## F4 (MEASURED) THEIRS Stone glossary entry cites Mac-only declaration names + Mac session number
THEIRS line 1144: "session 914 completes the correspondence through the Borel spectral calculus: <code>BorelPVM.unitaryGroup</code> constructs the evolution, and <code>unitaryGroup_generator</code> identifies its entire generator ... retires <code>stones_theorem_bijection_nontrivial_axiom</code> to a theorem at its original type. The historical name remains for compatibility; <code>stones_theorem_unconditional</code> has pure-kernel guards."
git grep on main: no decl BorelPVM.unitaryGroup, no unitaryGroup_generator (both exist only in THEIRS StonesTheorem.lean). Under the OURS-canonical hypothesis this entry is FALSE AS WRITTEN unless the Lean units port those two Mac declarations under those names. Also "session 914" must read "914m" at minimum, and OURS retired the same axiom in s913 (b17079352).

## F5 (MEASURED) OURS names for the Stone entry
main:StonesTheorem.lean L3397 generator_stoneGroupB, L3415 generator_stoneGroupB_domain, L3650 stonesEquivB, L3723 theorem stones_theorem_bijection_nontrivial_axiom; L4232-4238 assert_pure_kernel on PhysProof.stones_theorem_bijection_nontrivial_axiom, stones_theorem_unconditional, stonesEquivB, BorelPVM.stoneGroupB, BorelPVM.generator_stoneGroupB. Header L2834: axiom from session 250 to 913, THEOREM since s913.
Patch: glossary-stone.old.txt -> glossary-stone.new.txt (merged glossary.js line 1147, exactly 1 occurrence). .md has no Stone status sentence (0 hits), no mirror edit needed.

## F6 (MEASURED) progress observatory data flow
/progress SPA route -> fetch /api/progress -> KV key progress-observatory (routes.js, 503 if absent) <- POST sync body.progress <- scripts/push-dashboard.sh reads .progress-observatory.json (raises if missing or schema != 1) <- scripts/build-progress-observatory.py (called by scripts/refresh-dashboard-metrics.sh) <- data/progress-evidence.json (hand-reviewed, Mac-authored) + .axiom-closure-census.json (+ historical via git show) + .axiom-closure-pure.json + .ilean + META/*/publication-receipt.json + git.
Ran on Linux with --root merge-worktree --output unit dir: exit 0; dividends=1 (available), all other panels stale. annotation_status is available only if the Lean source fingerprint at reviewed_revision f9793841f equals the current one -> merged tree is STALE by design (fails closed).
THEIRS committed .progress-observatory.json: source_revision 62f7ae6e9, all panels available -> describes the Mac tree; regenerate before any publish.

## F7 (MEASURED) data/progress-evidence.json pinned to Mac line
evidence-name-check.txt: 44 refs. 4 Mac-only names (stones_theorem_forward_nativeBorel, BorelPVM.mem_unitaryGroup_generator_domain, BorelPVM.unitaryGroup_generator, UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension), all revision-pinned to 3af4a3c40. Line drift on stones_theorem_unconditional (3639 vs OURS 4155) and BorelPVM.spectral_theoremB_operator (401 vs OURS 656); generator re-resolves lines. Labels say Session 914 (-> 914m).

## F8 (MEASURED) build/validators on a copy of merged worktree sources (buildcopy/)
esbuild build exit 0 (7,567,942 bytes); gloss.gen.js regenerated byte-identical; validate-dashboard-js.js exit 0; tests/progress-rendering.js PASS; tests/progress-api.mjs PASS; tests/test-progress-observatory.py 26 OK; check-doc-freshness on 3 dashboard files: fresh; spectral-gap inline script node --check OK.
validate-dashboard-js.js SOURCE_TARGETS covers shell.js and client-app.js only; progress.js (String.raw client JS) is not a source-check target (covered only by the V8 parse of built output + tests/progress-rendering.js).

## F9 (MEASURED) spectral-gap.html hard-coded references
L108: link /api/file?path=PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean, "foundation revision 32aa06acd", atlas focus m:PhysProof.Analysis.UnboundedOperator.BorelSpectralSupport (also L114; client-app.js sec_declarations conditional on the same path). BorelSpectralSupport.lean exists ONLY in THEIRS (not on main). L111 "Session 912 records ..." (Mac modified JOURNAL/session-912.md). L112 "Heartbeats 672-673" - Mac heartbeats 672..678 collide with local 672, 673. L117 "September 27, 2026". L8/L12 canonical URL physproof.thisness.us.
smoke test (tests/dashboard-smoke.js) does not visit /progress or /explain/spectral-gap; only tests/progress-browser.js does (spawns wrangler dev on :18789, writes screenshots to /tmp).

## F10 docs/DASHBOARD-GLOSSARY.md resolution
Resolved file == main:docs/DASHBOARD-GLOSSARY.md byte for byte (DASHBOARD-GLOSSARY.resolved.md).
