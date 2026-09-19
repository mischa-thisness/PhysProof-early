# NeuralVerification census unit — progress (s905 relaunch)

Worktree: /home/mischa/projects/PhysProof/.claude/worktrees/wf_af5d261d-51b-38 (base 9824fb572)
Structure: `PhysProof.Interval` at PhysProof/Targets/NeuralVerification.lean:834 (lo hi : ℝ, valid : lo ≤ hi)

DONE:
- Read structure + all 3 binder sites (Interval.contains, ibp_relu_sound binder, ibp_relu_sound anonymous ascription).
- Found existing anonymous witness `⟨max 0 I.lo, max 0 I.hi, _⟩ : Interval` in ibp_relu_sound — PARAMETERIZED on an input I, so not a closed producer; cannot be lifted as-is.
- Confirmed no consumers outside this file; assert_no_sorry (Mathlib) + assert_pure_kernel (via ClampedIntegral) already transitively imported.

NEXT:
- Set up .lake cache; add `trivialInterval := [0,1]` + `interval_nonempty` + asserts after Interval.contains; build; census re-run; write diff.
