/-
Mirror of the `cut` definition in PhysProof/Targets/HolographicEntropyCone.lean
(PhysProof commit ba5f0cd1e, lines 413-421 and the enclosing namespace). Only the
imports that the definition needs are kept; the definition text is verbatim. The
source file's unused section variable `{ι : Type*} [DecidableEq ι]` (line 123) is
omitted, so the universe parameter is named `u_1` here instead of `u_2`.
-/
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Lattice.Lemmas
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Tactic

namespace PhysProof.Targets.HolographicEntropyCone

section GraphMinCut

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- Unit-weight cut of a finite simple graph: the number of edges with one
endpoint in `S` and the other outside it (counted as ordered crossing pairs
from `S` to `Sᶜ`). -/
noncomputable def cut (G : SimpleGraph V) [DecidableRel G.Adj] (S : Finset V) : ℝ :=
  ∑ u ∈ S, ∑ v ∈ Sᶜ, if G.Adj u v then (1 : ℝ) else 0

end GraphMinCut

end PhysProof.Targets.HolographicEntropyCone
