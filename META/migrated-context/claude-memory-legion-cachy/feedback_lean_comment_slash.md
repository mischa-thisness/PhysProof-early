---
name: Never use +/- in Lean comments — opens nested comment
description: The sequence +/- in a Lean comment is parsed as + followed by /- (comment opener), creating unterminated nested comments
type: feedback
---

Never write `+/-` inside Lean comments (including `/- NARRATIVE` and `/- REFERENCES` blocks). Lean parses `/-` as a comment opener even inside an existing comment, creating nested comment depth that never closes.

**Why:** Session 163 added REFERENCES blocks with experimental uncertainties like `S = 2.70 +/- 0.015`. The `/-` opened 4 nested comments in BellTest.lean, causing "unterminated comment" errors across 18 Validation files.

**How to apply:** Use `+-` instead of `+/-` for uncertainty notation in comments. E.g., `S = 2.70 +- 0.015`. This applies to all Lean comment blocks, not just REFERENCES.
