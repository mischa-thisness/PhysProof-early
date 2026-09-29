"""Assemble the in-place Stone retirement: StonesTheorem.lean + the s913 Stone-port units.
Writes META/s913-integrate/StonesTheorem.new.lean; the live file is swapped in after the
skeptics finish (they read the live source)."""
import pathlib, re
ROOT = pathlib.Path('/home/mischa/projects/PhysProof')
src = (ROOT / 'PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean').read_text()
gen = (ROOT / 'META/s913-stone-port/generator/deliverable.lean').read_text().split('\n')
uniq = (ROOT / 'META/s913-stone-port/uniq/deliverable.lean').read_text().split('\n')
tail = (ROOT / 'META/s913-stone-port/bijection/tail.lean').read_text().split('\n')

def rep(old, new, count=1):
    global src
    assert src.count(old) == count, (old[:80], src.count(old))
    src = src.replace(old, new)

# --- 1. import -------------------------------------------------------------------------
rep('import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration\n',
    'import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration\n'
    'import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded\n')

# --- 2. port body: group (a)-(e) + generator (f) from generator/deliverable.lean --------
i0 = next(i for i, l in enumerate(gen) if l.startswith('/-! ## (a) The symbol-level norm identity'))
i1 = next(i for i, l in enumerate(gen) if l.startswith('#print axioms norm_offDiagOpB_sub_unbOpB_sq'))
gen_body = '\n'.join(gen[i0:i1]).rstrip()
# uniq: contents of namespace StronglyContUnitaryGroup
u0 = next(i for i, l in enumerate(uniq) if l.startswith('namespace StronglyContUnitaryGroup'))
u1 = next(i for i, l in enumerate(uniq) if l.startswith('end StronglyContUnitaryGroup'))
uniq_body = '\n'.join(uniq[u0 + 1:u1]).strip()
# bijection: section StoneBijectionB body (minus its variable line) and section Checks body
b0 = next(i for i, l in enumerate(tail) if l.startswith('section StoneBijectionB'))
b1 = next(i for i, l in enumerate(tail) if l.startswith('end StoneBijectionB'))
bij = [l for l in tail[b0 + 1:b1] if not l.startswith('variable {H')]
bij_body = '\n'.join(bij).strip()
# drop stonesBijectionNontrivialProperty_proved: its body moves into the retired theorem
k0 = bij_body.index('/-- **Stone\'s theorem, bijection form, proved**')
bij_body = bij_body[:k0].rstrip()
c0 = next(i for i, l in enumerate(tail) if l.startswith('section Checks'))
c1 = next(i for i, l in enumerate(tail) if l.startswith('end Checks'))
checks = [l for l in tail[c0 + 1:c1] if not l.startswith('variable {H')]
checks_body = '\n'.join(checks).strip()
checks_body = checks_body.replace('stones_theorem_bijection_nontrivial_proved hH',
                                  'stones_theorem_bijection_nontrivial_axiom hH')

PORT = f'''
/-! ## Stone's theorem at Borel grade (s913): the port, uniqueness, and the bijection

The three s913 units that retire `stones_theorem_bijection_nontrivial_axiom` below, built as
lock-free probes (`META/s913-stone-port/`) and landed here, in the axiom's own file, so the
retirement keeps the name and the statement. `BorelGradeUnbounded.lean` is imported for the
unbounded Borel calculus; its closure does not reach this file.

* **The group** (a)-(e). For every `E : BorelPVM H`, `U_E(t) = ∫ e^{{itλ}} dE(λ)` through the
  Borel-grade bounded calculus (`BorelPVM.stoneOpB`), with the group law from
  `offDiagOpB_mul`, unitarity from `offDiagOpB_adjoint`, and strong continuity by dominated
  convergence in `‖U(t)x − U(s)x‖² = ∫ ‖e^{{itλ}} − e^{{isλ}}‖² dμ_x`
  (`BorelPVM.stoneGroupB`). The symbol-level norm identity
  `‖T_g x − T_f x‖² = ∫ ‖g − f‖² dμ_x` (`BorelPVM.norm_offDiagOpB_sub_unbOpB_sq`) is the tool.
* **The generator** (f). `(stoneGroupB E).generator = ∫ λ dE` as unbounded operators
  (`BorelPVM.generator_stoneGroupB`): on `D_id` the Stone quotient converges by dominated
  convergence (dominator `4λ²`); conversely a convergent quotient has bounded norms along
  `t_n = 1/(n+1)`, and Fatou puts `λ²` in `L¹(μ_x)`.
* **Uniqueness.** Two strongly continuous unitary groups with the same generator are equal
  (`StronglyContUnitaryGroup.eq_of_generator_eq`): for `x ∈ D(A)`,
  `w(s) = U₁(s)x − U₂(s)x` has `w' = iAw`, so `⟪w, w⟫' = i⟪w, Aw⟫ − i⟪Aw, w⟫ = 0` by symmetry
  of `A`; `w(0) = 0` and density of `D(A)` finish. No functional calculus, no Hille–Yosida:
  the s336 postmortem's "uniqueness is Stone's theorem in disguise" was wrong.
* **The bijection** (g). `A ↦ stoneGroupB E_A` with `E_A` the Borel PVM of `A`
  (`BoundedTransformLift.spectralBorelPVMUnbounded`), inverse `G ↦ generator G`
  (self-adjoint by `stones_theorem_reverse`); `left_inv` is the generator identification with
  `A = ∫ λ dE_A` (`eq_unbOperatorB_of_representsBW`), `right_inv` is uniqueness
  (`stonesEquivB`).

Mutation controls, each with the mutated statement refuted in the kernel (probe files under
`META/s913-stone-port/`): the group-from-generator statement without its hypothesis (the phase
group `e^{{it}}` and the trivial group on `ℂ` differ), the generator identity at the symbol
`iλ` (not self-adjoint), and the bijection's generator clause with `A` replaced by an arbitrary
`B`. -/

section StonePortB

open Filter Topology

namespace BorelPVM

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_tendsto
  norm_symTrunc_le)

{gen_body}

end BorelPVM

namespace StronglyContUnitaryGroup

{uniq_body}

end StronglyContUnitaryGroup

{bij_body}

end StonePortB
'''

# --- 3. insert the port right after `def StonesBijectionNontrivialProperty` ---------------
anchor = '''    (∀ (A : { A : UnboundedOperator H // A.IsSelfAdjoint }),
      (Φ A).generator = A.val)

/-- **Mathlib-debt axiom (session 250; iter-12 restated 2026-04-28):**'''
assert src.count(anchor) == 1
src = src.replace(anchor, anchor.split('\n\n')[0] + '\n' + PORT + '\n' + '/-- **Mathlib-debt axiom (session 250; iter-12 restated 2026-04-28):**')

(ROOT / 'META/s913-integrate/StonesTheorem.stage1.lean').write_text(src)
(ROOT / 'META/s913-integrate/port_checks.txt').write_text(checks_body)
print('stage1 written', len(src.split(chr(10))), 'lines')
