# Native SU(2) × SU(2) quaternion action

The new leaf constructs the actual continuous homomorphism from native
`Matrix.specialUnitaryGroup (Fin 2) ℂ × Matrix.specialUnitaryGroup (Fin 2) ℂ`
to the existing `SpecialOrthogonalGroup 4`. In quaternion coordinates its action
is exactly `x ↦ a*x*conj(b)`. Its kernel consists precisely of `(1,1)` and
`(-I₂,-I₂)`. A single negative factor remains visible. The left factor is
faithful, and its two actual Pauli matrices give noncommuting SO(4) elements.

This is a worker submission for the GUT construction road, not an axiom
retirement or a Spin(4) identification. No existing source, signature, axiom,
root import, original GUT map, or foreign-owned file changed.

## Ownership and source identity

- Assigned worker session: **1015**, explicitly retained by the coordinator.
- Task: `special-unitary-quaternion-action-2026-10-25`.
- Agent: Codex SU2 quaternion action worker.
- Branch: `codex/special-unitary-quaternion-action-2026-10-25`.
- Managed checkout: `/home/mischa/.codex/worktrees/special-unitary-quaternion-action/PhysProof`.
- Exact reviewed dependency base: `e4724a647a8122bd19e076df2f57ca4d0b824e4e`,
  task `euclidean-spin-block-inclusion-2026-10-25`.
- Claimed scope: `PhysProof/Algebra/LieGroup/SpecialUnitaryQuaternionAction.lean`
  and this META directory only. Claim preceded source writes.
- Final source: **357 lines**, SHA-256
  `531c7c44e44982ebd9e79d5eb89e843acd42a0b65cb314ed986732b85d90b67a`.

The fresh registry showed no overlap with the two new paths. Several fixed
dependencies have separate migration owners; their exact predecessor versions
were read and used without editing them. All **2283** pre-existing tracked
Lean files retain their baseline hashes. The receipt includes 19 relevant
protected-source hashes and the complete local baseline digest.

One managed worktree request was issued. It stayed pending through two status
calls and completed at revision 74 with no registration error. There was no
fallback or second checkout. The writable `.lake` directory is a private
reflink copy from the fixed predecessor; distinct target-artifact inodes were
checked. Setup details are in `setup.json`.

## Mathematical construction and controls

`quaternionEquiv` composes the same-entry native/historical SU bridge with the
existing multiplicative unit-sphere equivalence. Its coordinate theorem fixes
the ordering `(Re A₀₀, Im A₀₀, Re A₀₁, Im A₀₁)`.

`sphereAction` uses genuine unit quaternions and inverse right multiplication.
Hamilton associativity and conjugation reversal prove composition; the earned
multiplicative quaternion norm proves isometry. Its inverse is the action of
the inverse pair. The standard-basis matrix is orthogonal. Continuity follows
from quaternion multiplication; connectedness of the actual product of unit
3-spheres makes its determinant constantly one.

The kernel proof evaluates at quaternion `1` to force the two parameters equal.
Their conjugation action on all imaginary quaternions is then the identity;
the existing exact conjugation-kernel theorem forces the common parameter to
be `±1`. The reverse implication is proved by the same actual action formula.

The source includes these controls:

- The diagonal negative pair acts as identity, while either individual
  negative factor does not.
- Left multiplication by Pauli `i` sends quaternion `1` to `i`; inverse right
  multiplication sends it to `-i`.
- The entire left factor is injective, and the Pauli `i,j` images do not commute.
- The actual diagonal circle `(cos t + i sin t, cos t + i sin t)` fixes
  coordinates `1,i` and rotates the `j,k` plane through **positive `2t`**.

The last formula records orientation for the future covering-lift sign proof.
It does not identify the two Clifford lifts of an SO(4) element.

## Validation and preserved attempts

Final command, with explicit worker identity/session, `LAKE_NO_EMIT=1`, and
`LEAN_NUM_THREADS=2`:

```sh
bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionAction
```

The final fourth attempt passed **8276 jobs**, all **22 strict
`assert_pure_kernel` guards**, and four complete `#print axioms` checks.
The prints contain only `propext`, `Classical.choice`, and `Quot.sound`.
There were zero new-leaf warnings, errors, or compiler PANICs; **206 inherited
warnings** were replayed. `axioms.txt` holds the complete four prints.

Attempts 1–3 remain preserved with exact source/log hashes and exit files in
the private state directory named by `validation.json`. The first attempt
found namespace/coercion and matrix-composition elaboration errors. The second
isolated a continuity inference timeout. Giving the inner composition map
explicitly removed that timeout; the third also exposed beta-reduction and
native/historical subtype inference errors in the added noncommutation
controls. The fourth fixes these without changing the statements. No timeout
limit or trust guard was relaxed.

Eight bounded structural scans reported zero findings. These scans use a
source-bound copy of this one leaf. Their limits remain explicit: the
degenerate-witness registry is absent there, the conclusion-defeq scanner sees
no local axioms, and the orphan-premise scan skips three external symbol
classes and nine data-alias premises. Kernel guards cover transitive theorem
dependencies separately. This is a targeted incremental check with a private
cache, not an independent clean replay, full-root integration, or publication.

## Remaining construction

The next small algebraic step can prove SO(4) surjectivity directly from
reflection pairs: for unit quaternions, the hyperplane reflection is
`R_u(x) = -u*conj(x)*u`, hence `R_u R_v` equals the action of
`(u*conj(v), conj(u)*v)`. The existing even-reflection factorization then
generates SO(4). This route avoids assuming the currently absent general
SU(2)-to-SO(3) surjectivity theorem.

A later pointed lift needs the already earned simply connected and locally
path connected product source. Its diagonal central sign requires an actual
path comparison: the positive `2t` rotation here corresponds to the positive
quadratic Clifford pair `pair(e₂, cos(t)e₂ - sin(t)e₃)`, whose endpoint at π is
Clifford `-1`. That comparison, injectivity and surjectivity of the Spin lift,
and a topological group equivalence remain unproved in this leaf. The fixed
covering/lift branch is separate from this dependency base and was only read
for planning.

SU(4) → Spin(6) is a separate construction: the existing complex
realification of SU(4) targets SO(8), so it cannot supply the required SO(6)
action. The real six-dimensional form of `Λ²(ℂ⁴)` and its compatibility with
the GUT conventions still need to be built. Neither necessary kernel checks
nor the earned Clifford block inclusion establish the full Spin(10) square.

## Reflection

Two independent unit-quaternion rotations are like turning a four-dimensional
object from its two sides: changing both handles by the same minus sign
cancels in the visible motion, while changing one does not. This analogy
captures the kernel but does not describe the missing Spin lift. Analogy
fidelity: **85/100**. The useful distinction is now formal: the diagonal sign
is invisible in the vector action, so its Clifford lift must be measured by
an explicit path rather than inferred from that invisibility.
