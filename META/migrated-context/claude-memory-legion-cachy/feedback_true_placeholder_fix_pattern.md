---
name: True placeholder structure-field fix pattern
description: Pattern for converting `field : True := trivial` to named opaque Prop + placeholder axiom, making hidden epistemic commitments visible
type: feedback
originSessionId: 50c1ffa1-3ef1-4270-848d-5297d2121d2f
---
**Pattern:** When a structure has `smoothField : True := trivial` (or similar), replace with an opaque placeholder Prop + a named axiom.

**Why:** CLAUDE.md §5 treats `def foo : True := trivial` as fraud. Hidden True fields in structures silently weaken downstream theorems without appearing in the axiom audit. Named opaque Props make the Mathlib-debt explicit and inventory-able in `#print axioms`.

**How to apply:** Before the structure, declare:
```
opaque FieldIsSmooth (...args...) : Prop
axiom FieldIsSmooth.placeholder (...args...) : FieldIsSmooth ...
```
Then change the field type from `True` to `FieldIsSmooth ...` and provide `:= FieldIsSmooth.placeholder _` as default.

**Evidence (session 240):** Cleaned up 6 True placeholders across 6 files in ~30 min. Structure-field audit: 5→0 critical placeholders, 47→0 tainted done proofs. New placeholders visible in axiom stratification as Level 5.

**Gotcha:** `structure-field-audit.py` regex is single-line; multi-line `∀ (ξ : H), ... True := fun _ => trivial` may not be detected. Cross-check via `.audit-db` findings for `type: true-placeholder`.

**When NOT to apply:** bare Prop fields (`field : Prop` with `@[nolint barePropField]`) are intentional design for caller flexibility; the type IS `Prop`, not `True`. Don't convert these.
