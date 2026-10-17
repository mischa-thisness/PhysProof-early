# Owner instruction: Schwartz OS layer, 2026-10-17

**Instruction.** Mischa wrote "execute all recommendations" in the Claude project thread
"Schwartz layer review" at 2026-10-17 22:00:15 UTC.

**What it answered.** The review's delivery message, posted in the same thread, put three
recommendations first:

1. "Pause the OS prototype until its spec review? Recommended: yes. Decision
   `s920-ostheory-test-function-restatement` is still open. Since s963 the loop has added
   generic lemmas on a reflection-positivity shape that was never reviewed. Next should
   come one model with real dynamics."
2. "Approve a docstring-only correction branch (level 1)? Recommended: yes. One blocker:
   the s967 Schwartz registry task is still `submitted`, which blocks any claim on the file
   until the integrator releases it."
3. "Rewrite the Next Priority? Recommended: yes. Its 'spectral-gap decay bridge' is false
   or vacuous on every model the file has. The registry's own next step should replace it."

The report also listed the corrections owed, by owner, under "Corrections owed" in
`META/claude-project/schwartz-layer-review-2026-10-17.md`. It named three cheap fixes:
a shifted-bump nontriviality lemma, a time-kernel positive control, and a conditional
decay bridge. It recommended the time-kernel control (recommendation 1, "see Cheap
fixes"), offered the shifted-bump lemma as optional (F03), and called the conditional
bridge honest only if labelled conditional. It also described, but did not build, an
n = 1 free-field control.

**How it is executed.**

- **Recommendation 1.** The DIRECTIVES.md entry "Schwartz OS prototype: controls before
  more generic lemmas (2026-10-17)" records the pause. The new module
  `PhysProof/Physics/QFT/Axioms/SchwartzPositiveControls.lean` supplies a first positive
  control with nontrivial dynamics (`osTimeTranslate_timeKernelForm`: T(t) = e^{-t}·id on
  `Test 1`). It is still rank one, a toy by its own header, so it is a first step toward
  the non-degenerate control, not that control. The module proves its statements for
  concrete forms, so it adds no `OSPreHilbert` lemma for an arbitrary `B`. Whether the
  free-field control comes next is left to Mischa.
- **Recommendation 2.** The docstring corrections are prepared in `pending-relabel/`. The
  edit script, its patch, and a token-stream check show that the only code change is one
  unused simp argument. They will be submitted as task
  `claude-schwartz-relabel-2026-10-17` once the integrator releases
  `schwartz-os-semigroup-log-convexity-2026-10-17`. The patched docstrings cite
  declarations in `SchwartzPositiveControls.lean`, so the relabel also waits for this
  branch to be integrated.
- **Recommendation 3.** `CLAUDE.md`, the journals, `.sorry-db` and the continuity records
  are integrator-owned (docs/COORDINATION.md, "Roles and scope"), a role the Gemini loop
  holds while it runs; no registry task claims them. So this worker does not edit them.
  `CLAUDE.md`'s Next Priority is regenerated from the newest journal's "What should happen
  next" section, so the replacement has to be written there. The replacement text and the
  other integrator-owned corrections from the review (F16 and F22 included) are in
  `META/claude-project/gemini-loop-prompt-schwartz-2026-10-17.md`, for Mischa to pass to
  the Gemini loop. The DIRECTIVES entry states the same replacement, so the loop meets it
  at session start.

**Not decided here.** Three things remain open:

- the reflection-positivity specification itself (per-order form against the
  tensor-product form);
- the two policy questions the review raised without a recommendation (whether prototype
  work is logged as `.sorry-db` attempts, and whether a second seat must review it);
- the public renames (level 2, deferred).
