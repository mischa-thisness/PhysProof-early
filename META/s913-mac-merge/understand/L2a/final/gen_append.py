#!/usr/bin/env python3
"""Generate Stones.append.lean (the block to insert into OURS' StonesTheorem.lean after
`end StoneChecksB`, OURS line 3754) and probe/StonesTheorem.merged.lean (OURS + block) for a
full-file compile.  Verbatim extraction by line range from the THEIRS blobs; every departure
from THEIRS' text is listed in MODS."""
import pathlib
U = pathlib.Path('/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/understand/L2a')
T = (U/'Stones.THEIRS.lean').read_text().split('\n')
O = (U/'Stones.OURS.lean').read_text().split('\n')
B = (U/'BGU.THEIRS.lean').read_text().split('\n')
def rng(L, a, b): return '\n'.join(L[a-1:b])

MODS = []
OLD = "norm_offDiagOpB_sub_unbOpB_sq E (g i) f (hg i) (hgb i) hf hx"
NEW = "norm_offDiagOpB_sub_unbOpB_sq E f (g i) hf (hg i) (hgb i) hx"
bgu = rng(B, 623, 640)
assert bgu.count(OLD) == 1
bgu = bgu.replace(OLD, NEW)
MODS.append(("BGU.THEIRS 640", OLD, NEW))

# THEIRS' proof of eq_of_generator_eq (1334-1379) as an example
uniq = rng(T, 1334, 1379)
OLD2 = "theorem eq_of_generator_eq (G K : StronglyContUnitaryGroup H)"
NEW2 = "example (G K : StronglyContUnitaryGroup H)"
assert uniq.count(OLD2) == 1
uniq = uniq.replace(OLD2, NEW2)
MODS.append(("Stones.THEIRS 1334", OLD2, NEW2))

# THEIRS' proof of the retired-axiom statement (3271-3290) as an example
bij = rng(T, 3271, 3290)
OLD3 = "theorem stones_theorem_bijection_nontrivial_axiom\n"
NEW3 = "example\n"
assert bij.count(OLD3) == 1
bij = bij.replace(OLD3, NEW3)
MODS.append(("Stones.THEIRS 3271", OLD3.strip(), NEW3.strip()))

HEADER = '''/-! ## The Mac line's Borel-grade Stone construction (sessions 913m, 914m)

Sessions 913m and 914m of the Mac seat (commits `68b72f3cb`, `3af4a3c40` on the sourcehut line)
retired `stones_theorem_bijection_nontrivial_axiom` independently of section `StonePortB` above.
The two lines were merged with main's declarations canonical. This section carries every
declaration of the Mac line that main lacked, under the Mac line's names and with its proofs, and
ties each object to main's.

* **The same objects.** `BorelPVM.expOp` and `BorelPVM.unitaryGroup` ARE `BorelPVM.stoneOpB` and
  `BorelPVM.stoneGroupB` (`expOp_eq_stoneOpB`, `unitaryGroup_eq_stoneGroupB`, both `rfl`), so the
  `expOp_*` lemmas, `unitaryGroup_quotient_tendsto` and `mem_unitaryGroup_generator_domain` have
  the statements of main's `stoneOpB_*`, `tendsto_stoneGroupB_diffQuot` and
  `generator_stoneGroupB_domain`. `stoneQuotFun_L2` is main's measure-generic
  `stoneQuotFun_L2_tendsto` at the scalar spectral measure; `unitaryGroup_quotient_eq` is main's
  `stoneGroupB_diffQuot_eq_offDiagOpB` with another proof of the symbol bound;
  `StronglyContUnitaryGroup.hasDerivAt_apply` has the statement of `hasDerivAt_orbit`;
  `stones_theorem_forward_nativeBorel` is the existential form of `stonesEquivB_generator`.
  Each identification is checked below.
* **Content main lacked.** `BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2` (scalar `L²` convergence of
  the symbols gives strong convergence of the bounded calculus to the unbounded one);
  `UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension` (a self-adjoint operator has no
  proper symmetric extension), and through it a second proof of the generator identification:
  `BorelPVM.unitaryGroup_generator` obtains the inclusion of the generator's domain in the
  second-moment domain from maximality, where `BorelPVM.generator_stoneGroupB` uses Fatou;
  `StronglyContUnitaryGroup.hasDerivAt_apply_generator` (the orbit equation with derivative
  `i A (U(t) x)`).
* **Controls.** On the private scalar phase groups `scalarPhaseGroup a` (`U(t) = e^{iat}` on `ℂ`):
  `StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne` (equal generator DOMAINS do not
  determine the group) and `exists_full_domain_nonzero_generator` (the generator of `e^{it}` sends
  `1` to `1`: sign convention). `scalarPhaseGroup 0` and `scalarPhaseGroup 1` are main's
  `trivialGroup` and `phaseGroup`.

Both lines declared `StronglyContUnitaryGroup.eq_of_generator_eq`, `generator_injective` and
`BorelPVM.norm_offDiagOpB_sub_unbOpB_sq` with the same statement; main's declarations stand. The
last has main's argument order, which is the one edit to the Mac text in this section (inside
`offDiagOpB_tendsto_unbOpB_of_L2`, which the Mac line kept in `BorelGradeUnbounded.lean` and which
lives here because main's `norm_offDiagOpB_sub_unbOpB_sq` does). The Mac line's proofs of
uniqueness and of the bijection are kept as kernel-checked `example`s at the end. -/

section StoneNativeBorelMac
'''

