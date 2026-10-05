# Builds merged-StonesTheorem.lean = OURS (git show main:...) + listed exact edits + Mac section + guards.
import json
s=open("ours.lean").read()
edits=[]
def E(tag,old,new):
    global s
    assert s.count(old)==1,(tag,s.count(old))
    s=s.replace(old,new); edits.append({"id":tag,"old":old,"new":new})
T=open("theirs.lean").read()
# E1 diffRationale (single line)
old=[l for l in s.split("\n") if l.startswith("diffRationale:")][0]
E("E1-diffRationale",old,"diffRationale: Full Stone correspondence is pure kernel since s913, by two independent in-house routes kept side by side. Canonical route (s913, section StonePortB): the Borel-grade group BorelPVM.stoneGroupB (U(t) = ∫ e^{itλ} dE through the bounded calculus offDiagOpB), its generator identified with ∫ λ dE including the domain (BorelPVM.generator_stoneGroupB: dominated convergence one way, Fatou the other), group-from-generator uniqueness (StronglyContUnitaryGroup.eq_of_generator_eq, elementary: symmetry of the generator, no functional calculus), and the bijection stonesEquivB. Mac-seat route (s913m-s914m, section MacNativeBorelStone): BorelPVM.unitaryGroup, generator equality by maximal self-adjointness (UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension, BorelPVM.unitaryGroup_generator), a second uniqueness proof (eq_of_generator_eq_overlap), and stones_theorem_bijection_nontrivial_nativeBorel. The former axiom stones_theorem_bijection_nontrivial_axiom (s250) is a theorem with its original name and statement. Reverse direction (generator is self-adjoint) is sorry-free via symmetry + Ran(A±i)=H (Bochner integral). spectralGenerator_extends_borel and stones_theorem keep their s209 conditional-form hypotheses as reduction lemmas; the Stone-quotient hypothesis is discharged at the spectral group since s797 (stone_quotient_L2_convergence + stone_quotient_tendsto; corollaries spectralGenerator_extends_borel_unconditional / spectralGenerator_restriction_borel_unconditional / stones_theorem_forward_borel_unconditional). 0 sorry tokens, 0 axioms.")
# E2 Main results
E("E2-main-results","""* `PhysProof.stones_theorem_forward_borel` — every self-adjoint A generates
  a unitary group U(t) = e^{itA} (the measurable-grade `stones_theorem_forward`
  was deleted s905, road-001 step A).
* `PhysProof.stones_theorem_reverse` — every strongly continuous unitary
  group has a self-adjoint generator.
* `PhysProof.stones_theorem` — the full bijective correspondence.
""","""* `PhysProof.stones_theorem_unconditional` — the full bijective correspondence,
  pure kernel since s913.
* `PhysProof.stonesEquivB` — the bijection itself (s913, section `StonePortB`):
  `A ↦ ∫ e^{itλ} dE_A` (`PhysProof.BorelPVM.stoneGroupB`), inverse `G ↦ G.generator`;
  `PhysProof.BorelPVM.generator_stoneGroupB` identifies the generator with `∫ λ dE`,
  domain included.
* `PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq` — equal generators
  determine equal groups, proved without any functional calculus.
* `PhysProof.stones_theorem_bijection_nontrivial_axiom` — the nontrivial-case
  bijection; an axiom from s250 to s913, a theorem since (the name is historical).
* `PhysProof.stones_theorem_reverse` — every strongly continuous unitary
  group has a self-adjoint generator.
* `PhysProof.stones_theorem_forward_borel` — every self-adjoint A generates
  a unitary group U(t) = e^{itA} over the legacy all-sets `SpectralMeasure`
  (the measurable-grade `stones_theorem_forward` was deleted s905, road-001 step A).
* `PhysProof.stones_theorem` — the historical conditional-form reduction lemma.
* Mac-seat native-Borel route (s913m–s914m, section `MacNativeBorelStone`), an
  independent second proof under its own names: `PhysProof.BorelPVM.unitaryGroup`,
  `PhysProof.BorelPVM.unitaryGroup_generator`,
  `PhysProof.stones_theorem_forward_nativeBorel`,
  `PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq_overlap`,
  `PhysProof.stones_theorem_bijection_nontrivial_nativeBorel`.
""")
# E3 Yang-Mills paragraph: THEIRS text verbatim
E("E3-yang-mills","""field theory. The mass gap Δ > 0 directly controls the decay rate of
correlations: ‖U(t)ψ - ψ_vac⟨ψ_vac, ψ⟩‖ decays like e^{-Δ|t|}, which is
the physical manifestation of massive particles.
""","""field theory. Real-time unitary evolution preserves norms, including the norm
of an excitation orthogonal to an invariant vacuum. Exponential suppression
belongs to imaginary-time evolution: if H is nonnegative, the vacuum has energy
zero, and the spectrum on its orthogonal complement lies in [Δ, ∞), then
e^{-tH} contracts that subspace by at most e^{-tΔ} for t ≥ 0. This module proves
the real-time Stone correspondence; it does not assert that imaginary-time bound.
""")
assert """field theory. Real-time unitary evolution preserves norms, including the norm
of an excitation orthogonal to an invariant vacuum. Exponential suppression
belongs to imaginary-time evolution: if H is nonnegative, the vacuum has energy
zero, and the spectrum on its orthogonal complement lies in [Δ, ∞), then
e^{-tH} contracts that subspace by at most e^{-tΔ} for t ≥ 0. This module proves
the real-time Stone correspondence; it does not assert that imaginary-time bound.
""" in T
# E4 NARRATIVE tail
E("E4-narrative","""spectrum controls the exponential decay rate of correlations. The file carries zero open
sorrys (stale narrative corrected, 2026-06-11 audit): the reverse direction
(stones_theorem_reverse) is entirely sorry-free including the 200-line self-adjointness
proof, and inner-product continuity of the spectral unitary group is fully proved from
strong continuity. The remaining honest debt is carried in two other forms: the Stone
quotient dominated-convergence step and the bijection packaging are CONDITIONAL FORM
(session 209) -- spectralGenerator_extends_borel and stones_theorem take those steps as
explicit hypotheses rather than proving them -- and stones_theorem_unconditional is
closed (session 250) via a case-split against the Mathlib-debt axiom
stones_theorem_bijection_nontrivial_axiom, an axiom-discharged result, not a sorry.
""","""spectrum governs imaginary-time suppression above the vacuum; real-time evolution
preserves norms. The file carries zero open sorrys and zero axioms: the reverse direction
(stones_theorem_reverse) is entirely sorry-free including the 200-line self-adjointness
proof, and inner-product continuity of the spectral unitary group is fully proved from
strong continuity. The full correspondence is pure kernel since session 913. The
canonical route (section StonePortB) builds the group from a Borel PVM through the bounded
Borel calculus, identifies its generator with the integral of lambda against the PVM on
the full second-moment domain (dominated convergence one way, Fatou the other), proves
that a group is determined by its generator from symmetry alone, and packages the
bijection as stonesEquivB. The Mac seat reached the same theorem independently (sessions
913m-914m, section MacNativeBorelStone), identifying the generator by maximal
self-adjointness instead of Fatou; that route is kept under its own names. The
compatibility name stones_theorem_bijection_nontrivial_axiom, an axiom from session 250,
now names a theorem. The session-209 conditional-form lemmas
(spectralGenerator_extends_borel, stones_theorem) remain as reduction interfaces, while
stones_theorem_unconditional proves the correspondence without those hypotheses.
""")
# E5 case-split heading bullet: pointer to the Mac route
E("E5-nontrivial-bullet","""  `_axiom` suffix of the name is historical): the Borel-grade Stone bijection `stonesEquivB`
  of section `StonePortB` below.
-/""","""  `_axiom` suffix of the name is historical): the Borel-grade Stone bijection `stonesEquivB`
  of section `StonePortB` below. An independent second proof of the same statement, by the
  Mac seat (s913m–s914m), is `stones_theorem_bijection_nontrivial_nativeBorel` in section
  `MacNativeBorelStone` near the end of the file.
-/""")
# E6 s336 postmortem: second kernel proof
E("E6-postmortem","""calculus and no Hille–Yosida. Kernel-checked since s913:
   `StronglyContUnitaryGroup.eq_of_generator_eq` (section `StonePortB`).""","""calculus and no Hille–Yosida. Kernel-checked since s913:
   `StronglyContUnitaryGroup.eq_of_generator_eq` (section `StonePortB`); the Mac
   seat proved the same statement independently through the constancy of the
   overlap `⟪U₁(t)x, U₂(t)x⟫` (`eq_of_generator_eq_overlap`, section
   `MacNativeBorelStone`).""")
