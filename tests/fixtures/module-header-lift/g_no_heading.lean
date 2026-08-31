/- @dashboard
id: no_heading
label: Body Without A Heading
phase: 1
difficulty: easy
desc: Body has no markdown heading and must still lift
---
This body opens with a paragraph, not a heading -- the module doc opener
therefore stands on its own line.

The measured value is 3.4 +0.7 -0.6 in natural units, which is safe.
-/

import Mathlib.Logic.Basic

namespace Fixture

def g_def : Nat := 2

theorem g_thm : True := trivial

end Fixture
