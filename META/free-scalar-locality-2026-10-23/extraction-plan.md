# Read-only acyclic locality retirement plan

Reviewed source: dependency commit 0198ef822e4d342eac2392f60fd96636f5d8dc6b.
No extraction has been performed in this task. The submitted foreign task
`lean436-scalarfield-port-2026-10-23` still owns ScalarField.lean; its fixed head
at inspection was 71174b7b648c2a111abb3ee9d7536d10ed3ff4b8. Ownership must be
coordinated explicitly before changing that file. This is not an abandonment
or takeover decision.

## Actual dependency cut

The PauliJordan chain does not need the freeScalarField constructor, its
spectral operators, Fock type, or field operators. Its direct named references
to declarations currently defined in ScalarField are exactly these 22:

- onShellEnergy, onShellEnergy_pos, onShellEnergy_contDiff, onShellEnergy_sq
- massShellDensity_pos, massShellDensity_le, massShellMeasure
- massShellEmbed, toComplexSchwartz, massShellRestrictionFn
- onShellEnergy_hasTemperateGrowth, massShellEmbed_hasTemperateGrowth,
  massShellEmbed_polynomialBound
- massShellRestrictionSchwartz, massShellRestrictionSchwartz_eq
- OneParticleSpace, massShellRestrictionFn_memLp, massShellRestriction
- massShellCoordinates
- massShellRestrictionFn_add, massShellRestrictionFn_sub,
  massShellRestrictionFn_smul

This is a lexical dependency inventory after nested-comment/string stripping,
not an elaborator-computed minimal import closure. Implicit instances and
helper dependencies must also move. A small coherent `MassShellRestriction.lean`
can retain the existing public namespace, declaration names, types and bodies:

1. Move the energy/measure/embedding/Schwartz restriction block (current
   ScalarField lines 304–693). This includes the supporting norm lower bound,
   density comparison and sigma-finite/temperate-growth/open-positive measure
   instances. The `massShell`, rest-energy and multiparticle lemmas are not
   directly needed by locality, but moving this cohesive block avoids splitting
   the same elementary mass-shell construction unnecessarily.
2. Move OneParticleSpace and its NormedAddCommGroup, InnerProductSpace,
   CompleteSpace, Star and InvolutiveStar instances (812–837). The subsequent
   second-countability/separability declarations can move with the same type
   (through 908); this is coherent but not strictly needed by PauliJordan.
   Keep ScalarFockSpace and its instances in ScalarField.
3. Move massShellRestrictionFn_memLp and massShellRestriction (940–964), then
   massShellCoordinates and its simp lemma massShellCoordinates_embed
   (1096–1112). Translation, weak-mixing, extension and density theorems may
   remain in ScalarField, using the imported declarations under the same names.
4. Move the real-linearity helper block toComplexSchwartz_zero through
   massShellRestrictionFn_smul (2755–2825). In particular sub depends on neg,
   which depends on zero/add; moving only the three direct callers is
   insufficient. The L2 linearity/Fock algebra block can remain.
5. For a short replacement at the original locality declaration, also move the
   two pure one-particle inner-product lemmas
   oneParticle_inner_sub_swap_eq_two_I_mul_im and
   oneParticle_inner_eq_swap_iff_im_eq_zero (3000–3021). They depend only on the
   OneParticleSpace inner product and complex arithmetic, not on the fields.

The conservative core imports are Mathlib, WightmanAxioms (for the actual real
SchwartzSpace4), and existing assertion utilities. It needs no Fock module,
ScalarField, or PauliJordan module. Preserve existing scoped options on moved
proofs; this task does not authorize changing them.

Replace PauliJordan's ScalarField import by MassShellRestriction plus explicit
MassShellLorentz and PoincareFourierAction imports. The latter two are used by
its actual Lorentz invariance proof and were previously supplied transitively.
Their current imports do not lead back to ScalarField. Later PauliJordan leaves
can keep their existing predecessor imports. ScalarField can then import
MassShellRestriction and PauliJordanCausalSupport without a cycle.

## Original declaration replacement

The current iff reduction is declared after the Wightman constructor. It cannot
be used before that point by importing FreeScalarLocality, because that would
reintroduce the cycle. No general CCR relocation is required. At the original
private axiom's exact statement, use a private theorem of the same name:

```lean
  intro _ _ f g hsep x hx
  have him := PauliJordan.im_massShell_inner_eq_zero_of_spacelike m hm f g hsep
  have heq := (oneParticle_inner_eq_swap_iff_im_eq_zero m hm
    (massShellRestriction m hm f) (massShellRestriction m hm g)).mpr him
  exact BoseFockSpace.segalField_comm_of_inner_eq
    (massShellRestriction m hm f) (massShellRestriction m hm g) heq hx
```

This is a proposed assembly, not a separately compiled replacement receipt.
The standalone FreeScalarLocality theorem checks the same original statement
through the existing iff and proves that no missing analytical premise remains.
Keep freeScalarField's locality field unchanged; it calls the preserved private
name. The downstream public iff and this standalone leaf may remain in place.

Replace the intentional `assert_uses_axiom_matching freeScalarField uses
"PhysProof.freeScalarField_locality_axiom"` guard at 2357 by pure-kernel guards
for the replacement and constructor. Also guard freeScalarField_isWightman and
other intended public exports, inspect their actual printed closures, update
only the relevant current status prose, and run targeted checks followed by the
integrator's full build, smoke and exact-source checks. Compare moved bodies and
types to the reviewed predecessor, including generated instance-name stability.
No scalar, positive-frequency sign, shell density, mass normalization or
finite-particle domain change is needed.

## Present evidence grade

The exact operator-locality statement is proved in the owned standalone leaf.
The original axiom remains declared and the original Wightman constructor still
uses it. This task is neither an axiom retirement nor an import refactor. Source
integration, full checks and publication remain the canonical integrator's work.
