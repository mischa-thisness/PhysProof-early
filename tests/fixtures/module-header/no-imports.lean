/-! # A module with no imports at all

One-line answer: the position rule must not fall over when there is nothing to
measure the offset from.

## Main definitions  `zero`
## Main results      `zero_lt_one` — zero is below one
## Why this matters  `start = (import_last or 0)` is the only branch of
                     `_position` that no fixture reached; every other fixture in
                     this corpus opens with an `import`
## Where it breaks   0 of 405 real files lack imports, so this branch has no
                     corpus impact today — it is covered because an untested
                     branch in the position rule is a latent wrong verdict, not
                     because it is currently wrong

Provenance: s894, lei A5
-/

theorem zero_lt_one : (0 : Nat) < 1 := by decide
