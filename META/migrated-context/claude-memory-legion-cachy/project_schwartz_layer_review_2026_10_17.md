---
name: schwartz-layer-review-2026-10-17
description: "2026-10-17 — Gemini s960-967 Schwartz/OS layer review + execution: Lean sound, sole witness rank-one T=id; controls 61c71ef00 + docstrings 12980f801 submitted to Gemini; claim from the branch you will commit on"
metadata:
  node_type: memory
  type: project
  modified: 2026-10-17T18:24:59.330Z
  originSessionId: ddb29269-d813-48dc-b049-cf3f919f6a8c
---

Project-thread review, read-only, pinned at main 5dd1fec87. Method: 5 readers, then 23 merged findings x 3 skeptics, then a critic (6 more items). All 29 findings survived. The report is the project file `schwartz-layer-review-2026-10-17.md`; the probes are in `schwartz-review-probes-2026-10-17.tar.gz`.

**Verdict.** The Lean is sound: 336 constants, all pure kernel, no sorry, no axiom. The only `IsOSReflectionPositive` witness is `reflectedProductForm L = L(θf)·L(g)`. Its quotient has rank ≤ 1. Its positivity ignores positive-time support. For L = ∫ it has T(t) = id. Every translation-invariant member of that family has T = id (the proof needs continuity of L). Quotient nontriviality is proved only at n = 0, the vacuum sector.

**8 major findings, all labels or records:**
- line 884 "Axiom OS2 / E2" is applied to a single-order free form;
- 848-849 "physical quantum states";
- the s963 "shifted positive-time bump" never existed;
- `.sorry-db` attempts #29-#33 are logged "partial" on the unreachable `Wightman_massGap_implies_OS_massGap`;
- the s967 Next Priority "spectral-gap decay bridge" is false or vacuous on every model in the file.

**Executed (Mischa, 22:00Z: "execute all recommendations").** Worker branch `claude/schwartz-controls-2026-10-17` at 61c71ef00 (base 887367aff), submitted to the registry for the Gemini integrator. It adds `SchwartzPositiveControls.lean` (52 guards; shifted bump, rank ≤ 1 degeneracy, no-decay failing control, timeKernelForm with T(t)=e^{-t}·id, NOT root-imported: the integrator adds the import after PhysProof.lean:342), a DIRECTIVES entry (pause generic OS lemmas in any module; no unconditional decay bridge; level-1 docstring+hygiene fixes approved), and the Gemini paste card `META/claude-project/gemini-loop-prompt-schwartz-2026-10-17.md` (posted in the thread for Mischa to paste). Skeptics caught two scope creeps of mine: a strategy-event naming policy and an n=1 free-field "next step"; both are Mischa's open questions, not directives.
**Closed 2026-10-19.** Both branches + audit integrated; Gemini s968 (c529ff222) did the 6 fix-forwards (verified: reader `scHbId` works, test load-bearing). Last worker branch `claude/schwartz-finish-2026-10-19` (2ca8f4622, submitted, awaits integrator): doc wording + strategy-index.py names (`crossingActionEven_glue`; `crossingActionEven_glueEven`, `wilsonOSKernel_psd_of_factored_couplings` never existed). Record-only leftovers for the integrator in `META/claude-project/schwartz-fixforward-verification-2026-10-19.md`; each Gemini correction round added new small false claims. Gates left as-is unless Mischa says revert: atlas gzip 600→768 KB (d40ed2f99), /api/sync 16→24 MiB (15aaff805). Gemini loop not integrating as of 2026-10-19 (34 Codex tasks queued).

**Why:** a later thread or seat touching the OS layer needs this to avoid re-proving degenerate lemmas or trusting the s963-s967 records.
**How to apply:** check the decision status and the registry before any OS-layer work. Treat the probes as the starting point for any positive-control witness. Related: [[three-seat-loops-2026-10-16]], [[check_the_degenerate_model]], [[disguise_test_is_the_worst_case]].
