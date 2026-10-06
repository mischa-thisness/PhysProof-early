import PhysProof.Physics.QFT.Axioms.HaagKastler
set_option autoImplicit false

/-!
# s919 axiom sweep (qft-axioms): the Borchers pair has a trivial model

`borchers_wightman_hk_net` (HaagKastler.lean:736) declares a function
`WightmanTheory FI H → HKTheory.{u,u}`; `borchers_wightman_hk_gap_transfer` (:809)
asserts that the opaque net it returns has `HKTheory.hasMassGap Δ` whenever
`qft.hasMassGap Δ`.

Model: every local algebra and the global algebra is `PUnit → ℂ` (a commutative
C*-algebra, `≅ ℂ`), all inclusions/embeddings/Poincaré automorphisms are the identity,
and the vacuum is evaluation at the point. Then every truncated correlation
`ω(ab) − ω(a)ω(b)` is `0`, so `hasMassGap Δ` holds for EVERY `Δ > 0` with `C = 1`.

Interpreting `borchers_wightman_hk_net := fun _ => trivHK` makes the gap-transfer axiom
a theorem, so the pair is consistent by construction. It also shows the composed
property `BorchersWightmanHKNetProperty qft` is provable for every `qft` with no axiom:
the downstream capstone `wightman_to_haagKastler_unconditional` is degenerate
(its existential is witnessed by a net that ignores `qft`).
-/

open PhysProof

namespace S919QFT

universe u v

/-- The one-point C*-algebra `PUnit → ℂ`, in universe `u`. -/
abbrev Pt : Type u := PUnit.{u+1} → ℂ

noncomputable def trivNet : LocalAlgebraNet.{u, u} where
  algebra := fun _ => Pt.{u}
  algebraInst := fun _ => inferInstance
  inclusion := fun _ _ _ => StarAlgHom.id ℂ Pt.{u}
  globalAlgebra := Pt.{u}
  globalInst := inferInstance
  embed := fun _ => StarAlgHom.id ℂ Pt.{u}
  embed_compatible := fun _ _ _ _ => rfl

noncomputable def trivHK : HKTheory.{u, u} where
  net := trivNet.{u}
  locality := fun _ _ _ a₁ a₂ => @Commute.all Pt.{u} _ _ _
  poincareAction := fun _ => StarAlgHom.id ℂ Pt.{u}
  action_compatible := fun _ _ a => ⟨a, rfl⟩
  vacuum := ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : PUnit.{u+1} => ℂ) PUnit.unit
  vacuum_positive := fun a => by
    show 0 ≤ (star ((show Pt.{u} from a) PUnit.unit) * (show Pt.{u} from a) PUnit.unit).re
    rw [Complex.star_def, ← Complex.normSq_eq_conj_mul_self, Complex.ofReal_re]
    exact Complex.normSq_nonneg _
  vacuum_normalized := rfl
  vacuum_invariant := fun _ _ => rfl
  spectralCondition := fun _ _ => rfl

/-- The trivial net has a mass gap of every positive size. -/
theorem trivHK_hasMassGap (Δ : ℝ) (hΔ : 0 < Δ) : (trivHK.{u}).hasMassGap Δ := by
  refine ⟨hΔ, 1, one_pos, ?_⟩
  intro O₁ O₂ a₁ a₂ _ d _ _
  have h0 : (trivHK.{u}).vacuum ((trivHK.{u}).net.embed O₁ a₁ * (trivHK.{u}).net.embed O₂ a₂)
      - (trivHK.{u}).vacuum ((trivHK.{u}).net.embed O₁ a₁) *
        (trivHK.{u}).vacuum ((trivHK.{u}).net.embed O₂ a₂) = 0 := by
    show (show Pt.{u} from a₁) PUnit.unit * (show Pt.{u} from a₂) PUnit.unit
      - (show Pt.{u} from a₁) PUnit.unit * (show Pt.{u} from a₂) PUnit.unit = 0
    exact sub_self _
  rw [h0, norm_zero]
  positivity

/-- `borchers_wightman_hk_net`'s type is inhabited by the constant trivial net. -/
noncomputable def hkNet_model : type_of% @PhysProof.borchers_wightman_hk_net.{u} :=
  fun _ => trivHK.{u}

/-- Joint model of the pair: under `net := fun _ => trivHK`, the gap-transfer axiom's
statement holds (verbatim shape, with the opaque net replaced by the model). -/
theorem hkGapTransfer_model {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) :
    ∀ Δ : ℝ, qft.hasMassGap Δ → (hkNet_model.{u} qft).hasMassGap Δ :=
  fun Δ hgap => trivHK_hasMassGap Δ hgap.1

/-- Joint satisfiability of the two axiom TYPES, with the opaque net as a bound variable
(universe of `FI` fixed at `v`): the conjunction `borchers_wightman_hk_net ∧
borchers_wightman_hk_gap_transfer` has a model. -/
theorem hk_pair_satisfiable :
    ∃ net : (∀ {FI : Type v} [Fintype FI] [DecidableEq FI]
        {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H],
        WightmanTheory FI H → HKTheory.{u, u}),
      ∀ {FI : Type v} [Fintype FI] [DecidableEq FI]
        {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (qft : WightmanTheory FI H),
        ∀ Δ : ℝ, qft.hasMassGap Δ → (net qft).hasMassGap Δ :=
  ⟨fun _ => trivHK.{u}, fun _ Δ hgap => trivHK_hasMassGap Δ hgap.1⟩

/-- Exact-statement anchor for the net axiom's type at universe params `(u, v)` (H, FI). -/
noncomputable example : type_of% @PhysProof.borchers_wightman_hk_net.{u, v} := fun _ => trivHK.{u}

/-- The named property the pair is composed into is provable for EVERY Wightman
theory without either axiom: the downstream capstone is degenerate. -/
theorem borchersWightmanHKNetProperty_axiom_free {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) : BorchersWightmanHKNetProperty qft :=
  ⟨trivHK.{u}, fun Δ hgap => trivHK_hasMassGap Δ hgap.1⟩

/-- Exact-statement check against the in-tree theorem that the pair feeds. -/
example : type_of% @PhysProof.borchersWightmanHKNetProperty :=
  @borchersWightmanHKNetProperty_axiom_free

/-- The trivial net is NOT what `hasMassGap` holds of in general: a two-point algebra
with the averaging state violates it (so `hasMassGap` is not itself vacuous and the
gap-transfer axiom is a genuine claim about the opaque net). -/
example : ∃ (a b : Fin 2 → ℂ),
    (1/2 : ℂ) * ((a * b) 0 + (a * b) 1) -
      ((1/2 : ℂ) * (a 0 + a 1)) * ((1/2 : ℂ) * (b 0 + b 1)) ≠ 0 :=
  ⟨![1, -1], ![1, -1], by norm_num [Matrix.cons_val_zero, Matrix.cons_val_one]⟩

#print axioms trivHK_hasMassGap
#print axioms hkNet_model
#print axioms hkGapTransfer_model
#print axioms borchersWightmanHKNetProperty_axiom_free
#print axioms hk_pair_satisfiable

end S919QFT
