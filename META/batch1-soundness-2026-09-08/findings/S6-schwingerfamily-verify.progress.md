# S6-schwingerfamily — ADVERSARIAL VERIFICATION progress

HEAD a1d69174e.  Read-only on the repo; probes in scratchpad/probes/.

## Status
- [x] Read the module, PhysProof.lean, .sorry-db, .refuted-axioms.json, MathLibDebt.lean
- [x] Independent consumer sweep (Papers/, dashboard/, scripts/, .proposals.json, META/ verdicts)
- [x] Static confirmation of the defect (field at :141, all 29 uses are binders, nothing projects it)
- [ ] Own kernel probe S6verify-1 (queued behind another agent's build lock)
- [ ] S6verify-2: steps 1-4 at the plan's SPECIFIED insertion point, WITH assert_no_sorry (queued)
- [ ] S6verify-3: step 5a/5b LITERALLY as written — expected to FAIL on the hrep collision (queued)

## Headline so far (22 findings in the .jsonl)
CRITICAL  V5  step 5b collides with an existing local `hrep` in limit_kernel_weak_star -> build break
CRITICAL  V21 a PRIOR VERDICT (U48__audit-011) says the trio must NOT return to genuine until
               prop-2026-08-10-001 lands; the plan says 549 -> 549
MAJOR     V19 the plan cites prop-2026-08-09-002, which DOES NOT EXIST (real: prop-2026-08-10-001);
               inherited from a defect in the source file at :957
MAJOR     V20 that real proposal is OPEN and EXPIRES 2026-09-09 (tomorrow)
MAJOR     V1  Papers/yang-mills quotes this structure; plan checked no papers at all
MAJOR     V2  the "no detector exists" open question is false — the s845 witness census
               flagged this structure as its #1 finding; it is merely UNGATED
MAJOR     V16 the satisfiability certificate sits in the S2 == 0 corner the same audit
               separately flags as degenerate

## MID-REVIEW EVENT (20:17 local)
The repo changed under me. HEAD a1d69174e -> 34c84e5aa, and
ThermodynamicLimit.lean is now MODIFIED-UNCOMMITTED with steps 1, 2 and part of
step 3 applied by a concurrent agent.  Steps 3(refutation)/4/5/6/7/8 are NOT
applied.  The two mathlib_debt_limit_* axioms are therefore live AND
newly-substantive — the exact state the plan itself says must not be landed.

Defect status at HEAD: STILL PRESENT (git show HEAD:...|grep volume_pos -> :141).

## Findings 23-27 added
V23 CRITICAL  concurrent partial application; tree in the forbidden intermediate state
V24 defect confirmed present at HEAD
V25 landed docstring better than plan on V2/V9; missing refutation + assert_pure_kernel
V26 every step-5/6 line number in the plan is now +60 stale
V27 dashboard bundled-data.js step-4 node says status:'formalized' / "the gap DOES survive"

## FINAL — all four probes ran (20:30)
S6verify-1  EXIT=1 (one deliberate error)  DEFECT CONFIRMED pure-kernel by me
S6verify-2  EXIT=0  plan steps 1-4 compile at the specified position
S6verify-3  EXIT=1  plan step 5b LITERAL -> BUILD BREAK + 5 guards fire
S6verify-4  EXIT=0  MY CORRECTED step 5 -> clean, both axioms discharged pure-kernel

VERDICT: finding HOLDS. Plan NEEDS CHANGE (not wrong).
No Core Principle 5 violation in the plan.
39 findings in the .jsonl; corrected plan in S6-corrected-plan.md
