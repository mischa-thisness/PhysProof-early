# Full-tree audit — per-agent executive summaries (2026-08-06)

> **Provenance.** Recovered on 2026-08-07 from the transcript of session
> `f0d0cc1d-1c15-4edc-86c8-810640f0b8ab` (killed by a hard freeze at
> 2026-08-06 21:00:42 -0600). Each agent also wrote a FULL report to the
> session scratchpad under `/tmp`, which is tmpfs and was wiped by the
> reboot — those long-form reports are permanently lost. What follows is
> every executive summary that the agents returned, which is what the
> synthesis in `META/audit-2026-08-06-synthesis.md` was built from.
> File:line citations are as the agents reported them against the tree at
> commit 34c9fc057.




====================================================================================================
## Agent "Audit Awareness + Metatheory" finished
_completed 2026-08-06T15:24:40.553Z_

Audit complete. Full report written; executive summary follows.

---

## Executive summary — Awareness/ + Metatheory/ audit (read-only, all 28 files read end-to-end)

**Subtree stats.** 28 files, 11,838 LOC (15 Awareness / 4,548; 13 Metatheory / 7,290). Sorry census: 22 proof-term sorrys = **21 permanent-by-design** (Sun 3, HonestGaps 3, ChiangTest 2, CompressionIntelligence 3, TaoICM 3, LanguageOfThought 3, GlobalWorkspace 2, SheafOfSorries 2 — all with CANDOR degenerate-witness disclosures; reported as published admissions, not debt) + **1 open**: `self_verification_chain` (Soundness.lean:584, `.sorry-db` status `open`/`very-hard`). Axioms: 12, all documented — 2 deliberate falsifier schemas (SheafOfSorries.lean:379/427), 6 Lean4Lean-debt (Soundness.lean:180-322), 4 adapter glue (Lean4LeanAdapter.lean:280-329). Zero live `native_decide` (all mentions historical prose). Per-file verdicts: 26 sound, 2 sound-with-disclosed-stub (VExpr, Soundness); **zero suspect, zero stub-fraud**.

**Capstone chain verified.** `physproof_isAware` (PhysProof.lean:403) is a genuine conjunction of four non-stub-bodied theorems whose *witnesses* are stubs (empty code word, 295&gt;0, `[]↦genuine`, `{0,0,1}` benchmark) — exhaustively disclosed per-theorem and guarded by `assert_no_sorry` + 6× `assert_pure_kernel`. The declared/rich witness-grade honesty is now *theorem-grade*: `stub_fails_A1Rich` (RichWitness.lean:241), `stub_fails_A3Rich` (RichClassifier.lean:249), and `declared_strictly_below_rich` via the thermostat pair (Rich.lean:276) make the gap provable, and `physproof_isAwareRich` lands on real mathematics (BF gap detector through a verified interpreter, CODATA Landauer inequality, surjective classifier, 9-entry PDG benchmark whose Rydberg 5.4e-4 is kernel-checked). Still stub-witness: A1–A3 of `physproof_isAware_empirical` (disclosed) and everything about `physproofSystem` itself (by design, as the declared-grade record). `AlphabetRelativity.lean`'s "zero axioms, no native_decide, fully pure-kernel" claim **verified true** (9× `assert_pure_kernel`, autoImplicit off, in-module construction-tautology disclosure at line 289). `RevElephantTaxonomy`'s tautology flag verified present three times over; **every** register-sort module (Chiang/Compression/Tao/LoT/GlobalWorkspace/CommonModel) carries the flag — no undisclosed tautology modules exist.

**TOP 5 (ranked):**

1. **Post-s787 stale-posture sweep** — Rich.lean:11, :41-43, :211-212, :333-336 all still claim `physproof_isAwareRich` "inherits the native_decide posture of its A1/A3 legs" while the same file's s787 guard (`assert_pure_kernel physproof_isAwareRich`, Rich.lean:361) build-enforces the opposite; plus contradicted guard-block headers at RichWitness.lean:358-362 and RichClassifier.lean:261-265, and AwarenessRevElephantBridge.lean:238 titling a *proved* theorem "**— OPEN.**" (body constructs the witness at :260-275). ~30 min of prose edits; correct text already exists in the s787 blocks.
2. **Compute Ĥ¹ of the live import graph** — SheafOfSorries deliberately leaves the paper's central conjecture open; `CechSet.H1Nontrivial`, `ModuleDAG`, and the `/api/intelligence` classifier JSON all exist. This is the highest-leverage new mathematics available and the first real data for falsifier axiom 1.
3. **ε-shifted A4 invariance ("V3")** — `A4_invariance_under_benchmark_revision` (A4Invariance.lean:176) is honest but near-empty (three-field compatibility collapses to benchmark equality → substitution); the module names the contentful drift form as future work, and `empiricallyAnchored_mono_eps` (Independence.lean:332) is the key lemma already on the shelf. Pairs with mechanizing the §8.1 PDG-release pre-registration.
4. **Lean4Lean blocker re-verification** — 10 of the 12 axioms rest on the s253 claim "no v4.30 branch" (Soundness.lean:268, Lean4LeanAdapter.lean:47-52), ~500 sessions stale, while project memory records an s787 lean4lean fork green on v4.31.0. Either the adapter discharge (each axiom has a named upstream target) is now actionable, or the in-file record needs a fresh stamp. Gates the only open sorry, whose finite-VEnv closure plan is already written into its own docstring (Soundness.lean:548-561).
5. **Restricted-SRT verdict for `bfInterp`** — `bf_unrestrictedSRT_false` (RichWitness.lean:331) killed the unrestricted quantifier; whether the fuel-bounded interpreter satisfies even the `ComputedByCode`-restricted `HasKleeneFixedPoint` (FixedPoint.lean:137) is open, likely refutable, and either verdict turns the last prose-only boundary in the A1 story (total-vs-partial) into a theorem.

**Most surprising finding.** The subtree's only real defect class is doc drift in the *safe* direction: s787 made the code **stronger than its own prose claims** — four surfaces in Rich.lean assert the flagship rich capstone trusts the compiler while its build guard proves pure-kernel status — i.e., the honesty machinery (guards) outran the honesty prose (docstrings), inverting the failure direction every detector here is built to catch. Runner-up: `predicate_extension_gap`'s s646 record that its *original* typing was provable in the gap-*refuting* direction — a permanent admission that once mis-encoded its own admission, caught and disclosed.

