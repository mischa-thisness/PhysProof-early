# s920 structure census — CausalSet

Structure: `class CausalSet (C : Type*) extends PartialOrder C, LocallyFiniteOrder C where [countable : Countable C]`
(PhysProof/Foundations/Pregeometry/CausalSet.lean:126).

Literature object (Bombelli-Lee-Meyer-Sorkin 1987; Surya 2019 Living Rev. Rel. §2): a set with a relation that is
reflexive, antisymmetric, transitive and locally finite (|{z : x ≼ z ≼ y}| < ∞); countability is a standard extra
assumption (implied for sprinkled / manifold-like causets, not by local finiteness alone).

## Findings log (appended as probes land)

### Probe 1 — Shape.lean (exit 0, no sorryAx)
`#print CausalSet`: parents `toPartialOrder`, `toLocallyFiniteOrder` (over the parent's preorder), field
`countable : Countable C`. No bare Prop field, no existential, no function-space field.
* `chain2_ne_anti2`, `not_subsingleton_causalSet_fin2` — `CausalSet (Fin 2)` has two distinct inhabitants
  (2-chain vs 2-antichain). [propext, Classical.choice, Quot.sound]
* They differ in the physically meaningful content, measured by the library's own API:
  `chain2_causalVolume : causalVolume 0 1 = 2`, `anti2_causalVolume : ... = 0`,
  `chain2_isLink`, `anti2_not_isLink`.
* `causalSet_eq_of_le_iff` — two CausalSet instances with the same `≤` are EQUAL ([propext, Quot.sound]):
  the LocallyFiniteOrder data has no junk freedom (Mathlib `Subsingleton (LocallyFiniteOrder α)`), countable is
  a Prop. So `CausalSet C` ≅ {locally finite partial orders on C} (for countable C) — exactly the BLMS object.
* `lightcone2d` — (1+1)-d light-cone lattice ℤ×ℤ with product order is an inhabitant;
  `lightcone2d_diamond : causalVolume (0,0) (1,1) = 4`, `lightcone2d_spacelike`: (1,0),(0,1) unrelated.

### Probe 2 — FieldsConstrain.lean (exit 0, no sorryAx)
* `no_causalSet_real`, `no_causalSet_of_uncountable` — uninhabited exactly on uncountable carriers (by design:
  "axiom 3, countability").
* `real_has_locallyFinite_partialOrder` — ℝ with discrete order IS a locally finite partial order, so
  `countable` is independent of the other two parents (not redundant, not content-free).
* `no_causalSet_rat_standard` — no CausalSet on ℚ has ℚ's standard (dense) order: local finiteness excludes the
  continuum order ([0,1]∩ℚ infinite). Control `ratDiscrete` shows ℚ itself carries a CausalSet.
* `no_causalSet_with_two_cycle` — antisymmetry excludes closed causal loops.

### Verdict: HEALTHY
Not uninhabited (except on uncountable carriers, intended), not a subsingleton, no content-free field; each of the
three advertised axioms (partial order / local finiteness / countability) provably constrains. The instance is
determined by, and only by, its causal order — the literature's object.

### Side observations (not defects of the structure)
* The file's two axioms `order_plus_number_eq_geometry : CausalSetDeterminesGeometry` and
  `bekenstein_constrains_causet_size : BekensteinConstrainsCausetSize` are over parameterless opaque Props: their
  types do not mention `CausalSet` at all, so they do not quantify over the structure and constrain nothing about
  it (consistent; statement-only). Their docstrings describe parameters (C, M, R, E) the types do not have.
* `countable` is slightly stronger than BLMS/Surya's minimal "locally finite poset" (which admits uncountable
  antichains) — a deliberate, physically harmless refinement, advertised in the docstring.
* `causalPast`/`causalFuture` need `[Fintype C]`: only finite causets get past/future sets (scope restriction).
* Consumers whose meaning is borderline sit in `LorentzianManifold` / `FaithfulEmbedding` (FaithfulEmbedding.lean:113,136;
  already flagged s647/s859: `floorSpacetime`, volume ≡ 0), not in CausalSet.
