---
name: unread-surface-two-failures
description: "s763 — authoring against a surface you have not opened fails two ways: invented cross-surface anchors (caught only by a hard resolve-every-link gate) and misread instrument output (a findings-only report makes a CLEAN file look UNSCANNED)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f14a7d4a-d90c-4c64-be99-e1f68a02e03f
  modified: 2026-07-30T14:21:08.379Z
---

**s763** — two errors an hour apart, same root: writing confidently about a
surface I had not actually opened. Both were caught by gates, neither by care.

**Failure 1 — invented cross-surface anchors.** I wrote
`#a1-alphabetization-closure` and `#isaware` into a new glossary entry. Neither
exists; the real slugs are `#alphabetizer` and `#isaware-predicate`. The names
were plausible, derived from the concept rather than from the file.
`check-glossary-coverage.py` is a HARD gate on link resolution and caught both.

**Failure 2 — misread instrument output.** `detect-measurement-hygiene.py`
appeared not to scan my 7 new `Measurement` records: grepping its report for the
filename returned nothing. It scanned them fine. The report enumerates
**findings only**, so a clean file is invisible by construction. I was one
command from publishing "the scanner has a gap" as a defect. The check that
distinguishes clean-from-unscanned is the **denominator** (`records_parsed` went
257 → 264, exactly +7), not a filename grep.

**Why:** both are the same epistemic move — asserting the contents of a surface
from a model of it instead of a read of it. The distinctive thing is that
*neither* was caught by being careful; care produced the errors. Gates caught
them, which is an argument for building the gate before the content.

**How to apply:**
1. Before writing any `#anchor`, `href`, module path, or declaration name that
   points at another file, **grep the target file for it**. One command.
   Cross-surface references are where confident authoring silently breaks — same
   class as the s744 lean-ref linking bugs.
2. When an instrument seems to have missed your input, check its **denominator
   before its findings**. Absence from a findings list is not absence from the
   scan. Compare `records_parsed` / `files_scanned` / `nodes` before and after.
3. If a surface has no resolve-every-reference gate, that is a gap worth filing,
   because the failure mode is silent and confident.

Distinct from [[new-detector-first-run]] (that is about a NEW detector's first
run measuring the detector). This is about reading an ESTABLISHED instrument's
output correctly, and about references into files you did not open. Related:
[[lean-ref-linking-2026-07-27]], [[docstring-is-a-proposition]] — that one is
false prose on correct proofs; this one is unchecked reads of other surfaces.
Same session, two shapes, six self-corrections between them.