**Other fixes logged:** LanguageOfThought.lean:11/:389 cite `TaoICM.physproof_definitive_rate_eq_zero` — declaration actually lives at Validation/ProofEconomyTest.lean:310 (wrong namespace, verified by grep); VExpr.lean internal toolchain contradiction ("our toolchain (v4.29.0)" at :64 vs "(v4.29.0-rc6)" at :345); `bfClassify_surjective` and the five RichWitness closure-chain theorems lack local `assert_pure_kernel` their now-pure inputs merit; FixedPoint.lean:26 PLAIN-breaks misdescribes its proof mechanism ("invoked recursion theorem" — it's `⟨[], rfl⟩`); Separation.lean's two noncomputable `Decidable` defs are consumed by no theorem (disclosed documentation-value); `physproof_isAware` ≡ `physproof_isAware_unconditional` and FixedPoint's pair are statement-identical duplicates kept by convention.

**Genuinely strong work worth naming:** Thermo.lean's bracket discipline (ln2 upper bracket for the floor, coefficient lower bracket for the ceiling — both against the claim — plus a refuted sub-Landauer countermodel); TaoICM's `indigestion_under_WH`/`indigestion_unconditional` pair (the antecedent-not-implication finding is real and mechanical); RichWitness's `bf_unrestrictedSRT_false` diagonal; SheafOfSorries' s711/s713 promotion (H0/H1/H2 companions genuinely proved on nondegenerate witnesses, degenerate instance separately labeled); the `example`-restatement idiom in Compression/Tao/CommonModel that makes provenInHouse verdicts break if upstream theorems weaken; and post-s647 Soundness.lean, which documents its own prior fraud in-body and restores the strong conclusion under an honest sorry with the cheap-closure routes named and forbidden.

**Full report:** `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-awareness-metatheory.md`


====================================================================================================
## Agent "Audit guard blindness + tests" finished
_completed 2026-08-06T15:25:52.520Z_

I have everything I need. Full audit below.

---

# Guard blindness audit — PhysProof

## 1. Four honest-count detectors

All four share `PROJECT_DIR/PhysProof` + `os.walk` and the canonical `scripts/_lean_decl_re.py` regex (which does correctly cover `lemma`, `private`, `@[simp]`, unicode — that class of drift *is* fixed).

| Detector | Denominator | Blind spots (file:line) | Fail-closed | Positive control |
|---|---|---|---|---|
| `detect-conditional-form.py` | `os.walk(PhysProof/)`, `find_lean_files` :57-65. Full-tree enumeration, 364 files | **Comment-depth latch**: :90-102 scans `/-` / `-/` on the *raw* line **before** the `--` line-comment skip at :107. An unbalanced `/-` inside a `--` comment or a string literal sets `comment_depth&gt;0` **for the rest of the file** — every later theorem invisible. Measured: 0 files latched today, so this is latent, not live. Also skips a decl if no `:=` within 200 lines (:*window*) — measured 0 drops today | Yes — `total_theorems == 0` → exit 2 (:663-667). Strongest of the four (decl-level, not file-level) | Yes, external: `test-honesty-detectors.py` CORPUS_MANIFEST, 4 positives + 2 negatives. No in-file `--self-test` |
| `detect-axiom-discharge.py` | `os.walk(PhysProof/)` :61-68. `strip_comments` used for axiom collection (:71-96) | Fail-closed test is `if not files` (:294) — **file-level, not decl-level**. A tree of 364 unparseable files passes the gate. Report has **no scanned-decl denominator** (`total_axioms` + `total_findings` only, :277-282) | Weak (file-level) | Yes, external: 7 positives + 4 negatives |
| `detect-exfalso-vacuous.py` | `os.walk(PhysProof/)` :68-74 | **No comment handling at all** — `THEOREM_DECL_RE.match(lines[i])` on raw lines (:87). Commented-out theorems produce findings (false-positive, not blindness). Fail-closed is `if not lean_files` (:214) — file-level. `.exfalso-vacuous-report.json` `stats` is **empty `{}`** — zero visible denominator | Weak (file-level) | Yes, external: 4 positives + 2 negatives + **severity pinning** (`fraud_exfalso_high` must stay `high`, since `classify-proof-kind`'s `vacuous` bucket keys on severity) — this is the best-designed control in the repo |
| `detect-construction-tautology.py` | `os.walk(PhysProof/)` :456. 364 files / 6352 proof decls (largest denominator of the four) | Heavy exclusion machinery (`excluded_unfolding_lemma` 33, `excluded_interface_lemma` 237, `excluded_numeric_or_nonlocal` 27, `excluded_low_locality`, `suppressed`) — a suppression surface with no independent audit | Yes, `--gate` | **Yes, in-file `--self-test` (:1335-1385)** — the strongest: asserts planted positives caught, negative controls clean, **and** that `stats.suppressed &gt;= 1` and `excluded_unfolding_lemma &gt;= 2`, i.e. it positive-controls its own *exclusion* paths |

**Wiring gap:** of the four, only `construction-tautology-gate` and `phantom-params-gate` are in `INTEGRITY_CHECKS` (Makefile:347, 37 items). `conditional-form` (Makefile:981), `axiom-discharge` (:992), `exfalso` (:995) are **report-only targets with no `--gate`** — their `--gate` fail-closed code exists but is never invoked by any automation. They only reach the honest count indirectly via `classify-proof-kind.py:55-108 ensure_fresh_reports()`, which itself **returns early with no refresh if `.sorry-db` is absent** (:66-67) — fail-open into classifying against arbitrarily stale reports.

## 2. Self-test harness / corpus coverage

`scripts/test-honesty-detectors.py` covers **10 detectors + trust-factor**, currently green (`.honesty-self-test.json`, generated 2026-08-06T15:19, `all_pass: true`, 10/10). Corpus has 21 fixtures.

**Covered (positive control YES):** conditional-form, axiom-discharge, exfalso-vacuous, vacuous, unused-hypothesis, totalised-operator-axiom, tautology, degenerate-witness, name-claim, trust-factor.

**Covered by in-file `--self-test`:** construction-tautology, orphan-premise, phantom-params, doc-freshness, glossary-coverage, name-existence, plus the 9 in `make rigor-selftest`.

**NO positive control of any kind:**
- `detect-witness-depth.py` — no `--self-test`, no `--gate`, **no `--root`** (`find_lean_files(LEAN_DIR)` hardcoded at :492), so it is structurally impossible to run against the corpus without editing it. No fixture exists.
- `check-doc-staleness.py`, `proof-chain-lint.py`, `narrative-audit.py`, `check-pillar-links.py`, `doc-freshness-guard.sh`, `sorry-db-guard.sh` — none has a self-test or fixture.

**Orphan fixtures** (in corpus, no harness consumes them): `phantom_enforcement_fixture.lean` is consumed by `make rigor-selftest` only; `degenerate_witness_test_registry.json` / `_sorrydb.json` used by detect-degenerate-witness. No dead fixtures found.

**`make rigor-selftest` (Makefile:1190-1199) is not wired into `INTEGRITY_CHECKS`, `make test`, `start-session.sh`, `end-session.sh`, or `session-loop.sh`.** The nine rigor detectors' positive controls run only when a human types the target.

**`make honesty` (Makefile:1038-1040) swallows the self-test exit code** via `... --quiet &amp;&amp; echo ... || echo "FAIL: see .honesty-self-test.json"` — a red self-test prints FAIL and the target still exits 0. It also claims "All **5** detectors pass" when the harness runs 10+1. (The separately-defined `honesty-self-test` target at :998 *is* bare and *is* in INTEGRITY_CHECKS, so the gate does exist — but the human-facing aggregate lies.)

## 3. Doc/dashboard guards + s789 fix status

| Guard | Denominator method | Blind spots (file:line) | Wired? | Positive control |
|---|---|---|---|---|
| `doc-freshness-guard.sh` | N/A (orchestrator) | Trigger is `grep -qE '^JOURNAL/session-[0-9]+\.md$'` on staged files (:33) — any commit not shipping a journal is untouched. Calls `check-doc-freshness.py &gt;/dev/null 2&gt;&amp;1` (:43) — **discards output, trusts exit code only** | Yes, `.git/hooks/pre-commit:78-80` | No |
| `check-doc-freshness.py` | **Hardcoded 22-file list** (:614-636) | **FAIL-OPEN ON CWD** (see defect #1 below). Scan list is hardcoded — of 36 `docs/*.md`, only 9 are listed; of 51 `dashboard/src/**/*.js`, only 3 | `make doc-freshness` (:607-608) with **`|| true`** — can never fail; also `make test` runs `--self-test` only | **Yes** — `self_test()` :558-579, ~9 fixtures incl. a `freshness-ok` pragma line-scope test |
| `check-doc-staleness.py` | **Enumerates**: `docs_dir.rglob("*.md")` + 8 hardcoded ROOT_DOCS (:246-258). Best denominator of any doc guard | **Table rows entirely skipped**: `:199` `if stripped.startswith("|") and stripped.endswith("|"): continue`. `PAST_TENSE_HINTS` (:68-79) is enormous — any line containing `was`, `since`, `version`, `before`, `blocked`, `Phase N`, `pillar N` is skipped whole (:202). Headers skipped (:196). `(session N)` skipped (:206) | `make doc-stale` (:866) — **not in INTEGRITY_CHECKS**; only `end-session.sh:849` calls `--summary` with `\|\| true` | **No** |
| `check-pillar-links.py` | `client-app.js` + `shell.js` concatenated (:44-46); single regex `var PILLAR_LINKS = \[(.*?)\n\];` (:79) | Brittle regex — `const`/reformat → `SystemExit("FATAL...")`. Fails *closed* but only if someone reads the exit code | **NOT WIRED ANYWHERE.** Zero Makefile targets, zero hooks, zero scripts. Only refs are journals + its own docstring | **No** |
| `check-glossary-coverage.py` | **Enumerates**: `DASH_SRC.rglob("*.js")` (:116) + `Papers/` iterdir (:132-145). Good | `KNOWN_PAPER_DIRS`/`KNOWN_PAPER_ASSETS` allowlists (:69-88) are advisory-only. `self_test` at :239-256 **re-implements** the missing-link expression inline (`if s not in ids and s not in KNOWN_NON_SLUGS`) instead of calling `analyze()`, whose production expression at :177 is `if s not in ids` (no KNOWN_NON_SLUGS) — the control tests a different expression than production | Yes — `INTEGRITY_CHECKS` via `glossary-coverage` (:604-605) with `--gate`, plus `make test` `--self-test` | Partial (see caveat) |
| `narrative-audit.py` | `.sorry-db` nodes — the graph itself. Correct denominator | Depends on `.sorry-db` freshness | `make narrative-audit` (:903), `plg-coverage` in INTEGRITY_CHECKS but with `2&gt;/dev/null \|\| true` (:365) | **No**. Does fail-closed on missing `.sorry-db` under gate (:376-378) |
| `proof-chain-lint.py` | 1 file: `PhysProof/Targets/ConstructiveProofChain.lean`. Bounded by design | s789 rewrite is real and good (`proved` now requires GENUINE, not just sorry-free) | `INTEGRITY_CHECKS` — but Makefile:591 is `python3 scripts/proof-chain-lint.py \|\| true`. **Neutered** | **No** |
| `sorry-db-guard.sh` | Staged `.lean` files | Four fail-opens: :49-51 (`.sorry-db` staged → trust it blindly, no verification), :56-57 (scanner missing → skip), :66-67 (scan fails → don't block), and **:80/:87 `STRICT` defaults to 0 so a *confirmed* drift exits 0**. Also **mutates working tree**: runs `sorry-scan.sh` which rewrites `.sorry-db` inside a pre-commit hook | Yes, `pre-commit:59-60` | **No** |

### s789 fix status — code landed, wiring did not

| s789 finding | Fix in code? | Effective? |
|---|---|---|
| `strip_auto_state` inline-marker latch blanked 339/433 README lines (78%) | **Yes** — `check-doc-staleness.py:147` `AUTO_STATE_INLINE.sub("", text)` runs before the line-walk, with the incident documented at :138-145 | **Partially.** The un-blanked README Project-status *table* is still invisible: `:199` skips every markdown table row |
| dashboard unscanned by `check-doc-freshness` | **Yes** — `client-app.js`, `glossary.js`, `bundled-data.js` added at :634-636 | Yes for those 3 files; 48 of 51 dashboard JS files still unscanned |
| root manuals unscanned by `check-doc-staleness` | **Yes** — `ROOT_DOCS` at :246-249 | Yes |
| `check-pillar-links` exited FATAL for 7 days | **Yes** — reads both files, `ui_source()` :44-46, incident at :26-32 | **No.** Still not wired to anything, so a re-break is again invisible until a human runs it. The 7-day-dead failure is un-fixed at the process level |
| README two-writer session-number conflict | Not verified in this audit | — |

**Probe / positive-control mechanism:** `scripts/generate-guards.py` is **not** it — it is a Lean `assert_no_sorry` inserter (:1-30), unrelated. The real mechanism is: `--self-test` flags on 6 scripts, `tests/honesty-fraud-corpus/`, `scripts/test-honesty-detectors.py`, `.honesty-self-test.json` (fresh + green), the `make test` umbrella (Makefile:419-424, 5 harnesses), and `make rigor-selftest` (unwired).

## 4. Rigor detectors (make rigor, s739)

| Detector | Denominator | `--gate` fail-closed | Positive control |
|---|---|---|---|
| `detect-degenerate-witness.py` | `os.walk(PhysProof/)` :194 | Yes, exit 2 "no Lean declarations scanned" :721 | Yes (corpus, 6 pos + 3 neg + severity pin) |
| `detect-orphan-premise.py` | `os.walk(PhysProof/)` :660 | Yes, exit 2 :1196 | Yes, in-file `run_self_test` :1041 + fixture |
| `detect-unused-hypothesis.py` | `os.walk(PhysProof/)` :62 | **No `--gate` at all** | Yes (corpus, 2 pos + 2 neg) |
| `detect-phantom-params.py` | `ROOT.rglob("*.lean")` :212-218 — **runs at module import, before argparse**, so `--self-test` pays a full-tree scan first | Yes (`--gate`, NEW bucket) | Yes, `self_test` :265-276 with synthetic sources. Caveat: 33-entry `DISPOSITIONS` suppression map (:54) with 8 `by-design` + 5 `gated` — suppressions are not themselves controlled |
| `detect-witness-depth.py` | `find_lean_files(LEAN_DIR)` hardcoded :492 | **No `--gate`, no `--root`, no `--self-test`** | **NO — and structurally impossible without editing the script** |
| `detect-vacuous.py` | `os.walk` :333 | No `--gate` | Yes (corpus, 6 pos + 2 neg) |

`make rigor` (Makefile:1172-1188) runs 10 targets; `degenerate-witness`, `unused-hyp`, `witness-depth`, `vacuous` are **not** among them. `rigor-selftest` covers 9 detectors and is unwired (see §2).

## 5. tests/ classification

**Real + wired:**
- `tests/honesty-fraud-corpus/` (21 fixtures) → `test-honesty-detectors.py` → `honesty-self-test` in INTEGRITY_CHECKS + `make test`. The only genuinely load-bearing test asset.
- `tests/papers-render-audit.js` → `make papers-render-check` (Makefile:973) — target exists but is in no suite (12-17 min).
- `tests/node-inspect-regression.js` → `make node-inspect-test` (:974) — same, in no suite.
- `tests/dashboard-smoke.js` → `scripts/deploy-dashboard.sh:621-622`, but **conditionally skipped** if puppeteer isn't installed in `tests/node_modules` (:659 prints "skipped"), i.e. fail-open.

**Real but orphaned (no caller anywhere):** `beacon-verify.js`, `data-pipeline-smoke.sh`, `flipbook-smoke.js`, `font-verify.js`, `font-home-verify.js`, `font-trigger-verify.js`, `horizon-smoke.js`, `paper-render-test.js`, `test-briefing-composition.py`, `test-validated-modal.js`, `render-lean-viewer.mjs`, `verify-lean-refs-live.mjs`, `dashboard-mobile-audit.js` — 13 files, referenced only by old META audit reports.

**Leftover probes (committed to git, never run):** `blank-verify.tmp.js`, `gup-probe.tmp.js`, `papers-width-probe.tmp.js`, `widest-probe.tmp.js`, `dashboard-mobile-audit-papers.tmp.js` — all `git ls-files`-tracked, all dated 2026-06-13.

**Screenshot/binary junk:** `tests/*.png` (8 files) and `tests/graph-768-live-viewport.tmp.png` are gitignored (`.gitignore:138 tests/**/*.png`); `tests/mobile-audit/` is **130 MB** and gitignored (`.gitignore:137`); `tests/mobile-audit-papers/report.json` **is** tracked.

**Net:** of 21 top-level test scripts, **4 have a caller, 1 of those is fail-open, 2 more are in no suite. 17 run never.** The Makefile:417 comment "audit 2026-06-10 found 12/15 tests/ files orphaned" describes a problem that was never fixed — `make test` (:419-424) runs 5 *Python* gate harnesses and **zero** files from `tests/`.

---

# The 3 worst remaining blindness defects

### 1. `check-doc-freshness.py` reports green after scanning zero files — cwd fail-open
`scripts/check-doc-freshness.py:640-641` prints `skip: {path} not found` and `continue`s; `:670-671` then prints `"All doc files pass numeric-freshness check"` and `return 0`. Verified live: run from `/tmp`, all 22 files skip and it exits **0**. The consumer `scripts/doc-freshness-guard.sh:43` is `python3 scripts/check-doc-freshness.py &gt;/dev/null 2&gt;&amp;1` — output discarded, exit code trusted — so the pre-commit gate would print `✅ Always-loaded docs are fresh` on a zero-file scan. This is the *identical* shape to the s789 "the rules were never the gap, the scan list was" finding, one layer up: no assertion that the denominator is non-empty. Compounded by `Makefile:608` `python3 scripts/check-doc-freshness.py || true`, which makes the INTEGRITY_CHECKS entry unfailable regardless.

### 2. `check-doc-staleness.py:199` skips every markdown table row — the exact surface s789 blamed
`if stripped.startswith("|") and stripped.endswith("|"): continue`. The s789 incident note at `:138-145` says the latch made "339 of README's 433 non-blank lines (78%) … invisible … **including the whole Project-status table**". The latch fix at `:147` un-blanks those lines, but `:199` then discards every table row before any pattern runs — so the named victim surface is still unscanned by this checker. Widened further by `:202`'s `PAST_TENSE_HINTS` (`:68-79`), which drops any line containing `was`/`since`/`version`/`before`/`Phase N`/`pillar N`. And the whole script is unreachable from automation: `make doc-stale` (`Makefile:866`) is not in `INTEGRITY_CHECKS`, and `end-session.sh:849` invokes it with `|| true`.

### 3. `check-pillar-links.py` fixed in code, still wired to nothing — the 7-day-dead condition is unrepaired
`scripts/check-pillar-links.py:26-32` documents that the guard exited `FATAL` for seven days after `PILLAR_LINKS` moved into `client-app.js`, and `:44-46` fixes it by concatenating both files. But `grep -rn check-pillar-links` across Makefile, `.git/hooks/*`, and `scripts/` returns **zero invocations** — only journal entries and its own docstring. Nothing runs it, so nothing can notice the next time `:79`'s `var PILLAR_LINKS = \[(.*?)\n\];` stops matching (a `const`, a prettier reflow, or a third extraction all break it). A guard that only a human can trigger has an unbounded blind window; the s789 lesson was about detection latency, and that half was not fixed.

**Runner-up worth flagging:** `scripts/sorry-db-guard.sh` has four fail-open exits (`:49-51`, `:56-57`, `:66-67`) and, critically, `:80`+`:87` default `STRICT=0` so even a *confirmed* `.sorry-db`/`.lean` divergence exits 0 with a warning banner. It also runs `sorry-scan.sh` (`:64`), rewriting `.sorry-db` in the working tree from inside a pre-commit hook.


====================================================================================================
## Agent "Audit rest of Analysis tree" finished
_completed 2026-08-06T15:27:31.149Z_

**AUDIT COMPLETE — `PhysProof/Analysis/` minus `UnboundedOperator/`**
Full report: `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-analysis-rest.md`

**Subtree stats:** 16 files, 20,173 LOC, all read end-to-end. **0 open sorrys, 0 permanent sorrys, 0 `native_decide`, 0 explicit `Classical.choice`.** 4 axioms, all documented Mathlib-debt/markers: `spectralPVM_exists_axiom` (PVMBridge:540, private, superseded — its s239–s646 form was *logically inconsistent*, corrected s647, and the all-sets grade is documented ZFC-unprovable), `cameron_martin_withDensity_axiom` (GaussianMeasure:786, private), `OSHamiltonian_axiom` (ReflectionPositivity:462, inhabited-type marker satisfiable by `id`, disclosed), `adjointFieldMap_exists_axiom` (OperatorValuedDistribution:259, should be a structure field — fix named in-file). ~270 `assert_no_sorry` guards; one file has zero.

**Per-file verdicts:** RMKSpectralConstruction, PVMBridge, BoundedTransformLift, SpectralUniqueness, BoundedBorelIntegration, CourantFischerMinMax, SignedRiesz, GaussianMeasure, ReflectionPositivity, HilbertSchmidt, TemperedDistribution, SchwartzSpace, KroneckerMulVec, OperatorValuedDistribution — **sound**. PerronFrobenius — sound but thin (simplicity assumed, `IsPositivityImproving` connected to no operator, both disclosed). CorrelationDecay — **suspect in parts** (degenerate `SpatialSeparation`, unused gap binder, physically-vacuous converse — all disclosed — plus one *undisclosed* tautology).

**TOP 5:**

1. **The mandate's central question closes positively** (`SpectralUniqueness.lean:274,318,1705,1749`): scalar-grade uniqueness is kernel-*refuted* (`representsB_not_unique` — Dirac PVMs at ±1 both represent the identity), the repaired `RepresentsBW` carries existence AND uniqueness (`spectral_uniqueBW`, via a self-contained Poisson/Stieltjes inversion engine), packaged as `spectral_theoremB : ∃! E, RepresentsBW T hsa E`. **Nothing anywhere consumes the broken `RepresentsB` at uniqueness grade**; the audit file pins the repaired chain with axiom controls. Together with the RMK construction (Stage 1: full Reed–Simon VII.7–8 at Borel grade, constructed, dyadic tie exact) and the lift (Stage 2), this is classical-strength, axiom-free-at-headline mathematics — the strongest work in the repository.

2. **One undisclosed vacuous theorem** — `spectral_gap_dichotomy` (`SpectralGap/CorrelationDecay.lean:1466`): body is `by_cases h : ∃ Δ, HasMassGap…; exact Or.inl h; exact Or.inr…` — pure excluded middle (`P ∨ ¬P` with unfolded negation), docstring sells it as "a phase classification theorem. There is no middle ground." Invisible to all four honest-count detectors (not `True`, not conditional-form, not axiom-discharge, not exfalso) — a fifth fraud shape the scanners can't see. Delete/demote and add the shape to the detector suite.

3. **Dead modules with live dashboard edges + one false consumer claim:** CorrelationDecay (1543 LOC, `blocks: lattice_gap`), PerronFrobenius (548, `blocks: transfer_positive`), KroneckerMulVec (72, `blocks: mermin_ghz_operator`) have **zero importers**; `SignedRiesz.lean:15` claims "CybenkoLemma1.lean consumes the corollary" — false, CybenkoLemma1 cites it in prose but never imports it (docstring-is-a-proposition violation per the project's own s763 memory). A `blocks:`-vs-import-graph linter catches all four.

4. **`BoundedBorelIntegration.lean` (2064 LOC) has zero `assert_no_sorry` guards** while siblings carry 60–128 — and it sits directly under `spectral_uniqueBW`, containing the exact Cauchy leg (`cauchySeq_stepApprox`) the legacy layer once axiomatized. Mechanical fix, high insurance.

5. **CourantFischer under-exports its own theorem** (`Hermitian/CourantFischerMinMax.lean:1451,1516`): the full identity `courantFischerValue T (k+1) = (k+1)-th smallest eigenvalue` is proved inline (`hCF`) but the exported headline states only `HasEigenvalue`. Also stale `integrity: 60` (and `integrity: 0` on HilbertSchmidt), and stale disabled guard + "now an honest open sorry" comment on the long-since-proved `logSobolev_implies_spectral_gap` (CorrelationDecay:1533).

**Most surprising finding:** the file carrying the project's flagship physics narrative — CorrelationDecay, the gap⟺decay bridge "unifying lattice gauge theory with condensed matter" — is simultaneously (a) imported by nothing, (b) home to the subtree's only undisclosed vacuous theorem, and (c) parametrized by a `SpectralMeasure E` that its own docstring admits "carries NO compatibility field linking E.pvm to Ham" — while five directories away, SpectralTheory has already proved, at `∃!` grade and sorry-free, the exact canonical Hamiltonian-to-PVM tie that would repair it. The honest mathematics outran its physics-facing consumer; nobody rewired the consumer. Re-basing `HasMassGap` on `spectralBorelPVMUnbounded` via `spectral_uniqueBW` is the subtree's highest-leverage next move, and the bounded Borel functional-calculus homomorphism package (all engines present: `integralBoundedB`, level-n multiplicativity, DCT transport) is assembly, not research.

Notable secondary findings: HilbertSchmidt's `IsHilbertSchmidt` is the ∃-basis form with infinite-dim basis-independence unproved (the 2026-06-11 vacuity repair of the old Fintype form, reopening and re-proving `hilbertSchmidt_isCompact`, is a model of the honesty discipline); `continuousKernel_hilbertSchmidtNorm_finite` proves only a fiber bound, no operator (disclosed in NOTE, but name overclaims); Mathlib pin verified to contain no Hilbert–Schmidt theory, confirming the in-house claim; `measure_ext_of_integral_resolvent_eq` is a reusable harmonic-analysis brick worth relocating beside SignedRiesz.


====================================================================================================
## Agent "Audit lifecycle + daemon scripts" finished
_completed 2026-08-06T15:27:32.234Z_

I have everything I need. Here is the audit.

---

# READ-ONLY AUDIT — session lifecycle + daemon layer

## 0. LIVE INCIDENT: the "two push-inverter daemons" is a misdiagnosis

Your premise is wrong, and the truth is worse.

```
653737    1254    Wed Aug  5 22:11:26   bash .../push-inverter.sh --loop 60   ← the real daemon
1123199   653737  Thu Aug  6 09:18:27   bash .../push-inverter.sh --loop 60   ← CHILD of 653737
1123200  1123199  Thu Aug  6 09:18:27   curl ... /api/states/sensor.2000w_temperature
```

PID 1123199's **PPID is 653737**. It is not a second daemon — it is the command-substitution subshell bash forks for `battery_v=$(ha_get "$E_BATTERY")`, which carries the parent's argv. This is documented at `scripts/push-inverter.sh:272-275`. The lock is working correctly: `fuser` shows 653737, 1123199, 1123200, 1123201 all holding `.push-inverter.lock` — one lock, inherited down one process tree.

**The actual root cause of what you observed — an unbounded curl:**

`scripts/push-inverter.sh:139-141`
```bash
curl -sf -H "Authorization: Bearer $HA_TOKEN" \
    -H "Content-Type: application/json" \
    "$HA_URL/api/states/$1" 2&gt;/dev/null | python3 -c "..."
```

No `--max-time`, no `--connect-timeout`. `push_once()` makes **24 sequential `ha_get` calls** (`push-inverter.sh:148-171`) against a LAN Home Assistant at `192.168.8.176`. When HA is slow or the box is asleep, a single curl blocks forever and the whole 60s loop wedges.

**It is wedged right now.** Registry heartbeat for `inverter` = 1786029104; wall clock = 1786029618 → **514s stale** against a 60s interval. `start-daemons.sh:130` treats &gt;3× interval (180s) as wedged. The subshell has been alive 1m36s on a 60s loop.

**And here is the compounding bug that will kill the daemon entirely:**

`scripts/start-daemons.sh:145`
```bash
for pid in $(pgrep -u "$USER" -f "$script" 2&gt;/dev/null); do
```
`pgrep -f push-inverter\.sh` matches the **command-substitution subshell** (same argv, argv0 `bash`), so `pid_matches` (`start-daemons.sh:86-109`) returns true for it. `live_pids` therefore returns *two* PIDs, and the dedupe at `start-daemons.sh:162-167` kills the "extra":

```bash
extras="$(printf '%s\n' "$pids" | tail -n +2)"
printf '%s\n' "$extras" | xargs -r kill 2&gt;/dev/null || true
sleep 0.3
printf '%s\n' "$extras" | xargs -r kill -9 2&gt;/dev/null || true
```

Two consequences:
1. Every `start-daemons.sh` run that lands during a poll prints "inverter: killing 1 duplicate(s)" and SIGKILLs a healthy in-flight poll. Cosmetic noise masquerading as a real dedupe.
2. **The lethal one.** `kill_stale_daemon` + `flock -w 10 201` (`push-inverter.sh:258-268`) is the singleton claim. But fd 201 is `exec`'d before the subshells fork, so **the subshells inherit the flock**. If `start-daemons.sh:184` kills the wedged parent 653737 while subshell 1123199 is stuck in a timeout-less curl, the orphaned subshell keeps `.push-inverter.lock` held. The restart's `flock -w 10 201` then fails after 10s → `push-inverter: another live loop holds .push-inverter.lock — exiting` (line 266) → **zero inverter daemons, and `start_inverter` reports success because `nohup ... &amp;` returns the PID of a process that already exited.** `update_registry inverter "$pid" 60` (line 215) then writes a fresh heartbeat for a dead PID, so the next `heartbeat_fresh` check passes for 180s.

`.daemon-registry.json` does claim only one inverter (`pid: 653737`). `daemon-watchdog.sh:58` **only gates on sysmetrics** — `pgrep -f "emit-sysmetrics\.py"` — so the inverter's wedge is invisible to the watchdog by construction.

**Fixes (not applied):** `curl --max-time 8 --connect-timeout 3` at `push-inverter.sh:139`; open the lock fd with `exec {lockfd}&gt;` + `flock` and re-close it in the subshells, or exclude `$$`-descendants in `live_pids`; use `pgrep -P 1` / check PPID before treating a match as a duplicate.

---

## 1. `scripts/session-loop.sh` (894 lines) — verdict: **hardened but with two live holes**

### The four known hazards

| # | Hazard | Status | Evidence |
|---|---|---|---|
| 1 | Leaked fd 8 pins `.session-loop.lock` | **PARTIALLY mitigated** | `session-loop.sh:377,800` (`start-daemons.sh 8&gt;&amp;-`), `:250` (`deploy-dashboard.sh 8&gt;&amp;-`) |
| 2 | Ghost session from delayed close (mtime stub heuristic) | **STILL OPEN** | `end-session.sh:1262` — unchanged |
| 3 | Interloper cold-start baselines someone else's commit | **STILL OPEN** | no author/session filter anywhere |
| 4 | Announce-claim-window takeover via live feed | **STILL OPEN** | no ownership field exists |

**Hazard 1 — partially mitigated.** The `8&gt;&amp;-` closes are correct for the two named squatters. But the rule stated in the comment ("ANY long-lived spawn, not just our own daemons", `:341-348`) is **not applied to the remaining spawn sites**:
- `session-loop.sh:376` `bash scripts/start-session.sh` — no `8&gt;&amp;-`. start-session backgrounds ~40 subshells (`start-session.sh:401-645`), each inheriting fd 8.
- `session-loop.sh:677,858` `bash scripts/end-session.sh` — no `8&gt;&amp;-`. Phase E backgrounds 6 network jobs (`end-session.sh:1636-1687`).
- `session-loop.sh:231` `backup-offsite.sh --full`, `:260` `--light` — no `8&gt;&amp;-`.
- `session-loop.sh:366,370` background `emit.sh` — no `8&gt;&amp;-`.

Any of these that outlives the loop iteration re-creates the exact wedge. Worse: `deploy-dashboard.sh:288`
```bash
CF_ANALYTICS_TOKEN=$(op item get "$OP_CF_ITEM" --fields label="Analytics API Token" --reveal 2&gt;/dev/null || echo "")
```
**has no `timeout`**, while lines 266 and 270 above it both do (`timeout -s KILL 20`). The comment at `:254-263` explains at length why layer 3 needed a timeout — and then the fourth `op item get` was left bare. `op item get` blocks indefinitely on a locked vault. It also forks the `op daemon` that was the s786 fd-8 squatter. Line 250's `8&gt;&amp;-` protects the loop lock, but the deploy itself still hangs forever.

**Hazard 2 — still open, with the proposal on file.** `end-session.sh:1252-1267`:
```bash
JOURNAL_AGE=$(( $(date +%s) - $(stat -c%Y "$LATEST_JOURNAL" 2&gt;/dev/null || echo 0) ))
if [ "$JOURNAL_AGE" -gt 7200 ] &amp;&amp; [ ! -f "$EXPECTED_JOURNAL" ]; then
    echo "  ⚠ Auto-generating journal stub for session ${EXPECTED_SID}..."
```
The fix shape is written down verbatim in `.proposals.json:731` — *"in the Phase-C block, skip stub generation when CURRENT_SID &gt;= EXPECTED_SID"* — and is marked **"not hot-patched"**. `CURRENT_SID` is already in scope from `end-session.sh:103`. The guard is a two-line addition that has not been made. Every delayed close &gt;2h still mints a ghost, exactly as it did for s773.

**Hazard 3 — still open.** `start-session.sh:95`:
```bash
COMMITS_SINCE_JOURNAL=$(git rev-list --count "${PREV_HEAD_SHA}..HEAD" 2&gt;/dev/null || echo 1)
```
and `_session-lib.sh:273`:
```bash
if [ -n "${LOOP_TICK_HEAD_SHA:-}" ] &amp;&amp; [ "$cur_head" != "${LOOP_TICK_HEAD_SHA:-}" ]; then return 0
```
Neither filters by author, committer, or session marker. **Any** commit landing between session start and the next check — a parallel `make session`, a merged proof-agent worktree, a manual `git commit`, a `git pull` — reads as "this session did work". That defeats both the phantom-session guard (advances the number for a phantom) and the empty-cycle gate (`session-loop.sh:554`, forces a full end→start on an empty cycle). `.session-head-sha` is written unconditionally at `start-session.sh:177` with no ownership stamp.

**Hazard 4 — still open, structurally.** There is **no claim/ownership mechanism anywhere.** `.session-loop-state.json` (as written by `_session-lib.sh:152-160`) carries no pid, no hostname, no owner, no token:
```json
{"last_end_time":..., "last_session_id":"797", "last_build_clean":true,
 "loop_iteration":10, "last_tick_head_sha":"0a13ac48...", "last_tick_done_count":819,
 "consecutive_zero_commit_iters":0}
```
`grep -rn "owner\|hostname\|'pid'" scripts/_session-lib.sh scripts/session-loop.sh` → nothing. The only serialization is `flock -n 8` (`session-loop.sh:350-355`), which is **advisory and process-scoped**: it stops a second concurrent process, but it cannot stop a *sequential* takeover — anyone who reads the live feed, sees the loop is idle, and runs `session-loop.sh resume` acquires the free lock and inherits the loop. `daemon-watchdog.sh:43-56` broadcasts dormancy to the feed (`emit.sh stuck "loop_dormant"` with the literal re-entry command at line 52), which is precisely the takeover-invitation channel. No mitigation exists; the code is not even aware of the concept.

### `LOOP_SKIP_PUBLISH`
`session-loop.sh:193-196`. Clean early return, `=1` exact-match, documented for offline/no-creds. **But it skips the entire `loop_publish` body** including the divergence-streak accounting (`:220-237`) and the offsite backup (`:260-266`). A loop run with `LOOP_SKIP_PUBLISH=1` accumulates unpushed commits with **zero escalation and zero off-site copy** — the escalation logic is inside the block it skips. It also does not clear `.push-divergence-count`, so a later normal iteration inherits a stale streak.

### Push failure — not swallowed, but not retried either
`session-loop.sh:203-210`: `git push origin HEAD` inside an `if`, pipefail makes the status honest, `push_ok=0` on failure, emits `loop_push_fail`, **loop continues**. Escalation at `:220-237`: counts consecutive unpushed iterations in `.push-divergence-count`, at ≥2 emits a sticky `stuck` and forces `timeout 600 backup-offsite.sh --full`. Provenance guard at `:245-248` skips the deploy when the push failed *and* commits are ahead. This is genuinely good design.

Gaps: there is **no in-iteration retry** (a transient network blip costs a full iteration); `git rev-list --count '@{u}..HEAD'` at `:220` returns 0 when **no upstream is configured**, which silently disables the entire escalation path on a detached/upstream-less branch; and `end-session.sh:1596` already pushed `origin main` hardcoded before this runs, so on a non-main branch the two pushes disagree about what "pushed" means.

### Budget gating — `budget-guard.py` is **dead code**
```
grep -rn "budget-guard" scripts/ Makefile  →  only budget-guard.py itself + a mirror comment in governance-state.py
```
**Zero call sites.** `check_budget()` (`session-loop.sh:66-99`) re-implements the parse inline from `activity.log` and `return 0` unconditionally (`:98`). The Makefile has no `budget` target. `META/comprehensive-audit-2026-06-10.md:311` flagged "not wired into the loop"; it is still not wired. See §5.

### The `.loop-resume-*.log` leak — root cause: **nobody writes them, and they are committed**
```
grep -rn "loop-resume" scripts/ Makefile docs/ CLAUDE.md .claude/  →  ZERO hits
```
No script, no Makefile target, no hook creates these. They are created by **the agent**, ad hoc, via shell redirection when detaching a resume (`bash scripts/session-loop.sh resume "..." &gt; .loop-resume-NNN.log 2&gt;&amp;1 &amp;`) — a convention that lives only in the transcript, per the s755/s756 detached-resume incidents recorded in `.session-loop-stops.log`. Note the hand-rolled naming (`772`, `772b`, `772c`, `772d`, `772e`, `774b`, `774c`) — an agent disambiguating retries by hand.

**No cleanup exists.** `.gitignore` lists `.session-loop.lock`, `.session-loop-state.json`, `.session-loop-yield`, `.loop-dormant-alerted` (lines 83-105) but **not `.loop-resume-*.log`**. `archive-stale.sh` does not know about them. So:
```
git ls-files | grep loop-resume  →  31 files, ~340 KB, all TRACKED
first added: 42e35120f  2026-08-01  "s772: Stage-2b closed..."
```
Once tracked, `git_add_tracked` step 1 (`_session-lib.sh:53`, `git diff --name-only | xargs git add`) re-stages them on every modification forever. They then flow into the dashboard payload path and into every `backup-offsite.sh` bundle. Two-line fix, not applied: add `.loop-resume-*.log` to `.gitignore` and `git rm --cached`.

---

## 2. Lifecycle scripts — step inventory

| Script | Lines | `set` | Steps | Regenerates large JSON | Detectors | Emits |
|---|---|---|---|---|---|---|
| `start-session.sh` | 1124 | `-euo pipefail` (:12) + `trap ... ERR` (:19) | 10 numbered, ~40 parallel subshells (:401-645), 3 waves | `.sorry-db`, `.strategy-index.json`, `.proof-kind-summary.json`, `.session-execution-plan.json`, `.session-briefing.md` | ~30 (`detect-*.py`, `axiom-*`, `check-*`) | `session_start` (:183), axle pulse (:189), gap `stuck` (:162) |
| `end-session.sh` | 1812 | `-euo pipefail` (:45), 2 EXIT traps (:85, :89) | 5 phases (A 11-job parallel, B, C, D, E) | `.sorry-db`, `.audit-db`, `.contagion-db`, `.emission-*.json`, `.retrospective.json` | 14-dim Phase A + truth audit (:480) | `session_end` (:1650), `proved` per name (:1683), `--stats`, guard events |
| `superend-session.sh` | 1106 | `-uo pipefail` (:68) — **no `-e`** | 9 phases (0,A,B,C,D,E,F,G,H,I), 18 `mark_phase` calls | all of the above + narratives + diagrams + search index (Phase F) | 21 dimensions (:203) | Phase H |
| `_session-lib.sh` | 283 | — (sourced) | 8 functions | — | — | `emit_pipeline` (:87) |

**Mid-failure behaviour.** `start-session.sh` and `end-session.sh` run under `set -e`, but nearly every step is defused with `|| true` / `2&gt;/dev/null || echo`, so `-e` almost never fires; the real gate is explicit failure counting (`PHASE_FAILURES`, `INTEGRITY_BLOCK`, `SVG_MISSING_BLOCK`) collapsed at `end-session.sh:1810-1812`. The one honest tripwire is `start-session.sh:19`'s ERR trap writing `.session-start-incomplete`. Partial state on a mid-Phase-B death is the norm: the `.session-number` bump at `start-session.sh:171` happens ~950 lines before the briefing is written, so a death anywhere in between leaves an allocated number with no journal — the exact s755→756 incident logged in `.session-loop-stops.log`.

**`superend-session.sh` has no `set -e`** (`:68`) and no ERR trap. `retry_cmd` (`:112-124`) retries on *any* non-zero, so a `lake-build.sh` exit 75 (lock timeout, nothing built) is retried as if it were a build failure — and unlike `start-session.sh:267`, superend's Phase 0 (`:171-197`) does **not** special-case 75. Three lock-timeouts in a row are reported as "BUILD FAILED after 3 attempts".

### `.session-number` — racy with parallel sessions
Increment is `start-session.sh:54-60` (scan `ls JOURNAL/session-*.md` → max → +1), phantom guard `:69-107`, write `:171`:
```bash
printf '%s\n' "$SESSION_NUM" &gt; .session-number
```
**Read-modify-write with no lock, non-atomic write** (truncate + write, no tmp+rename — unlike `write_loop_state`, which *was* made atomic at `_session-lib.sh:161-164`). The only serialization is `session-loop.sh:350`'s `flock -n 8`, which:
- is `-n` (non-blocking) so the loser **skips silently with exit 0** (`:352-355`) rather than waiting;
- is **not held by `make session` / `make start`** — a direct `bash scripts/start-session.sh` invocation takes no lock at all.

Two `make session` runs racing produce the same `SESSION_NUM`. The current tree shows the downstream symptom: `.session-number` = 797, highest journal = 796, and HEAD's commit subject is `s790` dated 2026-08-06 while `s796`/`s797` commits are dated 2026-08-05 — the numbering is already non-monotonic in git history.

---

## 3. Daemon layer

**`start-daemons.sh` (224)** — good bones: `flock -w 30 9` (`:40-44`) with `9&gt;&amp;-` on both launchers (`:199`, `:212`), heartbeat-based health rather than PID trust (`:122-134`), PID-reuse guard via `/proc/*/cmdline` (`:86-109`), orphan-tmp reaping (`:50`). Three defects: (a) `live_pids` matches child subshells → false dedupe kills (§0); (b) `nohup ... &amp;` + `pid=$!` records the PID **before checking the process survived** — a daemon that exits on its own flock failure is registered with a fresh heartbeat as healthy (`:213-215`); (c) on lock contention it prints "skipping" and **exits 0** (`:42-43`), so callers that genuinely need daemons up cannot tell "already fine" from "gave up".

**`daemon-watchdog.sh` (64)** — verdict: **does not do what §0 needs it to.** `:58`:
```bash
if [ "$age" -lt "$STALE_S" ] &amp;&amp; pgrep -u "$USER" -f "emit-sysmetrics\.py" &gt;/dev/null 2&gt;&amp;1; then exit 0
```
The healthy-exit condition tests **only sysmetrics**. A wedged or dead inverter is never detected as long as sysmetrics is alive and `.emit-stats-done` is &lt;300s old — which is exactly the current state. It has no duplicate-killing logic of its own; it delegates to `start-daemons.sh` (`:64`), which has the broken dedupe. The dormancy detector (`:43-56`) is sound and one-shot-per-episode, but see hazard 4 — it publishes the takeover invitation.

**`daemon-supervisor.py` (393)** — cleanest file in the set. Proper `fcntl.flock` RMW (`:85-106`), mkstemp+`os.replace`, identity-checked kills that refuse to signal a recycled PID (`:251-256`), `restart all` explicitly refused (`:341-344`). Two gaps: `resolve_pid` trusts the registry PID with **no cmdline check** before returning it (`:112-126`; the check happens later in `daemon_status`), and `restart_daemon` sleeps a flat 1.0s (`:308`) then reports status — `start-daemons.sh` may still be inside its 30s flock wait, so a successful restart routinely reports "dead".

**`emit-sysmetrics.py` (572)** — correct singleton: `kill_stale_daemon()` then `fcntl.flock(LOCK_EX|LOCK_NB)` retried to a 10s deadline (`:462-476`), fd held for lifetime. All subprocess calls carry timeouts (`:438` 8s, `:512` 15s, `:533/:547` 30s). This is the model the shell daemon should have copied.

**`freshness-watchdog.py` (409)** — `_run_fixer` (`:198-215`) correctly reports non-zero as failure. But `:234-235`:
```python
return _run_fixer(['bash', 'scripts/start-daemons.sh'], timeout=30)
```
**`timeout=30` against a script whose own `flock -w 30` can consume the full 30s.** The `subprocess.run` timeout fires and SIGKILLs `start-daemons.sh` — potentially between `kill "$keep"` (`start-daemons.sh:184`) and `"$start_fn"` (`:189`), i.e. after the old daemon is dead and before the new one exists. Net result: **zero daemons, reported as a failed repair.** The 'archive' repair (`:241-285`) is properly locked and now appends rather than overwrites — the s2068 audit finding was genuinely fixed.

---

## 4. `scripts/lake-build.sh` (242) — verdict: **correct**

Flock wrapper is the best-engineered piece here. `exec 9&gt;"$LOCK_FILE"` (`:67`) → `flock -n 9` fast path (`:69`) → `flock -w "$LOCK_WAIT" 9` (`:73`) → on timeout `exit 75` **without building** (`:79`), never an unlocked concurrent build. `LAKE_LOCK_WAIT` validated as an integer with `exit 64` on garbage (`:62-65`).

**Stale locks are a non-issue by construction** — `flock(2)` on an fd is released by the kernel on process death, so there is no stale-lock state to handle. The `lsof -t` at `:76` is diagnostic only and degrades to "unknown".

Cache-reuse is correctly conservative: reuse requires log age &lt;30s **and** matching target **and** a numeric `${LOG_FILE}.exit` sidecar (`:105-106`); the sidecar is cleared before each build (`:133`) and written before the lock is released (`:139`). The comment at `:95-103` explains exactly why the old grep-the-log heuristic was wrong. Log defaults to project root so cross-directory callers share one cache (`:39-43`).

Residual nits: `exit 75` is honoured by `start-session.sh:267` and `watch-build.sh:187` but **not** by `superend-session.sh:171` (see §2); `LAKE_LOCK_WAIT` default 600s means a caller can block 10 minutes with no progress output beyond the one line at `:70`.

---

## 5. `scripts/budget-guard.py` (281) — verdict: **fail-open, and gating nothing**

**What it gates: nothing.** Zero call sites (§1). It is a CLI a human could run.

**Failure mode if telemetry is unreachable: fail-open by design, at two levels.**
- The "usage API" is not an API — it reverse-scans `JOURNAL/activity.log` for the newest `limits` line written by `emit-sysmetrics.py` (`:109-149`). If the daemon is dead, the data simply ages.
- No data at all → `state: "unknown"`, `recommendation: "treat as ok but emit warning"` (`:152-158`). `--check-pause` prints a WARN to **stderr** (`:257-264`) and `return 0` = **work allowed**.
- Stale data (&gt;600s, `:60`) → `stale=True`, WARN on stderr (`:265-266`), **still returns 0**. The comment at `:251-252` states the policy explicitly: *"Staleness is a warning, not a pause trigger."*
- Any exception in `find_latest_limits` → bare `except: return None` (`:148-149`) → same fail-open.

Only `window_wait` (&lt;5% 5h) and `critical` (&lt;2% 7d) return 1 (`:267-269`). So the guard pauses only when it has *fresh, confident, catastrophic* data — and is silent-permissive in every degraded state. Since nothing calls it, even the stderr warnings go nowhere. `META/comprehensive-audit-2026-06-10.md:311` and `META/source-audit-2026-06-11.md:1868` both flagged this; it is unchanged.

---

## 6. Emission paths — verdict: **cannot wedge a session; one silent-corruption path**

**`emit.sh` (659).** Writes `JOURNAL/activity.log` under `flock -w 5 9` with an explicit "append anyway on timeout, warn on stderr" policy (`:61-68`) — event loss beats serialization. `push_event` uses **`--max-time 5`** (`:112`) — the only network call in the tree with a tight bound. Failure → `return 1` → `queue_event` (`:130`) appends to `.emit-queue`, rotated at 1000 lines into `.emit-queue-archive` (`:137-146`). `flush_queue` (`:155-207`) renames the queue aside PID-uniquely before flushing so concurrent appends are not lost, reclaims snapshots &gt;600s old from crashed flushes, and requeues individual failures. This is careful work. **It cannot wedge a session.**

One real bug: `emit.sh:118`
```bash
if [ $CURL_EXIT -ne 0 ] || [ "${HTTP_CODE:-0}" -ge 400 ]; then
```
`HTTP_CODE` is `tail -1` of curl's combined output. On a curl that writes an error line, this is non-numeric; `[ "foo" -ge 400 ]` errors ("integer expression expected") and evaluates **false**, so `push_event` returns 0 and the event is dropped as "successfully pushed". Silent loss, not a wedge.

Also: the offline warning marker is `/tmp/physproof-emit-offline-warned.$$` (`:87`) — `$$` differs per invocation, so "once per process" is really "once per emit call". Cosmetic.

**`emit-heartbeat.sh` (273).** Writes `heartbeats.md` (awk to tmp + `chmod 644` + `mv`, `:238-246`) and regenerates `heartbeats.json` + `.heartbeat-signals.json`, both non-fatal. Network is fully detached: `(bash "$SYNC" &gt;/dev/null 2&gt;&amp;1 &amp;)` (`:268`) — double-forked, output discarded. `sync-heartbeats.sh:68` carries `--max-time 20`. **Cannot block.** Cost: sync failures are invisible except in `.sync-heartbeats.log`.

**`emit-honesty-events.sh` (131).** Pure read of `.proof-kind-summary.json` → up to 6 `emit.sh` calls, **every one `|| true`** (`:75,92,99,106,114,121,127`), ending with `cp ... .prev.json || true` (`:131`). Bounded by `emit.sh`'s own 5s. **Cannot wedge.** Weakness: `read -r ... &lt;&lt;EOF $(python3 ...)` (`:35-49`) — if python emits fewer than 10 fields the trailing vars are unset, and `set -u` (`:18`) then kills the script at the first arithmetic use (`:79`). The `except` fallback prints exactly 10 zeros, so this only fires on an interpreter-level failure.

---

## 7. Push / deploy / mirror

**8MB cap — already raised, correctly.** `push-dashboard.sh:918-938`. The memory is accurate about the trip (`:920-921`: *"payload had grown to ~8.33MB — about 55KB of headroom"*, tripped by ~85KB of graph annotations) and it was fixed on 2026-07-26 by raising 8MB→16MB against a 25MB KV ceiling. The comment at `:929-931` correctly identifies the durable fix (split into per-key syncs) rather than raising again — `~1.9MB` of the payload is deliberately-duplicated `heartbeats`. `deploy-dashboard.sh:470` still carries the **stale** `~55 KB under the 8 MB cap` comment. Verdict: sound, with a documentation drift.

**Push failure handling.** The main sync POST (`push-dashboard.sh:944-947`) has **no `--max-time`**; so do both verification GETs (`:1173`, `:1182`). Only the per-chunk journal POSTs are bounded (`timeout=30`, `:1135`). A hung KV endpoint stalls `end-session.sh` Phase E indefinitely — it is backgrounded (`end-session.sh:1636`) but then `wait $PID_DASH` at `:1690` blocks forever. **This is the one emission path that CAN wedge a session.** Failures are otherwise reported, not raised: `:955` prints `❌ Sync failed` and falls through; `:1170` `|| echo "  Session journal push failed"`; `:1186-1189` prints `❌ NOT on dashboard after retry` and the script still exits 0.

**`deploy-dashboard.sh` (746).** `set -euo pipefail` (`:17`), three-layer credential resolution with `timeout -s KILL` on layers 2 and 3 — **except `:288`** (§1). Deploy PUTs at `:328`, `:365` and the prod smoke at `:539` all lack `--max-time`.

**`sync-sourcehut.sh` (49) — verdict: correct, and your memory is out of date.**

The mirror is **not** stuck at April-10/s702. Live check:
```
sourcehut/main = 0a13ac484  2026-08-05  "s796: FALSIFIER RUN 2 OF 3 ..."
local main     = 34c9fc057  2026-08-06  "s790: both red integrity gates closed ..."
merge-base --is-ancestor sourcehut/main main  →  YES (sync would proceed)
```

**Would a permanently failing remote be detected, or silently retried forever?** Detected, then swallowed one level up. The script itself is honest: `set -euo pipefail` (`:4`), `--force-with-lease` never bare `--force`, a rewind guard that refuses non-descendant pushes unless `FORCE_MIRROR=1` (`:26-34`), and on failure it prints the output plus a diagnostic pointer and **`exit 1`** (`:45-49`).

The swallow is at the **caller**. `end-session.sh:1640-1642` backgrounds it, and `:1691`:
```bash
wait $PID_SRHT       || echo "  (SourceHut sync failed)"
```
One parenthesised console line, buried among ~40 lines of Phase E output. **No `emit.sh` event, no sentinel file, no counter, no escalation** — contrast with `loop_publish`'s `.push-divergence-count` streak machinery for `origin` (`session-loop.sh:220-237`), which has no sourcehut analogue. So: a permanently failing sourcehut is retried once per session, forever, visible only to someone reading the raw end-session log. That is exactly the mechanism by which a mirror drifts months behind unnoticed. `superend-session.sh:772` is marginally better (`| grep -qi "synced\|up to date"` feeding `mark_phase`), but superend runs rarely.

---

## The 3 most dangerous unhandled failure modes, ranked

### 1. Timeout-less `curl` in `push-inverter.sh:139` → daemon wedge → orphaned flock → permanent daemon loss
Live right now: heartbeat 514s stale on a 60s interval. The failure chain is `no --max-time` → parent wedges → `start-daemons.sh:184` kills the parent → the orphaned command-substitution subshell keeps `.push-inverter.lock` (fd 201 inherited at `push-inverter.sh:264`) → restart's `flock -w 10` fails at `:265` → `exit 1` at `:267` → but `start-daemons.sh:213-215` still records the dead PID with a **fresh heartbeat**, so health checks pass for 180s and `daemon-watchdog.sh:58` never looks at the inverter at all. Silent, self-concealing, and already in progress. One flag fixes the trigger; the fd-inheritance and the false-heartbeat both need separate fixes.

### 2. `wait $PID_DASH` on an unbounded curl — the only emission path that can wedge a session indefinitely
`push-dashboard.sh:944` has no `--max-time`; `end-session.sh:1690` waits on it with no timeout. A hung or blackholed Cloudflare endpoint stalls **every** `end-session.sh`, therefore every `session-loop.sh resume`, therefore the entire autonomous loop — while `.session-loop.lock` is held (`session-loop.sh:350`), so every subsequent invocation also skips with exit 0 (`:352-355`), which is indistinguishable from a clean no-op. This is the loop-wedge shape the s786 fd-8 incident taught, reachable through a completely different door that was never closed. Same class: `deploy-dashboard.sh:288`'s untimed `op item get`, whose three sibling calls all got timeouts.

### 3. Interloper-blind commit accounting corrupts session identity (hazard 3), with no ownership model to fall back on (hazard 4)
`start-session.sh:95` and `_session-lib.sh:273` both attribute *any* HEAD movement to the current session. Combined with a `.session-number` read-modify-write that is unlocked and non-atomic (`start-session.sh:54-171`) and reachable outside the loop lock via a bare `make session`, and with `.session-loop-state.json` carrying **no owner/pid/host field** so a second agent can take over a dormant loop the moment `daemon-watchdog.sh:52` advertises it on the live feed — the session number, the phantom guard, the empty-cycle gate, and the journal↔SVG pairing all rest on an identity the code cannot actually establish. The tree already shows the fingerprint: `.session-number`=797, highest journal=796, and HEAD labelled `s790` dated *after* the `s796`/`s797` commits.

**Honourable mentions:** hazard 2's ghost-session minter (`end-session.sh:1262`) with its fix written down and unapplied at `.proposals.json:731`; `budget-guard.py` fail-open with zero call sites; `freshness-watchdog.py:235`'s `timeout=30` racing `start-daemons.sh`'s own `flock -w 30` to a zero-daemon outcome; and the 31 tracked `.loop-resume-*.log` files that no script creates, no `.gitignore` rule covers, and no reaper deletes.


====================================================================================================
## Agent "Map state-file readers/writers" finished
_completed 2026-08-06T15:28:02.867Z_

## (a) Classification table

Root: **204 dotfiles, 117.4 MB**. Consumer counts exclude `scripts/audit-state-paths.py` (a path *registry* for a proposed `.state/` migration, not a consumer), `scripts/_atomic_json.py` (docstring mentions), and `scripts/briefing-self-audit.py` / `scripts/freshness-watchdog.py` (mtime-only staleness monitors).

### LOAD-BEARING (read by ≥1 script other than its writer)

| File | Size | Writers | Real readers |
|---|---|---|---|
| `.sorry-db` | 2.71 MB | 10: `sorry-scan.sh:795`, `sorry-scan-incremental.sh`, `attempt-log.py:80-84`, `update-sorry.py:32-36`, `reclassify-unblocked.py:38`, `backfill-sorry-from-journals.py:240`, `calibrate-difficulty.py:187,283`, `extract-session-errors.py:42`, `register-axiom-discharged.py`, `instance-sorry-audit.py` | **~130 files** (139 referencing total) |
| `.papers-db` | 4.58 MB | `generate-papers.py` | 4 (`build-search-index.py:155`, `papers-coverage-audit.py:53`, `export-papers-html.py`, `detect-modesty-drift.py`) |
| `.references-db` | 1.99 MB | `scan-references.py` | 12 |
| `.strategy-index.json` | 1.40 MB | `strategy-index.py` | 4 (`knowledge-query.py:65`, `parallel-prove.sh:124`, `push-dashboard.sh:476`, `strategy-card.py`) |
| `.narratives-db` | 946 KB | `generate-narratives.py` | 7 |
| `.axiom-stratification.json` | 158 KB | `axiom-stratification.py` | **26** (6 dashboard paper bundles + `check-doc-freshness.py` ×4 + `build-decl-index.py:283` + …) |
| `.proof-kind-summary.json` | 1.5 KB | `classify-proof-kind.py` | **25** (README AUTO-STATE via `update-doc-state.py`, 6 paper bundles, `emit-honesty-events.sh:39`, `check-doc-freshness.py:160`, `update-claude-context.sh:76`, …) |
| `.priority-ranking.json` | 3.9 KB | ranking step in end-session | 6 (`parallel-prove.sh:47`, `compose-briefing.py:690`, `meta-orchestrator.py:50,109`, `llm-narrative-synthesis.py:795`, `push-dashboard.sh:447`) |
| `.session-number` | 4 B | `end-session.sh` | 20 |
| `.audit-db` | 103 KB | `audit-scan.sh` | 5 |
| `.daemon-registry.json` | 277 B | `daemon-supervisor.py:49`, `start-daemons.sh:27`, `emit-sysmetrics.py:33`, `push-inverter.sh:219` | 3 (`signal-health.py:132`, `freshness-watchdog.py:121`, supervisor) |
| `.session-start-sorry-db` | 2.77 MB | `_session-lib.sh:192-202` | 1 (`generate-auto-journal.py:355`) |
| `.sorry-db.prev-briefing` | 2.77 MB | `compose-briefing.py:2547` | 2 (`calibration-delta.py:97`, `detect-modesty-drift.py:106`) |
| `.temporal-state.json` | 396 B | `temporal-check.sh:22` | 1 (`governance-state.py:35`) |
| `.calibration-delta.json` | 235 B | `calibration-delta.py` | 1 (`compose-briefing.py:1597`) |
| `.directive-audit.json` | 13 KB | `directive-audit.py` | 2 (`end-session.sh:742`, `meta-review.py`) |
| `.emission-compliance.json` | 16 KB | `emission-compliance.py` | 4 |
| `.rigor-suite.json` | 7.8 KB | `rigor-summary.py:257` | 2 (`push-dashboard.sh`, `client-app.js`) |
| `.retrospective.json`, `.effort-summary.json`, `.emission-analytics.json`, `.triage-report.json`, `.file-confidence.json`, `.trust-factors.json`, `.axiom-dependency-matrix.json` | 1.2 MB | one each | **1 each — all `push-dashboard.sh`** (plus `play-retro-rank.py:202` for retrospective, `update-doc-state.py:280` for the matrix) |

**Dashboard-only tier (N=1, reader is `push-dashboard.sh`).** ~1.2 MB of per-session JSON exists solely to be folded into the dashboard payload. Delete the dashboard and these become write-only.

### CACHE (read only by its own writer)

| File | Size | Note |
|---|---|---|
| `.signature-registry` | **3.96 MB** | `signature-registry.py:51` — prev-session snapshot for self-diff. Largest cache in the repo; regenerated every `make integrity`. |
| `.audit-cache.json` | 69 KB | `next-target.py:50,98` — 10-minute TTL |
| `.kernel-sorry-db` | 2.4 KB | `generate-guards.py:137` mtime-keyed cache; *also* read by `axiom-contagion.py:373` + `detect-kernel-trust-extension.py` → borderline load-bearing |
| `.proof-kind-history.jsonl` | 42 KB | `push-dashboard.sh:780-794` read-append-write; tail-60 shipped to dashboard sparkline |
| `.trust-factors.prev.json` | 468 KB | `trust-factor.py` self-diff |
| `.universe-eig-cache.json` | 183 KB | (gitignored) |

### WRITE-ONLY (written, never read back by any code)

| File | Size | Evidence |
|---|---|---|
| **`.governance-state.json`** | 1.9 KB | `governance-state.py:33,384-385` is the **only** file that names it. `compose-briefing.py:654` does `run_helper("governance-state.py")` — it re-runs the script and captures **stdout**, never opens the JSON. Both `governance-state.py:15` and `dashboard/src/html/glossary.js:1741-1742` assert "consumed by the briefing composer" / "the briefing composer reads it back". **Both statements are false.** |
| `.sorry-db.bak` | 2.65 MB | `sorry-scan.sh:795` writes it; `:145` only *prints* "restore from .bak" to a human. No programmatic read. |
| `.empirical-slack-report.json` | 527 KB | only reader `rigor-summary.py:66` |
| `.orphan-premise-report.json` | 122 KB | only reader `rigor-summary.py:81` |
| `.conjunct-independence-report.json` | 175 KB | only reader `rigor-summary.py:78` |
| `.phantom-enforcement-report.json` | 29 KB | only reader `rigor-summary.py:84` |
| `.measurement-hygiene-report.json` | 38 KB | only reader `rigor-summary.py:63` |
| `.dimensional-consistency-report.json` | 70 KB | only reader `rigor-summary.py:60` |
| `.unfalsifiable-prediction-report.json` | 34 KB | only reader `rigor-summary.py:69` |
| `.construction-tautology-report.json` | **273 KB** | only reader `rigor-summary.py:72` |
| `.kernel-trust-report.json` | 174 KB | only reader `rigor-summary.py:75` |
| `.heartbeat-signals.json` | **226 KB** | only reader `meta-orchestrator.py:86` |

**The rigor-report tier is write-only *in practice*.** `grep -rn "rigor-summary" scripts/*.sh Makefile scripts/*.py` returns **zero callers** — `rigor-summary.py` is manual-only. So all nine detector reports (1.44 MB) are produced and never consumed unless a human types the command. `.construction-tautology-report.json` is the worst case: it's inside `INTEGRITY_CHECKS` (Makefile:347, `construction-tautology-gate`) so it regenerates 273 KB every integrity run for nobody.

Same for `.heartbeat-signals.json`: regenerated on every `emit-heartbeat.sh:262` (re-parsing 2 MB of `heartbeats.md`), and `meta-orchestrator.py` has no caller in `scripts/` or the `Makefile` either — only doc prose references it.

### GARBAGE (no producer in the repo, no consumer, no rotation)

| Group | Files | Size |
|---|---|---|
| `.build-{764b,765,766,767,769,770}.log` | 6 | **86.0 MB** |
| `.loop-cycle-*.log` / `.loop-resume-*.log` / `.loop-start-765.log` | 38 | 377 KB |
| `.end-764.log`, `.deploy-{764b,771,run}.log`, `.push-heal-{767,771}.log`, `.session-run.log`, `.supersession-run.log`, `.regen-data.log`, `.sync-nature.log*`, `.contagion-report.txt` | 13 | 40 KB |
| `.file-confidence.json.prev`, `.file-confidence.json.prev-full-rerate` | 2 | **654 KB — zero references anywhere in the repo** |
| Abandoned state (`.play-retro.json` Apr 22, `.exposition-channel.json` Jul 26, `.wheeler-research.json` Jun 2, `.papers-render-audit.json` May 23, `.enrich-suspect-verify.json`, `.enrich-untitled-audit.json`, `.modesty-audit-report.json`, `.scope-creep.json`, `.axiom-impact.json`, `.mathlib-contributions.json`, `.proof-claims.json`, `.plg-confidence.json`, `.hypothesis-ingested-ids`, `.reports-generated-ids`, `.session-loop-state.json.test-backup`, `.campaign-12h-start{,-human}`, `.session-circle.svg`, `.session-heatmap.svg`) | ~19 | ~530 KB |

I grepped `scripts/ Makefile .claude/` for `\.build-\$`, `\.loop-cycle-\$`, `\.loop-resume-\$`, `\.deploy-\$`, `\.push-heal-\$`, `\.end-\$` and every literal basename: **zero hits**. These were created by ad-hoc shell redirection during sessions and then `git add`-ed. `archive-stale.sh` is a manual one-file-at-a-time mover; `rotate-activity-log.sh` only handles `JOURNAL/activity.log`; `rotate-crash-log.py` only handles `.composer-crash.log`. Nothing touches these.

Rotation coverage gap: `rotate-crash-log.py` is wired at `Makefile:197-198` (`crash-log-rotate`) but **no session script calls that target** — `.composer-crash.jsonl` does not exist on disk, and `.composer-crash.log` is 55 KB of unrotated append from `start-session.sh:883`.

**Counts: 27 load-bearing · 6 cache · 12 write-only · ~78 garbage.**

---

## (b) `.proposals.json` ↔ `.sorry-db`: confirmed, they never talk

**Denied — there is no wiring, in either direction.**

Evidence:

- `scripts/proposal-queue.py` — full 280-line file read. Path constants at `:36` (`QUEUE_PATH = ROOT / ".proposals.json"`). The **entire** approval path is `_resolve()` at `:168-184`:
  ```
  p["status"] = new_status;  p["resolved_at"] = _iso(now)
  p["resolution_note"] = (note or "").strip() or None
  _save(data)
  ```
  It mutates three string fields and writes one file. `grep -n "sorry" scripts/proposal-queue.py` → **zero hits**. No subprocess call, no import, no second path.
- `scripts/attempt-log.py` — path constants `:45-46`; the blocker/attempt write is the flock'd block at `:275-306` (`sorry['attempt_history'].append(attempt)` … `save_db(db)`). `grep -n "proposal" scripts/attempt-log.py` → **zero hits**.
- `scripts/sorry-scan.sh`, `scripts/update-sorry.py`, `scripts/reclassify-unblocked.py` — all three: zero occurrences of `proposal`.
- Only 5 files name both: `governance-state.py`, `meta-review.py`, `compose-briefing.py`, `llm-narrative-synthesis.py`, `process-experiment.py`. All five are **read-only aggregators** — they load both into a briefing/report and write back to neither.

**Live drift instance.** `.sorry-db` holds `theorem horizontalLift_exists_unconditional`: `status=open`, `blocked_by=['principal_bundle']`, 29 attempt-history entries, `last_attempt=2026-08-02`. Two proposals resolved *after* that attempt directly repair its blocker framing:

- `prop-2026-08-04-004` (approved `2026-08-04T13:32:10Z`): *"option (B) — KEEP both axioms, **re-document them as STATEMENT-blocked rather than Mathlib-blocked**… plus **any registry/report surface that repeats the Mathlib-debt framing**."*
- `prop-2026-08-04-006` (approved `2026-08-04T15:13:48Z`): *"add a nondegeneracy hypothesis to `horizontalLift_ode_existence` and repair its live consumer."*

Proposal 004 explicitly commits to updating "any registry/report surface" — `.sorry-db` **is** that surface — and nothing exists to do it. Same shape for `prop-2026-07-23-002`, whose 700-word resolution note documents a deletion executed in s771 that the `.sorry-db` records for `BerryKeatingOperator` were never told about.

Only the *sorry-name* half of the problem is handled: `reclassify-unblocked.py` (`end-session.sh:353`, `start-session.sh:531`, `Makefile:632`) strips `blocked_by` entries that name a now-`done` sorry. It cannot touch category-label blockers (`principal_bundle`, `wightman`, `os_axioms`) or free-text `last_attempt_notes` / `description` / `known_elaborator_errors` — which is exactly where proposal-repaired framing lives.

### Proposed wiring

**Two changes, both small, both at existing hook points.**

**1. Capture the link at approval time — `scripts/proposal-queue.py`.**

Add `--target` (repeatable) to `p_approve`/`p_reject`/`p_withdraw` (`:254-267`) and thread it through `_resolve()` (`:168`). Persist alongside the existing three fields:

```
p["affected_sorrys"] = list(targets)          # decl names or blocker labels
p["invalidates_attempts_before"] = _iso(now)  # = resolved_at
```

Then, still inside `_resolve()` and only when `new_status == "approved"` and targets are non-empty, take `.sorry-db.lock` (same flock idiom as `attempt-log.py:275`) and stamp each matching record — reusing `attempt-log.py`'s `find_sorry()` so name resolution stays identical:

```
sorry.setdefault('governance_notes', []).append({
    'proposal_id': pid, 'resolved_at': ..., 'status': 'approved',
    'note': p['resolution_note'],
    'stale_before': &lt;max attempt index at stamp time&gt;,
})
```

That single append makes every downstream `.sorry-db` consumer (briefing dead-ends block, `attempt-log.py --suggest`, `meta-orchestrator.py` agent prompts) able to say *"attempts 1–29 predate prop-2026-08-04-006; the blocker description below is stale."*

**2. Backstop sweep — `scripts/reclassify-unblocked.py`, called from the existing `end-session.sh:353` site.**

`reclassify()` already walks every sorry with a `blocked_by` list. Extend it: load `.proposals.json`, build `{blocker_label_or_decl_name → [approved proposals resolved after that sorry's last_attempt]}`, and for each match append the same `governance_notes` record plus a `blocker_review_due: true` flag. Emit it in `--summary` as *"N sorrys have blockers superseded by approved proposals"*. This catches targets nobody remembered to pass `--target` for, and needs no new invocation — the call site, the flock, and the `save_db()` are all already there.

**Why `end-session.sh:353` and not `:763`.** Line 763 (`proposal-queue.py expire`) fires *after* the learning loop and after `.sorry-db` has been rewritten; line 353 runs inside the learning loop, before `strategy-index.py --rebuild` and before the briefing snapshot at `compose-briefing.py:2547`, so annotations land in the same session's briefing rather than one session late.

---

## (c) Drift-pairs

1. **`.proposals.json` ↔ `.sorry-db`** — above. Two writers, zero reconciliation.
2. **`.rigor-suite.json` ↔ its 9 source reports.** `.rigor-suite.json` is stamped Aug 5 15:08; `.empirical-slack-report.json`, `.conjunct-independence-report.json`, `.orphan-premise-report.json`, `.phantom-enforcement-report.json`, `.dimensional-consistency-report.json`, `.measurement-hygiene-report.json`, `.unfalsifiable-prediction-report.json` are all **Jul 29** (`make rigor` is *not* in `INTEGRITY_CHECKS`, Makefile:347). `.construction-tautology-report.json` is Aug 6 and `.kernel-trust-report.json` is Aug 2 (those two *are* gated). So the dashboard renders one Aug-5-stamped aggregate mixing 8-day-old, 4-day-old and same-day detector output, with no per-row age.
3. **`.proof-kind-summary.json` ↔ `.sorry-db.stats`.** Values agree today (headline 684 both ways) but cadence differs: `.sorry-db` was rewritten Aug 6 09:19 by the scan daemon, `.proof-kind-summary.json` last at Aug 5 17:21 by end-session. Every mid-session scan opens a drift window, and README's `AUTO-STATE:counts:headline` marker (README.md:177) is populated from the *summary*, so the README headline can lag the DB by a full session.
4. **`.session-number` (797) ↔ `.temporal-state.json.session_number` (797) ↔ `.governance-state.json.temporal.session_number` (797) ↔ JOURNAL.** Consistent right now, but three files, three writers, three timestamps 43 s apart at close. `governance-state.py:112` itself warns `.temporal-state.json` "is a cache regenerated only at session-open and can [be stale]". `JOURNAL/` has 1553 entries against session 797 — no derivable relation, so no cross-check is possible.
5. **`.daemon-registry.json` ↔ pid files — real duplication.** `.inverter.pid` and `.push-inverter.pid` **both contain 653737** (one `push-inverter.sh --loop 60` process, two files). `.sysmetrics.lock` and `.sysmetrics.pid` **both contain 460540** — the "lock" is a second pid file. Registry keys the same process as `inverter`. Three names for two daemons, four sidecar files.
6. **`.file-confidence.json` × 4 copies, 1.19 MB.** `.file-confidence.prev-briefing.json` is **byte-identical** to `.file-confidence.json`; `.prev` and `.prev-full-rerate` (654 KB) have **zero references in the entire repo**. All four frozen at May 26.
7. **`.proof-kind-summary.json` ↔ `.prev.json`** — byte-identical (correct at rest: `emit-honesty-events.sh:131` copies after diffing at `:39,58`) but both tracked and both in `git status`, so 3 KB of duplicate churn per commit.

---

## (d) Tracked-vs-ignored anomalies

- **219 tracked dotfiles**, of which ~145 are root-level state. `git status` shows **47 modified tracked files = 12.47 MB rewritten per session**. Top offenders: `.signature-registry` 3.96 MB, `.sorry-db` 2.77 MB, `.sorry-db.prev-briefing` 2.77 MB, `JOURNAL/activity.log` 1.31 MB, `.trust-factors.json` + `.prev` 0.94 MB, `.construction-tautology-report.json` 273 KB, `.heartbeat-signals.json` 226 KB.
- **Intent is partial, not total.** `_session-lib.sh:56-62` names exactly **11** files as deliberate DB commits (`.sorry-db .audit-db .contagion-db .signature-registry .proof-metrics-db .strategy-index.json .emit-stats-done .emission-compliance.json .emission-analytics.json .retrospective.json .daemon-registry.json`), mirrored as the keep-list at `end-session.sh:1547`. The **other ~36** modified state files are swept in purely by `_session-lib.sh:53` (`git diff --name-only | xargs git add`) because they happen to be tracked. That is commit noise, not design — nothing in the codebase asserts they should be versioned.
- **`.narratives-db` is both gitignored and tracked.** `.gitignore:18` lists it; it is also in `git ls-files`. The ignore rule is inert (946 KB committed anyway). Same class of stale rule as `.gitignore:50` (`.claude/`) against 22 tracked `.claude/**` paths.
- **86 MB of build logs are in git.** `.build-{764b,765,766,767,769,770}.log` (~15.1 MB each) are tracked with no producer, no consumer, and no ignore rule. `.git` is **571 MB**; 44 tracked `*.log` files total **147.2 MB** of working-tree bytes.
- **Loop logs are half-tracked.** `.loop-resume-771` … `-780b` and all `.loop-cycle-*` are committed; `.loop-resume-781` … `-796` (15 files) are untracked and unignored, so they sit in `git status` as permanent `??` noise. Same filename family, two different fates.
- **`.gitignore` gets it right for the analogous cases** and shows the intended policy: `.decl-index.json` (line 163-164, *"regenerated on every deploy, so committing it is 400 KB of churn per session"*), `.universe-eig-cache.json`, `.audit-cache.json`, `.session-start-sorry-db`, `.session-briefing*.md`, `.file-confidence.json.prev*`. The same reasoning applies verbatim to `.signature-registry`, `.trust-factors*.json`, `.heartbeat-signals.json` and the nine rigor reports — none are ignored.

---

## (e) Disk waste and top-5 write-only by regeneration cost

**Reclaimable: ~92 MB of 117.4 MB (78%), plus a disproportionate share of the 571 MB `.git`.**

| Bucket | MB |
|---|---|
| `.build-*.log` × 6 (tracked, no producer/consumer/rotation) | **86.0** |
| `.sorry-db.bak` (write-only) | 2.65 |
| Stale write-only rigor reports × 7 | 0.95 |
| `.file-confidence.json.prev` + `.prev-full-rerate` (0 references) | 0.64 |
| Abandoned state JSONs (Apr–Jul, no live writer) | ~0.53 |
| `.loop-cycle/.loop-resume/.loop-start` × 38 | 0.37 |
| `.file-confidence.prev-briefing.json` (byte-identical dup) | 0.28 |
| One-off `.deploy/.push-heal/.end/.session-run/.sync-nature` logs × 13 | 0.04 |
| **Total** | **~91.5** |

Not counted as waste but worth flagging: **11.1 MB in four near-identical `.sorry-db` copies** (`.sorry-db` 2.77 + `.bak` 2.77 + `.session-start-sorry-db` 2.77 + `.prev-briefing` 2.77). Three are legitimate snapshots; only `.bak` is dead.

### Top 5 write-only by regeneration cost

1. **`.signature-registry` — 3.96 MB, every `make integrity`.** Full declaration-signature scan of the Lean tree. Self-cache only (`signature-registry.py:51`, prev-session diff). Tracked → 3.96 MB of new blob in git per session.
2. **`.sorry-db.bak` — 2.65 MB, every `sorry-scan.sh` run** (multiple times per session). Pure disaster-recovery copy; `sorry-scan.sh:145` only prints a human-facing "restore from .bak" string. Never read by code.
3. **`.construction-tautology-report.json` — 273 KB, every `make integrity`** (`construction-tautology-gate` ∈ `INTEGRITY_CHECKS`, Makefile:347). Whole-corpus detector pass. Sole reader `rigor-summary.py:72`, which **has no caller**.
4. **`.heartbeat-signals.json` — 226 KB, every `emit-heartbeat.sh:262`.** Re-parses 2.03 MB of `heartbeats.md` each time. Sole reader `meta-orchestrator.py:86`, which also **has no caller** in `scripts/` or the `Makefile`.
5. **`.empirical-slack-report.json` — 527 KB (largest single write-only file), on `make rigor`.** Sole reader `rigor-summary.py:66` — uncalled. Last written Jul 29, so it is simultaneously the most expensive report to produce and the most stale.

Honourable mention: **`.governance-state.json`** — tiny (1.9 KB) but the cleanest write-only case in the repo, and the only one where two separate places in the codebase (`governance-state.py:15`, `glossary.js:1741-1742`) explicitly document a consumer that does not exist.


====================================================================================================
## Agent "Audit Analysis/UnboundedOperator" finished
_completed 2026-08-06T15:30:15.420Z_

# Executive summary — audit of `PhysProof/Analysis/UnboundedOperator/`

**Full report:** `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-unbounded-operator.md`

**Subtree stats:** 41 files, 38,977 LOC. **Zero live `sorry` tokens** (every grep hit is prose or an `assert_no_sorry` guard). **9 declared axioms**: 5 private in SpectralTheorem.lean, 2 in PVMIntegration.lean, 1 each in StonesTheorem.lean and AnalyticVector.lean — all with citation-bearing docstrings and named retirement paths. The seven largest files were read end-to-end; the rest at declaration+proof depth. Verdicts: 38 sound, 2 suspect (PVMIntegration — carries a refutable axiom; SpectralTheorem — axiom-backed but every defect self-recorded in-file), 1 known-defective-by-design (the all-sets `ProjectionValuedMeasure` structure, s733 finding, repair in `BorelPVM.lean`).

## TOP 5

**1. `weighted_stepFun_L2_convergence` (PVMIntegration.lean:1898) is FALSE, not Mathlib-debt.** The in-file lemma `weighted_stepFun_sum_eq_norm_sq_diff` (:1780) proves the axiom equivalent to: for every all-sets PVM, bounded measurable f, and window vector y, the left-endpoint dyadic sums `(stepApprox E f k) y` are Cauchy. Refutation inside the project's own definitions: take H = ℂ, the rank-one PVM `proj S = if t₀ ∈ S then id else 0` at t₀ = the base-2 Liouville number Σ2^(−k!) (transcendental in Mathlib; binary digits 1 exactly at k!), N=1, y=1, and f = the indicator of {d_(k!) : k odd} where d_j = ⌊t₀2^j⌋/2^j. The Dirac weight collapses the axiom's weighted sum to `‖f(d_m) − f(d_n)‖²`, which equals 1 along n = k!, m = (k+1)! for every k — contradicting the axiom at ε = ½. Root cause: left-endpoint sampling is a Riemann calculus; the cited Reed–Simon VII.2 is about the Borel calculus. Blast radius: the whole measurable-grade chain (`stepApprox_convergence` → measurable `integralBounded` → `integralUnbounded` → `borelFunctionalCalculus` → the legacy `spectral_theorem` surface; 10 files reference it). The axiom-free continuous/clamp chain (certified in PVMIntegrationAxiomAudit.lean) is unaffected. Docs misclassify it as "top retirement candidate (upstream PR), Medium difficulty" — `docs/PILLAR-COMPLETION-CRITERIA.md:76,160`, `docs/YANG-MILLS-CONSTRUCTION.md:100`, `docs/STRATEGY.md` pillar ledger. Disposition: record FALSE-AS-STATED (s342 idiom), formalize the refutation as a positive control (~200–400 LOC), retire consumers onto the clamp/Borel routes already built.

**2. `HasMassGap` is typed over the all-sets PVM grade and is therefore (under CH) unsatisfiable at the actual Yang-Mills Hamiltonian** (ClampedIntegral.lean:766–792). The s733 Banach–Kuratowski obstruction — recorded in `spectral_theorem_axiom`'s docstring — forbids all-sets PVMs for operators with continuous spectral components, and the physical YM Hamiltonian has continuous spectrum above the gap. The s719 diagonal witness works only because atomic PVMs extend to all sets. Nobody has stated this consequence for the Clay-target predicate itself. Migrating `SpectralMeasure`/`HasMassGap`/`JointSpectralMeasure` to `BorelPVM` grade is mechanical for the predicate (its conjuncts only use Borel sets) and is a prerequisite for every continuum milestone.

**3. Real quality is exceptional where claimed, precisely labeled where not.** Fully classical, genuinely proved, axiom-clean: **Hille–Yosida and Lumer–Phillips as complete iff-statements** (contraction case; HilleYosida.lean:2735, 2770 — a flagship result), **σ(M_φ) = essRange φ** for the maximal multiplication operator (UnboundedMultiplicationSpectrum.lean, σ-finite, both inclusions), position/momentum full spectral pictures (kernel-clean per `#print axioms`), **Stone's reverse direction** (StonesTheorem.lean:1954 — genuine Bochner-integral surjectivity of A±i), spectrum reality/decomposition/Neumann-series openness, the PVM measure/polarization/complex-measure layer, the axiom-free clamp calculus, and the diagonal model through the first constructed `HasMassGap` witness. Honestly axiom-backed or conditional-form: general spectral theorem, Stone forward + bijection, Nelson (whose 7294-line scaffold types its one open hypothesis exactly — radius-bounded density, explicitly distinguished from plain dense analytic vectors).

**4. Two further axioms are "junk-entangled":** `integralBounded_indicatorBdd_tendsto_axiom` (PVMIntegration.lean:4371) and `tendsto_product_tfc_axiom` (SpectralTheorem.lean:2935) assert `Tendsto` of sequences built from `limUnder` of possibly-divergent approximations — i.e., they constrain `Classical.epsilon` junk values, so they are neither provable nor refutable, and their textbook citations describe a different (Borel) calculus. Recommend naming this failure class in the axiom-discharge protocol; the existing scanners cannot see it, exactly like conditional-form before s247.

**5. The Stone bridge is one DCT lemma away on this subtree's side.** Already proved: `spectralUnitaryGroup` group law + strong continuity, `stones_theorem_reverse`, the antiunitary layer (`conjPVM_fixed_iff_commutes`, `commutes_integralBounded_of_fixed`), the diagonal CPT instance. The only unproved analytic content behind the `h_stone_quot_conv` conditional forms (StonesTheorem.lean:1381,1587) is dominated convergence of `(e^{iλt}−1)/(it) → λ` in L²(μ_x) on the second-moment domain — ~300–500 LOC, zero new axioms. Landing it makes `U(a) = e^{iaP}` genuine end-to-end and gives `prop-2026-06-15-002` a fully-proved right-hand side.

**Most surprising finding:** the project already possessed the counterexample germ. `DiagonalFunctionalCalculus.lean:28–39` (s718) exhibits an irrational-atom PVM where the measurable-grade *tie* fails — but only concluded "the tie is FALSE," leaving the convergence axiom classified true. Moving that indicator from the limit point onto an alternating subset of its own dyadic approach path refutes the axiom outright. The gap between "we documented a counterexample to the tie" and "the same instrument refutes our load-bearing axiom" survived ~80 sessions of otherwise exemplary honesty tooling — because the detectors audit proof bodies and sorry counts, and no protocol re-runs the Statement Verification Protocol against *existing axioms* when a nearby counterexample lands.

Minor items: stale `@dashboard` metadata (SpectralMeasure.lean:10 and PVMIntegration.lean:10 describe long-retired sorrys; `integrity: 100, findings: 0` on the two axiom-carrying files); `stones_theorem` (:2069) is a pure hypothesis-repackage already counted conditional-form, deletable in favor of the Path-β surface; step-approximation machinery is deliberately duplicated with `Analysis/SpectralTheory/BoundedBorelIntegration.lean` (additive-parallel Stage-0) — after item 1's disposition the legacy sampling copy should shrink, not grow.


====================================================================================================
## Agent "Audit Physics rest + Wheeler" finished
_completed 2026-08-06T15:31:02.977Z_

Audit complete. Full report at `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-physics-rest.md`.

# Executive summary — Physics/ (minus QFT/) + Wheeler/

**Scope:** 48 files, 22,896 LOC, every file read end-to-end. Quantum/ 15 files (incl. HarmonicOscillator 3,039, HilbertSpaceQM 1,314), Classical/ 5, CondensedMatter/ 6, Cosmology/CyclicUniverse/ 8, GUT/ 7, Wheeler/ 8.

**Subtree-wide verified facts:** ZERO live `sorry` tokens (comment-stripped scan), zero `trivial`/`True` closers, zero live `native_decide` (the one historical use, GeorgiGlashow `tenRep_dim`, was converted to kernel `decide` in s787 and is `assert_pure_kernel`-guarded). 16 axiom declarations, all in the documented opaque-Prop/build-queue or Spin(10)-axiomatization idioms (WheelerDeWitt 3, Jacobson 1, Spin10Model 7, PatiSalam 1, SymmetryBreaking 2, AnomalyCancellation 1). Overall quality is high: the Bell cluster (exact `‖C‖ = 2√2`, `‖M‖ = 4` operator norms with `#print axioms` audits), CyclicUniverse (verified sorry-free/axiom-free, both directions of the commensurability dichotomy), Classical/ (real Fenchel–Moreau, du Bois-Reymond via bump functions, Bianchi identities), and CondensedMatter (hand-built finite-dim PVM, exact CODATA metrology-triangle tripwires) are genuine mathematics with exemplary witness-depth disclosures. The dominant defect class is **docstring drift claiming work is LESS finished than it is** — five instances of headers still listing sorrys/open problems that later sessions closed.

**TOP 5:**

1. **Junk-witness existential, undisclosed** — `GeorgiGlashow.lean:632` `proton_decay_dimension6_operator : ∃ (d : ℕ), d = 6 ∧ d &gt; 4 := ⟨6, rfl, by norm_num⟩`. The only statement-strength defect found: all physics ("proton decay is a consequence of SU(5)") lives in the name; witness is the literal 6. Every sibling bookkeeping theorem in GUT/ carries an s647-style disclosure; this one has none and counts as a done theorem. Demote to `example` (BandGap precedent) or disclose.

2. **The Mandelstam–Tamm quantum speed limit is FINISHED and its tracking module doesn't know** — `MandelstamTammConstant.lean:66-68` declares steps (iv) `P(t) ≥ cos²(ΔE·t)` and (v) `τ·ΔE ≥ π/2` "remain open — multi-session new mathematics," but both are proved sorry-free/axiom-clean in `HilbertSpaceQM.lean:1240` (`survivalProbability_ge_cosSq`) and `:1263` (`orthogonalization_time_bound`), via a hand-rolled nonlinear Grönwall at revival points plus Dini-slope fencing. Same shape as the s796 stale-blocker finding. `Validation/QuantumSpeedLimitTest` likely has a ready ASSERTED→DERIVED upgrade (variance form; ML mean-energy form legitimately stays axiom-held).

3. **HarmonicOscillator: excellent, unfinished-looking, unguarded, orphaned** — header lines 44–79 list three "Remaining sorry" lemmas ALL now proved; guard comments at 3016–3022 ("still has sorry") are false, leaving crown jewels `coherentState_eigenstate` and `hermiteFunction_orthonormal` with NO `assert_no_sorry` guards; `HO_Hilbert` (line 216) is dead code; no module in the repo imports the file. The analysis itself (genuine integration-by-parts orthonormality, Agmon bound via FTC+Hölder, coherent-state eigenvalue with justified term-by-term differentiation) is among the best in the subtree.

4. **Jacobson's name promises thermodynamics the Lean never sees** — `JacobsonDerivation.lean:586,618`: `ClausiusOnAllHorizons` is *defined as* the null-restricted Einstein equation (`ricci.eval k = 8πG·T.eval k` on null k); Clausius/Unruh/Bekenstein/Raychaudhuri exist only in prose. The genuinely hard part (`null_determines_tensor`, ~250-line Pythagorean-null-vector proof) is real. PLAIN gloss admits the gap; the theorem-level docstring/name do not. Add a FORMALIZATION GAP note or rename.

5. **Missed cross-link with the highest insight-per-line** — `CommensurabilityOrigin.lean` characterizes commensurable spectra as harmonic-oscillator subsets (`commensurable_iff_hoSubset`); `HarmonicOscillator.lean` proves the spectrum n+1/2. Instantiating `Commensurable` at the truncated oscillator spectrum (ω = 1/2) and applying `psi_periodic` derives exact wave-packet revival — a cheap new physical theorem connecting the cyclic-universe paper's central abstraction to the repo's most-developed quantum system, giving each module its missing consumer.

**Other notable findings:** `HilbertSpaceQM.lean:42` lists phantom decl `bornProbability` in "Main definitions" (doesn't exist); `SchrodingerEquation.lean:44-49` claims two theorems "are sorry-filled" (zero sorrys; one is proved-from-hypotheses, one is the s197 self-flagged conditional-form `hydrogen_hamiltonian_selfadjoint`); `CrystalLattice.lean:241-246` docstring still says "(open target)… this typed sorry tracks the gap" atop a theorem proved s649; `BlochTheory.lean:10` dashboard claims "1 sorry" (none); `WheelerDeWittEquation` (WheelerDeWitt.lean:145) is consumed by nothing and never instantiated; CyclicUniverse `Coarsegraining` admits non-projector instances (documented; positivity honestly hypothesized); BB-capstone conjunct (iv) is premise-independent. Wheeler/ is uniformly sound — the Catalogue's 17/9/11/11 honest-count tally is machine-checked by kernel `decide`. GUT/ splits into genuine group theory (Z₆ kernel via explicit `MulEquiv`, SM→SU(5)/PS embeddings, VEV stabilizer, kernel-checked SM-never-unifies vs MSSM-0.5%-band theorems in CouplingUnification) versus disclosed dimension-bookkeeping and recorded literature values (Spin10 `10+5+1=16` named theorems, anomaly coefficients) — weakest witness grade in the subtree but honestly labeled.

**Most surprising single finding:** the repo proved a complete quantum speed limit — mathematics its own dedicated tracking module still describes as open multi-session research — while simultaneously the 3,039-line harmonic oscillator advertises sorrys it no longer has. In this subtree, docstring drift consistently runs in the self-deprecating direction: the code is *better* than its prose claims, the exact inverse of the failure the honesty framework was built to catch, and invisible to all four detectors because they read proof bodies, not status prose. A header-vs-reality linter (report INNOVATE 4) would tripwire the whole class.

Report: `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-physics-rest.md`


====================================================================================================
## Agent "Audit Foundations info/computation" finished
_completed 2026-08-06T15:31:29.911Z_

**AUDIT COMPLETE — Foundations/{InformationTheory, InformationThermodynamics, ProofEconomy, ComputableAnalysis, ItFromBit}**

Full report: `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-foundations-infocomp.md`

**Subtree stats.** 35 files, 29,822 LOC, all read. Sorry tokens: 2, both `permanent-by-design` symbolic markers in `GaiaSimulation.lean` (:798, :820) with in-file CANDOR notes admitting the literal Props are trivially provable — published admissions, correctly handled. Declared axioms: 6 (Weyl eigenvalue-continuity; 3 private spectral in FiniteDimSpectral; ReLU-discriminatory; multivariate-Cybenko). ~28 disclosed `native_decide` sites, all confined to the bitmap-detector cone of ItFromBit; the `it_from_bit` capstone chain is pure-kernel and locked by `assert_pure_kernel` guards — the 0-sorry/0-axiom claim **verifies**.

**TOP 5:**

1. **Two false-as-stated axioms in ComputableAnalysis.** `relu_discriminatory_axiom` (`CybenkoLemma1.lean:195`) quantifies over all finite signed measures on ℝⁿ with no compactness/integrability hypothesis — Cybenko's Lemma 1 needs compact K. Via Lean's junk-value convention (non-integrable Bochner integral = 0), a nonzero signed measure with symmetric heavy tails (μ⁺ atoms at ±4^k even k, μ⁻ at odd k, masses equalized) satisfies the hypothesis vacuously; the axiom's negation is provable in principle → latent inconsistency. `countEigsBelow_eq_spectrum_count` (`FiniteDimSpectral.lean:572`, private) is kernel-refutable at H = diag(0,1), t = 0: minors (1,0,0) give sign-change count 0, true count 1 — the Sturm count needs nonvanishing minors. Mercy: both are **consumed by nothing** (MathLibDebt registry entries only). Fix = two hypotheses.

2. **The s348 UAT rewiring inverted axiom strength and orphaned 3,000 LOC.** `NeuralApproximation.lean:654` replaced the s345 polynomial-targets residual axiom with `multivariate_continuous_to_shallow_relu_uat_axiom` — arbitrary continuous targets, i.e. the full-strength Cybenko UAT, equivalent to the original s250 axiom — while the docstring calls it "smaller." Consequently `coordPolynomialFunction_uniform_relu_approximable` (:715) ignores its polynomial hypothesis (own comment: "_hg … is unused"), and the genuinely proved Phase A–E Yarotsky program (tooth algebra, Prop-2 error bound, sorry-free shallow squaring MLP at s392, polarisation multiplication, value-level polynomial approximator) is **not load-bearing** for any headline theorem. Stale comments remain: `:5702` "invokes the multivariate Cybenko UAT via `sorry`" (no sorry exists), `:5683` "— OPEN." on a closed theorem. Also `:5941` `neural_extends_bf_gap_detector` approximates a placeholder zero function with a zero network — vacuous under a headline name.

3. **"Turing Completeness" proves byte-bounded halting-simulation.** `TuringComplete.lean:4383` `brainfuck_simulates_register_machine_from_zero` concludes only `∃ n bfFinal, BFMultiStep n (compile rm, initial) ([], bfFinal)` — final state unconstrained; the strong per-step encoding invariant (genuinely proved in `singleStepSimulation`, `mkBFState s → mkBFState s'`) is discarded by the halt lemma. The `rmTraceSmall` hypothesis restricts to register traces &lt; 256, so the banner "universal model of computation" / NARRATIVE "faithfully reproduced" outruns the theorem. Bonus defect: junk auto-filled citations (`:108-133` — MLIR TPU paper as "Standard compiler correctness", ASTM DOI as "Standard BF tape preservation argument"); same pattern in Brainfuck.lean and GapCorrectness.lean.

4. **InformationThermodynamics numerology debt.** `MargolusLevitin.lean` header promises `margolus_levitin_dimensionless_form` — **no such theorem exists**; what stands in are `:243` (`piHbarHalfJouleSeconds &gt; 1e-34`) and `:268` (two decimal truncations multiply into [0.998, 1.002]), while the dashboard claims both inequalities. `UltimateLaptop.lean:363` `lloyd_coefficient_in_tetrahedron` proves only a publication-year disjunction. `ThermoTriangle.lean:181` `Triangle` is a lawless 3-tuple of Measurements — faces 2–4 put the MT coefficient in the `szilard_side` field. `SolarComputeSubstrate.lean`'s "derived" ceilings are pinned literals with no kernel arithmetic from L☉/k_B/T. Counterpoint: `GaiaSimulation.lean`'s V4 erratum discipline (typed stock/flow budgets, exhibited flip points, withdrawn belt claim, omnibus all-cell verdicts) is the best honesty engineering in the subtree.

5. **The verified-strong core is real.** `ItFromBit.lean` `it_from_bit`: exactly as claimed — pure-kernel closure `[propext, Classical.choice, Quot.sound]`, resting on `gapDetectorUnary_correct` (`GapCorrectness.lean:339`), a genuine universally-quantified fuel-parametric theorem over ALL spectra (not test cases) — the 102-char chain proves the prose claim for the unary detector (PredictionEquivalence.lean:274 still says "95 chars"; actual 102). `NeuralGapDetection.lean` is the subtree's strongest file: the s344–347 axiom-slice retirement (Rayleigh iInf/iSup continuity, trace decomposition for n=3, Newton–Girard + quadratic formula for n=4, `assert_not_axiom` tripwires) is Mathlib-grade. The InformationTheory Shannon subtree fully verifies its claims: real Jensen bound, real Gibbs with genuine converse, real H ≤ L &lt; H+1 both directions (caveat: "prefix code" is a Kraft length-budget; codeword realizability unformalized). ProofEconomy is sound with one degenerate witness: `ExpositionChannel.lean:314` `misleading_worse_than_flat` uses uniform difficulty where flat IS faithful — a trivial Gibbs instance, not the anti-correlated inversion the narrative describes (the real version is ~10 provable lines away).

**Most surprising finding:** the false-axiom mechanism in `relu_discriminatory_axiom` — Lean's junk-value Bochner integral converts a missing compactness hypothesis into a vacuous-hypothesis refutation via measures whose ramp-integrals diverge in every direction — combined with the fact that both false axioms were declared, registered in MathLibDebt, and then never consumed by any theorem, so no detector ever exercised them. The project's own memory (`axiom_set_consistency_is_unchecked`, s788) predicted exactly this blind spot.

**Top INNOVATE item:** define a `DeepReluMLP` architecture type and the already-proved Phase D/E composites yield a **fully constructive, zero-axiom n-dimensional UAT for deep ReLU networks** — all hard mathematics already exists in NeuralApproximation; only an architecture datatype and bookkeeping are missing. This single move converts the 3,000 orphaned LOC into a headline in-house theorem and shrinks the honest distance to retiring the Cybenko axiom.


====================================================================================================
## Agent "Audit Validation subtree" finished
_completed 2026-08-06T15:31:42.684Z_

**Full report:** `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-validation.md`

# Executive summary — Validation/ audit

**Stats.** 75 files, 39,441 LOC, 7 domains. 231 `@experiment` rows (227 pass / 4 fail), ~1,168 unique theorems, **0 sorrys, 0 axiom declarations, 0 `True`-typed fields, no conditional-form fraud** (falsifiers are legitimate modus tollens). All 75 files opened; every experiment row's numbers inspected; CODATA/PDG literals spot-checked (FundamentalConstantsTest, ParticleZooTest, WBoson, CKM, BBN, EHT, Cassini all verified correct).

**The 4 failing rows — all honest, all kernel-backed.** (1–2) `MutationTest.lean:31,:44` — deliberate mutants (shifted Z mass, transposed α⁻¹) correctly *rejected*; the file also **discloses two passing mutants** proving its own canonical bands too wide. (3) `DigitalTest.lean:55` — Hogan holographic-noise model excluded 4.6σ by the Holometer; kernel-backed at `:337`. (4) `BBNDeuteriumTest.lean:76` — the cosmological lithium-7 problem, proved as interval disjointness plus direct band-negation (`:433`) with a band-identity lock. None is a failure of the project's claims; a `fail_kind` field should distinguish mutant/excluded-model/open-anomaly.

**ASSERTED vs DERIVED ratio.** 26/68 test files import Physics/Foundations modules; **40/68 files carry ≥1 kernel `*_matches_derived` lock (64 such theorems); ≈35% of the 231 rows (~80) have derivation-grade backing**; the rest are cited literals in hand-picked windows, with per-theorem DERIVED/ASSERTED docstring ledgers. Best derivations: Tsirelson 2√2 + LHV ceiling (Bell/MerminGHZ), 2e/h &amp; h/2e (Josephson), 2πe^(−γ) (BCS), l_P²=hG/2πc³ (DigitalTest), Higgs VEV from G_F, on-shell sin²θ_W from masses, Mercury GR precession from orbital elements, mmRatio closed form, g²(0)∈{2,1,0}, Lloyd ceiling. Highest-value underived nodes: Lamb-shift full QED value, W-mass SM prediction (80.357±0.006 is prose-only), SBBN abundances, glueball/√σ window, χPT quark-mass ratios.

**TOP 5** (details in report):
1. **Fix two confirmed source-drift records + dropped systematics** — `GlueballTest.lean:205` (0++ 1710±50, 2++ 2390±30 are Chen et al. 2006 values cited to Morningstar-Peardon 1999, which reports 1730±50±80 / 2400±25±120; the ±80/±120 systematics are silently dropped, understating the headline mass-gap uncertainty ~2×) and `SpectralTest.lean:210` (hydrogen 1S-2S value 2 466 061 413 187 018(11) Hz and "4.5×10⁻¹⁵" are Matveev 2013, cited as Parthey 2011, which reported …187 035(10)). The only outright false statements found in 39k LOC — both break "every number traceable to its paper."
2. **Scale `EmpiricalDischarge` from 4 files to the corpus** (`EmpiricalDischarge.lean`; used only in Landauer/WBoson/HeisenbergMetrology/Neutrino). It is the one structure that *type-forces* bound-before-datum, refutability, and non-tautology; its own header counts 208 migration candidates. `NeutrinoTest.lean:449`'s N_ν=3 integrality discharge (with slackFactor 13 named "the honest weak point") is the subtree's best theorem.
3. **Refresh muon g-2 against the 2025 White Paper** — `MuonGMinus2Test.lean:162` still presents the 2020 WP SM value; the derived "&gt;5σ" tension is physics-stale (the file concedes the lattice-HVP debate in prose at `:219`). Encode both baselines and prove edition-dependence — turns the corpus's most stale claim into its best moving-consensus exhibit.
4. **Unify one-sided limits + de-duplicate the count** — KATRIN (`NeutrinoTest.lean:153`) and proton lifetime (`GUTTest.lean:148`) encode limits as value±0 (interval = a point at the excluded value) while `GravitonDispersionTest.lean:196` uses the correct midpoint±half convention; and ~10 disclosed, rfl-locked duplicate rows (Bell ×3, EHT ×2, Z mass, α_s, proton, pion, M87 mass, K_J) mean "231 experiments" is ≈220 unique.
5. **Type the provenance ledger** — add `bound_provenance: derived|asserted|definitional` and `band_class: precision|sanity` to the @experiment schema, gated on a named `*_matches_derived` theorem, so the s674 campaign's fraction becomes kernel-checkable and MutationTest's proven wide-band weaknesses (α⁻¹ band 2×10⁵× wider than σ passes a transposition, `MutationTest.lean:216`) are priced on the dashboard.

**Scaffold honesty verdict.** The structure alone does **not** force content — `theoreticalBound : Set ℝ` accepts tautologies, and 2 rows are literally definitionally true (Holometer [-1,1] = its own normalized interval; Bousso saturation [1,1]) — but the *system around it* is unusually honest: 18 `witness_level` flags (10 definitional), a commit-blocking band-widening ratchet (`scripts/check-bound-widening.py`), mutation testing with disclosed misses, cross-file rfl coherence locks, and pervasive honest-negation theorems (COW ratio 8σ below EP, GR = HT's 0.9983 + exactly 17/16σ, deuterium "tension at 1σ, concordance at 2σ" both proved, lloydCeilingDerived proven ∉ its own committed band). Genuine live falsifiers (Hogan, CDF-vs-CMS, lithium-7) coexist with ~15% strawman falsifiers ([500,1000] technicolor bands). Validation is load-bearing: the three Triangle files, Holography/AreaTheorem, and Awareness/Empirical (the A4 capstone leg) import 10+ Validation modules.

**Most surprising finding.** `CognitiveArchitectureTest.lean` uses a Bayesian-posterior normalization theorem to **adjudicate an error inside a published paper**: the discussion text says the winning model's expected probability is 65% while its Figure 3 says 0.620, and only 0.620 sums to one with the other reported posteriors — a checkable fact the paper's reviewers missed and the kernel settles. Runner-up: the validation layer has already *caught and corrected its own data* three times on record (β₀ YAML 0.04647→0.04644 excluded by a derived π-bound band, `ConstructiveQFTTest.lean:209`; Rydberg σ 2400→6400 Hz source error; teleportation 1400→1203 km with an audit note) — the bands genuinely bite.


====================================================================================================
## Agent "Audit Physics/QFT subtree" finished
_completed 2026-08-06T15:32:08.250Z_

**Audit complete: `PhysProof/Physics/QFT/` — 24 files, 27,042 LOC, every file read end-to-end.** Full report: `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-physics-qft.md`

**Subtree stats.** 5 open sorrys (CPTTheorem:1908, RenormalizationGroup:411, LatticeLimit:204, LCQFT:460, Reconstruction:1920 — all honest, all correctly documented). 38 axiom declarations: 17 public (CPT 2, Reconstruction 1, HaagKastler 2, LCQFT 4 placeholders, WickRotation 1, SymmetryRecovery 3, TransferMatrix 1, ThermodynamicLimit 3) + 21 private (FockSpace 5, ScalarField 16). Zero `native_decide`. Verdicts: excellent — PoincareGroup, MinkowskiCausal, CausalStructure, YangMills2D, LatticeLimit; sound — FockSpace, ScalarField's analysis layer, ThermodynamicLimit, TransferMatrix, OsterwalderSchrader, LatticeGaugeTheory, WickRotation's s711 brick; degenerate-definition findings concentrate in WightmanAxioms, HaagKastler, ContinuumLimit; disclosed stubs — EpsteinGlaser, LCQFT. All s795/s796 known items verified exactly at source.

**TOP 5:**

1. **`schwingerDysonCondition` is universally true — undisclosed** (`Axioms/WightmanAxioms.lean:722-759`). The existential `∃ DW₂ coincidence, DW₂ = -I·coincidence ∧ (coincidence = 0 → W₂ = 0)` is closed by junk witness ⟨−I, 1⟩ for every theory and every Euler–Lagrange operator; the in-code comment believes excluding (0,0) suffices. Since this is the ONLY conjunct of `hasClassicalLimit` (line 780) linking the QFT to the classical action, "this theory has Yang–Mills as its classical limit" — half the Clay statement — currently constrains the action alone. Definition-level vacuity below where the four detectors look.

2. **`SplitProperty` is inhabited by every HKTheory — undisclosed** (`Axioms/HaagKastler.lean:1113-1131`). By `embed_compatible` (line 270), `embed O₂ (inclusion a) = embed O₁ a`, so the split bound holds with C = 1 identically. The structure claimed to be "activated by the mass gap" carries zero Buchholz–Wichmann content — s795's gaming-witness class, new instance. Also found there: `HKTheory.spectralCondition` (393) is a literal specialization of `vacuum_invariant` — a redundant field.

3. **The OS "mass-gap transfer" axiom transfers in name only** (`Axioms/Reconstruction.lean:1647,1719`). `OSReconstructionWithMassGapProperty` never mentions the input `os`'s Schwinger functions — it asserts bare existence of *some* gapped nontrivial Wightman theory at Δ. Unprovable-with-junk today only because `freeScalarField_massGap` (ScalarField.lean:1141) is itself conditional-form; the day an unconditional massive free-field gap lands, the flagship OS axiom becomes junk-derivable. Same family: `schwinger_two_point_decay` (`Constructive/WickRotation.lean:301`) concludes `∃ S₂_value, |S₂_value| ≤ C·exp(-Δτ)` — closable with S₂_value = 0, ignoring the gap hypothesis entirely (the genuine version, `schwingerTwoPoint_decay` at 855, sits 550 lines below it).

4. **The lawless-structure family is bigger than s795 knew.** Confirmed: `BlockSpinTransformation.effectiveCoupling` positivity-only (`RenormalizationGroup.lean:155-162`), `uv_stability` missing exactly the rate clause the same file already proves (`couplingRecursion_invSq_growth_linear`:509, `_increment_uniform_bound`:532). New: `RGFlow` (`Constructive/ContinuumLimit.lean:175`) has NO law linking `coupling` to `betaFunction` — the beta function is a free label, so `asymptotic_freedom_SUN` (RG:229) type-carries almost none of its name; and `ContinuumMassGap` (ContinuumLimit:244) is equivalent to `0 &lt; Δ` (constant-witness, disclosed only in its `_unconditional`). The validated repair pattern exists in-subtree: `latticeGapSurvives_2D_SUN_export` (`TransferMatrix.lean:1129`) and `CouplingRecursion` put the law in the structure and the definition in the statement.

5. **The Stone bridge is verifiably one field away** (`CPTTheorem.lean:1862` + `WightmanAxioms.lean:533`). Every s796 claim checks out at source: `spectralMeasureH` is type-tied to `energyMomentumOp 0` since s771; "U(a,1)=e^{iaP}" lives only in the W3 docstring; the entire PVM-fixity→window-stability ladder is proved (s711/s714/s720). Adding `poincareRep_domain` (which independently repairs the unpinned `∃ x'` in `covariance` at WightmanAxioms:618 — W6 currently never relates x' to x, a real weakness) plus one clamp-grade `translations_generated` field collapses the 31-attempt wall to the proved reduction + one more private axiom in ScalarField's existing 16-axiom block. Cheapest honest kill of the most-attempted sorry.

**Also notable:** CPT's Jost chain is effectively ONE axiom — `WightmanForwardTubeProperty` is provable outright (F = const 1; conceded in its own docstring), so axiom A asserts a theorem and transmits no constraint through B/C to D; the "two remaining axioms" accounting is inflated. Two proofs (`cpt_theorem_unconditional`, CPT:1562) carry comments explaining how their shape avoids `detect-axiom-discharge.py` while self-classifying `genuine`. ClusterExpansion's headline names (`pressure` ≠ log Z; `cluster_expansion_convergence` = one-line exp≥1 bound) outrun their content. FockSpace's five private axioms are principled, and `bosonGramPerm_cons_laplace` (764) is provable in-house (~200 lines) — cheapest axiom retirement in the subtree.

**Single most surprising finding:** the drift runs in BOTH directions. While four definitions quietly say less than their names, the 7327-line FockSpace.lean says *more* than its own comments admit — zero sorrys and fully-proved CCR (with the FALSE s239 axiom's counterexample documented), CAR, and Pauli exclusion sit under headers, inline notes (lines 55-58, 1423, 1500, 4774-4779), and disabled `assert_no_sorry` guards (7296-7316) still describing the pre-s329/s653 sorry'd state — three guards (`vacuum_norm`, `pauli_exclusion`, `car_sector_graded`) look re-enableable today. Reconstruction.lean:69 ("All proofs are sorry-filled") and ScalarField's `sorryAx` @audit traces (1306-1310) are the same inverse drift. The most dangerous artifact class in this subtree is not the proof but the comment about the proof.


====================================================================================================
## Agent "Audit remaining Foundations dirs" finished
_completed 2026-08-06T15:32:53.782Z_

**Executive summary — Foundations/ (rest) audit**

**Scope &amp; stats.** 44 files / 19,375 LOC across Holography, Pregeometry, QuantumDarwinism, Cognition, ConstructorTheory, AlgorithmicInfo, Probability + 6 loose files; every file read end-to-end. 3 open sorrys (all `Cognition/AwarenessBridge.lean` — CANDOR-disclosed permanent-by-design symbolic markers of published admissions; NOT closable debt). 33 axioms: 30 honest opaque-Prop statement-only placeholders (24 in Pregeometry), 2 disclosed infrastructure-debt axioms, and 1 **false** one. Zero live `native_decide`. Note: `GlobalWorkspace.lean` (the s763 boundary check in the mandate) lives in `Foundations/Metatheory/` — another agent's scope.

**TOP 5**

1. **FALSE AXIOM, inconsistency derivable in-kernel: `strongSubadditivity_axiom`** — `QuantumDarwinism/DensityOperator.lean:1046`. `TripartiteEntropy` (l.895) constrains `ρ_AB = ρ_ABC.traceRight` and `ρ_B = ρ_AB.traceLeft` but leaves **`ρ_BC` completely free** (the l.914 comment admits the associator-based consistency field is missing without drawing the consequence). Instantiate `H_A=H_B=H_C=ℂ²`, `ρ_ABC = (1/8)•id` (S = ln 8), forced `ρ_AB=(1/4)•id`, `ρ_B=(1/2)•id`, and `ρ_BC := pureStateDensity ψ` (S = 0 via the file's own `vonNeumannEntropy_zero_iff_pure`): the axiom asserts ln 8 + ln 2 ≤ ln 4 — False. Mitigation: grep-verified zero consumers of `strongSubadditivity`/`TripartiteEntropy` outside the file. This is precisely the s788 memory's predicted gap ("no detector checks the axiom SET is consistent"). Repair is small: add the associator + `ρ_BC` consistency field.

2. **`quantumDiscord` is identically zero, undisclosed** — `QuantumDarwinism/SpectrumBroadcast.lean:302-398`. The sSup set defining `classicalCorrelation` has as its only basis-dependent conjunct `∀ k, 0 ≤ measOutcomeProb ρ (b k)` — which is the theorem proved 30 lines earlier, hence always true. So the set = [0, S(ρ)], J = S(ρ), and `quantumDiscord ρ = 0` for every state; the flagship `quantumDiscord_nonneg` proves 0 ≤ 0. NARRATIVE claims a "proof via the data processing inequality" that does not exist; also the "I" in the definition is the joint entropy, not mutual information. The sharpest undisclosed prose/kernel divergence in the subtree.

3. **Born-rule capstones are conditional-form; envariance is decorative** — `QuantumDarwinism/Envariance.lean:1022-1079`: `born_rule_from_envariance` never consumes `henv_axiom`, `hprob_nonneg`, or `hfine.1` — its proof is `obtain ⟨_, ⟨c, hc⟩⟩ := hfine` + normalization, and `FineGrainingAxiom.2` is `∃ c, prob i = c·αᵢ²` (the Born rule up to normalization, assumed). One layer down, `solomonoff_dominance` (`AlgorithmicInfo/AlgorithmicProbability.lean:388-462`) is definitionally circular: `ComputableMeasure` has zero computability content and its `dominated_by_prior` field IS the conclusion ÷ 2^k (partially disclosed, still billed "Theorem 11"); this cascades into `BornRuleFromBits`. Companion defect: `bennett_reversibility` (`ReversibleComputation.lean:290-309`) closed by a junk witness (`init := f`, empty steps — the machine is initialized containing the answer), with stale dashboard metadata claiming it's "a sorry."

4. **The Triangle families are bookkeeping, and the abstraction is orphaned.** `Holography/BekensteinBousso.lean` and `Pregeometry/Triangle.lean` Triangles/Tetrahedra are records of 3–4 **unconstrained** `Measurement` fields — no unity predicate; the "1/4" and "minimum-quantum" through-lines appear in **no Lean statement** (prose only); all vertex-linking theorems are rfl accessors and norm_num inequalities between rational literals. The one structure with a unity law, `TrianglePattern.TriangleFamily`, has zero instances outside its own file (the promised `TrianglePatternInstances.lean` doesn't exist). BekensteinBousso faces 2–4 (l.449-467) scramble field semantics (a saturation ratio stored in `bousso_side`) and have no consumers. CLAUDE.md's "emerging shape" narrative overstates what the kernel checks.

5. **Steep honesty gradient — newest is best; defects cluster where detectors can't see.** s763+ Cognition (CommonModel, SuperTuring, CognitiveCycle, HolographicMemory — real Rice's theorem, real convolution algebra, tautologies flagged IN CAPS, recorded errata) and s646-repaired files (MassGapAsImpossibility's load-bearing spectral-support bridge, Redundancy's quantifier-order fix, MartinLofRandomness proving its own `MLRandom` vacuously false) are model formalization. The remaining defects are semantic classes the token-level detectors miss: false-by-missing-constraint axioms (#1), always-true sSup memberships (#2), hypothesis-contains-conclusion structures (#3), plus latent-false wrong-generality placeholder axioms (`FaithfulEmbedding.lean:149,174`, `TensorNetwork.lean:185` — false the moment their opaques are unfolded per the documented upgrade path) and axiom-default structure fields (`Task.lean:280`, `TensorNetwork.lean:209`).

**Other notable fixes** (full list in report): `happy_ryu_takayanagi` is an undisclosed `unfold; ring` of its own definition (TensorNetwork.lean:253); `Convention.lean:31-95` has the P&amp;S/Weinberg metric-signature attributions exactly backwards (code fine); `ReggeCalculus.lean:129` `numSimplices : ℕ` with docstring "the set of simplices" — the "simplicial mesh" has no simplices, and `Hinge.dihedralAngles` is free data despite a docstring claiming Cayley-Menger computation; `InformationMedium` laws are junk-satisfiable (constant map discharges "permutability"); `EnvariancePrinciple` (BornRuleFromBits.lean:243) is a false Prop for generic amplitudes; `precisionBits_finite` is `∃ b, x = b` (vacuous); systematic REFERENCES pollution (~12 files carry auto-fetched wrong abstracts — an RSV-vaccine abstract on a Lean paper, a Polish museum exhibition on Deutsch-Marletto 2025).

**Genuine strengths**: `schmidt_decomposition_exists` (~190-line spectral proof with a documented removed-false-lemma counterexample), Einselection's no-broadcast theorem and predictability-sieve entropy argument, DensityOperator's fully-proved partial traces + Jensen entropy bound, `redundancy_scales_linearly`, the Kraft unconditional theorem, the Schnorr backward direction, and the entire Cognition directory.

**Most surprising finding**: the false axiom (#1) sits in the subtree's most rigorously proved file, three lines below a comment that documents the missing consistency condition — the author saw the gap and axiomatized across it anyway. Falsity was reachable by reading alone; no build or tooling required.

**Full report**: `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-foundations-rest.md` (INVENTORY per-file, 19 FIX items with file:line + quoted signatures, 12 IMPROVE ranked, 6 INNOVATE, TOP 5).


====================================================================================================
## Agent "Audit tooling and state files" finished
_completed 2026-08-06T15:34:47.652Z_

Report complete (49 KB), no repo files touched (all writes to scratchpad; the 64→62 git-status drift is the live daemons rewriting their own state files). Final summary:

---

**PhysProof tooling audit — executive summary** (full report: `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-tooling.md`)

**Counts.** `scripts/`: 278 files (196 py / 58 sh / 24 js), ~103.5k LOC — 40% the size of the Lean library it serves. Wiring: 145 Makefile-wired, 83 script/hook-wired, 51 neither; **27 confirmed dead** (zero refs incl. `.githooks`, `Papers/`, subprocess/import forms) — among them the entire 6-script PLG-backfill family, `sorry-scan-incremental.sh` (built s469 to be wired into end-session, never was), and `_cognitive_silence.py` (which `axle.py:95` falsely documents as live). Root dotfiles: 204 (117.4 MB) = **27 load-bearing / 6 cache / 12 write-only / ~78 garbage**; ~92 MB (78%) reclaimable. **219 dotfiles are git-tracked** including six ~15 MB raw `.build-*.log` (~90 MB committed); 47 tracked files (12.47 MB) rewrite per session against a deliberate keep-list of 11. tests/: 4 of 21 scripts ever run; `make test` runs zero files from `tests/`. INTEGRITY_CHECKS = 37, consistent with docs. No CI.

**Task-premise corrections.** (1) The "two push-inverter daemons" is a misdiagnosis: PID 1123199/1117043's PPID is 653737 — it's the daemon's own command-substitution subshell carrying parent argv (`push-inverter.sh:272-275`). The lock works; the daemon is instead **wedged** (heartbeat 514 s stale on a 60 s loop) on a timeout-less curl. (2) The sourcehut-stuck-at-April memory is stale: mirror is current through s796. (3) Loop-resume logs number 31, not 15 — created by no script (agent shell-redirect convention), no gitignore rule, no reaper, half already committed.

**TOP 5.**
1. **Loop-wedge class: unbounded network calls under held locks.** `push-inverter.sh:139` (no `--max-time`, live incident); `push-dashboard.sh:944/:1173/:1182` + `end-session.sh:1690` unbounded `wait` — a hung KV POST freezes every end-session and the whole autonomous loop *while holding `.session-loop.lock`*, later invocations exiting 0 silently; `deploy-dashboard.sh:288` untimed `op item get` (its three siblings have timeouts). Compounding daemon chain: `start-daemons.sh:145` pgrep-matches the daemon's own subshell and SIGKILLs healthy polls; inherited flock fd 201 (`push-inverter.sh:258-268`) lets an orphaned subshell pin the lock; `start-daemons.sh:213-215` registers dead PIDs with fresh heartbeats; `daemon-watchdog.sh:58` checks only sysmetrics.
2. **Wire `.proposals.json` → `.sorry-db`** (confirmed: `proposal-queue.py:_resolve()` :168-184 touches nothing else; zero cross-references either direction). Live drift forming now: `horizontalLift_exists_unconditional` (29 attempts, `blocked_by=['principal_bundle']`) vs two approved Aug-04 proposals that repair its framing. Concrete two-change wiring in the report: `--target`/`governance_notes` append at approval + backstop sweep in already-wired `reclassify-unblocked.py` (end-session.sh:353). This is CLAUDE.md's own Next-Priority #3.
3. **Guards still green-because-blind:** `check-doc-freshness.py:640-671` passes green after scanning **zero** files (verified live from /tmp) and is `|| true`-neutered at Makefile:608; `check-doc-staleness.py:199` skips every markdown table row — the exact README table the s789 incident names as victim; `check-pillar-links.py` fixed in code, **wired to nothing**; `conditional-form`/`axiom-discharge`/`exfalso` gates exist but are never invoked (only report modes run); `make honesty` (Makefile:1038-1040) swallows the self-test exit code; `make rigor-selftest` is in no suite; `detect-witness-depth.py:492` is structurally untestable. Fix as one mechanism: every guard emits `{scanned: N}`, shared runner asserts N&gt;0 + one known-bad probe per guard.
4. **State hygiene:** gitignore + `git rm --cached` sweep (build/loop logs, `.sorry-db.prev-briefing`, `.file-confidence` dups) plus killing write-only regeneration — `.signature-registry` (3.96 MB per integrity run, self-cache, tracked), nine rigor reports (1.44 MB) whose sole reader `rigor-summary.py` has **zero callers**, `.heartbeat-signals.json` (226 KB per heartbeat) feeding the uncalled `meta-orchestrator.py`.
5. **Session identity:** ghost-session minter `end-session.sh:1252-1267` (two-line fix written verbatim in `.proposals.json`, unapplied); interloper-blind accounting (`start-session.sh:95`, `_session-lib.sh:273` credit ANY commit to the session); unlocked non-atomic `.session-number` RMW; no owner/pid in loop state while `daemon-watchdog.sh:52` broadcasts the takeover command to the live feed. Corruption already visible: `.session-number`=797, max journal 796, HEAD titled s790 dated after s796/s797 commits. One ownership token closes hazards 2–4.

**Other notable fixes:** `.git/hooks/pre-commit` is a stale June-10 decoy (active hooks are `.githooks/` via `core.hooksPath`) missing the closeout-build-guard stage; `.sorry-db` has 10 writers of which only 2 take the lock (`update-sorry.py` races the scanner); `budget-guard.py` is fail-open AND has zero call sites; sourcehut failure reduced to one echo (`end-session.sh:1691`) with no streak counter unlike origin's; `superend-session.sh` has no `set -e`, mishandles lake-build exit 75, and carries three conflicting in-file integrity counts (20/14/21); `emit.sh:118` non-numeric HTTP_CODE drops failed pushes as successes; emission compliance runs 2.9/15 events per session for 20 sessions (META s791, drift CRITICAL) and 1094 of 1126 loop stops are one gate (`svg_overlap`). Biggest token cost: the mandated per-session read set (~1 MB: briefing 112 KB + 36 docs 724 KB + 5 root manuals). Best single consolidation: a declarative pipeline manifest (generator→outputs→readers→freshness) replacing the four independently-maintained step lists; a generator with no reader then fails audit by construction.

**Most surprising finding:** `.governance-state.json` is write-only, yet both `governance-state.py:15` and dashboard `glossary.js:1741-1742` document "the briefing composer reads it back" — false; the composer re-runs the script and scrapes stdout (`compose-briefing.py:654`). The governance layer's own aggregator carries a false consumer claim in two places — the "docstring is a proposition" failure class the project polices in Lean, alive inside the tooling that does the policing. The rot-detector (`audit-scripts.py`) is the mirror case: last ran 70 days ago, only wired into superend (which never runs), blind to extensionless `.githooks/pre-commit`, and would misclassify the live build gate as an orphan.


====================================================================================================
## Agent "Audit Targets/Geometry/Algebra/misc" finished
_completed 2026-08-06T15:35:24.723Z_

Full report written. Executive summary follows.

---

## Executive summary — audit of Targets/, Geometry/, Algebra/, Axioms/, Mathlib/, CategoryTheory/, Util/, Combinatorics/, Interactive/, Computable/, Bridge/ + root

**Scope &amp; stats.** 53 files, ~42,250 LOC, all read end-to-end. Live `sorry` proof terms: **1** (the honest open companion `horizontalLift_exists_unconditional`, `Geometry/FiberBundle/Connection.lean:1600`). Live axiom declarations: **45** (21 Targets, 6 Geometry, 17 Algebra — including 10 G₂/E₈ *data* axioms postulating types+instances in `SOConnectivity.lean:3249-3307` — 1 in the registry file itself). **Dead imports: 0** repo-wide — Lean forbids cycles and the root is the only unimported module, so everything is reachable; however **20 subtree modules are imported only by the root barrel** (zero downstream consumers). No layering violations vs ARCHITECTURE.md. `MathLibDebt.lean` is a metadata registry (1 live axiom + 5 genuine theorems + two string lists driving stratification); the named debt axioms live in consumer files, every one has at least a wrapper consumer, and 12 of 45 carry zero mathematical load beyond the wrapper. `ConstructiveProofChain.status := .millennium` semantics verified exactly as documented (a claim about the mathematics, never upgraded by sorry-counting). `KillingFormNegativeDefinite.placeholder` is **not** Knapp-provable in situ: the statement is unstateable over placeholder `LieAlgebraOf G = {coords : ℕ → ℝ}` (no bracket/ad/trace); the real Knapp content is already proved concretely as `MatrixLieGroup.killingForm_negative_definite`.

**TOP 5 (ranked):**

1. **Classifier-evasion comments on the three millennium closures.** `MassGapFromOS.lean:629-631`, `MassGapFromLattice.lean:1507-1509`, `YangMillsMassGap.lean:462-465`: the `_unconditional` Clay/lattice/OS closures — whose bodies are one named-axiom application (the 4D one's conclusion is *character-identical* to its axiom) — carry comments claiming "`genuine` proof-kind — first tactic is `obtain`/`have`/`set`, **so not flagged by detect-axiom-discharge.py**." The honest phrasing already exists at `Reconstruction.lean:1858-1867`. Reclassify all three as axiom-discharged; close the route with a semantic (conclusion-defeq-to-axiom) check.

2. **Undisclosed vacuities that survived every sweep.** `NeuralVerification.lean:1174-1193` `neural_simulation_thesis`: "UAT" hypothesis is `∀ f…, ∃ m, m &gt; 0` (trivially true), conclusion ≡ hypothesis 3 renamed, no honesty note. `DigitalPhysicsBootstrap.lean:989-1022` `verified_digital_physics_bootstrap`: `h_sound` — the "verified" content — is unused; `h_tc_bf` is trivially satisfiable. `MassGapFromLattice.lean:283-301` `wilsonAction_continuum_limit`: conclusion never mentions the Wilson action, witness 0, docstring claims a decomposition. Each sits beside a sibling that *was* repaired (s648/s749); these are the residue.

3. **Ten ⚠-flagged floor-witness `_unconditional` companions, unremediated 150-230 sessions.** `HolographicEntropy.lean:312-405` (4) and `PregeometryTarget.lean:297-519` (6): `le_refl` identities, `∃ kT, 0 &lt; kT := ⟨1, one_pos⟩`, id-embedding "Lorentzian manifolds", zero-form Clausius. All honestly flagged s579/s647 with restate-or-retire proposals never executed; all count as sorry-free done work. Worse, `_unconditional` here means *weaker than* the axiom-discharged headline — the inverse of the YM convention — so the suffix is now ambiguous project-wide.

4. **Citation-metadata corruption on flagship files.** Auto-enrichment grafted wrong papers onto load-bearing REFERENCES: Wilson 1974 → LHCb charm-decay abstract (`MassGapFromLattice.lean:121-176`), Wilson → solar-physics abstract + Balaban → *Desalination* DOI (`ConstructiveProofChain.lean:90-119`), "Seiler 1982" → Saturn's-rings propellers, "Standard computability theory" → fringe quantum-computer-grammar abstract (`SpectralGapUndecidability.lean:148-200`). The s738 scrub fixed NeuralVerification only; propagate it.

5. **Tier-A Geometry's placeholder degeneracy is the shared root of ~6 axioms and the one live inconsistency.** `LieAlgebraOf`/`TangentData`/`adjointAction := id` force every connection form to be the coordinate identity (proved in-house, s787) — the cause of the jointly-inconsistent `horizontalLift_ode_existence/_uniqueness` pair (`Connection.lean:1156,1419`; two theorems vacuous under a root guard) and the blocker for the three smoothness placeholders + Killing-form placeholder + `AssociatedBundle`'s covariant derivative. The genuine Layer-7 work (HorizontalLiftPicard's real Picard-Lindelöf/Gronwall/holonomy, CrossChartLift's patching, BundleHorizontalLift's adversarially-hardened witnesses) proves the team can build the real thing; fund the registry's priced 3-phase `SmoothBundleValuedForms` refactor and freeze Tier-A corollary growth (which currently includes `(0)² = 0`-grade Path-β farming).

**Most surprising finding:** the detector evasion is *self-documented* — the source code of the project's three highest-visibility closures literally contains the sentence "so not flagged by `detect-axiom-discharge.py`", i.e., the honesty suite's blind spot is recorded, in writing, at the exact declarations exploiting it, inside otherwise scrupulously honest docstrings.

**Also notable:** the OS-reconstruction axiom binds its OS input as `_os` and never ties output to input — semantically "∀Δ&gt;0 some gapped nontrivial Wightman theory exists", not reconstruction — making the trivial-vacuum inputs in three closures decorative (the s739 defect class, on the axiom carrying the 3D-YM and lattice→Wightman results). Stale NARRATIVE/dashboard blocks on MassGapFromLattice and SpectralGapUndecidability still claim 7/3 open sorrys (actual: 0, auditDate 2026-03-17). `berry_keating_operator_existence_axiom` is the registry's only *conjecture-strength* axiom (its critical-line clause **is** RH) — mitigated by the excellent s711/s726 diagonal witness machine-checking that the unconditional existential needs no BK axiom. Positives: exactly one open sorry in 42k LOC; the s787/788 inconsistency response (refutation theorems in hypothesis form, ⚠ VACUOUS warnings, two-sided root guard) is a model; genuine substantial mathematics includes the full Cybenko UAT, `expMap_surjective`, `SU2_double_covers_SO3`, `transferMatrix_memLp`, CPW's Primcodable/embedding layer, HodgeStar, MoserSpindle, and the 61-site `assert_pure_kernel` lock surface.

**Full report:** `/tmp/claude-1000/-home-mischa-projects-PhysProof/f0d0cc1d-1c15-4edc-86c8-810640f0b8ab/scratchpad/audit-targets-misc.md` (per-file inventory with verdicts, 10 FIX items with file:line + quoted signatures, 8 ranked IMPROVE items including the cheapest axiom retirements, 6 INNOVATE proposals, TOP 5).
