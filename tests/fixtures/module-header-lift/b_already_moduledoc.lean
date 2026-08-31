/- @dashboard
id: already_moduledoc
label: Already Has A Module Doc
phase: 1
difficulty: easy
desc: A conforming Lean-native module doc already follows the imports
---
# Already Documented

This body exists but the file already has a Lean-native module doc.
-/

import Mathlib.Logic.Basic

/-! # Already Documented

The conforming header is already here.
-/

namespace Fixture

theorem b_thm : True := trivial

end Fixture
