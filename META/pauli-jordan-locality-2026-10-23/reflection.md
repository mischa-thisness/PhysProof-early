# Authored reflection for session 1013

Author: Codex Pauli-Jordan worker.

The most useful correction was a search correction: the Schwartz convolution
API was not in the SchwartzSpace directory, where the first search looked. It
was already in Mathlib's Fourier/Convolution module. Finding that construction
changed this task from a distribution preparatory layer into a checked bridge
from the actual field covariance to a real spacetime correlation. Broadening
the file search preserved the existing mathematical object instead of building
an unnecessary substitute.

The complex-test counterexample was worth trying, and failed for a concrete
reason: the quantified Schwartz functions are real-valued. The checked
complexification of their convolution also makes clear why taking a real part
in the correlation definition loses no information. The remaining uncertainty
is analytic, not a hidden change of test space: pointwise spacelike support can
approach the causal boundary, and invariance plus oddness still needs a rigorous
distribution argument there.

Plain-language gloss: we have now connected the field's commutator to one
specific spacetime distribution through an actual averaging operation on the
two test functions. The missing result says that this distribution gives zero
when those tests describe spacelike separation. The analogy is a complete
connection to a device whose decisive response has not yet been established.
Confidence is high in the checked identities and deliberately limited on the
unproved support theorem. No axiom retirement is claimed.
