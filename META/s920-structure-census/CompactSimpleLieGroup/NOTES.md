# s920 structure census — `CompactSimpleLieGroup` (PhysProof/Algebra/LieGroup/CompactSimple.lean:245)

```lean
class CompactSimpleLieGroup (G : Type*) [TopologicalSpace G] [Group G] : Prop where
  topGroup : IsTopologicalGroup G
  compact : CompactSpace G
  connected : ConnectedSpace G
  t2 : T2Space G
  non_abelian : ¬ ∀ (g h : G), g * h = h * g
  simple : ∀ (N : Subgroup G), N.Normal → IsClosed (N : Set G) →
    ConnectedSpace N → N = ⊥ ∨ N = ⊤
  noSmallSubgroups : ∃ U ∈ nhds (1 : G), ∀ H : Subgroup G, (H : Set G) ⊆ U → H = ⊥
```

Intended maths (docstring l.229-243; Knapp Def. IV.2, Bröcker–tom Dieck Def. I.3.11):
a compact, connected, non-abelian Lie group with no proper non-trivial *connected* closed
normal subgroup (finite centre allowed). Lie-ness is carried by NSS (Gleason–Yamabe: a
locally compact NSS group is a Lie group). Literature object: compact connected Lie group
whose Lie algebra is simple.

Shape: a `Prop`-valued class with NO data fields. "Subsingleton" is automatic (proof
irrelevance) and is not a degeneracy here; the census question for a predicate class is
whether it is satisfiable, and whether it picks out the right G's (holds of the
intended groups, fails on the wrong ones, does not collapse to one G up to iso).

Prior work read first: META/s919-scope/axiom-sweep/lie-gut/NOTES.md (class fields, G₂/E₈/
Spin10 = SO(3) models, compact_simple_classification DEGENERATE_TRUE).

## Findings log (appended as probes land)