# E7 Path beta paragraph (THEIRS edit of BASE text, carried)
E("E7-path-beta","""pure-kernel theorems on the data extracted from the property. These are not
proved against the Mathlib-debt axiom directly; they are proved against any
`StonesBijectionNontrivialProperty H _hH` witness via existential projection,
then specialized to the axiom-form output via projection. None of these
introduce new axioms.""","""pure-kernel theorems on the data extracted from any
`StonesBijectionNontrivialProperty H _hH` witness via existential projection.
The witness itself is now constructed by the theorem above. None of these
introduce new axioms.""")
# E8 unconditional docstring tail
E("E8-companion","""    (session 247); closed session 250. -/
theorem stones_theorem_unconditional :""","""    (session 247); axiom-backed since session 250, pure kernel since session 913. -/
theorem stones_theorem_unconditional :""")
# E9 classification comment
E("E9-classification","""  -- CLASSIFICATION: `genuine` proof-kind (case split with axiom inside
  --   one branch, NOT the "first token is axiom" pattern flagged by
  --   `detect-axiom-discharge.py`).""","""  -- CLASSIFICATION: `genuine` proof-kind (case split; the nontrivial branch
  --   was an axiom from s250 until s913 and is a theorem since, so neither
  --   branch carries an axiom).""")
json.dump(edits,open("prose-edits.json","w"),ensure_ascii=False,indent=1)
sec=open("appended-section.lean").read(); g=open("appended-guards.lean").read()
L=s.split("\n")
i1=[i for i,l in enumerate(L) if l=="end PhysProof"]
assert len(i1)==2
L=L[:i1[0]]+sec.split("\n")+L[i1[0]:i1[1]]+g.rstrip("\n").split("\n")+L[i1[1]:]
open("merged-StonesTheorem.lean","w").write("\n".join(L))
print(len(L))
