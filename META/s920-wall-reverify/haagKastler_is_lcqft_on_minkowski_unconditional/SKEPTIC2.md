# SKEPTIC 2 — haagKastler_is_lcqft_on_minkowski_unconditional (LCQFT.lean:587)

Verdict under review: PROVABLE_AS_STATED_DEGENERATE (+ reclassification + restatement sketch (B) `LocCovAlgQFT`).

## S2-1 — reproduction of the four original probes (skeptic2/P1..P3, all exit 0)

Copied P1_degenerate, P1b_typematch, P2_canonical, P3_restatement into skeptic2/ and recompiled with
probe.sh (oleans of LCQFT/CausalMixin dated Oct 6 17:45; sources last touched s905 / s799, no working-tree
diff under PhysProof/Physics/QFT/Axioms/). All four exit 0; every `.out` is byte-identical to the original
agent's. The only `sorryAx` anywhere is in `#print axioms haagKastler_is_lcqft_on_minkowski_unconditional`
itself (P1b), as expected. Re-read the statement and definitions independently: `GlobHypSpacetime`
(carrier, dim, two placeholder-default Props), `LocMorphism`, `LocCovQFT`, `LocCovQFTTheory`
(einsteinCausality = synTaut `push f₁ a₁ = push f₁ a₁`; timeSlice keyed on `IsCauchyMorphism`). The live
conclusion has no hypothesis about `A` beyond the codomain type `A.algebra M_Mink`; no field, instance or
binder can make it false. Core verdict (degenerately provable, ↔ True, drop-in type) CONFIRMED.
Also noted: the in-file comment (s649) already records the same PEmpty witness and "DO NOT CLOSE AS STATED";
the verdict is a re-confirmation, not a new discovery.

## S2-2 — the restatement sketch (B) is itself DEGENERATE under the current timeSlice (skeptic2/S2_timeslice_commutes.lean, exit 0)

The verdict says of P3: "the restated theorem is not degenerate and the axiom carries the weight". REFUTED
in the check-the-degenerate-model sense. The known audit finding U46__audit-009 (META/audit-2026-09-03,
confirmed; not mentioned in the verdict) shows `IsCauchyMorphism` reduces to nonempty image under the four
placeholder axioms, so `timeSlice` forces `canonicalEmbed A O` surjective for every nonempty region O.
Combined with P3's causally keyed `causalEinstein` on the two spacelike points {0}, {(0,1,0,0)}:

- `embed_surj` (re-derivation of U46-009): every nonempty-region embedding is surjective.
- `LocCovAlgQFT_minkowski_commutative`: EVERY inhabitant of P3's `LocCovAlgQFT` has a COMMUTATIVE global
  Minkowski algebra (`∀ a b, mul a b = mul b a`). So the structure admits no quantum (non-commutative)
  theory at all; P3's `natConstAlg` (constant ℕ, +) is a typical inhabitant, not an accident.
- Exact characterisation `HKLoc_iff_GlobComm`: over P3's `LocCovMulQFT` (all fields but causalEinstein),
  the restated wall (canonical-net HK locality) ↔ the global Minkowski algebra is commutative. Both sides
  are informative: `natMul_GlobComm` (constant ℕ) holds, `fmMul_not_GlobComm` (constant FreeMonoid Bool,
  P3's mutant) fails. So P3's mutant control shows only that the restated wall rules out non-commutative
  global algebras — it is "A(Minkowski) is classical", not Haag–Kastler locality.
- `no_freeMonoid_LocCovAlgQFT`: no LocCovAlgQFT has global algebra FreeMonoid Bool with concatenation.
- `range_keyed_forces_commutative`: the in-file TODO's range-keyed variant forces commutativity of A(N) for
  EVERY spacetime N with two distinct points (not merely "timelike observables commute", as the verdict says).
- Closures: sep_pts [propext, Classical.choice, Quot.sound]; all others that plus the four LCQFT
  placeholders. No sorryAx.

Consequence for the reclassification: the verdict's "new referent" (multiplicative layer + causally keyed
Einstein causality) is INCOMPLETE. Without the U46-009 repair of `IsCauchyMorphism` / `timeSlice`, landing
option (B) would give a sorry-free restated wall that holds only over classical theories — a fresh degenerate
companion. The referent must be: mul layer + causal Einstein causality + a contentful Cauchy predicate
(so bounded-region embeddings are provably NOT Cauchy). Whether the repaired structure then has a
non-commutative inhabitant: UNCHECKED (no such functor built).

## S2-3 — the u = 1 sentence is inaccurate (skeptic2/S1_universe.lean, exit 0)

Verdict: "At u = 1 the canonical net does not fit, so there only constant or empty witnesses can inhabit it."
- `#check_failure` (recorded): the verdict's OWN constant witness `subalg := fun _ => A.algebra M_Mink` also
  fails at u = 1 (Type 1 vs Type). So "constant" witnesses in the verdict's sense do NOT fit at u = 1 either.
- `live_nonconstant_witness_u1`: a non-constant, non-empty witness `subalg O := PLift O.Nonempty`
  (inclusion via `Set.Nonempty.mono`, embedding constant at any `a₀ : A.algebra M`) closes the live
  statement at u = 1. Instantiated at `unitTheory1 : LocCovQFTTheory.{1}` (algebra PUnit.{2}) and
  `boolSpace1` (carrier ULift Bool); `nonconstant_family` shows it is empty at ∅, inhabited at univ.
- Correct phrasing: at u ≥ 1 no witness built from A's (Type u) algebras fits; only Type-0 families do.
  Closures: [propext, Classical.choice, Quot.sound, CausallyConvexM.placeholder, PreservesOrientationM.placeholder]
  (nonconstant_family: propext + the two GlobHyp placeholders). No sorryAx. Does not affect the verdict.

## S2-4 — companion clauses (skeptic2/S3_companion.lean, exit 0)

`haagKastler_is_lcqft_on_minkowski_causal`, `canonical_covariance`, `canonicalIncl_refl`: closure
[propext, Classical.choice, Quot.sound, + four LCQFT placeholders], no sorryAx — the "sorry-free" claim
holds. Caveat (from U46-009, not the verdict): that companion is proved over a structure whose every
inhabitant has A(O) ↠ A(Minkowski) for every nonempty O, so it is not about genuine local nets either.

## S2-5 — other checks

- `lcqft_to_hkTheory_recovery` does not exist anywhere in PhysProof/ (grep: only the two LCQFT.lean
  mentions). The verdict's "the in-file NOTE ... is stale" is half right: the Lorentzian/causal layers
  exist (s799 mixin, s905 LorentzianGlobHypSpacetime), but the bridge is absent, not "opaque/axiom". The
  s799 docstring update already names the multiplication layer as the one remaining blocker, so the
  verdict's "named referent changes" is largely already in the file.
- Physics claim on the free field (Pauli–Jordan commutator): remains UNCHECKED, as the verdict says.

## Skeptic 2 conclusion

Core verdict PROVABLE_AS_STATED_DEGENERATE: NOT refuted (reproduced, all probes exit 0, identical output).
Reclassification direction (off the proof ladder; needs restatement; owner decision; do not land): follows.
Corrections: (1) restatement (B) as sketched is degenerate — it forces commutative global algebras because
of the known timeSlice defect (U46-009); the referent must include the Cauchy-predicate repair; (2) the
u = 1 "only constant or empty witnesses" sentence is wrong; (3) the range-keyed TODO is worse than stated
(forces full commutativity on every ≥2-point spacetime).
