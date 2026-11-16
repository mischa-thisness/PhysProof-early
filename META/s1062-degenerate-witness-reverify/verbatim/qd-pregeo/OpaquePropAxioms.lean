import PhysProof.Foundations.Pregeometry.CausalSet
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcast

set_option autoImplicit false

/-!
s919 axiom sweep, group qd-pregeo: the three opaque-Prop axioms
  * `PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs`
      (Foundations/QuantumDarwinism/SpectrumBroadcast.lean:513)
  * `PhysProof.Pregeometry.order_plus_number_eq_geometry`
      (Foundations/Pregeometry/CausalSet.lean:314)
  * `PhysProof.Pregeometry.bekenstein_constrains_causet_size`
      (Foundations/Pregeometry/CausalSet.lean:350)

Each axiom's type is a bare `opaque _ : Prop` constant with no parameters.
Checks:
 1. exact elaborated types (verbatim copy checked against the original);
 2. the kernel ConstantInfo of each Prop is `opaqueInfo` and its stored
    implementation value is `True` (via `instInhabitedProp`), so the
    model "interpret the fresh Prop constant as True" is the constant's
    own kernel value -- consistency by construction;
 3. the opaque is NOT unfolded by the elaborator (`trivial` fails), so the
    axiom is not provable as stated without itself;
 4. #print axioms of each.
-/

open Lean in
run_cmd do
  for n in [``PhysProof.QuantumDarwinism.StrongQDImpliesApproxSBS,
            ``PhysProof.Pregeometry.CausalSetDeterminesGeometry,
            ``PhysProof.Pregeometry.BekensteinConstrainsCausetSize] do
    let ci ← getConstInfo n
    match ci with
    | .opaqueInfo v =>
        logInfo m!"{n}: opaqueInfo, type = {v.type}, value = {v.value}, \
          levelParams = {v.levelParams}, isUnsafe = {v.isUnsafe}"
    | .defnInfo _ => logInfo m!"{n}: defnInfo (UNFOLDABLE)"
    | .axiomInfo _ => logInfo m!"{n}: axiomInfo"
    | _ => logInfo m!"{n}: other"
  for n in [``PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs,
            ``PhysProof.Pregeometry.order_plus_number_eq_geometry,
            ``PhysProof.Pregeometry.bekenstein_constrains_causet_size] do
    let ci ← getConstInfo n
    match ci with
    | .axiomInfo v => logInfo m!"{n}: axiomInfo, type = {v.type}, levelParams = {v.levelParams}"
    | _ => logInfo m!"{n}: NOT an axiom"

-- (1) exact statements
example : PhysProof.QuantumDarwinism.StrongQDImpliesApproxSBS :=
  @PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs
example : PhysProof.Pregeometry.CausalSetDeterminesGeometry :=
  @PhysProof.Pregeometry.order_plus_number_eq_geometry
example : PhysProof.Pregeometry.BekensteinConstrainsCausetSize :=
  @PhysProof.Pregeometry.bekenstein_constrains_causet_size

-- (3) opaque is not unfolded: `trivial`/`decide`-style closure fails
example : PhysProof.QuantumDarwinism.StrongQDImpliesApproxSBS := by
  fail_if_success exact trivial
  fail_if_success exact True.intro
  exact PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs
example : PhysProof.Pregeometry.CausalSetDeterminesGeometry := by
  fail_if_success exact trivial
  fail_if_success exact True.intro
  exact PhysProof.Pregeometry.order_plus_number_eq_geometry
example : PhysProof.Pregeometry.BekensteinConstrainsCausetSize := by
  fail_if_success exact trivial
  fail_if_success exact True.intro
  exact PhysProof.Pregeometry.bekenstein_constrains_causet_size

-- (2') the model, stated in Lean: the opaque's own implementation value is
-- `default : Prop`, and `default : Prop` is `True` definitionally, which is
-- inhabited. (Meta-level: the theory + a fresh Prop constant `c` + axiom `c`
-- is conservative; interpret `c := True`.)
example : (default : Prop) = True := rfl
example : (default : Prop) := trivial

#print axioms PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs
#print axioms PhysProof.Pregeometry.order_plus_number_eq_geometry
#print axioms PhysProof.Pregeometry.bekenstein_constrains_causet_size
