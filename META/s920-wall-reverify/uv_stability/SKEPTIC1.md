# Skeptic 1: uv_stability verdict PROVABLE_AS_STATED_DEGENERATE

Result: NOT REFUTED. Every kernel claim reproduces, and a probe that does not depend on the
first agent's probe confirms the central one more strongly.

## K1: the original probe re-runs (skeptic1/uv_wall_check_rerun.lean, exit 0)
This is a byte-identical copy of uv_wall_check.lean, compiled through probe.sh. Its output
(skeptic1/uv_wall_check_rerun.out) matches the original. All 12 claimed theorems use only
[propext, Classical.choice, Quot.sound], with no sorryAx. The control, uv_stability itself,
still carries sorryAx.

## K2: independent probe (skeptic1/sk_independent.lean, exit 0)
- It imports only RenormalizationGroup, not the audit module and nothing from the first
  agent's probe.
- The signature is copied verbatim from source lines 403-410. It is proved with a different
  witness (x/3 instead of halving), and its three binders are unused.
- A meta check finds that the elaborated type is `Expr.equal` to the live constant's type,
  and also `Expr.eqv`. Neither type has universe parameters. The live constant inhabits the
  verbatim type (sk_live_has_verbatim_type, which carries sorryAx as expected because it
  calls the sorry'd theorem). The verbatim proof inhabits `type_of% @uv_stability`
  (sk_live_type_proved, which is sorry-free). This settles the "right statement" question:
  the match is syntactic, not only definitional, and no `type_of%` subtlety is involved.
- `sk_concl` proves the bare conclusion with no binders at all. So whether the opaque
  package can be inhabited is irrelevant. This is not a vacuous-hypothesis truth: the
  conclusion is true outright.
- `sk_inner_nonpos` proves the inner existential for every g <= 0, using a different
  witness (a map that subtracts 1 on nonpositive inputs). This confirms the verdict's claim
  that the window 0 < g < g0 is slack.
- `getUsedConstants` on the live type lists no `Classical.choose` and no
  `BlockSpinTransformation` field. The blocking map enters only through `RGStep.flow`, so
  this wall is not choice-dependent.
- Axioms: sk_concl, sk_uv_verbatim, sk_live_type_proved and sk_inner_nonpos all use
  [propext, Classical.choice, Quot.sound].
- Staleness: the .olean files are from 2026-10-06 17:40, newer than the sources (09-18 and
  08-19). There is no working-tree diff under Constructive/.

## K3: bookkeeping claims (read, not compiled)
- git: the last commits touching the two RG files plus .refused-escapes.json are 9824fb572
  (s905) and e582f9318 (s904). Neither s919 commit touches them.
- .refused-escapes.json entry: source_comment_line 412, which is the live
  `DO NOT CLOSE` line, and it records the s856 rejection. The verdict describes it
  correctly.
- .sorry-db: status open, proof_kind open, tag statement-bug, 27 attempts. `strategy` is the
  fragment "This is Balaban's main result, summarized as:", and blocked_by is
  [cluster_expansion, thermo_limit]. Both match the verdict.
- The memory note project_uv_stability_statement_bug still says the repair is the rate
  clause, "awaiting Mischa". It is stale, as the verdict says.
- A grep for `BlockSpinTransformation` and `RGStep` finds only the two RG files. The only
  instances are the audit's test maps `halvingBlockSpin` and `oneLoopBlockSpin`. No
  Wilson-action RG map is defined.

## Caveats (they do not refute)
- "live <-> True" is just provability restated. The informative characterisation is
  inner_iff_seqForm together with inner_all.
- The rung-3 restatement sketch is UNCHECKED, as the verdict itself says. When a Wilson map
  is defined, its effectiveCoupling must not be defined through a choose or opaque witness.
  Otherwise the s919 choice-dependence class comes back.
