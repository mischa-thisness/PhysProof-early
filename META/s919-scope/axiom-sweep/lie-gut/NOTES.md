# s919 axiom sweep -- group lie-gut

Probes compiled with `bash META/s919-scope/axiom-sweep/probe.sh <file>`; output beside each probe as `<File>.out`.

## Class read first: `CompactSimpleLieGroup` (Algebra/LieGroup/CompactSimple.lean:245)
Fields: IsTopologicalGroup, CompactSpace, ConnectedSpace, T2Space, non-abelian,
`simple` = every closed, normal, *connected* subgroup is ⊥ or ⊤ (correct Lie-group notion,
admits finite centre), `noSmallSubgroups`. NO dimension / rank / Dynkin datum. So any two
compact simple Lie groups are indistinguishable by the class; SO(3) satisfies it (proved
in-tree for n = 3 without `son_simple_axiom`: so3_no_proper_normal_subgroup is pure).

## G₂ / E₈ fresh types -- SOConnectivity.lean:3246,3253,3259,3264,3272 and :3279,3286,3291,3296,3304
Probe: `ExceptionalModel.lean` (compiles, rc=0).
- `so3_compactSimple : CompactSimpleLieGroup (SpecialOrthogonalGroup 3)` -- axioms: kernel three only.
- `ExceptionalBundle` (fields = the five axiom types) inhabited by the originals (`g2_bundle`,
  `e8_bundle`, closure = the five axioms + kernel three) and by SO(3) (`so3_bundle`, kernel three).
- Verdict G₂, instTopologicalSpaceG₂, instGroupG₂, instCompactSimpleLieGroupG₂ (and the E₈ four):
  CONSISTENT_BY_CONSTRUCTION, model G₂ := E₈ := SO(3). The axioms do not say "G₂"/"E₈":
  nothing separates them from SO(3); `lieDim G₂ = lieDim SO(3)` holds by `rfl` (lieDim_g2_eq_so3).
- Verdict instT2SpaceG₂ / instT2SpaceE₈: PROVABLE_AS_STATED from the sibling axiom --
  `(instCompactSimpleLieGroupG₂).t2` has exactly the type (`example : type_of% @instT2SpaceG₂ := ...`
  compiles); closure = G₂, instTopologicalSpaceG₂, instGroupG₂, instCompactSimpleLieGroupG₂ (no T2 axiom).
  Retirement: one line `instance : T2Space G₂ := CompactSimpleLieGroup.t2` (same for E₈).

## Spin(10) block -- Physics/GUT/Spin10Model.lean:130,132,133,138,214,226,268
Probe: `Spin10Model.lean` (compiles, rc=0). Exact types checked by `type_of% @ax = <copy> := rfl`
for all seven (private `baez_huerta_commutative_axiom` reached with `open private ... from`).
- `inclSU5_Spin10 : SU5 →* Spin10`, `inclPS_Spin10 : PatiSalamGroup →* Spin10` are bare monoid homs
  (docstrings say "↪"/embedding; no injectivity anywhere). Their types are inhabited by `1`:
  `inclSU5_trivial`, `inclPS_trivial` -- closure = Spin10, Spin10.instGroup + kernel three (not the
  inclusion axioms). Verdict: DEGENERATE_TRUE (statement is "a homomorphism exists", which is trivial).
- Joint model of all seven axioms: Spin10 := SO(3) (axiom-free compact-simple instance), inclSU5 := 1,
  inclPS := 1, Baez-Huerta by `MonoidHom.one_comp` twice (`so3_model`, closure = kernel three).
  `original_bundle` (same structure inhabited by the seven originals) checks the copy.
- Spin10, Spin10.instGroup, Spin10.instTopologicalSpace, Spin10.instCompactSimpleLieGroup:
  CONSISTENT_BY_CONSTRUCTION (model SO(3); class cannot tell Spin(10) from SO(3)).
- baez_huerta_commutative_axiom: CONSISTENT_BY_CONSTRUCTION (model: trivial homs; not provable
  without it because the two homs are opaque axioms). Carries no Baez-Huerta content: it is
  satisfied by the trivial pair. Genuine Spin(10) also satisfies it for the right choice of lifts.
- Retirement warning (ExceptionalModel.lean `not_cslg_of_discrete`, kernel three): the instance
  axioms are only consistent as a package. `TopologicalSpace G₂` alone is inhabited by `⊥`, but no
  group is compact-simple in the discrete topology, so swapping one instance axiom for a cheap
  definition while keeping the CSLG axiom would make the set inconsistent.

## Matrix-group axioms + Clebsch-Gordan -- probe `MatrixGroupAxioms.lean` (compiles, rc=0)
Exact types pinned by `type_of% @ax = <copy> := rfl` (private axioms via `open private ... from`).
Carriers checked by `rfl` to be the genuine subtypes of `Matrix (Fin n) (Fin n) 𝕜`
(subspace-of-product topology).
- psu_simple_axiom (SOConnectivity.lean:2776): "simple" here is the right notion -- the
  quotient by `Subgroup.center` (the scalar n-th roots of unity), then no proper normal subgroups.
  `psu_nontrivial` (kernel three) shows PSU(n) ≠ 1 for n ≥ 2, so ⊥ ≠ ⊤ and the conclusion is not
  collapsed. TRUE: classical fact that a compact connected simple Lie group modulo its centre is
  simple as an abstract group (sketch: a non-central normal element yields, by commutators with
  elements near 1, non-central normal elements near 1; these generate a neighbourhood, hence all of
  the connected group). Citation numbers in the file docstring (Artin Ch. 9, Hall Thm 3.44) NOT
  re-verified here.
  Verdict CONSISTENT_GENUINE. In-house estimate ~1500-3000 LOC (diagonalisation is in-tree via
  expMap_surjective; need commutator-near-identity argument + SU(2)-block generation; n = 2 alone is
  ~100-200 LOC via the in-tree SO(3) simplicity and double cover).
