/- @dashboard
id: quoted_import
label: Quoted Import Trap
phase: 1
difficulty: easy
desc: A later comment quotes an import at line start
---
# Quoted Import Trap

This body must land after the REAL last import, not after the quoted one.
-/

import Mathlib.Logic.Basic

/- NARRATIVE
To depend on this module a caller writes
import PhysProof.Fixture.QuotedImport
at the top of its own file.
-/

namespace Fixture

theorem i_thm : True := trivial

end Fixture
