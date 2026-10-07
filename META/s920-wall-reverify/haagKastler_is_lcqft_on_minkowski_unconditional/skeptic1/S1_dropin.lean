import PhysProof.Physics.QFT.Axioms.LCQFT
set_option autoImplicit false

/-! S1 (skeptic 1): the degenerate witness proves the live constant's OWN type, read off
the constant with `type_of%` (no restatement typed by hand), at every universe; and the
sorry'd constant is propositionally equal to the degenerate proof (proof irrelevance),
so they are proofs of one and the same Prop. -/

open PhysProof.LCQFT

universe u

theorem s1_dropin :
    type_of% @PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional.{u} :=
  fun _ _ => ⟨⟨fun _ => PEmpty, fun _ _ _ e => e.elim, fun _ e => e.elim⟩⟩

/-- The witness written in the in-file s649 comment (`fun _ _ _ h => h` for isotony). -/
theorem s1_comment_witness :
    type_of% @PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional.{u} :=
  fun _ _ => ⟨⟨fun _ => PEmpty, fun _ _ _ h => h, fun _ e => e.elim⟩⟩

/-- Same Prop: the sorry'd constant equals the degenerate proof by proof irrelevance. -/
example : @PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional.{u}
    = @s1_dropin.{u} := rfl

set_option pp.universes true in
#check @s1_dropin

#print axioms s1_dropin
#print axioms s1_comment_witness
#print axioms PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional
