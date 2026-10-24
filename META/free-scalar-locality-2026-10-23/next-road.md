# Read-only successor audit

Snapshot: origin/main 14d68d617d65292b80419f59101f86fe93489347. A fresh nested-aware
source scan still finds 29 actual axiom declarations under PhysProof/Physics;
`current-physics-axioms.json` records all names and paths. This count is syntax,
not an assertion that all 29 have sound or sufficiently specific statements.

The two requested candidates are not ready for a direct reconstruction proof.
`attempt-log.py NAME --show` found no matching entries for either
wightman_reconstruction_antiunitary_axiom or borchers_wightman_hk_net in this
checkout's database. No orphan attempts or global scans were created. Existing
s919 probes and notes provide substantial prior statement-audit evidence and
were read rather than repeated:

- META/s919-scope/axiom-sweep/qft-axioms/CPTJostHypothesisFree.lean
- META/s919-scope/axiom-sweep/qft-axioms/HKTrivialNet.lean
- META/s919-scope/axiom-sweep/qft-axioms/NOTES.md, sections 5–7

The current source confirms the relevant definitions remain the same. These
historical probe files were not recompiled in this task; their old build claims
are historical evidence, distinguished from the current source inspection.

## CPT statement boundary

JostPointReflectionProperty contains a path in the complex Lorentz group and a
forward-tube property whose function is not tied to smeared correlators. It
does not supply the Gram-matrix conjugation identity needed to define an
antiunitary on field words. WightmanTheory's actual fields include a dense
invariant commonDomain but not vacuum cyclicity, Hermiticity of smeared fields,
or equality of the common domain with the span of vacuum field words. Thus a
cyclic reconstruction proof cannot silently use any of these assumptions.
The CPT conclusion requires preservation of the entire arbitrary commonDomain,
not just a cyclic subspace. No counterexample to that general assertion was
proved here. The historical suspected pathological-domain counterexample is
still a conjectured obstruction, not a refutation.

## Borchers statement boundary

borchers_wightman_hk_net returns bare HKTheory data without a representation or
field-generation tie to the input qft. The historical constant commutative net
shows why a trivial inhabitant would not construct the intended model. The gap
transfer refers to that opaque net, so its data cannot independently be replaced
while pretending to preserve the meaning of the companion statement. Moreover,
WightmanTheory presently has no field self-adjointness/essential self-adjointness
assumption sufficient for the proposed exp(i phi(f)) construction. Algebraic
commutation on a common domain is not by itself an earned strong-commutation
result for exponentials. A sound general route requires explicitly specified
operator hypotheses and an actual net tied to their bounded functional calculus.
This task makes no specification change and claims no Borchers retirement.

## Bounded substantive alternative for review

Proposed next new leaf: `PhysProof/Physics/QFT/FreeField/MassShellConjugation.lean`
plus matching META. No claim or source edit has been made for it.

Construct actual pointwise conjugation on OneParticleSpace m hm, using the
existing L2 mass-shell measure, as an AntiunitaryInvolution (not an existence
hypothesis). Prove all of:

1. Its action on L2 representatives is conjugation almost everywhere, it swaps
   the inner product and squares to the identity.
2. For every real coordinate frequency and time, it intertwines actual
   UnboundedOperator.phaseL2 at t with the same phase family at -t. Specialize
   to massShellCoordinateFrequency, keeping the existing 2*pi normalization.
3. It sends massShellRestriction f to massShellRestriction (PauliJordan.reflect f)
   by the already proved pointwise Fourier-reflection identity and Lp extensionality.
4. A compact positive spatial bump gives an actual nonzero L2 vector; its
   imaginary multiple is sent to its negative. Prove the nonzero L2 assertion
   using the open-positive mass-shell measure, not just a chosen representative's
   value at a singleton.

Available concrete APIs: Lp.coeFn_star, Lp.ext, the integral formula for the L2
inner product, UnboundedOperator.phaseL2_coeFn, and PauliJordan.restriction_reflect.
OneParticleSpace already has Star/InvolutiveStar instances; the new substance
is the actual antiunitary and its translation/reflection ties. No generic
Schwartz OS result is needed or proposed.

The next missing layer after that would be anti-linear second quantization on
the completed symmetric Fock sectors, followed by its finite-particle-domain
preservation, vacuum fixation, creation/annihilation intertwining and genuine
free-field reflection law. FockSecondQuantization currently accepts complex
linear isometries, so it cannot simply be applied to conjugation. This path
would establish a concrete free-model CPT construction; it would not retire
the arbitrary-theory reconstruction axiom. The latter needs a reviewed
statement plus genuinely derived functional reflection and domain control.

The higher-priority current retirement is still locality's owner-coordinated
mass-shell extraction described in extraction-plan.md: its exact mathematical
statement has now been earned. No foreign ownership or generic OS pause should
be bypassed to advance another numerical axiom count.
