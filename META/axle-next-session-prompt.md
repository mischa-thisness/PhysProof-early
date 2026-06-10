# Next-session prompt — AXLE integration, continued

Paste the block below into a fresh session. Context lives in memory
(`project_axle_integration`) + `META/axle-integration-proposal-2026-06-08.md` +
`META/axle-custom-env-request-2026-06-08.md`, which the briefing auto-loads.

---

```
Continue the AXLE (Axiom Lean Engine) integration. It's already built, committed,
pushed, and live — your job is to extend it, not rebuild it. Read the memory note
`project_axle_integration` and `META/axle-integration-proposal-2026-06-08.md` first.

INVARIANT (never violate): local `lake build` + `assert_pure_kernel`/`assert_no_sorry`
+ `axiom-audit.sh` is THE gate. AXLE is advisory + fail-soft, never authoritative.
`verify_proof` permitted_sorries MUST come from `_sorry_classify.is_permanent` (the 5
permanent-by-design sorrys), NEVER the 6 honest-unconditional companions.

STATE (verify first — it's cheap):
- `make axle`            → selftest: API key present, 9 stock envs, no 4.30 (custom env needed)
- `claude mcp list`      → `axle: ✓ Connected`
- `git log --oneline -5` → commits 47be897f7 (foundation) + 162fb81de (loop+feed wiring)
- AXLE is wired into make session/loop (readiness pulse + disprove pre-flight + sorry2lemma)
  and emits to /live as cognitive events under target `axle:<verb>/<decl>` (compliance-neutral).
- Stock env is Mathlib-only @4.29 → AXLE only elaborates Mathlib-only leaves TODAY (Track B).
  extract_decls/verify_proof on real PhysProof modules return 0 docs until Track A lands.

TASKS, in priority order:

P0 — Track A decision (the unlock for the REAL library). Surface to Mischa:
  (a) Submit `META/axle-custom-env-request-2026-06-08.md` to forms.gle/CdLKu45tEsRXtFQ29?
      The gating question is whether Axiom bakes an rc toolchain (v4.30.0-rc1).
  (b) The one repo change it forces: convert `quantumInfo` from a path-dep
      (`lakefile.toml:20-21`, `path = "../Lean-QuantumInfo"`) to a git-resolvable dep,
      OR vendor it. You CAN prep this (propose the lakefile change + confirm the public
      mirror is cloneable) pending Mischa's go. Don't submit the form yourself (outward-facing).

P1 — Real Track-B value TODAY (don't leave it at the demo event). Find genuinely
  Mathlib-only statements in the repo (Validation-layer arithmetic/finite bounds are the
  best candidates) and run `python3 scripts/axle.py disprove <file> --names <N> --emit`
  as a real statement pre-flight. Goal: catch one real statement bug, or confirm a clean
  bill, with AXLE — not a throwaway. Also try `make axle-audit TARGET=<a Mathlib-only file>`.

P2 — Phase 2 dashboard surfaces (proposal §3b/§3c; most value AFTER Track A, but plumbing
  can land now, all zero-client-change where possible):
  - Node inspection: wire push-dashboard.sh to read `.axle-intel.json` into the
    `intelligence['axle']` lane + add a 1-line `_intelAxle(name)` helper in shell.js
    (mirror `_intelTriage`, shell.js:8957). axle-audit.py already writes the sidecar via --apply.
  - Journal: add a `## AXLE this session` markdown subsection to the close-out (ships
    verbatim, lint-safe; keep the heading != "Sorry status changes"/"What I proved").

P3 — CI (proposal Phase 1). No CI exists. Stand up `.github/workflows` (+ sr.ht `.build.yml`)
  running `lake exe cache get` + full `lake build` + `make integrity` as the AUTHORITATIVE gate,
  with an AXLE advisory job (stock env now; custom env after Track A) that annotates, never blocks.

Toggle: PHYSPROOF_AXLE_EMIT=0 silences feed emits. Cost/build-time is no object; honesty is.
Commit + push + deploy when a unit of work is done and verified (deploy only needed if a
dashboard surface changed — the feed wiring already works against the deployed worker).
```

---

**Note for Mischa:** P0 is the real lever — everything Track-B is capped at Mathlib-only
leaves until the custom env exists. The two non-AXLE threads still open in the repo
(the unbounded-multiplication SPECTRUM chapter's carried-forward walls; the broader proof
loop) are independent and can run in parallel with this.