IDENT = '''/-! ### The Mac line's objects are main's (identification) -/

namespace BorelPVM

/-- The Mac line's operator `expOp` IS main's `stoneOpB`: both are `offDiagOpB` at `e^{itλ}` with
bound `1`, and differ only in the proof term of the bound. -/
theorem expOp_eq_stoneOpB (E : BorelPVM H) (t : ℝ) : expOp E t = stoneOpB E t := rfl

/-- The Mac line's group `unitaryGroup` IS main's `stoneGroupB`. -/
theorem unitaryGroup_eq_stoneGroupB (E : BorelPVM H) : unitaryGroup E = stoneGroupB E := rfl

-- Each generator theorem proves the other's statement.
example (E : BorelPVM H) :
    (unitaryGroup E).generator = unbOperatorB E idℂ idℂ_measurable := generator_stoneGroupB E
example (E : BorelPVM H) :
    (stoneGroupB E).generator = unbOperatorB E idℂ idℂ_measurable := unitaryGroup_generator E
example (E : BorelPVM H) (x : H) :
    x ∈ (unitaryGroup E).generator.domain ↔
      Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := generator_stoneGroupB_domain E x
example (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Filter.Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (unbOpB E idℂ idℂ_measurable x)) :=
  tendsto_stoneGroupB_diffQuot E hx
example (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Filter.Tendsto (fun t => ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂(scalarPVMMeasureB E x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) :=
  stoneQuotFun_L2_tendsto _ ((mem_unbDomainB_idℂ_iff E x).mp hx)
example (t s : ℝ) : ‖expFun t s‖ = 1 := expFun_norm_one t s
example (E : BorelPVM H) (t : ℝ) (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x) =
      offDiagOpB E (stoneQuotFun t) (stoneQuotFun_continuous t).measurable
        (stoneQuotFun_bdd t).choose_spec x := by
  rw [unitaryGroup_eq_stoneGroupB, stoneGroupB_diffQuot_eq_offDiagOpB]
  exact congrArg (fun T : H →L[ℂ] H => T x)
    (offDiagOpB_bound_irrel E (stoneQuotFun t) _ _ _ _)

#check @expOp_eq_stoneOpB
#check @unitaryGroup_eq_stoneGroupB

end BorelPVM

-- `hasDerivAt_apply` has the statement of main's `hasDerivAt_orbit`.
example (G : StronglyContUnitaryGroup H) (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • (G.U t).toClm (G.generator.toFun x)) t := G.hasDerivAt_orbit x t

-- The Mac line's scalar phase controls are main's `trivialGroup` and `phaseGroup`.
example : scalarPhaseGroup 0 = StronglyContUnitaryGroup.trivialGroup := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  apply UnitaryOp.ext'
  ext
  simp [scalarPhaseGroup, StronglyContUnitaryGroup.trivialGroup, UnitaryOp.one, expFun]
example : scalarPhaseGroup 1 = StronglyContUnitaryGroup.phaseGroup := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  apply UnitaryOp.ext'
  ext
  simp [scalarPhaseGroup, StronglyContUnitaryGroup.phaseGroup,
    StronglyContUnitaryGroup.phaseUnitary, expFun, mul_comm]

-- Any group with generator `A` is the value of main's bijection at `A`; in particular the
-- witness of `stones_theorem_forward_nativeBorel` is.
example [Nontrivial H] (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint)
    (G : StronglyContUnitaryGroup H) (hG : G.generator = A) : G = stonesEquivB ⟨A, hsa⟩ :=
  StronglyContUnitaryGroup.eq_of_generator_eq _ _ (hG.trans (stonesEquivB_generator ⟨A, hsa⟩).symm)

-- An equivalence with the generator-agreement clause is `stonesEquivB`: the `Φ` of
-- `StonesBijectionNontrivialProperty` is unique, so both lines' proofs build the same map.
example [Nontrivial H]
    (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H)
    (hΦ : ∀ A, (Φ A).generator = A.val) : Φ = stonesEquivB :=
  Equiv.ext fun A => StronglyContUnitaryGroup.eq_of_generator_eq _ _
    ((hΦ A).trans (stonesEquivB_generator A).symm)
'''

