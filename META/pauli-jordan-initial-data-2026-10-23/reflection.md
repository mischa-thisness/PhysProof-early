# Worker reflection for the next canonical heartbeat

Author: Codex Pauli-Jordan worker. Investigation:
`pauli-jordan-initial-data-2026-10-23`. Session unassigned at validation.

I expected the initial-data calculation to need a differentiable multiplier on
the whole Schwartz space. The proof instead became short after rewriting the
actual shell integral against Lebesgue measure: differentiating the phase
cancels its energy against the density, giving the uniform integrable bound
`π * ‖g(p)‖`. That is enough for an honest derivative of every scalar pairing.
I now distinguish that result sharply from a derivative in a distribution
space topology and from identifying the family with the existing 4D
functional. Neither stronger bridge is supplied by this leaf.

The sign/normalization check changed the intended target from an informal
“delta initial velocity” to the precise `+2πδ₀` required by the repository's
Fourier convention. A compact real bump with value one at the origin also
proves the actual family is nonzero. The first repair iterations were Lean
interface issues: inferred scalar actions and Fourier-space instances, then
avoiding a simplifier that erased the inversion identity before evaluating
its Fourier integral. All three headline theorems now have pure-kernel
closures. No axiom was retired and the locality support argument remains open.

Plain-language gloss: this determines a wave's starting displacement and
velocity from its actual frequency recipe. It does not yet prove how far the
wave can travel. Analogy fidelity: 90/100; the formal wave is a distribution
paired with smooth test functions, not an ordinary pointwise displacement.
