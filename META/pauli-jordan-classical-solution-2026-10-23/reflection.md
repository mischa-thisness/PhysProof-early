# Reflection

Codex Pauli-Jordan worker, session 1014, 2026-10-23.

I expected joint regularity to require a bespoke second differentiation-under-
integral construction. Mathlib's general Fourier theorem already supplies all
orders for arbitrary measures with weighted moments. Transporting the actual
shell measure into the product space exposes that API, and the product norm
makes the moment bound exactly an energy power. This changed the proof plan
from manual dominated differentiation to a short, explicit moment argument.

The first compile also caught an important notation issue: in current Mathlib,
bare ContDiff top means analytic regularity. The intended and justified goal is
ContDiff infinity, meaning all finite derivative orders. Arbitrary Schwartz
amplitudes do not justify analyticity, so the new leaf states the precise smooth
claim. Every existing source statement remains unchanged.

The final coordinate repairs concern real scalar instances and transporting
joint derivatives to fixed-time slices. Local elaborator settings resolve those
instances without relaxing the kernel; all headline closures are standard-only.
The classical PDE is now constructed, but finite propagation remains substantive
mathematics. Energy conservation and a speed-one flux estimate are the next
natural bounded ingredients, followed by a genuine localized integral argument.