parts = [HEADER]
parts.append('/-! ### The orbit equation on the generator domain (Mac session 913m) -/\n')
parts.append(rng(T, 1287, 1324))                     # namespace StronglyContUnitaryGroup; hasDerivAt_apply; hasDerivAt_apply_generator
parts.append('\n' + rng(T, 1387, 1392) + '\n')       # 4 #check lines; blank; end StronglyContUnitaryGroup
parts.append(rng(T, 1453, 1579) + '\n')              # controls
parts.append('/-! ### Scalar `L²` convergence gives strong convergence (Mac session 914m)\n\n'
             'In the Mac line this lemma sat in `BorelGradeUnbounded.lean`, next to its own copy of\n'
             '`norm_offDiagOpB_sub_unbOpB_sq`; here it follows main\'s copy (section `StonePortB`). -/\n\n'
             'namespace BorelPVM\n\nopen Filter\n')
parts.append(bgu)
parts.append('\n#check @offDiagOpB_tendsto_unbOpB_of_L2\nassert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2\n\nend BorelPVM\n')
parts.append(rng(T, 2967, 3206) + '\n')              # /-! ### Stone's construction directly from a Borel PVM ... assert_pure_kernel stones_theorem_forward_nativeBorel
parts.append(IDENT)
parts.append('''/-! ### The Mac line's proofs of the two statements both lines proved

Kept as `example`s: main's `StronglyContUnitaryGroup.eq_of_generator_eq` and
`stones_theorem_bijection_nontrivial_axiom` are the declarations; these are the Mac line's
derivations of the same statements (uniqueness through the cross overlap `⟪G(t)x, K(t)x⟫`; the
bijection through `Equiv.ofBijective` on the generator map). -/

namespace StronglyContUnitaryGroup

''')
parts.append(uniq)
parts.append('\n\nend StronglyContUnitaryGroup\n')
parts.append(bij)
parts.append('''
/-! ### Guards for the Mac line's declarations -/

assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply_generator
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.generator_injective
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
#check @StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
#check @StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
assert_pure_kernel PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
assert_pure_kernel PhysProof.BorelPVM.expOp_eq_stoneOpB
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB

end StoneNativeBorelMac
''')
block = '\n'.join(parts)
(U/'final'/'Stones.append.lean').write_text(block)
(U/'final'/'MODS.txt').write_text('\n'.join(f'{w}:\n  - {a}\n  + {b}' for w, a, b in MODS) + '\n')

# merged full file: OURS 1..3754, blank, block, OURS 3755..end
assert O[3753] == 'end StoneChecksB', O[3753]
GUARDS = """-- Mac line (session 914m): the retired axiom is not an axiom of the unconditional theorem.
assert_not_axiom PhysProof.stones_theorem_unconditional uses
  PhysProof.stones_theorem_bijection_nontrivial_axiom
"""
(U/'final'/'Stones.guards.lean').write_text(GUARDS)
assert O[4237] == 'assert_pure_kernel PhysProof.spectralUnitaryGroup_eq_stoneUnitaryB', O[4237]
assert O[4238] == 'end PhysProof', O[4238]
merged = ('\n'.join(O[:3754]) + '\n\n' + block + '\n'.join(O[3754:4238]) + '\n' + GUARDS
          + '\n'.join(O[4238:]))
(U/'final'/'StonesTheorem.merged.lean').write_text(merged)
print('append block lines:', len(block.split('\n')), ' merged lines:', len(merged.split('\n')))
