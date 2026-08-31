/- @dashboard
id: nested_hazard
label: Nested Comment Hazard
phase: 1
difficulty: easy
desc: Asymmetric uncertainty in the body opens a sub-comment
---
# Nested Hazard

The measured value is 3.4 +0.7/-0.6 in natural units, and that slash-dash
opens a nested Lean comment which this body never closes.
-/

import Mathlib.Logic.Basic

namespace Fixture

theorem c_thm : True := trivial

end Fixture