- son_simple_axiom (SOConnectivity.lean:3164): closed + normal + *connected*, n ≥ 5. The even-n
  centre {±1} is closed, normal, disconnected, so it is excluded, as it must be. n = 4 (not simple)
  excluded by 5 ≤ n. TRUE (so(n) simple for n ≥ 5; Knapp IV / Hall Cor. 3.47).
  CONSISTENT_GENUINE. Estimate ~1500-2500 LOC (Givens infrastructure in-tree).
- su_n_simply_connected_axiom (MatrixLieGroup.lean:1245): Mathlib `SimplyConnectedSpace` of the
  genuine SU(n), n ≥ 2. TRUE (Bröcker-tom Dieck; fibration SU(n-1) → SU(n) → S^{2n-1}).
  Neither Mathlib nor the tree has π₁(S^m) = 0 (m ≥ 2) or fibration LES (Mathlib has only
  covering-map lifting, Topology/Homotopy/Lifting.lean). CONSISTENT_GENUINE, ~3000-5000 LOC.
- clebschGordan_equivariant_iso_inhabited_axiom (SU2Irreps.lean:366, namespace
  PhysProof.SU2Irreps): asserts `Nonempty (ClebschGordanEquivariantIso j1 j2)` where the type is
  `opaque ... : Type` with NO structure. Printed implementation value:
  `fun j1 j2 => default` (`default : Type` = PUnit). The statement mentions no SU(2), no tensor
  product, no equivariance; any inhabited family satisfies it (`cg_schema_has_model`, no axioms).
  Not provable inside Lean only because the kernel will not unfold an opaque.
  Verdict CONSISTENT_BY_CONSTRUCTION (model: the opaque's own body PUnit). Content-free: retiring
  honestly means giving the opaque a real body (type of SU(2)-equivariant linear isos
  V_j1 ⊗ V_j2 ≃ ⊕ V_k), est. 500-1000 LOC per the file's own estimate.

## compact_simple_classification (CompactSimple.lean:850) -- re-confirm of s918
Probe `ClassificationRecheck.lean` (copy of META/s918-scope/ym-closure-audit/scope_csc.lean,
namespace renamed; compiles rc=0): `compact_simple_classification_as_stated`, closure = kernel
three; universe-polymorphic `rfl` proof-equality against the axiom and a `type_of%` check at
universe 0 both typecheck. `HasDynkinType G τ` never mentions G; witness A₁ in ℝ¹.
Verdict DEGENERATE_TRUE (provable as stated only because the predicate ignores G).

## Summary (22 axioms)
| axiom | file:line | verdict |
|---|---|---|
| psu_simple_axiom | SOConnectivity.lean:2776 | CONSISTENT_GENUINE |
| son_simple_axiom | SOConnectivity.lean:3164 | CONSISTENT_GENUINE |
| su_n_simply_connected_axiom | MatrixLieGroup.lean:1245 | CONSISTENT_GENUINE |
| clebschGordan_equivariant_iso_inhabited_axiom | SU2Irreps.lean:366 | CONSISTENT_BY_CONSTRUCTION (content-free opaque) |
| G₂, instTopologicalSpaceG₂, instGroupG₂, instCompactSimpleLieGroupG₂ | SOConnectivity.lean:3246/3253/3259/3272 | CONSISTENT_BY_CONSTRUCTION (model SO(3)) |
| instT2SpaceG₂ | SOConnectivity.lean:3264 | PROVABLE_AS_STATED (from instCompactSimpleLieGroupG₂.t2) |
| E₈, instTopologicalSpaceE₈, instGroupE₈, instCompactSimpleLieGroupE₈ | SOConnectivity.lean:3279/3286/3291/3304 | CONSISTENT_BY_CONSTRUCTION (model SO(3)) |
| instT2SpaceE₈ | SOConnectivity.lean:3296 | PROVABLE_AS_STATED (from instCompactSimpleLieGroupE₈.t2) |
| Spin10, Spin10.instGroup, Spin10.instTopologicalSpace, Spin10.instCompactSimpleLieGroup | Spin10Model.lean:130/132/133/138 | CONSISTENT_BY_CONSTRUCTION (model SO(3)) |
| inclSU5_Spin10, inclPS_Spin10 | Spin10Model.lean:214/226 | DEGENERATE_TRUE (type inhabited by trivial hom 1) |
| baez_huerta_commutative_axiom | Spin10Model.lean:268 | CONSISTENT_BY_CONSTRUCTION (true for trivial homs) |
| compact_simple_classification | CompactSimple.lean:850 | DEGENERATE_TRUE (s918 re-confirmed) |
No axiom in this group is REFUTED. Whole group jointly consistent: G₂ := E₈ := Spin10 := SO(3),
inclusions := 1, CG opaque := PUnit, the three matrix axioms true of the genuine groups.
