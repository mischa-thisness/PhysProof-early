# s919 axiom sweep — group fock-fermion-dual

Subject: the private quartet in `PhysProof/Physics/QFT/FreeField/FockSpace.lean`
- `fermionDualMapExt` (data axiom, line 1734)
- `fermionDualMapExt_ιMulti` (line 1740)
- `fermionDualMapExt_add` (line 1746)
- `fermionDualMapExt_smul` (line 1752)

## Step 1 — construction (standalone, Mathlib-only imports) — COMPILED

`META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualConstruct.lean` (2.4 s).

Trick: a conjugate-linear map into `W` is a ℂ-linear map into `ConjTarget W`
(= `W` with `Module.compHom W (starRingEnd ℂ)`). `g ↦ ιMulti (innerₛₗ ℂ ∘ g)` is a
ℂ-AlternatingMap into the twisted target (additivity: `map_add`; scalar: `innerₛₗ`'s
`map_smulₛₗ` produces `conj c`, which IS the twisted action; alternating: equal
inputs give equal `innerₛₗ` images, so `ιMulti` vanishes). The ordinary linear
universal property `exteriorPower.alternatingMapLinearEquiv` then gives the map.
No semilinear universal property needed; ~60 LOC, not the ledger's ~700.

Theorems (statements verbatim with constant replaced by `fermionDualMapExt'`):
`fermionDualMapExt'_ιMulti`, `fermionDualMapExt'_add`, `fermionDualMapExt'_smul`,
plus `eq_fermionDualMapExt'_of_spec` (uniqueness: any F with the three properties
equals the construction). `#print axioms` for all five: [propext, Classical.choice, Quot.sound].

## Step 2 — tie to the ORIGINAL axioms — COMPILED

`META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualTieOriginal.lean` (4 s; imports
`PhysProof.Physics.QFT.FreeField.FockSpace`, `open private ... from` that module).

A `run_cmd` meta check takes each private axiom's ELABORATED type, replaces the constant
`fermionDualMapExt` by `FermionDualSweep.fermionDualMapExt'`, and compares with the
theorem's elaborated type. Result: all three `==` (structural); the data axiom's type is
`==` the definition's type. Level params `[u]` on both sides.

Live form `PhysProof.fermionDualMapExt_eq_construction`: from the three axioms, the axiom
constant equals the construction pointwise (closure = kernel three + the quartet, as
expected). So the quartet is uniquely determined and is NOT underdetermined/degenerate:
retiring it to the construction is semantically invisible downstream.

## Consumers (all inside FockSpace.lean; the quartet is private)

Direct references (line of the consuming declaration):
`fermionExteriorInner` 1760 (def), `fermionExteriorInner_ιMulti` 1779 (`_ιMulti`),
`fermionDualMapExt_zero` 1818 (`_add`), `fermion_pairingDual_conj` 1841 (all three +
`_zero`), `fermionExteriorInner_add_left/_smul_left/_add_right/_smul_right` 1936-1970,
`fermionExteriorInner_sum_left/_sum_right` 1982/1997 (`_zero`), `fermionSectorCore` 2250
(fields `add_left`/`smul_left`/`conj_inner_symm`/`re_inner_nonneg`/`definite`), and
transitively the whole fermionic tower (`FermionNParticleSpace`, `FermiFockSpace` and its
instances, `creation`, `annihilation`, `car`, `vacuum`, `pauli_exclusion`; s803 census: 74
carriers). Out-of-file mentions are prose only: `Axioms/MathLibDebt.lean:1015-1040`
(ledger entry incl. retirement plan "~700 LOC AntiExteriorDual.lean" — now ~60 LOC),
`Util/AxiomCarriers.lean:307,469` (comments), `tests/honesty-fraud-corpus/...fixture.lean:49`
(comment).

## Step 3 — drop-in retirement test — COMPILED (exit 0, 0 errors, 34 s)

`META/s919-scope/axiom-sweep/fock-fermion-dual/FockSpaceRetired.lean` = verbatim copy of
`FockSpace.lean` (imports its dependencies, NOT FockSpace itself) with the 26-line quartet
block (orig. lines 1729-1754) replaced by a 64-line block: private `FermionConjTarget`
(+ two private instances), private `fermionDualAlt`, private `noncomputable def
fermionDualMapExt`, and private THEOREMS `fermionDualMapExt_ιMulti/_add/_smul` with the
SAME names and statements. Zero edits to any consumer. Lakefile leanOptions replicated
(autoImplicit/relaxedAutoImplicit false, maxSynthPendingDepth 3, maxHeartbeats 500000).

