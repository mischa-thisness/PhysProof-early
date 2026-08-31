/- @dashboard
id: fx_prose_decl
desc: fixture
-/
/- NARRATIVE
The two lines below are PROSE inside a comment block, and each begins at
column zero with a word the scanners key on. A raw-line scan reads them as a
real declaration and a real import, which places the first declaration ABOVE
the module header and misclassifies this conforming file as PRESENT_LATE.
Both are copied in shape from the live corpus: CommonModel.lean line 101 and
CechSetCohomology.lean line 53.

theorem here is decidable finite combinatorics, not a declaration — this
sentence begins at column zero and must be ignored.

import graph reasoning is what this module is about — so must this one.
-/
import Mathlib.Data.Real.Basic

/-! # Prose that looks like code

One-line answer: comment prose beginning with `theorem` or `import` is not code.

## Main definitions  `proseIsNotCode`
## Main results      `proseIsNotCode_holds` — the file still conforms
## Why this matters  the scanners must consult comment spans, not raw lines
## Where it breaks   a `--` line comment opening with `theorem` is out of scope

import graph reasoning is discussed here, after the real imports — a raw scan
moves `import_last` onto this line, exactly as in CechSetCohomology.lean:53.

Provenance: s892, lei-b verification must-fix 1 and 2
-/

theorem proseIsNotCode_holds : (0 : Nat) < 1 := by decide
