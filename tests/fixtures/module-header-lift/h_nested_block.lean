/- @dashboard
id: nested_block
label: Balanced Nested Block
phase: 1
difficulty: easy
desc: Body carries balanced @experiment and PLAIN sub-blocks
---
/- @experiment
- name: fixture_measurement
  value: 1.5
  unit: "eV"
-/

/- PLAIN
An analogy for the reader.
confidence: 70
breaks: The analogy drops the nesting.
-/

# Balanced Nest

The two sub-blocks above balance perfectly, but they are structured data and
must not be relocated with the prose.
-/

import Mathlib.Logic.Basic

namespace Fixture

theorem h_thm : True := trivial

end Fixture