`#print axioms` in the retired copy:
- `PhysProof.FermiFockSpace.car`            -> [propext, Classical.choice, Quot.sound]
- `PhysProof.FermiFockSpace.pauli_exclusion` -> [propext, Classical.choice, Quot.sound]
- `PhysProof.FermiFockSpace`                -> [propext, Classical.choice, Quot.sound]
i.e. retiring the quartet makes the fermionic Fock tower kernel-pure.

Ledger state now (`.axiom-stratification.json`): `_add`, `_smul` are L2 (listed in
`mathlibDebtItems`, MathLibDebt.lean:1015-1016); the data axiom and `_ιMulti` are L4
"Unclassified" — the two `fermionDualMapExt*` YM release-audit blockers STRATEGY.md cites (s911).

## Step 4 — baseline comparison — COMPILED (exit 0, 0 errors, 36 s)

`META/s919-scope/axiom-sweep/fock-fermion-dual/FockSpacePristineCopy.lean` = verbatim copy
with the same option lines, no other change. Its `#print axioms` for `FermiFockSpace.car`,
`.pauli_exclusion`, `FermiFockSpace` = kernel three + exactly the quartet. The normalised
warning multisets of pristine vs retired copies are IDENTICAL (48 linter warnings each,
all pre-existing: unusedSimpArgs / unusedSectionVars / one reducible-class note), so the
retirement introduces no new warning. Logs: `fockpristine.out`, `fockretired.out`.

Patch for the orchestrator (not applied; `git apply --check` passes against HEAD's file):
`META/s919-scope/axiom-sweep/fock-fermion-dual/retire-fermionDualMapExt.patch`
(one hunk, -26/+63 lines, at FockSpace.lean:1729).

## VERDICTS

| axiom | line | verdict |
|---|---|---|
| `fermionDualMapExt` | 1734 | CONSISTENT_BY_CONSTRUCTION (model: `alternatingMapLinearEquiv (fermionDualAlt h n)` into the conjugate module) |
| `fermionDualMapExt_ιMulti` | 1740 | CONSISTENT_BY_CONSTRUCTION (same model; statement proved with constant replaced, `==` checked) |
| `fermionDualMapExt_add` | 1746 | CONSISTENT_BY_CONSTRUCTION (same) |
| `fermionDualMapExt_smul` | 1752 | CONSISTENT_BY_CONSTRUCTION (same) |

Not REFUTED (a model exists), not DEGENERATE (uniqueness theorem: the three properties
determine the map; on generators the induced form is the Gram determinant). The
characterising statements cannot be "provable as stated" while the constant is an opaque
axiom; once the data axiom is replaced by the definition they are theorems (drop-in copy).

## What retirement changes (follow-ups for whoever applies the patch)
- FockSpace.lean: apply patch. Stale prose to fix: module header lines 59-64 and 122-127
  ("named private axioms (... the `fermionDualMapExt` extension family)"), 1606-1608
  ("This is sorry'd because Mathlib lacks semilinear exterior power maps" — was already
  stale: it was axiomatized, not sorry'd), 1679-1726 "Mathlib gap" docstring (claims a
  semilinear universal property or 600-800 LOC are needed; the conjugate-module trick
  needs neither).
- `PhysProof/Axioms/MathLibDebt.lean:1015-1041`: remove `"fermionDualMapExt_add"`,
  `"fermionDualMapExt_smul"` and their comment block (plan said ~700 LOC
  `AntiExteriorDual.lean`; actual ~60 LOC in place). `mathlibDebtCount` drops by 2.
- `PhysProof/Util/AxiomCarriers.lean:307,469` comments; `docs/STRATEGY.md:36` (the two
  unclassified `fermionDualMapExt*` YM blockers disappear); `.axiom-stratification.json`
  regenerated by tooling. Fixture comment `tests/honesty-fraud-corpus/totalised_operator_axiom_fixture.lean:49` is prose only.
- After retirement the remaining FockSpace axiom is `bosonGramPerm_cons_laplace` (line 784).

## Instrument control (appended to FermionDualTieOriginal.lean, recompiled)
The substitute-and-compare check rejects a mismatched pair (ιMulti axiom vs `_add`
theorem: `==` false, defeq false) and rejects the unsubstituted axiom type (`==` false),
so its three positive `==` results are not vacuous.
