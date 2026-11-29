---
name: check_the_other_axis
description: "s902 — all three of the session's errors were one error: checking carefully along the axis I was already looking down. Structural theorems, forward refutations, and prose tables all fail this way"
metadata:
  node_type: memory
  type: feedback
---

**s902.** Three distinct mistakes in one session, and on inspection they were
the same mistake:

1. **Three consecutive re-pricings** of one road unit, each a correct
   kernel-checked refutation, all facing forward — while the material sat one
   import away in a file whose docstring named the missing theorem.
2. **A replacement table** about to record a `2C‖x‖` bound as replacing a
   `C‖x‖` one. Both true theorems, about different objects, so nothing compares
   them.
3. **Forty structural theorems** about a constructed operator — indicator law,
   unitality, `*`-linearity, self-adjointness, positivity, commutation, sharp
   norm — **not one of which would have failed if it computed the wrong number**
   or silently integrated `conj f`.
4. **A zero-consumer sweep** over contaminated carriers, run to find deletable
   dead weight. It asked "does anything *call* this?" and not "what is this
   *for*?" — and I published the answer, in a journal, a census document and a
   proposal, before the build caught the instrument behind it. **The same
   question was asked with four scanners; three over-reported deletability.**
   The first used a grep with an unvalidated comment heuristic (7 of 9); the
   second excluded dot-preceded matches, which also excludes every `E.foo` use
   (15); the third added a "bare name alone on a line" filter that also ate every
   term-mode application at the start of a line — the commonest shape in the
   codebase — which is how three Clay-road spine theorems came back as "unused".
   Only the **Lean build** caught it, by rejecting a deletion of a lemma that was
   genuinely used. Even measured correctly, two `_unconditional` companions of
   spine theorems have zero consumers, **because being provable is their entire
   purpose**.

None was a case of getting something wrong. Each was *verifying carefully along
the axis I was already looking down.*

**Why:** verification effort is naturally spent where you are already thinking.
Refutations sharpen the gap in front of you; structural properties are closed
under a lot of errors; a prose table compares two objects that never appear in
one statement. All three feel like rigour and all three are blind in the same
direction.

**How to apply — the sideways instruments, all cheap:**
- **Evaluate at a case whose answer is known independently.** `pvmBorelOp` at the
  Dirac PVM must be multiplication by `f(θ)`; that one theorem catches every
  error the forty structural ones cannot.
- **Run negative controls on your own guards.** `assert_pure_kernel` was checked
  to FAIL on a known carrier before being trusted on new work — and it caught a
  real `sorry` from a failed `rw` an hour later.
- **Predict the number before reclassifying.** Registering a refutation artifact
  had to move `actionable` 50→49; if it had moved anywhere else my model of the
  rule was wrong, not the number.
- **Diff the signatures, not the names.** The `2C`/`C` tell was that the
  constants did not look alike.
- **Treat a run of re-pricings of one unit as evidence about the surveyor**, not
  just about the map.
- **"Unused" is not a property of a declaration, it is a property of a
  declaration *plus its role*.** For an intermediate lemma zero consumers is
  evidence of deadness; for a terminal theorem it is the expected state — a usage
  count cannot tell "nothing needs this" from "this is what everything else was
  for". Never automate a usage sweep into a deletion.
- **A usage scanner's errors are almost always in the flattering direction**, so
  it needs a self-test with one case per shape it could miss: docstring mention,
  line comment, nested block comment, dot notation, qualified name, term-mode
  application at line start, the definition site, a guard line, a substring.
  `scripts/zero-consumer-scan.py` in PhysProof is that, at nine cases. Same
  lesson as [[output_scan_fails_open]]: when a check's failure mode is
  congratulatory, the build has to be the arbiter, not the check.

Related: [[replacement_table_is_prose]], [[sibling_module_before_pricing]],
[[verify_off_the_pointed_path]], [[validate_the_control_negated]],
[[mutation_beats_coverage]], [[check_the_degenerate_model]].
